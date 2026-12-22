"""
f_talbot -- definition.py   (working name `f_talbot`; spec .specify/f_talbot/spec.md, plan and tasks beside it)

Talbot-carpet generator: a grating (slit, phase step or cosine) lit by coherent light, followed down a distance z in
Talbot lengths.  The field is a sum over the grating's Fourier orders; brightness is |u|^2 and the energy flux j obeys
dI/dz + dj/dx = 0.  Carpet view maps z to screen rows; Image view shows one plane (z = Center), turned by Angle.
A stateless generator: one pix, three outlets, no feedback. A texture on the inlet is an optional depth map (FR-013).

  outlet 0  the look (Intensity, Phase hue, Amplitude), float32, A = 1
  outlet 1  the energy flux as an f_vecfield (R, G = v * gain * 0.5 + 0.5, B = 0.5, A = 1)
  outlet 2  brightness, clamp(I * gain), gray

Archetype `dual` as f_quasi: vs_inState on the first inlet, `r draw` -> pix renders every frame, `render_dim` drives
`width` / `height` (the codebox reads them, `dim` reads 1 live), `src_mode` gates the depth map.  Bypass is
`bypass_gate` (never the native @bypass): look and brightness black with alpha 1, vecfield neutral.
The Center clock is f_quasi's accumulator (`center_rate` per frame, wrapped into [0, 1), no pix cord) so z stays small
for float32 accuracy (spec FR-005, plan D-3); the codebox adds the phase to the Center dial.

Orders cap: the codebox computes it and no panel readout shows it (dropped, Matt 2026-12-20, tasks.md T016).

Verification: tests/modules/talbot (mirror, 16 tests), bench_talbot.py (the codebox on the GPU, 10/10 2026-12-20).
"""
from pathlib import Path

_HERE = Path(__file__).parent

