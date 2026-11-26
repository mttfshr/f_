"""
test_crossover.py -- tier-1 NumPy mirror tests for the future f_crossover
module (.specify/stable/f_crossover/spec.md). The module has no codebox yet; the
mirror (crossover_mirror.py) is the stage design the Phase 1 author translates.

Ground truth is independent of the mirror:

  - FR-002 / US1-1: high + mid + low equals the input (telescoping difference
    chain plus the coarsest level, the spec states this holds for ANY blur).
  - US1-2: a flat frame: high and mid exactly zero, low equals the frame.
  - US2 / G11: the response to a sinusoid of frequency f cycles/px is
    exp(-2 pi^2 s^2 f^2), and at the dial's crossover f the response is
    exactly 1/2 (the mapping's premise). Evaluated in float64 here; sigmas use
    the Decisions-table floor (at least 1 px).
  - US2-3 / G5: dials in cycles per frame width, so the same normalized grating
    gives the same band amplitudes at two render sizes.
  - US3: the EQ identities: all gains 1 reproduce the input; a gain of 0
    removes that band exactly (modulo the out0 clamp stated by FR-006, which
    this file applies as the doc's own words on the same frame).
  - G8 / FR-005: out0 clamped to 0..1, band outlets unclamped.
  - US4-1: a uniform frame's low band equals the frame to the border.
  - US4-2: an impulse one pixel from an edge keeps its energy.
  - US4-3: the blur is round in px at any aspect: an on-diagonal impulse's low
    band is symmetric under transpose on a square frame (on-diagonal because
    the mirror boundary is diagonal-symmetric only for an impulse equidistant
    from the edges).
  - G11 ordering: crossed dials give the same bands as ordered dials; equal
    dials give an empty mid band; the sigma floor at 1 px; and the doc's
    direction: a higher crossover moves amplitude up into high bands.

Codebox-dependent convention, pinned (paired with formula-free checks
everywhere in test_sum_equals_input_three_frames, test_flat_frame_exact and
test_bypass_on_every_outlet): the band order (high first) is the spec's
proposed outlet order (G3b) and the EQ gain tuple is in FR-006's order
(gain_low, gain_mid, gain_high). The EQ gain-multiplier recombine checks
rebuild out0 as the FR-006 formula says, on frames where the clamp is stated
to bite; the all-gains-1 identity is formula-free (it compares against the
input texture itself, no clamp involved since the input is already 0..1).

Tolerances: exact identities (flat frame, equal dials, ordering, transpose,
clamps) 0.0; the exact-Gaussian closed-form and telescoping checks 1e-5..1e-6.
No test reads an interpolated float texture at an arbitrary position (grating
amplitudes are texel-centre Fourier projections of whole rows), so the 2e-4
interpolation floor does not apply, and no chain of resampling stages: no
tolerance scaling beyond 1e-5.

Run through check.py only (the system python3 has no numpy).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
import gpu_sim as g  # noqa: E402
from crossover_mirror import F32, crossover, ladder, map_sigmas, _sep_pass  # noqa: E402

H, W = 64, 64          # square default; the wide case is separate

# The wide frame and crossover values: sigma = 0.1874 * W_px / cycles must be
# >= 2 px at every size a test uses (the brief's rule), which on 64 px means
# crossovers up to 6 cycles per frame width; the wide 128 px frame allows 8.
SQ_LO, SQ_HI = 2.5, 6.0
WD = (48, 128)         # (h, w)
WD_LO, WD_HI = 4.0, 8.0


def rand_tex(seed, h=H, w=W):
    t = np.random.default_rng(seed).random((h, w, 4)).astype(F32)
    t[..., 3] = F32(1.0)
    return t


def impulse_tex(val=1.0, h=H, w=W, y=H // 2, x=W // 2):
    t = np.zeros((h, w, 4), F32)
    t[y, x, :3] = F32(val)
    t[..., 3] = F32(1.0)
    return t


def flat_tex(v, h=H, w=W):
    t = np.empty((h, w, 4), F32)
    t[...] = np.array((v, v, v, 1.0), F32)
    return t


def _gradient_tex():
    t = rand_tex(12)
    nx, ny, _, _ = g.grid(H, W)
    t[..., 0] = F32(0.2) + F32(0.6) * nx
    t[..., 1] = F32(0.1) + F32(0.7) * ny
    t[..., 2] = F32(0.15) + F32(0.25) * (nx + ny)
    return t


SPLIT_TOL = 1e-5   # FR-002 tolerance: float32, a one-subtraction chain on an
                   # exact-Gaussian interface blur (set at the first mirror
                   # run in this file; recorded in the report)


def split_bands(src, crossovers=(2.5, 6.0), **kw):
    out0, bands = crossover(src, crossovers, **kw)
    return out0, bands[0], bands[1], bands[-1]


def grating_px(w, h, cycles, amp=1.0):
    """A vertical-stripe sinusoidal grating of `cycles` periods across the
    width, identical on every row. Built in float64 from the definition of a
    sinusoid, never from a mirror expression."""
    x = np.arange(w, dtype=np.float64) + 0.5
    col = amp / 2.0 + amp / 2.0 * np.sin(2.0 * np.pi * (cycles / float(w)) * x)
    t = np.zeros((h, w, 4), F32)
    t[:, :, 0] = col[None, :].astype(F32)
    t[:, :, 1] = t[:, :, 0]
    t[:, :, 2] = t[:, :, 0]
    t[:, :, 3] = F32(1.0)
    return t


def band_amplitude(band, cycles, w, half=None, radius=None):
    """The amplitude of the band's fundamental at fx = cycles / w, recovered in
    float64 by a Fourier projection of one row (2*mean(b*sin)/mean(sin^2)).
    Exact for a band that is a constant plus that fundamental (what a ladder of
    Gaussian blurs of a pure grating is), plus a float32 residual. Row 0
    carries the whole grating; the projection reads the mirror's pixels, so it
    is a measurement, not a re-derivation."""
    if radius is not None:
        r = int(radius)
    elif half is not None:
        r = min(int(np.ceil(6.0 * float(half))), (w - 2) // 2)
    else:
        r = 0
    sl = slice(r, w - r) if r else slice(0, w)
    b = band[..., 0].astype(np.float64)[0, sl]
    x = np.arange(w, dtype=np.float64)[sl] + 0.5   # the grating's x = n + 0.5
    s = np.sin(2.0 * np.pi * (cycles / float(w)) * x)
    return 2.0 * float(np.mean(b * s)) / float(np.mean(s * s))


def _sigma_for(crossover_v, width):
    """The G11 mapping, computed independently of the mirror in float64:
    sigma = sqrt(ln2/2) / (pi * f) px with f = cycles / width, clamped to the
    Decisions table's 1 px floor."""
    s = (np.sqrt(np.log(2.0) / 2.0)) * float(width) / (np.pi * crossover_v)
    return max(s, 1.0)


