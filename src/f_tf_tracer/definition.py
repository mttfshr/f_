"""
f_tf_tracer -- definition.py   (spec, plan, tasks: .specify/f_tf_tracer/)

A processor: dots that move along the lines of a raw tensor field. In Drift mode, the only one built, they are born on
strong edges and drift along them, so a camera's subject shows as moving outlines. Outlet 0 is the dots, white on
black; outlet 1 the dots over the picture at inlet 1.

One frame:
    1  field (a pix on a coarse grid; the script sets its size): the tensor averaged over each cell -> readback -> the script
    2  `r draw`, through a gate that bypass closes: package/javascript/f_tf_tracer.js moves the dots and writes one mesh
    3  when the context renders: mesh -> capture (float32, composited) -> dots -> outlet 0
                                                                      -> over (with inlet 1) -> outlet 1

Inlet 0's vs_inState tells the script whether a tensor is patched; inlet 1's vs_inState gives black when nothing is.
Bypass makes outlet 0 black, passes inlet 1 on outlet 1, and closes the gate.

Message with no control: `timing 1` prints script time every 5 s.

Sources: spec.md and plan.md, "Sources".
"""


def _stage(i, dim, n_in=1):
    return {"id": i, "name": f"#0_tracer_{i}", "gen": f"codebox_{i}.gen", "n_inlets": n_in, "n_outlets": 1,
            "pix_attrs": f"@adapt 0 @dim {dim} @type float32" if i == "field" else f"@adapt 0 @dim {dim}",
            "primary": i == "over"}


def _dial(name, lo, hi, default, label, hint, **kw):
    return {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label, "pix_wire": False, "hint": hint, **kw}


