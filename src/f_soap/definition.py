"""
f_soap -- definition.py   (spec, plan and tasks in .specify/stable/f_soap/)

A film of soapy water in a frame. Thick parts sink, thin parts rise, and its color comes from how thick it is. It keeps moving by itself; it can be
popped, pushed, tilted, blown on by a vecfield and thinned by a picture. A generator.

  inlet 0   control messages: the controls below, and `pop <x> <y>`, `push <x> <y> <dx> <dy>`, `pushsize <radius>`, `restart`
            (places run 0 to 1 from the top left; dx dy is how far the hand moved, 1 = the whole frame)
  inlet 1   vecfield, optional: pushes the film
  inlet 2   picture, optional: its bright parts thin the film
  inlet 3   mask, optional: white holds film, black is a wall it cannot leave; new film runs in from the shape's own edges
  outlet 0  the film in color;  outlet 1 its thickness, gray;  outlet 2 its flow as an f_vecfield

One frame, set off by `r draw`, in this order:
    1  package/javascript/f_soap.js sends the frame's numbers (it draws nothing)
    2  table: thickness to color
    2b wall: the mask on inlet 3 at the film's cells, for carry and film
    3  vhold -> carry -> fx -> fy -> spec -> iy -> ix     the flow, 256 cells along the long side
    4  ohold -> hole                                      how far each place is from the edge of each of four holes, twice the cells
    5  fhold -> film                                      the thickness, twice the cells
    6  look, at the render size -> outlets
A stage draws when something reaches its inlet 0, and only then. So each hold copies what its loop made last frame, the results come back on the
holds' inlet 1, and everything else a stage reads waits at its other inlets: carry and hole see the film of the last frame there, film the new holes
and the new flow.

The grid follows the frame's shape: the script sends `grid W H MW MH` on a new one, and the message boxes below turn it into sizes and Params.
Bypass is on look only: the film keeps moving underneath.

Verification: tests/modules/soap (test_soap.py the mirror, the script and the codeboxes' text; bench_soap.py the codeboxes in Max).
"""


def _stage(i, w, h, n_in=1, n_out=1, **gen):
    return {"id": i, "name": f"#0_soap_{i}", "n_inlets": n_in, "n_outlets": n_out, "pix_attrs": f"@adapt 0 @dim {w} {h} @type float32",
            "primary": i == "look", **(gen or {"gen": f"codebox_{i}.gen"})}


def _dft(i, w, h):
    return _stage(i, w, h, gen=f"codebox_dst_{i}.gen")


def _hold(i, w, h):
    return _stage(i, w, h, n_in=2, gen_code="// last frame's result, on inlet 1; the bang on inlet 0 draws the copy\nout1 = nearest(in2, norm);\n")


def _dial(name, lo, hi, default, label, stage, hint, **kw):
    where = {"pix_target": stage} if stage else {"pix_wire": False}          # no stage: the script takes it
    return {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label, "hint": hint, **where, **kw}


