"""
f_blend -- definition.py

Photoshop / Affinity blend modes of two textures, float32, one pass: inlet 0 the base, inlet 1 the blend layer, a 27-entry
`mode` menu, `mix_pct` as the layer's opacity, `range` Clamp or Unbounded. Spec, plan, tasks: .specify/f_blend/.
Mirror: tests/modules/blend/blend_mirror.py (Phase 0, 11/11). Formulas: W3C Compositing and Blending Level 1 for the 16 W3C
modes; the others are spec table G4 (Pin Light, Hard Mix, Darker / Lighter Color unverified against Adobe).

One pix (`@adapt 0 @type float32`, sized by `render_dim`), driving_inlet: in1 the base, in2 the blend layer, each with its own
vs_inState (src_blend = 1 when inlet 1 is connected; nothing connected gives the base). Bypass is the codebox Param
`bypass_gate` (the base on the outlet). Ports are 0-indexed: inlet 0 base, inlet 1 blend layer, outlet 0 result.
"""
from pathlib import Path

_HERE = Path(__file__).resolve().parent

MODES = [
    "Normal", "Dissolve", "Darken", "Multiply", "Color Burn", "Linear Burn", "Darker Color",
    "Lighten", "Screen", "Color Dodge", "Linear Dodge (Add)", "Lighter Color",
    "Overlay", "Soft Light", "Hard Light", "Vivid Light", "Linear Light", "Pin Light", "Hard Mix",
    "Difference", "Exclusion", "Subtract", "Divide",
    "Hue", "Saturation", "Color", "Luminosity",
]

patcher = {
    "name":          "f_blend",
    "prefix":        "blend",
    "object_name":   "#0_blend_pix",
    "title":         "Blend",
    "archetype":     "processor",
    "driving_inlet": True,
    "bypass_mode":   "param",

    "presentation_width":  190,
    "presentation_height": 100,

    "codebox":   (_HERE / "codebox_blend.gen").open(newline="").read(),
    "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
    "render_dim": {"size_stages": ["primary"]},

    "outlets": [
        {"comment": "blended texture",
         "hint": "The base (inlet 0) blended with the blend layer (inlet 1) by the chosen mode, at the opacity set by Mix. "
                 "Float32; clamped to 0..1 unless Range is Unbounded. Nothing on inlet 1: the base. Bypass: the base"},
    ],

    "mod_inlets": [
        {"label": "base texture", "vs_instate": True},
        {"label": "blend layer texture (none = base unchanged)", "vs_instate": True, "state_param": "src_blend"},
    ],

    "params": [
        {"name": "mode", "type": "menu", "options": MODES, "default": 0, "label": "Mode",
         "hint": "The blend mode, in Photoshop's order. Normal, Darken to Color Dodge and Overlay to Exclusion follow the W3C "
                 "Compositing and Blending formulas (Soft Light is the W3C form). Linear Burn / Dodge / Light, Vivid Light, "
                 "Pin Light, Hard Mix, Subtract and Divide are per channel; Darker / Lighter Color pick a whole pixel by luma; "
                 "Hue, Saturation, Color and Luminosity work on a luma / chroma split. Dissolve takes the blend layer's pixel "
                 "at random places, as many as Mix says"},
        {"name": "mix_pct", "route_name": "mix", "type": "float", "min": 0.0, "max": 100.0, "default": 100.0,
         "label": "Mix", "widget": "numbox",
         "hint": "Opacity of the blend layer in percent: 0 is the base, 100 the full mode result. In Dissolve it is the "
                 "share of pixels taken from the blend layer"},
        {"name": "range_mode", "type": "menu", "options": ["Clamp", "Unbounded"], "default": 0, "label": "Range",
         "hint": "Clamp: the result is held to 0..1 (Photoshop's behavior). Unbounded: no clamp, so Linear Dodge sums above "
                 "1 and Subtract below 0 survive for later modules (Divide by black becomes very large). The Hue, "
                 "Saturation, Color and Luminosity modes stay in range either way"},
        {"name": "dissolve_seed", "type": "float", "min": 0.0, "max": 100.0, "default": 0.0, "label": "Seed",
         "widget": "numbox",
         "hint": "Dissolve only: changes the random pattern. The pattern is fixed in time and depends on the render size"},
        {"name": "bypass", "type": "bypass"},

        # Driven by vs_inState (1 = inlet 1 connected) and by the bypass jsui
        {"name": "src_blend", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    # Mode needs a wide menu ("Linear Dodge (Add)"); Range beside it; Mix and Seed on a second row (Claude, offline, unlooked-at)
    "mode.ctl": {"presentation_rect": [4.0, 38.0, 110.0, 15.0]},
    "mode.label": {"presentation_rect": [-7.5, 20.0, 50.0, 18.0]},
    "range_mode.ctl": {"presentation_rect": [122.0, 38.0, 62.0, 15.0]},
    "range_mode.label": {"presentation_rect": [116.5, 20.0, 50.0, 18.0]},
    "mix_pct.ctl": {"presentation_rect": [4.0, 74.0, 34.0, 15.0]},
    "mix_pct.label": {"presentation_rect": [-7.5, 56.0, 50.0, 18.0]},
    "dissolve_seed.ctl": {"presentation_rect": [78.0, 74.0, 34.0, 15.0]},
    "dissolve_seed.label": {"presentation_rect": [66.5, 56.0, 50.0, 18.0]},
}
# END overrides
