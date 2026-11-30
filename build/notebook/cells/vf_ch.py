"""vf_ch cell adapter: steps tests/modules/vf_ch/vf_ch_mirror.py unmodified (Cahn-Hilliard phase blend).

The phase field phi lives on the mirror's fixed 256 sq solver grid (module constant N_SOLVER),
whatever the render size is; the mirror's enc upsamples to ctx.n. The selected vecfield source is
velocity A; velocity B stays unconnected -- the mirror gates an unconnected velocity to zero, so
phase B does not move (it is only deposited and rearranged by the Cahn-Hilliard step). ctx.src2 is
the image whose bright parts inject phase B. fft='np' is the fast DFT path.
"""
import numpy as np

import vf_ch_mirror as m

N = 256  # the mirror's solver grid (N_SOLVER is a module constant)


def _p(ctx):
    return m.Params(dt=float(ctx.params["dt"]), iface=float(ctx.params["iface"]),
                    coarsen=float(ctx.params["coarsen"]), inject=float(ctx.params["inject"]),
                    mix_pct=float(ctx.params["mix"]), pull=float(ctx.params["pull"]),
                    fill=float(ctx.params["fill"]), taps=2.0)


def init(ctx):
    tex = m.seed(N, _p(ctx), salt=ctx.seed)
    n = ctx.n
    gray = np.zeros((n, n, 4), np.float32)
    return {"phi": tex, "o0": gray, "o1": gray.copy()}


def step(state, ctx):
    p = _p(ctx)
    A, B, src = ctx.src, None, ctx.src2
    tex = m.step(state["phi"], A, B, src, p)
    o0, o1 = m.outputs(tex, A, B, p, (ctx.n, ctx.n))
    state["phi"], state["o0"], state["o1"] = tex, o0, o1
    return state


def render(state, ctx):
    if ctx.params["view"] == "velocity":
        return ctx.viz.vec_to_rgb(state["o1"], 1.0)
    return ctx.viz.tex_to_rgb(state["o0"])


def info(state, ctx):
    return "mean phi %.3f" % float(np.mean(state["phi"][..., 0]))
