"""convolve cell adapter: calls tests/modules/convolve/convolve_mirror.py unmodified (f_convolve). Not the Max patch.

The grid is the cell's own size (the module's is 256). The impulse responses are made here: they are inputs, not
module math.
"""
import numpy as np

import convolve_mirror as m


def init(ctx):
    return None


def _ir(name, n, width):
    c = (np.arange(n, dtype=np.float32) + 0.5) / n - 0.5
    x, y = np.meshgrid(c, c)
    r = np.sqrt(x * x + y * y)
    if name == "ring":
        a = np.exp(-(((r - width) / 0.008) ** 2))
    elif name == "disc":
        a = np.clip((width - r) * n + 0.5, 0, 1)
    elif name == "square":
        a = np.clip((width - np.maximum(np.abs(x), np.abs(y))) * n + 0.5, 0, 1)
    else:  # star: four thin fading rays
        a = sum(np.exp(-((p / 0.006) ** 2)) * np.exp(-np.abs(q) / width)
                for p, q in ((x, y), (y, x)))
    return a.astype(np.float32)


def render(state, ctx):
    p = ctx.params
    out = m.convolve(ctx.src, _ir(p["shape"], ctx.n, float(p["size"])), g=ctx.n, edge=p["edge"],
                     gain=float(p["gain"]), mix_pct=float(p["mix"]))
    return ctx.viz.tex_to_rgb(out)
