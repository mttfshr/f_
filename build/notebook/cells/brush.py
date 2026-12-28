"""brush cell adapter: f_brush's built-in pictures (brushes.py) stamped along f_tf_hatch's strokes by
tests/modules/tf_hatch/tf_hatch_mirror.py unmodified.  Not the Max patch.

The square at top left is the brush; the rest is Hatch using it.
"""
import numpy as np

import brushes
import tf_hatch_mirror as m


def init(ctx):
    return {}


def _brush(p):
    a = brushes.BRUSHES[p["brush"]].astype(np.float32)
    a = 1 - a if p["invert"] == "on" else a
    out = np.ones(a.shape + (4,), np.float32)
    out[..., :3] = a[..., None]
    return out


def render(state, ctx):
    p = ctx.params
    key = (tuple(sorted(p.items())), ctx.src.tobytes())        # one frame is slow: draw only on a change
    if state.get("key") == key:
        return state["img"]
    tip = _brush(p)
    out0, _ = m.chain(ctx.src, length=float(p["length"]), grain=float(p["width"]), density=float(p["density"]),
                      contrast=float(p["contrast"]), texture=tip)
    img = ctx.viz.tex_to_rgb(out0).copy()
    k = max(32, ctx.n // 4)
    small = tip[::brushes.N // k, ::brushes.N // k][:k, :k]
    img[:k + 2, :k + 2] = 128
    img[1:k + 1, 1:k + 1] = ctx.viz.tex_to_rgb(small)
    state["key"], state["img"] = key, img
    return img
