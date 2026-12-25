"""tf_blend_mirror.py -- NumPy mirror of f_tf_blend (src/f_tf_blend/codebox_blend.gen), float32, sampling through gpu_sim. None for a
tensor means nothing patched in (vs_black, all zeros). `mut` switches in a deliberate mistake for the mutation tests.
A tensor here is strength t and one complex number z = (Jxx - Jyy) + 2i Jxy, at twice the angle across the lines."""
import numpy as np

import gpu_sim as g

F = np.float32
EPS = F(1e-6)
FILL, ADD, DIRECTION, TURN = range(4)
NAMES = ("Fill", "Add", "Direction", "Turn")
FILL_LO, FILL_HI = .1, .5


def read(t, h, w):
    if t is not None and t.shape[:2] == (h, w):
        return t        # exact on the GPU at the texture's own size (bench, 2026-12-24); gpu_sim's weights leave about 3e-6 of a neighbor
    nx, ny, _, _ = g.grid(h, w)
    return g.sample(np.zeros((h, w, 4), F) if t is None else t, nx, ny, oob="clamp")


def side(t):
    """-> strength, z (both zeroed if nothing is patched in), and whether something is."""
    has = ~((t[..., 0] + t[..., 2] < EPS) & (t[..., 1] < F(.25)))
    z = (t[..., 0] - t[..., 2]) + 1j * ((t[..., 1] - F(.5)) * 4)
    return (t[..., 0] + t[..., 2]) * has, z.astype(np.complex64) * has, has


def blend(a, b, h, w, mode=FILL, mix=100., level=1, picture=None, bypass_gate=0, lo=FILL_LO, hi=FILL_HI, mut=None):
    """-> (raw, packed)"""
    ta, za, has_a = side(read(a, h, w))
    tb, zb, has_b = side(read(b, h, w))
    both = np.ones((h, w), bool) if mut == "empty" else has_a & has_b
    k = np.full((h, w), np.clip(F(mix) / F(100), F(0), F(1)))
    if picture is not None:
        c = read(picture, h, w)
        k = k * np.clip(c[..., 0] * F(.299) + c[..., 1] * F(.587) + c[..., 2] * F(.114), 0, 1)
    la, lb = (1 / (1 + ta), 1 / (1 + tb)) if level else (F(1), F(1))
    if mode in (FILL, ADD):
        if mode == FILL:
            s = np.clip((np.abs(za) / (1 + ta) - F(lo)) / F(hi - lo), 0, 1)
            k = k * (1 - s * s * (3 - 2 * s))
        ka = np.where(both, F(1) if mode == ADD else 1 - k, 1)
        kb = np.where(both, k, 1)
        t, z = ta * la * ka + tb * lb * kb, za * la * ka + zb * lb * kb
    else:
        sb = zb / np.maximum(tb, EPS)
        new = ta * sb if mode == DIRECTION else (za if mut == "unsigned" else -za) * sb
        r = k * np.clip(tb, 0, 1)
        t = np.where(both, ta * la, ta * la + tb * lb)
        z = np.where(both, (za * (1 - r) + new * r) * la, za * la + zb * lb)
    if bypass_gate >= .5:
        t, z = ta, za
    gap = np.abs(z)
    shown = t >= EPS
    aims, safe = shown & (gap >= EPS), np.maximum(gap, EPS)
    raw, pack = g.texture(h, w), g.texture(h, w)
    raw[..., 0], raw[..., 1], raw[..., 2], raw[..., 3] = (t + z.real) / 2, z.imag / 4 + F(.5), (t - z.real) / 2, 1
    pack[..., 0], pack[..., 1] = F(.5) + F(.5) * aims * z.real / safe, F(.5) + F(.5) * aims * z.imag / safe
    pack[..., 2], pack[..., 3] = np.clip(t, 0, 1) * shown, np.clip(gap / np.maximum(t, EPS), 0, 1) * shown
    return raw, pack


def params(mode=FILL, mix=100., level=1, picture=None, bypass_gate=0):
    return dict(mode=float(mode), mix_pct=float(mix), level=float(level), src_mix=float(picture is not None), bypass_gate=float(bypass_gate))
