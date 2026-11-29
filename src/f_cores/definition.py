# f_cores patcher definition: a shared defect reader (marks the topological defects / singular points of a
# signed 2-vector field: f_cgl outlet 1, f_nematic's packed outlet, any f_vecfield), and counts them (merged 2026-11-29, Matt:
# the count chain was first built as f_cores_count; see .specify/stable/f_cores/count/).
# Input to build/build_patcher.py
# Spec: .specify/stable/f_cores/{spec,plan,tasks}.md   Created: 2026-11-28   Origin: ideas/f_defects_spike.md
#
# ARCHITECTURE NOTE -- three picture stages, a count chain, one shared detector
#
# detect (the primary: the texture inlet reaches it) -> hdist -> shade, a stateless chain. The real outlets come
# from `shade`, the last node, via `outlet_source`; bypass_mode "param" drives `Param bypass_gate` in `shade` only
# (never the native @bypass, which skips the shader and flips secondary outlets); detect and hdist keep running
# under bypass by design (nothing reads them then), as f_tf_hatch's e1 and e2 do.
#
# COUNT CHAIN (merged 2026-11-29): detect also feeds s1 -> s2 -> s3 -> s4 (one codebox, four 8 by 8 block-sum stages, sizes
# ceil(in / 8), exact at any frame size, frames up to 4096 on a side) -> count (1x1; in 2 = last frame's state) -> outlets 2 to 5
# (count / Scale, went up, went down, rate); count out 5 -> hold -> count in 2. A raw-box network turns Vsynth's `dim W H`
# into each sum stage's @dim and in_w / in_h / out_w / out_h Params; a [timer] between draws feeds `dt`. Bypass is the neutral
# on the picture outlets (shade) and on the count outlets (count); detect and the sum stages keep running.
#
# Render size: `dim` reads 1 inside a live Vsynth jit.gl.pix, so every stage takes the frame size from the
# `width` and `height` Params, driven by render_dim, and every stage's OUTPUT follows the render size (@adapt 0).
# The input must therefore be at the render size (the f_ solvers' outlets are); a smaller input is read at the
# wrong pitch. The spread loops are capped at 16 texels each side (spec D4, plan ADR-2).

CODEBOX_DIR = ""  # gen paths below are relative to this definition.py's own directory

