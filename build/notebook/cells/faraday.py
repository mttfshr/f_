"""faraday cell adapter: steps tests/modules/faraday/faraday_mirror.py unmodified (f_faraday). Not the Max patch.

The sheet is 256 points a side, as in the module, and so is the picture, so the mirror's enlargement is skipped (at 1:1 it changes nothing).
One 1/60 s step a frame. Sway's phase is counted here, as the
patcher does. fast_fft takes NumPy's transform in place of the mirror's per-pixel loop; the mirror's test ties the two together.
"""
import numpy as np

import faraday_mirror as m

LUMA = np.array([.2126, .7152, .0722], np.float32)


def _params(ctx):
    p = ctx.params
    return m.Params(hz=float(p["pitch"]), loud=float(p["loud"]), square=float(p["square"]), skew=float(p["skew"]),
                    sway=float(p["sway"]))


def init(ctx):
    return {"sheet": m.Sheet(seed=ctx.seed % 1000, n=ctx.n), "phase": 0.0}


def step(state, ctx):
    if ctx.event == "reset":
        state["sheet"] = m.Sheet(seed=(ctx.seed + ctx.t) % 1000, n=ctx.n)
    p = _params(ctx)
    pic = None
    if ctx.params["picture"] == "on":
        pic = ctx.src[..., :3] @ LUMA
    state["sheet"].frame(p, pic)
    state["phase"] = (state["phase"] + float(ctx.params["speed"]) * p.dt) % 1.0
    return state


def render(state, ctx):
    p = _params(ctx)
    lin = state["sheet"].lin
    if ctx.params["show"] == "slope":
        return ctx.viz.vec_to_rgb(m.encode_slope(lin, p, state["phase"]))
    return ctx.viz.tex_to_rgb(m.encode_height(lin, p, state["phase"]))


def info(state, ctx):
    return "%.1f waves across" % float(m.cycles(ctx.params["pitch"]))
