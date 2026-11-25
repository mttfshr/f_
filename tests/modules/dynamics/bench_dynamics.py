"""
bench_dynamics.py -- f_dynamics Phase 1 (T034): src/f_dynamics/codebox_state.gen (Slew) on the GPU through the codebox
bench, diffed against dynamics_mirror.frame. One draw per job: in1 the `r draw` bang stand-in (sized like the render, so
the output follows it), in2 the source, in3 last draw's state (the feedback the shipped patcher closes through `hold`).
A story over several frames is a Python loop that feeds each job's out4 (the state) to the next job's in3, because the
harness uploads inputs once per job. All four outlets are read back (float32).

Written offline 2026-11-25 (Claude); NOT RUN. Needs Max with tests/bench/bench.maxpat open and Matt's go.

Every Param is pinned in every job (the bench keeps a Param's last value between jobs and files): BASE below.
`mode` and `hold` are not Params yet (Phase 2).

Tolerances (INFERRED, to calibrate at the first run; each names its mechanism):
  TOL       one-pole update in float32 with exp() from the GPU: a few ulp per frame, accumulating over at most 24 frames;
            2e-5 allowed.
  TOL_EXACT outputs that are copies (bypass, seed): 0.

Run:  tests/bench.sh -q tests/modules/dynamics/bench_dynamics.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 163            # integers only

import paths as _paths  # noqa: F401  (puts the tests/lib folders on sys.path)

import numpy as np

import benchclient as bc
from harness import check, note, run
from dynamics_mirror import F32, frame as mirror_frame

CODE = (_paths.REPO / "src" / "f_dynamics" / "codebox_state.gen").read_text()
H, W = 16, 32
TOL = 2e-5
DT = 16.667

BASE = {"dt_ms": DT, "attack": 10.0, "release": 250.0, "reseed": 0.0, "bypass_gate": 0.0}


def tex(value, h=H, w=W):
    t = np.zeros((h, w, 4), F32)
    t[..., :3] = value
    t[..., 3] = 1.0
    return t


def noise_tex(seed, lo=0.0, hi=1.0):
    t = np.random.default_rng(seed).uniform(lo, hi, (H, W, 4)).astype(F32)
    t[..., 3] = 1.0
    return t


def gpu(src, state, **kw):
    """One draw on the GPU. Returns (out0, level, gate, state)."""
    params = dict(BASE)
    params.update(kw)
    outs, r = bc.run_pass(CODE, [tex(0.0), src, state], params=params, all_outputs=True)
    check("status ok", 0 if r["status"] == "ok" else 1, 0)
    return outs[0], outs[1], outs[2], outs[3]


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


if __name__ == "__main__":
    run(globals())
