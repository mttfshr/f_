"""wc cell adapter: steps tests/modules/wc/wc_parity_mirror.py unmodified (f_wc, the Wilson-Cowan form-constant web). Not the Max patch.

License: GNU GPL v3 (not the CC BY-NC or MIT terms of the rest of the repo). A translation of code from Michael Rule's
webgpgpu (https://github.com/michaelerule/webgpgpu), GPLv3 per its README; provisional, see LICENSE.md in
https://github.com/mttfshr/f_ and https://www.gnu.org/licenses/gpl-3.0.html.

The solver grid runs at the cell size (the module fixes 1024; at smaller N the look is the
same, only the scale changes -- spike_fc_solver_size). Several mirror steps per displayed
frame form the pattern faster. The input texture is the pulse (Rec. 709 luma, Screen space).
Display is the mirror's retinal map (or the Cortical/unwrapped view).
"""
import numpy as np
import wc_parity_mirror as m


def _p(ctx):
    return (
        float(ctx.params["depth"]),
        float(ctx.params["period"]),
        float(ctx.params["grain"]),
        float(ctx.params["gain"]),
        float(ctx.params["mix"]),
        int(ctx.params["steps"]),
    )


def init(ctx):
    return m.seed_state(ctx.n, np.random.default_rng(int(ctx.seed)))


def step(state, ctx):
    depth, period, grain, gain, mix, steps = _p(ctx)
    pulse = None if ctx.src is None else ctx.src
    conn = mix if pulse is not None else 0.0
    simt = int(ctx.t * steps)
    for _ in range(steps):
        simt += 1
        s = m.s_pulse(simt, depth=depth, period=period, pulse=pulse,
                      conn=conn, mix=1.0, gain=gain, space=0.0, n=ctx.n)
        state = m.step(state, simt, grain=grain, s=s)
    return state


def render(state, ctx):
    view = 1 if ctx.params["view"] == "unwrapped" else 0
    out = m.encode(state, ctx.n, ctx.n, view)
    return ctx.viz.tex_to_rgb(out)


def info(state, ctx):
    return "E=%.3f I=%.3f" % (float(state[..., 0].mean()), float(state[..., 1].mean()))
