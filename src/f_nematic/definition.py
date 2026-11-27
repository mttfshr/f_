"""
f_nematic -- definition.py   (PHASE 1: level A only; the solver stages arrive in Phase 3)

An emergent oriented-texture generator whose outlets are f_ tensors. Phase 1 builds the render stage with the
analytic level-A field (up to 4 pairs of +/- 1/2 defects on closed paths), so the emission convention can be looked at
in a consumer (f_tf_hatch, f_tf_glyph, f_tf_aniso_blur) before the solver is paid for.
Spec/plan/tasks: .specify/f_nematic/{spec,plan,tasks}.md (Decisions N1 to N22 accepted by Matt 2026-11-27); idea note and
spike: ideas/f_nematic.md, ideas/f_nematic_spike.py.

  outlet 1  raw tensor      (Jxx, Jxy * 0.5 + 0.5, Jyy, 1), trace 1, strength 1   (f_tensor_type.md outlet 0)
  outlet 2  packed tensor   (cos 2t * 0.5 + 0.5, sin 2t * 0.5 + 0.5, trace, coherence = S)   (outlet 1 of the type)
  outlet 3  schlieren look  crossed polarizers at `look` degrees, grey, A = 1
The outlets carry a tensor at strength 1: set a consumer's own `strength` dial to 1 (f_tf_aniso_blur). No vecfield outlet
(f_tensor_type.md: an axis is not a vector); a flow outlet is story US7, not built.

Archetype `source` (no texture inlet; control messages only). Output follows the render size (`@adapt 0`, render_dim drives
width / height). Bypass is `bypass_gate` (never the native @bypass): raw the NEUTRAL tensor (0, 0.5, 0, 1) -- not black, which
decodes to a non-SPD phantom --, packed (0.5, 0.5, 0, 0), schlieren black with alpha 1.

The clock: `orbit` is turns of the orbit phase per frame; an accumulator carried in raw boxes wraps it into [0, 1) and drives
the codebox Param `ph` (f_quasi's clock): [r draw] -> [f] -> [+ orbit] -> [expr $f1 - floor($f1)] -> [f] right inlet (store)
and -> [prepend param ph] -> pix. orbit 0 freezes the pair paths exactly.

Verification: tests/modules/nematic (mirror) and tests/modules/nematic/bench_nematic.py (the codebox on the GPU, owed).
"""
from pathlib import Path

_HERE = Path(__file__).parent

patcher = {
    "name":        "f_nematic",
    "prefix":      "nematic",
    "object_name": "#0_nematic_pix",
    "title":       "Nematic",
    "archetype":   "source",

    "pix_attrs":   "@adapt 0 @dim 256 256 @type float32",
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
        "size_stages":  ["primary"],
    },
    "bypass_mode": "param",

    "presentation_width":  190,
    "presentation_height": 88,

    "params": [
        {"name": "defects", "type": "int",   "widget": "numbox", "min": 1,     "max": 4,    "default": 2,
         "label": "Pairs", "hint": "Kinematic mode: number of +1/2 and -1/2 defect pairs (net charge zero)"},
        {"name": "orbit",   "type": "float", "widget": "numbox", "min": -0.02, "max": 0.02, "default": 0.002, "label": "Orbit",
         "pix_wire": False,
         "hint": "Turns of the orbit phase per frame, either direction. 0 freezes the defects exactly"},
        {"name": "look",    "type": "float", "min": 0.0, "max": 180.0, "default": 0.0, "label": "Look",
         "hint": "Polarizer angle of the schlieren outlet (degrees)"},
        {"name": "bypass", "type": "bypass"},

        # Driven by the module itself, never by the route: the clock's phase, the bypass jsui, the render size
        {"name": "ph",          "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [
        {"type": "tensor", "comment": "tensor (raw Jxx, Jxy, Jyy; trace 1, strength 1)",
         "color": [0.85, 0.55, 0.2, 1.0],
         "hint": "Raw tensor at strength 1: R = Jxx, G = Jxy*0.5 + 0.5, B = Jyy, A = 1. Trace 1, coherence = S. The structure axis runs along the director. Neutral (zero tensor) = (0, 0.5, 0, 1). Set a consumer's own strength dial to 1."},
        {"type": "tensor", "comment": "tensor packed (cos2t, sin2t, trace, coherence)",
         "color": [0.85, 0.35, 0.55, 1.0],
         "hint": "Packed: R = cos(2 theta)*0.5+0.5, G = sin(2 theta)*0.5+0.5, B = trace (1), A = coherence = S. Angle-DOUBLED: do not feed R/G to sign-sensitive consumers. Neutral = (0.5, 0.5, 0, 0)."},
        {"comment": "schlieren look"},
    ],

    # The benched codebox file, byte for byte
    "codebox": (_HERE / "codebox_enc.gen").open(newline="").read(),
}


# ---- the clock (raw boxes) -------------------------------------------------------------------------------
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int")]
_UI_BASE = 20
_PIX = "obj-5"


def _dial(name):
    return f"obj-{_UI_BASE + 3 * _UI.index(name)}"


def _box(i, cls, rect, **kw):
    b = {"id": f"obj-raw-{i}", "maxclass": cls, "patching_rect": rect}
    b.update(kw)
    return {"box": b}


def _obj(i, text, nin, nout, rect, otypes=None):
    return _box(i, "newobj", rect, text=text, numinlets=nin, numoutlets=nout, outlettype=otypes or [""] * nout)


def _line(src, so, dst, di):
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


patcher["raw_boxes"] = [
    _obj(1, "r draw", 0, 1, [500.0, 320.0, 50.0, 22.0]),
    _obj(2, "f", 2, 1, [500.0, 360.0, 30.0, 22.0], ["float"]),
    _obj(3, "+ 0.", 2, 1, [500.0, 400.0, 40.0, 22.0], ["float"]),
    _obj(4, "expr $f1 - floor($f1)", 1, 1, [500.0, 440.0, 120.0, 22.0], ["float"]),
    _obj(5, "prepend param ph", 1, 1, [500.0, 480.0, 120.0, 22.0]),
]
patcher["raw_lines"] = [
    _line(1, 0, 2, 0),                   # frame tick -> [f]
    _line(2, 0, 3, 0),                   # stored phase -> [+ orbit]
    _line(3, 0, 4, 0),                   # -> wrap into [0, 1)
    _line(4, 0, 2, 1),                   # store the new phase
    _line(4, 0, 5, 0),                   # and send it
    _line(5, 0, _PIX, 0),                # prepend param ph -> the pix
    _line(_dial("orbit"), 0, 3, 1),      # the orbit dial -> [+ orbit] right inlet
]
