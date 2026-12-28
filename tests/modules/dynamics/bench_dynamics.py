"""
bench_dynamics.py -- f_dynamics Phases 1-4 (T034, T042, T052, T062): src/f_dynamics/codebox_state.gen (Slew, Gate, Peak hold, Compressor) on the GPU through the codebox
bench, diffed against dynamics_mirror.frame. One draw per job: in1 the `r draw` bang stand-in (sized like the render, so
the output follows it), in2 the source, in3 last draw's state (the feedback the shipped patcher closes through `hold`), in4 the sidechain (Param src_sidechain 1 = connected).
A story over several frames is a Python loop that feeds each job's out4 (the state) to the next job's in3, because the
harness uploads inputs once per job. All four outlets are read back (float32).

Written offline 2026-11-25 (Claude). Phase 1 part RUN 2026-11-25 (9/9, per the handoff); Phase 2 (gate and peak) RUN 2026-11-25, 15/15; the Phase 3 tests RUN
2026-11-25, 19/19; the Phase 4 tests (small sizes, non-finite input, reset; bottom of the file) are NOT RUN. Needs Max with tests/bench/bench.maxpat open and Matt's go.

Every Param is pinned in every job (the bench keeps a Param's last value between jobs and files): BASE below.
`mode` is 0 Slew, 1 Gate, 2 Peak hold. The codebox Param for the floor dial is `floor_gain` (`floor` is a GenExpr operator).

Tolerances (INFERRED, to calibrate at the first run; each names its mechanism):
  TOL       one-pole update in float32 with exp() from the GPU: a few ulp per frame, accumulating over at most 24 frames;
            2e-5 allowed.
  TOL_EXACT outputs that are copies (bypass, seed): 0.
  TOL_POW   the gate's closed gain uses pow() on the GPU (exp2 / log2 approximations are inferred); 2e-4 allowed on out0.

Run:  tests/bench.sh -q tests/modules/dynamics/bench_dynamics.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 163            # integers only

import sys

import paths as _paths  # noqa: F401  (puts the tests/lib folders on sys.path)

import numpy as np

import benchclient as bc
from harness import check, note, run
from dynamics_mirror import F32, frame as mirror_frame

CODE = (_paths.REPO / "src" / "f_dynamics" / "codebox_state.gen").read_text()
H, W = 16, 32
TOL = 2e-5
DT = 16.667

TOL_POW = 2e-4

BASE = {"dt_ms": DT, "mode": 0.0, "attack": 10.0, "release": 250.0, "hold": 100.0, "threshold": 0.5, "hysteresis": 0.1,
        "ratio": 4.0, "knee": 0.1, "makeup": 1.0, "src_sidechain": 0.0, "floor_gain": 0.0, "reseed": 0.0, "bypass_gate": 0.0}


def tex(value, h=H, w=W):
    t = np.zeros((h, w, 4), F32)
    t[..., :3] = value
    t[..., 3] = 1.0
    return t


def noise_tex(seed, lo=0.0, hi=1.0):
    t = np.random.default_rng(seed).uniform(lo, hi, (H, W, 4)).astype(F32)
    t[..., 3] = 1.0
    return t


def gpu(src, state, side=None, **kw):
    """One draw on the GPU. Returns (out0, level, gate, state)."""
    params = dict(BASE)
    params.update(kw)
    outs, r = bc.run_pass(CODE, [tex(0.0, *src.shape[:2]), src, state, side if side is not None else tex(0.0, *src.shape[:2])], params=params, all_outputs=True)
    check("status ok", 0 if r["status"] == "ok" else 1, 0)
    shp = (src.shape[0], src.shape[1], 4)
    # A matrix with a height of 1 can come back from Max as (W, 4) (jxf follows the file's dimcount): restore (H, W, 4).
    return tuple(o.reshape(shp) if o.size == int(np.prod(shp)) else o for o in outs[:4])


def story(src, frames, state0, **kw):
    """`frames` draws of a constant source, the state carried through; returns the list of out0 per draw."""
    st, outs = state0, []
    for _ in range(frames):
        o0, _, _, st = gpu(src, st, **kw)
        outs.append(o0)
    return outs


def err(a, b):
    return float(np.abs(a[..., :3].astype(np.float64) - b[..., :3].astype(np.float64)).max())


# ------------------------------------------------------------------------------------------------------ seed and outlets

def test_seed_outlets_and_encodings():
    """reseed 1: the follower is this draw's source, unclamped (values above 1 survive); out2 is the Rec.709 luma
    replicated with A = 1; out3 is 0 with A = 1; out4 is the state with A = 0."""
    src = noise_tex(1, 0.0, 3.0)
    o0, lv, gt, st = gpu(src, tex(0.0), reseed=1.0)
    check("seed: out0 == source (abs)", err(o0, src), 0.0)
    check("seed: out0 alpha is 1", float(np.abs(o0[..., 3] - 1.0).max()), 0.0)
    check("seed: values above 1 survive", 0.0 if float(o0[..., :3].max()) > 1.0 else 1.0, 0.0)
    luma = (src[..., 0] * 0.2126 + src[..., 1] * 0.7152 + src[..., 2] * 0.0722).astype(F32)
    check("level == luma709 (abs)", float(np.abs(lv[..., 0] - luma).max()), TOL)
    check("level replicated to RGB", float(np.abs(lv[..., 0] - lv[..., 2]).max()), 0.0)
    check("level alpha is 1", float(np.abs(lv[..., 3] - 1.0).max()), 0.0)
    check("gate is 0 in Slew", float(np.abs(gt[..., :3]).max()), 0.0)
    check("gate alpha is 1", float(np.abs(gt[..., 3] - 1.0).max()), 0.0)
    check("state == source (abs)", err(st, src), 0.0)
    check("state A is 0", float(np.abs(st[..., 3]).max()), 0.0)


# ------------------------------------------------------------------------------------------------------ Slew (US1)

def run_story(label, src, state0, frames, **kw):
    """GPU story against the mirror frame by frame, and against the closed form for a constant source."""
    st_m, worst = None, 0.0
    st_g = state0
    outs = []
    for i in range(frames):
        o0, _, _, st_g = gpu(src, st_g, **kw)
        m0, _, _, st_m = mirror_frame(src, src, st_m if st_m is not None else state0, DT, mode="slew",
                                      attack=kw.get("attack", BASE["attack"]), release=kw.get("release", BASE["release"]))
        worst = max(worst, err(o0, m0))
        outs.append(o0)
    note(f"{label} GPU vs mirror over {frames} draws (abs)", worst)
    check(f"{label} GPU vs mirror (abs)", worst, TOL)
    return outs


def test_step_up_closed_form():
    """US1-1 rise: black to white with attack 50 ms. After n draws of DT ms each v = 1 - exp(-n * DT / 50) (the one-pole
    step response sampled at the frame times), from the spec's closed form, in float64."""
    attack = 50.0
    outs = run_story("step up", tex(1.0), tex(0.0), 12, attack=attack, release=500.0)
    worst = max(abs(float(outs[n - 1][..., 0].max()) - (1.0 - np.exp(-n * DT / attack))) for n in range(1, 13))
    check("rise matches 1 - exp(-t / attack) (abs)", worst, TOL)


