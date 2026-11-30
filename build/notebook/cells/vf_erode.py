"""vf_erode cell adapter: steps tests/modules/vf_erode/vf_erode_mirror.py unmodified (the erosion water-and-pigment solver). Not the Max patch.

The picture is wet onto the paper on reset (and on Strike); a vecfield input pushes the water across
a flat frame, lifting pigment and putting it back down. With Feed above 0 the picture is re-fed each
step so an animated source keeps repainting; Feed 0 is the wet-once wash. Display is the mirror's enc.
"""
import numpy as np
import vf_erode_mirror as m


def _img(ctx):
    # inlet 0 is the picture: the second input slot
    return ctx.src2 if ctx.src2 is not None else ctx.src


def _field(ctx):
    if ctx.src is None:
        return None
    return m.field_uv(ctx.src)


def init(ctx):
    st = m.new_state(ctx.n, ctx.n)
    img = _img(ctx)
    if img is not None:
        st = m.load(st, img, polarity="darker", flood=float(ctx.params["flood"]))
    return st


def step(state, ctx):
    p = ctx.params
    img = _img(ctx)
    if img is None:
        return state
    if ctx.event == "strike":
        state = m.load(state, img, polarity="darker", flood=float(p["flood"]))
    if not state["loaded"]:
        state = m.load(state, img, polarity="darker", flood=float(p["flood"]))
    kw = dict(flow=float(p["flow"]), lift=m.lift_from_dial(float(p["lift"])),
              settle=m.settle_from_dial(float(p["settle"])), k=1.0)
    field = _field(ctx)
    for _ in range(int(p["steps"])):
        if float(p["feed"]) > 0.0:
            state = m.feed(state, img, rate=float(p["feed"]), flood=float(p["flood"]),
                           fade=float(p["fade"]))
        state = m.step(state, terrain=None, field=field, **kw)
    return state


def render(state, ctx):
    img = _img(ctx)
    if img is None:
        return np.zeros((ctx.n, ctx.n, 3), np.uint8)
    out, _thick = m.enc(state, img, polarity="darker")
    if ctx.params["view"] == "thickness":
        return ctx.viz.scalar_to_rgb(_thick, 0.0, 1.0)
    return ctx.viz.tex_to_rgb(out)


def info(state, ctx):
    tot = float(m.totals(state).mean())
    return "ink 0..1 %.3f  escaped water %.1f" % (tot / max(ctx.n * ctx.n, 1), state["escaped_w"])
