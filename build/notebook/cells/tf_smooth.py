"""tf_smooth cell adapter: steps tests/modules/tf_smooth/tf_smooth_mirror.py unmodified.

One-pole temporal smoother over the f_tensor field: T' = T_in + release * (T_prev - T_in),
per channel, no clamping in the feedback path. State is the previous smoothed tensor
(n, n, 4) float32; render is the mirror's tensor texture through ctx.viz.tensor_to_rgb.
"""
import numpy as np
import tf_smooth_mirror as m


def init(ctx):
    return np.zeros((ctx.n, ctx.n, 4), np.float32)


def step(state, ctx):
    t_in = ctx.src.astype(np.float32)
    release = np.float32(float(ctx.params["release"]))
    return m.smooth_step(state, t_in, release, bypass=False).astype(np.float32)


def render(state, ctx):
    packed = str(ctx.params["view"]) == "outlet1"
    return ctx.viz.tensor_to_rgb(state, packed)
