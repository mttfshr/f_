# f_tf_strain patcher definition
# Input to build/build_patcher.py.  Spec, plan, tasks: .specify/stable/f_tf_strain/.  Created 2026-12-24.
#
# A vecfield in, a tensor out: where the flow stretches and squeezes.  Four stages (plan "Shape"):
#   vecfield -> vs_inState -> a (in 2);  r draw -> a (in 1)
#   a out 1 -> bh -> bv -> c (in 1);     a out 2 (spreading, spin) -> c (in 2);     c -> the four outlets
# c is the primary, so the outlets and the bypass Param come from it with no hand-written cords.  The texture inlet
# goes only to `a` (inlet_fanout), and `r draw` keeps the chain rendering neutral with nothing connected.
# `dim` reads 1 in a live pix, so the size comes through render_dim.

_PIX = "@adapt 0 @dim 256 256 @type float32"


def _stage(i, n_in, n_out, primary=False):
    return {"id": i, "name": f"#0_strain_{i}", "gen": f"codebox_{i}.gen", "n_inlets": n_in, "n_outlets": n_out,
            "pix_attrs": _PIX, "primary": primary}


patcher = {
    "name":        "f_tf_strain",
    "prefix":      "strain",
    "object_name": "#0_strain_c",
    "title":       "Strain",
    "archetype":   "processor",
    "in_type":     "vec",
    "bypass_mode": "param",

    "presentation_width":  133,
    "presentation_height": 150,

    "inlet_comment": "vecfield: the flow to read / control",
    "inlet_fanout":  {"texture": [["a", 1]], "state": ["a"], "state_param": "src_vecfield"},
    "draw_triggers": ["a"],

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": {"width": ["a", "bh"], "height": ["a", "bh", "bv"]},
        "size_stages":  ["a", "bh", "bv", "c"],
    },

    "pix_chain": [_stage("a", 2, 2), _stage("bh", 1, 1), _stage("bv", 1, 1), _stage("c", 2, 4, primary=True)],
    "pix_wires": [["a", 1, "c", 1], ["a", 0, "bh", 0], ["bh", 0, "bv", 0], ["bv", 0, "c", 0]],

    "outlets": [
        {"type": "tensor", "comment": "tensor (raw Jxx, Jxy, Jyy)", "color": [0.85, 0.55, 0.2, 1.0],
         "hint": "Raw tensor for Hatch, Glyph, Smooth, Sharpen and Aniso Blur. Strength is how fast the flow stretches, spreads or gathers. Neutral = (0, 0.5, 0, 1)."},
        {"type": "tensor", "comment": "tensor packed (cos2t, sin2t, strength, directionality)", "color": [0.85, 0.35, 0.55, 1.0],
         "hint": "For Axis Flow, or as mattes: B is strength (0-1), A is how one-directional the stretch is. The angle is doubled, so R and G are not a vecfield. Neutral = (0.5, 0.5, 0, 0)."},
        {"type": "texture", "comment": "spreading (gray, 0.5 = none)",
         "hint": "Brighter than 0.5 where the flow spreads, darker where it gathers. Scaled by Gain, not averaged."},
        {"type": "texture", "comment": "spin (gray, 0.5 = none)",
         "hint": "Brighter than 0.5 where the flow turns clockwise, darker where it turns counterclockwise. Scaled by Gain, not averaged."},
    ],

    "params": [
        {"name": "axis", "type": "menu", "options": ["Stretch", "Squeeze"], "default": 0, "label": "Axis", "pix_target": "c",
         "hint": "Which way marks lie: along the direction the flow stretches, or along the one it squeezes (90 degrees apart)"},
        {"name": "gain", "type": "float", "widget": "numbox", "min": 0.0, "max": 4.0, "default": 0.2, "exponent": 3.0, "label": "Gain", "pix_target": "c",
         "hint": "Strength of the tensor, spreading and spin. Doesn't change direction. Raise it for slow flows"},
        {"name": "size", "type": "float", "min": 0.002, "max": 0.05, "default": 0.008, "exponent": 2.0, "label": "Size", "pix_target": "a",
         "hint": "How far apart the flow is read, as a fraction of the frame height. Low follows fine detail; high reads only broad movement"},
        {"name": "average", "type": "float", "min": 0.0, "max": 0.08, "default": 0.03, "exponent": 2.0, "label": "Average",
         "pix_target": ["bh", "bv"],
         "hint": "How far neighboring readings are blended, as a fraction of the frame height. 0 gives every place one clear direction; higher lets marks loosen where directions disagree"},
        {"name": "floor_amt", "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.1, "label": "Floor",
         "route_name": "floor", "pix_target": "c",
         "hint": "Hides stretch weaker than this, fading in up to twice this. Measured after Gain; 0 shows everything"},
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "src_vecfield", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}

# Menu on top, then the dials, then the number box (spec D5).
patcher["overrides"] = {
    "bypass_jsui":     {"presentation_rect": [109.0, 5.0, 18.0, 12.0]},
    "axis.label":      {"presentation_rect": [-4.0, 22.0, 40.0, 18.0]},
    "axis.ctl":        {"presentation_rect": [36.0, 24.0, 60.0, 15.0]},
    "gain.label":      {"presentation_rect": [-3.5, 42.0, 50.0, 18.0]},
    "gain.ctl":        {"presentation_rect": [8.0, 60.0, 27.0, 43.0]},
    "size.label":      {"presentation_rect": [41.5, 42.0, 50.0, 18.0]},
    "size.ctl":        {"presentation_rect": [53.0, 60.0, 27.0, 43.0]},
    "average.label":   {"presentation_rect": [89.5, 42.0, 44.0, 18.0]},
    "average.ctl":     {"presentation_rect": [98.0, 60.0, 27.0, 43.0]},
    "floor_amt.label": {"presentation_rect": [-4.0, 125.0, 40.0, 18.0]},
    "floor_amt.ctl":   {"presentation_rect": [36.0, 127.0, 34.0, 15.0]},
}

patcher["glyph_strips"] = [
    {"y": 103.0, "glyphs": [("gain", "gain_bar", 7.5), ("size", "dash_reach", 52.5), ("average", "feather", 97.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "menus": ["axis"],
    "rows": [["size", "average"], ["floor_amt"]],
    "glyphs": {"floor_amt": "threshold"},
}
