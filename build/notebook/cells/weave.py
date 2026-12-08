"""weave cell adapter: calls tests/modules/weave/weave_mirror.py unmodified. Not the Max patch."""
import weave_mirror as m

VARIANTS = ["Off", "Wobble", "Smooth", "Hashed", "Both"]


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    tex = ctx.src if p["across"] == "picture" else None
    out = m.weave(ctx.n, ctx.n, across_tex=tex, density=float(p["density"]), angle=float(p["angle"]),
                  weight=float(p["weight"]), marklen=float(p["marklen"]), softness=float(p["softness"]),
                  variant=VARIANTS.index(p["variant"]), irreg=float(p["irreg"]))
    return ctx.viz.tex_to_rgb(out)
