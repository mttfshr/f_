"""wave_field_mirror.py -- tier-1 NumPy mirror of the not-yet-built f_wave_field module
(spec: .specify/stable/f_wave_field/spec.md, tasks T001-T002). Float32, stage by stage, the way a
pix chain would compute it; every texture read inside a stage goes through gpu_sim.sample.

Model (spec "Model"): u (position) and v = du/dt (velocity), real fields on a periodic unit
square (L = 1 frame width, k = 2*pi*signed bin index). Per Fourier bin the linear step is the
exact solution of  u_tt + 2 beta u_t + omega^2 u = 0  over one step dt:

    omega^2 = ring^2 + (speed * kref * (|k| / kref)^dispersion)^2
    beta    = damping + nu * |k|^2
    wd^2    = omega^2 - beta^2
    u' = E [ u cos(wd dt) + (v + beta u) sin(wd dt)/wd ]
    v' = E [ v cos(wd dt) - (omega^2 u + beta v) sin(wd dt)/wd ]        E = exp(-beta dt)

Branch-free in all three damping regimes (FR-003). With x = wd^2 dt^2 (signed):
    x > T    underdamped:   E cos(a), E sin(a)/wd,             a = sqrt(x)
    x < -T   overdamped:    the cosh / sinh forms with E FOLDED IN as exp(-(beta dt -/+ a)),
                            so float32 never forms cosh(a) of a large a (inf * 0 = NaN)
    |x| <= T critical:      Taylor series (1 - x/2 + x^2/24, dt (1 - x/6 + x^2/120)), no 0/0
The three are selected by np.where with SAFE arguments in the unused branches. The codebox
transcribes this arithmetic line by line (no function refactoring in GenExpr).

Texture packing (float32 RGBA), the f_ks chain's two complex fields:
    state     R = u, G = 0, B = v, A = 1
    spectral  R,G = Re,Im of u-hat; B,A = Re,Im of v-hat
    luma out  R = G = B = bounded map of u, A = 1
    vec out   R,G = grad u * scale * 0.5 + 0.5, B = 0.5, A = 1   (f_vecfield_type)

Per frame (spec): fwd DFT -> spectral step (DC bin of u and v zeroed, FR-005) -> inverse DFT
(real part kept) -> real-space stage: forcing into v (v += F dt), strike, edge sponge
on u and v, containment -> encode (gradient of u for the vecfield).

PROVISIONAL CONSTANTS (to be set by T003 / T004 / T005; each is a module-level name so the
later tasks change one line): KREF, NU, EX_SIGMA, STRIKE_AMP, OUTLINE_AMP, SPONGE_WIDTH,
SPONGE_RATE, U_CAP, GRAD_SCALE, LUMA_SCALE. The time unit is seconds with dt = 1/60 per frame
by default; whether that is the shipped unit is gate G3.

T035 (Matt, 2026-11-04): the point sine exciter is REMOVED (no frequency / amplitude, no phase accumulator, no
EX_GAIN). The force inlet (inlet 0) says where, the optional LFO inlet (`lfo_tex`, inlet 1) says when: T is the LFO's
R channel per pixel, raw 0..1 (`lmode` 0, uni) or 2 x - 1 (`lmode` 1, bi). T scales the texture push and the strike;
with nothing on the force inlet the LFO pushes nothing. Strike = strength * (point Gaussian | outline mask) * T.
"""
from dataclasses import dataclass, replace

import numpy as np

from dft_mirror import fft2_passes, ifft2_passes
from gpu_sim import F32, TWOPI, grid, sample, store_float32, texture

