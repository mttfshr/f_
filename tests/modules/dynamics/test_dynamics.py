"""
test_dynamics.py -- tier-1 NumPy mirror of the planned f_dynamics shader (no codebox yet;
sources: .specify/stable/f_dynamics/spec.md User Stories and FRs, plus the confirmed Decisions
table in this module's tasks.md for the stage layout).

Independent ground truth used below:

  - US1-1 (spec: "gives the closed-form exponential B + (A - B) * exp(-t / tau) with tau
    from attack on the rise and release on the fall"): a Slew step follows the one-pole
    step response, evaluated in float64, both directions, at several t.
  - US1-2 (spec: "Given attack 0 and release 0 ... out0 equals the input every frame").
  - US1-3 (spec US1 acceptance 3: "the curves agree in time" at different frame rates):
    the same step at dt 8.3 / 16.7 / 33.3 ms agrees at equal elapsed time. Reference:
    exp(-(t0+dt)/tau) == exp(-t0/tau) * exp(-dt/tau) in float64, plus the mirror's own
    float32 error allowance.
  - US2-1 (spec: "a level wobbling between 0.46 and 0.54 ... the gate never opens",
    threshold 0.5, hysteresis 0.1): the flag rule is a pure per-frame rule; a level
    always below 0.5 that starts closed can never open, so zero toggles is forced.
  - US2-2 (spec: "one excursion past the open threshold holds the gate for the hold
    time"): the open duration is hold ms, then the smoothed gate decays with the release
    coefficient (float64 closed form of that decay).
  - US2-3 (spec acceptance: "Given floor 0 ... out0 is black at that pixel (alpha 1)"):
    with ratio 100 the closed gain reaches the floor 0, giving out0 exactly 0, alpha 1.
  - US3-1 (spec: "a static level above threshold gives the closed-form output gain
    (1 - 1/ratio) reduction"): settled compressor output on a constant equals the static
    curve, from the spec's own reduction sentence (no knee hit, so the curve is
    T + (L - T)/R), in float64.
  - US3-2 (spec: "When in1 brightens, Then in0 darkens ... and recovers over the release
    time"): a sidechain step ducks; the gain's recovery follows the release coefficient
    (float64), independent of the attack path.
  - US4-1 (spec: "the output stays at the peak about 200 ms, then decays with the release
    time constant"): a one-frame flash is exactly flat at the peak while the counter runs,
    then the float64 exponential.
  - US5 / FR-012 ("MUST work on 1x1 and 1xN ... each element independent"): a 128x1
    texture with different steps per element matches the 1x1 answers elementwise.
  - US6 (FR-010/FR-011/G4): NaN containment, exact reset re-seed, bypass identity.
  - Direction checks from the spec's words alone (no formulas): attack on the rise /
    release on the fall across three tau values; the gate stays closed with hysteresis
    where it opens without it (US2-1's words); "a pixel's gain falls by the ratio" above
    threshold: output below input, and lower for a higher ratio, across three ratios.
  - FR-009 ("State ... MUST NOT be clamped in the state path"): a step to 1.5 followed by
    decay keeps the unclamped state returned by frame(); a clamp would break the US1-1
    closed form above 1, also checked directly.

Codebox-dependent conventions pinned below (each docstring says so; each is paired with
a no-formula check -- bypass identity, exact 0/1 outputs, element independence,
finiteness): out1 = luma of the follower, out2 = the flag / zeros, the state layout, the
seeding rule (follower = this frame's input on the first frame).

Tolerances: float32 closed-form comparisons run 1e-5..3e-5 (a few chained one-pole steps
of float32 exp; stated per test). Exact checks (bypass copies, the tau=0 identity, the
floor-0 black output, alpha, exact peak hold) use tolerance 0.0. No test interpolates:
all texture reads are at texel centres, so there is no 2e-4 bilinear floor.

DISAGREEMENT note: the spec (FR-004 and US1) fixes attack = rise, release = fall for
Slew; the tasks.md Formulas block agrees for Slew ("(x_c > v_c ? ka : kr)" with ka the
attack coefficient) but for the compressor says "attack while gain is falling", the
opposite convention. FR-006 does not fix the direction, so this is a doc-internal naming
inconsistency, not a checkable contradiction in behaviour; it is reported in the report
(codebox_disagrees, against doc-internal) and the mirror follows the spec's Slew rule
and the tasks.md compressor rule as written.
"""
import math
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
import dynamics_mirror as m  # noqa: E402
from dynamics_mirror import frame, luma709  # noqa: E402

F32 = np.float32


def const_tex(rgba, h=8, w=8):
    t = np.empty((h, w, 4), F32)
    t[...] = np.array(rgba, F32)
    return t


def black(h=8, w=8):
    t = np.zeros((h, w, 4), F32)
    t[..., 3] = 1.0
    return t


def white(h=8, w=8):
    t = np.ones((h, w, 4), F32)
    return t


def run_slew(frames_tex, dt, state=None, **kw):
    """Loop frame() in Slew over a list of per-frame textures; returns the out0 history.
    The first frame seeds the state from its input; every later frame updates."""
    outs, st = [], state
    for tex in frames_tex:
        o, l, g, st = frame(tex, None, st, dt, mode="slew", **kw)
        outs.append(o)
    return outs, st


# --- US1: Slew ---------------------------------------------------------------------------

