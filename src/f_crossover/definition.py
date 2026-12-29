"""
f_crossover -- definition.py

Spatial-frequency crossover: splits an image into a high, a mid and a low band with a blur ladder and recombines them
(Split: the sum, which equals the input; EQ: a gain per band). Spec, plan and tasks: .specify/stable/f_crossover/.

Chain (a pure forward chain, no feedback, no frame delay; FR-010): source -> level 1 (3 horizontal then 3 vertical blur pix, each
doing two cascade passes; blur at sigma_hm) -> level 2 (6 pix, blur by the extra sigma, the coarsest blur is the low band) -> split
= 13 pix.
Every blur stage is the same template (src/f_crossover/stages.py, codebox_blur.gen) with the axis, the stage index and the
level baked in; each computes its own pass sigma from the two dials and the render width (closed form, no state), so a
stage with nothing left to blur copies its input. The split stage (primary) reads the source, level 1 and level 2:
out0 processed, out1 high, out2 mid, out3 low (all float32; bands signed and unclamped, alpha 1).

All pix are `@adapt 0 @type float32`, sized by `render_dim` (the render size, Matt 2026-10-30). Bypass is the codebox
Param `bypass_gate` on every stage (never native @bypass): the split stage puts the source on all four outlets and the
blur stages skip their work.
"""
from pathlib import Path
import sys

_HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(_HERE))
import stages  # noqa: E402

_ATTRS = "@adapt 0 @dim 256 256 @type float32"
_BLUR = []        # (id, level, axis, k) in chain order
for _lv, _pre in ((1, "a"), (2, "b")):
    for _ax, _s in ((0, "h"), (1, "v")):
        for _k in range(stages.N_STAGES):
            _BLUR.append((f"{_pre}{_k}{_s}", _lv, _ax, _k))
_BLUR_IDS = [b[0] for b in _BLUR]