def test_step_down_closed_form():
    """US1-1 fall: white to black with release 500 ms: v = exp(-n * DT / 500)."""
    release = 500.0
    outs = run_story("step down", tex(0.0), tex(1.0), 24, attack=50.0, release=release)
    worst = max(abs(float(outs[n - 1][..., 0].max()) - np.exp(-n * DT / release)) for n in range(1, 25))
    check("fall matches exp(-t / release) (abs)", worst, TOL)


def test_attack_and_release_use_the_right_direction():
    """The rise is fast and the fall slow with attack 5 and release 2000, per channel: channels that rise and fall
    in the same draw each take their own coefficient."""
    src = tex(0.0)
    src[..., 0] = 1.0          # R rises from 0
    state = tex(0.0)
    state[..., 1] = 1.0        # G falls from 1
    o0, _, _, _ = gpu(src, state, attack=5.0, release=2000.0)
    ka = 1.0 - np.exp(-DT / 5.0)
    kr = 1.0 - np.exp(-DT / 2000.0)
    check("R rose with the attack coefficient (abs)", abs(float(o0[0, 0, 0]) - ka), TOL)
    check("G fell with the release coefficient (abs)", abs(float(o0[0, 0, 1]) - (1.0 - kr)), TOL)


def test_zero_times_are_instant():
    """US1-2: attack 0 and release 0 give out0 == the source on every draw (k = 1)."""
    src = noise_tex(3, 0.0, 2.0)
    o0, _, _, _ = gpu(src, noise_tex(4, 0.0, 2.0), attack=0.0, release=0.0)
    check("attack 0, release 0: out0 == source (abs)", err(o0, src), 1e-6)


