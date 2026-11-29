# f_cores_count patcher definition: the number of cores in a field, as a 1x1 control texture, plus "went up" and
# "went down" pulses and a smoothed rate. Input to build/build_patcher.py
# Spec: .specify/f_cores_count/{spec,plan,tasks}.md   Created: 2026-11-29   Origin: ideas/cores_next_steps.md item 3
#
# ARCHITECTURE NOTE -- detect, four sum stages, a counter, one state loop
#
#   detect (primary; the texture inlet reaches it; render size) -> s1 -> s2 -> s3 -> s4 (each ceil(in / 8) square-ish)
#   s4 (1x1 count) -> count (1x1; in 2 = the state held from last frame) -> outlets 0 to 3; count out 5 -> hold -> count in 2
#
# detect is a PINNED COPY of src/f_cores/codebox_detect.gen (Matt, 2026-11-29): tests/modules/cores_count pins the two
# files byte for byte, so a change to f_cores' detector fails that test until this copy is updated on purpose.
# The sum stages are one file used four times; their sizes are NOT the render size, so a small raw-box network turns
# Vsynth's `dim W H` broadcast into each stage's own @dim and its in_w / in_h / out_w / out_h Params
# (out = (in + 7) / 8 in Max integer division). Four stages cover frames up to 4096 on a side.
# dt for the smoothing comes from a [timer] between draws (r draw -> [t b b] -> timer -> / 1000. -> param dt).
# Bypass: the neutral (black, alpha 1) on every outlet, through Param bypass_gate in `count` (the solver keeps running).

CODEBOX_DIR = ""  # gen paths below are relative to this definition.py's own directory

patcher = {
    "name":        "f_cores_count",
    "prefix":      "ccount",
    "title":       "Core count",
    "archetype":   "processor",
    "in_type":     "vec",
    "bypass_mode": "param",
    "bypass_target": "count",

    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["detect"],
        "size_stages":  ["detect"],
    },

    "presentation_width":  190,
    "presentation_height": 100,

    "pix_chain": [
        {"id": "detect", "name": "#0_ccount_stage_detect", "gen": "codebox_detect.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 256 256 @type float32", "primary": True},
        {"id": "s1", "name": "#0_ccount_stage_s1", "gen": "codebox_sum.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 32 32 @type float32", "primary": False},
        {"id": "s2", "name": "#0_ccount_stage_s2", "gen": "codebox_sum.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 4 4 @type float32", "primary": False},
        {"id": "s3", "name": "#0_ccount_stage_s3", "gen": "codebox_sum.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 1 1 @type float32", "primary": False},
        {"id": "s4", "name": "#0_ccount_stage_s4", "gen": "codebox_sum.gen", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 1 1 @type float32", "primary": False},
        {"id": "count", "name": "#0_ccount_stage_count", "gen": "codebox_count.gen", "n_inlets": 2, "n_outlets": 5,
         "pix_attrs": "@adapt 0 @dim 1 1 @type float32", "primary": False},
        {"id": "hold", "name": "#0_ccount_stage_hold", "gen": "pass", "n_inlets": 1, "n_outlets": 1,
         "pix_attrs": "@adapt 0 @dim 1 1 @type float32", "primary": False},
    ],

    # [src_id, src_outlet, dst_id, dst_inlet]
    "pix_wires": [
        ["detect", 0, "s1", 0], ["s1", 0, "s2", 0], ["s2", 0, "s3", 0], ["s3", 0, "s4", 0],
        ["s4", 0, "count", 0],
        ["count", 4, "hold", 0],      # the state, this frame
        ["hold", 0, "count", 1],      # the state, last frame (cold inlet)
    ],

    "outlets": [
        {"comment": "count", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "How many cores the field has, divided by Scale: a 1x1 float32 texture (RGB equal), not clamped."},
        {"comment": "went up", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "1 for one frame when the count rose since the last frame, else 0. A 1x1 texture. Lags the field by a frame."},
        {"comment": "went down", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "1 for one frame when the count fell since the last frame, else 0. A 1x1 texture."},
        {"comment": "rate", "color": [0.55, 0.55, 0.55, 1.0],
         "hint": "How fast the count is changing, smoothed (Smooth, in ms), divided by Scale: a 1x1 texture."},
    ],
    "outlet_source": {0: ["count", 0], 1: ["count", 1], 2: ["count", 2], 3: ["count", 3]},

    "params": [
        {"name": "rate_ms", "type": "float", "min": 0.0, "max": 2000.0, "default": 250.0,
         "hint": "Smoothing time for the rate outlet, in milliseconds. 0 follows every change at once.",
         "label": "Smooth", "pix_target": "count"},
        {"name": "full_scale", "type": "float", "widget": "numbox", "min": 1.0, "max": 1000.0, "default": 64.0,
         "hint": "The count that reads as 1 on the count and rate outlets. Not clamped: more cores read above 1.",
         "label": "Scale", "pix_target": "count"},
        # Driven by the module's own logic (messages from the patcher), never by a dial
        {"name": "width", "type": "internal"},
        {"name": "height", "type": "internal"},
        {"name": "dt", "type": "internal", "pix_target": "count"},
        {"name": "in_w", "type": "internal", "pix_target": ["s1", "s2", "s3", "s4"]},
        {"name": "in_h", "type": "internal", "pix_target": ["s1", "s2", "s3", "s4"]},
        {"name": "out_w", "type": "internal", "pix_target": ["s1", "s2", "s3", "s4"]},
        {"name": "out_h", "type": "internal", "pix_target": ["s1", "s2", "s3", "s4"]},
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


# Object ids the builder gave the chain stages (primary detect = obj-5, supports obj-50... in chain order);
# checked against the built patcher by tests/modules/cores_count/test_cores_count.py.
_STAGE = {"s1": "obj-50", "s2": "obj-51", "s3": "obj-52", "s4": "obj-53", "count": "obj-54"}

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
