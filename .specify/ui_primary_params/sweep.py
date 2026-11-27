"""sweep.py -- J3 (sensitivity) of the UI roles spike, T013. NumPy only. Offline; no Max.

  uv run --no-project --with numpy python3 .specify/ui_primary_params/sweep.py --plan          # counts only, no run
  uv run --no-project --with numpy python3 .specify/ui_primary_params/sweep.py --run [--only f_vf_glow,f_quasi]

NOTHING RUNS WITHOUT --run (CLAUDE.md: state the count, wait for Matt's go). --plan imports no NumPy and no mirror.
Written 2026-11-27 by Claude, offline, NOT YET RUN: syntax-checked only (`python3 -m py_compile`).

What it does. For each of the 7 mirrored pilot modules (f_stipple has no mirror, see tasks.md T012) and each float/int
param the mirror can drive, sweep the param min..max over P points while the others sit at one of CTX contexts (the
defaults, plus C random draws inside the ranges, the same draws for every param of a module). Per param and context:

  change     mean absolute difference between the P output images over all pairs (encoded 0..1 units; not rescaled)
  structure  distance between the P images AFTER matching mean and contrast (each channel z-scored), shift-invariant:
             0.5 * (TV distance of the radial power spectra + TV distance of the gradient-magnitude histograms), 0..1;
             a flat image vs a non-flat one counts 1, two flat ones 0
  interaction  spread of `change` and of `structure` across the contexts (std, and std / max(mean, 1e-3))

Each is computed per output outlet and the param's headline is the MAX over the module's outlets (all outlets are kept
in the JSON). A param whose `change` stays under DEAD at every context is flagged dead. Output: sweep_results.json
(next to this file) plus a table on stdout. Comparison with J1 and the verdict are T014, not here.

Limits, stated up front (inferred from reading the mirrors, not verified):
  - Params the mirror cannot drive are listed under `skipped` with the reason, never silently dropped.
  - One fixed synthetic input per module (see the fixtures); a different input image can reorder the ranking.
  - Linear sweep, not each dial's real taper. Int params use their distinct rounded points.
  - The measures see spatial structure, not time: a rate or drift param looks small here.
  - f_vf_vortex *_amt params are swept with the mod inlet unconnected: the mirror reads an unconnected inlet as 0, so
    amt then shifts the base value by -amt; that is a different effect from a connected modulator.
  - f_vf_ch runs a reduced 128 x 128 solver (the shipped one is 256) with `iface` scaled by 128/256 to keep the
    physical interface width, and CH_FRAMES frames of spin-up; the interface is under-resolved at the low end.
"""
import argparse
import json
import math
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
P = 5            # sweep points per param (ints: distinct rounded points, so fewer for small ranges)
CTX = 3          # random contexts besides the defaults
CTX_SEED = 20261127
DEAD = 1e-4      # change below this at every context -> dead
CH_N, CH_FRAMES = 128, 40
ADV_FRAMES = 12

# Estimated seconds per render at the sizes below. INFERRED from reading the mirrors' loops (op counts), not timed;
# expect a factor of 2 to 3 either way.
EST_S = {"f_vf_advect": 0.03, "f_vf_glow": 0.05, "f_vf_vortex": 0.003, "f_quasi": 0.02,
         "f_tf_hatch": 0.4, "f_vf_ch": 0.8}
SIZE = {"f_vf_advect": 48, "f_vf_glow": 48, "f_vf_vortex": 64, "f_quasi": 96, "f_tf_hatch": 128, "f_vf_ch": CH_N}