def test_frame_rate_independence():
    """US1-3 / NF-001: the same step at 8.333, 16.667 and 33.333 ms per draw reaches the same value at 200 ms
    (24, 12 and 6 draws): v = 1 - exp(-0.2 / attack)."""
    attack = 80.0
    for dt, n in ((8.3333, 24), (16.6667, 12), (33.3333, 6)):
        outs = story(tex(1.0), n, tex(0.0), attack=attack, dt_ms=dt)
        check(f"dt {dt} ms: value at 200 ms (abs)", abs(float(outs[-1][..., 0].max()) - (1.0 - np.exp(-200.0 / attack))), 1e-4)


def test_dt_clamp():
    """dt is clamped to 250 ms: a stalled draw of 1000 ms equals one of 250."""
    a, _, _, _ = gpu(tex(1.0), tex(0.0), attack=300.0, dt_ms=1000.0)
    b, _, _, _ = gpu(tex(1.0), tex(0.0), attack=300.0, dt_ms=250.0)
    check("dt 1000 == dt 250 (abs)", err(a, b), 0.0)


# ------------------------------------------------------------------------------------------------------ bypass, reset, safety

def test_bypass_is_exact_on_every_outlet():
    """FR-013 / T035: the source on out0, out1 and out2; the state is written as the source, so the follower starts from
    the input when bypass ends."""
    src = noise_tex(5, 0.0, 2.0)
    o0, lv, gt, st = gpu(src, noise_tex(6), bypass_gate=1.0)
    check("bypass out0 == source (abs, A included)", float(np.abs(o0 - src).max()), 0.0)
    check("bypass out1 == source (abs, A included)", float(np.abs(lv - src).max()), 0.0)
    check("bypass out2 == source (abs, A included)", float(np.abs(gt - src).max()), 0.0)
    check("bypass state == source (abs)", err(st, src), 0.0)
    o0, _, _, _ = gpu(tex(0.0), st, attack=0.0, release=2000.0)      # bypass ended: the follower falls from the source
    expect = src[..., :3] * (1.0 - (1.0 - np.exp(-DT / 2000.0)))
    check("after bypass the follower starts from the source (abs)", float(np.abs(o0[..., :3] - expect).max()), TOL)


def test_nonfinite_state_is_contained():
    """FR-010: a non-finite fed-back texel re-seeds from the source; its neighbours are untouched."""
    src = noise_tex(7)
    state = noise_tex(8)
    state[3, 4, 0] = np.nan
    state[5, 6, 1] = np.inf
    o0, _, _, st = gpu(src, state)
    check("outputs finite", float(not np.isfinite(o0).all()), 0.0)
    check("state finite", float(not np.isfinite(st).all()), 0.0)
    check("bad texel took the source (abs)", float(abs(o0[3, 4, 0] - src[3, 4, 0])) + float(abs(o0[5, 6, 1] - src[5, 6, 1])), TOL)


# ------------------------------------------------------------------------------------------------------ Gate and Peak hold (Phase 2)

