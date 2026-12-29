"""
f_vf_flow — definition.py

Vecfield processor (Matt, 2026-11-01: flow needs a texture; it is not a dual). Takes a scalar texture on inlet 0 and
turns its red channel into a flow direction: angle * 2pi + (red - 0.5) * spread * 2pi. With nothing connected it
renders nothing (no uniform-field mode, no render trigger).

Output: float32 RG vecfield (0.5 = zero vector).
Bypass: neutral vecfield (0.5, 0.5) — not passthrough.

Signal chain: [texture] → f_vf_flow → any vecfield inlet
"""

from pathlib import Path

_HERE = Path(__file__).resolve().parent

patcher = {
    "name":               "f_vf_flow",
    "prefix":             "vfflow",
    "object_name":        "#0_vfflow_pix",
    "title":              "Flow",
    "archetype":          "processor",
    "pix_type":           "float32",

    # Bypass drives the codebox Param `bypass_gate`, not the native @bypass, which skips the shader
    # and would send the raw input texture downstream as a vecfield (G-bypass-native, Matt 2026-11-06).
    "bypass_mode":        "param",

    # the aspect for the outlet's x (a fraction of the frame width); `dim` reads 1 in a live pix. The output follows the input.
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
    },

    "presentation_width":  150,
    "presentation_height": 100,

    "outlets": [
        {"type": "vec", "comment": "vecfield: the direction set by the picture"},
    ],

    "params": [
        {
            "name": "angle", "type": "float",
            "min": 0.0, "max": 1.0, "default": 0.0,
            "hint": "Base flow direction (0-1 = full circle)",
            "label": "Angle",
        },
        {
            "name": "spread", "type": "float",
            "min": 0.0, "max": 1.0, "default": 0.5,
            "hint": "How much the texture perturbs direction (0=uniform, 1=full rotation)",
            "label": "Spread",
        },
        {"name": "width",  "type": "internal"},
        {"name": "height", "type": "internal"},
        {
            "name": "bypass", "type": "bypass",
        },
    ],

    "codebox": (_HERE / "codebox_flow.gen").open().read(),

    # The shipped spread dial's saved valueof still says mmin -1.0 (left over from when spread was
    # bipolar; its range is 0..1). Kept as shipped; unverified whether Max rewrites it on load.
    "legacy": {
        "control_valueof": {"spread": {"parameter_mmin": -1.0}},
    },
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "angle.ctl": {"presentation_rect": [4.0, 38.0, 27.0, 43.0]},
    "angle.label": {"presentation_rect": [-7.5, 20.0, 50.0, 18.0]},
    "spread.ctl": {"presentation_rect": [41.0, 38.0, 27.0, 43.0]},
    "spread.label": {"presentation_rect": [29.5, 20.0, 50.0, 18.0]},
}
# END overrides

# Collapsible drawing under the panel (2026-12-16, build/spec.md "panel_graph")
patcher["panel_graph"] = {"kind": "flow", "height": 62}

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "graph_top": True,
    "rows": [["angle", "spread"]],
}
