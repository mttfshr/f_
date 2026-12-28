"""
bench_crossover.py -- f_crossover Phases 1 to 3 (T034, T041, T051): the shipped codeboxes on the GPU through the codebox bench,
diffed against the A2 mirror in crossover_mirror.py (a2_pass / a2_ladder / split_stage), pass for pass.

The module is a chain of 12 blur stages (src/f_crossover/codebox_blur.gen, a template rendered by src/f_crossover/stages.py:
level 1 then level 2, each 3 horizontal then 3 vertical stages, every stage two cascade passes in one pix; 2026-11-25
restructures from 28, then 16 stages, because the module's frame cost is per pix) and one split stage (src/f_crossover/codebox_split.gen).
The bench harness runs one codebox per job, so a chain is a Python loop feeding each job's output to the next, exactly as
the shipped patcher wires them. Every Param is pinned in every job (the bench keeps a Param's last value between jobs and
files): BLUR_BASE and SPLIT_BASE. Input 1 of every blur job has the render size (the Params width / height carry it).

Written offline 2026-11-25 (Claude). Needs Max with tests/bench/bench.maxpat open.

FIRST RUN 2026-11-25 (Claude, live; tests/logs/20261125-191627-bench.log): 9/9 after one test fix (the grating is a cosine:
a sine is not even about the frame edges, so the mirror boundary breaks it; the closed form holds for a cosine).
Measured: stage vs mirror 1.3e-4 worst (a wide pass, 15 fractional taps; narrow passes 8e-7), whole chain vs mirror 2.9e-6,
out0 vs the input 6e-8, GPU low band vs the exact Gaussian 9.5e-5. The tolerances below were set from those numbers.
  TOL_STAGE one Gaussian pass read through hardware bilinear taps (8-bit interpolation weights at the fractional taps of a
            wide pass; measured 1.3e-4) plus float32 accumulation: 5e-4.
  TOL_CHAIN the chain of stages (the 28-stage chain measured 2.9e-6): 5e-5.
  TOL_EXACT copies and exact identities (bypass, uniform frame): 1e-6.
  TOL_SUM   high + mid + low against the input, float32 subtraction chain: 2e-6.

Run:  tests/bench.sh -q tests/modules/crossover/bench_crossover.py
"""
GROUP = "regression"
ORDER = 165

import importlib.util
import math
import sys

import paths as _paths  # noqa: F401  (puts the tests/lib folders on sys.path)

import numpy as np

import benchclient as bc
from harness import check, note, run, slow
import crossover_mirror as m
from crossover_mirror import F32

_spec = importlib.util.spec_from_file_location("f_crossover_stages", _paths.REPO / "src" / "f_crossover" / "stages.py")
stages = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(stages)

SPLIT_CODE = (_paths.REPO / "src" / "f_crossover" / "codebox_split.gen").read_text()
H, W = 48, 128
TOL_STAGE = 5e-4
TOL_CHAIN = 5e-5
TOL_EXACT = 1e-6
TOL_SUM = 2e-6

# stage order: level 1 then level 2, each k = 0..6, horizontal (axis 0) then vertical (axis 1)
ORDER_STAGES = [(lv, k, ax) for lv in (1, 2) for ax in (0, 1) for k in range(stages.N_STAGES)]
_CODE = {}


def blur_code(level, k, ax):
    key = (level, k, ax)
    if key not in _CODE:
        _CODE[key] = stages.render_blur(ax, k, level)
    return _CODE[key]


def blur_params(w, h, lo, hi, bypass=0.0):
    return {"crossover_low": lo, "crossover_high": hi, "width": float(w), "height": float(h), "bypass_gate": bypass}


def split_params(mode=0.0, gl=1.0, gm=1.0, gh=1.0, bypass=0.0, norm=0.0):
    return {"mode": mode, "norm_on": norm, "gain_low": gl, "gain_mid": gm, "gain_high": gh, "bypass_gate": bypass}


def noise_tex(seed, h=H, w=W):
    t = np.random.default_rng(seed).random((h, w, 4)).astype(F32)
    t[..., 3] = 1.0
    return t


def flat_tex(v, h=H, w=W):
    t = np.full((h, w, 4), v, F32)
    t[..., 3] = 1.0
    return t


