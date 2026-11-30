"""nematic cell adapter: steps tests/modules/nematic/nematic_mirror.py unmodified (active nematic).

Solver: the mirror's stage chain (`step_chain`), the shipped GPU path's mirror (128 grid, central
differences, dt capped by `dt_frame` = min(rate, 0.4 / (zeta (1 + |lam|)))). State q (2, n, n) rides
in the chain's texture (q1, 0, q2, 0) via `m.pack`. Display: the enc stage's `encode_outlets` --
schlieren by default, tensor views as choices. Kinem source: `kinematic_render`, an analytic field,
solver paused for cost (the module keeps it running; here it does not matter).
"""
import numpy as np

import nematic_mirror as m


def init(ctx):
    q = m.seed_noise(ctx.n, ctx.seed, amp=0.1, shape="uniform")
    return {"q": q, "ph": 0.0, "blew": False}


def step(state, ctx):
    if ctx.params["source"] == "kinem":
        state["ph"] += 0.4
        return state
    rate = float(ctx.params["rate"])
    zeta = float(ctx.params["zeta"])
    lam = float(ctx.params["align"])
    dt = m.dt_frame(rate, zeta, lam)
    L = float(ctx.fixed["L"])
    tex = m.pack(state["q"][0], state["q"][1])
    for _ in range(int(ctx.params["steps"])):
        tex = m.step_chain(tex, dt, zeta, lam, float(ctx.params["gamma"]), L)
    q = tex[..., 0], tex[..., 2]
    if not bool(np.isfinite(np.stack(q)).all()):
        state["blew"] = True
        return state
    state["q"] = q
    return state


def render(state, ctx):
    if ctx.params["source"] == "kinem":
        q = m.kinematic_render(ctx.n, ctx.n, defects=2.0, ph=state["ph"])
    else:
        q = np.stack([np.asarray(state["q"][0]), np.asarray(state["q"][1])])
        q = q / np.maximum(1.0, np.sqrt((q * q).sum(0)))[None]
    raw, packed, schl = m.encode_outlets(q, look=float(ctx.params["look"]))
    view = ctx.params["view"]
    if view == "tensor":
        return ctx.viz.tensor_to_rgb(raw)
    if view == "packed":
        return ctx.viz.tensor_to_rgb(packed, packed=True)
    return ctx.viz.tex_to_rgb(np.stack([schl[..., 0]] * 3, axis=-1))


def info(state, ctx):
    if state["blew"]:
        return "blown up (clamped)"
    npl, nmi = m.defect_counts(np.stack(state["q"]))
    return "+1/2: %d  -1/2: %d" % (npl, nmi)
