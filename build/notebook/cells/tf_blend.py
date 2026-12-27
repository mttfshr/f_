"""tf_blend cell adapter: runs tests/modules/tf_blend/tf_blend_mirror.py unmodified (f_tf_blend). A is the input picture's edges, from the
f_tf_tensormap mirror; B is a field from the f_tf_author mirror; the result is drawn by the f_tf_hatch or f_tf_glyph mirror, as a patch
would. Not the Max patch. The picture inlet that scales In 2 is not offered here.
"""
import tf_author_mirror as au
import tf_blend_mirror as m
import tf_glyph_mirror as gl
import tf_hatch_mirror as ha
import tf_tensormap_mirror as tm

FIELDS = {"straight lines": (), "whorl": ((au.WHORL, .5, .5),), "loop + delta": au.DEFAULT}


def init(ctx):
    return {}


def render(state, ctx):
    """Draws again only when a control or the input changed; hatching is slow in NumPy."""
    if state.get("params") != ctx.params or state.get("src") is not ctx.src:
        state.update(params=dict(ctx.params), src=ctx.src, img=_draw(ctx))
    return state["img"]


def _draw(ctx):
    p, n = ctx.params, ctx.n
    a = tm.stage_c(tm.stage_b(tm.stage_b(tm.stage_a(ctx.src), 3, 0), 3, 1))[0]
    b, _ = au.author(n, n, points=FIELDS[p["b"]], angle=float(p["angle"]))
    raw, _ = m.blend(a, b, n, n, mode=m.NAMES.index(p["mode"]), in1=float(p["in1"]), in2=float(p["in2"]),
                     master=float(p["master"]), level=int(p["level"] == "on"))
    if p["show"] == "hatch":
        return ctx.viz.tex_to_rgb(ha.chain(raw, floor=.2, grain=.9, density=.6, contrast=.35, prefilter=1)[0])
    return ctx.viz.tex_to_rgb(gl.glyph(raw, grid=16, thickness=.3, softness=.3, tex_w=n, tex_h=n))
