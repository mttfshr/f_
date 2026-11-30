"""vf_potential cell adapter: steps tests/modules/vf_potential/vf_potential_mirror.py unmodified.
Class F feedback processor: the state is the previous output frame (zeros on frame 1).

Two inputs: ctx.src is the vecfield (the source kind 'moving' in vecfield terms: the patcher's
default is src_vecfield=1, a connected field), ctx.src2 is the color image for tinting.
"""
import numpy as np

import vf_potential_mirror as m


def init(ctx):
    return np.zeros((ctx.n, ctx.n, 4), np.float32)


def step(state, ctx):
    vf = ctx.src
    color = ctx.src2 if ctx.src2 is not None else vf
    if vf is None:
        return state
    # The module's simple wiring feeds the vecfield to both inlets; the gate stays connected.
    out = m.potential_stage(
        vf.astype(np.float32), color.astype(np.float32), state,
        dt=float(ctx.params["dt"]),
        decay=float(ctx.params["decay"]),
        strength=float(ctx.params["strength"]),
        src_vecfield=1.0,
        src_color=float(ctx.params["src_color"]),
        bypass=0.0,
    )
    return np.asarray(out, np.float32)


def render(state, ctx):
    return ctx.viz.tex_to_rgb(state)


def info(state, ctx):
    return "max %0.2f" % float(state[..., 0].max())
