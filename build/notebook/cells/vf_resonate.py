"""vf_resonate cell adapter: steps tests/modules/vf_resonate/vf_resonate_mirror.py unmodified.
Not the Max patch.

The module (f_vf_resonate) resamples the input along a vector-field walk and weights the taps
with a cosine-bandpass envelope (Resonant) or a geometric echo comb (Comb), then adds the
normalized layer on top of the source. Stateless per-frame: init returns None, render does all
the work. Echoes are fixed at 4, spacing at 3, and bypass 0.
"""
import vf_resonate_mirror as m


def _p(ctx):
    return dict(
        kernel=ctx.params["kernel"],
        walk=ctx.params["walk"],
        direction=0,            # both sides: center tap once, every other tap on both sides (G14)
        radius=float(ctx.params["radius"]),
        taps=int(min(max(round(float(ctx.params["taps"])), m.TAP_LO), m.TAP_HI)),
        freq=float(ctx.params["freq"]),
        decay=float(ctx.params["decay"]),
        spacing=3,
        echoes=4,
        echo_decay=0.5,
        angle=0.0,
        color_mix=float(ctx.params["color"]),
        gain=1.2,               # display push above the mirror's 0.8 default so the layer shows
        mix_pct=100.0,
        src_vecfield=1.0,       # the field input is connected (the vecfield source below)
        rmod=None, fmod=None,   # mod inlets unconnected: no-ops (FR-007)
    )


def init(ctx):
    return None


def render(state, ctx):
    out1, _layer = m.resonate(ctx.src, vec=ctx.src2, **_p(ctx))
    return ctx.viz.tex_to_rgb(out1)
