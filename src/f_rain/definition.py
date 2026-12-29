"""
f_rain -- definition.py   (spec, plan, tasks: .specify/stable/f_rain/)

A processor: rain on a pane of glass in front of a picture. Drops land, grow, join when they touch and run when they get heavy, leaving trails
that break into beads; each one bends the picture behind it. Outlet 0 is the picture seen through the water, outlet 1 a dot that
flashes where each drop lands, outlet 2 an f_vecfield of how the drops move, outlet 3 the drops alone with Mix percent of the picture between them,
outlet 4 an f_vecfield of how each drop bends. With no picture outlets 0 and 3 are black and the others still work.

One frame, set off by `r draw`, in this order:
    1  through a gate that bypass closes: pic (54 high, as wide as the frame's shape asks; the script sets it): the steering picture ->
       readback -> the script, next frame;  then package/javascript/f_rain.js moves the drops, writes two meshes and tells film the step,
       the finger's stroke and Clear
    2  when the context renders: the mesh, all of it added up, -> capture (float32), which sets off, in order:
       film (its last frame comes back through hold) -> water;  then the picture held in [zl reg] -> half, quarter, eighth, -> look -> outlets 0, 3, 4;
       the second mesh, a comet on each moving drop and a disc at each landing, added up too, -> its own capture -> motion -> outlets 2, 1
The picture is held until the water is ready, so look runs once a frame and never joins a picture with the frame before's water.

The capture holds R the sum of the bumps, G the same times each drop's radius, B the strokes that feed the film. The meshes' bumps and the
unevenness of the glass are three small pictures the script sends on every new frame shape.
The steering picture is inlet 1's, or inlet 0's when nothing is patched there: inlet 1's vs_inState turns the switch in front of pic.
Bypass passes the picture through on outlets 0 and 3, makes outlet 1 black and outlets 2 and 4 the zero field, holds the film and closes the gate, which stops the drops.

Messages with no control, places 0 to 1 from the top left: `gust <strength> [seconds]`, `finger <x> <y>` and `lift`, `fingersize <radius>` (in
frame heights, .09), `drop <x> <y> [size]`, `timing 1` prints ms per frame, moving the drops, drawing and slowest, every 5 s.

Sources: spec.md, "Sources".
"""
from pathlib import Path

_HERE = Path(__file__).resolve().parent


def _half(cut):
    """codebox_half.gen for an input that is `cut` times smaller than the render"""
    src = (_HERE / "codebox_half.gen").read_text()
    if src.count("cut = 1;") != 1:
        raise ValueError("codebox_half.gen: expected one 'cut = 1;'")
    return src.replace("cut = 1;", f"cut = {cut};")


def _stage(i, attrs, n_in=1, n_out=1, **gen):
    return {"id": i, "name": f"#0_rain_{i}", "n_inlets": n_in, "n_outlets": n_out, "pix_attrs": f"{attrs} @type float32",
            "primary": i == "look", **(gen or {"gen": f"codebox_{i}.gen"})}


def _dial(name, lo, hi, default, label, hint, **kw):
    return {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label, "hint": hint, **kw}


_RENDER = "@adapt 0 @dim 640 640"
_COPIES = ["half", "quarter", "eighth"]
_KEEP = "obj-raw-20"            # [zl reg]: the picture, until the water is ready
_STEER = "obj-raw-21"           # [switch 2 1]: which picture steers, 1 = inlet 0's, 2 = inlet 1's

