"""
slip_mirror.py -- NumPy mirror of f_slip (.specify/stable/f_slip/plan.md): the lock (what package/javascript/f_slip.js computes, written
from the spike, .specify/stable/f_slip/spike/late_pull.py) and the three picture stages, edge, move and map.

The strip of shifts is 540 rows, in picture widths, 0 = in place, and may pass a whole width: move blends first and wraps after.
"""
import math

import numpy as np

from gpu_sim import F32, grid, nearest

ROWS = 540
RATE_MAX, ROLL_RATE_MAX, ROLL_MAX = 3e-4, .03, .06
LUMA = np.array([.299, .587, .114], F32)
EDGE_TAPS, ROW_TAPS = 16, 32        # across the right eighth and across the whole row
TAP_X, TAP_Y = .47, (.26, .74)      # places inside a tap's cell, chosen so no common picture size puts a tap on a texel border


# ---- the lock ----

def dial(d, k):
    """Detune 0 to 1 -> widths per row, laid out for Grip .5, Damping .5.  k: the frame's length in 1/30 s"""
    rl, h, per = RATE_MAX * k, 2 * .7 * 2.5e-4 * 12 ** .5 * k / (2 * math.pi), k / (ROWS * 30)
    if d <= .15: return rl * d / .15
    if d <= .25: return rl + h * .8 * (d - .15) / .1
    if d <= .55: return rl + h * (.8 + .2 * (d - .25) / .3)
    return rl + math.hypot(h, (.1 * 10 ** ((d - .55) / .25) if d <= .8 else 6 ** ((d - .8) / .2)) * per)


class Lock:
    """As in the spike: rates per frame, places wrapped at every row.  frame() returns the shifts (wrapped) and the roll."""
    def __init__(s, fps): s.k = 30 / fps; s.E = s.v = s.Ev = s.vv = 0.; s.slow = s.slowv = None

    def hit(s, size=1.):
        rl = RATE_MAX * s.k
        s.E += .25 * size; s.v = min(max(s.v - .5 * rl * size, -rl), rl); s.Ev += .12 * size

    def frame(s, edge, low, grip=.5, damping=.5, pull=.3, detune=0., roll=0.):
        k, sin, tau = s.k, math.sin, 2 * math.pi
        b, bot = np.roll(edge, 1).tolist(), float(np.mean(low[-(ROWS // 8):]))
        if s.slow is None: s.slow, s.slowv = float(np.mean(edge)), bot
        wn, z = 2.5e-4 * 12 ** grip * k, float(np.interp(damping, (0, .5, 1), (.1, .7, 1.3)))
        kp, ki, rl, delta = 2 * z * wn, wn * wn, RATE_MAX * k, dial(detune, k)
        E, v, slow, off = s.E, s.v, s.slow, []
        for x in b:
            f = sin(tau * (E + pull * (x - slow))) / tau; slow += (x - slow) * k / 2160
            E += delta - v - kp * f; v = min(max(v + ki * f, -rl), rl); E -= math.floor(E + .5); off.append(-E)
        s.E, s.v, s.slow = E, v, slow
        wv, f = .05 * 6 ** grip * k, sin(tau * (s.Ev + .15 * pull * (bot - s.slowv))) / tau
        s.slowv += (bot - s.slowv) * k / 8
        s.Ev += ROLL_MAX * roll * k - s.vv - 2 * z * wv * f; s.vv = min(max(s.vv + wv * wv * f, -ROLL_RATE_MAX * k), ROLL_RATE_MAX * k)
        s.Ev -= math.floor(s.Ev + .5)
        return np.array(off), -s.Ev


# ---- the picture stages ----

def edge(img):
    """picture -> 540 x 1 x 4: R = brightness of the row's right eighth, G = of the whole row (the lowest eighth pulls on Roll)"""
    out = np.zeros((ROWS, 1, 4), F32)
    v0 = np.arange(ROWS, dtype=F32)[:, None]
    for ch, x0, width, taps in ((0, .875, .125, EDGE_TAPS), (1, 0., 1., ROW_TAPS)):
        u = F32(x0) + (np.arange(taps, dtype=F32) + F32(TAP_X)) * F32(width / taps)
        s = sum(nearest(img, u[None, :], (v0 + F32(ty)) / F32(ROWS))[..., :3] @ LUMA for ty in TAP_Y)
        out[:, 0, ch] = s.mean(1) / 2
    out[..., 3] = 1
    return out


def rowshift(strip, h):
    """The strip at each of h picture rows: two neighbors blended, the ends held."""
    s = np.asarray(strip, F32).reshape(ROWS)
    y = np.clip((np.arange(h, dtype=F32) + F32(.5)) / F32(h) * F32(ROWS) - F32(.5), 0, ROWS - 1)
    i = np.minimum(np.floor(y).astype(int), ROWS - 2); t = y - i.astype(F32)
    return s[i] * (1 - t) + s[i + 1] * t


def move(img, strip, roll):
    """Row y shows picture row y + roll, moved right by its shift; both wrap.  Whole pixels are split off before blending, so no
    shift means an exact copy."""
    h, w = img.shape[:2]
    _, _, cx, cy = grid(h, w)
    dx, dy = -rowshift(strip, h)[:, None] * F32(w), F32(roll) * F32(h)
    ix, iy = np.floor(dx), np.floor(dy)
    fx, fy = (dx - ix)[..., None], F32(dy - iy)
    def at(a, b): return img[((cy + iy + b) % h).astype(int), ((cx + ix + a) % w).astype(int)]
    return ((at(0, 0) * (1 - fx) + at(1, 0) * fx) * (1 - fy) + (at(0, 1) * (1 - fx) + at(1, 1) * fx) * fy).astype(F32)


def shiftmap(strip, h, w):
    """Each row's shift as gray, 0.5 = none, half a width either way."""
    s = rowshift(strip, h)
    g = F32(.5) + s - np.floor(s + F32(.5))
    out = np.ones((h, w, 4), F32); out[..., :3] = g[:, None, None]
    return out
