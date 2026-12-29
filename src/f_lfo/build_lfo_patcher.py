"""Builds package/patchers/f_lfo.maxpat (Phases 2 to 4, T020-T023, T032, T043). A hand-built utility (builder check, tasks.md T003: build_patcher.py
always keeps a dead jit.gl.pix), so it is on tests/build/drift_baseline.json as out_of_scope; this script is the source, and a hand
edit in Max is to be written back here.

Signal flow:  r draw -> `tick` -> js f_lfo.js -> `t b f f`
    right: float -> outlet 1 (data)
    middle: float -> `setcell 0 0 val 1. $1 $1 $1` -> jit.matrix 4 float32 1 1
    left: bang -> that matrix -> jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest -> outlet 0 (texture)
(the matrix-to-texture stage follows f_halftone's static texture chain. A Jitter matrix is ARGB: plane 0 is alpha, so the cell is `1. v v v`; the first version wrote `v v v 1.` and the preview showed white and blue, Matt live 2026-11-23.)
Widgets follow the library's: a live.menu for menus, a live.text button for the bipolar switch, the bypass_toggle.js pill (top right) for bypass.
Controls: each control -> plain `pattr f_lfo_<name>` -> `prepend <name>` -> js; the pattr's output also goes `prepend set` back into the control, so a preset
recall moves it (the f_util_vary pattern, tasks.md T004). The engine's own defaults equal the controls' defaults; the controls that cannot carry an initial
value (pw, cycles, and freq_range so the freq dial gets its 0-1 range) are set by a loadbang.
Display: js outlet 1 -> jsui f_lfo_display.js (range, curve, marker, active); `refresh` after the load delay sends the first curve.
Outlets: 0 texture, 1 float (as vs_lfo). Inlet 0 takes vs_lfo's messages and the rest (see f_lfo.js). Not opened in Max.

    python3 src/f_lfo/build_lfo_patcher.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "build"))
from skin import apply_skin  # noqa: E402  (one look for toggles and buttons)

OUT = Path(__file__).resolve().parents[2] / "package" / "patchers" / "f_lfo.maxpat"
boxes, lines = [], []
FONT = "Ableton Sans Light"
LIGHT = [0.8, 0.8, 0.8, 1.0]
# Panel rows (.specify/ui_layout/, 2026-12-28): menus under the title, the display above the dials, number boxes, buttons last.
W, H = 200, 300


def add(b): boxes.append({"box": b})
def ln(a, ao, b, bi): lines.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})


def obj(i, text, rect, nin, nout, types=None, **kw):
    b = {"id": i, "maxclass": "newobj", "numinlets": nin, "numoutlets": nout, "outlettype": types or [""] * nout, "patching_rect": rect, "text": text}
    b.update(kw); add(b)


def msg(i, text, rect):
    add({"id": i, "maxclass": "message", "numinlets": 2, "numoutlets": 1, "outlettype": [""], "patching_rect": rect, "text": text, "fontname": FONT, "fontsize": 9.0})


def com(i, text, rect, prect, size=9.5):
    add({"id": i, "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": rect, "text": text, "fontname": FONT, "fontsize": size,
         "textcolor": LIGHT, "presentation": 1, "presentation_rect": prect})


def dial(name, prect, lo, hi, init, rect, showname=1):
    add({"id": "c_" + name, "maxclass": "live.dial", "activedialcolor": [0.8, 0.8, 0.8, 1.0], "fontname": FONT, "numinlets": 1, "numoutlets": 2, "outlettype": ["", "float"], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect,
         "saved_attribute_attributes": {"valueof": {"parameter_initial": [init], "parameter_initial_enable": 1, "parameter_linknames": 1, "parameter_longname": name,
                                                    "parameter_mmax": hi, "parameter_mmin": lo, "parameter_modmode": 3, "parameter_shortname": name,
                                                    "parameter_type": 0, "parameter_unitstyle": 1}},
         "showname": showname, "varname": name})


INIT = {"pw": 50.0, "cycles": 1.0, "ripple_rate": 4.0}      # defaults the engine already has; a loadbang pushes them (an initial value is not sent out)


def _numbox(name, prect, lo, hi, rect, integer):
    """live.numbox as build_patcher.numbox_box makes it (float: parameter_type 0, unitstyle 1; integer: type 1, unitstyle 0), presentation height 15"""
    prect = [prect[0], prect[1], prect[2], 15.0]
    add({"id": "c_" + name, "maxclass": "live.numbox", "fontname": FONT, "numinlets": 1, "numoutlets": 2, "outlettype": ["", "float"], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect,
         "saved_attribute_attributes": {"valueof": {"parameter_initial": [INIT.get(name, max(0.0, float(lo)))], "parameter_initial_enable": 1, "parameter_linknames": 1,
                                                    "parameter_longname": name, "parameter_mmax": float(hi), "parameter_mmin": float(lo), "parameter_modmode": 0,
                                                    "parameter_shortname": name, "parameter_type": 1 if integer else 0, "parameter_unitstyle": 0 if integer else 1}},
         "varname": name})


def flonum(name, prect, lo, hi, rect): _numbox(name, prect, lo, hi, rect, False)
def integer(name, prect, lo, hi, rect): _numbox(name, prect, lo, hi, rect, True)


def toggle(name, prect, rect):
    add({"id": "c_" + name, "maxclass": "toggle", "numinlets": 1, "numoutlets": 1, "outlettype": ["int"], "patching_rect": rect, "presentation": 1,
         "presentation_rect": prect, "varname": name})


def menu(name, items, prect, rect):
    """live.menu as build_patcher.menu_box makes it (parameter_enum, parameter_type 2, outlet 0 the index)"""
    add({"id": "c_" + name, "maxclass": "live.menu", "fontname": FONT, "numinlets": 1, "numoutlets": 3, "outlettype": ["", "", "float"], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect,
         "saved_attribute_attributes": {"valueof": {"parameter_enum": items, "parameter_initial": [0.0], "parameter_initial_enable": 1, "parameter_linknames": 1,
                                                    "parameter_longname": name, "parameter_mmax": float(len(items) - 1), "parameter_mmin": 0.0, "parameter_modmode": 0,
                                                    "parameter_shortname": name, "parameter_type": 2, "parameter_unitstyle": 0}},
         "varname": name})


def text_button(name, off, on, prect, rect):
    """live.text two-state button as build_patcher.text_button_box makes it"""
    add({"id": "c_" + name, "maxclass": "live.text", "fontname": FONT, "fontsize": 9.5, "numinlets": 1, "numoutlets": 2, "outlettype": ["", ""], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect, "text": off, "texton": on,
         "saved_attribute_attributes": {"valueof": {"parameter_enum": [off, on], "parameter_initial": [0.0], "parameter_initial_enable": 1, "parameter_linknames": 1,
                                                    "parameter_longname": name, "parameter_mmax": 1.0, "parameter_mmin": 0.0, "parameter_modmode": 0,
                                                    "parameter_shortname": name, "parameter_type": 1, "parameter_unitstyle": 0}},
         "varname": name})


def bypass_pill(pw):
    """the library's bypass: bypass_toggle.js, 18 x 12 at (pw - 22, 5), varname bypass (build_patcher.bypass_jsui_box). 1 = bypassed (red)."""
    add({"id": "c_bypass", "maxclass": "jsui", "filename": "bypass_toggle.js", "hint": "Bypass", "numinlets": 1, "numoutlets": 1, "outlettype": [""], "presentation": 1,
         "patching_rect": [pw - 22.0, 5.0, 18.0, 12.0], "presentation_rect": [pw - 22.0, 5.0, 18.0, 12.0], "valuepopuplabel": 1, "varname": "bypass"})