patcher = {
    "name":        "f_rain",
    "prefix":      "rain",
    "title":       "Rain",
    "archetype":   "source",            # the capture drives the chain, picture or not
    "render_trigger": "inlet",

    "render_dim": {
        "width_param":  "fw",
        "height_param": "fh",
        "param_stages": ["pic", "film", "water", *_COPIES, "motion", "look"],
        "size_stages":  ["film", "water", "motion", "look"],
    },
    "bypass_mode":   "param",
    "bypass_target": ["film", "water", "motion", "look"],

    "inlet_comment": "picture behind the glass / control",
    "inlet_fanout":  {"texture": [[_KEEP, 1], [_STEER, 1]]},
    "mod_inlets": [
        {"label": "steering picture for Land and Slip (the picture behind when unpatched)", "fanout": [[_STEER, 2]]},
    ],

    "presentation_width":  156,
    "presentation_height": 225,

    "params": [
        _dial("rain", 0, 1000, 250, "Rain", "How many drops land each second. More rain sets more of them running; at 0 the pane calms and slowly dries", pix_wire=False),
        _dial("size", 0.7, 2.5, 1, "Size", "How large the drops are. Larger ones also cover more of the glass", pix_wire=False),
        _dial("grip", 0.25, 4, 1, "Grip", "How firmly drops hold to the glass. Low lets small ones run, high holds them until they are large", pix_wire=False),
        _dial("wind", -3, 3, 0, "Wind", "Pushes the drops sideways: above 0 to the right, below 0 to the left. As a message, gust blows for a moment", pix_wire=False),
        _dial("lens", 0, 3, 1, "Lens", "How strongly the drops bend the picture"),
        _dial("land", -1, 1, 0, "Land", "Where drops land: above 0 in the bright parts of the steering picture, below 0 in the dark parts", pix_wire=False),
        _dial("slip", -1, 1, 0, "Slip", "Where drops let go: above 0 in the bright parts of the steering picture, below 0 in the dark parts", pix_wire=False),
        _dial("dry", 0, 20, 1, "Dry", "How fast standing drops dry up", widget="numbox", pix_wire=False),
        _dial("edge_dark", 0, 1, 0.5, "Edge", "Darkens the rim of each drop, so it shows over plain parts of the picture", widget="numbox", route_name="edge"),
        _dial("gain", -4, 4, 1, "Gain", "Strength of outlet 2, how the drops move. Below 0 it points back the way they came", widget="numbox", pix_target="motion"),
        _dial("mix_pct", 0, 100, 0, "Mix", "Outlet 3 only: how much of the picture shows between the drops. 0 is the rain alone, 100 is the same as outlet 0", widget="numbox", route_name="mix"),
        *[{"name": n, "type": "raw_ui"} for n in ("clear", "gust", "finger", "lift", "fingersize", "drop", "timing")],
        {"name": "bypass", "type": "bypass"},

        *[{"name": n, "type": "internal"} for n in ("fw", "fh", "gw", "frame_dt", "drop_size", "film_clear", "wipe_ax", "wipe_ay", "wipe_bx", "wipe_by",
                                                    "wipe_r", "bypass_gate")],
    ],

    "outlets": [{"comment": "the picture seen through the water"},
                {"comment": "where drops land: a soft white dot flashes there and fades (gray on black)"},
                {"type": "vec", "comment": "vecfield: which way and how fast the drops run"},
                {"comment": "the rain alone, black and transparent between the drops; Mix brings the picture in"},
                {"type": "vec", "comment": "vecfield: how each drop bends what is behind it, zero on dry glass"}],
    "outlet_source": {1: ["motion", 1], 2: ["motion", 0], 3: ["look", 1], 4: ["look", 2]},

    "pix_chain": [
        _stage("pic", "@adapt 0 @dim 54 54", n_in=2),
        _stage("film", _RENDER, n_in=3),
        _stage("hold", "@adapt 1", gen="pass"),
        _stage("water", _RENDER, n_in=3),
        *[_stage(s, f"@adapt 0 @dim {320 // cut} {320 // cut}", gen_code=_half(cut)) for s, cut in zip(_COPIES, (1, 2, 4))],
        _stage("motion", _RENDER, n_out=2),
        _stage("look", _RENDER, n_in=5, n_out=3),
    ],
    "pix_wires": [
        ["film", 0, "water", 1],
        ["film", 0, "hold", 0], ["hold", 0, "film", 1],         # feedback
        ["water", 0, "look", 4],
        ["half", 0, "look", 1], ["quarter", 0, "look", 2], ["eighth", 0, "look", 3],
        ["half", 0, "quarter", 0], ["quarter", 0, "eighth", 0],
    ],
}


# ---- raw boxes: the script, its mesh and the order of a frame -----------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params, then the bypass jsui; support pix follow in chain order; the
# steering inlet's vs_inState is obj-101.
_UI = [p["name"] for p in patcher["params"] if p["type"] == "float"]
_MESSAGES = [p["name"] for p in patcher["params"] if p["type"] == "raw_ui"]
_BASE = max(50, 20 + 3 * len(_UI) + 2)
_PIX = {n: f"obj-{_BASE + i}" for i, n in enumerate(s["id"] for s in patcher["pix_chain"] if not s["primary"])}
_ROUTE, _LOOK, _BYPASS, _STATE = "obj-4", "obj-5", f"obj-{20 + 3 * len(_UI)}", "obj-101"
_NODE, _BUMP, _NODE2, _BUMP2 = "#0.rnscene", "#0_rain_bump", "#0.rnmotion", "#0_rain_comet"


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


