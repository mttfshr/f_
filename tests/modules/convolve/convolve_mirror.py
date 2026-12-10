"""
convolve_mirror.py -- NumPy mirror of the future f_convolve module
(.specify/f_convolve/spec.md; tasks.md T011). No codebox exists yet; each function
is one future stage. Images are float32; complex fields are complex64.

Pipeline (spec G2 to G10):
    minify source (RGB) and IR (luma) to the grid with a box average
    -> IR normalized to sum 1, or a delta if the sum is not positive (G5)
    -> R + iG ride one complex field, B another (G6); the IR is a third real field
    -> multiply spectra, inverse -> R = Re(u), G = Im(u), B = Re(v)
    -> magnify bilinear -> gain, mix_pct against the dry source, clamp 0..1 (G9, G10)
Edge (G7): "wrap" convolves on the grid as it is (circular); "pad" shrinks the picture
and the IR to half the grid, places them in the middle of a zero grid, and crops the
middle back: an exact "same-size" linear convolution, 128 squared useful at grid 256.

Findings that the codebox author needs (T010, T011):
  - the IR must sit CENTERED on the grid (middle texel at (g/2, g/2)); the DFT wants it
    at the origin. In the spectrum that is a multiplication by (-1)^(kx + ky) (exact for
    even g), so no extra pass: `centered_spectrum`.
  - gen_dft.py's last stage (ix) keeps only the real part of each field; for the R + iG
    packing both parts must be kept (keep_imag).
  - a spectrum multiply is a convolution, not a correlation (jit.convolve is correlation).

Chosen where the spec is silent (open for Matt): `dft_axis` follows the shader's index
rule mod(k*n, N); minify is a box average by an integer factor; magnify is bilinear at
texel centers with edge clamp; the IR's luma is taken from a gray array by the caller.
"""
import numpy as np

F32 = np.float32
C64 = np.complex64
EDGES = ("wrap", "pad")


# ---- the transform, as the GPU stages compute it ----
def dft_axis(x, axis, inverse=False, dtype=C64):
    """One separable DFT stage: sum over n of x[n] * exp(-/+ 2 pi i * mod(k n, N) / N);
    the inverse also divides by N (gen_dft.py's `/ N`). `x` is a square complex array."""
    n_ = x.shape[axis]
    k = np.arange(n_)
    idx = (k[:, None] * k[None, :]) % n_
    sgn = 1.0 if inverse else -1.0
    w = np.exp(sgn * 2j * np.pi * idx / n_).astype(dtype)
    x = np.asarray(x).astype(dtype)
    out = w @ x if axis == 0 else x @ w.T
    return out / n_ if inverse else out


def fft2_stages(x):
    return dft_axis(dft_axis(x, 1), 0)


def ifft2_stages(x):
    return dft_axis(dft_axis(x, 0, inverse=True), 1, inverse=True)


# ---- grid transfer ----
def box_minify(a, g):
    a = np.asarray(a, F32)
    h, w = a.shape[:2]
    if h == g and w == g:
        return a.copy()
    if h % g or w % g:
        raise ValueError(f"box_minify needs an integer factor: {h}x{w} -> {g}")
    fy, fx = h // g, w // g
    shp = (g, fy, g, fx) + a.shape[2:]
    return a.reshape(shp).mean(axis=(1, 3)).astype(F32)


def magnify(a, h, w):
    """Bilinear at texel centers with edge clamp, (g, g[, C]) -> (h, w[, C])."""
    a = np.asarray(a, F32)
    g0, g1 = a.shape[:2]

    def axis_weights(n_out, n_in):
        pos = np.clip((np.arange(n_out) + 0.5) * n_in / n_out - 0.5, 0, n_in - 1)
        i0 = np.floor(pos).astype(int)
        i1 = np.minimum(i0 + 1, n_in - 1)
        return i0, i1, (pos - i0).astype(F32)

    y0, y1, fy = axis_weights(h, g0)
    x0, x1, fx = axis_weights(w, g1)
    fy = fy.reshape((-1, 1) + (1,) * (a.ndim - 2))
    fx = fx.reshape((1, -1) + (1,) * (a.ndim - 2))
    top = a[y0][:, x0] * (1 - fx) + a[y0][:, x1] * fx
    bot = a[y1][:, x0] * (1 - fx) + a[y1][:, x1] * fx
    return (top * (1 - fy) + bot * fy).astype(F32)


