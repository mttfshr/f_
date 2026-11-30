"""
bench_particles_composite.py -- tier 2 (codebox bench) for the f_particles COMPOSITE stage src/f_particles/codebox_composite.gen, in particular the Size dilation
(a max filter over a disk of `size` capture pixels; Matt, 2026-11-29: "composite dilation, crisp"). Written 2026-11-29 (Claude, offline); the first run is the one in tasks.md.
Needs Max with tests/bench/bench.maxpat open and Matt's go.

Inputs: inlet 1 = a black source (640 x 640), inlet 2 = a synthetic 1024 x 1024 float32 capture (sparse dots of known counts), inlet 3 = a nonzero field (so the guard says present);
the pass runs at 640 x 640. A matrix row is the pix's norm.y row (no flips). The composite reads the capture at (u, 1 - v) (the capture is vertically flipped against a pix).
Rows:
  size_mirror   the layer (second outlet) against a NumPy mirror of the dilation at size 0 to 4 (the hardware's 8-bit bilinear weights make a sparse capture agree only to
                about 1e-2, so the maximum is a record with that tolerance and the mean is held tight)
  geometry      one dot of count 1000 grows to a disk of the right radius: the lit pixel count at size 0..4 against the disk area (in capture pixels, seen at 640 px)
  no_wrap       a dot at the capture's corner does not appear at the opposite corner (clamp, not wrap)
  amp_equal     the amplified source at reps 1 equals the shipped codebox (the cost method)
  cost          ms per pass at 1920 x 1080 at size 0, 1, 2, 3, 4, from the slope against `reps`
Run:  tests/bench.sh -q tests/modules/particles/bench_particles_composite.py        (notes are in the log; -q hides them)
"""
GROUP = "regression"
ORDER = 187

import re
import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import check, note, run

F32 = np.float32
CODE = (_paths.REPO / "src" / "f_particles" / "codebox_composite.gen").read_text()
N = 640
CAP = 1024
K_DENS = 0.0625
K = 8
REPS = (4, 8, 16, 32, 64, 128, 256)
MAX_ROW_POINTS = 4


def pinned(size, gain=1.0, expo=0.7, mix=100.0, bypass=0.0, hardness=1.0, thresh=0.0, capw=CAP, caph=CAP):
    return {"gain": gain, "expo": expo, "mix_pct": mix, "size": float(size), "hardness": float(hardness), "thresh": float(thresh), "capw": float(capw), "caph": float(caph), "bypass_gate": bypass}


def capture_dots(seed=2):
    rng = np.random.default_rng(seed)
    c = np.zeros((CAP, CAP, 4), F32)
    ys, xs = rng.integers(40, CAP - 40, 150), rng.integers(40, CAP - 40, 150)
    c[ys, xs, 0] = rng.uniform(1, 50, 150).astype(F32)
    c[..., 3] = 1
    return c


def field(w=N, h=None):
    f = np.zeros((w if h is None else h, w, 4), F32)
    f[..., 0], f[..., 1], f[..., 3] = 0.6, 0.5, 1
    return f


def source(w=N, h=None):
    s = np.zeros((w if h is None else h, w, 4), F32)
    s[..., 3] = 1
    return s


def bilinear_clamp(img, cu, cv):
    h, w = img.shape
    fx, fy = cu * w - 0.5, cv * h - 0.5
    x0, y0 = np.floor(fx).astype(int), np.floor(fy).astype(int)
    tx, ty = fx - x0, fy - y0
    def at(x, y):
        return img[np.clip(y, 0, h - 1), np.clip(x, 0, w - 1)]
    return (at(x0, y0) * (1 - tx) + at(x0 + 1, y0) * tx) * (1 - ty) + (at(x0, y0 + 1) * (1 - tx) + at(x0 + 1, y0 + 1) * tx) * ty


