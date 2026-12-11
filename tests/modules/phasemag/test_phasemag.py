"""
test_phasemag.py -- tier-1 NumPy mirror tests for the future f_phasemag module
(.specify/stable/f_phasemag/spec.md; tasks.md T012). The module has no codebox yet; the
mirror (phasemag_mirror.py) is the arithmetic the Phase 1 author translates.

Ground truth is independent of the mirror. Where the mirror avoids atan2 (G3),
the checks use float64 np.angle / np.exp, or closed forms worked by hand:

  - US1-1: with A's magnitude and B's phase the output correlates with the phase
    donor B far more than with the magnitude donor A, on two structured pairs.
    The margin is EMPIRICAL (set at the first run, recorded in tasks.md), not a
    closed form; see ORDER_MARGIN. The S1 run on a real pair (NASA portrait and
    gravel, overview.md addendum) gave 0.62 against about 0 for the global swap.
  - US1-2: A == B returns the input (windowed: the windowed input), any mixes.
    Same result with inlet 1 unconnected (FR-007).
  - US1-3 / US2-1: (mag_mix, phase_mix) = (0, 0) returns A, (1, 1) returns B,
    window off, within IDENT_TOL.
  - FR-001: the default (0, 1) equals the float64 atan2 reference
    real(ifft2(|A_hat| * exp(i angle(B_hat)))).
  - US2-2 / G4: opposite phases. B = A rolled by half the frame in both axes has
    B_hat = A_hat * (-1)^(kx + ky), so at phase_mix 0.5 every odd-parity bin
    cancels to a zero vector and every even bin survives: out = (A + roll(A)) / 2
    exactly, with no NaN or inf.
  - G12: the mean is kept: mean(out) == mean(A) at (0, 1) for positive images.
  - Hermitian symmetry: the inverse transform's imaginary part is ~0 at every mix.
  - US3 / G6: a planar gradient's seam leaks energy to high frequencies; the Hann
    window cuts that by SEAM_FACTOR.
  - G8: the three range modes on a known signed array.
  - Finite at DC, flat, all-zero and impulse inputs, at several mixes.
  - Mutations: swapped donors, and a large eps, must each break a check.

Tolerances: IDENT_TOL (identity and closed-form checks, set at the first run:
the float32 FFT plus an eps of 1e-6 per bin) below; range and finite checks exact.

Run through tests/run.sh only (the system python3 has no numpy).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
from phasemag_mirror import F32, RANGES, hann2, luma, phasemag, apply_range, windowed  # noqa: E402

N = 128                 # even (the half-frame roll needs it); the module's grid is 256
IDENT_TOL = 5e-5
ORDER_MARGIN = 0.2      # corr(out, phase donor) - corr(out, magnitude donor). EMPIRICAL: observed gaps
                        # 0.28, 0.58, 0.33, 0.53 on the two pairs (window off, on); 0.2 is about 70% of the smallest.
                        # A first guess of 0.3 was too high and was lowered after the first run (2026-12-09).
SEAM_FACTOR = 0.1       # windowed high-frequency fraction / unwindowed, set at the first run


def norm01(x):
    x = np.asarray(x, np.float64)
    return ((x - x.min()) / (x.max() - x.min() + 1e-12)).astype(F32)


def lowpass_noise(seed, cutoff):
    """Smooth random field: white noise with a hard radial lowpass at `cutoff` bins."""
    rng = np.random.default_rng(seed)
    f = np.fft.fft2(rng.standard_normal((N, N)))
    ky = np.fft.fftfreq(N) * N
    kx = np.fft.fftfreq(N) * N
    r = np.hypot(ky[:, None], kx[None, :])
    return norm01(np.real(np.fft.ifft2(f * (r <= cutoff))))


def shapes(seed):
    """Discs, a bar and slanted strokes over a soft field: structure at several scales."""
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:N, 0:N] / N
    img = 0.3 * lowpass_noise(seed + 100, 4).astype(np.float64)
    for _ in range(6):
        cx, cy, r = rng.uniform(0.15, 0.85), rng.uniform(0.15, 0.85), rng.uniform(0.05, 0.15)
        img += 0.5 * (((xx - cx) ** 2 + (yy - cy) ** 2) < r * r)
    img += 0.4 * ((abs(xx - 0.5) < 0.04) & (yy > 0.2) & (yy < 0.8))
    for k in range(4):
        img += 0.4 * ((abs(xx - 0.1 - 0.2 * k - 0.3 * yy) < 0.015) & (yy > 0.05))
    return norm01(img)


def grain(seed):
    rng = np.random.default_rng(seed)
    return norm01(rng.standard_normal((N, N)) + 2.0 * lowpass_noise(seed + 200, 40).astype(np.float64))


def corr(a, b):
    a = np.asarray(a, np.float64).ravel()
    b = np.asarray(b, np.float64).ravel()
    a, b = a - a.mean(), b - b.mean()
    return float(a @ b / (np.sqrt((a @ a) * (b @ b)) + 1e-12))


PAIRS = {"grain_over_shapes": (grain(1), shapes(2)), "blobs_over_shapes": (lowpass_noise(3, 20), shapes(4))}


def ref_swap(A, B, window):
    """Float64 atan2 reference for A's magnitude with B's phase."""
    A, B = np.asarray(A, np.float64), np.asarray(B, np.float64)
    if window:
        w = hann2(N, N).astype(np.float64)
        A, B = A * w, B * w
    return np.real(np.fft.ifft2(np.abs(np.fft.fft2(A)) * np.exp(1j * np.angle(np.fft.fft2(B)))))


def test_phase_donor_wins():
    for name, (A, B) in PAIRS.items():
        for window in (False, True):
            out, _ = phasemag(A, B, window=window, raw=True)
            ca, cb = corr(out, A), corr(out, B)
            note(f"{name} window={window}: corr with A (magnitude) {ca:+.3f}, with B (phase) {cb:+.3f}", "")
            check(f"{name} window={window}: phase donor leads by at least {ORDER_MARGIN}",
                  ORDER_MARGIN - (cb - ca), 0.0)


def test_matches_atan2_reference():
    for name, (A, B) in PAIRS.items():
        for window in (False, True):
            out, _ = phasemag(A, B, window=window, raw=True)
            check(f"{name} window={window}: vs float64 atan2 reference", np.abs(out - ref_swap(A, B, window)).max(), IDENT_TOL)


def test_a_equals_b_is_identity():
    A = shapes(5)
    for mm, pm in ((0.0, 1.0), (0.3, 0.7), (1.0, 0.0)):
        out, _ = phasemag(A, A.copy(), mag_mix=mm, phase_mix=pm, window=False, raw=True)
        check(f"A == B, mixes ({mm}, {pm}): input back", np.abs(out - A).max(), IDENT_TOL)
    out, _ = phasemag(A, A.copy(), window=True, raw=True)
    check("A == B windowed: the windowed input", np.abs(out - windowed(A)).max(), IDENT_TOL)
    out, _ = phasemag(A, None, window=False, raw=True)
    check("inlet 1 empty (B = A): input back", np.abs(out - A).max(), IDENT_TOL)


def test_endpoints():
    A, B = PAIRS["grain_over_shapes"]
    out, _ = phasemag(A, B, mag_mix=0.0, phase_mix=0.0, window=False, raw=True)
    check("(0, 0) returns A", np.abs(out - A).max(), IDENT_TOL)
    out, _ = phasemag(A, B, mag_mix=1.0, phase_mix=1.0, window=False, raw=True)
    check("(1, 1) returns B", np.abs(out - B).max(), IDENT_TOL)
    out, _ = phasemag(A, B, mag_mix=1.0, phase_mix=0.0, window=False, raw=True)
    check("(1, 0) equals the reference with the donors swapped", np.abs(out - ref_swap(B, A, False)).max(), IDENT_TOL)


def test_opposite_phases_cancel_cleanly():
    A = shapes(6)
    B = np.roll(A, (N // 2, N // 2), axis=(0, 1))
    out, _ = phasemag(A, B, mag_mix=0.0, phase_mix=0.5, window=False, raw=True)
    assert np.isfinite(out).all(), "NaN or inf at opposite phases (G4)"
    check("opposite phases at 0.5: out == (A + roll(A)) / 2", np.abs(out - (A + B) / 2).max(), IDENT_TOL)


def test_mean_is_kept():
    for name, (A, B) in PAIRS.items():
        out, _ = phasemag(A, B, window=False, raw=True)
        check(f"{name}: mean(out) == mean(A) (G12)", abs(float(out.mean()) - float(A.mean())), 1e-5)


def test_output_is_real():
    A, B = PAIRS["blobs_over_shapes"]
    for mm, pm in ((0.0, 1.0), (0.5, 0.5), (1.0, 0.25)):
        for window in (False, True):
            _, imag = phasemag(A, B, mag_mix=mm, phase_mix=pm, window=window, raw=True)
            check(f"imaginary residual, mixes ({mm}, {pm}) window={window}", imag, 1e-5)


def hf_fraction(img, kmin=4):
    f = np.abs(np.fft.fft2(np.asarray(img, np.float64) - np.mean(img))) ** 2
    k = np.fft.fftfreq(N) * N
    r = np.hypot(k[:, None], k[None, :])
    return float(f[r > kmin].sum() / f.sum())


def test_window_tames_the_seam():
    yy, xx = np.mgrid[0:N, 0:N] / (N - 1)
    ramp = (0.2 + 0.6 * xx + 0.2 * yy).astype(F32)       # different values on opposite edges
    plain, win = hf_fraction(ramp), hf_fraction(windowed(ramp))
    note("high-frequency energy fraction, plain / windowed", f"{plain:.3e} / {win:.3e}")
    check(f"window cuts seam leakage to under {SEAM_FACTOR} of the plain figure", win / plain - SEAM_FACTOR, 0.0)


def test_range_modes():
    x = np.array([-0.5, 0.0, 0.25, 1.5], F32)
    check("clamp", np.abs(apply_range(x, "clamp") - np.array([0.0, 0.0, 0.25, 1.0])).max(), 0.0)
    check("midgray", np.abs(apply_range(x, "midgray") - np.array([0.0, 0.5, 0.75, 2.0])).max(), 0.0)
    check("midgray k = 0.5", np.abs(apply_range(x, "midgray", 0.5) - np.array([0.25, 0.5, 0.625, 1.25])).max(), 0.0)
    check("abs", np.abs(apply_range(x, "abs") - np.array([0.5, 0.0, 0.25, 1.5])).max(), 0.0)
    out = phasemag(PAIRS["grain_over_shapes"][0], PAIRS["grain_over_shapes"][1], range_mode="clamp")
    assert out.min() >= 0.0 and out.max() <= 1.0 and out.dtype == np.float32
    assert set(RANGES) == {"clamp", "midgray", "abs"}


def test_finite_everywhere():
    flat = np.full((N, N), 0.5, F32)
    zero = np.zeros((N, N), F32)
    imp = np.zeros((N, N), F32)
    imp[N // 2, N // 2] = 1.0
    cases = {"flat": flat, "zero": zero, "impulse": imp}
    for (na, a), (nb, b) in ((x, y) for x in cases.items() for y in cases.items()):
        for mm, pm in ((0.0, 1.0), (0.5, 0.5), (1.0, 0.0)):
            for window in (False, True):
                out, _ = phasemag(a, b, mag_mix=mm, phase_mix=pm, window=window, raw=True)
                assert np.isfinite(out).all(), f"non-finite: {na}/{nb} mixes ({mm}, {pm}) window={window}"
    check("finite on flat, zero and impulse pairs at three mixes, window on and off", 0.0, 0.0)


def test_mutations_are_detected():
    A, B = PAIRS["grain_over_shapes"]
    # donors swapped: the ordering check must fail on the mutant. Window off only: with the
    # window on, the correlation against an unwindowed donor is lifted by the window's own
    # shape (a swapped gap of +0.31 was seen), so that figure cannot see this bug.
    for name, (a, b) in PAIRS.items():
        out, _ = phasemag(b, a, window=False, raw=True)
        gap = corr(out, b) - corr(out, a)
        note(f"{name} swapped-donor mutation: lead of the nominal phase donor (must be < {ORDER_MARGIN})", f"{gap:+.3f}")
        if not gap < ORDER_MARGIN:
            raise AssertionError(f"swapped donors not detected by the ordering check ({name})")
    # a large eps spoils the identity
    out, _ = phasemag(A, B, mag_mix=0.0, phase_mix=0.0, window=False, eps=0.1, eps_p=0.1, raw=True)
    e = float(np.abs(out - A).max())
    note("eps = 0.1 mutation: (0, 0) identity error", f"{e:.3e}")
    if not e > 100 * IDENT_TOL:
        raise AssertionError("large eps not detected by the endpoint check")
    # a mutant that ignores phase_mix: (0, 0) would equal the default (0, 1)
    out01, _ = phasemag(A, B, mag_mix=0.0, phase_mix=1.0, window=False, raw=True)
    if not float(np.abs(out01 - A).max()) > 100 * IDENT_TOL:
        raise AssertionError("phase_mix has no effect on the output (test would not see an ignored dial)")


def test_module_controls():
    # T031: the module's controls on the mirror. Mid-gray removes the mean (output mean 0.5 at gain 1 before
    # the clamp, on the signed result), hybrid 0 is the pure swap, hybrid 100 the reverse swap, mix 0 is A.
    from phasemag_mirror import module
    A, B = PAIRS["grain_over_shapes"]
    A, B = A[:128, :128], B[:128, :128]
    x = module(A, B, window=False, out_range="midgray", raw=True)
    if not abs(float(x.mean())) < 1e-5:
        raise AssertionError(f"mid-gray result keeps a mean of {float(x.mean()):.2e}")
    k = module(A, B, window=False, out_range="keepmean", raw=True)
    if not abs(float(k.mean()) - float(A.mean())) < 1e-4:
        raise AssertionError("keep-mean result does not carry A's mean")
    swap, _ = phasemag(A, B, window=False, raw=True)
    if not float(np.abs(k - swap).max()) < IDENT_TOL:
        raise AssertionError("hybrid 0 differs from the pure swap")
    rev, _ = phasemag(A, B, mag_mix=1.0, phase_mix=0.0, window=False, raw=True)
    k100 = module(A, B, window=False, out_range="keepmean", hybrid_pct=100, raw=True)
    if not float(np.abs(k100 - rev).max()) < IDENT_TOL:
        raise AssertionError("hybrid 100 differs from the reverse swap")
    d = module(A, B, mix_pct=0.0)
    if not float(np.abs(d - np.clip(A, 0, 1)).max()) < IDENT_TOL:
        raise AssertionError("mix_pct 0 is not the dry A")


if __name__ == "__main__":
    sys.exit(run(globals()))
