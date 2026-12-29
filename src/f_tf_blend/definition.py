# f_tf_blend patcher definition
# Input to build/build_patcher.py.  Spec, plan, tasks: .specify/stable/f_tf_blend/.  Created 2026-12-24.
#
# Two tensors in, one out: B blended onto A by Fill, Add, Direction or Turn.  The tensor sibling of f_blend.  One stage:
#   r draw -> blend (in 1);  inlet 0, tensor A and messages -> vs_inState -> blend (in 2);  inlet 1, tensor B -> vs_inState -> (in 3);
#   inlet 2, picture for In 2 -> vs_inState -> (in 4), its flag -> src_pic;  blend -> the two outlets
# An empty tensor inlet is told by content in the codebox (plan ADR-2), so A and B need no flag.

patcher = {
    "name":        "f_tf_blend",
    "prefix":      "tfblend",
    "object_name": "#0_tfblend_pix",
    "title":       "Tensor Blend",
    "archetype":   "processor",
    "in_type":     "tensor",
    "bypass_mode": "param",

    "presentation_width":  133,
    "presentation_height": 128,

    "inlet_comment": "tensor A, raw: the base / control",
    "inlet_fanout":  {"texture": [["blend", 1]]},
    "draw_triggers": ["blend"],
    "mod_inlets": [
        {"type": "tensor", "label": "tensor B, raw: the layer (none = A alone)", "fanout": [["blend", 2]]},
        {"type": "texture", "label": "picture that scales the In 2 dial (optional): bright = full, black = A alone", "fanout": [["blend", 3]], "state_param": "src_pic"},
    ],

    "render_dim": {"size_stages": ["blend"]},

    "pix_chain": [{"id": "blend", "name": "#0_tfblend_pix", "gen": "codebox_blend.gen", "n_inlets": 4, "n_outlets": 2,
                   "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": True}],
    "pix_wires": [],

    "outlets": [
        {"type": "tensor", "comment": "tensor (raw Jxx, Jxy, Jyy)", "color": [0.85, 0.55, 0.2, 1.0],
         "hint": "Raw tensor for Hatch, Glyph, Smooth, Sharpen and Aniso Blur. Not clipped. Neutral = (0, 0.5, 0, 1)."},
        {"type": "tensor", "comment": "tensor packed (cos2t, sin2t, strength, directionality)", "color": [0.85, 0.35, 0.55, 1.0],
         "hint": "For Axis Flow, or as mattes: B is strength (0-1), A is directionality. The angle is doubled, so R and G are not a vecfield. Neutral = (0.5, 0.5, 0, 0)."},
    ],

    "params": [
        {"name": "lvl_a", "route_name": "in1", "type": "float", "min": -1.0, "max": 1.0, "default": 1.0, "label": "In 1",
         "hint": "Amount of tensor A (inlet 0), -1 to 1, as on Vsynth's Blend Mode Mixer. Below 0 its lines turn by 90 degrees"},
        {"name": "lvl_b", "route_name": "in2", "type": "float", "min": -1.0, "max": 1.0, "default": 1.0, "label": "In 2",
         "hint": "Amount of tensor B (inlet 1), -1 to 1; 0 leaves A alone. Below 0 its lines turn by 90 degrees. A picture on inlet 2 scales it from place to place"},
        {"name": "lvl_out", "route_name": "master", "type": "float", "min": 0.0, "max": 1.0, "default": 1.0, "label": "Master",
         "hint": "Strength of the result, 0 to 1. Hatch draws full marks above its Floor, so raise Floor to about 0.5 to see this fade"},
        {"name": "mode", "type": "menu", "options": ["Fill", "Add", "Direction", "Turn"], "default": 0, "label": "Mode",
         "hint": "Fill: B shows where A is weak or has no direction. Add: both pull on the lines. "
                 "Direction: A's strength with B's direction; raise Floor in Hatch to about 0.5 to see A's shapes. "
                 "Turn: A's lines are turned by the angle of B's; horizontal B lines turn nothing"},
        {"name": "level", "type": "header_toggle", "min": 0.0, "max": 1.0, "default": 1.0, "header_label": "Level",
         "hint": "On: brings both sides to a strength between 0 and 1 first, so strong picture edges don't drown B. "
                 "The lines keep their angle. Off: strengths as they come"},
        {"name": "src_pic", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}

# vs_blendmode_mixer's layout, as f_blend has it: In 1, In 2 and Master in a row, the menus below (Matt, 2026-12-24).
patcher["overrides"] = {
    "bypass_jsui":   {"presentation_rect": [109.0, 5.0, 18.0, 12.0]},
    "lvl_a.label":   {"presentation_rect": [-3.5, 20.0, 50.0, 18.0]},
    "lvl_a.ctl":     {"presentation_rect": [8.0, 38.0, 27.0, 43.0]},
    "lvl_b.label":   {"presentation_rect": [39.5, 20.0, 50.0, 18.0]},
    "lvl_b.ctl":     {"presentation_rect": [51.0, 38.0, 27.0, 43.0]},
    "lvl_out.label": {"presentation_rect": [82.5, 20.0, 50.0, 18.0]},
    "lvl_out.ctl":   {"presentation_rect": [94.0, 38.0, 27.0, 43.0]},
    "mode.label":    {"presentation_rect": [-4.0, 84.0, 40.0, 18.0]},
    "mode.ctl":      {"presentation_rect": [36.0, 86.0, 72.0, 15.0]},


}

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "menus": ["mode"],
    "rows": [["lvl_a", "lvl_b", "lvl_out"]],
}
