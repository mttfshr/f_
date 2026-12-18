"""excitable_mirror.py -- tier-1 NumPy mirror of f_excitable (spec FR-002 to FR-006, tasks T001, T002).

FitzHugh-Nagumo on a periodic grid, forward Euler, float32, the f_gs stepper layout (one step = one substep):
    du/dt = u - u^3/3 - v + lap(u)/h^2        dv/dt = eps (u + a - b v)
Constants are the ones the spike settled (ideas/f_excitable_spike.md, ideas/f_excitable_spike.py): h 1, eps 0.08,
a 0.5, b 0.8, dtmax 0.2 (0.8 of the diffusion limit h^2/4), 8 substeps per frame. The kinetics are from model memory,
not checked against a source. The stimulus is added once per frame, before the substeps.

State: (rows, cols, 2) float32, u and v. Row 0 is the first row of the array; nothing here depends on GL's flip.
"""
import numpy as np

from ca_mirror import rand

F = np.float32

H = 1.0
EPS, A, B = 0.08, 0.5, 0.8
DTMAX = 0.2
SUBSTEPS = 8
UE = 1.8                       # excited level: kicks and the clamp's ceiling
U_LO, V_LO, V_HI = -2.5, -1.5, 1.5
BLOCK = 4                      # Noise kicks hit BLOCK x BLOCK blocks (a single texel does not nucleate)


def rest():
    """Real root of -u^3/3 + u (1 - 1/b) - a/b = 0, and v = (u + a) / b."""
    r = np.roots([-1 / 3, 0, 1 - 1 / B, -A / B])
    u = float(r[np.abs(r.imag) < 1e-9].real[0])
    return u, (u + A) / B


def new_state(rows, cols):
    u, v = rest()
    s = np.empty((rows, cols, 2), F)
    s[..., 0], s[..., 1] = u, v
    return s


def lap(f):
    return (np.roll(f, 1, 0) + np.roll(f, -1, 0) + np.roll(f, 1, 1) + np.roll(f, -1, 1)) - F(4) * f


def step(s, rate=1.0, eps=EPS, a=A):
    """One substep. dt = rate x DTMAX."""
    u, v = s[..., 0], s[..., 1]
    dt = F(rate * DTMAX)
    du = u - u * u * u / F(3) - v + lap(u) / F(H * H)
    dv = F(eps) * (u + F(a) - F(B) * v)
    out = np.empty_like(s)
    out[..., 0] = np.clip(u + dt * du, U_LO, UE)
    out[..., 1] = np.clip(v + dt * dv, V_LO, V_HI)
    return out


def stim(prev, cur, mode=0, gain=3.0, floor=0.02):
    """The kick per cell: mode 0 Difference (|luma now - luma before|), mode 1 Level (luma). Below floor: none.
    prev None (the first frame) gives no kick in Difference mode."""
    if mode >= 2:       # Trigger: luma that has just risen above floor (the previous frame's was at or below it)
        if prev is None:
            return np.zeros_like(cur, F)
        s = np.where(prev.astype(F) <= F(floor), cur.astype(F), F(0))
    elif mode == 1:
        s = cur.astype(F)
    elif prev is None:
        return np.zeros_like(cur, F)
    else:
        s = np.abs(cur.astype(F) - prev.astype(F))
    return np.where(s > F(floor), s, F(0)) * F(gain)


def kick(s, k):
    out = s.copy()
    out[..., 0] = np.minimum(s[..., 0] + k, UE)
    return out