def dual_story(label, mode_name, mode_num, srcs, tol, sides=None, **kw):
    """GPU against the mirror over a list of per-draw sources: draw 0 seeds (reseed 1 on the GPU, state None in the mirror),
    every outlet compared every draw. Returns (gpu_outs, mirror_outs) as lists of (out0, level, gate)."""
    st_g, st_m = tex(0.0, *srcs[0].shape[:2]), None
    g_outs, m_outs, worst = [], [], 0.0
    mk = dict(kw)
    mk["floor"] = mk.pop("floor_gain", 0.0)
    for i, src in enumerate(srcs):
        side = sides[i] if sides is not None else None
        o = gpu(src, st_g, side=side, mode=float(mode_num), reseed=1.0 if i == 0 else 0.0,
                src_sidechain=1.0 if sides is not None else 0.0, **kw)
        m = mirror_frame(src, side if side is not None else src, st_m, DT, mode=mode_name,
                         connected=1.0 if sides is not None else 0.0, **mk)
        st_g, st_m = o[3], m[3]
        worst = max(worst, err(o[0], m[0]), err(o[1], m[1]), err(o[2], m[2]))
        g_outs.append(o[:3])
        m_outs.append(m[:3])
    note(f"{label} GPU vs mirror over {len(srcs)} draws, all outlets (abs)", worst)
    check(f"{label} GPU vs mirror (abs)", worst, tol)
    return g_outs, m_outs


def test_gate_matches_mirror_on_noise():
    """US2: a noisy source through the gate, hold 50 ms, hysteresis 0.1 at threshold 0.5, floor 0.1, ratio 4."""
    srcs = [noise_tex(100 + i, 0.0, 1.0) for i in range(40)]
    dual_story("gate noise", "gate", 1, srcs, TOL_POW, hold=50.0, floor_gain=0.1, attack=20.0, release=80.0)


def test_gate_band_chatter_never_toggles():
    """US2-1: luma wobbling 0.46 / 0.54 at threshold 0.5, hysteresis 0.1 never opens the gate (the band is 0.45 to 0.55).
    The mirror covers 1,000 draws offline; the GPU runs 240 (cost per job unknown), all outlets against the mirror."""
    srcs = [tex(0.46 if i % 2 == 0 else 0.54) for i in range(240)]
    g_outs, _ = dual_story("gate chatter", "gate", 1, srcs, TOL_POW, hold=0.0, attack=0.0, release=0.0)
    flags = np.array([float(o[2][..., 0].max()) for o in g_outs])
    check("gate never opened (flag max)", float(flags.max()), 0.0)


def test_gate_spike_holds_for_hold_ms():
    """US2-2: one bright draw, then black. With hold 100 ms and dt 16.667 the flag stays 1 for the spike draw and 6 more
    (the counter reads 100, 83.3, ... 16.7, then 0), and is 0 by draw 8. Inferred from the formulas, checked here."""
    srcs = [tex(1.0)] + [tex(0.0)] * 11
    g_outs, _ = dual_story("gate spike", "gate", 1, srcs, TOL_POW, hold=100.0, attack=0.0, release=0.0)
    flags = [float(o[2][..., 0].max()) for o in g_outs]
    check("flag open on the spike and the next 5 draws", min(flags[:6]), 1.0)
    check("flag closed by draw 8", flags[8], 0.0)


def test_gate_floor_zero_is_black_with_alpha_one():
    """US2-3: a closed gate at floor 0 and ratio 100 gives black on out0, alpha 1."""
    o0, _, _, _ = gpu(tex(0.2), tex(0.0), mode=1.0, reseed=1.0, ratio=100.0, floor_gain=0.0, attack=0.0, release=0.0)
    check("closed gate out0 is black (abs)", float(np.abs(o0[..., :3]).max()), 1e-6)
    check("closed gate out0 alpha is 1", float(np.abs(o0[..., 3] - 1.0).max()), 0.0)


def test_peak_hold_matches_mirror_and_holds():
    """US4: one bright draw into black, attack 0, hold 100, release 200. All outlets against the mirror; during the hold
    the value stays at the peak."""
    srcs = [tex(0.0), tex(1.0)] + [tex(0.0)] * 20
    g_outs, _ = dual_story("peak hold", "peak", 2, srcs, TOL, attack=0.0, hold=100.0, release=200.0)
    held = [float(o[0][..., 0].max()) for o in g_outs[1:6]]
    check("peak held through the first 5 draws after the flash (abs)", max(abs(h - 1.0) for h in held), TOL)
    check("peak is falling by draw 14", 0.0 if float(g_outs[14][0][..., 0].max()) < 0.9 else 1.0, 0.0)