def grating_tex(cycles, h=H, w=W, amp=0.25, mid=0.5):
    """A cosine: even about both frame edges for whole cycles, so the mirror boundary extends it exactly periodically and
    the closed form exp(-2 pi^2 s^2 f^2) holds across the whole frame (a sine would not)."""
    nx = (np.arange(w, dtype=np.float64) + 0.5) / w
    t = np.zeros((h, w, 4), F32)
    t[..., :3] = (mid + amp * np.cos(2 * np.pi * cycles * nx))[None, :, None]
    t[..., 3] = 1.0
    return t


def run_blur(level, k, ax, tex, lo, hi, bypass=0.0):
    h, w = tex.shape[:2]
    out, r = bc.run_pass(blur_code(level, k, ax), [tex], params=blur_params(w, h, lo, hi, bypass))
    check(f"blur L{level} k{k} ax{ax} status ok", 0 if r["status"] == "ok" else 1, 0)
    return out.reshape(h, w, 4)


def gpu_ladder(src, lo, hi, bypass=0.0):
    """The 28 blur stages in chain order. Returns (level1, level2) as the split stage's inlets 2 and 3."""
    cur, lv1 = src, None
    for (lv, k, ax) in ORDER_STAGES:
        cur = run_blur(lv, k, ax, cur, lo, hi, bypass)
        if lv == 1 and k == stages.N_STAGES - 1 and ax == 1:
            lv1 = cur
    return lv1, cur


def run_split(src, lv1, lv2, **kw):
    h, w = src.shape[:2]
    outs, r = bc.run_pass(SPLIT_CODE, [src, lv1, lv2], params=split_params(**kw), all_outputs=True)
    check("split status ok", 0 if r["status"] == "ok" else 1, 0)
    return [o.reshape(h, w, 4) for o in outs[:4]]


def err(a, b):
    return float(np.abs(a[..., :3].astype(np.float64) - b[..., :3].astype(np.float64)).max())


def gpu_module(src, lo, hi, **kw):
    lv1, lv2 = gpu_ladder(src, lo, hi)
    return run_split(src, lv1, lv2, **kw), (lv1, lv2)


# ------------------------------------------------------------------------------------------------ one stage vs mirror

def test_each_stage_matches_mirror():
    """Blur stages j = 0..1 of both levels and both axes (a narrow merged pass, a two-pass merge, a wide pass), on noise at
    48 x 128, dials 4 and 16 (sigma_hm 1.5, sigma_ml 6.0: level 2 has pass variances 4, 16, 13.7, stage 0 merges the
    first two). Input = a noise frame, so each stage is tested alone, not through the chain."""
    lo, hi = 4.0, 16.0
    s1, s2 = m.a2_sigmas((lo, hi), W)
    total = {1: float(s1) ** 2, 2: float(s2) ** 2 - float(s1) ** 2}
    worst = 0.0
    for lv in (1, 2):
        for k in range(2):
            pva, pvb = m.stage_variances(total[lv], k)
            for ax in (0, 1):
                src = noise_tex(10 * lv + k)
                got = run_blur(lv, k, ax, src, lo, hi)
                want = m.a2_pass(src, pva, pvb, 1 if ax == 0 else 0)
                e = err(got, want)
                note(f"L{lv} stage {k} {'h' if ax == 0 else 'v'}: variances {pva:.3f} + {pvb:.3f}, GPU vs mirror (abs)", e)
                worst = max(worst, e)
    check("stages vs mirror (abs)", worst, TOL_STAGE)


def test_idle_stage_is_a_copy():
    """A stage with no variance left (level 1, stage 2, dials 4 / 16: sigma_hm is 1.5) copies its input exactly."""
    src = noise_tex(3)
    got = run_blur(1, 2, 0, src, 4.0, 16.0)
    check("idle stage == input (abs)", err(got, src), TOL_EXACT)
    check("idle stage alpha", float(np.abs(got[..., 3] - src[..., 3]).max()), TOL_EXACT)


def test_bypass_stage_is_a_copy():
    """bypass_gate 1 makes even an active stage a copy (the module skips its blur work in bypass)."""
    src = noise_tex(4)
    got = run_blur(2, 0, 1, src, 4.0, 16.0, bypass=1.0)
    check("bypassed stage == input (abs)", err(got, src), TOL_EXACT)


# ------------------------------------------------------------------------------------------------ the whole module

