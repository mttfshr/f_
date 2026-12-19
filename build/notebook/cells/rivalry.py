"""rivalry cell adapter: steps tests/modules/rivalry/rivalry_mirror.py unmodified (f_rivalry). Not the Max patch.

Class S. The step count is the clock: Rate steps per second, at most 4 per frame, as in the module; the built-in
gratings drift by step count / 1024 cycles. Pictures: Gratings are the module's built-ins; Sources uses the two
chosen input pictures (picture A is the cell's source, picture B the second one), whose brightness also sets how
hard each competes. Cells (128) and Soft (0.3, the module's default) are fixed here.

The show option `seamless` (the module's gradient-domain mode, tests/modules/gradmix/gradmix_mirror.py unmodified): the mixed picture is rebuilt
from the mixed gradients; here on a grid of half the render size (the module uses 256) with the weight box-averaged to it. Color is per channel and Mix 100. The module's Frequency mode is not in this cell (it needs a Fourier transform per frame).
"""
import numpy as np

import gradmix_mirror as gm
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
    if p["show"] == "seamless":
        if sources:
            a, b = ctx.src[..., :3], ctx.src2[..., :3]
        else:       # the built-in gratings, read back from the view: all A (a lead of +1) and all B
            sa = np.zeros_like(st["s"]); sa[..., 0] = 1
            sb = np.zeros_like(st["s"]); sb[..., 1] = 1
            ph = (st["cur"] % 1024) / 1024.0
            a = m.view(sa, ctx.n, ctx.n, soft=ctx.fixed["soft"], phase=ph)[0][..., :3]
            b = m.view(sb, ctx.n, ctx.n, soft=ctx.fixed["soft"], phase=ph)[0][..., :3]
        g = ctx.n // 2 if ctx.n % 2 == 0 else ctx.n
        pic = gm.gradmix(a, b, dom[..., 0], mix_pct=100.0, color="channel", n=g)
    return ctx.viz.tex_to_rgb(dom if p["show"] == "dominance" else pic)


def info(st, ctx):
    return "A wins %d%%" % round(100 * float((m.mix(st["s"]) > 0.5).mean()))