def persist(name, x, y, setmsg="set"):
    """control c_<name> -> pattr -> prepend <name> -> js, and pattr -> prepend set -> control"""
    obj("pt_" + name, "pattr f_lfo_" + name, [x, y, 110, 22], 1, 3, ["", "", ""])
    obj("p_" + name, "prepend " + name, [x, y + 30, 90, 22], 1, 1)
    obj("s_" + name, "prepend " + setmsg, [x + 100, y + 30, 90 if setmsg != "set" else 70, 22], 1, 1)
    ln("c_" + name, 0, "pt_" + name, 0); ln("pt_" + name, 0, "p_" + name, 0); ln("p_" + name, 0, "js", 0)
    ln("pt_" + name, 0, "s_" + name, 0); ln("s_" + name, 0, "c_" + name, 0)


# ---- presentation surface ----
add({"id": "bg", "maxclass": "panel", "angle": 270.0, "background": 1, "bgcolor": [0.0, 0.0, 0.0, 1.0], "border": 1, "bordercolor": [0.0, 0.03529411765, 0.2274509804, 1.0],
     "mode": 0, "numinlets": 1, "numoutlets": 0, "patching_rect": [600, 20, W, H], "presentation": 1, "presentation_rect": [0, 0, W, H], "proportion": 0.5})