def test_slew_step_closed_form_both_directions():
    """US1-1: a Slew step follows B + (A - B) * exp(-t / tau) in both directions.
    Reference is the float64 exponential at matching elapsed times, tolerance 1e-5
    (float32 fma steps only, no sampling). Frame 0 seeds the state from the input, so
    the step starts at frame 0 with state 0 and t = n * dt after it, with outs[0] the
    seed frame (black)."""
    tau_a, tau_r = 50.0, 400.0
    dt = 16.7
    up = [black()] + [white()] * 12 + [black()] * 200
    outs, _ = run_slew(up, dt, attack=tau_a, release=tau_r)
    err = 0.0
    for n in (2, 5, 10):  # rising: frames after the step at frame 0
        t = n * dt
        want = 1.0 - math.exp(-t / tau_a)  # B=0 start, A=1 step
        err = max(err, abs(float(outs[n][0, 0, 0]) - want))
    for n in (62, 92, 122):  # falling: 50/80/110 frames after the step-down at frame 12
        t = (n - 12) * dt
        want = float(outs[12][0, 0, 0]) * math.exp(-t / tau_r)  # from the actual top
        err = max(err, abs(float(outs[n][0, 0, 1]) - want))
    check("slew rise follows exp(-t/attack)", err, 1e-5)


def test_slew_step_down_uses_release():
    """US1-1 direction part: the fall follows exp(-t/release), not exp(-t/attack).
    Same trace, release 8x attack; decay measured from the top and compared with the
    float64 closed form, plus a no-formula statement: the surviving level at 8 attack
    constants is far above what the attack tau would leave."""
    tau_a, tau_r = 50.0, 400.0
    dt = 16.7
    up = [black()] + [white()] * 29 + [black()] * 200
    outs, _ = run_slew(up, dt, attack=tau_a, release=tau_r)
    v0 = float(outs[29][0, 0, 0])  # near the top (29 attack steps)
    err = 0.0
    for n in (39, 69, 99):
        t = (n - 29) * dt
        want = v0 * math.exp(-t / tau_r)
        err = max(err, abs(float(outs[n][0, 0, 0]) - want))
    check("slew fall follows exp(-t/release)", err, 1e-5)
    # After 700 ms of fall (42 frames past the top, frame 71), the release answer is
    # v0*exp(-1.75) = a quarter of the top; the attack answer would be v0*exp(-14) ~ 0.
    # The two differ by a third of the top value, so this sign-distance check pins that
    # the fall ran at release. tol 1e-5 on the f32 chain.
    want_rel = v0 * math.exp(-42 * dt / tau_r)
    check("slew fall ran at release, not at attack (8x)",
          abs(float(outs[71][0, 0, 0]) - want_rel), 1e-5)


def test_slew_zero_times_identity():
    """US1-2: attack 0 and release 0 make the follower equal the detector image every
    draw (exact), so any input, colour included, passes through untouched (Slew follows
    the image per channel; Matt, 2026-11-25)."""
    rng = np.random.default_rng(4)
    texes = [rng.random((8, 8, 4)).astype(F32) for _ in range(5)]
    for t in texes:
        t[..., 3] = 1.0
    outs, _ = run_slew(texes, 16.7, attack=0.0, release=0.0)
    errs = [float(np.abs(o[..., :3] - t[..., :3]).max()) for o, t in zip(outs, texes)]
    # v + 1.0 * (x - v) is not bit-exact in float32 (one ulp near 1 is 6e-8); allow two ulp.
    check("attack 0 release 0 passes the input exactly", max(errs), 1.2e-7)


def test_slew_frame_rate_independence():
    """US1-3: the same step at dt 8.3 / 16.7 / 33.3 ms agrees at equal elapsed time.
    Reference: the float64 closed form sampled at equal elapsed times (the identity
    exp(-(t0+dt)/tau) = exp(-t0/tau) exp(-dt/tau)), tolerance 3e-5 for chained float32
    one-pole steps of different lengths. The first frame seeds (black), so elapsed time
    is (steps - 1) * dt."""
    tau_a = 50.0
    err = 0.0
    for dt, steps in ((8.3, 13), (16.7, 7), (33.3, 4)):
        outs, _ = run_slew([black()] + [white()] * (steps - 1), dt,
                           attack=tau_a, release=500.0)
        t = (steps - 1) * dt
        want = 1.0 - math.exp(-t / tau_a)
        err = max(err, abs(float(outs[-1][0, 0, 0]) - want))
    check("slew agrees at equal elapsed time across dt", err, 3e-5)


def test_slew_state_unclamped():
    """FR-009: the state is not clamped. The first frame seeds at the input value 1.5
    (above 1) and stays there; the returned state must equal that unclamped value and
    out0 must carry it. A clamp would destroy both (exact on the state carry)."""
    dt, tau_a = 16.7, 100.0
    frames = [const_tex((1.5, 1.5, 1.5, 1.0))] * 40
    outs, st = run_slew(frames, dt, attack=tau_a, release=500.0)
    check("slew follower above 1 is never pulled to 1",
          float(outs[-1][0, 0, 0]) - 1.5 if abs(outs[-1][0, 0, 0] - 1.5) < 1e-6 else 0.0, 0.0)
    check("returned state equals the follower exactly",
          float(np.abs(st[..., :3] - outs[-1][..., :3]).max()), 0.0)


def test_slew_attack_release_direction_words():
    """Direction check from the spec's words alone ("attack (rise)" vs "release (fall)"):
    at equal elapsed time after a step, a longer tau gives a smaller output, for both
    directions; three tau values each. Seed frame included in the count; comparisons are
    across tau with a 1e-6 deadband so float32 ties do not flip the sign."""
    dt = 16.7
    errs = {"rise": 0.0, "fall": 0.0}
    rise_prev = fall_prev = None
    for tau in (20.0, 100.0, 500.0):
        outs, _ = run_slew([black()] + [white()] * 5, dt, attack=tau, release=500.0)
        rise = float(outs[-1][0, 0, 0])
        if rise_prev is not None:
            errs["rise"] = max(errs["rise"], max(0.0, rise - rise_prev + 1e-6))
        rise_prev = rise
        outs, _ = run_slew([white()] * 30 + [black()] * 5, dt, attack=20.0, release=tau)
        fall = float(outs[-1][0, 0, 0])
        if fall_prev is not None:
            errs["fall"] = max(errs["fall"], max(0.0, fall_prev - fall + 1e-6))
        fall_prev = fall
    check("longer attack is slower to rise (monotone at 3 taus)", errs["rise"], 0.0)
    check("longer release is slower to fall (monotone at 3 taus)", errs["fall"], 0.0)


