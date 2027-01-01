"""
f_blur -- definition.py   (spec, plan, tasks: .specify/stable/f_blur/)

A wide, smooth blur that keeps color. With Gain and Charge, dots become soft hills whose slopes f_vf_fieldmap turns into a
force field.

Stages (a forward chain, no feedback, no frame delay):
    source -> g0 -> down1 -> g1 -> down2 -> g2 ... down7 -> blurh -> blurv -> last
A gate is `gate 2`: outlet 0 goes on to the next halving, outlet 1 to blurh, and a closed gate stops the chain. The
script package/javascript/f_blur.js sets the gates and each stage's size and Params from the render size (`r dim`) and
Width, so a halving that is not needed gets no texture. [t l l] gives the source to `last` (for bypass) before the chain.

Every stage is `@adapt 0 @type float32`, sized by message. Bypass is `bypass_gate` on the last stage alone: the chain must
keep running, since the last stage renders when the blurred texture reaches it.

Sources: spec.md, "Sources".
"""
_LEVELS = 7
_DOWN = [f"down{i}" for i in range(1, _LEVELS + 1)]
_ATTRS = "@adapt 0 @dim 256 256 @type float32"


def _stage(i, gen, n_in=1):
    return {"id": i, "name": f"#0_blur_{i}", "gen": f"codebox_{gen}.gen", "n_inlets": n_in, "n_outlets": 1,
            "pix_attrs": _ATTRS, "primary": i == "last"}


patcher = {
    "name":        "f_blur",
    "prefix":      "blur",
    "title":       "Blur",
    "archetype":   "processor",

    "bypass_mode":   "param",
    "bypass_target": "last",

    "presentation_width":  120,
    "presentation_height": 150,

    "inlet_fanout": {"texture": [["obj-raw-1", 0]]},

    "outlets": [{"comment": "blurred",
                 "hint": "The input blurred, times Gain. With Charge on, gray: 0.5 plus Gain times (red - green). "
                         "Float32, at the render size; values under 0 and over 1 pass. Bypass: the input"}],

    "params": [
        {"name": "charge", "type": "menu", "options": ["Off", "On"], "default": 0, "label": "Charge",
         "hint": "Off: each color is blurred on its own. On: red counts up and green down, and the result is gray, "
                 "0.5 where nothing is"},
        {"name": "width", "type": "float", "min": 0.0, "max": 0.2, "default": 0.02, "exponent": 2.0, "label": "Width",
         "pix_wire": False,
         "hint": "How wide the blur is, as a share of the frame height (its sigma). The same value looks the same at any "
                 "render size. 0 passes the input"},
        {"name": "gain", "type": "float", "min": 0.0, "max": 200.0, "default": 1.0, "exponent": 3.0, "label": "Gain",
         "widget": "numbox",
         "hint": "Multiplies the result. A small dot spread wide is very faint, so dots need a high Gain, about 20"},
        {"name": "bypass", "type": "bypass"},

        {"name": "bypass_gate", "type": "internal"},
    ],

    "pix_chain": [
        *[_stage(i, "down") for i in _DOWN],
        _stage("blurh", "blur"),
        _stage("blurv", "blur"),
        _stage("last", "out", n_in=2),
    ],
    "pix_wires": [
        ["blurh", 0, "blurv", 0],
        ["blurv", 0, "last", 0],
    ],
}


# ---- raw boxes: the gates and the script ------------------------------------------------------------------------------
# A widget's id is obj-(20 + 3n), n its place among the panel params; the support pix follow in chain order.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "menu")]
_BASE = max(50, 20 + 3 * len(_UI) + 2)
_PIX = {n: f"obj-{_BASE + i}" for i, n in enumerate(s["id"] for s in patcher["pix_chain"] if not s["primary"])}
_PIX["last"] = "obj-5"


def _obj(i, text, nin, nout, rect, otypes=None):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": "newobj", "text": text, "numinlets": nin, "numoutlets": nout,
                    "outlettype": otypes or [""] * nout, "patching_rect": [float(v) for v in rect]}}


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


_SPLIT, _JS, _DIM, _LOAD, _TRIG, _SPREAD = 1, 2, 3, 4, 5, 6
_GATE = [10 + k for k in range(_LEVELS)]

patcher["raw_boxes"] = [
    _obj(_SPLIT, "t l l", 1, 2, [700, 60, 40, 22]),
    _obj(_JS, "v8 f_blur.js", 1, 17, [700, 320, 600, 22]),
    _obj(_DIM, "r dim", 0, 1, [700, 260, 40, 22]),
    _obj(_LOAD, "loadbang", 1, 1, [780, 260, 60, 22], ["bang"]),
    _obj(_TRIG, "s trig_res", 1, 0, [780, 290, 70, 22], []),
    _obj(_SPREAD, "prepend width", 1, 1, [880, 260, 90, 22]),
    *[_obj(g, "gate 2", 2, 2, [1320, 100 + 60 * k, 50, 22]) for k, g in enumerate(_GATE)],
]
patcher["raw_lines"] = [
    _line(_SPLIT, 1, _PIX["last"], 1), _line(_SPLIT, 0, _GATE[0], 1),           # right first: the source, then the chain
    _line(_DIM, 0, _JS, 0), _line(_LOAD, 0, _TRIG, 0),
    _line(f"obj-{20 + 3 * _UI.index('width')}", 0, _SPREAD, 0), _line(_SPREAD, 0, _JS, 0),
    *[_line(_JS, k, g, 0) for k, g in enumerate(_GATE)],
    *[_line(g, 0, _PIX[_DOWN[k]], 0) for k, g in enumerate(_GATE)],
    *[_line(g, 1, _PIX["blurh"], 0) for g in _GATE],
    *[_line(_PIX[_DOWN[k - 1]], 0, _GATE[k], 1) for k in range(1, _LEVELS)],
    _line(_PIX[_DOWN[-1]], 0, _PIX["blurh"], 0),
    *[_line(_JS, _LEVELS + i, _PIX[n], 0) for i, n in enumerate([*_DOWN, "blurh", "blurv", "last"])],
]

# Panel rows (.specify/ui_layout/): Charge menu, Width dial, Gain bottom right.
patcher["glyph_strips"] = [{"y": 81.0, "glyphs": [("width", "feather", 7.0)]}]
patcher["arrange"] = {"cols": 3, "menus": ["charge"], "rows": [["width"]]}
