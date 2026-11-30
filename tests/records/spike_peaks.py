#!/usr/bin/env python3
"""NumPy tier of ideas/f_peaks_spike.md: can local maxima / minima of a scalar field be read out as objects?

    uv run --no-project --with numpy python3 tests/records/spike_peaks.py

Offline, CPU, float32 detectors on float64-or-float32 states. No Max, no bench, no API calls.
Sources
  vf_ch   phi states from tests/modules/vf_ch/vf_ch_mirror.py (module defaults except where named), read as
          the module's outlet 0: w = clamp((phi + 1) / 2, 0, 1). Configs: D1 droplets (fill -0.55, coarsen
          0.3), D2 droplets (fill -0.4, coarsen 0.6), LAB labyrinth (fill 0, coarsen 0.6), STIR droplets in a
          synthetic steady cellular flow (A and B counter-rotating; synthetic, not a real f_vf_fluid pair).
  cgl     f_cgl states from tests/records/spike_defects.py (scratch/experiments/defects_spike/states_*.npy
          if present, else regenerated), read as the Amplitude view a01 = clamp(|A| exp(dt/2), 0, 1).
          Stepwise runs (last 150 steps) are regenerated for DT and STAB, seed 1.
Reference object count (independent of any detector): periodic 4-connected components of the superlevel
set {g > level} (g = f for maxima, -f for minima), one peak per component, swept over levels.
Detectors: A = strict 3x3 max, half-open tie rule (strict against W, NW, N, NE; >= against E, SE, S, SW),
plus prominence p (value minus the largest of its 8 neighbors >= p; p > 0 makes ties impossible);
B = periodic Gaussian blur (sigma texels) then A. Candidate C (distance to edge) is NOT run.
Scoring per state, per level: matched = components holding >= 1 detected peak; missed = components with
none; extra = peaks beyond the first in a component; invented = peaks outside every component (g <= level);
merged = sum over components of max(0, s - k), s = components of the next higher level inside it, k = peaks
inside it (the reference sees more objects at a finer level than the detector gives).
precision = matched / detected, recall = matched / reference.
Outputs: scratch/experiments/peaks_spike/summary.json (gitignored).
"""
import json, os, sys, time
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
for base in ("tests/lib", "tests/modules/vf_ch", "tests/modules/fluid", "tests/modules/cgl", "tests/records"):
    sys.path.insert(0, os.path.join(ROOT, base))
import vf_ch_mirror as im          # noqa: E402
import cgl_mirror as CM            # noqa: E402
import spike_defects as sd         # noqa: E402  (blobs(), w_ref(), the integrator, constants)
from gpu_sim import F32            # noqa: E402

OUT = os.path.join(ROOT, "scratch", "experiments", "peaks_spike")
N = 256
BEFORE = ((-1, -1), (-1, 0), (-1, 1), (0, -1))
AFTER = ((0, 1), (1, -1), (1, 0), (1, 1))
P_A = (0.0, 1e-6, 1e-5, 1e-4, 3e-4, 1e-3, 3e-3, 1e-2)
SIGMAS = (1.0, 2.0, 3.0, 4.0, 6.0)
P_B = (0.0, 1e-5, 1e-4, 1e-3)
DETS = [("A", 0.0, p) for p in P_A] + [("B", s, p) for s in SIGMAS for p in P_B]
LEVELS = {"vf_ch": (0.5, 0.75, 0.9), "cgl_max": (0.5, 0.8, 0.95), "cgl_min": (0.1, 0.2, 0.4)}


def sh(a, dy, dx):
    return np.roll(np.roll(a, -dy, 0), -dx, 1)


# ---------------------------------------------------------------- detectors
def peaks(f, p=0.0):
    """Boolean mask of maxima of f (float32). Half-open tie rule, then prominence over all 8 neighbors."""
    ok = np.ones(f.shape, bool)
    mx = None
    for dy, dx in BEFORE:
        n = sh(f, dy, dx)
        ok &= f > n
        mx = n if mx is None else np.maximum(mx, n)
    for dy, dx in AFTER:
        n = sh(f, dy, dx)
        ok &= f >= n
        mx = np.maximum(mx, n)
    if p > 0:
        ok &= (f - mx) >= F32(p)
    return ok


def blur(f, sigma):
    ky = np.fft.fftfreq(f.shape[0])[:, None]
    kx = np.fft.fftfreq(f.shape[1])[None, :]
    g = np.exp(-2.0 * (np.pi * sigma) ** 2 * (kx * kx + ky * ky))
    return np.fft.ifft2(np.fft.fft2(f.astype(np.float64)) * g).real.astype(F32)