_JS, _MESH, _CAPTURE, _READ, _ORDER, _AFTER = 1, 2, 3, 4, 5, 6
_SENT = [n for n in _UI if n not in ("lens", "edge_dark", "gain", "mix_pct")]      # the controls the script takes
_BARE = ("clear", "lift")                                       # messages with nothing after the name
_HINT = "Wipe all the water off the glass"
_DRAW = ("@draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @cull_face 0 @transform_reset 2 @depth_enable 0 "
         "@blend_enable 1 @blend_mode 1 1")                     # everything drawn is added up
_CATCH = "@capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0"

patcher["raw_boxes"] = [
    _obj(_JS, "v8 f_rain.js", 1, 12, [500, 400, 500, 22]),
    _obj(7, f"jit.gl.texture {_NODE} @name {_BUMP} @type float32 @adapt 1", 1, 2, [900, 440, 420, 22], ["jit_gl_texture", ""]),
    _obj(8, "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", 1, 2, [900, 470, 380, 22], ["jit_gl_texture", ""]),     # the glass
    _obj(_MESH, f"jit.gl.mesh {_NODE} @texture {_BUMP} {_DRAW}", 9, 2, [500, 510, 1100, 22]),
    _obj(_CAPTURE, f"jit.gl.node vsynth @name {_NODE} {_CATCH}", 1, 3, [500, 550, 640, 22], ["jit_gl_texture", "", ""]),
    # how the drops move
    _obj(16, f"jit.gl.texture {_NODE2} @name {_BUMP2} @type float32 @adapt 1", 1, 2, [900, 700, 420, 22], ["jit_gl_texture", ""]),
    _obj(17, f"jit.gl.mesh {_NODE2} @texture {_BUMP2} {_DRAW}", 9, 2, [500, 730, 1100, 22]),
    _obj(18, f"jit.gl.node vsynth @name {_NODE2} {_CATCH}", 1, 3, [500, 770, 640, 22], ["jit_gl_texture", "", ""]),
    # after the capture, right first: film, water, then the picture
    _obj(_ORDER, "t b l l", 1, 3, [500, 590, 60, 22], ["bang", "", ""]),
    _obj(20, "zl reg", 2, 2, [500, 630, 50, 22]),
    _obj(_AFTER, "t l l", 1, 2, [500, 660, 40, 22]),
    # the steering picture
    _obj(21, "switch 2 1", 3, 1, [1240, 330, 70, 22]),
    _obj(22, "+ 1", 2, 1, [1240, 300, 40, 22], ["int"]),
    _obj(_READ, "jit.gl.asyncread vsynth @enable 1", 1, 2, [1240, 370, 220, 22], ["jit_matrix", ""]),
    # one frame: the drops, then the steering picture
    _obj(10, "r draw", 0, 1, [500, 270, 50, 22], ["bang"]),
    _obj(11, "gate 1 1", 2, 1, [500, 330, 60, 22]),
    _obj(12, "t b b", 1, 2, [500, 360, 60, 22], ["bang", "bang"]),
    _obj(13, "== 0", 2, 1, [580, 300, 40, 22], ["int"]),
    _obj(15, "print f_rain", 1, 0, [1040, 400, 80, 22]),
    # the render size: the script, the capture, and the copies at a half, a quarter and an eighth of it
    _obj(30, "r dim", 0, 1, [1500, 300, 40, 22]),
    _obj(31, "route dim", 2, 2, [1500, 330, 60, 22]),
    _obj(32, "unpack 0 0", 1, 2, [1500, 360, 70, 22], ["int", "int"]),
    *[b for k in range(3) for b in (
        _obj(33 + 4 * k, "/ 2", 2, 1, [1500 + 100 * k, 390 + 30 * k, 40, 22], ["int"]),
        _obj(34 + 4 * k, "/ 2", 2, 1, [1550 + 100 * k, 390 + 30 * k, 40, 22], ["int"]),
        _obj(35 + 4 * k, "pack 0 0", 2, 1, [1500 + 100 * k, 510, 60, 22]),
        _obj(36 + 4 * k, "prepend dim", 1, 1, [1500 + 100 * k, 540, 80, 22]))],
    # controls and messages
    *[_obj(50 + i, f"prepend {n}", 1, 1, [500 + 100 * i, 220, 95, 22]) for i, n in enumerate(_SENT)],
    *[_obj(60 + i, *((n, 2, 1) if n in _BARE else (f"prepend {n}", 1, 1)), [500 + 110 * i, 190, 105, 22], cls="message" if n in _BARE else "newobj")
      for i, n in enumerate(_MESSAGES)],
    _box(70, "button", 1, 1, [500, 150, 24, 24], ["bang"], presentation=1, presentation_rect=[_column(3) - 12, 116.0, 24.0, 24.0],
         varname="clear_button", hint=_HINT, annotation=_HINT),
    _box(71, "comment", 1, 0, [530, 150, 50, 18], presentation=1, presentation_rect=[_column(3) - 25, 95.0, 50.0, 18.0], text="Clear",
         fontname="Ableton Sans Light", fontsize=9.5, textjustification=1, varname="lbl_clear"),
]
patcher["raw_lines"] = [
    _line(10, 0, 11, 1), _line(_BYPASS, 0, 13, 0), _line(13, 0, 11, 0), _line(11, 0, 12, 0),
    _line(12, 1, _JS, 0), _line(12, 0, _PIX["pic"], 0),
    _line(_STATE, 1, 22, 0), _line(22, 0, 21, 0), _line(21, 0, _PIX["pic"], 1), _line(_PIX["pic"], 0, _READ, 0), _line(_READ, 0, _JS, 0),
    _line(_JS, 0, _MESH, 0), _line(_JS, 1, _MESH, 1), _line(_JS, 2, _MESH, 3), _line(_JS, 3, 7, 0), _line(_JS, 4, 8, 0),
    _line(8, 0, _PIX["film"], 2), _line(8, 0, _PIX["water"], 2),
    _line(_JS, 5, _PIX["film"], 0), _line(_JS, 6, 15, 0), _line(_JS, 7, _PIX["pic"], 0),
    _line(_CAPTURE, 0, _ORDER, 0), _line(_ORDER, 2, _PIX["film"], 0), _line(_ORDER, 1, _PIX["water"], 0), _line(_ORDER, 0, 20, 0),
    _line(20, 0, _AFTER, 0), _line(_AFTER, 1, _PIX["half"], 0), _line(_AFTER, 0, _LOOK, 0),
    _line(_JS, 8, 17, 0), _line(_JS, 9, 17, 1), _line(_JS, 10, 17, 3), _line(_JS, 11, 16, 0), _line(18, 0, _PIX["motion"], 0),
    _line(30, 0, _JS, 0), _line(30, 0, _CAPTURE, 0), _line(30, 0, 18, 0), _line(30, 0, 31, 0), _line(31, 0, 32, 0),
    *[x for k, s in enumerate(_COPIES) for x in (
        _line(29 + 4 * k if k else 32, 0, 33 + 4 * k, 0), _line(30 + 4 * k if k else 32, 0 if k else 1, 34 + 4 * k, 0),
        _line(33 + 4 * k, 0, 35 + 4 * k, 0), _line(34 + 4 * k, 0, 35 + 4 * k, 1), _line(35 + 4 * k, 0, 36 + 4 * k, 0), _line(36 + 4 * k, 0, _PIX[s], 0))],
    *[x for i, n in enumerate(_SENT) for x in (_line(_widget(n), 0, 50 + i, 0), _line(50 + i, 0, _JS, 0))],
    *[x for i in range(len(_MESSAGES)) for x in (_line(_ROUTE, len(_UI) + i, 60 + i, 0), _line(60 + i, 0, _JS, 0))],
    _line(70, 0, 60 + _MESSAGES.index("clear"), 0),
]


