"""stylus cell adapter: tests/modules/stylus/stylus_mirror.py unmodified for the two picture stages of f_stylus.  Not the Max patch.

Top: the picture with the two circles.  Bottom: the wave each circle reads, one cycle, left bright and right dim.  The page is silent.
"""
import numpy as np

import stylus_mirror as m
import plot

TOP = 176
LEFT, RIGHT = (.96, .97, .99), (.24, .6, .58)


def init(ctx):
    return None


def _picture(ctx):
    a = (ctx.n - TOP) // 2
    return np.ascontiguousarray(ctx.src[a:a + TOP])


def render(st, ctx):
    p, n = ctx.params, ctx.n
    pic = _picture(ctx)
    where = dict(cx=p["center_x"], cy=p["center_y"], radius=p["radius"], width=p["width"])
    img = np.full((n, n, 3), plot.BACK)
    img[:TOP] = m.show(pic, **where)[..., :3]
    rows = m.ring(pic, **where)[:, :, 0]
    low = img[TOP + 4:n - 4, 8:n - 8]
    low[:] = .11
    w = low.shape[1]
    for row, color in ((1, RIGHT), (0, LEFT)):
        x = rows[row] - rows[row].mean()
        plot.curve(low, np.interp(np.arange(w) * m.PTS / w, np.arange(m.PTS), x), color, lo=-.75, hi=.75)
    return plot.finish(img)


def info(st, ctx):
    p = ctx.params
    x = m.ring(_picture(ctx), p["center_x"], p["center_y"], p["radius"], p["width"])[:, :, 0]
    return "swing %.2f left, %.2f right" % tuple(np.ptp(x, axis=1))
