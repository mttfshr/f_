# f_tf_axisflow patcher definition
# Input to build/build_patcher.py
# Spec: .specify/stable/f_tf_axisflow/{spec,plan,tasks}.md   Created: 2026-10-16
#
# Single-pix processor: tensormap outlet 1 (packed axis) in, signed vecfield out. The reference
# direction is projected onto the edge line (or its normal), so there is no atan2 and no sign
# choice. BYPASS: bypass_mode "param" -> `Param bypass_gate` (neutral vecfield), not native @bypass.
#
# `dim` reads 1 inside live jit.gl.pix (see f_tf_tensormap), so width/height are Params, used
# for the aspect conversion that keeps the vector's pixel-space direction. They are internal and
# driven from the render size by the builder's `render_dim` key (2026-10-30; no dials), and the
# output follows the render size too (`@adapt 0`).
#
# Second (optional) inlet = per-pixel reference direction: a vecfield replaces the `angle` dial's
# constant r, `angle` then rotating it; unconnected, the module is exactly as before. Gain is signed.
from pathlib import Path

_HERE = Path(__file__).parent

patcher = {
    "name":        "f_tf_axisflow",
    "prefix":      "axisflow",
    "object_name": "#0_axisflow_pix",
    "title":       "Axis Flow",
    "archetype":   "processor",
    "in_type": "tensor",
    # Output is a vecfield and must stay float32. pix_attrs replaces pix_type (the builder rejects both).
    "pix_attrs":   "@adapt 0 @dim 256 256 @type float32",
    "bypass_mode": "param",

    # width / height are driven from the render size (render_dim), not dials.
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
        "size_stages":  ["primary"],
    },

    "presentation_width":  154,
    "presentation_height": 102,

    "codebox": (_HERE / "codebox_axisflow.gen").open(newline="").read(),

    # Optional per-pixel reference direction (2026-10-17): outer inlet 1 -> codebox in2, wired
    # straight to the pix like f_caustic's field inlet (no vs_inState: the codebox gates on B).
    "mod_inlets": [
        {"type": "vec", "label": "vecfield: the side each arrow takes (optional)", "vs_instate": False},
    ],

    "outlets": [
        {"type": "vec", "comment": "vecfield: along or across the tensor's axis",
         "hint": "Signed vecfield: R,G = v*0.5+0.5, B = 0.5, A = 1. The reference direction projected onto the edge line (Along) or the gradient axis (Across); no seam. Neutral = (0.5, 0.5, 0.5, 1)."},
    ],

    "params": [
        {"name": "mode", "type": "menu", "options": ["Along", "Across"], "default": 0,
         "label": "Mode",
         "hint": "Along: flow follows the edges. Across: flow crosses them (gradient direction)."},
        {"name": "angle", "type": "float", "min": -180.0, "max": 180.0, "default": 0.0,
         "label": "Angle",
         "hint": "Reference direction in degrees. Flow is strongest where an edge runs parallel to it and fades to zero where an edge is perpendicular to it (Along). With a reference vecfield connected it rotates that field instead."},
        {"name": "gain", "type": "float", "widget": "numbox", "min": -4.0, "max": 4.0, "default": 1.0,
         "label": "Gain",
         "hint": "Signed output amplitude: negative reverses the flow. Vecfield units are the short side of the frame, so consumers usually want small values."},
        {"name": "gate", "type": "float", "min": 0.0, "max": 1.0, "default": 1.0,
         "label": "Gate",
         "hint": "0 = ignore coherence; 1 = scale flow by coherence so it follows only confident structure."},
        {"name": "width",  "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}

# Layout: one row = angle, gain, gate dials + mode menu (width / height are internal, render_dim).
patcher["overrides"] = {
    "bypass_jsui": {"presentation_rect": [129.0, 5.0, 18.0, 12.0]},
    "angle.ctl":      {"presentation_rect": [4.0, 38.0, 27.0, 43.0]},
    "angle.label":  {"presentation_rect": [-8.0, 20.0, 50.0, 18.0]},
    "gain.ctl":       {"presentation_rect": [41.0, 38.0, 27.0, 43.0]},
    "gain.label":   {"presentation_rect": [30.0, 20.0, 50.0, 18.0]},
    "gate.ctl":       {"presentation_rect": [78.0, 38.0, 27.0, 43.0]},
    "gate.label":   {"presentation_rect": [66.0, 20.0, 50.0, 18.0]},
    "mode.ctl":       {"presentation_rect": [108.0, 38.0, 44.0, 15.0]},
    "mode.label":   {"presentation_rect": [96.0, 20.0, 50.0, 18.0]},
}

# Collapsible drawing under the panel (2026-12-16, build/spec.md "panel_graph")
patcher["panel_graph"] = {"kind": "axisflow", "height": 112}

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "graph_top": True,
    "cols": 3,
    "menus": ["mode"],
    "rows": [["angle", "gate"]],
    "glyphs": {"gain": "gain_bar"},
}