# ---- provisional constants (T003/T004/T005 set these) ----
KREF = F32(TWOPI * 8.0)        # reference wavenumber: mode 8 down the frame (T004)
NU = F32(1e-5)                 # fixed viscosity on |k|^2 (T004: damping time 0.15 s at the N = 256 Nyquist bin, 40 s at mode 8)
DAMPING_FLOOR = 1e-3           # lowest `damping` the dial reaches, per time unit (T003: worst float32 coefficient gain 3.3e-7/frame needs 1e-5; x100 margin)
STRIKE_X = F32(0.5)            # the point strike sits at the frame centre: the X and Y dials were removed (D10)
STRIKE_Y = F32(0.5)
EX_SIGMA = F32(0.02)           # strike Gaussian sigma, in frame heights (T004; the exciter that shared it was removed, D7)
STRIKE_AMP = F32(4.0)          # strike impulse height in u (T004: the ring is ~0.4 after 1 s; scaled by `strength` since T035)
OUTLINE_AMP = F32(1.0)         # outline strike height in u at mask = 1 and strength = 1 (T032, PROVISIONAL: tuned by eye in T034)
SPONGE_WIDTH = F32(0.12)       # sponge band width, in frame heights (T004: 0.12 reflects ~0.1% and absorbs ~99.5% at rate 10)
SPONGE_RATE = F32(20.0)        # peak sponge damping rate at edge = 1, per time unit (T004: edge 0.5 lands on the rate-10 optimum; stronger reflects more)
U_CAP = F32(100.0)             # containment bound on u and v (T003)
GRAD_SCALE = F32(0.05)         # vecfield tanh argument scale (G2: tanh; default gain tuned in Phase 2)
LUMA_SCALE = F32(0.5)          # luma tanh argument scale (G2: tanh; default gain tuned in Phase 2)
TAYLOR_X = F32(1e-4)           # |wd^2 dt^2| below this uses the series (critical regime)


@dataclass(frozen=True)
class Params:
    speed: float = 0.25         # phase velocity at KREF, frame heights per time unit
    damping: float = 0.0        # beta base rate (the FR-006 floor is applied by the caller / T003)
    dispersion: float = 1.0     # 1 wave, 2 plate, 0.5 deep-water-like
    ring: float = 0.0           # omega at k = 0 (resonator)
    edge: float = 0.0           # sponge strength 0..1; 0 = pure periodic wrap
    dt: float = 1.0 / 60.0      # model step per frame (time unit seconds; gate G3)
    force: float = 1.0          # gain on the force inlet (dial 0..1.5, T032)
    strength: float = 1.0       # outline strike strength, 0..1 (T032); only used while the force inlet is connected
    lmode: int = 0              # LFO read: 0 uni (raw 0..1), 1 bi (2 x - 1)  (T035)
    gain: float = 1.0           # output mapping strength (G2: tanh), before the tanh
    fast_fft: bool = False      # False = the pass_dft chain; True = np.fft (long runs only)
    aspect: float = 1.0         # the frame's width / height: the sheet is `aspect` wide and 1 high (2026-12-24)
    nu: float = float(NU)
    kref: float = float(KREF)

    def with_(self, **kw):
        return replace(self, **kw)


# ------------------------------------------------------------------ transforms

def _fft2(tex, fast, inverse=False):
    """Transform both packed complex fields (R,G) and (B,A). fast=True is np.fft in float64,
    tied to the pass chain at small N by the tests before any long run uses it."""
    if not fast:
        return ifft2_passes(tex) if inverse else fft2_passes(tex)
    out = np.zeros_like(tex)
    f = np.fft.ifft2 if inverse else np.fft.fft2
    for a, b in ((0, 1), (2, 3)):
        z = f(tex[..., a].astype(np.float64) + 1j * tex[..., b].astype(np.float64))
        out[..., a], out[..., b] = z.real, z.imag
    return store_float32(out)


def signed_k(h, w, aspect=1.0):
    """Per-texel angular wavenumbers (kx, ky), per frame height, on a sheet `aspect` wide and 1 high, from this texel's own
    signed bin indices (index - N on the upper half; the Nyquist bin is negative)."""
    _, _, cx, cy = grid(h, w)
    mx = np.where(cx < F32(0.5) * F32(w), cx, cx - F32(w)).astype(F32)
    my = np.where(cy < F32(0.5) * F32(h), cy, cy - F32(h)).astype(F32)
    return (F32(TWOPI) * mx / F32(aspect)).astype(F32), (F32(TWOPI) * my).astype(F32)


# ------------------------------------------------------------------ spectral step