def test_chain_matches_mirror_and_sums():
    """US1-1: GPU chain (12 blur stages + split) against the A2 mirror on noise: bands within TOL_CHAIN, and
    out0 equals the input within TOL_SUM (a telescoping sum, whatever the blur)."""
    src = noise_tex(21)
    outs, (lv1, lv2) = gpu_module(src, 4.0, 16.0)
    want = m.crossover_a2(src, (4.0, 16.0))
    for k, name in enumerate(("out0", "low", "mid", "high")):
        e = err(outs[k], want[k])
        note(f"{name} GPU vs mirror (abs)", e)
        check(f"{name} vs mirror (abs)", e, TOL_CHAIN)
    check("out0 == source (abs)", err(outs[0], src), TOL_SUM)
    sm = outs[3][..., :3] + outs[2][..., :3] + outs[1][..., :3]
    check("high + mid + low == source (abs)", float(np.abs(sm - src[..., :3]).max()), TOL_SUM)
    check("high is signed float32 (a negative value reads back)", 0.0 if float(outs[3][..., :3].min()) < -0.05 else 1.0, 0.0)
    check("alpha 1 on every outlet", max(float(np.abs(o[..., 3] - 1.0).max()) for o in outs), 0.0)
    exact_b, exact_low = m.ladder(src, (4.0, 16.0))
    note("GPU high vs the exact-Gaussian mirror (abs)", err(outs[3], np.concatenate([exact_b[0], src[..., 3:]], axis=-1)))
    note("GPU low vs the exact-Gaussian mirror (abs)", err(outs[1], np.concatenate([exact_low, src[..., 3:]], axis=-1)))


def test_flat_frame_and_edges():
    """US1-2, US4-1: a flat gray frame gives zero high and mid and a low band equal to the frame, to the border, at the
    largest radius this size allows (dials 4 / 4: sigma_hm = sigma_ml = 4.7 px on 128 px, equal dials, empty mid)."""
    src = flat_tex(0.37)
    outs, _ = gpu_module(src, 4.0, 4.0)
    check("flat: high == 0 (abs)", float(np.abs(outs[3][..., :3]).max()), TOL_SUM)
    check("flat: mid == 0 (abs)", float(np.abs(outs[2][..., :3]).max()), TOL_SUM)
    check("flat: low == frame, border included (abs)", err(outs[1], src), 2e-6)


