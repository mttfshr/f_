"""dynamics cell adapter: steps tests/modules/dynamics/dynamics_mirror.py unmodified.

f_dynamics in four words: a dynamics-processor shader. One draw per frame via the
mirror's own `frame`; the state is the follower state (float32 (n, n, 4)) that the
module keeps in its own feedback chain. mode defaults to gate (most visibly
parameterised); the sidechain `second` input feeds gate/comp like the module's in1.
"""
import numpy as np
import dynamics_mirror as m

_DT_MS = 16.67   # one display frame at 60 Hz
_MODES = ("slew", "peak", "gate", "comp")


def init(ctx):
    return None   # first draw seeds from the input (mirror's own convention)


def step(state, ctx):
    src = ctx.src
    if src is None:
        return state
    side = ctx.src2
    p = ctx.params
    out0, _level2, _gate2, state = m.frame(
        src, side, state, _DT_MS,
        mode=str(p["mode"]) if p["mode"] in _MODES else "gate",
        connected=1.0,
        threshold=float(p["threshold"]),
        hysteresis=0.1,          # fixed small band; not offered as a control
        ratio=float(p["ratio"]),
        knee=float(p["knee"]),
        makeup=float(p["makeup"]),
        attack=float(p["attack"]),
        hold=float(p["hold"]),
        release=float(p["release"]),
    )
    # keep the module state and the processed image together: harness requires an
    # array state, so stack them along channels (0-3 mirror state, 4-7 out0)
    return np.concatenate([np.asarray(state, np.float32),
                           np.asarray(out0, np.float32)], axis=-1).astype(np.float32)


def render(state, ctx):
    if state is None:
        return np.zeros((ctx.n, ctx.n, 3), np.uint8)
    return ctx.viz.tex_to_rgb(state[..., 4:8])


def info(state, ctx):
    if state is None:
        return ""
    st = state[..., :4]
    # state B = level (gate/comp) or 0 (slew/peak); A = hold counter in ms
    lvl = float(np.mean(st[..., 2]))
    a = float(np.mean(st[..., 3]))
    if a > 1.0:
        return "level %.2f hold %.0f ms" % (lvl, a)
    return "level %.2f" % lvl