def step_coeffs(kmag, p):
    """The per-bin 2x2 propagator. Returns (Cc, Cs, om2, beta) where, per bin,
        u' = Cc u + Cs (v + beta u)
        v' = Cc v - Cs (om2 u + beta v)
    with Cc = E cos(wd dt) and Cs = E sin(wd dt)/wd in all three regimes."""
    dt = F32(p.dt)
    k = kmag.astype(F32)
    kref = F32(p.kref)
    c = F32(p.speed) * kref * np.power(k / kref, F32(p.dispersion)).astype(F32)
    om2 = (F32(p.ring) ** 2 + c * c).astype(F32)
    beta = (F32(max(p.damping, 0.0)) + F32(p.nu) * k * k).astype(F32)
    wd2 = (om2 - beta * beta).astype(F32)
    x = (wd2 * dt * dt).astype(F32)
    bdt = (beta * dt).astype(F32)

    under = x > TAYLOR_X
    over = x < -TAYLOR_X
    a_u = np.sqrt(np.where(under, x, F32(1.0))).astype(F32)           # safe in unused lanes
    a_o = np.sqrt(np.where(over, -x, F32(1.0))).astype(F32)
    E = np.exp(-bdt).astype(F32)

    cc_u = E * np.cos(a_u)
    cs_u = E * dt * np.sin(a_u) / a_u
    em = np.exp(-(bdt - a_o))                                          # a_o < bdt in the overdamped band
    ep = np.exp(-(bdt + a_o))
    cc_o = F32(0.5) * (em + ep)
    cs_o = dt * F32(0.5) * (em - ep) / a_o
    cc_c = E * (F32(1.0) - x * F32(0.5) + x * x * F32(1.0 / 24.0))
    cs_c = E * dt * (F32(1.0) - x * F32(1.0 / 6.0) + x * x * F32(1.0 / 120.0))

    cc = np.where(under, cc_u, np.where(over, cc_o, cc_c)).astype(F32)
    cs = np.where(under, cs_u, np.where(over, cs_o, cs_c)).astype(F32)
    return cc, cs, om2, beta


def spec_stage(sh, p):
    """Stage 3. Apply the exact per-bin step to (u-hat, v-hat), then zero the k = 0 bin of
    both (FR-005). Real and imaginary parts take the same real coefficients."""
    h, w = sh.shape[:2]
    kx, ky = signed_k(h, w, p.aspect)
    kmag = np.sqrt(kx * kx + ky * ky).astype(F32)
    cc, cs, om2, beta = step_coeffs(kmag, p)
    out = np.zeros_like(sh)
    for part in (0, 1):                       # 0 = real parts (R, B), 1 = imaginary (G, A)
        u, v = sh[..., part], sh[..., 2 + part]
        out[..., part] = cc * u + cs * (v + beta * u)
        out[..., 2 + part] = cc * v - cs * (om2 * u + beta * v)
    out[0, 0, :] = F32(0.0)
    return store_float32(out)


# ------------------------------------------------------------------ real-space stage

def _gauss(h, w, x, y, sigma, aspect=1.0):
    """Gaussian profile centred at (x, y) on the periodic sheet (wrapped distance, in frame heights)."""
    nx, ny, _, _ = grid(h, w)
    dx = nx - F32(x)
    dy = ny - F32(y)
    dx = (dx - np.round(dx)) * F32(aspect)
    dy = dy - np.round(dy)
    return np.exp(-(dx * dx + dy * dy) / (F32(2.0) * F32(sigma) ** 2)).astype(F32)


def sponge_rate(h, w, edge, aspect=1.0):
    """Per-texel damping rate (per time unit): zero in the interior, smoothstep up to
    edge * SPONGE_RATE at the border. Never negative, so it cannot add energy (FR-010)."""
    nx, ny, _, _ = grid(h, w)
    d = np.minimum(np.minimum(nx, F32(1.0) - nx) * F32(aspect), np.minimum(ny, F32(1.0) - ny))
    s = np.clip(F32(1.0) - d / SPONGE_WIDTH, 0.0, 1.0).astype(F32)
    return (F32(edge) * SPONGE_RATE * s * s * (F32(3.0) - F32(2.0) * s)).astype(F32)


def outline_mask(tex):
    """Outlines of the force inlet (T032, Matt 2026-11-04): |I(x+1) - I(x-1), I(y+1) - I(y-1)| of the
    inlet's R channel, one solver texel either side, clamped to 0..1. A step of contrast 1 gives mask = 1
    on the two texels that straddle it; flat regions give 0, whatever their brightness. Reads outside the
    frame clamp (the codebox uses nearest(), which clamps, not wraps). Assumes the inlet at the solver's
    resolution: how a differently sized inlet resamples is a bench question (T033/T034), not mirrored here."""
    i = tex[..., 0].astype(F32)
    pad = np.pad(i, 1, mode="edge")
    gx = pad[1:-1, 2:] - pad[1:-1, :-2]
    gy = pad[2:, 1:-1] - pad[:-2, 1:-1]
    return np.clip(np.sqrt(gx * gx + gy * gy), F32(0.0), F32(1.0)).astype(F32)