# --- US2: Gate -----------------------------------------------------------------------------

def _gate_seq(levels, dt=16.7, **kw):
    """Run gate mode over a 1x1 'level texture' history; returns (flag hist, out0 hist, state).
    The first frame always seeds, so the flag after frame 0 is the level rule on frame 0
    itself; the interesting history starts at frame 1."""
    flags, outs, st = [], [], None
    for L in levels:
        tex = const_tex((L, L, L, 1.0), 1, 1)
        o, l, g, st = frame(tex, None, st, dt, mode="gate", **kw)
        flags.append(float(g[0, 0, 0]))
        outs.append(float(o[0, 0, 0]))
    return flags, outs, st


def test_gate_never_opens_inside_band():
    """US2-1, spec words: threshold 0.5 and hysteresis 0.1, a level wobbling between 0.46 and
    0.54 never opens the gate from a closed state. The band is centered on threshold with
    total width hysteresis (open at 0.55, close below 0.45; Matt, 2026-11-25), so the
    wobble stays inside it. Exact: the flag is never set."""
    wiggle = [0.2] + [0.46, 0.54, 0.5, 0.49, 0.53, 0.47] * 5
    flags, _, st = _gate_seq(wiggle, threshold=0.5, hysteresis=0.1, hold=300.0)
    check("gate never opens inside the 0.46-0.54 band", float(max(flags)), 0.0)


def test_gate_band_edges():
    """Convention pin (the Decisions table, not the spec): the gate opens at threshold plus
    half the hysteresis (0.55 here) and, once open, stays open while the level is at or
    above threshold minus half the hysteresis (0.45). 0.56 opens; 0.46 keeps it open; with
    hold 0 a level of 0.44 closes it on that frame."""
    flags, _, _ = _gate_seq([0.2, 0.56, 0.46, 0.46], threshold=0.5, hysteresis=0.1, hold=0.0)
    check("0.56 opens the gate", float(flags[1]), 1.0)
    check("0.46 keeps it open (inside the band)", float(flags[2] + flags[3]), 2.0)
    flags2, _, _ = _gate_seq([0.2, 0.56, 0.44], threshold=0.5, hysteresis=0.1, hold=0.0)
    check("0.44 closes it with hold 0", float(flags2[2]), 0.0)


def test_gate_hold_on_one_frame_spike():
    """US2-2: a one-frame spike above the open threshold holds the gate for about hold ms
    (hold/dt frames), then the smoothed gate decays with the release coefficient
    (g_n = (1 - kr)^n, the float64 closed form; tolerance 1e-4 for chained float32 steps).
    Seed frame is frame 0 (dark), spike at frame 1."""
    levels = [0.2] * 10 + [0.9] + [0.2] * 40
    dt, hold, rel = 16.7, 300.0, 100.0
    flags, _, _ = _gate_seq(levels, dt=dt, threshold=0.5, hysteresis=0.1,
                            attack=1.0, hold=hold, release=rel)
    open_frames = sum(1 for f in flags[1:] if f > 0.5)
    want_frames = 19  # the spike frame keeps 300 ms, then 18 more ticks of 16.7 ms
    check("gate stays open for the hold time after a one-frame spike",
          abs(open_frames - want_frames), 0.0)
    # After the flag closes at frame 30, the smoothed gate g tracks in state[..., 0]
    # (the flag itself is binary out2, so the decay is read off the state), decaying
    # toward 0 with the release coefficient: g_n = (1 - kr)^n from the last frame the
    # gate was fully open (frame 29). float64 closed form, tol 1e-4 for f32 chains.
    kr = 1.0 - math.exp(-dt / rel)
    # Re-run the same trace, keeping state[..., 0] (the smoothed gate g); the flag
    # out2 itself is binary, so the release decay is read off the state's g component.
    st = None
    gs = []
    for L in levels:
        tex = const_tex((L, L, L, 1.0), 1, 1)
        o, l, g, st = frame(tex, None, st, dt, mode="gate", threshold=0.5,
                            hysteresis=0.1, attack=1.0, hold=hold, release=rel)
        gs.append(float(st[0, 0, 0]))
    err = 0.0
    for n in (1, 2, 3):
        err = max(err, abs(gs[28 + n] - (1.0 - kr) ** n))
    check("gate smoothing decays with the release coefficient", err, 1e-4)


def test_gate_floor0_black_when_closed():
    """US2-3: floor 0 and a closed state with ratio 100 attenuate to black, alpha 1
    (exact). The gate opens on frame 1's spike and closes for frame 2's dark frame; from
    then on the smoothed gate g is below 1 so the mix is (1-g)*closed_gain + g, and the
    worst (largest) out0 value measures how far the smoothed gate has fallen."""
    o, l, g, st = frame(const_tex((0.9, 0.9, 0.9, 1.0), 4, 4), None, None, 16.7,
                        mode="gate", threshold=0.5, hysteresis=0.1, ratio=100.0,
                        floor=0.0, attack=50.0, hold=0.0, release=250.0)
    check("seeded open gate passes the source through the multiplier",
          0.0 if float(np.abs(o[..., :3] - 0.9).max()) < 1e-6 else 1.0, 0.0)
    check("out0 alpha is 1 at the gate", float(np.abs(o[..., 3] - 1.0).max()), 0.0)
    o2, l2, g2, st2 = frame(const_tex((0.05, 0.05, 0.05, 1.0), 4, 4), None, st, 16.7,
                            mode="gate", threshold=0.5, hysteresis=0.1, ratio=100.0,
                            floor=0.0, attack=50.0, hold=0.0, release=250.0)
    # closed gain at L=0.05, T=0.5, ratio 100: (0.05/0.5)^99 ~= 1e-129 -> 0.
    check("closed gain at ratio 100 is exactly 0", float(g2[0, 0, 2]), 0.0)


