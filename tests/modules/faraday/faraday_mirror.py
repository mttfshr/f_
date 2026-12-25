"""faraday_mirror.py -- tier-1 NumPy mirror of the not-yet-built f_faraday module
(spec: .specify/stable/f_faraday/spec.md, plan.md; T006). Float32, stage by stage, as the pix chain will compute it.
The equation, constants and limits come from ideas/faraday_spike.py; that file is prior art, not ground truth.

  du/dt = R [ e u - C (K^2 - 1)^2 u + al u^2 - (1 - g) u^3 + g div(|grad u|^2 grad u) ]      K = k / k0
  e = (loudness - TH) / .8       g = .95 Square       al = 1.2 Skew       k0 = waves along the long side, from pitch

Chain, one step a frame (P-3), the state kept in the spectrum (P-1):

  hold -> pass_stage -> spec_stage -> iy -> ix -> real_stage -> fx -> fy -> hold
                                            ix -> upsample -> encode_height, encode_slope

Texture packing (float32 RGBA), two complex fields per pass, FOUR real fields each way:
  after ix     R = u, G = ux, B = uy, A = 0          so ix must KEEP its imaginary parts (R + iG = u + i ux)
  after real   R = u, G = n,  B = fx, A = fy         n = the pointwise terms, (fx, fy) = g |grad u|^2 grad u
  spectrum     the transform of (R + iG, B + iA); spec separates each pair with the opposite bin
ux, uy are slopes divided by k0, so they are about as large as u at any pitch.

Differences from the spike: noise is a hash per texel and per bin (a GPU has no generator); its size follows the square root of
the step, so 30 and 60 fps agree; the jolt follows the Loudness control only, since a shader cannot know a picture's mean, and
its size uses the expected ring power, not the measured one; the linear part uses the Loudness control, not the picture's maximum.
"""
from dataclasses import dataclass, replace

import numpy as np

from dft_mirror import fft2_passes, ifft2_passes
from gpu_sim import F32, grid, store_float32, texture

N = 256
R = F32(12.0)                  # growth rate, per second
C = F32(4.0)                   # how sharply other sizes are damped
TH = F32(0.2)                  # loudness threshold
CAP = F32(3.0)                 # ceiling on the squared slope (bounded at one step a frame, T002)
CALM = F32(8.0)                # a picture's dark parts are damped this much harder (T004)
FLOOR = F32(3e-4)              # the liquid's own jitter: std per 1/60 s
JOLT = F32(0.08)               # std of the jolt per unit rise in loudness
RING = F32(0.2)                # width of the jolt's ring, in units of k0
U_CAP = F32(10.0)              # containment
DT_MAX = 1.0 / 30.0            # a frame counts as at most this (P-6)


@dataclass(frozen=True)
class Params:
    hz: float = 165.0
    loud: float = 0.6
    square: float = 0.0
    skew: float = 0.0
    sway: float = 0.1          # 0 still, 1 the full up-and-down flip
    dt: float = 1.0 / 60.0
    aspect: float = 1.0        # width / height
    fast_fft: bool = True      # np.fft; False = the per-pixel loop the GPU runs (tied together by a test)

    def with_(self, **kw):
        return replace(self, **kw)


def cycles(hz):
    """Waves along the frame's long side: 7 at 110 Hz, size following pitch to the 2/3."""
    return F32(7.0 * (hz / 110.0) ** (2.0 / 3.0))


def drive_level(loud):
    return F32((F32(loud) - TH) / F32(0.8))


def _step(p):
    return F32(min(p.dt, DT_MAX))


# ------------------------------------------------------------------ transforms

def _fft2(tex, fast, inverse=False):
    if not fast:
        return ifft2_passes(tex) if inverse else fft2_passes(tex)
    f = np.fft.ifft2 if inverse else np.fft.fft2
    out = np.empty_like(tex)
    for a in (0, 2):
        z = f(tex[..., a] + 1j * tex[..., a + 1])
        out[..., a], out[..., a + 1] = z.real, z.imag
    return store_float32(out)


# ------------------------------------------------------------------ noise

def hash01(ix, iy, salt):
    """Hash without Sine (David Hoskins, MIT), as src/f_ks/codebox_seed.gen uses it."""
    fr = lambda a: a - np.floor(a)
    px = ix + F32(salt) * F32(61.0)
    py = iy + F32(salt) * F32(17.0)
    a, b = fr(px * F32(0.1031)), fr(py * F32(0.1031))
    d = a * (b + F32(33.33)) + b * (a + F32(33.33)) + a * (a + F32(33.33))
    return fr((a + d + b + d) * (a + d)).astype(F32)


