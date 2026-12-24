"""util_profile cell adapter: tests/modules/f_util_profile/profile_mirror.py unmodified (f_util_profile).  Not the Max patch.

The picture, with the row profile to its right and the column profile below, each as a gray strip (the texture the module sends) and a curve.
The dots are where a consumer with `freq` bands would read it.  The module itself draws nothing.
"""
import numpy as np

import plot
import profile_mirror as m

LINE, DOT = (.24, .78, .74), (.96, .6, .2)


def init(ctx):
    return {}


def side(p, long, wide, bands):
    """One profile left to right: the strip along the top, the curve under it, brighter further from the strip"""
    img = np.full((wide, long, 3), .11)
    v = m.read(p, (np.arange(long) + .5) / long)
    img[:10] = v[None, :, None]
    graph = img[12:]
    plot.curve(graph, v, LINE, 1, 0)
    at = (np.arange(bands) + .5) / bands
    for x, y in zip(at * long - .5, m.read(p, at)):
        plot.dot(graph, x, (graph.shape[0] - 5) * y + 2, 2, DOT)
    return img


def render(st, ctx):
    n, p = ctx.n, ctx.params
    size, gap = int(n * .7), 4
    wide, tex, bands = n - size - gap, np.clip(ctx.src, 0, 1), int(p["freq"] + .5)
    rows, cols = (m.profile(m.lines(tex, a, p[k + "_op"]), p["res_" + k + "s"]) for a, k in ((0, "row"), (1, "col")))
    img = np.full((n, n, 3), plot.BACK)
    i = ((np.arange(size) + .5) * n / size).astype(int)
    img[:size, :size] = tex[i][:, i, :3]
    img[size + gap:, :size] = side(cols, size, wide, bands)
    img[:size, size + gap:] = side(rows, size, wide, bands).transpose(1, 0, 2)
    return plot.finish(img)


def info(st, ctx):
    return ""