def detect(f, kind, sigma, p, sign=+1):
    g = f if sign > 0 else -f
    if kind == "B":
        g = blur(g, sigma)
    return peaks(g.astype(F32), p)


# ---------------------------------------------------------------- reference
def label(mask):
    """Periodic 4-connected component labels (min pixel index as label, -1 off the mask)."""
    h, w = mask.shape
    big = h * w
    lab = np.where(mask, np.arange(big).reshape(h, w), big)
    while True:
        new = lab
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            new = np.minimum(new, np.where(sh(mask, dy, dx), sh(lab, dy, dx), big))
        new = np.where(mask, new, big)
        flat = new.ravel()
        jump = np.where(mask, flat[np.minimum(new, big - 1)], big)      # pointer jumping
        new = np.minimum(new, jump)
        if np.array_equal(new, lab):
            break
        lab = new
    return np.where(mask, lab, -1)


def n_comp(g, level):
    lab = label(g > level)
    return len(np.unique(lab[lab >= 0]))


def score(g, pk, levels, labs):
    """g: oriented field; pk: peak mask; labs: {level: labels}. Returns per-level dict."""
    out = {}
    lv = list(levels)
    for i, L in enumerate(lv):
        lab = labs[L]
        roots = np.unique(lab[lab >= 0])
        pv = pk & (g > L)
        in_labs = lab[pv]
        matched = len(np.unique(in_labs))
        n_det = int(pk.sum())
        r = {"ref": int(len(roots)), "det": n_det, "matched": int(matched),
             "missed": int(len(roots) - matched), "extra": int(pv.sum() - matched),
             "invented": int(n_det - pv.sum()), "merged": 0}
        if i + 1 < len(lv) and len(roots):
            lab2 = labs[lv[i + 1]]
            roots2 = np.unique(lab2[lab2 >= 0])
            if len(roots2):
                ys, xs = np.divmod(roots2, lab2.shape[1])
                par = lab[ys, xs]
                par = par[par >= 0]
                s = dict(zip(*np.unique(par, return_counts=True)))
                k = dict(zip(*np.unique(in_labs, return_counts=True))) if len(in_labs) else {}
                r["merged"] = int(sum(max(0, s[c] - k.get(c, 0)) for c in s if k.get(c, 0) >= 1))
        out[L] = r
    return out


def add(a, b):
    for L, r in b.items():
        t = a.setdefault(L, {k: 0 for k in r})
        for k, v in r.items():
            t[k] += v


def pr(r):
    p = r["matched"] / r["det"] if r["det"] else 1.0
    c = r["matched"] / r["ref"] if r["ref"] else 1.0
    f1 = 2 * p * c / (p + c) if p + c else 0.0
    return p, c, f1


# ---------------------------------------------------------------- sources
def stir_fields(n=64, amp=0.3):
    y, x = np.meshgrid((np.arange(n) + 0.5) / n, (np.arange(n) + 0.5) / n, indexing="ij")
    def cell(a, k):
        ux = a * np.sin(2 * np.pi * k * x) * np.cos(2 * np.pi * k * y)
        uy = -a * np.cos(2 * np.pi * k * x) * np.sin(2 * np.pi * k * y)
        t = np.zeros((n, n, 4), F32)
        t[..., 0] = 0.5 + 0.5 * ux
        t[..., 1] = 0.5 + 0.5 * uy
        t[..., 2] = 0.5
        t[..., 3] = 1.0
        return t
    return cell(amp, 1), cell(-amp, 2)


CH_CFG = {"D1": dict(fill=-0.55, coarsen=0.3), "D2": dict(fill=-0.4, coarsen=0.6),
          "LAB": dict(fill=0.0, coarsen=0.6), "STIR": dict(fill=-0.4, coarsen=0.3),
          # many small droplets (early frames, before coarsening merges them): the statistics D1 and D2 lack
          "E1": dict(fill=-0.55, coarsen=0.3, sample=(40, 50, 60, 80, 100), stepwise=(40, 190)),
          "E2": dict(fill=-0.4, coarsen=0.3, sample=(40, 50, 60, 80, 100), stepwise=(40, 190))}
CH_SAMPLE = (100, 200, 300, 400, 600)
CH_STEPWISE = (450, 600)          # last 150 steps


