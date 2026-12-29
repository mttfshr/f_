"""
f_branch -- definition.py   (spec, plan, tasks: .specify/stable/f_branch/)

A generator: a tree that grows from a root toward the bright parts of a picture and pulls back when the light goes. With nothing patched it
reaches for two slow lights of its own. Outlet 0 is the branches, over black; outlet 1 a soft dot at each tip; outlet 2 an f_vecfield that runs
along the branches, from the root outward; outlet 3 a flash where a branch has just grown. Outlets 1 to 3 are for driving other modules.

One frame, set off by `r draw`, in this order:
    1  through a gate that bypass closes: package/javascript/f_branch.js grows the tree and writes two meshes, its branches and its tips
       (package/javascript/f_lines.js)
    2  pic (90 high, as wide as the frame's shape asks; the script sets it): the picture -> readback -> the script, next frame
    3  when the context renders: branches -> capture (float32) -> line -> outlet 0, and -> flow -> outlets 2 and 3;  tips -> capture (float32) -> tips -> outlet 1

The picture waits at pic's second inlet, so pic runs once a frame whether or not one is patched. The picture inlet's vs_inState tells the
script which (`patched 0` or `1`); the two lights are in the script.
Bypass makes outlets 0, 1 and 3 black and 2 the zero field, and closes the gate, which stops the tree.

Messages with no control, places 0 to 1 from the top left: `root <x> <y>` drags the tree by its root, `cut <x> <y>` cuts the nearest branch (the
Cut button picks a place on the trunk), `replant <x> <y>` drops the tree and starts another there, `timing 1` prints ms per frame, growth,
drawing and slowest, every 5 s.

Sources: spec.md, "Sources".
"""


def _stage(i, dim, n_in=1, n_out=1):
    return {"id": i, "name": f"#0_branch_{i}", "gen": f"codebox_{i}.gen", "n_inlets": n_in, "n_outlets": n_out,
            "pix_attrs": f"@adapt 0 @dim {dim} @type float32", "primary": i == "line"}


def _dial(name, lo, hi, default, label, hint, **kw):
    return {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label, "pix_wire": False, "hint": hint, **kw}


