"""
f_meander -- definition.py   (spec, plan, tasks: .specify/stable/f_meander/)

A generator: one closed line that lengthens where a picture is bright, shortens where it is dark, and never crosses itself. With nothing
patched it follows two slow lights of its own. Outlet 0 is the line, white over black; outlet 1 the inside of the line, white.

One frame, set off by `r draw`, in this order:
    1  through a gate that bypass closes: package/javascript/f_meander.js moves the line and writes two meshes, the line
       (package/javascript/f_lines.js) and a fan of triangles from the middle of the frame for the inside
    2  pic (64 cells on the long side; the script sets it): the picture, or the two lights -> readback -> the script, next frame
    3  when the context renders: line -> capture (float32, depth test) -> line -> outlet 0;  fan -> capture (float32, added) -> mask -> outlet 1

The picture waits at pic's second inlet. Its vs_inState sets pic's `src_pic`, which chooses the picture or the lights.
Bypass makes both outlets black and closes the gate, which stops the line.

Messages with no control: `restart` starts a small ring in the brightest part of the picture, `timing 1` prints ms per frame, the step,
drawing and slowest, with the point count, every 5 s.

Sources: spec.md, "Sources".
"""


def _stage(i, dim, n_in=1):
    return {"id": i, "name": f"#0_meander_{i}", "gen": f"codebox_{i}.gen", "n_inlets": n_in, "n_outlets": 1,
            "pix_attrs": f"@adapt 0 @dim {dim} @type float32", "primary": i == "line"}


def _dial(name, lo, hi, default, label, hint, **kw):
    return {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label, "pix_wire": False, "hint": hint, **kw}


patcher = {
    "name":        "f_meander",
    "prefix":      "meander",
    "title":       "Meander",
    "archetype":   "source",
    "render_trigger": "inlet",          # the captures drive the line and mask stages

    "render_dim": {
        "width_param":  "fw",
        "height_param": "fh",
        "param_stages": ["pic", "line"],
        "size_stages":  ["line", "mask"],
    },
    "bypass_mode":   "param",
    "bypass_target": ["line", "mask"],

    "inlet_comment": "control",
    "inlet_fanout":  {"texture": []},      # a texture patched here by mistake must not reach the line stage, where it would draw over the line
    "mod_inlets": [
        {"label": "picture: the line grows in its light", "fanout": [["pic", 1]]},
    ],

    "presentation_width":  156,
    "presentation_height": 208,

    "params": [
        _dial("grow", 0, 0.2, 0.03, "Grow", "How quickly the line lengthens where the picture is bright"),
        _dial("shrink", 0.001, 0.3, 0.05, "Shrink", "How quickly the line shortens where the picture is dark"),
        _dial("level", 0, 1, 0.5, "Level", "The brightness where the picture changes from shrinking the line to growing it"),
        {"name": "speed", "type": "int", "min": 0, "max": 4, "default": 1, "label": "Speed", "widget": "numbox", "pix_wire": False, "hint": "Growth steps a frame. 0 holds the line still"},
        _dial("stiffness", 0, 0.3, 0.3, "Stiff", "How much the line resists bending. Low is crinkled", widget="numbox"),
        _dial("width", 1, 60, 10, "Width", "How wide the line is drawn, in pixels of a frame 720 high", widget="numbox"),
        _dial("spacing", 24, 90, 36, "Spacing", "How far the line keeps from itself, in pixels of a frame 720 high. A change starts over", widget="numbox"),
        {"name": "restart", "type": "raw_ui"},
        {"name": "timing", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "fw",          "type": "internal"},
        {"name": "fh",          "type": "internal"},
        {"name": "gw",          "type": "internal"},
        {"name": "gh",          "type": "internal"},
        {"name": "lap",         "type": "internal"},
        {"name": "src_pic",     "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "outlets": [{"comment": "line"},
                {"comment": "mask: white inside the line"}],
    "outlet_source": {1: ["mask", 0]},

    "pix_chain": [_stage("pic", "64 36", n_in=2), _stage("line", "640 640"), _stage("mask", "640 640")],
    "pix_wires": [],
}


# ---- raw boxes: the script, its meshes and the order of a frame ---------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params, then the bypass jsui; support pix follow in chain order; the
# picture inlet's vs_inState is obj-101.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "text_button")]
_BASE = max(50, 20 + 3 * len(_UI) + 2)
_ROUTE, _LINE, _PIC, _MASK, _BYPASS, _STATE = "obj-4", "obj-5", f"obj-{_BASE}", f"obj-{_BASE + 1}", f"obj-{20 + 3 * len(_UI)}", "obj-101"
_NODE, _NODE2 = "#0.mescene", "#0.memask"


def _widget(name):
    return f"obj-{20 + 3 * _UI.index(name)}"


def _box(i, cls, nin, nout, rect, otypes=None, **kw):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": cls, "numinlets": nin, "numoutlets": nout,
                    "outlettype": otypes or [""] * nout, "patching_rect": [float(v) for v in rect], **kw}}


def _obj(i, text, nin, nout, rect, otypes=None, cls="newobj"):
    return _box(i, cls, nin, nout, rect, otypes, text=text)


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


def _column(k):
    return 21.0 + 37.0 * k          # center of a number box


def _wide(k):
    return 31.0 + 47.0 * k          # center of a dial


_TEXT = dict(fontname="Ableton Sans Light", fontsize=9.5, textjustification=1)