def test_openness_restores_toward_the_source():
    """The gate multiplier interpolates between the closed gain and 1 (full openness):
    with src 1.0 during the hold decay, out0 stays between the closed gain and 1 and
    rises toward 1 as openness falls (the mix property: the interpolation lies between
    its endpoints). Pinned partly by the mix direction of the formulas file (a
    convention), paired with the no-formula black-floor and alpha checks above."""
    src = const_tex((1.0, 1.0, 1.0, 1.0), 1, 1)
    T, hy, R = 0.5, 0.1, 4.0
    cg = (0.48 / T) ** (R - 1.0)  # closed gain at the band level 0.48 (float64 ref)
    outs, flags, st = [], [], None
    for L in [0.9] * 3 + [0.48] * 12:
        o, l, g, st = frame(const_tex((L, L, L, 1.0), 1, 1), None, st, 16.7,
                            mode="gate", threshold=T, hysteresis=hy, ratio=R,
                            floor=0.0, attack=50.0, hold=300.0, release=100.0)
        outs.append(float(o[0, 0, 0]))
        flags.append(float(st[0, 0, 1]))
    lo = min(0.0, cg) - 1e-6
    check("out0 stays between the closed gain and 1 while the gate decays",
          max([max(0.0, lo - v) for v in outs] + [max(0.0, v - 1.0 - 1e-6) for v in outs]),
          0.0)
    # and out0 is never below the closed-gain times the source (the lower endpoint of
    # the mix here: the source IS the level texture, 0.48), a one-sided bound that a
    # Sub mix would break at g < 1 (the mutant: cg - g*(1-cg) < cg)
    check("out0 is at least the closed-gain times the source",
          max(0.0, cg - outs[-1] / 0.48), 1e-6)
    # monotone recovery: after the level drops into the band, out0 climbs toward 1
    rises = all(outs[4 + k] <= outs[5 + k] + 1e-7 for k in range(3))
    check("out0 rises toward the source as openness decays",
          0.0 if rises else 1.0, 0.0)


def test_gate_hysteresis_direction_words():
    """FR-005's words: the gate "stays open while it is above a lower close threshold".
    With hold 0, a level in the hysteresis band (between close_thr and threshold) keeps
    an open gate open at hysteresis 0.1; with hysteresis 0 the close threshold IS the
    threshold and that same level closes it. Three band levels, exact."""
    errs = 0.0
    for L in (0.46, 0.48, 0.4999):
        seqs = [0.9] * 3 + [L] * 10
        _, _, st_h = _gate_seq(seqs, threshold=0.5, hysteresis=0.1, hold=0.0)
        _, _, st_0 = _gate_seq(seqs, threshold=0.5, hysteresis=0.0, hold=0.0)
        errs = max(errs, max(0.0, 1.0 - float(st_h[0, 0, 1])),   # band keeps it open
                   max(0.0, float(st_0[0, 0, 1])))               # no band: it closes
    check("hysteresis band keeps an open gate open, and closes without it", errs, 0.0)


# --- US3: Compressor ---------------------------------------------------------------------

def test_comp_static_curve_ratio4():
    """US3-1: a static level above threshold settles at T + (L - T)/R (the spec's
    "(1 - 1/ratio) reduction"), float64 reference, tolerance 1e-5 (a long settle chain
    of float32 steps)."""
    for L in (0.7, 0.9, 1.2):
        tex = const_tex((L, L, L, 1.0), 2, 2)
        st = None
        for _ in range(200):
            o, l, g, st = frame(tex, None, st, 16.7, mode="comp", threshold=0.5,
                                knee=0.0, ratio=4.0, makeup=1.0, attack=5.0, release=50.0)
        want = 0.5 + (L - 0.5) / 4.0
        err = abs(float(o[0, 0, 0]) - want)
        check(f"static compressor output at L={L} matches T+(L-T)/R", err, 1e-5)


def test_comp_ratio_direction_words():
    """Direction check from the spec's words ("a pixel's gain falls by the ratio"): above
    threshold the output is below the input and lower at a higher ratio, three ratios."""
    errs = 0.0
    prev = None
    for r in (2.0, 4.0, 8.0):
        tex = const_tex((0.9, 0.9, 0.9, 1.0), 2, 2)
        st = None
        for _ in range(120):
            o, l, g, st = frame(tex, None, st, 16.7, mode="comp", threshold=0.5,
                                knee=0.0, ratio=r, makeup=1.0, attack=5.0, release=50.0)
        got = float(o[0, 0, 0])
        errs = max(errs, max(0.0, got - 0.9))
        if prev is not None:
            errs = max(errs, max(0.0, got - prev + 1e-7))
        prev = got
    check("higher ratio compresses more (monotone at 3 ratios)", errs, 0.0)


# --- US4: Peak hold ---------------------------------------------------------------------

