"""caustic cell adapter: steps tests/modules/caustic/scatter_mirror.py unmodified (f_caustic, sheets).

The mirror's ref_scatter does the module's math: a lattice of R x R glass-sample points displaced
through the vecfield, each splatted with a bilinear tent into a float32 capture at resolution R, then
the composite: upscale to the output size, tone curve (v/(1+v))^expo with v = capture * gain * 2 (the
codebox's internal k_sheets = 2.0), crossfade toward source + caustic by mix_pct. Not the Max patch.

Splat weight follows the module: weight = (capture / texsize)^2 per point, so the total deposited
light is independent of the point count (density is illuminance).
"""
import numpy as np

import scatter_mirror as m

EDGE_CODES = {"wrap": 1, "mirror": 2, "clamp": 3}   # code 0 (off) is the default branch


def init(ctx):
    return None


def render(state, ctx):
    n = ctx.n
    src = ctx.src
    field = ctx.src2

    up = int(ctx.params["density"])          # lattice points per output pixel, both axes (the module's
                                              # fixed setting is 2 per pixel)
    n_points = n * up                          # the lattice is n x n points; capture r is the output size
    gain = float(ctx.params["gain"])
    w = 1.0 / (up * up)                       # module's weight: (capture / source tex size)^2 per point
    cap = m.ref_scatter(src, field, float(ctx.params["scale"]), n_points, w, r=n,
                        edge=EDGE_CODES.get(ctx.params["edge"], 0))
    out = cap

    exposed = np.clip(m.tone(out, lev=gain * 2.0, expo=float(ctx.params["expo"])), 0.0, 1.0)
    mix = float(ctx.params["mix_pct"]) / 100.0
    wet = np.clip(src + exposed, 0.0, 1.0)
    comp = src * (1.0 - mix) + wet * mix
    if ctx.params["view"] == "caustic":
        return ctx.viz.tex_to_rgb(exposed)
    return ctx.viz.tex_to_rgb(comp)
