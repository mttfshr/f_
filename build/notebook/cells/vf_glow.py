"""vf_glow cell adapter: steps tests/modules/vf_glow/vf_glow_mirror.py unmodified (f_vf_glow field-aligned glow). Not the Max patch.

One mirror stage per rendered frame (the real module is stateless, one pass per trigger). Display
defaults to the composite with mix_pct raised from the mirror default so the glow is visible at load;
the glow-layer view shows the isolated out1 layer. The direction control is a choice label; the
adapter maps it to the mirror's float (0 bidirectional, 1 forward, 2 backward).
"""
import numpy as np

import vf_glow_mirror as m

_DIR = {"bidir": 0.0, "forward": 1.0, "backward": 2.0}

# The module is stateless: glow_stage depends only on (params, src, vec). The
# notebook redraws the same picture every frame, so the two 48-step x 2-tap
# accumulations are recomputed from scratch only when an input texture or a
# parameter actually changes (checked by content, never by frame count).
_cache = {"key": None, "comp": None, "glow": None}


def _key(ctx):
    return (
        tuple(sorted(ctx.params.items())),
        hash(ctx.src.tobytes()) if ctx.src is not None else None,
        hash(ctx.src2.tobytes()) if ctx.src2 is not None else None,
        ctx.n,
    )


def init(ctx):
    _cache["key"] = None
    return None


def render(state, ctx):
    src = ctx.src
    vec = ctx.src2
    if src is None or vec is None:
        return np.zeros((ctx.n, ctx.n, 3), np.uint8)
    key = _key(ctx)
    if key != _cache["key"]:
        comp, glow = m.glow_stage(
            src, vec,
            radius=float(ctx.params["radius"]),
            falloff=float(ctx.params["falloff"]),
            gain=float(ctx.params["gain"]),
            mix_pct=float(ctx.params["mix"]),
            color_mix=float(ctx.params["color_mix"]),
            direction=_DIR[ctx.params["direction"]],
        )
        _cache.update(key=key, comp=comp, glow=glow)
    tex = _cache["glow"] if ctx.params["view"] == "glow" else _cache["comp"]
    return ctx.viz.tex_to_rgb(tex)
