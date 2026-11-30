"""vf_stamp cell adapter: class P stateless stamp, importing tests/modules/vf_stamp/vf_stamp_mirror.py unmodified. Not the Max patch.

The module's gate is a held inlet (env += (gate - env) * k, snap below 0.001, per
docs/f-reference/f_vf_stamp.md); the notebook has no held press, so the gate is a
slider (default 1: a press held from load, the ink and push fade in over `release`
frames and stay on) and the Strike button is a one-frame retrigger for a tap
release tail. Coverage, ink and the in1-empty impulse field are the mirror's
stamp_stage, which reads the stamp texture every frame, so a moving source paints.

The default `mix` view composites the ink outlet with a green/red highlight of the
impulse vector (display only), so both the ink and the push are visible at once;
`ink` and `vec` show one outlet each.
"""

import numpy as np

import vf_stamp_mirror as m


def init(ctx):
    # Only the patcher-side envelope lives here; the stage itself keeps nothing (class P).
    return {"env": 0.0}


def step(state, ctx):
    gate = float(ctx.params["gate"])
    if ctx.event is not None and ctx.event == "strike":
        gate = 1.0
    release = float(ctx.params["release"])
    k = 1.0 if release <= 0 else 1.0 - float(np.exp(-1.0 / release))
    env = state["env"] + (gate - state["env"]) * k
    if env < 0.001:
        env = 0.0             # idle outputs stay exact (module rule)
    state["env"] = float(env)
    return state


def render(state, ctx):
    p = ctx.params
    env = state["env"]
    if env <= 0.0:            # idle: exact neutral outputs, no work
        n = ctx.n
        out0 = np.zeros((n, n, 4), np.float32)
        out1 = np.zeros((n, n, 4), np.float32)
        out0[..., 3] = 1.0
        out1[..., 0:2] = 0.5
        out1[..., 3] = 1.0
    else:
        out0, out1 = m.stamp_stage(
            ctx.src, None,
            threshold=float(p["threshold"]),
            softness=float(p["softness"]),
            amount=float(p["amount"]),
            force=float(p["force"]),
            env=env,
            src_vec=0.0,
            bypass_gate=0.0,
            src_stamp=1.0,
            field="diff",
            reach=1,
            rim=float(p["rim"]),
        )

    if p["view"] == "vec":
        return ctx.viz.vec_to_rgb(out1)
    if p["view"] == "ink":
        return ctx.viz.tex_to_rgb(out0)
    # mix (default): ink plus a green/red push highlight from the impulse vector.
    vx, vy = m.decode(out1)
    rgb = ctx.viz.tex_to_rgb(out0).astype(np.float32)
    rgb[..., 1] += 110.0 * np.clip(vx, 0.0, 1.0)
    rgb[..., 0] += 110.0 * np.clip(vy, 0.0, 1.0)
    return np.clip(rgb, 0, 255).astype(np.uint8)


def info(state, ctx):
    return f"env {state['env']:.3f}"