def mirror_layer(cap_r, size, gain=1.0, expo=0.7, hardness=1.0, thresh=0.0):
    """The composite's layer when the render size EQUALS the capture size (every tap on a texel center): the dilation, the 1 - v read, the exposure curve and the black point."""
    h, w = cap_r.shape
    j, i = np.mgrid[0:h, 0:w]
    u, v = (i + 0.5) / w, (j + 0.5) / h
    rr = int(np.floor(size + 0.5))
    dmax = np.zeros((h, w))
    for oy in range(-rr, rr + 1):
        for ox in range(-rr, rr + 1):
            d2 = ox * ox + oy * oy
            if d2 <= rr * rr + 0.5:
                wt = max(1.0 - (1.0 - hardness) * d2 / ((rr + 0.5) ** 2), 0.0)
                dmax = np.maximum(dmax, wt * bilinear_clamp(cap_r.astype(np.float64), u + ox / w, (1.0 - v) + oy / h))
    d = dmax * gain * K_DENS * (w * h) / 1048576.0     # size-normalized density (capture area over 1024 x 1024)
    t = d / (1.0 + d)
    return np.clip((t ** expo - thresh) / (1.0 - thresh), 0.0, 1.0)


def bilinear_at_render(cap_r, n):
    """Size 0 layer if the GPU read the capture bilinearly at an n x n render (what a mirror predicts; the GPU minifies nearest-like instead)."""
    j, i = np.mgrid[0:n, 0:n]
    u, v = (i + 0.5) / n, (j + 0.5) / n
    d = bilinear_clamp(cap_r.astype(np.float64), u, 1.0 - v) * K_DENS
    t = d / (1.0 + d)
    return t ** 0.7


def run_one(code, cap, params, dim=(N, N), src=None, fld=None):
    out, r = bc.run_pass(code, [source(dim[0], dim[1]) if src is None else src, cap, field(dim[0], dim[1]) if fld is None else fld], dim=dim, params=params, timeout_ms=30000, all_outputs=True)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"pass failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def test_size_mirror():
    cap = capture_dots()
    for size in (0, 1, 2, 3, 4):
        out = run_one(CODE, cap, pinned(size), dim=(CAP, CAP))        # the render size EQUALS the capture size, so every tap lands on a texel center and the bilinear mirror applies
        got = out[1][..., 0].astype(np.float64)
        ref = mirror_layer(cap[..., 0], size)
        e = np.abs(got - ref)
        note(f"size {size}: layer max error / mean error / lit pixels (layer > 0.05)", f"{e.max():.2e} / {e.mean():.2e} / {int((got > 0.05).sum())} (mirror {int((ref > 0.05).sum())})")
        check(f"size {size}: layer against the mirror, mean abs error", float(e.mean()), 1e-3)
        check(f"size {size}: layer against the mirror, max abs error (render size = capture size)", float(e.max()), 2e-3)


def test_minified_capture_loses_dots():
    """RECORD (first run, tests/logs/20261129-203003-bench.log): rendering 1024 capture pixels into 640 output pixels, the GPU's sample() lit 54 pixels where a bilinear
    mirror predicts 239 for 150 single-pixel dots: under minification the read is nearest-like and single dots fall between the samples (jit-gen-codebox rule 9, minifying).
    A Size of 1 or more widens each dot past the sample spacing; at Size 0 and a render size under the capture size, sparse particles flicker."""
    cap = capture_dots()
    out = run_one(CODE, cap, pinned(0))
    got = (out[1][..., 0] > 0.05).sum()
    ref = (bilinear_at_render(cap[..., 0], N) > 0.05).sum()
    out1 = run_one(CODE, cap, pinned(1))
    got1 = (out1[1][..., 0] > 0.05).sum()
    note("lit pixels at 640 (capture 1024), 150 dots: size 0 GPU / bilinear mirror; size 1 GPU", f"{int(got)} / {int(ref)}; {int(got1)}")
    check("size 1 lights at least as many pixels as size 0 (it widens dots past the sample spacing)", 0.0 if got1 >= got else 1.0, 0.0)