def test_peak_hold_noise_matches_mirror():
    """Peak hold with per-channel independent noise: channels rise and fall on their own, the counter is shared."""
    srcs = [noise_tex(200 + i, 0.0, 1.0) for i in range(40)]
    dual_story("peak noise", "peak", 2, srcs, TOL, attack=15.0, hold=60.0, release=150.0)


# ------------------------------------------------------------------------------------------------------ Compressor and sidechain (Phase 3)

def test_comp_static_gain_ratio_4():
    """US3-1: a constant 0.8 gray, threshold 0.5, ratio 4, knee 0, attack and release 0, makeup 1: the output is the static
    curve T + (L - T) / R = 0.575 (G = 0.575 / 0.8), on all three channels, alpha 1."""
    o0, lv, gt, _ = gpu(tex(0.8), tex(0.0), mode=3.0, reseed=1.0, threshold=0.5, knee=0.0, ratio=4.0, attack=0.0, release=0.0)
    check("out0 is the static curve (abs)", float(np.abs(o0[..., :3] - 0.575).max()), TOL)
    check("out0 alpha is 1", float(np.abs(o0[..., 3] - 1.0).max()), 0.0)
    check("level is the detector luma (abs)", float(np.abs(lv[..., 0] - 0.8).max()), TOL)
    check("gate outlet is 0 in Compressor", float(np.abs(gt[..., :3]).max()), 0.0)


def test_comp_matches_mirror_on_noise():
    """US3: a noisy source through the compressor with a knee, makeup 1.2, attack 20 and release 100 ms, all outlets."""
    srcs = [noise_tex(300 + i, 0.0, 1.0) for i in range(40)]
    dual_story("comp noise", "comp", 3, srcs, 1e-4, threshold=0.4, knee=0.2, ratio=6.0, makeup=1.2, attack=20.0, release=100.0)


def test_sidechain_duck_and_release():
    """US3-2 / T052: in0 a constant 0.5 gray, in4 black for 4 draws, white for 6, black again for 14. Threshold 0.3, ratio 4,
    knee 0, attack 0, release 200 ms. Against the mirror, then the closed forms: white ducks in0 to 0.5 * 0.475 in one draw
    (y(1) = 0.3 + 0.7 / 4); after n black draws G = 1 - (1 - 0.475) * exp(-n * DT / 200)."""
    srcs = [tex(0.5)] * 24
    sides = [tex(0.0)] * 4 + [tex(1.0)] * 6 + [tex(0.0)] * 14
    g_outs, _ = dual_story("sidechain duck", "comp", 3, srcs, 1e-4, sides=sides,
                           threshold=0.3, knee=0.0, ratio=4.0, attack=0.0, release=200.0)
    check("ducked to 0.5 * 0.475 within one draw (abs)", abs(float(g_outs[4][0][..., 0].max()) - 0.5 * 0.475), 1e-4)
    worst = max(abs(float(g_outs[9 + n][0][..., 0].max()) - 0.5 * (1.0 - (1.0 - 0.475) * np.exp(-n * DT / 200.0)))
                for n in range(1, 15))
    check("recovery follows 1 - (1 - 0.475) exp(-t / release) (abs)", worst, 2e-4)


def test_unconnected_sidechain_follows_own_input():
    """FR-001 / T052: with src_sidechain 0 a bright texture on in4 changes nothing: the detector is in0."""
    a = gpu(tex(0.8), tex(0.0), side=tex(1.0), mode=3.0, reseed=1.0, threshold=0.3, knee=0.0, attack=0.0, release=0.0)
    b = gpu(tex(0.8), tex(0.0), side=tex(0.0), mode=3.0, reseed=1.0, threshold=0.3, knee=0.0, attack=0.0, release=0.0)
    check("in4 ignored when not connected (abs)", float(max(np.abs(a[i] - b[i]).max() for i in range(3))), 0.0)


# ------------------------------------------------------------------------------------------------------ small sizes, containment, reset (Phase 4)
# Sizes: the bench sizes in1 (the `r draw` stand-in), in2, in3 and in4 alike, so the pix's output follows the input. That
# shows the SHADER is per-texel independent at 1x1 and 128x1. It does NOT show what the shipped patcher does: there
# render_dim sets the output to the render size (T060, plan ADR-7).