def lfo_time(lfo_tex, lmode):
    """The LFO's time function T per pixel (T035, Matt 2026-11-04): the R channel of the LFO inlet, read raw
    0..1 (lmode 0, uni: can only add) or rescaled to -1..1 (lmode 1, bi: mid-grey neutral). mix(raw, 2 raw - 1,
    lmode) = raw + lmode (raw - 1), the form f_weave's mmode uses."""
    raw = lfo_tex[..., 0].astype(F32)
    return (raw + F32(lmode) * (raw - F32(1.0))).astype(F32)


def real_stage(state, p, force_tex=None, strike=False, lfo_tex=None):
    """Stage 6. state R = u, B = v from the inverse DFT.

    force_tex is not None means the force inlet is connected (src_force = 1): it pushes v by
    force * 2 (tex - 0.5) * T * dt (FR-007, neutral at 0.5). lfo_tex is not None means the LFO inlet is connected
    (src_lfo = 1): T = lfo_time(...), else T = 1. With nothing on the force inlet there is no push, LFO or not.

    `strike` is the GATE: True on every frame the press is held (D11, Matt 2026-11-04; the argument keeps its old
    name). While held, u is PINNED toward target = strength * amp * T with weight wgt, u += wgt (target - u), and v
    is killed where pinned, v *= 1 - wgt. wgt, amp are the outline mask and OUTLINE_AMP when the force inlet is
    connected, else the point Gaussian at the frame centre and STRIKE_AMP. So the envelope's attack and decay are
    the luma of T over the held frames, sustain is the press length, and release is the solver ringing out (Speed,
    Damp); no gain constant, the amplitude is in field units. A press of one frame on a field at rest is the old
    one-frame impulse. The pin REPLACES u at the pinned texels: a press on a ringing field does not add to the
    ring there. Then the edge sponge on u and v (FR-010) and containment (zap non-finite, clamp). The point
    exciter that used to sit here was removed (D7)."""
    h, w = state.shape[:2]
    dt = F32(p.dt)
    u, v = state[..., 0].copy(), state[..., 2].copy()
    connected = force_tex is not None
    tt = lfo_time(lfo_tex, p.lmode) if lfo_tex is not None else F32(1.0)
    if connected:
        f = F32(p.force) * F32(2.0) * (force_tex[..., 0] - F32(0.5)) * tt
        v = v + f * dt
    if strike:                                          # the gate is held this frame (D11)
        if connected:
            wgt, amp = outline_mask(force_tex), OUTLINE_AMP
        else:
            wgt, amp = _gauss(h, w, STRIKE_X, STRIKE_Y, EX_SIGMA, p.aspect), STRIKE_AMP
        target = F32(p.strength) * amp * tt
        u = u + wgt * (target - u)
        v = v * (F32(1.0) - wgt)
    g = np.exp(-sponge_rate(h, w, p.edge, p.aspect) * dt).astype(F32)
    u, v = u * g, v * g
    out = texture(h, w)
    for ch, x in ((0, u), (2, v)):
        x = np.where(np.abs(x) < F32(1e30), x, F32(0.0))            # zap non-finite / huge
        out[..., ch] = np.clip(x, -U_CAP, U_CAP).astype(F32)
    out[..., 3] = F32(1.0)
    return store_float32(out)


def gradient(u_tex, L=1.0):
    """Central-difference gradient of u (R), four sample() reads at one texel either side;
    out-of-range reads go through the pix-to-pix coordinate wrap, which IS the periodic domain."""
    h, w = u_tex.shape[:2]
    nx, ny, _, _ = grid(h, w)
    sx, sy = F32(1.0) / F32(w), F32(1.0) / F32(h)
    inv_2dx = F32(0.5) * F32(w) / F32(L)
    inv_2dy = F32(0.5) * F32(h) / F32(L)
    ux = (sample(u_tex, nx + sx, ny, oob="wrap_coord")[..., 0]
          - sample(u_tex, nx - sx, ny, oob="wrap_coord")[..., 0]) * inv_2dx
    uy = (sample(u_tex, nx, ny + sy, oob="wrap_coord")[..., 0]
          - sample(u_tex, nx, ny - sy, oob="wrap_coord")[..., 0]) * inv_2dy
    return ux.astype(F32), uy.astype(F32)