def test_geometry():
    cap = np.zeros((CAP, CAP, 4), F32)
    cap[..., 3] = 1
    cap[512, 512, 0] = 1000.0
    areas = {}
    for size in (0, 1, 2, 3, 4):
        out = run_one(CODE, cap, pinned(size))
        got = out[1][..., 0]
        areas[size] = int((got > 0.5).sum())
    note("pixels above 0.5 at size 0..4 (640 x 640 render of one capture dot)", ", ".join(f"{k}: {v}" for k, v in areas.items()))
    check("a bigger Size lights more pixels (strictly increasing)", 0.0 if all(areas[k] < areas[k + 1] for k in range(4)) else 1.0, 0.0)
    # the disk area in capture pixels is about pi r^2 (+ the plain dot); at 640 / 1024 it is seen at 0.39 of that area
    for size in (2, 3, 4):
        want = (np.pi * (size + 0.5) ** 2) * (N / CAP) ** 2
        check(f"size {size}: lit area within 40% of a disk of radius {size} capture pixels", abs(areas[size] - want) / want, 0.4)


def test_no_wrap():
    cap = np.zeros((CAP, CAP, 4), F32)
    cap[..., 3] = 1
    cap[:6, :6, 0] = 2000.0                       # the capture's first rows are the TOP of the layer after the 1 - v read: the far corner is the opposite one
    out = run_one(CODE, cap, pinned(4))
    got = out[1][..., 0]
    check("the other three corners stay dark (the dot is at the bottom-left after the 1 - v read; clamp, not wrap)", float(max(got[-40:, -40:].max(), got[:40, -40:].max(), got[:40, :40].max())), 1e-3)
    check("the dot's own corner is lit (the test is not vacuous)", 0.0 if got[-40:, :40].max() > 0.5 else 1.0, 0.0)


def amplify(code):
    a, rest = code.split("// BEGIN dilate\n", 1)
    body, tail = rest.split("// END dilate\n", 1)
    a = a.replace("Param size(1.0);", "Param size(1.0);\nParam reps(1.0);")
    assert "Param reps" in a
    body = body.replace("inside * wgt * sample(in2, vec(uv.x + ox / capw, 1.0 - uv.y + oy / caph), boundmode=\"clamp\").x);",
                        "inside * wgt * sample(in2, vec(uv.x + ox / capw + shf, 1.0 - uv.y + oy / caph + shf), boundmode=\"clamp\").x);")
    assert "shf" in body
    loop = "for (r2 = 0; r2 < reps; r2 += 1) {\nshf = mod(r2, 3) * 0.37 / capw;\n" + body + "}\n"
    return a + loop + tail


def test_amplified_equals_shipped():
    cap = capture_dots()
    for size in (0, 2):
        a = run_one(CODE, cap, pinned(size))
        b = run_one(amplify(CODE), cap, {**pinned(size), "reps": 1.0})
        check(f"size {size}: amplified at reps 1 vs shipped, max |difference|", float(np.abs(a[1] - b[1]).max()), 1.2e-7)


def row_cost(code, size, dim):
    cap, pts = capture_dots(), []
    for reps in REPS:
        r = bc.measure(code, [np.zeros((dim[1], dim[0], 4), F32) + np.array([0, 0, 0, 1], F32), cap, np.zeros((dim[1], dim[0], 4), F32) + np.array([0.6, 0.5, 0, 1], F32)],
                       dim=dim, chain=K, params={**pinned(size), "reps": float(reps)})
        if r.get("gpu_bound"):
            pts.append((reps, r["ms_per_pass"]))
            if len(pts) >= MAX_ROW_POINTS:
                break
    if len(pts) < 2:
        return None, pts
    x = np.array([p[0] for p in pts], float)
    y = np.array([p[1] for p in pts], float)
    return float(np.polyfit(x, y, 1)[0]), pts


def test_cost_report():
    code = amplify(CODE)
    got = {}
    for size in (0, 1, 2, 3, 4):
        slope, pts = row_cost(code, size, (1920, 1080))
        got[size] = slope
        shown = f"{slope:.4f} ms per pass" if slope is not None else "NOT RESOLVED (never GPU bound up to reps 256)"
        note(f"composite pass at 1920x1080, size {size}", f"{shown}; points (reps, ms per pass) {[(r, round(m, 3)) for r, m in pts]}")
    check("the size 4 row resolved", int(got[4] is not None), 1)


