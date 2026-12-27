"""mobius cell adapter: steps tests/modules/mobius/mobius_mirror.py unmodified.

f_mobius is a single-pass texture transform of the input image around a center point:
rotate (0-1 = one full revolution) and logarithmic zoom (0.5 = identity), taken to a 1/z
inversion by `invert`, along the path `inv_path` names. Display is the transformed texture itself; the rings input
shows both the color mapping and the geometry of the warp. Stateless.
"""
import numpy as np

import mobius_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    out = m.mobius(
        ctx.src,
        cx=float(ctx.params["cx"]),
        cy=float(ctx.params["cy"]),
        rotate=float(ctx.params["rotate"]),
        zoom=float(ctx.params["zoom"]),
        invert=float(ctx.params["invert"]),
        inv_path=float(ctx.params["inv_path"]),
    )
    return ctx.viz.tex_to_rgb(out)