patcher = {
    "name":        "f_cores",
    "prefix":      "cores",
    "object_name": "#0_cores_pix",
    "title":       "Cores",
    "archetype":   "processor",
    "in_type":     "vec",
    "bypass_mode": "param",
    "bypass_target": ["shade", "count"],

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
            "name":      "#0_cores_stage_detect",
            "gen":       "codebox_detect.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",   # output follows the render size (render_dim)
            "primary":   True,
        },
        {
            "id":        "hdist",
            "name":      "#0_cores_stage_hdist",
            "gen":       "codebox_hdist.gen",
            "n_inlets":  1,
            "n_outlets": 1,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
            "primary":   False,
        },
        {
            "id":        "shade",
            "name":      "#0_cores_stage_shade",
            "gen":       "codebox_shade.gen",
            "n_inlets":  1,
            "n_outlets": 2,
            "pix_attrs": "@adapt 0 @dim 256 256 @type float32",
            "primary":   False,
        },
        {"id": "s1", "name": "#0_cores_stage_s1", "gen": "codebox_sum.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 32 32 @type float32", "primary": False},
        {"id": "s2", "name": "#0_cores_stage_s2", "gen": "codebox_sum.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 4 4 @type float32", "primary": False},
        {"id": "s3", "name": "#0_cores_stage_s3", "gen": "codebox_sum.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 1 1 @type float32", "primary": False},
        {"id": "s4", "name": "#0_cores_stage_s4", "gen": "codebox_sum.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 1 1 @type float32", "primary": False},
        {"id": "count", "name": "#0_cores_stage_count", "gen": "codebox_count.gen", "n_inlets": 2, "n_outlets": 5,
         "pix_attrs": "@adapt 0 @dim 1 1 @type float32", "primary": False},
        {"id": "hold", "name": "#0_cores_stage_hold", "gen": "pass", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 1 1 @type float32", "primary": False},
    ],

    # [src_id, src_outlet, dst_id, dst_inlet]
    "pix_wires": [
        ["detect", 0, "hdist", 0],   # (plus, minus) marks, one texel each -> nearest mark in the row
        ["hdist", 0, "shade", 0],    # (dx plus, dx minus)                  -> exact distance, disc, outlets
        ["detect", 0, "s1", 0], ["s1", 0, "s2", 0], ["s2", 0, "s3", 0], ["s3", 0, "s4", 0],   # the count chain
        ["s4", 0, "count", 0],
        ["count", 4, "hold", 0],     # the state, this frame
        ["hold", 0, "count", 1],     # the state, last frame (cold inlet)
    ],

    "outlets": [
        {"comment": "marks",
         "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "The cores as white soft discs on black (luma; both charges unless Charge says otherwise). Shaped to feed f_vf_stamp as its stamp texture."},
        {"comment": "signed marks",
         "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "R = plus marks, G = minus marks, B = 0. Plus is a counterclockwise winding (a +1/2 defect on f_nematic). Not a vecfield."},
        {"comment": "count", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "How many cores the field has, divided by Scale: a 1x1 float32 texture (RGB equal), not clamped."},
        {"comment": "went up", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "1 for one frame when the count rose since the last frame, else 0. A 1x1 texture. Lags the field by a frame."},
        {"comment": "went down", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "1 for one frame when the count fell since the last frame, else 0. A 1x1 texture."},
        {"comment": "rate", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "How fast the count is changing, smoothed (Smooth, in ms), divided by Scale: a 1x1 texture."},
    ],

    # Outlets 0 and 1 come from stage shade, outlets 2 to 5 from stage count (not the primary).
    "outlet_source": {0: ["shade", 0], 1: ["shade", 1], 2: ["count", 0], 3: ["count", 1], 4: ["count", 2], 5: ["count", 3]},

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
            "hint": "Which cores to mark. Plus is a counterclockwise winding (a +1/2 defect on f_nematic), Minus the clockwise ones.",
            "label": "Charge",
            "pix_target": "shade",
        },
        {"name": "rate_ms", "type": "float", "min": 0.0, "max": 2000.0, "default": 250.0,
         "hint": "Smoothing time for the rate outlet, in milliseconds. 0 follows every change at once.",
         "label": "Smooth", "pix_target": "count"},
        {"name": "full_scale", "type": "float", "widget": "numbox", "min": 1.0, "max": 1000.0, "default": 64.0,
         "hint": "The count that reads as 1 on the count and rate outlets. Not clamped: more cores read above 1.",
         "label": "Scale", "pix_target": "count"},
        # Driven by the module's own logic (messages from the patcher), never by a dial
        {"name": "dt", "type": "internal", "pix_target": "count"},
        {"name": "in_w", "type": "internal", "pix_target": ["s1", "s2", "s3", "s4"]},
        {"name": "in_h", "type": "internal", "pix_target": ["s1", "s2", "s3", "s4"]},
        {"name": "out_w", "type": "internal", "pix_target": ["s1", "s2", "s3", "s4"]},
        {"name": "out_h", "type": "internal", "pix_target": ["s1", "s2", "s3", "s4"]},
        # Render size, driven by Vsynth through render_dim (never set by hand).
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "bypass", "type": "bypass"},
    ],
}

