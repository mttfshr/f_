"""gs_mirror.py -- tier-1 NumPy mirror of the not-yet-built f_gs module (Gray-Scott reaction-diffusion).
Spec: .specify/stable/f_gs/spec.md; stage design: .specify/stable/f_gs/plan.md. Codeboxes: src/f_gs/.

Layout follows tests/lib/gpu_sim.py: textures are (h, w, 4) float32, index [y, x].
  state    R = u (activator), G = v (substrate), B = 0, A = 1; background (0, 1)
  map      R sets feed, G sets kill (per texel); a texel with R and G exactly 0 uses the menu's regime
  outlet 0 gray = u * gain, A = 1
  outlet 1 R,G = 0.5 + 0.5 clamp(grad u * GRAD_K), B = 0.5, A = 1; x right, y down

The GPU's patch positions come from an arithmetic hash that is not reproduced here: the seed and drop
stages take positions (or a ready field) as arguments.
"""
import numpy as np

from gpu_sim import F32, grid, nearest, sample, store_float32, texture

REGIME_NAMES = ("gliders", "maze", "worms", "mitosis", "chaos")          # menu order
REGIMES = ((0.014, 0.054), (0.029, 0.057), (0.037, 0.06), (0.0367, 0.0649), (0.018, 0.051))   # feed a, kill b
DU, DV = 1.0, 2.0
PATCH = 10                      # patch side, texels
N_SEED, N_DROP = 20, 4
TEXELS = 230400                 # grid budget, as in definition.py
PATCH_U, PATCH_V = 0.5, 0.25
CAP = 4.0                       # containment: u, v clamped to [0, CAP]
GRAIN = 0.01                    # noise on u inside seed patches
GAIN = 2.4                      # max u 0.35 to 0.42 after 10,000 time units at h 3 (T009)
GRAD_K = 10.0                   # 99th pct |du/dx| 0.068 to 0.096 per texel there (T009); live check T027


def dt_max(h):
    """Safe time step: 0.1 h^2 up to h = 2, then 0.4, 0.9, 1.0 at h = 2, 3, 4, linear between, 1.0 above 4 (spec D4)."""
    h = float(np.clip(h, 1.0, 6.0))
    if h < 2.0:
        return 0.1 * h * h
    return 0.4 + 0.5 * (h - 2.0) if h <= 3.0 else min(0.9 + 0.1 * (h - 3.0), 1.0)


def feed_kill(regime):
    """(a, b) for a regime in 0..4: the codebox's chain of float32 mixes, so integers give the table exactly."""
    a, b = F32(REGIMES[0][0]), F32(REGIMES[0][1])
    for i, (na, nb) in enumerate(REGIMES[1:]):
        t = F32(np.clip(F32(regime) - F32(i), 0, 1))
        a = a * (F32(1) - t) + F32(na) * t
        b = b * (F32(1) - t) + F32(nb) * t
    return a, b


def step_dt(h, rate):
    return float(np.clip(rate, 0.0, 2.0)) * 0.5 * dt_max(h)


def lap(f):
    """5-point Laplacian, periodic."""
    return (np.roll(f, 1, 0) + np.roll(f, -1, 0) + np.roll(f, 1, 1) + np.roll(f, -1, 1)) - 4 * f


def upsample_periodic_rg(t, oh, ow):
    """Periodic bilinear upsample of R, G by four nearest taps (the encode stages)."""
    h, w = t.shape[:2]
    nx, ny, _, _ = grid(oh, ow)
    fx, fy = nx * F32(w) - F32(0.5), ny * F32(h) - F32(0.5)
    x0, y0 = np.floor(fx), np.floor(fy)
    tx, ty = (fx - x0)[..., None], (fy - y0)[..., None]

    def tap(dx, dy):
        u = (np.mod(x0 + dx, w) + F32(0.5)) / F32(w)
        v = (np.mod(y0 + dy, h) + F32(0.5)) / F32(h)
        return nearest(t, u, v)

    top = tap(0, 0) * (1 - tx) + tap(1, 0) * tx
    bot = tap(0, 1) * (1 - tx) + tap(1, 1) * tx
    return (top * (1 - ty) + bot * ty).astype(F32)


def step_uv(u, v, a, b, h, dt, clamp=True):
    """One forward Euler substep in the dtype of u and v. a, b: scalars or per-texel arrays."""
    T = u.dtype.type
    h2, dt = T(h) * T(h), T(dt)
    a, b = np.asarray(a, u.dtype), np.asarray(b, u.dtype)
    r = u * u * v
    nu = u + (lap(u) * T(DU) / h2 + (r - (a + b) * u)) * dt
    nv = v + (lap(v) * T(DV) / h2 + (a * (T(1) - v) - r)) * dt
    if clamp:
        nu, nv = np.clip(nu, T(0), T(CAP)), np.clip(nv, T(0), T(CAP))
    return nu, nv


def state_tex(u, v):
    t = texture(*u.shape)
    t[..., 0], t[..., 1], t[..., 3] = u, v, 1.0
    return t


