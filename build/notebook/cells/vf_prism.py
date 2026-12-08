"""vf_prism cell adapter: calls tests/modules/vf_prism/vf_prism_mirror.py unmodified. Not the Max patch."""
import vf_prism_mirror as m

VIEWS = ["composite", "prism layer", "vecfield"]


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.vf_prism(ctx.src, ctx.src2, reach=float(p["reach"]), spread=float(p["spread"]),
                     threshold=float(p["threshold"]), feather=float(p["feather"]), gain=float(p["gain"]))
    img = out[VIEWS.index(p["view"])]
    if p["view"] == "vecfield":
        return ctx.viz.vec_to_rgb(img)
    return ctx.viz.tex_to_rgb(img)