# ---- raw boxes: the stage-size ladder and the timer --------------------------------------------------------
def _box(i, cls, rect, **kw):
    b = {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": rect}
    b.update(kw)
    return {"box": b}


def _obj(i, text, nin, nout, rect, otypes=None):
    return _box(i, "newobj", rect, text=text, numinlets=nin, numoutlets=nout, outlettype=otypes or [""] * nout)


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"      # int = a raw box, str = a full id
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


# Object ids the builder gave the chain stages (primary detect = obj-5, supports obj-50... in chain order: hdist 50, shade 51,
# s1 to s4 52 to 55, count 56, hold 57); checked against the built patcher by tests/modules/cores/test_cores_count.py.
_STAGE = {"s1": "obj-52", "s2": "obj-53", "s3": "obj-54", "s4": "obj-55", "count": "obj-56"}

_raw, _lines = [], []
# r dim -> route dim -> unpack i i  (the render size W H; unpack fires H first, then W)
_raw += [_obj(1, "r dim", 0, 1, [420.0, 20.0, 50.0, 22.0]),
         _obj(2, "route dim", 1, 2, [420.0, 50.0, 70.0, 22.0]),
         _obj(3, "unpack i i", 1, 2, [420.0, 80.0, 70.0, 22.0], ["int", "int"])]
_lines += [_line(1, 0, 2, 0), _line(2, 0, 3, 0)]
# per axis: x0 = unpack outlet, x_s = [expr ($i1 + 7) / 8] of x_(s-1)
_x = {"w": {0: (3, 0)}, "h": {0: (3, 1)}}          # (box, outlet) that carries x_0; unpack outlet 0 = W, 1 = H
_n = 10
for axis in ("w", "h"):
    for s in range(1, 5):
        _raw.append(_obj(_n, "expr ($i1 + 7) / 8", 1, 1, [420.0 + 90 * (axis == "h"), 120.0 + 30 * s, 110.0, 22.0], ["int"]))
        _lines.append(_line(_x[axis][s - 1][0], _x[axis][s - 1][1], _n, 0))
        _x[axis][s] = (_n, 0)
        _n += 1
for s in range(1, 5):
    stage = _STAGE[f"s{s}"]
    for name, axis, idx in (("in_w", "w", s - 1), ("in_h", "h", s - 1), ("out_w", "w", s), ("out_h", "h", s)):
        _raw.append(_obj(_n, f"prepend param {name}", 1, 1, [620.0 + 130 * (s - 1), 120.0 + 25 * len(_raw) % 200, 120.0, 22.0]))
        _lines += [_line(_x[axis][idx][0], _x[axis][idx][1], _n, 0), _line(_n, 0, stage, 0)]
        _n += 1
    _raw += [_obj(_n, "pack i i", 2, 1, [620.0 + 130 * (s - 1), 400.0, 60.0, 22.0]),
             _obj(_n + 1, "prepend dim", 1, 1, [620.0 + 130 * (s - 1), 430.0, 80.0, 22.0])]
    _lines += [_line(_x["w"][s][0], _x["w"][s][1], _n, 0), _line(_x["h"][s][0], _x["h"][s][1], _n, 1),
               _line(_n, 0, _n + 1, 0), _line(_n + 1, 0, stage, 0)]
    _n += 2
# elapsed seconds per draw: r draw -> [t b b]; right -> [timer] right inlet (report), left -> [timer] left (restart)
_raw += [_obj(_n, "r draw", 0, 1, [60.0, 560.0, 50.0, 22.0]),
         _obj(_n + 1, "t b b", 1, 2, [60.0, 590.0, 40.0, 22.0], ["bang", "bang"]),
         _obj(_n + 2, "timer", 2, 1, [60.0, 620.0, 50.0, 22.0], ["float"]),
         _obj(_n + 3, "/ 1000.", 2, 1, [60.0, 650.0, 60.0, 22.0], ["float"]),
         _obj(_n + 4, "prepend param dt", 1, 1, [60.0, 680.0, 110.0, 22.0])]
_lines += [_line(_n, 0, _n + 1, 0), _line(_n + 1, 1, _n + 2, 1), _line(_n + 1, 0, _n + 2, 0),
           _line(_n + 2, 0, _n + 3, 0), _line(_n + 3, 0, _n + 4, 0), _line(_n + 4, 0, _STAGE["count"], 0)]

patcher["raw_boxes"] = _raw
patcher["raw_lines"] = _lines

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {}
# END overrides
