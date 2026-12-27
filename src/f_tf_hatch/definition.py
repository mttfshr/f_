# f_tf_hatch patcher definition (v2: streamline renderer)
# Input to build/build_patcher.py
# Spec: .specify/stable/f_tf_hatch/{spec,plan}.md   Created: 2026-10-17   v2: 2026-10-29
#
# ARCHITECTURE NOTE -- primary node vs. real output node
#
# Same shape as f_tf_tensormap (see its definition.py): the tensor texture
# must reach stage_e1 (the primary), but the real outlets come from stage_e3,
# the last node. Both outlets are redirected to e3 via `outlet_source`.
# bypass_mode "param" with bypass_target "e3": the toggle drives
# `Param bypass_gate` in stage e3 only (never the native @bypass, which would
# skip the shader and flip secondary outlets); stages e1/e2 keep running under
# bypass by design (nothing reads their outputs then).
#
# v2 chain: e1 decode + presence -> e2 streamline march (N = 16 per direction,
# one pass, ~3 ms at 1080p) -> e3 style + encode. Params reach the stages by
# `pix_target`. Names that differ from the spec's table because GenExpr
# reserves the word: `reach` (spec: length), `line_hard` (spec: line); the
# dials keep the spec's labels.
#
# The module samples only at `norm` for the tensor and with `nearest` at
# computed positions for the march (aux texture is render-sized). E2 still
# needs width/height for the frame size, driven by render_dim below.

CODEBOX_DIR = ""  # gen paths below are relative to this definition.py's own directory

