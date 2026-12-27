"""tf_strain cell adapter: runs tests/modules/tf_strain/tf_strain_mirror.py unmodified (f_tf_strain) on a vecfield, and draws its raw
tensor with the f_tf_hatch or f_tf_glyph mirror, as a patch would. Not the Max patch.
Outlet 2 (spreading) is not shown: none of the flows here spreads or gathers, so it would be plain gray.
"""
import tf_glyph_mirror as gl
import tf_hatch_mirror as ha
import tf_strain_mirror as m


def init(ctx):
    return {}


def render(state, ctx):
    """Draws again only when a control or the input changed; hatching is slow in NumPy."""
    if state.get("params") != ctx.params or state.get("src") is not ctx.src:
        state.update(params=dict(ctx.params), src=ctx.src, img=_draw(ctx))
    return state["img"]


def _draw(ctx):
    p, show = ctx.params, ctx.params["show"]
    if show == "input flow":
        return ctx.viz.vec_to_rgb(ctx.src, gain=2.0)
    raw, _, _, spin = m.chain(ctx.src, size=float(p["size"]), average=float(p["average"]), gain=float(p["gain"]),
                                   floor_amt=float(p["floor"]), axis=int(p["axis"] == "squeeze"))
    if show == "hatch":
        return ctx.viz.tex_to_rgb(ha.chain(raw, coh_floor=.1, floor=.02, grain=.9, density=.6, contrast=.35, prefilter=1)[0])
    if show == "glyphs":
        return ctx.viz.tex_to_rgb(gl.glyph(raw, grid=16, thickness=.3, softness=.3, tex_w=ctx.n, tex_h=ctx.n))
    return ctx.viz.tex_to_rgb(spin)