# module -> (mirror dir, params to sweep, skipped {param: reason}). Sweepable param names are the inventory names.
MODULES = {
    "f_vf_advect": ("vf_advect", ["dt", "decay", "injection", "gain", "mix_pct", "trail"],
                    {"separate": "chroma separation lives in the pass stage, which has no mirror (marked UNVERIFIED in its source)"}),
    "f_vf_glow": ("vf_glow", ["radius", "falloff", "gain", "mix_pct", "color_mix", "direction"], {}),
    "f_vf_vortex": ("vf_vortex", ["cx", "cy", "convergence", "curl", "falloff",
                                  "cx_amt", "cy_amt", "convergence_amt", "curl_amt"], {}),
    "f_quasi": ("quasi", ["zoom", "drift", "density", "envelope", "bands", "angle", "gain"],
                {"zoom_rate": "per-frame rate, the mirror is stateless (a pure function of coordinates and zoom)",
                 "drift_rate": "per-frame rate, the mirror is stateless"}),
    "f_tf_hatch": ("tf_hatch", ["reach", "grain", "density", "contrast", "line_hard", "structure_floor",
                                "angle_offset", "coh_floor"], {}),
    "f_vf_ch": ("vf_ch", ["dt", "iface", "coarsen", "inject", "thresh", "pull", "fill", "mix_pct", "taps"], {}),
}
NO_MIRROR = {
    "f_stipple": "no mirror in tests/modules/stipple (only test_stipple_static.py, a patcher wiring check)",
    "f_vf_seeds": ("the mirror covers only Stage 1c (merge) and Stage 4 (composite); every pilot param (density, jitter, "
                   "size, stretch, strength, ...) acts in the search and render stages, which are not mirrored"),
}

# outlets: module -> {outlet name: channel indices that carry data}
OUTLETS = {
    "f_vf_advect": {"out1": [0, 1, 2], "out3": [0, 1]},
    "f_vf_glow": {"out1": [0, 1, 2], "out2": [0, 1, 2]},
    "f_vf_vortex": {"field": [0, 1]},
    "f_quasi": {"tex": [0], "vec": [0, 1]},
    "f_tf_hatch": {"styled": [0], "raw": [0]},
    "f_vf_ch": {"out0": [0], "out1": [0, 1]},
}


# ----------------------------------------------------------------------------------- plan (no numpy)

def load_inventory():
    inv = json.load(open(os.path.join(HERE, "inventory.json")))
    return {m: {p["name"]: p for p in ps} for m, ps in inv.items()}


def points(spec):
    lo, hi = float(spec["min"]), float(spec["max"])
    pts = [lo + (hi - lo) * i / (P - 1) for i in range(P)]
    if spec["type"] == "int":
        pts = sorted({int(round(x)) for x in pts})
    return pts


def plan(only=None):
    inv = load_inventory()
    rows, tot_r, tot_s, tot_p = [], 0, 0.0, 0
    for m, (_, names, skipped) in MODULES.items():
        if only and m not in only:
            continue
        n_r = 0
        for nm in names:
            n_r += len(points(inv[m][nm])) * (1 + CTX)
        est = n_r * EST_S[m]
        rows.append((m, len(names), n_r, est, skipped))
        tot_r += n_r
        tot_s += est
        tot_p += len(names)
    print("J3 sweep plan (counts only; nothing was run)")
    print(f"  sweep points per param: {P} (int params: distinct rounded points); contexts per param: 1 default + {CTX} random")
    print(f"  {'module':<13}{'params':>7}{'renders':>9}{'est s':>8}   size, notes")
    for m, n_p, n_r, est, skipped in rows:
        extra = f"{SIZE[m]}px" + (f", {ADV_FRAMES} frames" if m == "f_vf_advect" else "") \
            + (f", {CH_FRAMES} frames" if m == "f_vf_ch" else "")
        print(f"  {m:<13}{n_p:>7}{n_r:>9}{est:>8.0f}   {extra}")
    print(f"  {'total':<13}{tot_p:>7}{tot_r:>9}{tot_s:>8.0f}   (estimate INFERRED from op counts, not timed; +-2-3x)")
    for m, why in NO_MIRROR.items():
        print(f"  no sweep: {m}: {why}")
    for m, (_, _, skipped) in MODULES.items():
        for nm, why in skipped.items():
            print(f"  skipped: {m}.{nm}: {why}")
    return tot_r


# ------------------------------------------------------------------------------------- fixtures / run

def _setup_paths(mdir):
    for d in (os.path.join(REPO, "tests", "lib"), os.path.join(REPO, "tests", "modules", mdir),
              os.path.join(REPO, "tests", "modules", "fluid")):
        if d not in sys.path:
            sys.path.insert(0, d)


