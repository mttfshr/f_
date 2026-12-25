"""cgl_mirror.py -- tier-1 NumPy mirror of the not-yet-built f_cgl module
(spec: .specify/stable/f_cgl/spec.md; reference experiment: ideas/f_cgl_spike.py, a float64 np.fft
integrator in the lab frame. The spike is prior art, not ground truth for this mirror: the mirror
is stage by stage, float32 (like a pix chain), in the co-rotating frame, with the merged step).

PDE (spec): dA/dt = A + (1 + i c1) lap A - (1 + i c3)|A|^2 A, periodic L x L.
Frame (D14): A = B exp(-i c3 t), so B_t = (1 + i c3) B + (1 + i c1) lap B - (1 + i c3)|B|^2 B.
Merged step (D15), one transform pair per frame:  linear step by the full dt (spectral stage),
then the exact per-texel cubic step by dt (nl stage). The state it carries is the Strang
scheme's mid-step state P; the Strang state is X = L(dt/2) P (see strang_readout).

Texture layout follows tests/lib/gpu_sim.py: arrays are (h, w, 4) float32, index [y, x].
Packing:  state / linear field   R,G = Re,Im of A, B = 0, A = 1
          spectral               R,G = Re,Im of A-hat
          noise                  R,G = two independent white noises in [0, 1)
          look outlet            R,G,B = color, A = 1
          vecfield outlet        R,G = 0.5 + 0.5 clamp(Re A, Im A), B = 0.5, A = 1

Float64 reference integrators (complex arrays [y, x]) are at the bottom: they are what the
spike's numbers are reproduced with, and what the tests compare the float32 stages to.
"""
from dataclasses import dataclass, replace

import numpy as np

from dft_mirror import fft2_passes, ifft2_passes
from gpu_sim import F32, TWOPI, store_float32, texture

C3_MIN, C3_MAX = -3.0, 2.0          # D3: the box the spike sampled
A_CAP = F32(4.0)                    # D16: component clamp in the nl stage (a guess; inferred)
SQRT3 = float(np.sqrt(3.0))
VIEWS = ("hue_luma", "phase", "amplitude", "gradient")


@dataclass(frozen=True)
class Params:
    c1: float = 2.0
    eps: float = -1.0
    L: float = 200.0
    rate: float = 0.1               # dt per frame (D5)
    fast_fft: bool = True           # False = the pass_dft chain (what the GPU does); tied to np.fft in the tests

    def with_(self, **kw):
        return replace(self, **kw)


def derive_c3(c1, eps):
    """D2, D3: c3 = (eps - 1) / c1, clamped to [-3, 2]."""
    return float(np.clip((eps - 1.0) / c1, C3_MIN, C3_MAX))


# ------------------------------------------------------------------ transforms (R,G = Re,Im)

def _fft2(t, fast):
    if fast:
        out = np.zeros_like(t)
        z = np.fft.fft2(t[..., 0].astype(np.float64) + 1j * t[..., 1])
        out[..., 0], out[..., 1] = z.real, z.imag
        return store_float32(out)
    return fft2_passes(t)


def _ifft2(t, fast):
    if fast:
        out = np.zeros_like(t)
        z = np.fft.ifft2(t[..., 0].astype(np.float64) + 1j * t[..., 1])
        out[..., 0], out[..., 1] = z.real, z.imag
        return store_float32(out)
    return ifft2_passes(t)


def k2_tex(h, w, L):
    """K2 = kx^2 + ky^2 per texel from signed bin indices (index - N on the upper half)."""
    cy, cx = np.meshgrid(np.arange(h, dtype=F32), np.arange(w, dtype=F32), indexing="ij")
    mx = np.where(cx < F32(0.5) * F32(w), cx, cx - F32(w)).astype(F32)
    my = np.where(cy < F32(0.5) * F32(h), cy, cy - F32(h)).astype(F32)
    kx = TWOPI / F32(L) * mx
    ky = TWOPI / F32(L) * my
    return (kx * kx + ky * ky).astype(F32)


# ------------------------------------------------------------------ seed and pass

def seed_noise(h, w, seed, salt=0):
    """Seed stage: two independent white noises in [0, 1) in R,G. The GPU uses a hash;
    only the statistics are mirrored."""
    rng = np.random.default_rng([seed, salt])
    t = texture(h, w)
    t[..., 0] = rng.random((h, w)).astype(F32)
    t[..., 1] = rng.random((h, w)).astype(F32)
    t[..., 3] = F32(1.0)
    return store_float32(t)


