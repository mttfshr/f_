"""
bench_convolve.py -- f_convolve Phase 1 (T032): the shipped codeboxes on the GPU through the codebox bench, diffed
against the Phase 0 mirror (convolve_mirror.py) and against independent references. WRITTEN 2026-12-09 (Claude, offline);
NOT RUN. T033 (Matt's go, one named test, -q) is the first run, so every tolerance below is a proposal to be
calibrated from that run's measured errors and recorded in tasks.md.

The module is ten pix (src/f_convolve/definition.py). The harness runs one codebox per job, so the chain is a Python loop
feeding each job's output to the next, exactly as the shipped patcher wires them:

    smin -> sfx -> sfy -\
                         mul -> iy -> ix -> out        (sfx / ifx and sfy / ify are the same codebox files)
    imin -> ifx -> ify -/

Conventions held (bench-test-authoring): every Param is pinned in every job from one PINNED dict per stage plus the case's
deltas; stages that read `norm` run at an explicit `dim`; input 1 of a stage with an `r draw` bang inlet is a 4x4
stand-in (nothing reads it); the source and IR are 512 x 512 so the minify's 8 x 8 taps are exact (Wrap: factor 2, Pad:
factor 4); a changed source or IR is tested by chaining single-frame jobs (no per-step swap exists).

  TOL_CONV   convolution of a picture through the 256 grid, float32 stages vs the mirror's float32 path, output in 0..1
             after gain (5e-5; measured worst 3.2e-6)
  TOL_EXACT  copies and exact identities (bypass, mix 0): 1e-6
  TOL_LEAK   energy that must not appear (packing leak, wrap in Pad): 1e-4 of full scale (measured worst 2.6e-6)

Run:  tests/bench.sh -q tests/modules/convolve/bench_convolve.py          (Matt's go first; Max foreground, bench.maxpat open)
"""
GROUP = "regression"
ORDER = 191

import paths as _paths  # noqa: F401  (puts the tests/lib folders on sys.path)

import numpy as np

import benchclient as bc
from harness import check, note, run
import convolve_mirror as m
from convolve_mirror import F32

SRC = _paths.REPO / "src" / "f_convolve"
CODE = {n: (SRC / f"codebox_{n}.gen").read_text()
        for n in ("min_src", "min_ir", "dft_fx", "dft_fy", "dft_iy", "dft_ix", "mul", "out")}

G = 256                 # the grid (a literal in every stage)
S = 512                 # source and IR size in the tests: an integer factor of 2 (Wrap) or 4 (Pad) onto the content grid
BANG = np.zeros((4, 4, 4), F32)     # stand-in for the `r draw` bang on inlet 1
TOL_CONV = 5e-5
TOL_EXACT = 1e-6
TOL_LEAK = 1e-4

PINNED = {
    "min": {"edge_mode": 0.0},
    "mul": {"ir_normalize": 1.0, "src_ir": 1.0},
    "out": {"edge_mode": 0.0, "gain": 1.0, "mix_pct": 100.0, "bypass_gate": 0.0},
}


def rgba(rgb):
    t = np.ones(rgb.shape[:2] + (4,), F32)
    t[..., :3] = rgb
    return t


def luma(t):
    return (t[..., 0] * F32(0.299) + t[..., 1] * F32(0.587) + t[..., 2] * F32(0.114)).astype(F32)


def stage(name, inputs, params, dim):
    out, r = bc.run_pass(CODE[name], inputs, dim=dim, params=params)
    check(f"{name} status ok", 0 if r["status"] == "ok" else 1, 0)
    return out.reshape(dim[1], dim[0], 4)


