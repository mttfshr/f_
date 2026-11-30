"""cmap cell adapter: steps tests/modules/cmap/cmap_mirror.py unmodified. Not the Max patch.

Class F: keeps its own previous output. The history is seeded from the input source on the first
frame, as the mirror's run_temporal does (its src_fn(0) seeds the ping-pong). The complex-map
offset w comes from mirror.offset driven by ctx.t, so rate animates the pull over time.
"""
import cmap_mirror as m

_SAMPS = ("nearest", "bilinear", "catmull")


def init(ctx):
    # No src is available at init; the first step seeds the history from the source.
    return {"prev": None}


def step(state, ctx):
    w = m.offset(ctx.t,
                 rate=float(ctx.params["rate"]),
                 angle=0.0,
                 radius=float(ctx.params["radius"]),
                 sweep=float(ctx.params["sweep"]))
    prev = state["prev"]
    src = ctx.src  # float32 (n, n, 4)
    if prev is None:
        prev = src.copy()
    out = m.frame(prev, src,
                  n=int(ctx.params["power"]),
                  w=w,
                  decay=float(ctx.params["decay"]),
                  inject=float(ctx.params["inject"]),
                  bounds=str(ctx.params["bounds"]),
                  sampler="bilinear")
    state["prev"] = out
    return state


def render(state, ctx):
    return ctx.viz.tex_to_rgb(state["prev"])


def info(state, ctx):
    prev = state["prev"]
    if prev is None:
        return "seeded on first frame"
    return "frame %d, |w| ~ %.3f" % (ctx.t, float(ctx.params["radius"]))
