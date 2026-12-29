"""
f_slip -- definition.py   (spec, plan, tasks: .specify/stable/f_slip/)

A processor: a loop tries to keep every row of the picture in step, and hits, detuning or the picture's own brightness knock it out.
Outlet 0 is the picture with its rows moved, outlet 1 each row's shift as gray (0.5 = none).

One frame, set off by the picture's arrival, in this order:
    1  package/javascript/f_slip.js runs the lock down 540 rows -> strip of shifts, 1 x 540 -> move (cold) and map -> outlet 1
    2  the picture -> move -> outlet 0
    3  the picture, or with Feedback on the moved picture -> edge (brightness per row, 1 x 540) -> readback -> the script, next frame
The picture sets it off, and not `r draw`, so both outlets always show the same strip. Feedback needs no hold pair: its loop
passes through the readback, so no texture feeds itself.

Bypass passes the picture, sets outlet 1 to 0.5, and sends step 1's bang to map instead of the script, which stops the lock.

Messages with no control: `hit <strength> <direction>`, `timing 1` (prints the script's ms per frame every 5 s).

Sources: spec.md, "Sources".
"""


def _stage(i, attrs, n_in=1):
    return {"id": i, "name": f"#0_slip_{i}", "gen": f"codebox_{i}.gen", "n_inlets": n_in, "n_outlets": 1,
            "pix_attrs": f"@adapt 0 @dim {attrs} @type float32", "primary": i == "move"}


def _dial(name, lo, hi, default, label, hint):
    return {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label, "pix_wire": False, "hint": hint}


patcher = {
    "name":        "f_slip",
    "prefix":      "slip",
    "title":       "Slip",
    "archetype":   "processor",

    "render_dim": {
        "width_param":  "fw",
        "height_param": "fh",
        "param_stages": ["edge", "move"],
        "size_stages":  ["move", "map"],
    },
    "bypass_mode":   "param",
    "bypass_target": ["move", "map"],

    "inlet_comment": "picture / control",
    "inlet_fanout":  {"texture": [["obj-raw-1", 0]]},

    "presentation_width":  196,
    "presentation_height": 150,

    "params": [
        _dial("grip", 0, 1, 0.5, "Grip", "How hard the picture holds its place. Low recovers slowly from a hit; high catches a slipping picture"),
        _dial("damping", 0, 1, 0.5, "Damping", "Low overshoots and rings before it settles, and holds less firmly. High settles without swinging"),
        _dial("pull", 0, 1, 0.3, "Pull", "How much the picture's own brightness bends it. 0 leaves only Hit, Detune and Roll"),
        _dial("detune", 0, 1, 0, "Detune", "Pushes the rows out of step: first they lean, then slip now and then, then slide away. More Grip catches them"),
        _dial("roll", -1, 1, 0, "Roll", "Rolls the frame, up to the left and down to the right. Small amounts are held back by Grip"),
        {"name": "feedback", "type": "text_button", "options": ["Feedback off", "Feedback on"], "default": 0, "pix_wire": False,
         "hint": "On: Pull follows the bent picture instead of the one coming in"},
        {"name": "hit", "type": "raw_ui"},
        {"name": "timing", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "fw",          "type": "internal"},
        {"name": "fh",          "type": "internal"},
        {"name": "roll_amt",    "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "outlets": [{"comment": "picture"},
                {"comment": "each row's shift: 0.5 = none, 0 and 1 = half a width left and right"}],
    "outlet_source": {1: ["map", 0]},

    "pix_chain": [_stage("edge", "1 540"), _stage("move", "640 640", n_in=2), _stage("map", "640 640")],
    "pix_wires": [],
}


# ---- raw boxes: the script, its readback and the order of a frame ------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params, then the bypass jsui; support pix follow in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "text_button")]
_ROUTE, _MOVE, _EDGE, _MAP, _BYPASS = "obj-4", "obj-5", "obj-50", "obj-51", f"obj-{20 + 3 * len(_UI)}"
_DIALS = _UI[:5]


def _widget(name):
    return f"obj-{20 + 3 * _UI.index(name)}"


def _box(i, cls, nin, nout, rect, otypes=None, **kw):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": cls, "numinlets": nin, "numoutlets": nout,
                    "outlettype": otypes or [""] * nout, "patching_rect": [float(v) for v in rect], **kw}}


def _obj(i, text, nin, nout, rect, otypes=None):
    return _box(i, "newobj", nin, nout, rect, otypes, text=text)


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