for dot_id, y, hint in (("obj-19f", 5.0, "Takes: no vecfield or tensor"), ("obj-19g", 12.0, "Outputs: no vecfield or tensor")):
    add({"id": dot_id, "maxclass": "panel", "background": 0, "bgcolor": [0.28, 0.28, 0.28, 1.0], "border": 0, "mode": 0, "hint": hint, "numinlets": 1, "numoutlets": 0,
         "patching_rect": [600, 250 + y, 5.0, 5.0], "presentation": 1, "presentation_rect": [4.0, y, 5.0, 5.0], "rounded": 6})
add({"id": "title", "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": [600, 20, 60, 21], "text": "LFO", "fontname": FONT, "fontsize": 12.0,
     "presentation": 1, "presentation_rect": [10.5, 0.0, 50.0, 21.0]})
# menu row: the waveform (Output, the other named choice, is on the line under it)
com("l_waveform", "Wave", [600, 40, 40, 16], [4, 21, 40, 16])
menu("waveform", ["Sine", "Triangle", "Pulse", "Wobble", "Drunk"], [46, 22, 90, 15], [600, 60, 90, 20])
bypass_pill(W)                                              # the library bypass pill, top right; 1 = the module is held (spec A2)
# the waveform display (Phase 5): the engine sends range / curve / marker / active on its outlet 1; the jsui holds no shape math
add({"id": "disp", "maxclass": "jsui", "filename": "f_lfo_display.js", "numinlets": 1, "numoutlets": 0, "patching_rect": [900, 20, 164, 62],
     "presentation": 1, "presentation_rect": [6, 60, 188, 62], "hint": "one cycle of the output, and where it is now"})
# row 1: the primary dials (rule 1); row 2: secondary number boxes and the two switches (rule 3: no number boxes on the first row)
# the three dials carry no name of their own: each has a label comment in a strip above it (y 22), as the builder's modules do, so the freq range menu can sit right of
# the "freq" label (16 x 15 at y 21.5) without lying inside the dial's rectangle, where it could not be clicked
for k, (nm, lo, hi, init, x, lw) in enumerate((("freq", 0.0, 10.0, 1.0, 23.5, 50), ("depth", 0.0, 1.0, 1.0, 86.5, 50), ("offset", 0.0, 1.0, 0.5, 149.5, 50))):
    dial(nm, [x, 142, 27, 43], lo, hi, init, [600 + 60 * k, 120, 50, 60], showname=0)
    lx = x + 13.5 - lw / 2 - (5 if nm == "freq" else 0)      # "freq" and its range arrow are centered together
    add({"id": "l_" + nm, "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": [600 + 60 * k, 100, 40, 16], "text": nm.capitalize(), "fontname": FONT, "fontsize": 9.5,
         "textcolor": LIGHT, "textjustification": 1, "presentation": 1, "presentation_rect": [lx, 126.0, lw, 16.0]})
for k, (lab, nm) in enumerate((("Phase", "phase"), ("PW/Skew", "pw"), ("Steps", "steps"))):
    com("l_" + nm, lab, [600 + 60 * k, 190, 40, 16], [6 + 48 * k, 188, 44, 14])