def run_ch(name, seed=3):
    cfg = CH_CFG[name]
    p = im.Params(fill=cfg["fill"], coarsen=cfg["coarsen"], dt=0.01, pull=0.3)
    A = B = None
    if name == "STIR":
        A, B = stir_fields()
    s = im.seed(N, p, salt=seed)
    samples, steps = {}, []
    sample = cfg.get("sample", CH_SAMPLE)
    lo, hi = cfg.get("stepwise", CH_STEPWISE)
    for t in range(1, hi + 1):
        s = im.step(s, A, B, None, p)
        if t in sample:
            samples[t] = s[..., 0].copy()
        if t > lo:
            steps.append(s[..., 0].copy())
    return samples, steps


def w_of(phi, clip=True):
    w = (phi.astype(F32) + F32(1.0)) * F32(0.5)
    return np.clip(w, 0, 1).astype(F32) if clip else w.astype(F32)


def cgl_states(regime):
    f = os.path.join(ROOT, "scratch", "experiments", "defects_spike", f"states_{regime}.npy")
    if os.path.exists(f):
        return list(np.load(f))
    out = []
    for seed in sd.SEEDS:
        out += sd.run(regime, seed)[0]
    return out


def a01(A, clip=True):
    t = CM.from_complex(A)
    g = F32(np.exp(0.5 * sd.DT))
    amp = np.sqrt((t[..., 0] * g) ** 2 + (t[..., 1] * g) ** 2).astype(F32)
    return np.clip(amp, 0, 1).astype(F32) if clip else amp


def cgl_stepwise(regime, seed=1):
    c1, c3, ic = sd.REGIMES[regime]
    step = sd.sp.make_stepper(c1, c3, sd.DT, N, sd.L)
    A = sd.start(seed, N, ic)
    first = int(round(sd.STEPWISE_FROM / sd.DT))
    total = int(round(sd.T / sd.DT))
    out = []
    for s in range(1, total + 1):
        A = step(A)
        if s > first:
            out.append(A.copy())
    return out


# ---------------------------------------------------------------- analyses
def sweep(fields, sign, levels, dets=DETS):
    """Pooled per-detector, per-level scores over a list of float32 fields."""
    pool = {d: {} for d in dets}
    for f in fields:
        g = (f if sign > 0 else -f).astype(F32)
        gl = {(-L if sign < 0 else L): None for L in levels}
        lv = sorted(gl)
        labs = {L: label(g > L) for L in lv}
        for d in dets:
            pk = detect(f, d[0], d[1], d[2], sign)
            add(pool[d], score(g, pk, lv, labs))
    return pool


def table(pool, title, mid=None):
    print(f"\n-- {title}")
    print("   det        level  ref  det matched missed extra invented merged   prec  rec   F1")
    for d, per in pool.items():
        lv = sorted(per)
        for L in lv:
            r = per[L]
            p, c, f1 = pr(r)
            tag = f"{d[0]}(s{d[1]:g},p{d[2]:g})" if d[0] == "B" else f"A(p{d[2]:g})"
            print(f"   {tag:<14}{L:>6.2f} {r['ref']:>5}{r['det']:>5}{r['matched']:>6}{r['missed']:>7}"
                  f"{r['extra']:>6}{r['invented']:>8}{r['merged']:>7}  {p:5.3f} {c:5.3f} {f1:5.3f}")


def best(pool, kind, level):
    """Detector of this kind with the best F1 at `level` (key in each per-level dict)."""
    bs = None
    for d, per in pool.items():
        if d[0] != kind:
            continue
        p, c, f1 = pr(per[level])
        if bs is None or f1 > bs[0]:
            bs = (f1, d, p, c)
    return bs


def flat_test(phi_list):
    """Hypothesis: phi is nearly flat inside droplets. Interior = w > 0.9 (phi > 0.8)."""
    res = {"n": 0, "interior": 0, "tied": 0, "at1": 0, "std_in": [], "bare_in": 0, "bare_all": 0,
           "bare_all_unclipped": 0, "bare_in_unclipped": 0, "distinct": [], "max_phi": 0.0}
    for phi in phi_list:
        w = w_of(phi)
        wu = w_of(phi, clip=False)
        inner = w > F32(0.9)
        res["n"] += 1
        res["interior"] += int(inner.sum())
        res["max_phi"] = max(res["max_phi"], float(phi.max()))
        res["at1"] += int((w == F32(1.0)).sum())
        tie = np.zeros(w.shape, bool)
        for dy, dx in BEFORE + AFTER:
            tie |= sh(w, dy, dx) == w
        res["tied"] += int((tie & inner).sum())
        if inner.any():
            res["std_in"].append(float(phi[inner].std()))
            res["distinct"].append(int(len(np.unique(w[inner]))))
        pk = peaks(w, 0.0)
        res["bare_all"] += int(pk.sum())
        res["bare_in"] += int((pk & inner).sum())
        pku = peaks(wu, 0.0)
        res["bare_all_unclipped"] += int(pku.sum())
        res["bare_in_unclipped"] += int((pku & (wu > F32(0.9))).sum())
    return res


