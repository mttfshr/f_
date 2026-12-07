"""vf_split cell adapter: calls tests/modules/vf_split/vf_split_mirror.py unmodified. Not the Max patch."""
import vf_split_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.vf_split(ctx.src, 1.0 if p["bipolar"] == "bipolar" else 0.0)
    return ctx.viz.tex_to_rgb(out[0 if p["view"] == "X" else 1])