def seed_values(noise, mode):
    """The reseed value from a noise texture. mode 0 = Noise: each component uniform, std 0.5
    (half-width 0.5*sqrt(3)). mode 1 = Uniform: 1 + 0.05 * (uniform noise, std 1), no defects."""
    n1 = (noise[..., 0] * F32(2.0) - F32(1.0)) * F32(SQRT3)     # std 1
    n2 = (noise[..., 1] * F32(2.0) - F32(1.0)) * F32(SQRT3)
    if mode == 0:
        return F32(0.5) * n1, F32(0.5) * n2
    return F32(1.0) + F32(0.05) * n1, F32(0.05) * n2


def pass_stage(fb, noise, reseed, mode):
    """Hold the feedback, or reseed (reseed >= 0.5). Self-heal (D16): a feedback texel that is
    exactly (0, 0) is reseeded; a non-finite one is treated as 0 first."""
    sre, sim = seed_values(noise, mode)
    fre = np.where(np.abs(fb[..., 0]) < F32(1e30), fb[..., 0], F32(0.0))
    fim = np.where(np.abs(fb[..., 1]) < F32(1e30), fb[..., 1], F32(0.0))
    dead = (fre == 0) & (fim == 0)
    kre = np.where(dead, sre, fre)
    kim = np.where(dead, sim, fim)
    out = texture(*fb.shape[:2])
    out[..., 0] = np.where(reseed >= 0.5, sre, kre)
    out[..., 1] = np.where(reseed >= 0.5, sim, kim)
    out[..., 3] = F32(1.0)
    return store_float32(out)


# ------------------------------------------------------------------ frame stages

def fwd_dft(state, fast=True):
    t = texture(*state.shape[:2])
    t[..., 0], t[..., 1] = state[..., 0], state[..., 1]
    return _fft2(t, fast)


def spec_stage(ah, dt, L, c1, c3):
    """Per bin: g = exp((1 - k2) dt), angle (c3 - c1 k2) dt reduced mod 2 pi, complex multiply
    (D14). No DC special case (D17)."""
    k2 = k2_tex(*ah.shape[:2], L)
    g = np.exp((F32(1.0) - k2) * F32(dt)).astype(F32)
    th = np.mod((F32(c3) - F32(c1) * k2) * F32(dt), TWOPI).astype(F32)
    c, s = np.cos(th).astype(F32), np.sin(th).astype(F32)
    re, im = ah[..., 0], ah[..., 1]
    out = np.zeros_like(ah)
    out[..., 0] = g * (c * re - s * im)
    out[..., 1] = g * (s * re + c * im)
    return store_float32(out)


def inv_dft_complex(ah, fast=True):
    """Inverse DFT keeping BOTH parts (the one stage that differs from f_ks), non-finite -> 0."""
    t = _ifft2(ah, fast)
    out = np.zeros_like(t)
    for ch in (0, 1):
        x = t[..., ch]
        out[..., ch] = np.where(np.abs(x) < F32(1e30), x, F32(0.0))
    out[..., 3] = F32(1.0)
    return store_float32(out)


def nonlinear_stage(a_lin, dt, c3):
    """Exact cubic step per texel: A <- A / sqrt(s) exp(-i (c3/2) ln s), s = 1 + 2|A|^2 dt.
    Containment: non-finite -> 0, components clamped to +-A_CAP (D16)."""
    re, im = a_lin[..., 0], a_lin[..., 1]
    s = F32(1.0) + F32(2.0) * (re * re + im * im) * F32(dt)
    f = (F32(1.0) / np.sqrt(s)).astype(F32)
    ph = (F32(0.0) - F32(0.5) * F32(c3) * np.log(s)).astype(F32)
    c, sn = np.cos(ph).astype(F32), np.sin(ph).astype(F32)
    out = texture(*a_lin.shape[:2])
    out[..., 0] = f * (re * c - im * sn)
    out[..., 1] = f * (re * sn + im * c)
    for ch in (0, 1):
        x = out[..., ch]
        x = np.where(np.abs(x) < F32(1e30), x, F32(0.0))
        out[..., ch] = np.clip(x, -A_CAP, A_CAP).astype(F32)
    out[..., 3] = F32(1.0)
    return store_float32(out)