patcher = {
    "name":        "f_tf_tracer",
    "prefix":      "tracer",
    "title":       "Tracer",
    "archetype":   "processor",
    "driving_inlet": True,

    "render_dim": {
        "width_param":  "fw",
        "height_param": "fh",
        "param_stages": ["field"],
        "size_stages":  ["dots", "over"],
    },
    "bypass_mode":   "param",
    "bypass_target": ["dots", "over"],

    "inlet_fanout": {"texture": []},      # the tensor goes to `field` only, not also to the primary pix
    "mod_inlets": [
        {"type": "tensor", "label": "tensor (tensormap outlet 0)", "fanout": [["field", 0]]},
        {"label": "picture the dots go over (outlet 1)", "fanout": [["over", 1]]},
    ],

    "presentation_width":  190,
    "presentation_height": 148,

    "params": [
        _dial("count", 10, 8000, 3000, "Count", "Most dots at once. With few edges there are fewer"),
        _dial("speed", 0, 2, 0.15, "Speed", "How fast the dots move, in frame heights a second"),
        _dial("threshold", 0.01, 2, 0.5, "Thresh", "How strong an edge must be to carry dots"),
        _dial("motion", 0, 1, 0.5, "Motion", "0: dots on every strong edge. 1: only on edges that are moving"),
        _dial("life", 0.1, 8, 1.5, "Life", "How long a dot lasts, in seconds"),
        _dial("tail", 0, 0.5, 0.35, "Tail", "Length of each dot's tail, in seconds", widget="numbox"),
        _dial("size", 0.001, 0.06, 0.006, "Size", "Width of a dot, as a share of the frame height", widget="numbox"),
        {"name": "timing", "type": "raw_ui"},
        {"name": "bypass", "type": "bypass"},

        {"name": "fw",          "type": "internal"},
        {"name": "fh",          "type": "internal"},
        {"name": "gw",          "type": "internal"},
        {"name": "gh",          "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
    ],

    "outlets": [{"comment": "dots, white on black"},
                {"comment": "dots over the picture"}],
    "outlet_source": {0: ["dots", 0], 1: ["over", 0]},

    "pix_chain": [_stage("field", "128 72"), _stage("dots", "640 640"), _stage("over", "640 640", n_in=2)],
    "pix_wires": [],
}

patcher["overrides"] = {}

# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {}
# END overrides


# ---- raw boxes: the script, its mesh and the order of a frame -----------------------------------------------------------
# A widget's id is obj-(20 + 3n), n = its place among the panel params, then the bypass jsui.  Inlet 0's vs_inState is obj-101.
_UI = [p["name"] for p in patcher["params"] if p["type"] == "float"]
_ROUTE, _FIELD, _OVER, _DOTS, _BYPASS, _STATE = "obj-4", "obj-50", "obj-5", "obj-51", f"obj-{20 + 3 * len(_UI)}", "obj-101"
_NODE = "#0.trscene"


def _widget(name):
    return f"obj-{20 + 3 * _UI.index(name)}"


def _obj(i, text, nin, nout, rect, otypes=None):
    return {"box": {"id": f"obj-raw-{i}", "maxclass": "newobj", "numinlets": nin, "numoutlets": nout,
                    "outlettype": otypes or [""] * nout, "patching_rect": [float(v) for v in rect], "text": text}}


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


_JS, _MESH, _CAPTURE, _READ = 1, 2, 3, 4
patcher["raw_boxes"] = [
    _obj(_JS, "v8 f_tf_tracer.js", 1, 4, [500, 400, 400, 22]),
    # white dots composited over each other, so overlapping faded dots don't cut each other
    _obj(_MESH, f"jit.gl.mesh {_NODE} @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 "
         "@cull_face 0 @transform_reset 2 @depth_enable 0 @blend_enable 1 @blend_mode 6 7", 9, 2, [500, 450, 900, 22]),
    _obj(_CAPTURE, f"jit.gl.node vsynth @name {_NODE} @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0",
         1, 3, [500, 490, 600, 22], ["jit_gl_texture", "", ""]),
    _obj(_READ, "jit.gl.asyncread vsynth @enable 1", 1, 2, [960, 400, 220, 22], ["jit_matrix", ""]),
    _obj(10, "r draw", 0, 1, [500, 260, 50, 22], ["bang"]),
    _obj(12, "gate 1 1", 2, 1, [580, 330, 60, 22]),
    _obj(13, "== 0", 2, 1, [580, 290, 40, 22], ["int"]),
    _obj(14, "r dim", 0, 1, [680, 290, 40, 22]),
    _obj(15, "print f_tf_tracer", 1, 0, [960, 470, 100, 22]),
    _obj(16, "prepend connected", 1, 1, [740, 290, 110, 22]),
    *[_obj(60 + i, f"prepend {n}", 1, 1, [500 + 100 * i, 220, 95, 22]) for i, n in enumerate(_UI)],
    _obj(31, "prepend timing", 1, 1, [1200, 220, 95, 22]),
]
patcher["raw_lines"] = [
    _line(10, 0, 12, 1), _line(_BYPASS, 0, 13, 0), _line(13, 0, 12, 0), _line(12, 0, _JS, 0),
    _line(14, 0, _JS, 0), _line(14, 0, _CAPTURE, 0),
    _line(_STATE, 1, 16, 0), _line(16, 0, _JS, 0),
    _line(_JS, 0, _MESH, 0), _line(_JS, 1, _MESH, 3), _line(_JS, 2, _FIELD, 0), _line(_JS, 3, 15, 0),
    _line(_FIELD, 0, _READ, 0), _line(_READ, 0, _JS, 0),
    _line(_CAPTURE, 0, _DOTS, 0), _line(_CAPTURE, 0, _OVER, 0),
    *[x for i, n in enumerate(_UI) for x in (_line(_widget(n), 0, 60 + i, 0), _line(60 + i, 0, _JS, 0))],
    _line(_ROUTE, len(_UI), 31, 0), _line(31, 0, _JS, 0),
]

# Count is a whole number on a dial
patcher["legacy"] = {"element_valueof": {"count.ctl": {"parameter_unitstyle": 0}}}

# Panel rows (.specify/ui_layout/): what the dots do on dials, how each is drawn on number boxes.
patcher["arrange"] = {
    "rows": [["count", "speed", "threshold", "motion", "life"], ["tail", "size"]],
}

# Panel glyphs: below each dial, above each number box.
patcher["glyph_strips"] = [
    {"y": 81.0, "glyphs": [("count", "grain_count", 5.5), ("speed", "speed_arrow", 42.5), ("threshold", "threshold", 79.5),
                           ("motion", "push_arrows", 116.5), ("life", "fade_tail", 153.5)]},
    {"y": 113.0, "glyphs": [("tail", "trail", 9.0), ("size", "dot_size", 46.0)]},
]
