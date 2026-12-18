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
    if mode == 1:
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


def seed_spiral(rows, cols):
    """A wave segment moving right over the top half with a refractory tail behind it (the spike's seed); its two
    free ends curl into a counter-rotating spiral pair."""
    s = new_state(rows, cols)
    band, mid = 8, cols // 2
    s[: rows // 2, mid - band: mid, 0] = UE
    s[: rows // 2, : mid - band, 1] = 1.0
    return s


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
def seed(rows, cols, mode=1):
    """codebox_pass.gen's seed: mode 0 rest, 1 the spiral-pair seed."""
    return seed_spiral(rows, cols) if mode >= 0.5 else new_state(rows, cols)


def stim_stage(prev_out, cur_luma, mode=0, gain=3.0, floor=0.02):
    """codebox_stim.gen. prev_out: its last output (rows, cols, 4) or None (all zero); cur_luma: this frame's luma at
    the grid. Out: R luma now, G kick, B 1, A 1. Difference mode kicks nothing until B of the feedback is 1."""
    rows, cols = cur_luma.shape
    po = np.zeros((rows, cols, 4), F) if prev_out is None else prev_out
    cur = cur_luma.astype(F)
    if mode >= 0.5:
        change = cur
    else:
        change = np.abs(cur - po[..., 0]) * po[..., 2]
    k = np.where(change > F(floor), change * F(gain), F(0))
    out = np.empty((rows, cols, 4), F)
    out[..., 0], out[..., 1], out[..., 2], out[..., 3] = cur, k, 1, 1
    return out


def pass_stage(fb, stim_out, reseed=0, seed_mode=1, noise=0.0, frame_n=0, reset_num=1):
    """codebox_pass.gen. fb: the held state (rows, cols, 2) or None (a fresh texture: all zero); returns (rows, cols, 2)."""
    rows, cols = stim_out.shape[:2]
    fb = np.zeros((rows, cols, 2), F) if fb is None else np.where(np.abs(fb) < F(1e30), fb, F(0)).astype(F)
    dead = ((fb[..., 0] == 0) & (fb[..., 1] == 0))[..., None]
    heal = bool(reseed >= 0.5) | dead
    s = kick(fb, stim_out[..., 1])
    if noise > 0:
        m = noise_kicks(rows, cols, frame_n, reset_num, noise)
        s[..., 0] = np.where(m, F(UE), s[..., 0])
    return np.where(heal, seed(rows, cols, seed_mode), s).astype(F)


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


def look_encode(s, ow, oh, bypass=0, look=1, hue=0.0):
    """codebox_enc.gen. look 0: gray = clamp((u + 1.2) / 3, 0, 1). look 1 (phase): (u, v) relative to rest and scaled,
    hue = its angle / 2pi + hue, brightness = clamp(1.4 * its length, 0, 1); alpha 1."""
    uu = _bilinear_wrap(s[..., 0], ow, oh)
    vv = _bilinear_wrap(s[..., 1], ow, oh)
    lum = np.clip((uu + F(1.2)) / F(3), 0, 1)
    px = (uu + F(1.0324802)) / F(2.8)
    py = (vv + F(0.6656003)) / F(1.7)
    amp = np.clip(np.sqrt(px * px + py * py) * F(1.4), 0, 1)
    hh = np.arctan2(py, px + F(1e-7)) / F(2 * np.pi) + F(hue)
    ch = [amp * (F(0.5) + F(0.5) * np.cos(F(2 * np.pi) * (hh + F(k)))) for k in (0.0, 0.3333333, 0.6666667)]
    keep = F(1 - bypass)
    rgb = [(lum * F(1 - look) + c * F(look)) * keep for c in ch]
    return np.stack([*rgb, np.ones_like(lum)], -1).astype(F)


def recovery_encode(s, ow, oh, bypass=0):
    """codebox_encv.gen: the same for v, gray = clamp((v + 1) / 2, 0, 1)."""
    lum = np.clip((_bilinear_wrap(s[..., 1], ow, oh) + F(1)) / F(2), 0, 1) * F(1 - bypass)
    return np.stack([lum, lum, lum, np.ones_like(lum)], -1).astype(F)
