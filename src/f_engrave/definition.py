# f_engrave patcher definition: form-following engraving lines (aligned phasor kernels)
# Input to build/build_patcher.py
# Spec, plan, tasks: .specify/f_engrave/   Mirror: tests/modules/engrave/engrave_mirror.py   Created: 2026-12-07
#
# CHAIN:  align -> hold -> draw
#   align  (primary): in1 = raw tensor, in2 = the state one frame back. A FIXED 320 x 180 float32 state texture,
#          one texel per line kernel (R, G, B = phase per plate, A = line axis). One sweep per frame.
#   hold   identity; its outlet feeds draw and loops back into align (the f_tf_smooth feedback shape).
#   draw   in1 = state, in2 = tensor, in3 = tone plates. Output at the render size.
#
# Inlet 0 is the raw tensor (to align and draw); inlet 1 is the tone. With either unconnected the output is black.
# BYPASS: param, on draw only: the tone (inlet 1) passes through; align keeps running underneath.
#
# Panel (parameters-and-ui "Widget roles and panel layout"): Pitch is primary (dial); the angles are circular
# quantities (rule 2c, dials); Coh Floor is set once (rule 1, numbox).

_BOTH = ["align", "draw"]


def _angle(name, default, label, hint):
    return {"name": name, "type": "float", "min": -180.0, "max": 180.0, "default": default, "label": label,
            "pix_target": _BOTH, "hint": hint}


patcher = {
    "name":        "f_engrave",
    "prefix":      "engrave",
    "object_name": "#0_engrave_pix",
    "title":       "Engrave",
    "archetype":   "processor",
    "in_type":     "tensor",
    "inlet_comment": "tensor (raw) / control",
    "bypass_mode": "param",
    "bypass_target": "draw",

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["align", "draw"],
        "size_stages":  ["draw"],
    },

    "presentation_width":  190,
    "presentation_height": 122,

    "pix_chain": [
        {"id": "align", "name": "#0_engrave_align", "gen": "codebox_align.gen", "n_inlets": 2, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 320 180 @type float32", "primary": True},
        {"id": "hold", "name": "#0_engrave_hold", "gen": "codebox_hold.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 320 180 @type float32", "primary": False},
        {"id": "draw", "name": "#0_engrave_draw", "gen": "codebox_draw.gen", "n_inlets": 3, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": False},
    ],

    "pix_wires": [
        ["align", 0, "hold", 0],
        ["hold",  0, "align", 1],   # previous state (feedback)
        ["hold",  0, "draw", 0],
    ],

    "inlet_fanout": {"texture": [["align", 0], ["draw", 1]], "state": ["draw"], "state_param": "src_tensor"},

    "mod_inlets": [
        {"label": "tone plates (one ink per red, green, blue); bypass passes this through",
         "state_param": "src_tone", "fanout": [["draw", 2]], "state_nodes": ["draw"]},
    ],

    "outlets": [
        {"comment": "line plates", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "Engraved lines, one plate per channel; alpha from the tone input. float32, 0 to 1."},
    ],
    "outlet_source": {0: ["draw", 0]},

    "params": [
        {"name": "pitch", "type": "float", "min": 0.006, "max": 0.1, "default": 0.012, "label": "Pitch",
         "pix_target": _BOTH,
         "hint": "Line spacing in frame heights, for all plates. The lines take a few seconds to settle after a change."},
        _angle("offset_r", 0.0, "Angle R", "Red plate's lines, in degrees from the image's contours (0 = along them)."),
        _angle("offset_g", 90.0, "Angle G", "Green plate's lines, in degrees from the contours (90 = across them)."),
        _angle("offset_b", 45.0, "Angle B", "Blue plate's lines, in degrees from the contours."),
        _angle("fallback_angle", 45.0, "Fallback", "Line direction where the tensor has none (flat areas)."),
        {"name": "coh_floor", "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.1,
         "label": "Coh Floor", "pix_target": _BOTH,
         "hint": "Coherence below which the lines turn toward the Fallback angle (ramped over the 0.2 below it)."},
        {"name": "src_tensor", "type": "internal"},
        {"name": "src_tone", "type": "internal"},
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}