def stability(fields, sign, level, dets, labels):
    """Per-step count changes: detectors vs the reference component count at `level`."""
    g = [(f if sign > 0 else -f).astype(F32) for f in fields]
    lev = -level if sign < 0 else level
    ref = np.array([n_comp(x, lev) for x in g])
    out = {"ref_changed": int((np.diff(ref) != 0).sum()), "of": int(len(ref) - 1),
           "ref_mean": float(ref.mean())}
    for lbl, d in zip(labels, dets):
        c = np.array([int(detect(f, d[0], d[1], d[2], sign).sum()) for f in fields])
        ch = np.diff(c) != 0
        rc = np.diff(ref) != 0
        out[lbl] = {"det": d, "mean": float(c.mean()), "changed": int(ch.sum()),
                    "changed_ref_static": int((ch & ~rc).sum()),
                    "mean_abs_step": float(np.abs(np.diff(c)).mean())}
    return out


def render_check(phi_or_f, dets, sign, scale=4):
    """Detectors on a bilinearly upsampled (periodic) field vs the solver grid. Returns counts and the share
    of solver peaks that have a render peak within 1.5 solver texels (and vice versa)."""
    t = np.zeros(phi_or_f.shape + (4,), F32)
    t[..., 0] = phi_or_f
    up = CM.upsample_periodic(t, N * scale, N * scale)[..., 0].astype(F32)
    res = {}
    for d in dets:
        s_pk = np.argwhere(detect(phi_or_f, d[0], d[1], d[2], sign))
        pr_ = d[2]
        variants = {"same_p": (d[1] * scale, pr_), "p_over_scale2": (d[1] * scale, pr_ / scale ** 2)}
        for vn, (sig, p) in variants.items():
            if vn == "p_over_scale2" and pr_ == 0:
                continue
            r_pk = np.argwhere(detect(up, d[0], sig, p, sign))
            rs = (r_pk + 0.5) / scale - 0.5
            m = 0
            if len(s_pk) and len(rs):
                dy = np.abs(s_pk[:, None, 0] - rs[None, :, 0]); dy = np.minimum(dy, N - dy)
                dx = np.abs(s_pk[:, None, 1] - rs[None, :, 1]); dx = np.minimum(dx, N - dx)
                near = (dy < 1.5) & (dx < 1.5)
                m = int(near.any(1).sum())
                m_r = int(near.any(0).sum())
            else:
                m_r = 0
            res[f"{d[0]}(s{d[1]:g},p{d[2]:g}) {vn}"] = {"solver": len(s_pk), "render": len(r_pk),
                                                       "solver_matched": m, "render_matched": m_r}
    return res