patcher = {
    "name":               "f_crossover",
    "prefix":             "crossover",
    "object_name":        "#0_crossover_split",
    "title":              "Crossover",
    "archetype":          "processor",
    "bypass_mode":        "param",
    "bypass_target":      _BLUR_IDS + ["split"],

    "presentation_width":  190,
    "presentation_height": 162,

    "outlets": [
        {"comment": "processed",
         "hint": "Split: high + mid + low, which equals the input. EQ: the three bands scaled by their gains and added, "
                 "clamped to 0 to 1. Bypass: the source"},
        {"comment": "low", "color": [0.6196078431372549, 0.9529411764705882, 0.6588235294117647, 1.0],
         "hint": "The broad shapes: the second (coarsest) blur itself, the residual, times the Low gain in Split mode. Float32. Bypass: the source"},
        {"comment": "mid", "color": [0.6196078431372549, 0.9529411764705882, 0.6588235294117647, 1.0],
         "hint": "Between the two crossovers: first blur minus second blur. Times the Mid gain. Signed float32, unclamped; with Norm on, offset by +0.5. Bypass: the source"},
        {"comment": "high", "color": [0.6196078431372549, 0.9529411764705882, 0.6588235294117647, 1.0],
         "hint": "The finest detail: source minus the first blur. Times the High gain. Signed float32, unclamped, +0.5 with Norm on (negative where the pixel is "
                 "darker than its surroundings); downstream char modules clip the negative half. Bypass: the source"},
    ],

    "params": [
        {"name": "gain_low", "type": "float", "min": 0.0, "max": 4.0, "default": 1.0, "label": "Low",
         "hint": "Gain on the low band, a linear multiplier; scales its band outlet in both modes, and the band in the EQ composite (1 = unchanged, 0 = removed, 4 = four times)"},
        {"name": "gain_mid", "type": "float", "min": 0.0, "max": 4.0, "default": 1.0, "label": "Mid",
         "hint": "Gain on the mid band, a linear multiplier; scales its band outlet in both modes, and the band in the EQ composite (1 = unchanged, 0 = removed, 4 = four times)"},
        {"name": "gain_high", "type": "float", "min": 0.0, "max": 4.0, "default": 1.0, "label": "High",
         "hint": "Gain on the high band, a linear multiplier; scales its band outlet in both modes, and the band in the EQ composite (1 = unchanged, 0 = removed, 4 = four times). "
                 "Above 1 sharpens"},
        {"name": "mode", "type": "menu", "options": ["Split", "EQ"], "default": 0, "label": "Mode",
         "hint": "Only the processed outlet differs. Split: the plain sum of the bands, which equals the input. EQ: the bands "
                 "scaled by their gains and added, clamped to 0 to 1. The band outlets are scaled by their gains in both modes"},
        {"name": "crossover_low", "type": "float", "min": 5.0, "max": 128.0, "default": 8.0, "exponent": 2.0,
         "label": "Low X", "widget": "numbox", "pix_target": _BLUR_IDS, "pix_shared_attrui": True,
         "hint": "Crossover between the low and mid bands, in cycles per frame width (a pattern with this many stripes "
                 "across the frame is split half and half). The same value looks the same at any render size. "
                 "The two crossovers are ordered if you cross them"},
        {"name": "crossover_high", "type": "float", "min": 5.0, "max": 128.0, "default": 32.0, "exponent": 2.0,
         "label": "High X", "widget": "numbox", "pix_target": _BLUR_IDS, "pix_shared_attrui": True,
         "hint": "Crossover between the mid and high bands, in cycles per frame width. Higher = finer detail counts "
                 "as high band. Equal crossovers leave the mid band empty"},
        {"name": "norm_on", "type": "header_toggle", "min": 0.0, "max": 1.0, "default": 0.0, "header_label": "Norm",
         "hint": "On: adds 0.5 to the two signed band outlets (mid and high) so their negative half survives a char module "
                 "downstream: 0.5 is zero detail. The low band is never negative and is left alone. With Norm on the bands "
                 "no longer sum to the input"},
        {"name": "bypass", "type": "bypass"},

        # Driven by Vsynth's render size (`render_dim`), by the bypass jsui
        {"name": "width",  "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "inlet_comment": "texture",
    "inlet_fanout": {"texture": [["a0h", 0], ["split", 0]]},

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": _BLUR_IDS,
        "size_stages":  _BLUR_IDS + ["split"],
    },

    "pix_chain": (
        [{"id": i, "name": f"#0_crossover_{i}", "gen_code": stages.render_blur(ax, k, lv),
          "n_inlets": 1, "n_outlets": 1, "pix_attrs": _ATTRS, "primary": False}
         for (i, lv, ax, k) in _BLUR]
        + [{"id": "split", "name": "#0_crossover_split", "gen": "codebox_split.gen", "n_inlets": 3, "n_outlets": 4,
            "pix_attrs": _ATTRS, "primary": True}]
    ),
    "pix_wires": (
        [[_BLUR_IDS[j], 0, _BLUR_IDS[j + 1], 0] for j in range(len(_BLUR_IDS) - 1)
         if j != 2 * stages.N_STAGES - 1]
        + [[f"a{stages.N_STAGES - 1}v", 0, "b0h", 0], [f"a{stages.N_STAGES - 1}v", 0, "split", 1],
           [f"b{stages.N_STAGES - 1}v", 0, "split", 2]]
    ),
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "mode.ctl": {"presentation_rect": [4.0, 100.0, 45.0, 15.0]},
    "mode.label": {"presentation_rect": [1.5, 82.0, 50.0, 18.0]},
    "crossover_low.ctl": {"presentation_rect": [56.0, 100.0, 34.0, 15.0]},
    "crossover_low.label": {"presentation_rect": [48.0, 82.0, 50.0, 18.0]},
    "crossover_high.ctl": {"presentation_rect": [96.0, 100.0, 34.0, 15.0]},
    "crossover_high.label": {"presentation_rect": [88.0, 82.0, 50.0, 18.0]},
}
# END overrides

# Collapsible drawing under the panel (2026-12-16, build/spec.md "panel_graph")
patcher["panel_graph"] = {"kind": "crossover", "height": 100}

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 4,
    "graph_top": True,
    "menus": ["mode"],
    "rows": [["gain_low", "gain_mid", "gain_high"], ["crossover_low", "crossover_high"]],
}
