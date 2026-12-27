"""tf_hatch cell adapter: renders tests/modules/tf_hatch/tf_hatch_mirror.py unmodified
(the Strokes style: tapered strokes along the structure axis of a tensor texture). Not the Max patch.

The Lines style keeps state between frames and is not offered here, nor is the brush inlet.
"""
import tf_hatch_mirror as m


def render(state, ctx):
    p = ctx.params
    out0, _out1 = m.chain(
        ctx.src,
        angle_offset=float(p["angle"]),
        length=float(p["length"]),
        grain=float(p["width"]),
        density=float(p["density"]),
        contrast=float(p["contrast"]),
        line=float(p["line"]),
        coh_floor=float(p["cohfloor"]),
    )
    return ctx.viz.tex_to_rgb(out0)


def init(ctx):
    return None  # stateless: stage_e1..e3 are pure per-frame functions of ctx.src
