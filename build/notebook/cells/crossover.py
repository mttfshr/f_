"""crossover cell adapter: calls tests/modules/crossover/crossover_mirror.py unmodified (f_crossover). Not the Max patch.

Uses the shipped chain crossover_a2 (scheme A2, the GPU cascade pass for pass). crossovers are cycles
per frame width (the Low X / High X dials); gains weight the bands: the band outlets in both modes and
the composite in EQ mode. norm (the +0.5 band offset) is not offered as a control and stays 0.
Band views map a signed band b to 0.5 + b / 2.
The default gain is non-neutral on mid so the EQ composite differs from the input at load: in Split
(and in EQ at gain 1) the composite telescopes back to the input and the crossovers would look dead.
"""
import crossover_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    crossovers = (float(p["lowx"]), float(p["highx"]))
    gains = (float(p["low"]), float(p["mid"]), float(p["high"]))
    mode = "eq" if p["mode"] == "eq" else "split"
    out0, low, mid, high = m.crossover_a2(ctx.src, crossovers, mode, gains, n_passes=m.N_STAGES, norm=0.0)
    view = p["view"]
    if view == "low":
        return ctx.viz.tex_to_rgb(low)
    if view == "mid":
        return ctx.viz.signed_to_rgb(mid[..., :3], 2.0)
    if view == "high":
        return ctx.viz.signed_to_rgb(high[..., :3], 2.0)
    if view == "bands":
        # The three bands on separate channels around gray: low as brightness, mid green around 0.5,
        # high blue around 0.5 (a display choice only).
        return ctx.viz.tex_to_rgb(low[..., :3] + 0.5 - 0.5 * mid[..., :3] + 0.5 * high[..., :3])
    return ctx.viz.tex_to_rgb(out0)