def noise_kicks(rows, cols, frame, reset, rate):
    """Boolean mask of kicked cells: each BLOCK x BLOCK block draws once per frame; `rate` is the chance per
    block per frame (stream 7)."""
    by, bx = (rows + BLOCK - 1) // BLOCK, (cols + BLOCK - 1) // BLOCK
    ys, xs = np.mgrid[0:rows, 0:cols]
    return rand(xs // BLOCK, ys // BLOCK, frame, reset, 7) < F(rate)


# The wave's path through (u, v): 13 points from the front (index 0) to the tail's end (index 12), from a 0D run of the
# model from a kick (dt 0.2, 2026-12-18). A seed lays this path out in space so the field starts as a wave pattern.
PULSE_U = (1.904, 1.767, 1.496, 1.11, 0.154, -1.998, -1.831, -1.684, -1.545, -1.406, -1.286, -1.176, -1.075)
PULSE_V = (-0.62, 0.012, 0.48, 0.815, 0.951, 0.608, 0.165, -0.141, -0.361, -0.521, -0.616, -0.668, -0.689)
PULSE_FRAC = 0.7        # the wave takes this share of a wavelength; the rest of it is rest


def seed_spiral(rows, cols, pattern=0, cores=1):
    """codebox_pass.gen's seed, over the whole frame. Phase q = angular - radial / lam; the state is the wave path at
    q's fractional part / PULSE_FRAC, or rest where that passes 1. pattern 0 spirals (angular = sign * angle / 2pi, radial = distance from the core), 1 rings (angular 0), 2 plane waves (radial = x from the tile center).
    cores tiles the frame, alternating the turn direction; the arm spacing is lam = 48 texels, the spacing the medium settles into (measured 2026-12-18)."""
    F_ = F
    ncx = max(int(np.floor(F_(cores) + F_(0.5))), 1)
    ncy = max(int(np.floor(F_(ncx) * F_(rows) / F_(cols) + F_(0.5))), 1)
    lam = F_(48)
    ys, xs = np.mgrid[0:rows, 0:cols]
    x, y = xs.astype(F_) + F_(0.5), ys.astype(F_) + F_(0.5)
    tx = np.minimum(np.floor(x / F_(cols) * F_(ncx)), ncx - 1)
    ty = np.minimum(np.floor(y / F_(rows) * F_(ncy)), ncy - 1)
    cx, cy = (tx + F_(0.5)) * F_(cols) / F_(ncx), (ty + F_(0.5)) * F_(rows) / F_(ncy)
    sgn = np.where((tx + ty) % 2 < 0.5, F_(1), F_(-1))
    dx, dy = x - cx, y - cy
    r = np.sqrt(dx * dx + dy * dy)
    th = np.arctan2(dy, dx + F_(1e-7))
    angular = sgn * th / F_(2 * np.pi) if pattern < 0.5 else F_(0) * th
    radial = dx if pattern > 1.5 else r
    q = angular - radial / lam
    ph = q - np.floor(q)
    t = ph / F_(PULSE_FRAC)
    x12 = np.clip(t, 0, 1) * F_(12)
    i0 = np.minimum(np.floor(x12), 11).astype(int)
    f = x12 - i0
    pu, pv = np.array(PULSE_U, F_), np.array(PULSE_V, F_)
    su = pu[i0] * (1 - f) + pu[i0 + 1] * f
    sv = pv[i0] * (1 - f) + pv[i0 + 1] * f
    ru, rv = rest()
    out = np.stack([np.where(t <= 1, su, ru), np.where(t <= 1, sv, rv)], -1)
    return out.astype(F_)


def frame(s, prev, cur, p, n):
    """One rendered frame: stimulus kick, noise kicks, then SUBSTEPS substeps. p: dict of rate, eps, a, gain, floor,
    mode, noise, reset. Returns the new state."""
    rows, cols = s.shape[:2]
    if cur is not None:
        s = kick(s, stim(prev, cur, p.get("mode", 0), p.get("gain", 3.0), p.get("floor", 0.02)))
    if p.get("noise", 0.0) > 0:
        m = noise_kicks(rows, cols, n, p.get("reset", 0), p["noise"])
        s = s.copy()
        s[..., 0] = np.where(m, F(UE), s[..., 0])
    for _ in range(SUBSTEPS):
        s = step(s, p.get("rate", 1.0), p.get("eps", EPS), p.get("a", A))
    return s


def disc_frames(rows, cols, speed, n, radius=8):
    ys, xs = np.mgrid[0:rows, 0:cols]
    out = []
    for t in range(n):
        cx = (12 + speed * t) % (cols - 24) + 12
        out.append((((xs - cx) ** 2 + (ys - rows / 2) ** 2) <= radius ** 2).astype(F))
    return out


# ---------------------------------------------------------------- stages (src/f_excitable/codebox_*.gen)
def seed(rows, cols, mode=1, **kw):
    """codebox_pass.gen's seed: mode 0 rest, 1 the wave pattern (seed_spiral's arguments pass through)."""
    return seed_spiral(rows, cols, **kw) if mode >= 0.5 else new_state(rows, cols)


def stim_stage(prev_out, cur_luma, mode=0, gain=3.0, floor=0.02):
    """codebox_stim.gen. prev_out: its last output (rows, cols, 4) or None (all zero); cur_luma: this frame's luma at
    the grid. Out: R luma now, G kick, B 1, A 1. Difference mode kicks nothing until B of the feedback is 1."""
    rows, cols = cur_luma.shape
    po = np.zeros((rows, cols, 4), F) if prev_out is None else prev_out
    cur = cur_luma.astype(F)
    if mode >= 1.5:
        change = np.where(po[..., 0] <= F(floor), cur, F(0)) * po[..., 2]
    elif mode >= 0.5:
        change = cur
    else:
        change = np.abs(cur - po[..., 0]) * po[..., 2]
    k = np.where(change > F(floor), change * F(gain), F(0))
    out = np.empty((rows, cols, 4), F)
    out[..., 0], out[..., 1], out[..., 2], out[..., 3] = cur, k, 1, 1
    return out


def pass_stage(fb, stim_out, reseed=0, seed_mode=1, noise=0.0, frame_n=0, reset_num=1, **seed_kw):
    """codebox_pass.gen. fb: the held state (rows, cols, 2) or None (a fresh texture: all zero); returns (rows, cols, 2)."""
    rows, cols = stim_out.shape[:2]
    fb = np.zeros((rows, cols, 2), F) if fb is None else np.where(np.abs(fb) < F(1e30), fb, F(0)).astype(F)
    dead = ((fb[..., 0] == 0) & (fb[..., 1] == 0))[..., None]
    heal = bool(reseed >= 0.5) | dead
    s = kick(fb, stim_out[..., 1])
    if noise > 0:
        m = noise_kicks(rows, cols, frame_n, reset_num, noise)
        s[..., 0] = np.where(m, F(UE), s[..., 0])
    return np.where(heal, seed(rows, cols, seed_mode, **seed_kw), s).astype(F)


def _bilinear_wrap(f, ow, oh):
    gh, gw = f.shape
    ys, xs = np.mgrid[0:oh, 0:ow]
    fx = (xs + 0.5) / ow * gw - 0.5
    fy = (ys + 0.5) / oh * gh - 0.5
    x0, y0 = np.floor(fx).astype(int), np.floor(fy).astype(int)
    tx, ty = (fx - x0).astype(F), (fy - y0).astype(F)
    g = lambda yy, xx: f[yy % gh, xx % gw]
    top = g(y0, x0) * (1 - tx) + g(y0, x0 + 1) * tx
    bot = g(y0 + 1, x0) * (1 - tx) + g(y0 + 1, x0 + 1) * tx
    return (top * (1 - ty) + bot * ty).astype(F)


def look_encode(s, ow, oh, bypass=0, look=1, hue=0.0):  # hue in degrees
    """codebox_enc.gen. look 0: gray = clamp((u + 1.2) / 3, 0, 1). look 1 (phase): (u, v) relative to rest and scaled,
    hue = its angle / 2pi + hue / 360, brightness = clamp(1.4 * its length, 0, 1); alpha 1."""
    uu = _bilinear_wrap(s[..., 0], ow, oh)
    vv = _bilinear_wrap(s[..., 1], ow, oh)
    lum = np.clip((uu + F(1.2)) / F(3), 0, 1)
    px = (uu + F(1.0324802)) / F(2.8)
    py = (vv + F(0.6656003)) / F(1.7)
    amp = np.clip(np.sqrt(px * px + py * py) * F(1.4), 0, 1)
    hh = np.arctan2(py, px + F(1e-7)) / F(2 * np.pi) + F(hue) / F(360)
    ch = [amp * (F(0.5) + F(0.5) * np.cos(F(2 * np.pi) * (hh + F(k)))) for k in (0.0, 0.3333333, 0.6666667)]
    keep = F(1 - bypass)
    rgb = [(lum * F(1 - look) + c * F(look)) * keep for c in ch]
    return np.stack([*rgb, np.ones_like(lum)], -1).astype(F)


def recovery_encode(s, ow, oh, bypass=0):
    """codebox_encv.gen: the same for v, gray = clamp((v + 1) / 2, 0, 1)."""
    lum = np.clip((_bilinear_wrap(s[..., 1], ow, oh) + F(1)) / F(2), 0, 1) * F(1 - bypass)
    return np.stack([lum, lum, lum, np.ones_like(lum)], -1).astype(F)


def grid_cells(curl):
    """The Curl control: cells across the solver grid, 320 * 2.5 ** curl rounded to a multiple of 16 (320 at curl 0, 800 at 1).
    The medium turns about 48 texels per spiral arm whatever the grid, so more cells curl tighter on screen at the same speed;
    the grid height follows the frame's aspect (int(cells * H / W + 0.5))."""
    return int(np.floor(320.0 * 2.5 ** curl / 16.0 + 0.5)) * 16
