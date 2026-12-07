"""
test_wavetable.py -- tier-1 NumPy mirror checks for the future f_wavetable codebox.

Ground truth: the spec's closed forms and acceptance scenarios
(.specify/stable/f_wavetable/spec.md), not the mirror and not the tasks.md Formulas block
(the Decisions table and Formulas are binding design inputs mirrored, but where a
direction or knee is stated only there the check pins a codebox-dependent convention
and is paired with a no-formula check; each such case says so in its docstring).

Tolerances: every interpolation tap in these runs is at a texel centre through
nearest(), so there is no bilinear weight floor; float32 gives about 1e-6 on a short
chain. Exact ends (clamps, position 0/1, blend ends) use 1e-6, exact identities
(out1 = 1 - out0) 0.0. The additive multi-harmonic check sums 16 terms in float32 and
gets 2e-5. The sine-table check interpolates a 128-tap table whose own interpolation
error is O((pi/128)^2): 1e-3.

Accumulate (User Story 9, proposed; the "US9" section below): state is carried across
frames in float32 and each step rounds once, so N steps drift by about N * 6e-8; checks
against float64 closed forms use 1e-5 (N <= 16) for phase, circular so the wrap seam is not
an error, and 2e-3 for an output read from the 128-tap sine table. Exact decisions (a reset
lands on the seed, a held gate resets once, a never-written state seeds) use 1e-6.
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
import gpu_sim as g  # noqa: E402
from wavetable_mirror import (wavetable, builtin_table, accumulate_step, accum_state,  # noqa: E402
                              never_written, wavetable_accum)

N = 32


def const_field(h, w, val=0.0):
    f = np.zeros((h, w), np.float32)
    f[...] = np.float32(val)
    return f


def ramp_x(h, w):
    """Ramp 0..1 across x, evaluated at texel centres in float64."""
    _, _, cx, _ = g.grid(h, w)
    return ((cx.astype(np.float64) + 0.5) / w).astype(np.float32)


def tex(h, w):
    t = g.texture(h, w)
    t[..., 3] = np.float32(1)
    return t


def Z(h=N, w=N):
    return const_field(h, w, 0.0)


def _lin_read(t4, phase):
    """Closed-form wrapped linear read of the 4-texel table in float64 (test-side
    transcription of the texel-centre interpolation the spec's scenario describes)."""
    t = np.asarray(t4, float)
    W = len(t)
    u = np.asarray(phase, float) * W - 0.5
    i0 = np.floor(u).astype(int)
    fx = u - np.floor(u)
    return t[i0 % W] * (1 - fx) + t[(i0 + 1) % W] * fx


# ---- US1: the wrapped table read ------------------------------------------------------

T4 = np.zeros((1, 4, 4), np.float32)
T4[0, :, 0] = [0, 1, 0, 1]
T4[0, :, 3] = np.float32(1)


def test_table_read_interpolates_with_wrap():
    """US1-1: a 4x1 table 0 1 0 1 at freq 1 is the linear interpolation between texel
    centres with wrap between the last and first texel. Independent: the closed form of
    a two-texel-centre interpolation, stated in the test, not read from the mirror:
    at x = 5/16 the phase is 1.25, between centres 0.125 (value 0) and 0.375 (value 1),
    t = 0.5 -> 0.5; at the last texel centre (x = 31/32) the phase is 3.875, between
    centres 3.625 (1) and the WRAPPED 3.875+0.25 (0) -> 0.5."""
    out0, _ = wavetable(N, N, T4, None, Z(), Z(), Z(), Z(), freq=1.0)
    got = out0[0, :, 0].astype(np.float64)
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    expect = _lin_read([0, 1, 0, 1], px)
    note("worst interpolation error", float(np.abs(got - expect).max()))
    check("4-texel table interpolates linearly with wrap at the ends",
          float(np.abs(got - expect).max()), 1e-5)


def test_sine_table_matches_analytic_stripes():
    """US1-2: a 128x1 sine table at freq 1 gives 0.5 + 0.5*sin(2*pi*x): the doc says the
    output matches the analytic sine stripes. Independent analytic value; the tolerance
    covers the table's own linear-interpolation error, 0.5*w^2*(2pi)^2 ~ 1.2e-3 at
    w = 1/128, plus float32: 2e-3."""
    W = 128
    t = tex(1, W)
    xs = (np.arange(W, dtype=np.float64) + 0.5) / W
    t[0, :, 0] = (0.5 + 0.5 * np.sin(2 * np.pi * xs)).astype(np.float32)
    out0, _ = wavetable(N, N, t, None, Z(), Z(), Z(), Z(), freq=1.0)
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    expect = 0.5 + 0.5 * np.sin(2 * np.pi * px)
    err = float(np.abs(out0[0, :, 0].astype(np.float64) - expect).max())
    note("sine table vs analytic", err)
    check("128-sine table matches analytic stripes at freq 1", err, 2e-3)


RT = tex(1, 16)                       # ramp along the phase axis: texel i holds (i+0.5)/16
RT[0, :, 0] = ((np.arange(16, dtype=np.float64) + 0.5) / 16).astype(np.float32)


def test_rotation_360_is_identity():
    """Doc-grounded identity (the rotation family US1-3 implies): a full turn is no
    rotation, so rotation 360 equals rotation 0 on a phase-varying table. One sentence:
    rotating the coordinate frame by 2*pi returns the same coordinates."""
    a, _ = wavetable(N, N, RT, None, Z(), Z(), Z(), Z(), freq=3.0, rotation=0.0)
    b, _ = wavetable(N, N, RT, None, Z(), Z(), Z(), Z(), freq=3.0, rotation=360.0)
    check("rotation 360 equals rotation 0 on a ramp table",
          float(np.abs(a[0, :, 0] - b[0, :, 0]).max()), 1e-5)


def test_rotation_90_direction():
    """US1-3 plus (codebox-dependent, from the Decisions' xr = u*cos(r) + v*sin(r)): at
    rotation 90 the phase runs along +y, so a ramp table's output must INCREASE with y.
    The axis claim is the doc's; the sign along it is pinned here, paired with the
    doc-grounded 360 identity above."""
    o90, _ = wavetable(N, N, RT, None, Z(), Z(), Z(), Z(), freq=1.0, rotation=90.0)
    col = o90[:, N // 2, 0].astype(np.float64)
    d = np.diff(col)
    # wrapped monotone: non-decreasing except the ramp table's own wrap steps (a 16-wide
    # saw crosses its wrap twice in one freq-1 cycle across y; each step is the table's
    # wrap discontinuity 1/16, not a sign flip)
    drops = d[d < -1e-3]
    wrap_ok = len(drops) == 2 and abs(drops[0] - drops[1]) < 1e-3 \
        and np.count_nonzero(d >= -1e-3) == len(d) - len(drops) and (d[d >= -1e-3] > -1e-3).all()
    check("rotation 90: ramp-table output increases along y (wrapped monotone)",
          0.0 if wrap_ok else 10.0, 0.0)


def test_rotation_90_swaps_the_axis():
    """US1-3: rotation 90 runs the stripes along the other axis. Independent: the doc's
    stated axis change; with the ramp table, rotation 0 must vary only along x and
    rotation 90 only along y, and the profiles along their active axes must be identical
    (a one-sentence axis-swap identity)."""
    t = RT
    o0, _ = wavetable(N, N, t, None, Z(), Z(), Z(), Z(), freq=1.0, rotation=0.0)
    o90, _ = wavetable(N, N, t, None, Z(), Z(), Z(), Z(), freq=1.0, rotation=90.0)
    vrx = float(np.abs(o0[..., 0].var(axis=1)).max())     # rot 0: varies along x
    vfy = float(np.abs(o0[..., 0].var(axis=0)).max())     # ... flat along y
    vry = float(np.abs(o90[..., 0].var(axis=0)).max())    # rot 90: varies along y
    vfx = float(np.abs(o90[..., 0].var(axis=1)).max())    # ... flat along x
    note("rot0 varies-x, rot90 varies-y, flat axes", vrx)
    # both varying axes must match each other (the profile is the same wave), and both
    # flat axes must be near zero; float32 trig leaves a tiny residual (measured ~2e-13)
    check("rotation 0 varies along x, 90 along y, swapped axes flat and profiles equal",
          max(abs(vrx - vry), max(vfy, vfx),
              float(np.abs(o0[0, :, 0] - o90[:, 0, 0]).max())), 1e-5)


# ---- US2: frame scan -------------------------------------------------------------------

H2 = tex(2, 16)
H2[0, :, 0] = np.float32(0.2)
H2[1, :, 0] = np.float32(0.8)


def test_frame_ends_and_mid_mix():
    """US2-1: position 0 and 1 give the first and last frame exactly; 0.5 their mix.
    Independent: the doc's stated ends and mix. A two-row table makes "their mix" the
    position-0.5 output directly (with more rows, position 0.5 mixes the two MIDDLE
    rows, which is the doc's interpolation rule, not a mix of the end frames)."""
    worst = 0.0
    for pos, want in [(0.0, 0.2), (1.0, 0.8), (0.5, 0.5)]:
        out0, _ = wavetable(N, N, H2, None, Z(), Z(), Z(), Z(), freq=1.0, position=pos)
        worst = max(worst, float(np.abs(out0[..., 0] - want).max()))
    check("position 0 / 1 give the exact frame ends, 0.5 their mix", worst, 1e-6)


def test_position_ramp_and_clamp():
    """US2-2: a ramp on the position inlet gives per-pixel frames. Independent: the
    doc's stated per-pixel scan; with a two-row table (0.2, 0.8) the output must be the
    ramp evaluated per pixel: out = 0.2 + 0.6 * in_pos at EVERY texel centre (the
    ramp reaches only 1 - 0.5/N at the last column, so no clamp is hit)."""
    r = ramp_x(N, N)
    out0, _ = wavetable(N, N, H2, None, r, Z(), Z(), Z(), freq=1.0)
    e = float(np.abs(out0[0, :, 0].astype(np.float64) - (0.2 + 0.6 * r[0, :].astype(np.float64))).max())
    note("per-pixel ramp-frame error", e)
    check("ramp on position gives each pixel its own frame (0.2 + 0.6*ramp)", e, 1e-5)
    out2, _ = wavetable(N, N, H2, None, Z(), Z(), Z(), Z(), freq=1.0, position=5.0)
    check("position 5 clamps to the last frame", float(np.abs(out2[..., 0] - 0.8).max()), 1e-6)
    HW = tex(2, 2)                      # rows differ along x: [0,1] and [1,0]
    HW[0, 0, 0] = np.float32(0); HW[0, 1, 0] = np.float32(1)
    HW[1, 0, 0] = np.float32(1); HW[1, 1, 0] = np.float32(0)
    rfrac = 0.25
    oM, _ = wavetable(N, N, HW, None, Z(), Z(), Z(), Z(), freq=1.0, position=rfrac)
    # closed form from the doc's rule (US2): rows mix with t = r * (H-1) = 0.25; each row
    # read is the wrapped 2-texel interpolation at that phase; row 1 is row 0 reversed
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    u = ((px * 1.0) % 1.0) * 2 - 0.5
    i0 = np.floor(u).astype(int)
    f = u - np.floor(u)
    r0read = HW[0, i0 % 2, 0].astype(np.float64) * (1 - f) + HW[0, (i0 + 1) % 2, 0].astype(np.float64) * f
    r1read = HW[1, i0 % 2, 0].astype(np.float64) * (1 - f) + HW[1, (i0 + 1) % 2, 0].astype(np.float64) * f
    want = r0read * (1 - rfrac) + r1read * rfrac
    eM = float(np.abs(oM[0, :, 0].astype(np.float64) - want).max())
    check("nonzero position mixes two x-different rows (wrapped read per row)", eM, 2e-5)
    H3 = tex(3, 16)
    H3[0, :, 0] = np.float32(0.1)
    H3[2, :, 0] = np.float32(0.9)
    oE, _ = wavetable(N, N, H3, None, Z(), Z(), Z(), Z(), freq=1.0, position=1.0)
    check("position 1 on a 3-row table is exactly the last row",
          float(np.abs(oE[..., 0] - 0.9).max()), 1e-6)


# ---- US3: additive ----------------------------------------------------------------------

TA = tex(1, 16)
TA[0, 2, 0] = np.float32(1.0)             # texel 2 -> harmonic 3


def test_additive_single_texel_is_third_harmonic():
    """US3-1: one 1 at texel 2 is a pure sine at three times the fundamental
    (a single amplitude, so the normalization divides by that amplitude). Independent:
    the doc's stated harmonic count; expected value is the analytic sine, mapped by the
    pinned unipolar output convention 0.5 + 0.5*s (Decisions; the sine's zero crossings
    and sign are doc-independent)."""
    out0, _ = wavetable(N, N, TA, None, Z(), Z(), Z(), Z(), freq=1.0,
                        mode="additive", harmonics=16)
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    expect = 0.5 + 0.5 * np.sin(2 * np.pi * 3 * px)
    check("additive texel 2 -> 0.5 + 0.5*sin(2*pi*3*x)",
          float(np.abs(out0[0, :, 0].astype(np.float64) - expect).max()), 2e-5)


def test_additive_caps_count():
    """US3-2: only the first `harmonics` contribute; texels past the cap are silent
    (doc). Expected: texels 0 and 3 (harmonics 1 and 4) sum at equal amplitudes, so the
    wave is the mean of the two sines; a texel at 5 must change nothing when harmonics
    is 4."""
    t = tex(1, 16)
    t[0, 0, 0] = np.float32(1)
    t[0, 3, 0] = np.float32(1)
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    expect = 0.5 + 0.25 * (np.sin(2 * np.pi * px) + np.sin(2 * np.pi * 4 * px))
    outC, _ = wavetable(N, N, t, None, Z(), Z(), Z(), Z(), freq=1.0,
                        mode="additive", harmonics=4)
    e = float(np.abs(outC[0, :, 0].astype(np.float64) - expect).max())
    t2 = t.copy()
    t2[0, 5, 0] = np.float32(1)
    outX, _ = wavetable(N, N, t2, None, Z(), Z(), Z(), Z(), freq=1.0,
                        mode="additive", harmonics=4)
    e2 = float(np.abs(outC[0, :, 0] - outX[0, :, 0]).max())
    note("harmonics cap: capped-wave error, texel-5 no-effect error", e)
    check("harmonics 4: two texels give the mean of their sines, texel 5 silent",
          max(e, e2), 2e-5)


# ---- US4: FM, PM, PWM --------------------------------------------------------------------

def test_fm_constant_gives_six_stripes():
    """US4-1: a constant 0.5 on FM at fm 1, freq 4 gives 6 cycles across the frame
    (the doc's stated frequency freq*(1 + fm*v)). Independent: a 6-cycle wave is periodic
    with period 1/6, so out at x must equal the plain draw's wave evaluated at phase
    shifted +6*(1/6) = the plain read advanced by one whole cycle per 1/6 of x; here I
    check the two direct statements: out(x) equals out(x + 1/6) for the inner pixels,
    and out(0.5 - 1/12) = out(0.5 + 1/12) at a symmetric pair straddling the centre."""
    out0, _ = wavetable(N, N, T4, None, Z(), const_field(N, N, 0.5), Z(), Z(),
                        freq=4.0, fm=1.0)
    a = out0[0, :, 0].astype(np.float64)
    per = 1.0 / 6.0
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    # shift the phase by one whole cycle: compare with the plain read at px + per
    plain, _ = wavetable(N, N, T4, None, Z(), Z(), Z(), Z(), freq=6.0)
    b = plain[0, :, 0].astype(np.float64)
    # FM wave phase = x*6; plain-6 wave phase = x*6: identical draws
    mask = np.ones(N, bool)
    shifted_phase = px * 6 + per * 6
    mask &= (shifted_phase >= 0) & (shifted_phase <= 6)
    want = _lin_read([0, 1, 0, 1], (px + per) * 6)
    e1 = float(np.abs(a[mask] - want[mask]).max())
    # symmetric pair around a stripe centre: out(x) == out(x + 1/6) exactly on 6 stripes
    k = 5
    xa = (k + 0.25) / 6.0
    ia = int(round(xa * N - 0.5))
    xa = (ia + 0.5) / N
    ib = int(round((xa + per) * N - 0.5))
    e2 = abs(a[ia] - a[ib]) if ib < N else 0.0
    note("FM 6-cycle: wave-vs-plain-read error, periodicity sample", e1)
    check("FM 0.5 at fm 1 freq 4 gives 6 cycles across the frame", max(e1, e2), 1e-5)


def test_pm_ramp_shifts_phase():
    """US4-2: PM adds pm * input cycles: the doc's stated shift. Independent: a shift
    identity in one sentence -- at the pixel where the ramp equals c, the output equals
    the plain draw with phase = -pm*c (phase enters as -phase in the same sum); checked
    at the frame centre where the ramp is 0.5."""
    pm_amt = 0.25
    r = ramp_x(N, N)
    outP, _ = wavetable(N, N, T4, None, Z(), Z(), r, Z(), freq=4.0, pm=pm_amt)
    mid = N // 2
    c = float(r[0, mid])                      # the ramp's value at the checked column
    outQ, _ = wavetable(N, N, T4, None, Z(), Z(), Z(), Z(), freq=4.0, phase=-pm_amt * c)
    check("PM shifts phase by pm * ramp at the frame centre",
          abs(float(outP[0, mid, 0]) - float(outQ[0, mid, 0])), 1e-5)


def test_pm_direction_doc_words():
    """Doc words alone (FR-006: 'PM MUST add pm * input to the phase'): a phase ADD of
    pm*r with a rising r means d(phase)/dx grows with pm, so the stripes compress toward
    x = 0 and the first rising 0.5-crossing moves to SMALLER x as pm grows. Sign-only
    comparison across three pm values, from the doc sentence."""
    r = ramp_x(N, N)
    crosses = []
    for amt in [0.0, 0.25, 0.5]:
        o, _ = wavetable(N, N, T4, None, Z(), Z(), r, Z(), freq=4.0, pm=amt)
        w = o[0, :, 0].astype(np.float64)
        # LAST rising crossing inside the frame: positive phase add with a rising ramp
        # compresses the stripe spacing, so the last edge moves to smaller x (three pm
        # values, sign/monotone only, from the doc's sentence alone)
        idx = np.where((w[:-1] < 0.5) & (w[1:] >= 0.5) & (np.arange(N - 1) < N - 6))[0]
        crosses.append(idx[-1] if len(idx) else N)
    check("positive PM with a rising ramp pulls the last rising edge to smaller x",
          0.0 if crosses[0] > crosses[1] > crosses[2] else 10.0, 0.0)


def test_pwm_neutral_is_identity():
    """G5/FR-006: PWM at its neutral 0 gives the unwarped read even with a nonzero
    inlet. Independent: the doc's stated neutral. Also pins (codebox-dependent, per the
    Decisions) that a positive inlet skews the phase: a constant inlet must move the
    duty midpoint. The identity check is the doc-grounded one."""
    inP = const_field(N, N, 0.3)
    a, _ = wavetable(N, N, T4, None, Z(), Z(), Z(), inP, freq=1.0, pwm=0.0)
    b, _ = wavetable(N, N, T4, None, Z(), Z(), Z(), Z(), freq=1.0, pwm=0.0)
    check("PWM 0 with a nonzero inlet is the plain read",
          float(np.abs(a[0, :, 0] - b[0, :, 0]).max()), 1e-6)


def test_time_enters_like_negative_phase():
    """Codebox-dependent pin (the Decisions' phase formula), allowed by rule 3 because a
    one-sentence identity relates the two calls: `time` adds to the accumulated phase and
    `phase` subtracts, so out(time=t) must equal out(time=0, phase=-t). Catches a sign
    flip of either term."""
    a, _ = wavetable(N, N, RT, None, Z(), Z(), Z(), Z(), freq=2.0, phase=0.0, time=0.3)
    b, _ = wavetable(N, N, RT, None, Z(), Z(), Z(), Z(), freq=2.0, phase=-0.3, time=0.0)
    check("time t equals phase -t (one accumulates +, the other -)",
          float(np.abs(a[0, :, 0] - b[0, :, 0]).max()), 1e-5)


def test_unconnected_mods_contribute_nothing():
    """US4-3: with nothing on any mod inlet the result is the plain table read even
    with nonzero depths (doc: 'unconnected they MUST contribute nothing'). Depth dials
    multiplying zero must not change the output."""
    a, _ = wavetable(N, N, T4, None, Z(), Z(), Z(), Z(), freq=4.0, fm=2.0, pm=3.0, pwm=1.0)
    b, _ = wavetable(N, N, T4, None, Z(), Z(), Z(), Z(), freq=4.0, fm=0.0, pm=0.0, pwm=0.0)
    check("zero mod inlets with nonzero depths equal the plain read",
          float(np.abs(a[0, :, 0] - b[0, :, 0]).max()), 2e-6)


# ---- US5: blend --------------------------------------------------------------------------

def test_blend_ends_and_no_b_effect():
    """US5: blend 0 equals table A, 1 table B, 0.5 the average of the two reads; and
    with nothing on table B the blend dial has no effect (FR-004). Doc statements."""
    tA = tex(2, 16)
    tA[..., 0] = np.float32(0.3)
    tB = tex(2, 16)
    tB[..., 0] = np.float32(0.7)
    z = Z(2, 16)
    e0, _ = wavetable(2, 16, tA, tB, z, z, z, z, freq=1.0, blend=0.0)
    e1, _ = wavetable(2, 16, tA, tB, z, z, z, z, freq=1.0, blend=1.0)
    e5, _ = wavetable(2, 16, tA, tB, z, z, z, z, freq=1.0, blend=0.5)
    check("blend 0 gives table A", abs(float(e0[..., 0].max()) - 0.3), 1e-6)
    check("blend 1 gives table B", abs(float(e1[..., 0].max()) - 0.7), 1e-6)
    check("blend 0.5 gives the mean of the reads", abs(float(e5[..., 0].max()) - 0.5), 1e-6)
    nb, _ = wavetable(2, 16, tA, None, z, z, z, z, freq=1.0, blend=1.0)
    check("blend 1 with no table B still gives table A", abs(float(nb[..., 0].max()) - 0.3), 1e-6)


def test_different_widths_read_own_coords():
    """US5-3 adjacent edge case (spec Edge Cases): a width-1 table gives a constant
    output regardless of freq, because the read is normalized and has nothing to
    interpolate. Doc statement; expected value is the table's own texel."""
    t1 = tex(1, 1)
    t1[0, 0, 0] = np.float32(0.6)
    a, _ = wavetable(N, N, t1, None, Z(), Z(), Z(), Z(), freq=3.0)
    check("width-1 table gives a constant 0.6 at any freq",
          float(np.abs(a[..., 0] - 0.6).max()), 1e-6)


# ---- US6/US7/US8 --------------------------------------------------------------------------

def test_builtin_frames_match_their_shapes():
    """G12 (the confirmed Decisions table, quoted in the report): the built-in frames
    are sine, triangle, saw and pulse (duty 0.5), scanned by position. The shapes are
    named in the confirmed table; the test states each frame's standard 0..1 closed
    form (triangle 2x up and down, saw rising x, pulse the first half-cycle).
    Tolerance 2e-3: the linear interpolation of the 32-wide table."""
    tbl = builtin_table(32, 4)

    def wave_at(pos):
        o, _ = wavetable(N, N, tbl, None, Z(), Z(), Z(), Z(), freq=1.0, position=pos)
        return o[N // 2, :, 0].astype(np.float64)   # rotation 0: constant in y

    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    e_sine = float(np.abs(wave_at(0.0) - (0.5 + 0.5 * np.sin(2 * np.pi * px))).max())
    tri = np.where(px < 0.5, 2 * px, 2.0 - 2 * px)   # 0..1, peak 1 at half a cycle
    e_tri = float(np.abs(wave_at(1.0 / 3.0) - tri).max())
    e_saw = float(np.abs(wave_at(2.0 / 3.0) - px).max())   # saw rises 0..1 over a cycle
    e_pulse = float(np.abs(wave_at(1.0) - (px < 0.5).astype(np.float64)).max())
    note("builtin sine/triangle/saw/pulse worst error", e_sine)
    check("builtin frames are sine, triangle, saw, pulse at positions 0, 1/3, 2/3, 1",
          max(e_sine, e_tri, e_saw, e_pulse), 2e-3)


def test_fm_stripe_count_direct():
    """US4-1, counted directly (added at landing, 2026-11-25): a constant 0.5 on FM at fm 1,
    freq 4 gives 4 * (1 + 1 * 0.5) = 6 cycles across the frame. With a 256-texel sine
    table the row crosses 0.5 upward exactly 6 times (phase 0.1 keeps every crossing off
    the frame edge); the same draw with no FM crosses exactly 4 times. A count, not a
    comparison with the mirror's own phase formula."""
    wtex = 256
    ti = (np.arange(wtex, dtype=np.float64) + 0.5) / wtex
    tbl = np.zeros((1, wtex, 4), np.float32)
    tbl[0, :, 0] = (0.5 + 0.5 * np.sin(2 * np.pi * ti)).astype(np.float32)
    tbl[0, :, 1] = tbl[0, :, 0]
    tbl[0, :, 2] = tbl[0, :, 0]
    tbl[0, :, 3] = 1.0
    nn = 96

    def ups(row):
        return int(np.sum((row[:-1] < 0.5) & (row[1:] >= 0.5)))

    fm_on, _ = wavetable(nn, nn, tbl, None, Z(nn, nn), const_field(nn, nn, 0.5), Z(nn, nn), Z(nn, nn),
                         freq=4.0, fm=1.0, phase=0.1)
    fm_off, _ = wavetable(nn, nn, tbl, None, Z(nn, nn), Z(nn, nn), Z(nn, nn), Z(nn, nn), freq=4.0, phase=0.1)
    check("FM 0.5 at fm 1 freq 4: six upward crossings",
          abs(ups(fm_on[0, :, 0].astype(np.float64)) - 6), 0.0)
    check("no FM at freq 4: four upward crossings",
          abs(ups(fm_off[0, :, 0].astype(np.float64)) - 4), 0.0)


def test_builtin_frames_vary_down_the_picture():
    """G12 / US2-2 (added at landing, 2026-11-25): a position texture that steps down the
    picture (0, 1/3, 2/3, 1 in four horizontal blocks) makes each block draw its own
    built-in frame, so the frame axis is the picture's y direction of the position input:
    sine, triangle, saw, pulse closed forms, tolerance 2e-3 (32-texel table). Catches a
    transposed built-in table, which a single-position scan cannot."""
    tbl = builtin_table(32, 4)
    pos = Z(N, N).copy()
    for y in range(N):
        pos[y, :] = (y * 4 // N) / 3.0
    o, _ = wavetable(N, N, tbl, None, pos, Z(), Z(), Z(), freq=1.0, position=0.0)
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    want = [0.5 + 0.5 * np.sin(2 * np.pi * px), np.where(px < 0.5, 2 * px, 2.0 - 2 * px), px,
            (px < 0.5).astype(np.float64)]
    worst = 0.0
    for b in range(4):
        row = o[b * (N // 4) + N // 8, :, 0].astype(np.float64)
        worst = max(worst, float(np.abs(row - want[b]).max()))
    check("blocks of a stepped position texture draw the four built-in frames", worst, 2e-3)


def test_frame_scan_interpolates_and_clamps():
    """US2-1 (added at landing, 2026-11-25): a table whose row k is the constant k/7 (8 rows)
    reads out as the position itself: out = clamp(position, 0, 1), because the scan is
    linear between adjacent rows and clamped at both ends (r = position * 7). Positions
    0.5, 0.97 (between the last two rows), 1.5 and -0.2 (both clamped)."""
    tbl = np.zeros((8, 16, 4), np.float32)
    for k in range(8):
        tbl[k, :, :3] = k / 7.0
    tbl[..., 3] = 1.0
    worst = 0.0
    for pz in (0.5, 0.97, 1.5, -0.2):
        o, _ = wavetable(N, N, tbl, None, Z(), Z(), Z(), Z(), freq=1.0, position=pz)
        worst = max(worst, float(np.abs(o[..., 0].astype(np.float64) - min(max(pz, 0.0), 1.0)).max()))
    check("frame scan equals clamp(position, 0, 1) on a ramp-of-rows table", worst, 2e-6)


def test_builtin_table_draws_stripes():
    """US6-1: nothing patched -> the built-in table gives non-black stripes; position
    scans frames (US6-3: the ends differ as the default table defines). Doc statements.
    Expected from the DOC: the four frames are sine, triangle, saw, pulse (G12); sine
    spans 1.0, so at position 0 (pure sine) the span is 1.0 and it is not black."""
    tbl = builtin_table(32, 4)
    o0, _ = wavetable(N, N, tbl, None, Z(), Z(), Z(), Z(), freq=1.0, position=0.0)
    span = float(o0[..., 0].max() - o0[..., 0].min())
    oP, _ = wavetable(N, N, tbl, None, Z(), Z(), Z(), Z(), freq=1.0, position=1.0)
    spanEnd = float(oP[..., 0].max() - oP[..., 0].min())
    # the pixel grid never samples the sine's exact peak (phase 0.25 falls between
    # texel centres at 32 px), so the sampled span is just under 1: 0.99 <= span <= 1
    check("built-in table at position 0 gives full-height sine stripes, not black",
          0.0 if 0.99 <= span <= 1.0 else abs(span - 0.995), 0.0)
    # US6-3: the built-in frame ends differ as the default table defines (sine, pulse)
    check("built-in: position 1 (pulse frame) differs from position 0 (sine)",
          0.0 if abs(spanEnd - 1.0) <= 1e-5 and float(np.abs(oP[..., 0] - o0[..., 0]).max()) > 1e-3
          else abs(spanEnd - 1.0), 0.0)


def test_out1_is_inverse_and_time_wrap():
    """US7-1: outlet 1 equals 1 - outlet 0 at every pixel, exactly; and fract(time)
    wraps: a draw at time t and at t + 1 are identical. Doc statements."""
    rng = np.random.default_rng(3)
    tbl = rng.random((4, 8, 4)).astype(np.float32)
    tbl[..., 3] = np.float32(1)
    args = (4, 8)
    mods = [const_field(4, 8) for _ in range(4)]
    o0, o1 = wavetable(*args, tbl, None, *mods, freq=3.0, position=0.4)
    check("out1 = 1 - out0 pixelwise", float(np.abs(o1[..., 0] - (1.0 - o0[..., 0])).max()), 0.0)
    a, _ = wavetable(*args, tbl, None, *mods, freq=3.0, position=0.4, time=2.0)
    b, _ = wavetable(*args, tbl, None, *mods, freq=3.0, position=0.4, time=0.0)
    check("time t + 1 equals time t (phase wraps)", float(np.abs(a[0, :, 0] - b[0, :, 0]).max()), 1e-6)


def test_bipolar_menu_and_containment():
    """US8/G6 (FR-008, FR-010): the bipolar menu maps -1..1 to 0..1 before the clamp; a
    NaN or huge texel leaves the output finite in 0..1. Doc statements. The mapping's
    direction (0 -> 0.5) is the pinned G6/G18 statement 'bipolar: v = 0.5 + 0.5*v'."""
    t = tex(1, 8)
    t[0, :, 0] = [-1, -0.5, 0, 0.5, 1, 0, -1, 1]
    # freq 4 with width 8: the phase at column i is exactly texel centre i (mod 8),
    # so each of the checked columns reads one texel value, not a mix
    o0, _ = wavetable(N, N, t, None, Z(), Z(), Z(), Z(), freq=4.0, table_pol="bipolar")
    got = o0[0, 0, 0]
    e = max(abs(float(got)) + abs(float(o0[0, 2, 0]) - 0.5), abs(float(o0[0, 4, 0]) - 1.0))
    check("bipolar -1 -> 0, 0 -> 0.5, 1 -> 1", e, 1e-6)
    bad = tex(1, 8)
    bad[0, :, 0] = [np.nan, 1e30, -1e30, 0, np.nan, 3, -3, 0]
    oN0, oN1 = wavetable(N, N, bad, None, Z(), Z(), Z(), Z(), freq=1.0)
    both = np.concatenate([oN0.ravel(), oN1.ravel()]).astype(np.float64)
    finite = np.isfinite(both).all()
    inrange = np.nanmax(np.clip(both, 0, 1) - both) <= 0 and np.nanmin(both - np.clip(both, 0, 1)) >= 0
    check("NaN and huge texels contained: outputs finite and within 0..1",
          0.0 if (finite and inrange and not np.isnan(both).any()) else 10.0, 0.0)


def test_generic_parameters():
    """A generic point: every parameter at an arbitrary non-special value. Checked for
    the doc's bounds only (finite, in 0..1, out1 = 1 - out0): no closed form. Also
    checks a continuity property the read must have: neighbouring pixels are close."""
    rng = np.random.default_rng(11)
    tbl = rng.random((4, 10, 4)).astype(np.float32)
    tbl[..., 3] = np.float32(1)
    o0, o1 = wavetable(N, N, tbl, None, ramp_x(N, N) * np.float32(0.5),
                       const_field(N, N, 0.2), ramp_x(N, N) * np.float32(0.5),
                       const_field(N, N, 0.4),
                       freq=3.7, rotation=23.0, position=0.4, harmonics=8,
                       fm=0.6, pm=0.3, pwm=0.25, phase=0.117, time=3.0)
    both = np.concatenate([o0.ravel(), o1.ravel()]).astype(np.float64)
    ok = np.isfinite(both).all() and np.clip(both, 0, 1).max() == both.max() and both.min() >= 0
    e = 0.0 if ok else 10.0
    check("generic parameters: outputs finite, within 0..1, out1 = 1 - out0",
          max(e, float(np.abs(o1[..., 0] - (1.0 - o0[..., 0])).max())), 0.0)


def _aspect_cycles(out_h, out_w, freq=2.0):
    """Count cycles across x by counting the sign changes of out - 0.5 along the middle
    row: a freq-cycle wave crosses 0.5 twice per cycle. The direction (which axis
    aspect-corrects) is the pinned vs_fixAspect convention; the cycles-across-x count is
    the doc's 'an exact number of cycles across the frame' (US1 Independent Test)."""
    t = tex(1, 64)
    xs = (np.arange(64, dtype=np.float64)+0.5)/64
    t[0,:,0] = np.where((xs*2) % 2 < 1, 0.0, 1.0).astype(np.float32)  # square pulse
    o, _ = wavetable(out_h, out_w, t, None, Z(out_h,out_w), Z(out_h,out_w), Z(out_h,out_w),
                     Z(out_h,out_w), freq=freq)
    # square pulses rise once per cycle, so the number of rising crossings equals the
    # cycles across x (the wave's falling crossings sit on the wrap boundary)
    mid = o[out_h//2, :, 0].astype(np.float64)
    d = np.diff(np.sign(mid - 0.5))
    return int(np.count_nonzero(d > 0))


def test_aspect_square_stripe_count():
    """US1 Independent Test (aspect case): on a square frame, freq 2 gives 2 full cycles
    across x whatever the aspect convention; on the pinned Decisions aspect convention
    (the longer axis scaled up, xr = u * w/h for w > h) a 8x16 frame gives
    freq * (w/h) = 4 cycles across x. The count property is doc-grounded; WHICH axis
    scales is the codebox-dependent convention, pinned here and paired with the square
    count above."""
    check("square frame: freq 2 gives 2 cycles across x", abs(_aspect_cycles(16, 16) - 2), 0.0)
    check("8x16 frame (Decisions aspect, longer axis up): 2 cycles -> 4",
          abs(_aspect_cycles(8, 16) - 4), 0.0)


def _aspect_cycles_y(out_h, out_w, freq=2.0):
    """Cycles across y: same pulse table, rotation 90, middle column, rising crossings."""
    t = tex(1, 64)
    xs = (np.arange(64, dtype=np.float64) + 0.5) / 64
    t[0, :, 0] = np.where((xs * 2) % 2 < 1, 0.0, 1.0).astype(np.float32)
    o, _ = wavetable(out_h, out_w, t, None, Z(out_h, out_w), Z(out_h, out_w),
                     Z(out_h, out_w), Z(out_h, out_w), freq=freq, rotation=90.0)
    mid = o[:, out_w // 2, 0].astype(np.float64)
    d = np.diff(np.sign(mid - 0.5))
    return int(np.count_nonzero(d > 0))


def test_aspect_tall_stripe_count():
    """Aspect case h > w (US1 Independent Test): on a 16x8 frame the Decisions'
    aspect-correct convention (the longer axis scaled up) doubles the scaled coordinate,
    so freq 2 at rotation 90 gives 4 cycles across y. Cycle-count property from the doc;
    the direction of the scaling is the pinned convention (paired with the square case)."""
    check("square frame at rotation 90: freq 2 gives 2 cycles across y",
          abs(_aspect_cycles_y(16, 16) - 2), 0.0)
    check("16x8 frame (Decisions aspect): 2 cycles -> 4 across y",
          abs(_aspect_cycles_y(16, 8) - 4), 0.0)


# ---- mutations ------------------------------------------------------------------------------

def _wrap_err(bug=None):
    out0, _ = wavetable(N, N, T4, None, Z(), Z(), Z(), Z(), freq=1.0, bug=bug)
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    return float(np.abs(out0[0, :, 0].astype(np.float64) - _lin_read([0, 1, 0, 1], px)).max())


def _fm_err(bug=None):
    out0, _ = wavetable(N, N, T4, None, Z(), const_field(N, N, 0.5), Z(), Z(),
                        freq=4.0, fm=1.0, bug=bug)
    px = (np.arange(N, dtype=np.float64) + 0.5) / N
    want = _lin_read([0, 1, 0, 1], (px + 1.0 / 6.0) * 6)
    mask = ((px + 1.0 / 6.0) * 6 <= 6)
    return float(np.abs(out0[0, :, 0].astype(np.float64)[mask] - want[mask]).max())


TW = tex(1, 2)                      # 0 then 1: a rising edge whose crossing marks the knee
TW[0, 0, 0] = np.float32(0)
TW[0, 1, 0] = np.float32(1)


def _pwm_err(bug=None):
    """Pins the Decisions knee direction (codebox-dependent convention, see the mirror
    docstring): with pwm 0.4 and a constant inlet 1 the knee sits at w = 0.9, so the
    rising edge of a 0-then-1 table crosses 0.5 just below phase 0.9; a knee-sign flip
    puts it near 0.1. Expected crossing from the knee's own formula, in the test,
    in float64; the pwm=0 identity test is the doc-grounded one."""
    inP = const_field(N, N, 1.0)
    a, _ = wavetable(N, N, TW, None, Z(), Z(), Z(), inP, freq=1.0, pwm=0.4, bug=bug)
    wave = a[0, :, 0].astype(np.float64)
    rising = np.where((wave[:-1] < 0.5) & (wave[1:] >= 0.5))[0]
    if len(rising) == 0:
        return 1.0
    p0 = (rising[0] + 0.5) / N                    # phase at the step start
    return abs(p0 - 0.9)


def _polar_err(bug=None):
    t = tex(1, 8)
    t[0, :, 0] = [-1, -0.5, 0, 0.5, 1, 0, -1, 1]
    o0, _ = wavetable(N, N, t, None, Z(), Z(), Z(), Z(), freq=4.0,
                      table_pol="bipolar", bug=bug)
    want = [0, 0.25, 0.5, 0.75, 1, 0.5, 0, 1]
    return max(abs(float(o0[0, i, 0]) - want[i]) for i in range(8))


def _out1_err(bug=None):
    o0, o1 = wavetable(N, N, H2, None, Z(), Z(), Z(), Z(), freq=1.0, position=0.3, bug=bug)
    return float(np.abs(o1[..., 0] - (1.0 - o0[..., 0])).max())


def test_mutations_are_caught():
    real = [_wrap_err(), _fm_err(), _pwm_err(), _polar_err(), _out1_err()]
    assert real[0] < 1e-5 and real[1] < 1e-5 and real[3] < 1e-6 and real[4] == 0.0, \
        f"the real mirror must pass the same checks: {real}"
    assert real[2] <= 0.02, f"the pwm crossing must sit within a pixel of w=0.9: {real[2]}"
    bad = {"fm_sign": max(_fm_err("fm_sign"), _wrap_err("fm_sign")),
           "no_wrap": _wrap_err("no_wrap"),
           "pwm_sign": _pwm_err("pwm_sign"),
           "bipolar_off": _polar_err("bipolar_off"),
           "out1_copy": _out1_err("out1_copy")}
    for k, v in bad.items():
        note(f"mutation '{k}' worst error", v)
        if not v > 1e-3:
            raise AssertionError(f"mutation not detected: {k} (error {v:.3e})")
    print("    ok   fm sign, missing wrap, pwm knee sign, bipolar mapping and out1 copy are each caught")


# ---- US9: Accumulate (proposed 2026-11-26) -----------------------------------------------
# Expected values are closed forms stated in each test (float64), not read from the mirror.

SINE = tex(1, 128)
SINE[0, :, 0] = (0.5 + 0.5 * np.sin(2 * np.pi * (np.arange(128, dtype=np.float64) + 0.5) / 128)
                 ).astype(np.float32)


def circ(a, b):
    """Circular distance between phases, float64, in [0, 0.5]."""
    d = (np.asarray(a, np.float64) - np.asarray(b, np.float64) + 0.5) % 1.0 - 0.5
    return np.abs(d)


def _frames(state, n, in_fm=None, **kw):
    f = Z() if in_fm is None else in_fm
    for _ in range(n):
        state = accumulate_step(state, f, **kw)
    return state


def test_accum_uniform_rate_cycles_the_whole_frame():
    """US9-1: after a reset frame and N frames at `rate` r with no FM texture, every pixel's
    phase is fract(seed + N*r) (float64 closed form: 0.2 + 10*0.07 = 0.9) and the output is
    the table read there: the 128-sine at 0.9 is 0.5 + 0.5*sin(2*pi*0.9). The reset frame
    itself is the seed (no integration that frame)."""
    st = never_written(N, N)
    st, o0, _ = wavetable_accum(N, N, st, SINE, None, Z(), Z(), Z(), Z(),
                                rate=0.07, leak=0.0, phase=0.2)
    check("the first (seeding) frame lands on the seed", float(circ(st[..., 0], 0.2).max()), 1e-6)
    for _ in range(10):
        st, o0, _ = wavetable_accum(N, N, st, SINE, None, Z(), Z(), Z(), Z(),
                                    rate=0.07, leak=0.0, phase=0.2)
    check("phase after 10 frames is fract(0.2 + 10 * 0.07), the same in every pixel",
          float(circ(st[..., 0], 0.9).max()), 1e-5)
    want = 0.5 + 0.5 * np.sin(2 * np.pi * 0.9)
    check("the output is the sine table read at that phase",
          float(np.abs(o0[..., 0].astype(np.float64) - want).max()), 2e-3)


def test_accum_spatial_rate_winds_up_linearly():
    """US9-2: a rate texture that ramps across x (value v at column x) with rate_gain g makes
    the phase fract(seed + n*g*v) after n frames, so the number of cycles across the row is
    n*g*(v_last - v_first) and doubles when n doubles (wind-up). Closed form in the test:
    v = (i + 0.5)/32, g = 0.5, so 8 frames give 4*(31/32) = 3.875 cycles and 16 give 7.75;
    the phase step per column stays under half a cycle so the row can be unwrapped."""
    ramp = ramp_x(N, N)
    st = accum_state(N, N, 0.0)
    cyc = {}
    done = 0
    for n in (8, 16):
        st = _frames(st, n - done, in_fm=ramp, rate=0.0, rate_gain=0.5, leak=0.0, seed=0.0)
        done = n
        row = st[0, :, 0].astype(np.float64)
        un = np.unwrap(2 * np.pi * row) / (2 * np.pi)
        cyc[n] = float(un[-1] - un[0])
    note("cycles across the row after 8 and 16 frames", cyc)
    check("8 frames wind 3.875 cycles across the row", abs(cyc[8] - 3.875), 1e-3)
    check("16 frames wind 7.75 cycles across the row", abs(cyc[16] - 7.75), 1e-3)


def _seam_run(bug=None, leak=0.5, n=6):
    """Phase 0.95, seed 0.05, no rate: the short way is FORWARD across 1.0 to 0.05, a
    distance of 0.1; the long way runs back through 0.5. Returns the phases per frame."""
    st = accum_state(N, N, 0.95)
    out = [st[..., 0].astype(np.float64)]
    for _ in range(n):
        st = accumulate_step(st, Z(), rate=0.0, rate_gain=0.0, leak=leak, seed=0.05, bug=bug)
        out.append(st[..., 0].astype(np.float64))
    return out


def test_accum_leak_takes_the_short_way_round():
    """US9-3: leak 0.5 from phase 0.95 toward seed 0.05 closes the 0.1 gap (forward across
    the seam) by half each frame: the circular distance to the seed after k frames is
    0.1 * 0.5**k. Every phase on the way lies within 0.05 of 0.0 (the arc 0.95..1.05); the
    long way round would pass through 0.5."""
    ph = _seam_run()
    worst = max(float(np.abs(circ(ph[k], 0.05) - 0.1 * 0.5 ** k).max()) for k in range(len(ph)))
    check("distance to the seed halves each frame", worst, 1e-6)
    off_arc = max(float(circ(p, 0.0).max()) for p in ph)
    check("the path stays on the short arc across the seam", max(0.0, off_arc - 0.05), 1e-6)


def test_accum_leak_ends_snap_and_hold():
    """US9-3, ends: leak 1 puts every pixel on the seed in one frame; leak 0 leaves the
    phase untouched (rate 0)."""
    ramp = ramp_x(N, N)
    snap = accumulate_step(accum_state(N, N, ramp), Z(), leak=1.0, seed=0.3)
    check("leak 1 lands on the seed", float(circ(snap[..., 0], 0.3).max()), 1e-6)
    hold = accumulate_step(accum_state(N, N, ramp), Z(), leak=0.0, seed=0.3)
    check("leak 0 holds the phase", float(np.abs(hold[..., 0] - ramp).max()), 0.0)


def test_accum_reset_is_a_press_edge():
    """US9-4: a press (gate 1, last seen 0) puts every pixel on the seed on that frame, with
    no integration; held, the next frame integrates again (resets once); released and
    pressed again resets again. Flag bookkeeping: A = 2 + the gate as last seen."""
    st = accum_state(N, N, 0.3, gate_seen=0)
    kw = dict(rate=0.1, leak=0.0, seed=0.6)
    st = accumulate_step(st, Z(), reset_gate=1, **kw)
    check("press: every pixel on the seed", float(circ(st[..., 0], 0.6).max()), 1e-6)
    check("press: flag is loaded + gate seen", float(np.abs(st[..., 3] - 3.0).max()), 0.0)
    st = accumulate_step(st, Z(), reset_gate=1, **kw)
    check("held: no second reset, the rate integrates (0.6 + 0.1)",
          float(circ(st[..., 0], 0.7).max()), 1e-6)
    st = accumulate_step(st, Z(), reset_gate=0, **kw)
    check("released: integrates (0.8) and the flag drops the gate",
          max(float(circ(st[..., 0], 0.8).max()), float(np.abs(st[..., 3] - 2.0).max())), 1e-6)
    st = accumulate_step(st, Z(), reset_gate=1, **kw)
    check("pressed again: back on the seed", float(circ(st[..., 0], 0.6).max()), 1e-6)


def test_accum_first_frame_seeds_a_never_written_state():
    """US9-5: a texture nothing has written reads (0, 0, 0, 1); the first frame must put the
    phase on the seed, not on 0 and not on garbage. A seed outside 0..1 is wrapped (1.25 is
    0.25). The first frame does not integrate the rate."""
    st = accumulate_step(never_written(N, N), Z(), rate=0.1, rate_gain=0.0, leak=0.0, seed=0.37)
    check("a never-written state seeds to 0.37", float(circ(st[..., 0], 0.37).max()), 1e-6)
    st = accumulate_step(never_written(N, N), Z(), rate=0.1, leak=0.0, seed=1.25)
    check("a seed of 1.25 wraps to 0.25", float(circ(st[..., 0], 0.25).max()), 1e-6)


def test_accum_nonfinite_is_contained():
    """FR-016: NaN, infinite and huge rate texels, and a NaN or infinite state, leave the phase
    finite and in [0, 1) and the output finite and in 0..1. Expected: finiteness and range,
    not values."""
    bad = Z()
    bad[0, 0] = np.nan
    bad[1, 1] = np.inf
    bad[2, 2] = -np.inf
    bad[3, 3] = np.float32(1e30)
    st = accum_state(N, N, 0.5)
    st[4, 4, 0] = np.nan
    st[5, 5, 0] = np.inf
    new, o0, o1 = wavetable_accum(N, N, st, SINE, None, Z(), bad, Z(), Z(),
                                  rate=0.01, rate_gain=1.0, leak=0.1, phase=0.2)
    phi = new[..., 0]
    check("phase is finite", 0.0 if np.isfinite(phi).all() else 1.0, 0.0)
    check("phase stays in [0, 1)", float(max(0.0, -float(phi.min()), float(phi.max()) - (1 - 1e-7))), 1e-6)
    ok = np.isfinite(o0).all() and np.isfinite(o1).all() and o0.min() >= 0 and o0.max() <= 1
    check("the output is finite and within 0..1", 0.0 if ok else 1.0, 0.0)


def test_accum_readout_keeps_pm_and_additive():
    """US9-6 (the readout is the ordinary one): a flat state at phase 0.25 with pm 1 and a
    constant PM texture 0.1 is read at 0.35, so the sine table gives 0.5 + 0.5*sin(2*pi*0.35);
    Additive with texel 0 = 1 (one harmonic, normalized by its amplitude) gives
    0.5 + 0.5*sin(2*pi*phi) at the state's phase, exactly 1.0 at 0.25."""
    st = accum_state(N, N, 0.25)
    _, o0, _ = wavetable_accum(N, N, st, SINE, None, Z(), Z(), const_field(N, N, 0.1), Z(),
                               rate=0.0, leak=0.0, phase=0.25, pm=1.0)
    want = 0.5 + 0.5 * np.sin(2 * np.pi * 0.35)
    check("PM offsets the read of the held phase",
          float(np.abs(o0[..., 0].astype(np.float64) - want).max()), 2e-3)
    t = tex(1, 4)
    t[0, 0, 0] = np.float32(1)
    _, a0, _ = wavetable_accum(N, N, st, t, None, Z(), Z(), Z(), Z(), rate=0.0, leak=0.0,
                               phase=0.25, mode="additive", harmonics=4)
    check("Additive reads the accumulated phase (sine crest at 0.25)",
          float(np.abs(a0[..., 0].astype(np.float64) - 1.0).max()), 1e-5)


def test_accum_stateless_mode_holds_the_seed():
    """D7 (Matt, 2026-11-26): while the mode is Stateless the step puts every pixel on the seed
    each frame, whatever the state, the rate and the leak, so switching to Accumulate starts
    from the flat seed: the first Accumulate frame is seed + rate (closed form 0.4 + 0.1)."""
    st = accum_state(N, N, 0.8)
    st = accumulate_step(st, const_field(N, N, 0.5), rate=0.2, rate_gain=1.0, leak=0.3, seed=0.4,
                         accumulate=0)
    check("Stateless: every pixel is on the seed", float(circ(st[..., 0], 0.4).max()), 1e-6)
    st = accumulate_step(never_written(N, N), Z(), rate=0.2, seed=0.4, accumulate=0)
    check("Stateless: a never-written state is on the seed too", float(circ(st[..., 0], 0.4).max()), 1e-6)
    st = accumulate_step(st, Z(), rate=0.1, leak=0.0, seed=0.4, accumulate=1)
    check("switching on: the first Accumulate frame is seed + rate",
          float(circ(st[..., 0], 0.5).max()), 1e-6)


def _accum_seam_err(bug=None):
    ph = _seam_run(bug)
    return max(0.0, max(float(circ(p, 0.0).max()) for p in ph) - 0.05)


def _accum_first_err(bug=None):
    st = accumulate_step(never_written(N, N), Z(), rate=0.1, leak=0.0, seed=0.37, bug=bug)
    return float(circ(st[..., 0], 0.37).max())


def _accum_reset_err(bug=None):
    st = accumulate_step(accum_state(N, N, 0.3), Z(), rate=0.1, leak=0.0, seed=0.6,
                         reset_gate=1, bug=bug)
    return float(circ(st[..., 0], 0.6).max())


def test_accum_mutations_are_caught():
    real = [_accum_seam_err(), _accum_first_err(), _accum_reset_err()]
    assert max(real) < 1e-6, f"the real mirror must pass the same checks: {real}"
    bad = {"leak_nowrap": _accum_seam_err("leak_nowrap"),
           "no_first_seed": _accum_first_err("no_first_seed"),
           "reseed_integrates": _accum_reset_err("reseed_integrates")}
    for k, v in bad.items():
        note(f"mutation '{k}' worst error", v)
        if not v > 1e-3:
            raise AssertionError(f"mutation not detected: {k} (error {v:.3e})")
    print("    ok   a raw (long-way) leak, an unseeded first frame and an integrating reset are each caught")


if __name__ == "__main__":
    sys.exit(run(globals()))