def test_edge_impulse_keeps_its_energy():
    """US4-2: an impulse one pixel in from the left edge, dials 4 / 16: the low band's sum equals the impulse's sum
    (the mirror boundary loses no energy), within the float32 accumulation of 6000 values."""
    src = flat_tex(0.0)
    src[H // 2, 1, :3] = 1.0
    outs, _ = gpu_module(src, 4.0, 16.0)
    low_sum = float(outs[1][..., 0].astype(np.float64).sum())
    note("low band sum", low_sum)
    check("energy kept at the mirror edge (rel)", abs(low_sum - 1.0), 5e-3)


def test_grating_splits_between_bands():
    """US2: a grating of 4 cycles per frame width at dials low 4: half amplitude in the low band (the G11 mapping's premise is
    exactly 1/2 at the crossover), within the A2 scheme's tolerance; a grating of 1 cycle (4x below) is nearly all low; 32
    cycles (the 16-cycle high dial's double) is nearly all high. Amplitude = the Fourier projection along x."""
    nx = (np.arange(W, dtype=np.float64) + 0.5) / W

    def amp(band, cycles):
        row = band[H // 2, :, 0].astype(np.float64)
        return 2.0 * abs(np.mean((row - row.mean()) * np.exp(-2j * np.pi * cycles * nx)))

    for cycles, low_min, high_min in ((1.0, 0.9, None), (4.0, None, None), (32.0, None, 0.9)):
        src = grating_tex(cycles, amp=0.25)
        outs, _ = gpu_module(src, 4.0, 16.0)
        a_low, a_mid, a_high = amp(outs[1], cycles) / 0.25, amp(outs[2], cycles) / 0.25, amp(outs[3], cycles) / 0.25
        note(f"{cycles} cycles: low / mid / high amplitude fractions", f"{a_low:.4f} {a_mid:.4f} {a_high:.4f}")
        if cycles == 4.0:
            check("4 cycles at the low crossover: low band is half (abs)", abs(a_low - 0.5), 0.02)
        if low_min:
            check(f"{cycles} cycles: nearly all low", 0.0 if a_low > low_min else 1.0, 0.0)
        if high_min:
            check(f"{cycles} cycles: nearly all high", 0.0 if a_high > high_min else 1.0, 0.0)


# ------------------------------------------------------------------------------------------------ aspect and size

def _round_and_size(w, h, lo, hi):
    """An impulse at the centre of a w x h frame: the low band's spread along x and along y (second moment, px) must both
    equal sigma_ml (US4-3, FR-008: round at any aspect), and a cosine of `lo` cycles per frame width must be split half and
    half into the low band at this size (US2-3: same dial, same look at any size)."""
    s1, s2 = m.a2_sigmas((lo, hi), w)
    src = flat_tex(0.0, h, w)
    src[h // 2, w // 2, :3] = 1.0
    outs, _ = gpu_module(src, lo, hi)
    low = outs[1][..., 0].astype(np.float64)
    tot = low.sum()
    yy, xx = np.mgrid[0:h, 0:w]
    sx = math.sqrt(((xx - w // 2) ** 2 * low).sum() / tot)
    sy = math.sqrt(((yy - h // 2) ** 2 * low).sum() / tot)
    note(f"{w}x{h} impulse low-band spread x / y (px) vs sigma_ml {float(s2):.2f}", f"{sx:.3f} {sy:.3f}")
    check(f"{w}x{h}: spread x == sigma_ml (rel)", abs(sx / float(s2) - 1.0), 0.03)
    check(f"{w}x{h}: spread y == sigma_ml (rel)", abs(sy / float(s2) - 1.0), 0.03)
    check(f"{w}x{h}: round, x vs y (rel)", abs(sx / sy - 1.0), 0.02)
    check(f"{w}x{h}: energy kept (abs)", abs(tot - 1.0), 1e-3)
    gr = grating_tex(lo, h, w, amp=0.25)
    g_outs, _ = gpu_module(gr, lo, hi)
    nxs = (np.arange(w, dtype=np.float64) + 0.5) / w
    row = g_outs[1][h // 2, :, 0].astype(np.float64)
    a_low = 2.0 * abs(np.mean((row - row.mean()) * np.exp(-2j * np.pi * lo * nxs))) / 0.25
    note(f"{w}x{h}: grating at the low crossover, low-band fraction", a_low)
    check(f"{w}x{h}: half at the crossover (abs)", abs(a_low - 0.5), 0.02)


def test_round_and_size_independent_640x360():
    _round_and_size(640, 360, 8.0, 32.0)


@slow
def test_round_and_size_independent_1080p():
    """The same at 1920 x 1080 (US2-3 across 640 and 1920; the 1080p bench of T041). Slow: 13 jobs of 33 MB."""
    _round_and_size(1920, 1080, 8.0, 32.0)


# ------------------------------------------------------------------------------------------------ the split stage alone

def test_split_modes():
    """US3: the split stage on three noise inlets. EQ all gains 1 equals the input (clamped: values stay in 0..1);
    gain_high 0 equals mid + low; gain_mid 0 equals high + low; gain 2 on high clamps out0 to 1 while the bands stay
    unclamped; Split mode is the plain sum. All against split_stage()."""
    src, lv1, lv2 = noise_tex(31), noise_tex(32), noise_tex(33)
    ref = m.split_stage
    sp = run_split(src, lv1, lv2, mode=0.0)
    check("split sum (abs)", err(sp[0], ref(src, lv1, lv2)[0]), TOL_SUM)
    spg = run_split(src, lv1, lv2, mode=0.0, gl=0.5, gm=2.0, gh=3.0)
    rg = ref(src, lv1, lv2, "split", (0.5, 2.0, 3.0))
    check("Split gains scale the band outlets (abs)", max(err(spg[i], rg[i]) for i in (1, 2, 3)), TOL_SUM)
    check("Split gains leave out0 the plain sum", err(spg[0], sp[0]), TOL_EXACT)
    spn = run_split(src, lv1, lv2, mode=0.0, norm=1.0)
    rn = ref(src, lv1, lv2, "split", (1, 1, 1), 0.0, 1.0)
    check("Norm on: low untouched, mid and high +0.5 (abs)", max(err(spn[i], rn[i]) for i in (1, 2, 3)), TOL_SUM)
    # Regression (2026-11-26): the Param was once named `norm`, the sample() coordinate, so the +0.5 landed on the right half only.
    # The offset must be uniform: min and max of (Norm on - Norm off) are both 0.5, and the same on the left and right halves.
    for nm, k in (("mid", 2), ("high", 3)):
        d = spn[k][..., :3].astype(np.float64) - sp[k][..., :3].astype(np.float64)
        wd = d.shape[1]
        check(f"Norm on: {nm} offset is 0.5 everywhere, min (abs)", abs(float(d.min()) - 0.5), TOL_SUM)
        check(f"Norm on: {nm} offset is 0.5 everywhere, max (abs)", abs(float(d.max()) - 0.5), TOL_SUM)
        check(f"Norm on: {nm} left half offset (abs)", abs(float(d[:, : wd // 2].mean()) - 0.5), TOL_SUM)
        check(f"Norm on: {nm} right half offset (abs)", abs(float(d[:, wd // 2 :].mean()) - 0.5), TOL_SUM)
    check("Norm on: low equals Norm off (abs)", err(spn[1], sp[1]), TOL_EXACT)
    eq1 = run_split(src, lv1, lv2, mode=1.0)
    check("EQ gains 1 (abs)", err(eq1[0], ref(src, lv1, lv2, "eq")[0]), TOL_SUM)
    eq_h0 = run_split(src, lv1, lv2, mode=1.0, gh=0.0)
    check("EQ gain_high 0 (abs)", err(eq_h0[0], ref(src, lv1, lv2, "eq", (1, 1, 0))[0]), TOL_SUM)
    eq_m0 = run_split(src, lv1, lv2, mode=1.0, gm=0.0)
    check("EQ gain_mid 0 (abs)", err(eq_m0[0], ref(src, lv1, lv2, "eq", (1, 0, 1))[0]), TOL_SUM)
    eq_h2 = run_split(src, lv1, lv2, mode=1.0, gh=2.0, gl=2.0, gm=2.0)
    check("EQ gain 2: out0 clamped to <= 1", 0.0 if float(eq_h2[0][..., :3].max()) <= 1.0 else 1.0, 0.0)
    check("EQ gain 2: bands scaled like Split's, unclamped", err(eq_h2[3], ref(src, lv1, lv2, "eq", (2, 2, 2))[3]), TOL_SUM)
    spg2 = run_split(src, lv1, lv2, mode=0.0, gh=2.0, gl=2.0, gm=2.0)
    check("Bands identical in Split and EQ at the same gains", max(err(spg2[i], eq_h2[i]) for i in (1, 2, 3)), TOL_EXACT)
    check("EQ high band is signed", 0.0 if float(eq_h2[3][..., :3].min()) < 0.0 else 1.0, 0.0)


def test_no_frame_lag_a_b_a():
    """T060 / US5-3: three different frames in a row (A, B, A') through the shipped codeboxes. Each frame's outlets equal the
    mirror of THAT frame and differ from the neighbouring frame's: no state crosses a frame (the shipped chain is a DAG,
    test_crossover_patcher.py). A' is A again, so a stale or cached result from B would show as a mismatch."""
    lo, hi = 4.0, 16.0
    frames = [noise_tex(51), noise_tex(52), noise_tex(51)]
    got = [gpu_module(f, lo, hi)[0] for f in frames]
    for i, f in enumerate(frames):
        want = m.crossover_a2(f, (lo, hi))
        for k, name in enumerate(("out0", "low", "mid", "high")):
            check(f"frame {i} {name} == mirror of frame {i} (abs)", err(got[i][k], want[k]), TOL_CHAIN)
    check("frame 1 low differs from frame 0 low", 0.0 if err(got[1][1], got[0][1]) > 1e-3 else 1.0, 0.0)
    check("frame 2 low == frame 0 low (abs)", err(got[2][1], got[0][1]), TOL_EXACT)


def test_split_bypass_and_alpha():
    """US5-1: bypass_gate 1 puts the source (all four channels, alpha included) on every outlet; otherwise alpha is 1."""
    src = noise_tex(41)
    src[..., 3] = 0.25
    lv1, lv2 = noise_tex(42), noise_tex(43)
    byp = run_split(src, lv1, lv2, bypass=1.0)
    for k in range(4):
        check(f"bypass outlet {k} == source", float(np.abs(byp[k] - src).max()), TOL_EXACT)
    live = run_split(src, lv1, lv2)
    check("live alpha 1 on every outlet", max(float(np.abs(o[..., 3] - 1.0).max()) for o in live), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
