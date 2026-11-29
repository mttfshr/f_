# f_defects patcher definition: a shared defect reader (marks the topological defects / singular points of a
# signed 2-vector field: f_cgl outlet 2, f_nematic's packed outlet, any f_vecfield).
# Input to build/build_patcher.py
# Spec: .specify/f_defects/{spec,plan,tasks}.md   Created: 2026-11-28   Origin: ideas/f_defects_spike.md
#
# ARCHITECTURE NOTE -- three stages, one real output node
#
# detect (the primary: the texture inlet reaches it) -> hdist -> shade, a stateless chain. The real outlets come
# from `shade`, the last node, via `outlet_source`; bypass_mode "param" drives `Param bypass_gate` in `shade` only
# (never the native @bypass, which skips the shader and flips secondary outlets); detect and hdist keep running
# under bypass by design (nothing reads them then), as f_tf_hatch's e1 and e2 do.
#
# Render size: `dim` reads 1 inside a live Vsynth jit.gl.pix, so every stage takes the frame size from the
# `width` and `height` Params, driven by render_dim, and every stage's OUTPUT follows the render size (@adapt 0).
# The input must therefore be at the render size (the f_ solvers' outlets are); a smaller input is read at the
# wrong pitch. The spread loops are capped at 16 texels each side (spec D4, plan ADR-2).

CODEBOX_DIR = ""  # gen paths below are relative to this definition.py's own directory

patcher = {
    "name":        "f_defects",
    "prefix":      "defects",
    "object_name": "#0_defects_pix",
    "title":       "Defects",
    "archetype":   "processor",
    "in_type":     "vec",
    "bypass_mode": "param",
    "bypass_target": "shade",

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["detect", "hdist", "shade"],
        "size_stages":  ["detect", "hdist", "shade"],
    },

    "presentation_width":  190,
    "presentation_height": 100,

    "pix_chain": [
        {
            "id":        "detect",
            "name":      "#0_defects_stage_detect",
            "gen":       "codebox_detect.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   True,
        },
        {
            "id":        "hdist",
            "name":      "#0_defects_stage_hdist",
            "gen":       "codebox_hdist.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
            "primary":   False,
        },
        {
            "id":        "shade",
            "name":      "#0_defects_stage_shade",
            "gen":       "codebox_shade.gen",
            "n_inlets":  1,
            "n_outlets": 2,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
            "primary":   False,
        },
    ],

    # [src_id, src_outlet, dst_id, dst_inlet]
    "pix_wires": [
        ["detect", 0, "hdist", 0],   # (plus, minus) marks, one texel each -> nearest mark in the row
        ["hdist", 0, "shade", 0],    # (dx plus, dx minus)                  -> exact distance, disc, outlets
    ],

    "outlets": [
        {"comment": "marks",
         "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "The defects as white soft discs on black (luma; both charges unless Charge says otherwise). Shaped to feed f_vf_stamp as its stamp texture."},
        {"comment": "signed marks",
         "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "R = plus marks, G = minus marks, B = 0. Plus is a counterclockwise winding (a +1/2 defect on f_nematic). Not a vecfield."},
    ],

    # Both outlets come from stage shade (the last node), not the primary.
    "outlet_source": {0: ["shade", 0], 1: ["shade", 1]},

    "params": [
        {
            "name": "size", "type": "float",
            "min": 0.0, "max": 3.0, "default": 1.0,
            "hint": "Mark radius as a percent of the frame height. 0 marks single texels. The spread is capped at 16 texels each side, so on a tall frame the dial stops growing the marks (about 1.5 percent at 1080p).",
            "label": "Size",
            "pix_target": ["hdist", "shade"],
        },
        {
            "name": "soft", "type": "float", "widget": "numbox",
            "min": 0.0, "max": 1.0, "default": 0.5,
            "hint": "Edge softness: the share of the radius used as a smooth falloff. 0 is a hard disc.",
            "label": "Soft",
            "pix_target": "shade",
        },
        {
            "name": "charge", "type": "menu", "options": ["Both", "Plus", "Minus"], "default": 0,
            "hint": "Which defects to mark. Plus is a counterclockwise winding (a +1/2 defect on f_nematic), Minus the clockwise ones.",
            "label": "Charge",
            "pix_target": "shade",
        },
        # Render size, driven by Vsynth through render_dim (never set by hand).
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {}
# END overrides