def main():
    t0 = time.time()
    os.makedirs(OUT, exist_ok=True)
    R = {}

    # ---------------- f_vf_ch
    ch_states, ch_steps = {}, {}
    for name in CH_CFG:
        ts = time.time()
        ch_states[name], ch_steps[name] = run_ch(name)
        print(f"vf_ch {name}: {time.time() - ts:.0f} s, max phi {max(s.max() for s in ch_states[name].values()):.4f}",
              flush=True)

    print("\n===== Q2 hypothesis: is phi nearly flat inside droplets? (interior = w > 0.9) =====")
    R["flat"] = {}
    for name in CH_CFG:
        r = flat_test(list(ch_states[name].values()))
        R["flat"][name] = r
        print(f" {name}: interior texels {r['interior']}, std of phi inside {np.mean(r['std_in']):.2e}, "
              f"distinct w values inside per state {np.mean(r['distinct']):.0f}, tied-with-a-neighbor "
              f"{100 * r['tied'] / max(r['interior'], 1):.1f}%, w == 1 exactly (clamped) "
              f"{100 * r['at1'] / max(r['interior'], 1):.1f}% of interior, max phi {r['max_phi']:.4f}")
        print(f"     bare half-open maxima of w (clamped outlet): {r['bare_all']} total, {r['bare_in']} inside interior "
              f"(over {r['n']} states); unclamped (phi+1)/2: {r['bare_all_unclipped']} total, "
              f"{r['bare_in_unclipped']} inside")

    # Q1/Q3: detector sweeps on pooled samples
    for name in CH_CFG:
        fields = [w_of(s) for s in ch_states[name].values()]
        for sign, nm in ((+1, "max"), (-1, "min")):
            lv = LEVELS["vf_ch"]
            pool = sweep(fields, sign, lv)
            R[f"ch_{name}_{nm}"] = {f"{d}": {str(L): v for L, v in per.items()} for d, per in pool.items()}
            if nm == "max" or name in ("LAB", "E2"):
                table(pool, f"vf_ch {name}, {nm}ima of w, pooled over {len(fields)} states "
                            f"(levels are g = {'w' if sign > 0 else '-w'} > level; min levels printed negative)")
            R[f"_pool_ch_{name}_{nm}"] = pool

    # Q4 stepwise: choose detectors from the sweep of STIR and D2 at the middle level
    print("\n===== Q4 count stability per step (last 150 steps) =====")
    R["stability_ch"] = {}
    for name in ("D1", "D2", "LAB", "STIR", "E1", "E2"):
        pool = R[f"_pool_ch_{name}_max"]
        lvl = 0.75
        bA, bB = best(pool, "A", lvl), best(pool, "B", lvl)
        dets = [("A", 0.0, 0.0), bA[1], bB[1]]
        fields = [w_of(s) for s in ch_steps[name]]
        st = stability(fields, +1, lvl, dets, ["bare", "bestA", "bestB"])
        R["stability_ch"][name] = st
        print(f" {name}: ref (components of w > {lvl}) mean {st['ref_mean']:.1f}, changes on {st['ref_changed']} of {st['of']} steps")
        for k in ("bare", "bestA", "bestB"):
            e = st[k]
            print(f"    {k:<6}{str(e['det']):<22} mean count {e['mean']:8.1f}, changes {e['changed']:>3} of {st['of']} steps, "
                  f"{e['changed_ref_static']:>3} while the reference holds still ({100 * e['changed_ref_static'] / st['of']:.0f}%), "
                  f"mean |step| {e['mean_abs_step']:.2f}")

    # Q5 render size
    print("\n===== Q5 render size (bilinear upsample x4 to 1024) on D2 and LAB final state =====")
    R["render_ch"] = {}
    for name in ("D2", "E2"):
        pool = R[f"_pool_ch_{name}_max"]
        bA, bB = best(pool, "A", 0.75), best(pool, "B", 0.75)
        w = w_of(list(ch_states[name].values())[-1])
        res = render_check(w, [("A", 0.0, 0.0), bA[1], bB[1]], +1)
        R["render_ch"][name] = res
        for k, v in res.items():
            print(f" {name} {k:<34} solver {v['solver']:>5}  render {v['render']:>6}  "
                  f"solver peaks found at render {v['solver_matched']:>5}  render peaks near a solver peak {v['render_matched']:>6}")

    # ---------------- f_cgl
    print("\n===== f_cgl Amplitude view =====")
    R["cgl"] = {}
    for regime in ("PT", "DT", "STAB", "FRZ"):
        states = cgl_states(regime)
        fenc = [a01(A) for A in states]
        fraw = [a01(A, clip=False) for A in states]
        clamped = float(np.mean([(f >= 1.0).mean() for f in fenc]))
        defects = [int(sum(sd.count_pm(sd.w_ref(A)[0]))) for A in states]
        rec = {"clamped_share": clamped, "defects": defects, "raw_max": float(max(f.max() for f in fraw)),
               "raw_min": float(min(f.min() for f in fraw))}
        print(f"\n### {regime}: {len(states)} states, share of texels clamped at 1: {100 * clamped:.1f}%, "
              f"raw |A|e^(dt/2) range {rec['raw_min']:.3f} to {rec['raw_max']:.3f}, defects per state {defects}")
        # maxima: encoded vs raw
        for tag, fl in (("encoded (clamped)", fenc), ("raw (unclamped)", fraw)):
            pool = sweep(fl, +1, LEVELS["cgl_max"], dets=[("A", 0.0, 0.0), ("A", 0.0, 1e-4), ("A", 0.0, 1e-3),
                                                           ("B", 2.0, 0.0), ("B", 3.0, 1e-4)])
            table(pool, f"cgl {regime} MAXIMA of amplitude, {tag}")
            rec[f"max_{tag.split()[0]}"] = {f"{d}": {str(L): v for L, v in per.items()} for d, per in pool.items()}
        # minima vs defect cores
        pool = sweep(fenc, -1, LEVELS["cgl_min"], dets=[("A", 0.0, 0.0), ("A", 0.0, 1e-4), ("A", 0.0, 1e-3),
                                                         ("B", 1.0, 0.0), ("B", 2.0, 0.0)])
        table(pool, f"cgl {regime} MINIMA of amplitude (levels printed negative = sublevel -tau)")
        rec["min"] = {f"{d}": {str(L): v for L, v in per.items()} for d, per in pool.items()}
        # minima count vs cores and vs spike_defects.blobs()
        cores, mins, bl = 0, 0, {}
        for A, f in zip(states, fenc):
            wr = sd.w_ref(A)[0]
            cores += int((wr != 0).sum())
            mins += int(detect(f, "A", 0.0, 0.0, -1).sum())
            for tau in (0.1, 0.2, 0.4):
                b = sd.blobs(A, tau, wr)
                bl[tau] = bl.get(tau, 0) + b[0]
        rec["cores_vs_minima"] = {"core_plaquettes": cores, "bare_minima": mins, "blobs_by_tau": bl}
        print(f" cores (winding != 0 plaquettes) {cores}; bare half-open minima of the encoded amplitude {mins}; "
              f"sd.blobs |A| < tau: {bl}")
        R["cgl"][regime] = rec

    print("\n===== Q4 stepwise, f_cgl (DT, STAB seed 1, last 150 steps) =====")
    R["stability_cgl"] = {}
    for regime in ("DT", "STAB"):
        ts = time.time()
        seq = cgl_stepwise(regime)
        fenc = [a01(A) for A in seq]
        dets = [("A", 0.0, 0.0), ("A", 0.0, 1e-4), ("B", 1.0, 0.0), ("B", 2.0, 0.0)]
        st = stability(fenc, -1, 0.2, dets, ["bare", "A1e-4", "B1", "B2"])
        R["stability_cgl"][regime] = st
        cores = np.array([int(sum(sd.count_pm(sd.w_ref(A)[0]))) for A in seq])
        print(f" {regime} ({time.time() - ts:.0f} s): minima, reference = components of |A| < 0.2: mean {st['ref_mean']:.1f}, "
              f"changes on {st['ref_changed']} of {st['of']} steps; defect cores change on {int((np.diff(cores) != 0).sum())} steps")
        for k in ("bare", "A1e-4", "B1", "B2"):
            e = st[k]
            print(f"    {k:<6}{str(e['det']):<22} mean {e['mean']:7.1f}, changes {e['changed']:>3}, while ref static "
                  f"{e['changed_ref_static']:>3}, mean |step| {e['mean_abs_step']:.2f}")
        # maxima chatter
        stmax = stability(fenc, +1, 0.8, [("A", 0.0, 0.0), ("A", 0.0, 1e-3)], ["bare", "A1e-3"])
        R["stability_cgl"][regime + "_max"] = stmax
        print(f"    maxima (ref components of a01 > 0.8: mean {stmax['ref_mean']:.1f}): bare mean {stmax['bare']['mean']:.1f} "
              f"changes {stmax['bare']['changed']}; A(p 1e-3) mean {stmax['A1e-3']['mean']:.1f} changes {stmax['A1e-3']['changed']}")

    print("\n===== Q5 render size, f_cgl DT final state =====")
    A = cgl_states("DT")[-1]
    f = a01(A)
    R["render_cgl"] = render_check(f, [("A", 0.0, 0.0), ("A", 0.0, 1e-4), ("B", 1.0, 0.0)], -1)
    for k, v in R["render_cgl"].items():
        print(f" minima {k:<34} solver {v['solver']:>5}  render {v['render']:>6}  solver found {v['solver_matched']:>5} "
              f" render near solver {v['render_matched']:>6}")

    out = {k: v for k, v in R.items() if not k.startswith("_pool")}
    with open(os.path.join(OUT, "summary.json"), "w") as fh:
        json.dump(out, fh, indent=1, default=str)
    print(f"\ntotal {time.time() - t0:.0f} s")


if __name__ == "__main__":
    sys.exit(main())
