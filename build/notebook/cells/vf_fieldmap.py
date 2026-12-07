"""vf_fieldmap cell adapter: calls tests/modules/vf_fieldmap/vf_fieldmap_mirror.py unmodified. Not the Max patch."""
import vf_fieldmap_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.vf_fieldmap(ctx.src, float(p["gain"]), float(p["scale"]), float(p["rotate"]), float(p["thresh"]))
    return ctx.viz.vec_to_rgb(out)
