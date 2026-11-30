"""cgl cell adapter: steps tests/modules/cgl/cgl_mirror.py unmodified. Not the Max patch."""
import numpy as np
import cgl_mirror as m
from gpu_sim import texture


def _p(ctx):
    c1 = float(ctx.params["c1"])
    # derive_c3 divides by c1 (ZeroDivisionError at exactly 0); keep the slider off the singularity.
    if abs(c1) < 1e-3:
        c1 = 1e-3 if c1 >= 0 else -1e-3
    return m.Params(c1=c1, eps=float(ctx.params["eps"]), rate=float(ctx.params["rate"]), L=float(ctx.fixed["L"]))


def init(ctx):
    n = ctx.n
    return m.pass_stage(texture(n, n), m.seed_noise(n, n, ctx.seed), np.float32(1.0), 0)


def step(state, ctx):
    return m.cgl_frame(state, _p(ctx))


def render(state, ctx):
    p = _p(ctx)
    t = m.look_encode(state, p.L, dt=p.rate)
    return ctx.viz.tex_to_rgb(t)