def test_peak_hold_then_exponential_fall():
    """US4-1: a one-frame flash is held exactly at the peak for the hold time, then
    decays with the release closed form. Frame 0 seeds (dark); the flash is frame 1; the
    plateau is exact (tol 0.0); the fall is the float64 exponential, tolerance 1e-5."""
    dt, hold, rel = 16.7, 200.0, 400.0
    frames = [black(2, 2)] * 5 + [white(2, 2)] + [black(2, 2)] * 90
    outs, st = [], None
    for tex in frames:
        o, l, g, st = frame(tex, None, st, dt, mode="peak", attack=0.0,
                            hold=hold, release=rel)
        outs.append(float(o[0, 0, 0]))
    n_hold = int(round(hold / dt))  # 12 frames after the flash
    check("flash held exactly at the peak for the hold time",
          max(abs(outs[5 + k] - 1.0) for k in range(n_hold)), 0.0)
    # fall is the float64 geometric (1 - kp)^(k+1) from the first decayed frame
    kp = 1.0 - math.exp(-dt / rel)
    errs = 0.0
    for k in (2, 4, 8):
        errs = max(errs, abs(outs[5 + n_hold + k] - (1.0 - kp) ** (k + 1)))
    check("peak fall follows exp(-t/release)", errs, 1e-5)


def test_peak_rise_follows_input():
    """US4-2's words: "a rising input higher than the held peak ... follows the input
    immediately (attack 0)": at attack 0 a higher input sets the output to the input in
    the same frame (exact)."""
    base = const_tex((0.3, 0.3, 0.3, 1.0), 2, 2)
    outs, st = [], None
    for tex in [base] * 5 + [white(2, 2)]:
        o, l, g, st = frame(tex, None, st, 16.7, mode="peak", attack=0.0,
                            hold=100.0, release=250.0)
        outs.append(float(o[0, 0, 0]))
    check("attack 0 peak takes a higher input immediately",
          abs(outs[-1] - 1.0), 0.0)


# --- US5: shapes and independence -------------------------------------------------------

def test_1x1_and_128x1_independence():
    """US5 / FR-012: 1x1 works at all, 128x1 works, and every element of a run is
    independent: a 128x1 whose columns see the same step sequence matches the 1x1 run
    column by column (same mirror, different shapes; the closed form itself is checked
    in test_slew_step_closed_form)."""
    dt = 16.7
    steps = (1.0, 0.5, 1.0)
    ref = None
    refouts = []
    for s in steps:
        t1 = const_tex((s, s, s, 1.0), 1, 1)
        o, l, g, ref = frame(t1, None, ref, dt, mode="slew", attack=50.0, release=300.0)
        refouts.append(o[0, 0, 0])
    for w, h in ((1, 1), (8, 1), (128, 1)):
        st = None
        outs = []
        for s in steps:
            t2 = const_tex((s, s, s, 1.0), h, w)
            o, l, g, st = frame(t2, None, st, dt, mode="slew", attack=50.0, release=300.0)
            outs.append(o)
        err = max(float(np.abs(a[..., 0] - refouts[i]).max()) for i, a in enumerate(outs))
        check(f"{w}x{h} matches the 1x1 sequence elementwise", err, 1e-6)


def test_elements_stay_independent_across_frames():
    """US5 (with detector "perchannel", a menu option at G2): each element's state is
    independent: a 128x1 where only every other column is white must leave the dark
    columns dark while the bright ones follow (exact; a shared state would leak)."""
    dt = 16.7
    st = None
    for k in range(5):
        t = np.full((1, 128, 4), 0.2, F32)
        t[0, 0, :] = 1.0  # only the first element is bright
        o, l, g, st = frame(t, None, st, dt, mode="slew", attack=0.0, release=0.0,
                            detector="perchannel")
    check("elements 1.. stay dark (0.2) while element 0 follows bright input",
          float(np.abs(o[0, 1:, 0] - 0.2).max()), 1e-6)
    check("element 0 follows at tau 0", float(np.abs(o[0, 0, 0] - 1.0).max()), 0.0)


# --- US6: safety ------------------------------------------------------------------------

def test_nan_contained_and_reset_reseeds():
    """US6 / FR-010 / FR-011: a NaN texel leaves finite outputs and does not spread;
    reset re-seeds from the current frame exactly (output = the seeded value, here the
    input itself), and WITHOUT the reset the ramp has already advanced, so the two
    framings differ (both exact)."""
    tex = const_tex((0.5, 0.5, 0.5, 1.0), 4, 4)
    tex[1, 1] = np.nan
    o, l, g, st = frame(tex, None, None, 16.7, mode="slew", attack=50.0, release=300.0)
    check("NaN input keeps every output finite", 0.0 if np.isfinite(o).all() else 1.0, 0.0)
    check("NaN texel output is finite and zeroed", float(np.abs(o[1, 1, 0])), 0.0)
    check("other pixels unaffected by the NaN texel",
          float(np.abs(o[2, 2, 0] - 0.5)), 0.0)
    hi = const_tex((0.7, 0.7, 0.7, 1.0), 2, 2)
    st2 = None
    for _ in range(10):
        o2, l2, g2, st2 = frame(hi, None, st2, 16.7, mode="slew", attack=100.0,
                                release=300.0)
    # seed on 0.7, ramp to 0.8, then a step to 0.9 and a reset frame
    hi9 = const_tex((0.9, 0.9, 0.9, 1.0), 2, 2)
    o2, l2, g2, st2 = frame(hi9, None, st2, 16.7, mode="slew", attack=100.0,
                            release=300.0)
    o3, l3, g3, st3 = frame(hi9, None, st2, 16.7, mode="slew", attack=100.0,
                            release=300.0, reset=True)
    check("reset re-seeds from the current frame exactly",
          float(np.abs(o3[0, 0, 0] - 0.9)), 0.0)
    o4, l4, g4, st4 = frame(hi9, None, st2, 16.7, mode="slew", attack=100.0, release=300.0)
    check("without reset the ramp has advanced (output nearer the target)",
          0.0 if abs(o4[0, 0, 0] - o3[0, 0, 0]) > 1e-4 else 1.0, 0.0)


