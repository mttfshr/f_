"""phasemag cell adapter: calls tests/modules/phasemag/phasemag_mirror.py unmodified (f_phasemag). Not the Max patch.

Class P: swaps spectral magnitude and phase between the selected source (A) and a fixed second source (B),
both reduced to luma first, at the cell's own size.
"""
import phasemag_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.module(m.luma(ctx.src), m.luma(ctx.src2), window=p["window"] == "on", gain=float(p["gain"]),
                   hybrid_pct=float(p["hybrid"]), mix_pct=float(p["mix"]))
    return ctx.viz.tex_to_rgb(out[..., None].repeat(3, axis=2))