def row_tex(seed, w=128, lo=0.0, hi=1.0):
    t = np.random.default_rng(seed).uniform(lo, hi, (1, w, 4)).astype(F32)
    t[..., 3] = 1.0
    return t


def test_nonfinite_input_is_contained():
    """FR-010: a NaN and an Inf in the SOURCE: every outlet and the state stay finite in all four modes, the bad texel reads as
    0 (the codebox's zap), its neighbours are untouched."""
    src = noise_tex(9, 0.2, 0.8)
    bad = src.copy()
    bad[2, 3, 0] = np.nan
    bad[6, 7, 1] = np.inf
    for num in (0, 1, 2, 3):
        outs = gpu(bad, noise_tex(10, 0.2, 0.8), mode=float(num), attack=0.0, release=0.0)
        for k, o in enumerate(outs):
            note(f"mode {num} outlet {k + 1}: non-finite texels", float((~np.isfinite(o)).sum()))
        check(f"mode {num}: outputs and state finite", float(not all(np.isfinite(o).all() for o in outs)), 0.0)
    o0, _, _, _ = gpu(bad, bad, mode=0.0, attack=0.0, release=0.0)
    check("Slew: NaN texel reads as 0 (abs)", float(abs(o0[2, 3, 0])), 1e-6)
    check("Slew: Inf texel reads as 0 (abs)", float(abs(o0[6, 7, 1])), 1e-6)
    check("Slew: neighbour untouched (abs)", float(abs(o0[2, 4, 0] - src[2, 4, 0])), 1e-6)


def test_reset_reseeds_from_the_next_frame():
    """FR-011: after 10 draws of white, reseed 1 with a black source gives black on that draw (not a ramp from white), and the
    follower then stays at black."""
    outs = story(tex(1.0), 10, tex(1.0), attack=0.0, release=2000.0)
    st = outs[-1]
    o0, _, _, st2 = gpu(tex(0.0), st, attack=0.0, release=2000.0, reseed=1.0)
    check("reseed: out0 is the new source (abs)", float(np.abs(o0[..., :3]).max()), 1e-6)
    o0b, _, _, _ = gpu(tex(0.0), st2, attack=0.0, release=2000.0)
    check("after the reseed the follower stays at black (abs)", float(np.abs(o0b[..., :3]).max()), 1e-6)


def test_small_sizes_match_mirror_per_element():
    """US5 / FR-012: a 1x1 and a 128x1 texture through Slew, Gate, Peak hold and Compressor, all outlets against the mirror,
    each element with its own history (a different value per column per draw)."""
    for (h, w) in ((1, 1), (1, 128)):
        srcs = [row_tex(400 + i, w).reshape(h, w, 4) for i in range(16)]
        for name, num, kw in (("slew", 0, dict(attack=30.0, release=120.0)),
                              ("gate", 1, dict(hold=40.0, attack=10.0, release=60.0, floor_gain=0.1)),
                              ("peak", 2, dict(attack=10.0, hold=50.0, release=100.0)),
                              ("comp", 3, dict(threshold=0.4, knee=0.1, ratio=4.0, attack=10.0, release=80.0))):
            dual_story(f"{w}x{h} {name}", name, num, srcs, TOL_POW, **kw)


def test_elements_do_not_leak_into_neighbours():
    """US5-1: a 128x1 in which only every other column is white, Slew with attack 0 and release 500: the dark columns stay at
    the dark value through 8 draws (no smearing along the row)."""
    src = np.full((1, 128, 4), 0.2, F32)
    src[0, ::2, :3] = 1.0
    src[..., 3] = 1.0
    outs = story(src, 8, src.copy(), attack=0.0, release=500.0)
    check("dark columns unchanged (abs)", float(np.abs(outs[-1][0, 1::2, :3] - 0.2).max()), TOL)
    check("white columns unchanged (abs)", float(np.abs(outs[-1][0, ::2, :3] - 1.0).max()), TOL)


if __name__ == "__main__":
    sys.exit(run(globals()))