def _button(i, message, label, k, y, hint):
    """A panel button that sends `message` to the script, with its label above it"""
    x = 500 + 120 * i
    return [_box(40 + i, "button", 1, 1, [x, 160, 24, 24], ["bang"], presentation=1, presentation_rect=[_column(k) - 12, y + 19, 24.0, 24.0],
                 varname=f"{message}_button", hint=hint, annotation=hint),
            _box(50 + i, "comment", 1, 0, [x + 30, 160, 50, 18], presentation=1, presentation_rect=[_column(k) - 25, y, 50.0, 18.0], text=label,
                 varname=f"lbl_{message}", **_TEXT)]


_JS, _MESH, _CAPTURE, _READ, _INFO = 1, 2, 3, 4, 5
_RAW = ["restart", "timing"]        # messages, in the order of the raw_ui params
_MESHES = "@draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @cull_face 0 @transform_reset 2"
_CATCH = "@capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0"

patcher["raw_boxes"] = [
    _obj(_JS, "v8 f_meander.js", 1, 7, [500, 400, 400, 22]),
    _obj(_MESH, f"jit.gl.mesh {_NODE} {_MESHES} @depth_enable 1 @blend_enable 0", 9, 2, [500, 450, 900, 22]),
    _obj(_CAPTURE, f"jit.gl.node vsynth @name {_NODE} {_CATCH}", 1, 3, [500, 490, 600, 22], ["jit_gl_texture", "", ""]),
    # the fan's triangles are added together, so the capture counts how many cover a pixel
    _obj(6, f"jit.gl.mesh {_NODE2} {_MESHES} @depth_enable 0 @blend_enable 1 @blend_mode 1 1", 9, 2, [500, 530, 960, 22]),
    _obj(7, f"jit.gl.node vsynth @name {_NODE2} {_CATCH}", 1, 3, [500, 570, 600, 22], ["jit_gl_texture", "", ""]),
    _obj(_READ, "jit.gl.asyncread vsynth @enable 1", 1, 2, [960, 400, 220, 22], ["jit_matrix", ""]),
    _box(_INFO, "comment", 1, 0, [960, 440, 130, 18], presentation=1, presentation_rect=[8.0, 187.0, 140.0, 18.0], text="",
         varname="meander_info", **{**_TEXT, "textjustification": 0}),
    # one frame, in order: the line, then the picture
    _obj(10, "r draw", 0, 1, [500, 260, 50, 22], ["bang"]),
    _obj(11, "t b b", 1, 2, [500, 290, 60, 22], ["bang", "bang"]),
    _obj(12, "gate 1 1", 2, 1, [580, 330, 60, 22]),
    _obj(13, "== 0", 2, 1, [580, 290, 40, 22], ["int"]),
    _obj(14, "r dim", 0, 1, [680, 290, 40, 22]),
    _obj(15, "print f_meander", 1, 0, [960, 470, 90, 22]),
    _obj(16, "prepend param src_pic", 1, 1, [740, 290, 130, 22]),
    # controls
    *[_obj(60 + i, f"prepend {n}", 1, 1, [500 + 100 * i, 220, 95, 22]) for i, n in enumerate(_UI)],
    _obj(30, "restart", 2, 1, [740, 190, 95, 22], cls="message"),
    _obj(31, "prepend timing", 1, 1, [840, 190, 95, 22]),
    *_button(0, "restart", "Restart", 0, 142.0, "Start a small ring in the brightest part of the picture"),
]
patcher["raw_lines"] = [
    _line(10, 0, 11, 0), _line(11, 1, 12, 1), _line(11, 0, _PIC, 0),
    _line(_BYPASS, 0, 13, 0), _line(13, 0, 12, 0), _line(12, 0, _JS, 0),
    _line(14, 0, _JS, 0), _line(14, 0, _CAPTURE, 0), _line(14, 0, 7, 0),
    _line(_STATE, 1, 16, 0), _line(16, 0, _PIC, 0),
    _line(_JS, 0, _MESH, 0), _line(_JS, 1, _MESH, 3), _line(_JS, 2, 6, 0), _line(_JS, 3, 6, 3),
    _line(_JS, 4, _INFO, 0), _line(_JS, 5, 15, 0), _line(_JS, 6, _PIC, 0),
    _line(_CAPTURE, 0, _LINE, 0), _line(7, 0, _MASK, 0),
    _line(_PIC, 0, _READ, 0), _line(_READ, 0, _JS, 0),
    *[x for i, n in enumerate(_UI) for x in (_line(_widget(n), 0, 60 + i, 0), _line(60 + i, 0, _JS, 0))],
    *[x for i in range(len(_RAW)) for x in (_line(_ROUTE, len(_UI) + i, 30 + i, 0), _line(30 + i, 0, _JS, 0))],
    _line(40, 0, 30, 0),
]


# ---- panel: dials (what the line does with the picture), number boxes (amounts, set once), then Restart ------------------
_DIALS, _BOXES = _UI[:3], _UI[3:]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    **{f"{n}.label": {"presentation_rect": [_wide(k) - 25, 20.0, 50.0, 18.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.ctl": {"presentation_rect": [_wide(k) - 13.5, 38.0, 27.0, 43.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 95.0, 50.0, 18.0]} for k, n in enumerate(_BOXES)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 17, 126.0, 34.0, 15.0]} for k, n in enumerate(_BOXES)},
}
# END overrides


def _strip(y, names, glyphs, at):
    return {"y": y, "glyphs": [(n, g, at(k) - 14) for k, (n, g) in enumerate(zip(names, glyphs))]}


patcher["glyph_strips"] = [
    _strip(81.0, _DIALS, ("deposit", "fade_tail", "threshold"), _wide),
    _strip(113.0, _BOXES, ("speed_arrow", "pull_home", "thickness", "grain_size"), _column),
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "rows": [["grow", "shrink", "level"], ["speed", "stiffness", "width", "spacing"]],
    "buttons": ["restart"],
}
