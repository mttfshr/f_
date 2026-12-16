"""pf_mirror.py -- NumPy mirror of f_pendulum_field (tier 1). Plan: .specify/f_pendulum_field/plan.md.

State arrays are (H, W, 4) = (theta1, theta2, omega1, omega2); rows are y, columns are x. Units g = l = m = 1.
Equations (derived by hand, 2026-12-15, Claude; checked against independent forms in test_pendulum_field.py):
    d = th1 - th2,   2 a1 + cos d a2 = -w2^2 sin d - 2 sin th1 + Q1
                     cos d a1 +    a2 =  w1^2 sin d -   sin th2 + Q2
Coupling (sine springs, both arms): Q_i = k sum over 4 periodic neighbors sin(th_nb - th_i).
Stage = kick (omega += DT M^-1 Q, only if k > 0 or sync > 0) then one RK4 step. wrap() and flip() run once per frame.
"""
import numpy as np

F32, F64 = np.float32, np.float64
PI = np.pi
SYNC_MAX = 4.0                 # dial maximum for sync (gamma); explicit stability needs gamma < about 4.75 at DT 0.02 (inferred bound)
DT = 0.02                      # set from the NF-003 measurement (T007): the largest of 0.005, 0.01, 0.02 that passes


def accel(t1, t2, w1, w2, q1=0.0, q2=0.0):
    s1, c1, s2, c2 = np.sin(t1), np.cos(t1), np.sin(t2), np.cos(t2)
    sd = s1 * c2 - c1 * s2
    cd = c1 * c2 + s1 * s2
    r1 = -w2 * w2 * sd - 2 * s1 + q1
    r2 = w1 * w1 * sd - s2 + q2
    det = 2 - cd * cd
    return (r1 - cd * r2) / det, (2 * r2 - cd * r1) / det


def energy(t1, t2, w1, w2):
    return w1 * w1 + 0.5 * w2 * w2 + w1 * w2 * np.cos(t1 - t2) - 2 * np.cos(t1) - np.cos(t2)


def rk4(y, dt):
    """y = (t1, t2, w1, w2) as a tuple of arrays; returns the same."""
    def f(t1, t2, w1, w2):
        a1, a2 = accel(t1, t2, w1, w2)
        return w1, w2, a1, a2
    dt = y[0].dtype.type(dt)
    h = dt / y[0].dtype.type(2)
    k1 = f(*y)
    k2 = f(*[a + h * b for a, b in zip(y, k1)])
    k3 = f(*[a + h * b for a, b in zip(y, k2)])
    k4 = f(*[a + dt * b for a, b in zip(y, k3)])
    s = dt / y[0].dtype.type(6)
    two = y[0].dtype.type(2)
    return tuple(a + s * (p + two * q + two * r + t) for a, p, q, r, t in zip(y, k1, k2, k3, k4))


def coupling_forces(t1, t2, k):
    """Periodic four-neighbor sine springs on (H, W) arrays."""
    q1 = np.zeros_like(t1)
    q2 = np.zeros_like(t2)
    for ax, sh in ((0, 1), (0, -1), (1, 1), (1, -1)):
        q1 = q1 + np.sin(np.roll(t1, sh, ax) - t1)
        q2 = q2 + np.sin(np.roll(t2, sh, ax) - t2)
    kk = t1.dtype.type(k)
    return kk * q1, kk * q2


def kick(y, dt, k, sync=0.0):
    """Sine springs (Hamiltonian, strength k) plus a velocity-difference term of strength sync (gamma) that dissipates.
    Without sync no k synchronizes the lattice (tasks T005). Ask A7: separate dials (Matt, 2026-12-15)."""
    t1, t2, w1, w2 = y
    q1, q2 = coupling_forces(t1, t2, k)
    g = t1.dtype.type(sync)
    for ax, sh in ((0, 1), (0, -1), (1, 1), (1, -1)):
        q1 = q1 + g * (np.roll(w1, sh, ax) - w1)
        q2 = q2 + g * (np.roll(w2, sh, ax) - w2)
    cd = np.cos(t1 - t2)
    det = 2 - cd * cd
    dt = t1.dtype.type(dt)
    return t1, t2, w1 + dt * (q1 - cd * q2) / det, w2 + dt * (2 * q2 - cd * q1) / det


