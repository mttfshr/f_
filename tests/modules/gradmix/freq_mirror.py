"""
freq_mirror.py -- NumPy mirror of f_rivalry's Frequency mode (.specify/stable/f_rivalry/spec_freq.md, plan_freq.md; tasks_freq.md T002).
No codebox exists yet: every function is the arithmetic of one future stage, float32 unless noted.

The competing cells are Fourier bins. rivalry's state texture is 256 x 256 and is READ as the spectrum, DC at the centre
(texel 128 is bin 0; texel j is bin j - 128, so bin -k is texel (256 - j) % 256). The step is rivalry_mirror.step with equal
drive (ia = ib = 1: its default), so the competition needs no new math here.

Stages:
  fpic      A and B reduced to 128 x 128 (box), luma, mirrored to 256 x 256, packed A + iB (one complex field)
  fwt       weight over frequency w = smoothstep((A - B) widened by 0.8), Gaussian sigma 3 bins (wrapped, radius 9), then made
            Hermitian (w(k) = (w(k) + w(-k)) / 2) so the result is real
  fbin      from U = F(A + iB): F_A = (U(k) + conj U(-k)) / 2, F_B = (U(k) - conj U(-k)) / (2i); crossed:
            |F| = w |F_A| + (1 - w) |F_B|, phase = normalize((1 - w) F_A / |F_A| + w F_B / |F_B|) (A leads where w is high:
            A's magnitude with B's phase); eps guards 1e-6 as f_phasemag; the DC bin is kept
  inverse   real part; the top-left 128 x 128 quarter (the unmirrored picture) is the luma result
  out       Luminance only (spec Q3): result spread set to the mean spread of the two reduced pictures, mean kept, then the
            correction c = result - luma(0.5 (A + B)) at 128 x 128 is magnified (bilinear, clamped at the frame edge) and added
            to the full-size 50/50 mix of the pictures, times Mix, clamped 0..1 (the same final stage as Seamless)
"""
import numpy as np

import gradmix_mirror as gm
from rivalry_mirror import new_state, step

F = np.float32
GRID = 256
INNER = 128
SOFT = F(0.8)
SIGMA = 3.0
RADIUS = 9
EPS = F(1e-6)


def reduce_luma(p, n=INNER):
    """(H, W, 3 or 4) picture -> (n, n) luma of its box average."""
    return gm.luma(gm.minify(np.asarray(p, F)[..., :3], n))


def fpic(a, b):
    """Reduced, mirrored luma pair, packed A + iB: complex64 (256, 256)."""
    ma, mb = gm.mirror_pad(reduce_luma(a)), gm.mirror_pad(reduce_luma(b))
    return (ma.astype(np.complex64) + 1j * mb.astype(np.complex64)).astype(np.complex64)


def widen(d, soft=SOFT):
    w = F(0.02) + F(soft) * F(0.5)
    t = np.clip(d / (F(2) * w) + F(0.5), 0, 1).astype(F)
    return (t * t * (F(3) - F(2) * t)).astype(F)


def gauss_kernel(sigma=SIGMA, radius=RADIUS):
    x = np.arange(-radius, radius + 1, dtype=np.float64)
    k = np.exp(-0.5 * (x / sigma) ** 2)
    return (k / k.sum()).astype(F)


def blur(w, sigma=SIGMA, radius=RADIUS):
    """Separable Gaussian, wrapped (the spectrum is periodic)."""
    k = gauss_kernel(sigma, radius)
    out = np.zeros_like(w)
    for i, kv in enumerate(k):
        out += kv * np.roll(w, i - radius, 1)
    w2 = out
    out = np.zeros_like(w)
    for i, kv in enumerate(k):
        out += kv * np.roll(w2, i - radius, 0)
    return out.astype(F)


def hermitian(w):
    """w(k) = (w(k) + w(-k)) / 2 on the centred grid: bin -k of texel j is texel (N - j) % N."""
    n = w.shape[0]
    idx = (n - np.arange(n)) % n
    return (F(0.5) * (w + w[np.ix_(idx, idx)])).astype(F)


def fwt(state, soft=SOFT):
    """The weight over frequency, centred grid, Hermitian: float32 (256, 256), A leads where high."""
    return hermitian(blur(widen((state[..., 0] - state[..., 1]).astype(F), soft)))


def split(u):
    """The two spectra from the packed one, by Hermitian symmetry: returns (F_A, F_B) on the unshifted grid."""
    n = u.shape[0]
    idx = (n - np.arange(n)) % n
    um = np.conj(u[np.ix_(idx, idx)])           # conj U(-k)
    return ((u + um) / 2).astype(np.complex64), ((u - um) / (2j)).astype(np.complex64)


def fbin(u, w_centered):
    """The per-bin stage on the unshifted grid: u complex64 (256, 256), w the centred weight; returns complex64."""
    w = np.fft.ifftshift(w_centered).astype(F)          # texel j holds bin j - 128: unshift to bin order
    fa, fb = split(u)
    ma, mb = np.abs(fa), np.abs(fb)
    mag = w * ma + (F(1) - w) * mb
    ph = (F(1) - w) * (fa / (ma + EPS)) + w * (fb / (mb + EPS))
    ph = ph / (np.abs(ph) + EPS)
    return (mag * ph).astype(np.complex64)


