"""firefly cell adapter: tests/modules/f_firefly/firefly_mirror.py unmodified (f_firefly's rule).  Not the Max patch.

Top: the ring, as the panel shows it.  Bottom: who fired over the last four seconds, clock 1 at the top, so groups show as columns.
"""
import math

import numpy as np

import firefly_mirror as m
import plot

DT = 1 / 60
OFF, ON, RING = (.2, .36, .36), (.96, .97, .99), (.26, .74, .72)
PAST = 240                              # frames of the raster


def init(ctx):
    n = int(ctx.params["clocks"])
    rng = np.random.default_rng(ctx.seed)
    return {"rng": rng, "p": list(rng.random(n)), "debt": [0.0] * n, "flash": np.zeros(n), "past": np.zeros((16, PAST)), "count": 0}


def step(st, ctx):
    q, rng = ctx.params, st["rng"]
    n = int(q["clocks"])
    if n != len(st["p"]):                                       # added clocks start at random places, the others keep theirs
        st["p"] = (st["p"] + list(rng.random(16)))[:n]
        st["debt"] = (st["debt"] + [0.0] * 16)[:n]
        st["flash"] = np.resize(st["flash"], n) * 0
    if ctx.event == "scatter":
        st["p"], st["debt"] = list(rng.random(n)), [0.0] * n
    beat = q["beat"] == "once a second" and ctx.t % 60 == 0
    kick = 0.1 if beat or ctx.event == "nudge" else 0.0
    freq = [q["rate"] * math.exp(.5 * q["spread"] * (-1 + 2 * m.ORDERS[n][i] / (n - 1))) for i in range(n)]
    fired = set()
    m.step(st["p"], st["debt"], freq, DT, kick, q["coupling"], q["balance"], fired)
    st["flash"] *= math.exp(-DT / .12)
    st["past"] = np.roll(st["past"], -1, 1)
    st["past"][:, -1] = 0
    for i in fired:
        st["flash"][i] = 1
        st["past"][i, -1] = 1
    st["count"] = len(fired) or st["count"]
    return st


def render(st, ctx):
    size, n = ctx.n, len(st["p"])
    img = np.full((size, size, 3), plot.BACK)
    cx, cy, r = size / 2, size * .3, size * .23
    for i in range(n):
        a = 2 * math.pi * i / n - math.pi / 2
        x, y = cx + r * math.cos(a), cy + r * math.sin(a)
        fill, lit = min(max(st["p"][i], 0), 1), st["flash"][i]
        col = np.array(OFF) + (np.array(RING) - OFF) * fill
        plot.dot(img, x, y, size * .26 / n + 2 + 4 * lit, col + (np.array(ON) - col) * lit)
    top, h = int(size * .62), int(size * .36)
    rows = h // n
    img[top:top + rows * n, 8:size - 8] = .11
    show = st["past"][:n, -(size - 16):]
    block = np.repeat(show, rows, 0)
    block[rows - 1::rows] = 0
    plot.paint(img[top:top + rows * n, size - 8 - show.shape[1]:size - 8], block, RING)
    return plot.finish(img)


def info(st, ctx):
    return "last group: %d of %d" % (st["count"], len(st["p"]))
