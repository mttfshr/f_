"""masonry cell adapter: calls tests/modules/masonry/masonry_mirror.py unmodified. Not the Max patch."""
import masonry_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    kw = {k: float(p[k]) for k in ("courses", "bond", "offset", "mortar", "roundness", "drift", "brick_color")}
    out = m.masonry(ctx.n, ctx.n, width=float(p["width"]), course_color=0.25, **kw)
    return ctx.viz.tex_to_rgb(out[0])