patcher = {
    "name":        "f_soap",
    "prefix":      "soap",
    "title":       "Soap",
    "archetype":   "source",
    "render_trigger": "inlet",          # the order of a frame is in the raw boxes

    "render_dim":  {"size_stages": ["look"]},
    "bypass_mode": "param",

    "inlet_comment": "control",
    "inlet_fanout":  {"texture": []},      # a texture patched here by mistake must not reach look, whose inlet 0 draws
    "mod_inlets": [
        {"type": "vec", "label": "vecfield: pushes the film (optional)", "fanout": [["carry", 2]]},
        {"label": "picture: its bright parts thin the film (optional)", "fanout": [["film", 4]], "state_param": "src_picture", "state_nodes": ["film"]},
        {"label": "mask: white holds the film, black is wall (optional)", "fanout": [["wall", 1], ["look", 4]], "state_param": "src_mask", "state_nodes": ["wall", "look"]},
    ],

    "presentation_width":  190,
    "presentation_height": 172,

    "params": [
        {"name": "light", "type": "menu", "options": ["White", "Lamp"], "default": 1, "label": "Light", "pix_target": "table", "pix_attr": "lamp_on",
         "hint": "What lights the film. White gives soap colors; Lamp is one yellow lamp, black and amber"},
        _dial("weight", 0, 2, 1, "Weight", "carry", "How strongly thick film sinks and thin film rises. At 0 the film calms down"),
        _dial("tilt", -180, 180, 0, "Tilt", None, "Turns the frame, in degrees: down moves, and new film comes in from the edges now on top"),
        _dial("drain", 0, 1, 0.5, "Drain", "film", "How fast the film gets thinner by itself. With Feed at 0 it goes black"),
        _dial("feed", 0, 1, 0.5, "Feed", "film", "How much new liquid runs in from the top edge"),
        _dial("heal", 0.5, 10, 3, "Heal", None, "How long a popped hole takes to close, in seconds"),
        _dial("hold", 0, 4, 1.5, "Hold", "film", "How firmly the picture on inlet 2 shapes the film. Does nothing without a picture", widget="numbox"),
        _dial("force", 0, 5, 1, "Push in", "carry", "How hard the vecfield on inlet 1 pushes. Does nothing without one", widget="numbox"),
        _dial("flow", -4, 4, 1, "Flow out", "look", "Strength of outlet 2, how the film moves. Below 0 it points backward", widget="numbox", pix_attr="flow_gain"),
        *[{"name": n, "type": "raw_ui"} for n in ("pop", "push", "pushsize", "restart")],
        {"name": "bypass", "type": "bypass"},

        {"name": "src_picture", "type": "internal"},
        {"name": "src_mask", "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "outlets": [{"comment": "the film in color"},
                {"comment": "how thick the film is (gray, 2 microns is white)"},
                {"type": "vec", "comment": "vecfield: how the film moves"}],

    "pix_chain": [
        _stage("table", 2048, 1),
        _stage("wall", 512, 288, n_in=2),
        _hold("vhold", 256, 144),
        _stage("carry", 256, 144, n_in=4),
        _dft("fx", 128, 144), _dft("fy", 128, 72), _stage("spec", 128, 72), _dft("iy", 128, 144), _dft("ix", 256, 144),
        _hold("ohold", 512, 288),
        _stage("hole", 512, 288, n_in=2),
        _hold("fhold", 512, 288),
        _stage("film", 512, 288, n_in=6),
        _stage("look", 640, 640, n_in=5, n_out=3),
    ],
    "pix_wires": [
        ["vhold", 0, "carry", 0], ["carry", 0, "fx", 0], ["fx", 0, "fy", 0], ["fy", 0, "spec", 0], ["spec", 0, "iy", 0], ["iy", 0, "ix", 0],
        ["ix", 0, "vhold", 1], ["ix", 0, "film", 3], ["ix", 0, "look", 3],
        ["ohold", 0, "hole", 0], ["ohold", 0, "film", 1],
        ["hole", 0, "ohold", 1], ["hole", 0, "film", 2],
        ["fhold", 0, "film", 0],
        ["film", 0, "fhold", 1], ["film", 0, "carry", 1], ["film", 0, "hole", 1], ["film", 0, "look", 1],
        ["table", 0, "look", 2],
        ["wall", 0, "carry", 3], ["wall", 0, "film", 5],
    ],
}


# ---- raw boxes: the script, the order of a frame, and the grid ---------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params, then the bypass jsui; support pix follow in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "menu")]
_MESSAGES = [p["name"] for p in patcher["params"] if p["type"] == "raw_ui"]
_BASE = max(50, 20 + 3 * len(_UI) + 2)
_PIX = {n: f"obj-{_BASE + i}" for i, n in enumerate(s["id"] for s in patcher["pix_chain"] if not s["primary"])}
_PIX["look"] = "obj-5"
_ROUTE = "obj-4"
_FRAME = ("look", "fhold", "ohold", "vhold", "wall", "table")          # outlets 0 to 5 of the trigger, which fires its last outlet first; 6 is the script

# What each stage makes of `grid`: $1 $2 = the flow's cells, $3 $4 = the waves kept (for the last six: $1 $2 = the film's cells)
_GRID = {
    "vhold": "dim $1 $2",
    "carry": "dim $1 $2, param grid_w $1, param grid_h $2",
    "fx":    "dim $3 $2, param axis_cells $1, param modes_kept $3",
    "fy":    "dim $3 $4, param axis_cells $2, param modes_kept $4",
    "spec":  "dim $3 $4, param grid_w $1, param grid_h $2, param modes_w $3, param modes_h $4",
    "iy":    "dim $3 $2, param axis_cells $2, param modes_kept $4",
    "ix":    "dim $1 $2, param axis_cells $1, param modes_kept $3",
}
_FILM_GRID = {
    "wall":  "dim $1 $2, param grid_w $1, param grid_h $2",
    "ohold": "dim $1 $2",
    "hole":  "dim $1 $2, param grid_w $1, param grid_h $2",
    "fhold": "dim $1 $2",
    "film":  "dim $1 $2, param grid_w $1, param grid_h $2",
    "look":  "param grid_w $1, param grid_h $2",
}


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


_JS, _ORDER = 1, 11
_SENT = [p["name"] for p in patcher["params"] if p.get("pix_wire") is False]       # the controls the script takes
_HINT = "Start over with a fresh film, thin at the top and thick at the bottom"
_ALL_GRID = [*_GRID.items(), *_FILM_GRID.items()]

patcher["raw_boxes"] = [
    # one frame
    _obj(10, "r draw", 0, 1, [500, 270, 50, 22], ["bang"]),
    _obj(_ORDER, "t b b b b b b b", 1, 7, [500, 300, 135, 22], ["bang"] * 7),
    _obj(_JS, "v8 f_soap.js", 1, 6, [500, 400, 300, 22]),
    # the grid
    _obj(12, "r dim", 0, 1, [660, 300, 40, 22]),
    _obj(13, "route grid", 2, 2, [900, 440, 70, 22]),
    _obj(14, "vexpr $i1 * 2", 1, 1, [1240, 470, 90, 22]),
    *[_obj(20 + i, text, 2, 1, [900 + (340 if s in _FILM_GRID else 0), 510 + 30 * (i - (len(_GRID) if s in _FILM_GRID else 0)), 320, 22], cls="message")
      for i, (s, text) in enumerate(_ALL_GRID)],
    # controls and messages
    *[_obj(40 + i, f"prepend {n}", 1, 1, [500 + 100 * i, 220, 95, 22]) for i, n in enumerate(_SENT)],
    *[_obj(50 + i, *((n, 2, 1) if n == "restart" else (f"prepend {n}", 1, 1)), [500 + 110 * i, 190, 105, 22], cls="message" if n == "restart" else "newobj")
      for i, n in enumerate(_MESSAGES)],
    _box(60, "button", 1, 1, [830, 150, 24, 24], ["bang"], presentation=1, presentation_rect=[_column(4) - 12, 138.0, 24.0, 24.0],
         varname="restart_button", hint=_HINT, annotation=_HINT),
    _box(61, "comment", 1, 0, [860, 150, 50, 18], presentation=1, presentation_rect=[_column(4) - 25, 117.0, 50.0, 18.0], text="Restart",
         fontname="Ableton Sans Light", fontsize=9.5, textjustification=1, varname="lbl_restart"),
]
patcher["raw_lines"] = [
    _line(10, 0, _ORDER, 0), _line(_ORDER, 6, _JS, 0),
    *[_line(_ORDER, i, _PIX[s], 0) for i, s in enumerate(_FRAME)],
    *[_line(_JS, i, _PIX[s], 0) for i, s in enumerate(("carry", "spec", "hole", "film"))],
    _line(_JS, 5, _PIX["wall"], 0),
    _line(12, 0, _JS, 0), _line(_JS, 4, 13, 0), _line(13, 0, 14, 0),
    *[x for i, (s, _) in enumerate(_ALL_GRID) for x in (_line(14 if s in _FILM_GRID else 13, 0, 20 + i, 0), _line(20 + i, 0, _PIX[s], 0))],
    *[x for i, n in enumerate(_SENT) for x in (_line(_widget(n), 0, 40 + i, 0), _line(40 + i, 0, _JS, 0))],
    *[x for i in range(len(_MESSAGES)) for x in (_line(_ROUTE, len(_UI) + i, 50 + i, 0), _line(50 + i, 0, _JS, 0))],
    _line(60, 0, 50 + _MESSAGES.index("restart"), 0),
]


# ---- panel: the light's menu, dials for the film, then number boxes and Restart ----------------------------------------
_DIALS, _BOXES = _UI[1:6], _UI[6:9]

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "light.label": {"presentation_rect": [_column(0) - 25, 21.0, 50.0, 18.0]},
    "light.ctl": {"presentation_rect": [_column(1) - 13.5, 22.0, 64.0, 15.0]},
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 42.0, 50.0, 18.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 13.5, 60.0, 27.0, 43.0]} for k, n in enumerate(_DIALS)},
    **{f"{n}.label": {"presentation_rect": [_column(k) - 25, 117.0, 50.0, 18.0]} for k, n in enumerate(_BOXES)},
    **{f"{n}.ctl": {"presentation_rect": [_column(k) - 17, 148.0, 34.0, 15.0]} for k, n in enumerate(_BOXES)},
}
# END overrides


def _strip(y, names, glyphs):
    return {"y": y, "glyphs": [(n, g, _column(k) - 14) for k, (n, g) in enumerate(zip(names, glyphs))]}


patcher["glyph_strips"] = [
    _strip(103.0, _DIALS, ("sink", "roll_arrow", "fall", "deposit", "gap_split")),
    _strip(135.0, _BOXES, ("persist", "push_arrows", "push_sign")),
]

# Panel rows (.specify/ui_layout/, 2026-12-28): position comes from here, not from `overrides`.
patcher["arrange"] = {
    "menus": ["light"],
    "rows": [["weight", "tilt", "drain", "feed", "heal"], ["hold", "force", "flow"]],
    "buttons": ["restart"],
}