patcher = {
    "name":        "f_talbot",
    "prefix":      "talbot",
    "object_name": "#0_talbot_pix",
    "title":       "Talbot",
    "archetype":   "dual",

    "pix_attrs":   "@adapt 0 @dim 256 256 @type float32",
    "render_dim": {
        "width_param":  "width",
        "height_param": "height",
        "param_stages": ["primary"],
        "size_stages":  ["primary"],
    },
    "bypass_mode": "param",

    "presentation_width":  227,
    "presentation_height": 236,
    "inlet_comment":       "depth map / control",

    # Panel by role (vsynth-bpatcher, parameters-and-ui.md): menus first, then dials, then number boxes.
    # Dials: Duty, Soften, Center, Span, Angle (character of the carpet).  Number boxes: Gain (companion amount),
    # Cycles, Orders (set-and-leave), Rate (the clock).  Span applies to Carpet only, Angle to Image only, Duty and
    # Soften to Slit and Phase step only; the hints say so (spec FR-009).
    "params": [
        {"name": "grating",   "type": "menu", "options": ["Slit", "Phase step", "Cosine"], "default": 0, "label": "Grating",
         "hint": "The periodic object the light passes. Slit: bright bars. Phase step: clear bars that delay the light by half a wave. Cosine: smooth, one order"},
        {"name": "view_mode", "type": "menu", "route_name": "view", "options": ["Carpet", "Image"], "default": 0, "label": "View",
         "hint": "Carpet: distance runs down the frame, the whole carpet at once. Image: one plane at the Center distance, fills the frame"},
        {"name": "look_mode", "type": "menu", "route_name": "look", "options": ["Intensity", "Phase hue", "Amplitude"], "default": 0, "label": "Look",
         "hint": "What the first outlet shows: brightness, the wave's phase as hue (brightness as value), or the amplitude"},
        {"name": "duty",      "type": "float", "min": 0.05, "max": 0.95, "default": 0.5,  "label": "Duty",
         "hint": "Width of the bars as a fraction of the period. Slit and Phase step only; Cosine ignores it"},
        {"name": "soften",    "type": "float", "min": 0.0,  "max": 1.0,  "default": 0.1,  "label": "Soften",
         "hint": "Rounds the grating's edges by fading its fine orders: 0 is hard edges (a bright ring at each edge), higher is softer. Slit and Phase step only"},
        {"name": "center_z",  "type": "float", "route_name": "center", "min": 0.0, "max": 1.0, "default": 0.5, "label": "Center",
         "hint": "Distance in Talbot lengths, cyclic: 0 and 1 are the same picture, 1/2 is shifted half a period. The clock adds to this"},
        {"name": "z_span",    "type": "float", "route_name": "span", "min": 0.01, "max": 2.0, "default": 1.0, "label": "Span",
         "hint": "Carpet only: how many Talbot lengths the frame height covers. Small values zoom in on one distance"},
        {"name": "angle",     "type": "float", "min": 0.0, "max": 360.0, "default": 0.0, "label": "Angle",
         "hint": "Image only: turns the grating's lines (degrees)"},
        {"name": "depth_amt", "type": "float", "route_name": "depth", "min": 0.0, "max": 1.0, "default": 0.25, "label": "Depth",
         "hint": "With a picture in the inlet: how much farther its bright parts are, in Talbot lengths. Nothing connected: no effect"},
        {"name": "tilt",      "type": "float", "min": -2.0, "max": 2.0, "default": 0.0, "label": "Tilt",
         "hint": "With a picture in the inlet: slides the pattern sideways, more where it is brighter (in periods). Sweep it for parallax"},
        {"name": "gain",      "type": "float", "widget": "numbox", "min": 0.1, "max": 4.0, "default": 1.0, "label": "Gain",
         "hint": "Brightness of the looks and strength of the flow outlet"},
        {"name": "cycles",    "type": "float", "widget": "numbox", "min": 1.0, "max": 64.0, "default": 8.0, "label": "Cycles",
         "hint": "Periods across the frame width. Whole numbers tile with no seam"},
        {"name": "orders",    "type": "float", "widget": "numbox", "min": 1.0, "max": 128.0, "default": 64.0, "label": "Orders",
         "hint": "Most fine detail to draw (Fourier orders). The module may use fewer, to what the frame can show without aliasing; more cost more"},
        {"name": "center_rate", "type": "float", "widget": "numbox", "min": -0.01, "max": 0.01, "default": 0.001, "label": "Rate", "pix_wire": False,
         "hint": "Center clock: Talbot lengths per frame, either direction. 0 freezes it exactly"},
        {"name": "bypass", "type": "bypass"},

        # Driven by the module itself, never by the route: the clock's phase, vs_inState's flag, the bypass jsui
        {"name": "center_clk",  "type": "internal"},
        {"name": "src_mode",    "type": "internal"},
        {"name": "bypass_gate", "type": "internal"},
        {"name": "width",       "type": "internal"},     # render size, driven by render_dim
        {"name": "height",      "type": "internal"},
    ],

    "outlets": [
        {"comment": "look"},
        {"type": "vec", "comment": "energy flux (vecfield)", "signal_type": "float32"},
        {"comment": "brightness"},
    ],

    # The benched codebox file, byte for byte (newline="" keeps its endings)
    "codebox": (_HERE / "codebox_talbot.gen").open(newline="").read(),
}


# ---- the clock (raw boxes) -------------------------------------------------------------------------------
# A dial's id is derived from its place among the float / int params (builder: obj-(20 + 3 n)); the single pix is obj-5.
# tests/contracts/test_module_contracts.py and the build check below fail if either assumption stops holding.
_UI = [p["name"] for p in patcher["params"] if p["type"] in ("float", "int", "menu")]   # menus take a slot in the dial sequence (f_quasi has none)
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
    ref = lambda o: o if isinstance(o, str) else f"obj-raw-{o}"      # int = a raw box, str = a full id
    return {"patchline": {"source": [ref(src), so], "destination": [ref(dst), di]}}