def make_fixtures(np, n):
    """Synthetic inputs, fixed seed: src (n,n,4) float32 image with structure at several scales and distinct channels;
    vec (n,n,4) f_vecfield-encoded swirl plus shear (R,G = 0.5 + u/2, B = 0.5, A = 1)."""
    F = np.float32
    rng = np.random.default_rng(7)
    y, x = np.mgrid[0:n, 0:n].astype(np.float64)
    x, y = (x + 0.5) / n, (y + 0.5) / n
    src = np.zeros((n, n, 4), F)
    for c in range(3):
        acc = np.zeros((n, n))
        for _ in range(4):
            fx, fy = rng.uniform(1, 6, 2)
            acc += np.sin(2 * math.pi * (fx * x + fy * y) + rng.uniform(0, 6.28)) * rng.uniform(0.3, 1.0)
        acc += 2.0 * np.exp(-(((x - rng.uniform(.2, .8)) ** 2 + (y - rng.uniform(.2, .8)) ** 2) / 0.02))
        acc = (acc - acc.min()) / (acc.max() - acc.min())
        src[..., c] = acc.astype(F)
    src[..., 3] = 1.0
    dx, dy = x - 0.5, y - 0.5
    r = np.sqrt(dx * dx + dy * dy) + 1e-6
    ux = -dy / r * np.minimum(r * 3, 1) * 0.6 + 0.2 * np.sin(2 * math.pi * y)
    uy = dx / r * np.minimum(r * 3, 1) * 0.6
    vec = np.zeros((n, n, 4), F)
    vec[..., 0], vec[..., 1] = (0.5 + ux / 2).astype(F), (0.5 + uy / 2).astype(F)
    vec[..., 2], vec[..., 3] = 0.5, 1.0
    return src, vec


def make_tensor(np, n):
    """f_tf_hatch input as in test_tf_hatch.field(): J = tr [ (1-c)/2 I + c g g^T ], g = along + 90 deg, encoded
    R = Jxx * 100, G = Jxy * 50 + 0.5, B = Jyy * 100. along swirls around the centre, coherence ramps 0.2..1 along x,
    trace ramps 0.25..1 along y (so structure_floor and coh_floor both have something to cut)."""
    F = np.float32
    y, x = np.mgrid[0:n, 0:n].astype(np.float64)
    x, y = (x + 0.5) / n, (y + 0.5) / n
    along = np.arctan2(y - 0.5, x - 0.5) + np.pi / 2
    coh = 0.2 + 0.8 * x
    tr = 0.01 * (0.25 + 0.75 * y)
    gx, gy = np.cos(along + np.pi / 2), np.sin(along + np.pi / 2)
    jxx = tr * ((1 - coh) / 2 + coh * gx * gx)
    jxy = tr * (coh * gx * gy)
    jyy = tr * ((1 - coh) / 2 + coh * gy * gy)
    tex = np.zeros((n, n, 4), F)
    tex[..., 0] = (jxx * 100).astype(F)
    tex[..., 1] = (jxy * 100 * 0.5 + 0.5).astype(F)
    tex[..., 2] = (jyy * 100).astype(F)
    tex[..., 3] = 1.0
    return tex