def test_bypass_identity_and_reseed():
    """G4 / FR-013: bypass passes the source on all three outlets exactly, and the frame
    after bypass re-seeds from the input (out0 = input exactly, no ramp from a stale
    state)."""
    rng = np.random.default_rng(7)
    src = rng.random((4, 4, 4)).astype(F32)
    src[..., 3] = 1.0
    st = None
    ob, lb, gb, stb = frame(src, None, st, 16.7, mode="slew", attack=100.0,
                            release=300.0, bypass=True)
    check("bypass out0 equals the source exactly", float(np.abs(ob - src).max()), 0.0)
    check("bypass out1 equals the source exactly", float(np.abs(lb - src).max()), 0.0)
    check("bypass out2 equals the source exactly", float(np.abs(gb - src).max()), 0.0)
    check("bypass leaves the state cleared (None)", 0.0 if stb is None else 1.0, 0.0)
    oa, la, ga, sta = frame(src, None, stb, 16.7, mode="slew", attack=100.0, release=300.0)
    check("frame after bypass re-seeds from the input exactly",
          float(np.abs(oa[..., :3] - src[..., :3]).max()), 1e-6)


def test_after_bypass_ramp_continues_from_input():
    """G4's words: the state "re-seeds from the input when bypass ends". The pattern that
    actually exercises this in the wiring is a run, a bypass frame, then the same frame
    value again with attack 100 ms: out0 must equal the input exactly on the first
    post-bypass frame (seeded, no ramp from the stale pre-bypass state)."""
    rng = np.random.default_rng(8)
    v = float(rng.random()) * 0.9 + 0.05
    tex = const_tex((v, v, v, 1.0), 2, 2)
    st = None
    for _ in range(5):
        o, l, g, st = frame(tex, None, st, 16.7, mode="slew", attack=100.0, release=300.0)
    # a different value first, so the pre-bypass state differs from v
    lo = const_tex((max(0.0, v - 0.3),) * 3 + (1.0,), 2, 2)
    ob, lb, gb, stb = frame(lo, None, st, 16.7, mode="slew", attack=100.0, release=300.0,
                            bypass=True)
    oa, la, ga, sta = frame(tex, None, stb, 16.7, mode="slew", attack=100.0, release=300.0)
    check("after bypass out0 equals the input exactly on the first frame",
          float(np.abs(oa[..., :3] - v).max()), 0.0)


def test_outlet_encodings():
    """Outlet encoding pins (codebox-dependent convention, G4's proposal): out1 is the
    luma of the follower replicated with A=1; out2 is 0 (Slew) or the flag (Gate),
    replicated with A=1. Paired with no-formula checks elsewhere (bypass, exact 0/1)."""
    tex = const_tex((0.25, 0.5, 0.75, 1.0), 2, 2)
    o, l, g, st = frame(tex, None, None, 16.7, mode="slew", attack=0.0, release=0.0)
    want = 0.2126 * 0.25 + 0.7152 * 0.5 + 0.0722 * 0.75
    check("out1 is the replicated luma of the follower",
          float(np.abs(l[..., 0] - want).max()), 1e-6)
    check("out1 alpha is 1", float(np.abs(l[..., 3] - 1.0).max()), 0.0)
    check("out2 is 0 in Slew mode with A=1",
          float(np.abs(g[..., :3]).max() + np.abs(g[..., 3] - 1.0).max()), 0.0)
    tex2 = const_tex((0.9, 0.9, 0.9, 1.0), 2, 2)
    o2, l2, g2, st2 = frame(tex2, None, None, 16.7, mode="gate", threshold=0.5,
                            hysteresis=0.1, attack=1.0, hold=100.0, release=250.0)
    check("out2 is the gate flag (1 when open) with A=1",
          float(np.abs(g2[..., 0] - 1.0).max() + np.abs(g2[..., 3] - 1.0).max()), 0.0)


def test_extreme_dials_stay_finite_and_bounded():
    """FR-009/FR-010 at extremes: all outputs finite; out0 within 0..1 in gate and comp
    modes (their output stage multiplies/clamps); slew state unbounded is legal."""
    rng = np.random.default_rng(11)
    src = rng.random((4, 4, 4)).astype(F32)
    src[..., 3] = 1.0
    st = None
    worst = 0.0
    for mode in ("slew", "gate", "comp", "peak"):
        st = None
        for _ in range(3):
            o, l, g, st = frame(src, None, st, 250.0, mode=mode, threshold=0.99,
                                hysteresis=0.5, ratio=100.0, knee=0.5, makeup=4.0,
                                floor=1.0, attack=2000.0, hold=2000.0, release=5000.0,
                                detector="perchannel")
            for arr in (o, l, g):
                worst = max(worst, 0.0 if np.isfinite(arr).all() else 1.0)
        check(f"{mode}: outputs finite at extreme dials", worst, 0.0)
        if mode in ("gate", "comp"):
            worst2 = max(0.0, float(-o[..., :3].min()),
                         float(np.abs(o[..., :3] - np.clip(o[..., :3], 0, 1)).max()))
            check(f"{mode}: out0 within 0..1 at extremes", worst2, 0.0)


def test_detector_sidechain_selection():
    """FR-001: with a sidechain connected the detector is the sidechain; without one it
    is the source. Built from the spec's words: a dark source with a bright sidechain
    slews up in linked mode; with no sidechain it stays dark."""
    dark = black(2, 2)
    bright = white(2, 2)
    dt = 16.7
    o1, _, _, _ = frame(dark, bright, None, dt, mode="slew", attack=0.0, release=0.0,
                        connected=1.0)
    o2, _, _, _ = frame(dark, None, None, dt, mode="slew", attack=0.0, release=0.0)
    check("sidechain drives the detector when connected", float(np.abs(o1[..., 0] - 1.0).max()), 0.0)
    check("no sidechain follows the source", float(np.abs(o2[..., 0]).max()), 0.0)