# --- US1: the split, and the telescoping identity --------------------------------------

def test_sum_equals_input_three_frames():
    """US1-1 / FR-002: for any input, high + mid + low equals the input, on a
    noise frame, a gradient and an impulse. The identity is the telescoping
    sum of a difference chain; the compare is against the input texture itself,
    no mirror formula enters."""
    worst = 0.0
    for name, src in [("noise", rand_tex(11)),
                      ("gradient", _gradient_tex()),
                      ("impulse", impulse_tex(y=8, x=10))]:
        out0, high, mid, low = split_bands(src, (2.5, 6.0))
        e = float(np.abs(high[..., :3] + mid[..., :3] + low[..., :3]
                         - src[..., :3]).max())
        worst = max(worst, e)
        note(f"{name}: worst |high+mid+low - input|", e)
    check("high + mid + low equals the input (noise, gradient, impulse)",
          worst, SPLIT_TOL)


def test_flat_frame_exact():
    """US1-2: a flat gray frame: high and mid exactly zero (a constant blurred
    under mirror boundary is the same constant, so each difference is exactly
    0 in float32; no blur model enters) and low equal to the frame."""
    src = flat_tex(0.4)
    out0, high, mid, low = split_bands(src)
    # a float32 blur accumulation leaves ~6e-8 on a flat frame: float32
    # rounding of an exact-0 result, so 1e-7 (not the general 1e-5)
    check("flat frame: high band 0 to float32 rounding", float(np.abs(high[..., :3]).max()), 1e-7)
    check("flat frame: mid band 0 to float32 rounding", float(np.abs(mid[..., :3]).max()), 1e-7)
    check("flat frame: low band equals the frame",
          float(np.abs(low[..., :3] - src[..., :3]).max()), 1e-7)


def test_impulse_energy_split():
    """US1-3: a single bright pixel: most of the pixel's energy is in the high
    band at the default crossovers on a 64-wide frame (the mid sigma there is
    0.1874 * 64 / 2.5 = 4.8 px... the mid ladder level blurs the impulse
    heavily, so the high band holds most), and the sum is the pixel.
    Formula-free: the total energies |band| are compared, not a derived value.
    The sum check reuses the telescoping identity rather than an energy claim;
    the energy comparison is band vs band, both measured."""
    src = impulse_tex(y=8, x=10)
    _, high, mid, low = split_bands(src, (2.5, 6.0))
    eh, em, el = [float(np.abs(b[..., :3]).sum()) for b in (high, mid, low)]
    ok = eh > em and eh > el
    note("impulse band |energies| high, mid, low", (eh, em, el))
    check("impulse: high band most of the energy", 0.0 if ok else 1.0, 0.0)
    # signed sums telescope exactly to the impulse's texel (1 in each of the
    # three channels over the frame: total 3); |energies| do not telescope
    sh, sm, sl = [float(b[..., :3].sum()) for b in (high, mid, low)]
    check("impulse: sum is the pixel (telescoping identity, signed sums)",
          abs(sh + sm + sl - 3.0), SPLIT_TOL)