def build_renderers(np, m):
    """Returns render(values: dict name -> float) -> {outlet: (H, W, C) float array}."""
    mdir = MODULES[m][0]
    _setup_paths(mdir)
    n = SIZE[m]
    F = np.float32
    if m == "f_vf_advect":
        import gpu_sim as g
        import vf_advect_mirror as mir
        src, vec = make_fixtures(np, n)

        def render(v):
            prev = g.texture(n, n)
            for _ in range(ADV_FRAMES):
                o1, _, o3 = mir.advect_stage(src, vec, prev, dt=v["dt"], decay=v["decay"], injection=v["injection"],
                                             gain=v["gain"], mix_pct=v["mix_pct"], trail=v["trail"])
                prev = g.store_float32(o1)
            return {"out1": o1, "out3": o3}
    elif m == "f_vf_glow":
        import vf_glow_mirror as mir
        src, vec = make_fixtures(np, n)

        def render(v):
            o1, o2 = mir.glow_stage(src, vec, None, radius=v["radius"], falloff=v["falloff"], gain=v["gain"],
                                    mix_pct=v["mix_pct"], color_mix=v["color_mix"], direction=float(v["direction"]))
            return {"out1": o1, "out2": o2}
    elif m == "f_vf_vortex":
        import vf_vortex_mirror as mir

        def render(v):
            return {"field": mir.vortex(n, n, cx=v["cx"], cy=v["cy"], convergence=v["convergence"], curl=v["curl"],
                                        falloff=v["falloff"], cx_amt=v["cx_amt"], cy_amt=v["cy_amt"],
                                        convergence_amt=v["convergence_amt"], curl_amt=v["curl_amt"])}
    elif m == "f_quasi":
        import quasi_mirror as mir

        def render(v):
            tex, vec, _ = mir.render(n, n, bands=v["bands"], gain=v["gain"], zoom=v["zoom"], drift=v["drift"],
                                     density=v["density"], envelope=v["envelope"], angle=v["angle"])
            return {"tex": tex, "vec": vec}
    elif m == "f_tf_hatch":
        import tf_hatch_mirror as mir
        tens = make_tensor(np, n)

        def render(v):
            styled, raw = mir.chain(tens, angle_offset=v["angle_offset"], floor=v["structure_floor"],
                                    aux_mode="unsigned_nearest", length=v["reach"], grain=v["grain"],
                                    contrast=v["contrast"], line=v["line_hard"],
                                    fill=float(mir.fill_from_density(v["density"])), coh_floor=v["coh_floor"], seed=0)
            return {"styled": styled, "raw": raw}
    elif m == "f_vf_ch":
        import vf_ch_mirror as mir
        src, _ = make_fixtures(np, n)
        A = make_fixtures(np, n)[1]
        B = A.copy()
        B[..., 0], B[..., 1] = (1.0 - A[..., 0]).astype(F), (1.0 - A[..., 1]).astype(F)   # B flows the other way

        def render(v):
            p = mir.Params(dt=v["dt"], iface=v["iface"] * n / 256.0, coarsen=v["coarsen"], inject=v["inject"],
                           thresh=v["thresh"], mix_pct=v["mix_pct"], pull=v["pull"], fill=v["fill"], blend=0.0,
                           taps=float(int(round(v["taps"]))))
            state = mir.seed(n, p)
            for _ in range(CH_FRAMES):
                state = mir.step(state, A, B, src, p)
            o0, o1 = mir.outputs(state, A, B, p, (n, n))
            return {"out0": o0, "out1": o1}
    else:
        raise KeyError(m)
    return render


# ----------------------------------------------------------------------------------------- metrics

def features(np, img, ch):
    """Per channel: None if flat, else (radial spectrum, gradient-magnitude histogram), both normalized to sum 1,
    on the z-scored (mean 0, std 1) channel."""
    feats = []
    h, w = img.shape[:2]
    win = np.outer(np.hanning(h), np.hanning(w))
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.rfftfreq(w)[None, :]
    rb = np.minimum((np.sqrt(fx * fx + fy * fy) / 0.5 * 12).astype(int), 11)
    for c in ch:
        a = np.asarray(img[..., c], np.float64)
        sd = a.std()
        if not np.isfinite(sd) or sd < 1e-6:
            feats.append(None)
            continue
        z = (a - a.mean()) / sd
        pw = np.abs(np.fft.rfft2((z - z.mean()) * win)) ** 2
        pw[0, 0] = 0.0
        spec = np.bincount(rb.ravel(), weights=pw.ravel(), minlength=12)
        spec = spec / max(spec.sum(), 1e-30)
        gy, gx = np.gradient(z)
        gm = np.clip(np.sqrt(gx * gx + gy * gy), 0, 3)
        hist = np.histogram(gm, bins=12, range=(0, 3))[0].astype(np.float64)
        feats.append((spec, hist / hist.sum()))
    return feats


def dist(fa, fb):
    d = []
    for a, b in zip(fa, fb):
        if a is None and b is None:
            d.append(0.0)
        elif a is None or b is None:
            d.append(1.0)
        else:
            d.append(0.5 * (0.5 * abs(a[0] - b[0]).sum() + 0.5 * abs(a[1] - b[1]).sum()))
    return sum(d) / len(d)


def score_sweep(np, outs_by_point, outlets):
    """outs_by_point: list over sweep points of {outlet: array}. Returns {outlet: (change, structure)}."""
    res = {}
    k = len(outs_by_point)
    for o, ch in outlets.items():
        imgs = [np.asarray(p[o], np.float64)[..., ch] for p in outs_by_point]
        feats = [features(np, p[o], ch) for p in outs_by_point]
        chg, st, cnt = 0.0, 0.0, 0
        for i in range(k):
            for j in range(i + 1, k):
                chg += float(np.mean(np.abs(imgs[i] - imgs[j])))
                st += dist(feats[i], feats[j])
                cnt += 1
        res[o] = (chg / max(cnt, 1), st / max(cnt, 1))
    return res