# ---- panel: dials for the weather, dials for the picture and Clear, then number boxes -----------------------------------
_ROWS = (("rain", "size", "grip", "wind"), ("lens", "land", "slip"))
_BOXES = ("dry", "edge_dark", "gain", "mix_pct")

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 20.0 + 75 * r, 50.0, 18.0]} for r, row in enumerate(_ROWS) for k, n in enumerate(row)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 13.5, 38.0 + 75 * r, 27.0, 43.0]} for r, row in enumerate(_ROWS) for k, n in enumerate(row)},
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 170.0, 50.0, 18.0]} for k, n in enumerate(_BOXES)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 17, 201.0, 34.0, 15.0]} for k, n in enumerate(_BOXES)},
}
# END overrides


def _strip(y, names, glyphs, **kw):
    return {"y": y, **kw, "glyphs": [(n, g, _column(k) - 14) for k, (n, g) in enumerate(zip(names, glyphs))]}


patcher["glyph_strips"] = [
    _strip(81.0, _ROWS[0], ("fall", "mark_radius", "grip", "signed_rate")),
    _strip(156.0, _ROWS[1], ("bend", "tone_pick", "tone_pick")),
    _strip(188.0, _BOXES, ("fade_tail", "outline", "push_sign", "a_to_b")),
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "rows": [["rain", "size", "grip", "wind"], ["lens", "land", "slip"], ["dry", "edge_dark"]],
    "buttons": ["clear"],
}
