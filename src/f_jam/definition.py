"""
f_jam -- definition.py   (spec, plan, tasks: .specify/stable/f_jam/)

A generator: discs with real contact, pushed by a vecfield and by gravity. They crowd, jam and slip.
Outlet 0 is the discs (gray), outlet 1 the center map (float32), outlet 2 the density.

Scene (raw boxes): package/javascript/f_jam.js lays the discs out, turns the field into one force per disc and writes the
draw matrices; jit.phys.world and jit.phys.multiple do the contact; one jit.gl.multiple draws every disc into a float32
capture, its color being the disc's center, radius and shade.
    r draw -> gate (closed by bypass) -> script (forces) -> world (one step) -> bodies (positions) -> script -> draw

Stages:
    small   the field at 128 x 72, for the readback to the script
    half    the capture at half size -> f0..f11, the flood that fills the gaps between discs
    comp    capture + flood -> outlets 0 and 1
    cov -> blurx -> blury (128 x 128) -> dens -> outlet 2
A [t l l] sends the capture down the half-size chain first, so comp joins a capture with its own flood.

The physics takes two steps per 60 fps frame (120 Hz): at one, discs in a pile of 3,000 sank into each other until their
centers were 0.63 of a diameter apart; at two, 0.96; at four, 0.99 (tasks.md T021). Below 60 fps it runs in slow motion instead of catching up.

Bypass blacks all three outlets and closes the gate, which stops the script and the physics.

Sources: spec.md, "Sources".
"""
from pathlib import Path

_HERE = Path(__file__).resolve().parent
_JUMPS = [2 ** i for i in range(10, -1, -1)] + [1]      # jam_mirror.JUMPS; enough for a render 4096 across
_FLOOD = [f"f{i}" for i in range(len(_JUMPS))]


def _copy(stage, old, new):
    """The stage's codebox with one setting written in."""
    src = (_HERE / f"codebox_{stage}.gen").read_text()
    if src.count(old) != 1:
        raise ValueError(f"codebox_{stage}.gen: expected one {old!r}")
    return src.replace(old, new)


def _stage(i, attrs, n_in=1, n_out=1, **gen):
    return {"id": i, "name": f"#0_jam_{i}", "n_inlets": n_in, "n_outlets": n_out, "pix_attrs": f"{attrs} @type float32",
            "primary": i == "comp", **(gen or {"gen": f"codebox_{i}.gen"})}


_DENS = "@adapt 0 @dim 128 128"
_RENDER = "@adapt 0 @dim 640 640"

