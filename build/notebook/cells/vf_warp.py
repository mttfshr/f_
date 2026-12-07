"""vf_warp cell adapter: calls tests/modules/vf_warp/vf_warp_mirror.py unmodified. Not the Max patch."""
import vf_warp_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.vf_warp(ctx.src, ctx.src2, float(p["gain"]), float(p["mix_pct"]))
    return ctx.viz.tex_to_rgb(out[0 if p["view"] == "composite" else 1])
