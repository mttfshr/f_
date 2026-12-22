"""
jam_mirror.py -- NumPy mirror of f_jam's picture chain (.specify/stable/f_jam/plan.md): the capture of the drawn discs, the jump
flood that fills the gaps, the three outlets, and the density stages.  Physics is not mirrored (jit.phys does it).

State texture, capture to comp: R, G = disc center (0..1, y down), B = radius in frame heights (0 = no disc yet), A = shade.
"""
import math

import numpy as np

from gpu_sim import F32, grid

DENS = 128          # the density stages run on DENS x DENS texels, whatever the frame shape
BLUR_R = 48         # blur reach in texels: 3 sigma at the top of Spread on the short side
SPREAD_MAX = 0.12


def capture(discs, h, w):
    """discs: (n, 4) center x, center y, radius, shade.  A pixel whose center is inside a disc takes that disc, later discs on top.
    The real draw is a many-sided polygon, so it may miss pixels on the rim; the flood fills those like any gap."""
    out = np.zeros((h, w, 4), F32)
    asp = w / h
    nx, ny, _, _ = grid(h, w)
    for d in np.asarray(discs, F32):
        cx, cy, r = d[:3]
        x0, x1 = max(0, int((cx - r / asp) * w) - 1), min(w, int((cx + r / asp) * w) + 2)
        y0, y1 = max(0, int((cy - r) * h) - 1), min(h, int((cy + r) * h) + 2)
        if x0 >= x1 or y0 >= y1:
            continue
        s = np.s_[y0:y1, x0:x1]
        inside = np.hypot((nx[s] - cx) * asp, ny[s] - cy) < r
        out[s][inside] = d
    return out


def edge_dist(state, nx, ny, asp):
    """Distance from the pixel to the edge of the disc in `state`, in frame heights, negative inside; huge where there is none."""
    d = np.hypot((nx - state[..., 0]) * F32(asp), ny - state[..., 1]) - state[..., 2]
    return np.where(state[..., 2] > 0, d, F32(1e6))


JUMPS = [2 ** i for i in range(10, -1, -1)] + [1]     # the module's passes, the same at any size: halving, then one more at 1.  Enough for a half-size grid of 2048


def flood_steps(h, w):
    """The passes that can do anything on an h x w grid: a longer jump only reads outside the frame."""
    return [j for j in JUMPS if j < max(h, w)]


def flood_pass(state, step):
    """One jump: keep the nearest-edged disc among this pixel and its eight neighbors `step` pixels away.  Reads outside the frame are ignored."""
    h, w = state.shape[:2]
    nx, ny, _, _ = grid(h, w)
    asp = w / h
    best, bd = state.copy(), edge_dist(state, nx, ny, asp)
    for oy in (-step, 0, step):
        for ox in (-step, 0, step):
            if ox == 0 and oy == 0:
                continue
            cand = np.zeros_like(state)
            ys, xs = slice(max(0, -oy), min(h, h - oy)), slice(max(0, -ox), min(w, w - ox))
            if ys.start >= ys.stop or xs.start >= xs.stop:
                continue
            cand[ys, xs] = state[ys.start + oy:ys.stop + oy, xs.start + ox:xs.stop + ox]
            d = edge_dist(cand, nx, ny, asp)
            t = d < bd
            best[t], bd = cand[t], np.where(t, d, bd)
    return best


def flood(state, steps=None):
    for s in steps or flood_steps(*state.shape[:2]):
        state = flood_pass(state, s)
    return state


def half(state):
    """The capture at half size: one of the four full-size texels under each half-size texel (read a quarter texel up and left of its center)."""
    h, w = state.shape[0] // 2, state.shape[1] // 2
    return state[np.ix_(((np.arange(h) + 0.25) / h * state.shape[0]).astype(int), ((np.arange(w) + 0.25) / w * state.shape[1]).astype(int))]


