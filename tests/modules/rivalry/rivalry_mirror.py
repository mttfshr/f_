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
