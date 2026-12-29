"""
f_crack -- definition.py   (spec, plan, tasks: .specify/stable/f_crack/)

A generator: a drying film that shrinks, cracks, and closes again wherever it is wet. A picture's light can do the wetting.
Outlet 0 is the cracks, white over black; outlet 1 how far each place has been pulled, an f_vecfield that points away from the cracks and
flips across them; outlet 2 an f_vecfield that runs along the cracks, the way each ran when it opened; outlet 3 a flash where a crack has
just opened. Outlets 1 to 3 are for driving other modules.

One frame, set off by `r draw`, in this order:
    1  through a gate that bypass closes: package/javascript/f_crack.js moves the film, breaks it, and writes two meshes: its lines
       (package/javascript/f_lines.js) and the film itself, colored by its pull and torn along the cracks
    2  pic (64 x 64): the picture, black when nothing is patched -> readback -> the script, next frame
    3  when the context renders: lines -> capture (float32) -> line -> outlet 0, and -> flow -> outlets 2 and 3;  film -> capture (float32) -> field -> outlet 1

The picture waits at pic's second inlet, so pic runs once a frame whether or not one is patched.
With nothing patched the film cracks once, settles and holds until it is played.
Bypass makes outlets 0 and 3 black and 1 and 2 the zero field, and closes the gate, which stops the film.

Messages with no control: `hit <x> <y>` (0 to 1 from the top left; the Hit button picks a place), `timing 1` (prints ms per frame,
film, drawing and slowest, every 5 s).

Sources: spec.md, "Sources".
"""


def _stage(i, dim, n_in=1, n_out=1):
    return {"id": i, "name": f"#0_crack_{i}", "gen": f"codebox_{i}.gen", "n_inlets": n_in, "n_outlets": n_out,
            "pix_attrs": f"@adapt 0 @dim {dim} @type float32", "primary": i == "line"}


def _dial(name, lo, hi, default, label, hint, **kw):
    return {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label, "pix_wire": False, "hint": hint, **kw}