# one shared `r draw` (obj-raw-1); per clock: [f] [+ 0.] [expr] [prepend param X]
_CLOCKS = [("center_rate", "center_clk", 2)]
patcher["raw_boxes"] = [_obj(1, "r draw", 0, 1, [500.0, 320.0, 50.0, 22.0])]
patcher["raw_lines"] = []
for _k, (_rate, _param, _b) in enumerate(_CLOCKS):
    _x = 500.0 + 130.0 * _k
    patcher["raw_boxes"] += [
        _obj(_b,     "f",                          2, 1, [_x, 360.0, 30.0, 22.0], ["float"]),
        _obj(_b + 1, "+ 0.",                       2, 1, [_x, 400.0, 40.0, 22.0], ["float"]),
        _obj(_b + 2, "expr $f1 - floor($f1)",      1, 1, [_x, 440.0, 120.0, 22.0], ["float"]),
        _obj(_b + 3, f"prepend param {_param}",    1, 1, [_x, 480.0, 120.0, 22.0]),
    ]
    patcher["raw_lines"] += [
        _line(1, 0, _b, 0),                   # frame tick -> [f]
        _line(_b, 0, _b + 1, 0),              # stored phase -> [+ rate]
        _line(_b + 1, 0, _b + 2, 0),          # -> wrap into [0, 1)
        _line(_b + 2, 0, _b, 1),              # store the new phase
        _line(_b + 2, 0, _b + 3, 0),          # and send it
        _line(_b + 3, 0, _PIX, 0),            # prepend param <clk> -> the pix
        _line(_dial(_rate), 0, _b + 1, 1),    # the rate dial -> [+ rate] right inlet
    ]

# Render trigger (2026-10-30, as f_quasi).  vs_inState's vs_black fallback does NOT make the pix draw by itself: unconnected, the
# module drew nothing (Matt, live).  `r draw` goes straight to the pix, as f_grain / f_masonry do, so the generator
# renders every frame with nothing on the inlet.  Connected, a texture also triggers the pix: two cheap passes.
patcher["raw_lines"].append(_line(1, 0, _PIX, 0))     # r draw -> the pix


def _at(x, y, w, h):
    return {"presentation_rect": [float(x), float(y), float(w), float(h)]}


# Panel (tasks T015b, Matt 2026-12-20): menus, then two rows of dials, then the number boxes
# BEGIN overrides (build/capture.py rewrites only this block)
patcher["overrides"] = {
    "grating.label": _at(4, 24, 70, 18), "grating.ctl": _at(4, 42, 70, 15),
    "view_mode.label": _at(78, 24, 70, 18), "view_mode.ctl": _at(78, 42, 70, 15),
    "look_mode.label": _at(152, 24, 70, 18), "look_mode.ctl": _at(152, 42, 70, 15),
    "duty.label": _at(0, 62, 46, 18), "duty.ctl": _at(9, 80, 27, 43),
    "soften.label": _at(46, 62, 46, 18), "soften.ctl": _at(55, 80, 27, 43),
    "center_z.label": _at(91, 62, 46, 18), "center_z.ctl": _at(100, 80, 27, 43),
    "z_span.label": _at(136, 62, 46, 18), "z_span.ctl": _at(145, 80, 27, 43),
    "angle.label": _at(181, 62, 46, 18), "angle.ctl": _at(190, 80, 27, 43),
    "depth_amt.label": _at(0, 128, 46, 18), "depth_amt.ctl": _at(9, 146, 27, 43),
    "tilt.label": _at(46, 128, 46, 18), "tilt.ctl": _at(55, 146, 27, 43),
    "gain.label": _at(3, 194, 50, 18), "gain.ctl": _at(11, 212, 34, 15),
    "cycles.label": _at(60, 194, 50, 18), "cycles.ctl": _at(68, 212, 34, 15),
    "orders.label": _at(117, 194, 50, 18), "orders.ctl": _at(125, 212, 34, 15),
    "center_rate.label": _at(174, 194, 50, 18), "center_rate.ctl": _at(182, 212, 34, 15),
}
# END overrides
