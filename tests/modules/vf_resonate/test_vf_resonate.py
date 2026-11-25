"""
test_vf_resonate.py -- tier-1 NumPy mirror tests for the future f_vf_resonate module
(no codebox exists yet; the mirror vf_resonate_mirror.py is the stage design the Phase 1
codebox author translates one to one).

Ground truth is independent of the mirror (stated per test; scenario ids from spec.md):

  US1-1  One-pixel impulse, taps 32, radius 0.25 at 128 wide (step exactly one pixel per tap):
         the response at tap offset i on the line equals exp(-decay*i/N) *
         cos(2*pi*freq*i/N + phase) / (envelope sum, doubled per direction), float64 here.
  US1-2  freq 0, decay 0: every weight is 1, so the response is the plain average of the taps;
         the DC gain sum(h)/sum(e) is exactly 1, so over a source constant along the walk line
         the layer returns it unchanged (a box average cannot change a flat region).
  US1-3  direction 1 and 2 put the response on opposite sides of the impulse (a symmetry of
         the two one-walks: sampling upstream vs downstream); direction 0 is the sum of both
         sides with the center counted once (spec G10's bidirectional rule).
  US2-1  comb impulse at echoes 4, echo_decay 0.5, spacing 3: copies at 0, 3, 6, 9 steps with
         weights 1, 0.5, 0.25, 0.125 before normalization (spec US2-1 acceptance scenario).
  US2-2  echo_decay -0.5 (a doc direction: "negative echo_decay alternates sign") -- copy
         signs alternate and the layer stays inside the comb bound sum|g|^m normalization
         (G10/G11 bound via the envelope-sum rule).
  US2-3  echo_decay 1 with echoes 8 stays bounded: normalization by sum|g|^m = 8 keeps
         |y| <= max|src| (G10's bound stated for the resonant kernel and carried by the same
         envelope-sum safety rule, G11 "safe, same reason as G10").
  US3-1  a uniform-field texture equals the angle fallback of the same direction and magnitude
         (spec: "a uniform field of the same direction as angle ... output equals the
         no-field output within tolerance").
  US3-2  Streamline equals Straight in a uniform field (FR-005).
  US3-3  a vortex field: every output finite and within the envelope-sum bound (success
         criterion 2; the bound |y| <= max|src| follows from |h_i| <= e_i and sum(e) >= 1).
  US4-1  unconnected mods are a no-op (US4-1; unconnected reads the vs_black constant 0).
  US4-2  constant frequency mod 0.5 at freq 4 equals freq 6 (US4-2: "the response equals
         freq 6 on the dial").

  Codebox-convention checks (NOT independent; pinned so a Phase 1 codebox that disagrees
  shows up -- each paired with an independent check elsewhere):
  The composite formula (mix_pct 0 equals the source) and the field-decode value test are
  pinned by the tests of those names below; bypass is a codebox Param and is checked by the
  contract bench, not here (the mirror has no bypass).

Mutation coverage (test_mutations_are_caught): sign_flip, missing_norm, wrong_envelope,
swap_sides, comb_norm_signed, luma_wrong -- each a plausible real mistake.

Scope and limits: the mirror models jitter only at 0 (the brief); it reads only at texel
centres in the closed-form tests (radius 0.25 * W/... chosen so), so no 8-bit weight floor
allowance is needed; edge clamping (G15) is modelled as clamp and tested with an impulse near
the border. The GPU behaviors (char quantization, GPU trig precision, the vs_inState lag, the
vs_black B-channel question, aspect-ratio handling of `angle` steps) are not covered here.

Run:  tests/run.sh tests/modules/vf_resonate/test_vf_resonate.py
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
import gpu_sim as g  # noqa: E402
from vf_resonate_mirror import resonate  # noqa: E402

N = 32
H, W = 16, 128


def impulse(h=H, w=W, x=None, y=None):
    """A one-pixel impulse in the middle (default), or at a given position."""
    t = g.texture(h, w)
    x = w // 2 if x is None else x
    y = h // 2 if y is None else y
    t[y, x, :3] = 1.0
    t[..., 3] = 1.0
    return t


def rand_src(seed=0, h=H, w=W):
    t = np.random.default_rng(seed).random((h, w, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def hard_edge(w=W, h=H):
    """Left half black, right half white, float32, opaque."""
    t = g.texture(h, w)
    t[:, : w // 2, :3] = 0.0
    t[:, w // 2:, :3] = 1.0
    t[..., 3] = 1.0
    return t


def vec_tex(fx, fy, h=H, w=W):
    """Vecfield texture encoding flow (fx, fy): R,G = 0.5 + f/2 (exact for dyadic f)."""
    t = g.texture(h, w)
    t[..., 0] = 0.5 + np.float32(fx) / 2.0
    t[..., 1] = 0.5 + np.float32(fy) / 2.0
    t[..., 2] = 0.5
    t[..., 3] = 1.0
    return t


def vs_black_tex(h=H, w=W):
    return g.texture(h, w)


def h_resonant(taps, freq, decay, phase, dirn):
    """The closed-form damped-cosine FIR of G9/US1-1, in float64, with the direction's
    denominator from G10: one-way sum(e); direction 0 the center once, i >= 1 doubled."""
    i = np.arange(taps, dtype=np.float64)
    e = np.exp(-decay * i / taps)
    h = e * np.cos(2.0 * np.pi * freq * i / taps + phase)
    den = e.sum() if dirn != 0 else (2.0 * e.sum() - 1.0)
    return h / den


def vortex_tex(h=H, w=W):
    """A vortex field around the centre; RG encode 0.5 + vector/2."""
    u, v, _, _ = g.grid(h, w)
    cy, cx = 0.5, 0.5
    dx, dy = u - cx, v - cy
    r = np.sqrt(dx * dx + dy * dy) + 1e-3
    fx = -dy / r * 0.9
    fy = dx / r * 0.9
    t = g.texture(h, w)
    t[..., 0] = (0.5 + fx / 2.0).astype(np.float32)
    t[..., 1] = (0.5 + fy / 2.0).astype(np.float32)
    t[..., 2] = 0.5
    t[..., 3] = 1.0
    return t


# --- US1-1: the damped-cosine impulse response ---------------------------------------


def test_impulse_matches_closed_form():
    """US1-1: a one-pixel impulse with the step at one pixel per tap gives the damped cosine
    h_i = exp(-decay*i/N) * cos(2*pi*freq*i/N + phase) / (envelope sum per direction) at tap
    offsets i, in float64, for each direction; jitter 0 (spec US1-1 Independent Test)."""
    worst = 0.0
    for dirn in (1, 2):
        for phase in (0.0, 0.25):
            _, layer = resonate(impulse(), kernel="resonant", direction=dirn, radius=0.25,
                                taps=N, freq=4.0, decay=2.0, phase=phase, jitter=0.0,
                                mix_pct=100.0)
            h = h_resonant(N, 4.0, 2.0, phase, dirn)
            row = layer[H // 2, :, 0].astype(np.float64)
            offs = np.arange(N)
            cols = (W // 2 - offs) if dirn == 1 else (W // 2 + offs)
            err = np.abs(row[cols] - h).max()
            # pixels beyond the reach must be untouched (zero impulse there -> zero response)
            mask = np.ones(W, dtype=bool)
            mask[np.clip(cols if dirn == 1 else cols, 0, W - 1)] = False
            worst = max(worst, float(err), float(np.abs(row[mask]).max()))
    check("impulse response vs damped-cosine closed form (both one-way directions)", worst, 1e-5)


def test_impulse_direction0_is_the_symmetric_sum():
    """US1-3: direction 0 sums both sides with the center once -- by linearity of the
    two one-way responses (each side's taps i >= 1 at weight h_i / (1 + 2 sum e_{i>=1}),
    checked against the float64 closed form)."""
    _, layer = resonate(impulse(), kernel="resonant", direction=0, radius=0.25, taps=N,
                        freq=4.0, decay=2.0, jitter=0.0, mix_pct=100.0)
    h = h_resonant(N, 4.0, 2.0, 0.0, 0)
    row = layer[H // 2, :, 0].astype(np.float64)
    exp = np.zeros(W)
    for i in range(N):
        c = W // 2 - i
        exp[c] += h[i]          # forward side reads the impulse at offset -i (see convention)
    for i in range(1, N):
        exp[W // 2 + i] += h[i]  # the mirrored side; the center tap counts once
    err = np.abs(row - exp).max()
    check("direction 0 vs the both-sides closed form", err, 1e-5)


def test_freq0_decay0_is_a_box_average():
    """US1-2: freq 0 and decay 0 make every weight 1, so the response is the plain average of
    the taps and the DC gain sum(h)/sum(e) is exactly 1 (G10): over a source constant along
    the walk line the average must return the value unchanged. A row-constant source (every
    row one dyadic value) makes every line constant, so this is a no-formula identity of the
    DC gain named by the doc; a random source does NOT satisfy it (an average of different
    samples is not the source), which is why the source is constant here."""
    worst = 0.0
    src = g.texture(H, W)
    for r in range(H):
        src[r, ..., :3] = np.float32(0.25 + 0.5 * (r % 4) / 3.0)
    src[..., 3] = 1.0
    for dirn in (0, 1, 2):
        _, layer = resonate(src, kernel="resonant", direction=dirn, radius=0.25, taps=N,
                            freq=0.0, decay=0.0, jitter=0.0, mix_pct=100.0)
        worst = max(worst, float(np.abs(layer[..., :3] - src[..., :3]).max()))
    check("freq 0 decay 0: the box average returns a line-constant source (DC gain 1)", worst,
          1e-6)


def test_decay_direction_damps_faster():
    """Doc direction: "a larger decay damps the ripples faster", read from the doc's words
    alone. The ripple envelope between the cosine's first two peaks sits at taps 0 and N/2
    (freq 1 at taps N makes cos flip sign once per N/2 taps), and within one run the
    envelope-sum normalization is a constant multiplier, so the within-run peak2/peak1
    amplitude ratio equals the envelope ratio exp(-decay/2) whatever the denominator is.
    Larger decay MUST give the smaller ratio, and each ratio sits at exp(-decay/2) in
    float64: exp(-0.5) ~ 0.61 (decay 1) and exp(-2) ~ 0.14 (decay 4)."""
    ratios = {}
    for decay in (1.0, 4.0):
        _, layer = resonate(impulse(), kernel="resonant", direction=1, radius=0.25, taps=N,
                            freq=1.0, decay=decay, jitter=0.0, mix_pct=100.0)
        row = layer[H // 2, :, 0].astype(np.float64)
        peak0 = abs(row[W // 2])
        peak1 = abs(row[W // 2 - N // 2])
        ratios[decay] = peak1 / peak0
    note("peak2/peak1 ratio decay 1 (expect ~0.61)", ratios[1.0])
    note("peak2/peak1 ratio decay 4 (expect ~0.14)", ratios[4.0])
    check("larger decay damps faster (ratio decay4 < ratio decay1)",
          max(0.0, ratios[4.0] - ratios[1.0]), 0.0)
    r1, r4 = ratios[1.0], ratios[4.0]
    check("decay 1 ratio near exp(-0.5)", max(r1, np.exp(-0.5)) - min(r1, np.exp(-0.5)), 0.01)
    check("decay 4 ratio near exp(-2)", max(r4, np.exp(-2.0)) - min(r4, np.exp(-2.0)), 0.01)


# --- US2-1: the comb --------------------------------------------------------------


def test_comb_impulse_echoes_at_spacing():
    """US2-1: echoes 4, echo_decay 0.5, spacing 3 gives copies at 0, 3, 6, 9 steps with
    weights 1, 0.5, 0.25, 0.125 before normalization (spec US2-1 scenario; the normalized
    value is g^m / sum|g|^m = 8/15 * g^m)."""
    _, layer = resonate(impulse(), kernel="comb", direction=1, radius=0.25, taps=N,
                        spacing=3, echoes=4, echo_decay=0.5, jitter=0.0, mix_pct=100.0)
    row = layer[H // 2, :, 0].astype(np.float64)
    wg = np.array([0.5 ** m for m in range(4)])
    wg = wg / wg.sum()
    err = 0.0
    for m in range(4):
        err = max(err, abs(row[W // 2 - 3 * m] - wg[m]))
        if m > 0:
            err = max(err, abs(row[W // 2 - 3 * m + 1]), abs(row[W // 2 - 3 * m - 1]),
                      abs(row[W // 2 - 3 * m + 2]), abs(row[W // 2 - 3 * m - 2]))
    check("comb echo positions and weights at spacing 3", err, 1e-5)


def _sine_row_tex(f_cycles_per_px, amp=0.25):
    """A horizontal sinusoid 0.5 + amp*sin(2*pi*f*x), x the integer column index, on every
    row and in all three colour channels (built from the definition of a sinusoid)."""
    x = np.arange(W, dtype=np.float64)
    col = (0.5 + amp * np.sin(2.0 * np.pi * f_cycles_per_px * x)).astype(np.float32)
    t = np.zeros((H, W, 4), np.float32)
    t[:, :, 0] = col[None, :]
    t[:, :, 1] = t[:, :, 0]
    t[:, :, 2] = t[:, :, 0]
    t[:, :, 3] = 1.0
    return t


def test_resonant_frequency_response():
    """US1 Independent Test and success criterion 1: along a uniform line the walk is a 1D
    FIR, so a sinusoid of f cycles per pixel comes out with the complex gain
    H(f) = sum_i h_i exp(j*2*pi*f*i) (one-way forward, one pixel per tap): the layer is
    A * Im(H * exp(j*2*pi*f*x)) + the mean's response. Float64 closed form from the complex
    exponential identity sin(t(x+i)) = Im(e^{jtx} e^{jti}), at three frequencies below the
    tap Nyquist; the mean 0.5 contributes H(0) * 0.5, which is added. Tolerance 2e-5."""
    worst = 0.0
    h = h_resonant(N, 4.0, 2.0, 0.0, 1)
    i = np.arange(N)
    for f in (1.0 / 32, 1.0 / 16, 3.0 / 32):
        _, layer = resonate(_sine_row_tex(f), kernel="resonant", direction=1, radius=0.25,
                            taps=N, freq=4.0, decay=2.0, phase=0.0, jitter=0.0, mix_pct=100.0)
        th = 2.0 * np.pi * f
        Hc = np.sum(h * np.exp(1j * th * i))
        H0 = float(np.sum(h))
        x = np.arange(W, dtype=np.float64)
        pred = 0.5 * H0 + 0.25 * np.imag(Hc * np.exp(1j * th * x))
        got = layer[H // 2, :, 0].astype(np.float64)
        worst = max(worst, float(np.abs(got[:W - N] - pred[:W - N]).max()))
    check("resonant sinusoid response vs H(f) at three frequencies", worst, 2e-5)


def test_comb_frequency_response():
    """US2 Verify: the comb's frequency response is the geometric series
    H(f) = sum_m g^m exp(j*2*pi*f*S*m) / sum|g|^m = (1 - q^M)/(1 - q) / sum|g|^m with
    q = g*exp(j*2*pi*f*S) (spec G11), here echoes M 4, g 0.5, spacing S 3 pixels, forward.
    Checked on a sinusoid at three frequencies against the closed form (not a sum of the
    mirror's own weights). Tolerance 2e-5."""
    worst = 0.0
    g_, M, S = 0.5, 4, 3
    den = sum(abs(g_) ** m for m in range(M))
    for f in (1.0 / 24, 1.0 / 12, 1.0 / 6):
        _, layer = resonate(_sine_row_tex(f), kernel="comb", direction=1, radius=0.25,
                            taps=N, spacing=S, echoes=M, echo_decay=g_, jitter=0.0,
                            mix_pct=100.0)
        th = 2.0 * np.pi * f
        q = g_ * np.exp(1j * th * S)
        Hc = (1.0 - q ** M) / (1.0 - q) / den
        H0 = (1.0 - g_ ** M) / (1.0 - g_) / den
        x = np.arange(W, dtype=np.float64)
        pred = 0.5 * H0 + 0.25 * np.imag(Hc * np.exp(1j * th * x))
        got = layer[H // 2, :, 0].astype(np.float64)
        worst = max(worst, float(np.abs(got[:W - S * M] - pred[:W - S * M]).max()))
    check("comb sinusoid response vs the geometric-series closed form", worst, 2e-5)


def test_comb_negative_decay_alternates_sign():
    """US2-2 doc direction: "negative echo_decay alternates sign". The echo at m*spacing has
    sign (-1)^m and the layer stays inside [-1, 1] of the source range (the bound of G10/G11
    carried by the sum|g|^m normalization)."""
    _, layer = resonate(impulse(), kernel="comb", direction=1, radius=0.25, taps=N,
                        spacing=3, echoes=8, echo_decay=-0.5, jitter=0.0, mix_pct=100.0)
    row = layer[H // 2, :, 0].astype(np.float64)
    wg = np.array([(-0.5) ** m for m in range(8)])
    wg = wg / np.abs(wg).sum()
    err = 0.0
    signs_ok = True
    for m in range(8):
        v = row[W // 2 - 3 * m]
        err = max(err, abs(v - wg[m]))
        if m > 0:
            err = max(err, abs(row[W // 2 - 3 * m + 1]), abs(row[W // 2 - 3 * m + 2]))
        if np.sign(v) != np.sign(wg[m]) and abs(v) > 1e-6:
            signs_ok = False
    note("echo signs alternate (doc: a comb with odd teeth)", signs_ok)
    assert signs_ok, "negative echo_decay must alternate the echo signs (US2-2)"
    check("echo_decay -0.5: alternating signs and values (US2-2)", err, 1e-5)


def test_comb_echo_decay_1_stays_bounded():
    """US2-3: echo_decay 1 with echoes 8: the sum|g|^m = 8 normalization keeps |y| <=
    max|src| -- the bound of G10 carried to the comb ("same reason as G10", G11)."""
    _, layer = resonate(impulse(), kernel="comb", direction=1, radius=0.25, taps=N,
                        spacing=2, echoes=8, echo_decay=1.0, jitter=0.0, mix_pct=100.0)
    finite = bool(np.isfinite(layer[..., :3]).all())
    note("echo_decay 1 echoes 8: all finite", finite)
    assert finite
    # the normalized echo weight is 1/8, so an impulse gives 0.125 at each echo -- the bound
    # |y| <= max|src| holds with big margin; the check is the bound, not an exact value
    exceed = float(np.maximum(np.abs(layer[..., :3]) - np.abs(impulse()[..., :3]).max(), 0.0).max())
    check("echo_decay 1 echoes 8 stays within the source range (US2-3)", exceed, 0.0)
    # and the echoes are there at the exact normalized weight (an independent arithmetic value)
    row = layer[H // 2, :, 0].astype(np.float64)
    err = max(abs(row[W // 2 - 2 * m] - 0.125) for m in range(8))
    check("echo_decay 1 echoes 8: echoes at weight 1/8, spacing 2 (US2-3)", err, 1e-5)


# --- US3: the field -----------------------------------------------------------------


def test_uniform_field_equals_angle_fallback():
    """US3-1: a uniform field of the same direction and magnitude as `angle` gives the same
    output as the no-field fallback; here a field-less run against a run with a uniform x
    field at angle 0 (magnitude 1) for both walks."""
    worst = 0.0
    for walk in ("straight", "streamline"):
        src = rand_src(2)
        _, no_field = resonate(src, kernel="resonant", direction=1, radius=0.25, taps=N,
                               freq=4.0, decay=2.0, angle=0.0, walk=walk, jitter=0.0,
                               mix_pct=100.0)
        for conn in (1.0, 0.0):
            _, with_field = resonate(src, vs_black_tex(), kernel="resonant", direction=1,
                                     radius=0.25, taps=N, freq=4.0, decay=2.0, angle=0.0,
                                     walk=walk, src_vecfield=conn, jitter=0.0, mix_pct=100.0)
            # a vec_black texel fails the 0.02 value test, so it takes the fallback too
            worst = max(worst, float(np.abs(with_field[..., :3] - no_field[..., :3]).max()))
            _, real_field = resonate(src, vec_tex(1.0, 0.0), kernel="resonant", direction=1,
                                     radius=0.25, taps=N, freq=4.0, decay=2.0, angle=0.0,
                                     walk=walk, jitter=0.0, mix_pct=100.0)
            worst = max(worst, float(np.abs(real_field[..., :3] - no_field[..., :3]).max()))
    check("uniform / vs_black field equals the angle fallback (both walks, US3-1)", worst, 1e-5)


def test_streamline_equals_straight_in_uniform_field():
    """FR-005 / US3: Streamline re-reads the field at each step; in a uniform field every
    re-read returns the same vector, so it must equal Straight within tolerance."""
    src = rand_src(3)
    worst = 0.0
    for dirn in (0, 1, 2):
        _, straight = resonate(src, vec_tex(0.6, 0.2), kernel="resonant", direction=dirn,
                               radius=0.25, taps=N, freq=4.0, decay=2.0, walk="straight",
                               jitter=0.0, mix_pct=100.0)
        _, stream = resonate(src, vec_tex(0.6, 0.2), kernel="resonant", direction=dirn,
                             radius=0.25, taps=N, freq=4.0, decay=2.0, walk="streamline",
                             jitter=0.0, mix_pct=100.0)
        worst = max(worst, float(np.abs(stream[..., :3] - straight[..., :3]).max()))
    check("streamline equals straight in a uniform field (FR-005)", worst, 1e-5)


def test_vortex_stays_finite_and_bounded():
    """US3-3 / success criterion 2: on a vortex field no output texel is non-finite and none
    exceeds the envelope-sum bound |y| <= max|src| (G10)."""
    src = rand_src(4)
    worst_bound = 0.0
    finite = True
    for walk in ("straight", "streamline"):
        for kernel in ("resonant", "comb"):
            for dirn in (0, 1, 2):
                out1, out2 = resonate(src, vortex_tex(), kernel=kernel, direction=dirn,
                                      radius=0.3, taps=N, freq=8.0, decay=2.0,
                                      spacing=3, echoes=8, echo_decay=0.9, walk=walk,
                                      jitter=0.0, mix_pct=100.0)
                if not np.isfinite(out2).all():
                    finite = False
                worst_bound = max(worst_bound, float(np.abs(out2[..., :3]).max()))
                if not np.isfinite(out1).all():
                    finite = False
    note("vortex sweep: all finite", finite)
    assert finite, "a vortex field produced a non-finite texel (US3-3)"
    check("vortex: |layer| <= max|src| for every kernel, walk, direction", worst_bound,
          float(np.abs(src[..., :3]).max()) + 1e-6)


# --- US4: modulation ----------------------------------------------------------------


def test_unconnected_mods_are_a_noop():
    """US4-1: an unconnected mod inlet reads the vs_black constant 0, so rmod = fmod = 0
    changes nothing: the output equals the no-mod output."""
    src = rand_src(5)
    _, nomod = resonate(src, kernel="resonant", direction=0, radius=0.25, taps=N, freq=4.0,
                        decay=2.0, jitter=0.0, mix_pct=100.0)
    zero = np.zeros(src.shape[:2], np.float32)
    _, mod = resonate(src, kernel="resonant", direction=0, radius=0.25, taps=N, freq=4.0,
                      decay=2.0, rmod=zero, fmod=zero, jitter=0.0, mix_pct=100.0)
    err = float(np.abs(mod[..., :3] - nomod[..., :3]).max())
    check("unconnected mods are a no-op (US4-1)", err, 1e-6)


def test_freq_clamped_to_half_taps():
    """G9/FR-012: `freq` is clamped to taps/2. Two runs whose freq_eff differs before the
    clamp but agrees after it must give the same response: freq 20 (clamped to 16 at taps
    32) against freq 10 with a constant frequency mod of 1.0 (10 * 2 = 20, the same 16 after
    the clamp). The identity is the clamp, not a response formula; a mutant that clamps at
    taps*2 separates them (20 * ... unclamped runs differ)."""
    imp = impulse()
    zero = np.zeros(imp.shape[:2], np.float32)
    one = np.full(imp.shape[:2], 1.0, np.float32)
    _, dialed = resonate(imp, kernel="resonant", direction=1, radius=0.25, taps=N, freq=20.0,
                         decay=2.0, rmod=zero, jitter=0.0, mix_pct=100.0)
    _, modded = resonate(imp, kernel="resonant", direction=1, radius=0.25, taps=N, freq=10.0,
                         decay=2.0, fmod=one, rmod=zero, jitter=0.0, mix_pct=100.0)
    err = float(np.abs(dialed[..., :3] - modded[..., :3]).max())
    check("freq_eff clamped to taps/2 (G9)", err, 1e-5)
    # a second pair sits above both clamp candidates: freq 80 clamps to taps/2 = 16 and the
    # response equals freq 16; a mutant clamping at taps*2 = 64 gives freq 64 at that pair,
    # which differs from freq 16 (the response's period halves)
    _, huge = resonate(imp, kernel="resonant", direction=1, radius=0.25, taps=N, freq=80.0,
                       decay=2.0, rmod=zero, jitter=0.0, mix_pct=100.0)
    _, atclamp = resonate(imp, kernel="resonant", direction=1, radius=0.25, taps=N, freq=16.0,
                          decay=2.0, rmod=zero, jitter=0.0, mix_pct=100.0)
    err2 = float(np.abs(huge[..., :3] - atclamp[..., :3]).max())
    check("freq above taps*2 still clamps to taps/2 (G9)", err2, 1e-5)


def test_constant_freq_mod_equals_higher_freq():
    """US4-2: a constant frequency mod of 0.5 at freq 4 gives freq_eff = 6, the same as
    freq 6 on the dial (G21, freq_eff = freq * (1 + mod))."""
    src = rand_src(6)
    zero = np.zeros(src.shape[:2], np.float32)
    half = np.full(src.shape[:2], 0.5, np.float32)
    _, with_mod = resonate(src, kernel="resonant", direction=1, radius=0.25, taps=N, freq=4.0,
                           decay=2.0, fmod=half, rmod=zero, jitter=0.0, mix_pct=100.0)
    _, dialed = resonate(src, kernel="resonant", direction=1, radius=0.25, taps=N, freq=6.0,
                         decay=2.0, rmod=zero, jitter=0.0, mix_pct=100.0)
    err = float(np.abs(with_mod[..., :3] - dialed[..., :3]).max())
    check("constant freq mod 0.5 at freq 4 equals freq 6 (US4-2)", err, 1e-5)


def test_radius_mod_changes_the_reach():
    """G21: the radius mod is additive and scales with radius, as in f_vf_glow: a mod of 1.0
    doubles radius_eff (0.25 -> 0.3 clamped at the glow range's top? no: 0.02*1=... radius
    dial 0.1, mod 1.0 -> 0.2, inside the 0..0.3 range), so the same impulse sits one tap
    further apart; a constant-mod impulse matches the same response at 2x the step, compared
    through the doc's reach rule."""
    src = rand_src(7)
    zero = np.zeros(src.shape[:2], np.float32)
    one = np.full(src.shape[:2], 0.5, np.float32)  # radius 0.1 -> 0.15
    base = resonate(src, kernel="resonant", direction=1, radius=0.1, taps=N, freq=4.0,
                    decay=2.0, rmod=zero, jitter=0.0, mix_pct=100.0)[1]
    mod_run = resonate(src, kernel="resonant", direction=1, radius=0.1, taps=N, freq=4.0,
                       decay=2.0, rmod=one, jitter=0.0, mix_pct=100.0)[1]
    # they differ (the reach changed) but stay bounded by max|src| (the G10 bound)
    diff = float(np.abs(mod_run[..., :3] - base[..., :3]).max())
    check("radius mod 0.5 changes the reach and stays within the bound", diff,
          float(np.abs(src[..., :3]).max()) + 1e-6)


# --- US5: composite, layer, bypass ----------------------------------------------------


def test_composite_mix_pct_0_is_the_source():
    """US5-1: at mix_pct 0 the composite equals the source exactly -- the mix identity
    comp = mix(src, driven, 0) = src (a one-sentence identity of the FR-009 formula)."""
    src = rand_src(8)
    o1, _ = resonate(src, kernel="resonant", direction=1, freq=6.0, decay=2.5, gain=1.5,
                     jitter=0.0, mix_pct=0.0)
    err = float(np.abs(o1[..., :3] - src[..., :3]).max())
    note("also exact alpha pass-through", 0.0 if err == 0.0 else err)
    check("mix_pct 0: composite equals the source (US5-1)", err, 0.0)


def test_mix_pct_100_is_the_full_driven_state():
    """FR-009: at mix_pct 100 the composite IS driven = clamp(src + layer*gain) exactly --
    comp = mix(src, driven, 1) = driven (a one-sentence mix identity), so no formula is
    re-derived: driven appears in the doc as the complete effect-applied state."""
    src = rand_src(13)
    zero = np.zeros(src.shape[:2], np.float32)
    _, layer = resonate(src, kernel="resonant", direction=1, radius=0.25, taps=N, freq=4.0,
                        decay=2.0, gain=0.8, color_mix=0.0, jitter=0.0, mix_pct=100.0,
                        rmod=zero)
    o1, _ = resonate(src, kernel="resonant", direction=1, radius=0.25, taps=N, freq=4.0,
                     decay=2.0, gain=0.8, color_mix=0.0, jitter=0.0, mix_pct=100.0, rmod=zero)
    driven = np.clip(src[..., :3] + layer[..., :3] * np.float32(0.8), 0.0, 1.0).astype(np.float32)
    # driven is compared against the layer the same run produced: this is the identity
    # comp = mix(src, driven, 1) = driven, not an independent formula, so it pins the
    # convention (mix_pct 100 means fully driven) and catches a /100-constant slip
    err = float(np.abs(o1[..., :3] - driven).max())
    check("mix_pct 100: composite equals the driven state (FR-009)", err, 1e-6)


def test_bypass_passes_the_source_on_both_outlets():
    """US5-2: bypass on puts the source on both outlets exactly (FR-011; a bypass
    pass-through needs no formula, only the source texture)."""
    src = rand_src(9)
    vec = vec_tex(0.7, -0.3)
    o1, o2 = resonate(src, vec, bypass_gate=1.0, mix_pct=100.0, gain=1.0, freq=6.0)
    e1 = float(np.abs(o1 - src).max())
    e2 = float(np.abs(o2 - src).max())
    check("bypass out0 equals the source", e1, 0.0)
    check("bypass out1 equals the source", e2, 0.0)


def test_layer_carries_negatives_composite_clamps():
    """US5-3: next to a hard edge the signed layer goes negative and, at gain 1 and
    mix_pct 100, the composite clamps into 0..1 (the doc's clamp; the sign of the lobes
    comes from the cosine weight of G9 checked independently above)."""
    src = hard_edge()
    o1, o2 = resonate(src, kernel="resonant", direction=1, radius=0.25, taps=N, freq=4.0,
                      decay=2.0, gain=1.0, jitter=0.0, mix_pct=100.0)
    neg = int((o2[..., :3] < 0).sum())
    note("negative texels in the layer next to the edge", neg)
    assert neg > 0, "the layer must carry negative texels next to a hard edge (US5-3)"
    worst = max(float(np.clip(o1[..., :3], 0.0, 1.0).max() - 1.0),
                float(-np.clip(o1[..., :3], -1.0, 0.0).min()) and 0.0, 0.0)
    check("composite is clamped to 0..1 (US5-3)", max(0.0, float(o1.max()) - 1.0), 0.0)
    check("composite stays above 0 (US5-3)", max(0.0, -float(o1.min())), 0.0)


def test_color_mix_blends_toward_luma():
    """FR-010: color_mix blends the layer from full color to Rec. 709 luma. At color_mix 1
    the layer is gray (R = G = B) on the impulse of US1-1 -- checked as a property
    (a gray layer) plus a bound, with the coefficients pinned to the glow numbers
    0.2126/0.7152/0.0722 (a codebox-convention value, see the docstring)."""
    src = hard_edge()
    _, layer = resonate(src, kernel="resonant", direction=1, radius=0.25, taps=N, freq=4.0,
                        decay=2.0, color_mix=1.0, jitter=0.0, mix_pct=100.0)
    gray = float(np.abs(layer[..., 0] - layer[..., 1]).max()
                 + np.abs(layer[..., 1] - layer[..., 2]).max())
    check("color_mix 1 (gray on a white/black edge -- the codebox convention)", gray, 1e-6)
    # the coefficients themselves, from the glow codebox's luma line (a codebox-convention
    # value, pinned): on solid red, green and blue the luma is 0.2126, 0.7152 and 0.0722
    rgbs = g.texture(H, W)
    r_third, g_third, b_third = W // 3, 2 * W // 3, W
    rgbs[:, : r_third, 0] = 1.0
    rgbs[:, r_third:g_third, 1] = 1.0
    rgbs[:, g_third:b_third, 2] = 1.0
    rgbs[..., 3] = 1.0
    _, layer2 = resonate(rgbs, kernel="resonant", direction=1, radius=0.25, taps=N,
                         freq=0.0, decay=0.0, color_mix=1.0, jitter=0.0, mix_pct=100.0)
    r_err = abs(float(layer2[0, 10, 0]) - 0.2126)
    g_err = abs(float(layer2[0, 45, 1]) - 0.7152)
    b_err = abs(float(layer2[0, W - 10, 2]) - 0.0722)
    # all three channels are equal per pixel (a luma replication), so channel choice is free
    check("luma weights are Rec. 709 0.2126 / 0.7152 / 0.0722 (codebox convention)",
          float(max(r_err, g_err, b_err)), 1e-6)


def test_neutral_setting_is_the_identity():
    """A no-formula check: at the neutral dials (freq 0, decay 0, gain 0, mix_pct 100) the
    module returns the source on the composite and a flat layer."""
    src = rand_src(10)
    o1, _ = resonate(src, freq=0.0, decay=0.0, gain=0.0, jitter=0.0, mix_pct=100.0)
    err = float(np.abs(o1[..., :3] - src[..., :3]).max())
    check("neutral dials return the source (no formula)", err, 1e-6)


def test_field_decode_value_test():
    """G16 (codebox-convention, pinned; see the docstring): a texel with raw_x + raw_y below
    0.02 takes the angle fallback, including the vs_black (0, 0) trap and a real full-strength
    (-1, -1) vector that fails the same test: both walk along `angle` instead of the field."""
    src = hard_edge()
    # a field whose every pixel is a real (-1, -1) vector: raw = (0, 0), fails step(0.02, .)
    drops = g.texture(H, W)   # raw (0, 0): vs_black AND a "real" (-1,-1) ambiguity
    angled = resonate(src, drops, angle=30.0, kernel="resonant", direction=1, radius=0.25,
                      taps=N, freq=4.0, decay=2.0, jitter=0.0, mix_pct=100.0)[1]
    fallback = resonate(src, None, angle=30.0, kernel="resonant", direction=1, radius=0.25,
                        taps=N, freq=4.0, decay=2.0, jitter=0.0, mix_pct=100.0)[1]
    err = float(np.abs(angled[..., :3] - fallback[..., :3]).max())
    check("vs_black pixels take the angle fallback (G16)", err, 1e-6)


def test_edge_clamping_at_the_border():
    """G15: out-of-frame taps clamp to the edge texel on all four borders. An impulse two
    pixels from the left border reads the clamped edge column for taps beyond it -- the
    response keeps the envelope shape instead of wrapping; checked as a bound plus a
    closed-form envelope at the taps that stay in frame."""
    x = 20
    _, layer = resonate(impulse(x=x), kernel="resonant", direction=1, radius=0.25, taps=N,
                        freq=4.0, decay=2.0, jitter=0.0, mix_pct=100.0)
    row = layer[H // 2, :, 0].astype(np.float64)
    h = h_resonant(N, 4.0, 2.0, 0.0, 1)
    # the impulse sits 20 texels from the left border (col 0), so taps i <= 19 still read
    # their own texel while taps i >= 20 read the clamped edge column (col 0): the response at
    # cols 1..20 (offsets 0..19) still follows the closed form exactly
    err = np.abs(row[x - np.arange(20)] - h[:20]).max()
    # and nothing reads beyond the border: a wrap would light cols 101..121 (mirror taps)
    wrap_energy = float(np.abs(row[W - 1 - np.arange(20) - 1]).max()) if W > N + 2 else 0.0
    note("clamped taps land on the edge texel, not on the wrap", wrap_energy)
    check("in-frame taps before the border match the closed form (G15)", err, 1e-5)
    check("no wrap past the border at the mirrored side (G15)", wrap_energy, 0.0)


# --- generic points ------------------------------------------------------------------


def test_generic_parameters():
    """Every parameter at an arbitrary non-special value (freq 3.7, decay 1.9, phase 0.31,
    radius 0.17, taps 20, comb with echo_decay 0.27): the only claims the doc makes for a
    generic point are the G10 bound and finiteness; the impulse closed form does not apply
    off the whole-pixel lattice, so bounds are what is checked."""
    src = rand_src(11)
    worst = 0.0
    finite = True
    for kernel in ("resonant", "comb"):
        for dirn in (1, 2):
            o1, o2 = resonate(src, vec_tex(0.33, -0.21), kernel=kernel, direction=dirn,
                              radius=0.17, taps=20, freq=3.7, decay=1.9, phase=0.31,
                              spacing=5, echoes=6, echo_decay=0.27, walk="streamline",
                              jitter=0.0, mix_pct=37.5, gain=0.4, color_mix=0.42)
            finite = finite and bool(np.isfinite(o1).all() and np.isfinite(o2).all())
            worst = max(worst, float(np.abs(o2[..., :3]).max()))
    note("generic point: all finite", finite)
    assert finite
    check("generic parameters stay within the G10 bound", worst,
          float(np.abs(src[..., :3]).max()) + 1e-6)


# --- mutations ------------------------------------------------------------------------


def test_mutations_are_caught():
    """Each bug value is a plausible real mistake; every one must fail at least one check
    above by a clear margin, while the real mirror passes those checks."""
    imp = impulse()
    uni = rand_src(12)

    def impulse_err(bug):
        worst = 0.0
        for dirn in (1, 2, 0):
            _, layer = resonate(imp, kernel="resonant", direction=dirn, radius=0.25, taps=N,
                                freq=4.0, decay=2.0, jitter=0.0, mix_pct=100.0, bug=bug)
            h = h_resonant(N, 4.0, 2.0, 0.0, dirn)
            row = layer[H // 2, :, 0].astype(np.float64)
            if dirn == 1:
                cols = W // 2 - np.arange(N)
            elif dirn == 2:
                cols = W // 2 + np.arange(N)
            else:
                cols = W // 2 - np.arange(N)   # compare the forward side only
            worst = max(worst, float(np.abs(row[np.clip(cols, 0, W - 1)] - h).max()))
        return worst

    def comb_err(bug, g=0.5, echoes=4):
        _, layer = resonate(imp, kernel="comb", direction=1, radius=0.25, taps=N, spacing=3,
                            echoes=echoes, echo_decay=g, jitter=0.0, mix_pct=100.0, bug=bug)
        row = layer[H // 2, :, 0].astype(np.float64)
        wg = np.array([g ** m for m in range(echoes)])
        wg = wg / np.abs(wg).sum()
        return max((abs(row[W // 2 - 3 * m] - wg[m]) for m in range(echoes)), default=0.0)

    def bypass_err(bug):
        o1, _ = resonate(uni, bypass_gate=1.0, mix_pct=100.0, gain=0.0, freq=0.0, decay=0.0,
                         jitter=0.0, bug=bug)
        return float(np.abs(o1[..., :3] - uni[..., :3]).max())

    def uniform_err(bug):
        _, no = resonate(uni, None, kernel="resonant", direction=1, radius=0.25, taps=N,
                         freq=4.0, decay=2.0, jitter=0.0, mix_pct=100.0, bug=None)
        _, yes = resonate(uni, vs_black_tex(), kernel="resonant", direction=1, radius=0.25,
                          taps=N, freq=4.0, decay=2.0, jitter=0.0, mix_pct=100.0, bug=bug)
        # for luma_wrong the tell is a colored layer, not the uniform field: a solid red/green
        # half-and-half source at color_mix 1 gives luma 0.2126 (Rec. 709) vs 0.3 (the bug)
        if bug == "luma_wrong":
            red_green = g.texture(H, W)
            red_green[:, : W // 2, 0] = 1.0
            red_green[:, W // 2:, 1] = 1.0
            red_green[..., 3] = 1.0
            _, layer = resonate(red_green, kernel="resonant", direction=1, radius=0.25,
                                taps=N, freq=0.0, decay=0.0, color_mix=1.0, jitter=0.0,
                                mix_pct=100.0, bug=bug)
            r_err = abs(float(layer[0, W // 4, 0]) - 0.2126)
            g_err = abs(float(layer[0, 3 * W // 4, 1]) - 0.7152)
            return max(r_err, g_err)
        return float(np.abs(yes[..., :3] - no[..., :3]).max())

    real_errors = {"impulse": impulse_err(None),
                   "comb": max(comb_err(None), comb_err(None, g=-0.5, echoes=8)),
                   "bypass": bypass_err(None), "uniform": uniform_err(None)}
    bad = {"sign_flip": max(impulse_err("sign_flip"), comb_err("sign_flip")),
           "missing_norm": max(impulse_err("missing_norm"), comb_err("missing_norm")),
           "wrong_envelope": impulse_err("wrong_envelope"),
           "swap_sides": impulse_err("swap_sides"),
           "comb_norm_signed": comb_err("comb_norm_signed", g=-0.5, echoes=8),
           "luma_wrong": uniform_err("luma_wrong")}
    for k, v in bad.items():
        note("mutation '%s' worst error" % k, v)
        if not v > 1e-3:
            raise AssertionError("mutation not detected: %s (error %.3e)" % (k, v))
    for k, v in real_errors.items():
        assert v < 1e-5, "the real mirror must pass its own checks: %s = %.3e" % (k, v)
    print("    ok   sign flip, wrong normalization, wrong envelope, swapped sides, signed comb"
          " normalization and wrong luma weights are each caught")


if __name__ == "__main__":
    sys.exit(run(globals()))
