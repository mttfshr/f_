"""vf_vorticity cell adapter: calls tests/modules/vf_vorticity/vf_vorticity_mirror.py unmodified. Not the Max patch."""
import numpy as np
import vf_vorticity_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.vf_vorticity(ctx.src, float(p["confinement"]), step_mode=3, step_n=float(p["step_n"]))
    if p["view"] == "force only":
        out = out.copy()
        out[..., :2] = np.clip(out[..., :2] - ctx.src[..., :2] + 0.5, 0.0, 1.0)
    elif p["view"] == "input":
        out = ctx.src
    return ctx.viz.vec_to_rgb(out)