DAMP_MAX = 5.0                 # dial maximum for damp (rate, 1/time units): the factor 1 - damp DT stays above 0.9


def damp_stage(y, dt, damp):
    """Friction on the speeds, once per step before RK4: w *= 1 - damp dt (first order; exact decay exp(-damp t))."""
    t1, t2, w1, w2 = y
    f = t1.dtype.type(1.0 - damp * dt)
    return t1, t2, w1 * f, w2 * f


def torque_stage(y, q1, q2, n, dt=DT):
    """The torque texture, once per frame in `pass`: w += n dt M^-1 Q (the exact canonical kick of `kick`)."""
    t1, t2, w1, w2 = y
    cd = np.cos(t1 - t2)
    det = 2 - cd * cd
    f = t1.dtype.type(n * dt)
    return t1, t2, w1 + f * (q1 - cd * q2) / det, w2 + f * (2 * q2 - cd * q1) / det


def torque_from_texture(tex_rg, push):
    """R, G in 0..1 (mid-gray = no torque) -> Q1, Q2 = push (2c - 1)."""
    p = tex_rg[0].dtype.type(push)
    return p * (2 * tex_rg[0] - 1), p * (2 * tex_rg[1] - 1)


def hash2(a, b):
    """Hoskins hash as in codebox_pass.gen (float32)."""
    fr = lambda x: x - np.floor(x)
    a = F32(a); b = F32(b)
    ha = fr(a * F32(0.1031)); hb = fr(b * F32(0.1031)); hc = ha
    hd = ha * (hb + F32(33.33)) + hb * (hc + F32(33.33)) + hc * (ha + F32(33.33))
    ha = ha + hd; hb = hb + hd; hc = hc + hd
    return fr((ha + hb) * hc)


KICK_R = 12.0      # patch radius in texels (a cone: 1 at the center, 0 at the edge)
KICK_PATCHES = 4


def kick_bump(w, h, salt):
    """The 4 patch cones (periodic distance), max of them, shape (h, w)."""
    ix = np.arange(w)[None, :].astype(F32) + 0 * np.arange(h)[:, None].astype(F32)
    iy = np.arange(h)[:, None].astype(F32) + 0 * np.arange(w)[None, :].astype(F32)
    b = np.zeros((h, w), F32)
    for i in range(KICK_PATCHES):
        cx = np.floor(hash2(i * 3 + 101, salt * 7 + 41) * F32(w))
        cy = np.floor(hash2(i * 5 + 103, salt * 13 + 59) * F32(h))
        dx = np.abs(ix - cx); dx = np.minimum(dx, F32(w) - dx)
        dy = np.abs(iy - cy); dy = np.minimum(dy, F32(h) - dy)
        d = np.sqrt(dx * dx + dy * dy)
        b = np.maximum(b, np.maximum(F32(1) - d / F32(KICK_R), F32(0)))
    return b


def kick_stage(y, amt, salt):
    """`kick` held: both speeds get amt times the cone profile of the 4 patches (once per frame, in `pass`)."""
    t1, t2, w1, w2 = y
    h, w = t1.shape
    b = kick_bump(w, h, salt) * t1.dtype.type(amt)
    return t1, t2, w1 + b, w2 + b


def step(y, dt=DT, k=0.0, idx=0, n_steps=1, sync=0.0, damp=0.0):
    """One stage s_idx: identity if idx >= n_steps."""
    if idx >= n_steps:
        return y
    if k > 0 or sync > 0:
        y = kick(y, dt, k, sync)
    if damp > 0:
        y = damp_stage(y, dt, damp)
    return rk4(y, dt)


def lattice_energy(y, k):
    t1, t2, w1, w2 = y
    e = energy(t1, t2, w1, w2).sum()
    vc = 0.0
    for ax in (0, 1):
        vc += -k * (np.cos(np.roll(t1, 1, ax) - t1) + np.cos(np.roll(t2, 1, ax) - t2)).sum()
    return e + vc


