"""wavetable cell adapter: draws tests/modules/wavetable/wavetable_mirror.py unmodified.

Class G, stateless generator: one `wavetable()` draw per frame. The scanned table is plain
data built here in the adapter (64-wide wave rows), so tableB is a horizontally mirrored copy
of tableA and Blend crossfades the wave with its reverse. Position advances slowly with ctx.t
so the picture moves on its own.
"""
import numpy as np

import wavetable_mirror as m

F32 = np.float32
TW = 64


def _tables(mode):
    if mode == "additive":
        k = np.arange(1, TW + 1, dtype=np.float64)
        rows = np.stack([k ** -1.0, (k % 2) / k, k ** -2.0, (k <= TW // 2) / k])
    else:
        x = (np.arange(TW, dtype=np.float64) + 0.5) / TW
        rows = np.stack([0.5 + 0.5 * np.sin(2 * np.pi * x),       # sine
                         1 - 2 * np.abs(x - 0.5),                 # triangle
                         x,                                       # saw
                         (x < 0.5).astype(np.float64)])           # pulse
    t = np.zeros((4, TW, 4), F32)
    t[..., 0] = rows.astype(F32)
    t[..., 3] = F32(1)
    return t


def init(ctx):
    return None


def render(state, ctx):
    n = ctx.n
    pos = float(np.mod(float(ctx.params["position"]) + ctx.t / 600.0, 1.0))
    mode = ctx.params["mode"]
    ta = _tables(mode)
    tb = ta[:, ::-1].copy()                       # horizontally mirrored table: blend reverses wave direction
    zeros = np.zeros((n, n), F32)
    o0, _o1 = m.wavetable(n, n, ta, tb,
                          zeros, zeros, zeros, zeros,
                          freq=float(ctx.params["freq"]),
                          rotation=float(ctx.params["rotation"]),
                          position=pos,
                          blend=float(ctx.params["blend"]),
                          harmonics=int(ctx.params["harmonics"]),
                          table_pol=ctx.params["polarity"])
    return ctx.viz.tex_to_rgb(o0)