_ORDER, _GATE, _JS, _STRIP, _PICK, _READ = 1, 2, 3, 4, 5, 6
_HINT = "Knock the picture sideways and down. As a message: hit, a strength (1), a direction (1 or -1)"

patcher["raw_boxes"] = [
    _obj(_ORDER, "t l l b", 1, 3, [500, 300, 60, 22], ["", "", "bang"]),
    _obj(_GATE, "gate 2 1", 2, 2, [600, 360, 60, 22]),               # 1 = the script, 2 = bypassed
    _obj(_JS, "v8 f_slip.js", 1, 3, [600, 420, 200, 22]),
    _obj(_STRIP, "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", 1, 2, [600, 480, 380, 22], ["jit_gl_texture", ""]),
    _obj(_PICK, "switch 2 1", 3, 1, [500, 540, 70, 22]),             # what edge measures: 1 = the picture, 2 = the moved picture
    _obj(_READ, "jit.gl.asyncread vsynth @enable 1", 1, 2, [500, 600, 220, 22], ["jit_matrix", ""]),
    _obj(7, "+ 1", 2, 1, [660, 320, 40, 22], ["int"]),
    _obj(8, "+ 1", 2, 1, [500, 510, 40, 22], ["int"]),
    _obj(9, "prepend param roll_amt", 1, 1, [820, 450, 150, 22]),
    _obj(10, "print f_slip", 1, 0, [1000, 450, 80, 22]),
    # controls
    *[_obj(20 + i, f"prepend {n}", 1, 1, [500 + 100 * i, 240, 95, 22]) for i, n in enumerate(_DIALS)],
    _obj(25, "prepend hit", 1, 1, [1000, 240, 80, 22]),
    _obj(26, "prepend timing", 1, 1, [1100, 240, 95, 22]),
    _box(30, "button", 1, 1, [1000, 200, 24, 24], ["bang"], presentation=1, presentation_rect=[155.0, 114.0, 28.0, 28.0],
         varname="hit_button", hint=_HINT, annotation=_HINT),
    _box(31, "comment", 1, 0, [1030, 200, 50, 18], presentation=1, presentation_rect=[144.0, 96.0, 50.0, 18.0], text="Hit",
         fontname="Ableton Sans Light", fontsize=9.5, textjustification=1, varname="lbl_hit"),
]
patcher["raw_lines"] = [
    _line(_ORDER, 2, _GATE, 1), _line(_ORDER, 1, _MOVE, 0), _line(_ORDER, 0, _PICK, 1),       # right first: lock, picture, readback
    _line(_BYPASS, 0, 7, 0), _line(7, 0, _GATE, 0),
    _line(_GATE, 0, _JS, 0), _line(_GATE, 1, _MAP, 0),
    _line(_JS, 0, _STRIP, 0), _line(_STRIP, 0, _MOVE, 1), _line(_STRIP, 0, _MAP, 0),
    _line(_JS, 1, 9, 0), _line(9, 0, _MOVE, 0),
    _line(_JS, 2, 10, 0),
    _line(_widget("feedback"), 0, 8, 0), _line(8, 0, _PICK, 0),
    _line(_MOVE, 0, _PICK, 2), _line(_PICK, 0, _EDGE, 0), _line(_EDGE, 0, _READ, 0), _line(_READ, 0, _JS, 0),
    *[x for i, n in enumerate(_DIALS) for x in (_line(_widget(n), 0, 20 + i, 0), _line(20 + i, 0, _JS, 0))],
    _line(_ROUTE, len(_UI), 25, 0), _line(30, 0, 25, 0), _line(25, 0, _JS, 0),
    _line(_ROUTE, len(_UI) + 1, 26, 0), _line(26, 0, _JS, 0),
]


# ---- panel: five dials, then Feedback and Hit --------------------------------------------------------------------------
def _column(k):
    return 21.0 + 37.0 * k          # center


# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 20.0, 50.0, 18.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 13.5, 38.0, 27.0, 43.0]} for k, n in enumerate(_DIALS)},
    "feedback.ctl": {"presentation_rect": [8.0, 119.0, 82.0, 17.0]},
}
# END overrides

patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [(n, g, _column(k) - 14) for k, (n, g) in enumerate(zip(_DIALS, ("hold_line", "fade_tail", "row_bend", "row_slip", "roll_arrow")))]},
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "title": ["feedback"],
    "rows": [["grip", "damping", "pull", "detune", "roll"]],
    "buttons": ["hit"],
}
