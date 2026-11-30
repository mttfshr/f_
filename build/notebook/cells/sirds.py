"""sirds cell adapter: calls tests/modules/sirds/sirds_mirror.py unmodified (f_sirds, class P). Not the Max patch.

The mirror's 13-stage strip chain (1/13-wide strips: stage 0 tiles the pattern, stages 1..12
displace inside their own strip by the depth map's luma, scaled by depth_factor). The adapter
builds the pattern texture (inlet 0) itself: white-dot noise, blurred lightly and wrapped both
axes so stage 0's tiling is seamless, rolled horizontally a little every frame (the reference
doc's Key Findings: an animated pattern fuses better than frozen noise; a true roll keeps the
pattern periodic in x). ctx.src (kind scalar) is the depth texture (inlet 2, luma-read).
"""
import numpy as np

import sirds_mirror as m
import gpu_sim as g

_cache = {}


def _pattern(ctx, gain):
    """(n, n, 4) float32 pattern: seeded white-dot noise, 5-tap wrap blur in x and y, contrast-scaled
    about mid-gray, rolled horizontally with ctx.t so the dots animate (doc: animated pattern fuses)."""
    key = (ctx.n, ctx.seed)
    base = _cache.get(key)
    if base is None:
        rng = np.random.default_rng(ctx.seed)
        noise = rng.random((ctx.n, ctx.n, 4)).astype(np.float32)
        base = (np.roll(noise, 1, 0) + noise + np.roll(noise, -1, 0)) / np.float32(3.0)
        base = (np.roll(base, 1, 1) + base + np.roll(base, -1, 1)) / np.float32(3.0)
        _cache.clear()
        _cache[key] = base
    pat = np.clip(0.5 + (base - 0.5) * gain, 0.0, 1.0)
    shift = int(round(float(ctx.params["anim"]) * ctx.t)) % ctx.n
    return np.roll(pat, shift, axis=1)


def init(ctx):
    return None


def render(state, ctx):
    pattern = _pattern(ctx, float(ctx.params["gain"]))
    out = m.sirds_chain(pattern, ctx.src, depth_factor=float(ctx.params["depth_factor"]))
    return ctx.viz.tex_to_rgb(out)


def info(state, ctx):
    d = ctx.src[..., 0]
    return "depth %.2f..%.2f" % (float(d.min()), float(d.max()))
