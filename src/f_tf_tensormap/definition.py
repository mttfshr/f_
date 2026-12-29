# f_tf_tensormap patcher definition
# Input to build/build_patcher.py
# Spec: .specify/stable/f_tf_tensormap/{spec,plan,tasks}.md   Created: 2026-10-16
#
# ARCHITECTURE NOTE -- primary node vs. real output node
#
# Same shape as f_vf_lk (see its definition.py): the source texture
# must reach stage_a (the primary), but the real outlets come from stage_c, the
# last node. So both outlets are redirected to stage_c via outlet_source_override
# (suppresses the automatic primary->outlet wire) + raw_lines (supplies the real
# stage_c->outlet wires).
#
# BYPASS: bypass_mode "param" with bypass_target "c": the toggle drives
# `Param bypass_gate` in stage_c only (never the native @bypass, which would skip
# the shader and flip secondary outlets). Under bypass both outlets are the
# zero-tensor neutral values; stages A and B keep running (nothing reads them).
#
# Hardcoded object ids below are derived by hand from build_patcher.py's id
# formulas, NOT kept in sync automatically. Chain order [a(primary), bh, bv, c]:
#   2 UI params (strength, radius; width / height are internal since 2026-10-30) -> chain_id_base = 50
#   support nodes: bh = obj-50, bv = obj-51, c = obj-52
#   outlet ids: outlet 0 = obj-2, outlet 1 = obj-201
# If the param count or chain order changes, recompute these.
#
# `dim` reads 1 inside live Vsynth jit.gl.pix objects (tf_probe.maxpat,
# 2026-10-16), so tap spacing comes from the width/height Params instead.
# Until 2026-10-30 they were exposed as Width / Height dials ("set to your real
# frame size"); now they are INTERNAL, driven by Vsynth's render size through the
# builder's `render_dim` (see f_tf_hatch), and every stage is `@adapt 0` so the
# tensor renders at the render size (Matt, 2026-10-30: dials removed, outputs
# follow the render size). Stages clamp coordinates in-shader because the
# bench GPU wraps out-of-range reads.

CODEBOX_DIR = ""  # gen paths below are relative to this definition.py's own directory

patcher = {
    "name":        "f_tf_tensormap",
    "prefix":      "tensormap",
    "object_name": "tensormap_pix",
    "title":       "Map",
    "archetype":   "processor",
    "bypass_mode": "param",
    "bypass_target": "c",

    "presentation_width":  154,
    "presentation_height": 97,

    "pix_chain": [
        {
            "id":        "a",
            "name":      "#0_tm_stage_a",
            "gen":       "codebox_stage_a.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   True,
        },
        {
            "id":        "bh",
            "name":      "#0_tm_stage_b_h",
            "gen":       "codebox_stage_b_h.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   False,
        },
        {
            "id":        "bv",
            "name":      "#0_tm_stage_b_v",
            "gen":       "codebox_stage_b_v.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   False,
        },
        {
            "id":        "c",
            "name":      "#0_tm_stage_c",
            "gen":       "codebox_stage_c.gen",
            "n_inlets":  1,
            "n_outlets": 2,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   False,
        },
    ],

    # [src_id, src_outlet, dst_id, dst_inlet]
    "pix_wires": [
        ["a",  0, "bh", 0],   # gradient products -> horizontal smooth
        ["bh", 0, "bv", 0],   # -> vertical smooth
        ["bv", 0, "c",  0],   # smoothed tensor -> eigen + both encodings
    ],

    "outlets": [
        {"type": "tensor", "comment": "tensor (raw Jxx, Jxy, Jyy)",
         "color": [0.85, 0.55, 0.2, 1.0],
         "hint": "Raw structure tensor: R = Jxx*strength, G = Jxy*strength*0.5 + 0.5, B = Jyy*strength, A = 1. Sign-safe: no angle doubling. Neutral (zero tensor) = (0, 0.5, 0, 1)."},
        {"type": "tensor", "comment": "tensor packed (cos2t, sin2t, trace, coherence)",
         "color": [0.85, 0.35, 0.55, 1.0],
         "hint": "Convenience outlet: R = cos(2 theta)*0.5+0.5, G = sin(2 theta)*0.5+0.5, B = clamp(trace*strength), A = coherence (0-1, gain-free). Angle-DOUBLED: do not feed R/G to sign-sensitive consumers (warp, advect, caustic, fluid, potential, seeds); decode theta = 0.5*atan2 first. Neutral = (0.5, 0.5, 0, 0)."},
    ],

    # Suppress the automatic primary(stage_a)->outlet wiring; the real wires
    # are the raw_lines below (see architecture note).
    "outlet_source_override": {0: "c", 1: "c"},

    "raw_lines": [
        {"patchline": {"source": ["obj-52", 0], "destination": ["obj-2",   0]}},  # stage_c out1 (raw tensor) -> outlet 0
        {"patchline": {"source": ["obj-52", 1], "destination": ["obj-201", 0]}},  # stage_c out2 (packed)       -> outlet 1
    ],

    "params": [
        {
            "name": "strength", "type": "float",
            "min": 1.0, "max": 1000.0, "default": 100.0,
            "exponent": 4.0,
            "hint": "Gain on trace and the raw tensor terms before clamping (not on coherence). Trace is gradient squared, so the useful gain scales with feature size squared: roughly 35 for fine detail, 150 medium, 900 coarse/smooth content (at radius 3, 640x480). Log-style dial.",
            "label": "Strength",
            "pix_target": "c",
        },
        {
            "name": "radius", "type": "float",
            "min": 0.0, "max": 16.0, "default": 3.0,
            "hint": "Smoothing radius in render pixels (box, 0-16). 0 = no smoothing. Cost depends on the fixed maximum (16), not this value.",
            "label": "Radius",
            "pix_target": ["bh", "bv"],
        },
        {"name": "width",  "type": "internal"},   # render size, driven by Vsynth (render_dim)
        {"name": "height", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}

# The render size reaches the stages through render_dim (builder key): Params width / height only where a stage
# declares them (A reads both, the horizontal blur only width, the vertical blur only height), and every stage's
# output size is the render size.
patcher["render_dim"] = {
    "width_param":  "width",
    "height_param": "height",
    "param_stages": {"width": ["a", "bh"], "height": ["a", "bv"]},
    "size_stages":  ["a", "bh", "bv", "c"],
}

# Layout (2026-10-16, Matt: panel too narrow, width/height cropped): the four controls run to x ~ 150.
# (2026-10-30: width/height dials removed; the panel keeps the f_tf_smooth / f_tf_sharpen size.)
patcher["overrides"] = {
    "bypass_jsui": {"presentation_rect": [129.0, 5.0, 18.0, 12.0]},
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "bypass_jsui": {"presentation_rect": [129.0, 5.0, 18.0, 12.0]},
}
# END overrides

# Panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [("radius", "feather", 40.5)]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 3,
    "rows": [["strength", "radius"]],
    "glyphs": {"strength": "grip"},
}
