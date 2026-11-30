"""tf_aniso_blur cell adapter: steps tests/modules/tf_aniso_blur/tf_aniso_blur_mirror.py
unmodified (f_tf_aniso_blur). Not the Max patch.

The first input is a tensor (f_tf_tensormap outlet 0, built by the runtime's `tensor` sources);
the second drives with a separate kernel field; if you unselect the second input the module uses ctx.src as
its own structure source (the mirror takes two textures).
"""
import numpy as np
import tf_aniso_blur_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    tensor = ctx.src
    src = ctx.src2 if ctx.src2 is not None else ctx.src
    s_dec = float(ctx.params["s_dec"])
    out = m.aniso_pass(
        tensor,
        src,
        s_scale=float(ctx.params["s_scale"]),
        length=float(ctx.params["length"]),
        w_gate=float(ctx.params["w_gate"]),
        floor=float(ctx.params["floor"]),
        s_dec=float(ctx.params["s_dec"]),
        width=np.float32(ctx.n),
        height=np.float32(ctx.n),
    )
    view = ctx.params["view"]
    if view == "plain":
        out = m.iso_reference(src, float(ctx.params["length"]),
                              width=np.float32(ctx.n), height=np.float32(ctx.n))
    return ctx.viz.tex_to_rgb(out)
