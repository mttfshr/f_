"""tf_tensormap cell adapter: calls tests/modules/tf_tensormap/tf_tensormap_mirror.py unmodified.

Not the Max patch. Stage A (Sobel of Rec.601 luma) -> two box-smooth passes (stage B) ->
stage C (trace, closed-form eigen, packed/raw encodings). Output is an f_tensor texture,
shown with the shared tensor_to_rgb helper.
"""
import numpy as np
import tf_tensormap_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    src = np.asarray(ctx.src, dtype=np.float32)
    j = m.stage_a(src)
    r = int(round(float(ctx.params["radius"])))
    if r > 0:
        j = m.stage_b(j, r, 0, r_max=m.R_MAX)
        j = m.stage_b(j, r, 1, r_max=m.R_MAX)
    o0, o1 = m.stage_c(j, strength=float(ctx.params["strength"]),
                       eps=m.EPS_TRACE, flip_jxy=False)
    return ctx.viz.tensor_to_rgb(o1, packed=True)