patcher = {
    "name":        "f_jam",
    "prefix":      "jam",
    "title":       "Jam",
    "archetype":   "source",
    "render_trigger": "inlet",          # the capture drives the chain

    "render_dim": {
        "width_param":  "fw",
        "height_param": "fh",
        "param_stages": ["half", *_FLOOD, "comp", "cov", "blurx", "blury"],
        "size_stages":  ["comp", "dens"],
    },
    "bypass_mode":   "param",
    "bypass_target": ["comp", "dens"],

    "inlet_comment": "control",
    "mod_inlets": [
        {"type": "vec", "label": "vecfield: pushes the discs", "fanout": [["small", 0]]},
    ],
    "draw_triggers": ["small"],         # keeps the readback going after the field is unplugged

    "presentation_width":  196,
    "presentation_height": 199,

    "params": [
        {"name": "push", "type": "float", "min": 0, "max": 100, "default": 30, "label": "Push", "pix_wire": False,
         "hint": "How hard the vecfield pushes. With Drag it sets how fast the discs travel"},
        {"name": "drag", "type": "float", "min": 0, "max": 1, "default": 0.6, "label": "Drag", "pix_wire": False,
         "hint": "Slows moving discs. 0 lets them coast, 1 stops them almost at once"},
        {"name": "gravity", "type": "float", "min": 0, "max": 20, "default": 9.8, "label": "Gravity", "pix_wire": False,
         "hint": "Constant pull toward Angle. 0 leaves only the vecfield"},
        {"name": "angle", "type": "float", "min": -180, "max": 180, "default": 0, "label": "Angle", "pix_wire": False,
         "hint": "Which way gravity pulls, in degrees: 0 is down, 90 is right"},
        {"name": "turn", "type": "float", "min": -60, "max": 60, "default": 10, "label": "Turn", "pix_wire": False,
         "hint": "Turns gravity, in degrees per second, so a pile keeps slipping. 0 holds it at Angle"},
        {"name": "count", "type": "int", "widget": "numbox", "min": 1, "max": 3000, "default": 1000, "label": "Count",
         "pix_wire": False, "hint": "How many discs. The physics runs on the CPU, so high counts slow the patch. A change starts over"},
        {"name": "fill", "type": "float", "widget": "numbox", "min": 0.05, "max": 0.6, "default": 0.4, "label": "Fill",
         "pix_wire": False, "hint": "Share of the frame the discs cover. A change starts over"},
        {"name": "sizemix", "type": "float", "widget": "numbox", "min": 1, "max": 3, "default": 1.4, "label": "Size mix",
         "pix_wire": False, "hint": "How much larger the large half is. 1 is all equal, which packs in neat rows. A change starts over"},
        {"name": "friction", "type": "float", "widget": "numbox", "min": 0, "max": 1, "default": 0.5, "label": "Friction",
         "pix_wire": False, "hint": "Grip between touching discs. Higher piles steeper and jams sooner"},
        {"name": "shade_amt", "type": "float", "widget": "numbox", "route_name": "shade", "min": 0, "max": 1, "default": 1,
         "label": "Shade", "pix_target": "comp", "hint": "Outlet 0: gives each disc its own gray. 0 draws all white"},
        {"name": "spread", "type": "float", "widget": "numbox", "min": 0.03, "max": 0.12, "default": 0.05, "label": "Spread",
         "pix_target": ["blurx", "blury"], "hint": "Outlet 2: how far the density is smoothed, as a share of the frame's shorter side"},
        {"name": "restart", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "fw",          "type": "internal"},
        {"name": "fh",          "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "outlets": [{"comment": "discs"},
                {"comment": "center map: R, G = center of the pixel's disc (y down), B = radius in frame heights"},
                {"comment": "density"}],
    "outlet_source": {2: ["dens", 0]},

    "pix_chain": [
        _stage("small", "@adapt 0 @dim 128 72", gen_code="out1 = sample(in1, norm);\n"),
        _stage("half", "@adapt 0 @dim 320 320"),
        *[_stage(s, "@adapt 1", gen_code=_copy("flood", "jump = 1;", f"jump = {j};")) for s, j in zip(_FLOOD, _JUMPS)],
        _stage("comp", _RENDER, n_in=2, n_out=2),
        _stage("cov", _DENS),
        _stage("blurx", _DENS, gen="codebox_blur.gen"),
        _stage("blury", _DENS, gen_code=_copy("blur", "vertical = 0;", "vertical = 1;")),
        _stage("dens", _RENDER),
    ],
    "pix_wires": [
        *[[a, 0, b, 0] for a, b in zip(["half", *_FLOOD], _FLOOD)],
        [_FLOOD[-1], 0, "comp", 1],
        ["comp", 1, "cov", 0],
        ["cov", 0, "blurx", 0],
        ["blurx", 0, "blury", 0],
        ["blury", 0, "dens", 0],
    ],
}


# ---- raw boxes: the scene ----------------------------------------------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params, then the bypass jsui; support pix follow in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "menu")]
_BASE = max(50, 20 + 3 * len(_UI) + 2)
_PIX = {n: f"obj-{_BASE + i}" for i, n in enumerate(s["id"] for s in patcher["pix_chain"] if not s["primary"])}
_COMP, _ROUTE, _BYPASS = "obj-5", "obj-4", f"obj-{20 + 3 * len(_UI)}"
_NODE, _WORLD = "#0.jscene", "#0.jworld"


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


_JS, _PHYS, _PHYSWORLD, _MULT, _CAPTURE = 1, 2, 3, 4, 6
_HINT = "Lay the discs out again, at rest"

patcher["raw_boxes"] = [
    _obj(_JS, "v8 f_jam.js", 1, 8, [500, 400, 560, 22]),
    _obj(_PHYS, f"jit.phys.multiple 3 @worldname {_WORLD} @physparams position scale force @shape sphere @kinematic 0 "
                "@friction 0.5 @restitution 0.1", 3, 3, [500, 460, 720, 22], ["jit_matrix", "jit_matrix", ""]),
    _obj(_PHYSWORLD, f"jit.phys.world @drawto vsynth @name {_WORLD} @automatic 0 @remove_plane 3 @worldbox 0 "
                     "@fixedtimestep 120 @maxsubsteps 2", 1, 2, [1240, 460, 480, 22]),
    _obj(_MULT, f"jit.gl.multiple {_NODE} 3 @glparams position scale color", 3, 2, [500, 540, 360, 22]),
    _obj(5, f"jit.gl.gridshape {_NODE} @shape circle @dim 24 24 @transform_reset 2 @lighting_enable 0 @depth_enable 0 @blend_enable 0",
         1, 2, [500, 570, 640, 22], ["jit_matrix", ""]),
    _obj(_CAPTURE, f"jit.gl.node vsynth @name {_NODE} @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0",
         1, 3, [500, 610, 600, 22], ["jit_gl_texture", "", ""]),
    _obj(7, "t l l", 1, 2, [500, 640, 40, 22]),
    _obj(8, "prepend discpos", 1, 1, [500, 490, 100, 22]),
    # one frame, in order: forces, one physics step, positions
    _obj(10, "r draw", 0, 1, [500, 300, 50, 22], ["bang"]),
    _obj(11, "gate 1 1", 2, 1, [500, 330, 60, 22]),
    _obj(12, "t b b b", 1, 3, [500, 360, 60, 22], ["bang"] * 3),
    _obj(13, "== 0", 2, 1, [580, 300, 40, 22], ["int"]),
    # the field, read back for the script
    _obj(14, "jit.gl.asyncread vsynth @enable 1", 1, 2, [1240, 400, 220, 22], ["jit_matrix", ""]),
    # the render size: the script (walls), the capture, and the half-size stage
    _obj(20, "r dim", 0, 1, [1500, 300, 40, 22]),
    _obj(21, "route dim", 2, 2, [1560, 330, 60, 22]),
    _obj(22, "unpack 0 0", 1, 2, [1560, 360, 70, 22], ["int", "int"]),
    _obj(23, "/ 2", 2, 1, [1560, 390, 40, 22], ["int"]),
    _obj(24, "/ 2", 2, 1, [1620, 390, 40, 22], ["int"]),
    _obj(25, "pak 320 320", 2, 1, [1560, 420, 80, 22]),
    _obj(26, "prepend dim", 1, 1, [1560, 450, 80, 22]),
    # walls: `wall i x y half-width half-height half-depth`; the other message, `gravity`, goes to the world
    _obj(30, "route wall", 2, 2, [1240, 490, 70, 22]),
    _obj(31, "route 0 1 2 3", 5, 5, [1240, 520, 100, 22]),
    *[_obj(32 + i, "position $1 $2 0., scale $3 $4 $5", 2, 1, [1240, 550 + 30 * i, 200, 22], cls="message") for i in range(4)],
    *[_obj(36 + i, f"jit.phys.body @worldname {_WORLD} @shape cube @mass 0", 1, 2, [1460, 550 + 30 * i, 320, 22]) for i in range(4)],
    # controls
    *[_obj(40 + i, f"prepend {n}", 1, 1, [500 + 100 * i, 240, 95, 22])
      for i, n in enumerate(["push", "gravity", "angle", "turn", "count", "fill", "sizemix"])],
    _obj(47, "prepend friction", 1, 1, [1240, 240, 95, 22]),
    _obj(48, "damping $1 $1", 2, 1, [1340, 240, 95, 22], cls="message"),
    _box(50, "button", 1, 1, [500, 180, 24, 24], ["bang"], presentation=1, presentation_rect=[157.0, 115.0, 24.0, 24.0],
         varname="restart_button", hint=_HINT, annotation=_HINT),
    _obj(51, "restart", 2, 1, [500, 210, 50, 22], cls="message"),
    _box(52, "comment", 1, 0, [560, 180, 50, 18], presentation=1, presentation_rect=[144.0, 95.0, 50.0, 18.0], text="Restart",
         fontname="Ableton Sans Light", fontsize=9.5, textjustification=1, varname="lbl_restart"),
    _box(53, "comment", 1, 0, [1080, 400, 115, 30], presentation=1, presentation_rect=[82.0, 158.0, 110.0, 30.0], text="",
         fontname="Ableton Sans Light", fontsize=9.5, textjustification=1, linecount=2, varname="jam_info"),
]
patcher["raw_lines"] = [
    _line(10, 0, 11, 1), _line(_BYPASS, 0, 13, 0), _line(13, 0, 11, 0), _line(11, 0, 12, 0),
    _line(12, 2, _JS, 0), _line(12, 1, _PHYSWORLD, 0), _line(12, 0, _PHYS, 0),
    _line(_JS, 0, _PHYS, 0), _line(_JS, 1, _PHYS, 1), _line(_JS, 2, _PHYS, 2),
    _line(_PHYS, 0, 8, 0), _line(8, 0, _JS, 0),
    _line(_JS, 3, _MULT, 0), _line(_JS, 4, _MULT, 1), _line(_JS, 5, _MULT, 2),
    _line(_MULT, 0, 5, 0),
    _line(_CAPTURE, 0, 7, 0), _line(7, 1, _PIX["half"], 0), _line(7, 0, _COMP, 0),      # right first: the flood, then comp
    _line(_JS, 6, 30, 0), _line(30, 0, 31, 0), _line(30, 1, _PHYSWORLD, 0),
    *[_line(31, i, 32 + i, 0) for i in range(4)],
    *[_line(32 + i, 0, 36 + i, 0) for i in range(4)],
    _line(_JS, 7, 53, 0),
    _line(_PIX["small"], 0, 14, 0), _line(14, 0, _JS, 0),
    _line(20, 0, _JS, 0), _line(20, 0, _CAPTURE, 0), _line(20, 0, 21, 0), _line(21, 0, 22, 0),
    _line(22, 0, 23, 0), _line(22, 1, 24, 0), _line(23, 0, 25, 0), _line(24, 0, 25, 1), _line(25, 0, 26, 0),
    _line(26, 0, _PIX["half"], 0),
    *[x for i, n in enumerate(["push", "gravity", "angle", "turn", "count", "fill", "sizemix"])
      for x in (_line(_widget(n), 0, 40 + i, 0), _line(40 + i, 0, _JS, 0))],
    _line(_widget("friction"), 0, 47, 0), _line(47, 0, _PHYS, 0),
    _line(_widget("drag"), 0, 48, 0), _line(48, 0, _PHYS, 0),
    _line(50, 0, 51, 0), _line(_ROUTE, len(_UI), 51, 0), _line(51, 0, _JS, 0),
]


# ---- panel: dials (what moves the discs), number boxes (the material), number boxes (the pictures) ---------------------
def _column(k):
    return 21.0 + 37.0 * k          # center


def _dial(name, k):
    return {f"{name}.label": {"presentation_rect": [_column(k) - 25, 20.0, 50.0, 18.0]},
            f"{name}.ctl": {"presentation_rect": [_column(k) - 13.5, 38.0, 27.0, 43.0]}}


def _numbox(name, k, y):
    return {f"{name}.label": {"presentation_rect": [_column(k) - 25, y, 50.0, 18.0]},
            f"{name}.ctl": {"presentation_rect": [_column(k) - 17, y + 31, 34.0, 15.0]}}


# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    **_dial("push", 0), **_dial("drag", 1), **_dial("gravity", 2), **_dial("angle", 3), **_dial("turn", 4),
    **_numbox("count", 0, 95.0), **_numbox("fill", 1, 95.0), **_numbox("sizemix", 2, 95.0), **_numbox("friction", 3, 95.0),
    **_numbox("shade_amt", 0, 144.0), **_numbox("spread", 1, 144.0),
}
# END overrides


def _strip(y, *glyphs):
    return {"y": y, "glyphs": [(name, glyph, _column(k) - 14) for k, (name, glyph) in enumerate(glyphs)]}


patcher["glyph_strips"] = [
    _strip(81.0, ("push", "speed_arrow"), ("drag", "fade_tail"), ("gravity", "fall"), ("angle", "aim"), ("turn", "signed_rate")),
    _strip(113.0, ("count", "grain_count"), ("fill", "mark_radius"), ("sizemix", "two_sizes"), ("friction", "grip")),
    _strip(162.0, ("shade_amt", "contrast"), ("spread", "feather")),
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "cols": 6,
    "spread": True,
    "rows": [["push", "drag", "gravity", "angle", "turn"],
             ["count", "fill", "sizemix", "friction", "shade_amt", "spread"]],
    "buttons": ["restart"],
}
