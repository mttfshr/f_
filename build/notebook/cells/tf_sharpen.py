"""tf_sharpen cell adapter: steps tests/modules/tf_sharpen/tf_sharpen_mirror.py unmodified.
Not the Max patch.

f_tf_sharpen is a stateless tensor processor: it decodes each pixel of an f_tensor outlet-0
texture, scales the eigengap by gamma while holding the trace fixed, and re-encodes raw.
Stateless (class P): all work happens in render from ctx.src. The mirror hard-codes a 32x32
grid (its module global nx, ny and H, W), so the render down-samples the ctx.n source to
32x32 with the mirror's own nearest(), runs one sharpen pass there, then the display
up-samples each channel back to n x n with nearest. The display is the shared
tensor_to_rgb on the up-sampled raw texture.
"""
import numpy as np
import tf_sharpen_mirror as m
import gpu_sim as g
import viz


def init(ctx):
    return None


def render(state, ctx):
    gam = float(ctx.params["sharpen"])
    small = g.nearest(ctx.src, m.nx, m.ny)
    out = m.sharpen(small, sharpen=gam)
    if ctx.n != m.H:
        big = g.texture(ctx.n, ctx.n)
        u = (np.arange(ctx.n, dtype=np.float32)[None, :] + 0.5) / ctx.n
        v = (np.arange(ctx.n, dtype=np.float32)[:, None] + 0.5) / ctx.n
        big = g.nearest(out, u, v)
    else:
        big = out
    return viz.tensor_to_rgb(big)
