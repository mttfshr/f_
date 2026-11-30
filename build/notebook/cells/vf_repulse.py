"""vf_repulse cell adapter: steps tests/modules/vf_repulse/vf_repulse_mirror.py unmodified.
Stateless processor: repulse() maps each source frame straight to an f_vecfield texture.
Display is vec_to_rgb (hue = direction, value = magnitude); `disp` scales the arrow display only.
"""
import numpy as np

import vf_repulse_mirror as m


def _args(ctx):
    p = ctx.params
    choices = ["cancel", "max", "abs add", "turbulent"]
    return dict(gain=float(p["gain"]), reach=float(p["reach"]),
                threshold=float(p["threshold"]),
                mode=float(choices.index(str(p["mode"]))))


def init(ctx):
    return None


def render(state, ctx):
    field = m.repulse(ctx.src, **_args(ctx))
    if ctx.params["view"] == "vec":
        return ctx.viz.vec_to_rgb(field, float(ctx.params["disp"]))
    mag = np.sqrt((field[..., 0] - 0.5) ** 2 + (field[..., 1] - 0.5) ** 2) * 2.0
    return ctx.viz.scalar_to_rgb(mag.astype(np.float32), 0.0, 1.0)
