"""grain cell adapter: calls tests/modules/grain/grain_mirror.py unmodified. Not the Max patch."""
import grain_mirror as m

VIEWS = ["composite", "grain mask", "displaced"]


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    # the patch accumulates (1 - freeze)^2 into era_clock once per frame
    era = ctx.t * (1.0 - float(p["persistence"])) ** 2
    out = m.grain(ctx.src, density=float(p["density"]), size=float(p["size"]), shape=float(p["shape"]),
                  jitter=float(p["jitter"]), ch_diverge=float(p["ch_diverge"]), displace=float(p["displace"]),
                  era_clock=era)
    img = out[VIEWS.index(p["view"])]
    if p["view"] == "grain mask":
        return ctx.viz.signed_to_rgb(img[..., 0])
    return ctx.viz.tex_to_rgb(img)