def cgl_frame(state, p):
    """One frame: forward DFT, spectral step, inverse DFT (complex), cubic step. Returns the new state."""
    c3 = derive_c3(p.c1, p.eps)
    h, w = state.shape[:2]
    ah = spec_stage(fwd_dft(state, p.fast_fft), p.rate, p.L, p.c1, c3)
    return nonlinear_stage(inv_dft_complex(ah, p.fast_fft), p.rate, c3)


def strang_readout(state, p):
    """X = L(dt/2) P: the Strang state from the carried mid-step state (the extra half step the
    GPU does not do; used by tests that compare with the spike's numbers)."""
    c3 = derive_c3(p.c1, p.eps)
    ah = spec_stage(fwd_dft(state, True), p.rate / 2.0, p.L, p.c1, c3)
    return inv_dft_complex(ah, True)


# ------------------------------------------------------------------ encodes (outlets)

def upsample_periodic(t, oh, ow):
    """Periodic bilinear upsample of R,G (the enc stages' manual 4-tap)."""
    h, w = t.shape[:2]
    oy, ox = np.meshgrid(np.arange(oh, dtype=np.float64), np.arange(ow, dtype=np.float64), indexing="ij")
    fx = (ox + 0.5) / ow * w - 0.5
    fy = (oy + 0.5) / oh * h - 0.5
    x0, y0 = np.floor(fx), np.floor(fy)
    tx, ty = (fx - x0).astype(F32), (fy - y0).astype(F32)
    xa, xb = (x0 % w).astype(int), ((x0 + 1) % w).astype(int)
    ya, yb = (y0 % h).astype(int), ((y0 + 1) % h).astype(int)
    out = texture(oh, ow)
    for ch in (0, 1):
        a = t[..., ch]
        top = a[ya, xa] * (F32(1) - tx) + a[ya, xb] * tx
        bot = a[yb, xa] * (F32(1) - tx) + a[yb, xb] * tx
        out[..., ch] = (top * (F32(1) - ty) + bot * ty).astype(F32)
    out[..., 3] = F32(1.0)
    return store_float32(out)


def _unit(re, im):
    """(cos phi, sin phi) of A, with |A| guarded (D12: no atan2 anywhere)."""
    amp = np.sqrt(re * re + im * im).astype(F32)
    g = np.maximum(amp, F32(1e-6))
    return amp, re / g, im / g


def palette(c, s):
    """Cosine palette: rgb_j = 0.5 + 0.5 cos(phi - 2 pi j / 3), by angle addition (D12)."""
    rgb = []
    for j in range(3):
        d = 2.0 * np.pi * j / 3.0
        rgb.append((F32(0.5) + F32(0.5) * (c * F32(np.cos(d)) + s * F32(np.sin(d)))).astype(F32))
    return rgb


def phase_current(t, L):
    """|Im(conj(A) grad A)| with periodic central differences on this grid, dx = L / N (D9, derived)."""
    h, w = t.shape[:2]
    dx = F32(L) / F32(w)
    re, im = t[..., 0], t[..., 1]
    dre_x = (np.roll(re, -1, 1) - np.roll(re, 1, 1)) * (F32(0.5) / dx)
    dim_x = (np.roll(im, -1, 1) - np.roll(im, 1, 1)) * (F32(0.5) / dx)
    dre_y = (np.roll(re, -1, 0) - np.roll(re, 1, 0)) * (F32(0.5) / dx)
    dim_y = (np.roll(im, -1, 0) - np.roll(im, 1, 0)) * (F32(0.5) / dx)
    jx = re * dim_x - im * dre_x
    jy = re * dim_y - im * dre_y
    return np.sqrt(jx * jx + jy * jy).astype(F32)