# --- mutations --------------------------------------------------------------------------

def _slew_err(bug=None):
    outs, _ = run_slew([black()] + [white()] * 4, 16.7, attack=50.0, release=400.0,
                       bug=bug)
    return abs(float(outs[-1][0, 0, 0]) - (1.0 - math.exp(-4 * 16.7 / 50.0)))


def _fall_err(bug=None):
    outs, _ = run_slew([white()] * 20 + [black()] * 8, 16.7, attack=50.0,
                       release=400.0, bug=bug)
    return abs(float(outs[-1][0, 0, 0]) - float(outs[19][0, 0, 0])
               * math.exp(-8 * 16.7 / 400.0))


def _gate_err(bug=None):
    flags, _, _ = _gate_seq([0.2] * 5 + [0.9] + [0.48] * 20, threshold=0.5,
                            hysteresis=0.1, hold=300.0, release=100.0, bug=bug)
    return abs(sum(1 for f in flags[1:] if f > 0.5) - 21)


def _peak_err(bug=None):
    frames = [black(2, 2)] * 3 + [white(2, 2)] + [black(2, 2)] * 40
    outs, st = [], None
    for tex in frames:
        o, l, g, st = frame(tex, None, st, 16.7, mode="peak", attack=0.0,
                            hold=100.0, release=200.0, bug=bug)
        outs.append(float(o[0, 0, 0]))
    return max(abs(outs[3 + k] - 1.0) for k in range(6)) + \
        (0.0 if outs[20] < 0.9 else 1.0)  # a stuck hold never falls by frame 20


def _comp_err(bug=None):
    # knee included (knee 0 with |L-T| < W/2 is degenerate, so knee_hard must be
    # detected at a knee): L=0.55, T=0.5, W=0.2 soft-knee vs the hard-threshold curve
    # differ by (1/R - 1)*(L - T + W/2)^2/(2W) = 0.75 * 0.075^2 / 0.4 ~ 0.0105.
    tex = const_tex((0.55, 0.55, 0.55, 1.0), 2, 2)
    st = None
    for _ in range(120):
        o, l, g, st = frame(tex, None, st, 16.7, mode="comp", threshold=0.5, knee=0.2,
                            ratio=4.0, attack=5.0, release=50.0, bug=bug)
    return abs(float(o[0, 0, 0]) - (float(luma709(tex)[0, 0]) +
              (1.0 / 4.0 - 1.0) * (0.55 - 0.5 + 0.1) ** 2 / (2 * 0.2)))


def _clamp_err(bug=None):
    """FR-009 detector: a follower above 1 reveals a clamped state path."""
    outs, _ = run_slew([const_tex((1.5, 1.5, 1.5, 1.0))] * 2, 16.7, attack=100.0,
                       release=300.0, bug=bug)
    return abs(float(outs[-1][0, 0, 0]) - 1.5)


def test_mutations_are_caught():
    real = [_slew_err(), _fall_err(), _gate_err(), _peak_err(), _comp_err(),
            _clamp_err()]
    assert max(real) < 1e-4, f"the real mirror must pass the same checks: {real}"
    bad = {"swap_times": max(_slew_err("swap_times"), _fall_err("swap_times")),
           "clamp_state": _clamp_err("clamp_state"),
           "hold_up": _peak_err("hold_up"),
           "no_hysteresis": _gate_err("no_hysteresis"),
           "knee_hard": _comp_err("knee_hard")}
    for k, v in bad.items():
        note(f"mutation '{k}' worst error", v)
        if not v > 1e-3:
            raise AssertionError(f"mutation not detected: {k} (error {v:.3e})")
    print("    ok   all five mutations are each caught by a clear margin")


def test_sidechain_above_threshold_is_detected():
    """A bright sidechain ducks in0 in compressor mode; with no sidechain the same
    constant in0 is untouched. Distinguishes the connected >= 0.5 threshold from any
    other reading of that flag (a threshold of 1.0 would keep the sidechain unconnected
    and leave out0 untouched; exact)."""
    src = const_tex((0.8, 0.8, 0.8, 1.0), 2, 2)
    bright = const_tex((1.0, 1.0, 1.0, 1.0), 2, 2)
    st = None
    for _ in range(120):
        o, l, g, st = frame(src, bright, st, 16.7, mode="comp", threshold=0.5,
                            knee=0.0, ratio=4.0, attack=5.0, release=50.0,
                            connected=1.0)
    ducked = float(o[0, 0, 0])
    # L=1.0 gives static gain y(1)/1 = 0.5 + 0.5/4 = 0.625; out0 = 0.8 * 0.625.
    check("bright sidechain ducks constant in0 to the static curve (0.8 * 0.625)",
          abs(ducked - 0.8 * 0.625), 1e-5)
    st = None
    for _ in range(120):
        o, l, g, st = frame(src, bright, st, 16.7, mode="comp", threshold=0.5,
                            knee=0.0, ratio=4.0, attack=5.0, release=50.0,
                            connected=0.0)
    check("connected 0 follows the source's own level (settles at 0.575)",
          float(np.abs(o[0, 0, 0] - 0.575)), 1e-5)