def wrap(x):
    """(-pi, pi]; module: x - 2 pi floor((x + pi) / 2 pi)."""
    two_pi = x.dtype.type(2 * PI)
    return x - two_pi * np.floor((x + x.dtype.type(PI)) / two_pi)


def wrap_stage(y):
    return wrap(y[0]), wrap(y[1]), y[2], y[3]


def flip_stage(y_unwrapped, aux, t_now, reseed=0):
    """aux = first-flip time (0 = not yet). A texel flips when |theta2| > pi at the frame end."""
    if reseed:
        return np.zeros_like(aux)
    flipped = (np.abs(y_unwrapped[1]) > PI) & (aux == 0)
    return np.where(flipped, aux.dtype.type(t_now), aux)


def seed(w, h, spread, dtype=F32):
    u = (np.arange(w, dtype=F64) + 0.5) / w
    v = (np.arange(h, dtype=F64) + 0.5) / h
    t1 = np.broadcast_to(PI * spread * (2 * u - 1), (h, w))
    t2 = np.broadcast_to((PI * spread * (2 * v - 1))[:, None], (h, w))
    z = np.zeros((h, w))
    return tuple(a.astype(dtype).copy() for a in (t1, t2, z, z))


def seed_from_picture(pic_rg, spread, dtype=F32):
    """Phase 5 (US4): theta1 = pi spread (2R - 1), theta2 = pi spread (2G - 1), omega = 0, where the picture's alpha is above 0;
    a texel with alpha 0 (an unconnected inlet is all zero) takes the gradient seed. pic is (h, w, 4) at the grid size."""
    p = np.asarray(pic_rg, F64)
    h, w = p.shape[:2]
    g = seed(w, h, spread, F64)
    use = p[..., 3] > 0 if p.shape[-1] > 3 else np.ones((h, w), bool)
    z = np.zeros((h, w))
    return tuple(a.astype(dtype).copy() for a in (np.where(use, PI * spread * (2 * p[..., 0] - 1), g[0]),
                                                  np.where(use, PI * spread * (2 * p[..., 1] - 1), g[1]), z, z))


def pass_stage(prev, reseed, spread, w, h, picture=None):
    """Seed on reseed, and where the state is all zero or not finite. `picture` (h, w, >= 2), if given, is the angles picture."""
    sd = seed(w, h, spread, prev[0].dtype.type) if picture is None else seed_from_picture(picture, spread, prev[0].dtype.type)
    dead = np.ones(prev[0].shape, bool)
    for a in prev:
        dead &= (a == 0) | ~np.isfinite(a)
    bad = np.zeros(prev[0].shape, bool)
    for a in prev:
        bad |= ~np.isfinite(a)
    heal = bool(reseed) or dead | bad
    return tuple(np.where(heal, s, p) for s, p in zip(sd, prev))


# ---- views (per texel color), plan "Views and the controls" ----
def palette(theta):
    th = theta
    return np.stack([0.5 + 0.5 * np.cos(th - 2 * PI * j / 3) for j in range(3)], -1)


def view_color(y, aux, view, gain):
    t1, t2, w1, w2 = y
    if view == 0:
        b = 0.6 + 0.4 * np.cos(t2)
        rgb = palette(t1) * b[..., None]
    elif view == 1:
        s = gain * (np.abs(w1) + np.abs(w2)) / 4
        lum = (s / (1 + s)) ** 0.7
        return np.stack([lum, lum, lum], -1)
    else:
        v = np.clip(1 - np.log1p(aux) / np.log(61.0), 0, 1) * (aux > 0)
        rgb = palette(1.8 * (1 - v)) * (0.3 + 0.7 * v)[..., None] * (aux > 0)[..., None]
    return rgb * gain


