"""slip cell adapter: steps tests/modules/slip/slip_mirror.py unmodified (the lock and the three picture stages of
f_slip). Not the Max patch.

As in the module, the picture's brightness reaches the lock one frame late; with Feedback on it is measured on the moved
picture. The lock is stepped at 60 frames a second whatever rate the page reaches, so a slow page plays it in slow motion.
"""
import numpy as np
import slip_mirror as m

FPS = 60


def _hit(state, way):
    state["lock"].hit(way)


def init(ctx):
    state = {"lock": m.Lock(FPS), "seen": None, "strip": np.zeros(m.ROWS), "roll": 0.0, "out": None}
    _hit(state, 1.0 if ctx.seed % 2 else -1.0)      # it starts with a hit, so there is something to see
    return state


def step(state, ctx):
    p, src = ctx.params, ctx.src
    if ctx.event in ("hit", "back"):
        _hit(state, 1.0 if ctx.event == "hit" else -1.0)
    seen = m.edge(src) if state["seen"] is None else state["seen"]
    state["strip"], state["roll"] = state["lock"].frame(
        seen[:, 0, 0], seen[:, 0, 1], grip=float(p["grip"]), damping=float(p["damping"]), pull=float(p["pull"]),
        detune=float(p["detune"]), roll=float(p["roll"]))
    state["out"] = m.move(src, state["strip"], state["roll"])
    state["seen"] = m.edge(state["out"] if p["feedback"] == "on" else src)
    return state


def render(state, ctx):
    if ctx.params["show"] == "row shifts":
        return ctx.viz.tex_to_rgb(m.shiftmap(state["strip"], ctx.n, ctx.n))
    return ctx.viz.tex_to_rgb(ctx.src if state["out"] is None else state["out"])


def info(state, ctx):
    s = state["strip"]
    return "largest shift %.1f %% of the width" % (100 * float(np.abs(s - np.floor(s + 0.5)).max()))
