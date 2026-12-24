"""lfo cell adapter: tests/modules/f_lfo/lfo_mirror.py unmodified (f_lfo).  Not the Max patch.

Top to bottom: the value as the gray texture of outlet 0; the module's display, one period with a marker; the value over the last four seconds.
"""
import numpy as np

import lfo_mirror as m
import plot

LINE, TRACE, MARK = (.55, .58, .68), (.24, .78, .74), (.96, .6, .2)


def init(ctx):
    e = m.Engine(ctx.seed)
    e.set("freq_range", 1)
    e.set("ripple_rate", ctx.fixed["ripple_rate"])
    return {"lfo": e, "past": []}


def step(st, ctx):
    e, p = st["lfo"], ctx.params
    for k in ("freq", "pw", "steps", "curve", "shape", "ripple", "depth"):
        e.set(k, p[k])
    e.set("waveform", m.SHAPES.index(p["waveform"]))
    if ctx.event == "restart":
        e.restart()
    st["past"] = (st["past"] + [e.tick(1000 / 60 if ctx.t else 0)])[-(ctx.n - 16):]
    return st


def render(st, ctx):
    n, e = ctx.n, st["lfo"]
    img = np.full((n, n, 3), plot.BACK)
    now, w, a, b = st["past"][-1], n - 16, int(n * .2), int(n * .6)
    img[8:a - 6, 8:8 + w] = now
    top, low = img[a:b - 6, 8:8 + w], img[b:n - 8, 8:8 + w]
    top[:], low[:] = .11, .11
    plot.curve(top, np.interp(np.linspace(0, 1, w), np.linspace(0, 1, m.NPTS), e.curve()), LINE)
    plot.dot(top, e.where() * (w - 1), (top.shape[0] - 5) * (1 - now) + 2, 4, MARK)
    plot.curve(low, st["past"], TRACE)
    return plot.finish(img)


def info(st, ctx):
    return "value %.3f" % st["past"][-1] if st["past"] else ""
