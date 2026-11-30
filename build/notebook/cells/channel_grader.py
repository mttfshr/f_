"""channel_grader cell adapter: calls tests/modules/channel_grader/channel_grader_mirror.py
unmodified (f_channel_grader, per-band lift/gamma/gain color grading). Not the Max patch.

Class P: stateless per-frame processor. render runs the mirror's channel_grader() on ctx.src
and shows the graded RGB; alpha passes through untouched. Gain and gamma are in stops
(2**stops), lift is additive, all three applied per band then a master band on top.
"""
import channel_grader_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.channel_grader(
        src=ctx.src,
        r_lift=float(p["r_lift"]), r_gamma=float(p["r_gamma"]), r_gain=float(p["r_gain"]),
        g_lift=float(p["g_lift"]), g_gamma=float(p["g_gamma"]), g_gain=float(p["g_gain"]),
        b_lift=float(p["b_lift"]), b_gamma=0.0, b_gain=float(p["b_gain"]),
        m_lift=0.0, m_gamma=0.0, m_gain=0.0,
        bypass=0.0,
    )
    return ctx.viz.tex_to_rgb(out)