def run(only=None, out_path=None):
    import numpy as np
    inv = load_inventory()
    t00 = time.time()
    results = {"_meta": {"by": "sweep.py (Claude), run requested by Matt", "date": time.strftime("%Y-%m-%d"),
                         "P": P, "CTX": CTX, "ctx_seed": CTX_SEED, "dead_below": DEAD, "inferred": "see sweep.py docstring"},
               "no_mirror": NO_MIRROR}
    roles = json.load(open(os.path.join(HERE, "roles.json")))
    for mi, (m, (_, names, skipped)) in enumerate(MODULES.items()):
        if only and m not in only:
            continue
        t0 = time.time()
        render = build_renderers(np, m)
        outlets = OUTLETS[m]
        spec = inv[m]
        rng = np.random.default_rng(CTX_SEED + mi)
        contexts = [{nm: spec[nm]["default"] for nm in names}]
        for _ in range(CTX):
            c = {}
            for nm in names:
                x = rng.uniform(float(spec[nm]["min"]), float(spec[nm]["max"]))
                c[nm] = int(round(x)) if spec[nm]["type"] == "int" else x
            contexts.append(c)
        mres = {}
        for nm in names:
            pts = points(spec[nm])
            per_ctx = []
            for ctx in contexts:
                outs = []
                for x in pts:
                    v = dict(ctx)
                    v[nm] = x
                    outs.append(render(v))
                per_ctx.append(score_sweep(np, outs, outlets))
            chg = [max(c[o][0] for o in outlets) for c in per_ctx]
            st = [max(c[o][1] for o in outlets) for c in per_ctx]
            ms = lambda a: (float(np.mean(a)), float(np.std(a)))   # noqa: E731
            r = roles.get(m, {}).get(nm, {})
            mres[nm] = {
                "role_j1": r.get("role"), "typed": bool(r.get("typed")), "points": pts,
                "change_default": chg[0], "structure_default": st[0],
                "change_ctx_mean": ms(chg)[0], "change_ctx_std": ms(chg)[1],
                "structure_ctx_mean": ms(st)[0], "structure_ctx_std": ms(st)[1],
                "interaction_change": ms(chg)[1] / max(ms(chg)[0], 1e-3),
                "interaction_structure": ms(st)[1] / max(ms(st)[0], 1e-3),
                "dead": max(chg) < DEAD,
                "per_outlet_default": {o: {"change": per_ctx[0][o][0], "structure": per_ctx[0][o][1]} for o in outlets},
            }
        results[m] = {"params": mres, "skipped": skipped, "seconds": time.time() - t0}
        print(f"\n{m}  ({time.time() - t0:.1f}s)")
        print(f"  {'param':<17}{'J1':<10}{'typed':<6}{'change':>8}{'struct':>8}{'int.chg':>9}{'int.str':>9}")
        for nm, r in mres.items():
            print(f"  {nm:<17}{str(r['role_j1']):<10}{'y' if r['typed'] else '':<6}{r['change_ctx_mean']:>8.4f}"
                  f"{r['structure_ctx_mean']:>8.3f}{r['interaction_change']:>9.2f}{r['interaction_structure']:>9.2f}"
                  + ("  DEAD" if r["dead"] else ""))
    out_path = out_path or os.path.join(HERE, "sweep_results.json")
    json.dump(results, open(out_path, "w"), indent=1)
    print(f"\nwrote {out_path}  (total {time.time() - t00:.1f}s)")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--plan", action="store_true", help="print the run count and exit (runs nothing)")
    ap.add_argument("--run", action="store_true", help="run the sweep (needs Matt's go)")
    ap.add_argument("--only", help="comma-separated module names")
    ap.add_argument("--out", help="results path (default sweep_results.json here)")
    a = ap.parse_args()
    only = set(a.only.split(",")) if a.only else None
    if a.run:
        run(only, a.out)
    else:
        plan(only)


if __name__ == "__main__":
    main()
