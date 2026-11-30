"""hue_processor cell adapter: runs tests/modules/hue_processor/hue_processor_mirror.py unmodified.
Hue-selective processing: a flat-top hue band mask (HSV decode, band + saturation gate, HSV re-encode).
Bypass is not offered as a control (the brief omits it; mirror default bypass=0.0 is used).
"""
import numpy as np

import hue_processor_mirror as hp


def init(ctx):
    return None  # stateless per-pixel pass


def render(state, ctx):
    src = ctx.src if ctx.src is not None else None
    if src is None:
        return np.zeros((ctx.n, ctx.n, 3), dtype=np.uint8)
    p = ctx.params
    out = hp.hue_processor(
        src,
        hue_center=float(p["hue_center"]),
        hue_lower=float(p["hue_lower"]),
        hue_upper=float(p["hue_upper"]),
        edge_falloff=float(p["edge_falloff"]),
        sat_amt=float(p["sat_amt"]),
        lum_shift=float(p["lum_shift"]),
        hue_shift=float(p["hue_shift"]),
    )
    return ctx.viz.tex_to_rgb(out)


def info(state, ctx):
    return "band {} -{}°/+{}° falloff {}°".format(
        ctx.params["hue_center"], ctx.params["hue_lower"],
        ctx.params["hue_upper"], ctx.params["edge_falloff"])
