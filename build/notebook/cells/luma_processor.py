"""luma_processor cell adapter: steps tests/modules/luma_processor/luma_processor_mirror.py unmodified.

Stateless per-frame processor: the mirror's luma_processor() maps one texture to another
(RGB -> HSV -> select a luma band between low_mid and mid_high -> sat/val/hue shift inside the
band -> HSV -> RGB). Not the Max patch.
"""
import luma_processor_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.luma_processor(
        ctx.src,
        low_mid=float(p["low_mid"]),
        mid_high=float(p["mid_high"]),
        edge_falloff=float(p["edge_falloff"]),
        sat_amt=float(p["sat_amt"]),
        lum_shift=float(p["lum_shift"]),
        hue_shift=float(p["hue_shift"]),
        bypass=0.0,
    )
    return ctx.viz.tex_to_rgb(out)


def info(state, ctx):
    return "luma band %.0f-%.0f" % (ctx.params["low_mid"] * 100.0, ctx.params["mid_high"] * 100.0)
