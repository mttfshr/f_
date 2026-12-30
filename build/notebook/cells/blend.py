"""blend cell adapter: calls tests/modules/blend/blend_mirror.py unmodified (f_blend). Not the Max patch.

Class P: the first source is the base, a second fixed source is the blend layer.
"""
import blend_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.blend(p["mode"], ctx.src, ctx.src2, master=float(p["master"]),
                  lvl_a=float(p["in1"]), lvl_b=float(p["in2"]))
    return ctx.viz.tex_to_rgb(out)