def join(cap, low):
    """Full-size state: the capture inside discs; elsewhere, of the four nearest texels of the half-size flood, the disc whose edge is
    nearest to this pixel."""
    h, w = cap.shape[:2]
    lh, lw = low.shape[:2]
    nx, ny, _, _ = grid(h, w)
    x0, y0 = np.floor(nx * lw - 0.5).astype(int), np.floor(ny * lh - 0.5).astype(int)
    best, bd = np.zeros_like(cap), np.full((h, w), 2e6)
    for j in (0, 1):
        for i in (0, 1):
            c = low[np.clip(y0 + j, 0, lh - 1), np.clip(x0 + i, 0, lw - 1)]
            d = edge_dist(c, nx, ny, w / h)
            t = d < bd
            best[t], bd = c[t], np.where(t, d, bd)
    return np.where(cap[..., 2:3] > 0, cap, best)


def solve(cap):
    """The chain: half size, flood, join."""
    return join(cap, flood(half(cap)))


def comp(state, shade=1.0, bypass=0.0):
    """Outlet 0: discs over black, one-pixel soft edge.  Outlet 1: the center map.  `state` is join()'s (one codebox does both)."""
    h, w = state.shape[:2]
    nx, ny, _, _ = grid(h, w)
    cover = np.clip(0.5 - edge_dist(state, nx, ny, w / h) * h, 0, 1)
    v = cover * (1.0 + shade * (0.65 * state[..., 3] - 0.65)) * (1 - bypass)
    pic = np.stack([v, v, v, np.ones_like(v)], -1).astype(F32)
    m = state.copy() * F32(1 - bypass)
    m[..., 3] = 1
    return pic, m


def cov(state):
    """Covered share of each density texel, from 4 x 4 point reads of the center map."""
    h, w = state.shape[:2]
    acc = np.zeros((DENS, DENS), F32)
    c = np.arange(DENS)
    for j in range(4):
        for i in range(4):
            u, v = (c + (i + 0.5) / 4) / DENS, (c + (j + 0.5) / 4) / DENS
            s = state[np.ix_((v * h).astype(int), (u * w).astype(int))]
            uu, vv = np.meshgrid(u.astype(F32), v.astype(F32))
            acc += edge_dist(s, uu, vv, w / h) < 0
    return acc / 16


def blur(a, spread, asp, axis):
    """Gaussian along one axis; reads past the frame reflect, so a wall does not darken what leans on it and the average is kept.
    spread is sigma as a share of the frame's shorter side."""
    sig = spread * min(asp, 1) * DENS / (asp if axis == 1 else 1)
    k = np.arange(-BLUR_R, BLUR_R + 1)
    g = np.exp(-0.5 * (k / sig) ** 2)
    g /= g.sum()
    i = np.arange(DENS)[:, None] + k
    i = np.where(i < 0, -1 - i, i)
    i = np.where(i >= DENS, 2 * DENS - 1 - i, i)
    b = np.moveaxis(a, axis, 0)
    return np.moveaxis(np.einsum("k,ik...->i...", g, b[i]), 0, axis).astype(F32)


def density(state, spread, h=None, w=None, bypass=0.0):
    """Outlet 2, at h x w (default: the density grid): the blurred covered share, blended up from four texels."""
    asp = state.shape[1] / state.shape[0]
    a = blur(blur(cov(state), spread, asp, 1), spread, asp, 0)
    if h:
        nx, ny, _, _ = grid(h, w)
        x, y = np.clip(nx * DENS - 0.5, 0, DENS - 1), np.clip(ny * DENS - 0.5, 0, DENS - 1)
        x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
        x1, y1 = np.minimum(x0 + 1, DENS - 1), np.minimum(y0 + 1, DENS - 1)
        tx, ty = x - x0, y - y0
        a = (a[y0, x0] * (1 - tx) + a[y0, x1] * tx) * (1 - ty) + (a[y1, x0] * (1 - tx) + a[y1, x1] * tx) * ty
    return a * (1 - bypass)