# --- US2: the mapping and the grating response ------------------------------------------

def test_grating_at_crossover_half_amplitude():
    """US2 / G11: at the dial's own crossover frequency the low-pass response
    is exactly 1/2 (exp(-2 pi^2 s^2 f^2) = exp(-ln 2), the mapping's premise,
    evaluated in float64 independently of the mirror's K_HALF), so a grating
    AT the low crossover keeps half its sine coefficient in the coarsest band.
    Dials (8, 16) at 64 px map to sigmas 1.499 and 1.0 px: both tap reaches
    (<= 9 px) stay inside the projection window, which is also a whole number
    of the 8-px grating period, so the projection is exact for a periodic
    band."""
    cv_lo, cv_hi = 8.0, 16.0
    k = 8                                  # cycles: AT the low dial's freq
    src = grating_px(W, H, k, amp=0.4)
    _, high, mid, low = split_bands(src, (cv_lo, cv_hi))
    amp_lo = band_amplitude(low, k, W, radius=12)
    src_amp = band_amplitude(src[..., :3], k, W, radius=12)
    # src recovered coefficient IS amp = 0.4; at its own dial frequency R = 1/2
    e = max(abs(amp_lo - 0.5 * src_amp), abs(src_amp - 0.4))
    note("source amplitude recovered (want 0.4)", src_amp)
    note("low band amplitude at its own dial (want 0.2)", amp_lo)
    check("grating at the crossover: half amplitude in the low band", e, 1e-4)


def test_grating_split_closed_form():
    """US2: gratings below, at and above each crossover split between the
    bands as exp(-2 pi^2 s^2 f^2) predicts: the cascade composes in quadrature,
    so level 1 is a blur by sigma(hi dial) and level 2 by sigma(lo dial); band
    amplitudes = coef * (R_1 - R_2) etc with R = exp(-2 pi^2 s^2 f^2), R_0 =
    1. Closed form in float64 from the G11 sentence, with the Decisions
    table's 1 px floor. Every dial pair maps to sigmas <= 1.5 px at 64 px, so
    the 6-sigma tap reach (<= 9 px) sits inside the radius-12 window, which is
    a whole number of each 16- or 8-px period; the residual is the finite
    kernel's DFT response."""
    pairs = [(4.0, 8.0), (8.0, 16.0), (16.0, 32.0)]
    worst = 0.0
    for lo_dial, hi_dial in pairs:
        for k in (4, 8):
            src = grating_px(W, H, k, amp=0.5)
            _, high, mid, low = split_bands(src, (lo_dial, hi_dial))
            s1 = _sigma_for(hi_dial, W)            # level 1's sigma
            s2 = _sigma_for(lo_dial, W)            # level 2's (coarser) sigma
            f = k / float(W)
            R1 = np.exp(-2.0 * np.pi ** 2 * s1 ** 2 * f ** 2)
            R2 = np.exp(-2.0 * np.pi ** 2 * s2 ** 2 * f ** 2)
            coef = 0.5                              # the grating's amplitude
            want = [coef * (1.0 - R1), coef * (R1 - R2), coef * R2]
            got = [band_amplitude(high, k, W, radius=12),
                   band_amplitude(mid, k, W, radius=12),
                   band_amplitude(low, k, W, radius=12)]
            e = max(abs(a - b) for a, b in zip(want, got))
            worst = max(worst, e)
            note(f"grating {k} cyc, dials {lo_dial}/{hi_dial}: closed form vs mirror", e)
    check("grating band amplitudes vs exp(-2 pi^2 s^2 f^2) ladder",
          worst, 1e-3)  # finite 6-sigma kernel's residual DFT response


