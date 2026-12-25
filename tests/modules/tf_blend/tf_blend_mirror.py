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


def blend(a, b, h, w, mode=FILL, in1=1., in2=1., master=1., level=1, picture=None, bypass_gate=0, lo=FILL_LO, hi=FILL_HI, mut=None):
    """-> (raw, packed). A negative amount turns that side's lines by 90 degrees; its size scales the strength."""
    ta, za, has_a = side(read(a, h, w))
    tb, zb, has_b = side(read(b, h, w))
    both = np.ones((h, w), bool) if mut == "empty" else has_a & has_b
    ka, kb = F(in1), np.full((h, w), F(in2))
    if picture is not None:
        c = read(picture, h, w)
        kb = kb * np.clip(c[..., 0] * F(.299) + c[..., 1] * F(.587) + c[..., 2] * F(.114), 0, 1)
    la, lb = (1 / (1 + ta), 1 / (1 + tb)) if level else (F(1), F(1))
    t1, z1 = ta * la * abs(ka), za * la * ka
    if mode in (FILL, ADD):
        gb = np.ones((h, w), F)
        if mode == FILL:
            s = np.clip((abs(ka) * np.abs(za) / (1 + ta) - F(lo)) / F(hi - lo), 0, 1)
            gb = np.where(both, 1 - s * s * (3 - 2 * s), 1)
        ga = np.where(both & (mode == FILL), 1 - np.abs(kb) * gb, 1)
        t, z = t1 * ga + tb * lb * np.abs(kb) * gb, z1 * ga + zb * lb * kb * gb
    else:
        sb = zb / np.maximum(tb, EPS)
        new = t1 * sb if mode == DIRECTION else (z1 if mut == "unsigned" else -z1) * sb
        r = np.clip(tb, 0, 1)
        t = np.where(both, t1, t1 + tb * lb * np.abs(kb))
        z = np.where(both, z1 * (1 - np.abs(kb) * r) + new * kb * r, z1 + zb * lb * kb)
    t, z = t * F(master), z * F(master)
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


def params(mode=FILL, in1=1., in2=1., master=1., level=1, picture=None, bypass_gate=0):
    return dict(mode=float(mode), lvl_a=float(in1), lvl_b=float(in2), lvl_out=float(master), level=float(level),
                src_pic=float(picture is not None), bypass_gate=float(bypass_gate))