flonum("phase", [6, 202, 44, 16], 0.0, 1.0, [600, 210, 50, 22])
flonum("pw", [54, 202, 44, 16], 0.0, 100.0, [660, 210, 50, 22])
integer("steps", [102, 202, 44, 16], 0, 64, [720, 210, 50, 22])
com("l_cycles", "Cycles", [780, 190, 40, 16], [150, 188, 44, 14])
integer("cycles", [150, 202, 44, 16], 1, 64, [780, 210, 50, 22])
com("l_bipolar", "Output", [900, 190, 40, 16], [4, 40, 40, 16])
text_button("bipolar", "Uni", "Bi", [46, 41, 40, 16], [900, 210, 40, 20])
# row 3: the response curve, shape, ripple, ripple rate and the restart button (rate is Hz only, the Vsynth convention: no note or BPM)
# the freq range select, as the library's range_tiers (build/spec.md): a compact triangle-only live.menu (16 x 15) right of the dial's label, above the dial (inside the dial's rectangle it could not be clicked), tiers named by
# their upper bound; the engine keeps the `freq_range 0|1` message (vs_lfo compat) so its clamp follows the menu
menu("freq_range", ["1.0", "10.0"], [42, 126, 16, 15], [840, 210, 60, 20])
com("l_curve", "Curve", [600, 250, 40, 16], [6, 221, 44, 14])
flonum("curve", [6, 235, 44, 16], -1.0, 1.0, [600, 270, 50, 22])
# shape (pulls values toward the extremes, or the middle when negative) and ripple (a small sine on its own Hz clock), spec A12
com("l_shape", "Shape", [660, 250, 40, 16], [52, 221, 48, 14]); flonum("shape", [54, 235, 44, 16], -1.0, 1.0, [660, 270, 50, 22])
com("l_ripple", "Ripple", [720, 250, 40, 16], [102, 221, 44, 14]); flonum("ripple", [102, 235, 44, 16], 0.0, 1.0, [720, 270, 50, 22])
com("l_ripple_rate", "Ripple Hz", [780, 250, 50, 16], [145, 221, 54, 14]); flonum("ripple_rate", [150, 235, 44, 16], 0.05, 20.0, [780, 270, 50, 22])
add({"id": "l_restart", "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": [860, 250, 50, 16], "text": "Restart", "fontname": FONT, "fontsize": 9.5,
     "textcolor": LIGHT, "textjustification": 1, "presentation": 1, "presentation_rect": [3, 253, 50, 16.0]})
add({"id": "restart", "maxclass": "button", "numinlets": 1, "numoutlets": 1, "outlettype": ["bang"], "patching_rect": [860, 270, 24, 24], "presentation": 1,
     "presentation_rect": [16, 269, 24, 24], "hint": "restart the cycle at the phase setting"})

# the freq dial's range follows the range menu (0-1 or 0-10 Hz): the engine clamps to the same range, so a dial that goes to 10 on a 0-1 range would do nothing above 1.
# `_parameter_range` is the message a live.* object takes for a new range (the builder's range_tiers modules use it)
obj("sel_fr", "sel 0 1", [900, 300, 60, 22], 1, 3, ["bang", "bang", ""])
msg("fr0", "_parameter_range 0. 1.", [900, 330, 140, 22]); msg("fr1", "_parameter_range 0. 10.", [900, 360, 140, 22])
ln("c_freq_range", 0, "sel_fr", 0); ln("sel_fr", 0, "fr0", 0); ln("sel_fr", 1, "fr1", 0); ln("fr0", 0, "c_freq", 0); ln("fr1", 0, "c_freq", 0)

