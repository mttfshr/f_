"""tf_author_mirror.py -- NumPy mirror of f_tf_author (src/f_tf_author/codebox_author.gen), float32, no atan2, sampling through
gpu_sim. `mut` switches in a deliberate mistake for the mutation tests."""
import numpy as np

import gpu_sim as g

F = np.float32
EPS = F(1e-6)
OFF, LOOP, DELTA, WHORL, CROSS = range(5)
TURN = {OFF: 0., LOOP: .5, DELTA: -.5, WHORL: 1., CROSS: -1.}
DEFAULT = ((LOOP, .5, .35), (DELTA, .5, .7), (OFF, .25, .5), (OFF, .75, .5))


def author(h, w, points=DEFAULT, angle=0., stretch=1., core=.04, mask=None, bypass_gate=0, mut=None):
    """points: (type, x, y), 0 to 1 from the top left. mask: a texture, or None for nothing patched. -> (raw, packed)"""
    nx, ny, _, _ = g.grid(h, w)
    asp = F(1) if mut == "aspect" else F(w) / F(h)
    soft = max(F(core), F(.5) / F(h))
    a = F(2 * np.pi) * F(angle) / F(180)
    m = np.full((h, w), np.complex64(np.cos(a) + 1j * np.sin(a)))
    coh = np.full((h, w), np.clip(F(stretch), F(0), F(1)))
    for kind, px, py in points:
        if kind == OFF:
            continue
        dx, dy = (nx - F(px)) * asp, ny - F(py)
        r = np.maximum(np.sqrt(dx * dx + dy * dy), EPS)
        u = (dx / r + 1j * (dy / r)).astype(np.complex64)
        if kind in (WHORL, CROSS):
            u = u * u
        if kind in (DELTA, CROSS) and mut != "conj":
            u = np.conj(u)
        m = m * u
        rr = dx * dx + dy * dy
        coh = coh * rr / (rr + soft * soft)
    amount = np.ones((h, w), F)
    if mask is not None:
        c = g.sample(mask, nx, ny, oob="clamp")
        amount = np.clip(c[..., 0] * F(.299) + c[..., 1] * F(.587) + c[..., 2] * F(.114), 0, 1)
    amount = amount * F(0 if bypass_gate >= .5 else 1)
    shown = (amount >= EPS).astype(F)
    has = shown * (coh >= EPS)
    s = F(-1) if mut == "across" else F(1)
    mx, my = m.real * s, m.imag * s
    raw, pack = g.texture(h, w), g.texture(h, w)
    raw[..., 0], raw[..., 1] = F(.5) * amount * (1 - coh * mx), F(.5) - F(.25) * amount * coh * my
    raw[..., 2], raw[..., 3] = F(.5) * amount * (1 + coh * mx), 1
    pack[..., 0], pack[..., 1] = F(.5) - F(.5) * mx * has, F(.5) - F(.5) * my * has
    pack[..., 2], pack[..., 3] = amount, coh * shown
    return raw, pack


def params(h, w, points=DEFAULT, angle=0., stretch=1., core=.04, mask=None, bypass_gate=0):
    """The same settings as codebox Params, every one named (the bench keeps values between jobs)."""
    p = dict(angle=angle, stretch=stretch, core=core, src_mask=float(mask is not None), bypass_gate=float(bypass_gate),
             width=float(w), height=float(h))
    for n, (kind, x, y) in zip("abcd", points):
        p.update({f"type_{n}": float(kind), f"x_{n}": x, f"y_{n}": y})
    return p


def decode(raw):
    return raw[..., 0], (raw[..., 1] - F(.5)) * 2, raw[..., 2]


def marks(raw):
    """From the raw tensor by eigenvectors: angle marks lie at (degrees, 0 to 180, clockwise), trace, coherence."""
    xx, xy, yy = (np.asarray(c, float) for c in decode(raw))
    lam, vec = np.linalg.eigh(np.stack([np.stack([xx, xy], -1), np.stack([xy, yy], -1)], -2))
    v = vec[..., :, 0]                                   # smallest eigenvalue: along the marks
    tr = xx + yy
    return np.degrees(np.arctan2(v[..., 1], v[..., 0])) % 180, tr, (lam[..., 1] - lam[..., 0]) / np.maximum(tr, 1e-12)