patcher = {
    "name":        "f_branch",
    "prefix":      "branch",
    "title":       "Branch",
    "archetype":   "source",
    "render_trigger": "inlet",          # the capture drives the line stage

    "render_dim": {
        "width_param":  "fw",
        "height_param": "fh",
        "param_stages": ["pic", "line", "flow", "tips"],
        "size_stages":  ["line", "flow", "tips"],
    },
    "bypass_mode":   "param",
    "bypass_target": ["line", "flow", "tips"],

    "inlet_comment": "control",
    "inlet_fanout":  {"texture": []},      # a texture patched here by mistake must not reach the line stage, where it would draw over the branches
    "mod_inlets": [
        {"label": "picture: the tree grows toward its light", "fanout": [["pic", 1]]},
    ],

    "presentation_width":  156,
    "presentation_height": 208,

    "params": [
        _dial("speed", 0, 3, 1, "Speed", "How fast branches grow, in frame heights a second. 0 holds the tree still"),
        _dial("linger", 0, 5, 0.15, "Linger", "How long a branch stays after its light has gone, in seconds. Shows when the light moves"),
        _dial("level", 0, 0.9, 0.3, "Level", "The brightness where the picture starts to attract branches. High leaves only the brightest parts"),
        _dial("density", 0.05, 1, 0.5, "Density", "How closely the branches fill the light. More is finer, and slower"),
        _dial("width", 0.3, 5, 1, "Width", "How thick the branches are drawn", widget="numbox"),
        {"name": "reach", "type": "float", "min": 2, "max": 60, "default": 20, "label": "Reach", "widget": "numbox", "pix_target": "flow",
         "hint": "How far from a branch the flow (outlet 2) and the flash (outlet 3) are felt. 720 would be the frame's height"},
        {"name": "gain", "type": "float", "min": -4, "max": 4, "default": 1, "label": "Gain", "widget": "numbox", "pix_target": "flow",
         "hint": "Strength of the flow (outlet 2). Below 0 it runs toward the root"},
        _dial("fade", 0.05, 5, 0.5, "Fade", "How long the flash on outlet 3 lasts after a branch grows, in seconds", widget="numbox"),
        {"name": "cut", "type": "raw_ui"},
        {"name": "restart", "type": "raw_ui"},
        {"name": "root", "type": "raw_ui"},
        {"name": "replant", "type": "raw_ui"},
        {"name": "timing", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "fw",          "type": "internal"},
        {"name": "fh",          "type": "internal"},
        {"name": "gw",          "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "outlets": [{"comment": "branches"},
                {"comment": "tips: a soft dot at each, brighter when new"},
                {"type": "vec", "comment": "vecfield: the flow, along the branches from the root"},
                {"comment": "flash where a branch has just grown"}],
    "outlet_source": {1: ["tips", 0], 2: ["flow", 0], 3: ["flow", 1]},

    "pix_chain": [_stage("pic", "90 90", n_in=2), _stage("line", "640 640"), _stage("flow", "640 640", n_out=2), _stage("tips", "640 640")],
    "pix_wires": [],
}


# ---- raw boxes: the script, its meshes and the order of a frame ---------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params, then the bypass jsui; support pix follow in chain order; the
# picture inlet's vs_inState is obj-101.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "text_button")]
_BASE = max(50, 20 + 3 * len(_UI) + 2)
_ROUTE, _LINE, _PIC, _FLOW, _TIPS, _BYPASS, _STATE = "obj-4", "obj-5", f"obj-{_BASE}", f"obj-{_BASE + 1}", f"obj-{_BASE + 2}", f"obj-{20 + 3 * len(_UI)}", "obj-101"
_NODE, _NODE2 = "#0.brscene", "#0.brtips"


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
    return 21.0 + 37.0 * k          # center


_TEXT = dict(fontname="Ableton Sans Light", fontsize=9.5, textjustification=1)


def _button(i, message, label, k, y, hint):
    """A panel button that sends `message` to the script, with its label above it"""
    x = 500 + 120 * i
    return [_box(40 + i, "button", 1, 1, [x, 160, 24, 24], ["bang"], presentation=1, presentation_rect=[_column(k) - 12, y + 19, 24.0, 24.0],
                 varname=f"{message}_button", hint=hint, annotation=hint),
            _box(50 + i, "comment", 1, 0, [x + 30, 160, 50, 18], presentation=1, presentation_rect=[_column(k) - 25, y, 50.0, 18.0], text=label,
                 varname=f"lbl_{message}", **_TEXT)]


_JS, _MESH, _CAPTURE, _READ, _INFO = 1, 2, 3, 4, 5
_SENT = [n for n in _UI if n != "gain"]              # the controls the script takes
_RAW = ["cut", "restart", "root", "replant", "timing"]        # messages, in the order of the raw_ui params
_DRAW = ("@draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @depth_enable 1 "
         "@blend_enable 0 @cull_face 0 @transform_reset 2")
_CATCH = "@capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0"

patcher["raw_boxes"] = [
    _obj(_JS, "v8 f_branch.js", 1, 7, [500, 400, 400, 22]),
    _obj(_MESH, f"jit.gl.mesh {_NODE} {_DRAW}", 9, 2, [500, 450, 900, 22]),
    _obj(_CAPTURE, f"jit.gl.node vsynth @name {_NODE} {_CATCH}", 1, 3, [500, 490, 600, 22], ["jit_gl_texture", "", ""]),
    _obj(6, f"jit.gl.mesh {_NODE2} {_DRAW}", 9, 2, [500, 530, 900, 22]),
    _obj(7, f"jit.gl.node vsynth @name {_NODE2} {_CATCH}", 1, 3, [500, 570, 600, 22], ["jit_gl_texture", "", ""]),
    _obj(_READ, "jit.gl.asyncread vsynth @enable 1", 1, 2, [960, 400, 220, 22], ["jit_matrix", ""]),
    _box(_INFO, "comment", 1, 0, [960, 440, 130, 18], presentation=1, presentation_rect=[8.0, 187.0, 140.0, 18.0], text="",
         varname="branch_info", **{**_TEXT, "textjustification": 0}),
    # one frame, in order: the tree, then the picture
    _obj(10, "r draw", 0, 1, [500, 260, 50, 22], ["bang"]),
    _obj(11, "t b b", 1, 2, [500, 290, 60, 22], ["bang", "bang"]),
    _obj(12, "gate 1 1", 2, 1, [580, 330, 60, 22]),
    _obj(13, "== 0", 2, 1, [580, 290, 40, 22], ["int"]),
    _obj(14, "r dim", 0, 1, [680, 290, 40, 22]),
    _obj(15, "print f_branch", 1, 0, [960, 470, 90, 22]),
    _obj(16, "prepend patched", 1, 1, [740, 290, 100, 22]),
    # controls
    *[_obj(60 + i, f"prepend {n}", 1, 1, [500 + 100 * i, 220, 95, 22]) for i, n in enumerate(_SENT)],
    *[_obj(30 + i, *((n, 2, 1) if n == "restart" else (f"prepend {n}", 1, 1)), [740 + 100 * i, 190, 95, 22], cls="message" if n == "restart" else "newobj")
      for i, n in enumerate(_RAW)],
    *_button(0, "cut", "Cut", 0, 142.0, "Cut the trunk somewhere: all beyond it falls, and the stump grows again. As a message: cut, across and down, 0 to 1"),
    *_button(1, "restart", "Restart", 1, 142.0, "Start over from the root with new points to grow toward"),
]
patcher["raw_lines"] = [
    _line(10, 0, 11, 0), _line(11, 1, 12, 1), _line(11, 0, _PIC, 0),
    _line(_BYPASS, 0, 13, 0), _line(13, 0, 12, 0), _line(12, 0, _JS, 0),
    _line(14, 0, _JS, 0), _line(14, 0, _CAPTURE, 0), _line(14, 0, 7, 0),
    _line(_STATE, 1, 16, 0), _line(16, 0, _JS, 0),
    _line(_JS, 0, _MESH, 0), _line(_JS, 1, _MESH, 3), _line(_JS, 2, 6, 0), _line(_JS, 3, 6, 3),
    _line(_JS, 4, _INFO, 0), _line(_JS, 5, 15, 0), _line(_JS, 6, _PIC, 0),
    _line(_CAPTURE, 0, _LINE, 0), _line(_CAPTURE, 0, _FLOW, 0), _line(7, 0, _TIPS, 0),
    _line(_PIC, 0, _READ, 0), _line(_READ, 0, _JS, 0),
    *[x for i, n in enumerate(_SENT) for x in (_line(_widget(n), 0, 60 + i, 0), _line(60 + i, 0, _JS, 0))],
    *[x for i in range(len(_RAW)) for x in (_line(_ROUTE, len(_UI) + i, 30 + i, 0), _line(30 + i, 0, _JS, 0))],
    _line(40, 0, 30, 0), _line(41, 0, 31, 0),
]


# ---- panel: dials (how the tree behaves), number boxes (amounts, set once), then Cut and Restart ------------------------
_DIALS, _BOXES = _UI[:4], _UI[4:8]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 20.0, 50.0, 18.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 13.5, 38.0, 27.0, 43.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 95.0, 50.0, 18.0]} for k, n in enumerate(_BOXES)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 17, 126.0, 34.0, 15.0]} for k, n in enumerate(_BOXES)},
}
# END overrides


def _strip(y, names, glyphs):
    return {"y": y, "glyphs": [(n, g, _column(k) - 14) for k, (n, g) in enumerate(zip(names, glyphs))]}


patcher["glyph_strips"] = [
    _strip(81.0, _DIALS, ("speed_arrow", "persist", "threshold", "grain_count")),
    _strip(113.0, _BOXES, ("thickness", "mark_radius", "push_sign", "trail")),
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "rows": [["speed", "linger", "level", "density"], ["width", "reach", "fade"]],
    "buttons": ["cut", "restart"],
}
