"""jam cell adapter: tests/modules/jam/jam_mirror.py unmodified for the picture, center map and density (f_jam). Not the Max patch.

The mirror has no physics: in the module, Max's jit.phys does the contact. `_substep` below is a small position-based
solver written for this page to stand in for it. It is not tested against Max; discs here do not spin, so their grip is set
lower than the module's (0.1, not 0.5) or columns of them stand up. The starting
layout, the push from the vecfield, the units (frame 20 high) and the two steps per frame follow f_jam.js.
"""
import numpy as np

import jam_mirror as m

HALF = 10.0          # half the frame, in physics units
DT = 1 / 120         # two of these per frame
SWEEPS = 12          # contact passes per step


def _layout(n, fill, mix, rng):
    """Mixed-size discs on a jittered grid: exactly half are `mix` times larger; together they cover `fill`."""
    cols = int(np.ceil(np.sqrt(n)))
    rows = int(np.ceil(n / cols))
    cell = np.array([2 * HALF / cols, 2 * HALF / rows])
    small = min(np.sqrt(fill * 4 * HALF * HALF / (np.pi * n * (1 + mix * mix) / 2)), 0.49 * cell.min() / mix)
    r = np.full(n, small)
    r[rng.permutation(n)[:n // 2]] *= mix
    i = np.arange(n)
    grid = np.stack([i % cols, i // cols], 1)
    pos = -HALF + (grid + 0.5) * cell + (cell / 2 - r[:, None]) * (2 * rng.random((n, 2)) - 1)
    return pos, r


def _field_at(field, pos):
    """The vecfield at each disc center, blended from four texels; y runs down in both here."""
    n = field.shape[0]
    f = np.clip((pos / HALF + 1) / 2 * n - 0.5, 0, n - 1)
    a = np.floor(f).astype(int)
    b = np.minimum(a + 1, n - 1)
    tx, ty = (f - a).T[..., None]
    v = field[..., :2]
    top = v[a[:, 1], a[:, 0]] * (1 - tx) + v[a[:, 1], b[:, 0]] * tx
    low = v[b[:, 1], a[:, 0]] * (1 - tx) + v[b[:, 1], b[:, 0]] * tx
    return (top * (1 - ty) + low * ty - 0.5) * 2


def _substep(st, acc, drag, grip):
    r, old = st["r"], st["pos"]
    n = len(r)
    vel = (st["vel"] + acc * DT) * (1 - drag) ** DT
    pos = old + vel * DT
    gap = np.hypot(*(pos[:, None] - pos[None]).transpose(2, 0, 1)) - r[:, None] - r[None]
    i, j = np.nonzero(np.triu(gap < 0.3 * r.min(), 1))
    reach, wall = r[i] + r[j], (HALF - r)[:, None]
    for _ in range(SWEEPS):
        d = pos[j] - pos[i]
        dist = np.maximum(np.hypot(d[:, 0], d[:, 1]), 1e-9)
        pen = np.maximum(reach - dist, 0)
        nrm = d / dist[:, None]
        # grip: take back sliding along the contact, up to a share of how hard the two press
        slide = (pos[j] - old[j]) - (pos[i] - old[i])
        slide = slide - (slide * nrm).sum(1, keepdims=True) * nrm
        size = np.maximum(np.hypot(slide[:, 0], slide[:, 1]), 1e-9)
        move = 0.5 * (pen[:, None] * nrm - slide * np.minimum(1, grip * pen / size)[:, None])
        hits = np.bincount(i, pen > 0, n) + np.bincount(j, pen > 0, n)
        push = np.stack([np.bincount(j, move[:, k], n) - np.bincount(i, move[:, k], n) for k in (0, 1)], 1)
        pos = np.clip(pos + push * (1.6 / np.maximum(hits, 1.6))[:, None], -wall, wall)
    st["pos"], st["vel"] = pos, (pos - old) / DT


def init(ctx):
    p = ctx.params
    rng = np.random.default_rng(ctx.seed)
    n = int(p["count"])
    pos, r = _layout(n, p["fill"], p["sizemix"], rng)
    return {"pos": pos, "vel": np.zeros((n, 2)), "r": r, "gray": rng.random(n), "turned": 0.0,
            "made": (p["count"], p["fill"], p["sizemix"])}


def step(st, ctx):
    p = ctx.params
    if st["made"] != (p["count"], p["fill"], p["sizemix"]):     # these start over, as in the module
        st = init(ctx)
    st["turned"] += p["turn"] / 60
    a = np.radians(st["turned"])
    acc = p["push"] * _field_at(ctx.src, st["pos"]) + p["gravity"] * np.array([np.sin(a), np.cos(a)])
    for _ in range(2):
        _substep(st, acc, p["drag"], ctx.fixed["friction"])
    return st


def render(st, ctx):
    discs = np.column_stack([(st["pos"] / HALF + 1) / 2, st["r"] / (2 * HALF), st["gray"]])
    state = m.solve(m.capture(discs, ctx.n, ctx.n))
    show = ctx.params["show"]
    if show == "density":
        d = m.density(state, 0.06, ctx.n, ctx.n)
        return ctx.viz.tex_to_rgb(np.repeat(d[..., None], 3, 2))
    pic, centers = m.comp(state)
    return ctx.viz.tex_to_rgb(pic if show == "discs" else centers)


def info(st, ctx):
    speed = np.hypot(st["vel"][:, 0], st["vel"][:, 1])
    return "%d discs, %d%% moving" % (len(speed), round(100 * float((speed > 0.2).mean())))
