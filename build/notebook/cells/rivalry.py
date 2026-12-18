"""rivalry cell adapter: steps tests/modules/rivalry/rivalry_mirror.py unmodified (f_rivalry). Not the Max patch.

Class S. The step count is the clock: Rate steps per second, at most 4 per frame, as in the module; the built-in
gratings drift by step count / 1024 cycles. Pictures: Gratings are the module's built-ins; Sources uses the two
chosen input pictures (picture A is the cell's source, picture B the second one), whose brightness also sets how
hard each competes. Cells (128) and Soft (0.3, the module's default) are fixed here.
"""
import numpy as np

import rivalry_mirror as m

CELLS = 128


def init(ctx):
    return {"s": m.new_state(CELLS, CELLS, ctx.seed), "cur": 0, "owed": 0.0, "num": ctx.seed}


def _luma(t):
    return (0.2126 * t[..., 0] + 0.7152 * t[..., 1] + 0.0722 * t[..., 2]).astype(np.float32)


def _grid(t):
    """Luma of a picture at the cell grid (the render size is a multiple of it or not: nearest rows and columns)."""
    l = _luma(t)
    ix = (np.arange(CELLS) * l.shape[1] // CELLS)
    return l[np.ix_(ix, ix)]


def step(st, ctx):
    p = ctx.params
    st["owed"] += p["rate"] / 60.0
    k = min(int(st["owed"]), 4)
    st["owed"] = 0.0 if st["owed"] >= 5 else st["owed"] - int(st["owed"])
    ia = ib = None
    if p["pictures"] == "Sources" and ctx.src is not None and ctx.src2 is not None:
        ia, ib = _grid(ctx.src), _grid(ctx.src2)
    dials = dict(rivalry=p["rivalry"], adapt=p["adapt"], coupling=p["coupling"], noise=p["noise"], balance=p["balance"])
    for i in range(k):
        st["s"] = m.step(st["s"], st["cur"] + i, st["num"], ia, ib, **dials)
    st["cur"] += k
    return st


def render(st, ctx):
    p = ctx.params
    sources = p["pictures"] == "Sources" and ctx.src is not None and ctx.src2 is not None
    pic, dom = m.view(st["s"], ctx.n, ctx.n, soft=ctx.fixed["soft"],
                      pic_a=ctx.src if sources else None, pic_b=ctx.src2 if sources else None,
                      phase=(st["cur"] % 1024) / 1024.0)
    return ctx.viz.tex_to_rgb(dom if p["show"] == "dominance" else pic)


def info(st, ctx):
    return "A wins %d%%" % round(100 * float((m.mix(st["s"]) > 0.5).mean()))