def luma_result(a, b, state, soft=SOFT):
    """Stages fpic .. inverse: the real luma result on the 256 grid and the discarded imaginary part's size."""
    u = np.fft.fft2(fpic(a, b))
    x = np.fft.ifft2(fbin(u, fwt(state, soft)))
    return x.real.astype(F), float(np.abs(x.imag).max())


def normalize(lh, la, lb):
    """Set the spread of lh to the mean spread of la and lb (the reduced pictures), keep its mean."""
    m = lh.mean()
    return (m + (lh - m) * ((la.std() + lb.std()) / 2 / max(float(lh.std()), 1e-6))).astype(F)


def frequency(a, b, state, mix_pct=100.0, soft=SOFT, raw=False):
    """The module's picture in Frequency mode (Luminance): (H, W, 4) float32, alpha 1."""
    a3, b3 = np.asarray(a, F)[..., :3], np.asarray(b, F)[..., :3]
    h, w = a3.shape[:2]
    x, _ = luma_result(a3, b3, state, soft)
    inner = x[:INNER, :INNER]
    la, lb = reduce_luma(a3), reduce_luma(b3)
    lh = normalize(inner, la, lb)
    c = (lh - F(0.5) * (la + lb)).astype(F)                  # correction at 128 x 128 against the 50/50 mix's luma
    c_full = gm.magnify(c, h, w, wrap=False)[..., None]
    mixed = (F(0.5) * (a3 + b3)).astype(F)
    out = mixed + F(mix_pct / 100.0) * c_full
    if not raw:
        out = np.clip(out, 0, 1)
    return np.concatenate([out, np.ones((h, w, 1), F)], -1).astype(F)


def run_state(n_steps, seed=1, **dials):
    """The spectrum state after n_steps equal-drive steps from a reset."""
    s = new_state(GRID, GRID, seed)
    for t in range(1, n_steps + 1):
        s = step(s, t, seed, **dials)
    return s


# ---- Per channel (Matt, 2026-12-18: "per channel"); two forms, both measured in test_freq.py ------------------------------
def reduce_rgb(p, n=INNER):
    return gm.minify(np.asarray(p, F)[..., :3], n)


def fpic_rgb(a, b):
    """Three packed fields, one per color channel: A_c + i B_c on the mirrored 256 grid: complex64 (256, 256, 3)."""
    ra, rb = reduce_rgb(a), reduce_rgb(b)
    ma = np.stack([gm.mirror_pad(ra[..., k]) for k in range(3)], -1)
    mb = np.stack([gm.mirror_pad(rb[..., k]) for k in range(3)], -1)
    return (ma.astype(np.complex64) + 1j * mb.astype(np.complex64)).astype(np.complex64)


def rgb_result(a, b, state, soft=SOFT):
    """Per channel: forward transforms of the three packed fields, the per-bin stage with ONE weight shared by the channels,
    then the inverse of the result spectra PACKED two real channels to a complex field (R + iG, and B) as the GPU would:
    returns the real (256, 256, 3) result."""
    w = fwt(state, soft)
    u = np.fft.fft2(fpic_rgb(a, b), axes=(0, 1))
    x = np.stack([fbin(u[..., k], w) for k in range(3)], -1)               # three result spectra (each Hermitian)
    y1 = np.fft.ifft2(x[..., 0] + 1j * x[..., 1])                          # R + iG spectrum -> R real, G imaginary
    y2 = np.fft.ifft2(x[..., 2])
    return np.stack([y1.real, y1.imag, y2.real], -1).astype(F)


def frequency_rgb(a, b, state, mix_pct=100.0, form="correction", soft=SOFT, raw=False, normalized=True):
    """Frequency mode, Per channel. `correction`: the 128 x 128 hybrid minus the 50/50 mix at that size is magnified and added
    to the full-size 50/50 mix (the Seamless final stage). `hybrid`: the hybrid itself is magnified and Mix blends it with the
    full-size 50/50 mix. Each channel's spread is first set to the mean spread of the two reduced pictures (mean kept)."""
    a3, b3 = np.asarray(a, F)[..., :3], np.asarray(b, F)[..., :3]
    h, w = a3.shape[:2]
    x = rgb_result(a3, b3, state, soft)[:INNER, :INNER]
    ra, rb = reduce_rgb(a3), reduce_rgb(b3)
    sa, sb = ra.std((0, 1)), rb.std((0, 1))
    if normalized:     # the shipped GPU path does NOT (no global reduction in a pix stage); see tasks_freq.md T006
        m = x.mean((0, 1))
        x = (m + (x - m) * ((sa + sb) / 2 / np.maximum(x.std((0, 1)), 1e-6))).astype(F)
    mixed = (F(0.5) * (a3 + b3)).astype(F)
    k = F(mix_pct / 100.0)
    if form == "correction":
        out = mixed + k * gm.magnify((x - F(0.5) * (ra + rb)).astype(F), h, w, wrap=False)
    else:
        out = (F(1) - k) * mixed + k * gm.magnify(x, h, w, wrap=False)
    if not raw:
        out = np.clip(out, 0, 1)
    return np.concatenate([out, np.ones((h, w, 1), F)], -1).astype(F)