def encode_luma(u_tex, gain=1.0):
    """G2 (Matt, 2026-10-25): tanh compression, 0.5 + 0.5 tanh(gain LUMA_SCALE u). Never clips; near
    mid-grey the slope is 0.5 gain LUMA_SCALE (the old hard clamp's 0.25 at the default)."""
    e = texture(*u_tex.shape[:2])
    e[..., 0] = F32(0.5) + F32(0.5) * np.tanh(F32(gain) * LUMA_SCALE * u_tex[..., 0])
    e[..., 1] = e[..., 0]
    e[..., 2] = e[..., 0]
    e[..., 3] = F32(1.0)
    return store_float32(e)


def encode_vec(u_tex, gain=1.0, aspect=1.0):
    """Gradient vecfield (G2, revised 2026-11-15): tanh on the MAGNITUDE, direction kept.
    c = gain GRAD_SCALE; R,G = 0.5 + 0.5 grad u tanh(c |grad u|) / |grad u| (-> c as |grad u| -> 0), B = 0.5, A = 1.
    `aspect` is the frame's width / height: grad u is taken on screen (x / aspect), and the vector's x is divided by it
    again, as a fraction of the frame width, then shortened if it passes 1 (a frame taller than wide)."""
    asp = F32(aspect)
    ux, uy = gradient(u_tex)
    ux = ux / asp
    c = F32(gain) * GRAD_SCALE
    m = np.sqrt(ux * ux + uy * uy)
    k = np.where(m > F32(1e-6), np.tanh(c * m) / np.maximum(m, F32(1e-6)), c).astype(np.float32)
    e = texture(*u_tex.shape[:2])
    vx, vy = k * ux / asp, k * uy
    lim = np.maximum(np.maximum(np.abs(vx), np.abs(vy)), F32(1))
    e[..., 0] = F32(0.5) + F32(0.5) * vx / lim
    e[..., 1] = F32(0.5) + F32(0.5) * vy / lim
    e[..., 2] = F32(0.5)
    e[..., 3] = F32(1.0)
    return store_float32(e)


# ------------------------------------------------------------------ frame and helpers

def new_state(h, w):
    """reset: zero field (FR-009)."""
    t = texture(h, w)
    t[..., 3] = F32(1.0)
    return t


def struck_state(h, w, p, amp=1.0, at=(STRIKE_X, STRIKE_Y)):
    """reset then strike on the same frame: the point impulse at `at` (default the frame centre, as real_stage strikes), in u."""
    t = new_state(h, w)
    t[..., 0] = F32(amp) * F32(p.strength) * STRIKE_AMP * _gauss(h, w, at[0], at[1], EX_SIGMA, p.aspect)
    return store_float32(t)


def wave_frame(state, p, force_tex=None, strike=False, lfo_tex=None):
    """One full frame. Returns (new_state, luma, vec). T035: no exciter phase any more."""
    tex = texture(*state.shape[:2])
    tex[..., 0] = state[..., 0]
    tex[..., 2] = state[..., 2]
    sh = spec_stage(_fft2(tex, p.fast_fft), p)
    lin = _fft2(sh, p.fast_fft, inverse=True)
    st = texture(*state.shape[:2])
    st[..., 0] = lin[..., 0]
    st[..., 2] = lin[..., 2]
    st[..., 3] = F32(1.0)
    new = real_stage(st, p, force_tex, strike, lfo_tex)
    return new, encode_luma(new, p.gain), encode_vec(new, p.gain, p.aspect)


def energy(state, p):
    """Real-space sum of 0.5 v^2 + 0.5 omega^2 |u|^2 evaluated per Fourier bin (Parseval), in
    float64: the conserved quantity of the undamped step."""
    h, w = state.shape[:2]
    uh = np.fft.fft2(state[..., 0].astype(np.float64))
    vh = np.fft.fft2(state[..., 2].astype(np.float64))
    kx, ky = signed_k(h, w, p.aspect)
    kmag = np.sqrt(kx.astype(np.float64) ** 2 + ky.astype(np.float64) ** 2)
    c = p.speed * p.kref * np.power(kmag / p.kref, p.dispersion)
    om2 = p.ring ** 2 + c * c
    return float(np.sum(0.5 * np.abs(vh) ** 2 + 0.5 * om2 * np.abs(uh) ** 2) / (h * w))
