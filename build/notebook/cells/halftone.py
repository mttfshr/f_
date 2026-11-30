"""halftone cell adapter: calls tests/modules/halftone/halftone_mirror.py unmodified (stateless per-frame screens). Not the Max patch.

One angle dial feeds angles[2] (the B plate's angle): that is the angle the Single path uses, so it is the
audible knob in both modes; in channels mode it rotates only the third plate while the other two keep the
mirror defaults (15, 75). The seed is fixed at init so a reseed moves the Random dither hash and the
jittered dots. Blue is not offered: its thresholds come from package/media/f_bluenoise64.jxf, which the
bundle does not ship (the mirror raises FileNotFoundError on it here).
"""
import halftone_mirror as m


def _kw(ctx, state):
    return dict(
        screen=str(ctx.params["screen"]),
        pitch=float(ctx.params["pitch"]),
        angles=(15.0, 75.0, float(ctx.params["angle"])),
        softness=float(ctx.params["softness"]),
        shape=float(ctx.params["shape"]),
        jitter=float(ctx.params["jitter"]),
        level=float(ctx.params["level"]),
        plate_mode=str(ctx.params["plate_mode"]),
        seed=int(state["seed"]),
        bayer_read="cell",
        levels=2,
    )


def init(ctx):
    return {"seed": int(ctx.seed)}


def step(state, ctx):
    return state


def render(state, ctx):
    import numpy as np
    out = m.halftone_stage(ctx.src, **_kw(ctx, state))
    if out is None:
        return np.zeros((ctx.n, ctx.n, 3), dtype=np.uint8)
    return ctx.viz.tex_to_rgb(out)


def info(state, ctx):
    k = str(ctx.params["screen"])
    return "%s screen, pitch %.3f fh = %.1f texels" % (k, float(ctx.params["pitch"]), float(ctx.params["pitch"]) * ctx.n)