def look_encode(t, L, view="hue_luma", twist=1, gain=1.0, bypass=0.0, dt=0.0):
    """Outlet 0. twist n multiplies the phase by n (repeated complex multiplication); the Gradient
    view is clamp(gain * |current|); bypass black with A = 1."""
    g15 = F32(np.exp(0.5 * dt))                     # D15a: readout gain on A (dt = 0 is no gain)
    re, im = t[..., 0] * g15, t[..., 1] * g15
    amp, c0, s0 = _unit(re, im)
    c, s = c0, s0
    for _ in range(int(twist) - 1):
        c, s = c * c0 - s * s0, s * c0 + c * s0
    rgb = palette(c, s)
    a01 = np.clip(amp, 0.0, 1.0).astype(F32)
    if view == "hue_luma":
        out_rgb = [x * a01 for x in rgb]
    elif view == "phase":
        out_rgb = rgb
    elif view == "amplitude":
        out_rgb = [a01, a01, a01]
    elif view == "gradient":
        g = np.clip(F32(gain) * phase_current(t, L) * g15 * g15, 0.0, 1.0).astype(F32)
        out_rgb = [g, g, g]
    else:
        raise ValueError(view)
    out = texture(*t.shape[:2])
    for ch in range(3):
        out[..., ch] = (out_rgb[ch] * (F32(1.0) - F32(bypass))).astype(F32)
    out[..., 3] = F32(1.0)
    return store_float32(out)


def vec_encode(t, bypass=0.0, dt=0.0):
    """Outlet 1: A as a vecfield per f_vecfield_type.md. Bypass is the zero vector."""
    out = texture(*t.shape[:2])
    for ch in (0, 1):
        v = np.clip(t[..., ch] * F32(np.exp(0.5 * dt)), -1.0, 1.0)
        v = np.where(bypass >= 0.5, F32(0.0), v)
        out[..., ch] = (F32(0.5) + F32(0.5) * v).astype(F32)
    out[..., 2] = F32(0.5)
    out[..., 3] = F32(1.0)
    return store_float32(out)


# ------------------------------------------------------------------ float64 reference (complex [y, x])

def kgrid2(n, L):
    k1 = 2 * np.pi * np.fft.fftfreq(n, d=L / n)
    return k1[:, None] ** 2 + k1[None, :] ** 2


def lin_factor(k2, c1, c3, dt, rot=True):
    """exp(((1 + i c3 rot) - (1 + i c1) k2) dt): the linear step by dt; rot=False is the lab frame."""
    return np.exp(((1.0 + (1j * c3 if rot else 0.0)) - (1.0 + 1j * c1) * k2) * dt)


def cubic_exact(A, dt, c3):
    s = 1.0 + 2.0 * (A.real ** 2 + A.imag ** 2) * dt
    return A / np.sqrt(s) * np.exp(-0.5j * c3 * np.log(s))


def ref_strang_step(A, k2, c1, c3, dt, rot=True):
    """L(dt/2) N(dt) L(dt/2): the spike's scheme (ideas/f_cgl_spike.py make_stepper), either frame."""
    h = lin_factor(k2, c1, c3, dt / 2, rot)
    A = np.fft.ifft2(np.fft.fft2(A) * h)
    A = cubic_exact(A, dt, c3)
    return np.fft.ifft2(np.fft.fft2(A) * h)


def ref_merged_step(A, k2, c1, c3, dt):
    """The GPU's step in the rotating frame: L(dt) then N(dt)."""
    A = np.fft.ifft2(np.fft.fft2(A) * lin_factor(k2, c1, c3, dt, True))
    return cubic_exact(A, dt, c3)


# ------------------------------------------------------------------ measures (copied from the spike)

def wrap(d):
    return (d + np.pi) % (2 * np.pi) - np.pi


def defects(A):
    """Winding number per 2x2 plaquette from wrapped phase differences: (n_plus, n_minus).
    Port of ideas/f_cgl_spike.py defects()."""
    th = np.angle(A)
    d1 = wrap(np.roll(th, -1, 0) - th)
    d2 = wrap(np.roll(np.roll(th, -1, 0), -1, 1) - np.roll(th, -1, 0))
    d3 = wrap(np.roll(th, -1, 1) - np.roll(np.roll(th, -1, 0), -1, 1))
    d4 = wrap(th - np.roll(th, -1, 1))
    w = np.rint((d1 + d2 + d3 + d4) / (2 * np.pi)).astype(int)
    return int((w > 0).sum()), int((w < 0).sum())


def to_complex(t):
    return t[..., 0].astype(np.float64) + 1j * t[..., 1].astype(np.float64)


def from_complex(A):
    t = texture(*A.shape)
    t[..., 0], t[..., 1], t[..., 3] = A.real.astype(F32), A.imag.astype(F32), F32(1.0)
    return store_float32(t)
