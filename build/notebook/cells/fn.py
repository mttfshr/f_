"""fn cell adapter: steps tests/modules/fn/fn_mirror.py unmodified (f_fn, FitzHugh-Nagumo). Not the Max patch.

Class S. The medium rests until kicked. The source picture's luma is the stimulus (Difference, Level or Trigger, as in
the module). Life: Reactive starts at rest, Seeded starts from the wave pattern, Noise adds random kicks. A change of
life or pattern starts over, like Reseed. The solver grid is the render size (the module's Curl, the grid size, is fixed
here); the Floor is fixed at the module's default; Cores is 1; the Phase look has hue 0.
"""
import numpy as np

import fn_mirror as m

LIFE = ["Reactive", "Seeded", "Noise"]
PATTERNS = ["Spirals", "Rings", "Waves"]
STIM = ["Difference", "Level", "Trigger"]
FLOOR = 0.02
NOISE = 0.002


def _fresh(ctx, life, pattern):
    n = ctx.n
    s = m.seed(n, n, 1, pattern=pattern, cores=1) if life == "Seeded" else m.new_state(n, n)
    return {"s": s, "prev": None, "key": (life, pattern), "n": 0, "reset": ctx.seed}


def init(ctx):
    p = ctx.params
    return _fresh(ctx, p["life"], PATTERNS.index(p["pattern"]))


def step(st, ctx):
    p = ctx.params
    key = (p["life"], PATTERNS.index(p["pattern"]))
    if key != st["key"]:
        st = _fresh(ctx, *key)
    cur = None
    if ctx.src is not None:
        r, g, b = ctx.src[..., 0], ctx.src[..., 1], ctx.src[..., 2]
        cur = (0.2126 * r + 0.7152 * g + 0.0722 * b).astype(np.float32)
    st["s"] = m.frame(
        st["s"], st["prev"], cur,
        {"rate": p["rate"], "eps": p["recover"], "a": 0.7 - 0.25 * p["excite"], "gain": p["gain"], "floor": FLOOR,
         "mode": STIM.index(p["stimulus"]), "noise": NOISE if p["life"] == "Noise" else 0.0, "reset": st["reset"]},
        st["n"])
    st["prev"] = cur
    st["n"] += 1
    return st


def render(st, ctx):
    p = ctx.params
    return ctx.viz.tex_to_rgb(m.look_encode(st["s"], ctx.n, ctx.n, 0, int(p["look"] == "Phase"), 0.0))


def info(st, ctx):
    return "excited %d%%" % round(100 * float((st["s"][..., 0] > 0).mean()))
