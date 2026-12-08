"""stipple cell adapter: calls tests/modules/stipple/stipple_mirror.py unmodified. Not the Max patch."""
import numpy as np
import stipple_mirror as m

VIEWS = ["composite", "stipple mask", "displaced"]


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    generate = p["mode"] == "generator"
    src = np.zeros_like(ctx.src) if generate else ctx.src
    out = m.stipple(src, coarseness=float(p["coarseness"]), anisotropy=float(p["anisotropy"]),
                    angle=float(p["angle"]), threshold=float(p["threshold"]), softness=float(p["softness"]),
                    colorize=float(p["colorize"]), src_mode=0.0 if generate else 1.0)
    return ctx.viz.tex_to_rgb(out[VIEWS.index(p["view"])])
