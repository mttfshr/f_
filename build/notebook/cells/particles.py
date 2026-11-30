"""particles cell adapter: steps tests/modules/particles/particles_mirror.py unmodified (f_particles UPDATE). Not the Max patch.

The mirror has no render: the module's scatter and composite are GPU stages. This adapter splats the
particle positions into a density image with np.add.at and tone-maps it — display-only math, not mirrored.
The seed texture is rebuilt here as a deterministic shuffled jittered grid (the mirror accepts any seed
texture; the shipped f_particles_seed512.jxf asset is not reproduced).
"""
import numpy as np

import particles_mirror as m

F32 = np.float32


def _seed_tex(n, seed):
    """Shuffled jittered grid: one position per cell, positions in [0, 1), u takes every rank once."""
    rng = np.random.default_rng(seed)
    j, i = np.mgrid[0:n, 0:n]
    x = ((j + rng.random((n, n))) / n).astype(F32)
    y = ((i + rng.random((n, n))) / n).astype(F32)
    ranks = rng.permutation(n * n).reshape(n, n)
    u = (((ranks + 0.5) / (n * n))).astype(F32)
    tex = np.zeros((n, n, 4), F32)
    tex[..., 0], tex[..., 1], tex[..., 2], tex[..., 3] = x, y, u, 1.0
    return tex


def init(ctx):
    seed = _seed_tex(ctx.n, ctx.seed)
    st = np.zeros((ctx.n, ctx.n, 4), F32)
    st[..., 0], st[..., 1] = seed[..., 0], seed[..., 1]
    return {"state": st, "seed": seed}


def step(state, ctx):
    c = ctx
    f = np.zeros((c.n, c.n, 4), F32)
    if c.src is not None:
        f[..., 0], f[..., 1] = c.src[..., 0], c.src[..., 1]
    f[..., 3] = 1.0
    push = {"field": 0, "descend": 1, "ascend": 2}[c.params["push"]]
    s = state["state"]
    for _ in range(int(c.params["steps"])):
        s = m.step(s, f, state["seed"], fw=c.n, fh=c.n, nstate=c.n, push_mode=push,
                   speed_pct=c.params["speed"], respawn_pct=c.params["respawn"],
                   rphase=(c.t % 997) * 0.0113, roff=0.0, inertia=c.params["inertia"],
                   ease=c.params["ease"])
    out = dict(state)
    out["state"] = s
    return out


def render(state, c):
    n = c.n
    st = state["state"]
    density = np.zeros((n, n), F32)
    ix = np.clip((st[..., 0] * n).astype(np.int32), 0, n - 1)
    iy = np.clip((st[..., 1] * n).astype(np.int32), 0, n - 1)
    np.add.at(density, (iy, ix), 1.0)
    a = density * float(c.params["gain"])
    tone = (a / (1.0 + a)) ** 0.7                                   # f_particles exposure curve
    base = c.src[..., :3] if c.src is not None else np.zeros((n, n, 3), F32)
    tex = np.zeros((n, n, 4), F32)
    tex[..., :3] = base + tone[..., None]
    return c.viz.tex_to_rgb(tex)


def info(state, ctx):
    v = state["state"][..., 2:4]
    return "mean speed %.4f tex/frame" % float(np.hypot(v[..., 0], v[..., 1]).mean())
