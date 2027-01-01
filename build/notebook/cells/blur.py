"""blur cell adapter: calls tests/modules/blur/blur_mirror.py unmodified (f_blur). Not the Max patch.

Class P. `dots` is a picture made here, red and green dots drifting on black, so Charge has two kinds to show.
"""
import numpy as np

import blur_mirror as m


def init(ctx):
    rng = np.random.default_rng(7)
    return dict(at=rng.random((24, 2)), way=rng.normal(size=(24, 2)))


def _dots(state, ctx):
    n = ctx.n
    c = (np.arange(n, dtype=np.float32) + 0.5) / n
    u, v = np.meshgrid(c, c, indexing="xy")
    out = np.zeros((n, n, 4), np.float32)
    out[..., 3] = 1
    pos = (state["at"] + state["way"] * ctx.t / 60.0 * 0.03) % 1.0
    for k, (x, y) in enumerate(pos):
        cover = np.clip((0.014 - np.hypot(u - x, v - y)) * n + 0.5, 0, 1)
        out[..., k % 2] = np.maximum(out[..., k % 2], cover)      # even dots red, odd green
    return out


def render(state, ctx):
    p = ctx.params
    src = _dots(state, ctx) if p["picture"] == "dots" else ctx.src
    return ctx.viz.tex_to_rgb(m.blur(src, width=p["width"], gain=p["gain"], charge=int(p["charge"] == "on")))