def map_feed_kill(map_tex, h, w, regime, mix=100.0):
    """Per-texel (a, b) from a map texture sampled at norm; exact black falls back to the regime."""
    nx, ny, _, _ = grid(h, w)
    m = sample(map_tex, nx, ny)
    r, g = m[..., 0], m[..., 1]
    r = np.where(np.isfinite(r), np.clip(r, 0, 1), F32(0)).astype(F32)
    g = np.where(np.isfinite(g), np.clip(g, 0, 1), F32(0)).astype(F32)
    black = (r == 0) & (g == 0)
    a0, b0 = feed_kill(regime)
    t = np.where(black, F32(0), F32(np.clip(F32(mix) / F32(100), 0, 1))).astype(F32)
    a = (F32(a0) * (F32(1) - t) + (F32(0.1) * r) * t).astype(F32)
    b = (F32(b0) * (F32(1) - t) + (F32(0.04) + F32(0.06) * g) * t).astype(F32)
    return a, b


def step_stage(state, regime=0, h=3.0, rate=2.0, map_tex=None, clamp=True, mix=100.0):
    """codebox_step.gen on float32 textures. map_tex None = map inlet unconnected."""
    if map_tex is None:
        a, b = feed_kill(regime)
    else:
        a, b = map_feed_kill(map_tex, *state.shape[:2], regime, mix)
    u, v = step_uv(state[..., 0], state[..., 1], a, b, h, F32(step_dt(h, rate)), clamp=clamp)
    return store_float32(state_tex(u, v))


def patch_mask(h, w, xy):
    """Texels inside any PATCH x PATCH square with corner (x, y), wrapped."""
    _, _, ix, iy = grid(h, w)
    m = np.zeros((h, w), bool)
    for x, y in xy:
        m |= (np.mod(ix - x, w) < PATCH) & (np.mod(iy - y, h) < PATCH)
    return m


def grid_size(w, h, texels=TEXELS):
    """(grid_w, grid_h) for a render size: the patcher's two `expr` objects."""
    return int(np.sqrt(texels * w / h) + 0.5), int(np.sqrt(texels * h / w) + 0.5)


def positions(n, size, seed):
    return np.random.default_rng(seed).integers(0, size, (n, 2))


def seed_field(h, w, xy, grain_seed=0):
    """Background (0, 1) with patches (0.5, 0.25) and a little noise on u."""
    m = patch_mask(h, w, xy)
    g = np.random.default_rng(grain_seed).random((h, w)).astype(F32)
    u = np.where(m, F32(PATCH_U) + F32(GRAIN) * g, F32(0)).astype(F32)
    v = np.where(m, F32(PATCH_V), F32(1)).astype(F32)
    return state_tex(u, v)


def pass_stage(state, seed, drop_mask, reseed=0, drop_gate=0):
    """codebox_pass.gen. Priority: reseed or exact (0, 0) -> seed; drop patch -> (0.5, 0.25); else state."""
    u = np.where(np.isfinite(state[..., 0]), state[..., 0], F32(0))
    v = np.where(np.isfinite(state[..., 1]), state[..., 1], F32(0))
    heal = (u == 0) & (v == 0)                  # after the non-finite zap, as in the codebox
    if reseed >= 0.5:
        heal = np.ones_like(heal)
    if drop_gate >= 0.5:
        u = np.where(drop_mask, F32(PATCH_U), u)
        v = np.where(drop_mask, F32(PATCH_V), v)
    u = np.where(heal, seed[..., 0], u)
    v = np.where(heal, seed[..., 1], v)
    return store_float32(state_tex(u.astype(F32), v.astype(F32)))


def look_encode(state, oh, ow, gain=GAIN, bypass_gate=0):
    """codebox_enc.gen: periodic 4-tap upsample of u, times gain, gray."""
    out = texture(oh, ow)
    out[..., 3] = 1.0
    if bypass_gate < 0.5:
        u = upsample_periodic_rg(state, oh, ow)[..., 0]
        out[..., :3] = (u * F32(gain))[..., None]
    return out


def grad_encode(state, oh, ow, k=GRAD_K, bypass_gate=0):
    """codebox_encg.gen: central differences of u on the state grid, upsampled, x over the grid's aspect, scaled, clamped."""
    u = state[..., 0]
    asp = F32(F32(u.shape[1]) / F32(u.shape[0]))
    g = texture(*u.shape)
    g[..., 0] = (np.roll(u, -1, 1) - np.roll(u, 1, 1)) * F32(0.5)
    g[..., 1] = (np.roll(u, -1, 0) - np.roll(u, 1, 0)) * F32(0.5)
    out = texture(oh, ow)
    out[..., :3] = 0.5
    out[..., 3] = 1.0
    if bypass_gate < 0.5:
        s = upsample_periodic_rg(g, oh, ow)
        s[..., 0] /= asp
        out[..., :2] = F32(0.5) + F32(0.5) * np.clip(s[..., :2] * F32(k), -1, 1)
    return out