def gpu_convolve(src, ir=None, edge=0, normalize=1, gain=1.0, mix_pct=100.0, bypass=0.0, return_grid=False):
    """The whole chain on the bench. src: (S, S, 4); ir: (S, S, 4) RGBA or None (unconnected: black texture, src_ir 0)."""
    h, w = src.shape[:2]
    pm = dict(PINNED["min"], edge_mode=float(edge))
    a = stage("min_src", [BANG, src], pm, (G, G))
    a = stage("dft_fx", [a], {}, (G, G))
    a = stage("dft_fy", [a], {}, (G, G))
    irt = ir if ir is not None else np.zeros((64, 64, 4), F32)
    b = stage("min_ir", [BANG, irt], pm, (G, G))
    b = stage("dft_fx", [b], {}, (G, G))
    b = stage("dft_fy", [b], {}, (G, G))
    c = stage("mul", [a, b], dict(PINNED["mul"], ir_normalize=float(normalize), src_ir=0.0 if ir is None else 1.0), (G, G))
    c = stage("dft_iy", [c], {}, (G, G))
    c = stage("dft_ix", [c], {}, (G, G))
    po = dict(PINNED["out"], edge_mode=float(edge), gain=float(gain), mix_pct=float(mix_pct), bypass_gate=float(bypass))
    o = stage("out", [BANG, src, c], po, (w, h))
    return (o, c) if return_grid else o


def mirror(src, ir=None, edge=0, normalize=1, gain=1.0, mix_pct=100.0):
    return m.convolve(src, None if ir is None else luma(ir), g=G, normalize=bool(normalize),
                      edge=("pad" if edge else "wrap"), gain=gain, mix_pct=mix_pct)


def err(a, b):
    return float(np.abs(a[..., :3].astype(np.float64) - b[..., :3].astype(np.float64)).max())


# ---- fixtures ----
def dot_src(y=200, x=300, v=1.0):
    t = rgba(np.zeros((S, S, 3), F32))
    t[y - 1:y + 1, x - 1:x + 1, :3] = v          # a 2 x 2 block: one grid texel at factor 2 (Wrap)
    return t


def line_src():
    t = rgba(np.zeros((S, S, 3), F32))
    t[100:102, 64:448, :3] = 1.0
    return t


def noise_src(seed=0):
    return rgba(np.random.default_rng(seed).random((S, S, 3)).astype(F32))