def test_hardness_and_threshold_match_the_mirror():
    cap = capture_dots()
    for size, hard, thr in ((2, 1.0, 0.3), (3, 0.0, 0.0), (3, 0.5, 0.2), (4, 0.25, 0.5)):
        out = run_one(CODE, cap, pinned(size, hardness=hard, thresh=thr), dim=(CAP, CAP))
        got = out[1][..., 0].astype(np.float64)
        ref = mirror_layer(cap[..., 0], size, hardness=hard, thresh=thr)
        e = np.abs(got - ref)
        note(f"size {size} hardness {hard} thresh {thr}: max / mean error", f"{e.max():.2e} / {e.mean():.2e}")
        check(f"size {size} hardness {hard} thresh {thr}: mean abs error against the mirror", float(e.mean()), 1e-3)
        check(f"size {size} hardness {hard} thresh {thr}: max abs error (render size = capture size)", float(e.max()), 2e-3)


def test_threshold_removes_the_faint_and_keeps_the_strong():
    cap = np.zeros((CAP, CAP, 4), F32)
    cap[..., 3] = 1
    cap[298:303, 298:303, 0] = 1.0          # a faint 5 x 5 blob (a blob, not a dot, so the minified read cannot skip it): v = 1/16, layer about 0.18
    cap[698:703, 698:703, 0] = 2000.0       # a strong pile: layer about 1
    lo = run_one(CODE, cap, pinned(0, thresh=0.0))[1][..., 0]
    hi = run_one(CODE, cap, pinned(0, thresh=0.5))[1][..., 0]
    check("thresh 0: the faint dot is visible (max near it above 0.05)", 0.0 if lo[440:465, 175:200].max() > 0.05 else 1.0, 0.0)
    check("thresh 0.5: the faint dot is gone (max near it)", float(hi[440:465, 175:200].max()), 1e-3)
    check("thresh 0.5: the strong pile is still near 1 (min of the shortfall)", 0.0 if hi[190:215, 425:450].max() > 0.9 else 1.0, 0.0)


def test_hardness_softens_the_rim():
    cap = np.zeros((CAP, CAP, 4), F32)
    cap[..., 3] = 1
    cap[512, 512, 0] = 40.0          # v = 2.5, layer 0.79 at full weight; a soft rim weight below about 0.4 drops under 0.3 (a dot of 1000 saturates everywhere and hid the difference)
    hard = run_one(CODE, cap, pinned(4, hardness=1.0), dim=(CAP, CAP))[1][..., 0]
    soft = run_one(CODE, cap, pinned(4, hardness=0.0), dim=(CAP, CAP))[1][..., 0]
    check("a hard disk lights strictly more pixels above 0.6 than a soft one", 0.0 if (hard > 0.6).sum() > (soft > 0.6).sum() else 1.0, 0.0)
    note("pixels above 0.6: hard / soft", f"{int((hard > 0.6).sum())} / {int((soft > 0.6).sum())}")


def test_nonsquare_capture_keeps_dots_round():
    """Matt, 2026-11-29: at 16:9 the dots were stretched sideways (a fixed square capture stretched to the frame). Now the capture follows the render size: a 1024 x 576
    capture rendered at 1024 x 576 with capw = 1024 and caph = 576 must dilate a dot into a disk that is as wide as it is tall, and match the mirror."""
    cw, ch = 1024, 576
    cap = np.zeros((ch, cw, 4), F32)
    cap[..., 3] = 1
    cap[288, 512, 0] = 1000.0
    for size in (2, 3, 4):
        out = run_one(CODE, cap, pinned(size, capw=cw, caph=ch), dim=(cw, ch))
        got = out[1][..., 0].astype(np.float64)
        ref = mirror_layer(cap[..., 0], size)
        ys, xs = np.nonzero(got > 0.5)
        wide, tall = int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)
        note(f"size {size} on a 1024 x 576 capture: lit extent wide x tall / mirror error max", f"{wide} x {tall} / {np.abs(got - ref).max():.2e}")
        check(f"size {size}: the dot is as wide as it is tall (difference in pixels)", float(abs(wide - tall)), 1.0)
        check(f"size {size}: layer against the mirror on the non-square capture, max abs error", float(np.abs(got - ref).max()), 2e-3)


if __name__ == "__main__":
    sys.exit(run(globals()))