# ---- persistence: one plain pattr per setting ----
y0 = 430
for k, nm in enumerate(("waveform", "freq", "depth", "offset", "phase", "pw", "steps", "freq_range", "bipolar", "curve", "shape", "ripple", "ripple_rate", "cycles")):
    persist(nm, 20 + 190 * (k % 5), y0 + 90 * (k // 5))

# bypass: the library's way. The pill's output goes straight to the engine; the pill is kept by an `autopattr` (the pill has getvalueof / setvalueof for the host's
# pattrstorage, as in the builder's modules), not by a pattr chain of ours: `prepend setvalueof` into the jsui gave "bad arguments for message setvalueof" (bench, 2026-11-23).
obj("p_bypass", "prepend bypass", [20, 420, 90, 22], 1, 1); ln("c_bypass", 0, "p_bypass", 0); ln("p_bypass", 0, "js", 0)
obj("autop", "autopattr", [140, 420, 60, 22], 1, 4, ["", "", "", ""], varname="f_lfo_autopattr")

# ---- engine, outputs, tick ----
add({"id": "in0", "maxclass": "inlet", "numinlets": 0, "numoutlets": 1, "outlettype": [""], "patching_rect": [20, 20, 30, 30], "comment": "vs_lfo messages and the rest"})
obj("js", "js f_lfo.js", [20, 70, 120, 22], 1, 2, varname="eng"); ln("in0", 0, "js", 0); ln("js", 1, "disp", 0)
obj("draw", "r draw", [200, 20, 60, 22], 0, 1); msg("tick", "tick", [200, 50, 40, 22]); ln("draw", 0, "tick", 0); ln("tick", 0, "js", 0)
obj("ld", "loadbang", [200, 90, 60, 22], 1, 1, ["bang"]); obj("dly", "delay 300", [270, 90, 60, 22], 1, 1, ["bang"]); ln("ld", 0, "dly", 0); ln("dly", 0, "tick", 0)
msg("refm", "refresh", [270, 120, 60, 22]); ln("dly", 0, "refm", 0); ln("refm", 0, "js", 0)
# defaults the controls cannot carry themselves (pw 50, steps 8, enable 1); an int into a number box sets and outputs it, so the pattr and engine hear it too
for k, (nm, v) in enumerate((("pw", 50), ("cycles", 1), ("freq_range", 0))):
    msg("d_" + nm, str(v), [340 + 40 * k, 90, 36, 22]); ln("ld", 0, "d_" + nm, 0); ln("d_" + nm, 0, "c_" + nm, 0)
msg("restm", "restart", [20, 400, 60, 22]); ln("restart", 0, "restm", 0); ln("restm", 0, "js", 0)
obj("tr", "t b f f", [20, 130, 60, 22], 1, 3, ["bang", "float", "float"]); ln("js", 0, "tr", 0)
msg("setc", "setcell 0 0 val 1. $1 $1 $1", [60, 160, 170, 22])
obj("mx", "jit.matrix 4 float32 1 1", [20, 195, 150, 22], 1, 2, ["jit_matrix", ""])
obj("tex", "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", [20, 230, 330, 22], 1, 2, ["jit_gl_texture", ""])
ln("tr", 1, "setc", 0); ln("setc", 0, "mx", 0); ln("tr", 0, "mx", 0); ln("mx", 0, "tex", 0)
add({"id": "out0", "maxclass": "outlet", "numinlets": 1, "numoutlets": 0, "patching_rect": [20, 270, 30, 30], "comment": "texture (1x1 float32)"})
add({"id": "out1", "maxclass": "outlet", "numinlets": 1, "numoutlets": 0, "patching_rect": [100, 270, 30, 30], "comment": "float"})
ln("tex", 0, "out0", 0); ln("tr", 2, "out1", 0)

apply_skin(boxes)
patcher = {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1}, "classnamespace": "box",
           "rect": [100.0, 100.0, 1100.0, 560.0], "openinpresentation": 1, "boxes": boxes, "lines": lines, "autosave": 0}
ids = [b["box"]["id"] for b in boxes]
assert len(ids) == len(set(ids)), "duplicate ids"
for l in lines:
    for e in (l["patchline"]["source"][0], l["patchline"]["destination"][0]):
        assert e in ids, e
OUT.write_text(json.dumps({"patcher": patcher}, indent="\t", ensure_ascii=False), encoding="utf-8")
print("wrote", OUT, len(ids), "boxes", len(lines), "cords")