def white(ix, iy, salt):
    """Mean 0, std 1 (uniform)."""
    return ((hash01(ix, iy, salt) - F32(0.5)) * F32(np.sqrt(12.0))).astype(F32)


# ------------------------------------------------------------------ stages

def pass_stage(hold, restart=False):
    """The held spectrum, or zero on a restart. Non-finite values become 0."""
    if restart:
        return texture(*hold.shape[:2])
    return store_float32(np.where(np.abs(hold) < F32(1e30), hold, F32(0.0)))


def waves(h, w, p):
    """(Kx, Ky) in units of k0, and which bins are the unpaired Nyquist ones. The long side holds `cycles` waves;
    the short side's wave numbers are scaled up, so waves are the same size across and down (P-5)."""
    _, _, bx, by = grid(h, w)
    mx = np.where(bx < w * 0.5, bx, bx - F32(w)).astype(F32)
    my = np.where(by < h * 0.5, by, by - F32(h)).astype(F32)
    k0 = cycles(p.hz)
    sx, sy = F32(max(1.0 / p.aspect, 1.0)), F32(max(p.aspect, 1.0))
    return mx * sx / k0, my * sy / k0, bx == w * 0.5, by == h * 0.5, sx * sy / (k0 * k0)


def mirrored(a):
    """The texel at the opposite bin: nearest() at mod(N - b, N)."""
    return np.roll(a[::-1, ::-1], 1, axis=(0, 1))


def split(re, im):
    """The transform of (a + i b), a and b real, into (Ar, Ai, Br, Bi)."""
    re2, im2 = mirrored(re), mirrored(im)
    half = F32(0.5)
    return half * (re + re2), half * (im - im2), half * (im + im2), half * (re2 - re)


def spec_stage(z, p, rise=0.0, salt=0):
    """U' = E U + P (N + i Kx Fx + i Ky Fy) + jolt, then its two slopes, packed as (u + i ux, uy)."""
    h, w = z.shape[:2]
    kx, ky, nyx, nyy, cell = waves(h, w, p)
    k2 = kx * kx + ky * ky
    kx, ky = np.where(nyx, F32(0.0), kx), np.where(nyy, F32(0.0), ky)      # an unpaired bin has no real slope
    dt = _step(p)
    x = R * (drive_level(p.loud) - C * (k2 - F32(1.0)) ** 2) * dt
    E = np.exp(x).astype(F32)
    near0 = np.abs(x) < F32(0.01)
    P = R * dt * np.where(near0, F32(1.0) + x * F32(0.5) + x * x * F32(1.0 / 6.0),
                          (E - F32(1.0)) / np.where(near0, F32(1.0), x))
    ur, ui, nr, ni = split(z[..., 0], z[..., 1])
    ar, ai, br, bi = split(z[..., 2], z[..., 3])
    fr = nr - kx * ai - ky * bi
    fi = ni + kx * ar + ky * br
    vr, vi = E * ur + P * fr, E * ui + P * fi
    if rise > 0:
        # noise on the pitch's ring. Averaging each bin with its opposite's conjugate makes a real picture (P-7).
        _, _, bx, by = grid(h, w)
        gr, gi = white(bx, by, salt + 101), white(bx, by, salt + 211)
        ring = np.exp(-(((np.sqrt(k2) - F32(1.0)) / RING) ** 2)).astype(F32)
        power = F32(2.0 * np.pi * np.sqrt(np.pi / 2.0)) * RING / cell      # expected sum of ring^2 over the bins
        amp = JOLT * F32(rise) * F32(h * w) / np.sqrt(power) * ring
        vr = vr + amp * F32(0.5) * (gr + mirrored(gr))
        vi = vi + amp * F32(0.5) * (gi - mirrored(gi))
    out = texture(h, w)
    out[..., 0] = vr - kx * vr                # V + i (i Kx V) = (1 - Kx) V
    out[..., 1] = vi - kx * vi
    out[..., 2] = F32(0.0) - ky * vi          # i Ky V
    out[..., 3] = ky * vr
    return store_float32(out)


def picture_drive(pic):
    """Brightness to local loudness, 0 to 1: the curve the spike and its clip used. pic is (h, w), 0 to 1."""
    return np.clip((pic.astype(F32) - F32(0.3)) * F32(2.5), F32(0.0), F32(1.0))


