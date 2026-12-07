"""tone_curve cell adapter: calls tests/modules/tone_curve/tone_curve_mirror.py unmodified. Not the Max patch."""
import tone_curve_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.tone_curve(ctx.src, *(float(p[k]) for k in ("shadows", "midtones", "highlights", "low_mid", "mid_high", "edge_falloff")))
    return ctx.viz.tex_to_rgb(out)
