"""tf_author cell adapter: runs tests/modules/tf_author/tf_author_mirror.py unmodified (f_tf_author) and draws its raw tensor with the
f_tf_hatch or f_tf_glyph mirror, as a patch would. Not the Max patch.

The module has four points, each with its own type and place, dragged on a pad. Here `points` picks a set of them and x, y move the first.
"""
import tf_author_mirror as m
import tf_glyph_mirror as gl
import tf_hatch_mirror as ha

SETS = {
    "loop + delta": (m.LOOP, (m.DELTA, .5, .7)),
    "loop": (m.LOOP,),
    "delta": (m.DELTA,),
    "whorl": (m.WHORL,),
    "cross": (m.CROSS,),
    "two loops, two deltas": (m.LOOP, (m.LOOP, .5, .62), (m.DELTA, .2, .8), (m.DELTA, .8, .8)),
}


def init(ctx):
    return {}


def render(state, ctx):
    """Draws again only when a control or the input changed; hatching is slow in NumPy."""
    if state.get("params") != ctx.params or state.get("src") is not ctx.src:
        state.update(params=dict(ctx.params), src=ctx.src, img=_draw(ctx))
    return state["img"]


def _draw(ctx):
    p = ctx.params
    kind, *rest = SETS[p["points"]]
    raw, _ = m.author(ctx.n, ctx.n, points=((kind, float(p["x"]), float(p["y"])), *rest), angle=float(p["angle"]),
                      stretch=float(p["stretch"]), core=float(p["core"]), mask=ctx.src if p["mask"] == "on" else None)
    if p["show"] == "hatch":
        return ctx.viz.tex_to_rgb(ha.chain(raw, floor=.4, grain=.9, density=.6, contrast=.35, prefilter=1)[0])
    return ctx.viz.tex_to_rgb(gl.glyph(raw, grid=16, thickness=.3, softness=.3, tex_w=ctx.n, tex_h=ctx.n))
