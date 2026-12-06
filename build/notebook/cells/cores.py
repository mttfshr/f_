"""cores cell adapter: runs the cgl mirror unmodified as the field source, then the cores mirror
unmodified on it (defect/core marks for a signed 2-vector field). Not the Max patch.

The field is f_cgl outlet 1 (A as a vecfield per f_vecfield_type.md), produced by stepping
cgl_mirror.cgl_frame; singularities_mirror.chain reads it and draws the marks. singularities_count_mirror.count
gives the raw core count for the info() readout.
"""
import numpy as np
import singularities_mirror as cores
import singularities_count_mirror as cc
import cgl_mirror as cgl
from gpu_sim import F32

_CHARGE = {"both": 0, "plus": 1, "minus": 2}


def _params(ctx):
    return cgl.Params(
        c1=float(ctx.params["c1"]),
        eps=float(ctx.params["eps"]),
        L=float(ctx.fixed["L"]),
        rate=float(ctx.params["rate"]),
        fast_fft=True,
    )


def _field(state):
    """f_cgl outlet 1: A as a vecfield texture (R,G = 0.5 + 0.5 * unit(A))."""
    return cgl.vec_encode(state)


def init(ctx):
    z = cgl.seed_noise(ctx.n, ctx.n, ctx.seed)
    # pass_stage with reseed=1 on a zero state is exactly the reseed path (test-pass_stage pattern).
    state = cgl.pass_stage(np.zeros((ctx.n, ctx.n, 4), F32), z, 1, 0)
    return {"state": state, "field": None, "count": 0}


def step(state, ctx):
    p = _params(ctx)
    tex = state["state"]
    for _ in range(int(ctx.params["steps"])):
        tex = cgl.cgl_frame(tex, p)
    state["state"] = tex
    field = _field(tex)
    state["field"] = field
    try:
        state["count"] = cc.count(field)
    except Exception:
        state["count"] = -1
    return state


def render(state, ctx):
    view = ctx.params["view"]
    if view == "field":
        return ctx.viz.vec_to_rgb(state["field"], 1.0)
    out0, out1 = cores.chain(
        state["field"],
        size_pct=float(ctx.params["size"]),
        soft=float(ctx.params["soft"]),
        charge=_CHARGE[ctx.params["charge"]],
    )
    return ctx.viz.tex_to_rgb(out0 if view == "marks" else out1)


def info(state, ctx):
    return "cores: %d" % int(state["count"]) if state["count"] >= 0 else "cores: ?"
