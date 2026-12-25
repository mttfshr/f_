# f_tf_blend patcher definition
# Input to build/build_patcher.py.  Spec, plan, tasks: .specify/f_tf_blend/.  Created 2026-12-24.
#
# Two tensors in, one out: B blended onto A by Fill, Add, Direction or Turn.  The tensor sibling of f_blend.  One stage:
#   r draw -> blend (in 1);  inlet 0, tensor A and messages -> vs_inState -> blend (in 2);  inlet 1, tensor B -> vs_inState -> (in 3);
#   inlet 2, mix picture -> vs_inState -> (in 4), its flag -> src_mix;  blend -> the two outlets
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
        {"type": "tensor", "label": "tensor B, raw: the layer (none = A)", "fanout": [["blend", 2]]},
        {"type": "texture", "label": "mix picture (optional): bright = blended, black = A", "fanout": [["blend", 3]], "state_param": "src_mix"},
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
        {"name": "mode", "type": "menu", "options": ["Fill", "Add", "Direction", "Turn"], "default": 0, "label": "Mode",
         "hint": "Fill: B shows where A is weak or has no direction. Add: both pull on the lines. "
                 "Direction: A's strength with B's direction; raise Floor in Hatch to about 0.5 to see A's shapes. "
                 "Turn: A's lines are turned by the angle of B's; flat B lines turn nothing"},
        {"name": "level", "type": "menu", "options": ["Off", "On"], "default": 1, "label": "Level",
         "hint": "On: brings both sides to a strength between 0 and 1 first, so strong picture edges don't drown B. "
                 "Direction doesn't change. Off: strengths as they come"},
        {"name": "mix_pct", "route_name": "mix", "type": "float", "min": 0.0, "max": 100.0, "default": 100.0, "label": "Mix",
         "hint": "How much of the blend shows, in percent: 0 is A. A picture on inlet 2 scales it from place to place"},
        {"name": "src_mix", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}

# Menus on top, then the one dial (spec D5).
patcher["overrides"] = {
    "bypass_jsui":   {"presentation_rect": [109.0, 5.0, 18.0, 12.0]},
    "mode.label":    {"presentation_rect": [-4.0, 22.0, 40.0, 18.0]},
    "mode.ctl":      {"presentation_rect": [36.0, 24.0, 72.0, 15.0]},
    "level.label":   {"presentation_rect": [-4.0, 40.0, 40.0, 18.0]},
    "level.ctl":     {"presentation_rect": [36.0, 42.0, 44.0, 15.0]},
    "mix_pct.label": {"presentation_rect": [-3.5, 60.0, 50.0, 18.0]},
    "mix_pct.ctl":   {"presentation_rect": [8.0, 76.0, 27.0, 43.0]},
}
