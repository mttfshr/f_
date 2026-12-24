"""tf_mix_mirror.py -- NumPy mirror of f_tf_mix (src/f_tf_mix/codebox_mix.gen), float32, sampling through gpu_sim. None for a
tensor means nothing patched in (vs_black, all zeros). `mut` switches in a deliberate mistake for the mutation tests."""
import numpy as np

import gpu_sim as g

F = np.float32
EPS = F(1e-6)
BLEND, ADD, FILL = range(3)
FILL_LO, FILL_HI = .1, .5


def read(t, h, w):
    nx, ny, _, _ = g.grid(h, w)
    return g.sample(np.zeros((h, w, 4), F) if t is None else t, nx, ny, oob="clamp")


def side(t):
    """-> components as a stack (xx, xy, yy), zeroed if nothing is patched in, and whether something is."""
    has = ~((t[..., 0] + t[..., 2] < EPS) & (t[..., 1] < F(.25)))
    return np.stack([t[..., 0], (t[..., 1] - F(.5)) * 2, t[..., 2]]) * has, has


def gap(J):
    return np.sqrt((J[0] - J[2]) ** 2 + 4 * J[1] ** 2)


def mix(a, b, h, w, mode=FILL, amount=1., level=1, picture=None, bypass_gate=0, lo=FILL_LO, hi=FILL_HI, mut=None):
    """-> (raw, packed)"""
    A, has_a = side(read(a, h, w))
    B, has_b = side(read(b, h, w))
    ta, tb = A[0] + A[2], B[0] + B[2]
    k = np.full((h, w), np.clip(F(amount), F(0), F(1)))
    if picture is not None:
        c = read(picture, h, w)
        k = k * np.clip(c[..., 0] * F(.299) + c[..., 1] * F(.587) + c[..., 2] * F(.114), 0, 1)
    if mode == FILL:
        s = np.clip((gap(A) / (1 + ta) - F(lo)) / F(hi - lo), 0, 1)
        k = k * (1 - s * s * (3 - 2 * s))
    ka, kb = (np.ones((h, w), F) if mode == ADD else 1 - k), k
    if mut != "empty":
        ka, kb = np.where(has_b, ka, 1), np.where(has_a, kb, 1)
    if level:
        ka, kb = ka / (1 + ta), kb / (1 + tb)
    O = A if bypass_gate >= .5 else A * ka.astype(F) + B * kb.astype(F)
    tr, r = O[0] + O[2], gap(O)
    shown = tr >= EPS
    aims = shown & (r >= EPS)
    safe = np.maximum(r, EPS)
    raw, pack = g.texture(h, w), g.texture(h, w)
    raw[..., 0], raw[..., 1], raw[..., 2], raw[..., 3] = O[0], O[1] * F(.5) + F(.5), O[2], 1
    pack[..., 0], pack[..., 1] = F(.5) + F(.5) * aims * (O[0] - O[2]) / safe, F(.5) + aims * O[1] / safe
    pack[..., 2], pack[..., 3] = np.clip(tr, 0, 1) * shown, np.clip(r / np.maximum(tr, EPS), 0, 1) * shown
    return raw, pack


def params(mode=FILL, amount=1., level=1, picture=None, bypass_gate=0):
    return dict(mode=float(mode), mix_amt=float(amount), level=float(level), src_mix=float(picture is not None), bypass_gate=float(bypass_gate))