def real_stage(lin, p, pic=None, salt=0):
    """The nonlinear terms, a picture's local shortfall in loudness, and the noise floor."""
    h, w = lin.shape[:2]
    lin = np.where(np.abs(lin) < F32(1e30), lin, F32(0.0))
    _, _, cx, cy = grid(h, w)
    u = lin[..., 0] + FLOOR * np.sqrt(_step(p) * F32(60.0)) * white(cx, cy, salt)
    u = np.clip(u, -U_CAP, U_CAP)
    ux, uy = lin[..., 1], lin[..., 2]
    g, al = F32(0.95 * p.square), F32(1.2 * p.skew)
    n = al * np.minimum(u * u, F32(4.0)) - (F32(1.0) - g) * u * u * u
    if pic is not None:
        here = drive_level(F32(p.loud) * picture_drive(pic))
        here = np.where(here < 0, CALM * here, here)
        n = n + (here - drive_level(p.loud)) * u
    m = g * np.minimum(ux * ux + uy * uy, CAP)
    out = np.empty_like(lin)
    out[..., 0], out[..., 1], out[..., 2], out[..., 3] = u, n, m * ux, m * uy
    return store_float32(out)


def upsample(lin, h, w):
    """What the enc stage does first: a periodic cubic (Catmull-Rom) enlargement, 16 reads at texel centers. At 1:1 it is exact.
    Cubic because the finest waves have 9 points each and straight-line blending shows them as facets."""
    def weights(n_out, n_in):
        q = (np.arange(n_out) + 0.5) / n_out * n_in - 0.5
        i = np.floor(q)[:, None] + np.arange(-1, 3)
        a = np.abs(q[:, None] - i)
        wgt = np.where(a < 1, (1.5 * a - 2.5) * a * a + 1, np.where(a < 2, ((2.5 - 0.5 * a) * a - 4) * a + 2, 0))
        m = np.zeros((n_out, n_in))
        np.add.at(m, (np.repeat(np.arange(n_out), 4), (i % n_in).astype(int).ravel()), wgt.ravel())
        return m
    return np.einsum("yj,jic,xi->yxc", weights(h, lin.shape[0]), lin.astype(np.float64), weights(w, lin.shape[1]),
                     optimize=True).astype(F32)


def sway_factor(p, phase):
    """P-8: a multiplier on the way out. Gentle at .1 (.8 to 1), a full flip at 1. phase in turns."""
    return F32(1.0 - p.sway + p.sway * np.cos(2 * np.pi * phase))


def encode_height(lin, p, phase=0.0, bypass=False):
    out = texture(*lin.shape[:2])
    out[..., :3] = np.clip(F32(0.5) + F32(0.4) * lin[..., :1] * sway_factor(p, phase), 0, 1)
    if bypass:
        out[..., :3] = 0
    out[..., 3] = 1
    return store_float32(out)


def encode_slope(lin, p, phase=0.0, bypass=False):
    """f_vecfield: tanh on the slope's length, direction kept; x over the aspect (a fraction of the frame), then shortened
    if it passes 1. The slope is per k0, so its strength does not depend on pitch."""
    s = sway_factor(p, phase)
    ux, uy = lin[..., 1] * s, lin[..., 2] * s
    m = np.sqrt(ux * ux + uy * uy)
    k = np.where(m > F32(1e-6), np.tanh(m) / np.maximum(m, F32(1e-6)), F32(1.0))
    vx, vy = k * ux / F32(p.aspect), k * uy
    lim = np.maximum(np.maximum(np.abs(vx), np.abs(vy)), F32(1.0))
    out = texture(*lin.shape[:2])
    out[..., 0], out[..., 1] = F32(0.5) + F32(0.5) * vx / lim, F32(0.5) + F32(0.5) * vy / lim
    if bypass:
        out[..., :2] = F32(0.5)
    out[..., 2], out[..., 3] = F32(0.5), 1
    return store_float32(out)


# ------------------------------------------------------------------ one frame

def frame(hold, p, pic=None, rise=0.0, salt=0, restart=False):
    """Returns (new hold, lin); lin is the ix output that the two encoders read."""
    lin = _fft2(spec_stage(pass_stage(hold, restart), p, rise, salt), p.fast_fft, inverse=True)
    return _fft2(real_stage(lin, p, pic, salt), p.fast_fft), lin


class Sheet:
    """The module with what the patcher does around it: counts frames for the noise, and turns a rise in Loudness into a jolt."""

    def __init__(self, seed=0, n=N):
        self.hold, self.lin = texture(n, n), texture(n, n)
        self.count, self.last = seed * 1009, 0.0

    def frame(self, p, pic=None):
        rise, self.last = max(p.loud - self.last, 0.0), p.loud
        self.count = (self.count + 1) % 1024                    # keeps the hash's arguments small
        self.hold, self.lin = frame(self.hold, p, pic, rise, self.count)
        return self.lin[..., 0]

    def run(self, seconds, p, pic=None):
        for _ in range(round(seconds / p.dt)):
            self.frame(p, pic)
        return self

    @property
    def u(self):
        return self.lin[..., 0]