def gauss_ir(sigma_px=12.0):
    """Centered Gaussian at the IR size (middle texel at S/2), RGBA with R = G = B."""
    y, x = np.mgrid[0:S, 0:S].astype(np.float64)
    g = np.exp(-((y - S // 2) ** 2 + (x - S // 2) ** 2) / (2 * sigma_px ** 2)).astype(F32)
    return rgba(np.stack([g, g, g], -1))


def star_ir():
    """An asymmetric bold IR (a plus with one long arm and a block), centered: catches a flipped or uncentered IR."""
    g = np.zeros((S, S), F32)
    c = S // 2
    g[c - 4:c + 4, c - 40:c + 80] = 1.0
    g[c - 60:c + 20, c - 4:c + 4] = 1.0
    g[c + 30:c + 46, c + 30:c + 46] = 1.0
    return rgba(np.stack([g, g, g], -1))


# ---- tests ----
def test_compiles_and_runs():
    """Every stage compiles and the chain returns a frame in range (status is checked inside stage())."""
    o = gpu_convolve(noise_src(1), gauss_ir(), gain=1.0)
    check("output finite", 0 if np.isfinite(o).all() else 1, 0)
    check("output in 0..1", max(0.0, float(o.max()) - 1.0, -float(o.min())), 1e-6)
    check("alpha is 1", float(np.abs(o[..., 3] - 1.0).max()), 0.0)


def test_dot_line_noise_match_mirror():
    """US1-1 and NF-002: a dot, a line and noise, each through the star IR, Wrap, gain 16 so the peak is in range."""
    ir = star_ir()
    for label, src, gain in (("dot", dot_src(), 16.0), ("line", line_src(), 16.0), ("noise", noise_src(2), 1.0)):
        got = gpu_convolve(src, ir, gain=gain)       # noise at gain 1: gain 16 would saturate it to 1 and test nothing
        want = mirror(src, ir, gain=gain)
        e = err(got, want)
        note(f"{label}: GPU vs mirror max error", e)
        check(f"{label} through the star IR vs mirror", e, TOL_CONV)
        check(f"{label}: the result is not blank (peak above 0.005)", 0 if float(got[..., :3].max()) > 0.005 else 1, 0)


def test_gaussian_ir_equals_a_gaussian_blur():
    """US1-2: a Gaussian IR is a blur. Reference in float64, independent of the mirror and the stages: exact box minify of
    source and IR to the grid, circular blur by FFT, then the (separately tested) bilinear magnify. Source and IR are 512
    (factor 2): at factor 1 the sub-texel taps read a [1 6 1]/8 blur (probe_nearest.py, 2026-12-09), which this test would
    count as an error."""
    src = noise_src(3)
    ir = gauss_ir(6.0)                                    # sigma 6 px = 3 grid texels
    got = gpu_convolve(src, ir)
    box = lambda a: a.astype(np.float64).reshape(G, S // G, G, S // G, *a.shape[2:]).mean(axis=(1, 3))
    k = box(luma(ir))
    k /= k.sum()
    kk = np.fft.ifftshift(k)
    s256 = box(src[..., :3])
    want256 = np.stack([np.fft.ifft2(np.fft.fft2(s256[..., c]) * np.fft.fft2(kk)).real for c in range(3)], -1)
    want = m.magnify(want256.astype(F32), S, S)
    e = float(np.abs(got[..., :3] - want).max())
    note("Gaussian IR vs float64 circular blur (through the grid)", e)
    check("Gaussian IR equals the blur", e, TOL_CONV)


def test_factor_one_blur_is_known():
    """Record, not a gate: a 256 source (factor 1) reads through nearest() taps within 1/16 texel of an edge and gets a
    [1 6 1]/8 blur per axis (probe_nearest.py). The impulse response of that blur is compared with the mirror's exact box."""
    src = np.zeros((G, G, 4), F32)
    src[..., 3] = 1.0
    src[100, 100, 0] = 1.0
    out = stage("min_src", [BANG, src], {"edge_mode": 0.0}, (G, G))
    note("factor 1: centre and neighbour weight of an impulse (exact box would be 1 and 0)",
         (float(out[100, 100, 0]), float(out[100, 101, 0])))


def test_packing_leaks_nothing():
    """US2-1: R + iG ride one field. A picture in one channel only leaves the other two at zero."""
    ir = gauss_ir(10.0)
    for ch in range(3):
        t = np.zeros((S, S, 3), F32)
        t[180:220, 250:290, ch] = 1.0
        got = gpu_convolve(rgba(t), ir, gain=16.0)
        others = [c for c in range(3) if c != ch]
        leak = float(np.abs(got[..., others]).max())
        note(f"channel {ch} only: leak into the others", leak)
        check(f"packing leak, channel {ch} alone", leak, TOL_LEAK)
        check(f"channel {ch} alone is present", 0 if float(got[..., ch].max()) > 0.05 else 1, 0)


def test_wrap_versus_pad():
    """US3: an impulse near the right edge. Wrap: energy appears at the left edge. Pad: none crosses the frame."""
    src = dot_src(y=256, x=500)
    ir = gauss_ir(14.0)
    wrap = gpu_convolve(src, ir, edge=0, gain=32.0)
    pad = gpu_convolve(src, ir, edge=1, gain=32.0)
    lw = float(wrap[:, :24, :3].max())
    lp = float(pad[:, :24, :3].max())
    note("left-edge max, Wrap / Pad", (lw, lp))
    check("Wrap: energy reaches the left edge", 0 if lw > 0.02 else 1, 0)
    check("Pad: no energy at the left edge", lp, TOL_LEAK)
    check("Wrap matches the mirror", err(wrap, mirror(src, ir, edge=0, gain=32.0)), TOL_CONV)
    check("Pad matches the mirror", err(pad, mirror(src, ir, edge=1, gain=32.0)), TOL_CONV)


def test_normalize_and_no_ir():
    """US2-2 and G4/G5: a uniform 0.5 frame keeps its level with Normalize on and scales by the IR sum with it off;
    no IR connected is the source passed through the grid (the mirror's delta)."""
    flat = rgba(np.full((S, S, 3), 0.5, F32))
    ir = gauss_ir(4.0)
    on = gpu_convolve(flat, ir, normalize=1)
    check("normalize on keeps the level 0.5", float(np.abs(on[..., :3] - 0.5).max()), TOL_CONV)
    # off: the output is 0.5 * (sum of the IR on the content grid), clamped; a small IR sum keeps it in range
    small = gauss_ir(1.0)        # sum about 1.6 on the grid, so 0.5 * sum stays below the clamp
    s_ir = float(box_sum(small))
    off = gpu_convolve(flat, small, normalize=0)
    want = min(0.5 * s_ir, 1.0)
    check("normalize off scales by the IR sum", float(np.abs(off[..., :3] - want).max()), TOL_CONV)
    src = noise_src(4)
    got = gpu_convolve(src, None, gain=1.0)
    check("no IR: the source through the grid (vs mirror)", err(got, mirror(src, None)), TOL_CONV)
    zero = gpu_convolve(src, rgba(np.zeros((S, S, 3), F32)), normalize=1)
    check("a black IR with Normalize on is a delta (guard)", err(zero, mirror(src, None)), TOL_CONV)


def box_sum(ir_rgba):
    """Sum of the IR luma after the module's own minify to the 256 content grid (Wrap)."""
    return float(m.box_minify(luma(ir_rgba), G).sum())


def test_gain_mix_bypass():
    """G9, G10, G11: gain, mix_pct and bypass_gate on the out stage."""
    src, ir = noise_src(5), gauss_ir(6.0)
    full = gpu_convolve(src, ir, gain=1.0)          # gain 1: a blur of 0..1 noise stays in range, so no clamp enters the check
    half = gpu_convolve(src, ir, gain=1.0, mix_pct=50.0)
    check("mix 50 is halfway between dry and wet", err(half, (src + full) / 2), 5e-6)
    dry = gpu_convolve(src, ir, gain=4.0, mix_pct=0.0)
    check("mix 0 is the dry source", err(dry, src), TOL_EXACT)
    byp = gpu_convolve(src, ir, gain=4.0, bypass=1.0)
    check("bypass_gate 1 is the source, rgb", err(byp, src), TOL_EXACT)
    check("bypass_gate 1 alpha is the source's", float(np.abs(byp[..., 3] - src[..., 3]).max()), TOL_EXACT)


def test_changed_source_or_ir_appears_in_the_same_frame():
    """US4 / FR-006: a forward chain with no frame delay. Chained single-frame jobs (no per-step input swap exists):
    after (srcA, irA) the next job (srcB, irA) equals a fresh (srcB, irA), and (srcB, irB) a fresh (srcB, irB)."""
    sa, sb = dot_src(y=150, x=150), line_src()
    ia, ib = gauss_ir(8.0), star_ir()
    gpu_convolve(sa, ia, gain=16.0)
    o_sb_ia = gpu_convolve(sb, ia, gain=16.0)
    check("new source, old IR, vs mirror", err(o_sb_ia, mirror(sb, ia, gain=16.0)), TOL_CONV)
    o_sb_ib = gpu_convolve(sb, ib, gain=16.0)
    check("new IR, same source, vs mirror", err(o_sb_ib, mirror(sb, ib, gain=16.0)), TOL_CONV)
    d = err(o_sb_ia, o_sb_ib)
    check("the IR change moves the picture by more than the tolerance", 0 if d > 10 * TOL_CONV else 1, 0)


if __name__ == "__main__":
    bc.require_bench()
    import sys
    sys.exit(run(globals()))
