"""tf_strain_mirror.py -- NumPy mirror of f_tf_strain's four codeboxes (src/f_tf_strain/codebox_{a,bh,bv,c}.gen), float32,
pass for pass, sampling through gpu_sim. `mut` switches in a deliberate mistake for the mutation tests."""
import numpy as np

import gpu_sim as g

F = np.float32
EPS = F(1e-6)


def _step(edge, x):
    return np.where(np.asarray(x) >= edge, F(1), F(0))


def vecfield(u, v):
    """Encode signed components as an f_vecfield."""
    u, v = np.broadcast_arrays(np.asarray(u, F), np.asarray(v, F))
    t = g.texture(*u.shape)
    t[..., 0], t[..., 1], t[..., 2], t[..., 3] = u * F(.5) + F(.5), v * F(.5) + F(.5), .5, 1
    return t


def stage_a(tex, size=.008, src_vecfield=1, mut=None):
    h, w = tex.shape[:2]
    nx, ny, _, _ = g.grid(h, w)
    asp, hx, hy = F(w) / F(h), F(.5) / F(w), F(.5) / F(h)
    reach = max(F(size), F(1) / F(h))
    xl, xr = np.maximum(nx - reach / asp, hx), np.minimum(nx + reach / asp, F(1) - hx)
    yt, yb = np.maximum(ny - reach, hy), np.minimum(ny + reach, F(1) - hy)
    wide, tall = (xr - xl) * asp, yb - yt
    if mut == "edge":                                   # divide by the distance asked for, not the one used
        wide = tall = F(2) * reach
    kx = F(1) if mut == "aspect" else asp            # x is a fraction of the width (f_vecfield_type.md)
    at = lambda x, y, c: (g.sample(tex, x, y, oob="clamp")[..., c] - F(.5)) * F(2)
    uxd, uyd = kx * (at(xr, ny, 0) - at(xl, ny, 0)) / wide, kx * (at(nx, yb, 0) - at(nx, yt, 0)) / tall
    vxd, vyd = (at(xr, ny, 1) - at(xl, ny, 1)) / wide, (at(nx, yb, 1) - at(nx, yt, 1)) / tall
    live = _step(F(.5), src_vecfield) * _step(np.abs(g.nearest(tex, nx, ny)[..., 2] - F(.5)), F(.25))
    hs, hd, sxy = (uxd + vyd) * F(.5), (uxd - vyd) * F(.5), (uyd + vxd) * F(.5)
    st = np.abs(hs) + np.sqrt(hd * hd + sxy * sxy)
    if mut == "sign":
        sxy = -sxy
    o1, o2 = g.texture(h, w), g.texture(h, w)
    o1[..., 0], o1[..., 1], o1[..., 2], o1[..., 3] = (st - hd) * F(.5) * live, sxy * F(-.5) * live, (st + hd) * F(.5) * live, 1
    o2[..., 0], o2[..., 1], o2[..., 3] = (uxd + vyd) * live, (vxd - uyd) * live, 1
    return o1, o2


def stage_b(tex, average, ax):
    """ax 0 = across (codebox_bh), 1 = down (codebox_bv)."""
    h, w = tex.shape[:2]
    nx, ny, _, _ = g.grid(h, w)
    gap = F(average) / F(8) * (F(h) / F(w) if ax == 0 else F(1))
    rim = F(.5) / F(w if ax == 0 else h)
    acc = np.zeros((h, w, 3), F)
    for i in range(-8, 9):
        c = np.clip((nx if ax == 0 else ny) + F(i) * gap, rim, F(1) - rim)
        acc += F(9 - abs(i)) * g.sample(tex, c if ax == 0 else nx, ny if ax == 0 else c, oob="clamp")[..., :3]
    out = g.texture(h, w)
    out[..., :3], out[..., 3] = acc / F(81), 1
    return out


def stage_c(ten, flow, gain=.2, floor_amt=.1, axis=0, bypass_gate=0):
    h, w = ten.shape[:2]
    xx, xy, yy = (ten[..., i] for i in range(3))
    amount = F(max(gain, 0))
    low = F(max(floor_amt, 1e-6))
    shown = np.clip(((xx + yy) * amount - low) / low, 0, 1) if floor_amt >= 1e-6 else F(1)
    on = F(1 - bypass_gate)
    shown = shown * amount * on
    if axis >= .5:
        xx, xy, yy = yy, -xy, xx
    jxx, jxy, jyy = xx * shown, xy * shown, yy * shown
    tr, df = jxx + jyy, jxx - jyy
    root = np.sqrt(df * df + F(4) * jxy * jxy)
    ht = _step(EPS, tr)
    ha = ht * _step(EPS, root)
    sr = np.maximum(root, EPS)
    outs = [g.texture(h, w) for _ in range(4)]
    a, b, c, d = outs
    a[..., 0], a[..., 1], a[..., 2], a[..., 3] = jxx, jxy * F(.5) + F(.5), jyy, 1
    b[..., 0], b[..., 1] = df / sr * ha * F(.5) + F(.5), F(2) * jxy / sr * ha * F(.5) + F(.5)
    b[..., 2], b[..., 3] = np.clip(tr, 0, 1) * ht, np.clip(root / np.maximum(tr, EPS), 0, 1) * ht
    for t, i in ((c, 0), (d, 1)):
        t[..., :3] = np.clip(flow[..., i] * amount * on * F(.5) + F(.5), 0, 1)[..., None]
        t[..., 3] = 1
    return outs


def chain(tex, size=.008, average=0., src_vecfield=1, mut=None, **kw):
    t, f = stage_a(tex, size, src_vecfield, mut)
    return stage_c(stage_b(stage_b(t, average, 0), average, 1), f, **kw)


def decode(raw):
    return raw[..., 0], (raw[..., 1] - F(.5)) * 2, raw[..., 2]
