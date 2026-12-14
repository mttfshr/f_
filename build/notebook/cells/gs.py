"""gs cell adapter: steps tests/modules/gs/gs_mirror.py unmodified (f_gs, Gray-Scott). Not the Max patch.

Seed and drop patch positions come from NumPy's generator here; the module hashes them on the GPU.
"""
import numpy as np

import gs_mirror as m


def init(ctx):
    n = ctx.n
    count = max(1, round(m.N_SEED * n * n / 65536))
    return m.seed_field(n, n, m.positions(count, n, ctx.seed), ctx.seed)


def step(state, ctx):
    n = ctx.n
    u, v = state[..., 0], state[..., 1]
    if ctx.event == "drop":
        mask = m.patch_mask(n, n, m.positions(m.N_DROP, n, ctx.seed + 1000 + ctx.t))
        u = np.where(mask, np.float32(m.PATCH_U), u)
        v = np.where(mask, np.float32(m.PATCH_V), v)
    a, b = m.feed_kill(float(ctx.params["regime"]))
    h = float(ctx.params["scale"])
    dt = np.float32(m.dt_max(h))
    for _ in range(int(ctx.params["steps"])):
        u, v = m.step_uv(u, v, a, b, h, dt)
    return m.state_tex(u, v)


def render(state, ctx):
    return ctx.viz.tex_to_rgb(m.look_encode(state, ctx.n, ctx.n, gain=float(ctx.params["gain"])))