patcher = {
    "name":        "f_tf_hatch",
    "prefix":      "hatch",
    "object_name": "#0_hatch_pix",
    "title":       "Hatch",
    # Header signal_type: the tensor-family amber "tensor" color. The OUTLETS
    # themselves are ordinary luma/texture renders: not tensor-typed; the
    # per-outlet comments carry the encoding hint so they are never wired as
    # tensor/vecfield.
    "archetype":   "processor",
    "in_type": "tensor",
    "bypass_mode": "param",
    "bypass_target": "e3",

    # The render size from Vsynth (build/spec.md "render_dim"): `r dim` -> E2's width/height Params, and
    # `r dim` -> every stage (@adapt 0), so the whole chain renders at the render size, not the tensor's.
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["e2"],
        "size_stages":  ["e1", "e2", "e3"],
        # The stroke-texture pre-stage (2026-10-30): a separable box downsample by 4 on each axis, so E2 reads a
        # texture of render size / 4 (13 ms -> 5 ms at 1080p). ow / oh and the two stages' sizes follow the render.
        "downsample": {"factor": 4, "width_param": "ow", "height_param": "oh", "h_stage": "pre_h", "v_stage": "pre_v"},
    },

    "presentation_width":  190,
    "presentation_height": 148,

    "pix_chain": [
        # ---- Lines style (2026-12-27, spec_lines.md): a loop on its own grid. f_hatch_style.js sizes these six
        # (16 x 16 in Strokes). tensor -> blur_h -> blur_v -> axis -> along <-> across; across is the state, held
        # one frame by `hold` (as f_engrave's loop).
        *[{"id": i, "name": f"#0_hatch_stage_{i}", "gen": g, "n_inlets": n, "n_outlets": 1,
           "pix_attrs": "@adapt 0 @dim 16 16 @type float32", "primary": False}
          for i, g, n in (("blur_h", "codebox_lines_blur_h.gen", 1), ("blur_v", "codebox_lines_blur_v.gen", 1),
                          ("axis", "codebox_stage_e1.gen", 1), ("along", "codebox_lines_along.gen", 2),
                          ("across", "codebox_lines_across.gen", 2), ("hold", "pass", 1))],
        {
            "id":        "pre_h",
            "name":      "#0_hatch_stage_pre_h",
            "gen":       "codebox_stage_pre_h.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 64 64 @type float32",   # output ow x H, set by render_dim downsample
            "primary":   False,
        },
        {
            "id":        "pre_v",
            "name":      "#0_hatch_stage_pre_v",
            "gen":       "codebox_stage_pre_v.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 64 64 @type float32",   # output ow x oh, set by render_dim downsample
            "primary":   False,
        },
        {
            "id":        "e1",
            "name":      "#0_hatch_stage_e1",
            "gen":       "codebox_stage_e1.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   True,
        },
        {
            "id":        "e2",
            "name":      "#0_hatch_stage_e2",
            "gen":       "codebox_stage_e2.gen",
            "n_inlets":  2,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   False,
        },
        {
            "id":        "e3",
            "name":      "#0_hatch_stage_e3",
            "gen":       "codebox_stage_e3.gen",
            "n_inlets":  4,     # E2's strokes, the loop state, the axis stage, the picture for Tone
            "n_outlets": 2,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   False,
        },
    ],

    # [src_id, src_outlet, dst_id, dst_inlet]
    "pix_wires": [
        ["e1", 0, "e2", 0],   # (ca, sa, coh, pres) -> streamline march
        ["e2", 0, "e3", 0],   # (raw, pres, 0, 1)   -> style + encode
        ["pre_h", 0, "pre_v", 0],   # the stroke texture: H pass (width / 4) ...
        ["pre_v", 0, "e2", 1],      # ... V pass (height / 4) -> E2's stroke texture (in2)
        ["blur_h", 0, "blur_v", 0],
        ["blur_v", 0, "axis", 0],
        ["axis", 0, "along", 0],
        ["hold", 0, "along", 1],    # the previous state (feedback)
        ["along", 0, "across", 0],
        ["axis", 0, "across", 1],
        ["across", 0, "hold", 0],
        ["across", 0, "e3", 1],
        ["axis", 0, "e3", 2],
        ["pre_v", 0, "e3", 3],
    ],

    # The optional stroke texture: the marks Hatch streaks along the contours. Unconnected -> the built-in
    # blobs (src_stroke 0), the output is unchanged. Inside E2 it is in2 (build/spec.md mod_inlets).
    "mod_inlets": [
        {"label": "Strokes: stroke texture (optional); Lines: the picture Tone follows. In Strokes, the marks streaked along the contours; unconnected = the built-in blobs. It is first box-filtered down to 1/4 of the render size on each axis (a pre-stage, nearly free), so the cost is ~5 ms for E2 at 1080p instead of 12-13; fine per-pixel noise loses contrast in that reduction, smooth textures do not",
         "state_param": "src_stroke",
         "fanout": [["pre_h", 0]],
         "state_nodes": ["e2", "e3"]},
    ],

    "outlets": [
        {"comment": "streaks",
         "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "Hatch strokes, luma on black (color is downstream's job): strokes follow the tensor's structure axis and lengthen where coherence is high; grain where it is low; nothing below the structure floor. @type float32."},
        {"comment": "streak field",
         "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "The same field without the Line style (soft strokes), for downstream styling or gating. NOT a tensor and not a vecfield."},
    ],

    # Both outlets come from stage e3 (the encode stage), not the primary.
    "outlet_source": {0: ["e3", 0], 1: ["e3", 1]},

    "params": [
        {
            "name": "lines_on", "type": "menu", "options": ["Strokes", "Lines"], "default": 0, "label": None,
            "hint": "Style. Strokes: hatch strokes. Lines: unbroken, evenly spaced lines that grow along the tensor, with memory, so they move and rejoin.",
            "pix_target": ["e3", "e2"],
        },
        {
            "name": "reach", "type": "float",
            "min": 0.0, "max": 1.0, "default": 0.5,
            "hint": "Stroke length: half-length of the march, 0 to a quarter of the frame height on each side. Strokes only get this long where coherence is high; 0 draws nothing. With very fine Grain at full Length the march can skip noise cells and strokes get gaps. PROVISIONAL.",
            "label": "Length",
            "pix_target": "e2",
        },
        {
            "name": "grain", "type": "float",
            "min": 0.0, "max": 1.0, "default": 0.5,
            "hint": "Feature scale of the noise the strokes are drawn from, log-mapped: low = fine, thin strokes; high = coarse, thick strokes (and fewer of them). PROVISIONAL.",
            "label": "Grain",
            "pix_target": "e2",
        },
        {
            "name": "density", "type": "float",
            "min": 0.0, "max": 1.0, "default": 0.7,
            "hint": "How many strokes: how much of the frame the noise blobs the strokes are drawn from cover (0.25% at 0 to 8% at 1). PROVISIONAL.",
            "label": "Density",
            "pix_target": "e2",
        },
        {
            "name": "contrast", "type": "float", "widget": "numbox",
            "min": 0.0, "max": 1.0, "default": 0.5,
            "hint": "Stroke brightness gain (0.6x at 0 to 2x at 1). PROVISIONAL.",
            "label": "Contrast",
            "pix_target": "e3",
        },
        {
            "name": "line_hard", "type": "float",
            "min": 0.0, "max": 1.0, "default": 0.0,
            "hint": "Stroke style: 0 = soft, 1 = hard engraved lines (thresholded with a soft edge). Outlet 1 stays soft.",
            "label": "Line",
            "pix_target": "e3",
        },
        {
            "name": "structure_floor", "type": "float", "widget": "numbox",
            "min": 0.0, "max": 1.0, "default": 0.1,
            "hint": "Structure floor: where there is too little structure to mark, draw nothing. Reads the tensormap's trace scale (trace x its Strength; strong structure is ~1), squared for finer control at the low end. 0 = marks wherever any structure exists. Not strength-invariant: calibrate with the tensormap's Strength. PROVISIONAL default.",
            "label": "Floor",
            "pix_target": ["e1", "axis"],
        },
        {
            "name": "angle_offset", "type": "float",
            "min": -1.0, "max": 1.0, "default": 0.0,
            "hint": "Rotates the streaks relative to the structure axis: +-1 = +-90 deg (the axis is an unoriented line, so +-90 spans the distinct layouts). Zero keeps strokes along structure.",
            "label": "Offset",
            "pix_target": ["e1", "axis"],
        },
        {
            "name": "coh_floor", "type": "float", "widget": "numbox",
            "min": 0.0, "max": 1.0, "default": 0.0,
            "hint": "Where the tensor loses its direction (low coherence) the output goes black and strokes end, instead of smearing "
                    "into clouds: below this coherence a path stops contributing and the pixel fades to black (ramped over the 0.2 below it). "
                    "Floor gates by structure STRENGTH; this gates by DIRECTION. 0 = off (the plain look).",
            "label": "Coh Floor",
            "pix_target": "e2",
        },
        # Lines only (hidden in Strokes). Ranges: spec_lines.md L6; below them lines do not grow.
        {"name": "line_gap", "type": "float", "min": 0.0074, "max": 0.056, "default": 0.0222, "label": "Spacing",
         "hint": "Lines: distance from one line to the next, in frame heights.", "pix_target": ["along", "across"]},
        {"name": "bite", "type": "float", "min": 4.0, "max": 10.0, "default": 4.0, "label": "Bite",
         "hint": "Lines: how hard the pattern is sharpened each frame. Higher = harder-edged lines that settle sooner.",
         "pix_target": "across"},
        {"name": "soften", "type": "float", "min": 0.0, "max": 0.075, "default": 0.0222, "label": "Soften",
         "hint": "Lines: blurs the tensor field first, in frame heights. Higher = calmer, broader sweeps.",
         "pix_target": ["blur_h", "blur_v"]},
        {"name": "tone", "type": "float", "widget": "numbox", "min": 0.0, "max": 1.0, "default": 0.0, "label": "Tone",
         "hint": "Lines: how much line width follows the picture on the second inlet (bright = thicker). No effect when nothing is connected.",
         "pix_target": "e3"},
        {"name": "inject", "type": "float", "widget": "numbox", "min": 0.005, "max": 0.3, "default": 0.02, "label": "Restless",
         "hint": "Lines: noise fed into the loop, the same every frame. Higher = grainier, more ragged lines.", "pix_target": "along"},
        {"name": "regrow", "type": "gate_button", "gate_param": "restart", "label": "Regrow", "rect": [155.0, 122.0, 22.0, 22.0],
         "label_rect": [141.0, 95.0, 50.0, 18.0], "origin": [900.0, 320.0],
         "hint": "Lines: hold to fill the frame with noise; let go and the lines grow again."},
        {"name": "restart", "type": "internal", "pix_target": "along"},
        {"name": "grid_w", "type": "internal"},
        {"name": "grid_h", "type": "internal"},
        # 1 when the stroke-texture inlet is connected (vs_inState -> prepend param src_stroke -> E2)
        {"name": "src_stroke", "type": "internal"},
        # Render size, driven by Vsynth through render_dim (never set by hand): `dim` reads 1 in a live
        # jit.gl.pix, so E2 takes its frame size from these two Params.
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        # The pre-stage's output size, floor(render / 4): driven by render_dim `downsample` (Param ow in the H pass, oh in the V pass).
        {"name": "ow", "type": "internal"},
        {"name": "oh", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}

# Layout: the library's 5-column, 190 px grid (controls run to x ~ 180, two dial rows).

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "lines_on.ctl": {"presentation_rect": [56.0, 2.0, 62.0, 15.0]},
    "line_gap.ctl": {"presentation_rect": [4.0, 38.0, 27.0, 43.0]},
    "line_gap.label": {"presentation_rect": [-7.5, 20.0, 50.0, 18.0]},
    "bite.ctl": {"presentation_rect": [41.0, 38.0, 27.0, 43.0]},
    "bite.label": {"presentation_rect": [29.5, 20.0, 50.0, 18.0]},
    "soften.ctl": {"presentation_rect": [78.0, 38.0, 27.0, 43.0]},
    "soften.label": {"presentation_rect": [66.5, 20.0, 50.0, 18.0]},
    "tone.ctl": {"presentation_rect": [78.0, 126.0, 34.0, 15.0]},
    "tone.label": {"presentation_rect": [66.5, 95.0, 50.0, 18.0]},
    "inject.ctl": {"presentation_rect": [115.0, 126.0, 34.0, 15.0]},
    "inject.label": {"presentation_rect": [103.5, 95.0, 50.0, 18.0]},
    "angle_offset.ctl": {"presentation_rect": [152.0, 38.0, 27.0, 43.0]},
    "angle_offset.label": {"presentation_rect": [140.5, 20.0, 50.0, 18.0]},
    "coh_floor.ctl": {"presentation_rect": [78.0, 126.0, 34.0, 15.0]},
    "coh_floor.label": {"presentation_rect": [66.5, 95.0, 50.0, 18.0]},
    "contrast.ctl": {"presentation_rect": [4.0, 126.0, 34.0, 15.0]},
    "contrast.label": {"presentation_rect": [-7.5, 95.0, 50.0, 18.0]},
    "density.ctl": {"presentation_rect": [78.0, 38.0, 27.0, 43.0]},
    "density.label": {"presentation_rect": [66.5, 20.0, 50.0, 18.0]},
    "grain.ctl": {"presentation_rect": [41.0, 38.0, 27.0, 43.0]},
    "grain.label": {"presentation_rect": [29.5, 20.0, 50.0, 18.0]},
    "line_hard.ctl": {"presentation_rect": [115.0, 38.0, 27.0, 43.0]},
    "line_hard.label": {"presentation_rect": [103.5, 20.0, 50.0, 18.0]},
    "reach.ctl": {"presentation_rect": [4.0, 38.0, 27.0, 43.0]},
    "reach.label": {"presentation_rect": [-7.5, 20.0, 50.0, 18.0]},
    "structure_floor.ctl": {"presentation_rect": [41.0, 126.0, 34.0, 15.0]},
    "structure_floor.label": {"presentation_rect": [29.5, 95.0, 50.0, 18.0]},
}
# END overrides

# Panel glyphs (2026-12-16, ideas/ui_design_concepts.md "Panel visuals"): below each dial, above each number box.
# One strip per row and style, so f_hatch_style.js can hide a style's glyphs with its controls (glyphs_0, _1: first
# row, Strokes / Lines; _2: the shared glyphs of both rows' left and right ends; _3, _4: second row).
patcher["glyph_strips"] = [
    {"y": 81.0, "w": 111.0, "glyphs": [("reach", "dash_reach", 3.5), ("grain", "grain_count", 40.5), ("density", "line_count", 77.5)]},
    {"y": 81.0, "w": 111.0, "glyphs": [("line_gap", "line_pitch", 3.5), ("bite", "soft_edge", 40.5), ("soften", "spread", 77.5)]},
    {"y": 81.0, "x": 112.0, "glyphs": [("line_hard", "hard_lines", 114.5), ("angle_offset", "hatch_turn", 151.5)]},
    {"y": 113.0, "x": 76.0, "w": 37.0, "glyphs": [("coh_floor", "threshold", 81.0)]},
    {"y": 113.0, "x": 113.0, "w": 37.0, "glyphs": [("inject", "grain_count", 118.0)]},
    {"y": 113.0, "w": 74.0, "glyphs": [("contrast", "contrast", 7.0), ("structure_floor", "threshold", 44.0)]},
    {"y": 113.0, "x": 76.0, "w": 37.0, "glyphs": [("tone", "swell", 81.0)]},     # glyphs_6: with Tone (second inlet fed)
]

# The Style menu and the render size -> the panel and the loop stages' size (f_hatch_style.js). Built ids: the menu is
# the first control (obj-20), the loop stages are obj-64.. in pix_chain order (after the last control) (checked by tests/build/test_tf_hatch_wiring.py).
def _box(i, text, nin, nout, rect):
    return {"box": {"id": f"obj-st-{i}", "maxclass": "newobj", "text": text, "numinlets": nin, "numoutlets": nout,
                    "outlettype": [""] * nout, "patching_rect": rect}}


def _cord(a, ao, b, bi):
    return {"patchline": {"source": [a, ao], "destination": [b, bi]}}


patcher["raw_boxes"] = [
    _box(0, "prepend style", 1, 1, [700.0, 500.0, 90.0, 22.0]),
    _box(3, "prepend size", 1, 1, [800.0, 530.0, 80.0, 22.0]),
    _box(4, "js f_hatch_style.js", 1, 3, [700.0, 570.0, 130.0, 22.0]),
    _box(5, "prepend source", 1, 1, [900.0, 500.0, 90.0, 22.0]),
]
_LOOP = {"blur_h": "obj-64", "blur_v": "obj-65", "axis": "obj-66", "along": "obj-67", "across": "obj-68", "hold": "obj-69"}
_LOOP_BLUR = _LOOP["blur_h"]
patcher["raw_lines"] = (
    [_cord("obj-20", 0, "obj-st-0", 0), _cord("obj-101", 1, "obj-st-5", 0), _cord("obj-st-5", 0, "obj-st-4", 0), _cord("obj-st-0", 0, "obj-st-4", 0), _cord("obj-rd-1", 0, "obj-st-3", 0), _cord("obj-st-3", 0, "obj-st-4", 0), _cord("obj-st-4", 0, "obj-13", 0),
     _cord("obj-3", 0, _LOOP_BLUR, 0)]      # the tensor also feeds the loop
    + [_cord("obj-st-4", 1, _LOOP[n], 0) for n in ("blur_h", "along", "across")]
    + [_cord("obj-st-4", 2, o, 0) for o in _LOOP.values()]
)
