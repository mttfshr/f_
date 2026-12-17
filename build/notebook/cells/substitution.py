"""substitution cell adapter: calls tests/modules/substitution/substitution_mirror.py unmodified
(f_substitution). Not the Max patch.

Class G: no state; the drift clock is the frame counter at 60 frames per second.
"""
import substitution_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.substitution(
        sub_rule=int(p["rule"]),
        start_sym=int(p["start"] == "B"),
        sub_levels=int(p["levels"]),
        level_step=int(p["step"]),
        cells=int(p["cells"]),
        time_step=int(ctx.t * p["speed"] / 60),
        width=ctx.n,
        height=ctx.n,
    )
    return ctx.viz.tex_to_rgb(out)
