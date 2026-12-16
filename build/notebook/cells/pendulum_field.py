"""pendulum_field cell adapter: steps tests/modules/pendulum_field/pf_mirror.py unmodified (f_pendulum_field). Not the Max patch.

A double pendulum in every texel (float32, RK4, DT 0.02). The mirror's `run_frames` is used as the module's frame loop:
steps, the flip-time check on the unwrapped state, then the angle wrap. The torque picture, the angles picture and the
state outlet are not mirrored here. `spread` is read at Reseed, as in the module.
"""
import pf_mirror as m

VIEWS = ["Angle", "Speed", "Flip time"]


def init(ctx):
    n = ctx.n
    y = m.seed(n, n, float(ctx.params["spread"]))
    return {"y": y, "aux": m.np.zeros((n, n), m.F32), "total": 0}


def step(state, ctx):
    p = ctx.params
    y, aux, total = m.run_frames(state["y"], 1, int(p["steps"]), k=float(p["coupling"]), aux=state["aux"],
                                 t0=state["total"], sync=float(p["sync"]), damp=float(p["damp"]))
    return {"y": y, "aux": aux, "total": total}


def render(state, ctx):
    p = ctx.params
    view = VIEWS.index(p["view"])
    return ctx.viz.tex_to_rgb(m.look_encode(state["y"], state["aux"], view, float(p["gain"]), ctx.n, ctx.n))