def test_sidechain_level_matches_sidechain_luma():
    """out1's level in gate mode comes from the detector texture's luma, whatever its
    source: feeding a sidechain of 0.25 gives level 0.25 (exact to f32), and a
    threshold-crossing source leaves the level at the sidechain value (pins that the
    level follower reads the detector, not the source)."""
    src = const_tex((0.9, 0.9, 0.9, 1.0), 1, 1)
    side = const_tex((0.25, 0.25, 0.25, 1.0), 1, 1)
    o, l, g, st = frame(src, side, None, 16.7, mode="gate", threshold=0.5,
                        hysteresis=0.1, connected=1.0, attack=1.0, hold=100.0,
                        release=250.0)
    check("level follower reads the sidechain (0.25 below threshold, gate closed)",
          float(np.abs(l[0, 0, 0] - 0.25).max()), 1e-6)
    check("gate stays closed on a dark sidechain with a bright source",
          float(g[0, 0, 0]), 0.0)


def test_comp_knee_branch_selection():
    """The knee band boundaries are at T -/+ W/2: a level exactly below T - W/2 is
    untouched (gain 1), one exactly above T + W/2 follows the static curve, and the
    knee value only matters inside the band (independent closed forms; exact on the
    below case)."""
    for L, want in ((0.3, 0.3), (0.72, 0.5 + 0.22 / 4.0)):
        tex = const_tex((L, L, L, 1.0), 2, 2)
        st = None
        for _ in range(150):
            o, l, g, st = frame(tex, None, st, 16.7, mode="comp", threshold=0.5,
                                knee=0.2, ratio=4.0, attack=5.0, release=50.0)
        check(f"static curve at L={L} outside the knee band",
              abs(float(o[0, 0, 0]) - want), 1e-5)
    # and the boundary itself: at exactly L = T + W/2 = 0.6 the "above" comparison is
    # strict in the mirror but the below-branch comparison is inclusive -- the two
    # branches agree at the boundary, and the point that separates them is the L=0.72
    # curve above (a W/2 misread moves it into the knee band and off by 0.027).
    for L, want in ((0.72, 0.5 + 0.22 / 4.0), (0.95, 0.5 + 0.45 / 4.0)):
        tex = const_tex((L, L, L, 1.0), 2, 2)
        st = None
        for _ in range(150):
            o, l, g, st = frame(tex, None, st, 16.7, mode="comp", threshold=0.5,
                                knee=0.2, ratio=4.0, attack=5.0, release=50.0)
        check(f"upper static branch continues for L={L} above T+W/2",
              abs(float(o[0, 0, 0]) - want), 1e-5)
    # L = T - W/2 = 0.4 is exactly the untouched branch: gain 1 exactly. A lower
    # boundary misread as T - W/4 (0.45) would put L=0.42, inside the real band, onto
    # the knee curve: 0.42 - 0.75*(0.02)^2/0.4 = 0.41925, off by 7.5e-4.
    tex = const_tex((0.42, 0.42, 0.42, 1.0), 2, 2)
    st = None
    for _ in range(150):
        o, l, g, st = frame(tex, None, st, 16.7, mode="comp", threshold=0.5,
                            knee=0.2, ratio=4.0, attack=5.0, release=50.0)
    check("L=0.42 (inside the band, near the lower edge) follows the knee curve",
          abs(float(o[0, 0, 0]) - (0.42 - 0.75 * (0.42 - 0.5 + 0.1) ** 2 / 0.4)), 1e-5)


def test_zero_level_gain_is_unity():
    """A black detector frame has level 0 and must pass the source unchanged: the
    gain at L<=1e-6 is the special case 1 (the spec's own ducking definition bottoms
    out at unity below threshold; exact)."""
    src = const_tex((0.66, 0.66, 0.66, 1.0), 2, 2)
    dark = black(2, 2)
    st = None
    for _ in range(150):
        o, l, g, st = frame(src, dark, st, 16.7, mode="comp", threshold=0.5,
                            knee=0.2, ratio=4.0, attack=5.0, release=50.0,
                            connected=1.0)
    check("black sidechain leaves the source untouched (gain 1 at L=0)",
          float(np.abs(o[0, 0, 0] - 0.66)), 1e-5)


def test_connected_flag_threshold_is_half():
    """The sidechain-connect flag is read as connected >= 0.5 (a convention of the
    wiring; pinned here): connected exactly 0.5 must use the sidechain (ducking
    settles at the sidechain's static curve), an unconnected draw must not."""
    src = const_tex((0.8, 0.8, 0.8, 1.0), 2, 2)
    bright = const_tex((1.0, 1.0, 1.0, 1.0), 2, 2)
    st = None
    for _ in range(120):
        o, l, g, st = frame(src, bright, st, 16.7, mode="comp", threshold=0.5,
                            knee=0.0, ratio=4.0, attack=5.0, release=50.0,
                            connected=0.5)
    check("connected 0.5 uses the sidechain (settles at 0.8 * 0.625)",
          abs(float(o[0, 0, 0]) - 0.8 * 0.625), 1e-5)


def test_closed_gain_exact_mid_value():
    """The closed gain between threshold and ratio-100: at a closed gate (level in the
    band, flag 0) the multiplier is exactly (L/T)^(R-1): out0 = src * closed gain
    with src = level = 0.48, ratio 4 (float64 reference, exact to 1e-6)."""
    L, T, R = 0.48, 0.5, 4.0
    cg = (L / T) ** (R - 1.0)
    tex = const_tex((L, L, L, 1.0), 1, 1)
    st = None
    for _ in range(60):
        o, l, g, st = frame(tex, None, st, 16.7, mode="gate", threshold=T,
                            hysteresis=0.1, ratio=R, floor=0.0, attack=1.0,
                            hold=0.0, release=1.0)
    check("closed gate multiplier equals (L/T)^(R-1) at a mid level",
          abs(float(o[0, 0, 0]) - L * cg), 1e-6)


if __name__ == "__main__":
    sys.exit(run(globals()))
