"""separate cell adapter: calls tests/modules/separate/separate_mirror.py unmodified.
Not the Max patch. Stateless: separate_stage(src, inks, ...) on the whole frame each render.

The module splits a color image into up to three spot-color plates plus a composite (f_separate doc):
coverage from mode (unmix = ridge least squares, nearest, project), gain then one clamp (FR-004),
plate i = coverage * ink color, composite = clamped sum, alpha from the source. Inks are HSL Params
per the 2026-11-14 revision; S and L are fixed here to the documented defaults, hue and a shared
gain are the sliders, mode and ink count are choices. No bypass control (brief rule).
"""
import numpy as np

import separate_mirror as m

# S and L defaults from docs/f-reference/f_separate.md params table (ink1_s=1, ink2_s=1, ink3_s=1;
# ink1_l=0.5, ink2_l=0.3, ink3_l=0.5); hues are the slider values.
INK_S = (1.0, 1.0, 1.0)
INK_L = (0.5, 0.3, 0.5)


def init(ctx):
    return None  # stateless


def render(state, ctx):
    p = ctx.params
    n_inks = int(p["inks"])
    hues = (float(p["hue1"]), float(p["hue2"]), float(p["hue3"]))
    inks = np.stack([m.hsl_to_rgb(h, INK_S[i], INK_L[i]) for i, h in enumerate(hues)])
    gain = float(p["gain"])
    out = m.separate_stage(ctx.src, inks, n_inks=n_inks, mode=str(p["mode"]),
                           gains=(gain, gain, gain))
    view = ["composite", "plate 1", "plate 2", "plate 3"].index(str(p["view"]))
    return ctx.viz.tex_to_rgb(out[view])
