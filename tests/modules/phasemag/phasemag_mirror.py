"""
phasemag_mirror.py -- NumPy mirror of the future f_phasemag module
(.specify/stable/f_phasemag/spec.md; tasks.md T011). No codebox exists yet; every
function is the arithmetic of one future stage. Images are float32 (H, W)
gray (luma, spec G5); luma() is the RGBA-to-gray step.

Per-bin stage (spec G3, G4; no atan2):
    M = mix(|A_hat|, |B_hat|, mag_mix)
    P = mix(A_hat / (|A_hat| + eps), B_hat / (|B_hat| + eps), phase_mix)
    P = P / (|P| + eps_p)                  # a cancelled phasor (zero vector) stays zero
    out_hat = M * P
Defaults mag_mix 0, phase_mix 1: A's magnitude with B's phase. Inverse
transform, real part, then the range stage (G8).

Conventions chosen where the spec is silent (flagged for Matt, all open):
  - the Hann window is sin^2(pi (i + 0.5) / n) at texel centres, so the window
    is symmetric about the frame centre and never exactly 0 (G6);
  - the mean is NOT removed before the transform (G12: the DC bin carries the
    magnitude donor's mean brightness);
  - range modes: "clamp" = clip to 0..1; "midgray" = 0.5 + k*x, unclamped;
    "abs" = |x| (G8; the default is left to the first live look);
  - luma weights are Rec.709 (the f_dynamics convention), alpha ignored;
  - both donors share one frame size (the module's 256 x 256 grid).
Tuned values: EPS and EPS_P are 1e-6 (set at the first run; the identity error
they cost is bounded by about eps per bin, recorded in tasks.md).
"""
import numpy as np

F32 = np.float32
EPS = 1e-6
EPS_P = 1e-6
RANGES = ("clamp", "midgray", "abs")


def luma(rgba):
    """Rec.709 luma of an (H, W, 4) texture; alpha ignored."""
    t = np.asarray(rgba, F32)
    return (F32(0.2126) * t[..., 0] + F32(0.7152) * t[..., 1] + F32(0.0722) * t[..., 2]).astype(F32)


def hann2(h, w):
    """sin^2 window at texel centres, separable, float32."""
    wy = np.sin(np.pi * (np.arange(h) + 0.5) / h) ** 2
    wx = np.sin(np.pi * (np.arange(w) + 0.5) / w) ** 2
    return np.outer(wy, wx).astype(F32)


def windowed(img):
    img = np.asarray(img, F32)
    return (img * hann2(*img.shape)).astype(F32)


def _mix(a, b, t):
    return a + (b - a) * F32(t)


def swap_bins(A_hat, B_hat, mag_mix=0.0, phase_mix=1.0, eps=EPS, eps_p=EPS_P):
    """The per-bin stage (one codebox): complex64 in, complex64 out."""
    ma, mb = np.abs(A_hat), np.abs(B_hat)
    M = _mix(ma, mb, mag_mix)
    ua = A_hat / (ma + F32(eps))
    ub = B_hat / (mb + F32(eps))
    P = _mix(ua, ub, phase_mix)
    P = P / (np.abs(P) + F32(eps_p))
    return (M * P).astype(np.complex64)


def apply_range(x, mode="clamp", k=1.0):
    x = np.asarray(x, F32)
    if mode == "clamp":
        return np.clip(x, F32(0.0), F32(1.0)).astype(F32)
    if mode == "midgray":
        return (F32(0.5) + F32(k) * x).astype(F32)
    if mode == "abs":
        return np.abs(x).astype(F32)
    raise ValueError(f"range must be one of {RANGES}, got {mode!r}")


def phasemag(A, B=None, mag_mix=0.0, phase_mix=1.0, window=True, eps=EPS, eps_p=EPS_P,
             range_mode="clamp", k=1.0, raw=False):
    """Whole chain on gray images. B None (unconnected inlet 1) means B = A (FR-007).
    raw=True returns the signed real part before the range stage, plus the
    imaginary residual of the inverse transform (a test of Hermitian symmetry)."""
    A = np.asarray(A, F32)
    B = A if B is None else np.asarray(B, F32)
    if window:
        A, B = windowed(A), windowed(B)
    out_hat = swap_bins(np.fft.fft2(A).astype(np.complex64), np.fft.fft2(B).astype(np.complex64),
                        mag_mix, phase_mix, eps, eps_p)
    spatial = np.fft.ifft2(out_hat)
    real = spatial.real.astype(F32)
    if raw:
        return real, float(np.abs(spatial.imag).max())
    return apply_range(real, range_mode, k)


# ---------------------------------------------------------------- module controls (tasks.md T031)
OUT_RANGES = ("midgray", "keepmean")


def module(A, B=None, window=False, out_range="midgray", gain=1.0, hybrid_pct=0.0, mix_pct=100.0,
           eps=EPS, eps_p=EPS_P, raw=False):
    """The module's whole chain on gray 256 x 256 grid images (spec G5 to G8, G13; tasks T031).
    window: Hann on both donors. hybrid_pct h: mag_mix = h/100, phase_mix = 1 - h/100 (0 = pure swap,
    100 = reverse swap). out_range "midgray": bin (0, 0) zeroed, out = 0.5 + gain * x; "keepmean":
    out = gain * x. mix_pct crossfades against the dry A on the grid; result clamped 0..1.
    raw=True returns the signed real part before gain and range."""
    A = np.asarray(A, F32)
    B = A if B is None else np.asarray(B, F32)
    Aw, Bw = (windowed(A), windowed(B)) if window else (A, B)
    h = float(hybrid_pct) / 100.0
    out_hat = swap_bins(np.fft.fft2(Aw).astype(np.complex64), np.fft.fft2(Bw).astype(np.complex64),
                        h, 1.0 - h, eps, eps_p)
    if out_range == "midgray":
        out_hat[0, 0] = 0
    elif out_range != "keepmean":
        raise ValueError(f"out_range must be one of {OUT_RANGES}, got {out_range!r}")
    x = np.fft.ifft2(out_hat).real.astype(F32)
    if raw:
        return x
    wet = (F32(gain) * x + (F32(0.5) if out_range == "midgray" else F32(0.0))).astype(F32)
    m = F32(mix_pct) / F32(100.0)
    return np.clip(A + (wet - A) * m, 0.0, 1.0).astype(F32)
