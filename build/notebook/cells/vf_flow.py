"""vf_flow cell adapter: calls tests/modules/vf_flow/vf_flow_mirror.py unmodified. Not the Max patch."""
import vf_flow_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    return ctx.viz.vec_to_rgb(m.vf_flow(ctx.src, float(p["angle"]), float(p["spread"])))