# ---- IR handling ----
def delta(c):
    h = np.zeros((c, c), F32)
    h[c // 2, c // 2] = F32(1.0)
    return h


def ir_prepare(h, normalize=True, guard=1e-6):
    """G5: divide by the sum; a sum at or below `guard` (zero or negative) becomes a delta."""
    h = np.asarray(h, F32)
    if not normalize:
        return h
    s = float(h.sum())
    return delta(h.shape[0]) if s <= guard else (h / F32(s)).astype(F32)


def centered_spectrum(h_centered):
    """Spectrum of an IR whose middle texel is at (g/2, g/2): the plain spectrum times
    (-1)^(kx + ky), one multiply instead of a shift (even g)."""
    g = h_centered.shape[0]
    k = np.arange(g)
    sign = (1 - 2 * ((k[:, None] + k[None, :]) % 2)).astype(F32)
    return fft2_stages(h_centered.astype(C64)) * sign


# ---- the core, on grid-sized images ----
def conv_core(s, h_centered, edge="wrap", keep_imag=True):
    """s: (c, c, 3) float32 picture on the content grid; h_centered: (c, c) IR, middle at
    (c/2, c/2), already prepared. Returns (c, c, 3). keep_imag=False is the template's ix
    stage unchanged (a known-bad variant kept for the test that proves the finding)."""
    s = np.asarray(s, F32)
    c = s.shape[0]
    if edge == "pad":
        g, o = 2 * c, c // 2
        S = np.zeros((g, g, 3), F32)
        S[o:o + c, o:o + c] = s
        Hh = np.zeros((g, g), F32)
        Hh[o:o + c, o:o + c] = h_centered
    elif edge == "wrap":
        g, o, S, Hh = c, 0, s, np.asarray(h_centered, F32)
    else:
        raise ValueError(f"edge must be one of {EDGES}, got {edge!r}")
    Hs = centered_spectrum(Hh)
    u = (S[..., 0] + 1j * S[..., 1]).astype(C64)
    v = S[..., 2].astype(C64)
    ur = ifft2_stages(fft2_stages(u) * Hs)
    vr = ifft2_stages(fft2_stages(v) * Hs)
    out = np.stack([ur.real, ur.imag if keep_imag else np.zeros_like(ur.real), vr.real], axis=-1).astype(F32)
    return out[o:o + c, o:o + c] if edge == "pad" else out


# ---- the whole module ----
def convolve(src, ir=None, g=256, normalize=True, edge="wrap", gain=1.0, mix_pct=100.0):
    """src: (H, W, 4) float32 RGBA at render size; ir: (h, w) float32 gray or None (a delta).
    Both sizes must be integer multiples of the content grid."""
    src = np.asarray(src, F32)
    H, W = src.shape[:2]
    c = g if edge == "wrap" else g // 2
    s = box_minify(src[..., :3], c)
    h = delta(c) if ir is None else box_minify(ir, c)
    h = ir_prepare(h, normalize)
    grid = conv_core(s, h, edge)
    wet = magnify(grid, H, W) * F32(gain)
    dry = src[..., :3]
    m = F32(mix_pct) / F32(100.0)
    rgb = np.clip(dry + (wet - dry) * m, F32(0.0), F32(1.0))
    out = np.empty_like(src)
    out[..., :3] = rgb
    out[..., 3] = F32(1.0)
    return out


# ---- packing the IR into a spare field (T014's option; tested, not chosen) ----
def separate_pair(V):
    """V = fft2(a + i b) for real a, b. Returns (fft2(a), fft2(b)) by conjugate symmetry:
    a_hat(k) = (V(k) + conj(V(-k))) / 2, b_hat(k) = (V(k) - conj(V(-k))) / (2i)."""
    Vm = np.conj(np.roll(np.flip(V, (0, 1)), 1, axis=(0, 1)))       # conj(V(-k))
    return (V + Vm) / 2, (V - Vm) / 2j
