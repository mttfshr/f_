"""timemap cell adapter: drives tests/modules/timemap/timemap_mirror.py unmodified. Not the Max patch.
The delay map is built here (the module takes it from inlet 1)."""
import numpy as np
import timemap_mirror as m


def init(ctx):
    return m.Ring()


def step(ring, ctx):
    ring.push(np.asarray(ctx.src, np.float32))
    return ring


def render(ring, ctx):
    c = (np.arange(ctx.n, dtype=np.float32) + 0.5) / ctx.n
    x, y = np.meshgrid(c, c)
    kind = ctx.params["map"]
    if kind == "radial":
        mp = np.clip(2.0 * np.hypot(x - 0.5, y - 0.5), 0, 1)
    else:
        mp = x if kind == "left to right" else y
    out = m.read(ring, mp, float(ctx.params["depth"]), float(ctx.params["offset"]), ctx.params["interp"] == "on")
    return ctx.viz.tex_to_rgb(out.astype(np.float32))