def run_frames(y, n_frames, steps_per_frame, dt=DT, k=0.0, aux=None, t0=0, sync=0.0, damp=0.0):
    """Frame loop as the module: steps, flip (on the unwrapped state), wrap. Returns y, aux, total steps."""
    total = t0
    for _ in range(n_frames):
        for i in range(steps_per_frame):
            y = step(y, dt, k, i, steps_per_frame, sync, damp)
        total += steps_per_frame
        if aux is not None:
            aux = flip_stage(y, aux, total * dt)
        y = wrap_stage(y)
    return y, aux, total


def look_encode(y, aux, view, gain, out_h, out_w, bypass=0):
    """enc: periodic four-tap bilinear blend of the per-tap view color, at the render size (float32 like the GPU)."""
    gh, gw = y[0].shape
    f = lambda a: a.astype(F32)
    ox = (np.arange(out_w, dtype=F32) + F32(0.5)) / F32(out_w)
    oy = (np.arange(out_h, dtype=F32) + F32(0.5)) / F32(out_h)
    fx = ox * F32(gw) - F32(0.5)
    fy = oy * F32(gh) - F32(0.5)
    x0, y0 = np.floor(fx), np.floor(fy)
    tx, ty = fx - x0, fy - y0
    col = view_color(tuple(f(a) for a in y), f(aux), view, F32(gain))
    out = np.zeros((out_h, out_w, 3), F32)
    for dy in (0, 1):
        for dx in (0, 1):
            xi = (x0.astype(int) + dx) % gw
            yi = (y0.astype(int) + dy) % gh
            w = (tx if dx else 1 - tx)[None, :] * (ty if dy else 1 - ty)[:, None]
            out += w[..., None] * col[np.ix_(yi, xi)]
    out = np.clip(out, 0, 1) * F32(1 - bypass)
    return np.concatenate([out, np.ones((out_h, out_w, 1), F32)], -1)


# ---- Phase 6 (US5): the state outlet, plan "Stage chain" ----
STATE_WREF = 4.0               # speed scale of the outlet's B and A: 0.5 + 0.5 tanh(omega / STATE_WREF)


def state_encode(y, out_h, out_w, bypass=0):
    """encs: R, G = wrapped theta1, theta2 over 2 pi plus 1/2 (blended across the seam by shortest difference from tap 0),
    B, A = 0.5 + 0.5 tanh(omega / STATE_WREF) blended; four periodic taps at the render size, float32 like the GPU.
    Bypass: the neutral (0.5, 0.5, 0.5, 0.5), that is theta 0, omega 0."""
    gh, gw = y[0].shape
    f = lambda a: a.astype(F32)
    ox = (np.arange(out_w, dtype=F32) + F32(0.5)) / F32(out_w)
    oy = (np.arange(out_h, dtype=F32) + F32(0.5)) / F32(out_h)
    fx = ox * F32(gw) - F32(0.5)
    fy = oy * F32(gh) - F32(0.5)
    x0, y0 = np.floor(fx), np.floor(fy)
    tx, ty = fx - x0, fy - y0
    two_pi = F32(2 * PI)
    taps = []
    for dy in (0, 1):
        for dx in (0, 1):
            xi = (x0.astype(int) + dx) % gw
            yi = (y0.astype(int) + dy) % gh
            w = (tx if dx else 1 - tx)[None, :] * (ty if dy else 1 - ty)[:, None]
            taps.append((w, [f(a)[np.ix_(yi, xi)] for a in y]))
    ref = taps[0][1]
    out = np.zeros((out_h, out_w, 4), F32)
    for c in (0, 1):
        rel = np.zeros((out_h, out_w), F32)
        for w, s in taps:
            d = s[c] - ref[c]
            rel += w * (d - two_pi * np.floor((d + F32(PI)) / two_pi))
        a = ref[c] + rel
        a = a - two_pi * np.floor((a + F32(PI)) / two_pi)
        out[..., c] = a / two_pi + F32(0.5)
    for c in (2, 3):
        for w, s in taps:
            out[..., c] += w * (F32(0.5) + F32(0.5) * np.tanh(s[c] / F32(STATE_WREF)))
    out = np.clip(out, 0, 1)
    return out * F32(1 - bypass) + F32(0.5) * F32(bypass)