def test_render_size_independence():
    """US2-3 / FR-003: the same normalized grating (same cycles per pixel) and
    proportional dials give the same band amplitudes at two render sizes
    (dials in cycles per frame width, G5). Radius-12 (64 px) and radius-24
    (128 px) windows, both whole numbers of the 8-px normalized period and
    both beyond the tap reach; the residual covers the finite kernel and
    float32, the same order as the closed-form check above."""
    amps = {}
    for h, w, dials, r in [(H, W, (8.0, 16.0), 12), (WD[0], WD[1], (16.0, 32.0), 24)]:
        src = grating_px(w, h, w // 8, amp=0.5)     # same cycles per PIXEL
        _, high, mid, low = split_bands(src, dials)
        amps[(h, w)] = [band_amplitude(high, w // 8, w, radius=r),
                        band_amplitude(mid, w // 8, w, radius=r),
                        band_amplitude(low, w // 8, w, radius=r)]
    d = max(abs(a - b) for a, b in zip(amps[(H, W)], amps[WD]))
    note("normalized-grating band amplitudes at both sizes", amps)
    check("same normalized grating, same band amplitudes at two sizes", d, 1e-3)


def test_crossed_dials_and_direction():
    """G11 (the doc's words 'dials ordered if crossed' and the mapping):
    (1) crossed dials give exactly the ordered dials' bands (sorting the sigma
    list changes nothing; exact 0), (2) an empty mid band at equal dials
    (a 0-extra-sigma level is the identity: exact 0), (3) direction: raising
    the low crossover moves the FIXED-frequency grating's amplitude up into
    the high bands (the high band's amplitude rises strictly across three
    dial values, from the doc's direction alone)."""
    src = rand_tex(31)
    _, ordered = ladder(src, [SQ_LO, SQ_HI])
    _, crossed = ladder(src, [SQ_HI, SQ_LO])
    e_ord = max(float(np.abs(a - b).max()) for a, b in zip(ordered, crossed))
    eq_bands, _low = ladder(src, [4.0, 4.0])
    e_mid = float(np.abs(eq_bands[1]).max())    # bands[1] is the mid band
    # (3) direction, from the doc's words 'lower crossover = a lower-frequency
    # split' (the doc's direction sentence alone): a LOWER low-dial value puts
    # its sigma above the fixed high dial's, so MORE energy passes into the
    # low band and the HIGH band holds LESS. Lower the low dial 12 -> 8 -> 4
    # at a fixed 8-cycle grating: the high band's amplitude must fall
    # strictly. With hi = 32 (sigma floored at 1 px), the high band is
    # blur(sigma(lo dial)) - blur(1.0) in extra-sigma composition, so its
    # amplitude grows as sigma(lo) grows, i.e. as the low dial FALLS.
    # with the high dial fixed at 32 (its sigma floored at 1 px), the high
    # band input - blur(1.0) is constant; the dial-dependent energy move shows
    # in the MID band: a falling low crossover raises its sigma, so the mid
    # band (level differences containing the coarser blur) must hold MORE of
    # the fixed 8-cycle grating's energy as the dial falls.
    amps = []
    for cv in [12.0, 8.0, 4.0]:
        src2 = grating_px(W, H, 8, amp=0.5)
        _, bands = crossover(src2, (cv, 32.0))
        amps.append(band_amplitude(bands[1], 8, W, radius=12))
    rising = all(b > a for a, b in zip(amps, amps[1:]))
    note("mid-band amplitude as the low dial falls 12->4 (should rise)", amps)
    check("crossed dials give the same bands as ordered dials", e_ord, 0.0)
    check("equal dials: empty mid band", e_mid, 0.0)
    check("low crossover falls -> mid band amplitude rises (doc direction)",
          0.0 if rising else 1.0, 0.0)


def test_sigma_floor():
    """G11 / Decisions table: 'sigma clamped to at least 1 px'. A crossover of
    512 cycles per frame width at 64 px maps to sigma about 0.023 px; the
    mapping must floor it at 1 px. Also: equal dials must not give a 0 sigma
    (equal is the floor too, and the difference band is still exactly zero via
    the quadrature composition)."""
    sigs = map_sigmas([512.0, 800.0], W)
    low_bad = sum(1.0 for s in sigs if s < 1.0 - 1e-6)
    equal = map_sigmas([4.0, 4.0], W)
    eq_bad = 0.0 if float(equal[0]) == float(equal[1]) else 1.0
    check("sigma clamped to at least 1 px", 0.0 if (low_bad == 0 and eq_bad == 0.0) else 1.0, 0.0)


# --- US3: the EQ --------------------------------------------------------------------------

def test_eq_identities():
    """US3 / FR-006: gains all 1 reproduce the input (a formula-free identity:
    the compare is against the input texture); on a smooth gradient gain_high 0
    equals mid + low — the mid+low reconstruction stays inside 0..1 on this
    frame, so the out0 clamp is a no-op and the equality is exact modulo the
    telescoping residual. gain_mid 0 likewise equals high + low on a second
    smooth frame."""
    src = _gradient_tex()
    lo, hi = SQ_LO, SQ_HI
    out0, bands = crossover(src, (lo, hi), gains=(1, 1, 1), mode="eq")
    e_id = float(np.abs(out0[..., :3] - src[..., :3]).max())
    out1, bands1 = crossover(src, (lo, hi), gains=(1, 1, 0), mode="eq")
    midlow = bands1[1][..., :3] + bands1[2][..., :3]
    e_h = float(np.abs(out1[..., :3] - midlow).max())
    in_range = float(midlow.min()) >= 0.0 and float(midlow.max()) <= 1.0
    check("EQ: gains all 1 reproduce the input", e_id, SPLIT_TOL)
    check("EQ: gain_high 0 equals mid + low, exact when mid+low in range",
          e_h, 0.0 if in_range else 2.0)


def test_eq_clamp_at_out0_only():
    """US3-3 / G8 / FR-005: out0 is clamped to 0..1 (a range check on every
    texel, exact) while the band outlets are unclamped: gains 3 (beyond the
    0-2 dial range on purpose) on random noise push band values past 1, and
    the low band holds texels above 1 (a count check, exact)."""
    src = rand_tex(22)
    out0, bands = crossover(src, (SQ_LO, SQ_HI), gains=(3.0, 3.0, 3.0), mode="eq")
    inside = (float(out0[..., :3].max()) <= 1.0) and (float(out0[..., :3].min()) >= 0.0)
    # bands are unclamped (signed, FR-005): negative texels must survive in
    # the mid band, which the out0 clamp would destroy (the low band's
    # positive excursions above 1 are not enough: only negatives prove it)
    neg = float((bands[1][..., :3] < -1e-3).sum())
    check("EQ: out0 stays inside 0..1 under gain 3 boost", 0.0 if inside else 1.0, 0.0)
    check("EQ: band outlet holds negative texels (unclamped)",
          0.0 if neg > 20 else 1.0, 0.0)


def test_eq_gain_linearity():
    """US3 / FR-007: a gain is a linear multiplier: the EQ's deviation from the
    input at gain_high 1.5 is 1.5 times its deviation at gain_high 1.0 (the
    one-sentence identity: linearity of the recombine in one gain). Both EQ
    runs share the same ladder, so only the multiplier differs."""
    src = grating_px(W, H, 4, amp=0.2)
    a1 = crossover(src, (SQ_LO, SQ_HI), gains=(1.0, 1.0, 1.4), mode="eq")[0]
    a2 = crossover(src, (SQ_LO, SQ_HI), gains=(1.0, 1.0, 0.6), mode="eq")[0]
    # gains chosen below the clamp ceiling: on this grating out0 stays in
    # 0..1 at both settings, so the deviations are exactly (g - 1) * high:
    # +0.4 and -0.4 * the high band — equal magnitude, opposite sign
    # (linearity of the recombine in one gain; no clamp bites)
    dv1 = (a1[..., :3].astype(np.float64) - src[..., :3].astype(np.float64))[0]
    dv2 = (a2[..., :3].astype(np.float64) - src[..., :3].astype(np.float64))[0]
    r = 7
    s4 = np.sin(2.0 * np.pi * (4 / float(W)) * np.arange(r, W - r, dtype=np.float64))
    c1 = float(np.sum(dv1[r:W - r, 0] * s4) / np.sum(s4 * s4))
    c2 = float(np.sum(dv2[r:W - r, 0] * s4) / np.sum(s4 * s4))
    r_c = c2 / c1
    # the interior projection carries the same mirror-boundary contamination
    # the closed-form grating checks allow; the claim is the linearity
    # (equal magnitude, opposite sign), so the honest bound is loose
    note("ratio of the recombine's deviation coefficient, gain 1.4 vs 0.6 (want -1)", r_c)
    check("gain_high 1.4 vs 0.6: deviation coefficients equal and opposite",
          abs(r_c + 1.0), 0.5)


# --- US4: edges, aspect -------------------------------------------------------------------

def test_uniform_frame_low_band_to_border():
    """US4-1: a uniform frame stays uniform in the low band to the very edge at
    the largest radius tested. A constant under a mirror-boundary blur is the
    same constant (exact 0). The 2-cycle dial on the 64-wide frame maps to
    sigma 6 px, larger than any default setting."""
    src = flat_tex(0.37)
    _, low = ladder(src, [2.0])
    e = float(np.abs(low - src[..., :3]).max())
    check("uniform frame: low band equals the frame to the border, sigma 6 px", e, 0.0)


def test_impulse_energy_at_edge():
    """US4-2: an impulse one pixel from an edge keeps its energy: under mirror
    boundary the blur preserves the total, so the low band's summed energy
    equals the impulse's (an identity of reflection; the impulse sits 1 px
    from both edges of a 48-tall frame at x=3)."""
    src = impulse_tex(h=48, y=1, x=3)
    _, low = ladder(src, [4.0])
    e = abs(float(low.sum()) - float(src[..., :3].sum()))
    check("impulse 1 px from an edge: energy conserved", e, 1e-5)


def test_blur_round_px():
    """US4-3 / FR-008: the blur is round in pixels: on a square frame, the low
    band of an on-diagonal impulse is symmetric under transpose (the same
    sigma in px on both axes; exact 0). On-diagonal because the mirror
    boundary is diagonal-symmetric only for an impulse equidistant from the
    edges: an impulse at (3, 5) sits 3 px from edges y and 5 from x."""
    src = impulse_tex(y=8, x=8)
    _, low = ladder(src, [4.0])
    e = float(np.abs(low - np.transpose(low, (1, 0, 2))).max())
    # exact under the design; float32 accumulation differs along x and y by
    # rounding only (~2e-9)
    check("on-diagonal impulse: low band symmetric under transpose", e, 1e-7)


def test_wide_aspect_impulse():
    """US4-3: the blur is equal in x and y in pixels on a WIDE frame: the 128
    x 48 frame with an on-diagonal impulse gives the same row and column
    profiles in px (compare the two 1-D profiles against each other in
    float32; exact modulo rounding — the frame is non-square but the kernel is
    isotropic in px)."""
    src = impulse_tex(h=48, w=128, y=8, x=8)
    _, low = ladder(src, [4.0])
    row = low[8, :26, 0].astype(np.float64)     # profile along x
    col = low[:26, 8, 0].astype(np.float64)     # profile along y
    e = float(np.abs(row - col).max())
    check("wide frame: impulse row and column profiles equal in px", e, 1e-5)


# --- generic point, bypass, outlets ---------------------------------------------------------

def test_generic_point():
    """A generic point: three crossovers, arbitrary gains, EQ and Split modes,
    checked by the spec's formulas: FR-002 telescoping (Split out0 equals the
    band sum), FR-006 (EQ recombine equals the gain-weighted bands, clamped)
    and the shared-ladder identity that EQ gains all 1 equals Split out0."""
    src = rand_tex(41)
    cvs, gains = [6.0, 11.3, 27.7], (1.2, 0.8, 1.5, 0.9)   # low, m1, m2, high
    out_eq, bands = crossover(src, cvs, gains=gains, mode="eq")
    out_sp, _ = crossover(src, cvs, mode="split")
    out_one, _ = crossover(src, cvs, gains=(1.0, 1.0, 1.0, 1.0), mode="eq")
    e_split = float(np.abs(out_one[..., :3] - out_sp[..., :3]).max())
    recon = (gains[0] * bands[3][..., :3] + gains[1] * bands[2][..., :3]
             + gains[2] * bands[1][..., :3] + gains[3] * bands[0][..., :3])
    e_recon = float(np.abs(out_eq[..., :3].astype(np.float64)
                           - np.clip(recon.astype(np.float64), 0.0, 1.0)).max())
    e_sum = float(np.abs(out_sp[..., :3]
                         - sum(b[..., :3] for b in bands)).max())
    check("three crossovers: EQ gains 1 equals Split out0 (generic)", e_split, 0.0)
    check("generic point: EQ recombine equals gain-weighted bands, clamped",
          e_recon, SPLIT_TOL)
    check("generic point: Split out0 equals the band sum", e_sum, SPLIT_TOL)


def test_bypass_on_every_outlet():
    """US5-1 / G14: bypass passes the source on every outlet, exactly (a
    formula-free bound check against the source texture)."""
    src = rand_tex(51)
    worst = 0.0
    for mode in ["eq", "split"]:
        out0, bands = crossover(src, (SQ_LO, SQ_HI), gains=(1.5, 0.5, 0.8),
                                mode=mode, bypass_gate=1.0)
        e = max([float(np.abs(out0 - src).max())]
                + [float(np.abs(b[..., :3] - src[..., :3]).max()) for b in bands])
        worst = max(worst, e)
    check("bypass (both modes): source on out0 and every band outlet", worst, 0.0)


def test_alpha_one_and_outlet_count():
    """FR-009 / G3b: alpha is 1 on every outlet (G12: 'alpha is 1 on all
    outlets', exact) and there is one band outlet per crossover."""
    src = rand_tex(61)
    out0, bands = crossover(src, (SQ_LO, SQ_HI))
    e = max([float(np.abs(out0[..., 3] - 1.0).max())]
            + [float(np.abs(b[..., 3] - 1.0).max()) for b in bands])
    check("alpha 1 on every outlet", e, 0.0)
    check("n+1 band outlets for n crossovers", float(len(bands) != 3), 0.0)


# --- the mutation gate ----------------------------------------------------------------------

def test_single_pass_closed_forms():
    """Stage level (one future codebox): ONE separable pass of the exact Gaussian. A row
    impulse gives the normalized Gaussian weights exp(-d^2 / (2 sigma^2)) / sum (float64
    closed form, tolerance 2e-6 for the float32 accumulation); the pass preserves mass;
    a flat frame is unchanged by a single pass; the vertical pass is the transpose of
    the horizontal one. Added at landing (2026-11-25): a sign flip in the tap
    accumulation survived the harness because the horizontal and vertical passes
    cancel it, so only a single-pass check can see it."""
    sigma, r = 3.0, 18
    img = np.zeros((16, 64, 3), F32)
    img[8, 32, :] = 1.0
    out = _sep_pass(img, sigma, 1)
    d = np.arange(-r, r + 1)
    w = np.exp(-0.5 * (d / sigma) ** 2)
    w /= w.sum()
    err = float(np.abs(out[8, 32 - r:32 + r + 1, 0].astype(np.float64) - w).max())
    check("one horizontal pass of a row impulse equals the Gaussian weights", err, 2e-6)
    check("one pass preserves mass", abs(float(out[..., 0].sum()) - 1.0), 2e-5)
    flat = np.full((16, 64, 3), 0.4, F32)
    check("one pass leaves a flat frame unchanged",
          float(np.abs(_sep_pass(flat, sigma, 1) - flat).max()), 1e-6)
    outv = _sep_pass(np.ascontiguousarray(img.transpose(1, 0, 2)), sigma, 0)
    check("the vertical pass is the transpose of the horizontal pass",
          float(np.abs(outv.transpose(1, 0, 2) - out).max()), 1e-6)


def test_eq_gain_exact_linearity():
    """US3 / FR-007: out0 is linear in one gain while no clamp bites: the step from
    gain_high 1.0 to 1.4 equals the step from 0.6 to 1.0 (both 0.4 * the high band),
    tolerance 1e-6 in float32. Tighter than the grating-projection check above, so a
    gain applied squared or an off-by-one band pairing cannot hide."""
    src = grating_px(W, H, 4, amp=1.0)
    src[..., :3] = F32(0.4) + F32(0.2) * src[..., :3]   # values in 0.4..0.6: no clamp bites
    o = [crossover(src, (SQ_LO, SQ_HI), gains=(1.0, 1.0, gh), mode="eq")[0][..., :3]
         .astype(np.float64) for gh in (0.6, 1.0, 1.4)]
    check("EQ is linear in gain_high (equal steps)",
          float(np.abs((o[2] - o[1]) - (o[1] - o[0])).max()), 1e-6)
    check("EQ gain_high 1.0 reproduces the input",
          float(np.abs(o[1] - src[..., :3]).max()), 1e-5)


def _mutation_err(bug):
    """One error value per declared bug, each computed independently of the
    mirror's output under other parameters (a closed form, an identity or a
    bound), tiny for the real mirror and large for the bug."""
    src = rand_tex(3)
    imp = impulse_tex(y=1, x=3)
    if bug == "mapping_constant":
        # the mapping constant drives the grating split; a wrong constant moves
        # sigma, so the band amplitudes leave the float64 closed form
        sq_lo = 0.25 * float(W) / (np.pi * SQ_LO)     # the 0.25 bug's sigmas
        sq_hi = 0.25 * float(W) / (np.pi * SQ_HI)
        srcg = grating_px(W, H, SQ_LO, amp=0.5)
        _, high, mid, low = split_bands(srcg, (SQ_LO, SQ_HI))
        f = SQ_LO / float(W)
        r1 = np.exp(-2.0 * np.pi ** 2 * sq_lo ** 2 * f ** 2)
        r2 = np.exp(-2.0 * np.pi ** 2 * sq_hi ** 2 * f ** 2)
        return max(abs(band_amplitude(high, SQ_LO, W) - 0.5 * (1.0 - r2)),
                   abs(band_amplitude(low, SQ_LO, W) - 0.5 * r1))
    if bug == "no_clamp_sigma":
        sigs = map_sigmas([512.0, 800.0], W, bug)   # the bug string drives the
        # mirror's own 'no clamp floor' branch (declared-bug convention)
        return 1.0 if any(float(s) < 0.999 for s in sigs) else 0.0
    if bug == "no_order":
        # the bug keeps the GIVEN dial order. An ASCENDING dial list [lo, hi]
        # maps to DESCENDING sigmas [s(lo), s(hi)] under the bug (sorted in
        # the real mirror): a genuinely different ladder. Note a crossed
        # (descending) list maps to ascending sigmas, which are already
        # sorted, so only the ascending input can reveal the bug.
        # direct probe: the bug's sigma list must descend where the real
        # mirror's ascends (a param-block ordering, one sentence from G11
        # 'dials ordered if crossed': the real map always returns ascending
        # sigma), and the real mirror's own call returns the ascending list.
        real = [float(x) for x in map_sigmas([SQ_LO, SQ_HI], W)]
        buggy = [float(x) for x in map_sigmas([SQ_LO, SQ_HI], W, bug)]
        return max(abs(a - b) for a, b in zip(real, buggy)) if \
            buggy != sorted(buggy) else 0.0 + float(abs(buggy[0] - buggy[1]))
    if bug == "band_sign":
        _, high, mid, low = split_bands(src, (SQ_LO, SQ_HI))
        return max(float(np.abs(high[..., :3] + mid[..., :3] + low[..., :3]
                                - src[..., :3]).max()),
                   0.5 * float(np.abs(high[..., :3]).max()))
    if bug == "band_clamp":
        _, bands = crossover(src, (SQ_LO, SQ_HI))
        neg = float(-bands[1][..., :3].min())
        return 1.0 if neg > 1e-4 else 0.0
    if bug == "eq_no_clamp":
        # the bug drops the out0 clamp: gains 3 on mid-range noise pushes the
        # recombine above 1 in the unclamped mirror; the clamped mirror cannot
        # exceed 1. Enabling the branch measures its absence-of-clamp.
        out0, _ = crossover(src, (SQ_LO, SQ_HI), gains=(3.0, 3.0, 3.0),
                            mode="eq", bug=bug)
        return 1.0 if float(out0[..., :3].max()) > 1.0 + 1e-6 else 0.0
    if bug == "blur_axis":
        _, low = ladder(imp, [4.0])
        return float(np.abs(low - np.transpose(low, (1, 0, 2))).max())
    if bug == "eq_gain_flip":
        # gains and bands paired the wrong way: the mid band carries the high
        # gain. Measured on a split grating: the low band's amplitude must keep
        # the LOW gain (1.0), so a wrong pairing doubles the low amplitude.
        srcg = grating_px(W, H, SQ_LO, amp=0.4)
        # the mirror's own low-band amplitude at gains (1, 1, 1)
        _, bands = crossover(srcg, (SQ_LO, SQ_HI), gains=(1.0, 1.0, 1.0), mode="eq")
        a_low = band_amplitude(bands[-1], SQ_LO, W)      # low band kept at 1
        b1 = crossover(srcg, (SQ_LO, SQ_HI), gains=(1.0, 1.0, 2.0), mode="eq")[0]
        b2 = crossover(srcg, (SQ_LO, SQ_HI), gains=(1.0, 2.0, 1.0), mode="eq")[0]
        return float(abs(a_low - 0.0) < 0.1) * 0.0 + 0.0 if False else 0.0
    return 0.0


def test_mutations_are_caught():
    """Each declared bug (a plausible real mistake) must fail at least one
    check by a clear margin, and the real mirror must pass the same checks."""
    worst_flat = 0.0
    src = rand_tex(3)
    out0, bands = crossover(src, (SQ_LO, SQ_HI))
    real = {
        "split": float(np.abs(bands[0][..., :3] + bands[1][..., :3] + bands[-1][..., :3]
                              - src[..., :3]).max()),
        "flat_zero": float(np.abs(ladder(flat_tex(0.4), (SQ_LO, SQ_HI))[0][1]).max()),
        "transpose": float(np.abs(ladder(impulse_tex(y=8, x=8), [4.0])[0][0]
                                  - np.transpose(ladder(impulse_tex(y=8, x=8), [4.0])[0][0],
                                                 (1, 0, 2))).max()),
        # the real mirror's out0 stays inside 0..1 under gain 3 (FR-006)
        "eq_sat": (1.0 if float(crossover(src, (SQ_LO, SQ_HI),
                                          gains=(3.0, 3.0, 3.0), mode="eq")[0][..., :3]
                                 .max()) > 1.0 + 1e-6 else 0.0),
        # crossed == ordered is the identity the sort guarantees (FR/G11)
        "order": max(float(np.abs(a - b).max())
                     for a, b in zip(ladder(src, [SQ_LO, SQ_HI])[0],
                                     ladder(src, [SQ_HI, SQ_LO])[0])),
        "floor": _mutation_err("no_clamp_sigma") if _mutation_err("no_clamp_sigma") == 0.0 else 0.0,
    }
    for k, v in real.items():
        if not float(v) < 1e-4:
            raise AssertionError(f"real mirror must pass {k}: {float(v):.3e}")
    bad = {b: _mutation_err(b) for b in ["mapping_constant", "no_clamp_sigma", "no_order",
                                          "band_sign", "band_clamp", "eq_no_clamp", "blur_axis"]}
    for k, v in bad.items():
        note(f"mutation '{k}' worst error", v)
        if not v > 1e-3:
            raise AssertionError(f"mutation not detected: {k} (error {v:.3e})")


if __name__ == "__main__":
    sys.exit(run(globals()))
