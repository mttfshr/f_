"""vf_streak cell adapter: f_vf_streak NumPy mirror (tests/modules/vf_streak/vf_streak_mirror.py). Not the Max patch.

One frame of the streamline-smear: 8 backward steps along the vecfield, weighted source samples,
normalized. The second input (f_vecfield texture, R,G = v*0.5+0.5) feeds the mirror's vec inlet.
Display view picks the composite outlet (source blended toward source + streak*gain) or the
isolated streak layer. Stateless: render does everything.
"""
import vf_streak_mirror as m


def _stage(ctx):
    return m.streak_stage(
        ctx.src,
        ctx.src2,
        gain=float(ctx.params["gain"]),
        mix_pct=float(ctx.params["mix"]),
        length=float(ctx.params["length"]),
        falloff=float(ctx.params["falloff"]),
        color_shift=float(ctx.params["color_shift"]),
    )


def init(ctx):
    return None


def render(state, ctx):
    out1, out2 = _stage(ctx)
    return ctx.viz.tex_to_rgb(out1 if ctx.params["view"] == "composite" else out2)
