"""splitscreen cell adapter: calls tests/modules/splitscreen/splitscreen_mirror.py unmodified (f_splitscreen).
Not the Max patch.

Class P. Pictures: A and B are the two chosen input pictures, C and D two fixed built-in ones. `angle` turns both
Angle lines together (the module has one dial per line). `profile` stands in for the module's ring-profile inlet;
spiral and noise drift with the frame count, stripes scroll outward. Radius, Feather and Fit's two-line forms are
fixed or folded into `split` to stay within eight controls.
"""
import numpy as np

import splitscreen_mirror as m
import sources

AXES = {"X": 0, "Y": 1, "XY": 2, "XY fit": 2}
MODES = {"Rect": 0, "Angle": 1, "Ring": 2}


def init(ctx):
    return None


def _profile(kind, n, t):
    if kind == "even rings":
        return None
    c = (np.arange(n, dtype=np.float32) + 0.5) / n
    u, v = np.meshgrid(c, c, indexing="xy")          # across = radius, down = angle
    if kind == "stripes":
        val = (u - t / 240.0) % 1.0
    elif kind == "spiral":
        val = (u + v - t / 240.0) % 1.0
    else:                                            # noise, turning about the pivot
        val = sources.get("image", "noise", n)[..., 0]
        val = np.roll(val, int(t // 2) % n, axis=0)
        val = np.clip((val - 0.5) * 2.2 + 0.5, 0, 1)
    out = np.ones((n, n, 4), np.float32)
    out[..., 0] = np.clip(val, 0, 0.999)
    return out


def render(state, ctx):
    p = ctx.params
    n = ctx.n
    mode = MODES[p["mode"]]
    imgs = [ctx.src, ctx.src2, sources.get("image", "gradient", n), sources.get("image", "noise", n),
            _profile(p["profile"], n, ctx.t) if mode == 2 else None]
    comp, _ = m.split(imgs, mode=mode, axes=AXES[p["split"]], fit=int(p["split"] == "XY fit"),
                         split_x=p["x"], split_y=p["y"], angle1=p["angle"] % 360, angle2=(p["angle"] + 270) % 360,
                         rings=int(p["rings"]), ring_r=ctx.fixed["radius"], feather=ctx.fixed["feather"],
                         gap=p["gap"], gap_color=(0.0, 0.0, 0.0, 1.0), src_a=1, src_b=1, src_c=1, src_d=1)
    return ctx.viz.tex_to_rgb(comp)
