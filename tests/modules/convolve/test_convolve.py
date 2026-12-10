"""
test_convolve.py -- tier-1 NumPy mirror tests for the future f_convolve module
(.specify/f_convolve/spec.md; tasks.md T012). The module has no codebox yet; the
mirror (convolve_mirror.py) is the arithmetic the Phase 1 author translates.

Ground truth is independent of the mirror's FFT path: a DIRECT convolution written
from the definition, out[y, x] = sum over IR texels of h * s[y - dy, x - dx], either
circular (Wrap) or zero-padded (Pad), is the reference for every convolution check;
the stage DFT is checked against np.fft separately.

  - DFT: the shader-index separable DFT (mod(k n, N)) equals np.fft.fft2 and its
    inverse round-trips (the `test_fft_separable.py` named in gen_dft.py is missing,
    so this is the stand-in check).
  - US1-1: an impulse convolved with an ASYMMETRIC normalized IR returns the IR, placed
    at the impulse (so a flipped IR, i.e. correlation, or an uncentered IR, is caught).
  - US1-2: a Gaussian IR equals a circular Gaussian blur done directly (the spec cites
    the f_crossover mirror, whose edge is a mirror boundary, not circular; so the
    reference here is a direct circular blur with the same kernel).
  - US1-3: no IR (a delta) returns the source.
  - US2-1: the R + iG / B packing equals three separate real convolutions; the template's
    real-part-only last stage (keep_imag=False) loses G, which is the T010 finding.
  - US2-2: a uniform frame keeps its level with normalize on, and scales by the IR's sum
    with it off; a zero-sum or negative-sum IR is a delta (G5's guard).
  - US3: an impulse near the right edge puts energy on the left in Wrap and none in Pad,
    where the result equals a zero-padded direct convolution.
  - centering: multiplying by (-1)^(kx + ky) equals shifting the IR to the origin.
  - T014's option, tested but not chosen: an IR packed into a second field's imaginary
    part separates by conjugate symmetry.
  - G9, G10: gain, mix_pct and the clamp on the full path.
  - Mutations: an uncentered IR, a reflected IR and a real-part-only inverse must fail.

Tolerances: TOL for float32 results of an FFT chain (set at the first run, recorded in
tasks.md); exact checks 0.0.

Run through tests/run.sh only (the system python3 has no numpy).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402
from convolve_mirror import (F32, C64, box_minify, magnify, delta, ir_prepare, dft_axis,  # noqa: E402
                             fft2_stages, ifft2_stages, centered_spectrum, conv_core,
                             convolve, separate_pair)

C = 32                 # content grid for the checks (the module uses 256; the math does not depend on it)
TOL = 2e-5


def rng_img(seed, shape):
    return np.random.default_rng(seed).random(shape).astype(F32)


def asym_ir(c=C):
    """Asymmetric IR, middle texel at (c/2, c/2): arms of length 8 right, 5 up, 3 left, plus one far texel."""
    h = np.zeros((c, c), F32)
    cy = cx = c // 2
    h[cy, cx] = 1.0
    h[cy, cx + 1:cx + 9] = 1.0
    h[cy - 5:cy, cx] = 1.0
    h[cy, cx - 3:cx] = 1.0
    h[cy + 4, cx + 4] = 1.0
    return h


def direct_conv(s, h_centered, circular=True):
    """Reference: sum over IR texels. s (n, n) or (n, n, k); h (n, n) with its middle at (n/2, n/2)."""
    n = s.shape[0]
    cy = cx = n // 2
    out = np.zeros(s.shape, np.float64)
    for (iy, ix) in zip(*np.nonzero(h_centered)):
        dy, dx = iy - cy, ix - cx
        w = float(h_centered[iy, ix])
        if circular:
            out += w * np.roll(s.astype(np.float64), (dy, dx), axis=(0, 1))
        else:
            sh = np.zeros(s.shape, np.float64)
            ys, xs = slice(max(dy, 0), n + min(dy, 0)), slice(max(dx, 0), n + min(dx, 0))
            yd, xd = slice(max(-dy, 0), n + min(-dy, 0)), slice(max(-dx, 0), n + min(-dx, 0))
            sh[ys, xs] = s[yd, xd]
            out += w * sh
    return out


def maxerr(a, b):
    return float(np.abs(np.asarray(a, np.complex128) - np.asarray(b, np.complex128)).max())


def test_dft_stages_match_numpy():
    x = (rng_img(1, (C, C)) + 1j * rng_img(2, (C, C))).astype(np.complex128)
    got = dft_axis(dft_axis(x, 1, dtype=np.complex128), 0, dtype=np.complex128)
    check("forward (float64 twiddles) vs np.fft.fft2", maxerr(got, np.fft.fft2(x)) / np.abs(np.fft.fft2(x)).max(), 1e-12)
    back = dft_axis(dft_axis(got, 0, True, np.complex128), 1, True, np.complex128)
    check("inverse round trip (float64)", maxerr(back, x), 1e-12)
    g32 = fft2_stages(x.astype(C64))
    check("float32 forward vs np.fft.fft2 (relative to the peak)", maxerr(g32, np.fft.fft2(x)) / np.abs(np.fft.fft2(x)).max(), 1e-5)
    check("float32 round trip", maxerr(ifft2_stages(g32), x), TOL)


def test_impulse_returns_the_ir():
    h = asym_ir()
    hn = ir_prepare(h, True)
    s = np.zeros((C, C, 3), F32)
    py, px = 11, 13
    s[py, px, :] = 1.0
    out = conv_core(s, hn, "wrap")
    want = np.roll(hn.astype(np.float64), (py - C // 2, px - C // 2), axis=(0, 1))
    for ch in range(3):
        check(f"impulse -> IR at the impulse, channel {ch}", maxerr(out[..., ch], want), TOL)
    check("output sums to the IR's sum (normalized: 1)", abs(float(out[..., 0].sum()) - 1.0), 1e-5)


def test_gaussian_ir_equals_direct_blur():
    sigma, r = 2.0, 12
    ax = np.arange(-r, r + 1, dtype=np.float64)
    k1 = np.exp(-ax ** 2 / (2 * sigma ** 2))
    k2 = np.outer(k1, k1)
    h = np.zeros((C, C), np.float64)
    h[C // 2 - r:C // 2 + r + 1, C // 2 - r:C // 2 + r + 1] = k2
    s = rng_img(3, (C, C, 3))
    out = conv_core(s, ir_prepare(h.astype(F32), True), "wrap")
    want = direct_conv(s, h / h.sum(), True)
    check("Gaussian IR vs direct circular blur", maxerr(out, want), TOL)


def test_no_ir_is_identity():
    s = rng_img(4, (C, C, 3))
    check("delta IR returns the source (core)", maxerr(conv_core(s, delta(C), "wrap"), s), TOL)
    src = np.ones((C, C, 4), F32)
    src[..., :3] = s
    out = convolve(src, None, g=C, normalize=True, edge="wrap")
    check("no IR through the whole module at render == grid size", maxerr(out[..., :3], s), TOL)
    check("alpha is 1", maxerr(out[..., 3], 1.0), 0.0)


def test_packing_leaks_nothing():
    h = ir_prepare(asym_ir(), True)
    s = rng_img(5, (C, C, 3))
    out = conv_core(s, h, "wrap")
    for ch in range(3):
        check(f"channel {ch} equals its own direct convolution", maxerr(out[..., ch], direct_conv(s[..., ch], h, True)), TOL)
    bad = conv_core(s, h, "wrap", keep_imag=False)
    e = maxerr(bad[..., 1], direct_conv(s[..., 1], h, True))
    note("real-part-only inverse (the template's ix stage): worst G-channel error", f"{e:.3e}")
    if not e > 1e-2:
        raise AssertionError("dropping the imaginary part was not detected")


def test_normalization_and_guard():
    h = asym_ir()
    flat = np.full((C, C, 3), 0.5, F32)
    check("uniform 0.5 with normalize on stays 0.5", maxerr(conv_core(flat, ir_prepare(h, True), "wrap"), 0.5), TOL)
    out = conv_core(flat, ir_prepare(h, False), "wrap")
    check(f"normalize off scales by the IR sum ({h.sum():.0f})", maxerr(out, 0.5 * float(h.sum())), 1e-4)
    s = rng_img(6, (C, C, 3))
    for name, z in (("zero IR", np.zeros((C, C), F32)), ("negative-sum IR", -asym_ir())):
        check(f"{name} with normalize on is a delta", maxerr(conv_core(s, ir_prepare(z, True), "wrap"), s), TOL)


def test_edge_wrap_and_pad():
    h = ir_prepare(asym_ir(), True)
    s = np.zeros((C, C, 3), F32)
    s[C // 2, C - 2, :] = 1.0
    w = conv_core(s, h, "wrap")
    p = conv_core(s, h, "pad")
    check("Wrap: energy reaches the left columns (> 0.01 of total)", 0.01 - float(w[:, :8, 0].sum() / w[..., 0].sum()), 0.0)
    check("Wrap equals circular direct", maxerr(w[..., 0], direct_conv(s[..., 0], h, True)), TOL)
    check("Pad: no energy in the left half", float(np.abs(p[:, :C // 2, 0]).max()), 1e-6)
    check("Pad equals zero-padded direct (linear, same size)", maxerr(p[..., 0], direct_conv(s[..., 0], h, False)), TOL)
    s2 = rng_img(7, (C, C, 3))
    check("Pad on a noise frame equals zero-padded direct", maxerr(conv_core(s2, h, "pad"), direct_conv(s2, h, False)), 5e-5)


def test_centering_by_sign_ramp():
    h = asym_ir()
    shifted = np.fft.fft2(np.fft.ifftshift(h.astype(np.float64)))
    check("(-1)^(kx+ky) equals shifting the IR to the origin", maxerr(centered_spectrum(h), shifted) / np.abs(shifted).max(), 1e-5)


def test_ir_packed_into_a_second_field():
    a, b = rng_img(8, (C, C)).astype(np.float64), rng_img(9, (C, C)).astype(np.float64)
    ah, bh = separate_pair(np.fft.fft2(a + 1j * b))
    check("separated first field", maxerr(ah, np.fft.fft2(a)) / np.abs(np.fft.fft2(a)).max(), 1e-12)
    check("separated second field", maxerr(bh, np.fft.fft2(b)) / np.abs(np.fft.fft2(b)).max(), 1e-12)


def test_minify_magnify():
    flat = np.full((64, 64, 3), 0.3, F32)
    check("box minify of a flat frame", maxerr(box_minify(flat, 16), 0.3), 1e-7)
    check("bilinear magnify of a flat frame", maxerr(magnify(box_minify(flat, 16), 64, 64), 0.3), 1e-7)
    cb = (np.indices((4, 4)).sum(axis=0) % 2).astype(F32)
    check("2x2 box average of a checkerboard is 0.5", maxerr(box_minify(cb, 2), 0.5), 0.0)
    a = rng_img(10, (16, 16, 3))
    check("magnify to the same size is the identity", maxerr(magnify(a, 16, 16), a), 1e-7)


def test_gain_mix_clamp():
    src = np.full((C, C, 4), 0.25, F32)
    src[..., 3] = 1.0
    base = dict(g=C, normalize=True, edge="wrap")
    check("gain 1 on a flat frame", maxerr(convolve(src, None, gain=1.0, **base)[..., :3], 0.25), TOL)
    check("gain 2 doubles", maxerr(convolve(src, None, gain=2.0, **base)[..., :3], 0.5), TOL)
    check("gain 8 clamps at 1", maxerr(convolve(src, None, gain=8.0, **base)[..., :3], 1.0), 0.0)
    check("mix_pct 0 is the dry source", maxerr(convolve(src, None, gain=2.0, mix_pct=0.0, **base)[..., :3], 0.25), 0.0)
    check("mix_pct 50 at gain 2 is halfway", maxerr(convolve(src, None, gain=2.0, mix_pct=50.0, **base)[..., :3], 0.375), TOL)


def test_mutations_are_detected():
    h = ir_prepare(asym_ir(), True)
    s = np.zeros((C, C, 3), F32)
    s[11, 13, :] = 1.0
    want = np.roll(h.astype(np.float64), (11 - C // 2, 13 - C // 2), axis=(0, 1))
    good = maxerr(conv_core(s, h, "wrap")[..., 0], want)
    if not good < TOL:
        raise AssertionError("the real path must pass")
    # an IR placed at the origin corner instead of the middle: the output is shifted by half a grid
    off = maxerr(conv_core(s, np.roll(h, (-C // 2, -C // 2), axis=(0, 1)), "wrap")[..., 0], want)
    # a reflected IR (correlation instead of convolution)
    refl = np.roll(h[::-1, ::-1], (1, 1), axis=(0, 1))
    ref = maxerr(conv_core(s, refl, "wrap")[..., 0], want)
    for name, e in (("uncentered IR", off), ("reflected IR", ref)):
        note(f"mutation '{name}' worst error", f"{e:.3e}")
        if not e > 1e-2:
            raise AssertionError(f"mutation not detected: {name} ({e:.3e})")


if __name__ == "__main__":
    sys.exit(run(globals()))
