"""tf_glyph cell adapter: steps tests/modules/tf_glyph/tf_glyph_mirror.py unmodified (f_tf_glyph). Not the Max patch.

The tensor input is f_tf_tensormap outlet 0 (R,G,B,A = Jxx*s, Jxy*s*0.5+0.5, Jyy*s, 1). The second
image input tints the glyphs by luma-modulated ink at the cell center; unconnected leaves neutral white ink.
"""
import tf_glyph_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    out = m.glyph(
        tensor=ctx.src,
        source=ctx.src2,
        grid=int(ctx.params["grid"]),
        scale=float(ctx.params["scale"]),
        thickness=float(ctx.params["thickness"]),
        softness=float(ctx.params["softness"]),
        gate=float(ctx.params["gate"]),
        max_aspect=float(ctx.params["max_aspect"]),
        tex_w=ctx.n,
        tex_h=ctx.n,
    )
    return ctx.viz.tex_to_rgb(out)
