"""vf_advect cell adapter: steps tests/modules/vf_advect/vf_advect_mirror.py unmodified.

One frame per step: advect_stage with the previous composite (out1) kept in state, as the
module's feedback loop does (out1 -> identity pass stage -> in3; run_frames models the pass
stage as the identity, which the mirror says separate = 0 is in every mode).
"""
import numpy as np

import vf_advect_mirror as m


def _stage(state, vec):
    return m.advect_stage(
        state["src"], vec, state["prev"],
        dt=state["dt"], decay=state["decay"], injection=state["injection"],
        gain=state["gain"], mix_pct=state["mix"],
        src_vecfield=state["connected"], trail=state["trail"],
    )


def init(ctx):
    prev = np.zeros((ctx.n, ctx.n, 4), np.float32)
    return {"prev": prev, "out": prev, "grad": np.zeros((ctx.n, ctx.n, 4), np.float32)}


def step(state, ctx):
    vec = ctx.src2
    state["connected"] = np.float32(1.0) if vec is not None else np.float32(0.0)
    state["src"] = ctx.src
    for k in ("dt", "decay", "injection", "gain", "mix", "trail"):
        state[k] = float(ctx.params[k])
    if vec is None:
        vec = np.zeros((ctx.n, ctx.n, 4), np.float32)
    out1, out2, out3 = _stage(state, vec)
    state["out"], state["prev"] = out1, out1  # display frame; feedback carries the composite
    state["grad"] = out3
    return state


def render(state, ctx):
    view = ctx.params["view"]
    if view == "gradient":
        return ctx.viz.vec_to_rgb(state["grad"], 1.0)
    if view == "advected":
        return ctx.viz.tex_to_rgb(state["out"])
    return ctx.viz.tex_to_rgb(state["out"])


def info(state, ctx):
    return "flow mean %.3f" % float(np.mean(state["prev"]))
