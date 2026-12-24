"""
branch_mirror.py -- NumPy mirror of f_branch's picture stages (.specify/stable/f_branch/plan.md): the codeboxes that read the two captures.
The mesh as the GPU draws it, and which piece a pixel belongs to, are f_crack's (crack_mirror.py): both modules draw with f_lines.js.
error() judges a picture against the nearest piece, every piece tried.
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "crack"))
from crack_mirror import H, capture, glow, nearest  # noqa: E402,F401

TIP_R = 9.


def _read(cap):
    """is a piece there, its direction, pixels past its edge, and its two brightnesses: its own, and how new it is"""
    there, dx, dy, past, _ = nearest(cap)
    whole = np.floor(cap * np.float32(256))
    return there, dx, dy, past, whole[..., 1] / 200, whole[..., 3] / 200


def _line(past, own, new, dx, dy, w, h, reach, gain):
    return np.clip(.5 - past, 0, 1) * own


def _tips(past, own, new, dx, dy, w, h, reach, gain):
    r = TIP_R * h / H
    q = np.clip(-past / r, 0, 1)                    # 1 at the tip, 0 at the dot's edge
    return q * q * (3 - 2 * q) * own


def _flash(past, own, new, dx, dy, w, h, reach, gain):
    return glow(past, reach, h) * new


def _flow(past, own, new, dx, dy, w, h, reach, gain):
    L, near = np.maximum(np.hypot(dx, dy), 1e-4), glow(past, reach, h)
    v = np.stack([dx / L * min(w, h) / w * near, dy / L * min(w, h) / h * near], -1) * gain
    return v / np.maximum(1, np.hypot(v[..., :1], v[..., 1:]))


STAGES = dict(line=_line, tips=_tips, flash=_flash, flow=_flow)


def stage(name, cap, reach=20., gain=1.):
    """codebox_<name>: h x w, or h x w x 2 for the flow, decoded: x right, y down, no longer than 1, pointing from the root outward"""
    h, w = cap.shape[:2]
    there, dx, dy, past, own, new = _read(cap)
    out = STAGES[name](past, own, new, dx, dy, w, h, reach, gain)
    return np.where(there[..., None] if out.ndim == 3 else there, out, 0)


def error(name, S, w, h, y, x, got, reach=20., gain=1.):
    """How far `got` is, at pixels y, x, from what the nearest piece gives.  Radii are packed to 1/8 pixel and pieces share ends, so any
    piece within 1/8 pixel of the nearest counts and the closest answer is taken."""
    s = h / H
    best, answers = np.full(len(x), 1e9), []
    for x0, y0, x1, y1, r0, r1, own, new in S.astype(float) * [s, s, s, s, s, s, 1, 1]:
        dx, dy = x1 - x0, y1 - y0
        t = np.clip(((x + .5 - x0) * dx + (y + .5 - y0) * dy) / max(dx * dx + dy * dy, 1e-6), 0, 1)
        past = np.hypot(x + .5 - x0 - t * dx, y + .5 - y0 - t * dy) - (r0 + (r1 - r0) * t)
        e = np.abs(STAGES[name](past, own, new, np.full(len(x), dx), np.full(len(x), dy), w, h, reach, gain) - got)
        answers.append((past, e.max(-1) if e.ndim == 2 else e))
        best = np.minimum(best, past)
    out = np.full(len(x), 1e9)
    for past, e in answers:
        out = np.where(past <= best + .125, np.minimum(out, e), out)
    return out


def whiskers(v):
    """Share of the flow's pixels (h x w x 2, decoded) that point more than 17 degrees away from both neighbors, across or down.  Round ends that take turns
    at a joint make lines one pixel wide; a clean border between two pieces makes few."""
    L = np.hypot(v[..., 0], v[..., 1])
    d = v / np.maximum(L, 1e-9)[..., None]
    on = L > .1

    def lone(ax):
        other = [on & np.roll(on, k, ax) & ((d * np.roll(d, k, ax)).sum(-1) < .956) for k in (1, -1)]
        return other[0] & other[1]
    return (lone(0) | lone(1)).sum() / max(1, on.sum())


ROWS, TAPS, LUMA = 90, 8, np.array([.299, .587, .114])


def columns(h, w):
    """How wide the grid is that the script reads: 90 times the frame's shape"""
    return int(ROWS * w / h + .5)


def pic(im):
    """codebox_pic: the picture (h x w x 4) as brightness on a grid 90 high"""
    h, w = im.shape[:2]
    gw = columns(h, w)

    def at(cells, n):
        c = (np.arange(cells) + .5) / cells
        return np.floor((c[:, None] + ((np.arange(TAPS) + .47) / TAPS - .5) / cells) * n).astype(int).ravel()
    L = im[..., :3].astype(float) @ LUMA
    return L[np.ix_(at(ROWS, h), at(gw, w))].reshape(ROWS, TAPS, gw, TAPS).mean((1, 3))