patcher = {
    "name":        "f_crack",
    "prefix":      "crack",
    "title":       "Crack",
    "archetype":   "source",
    "render_trigger": "inlet",          # the capture drives the line stage

    "render_dim": {
        "width_param":  "fw",
        "height_param": "fh",
        "param_stages": ["pic", "line", "flow"],
        "size_stages":  ["line", "field", "flow"],
    },
    "bypass_mode":   "param",
    "bypass_target": ["line", "field", "flow"],

    "inlet_comment": "control",
    "inlet_fanout":  {"texture": []},      # a texture patched here by mistake must not reach the line stage, where it would draw over the cracks
    "mod_inlets": [
        {"label": "picture: its light heals the film", "fanout": [["pic", 1]]},
    ],

    "presentation_width":  196,
    "presentation_height": 208,

    "params": [
        _dial("shrink", 0, 0.2, 0.1, "Shrink", "How far the film pulls in as it dries. More opens more cracks, and wider ones"),
        _dial("bond", 0.01, 0.2, 0.1, "Bond", "How firmly the film holds to the surface. More makes more, smaller plates"),
        _dial("dry", 0, 1, 0.5, "Dry", "How quickly wet film dries and pulls again: from about 15 seconds down to 1"),
        _dial("run", 0.3, 1, 0.5, "Run", "How easily a crack goes on from its end. Low runs far, 1 leaves scattered dashes"),
        _dial("level", 0, 1, 0.5, "Level", "The brightness where the picture changes from breaking the film to healing it"),
        _dial("spacing", 16, 60, 40, "Spacing", "Size of the film's grain. Small is finer and slower. A change starts over", widget="numbox"),
        _dial("width", 0.1, 3, 0.3, "Width", "How wide the cracks are drawn", widget="numbox"),
        {"name": "gain", "type": "float", "min": -4, "max": 4, "default": 1, "label": "Gain", "widget": "numbox", "pix_target": ["field", "flow"],
         "hint": "Strength of the two fields. Below 0, outlet 1 points toward the cracks instead of away, and outlet 2 runs backward"},
        {"name": "reach", "type": "float", "min": 2, "max": 60, "default": 20, "label": "Reach", "widget": "numbox", "pix_target": "flow",
         "hint": "How far from a crack the flow (outlet 2) and the flash (outlet 3) are felt. 720 would be the frame's height"},
        _dial("fade", 0.05, 5, 0.5, "Fade", "How long the flash on outlet 3 lasts after a crack opens, in seconds", widget="numbox"),
        {"name": "heal", "type": "text_button", "options": ["Heal off", "Heal on"], "default": 1, "pix_wire": False,
         "hint": "On: cracks close where the picture is brighter than Level."},
        {"name": "steer", "type": "text_button", "options": ["Steer off", "Steer on"], "default": 0, "pix_wire": False,
         "hint": "On: dark parts of the picture are weaker, so cracks follow them"},
        {"name": "hit", "type": "raw_ui"},
        {"name": "wet", "type": "raw_ui"},
        {"name": "restart", "type": "raw_ui"},
        {"name": "timing", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "fw",          "type": "internal"},
        {"name": "fh",          "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "outlets": [{"comment": "cracks"},
                {"type": "vec", "comment": "vecfield: the pull, away from the cracks"},
                {"type": "vec", "comment": "vecfield: the flow, along the cracks"},
                {"comment": "flash where a crack has just opened"}],
    "outlet_source": {1: ["field", 0], 2: ["flow", 0], 3: ["flow", 1]},

    "pix_chain": [_stage("pic", "64 64", n_in=2), _stage("line", "640 640"), _stage("field", "640 640"), _stage("flow", "640 640", n_out=2)],
    "pix_wires": [],
}


# ---- raw boxes: the script, its mesh and the order of a frame ----------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params, then the bypass jsui; support pix follow in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "text_button")]
_BASE = max(50, 20 + 3 * len(_UI) + 2)
_ROUTE, _LINE, _PIC, _FIELD, _FLOW, _BYPASS = "obj-4", "obj-5", f"obj-{_BASE}", f"obj-{_BASE + 1}", f"obj-{_BASE + 2}", f"obj-{20 + 3 * len(_UI)}"
_NODE, _NODE2 = "#0.crscene", "#0.crfield"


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

patcher["raw_boxes"] = [
    _obj(_JS, "v8 f_crack.js", 1, 6, [500, 400, 400, 22]),
    _obj(_MESH, f"jit.gl.mesh {_NODE} @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @depth_enable 1 "
                "@blend_enable 0 @cull_face 0 @transform_reset 2", 9, 2, [500, 450, 900, 22]),
    _obj(_CAPTURE, f"jit.gl.node vsynth @name {_NODE} @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0",
         1, 3, [500, 490, 600, 22], ["jit_gl_texture", "", ""]),
    # the corners of a triangle differ in color here, which needs smooth_shading (docs/max-reference/mesh_capture.md)
    _obj(6, f"jit.gl.mesh {_NODE2} @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @depth_enable 1 "
            "@blend_enable 0 @cull_face 0 @smooth_shading 1 @transform_reset 2", 9, 2, [500, 530, 960, 22]),
    _obj(7, f"jit.gl.node vsynth @name {_NODE2} @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0",
         1, 3, [500, 570, 600, 22], ["jit_gl_texture", "", ""]),
    _obj(_READ, "jit.gl.asyncread vsynth @enable 1", 1, 2, [960, 400, 220, 22], ["jit_matrix", ""]),
    _box(_INFO, "comment", 1, 0, [960, 440, 130, 18], presentation=1, presentation_rect=[8.0, 187.0, 136.0, 18.0], text="",
         varname="crack_info", **{**_TEXT, "textjustification": 0}),
    # one frame, in order: the film, then the picture
    _obj(10, "r draw", 0, 1, [500, 260, 50, 22], ["bang"]),
    _obj(11, "t b b", 1, 2, [500, 290, 60, 22], ["bang", "bang"]),
    _obj(12, "gate 1 1", 2, 1, [580, 330, 60, 22]),
    _obj(13, "== 0", 2, 1, [580, 290, 40, 22], ["int"]),
    _obj(14, "r dim", 0, 1, [680, 290, 40, 22]),
    _obj(15, "print f_crack", 1, 0, [960, 470, 90, 22]),
    # controls
    *[_obj(60 + i, f"prepend {to}", 1, 1, [500 + 100 * i, 220, 95, 22]) for i, to in enumerate(_SENT)],
    *[_obj(30 + i, f"prepend {n}", 1, 1, [500 + 120 * i, 190, 95, 22]) for i, n in enumerate(("hit", "timing"))],
    *[_obj(32 + i, n, 2, 1, [740 + 120 * i, 190, 50, 22], cls="message") for i, n in enumerate(("wet", "restart"))],
    *_button(0, "hit", "Hit", 0, 142.0, "Hit the film somewhere. Best just after Wet. As a message: hit, across and down, 0 to 1"),
    *_button(1, "wet", "Wet", 1, 142.0, "Wet the whole film: every crack closes, and it dries again from there"),
    *_button(2, "restart", "Restart", 2, 142.0, "Start over with a new film"),
]
patcher["raw_lines"] = [
    _line(10, 0, 11, 0), _line(11, 1, 12, 1), _line(11, 0, _PIC, 0),
    _line(_BYPASS, 0, 13, 0), _line(13, 0, 12, 0), _line(12, 0, _JS, 0),
    _line(14, 0, _JS, 0), _line(14, 0, _CAPTURE, 0), _line(14, 0, 7, 0),
    _line(_JS, 0, _MESH, 0), _line(_JS, 1, _MESH, 3), _line(_JS, 4, _INFO, 0), _line(_JS, 5, 15, 0),
    _line(_JS, 2, 6, 0), _line(_JS, 3, 6, 3), _line(7, 0, _FIELD, 0),
    _line(_CAPTURE, 0, _LINE, 0), _line(_CAPTURE, 0, _FLOW, 0),
    _line(_PIC, 0, _READ, 0), _line(_READ, 0, _JS, 0),
    *[x for i, n in enumerate(_SENT) for x in (_line(_widget(n), 0, 60 + i, 0), _line(60 + i, 0, _JS, 0))],
    _line(_ROUTE, len(_UI), 30, 0), _line(40, 0, 30, 0), _line(30, 0, _JS, 0),
    _line(_ROUTE, len(_UI) + 1, 32, 0), _line(41, 0, 32, 0), _line(32, 0, _JS, 0),
    _line(_ROUTE, len(_UI) + 2, 33, 0), _line(42, 0, 33, 0), _line(33, 0, _JS, 0),
    _line(_ROUTE, len(_UI) + 3, 31, 0), _line(31, 0, _JS, 0),
]


# ---- panel: dials (what the film is like), number boxes (amounts, set once), then Hit, Wet and Restart beside the two switches -----------
_DIALS, _BOXES = _UI[:5], _UI[5:10]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 20.0, 50.0, 18.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 13.5, 38.0, 27.0, 43.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 95.0, 50.0, 18.0]} for k, n in enumerate(_BOXES)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 17, 126.0, 34.0, 15.0]} for k, n in enumerate(_BOXES)},
    "heal.ctl": {"presentation_rect": [126.0, 146.0, 60.0, 17.0]},
    "steer.ctl": {"presentation_rect": [126.0, 167.0, 60.0, 17.0]},
}
# END overrides


def _strip(y, names, glyphs):
    return {"y": y, "glyphs": [(n, g, _column(k) - 14) for k, (n, g) in enumerate(zip(names, glyphs))]}


patcher["glyph_strips"] = [
    _strip(81.0, _DIALS, ("gap_split", "pull_home", "speed_arrow", "crack_run", "threshold")),
    _strip(113.0, _BOXES, ("grain_size", "thickness", "push_sign", "mark_radius", "trail")),
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "title": ["heal", "steer"],
    "rows": [["shrink", "bond", "dry", "run", "level"], ["spacing", "width", "reach", "fade"]],
    "buttons": ["hit", "wet", "restart"],
}
