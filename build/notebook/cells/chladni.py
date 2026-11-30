"""chladni cell adapter: calls tests/modules/chladni/chladni_mirror.py unmodified (f_chladni). Not the Max patch.

Pure generator, no time: the picture is a function of the sliders alone. The
`view` control picks which of the module's three outlets to show (nodal lines,
vecfield, magnitude). view_mode of the mirror stays 0 (circular plate): per the
reference doc the strip view only reaches mode 1's inline total.
"""
import numpy as np

import chladni_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out1, out2, out3 = m.chladni(
        ctx.n, ctx.n,
        note=float(p["note"]),
        amp=float(p["amp"]),
        dishradius=float(p["dishradius"]),
        reflectamt=float(p["reflectamt"]),
        linesharpness=float(p["linesharpness"]),
        spread=float(p["spread"]),
        mode=1.0 if p["mode"] == "snap" else 0.0,
        view_mode=0.0,
    )
    view = p["view"]
    if view == "field":
        return ctx.viz.vec_to_rgb(out2, 1.0)
    if view == "energy":
        return ctx.viz.tex_to_rgb(out3)
    return ctx.viz.tex_to_rgb(out1)
