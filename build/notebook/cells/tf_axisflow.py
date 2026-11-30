"""tf_axisflow cell adapter: renders tests/modules/tf_axisflow/tf_axisflow_mirror.py unmodified.

Class P (stateless processor). The mirror reads f_tf_tensormap outlet 1 (the packed tensor),
so the adapter computes it from the image input by calling the tf_tensormap mirror's tested
stages (Sobel stage_a, two smoothing stage_b passes, stage_c), exactly the module's real chain.
The optional per-pixel reference vecfield arrives as ctx.src2; the `refsrc` control picks the
constant `angle` direction or that field.
"""
import numpy as np
import tf_axisflow_mirror as m
import tf_tensormap_mirror as tm


_C = {"key": None, "packed": None}


def _packed(src, ctx):
    key = None if src is None else src.tobytes()
    c = _C
    if c["key"] is not None and c["key"] == key:
        return c["packed"]
    a = tm.stage_a(src)
    b = tm.stage_b(tm.stage_b(a, 3, 0), 3, 1)
    packed = tm.stage_c(b)[1]
    c["key"], c["packed"] = key, packed
    return packed


def init(ctx):
    # last output cached only for the one-line readout
    return {}


def render(state, ctx):
    packed = _packed(ctx.src, ctx)
    mode = 0 if ctx.params["mode"] == "along" else 1
    ref = None
    if ctx.params["refsrc"] == "field":
        ref = ctx.src2
    out = m.axisflow(packed,
                     angle=float(ctx.params["angle"]),
                     mode=mode,
                     gain=float(ctx.params["gain"]),
                     gate=float(ctx.params["gate"]),
                     width=float(ctx.n), height=float(ctx.n),
                     bypass=0.0, swap=False, ref=ref)
    state["out"] = out
    state["mag"] = float(np.mean(np.hypot(
        out[..., 0].astype(np.float64) - 0.5,
        out[..., 1].astype(np.float64) - 0.5)))
    view = str(ctx.params["view"])
    if view == "source":
        return ctx.viz.tex_to_rgb(ctx.src)
    return ctx.viz.vec_to_rgb(out)


def info(state, ctx):
    return "flow mean %.2f (units/short side)" % state.get("mag", 0.0)
