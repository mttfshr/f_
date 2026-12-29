"""
f_vf_potential — definition.py

Scalar potential field integrator. Takes a vecfield (float32 RG) and accumulates
field magnitude over time via ping-pong feedback. Output is a 0-1 scalar (grayscale)
whose level sets are isolines of integrated flow — directly usable as f_weave
scalar inlet to produce curved isoline texture.

Signal chain: f_vf_repulse → f_vf_potential → f_weave (scalar in)

Two jit.gl.pix inside one bpatcher:
  pass_pix      — identity; holds previous potential frame for feedback
  potential_pix — primary; reads vecfield (in2), prev frame (in3), accumulates
"""

patcher = {
    "name":               "f_vf_potential",
    "prefix":             "vfpotential",
    "title":              "Potential",

    # Bypass drives the codebox Param `bypass_gate`, not the native @bypass, which skips the shader
    # and would send the module input downstream instead of neutral black (G-bypass-native, Matt 2026-11-06).
    "bypass_mode":        "param",

    "presentation_width":  190,
    "presentation_height": 135,

    "archetype": "processor",

    "pix_chain": [
        {
            "id":        "pass",
            "name":      "#0_potential_pass",
            "gen":       "pass",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_type":  "float32",
            "adapt":     True,
            "primary":   False,
        },
        {
            "id":        "state",
            "name":      "#0_potential_pix",
            "gen":       "codebox_potential.gen",
            "n_inlets":  4,
            "n_outlets": 1,
            "pix_type":  "float32",
            "adapt":     True,
            "primary":   True,
        },
    ],

    "pix_wires": [
        ["state", 0, "pass",  0],   # state out0 → pass in0  (feedback loop)
        ["pass",  0, "state", 3],   # pass out0  → state in3 (previous frame)
    ],

    # The aspect, for the vecfield's length on screen; `dim` reads 1 in a live pix. The stages still follow inlet 0 (@adapt 1).
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["state"],
    },

    "mod_inlets": [
        {
            "type": "vec",
            "label":       "vecfield: its length is added up",
            "vs_instate":  True,
            "state_param": "src_vecfield",
        },
        {
            "label":       "color",
            "vs_instate":  True,
            "state_param": "src_color",
        },
    ],

    "outlets": [
        {"comment": "scalar potential"},
    ],

    "params": [
        {
            "name": "dt", "type": "float",
            "min": 0.0, "max": 0.05, "default": 0.01,
            "hint": "Accumulation step size per frame -- larger = faster tracking",
            "label": "dt",
        },
        {
            "name": "decay", "type": "float",
            "min": 0.8, "max": 1.0, "default": 0.98,
            "hint": "Frame decay -- lower = faster fade, higher = longer memory",
            "label": "Decay",
        },
        {
            "name": "strength", "type": "float",
            "min": 0.0, "max": 2.0, "default": 1.0,
            "hint": "Output scale",
            "label": "Strength",
        },
        {
            "name": "src_vecfield", "type": "internal",
        },
        {
            "name": "src_color", "type": "internal",
        },
        {"name": "width",  "type": "internal"},
        {"name": "height", "type": "internal"},
        {
            "name": "bypass", "type": "bypass",
        },
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "decay.ctl": {"presentation_rect": [41.0, 38.0, 27.0, 43.0]},
    "decay.label": {"presentation_rect": [29.5, 20.0, 50.0, 18.0]},
    "dt.ctl": {"presentation_rect": [4.0, 38.0, 27.0, 43.0]},
    "dt.label": {"presentation_rect": [-7.5, 20.0, 50.0, 18.0]},
    "strength.ctl": {"presentation_rect": [4.0, 113.0, 34.0, 15.0]},
    "strength.label": {"presentation_rect": [-7.5, 95.0, 50.0, 18.0]},
}
# END overrides

# Panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [("dt", "speed_arrow", 3.5), ("decay", "persist", 40.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "rows": [["dt", "decay", "strength"]],
    "glyphs": {"strength": "gain_bar"},
}
