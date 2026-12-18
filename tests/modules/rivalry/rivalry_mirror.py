"""float32 NumPy mirror of the f_rivalry step (plan: Update). Model from memory, constants chosen here (tasks T002)."""
import numpy as np

from ca_mirror import rand

F = np.float32
DT = F(0.1)            # one step is 0.1 time units; Rate is steps per second
TAU_H = F(20)          # adaptation is 20 times slower than activity
SLOPE = F(8)           # sigmoid slope, threshold 0.5
# panel dials 0..1 -> model constants; defaults are the ones below
SCALE = dict(rivalry=6.0, adapt=2.0, coupling=0.9, noise=1.0)
DEFAULT = dict(rivalry=1 / 3, adapt=0.5, coupling=1 / 3, noise=0.2, balance=0.0)
NOISE_FLOOR = F(0.02)
SENS = F(0.25)         # how much input luma changes the drive: drive = 1 + SENS * (luma - 1)


def new_state(n=256, rows=256, num=1):
    """Reset: small random dominance, no adaptation. State is [row, col, (A, B, hA, hB)]."""
    y, x = np.mgrid[0:rows, 0:n]
    s = np.zeros((rows, n, 4), F)
    s[..., 0] = F(0.2) * rand(x, y, 0, num, 11)
    s[..., 1] = F(0.2) * rand(x, y, 0, num, 12)
    return s


def nmean(a):
    return ((np.roll(a, 1, 0) + np.roll(a, -1, 0) + np.roll(a, 1, 1) + np.roll(a, -1, 1)) * F(0.25)).astype(F)


def sig(x):
    return (F(1) / (F(1) + np.exp(-SLOPE * (x - F(0.5))))).astype(F)


def step(s, tick, num=1, ia=None, ib=None, **dials):
    """One step. `ia`, `ib`: input luma per cell (default 1 = equal strength). Returns the next state."""
    d = dict(DEFAULT, **dials)
    rows, n = s.shape[:2]
    y, x = np.mgrid[0:rows, 0:n]
    ia = np.ones((rows, n), F) if ia is None else ia.astype(F)
    ib = np.ones((rows, n), F) if ib is None else ib.astype(F)
    ia = F(1) + SENS * (ia - F(1))
    ib = F(1) + SENS * (ib - F(1))
    riv, ad, co = (F(d["rivalry"] * SCALE["rivalry"]), F(d["adapt"] * SCALE["adapt"]), F(d["coupling"] * SCALE["coupling"]))
    amp = F(d["noise"] * SCALE["noise"]) + NOISE_FLOOR
    bal = F(d["balance"]) * F(0.1)
    A, B, ha, hb = s[..., 0], s[..., 1], s[..., 2], s[..., 3]
    na = amp * (rand(x, y, tick, num, 21) - F(0.5))
    nb = amp * (rand(x, y, tick, num, 22) - F(0.5))
    fa = sig(ia + bal - riv * B - ad * ha + co * nmean(A) + na - F(0.5))
    fb = sig(ib - bal - riv * A - ad * hb + co * nmean(B) + nb - F(0.5))
    out = np.empty_like(s)
    out[..., 0] = A + DT * (fa - A)
    out[..., 1] = B + DT * (fb - B)
    out[..., 2] = ha + DT * (out[..., 0] - ha) / TAU_H
    out[..., 3] = hb + DT * (out[..., 1] - hb) / TAU_H
    return out


def mix(s, soft=0.3):
    """Weight of picture A per cell, 0..1: a smoothstep of A - B whose width grows with `soft`."""
    w = F(0.02) + F(soft) * F(0.5)
    t = np.clip((s[..., 0] - s[..., 1]) / (F(2) * w) + F(0.5), 0, 1).astype(F)
    return (t * t * (F(3) - F(2) * t)).astype(F)


def step_stage(s, k, n_steps, tick_base, num=1, ia=None, ib=None, **dials):
    """One chained stage of src/f_rivalry/codebox_step.gen: stage k steps only when k < n_steps (hash step tick_base + k)."""
    return step(s, int(tick_base) + int(k), num, ia, ib, **dials) if k < n_steps else s.copy()


def seed(s, tag, num=1):
    """src/f_rivalry/codebox_seed.gen: (state, tag value). A tag behind the reset count reseeds the grid."""
    return (new_state(s.shape[1], s.shape[0], num) if tag != num + 2 else s.copy()), num + 2


def view(s, width, height, soft=0.3, pic_a=None, pic_b=None, phase=0.0, freq=12.0, bypass=0):
    """src/f_rivalry/codebox_view.gen: (picture, dominance) at width x height; None = the built-in grating."""
    rows, n = s.shape[:2]
    py, px = np.mgrid[0:height, 0:width]
    u, v = (px + F(0.5)) / F(width), (py + F(0.5)) / F(height)
    gx, gy = u * n - F(0.5), v * rows - F(0.5)
    x0, y0 = np.floor(gx).astype(int), np.floor(gy).astype(int)
    fx, fy = (gx - x0).astype(F), (gy - y0).astype(F)
    d = (s[..., 0] - s[..., 1]).astype(F)

    def at(dx, dy):
        return d[(y0 + dy) % rows, (x0 + dx) % n]
    dd = ((at(0, 0) * (1 - fx) + at(1, 0) * fx) * (1 - fy) + (at(0, 1) * (1 - fx) + at(1, 1) * fx) * fy).astype(F)
    wd = F(0.02) + F(soft) * F(0.5)
    t = np.clip(dd / (F(2) * wd) + F(0.5), 0, 1).astype(F)
    wt = (t * t * (F(3) - F(2) * t)).astype(F)
    ap, bp = u * F(width) / F(height), v
    ga = F(0.5) + F(0.5) * np.sin(F(2 * np.pi) * (F(freq) * (ap + bp) * F(0.70710678) + F(phase)))
    gb = F(0.5) + F(0.5) * np.sin(F(2 * np.pi) * (F(freq) * (ap - bp) * F(0.70710678) - F(phase)))
    a = np.stack([ga, F(0.55) * ga, F(0.2) * ga], -1) if pic_a is None else pic_a[..., :3]
    b = np.stack([F(0.15) * gb, F(0.55) * gb, gb], -1) if pic_b is None else pic_b[..., :3]
    rgb = (b + (a - b) * wt[..., None]).astype(F)
    shown = F(0 if bypass else 1)
    pic = np.concatenate([rgb * shown, np.ones((height, width, 1), F)], -1)
    dom = np.concatenate([np.repeat(wt[..., None] * shown, 3, -1), np.ones((height, width, 1), F)], -1)
    return pic, dom
