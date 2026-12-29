"""Builds package/patchers/f_pendulum_lfo.maxpat (tasks.md Phase 2, T020 to T022). A hand-built control utility like f_lfo (plan ADR-7: build_patcher.py's
archetypes all keep a pix and a texture inlet), so it is on tests/build/drift_baseline.json as out_of_scope; this script is the source, and a hand edit in
Max is to be written back here. Not opened in Max.

Signal flow:  r draw -> `tick` -> js f_pendulum_lfo.js (4 outlets)
    js 0 list `angle1 angle2 speed1 speed2` -> `t b l`: right list -> module outlet 2;  left bang -> jit.matrix -> jit.gl.texture -> module outlet 0 (texture)
    js 1 list `src3 src0 src1 src2` -> `prepend setcell 0 0 val` -> jit.matrix 4 float32 1 1 (a Jitter matrix is ARGB: plane 0 is alpha, so alpha carries speed 2)
        the js sends the matrix list before the outlet-0 list, so the `t b l` bang outputs the cell it just wrote
    js 4 float (the `source` value) -> `t b f` -> `setcell 0 0 val 1. $1 $1 $1` -> jit.matrix -> jit.gl.texture -> module outlet 1 (gray)
    js 2 display messages (`state`, `range`, `active`, `clear`) -> jsui f_pendulum_lfo_display.js (trace of the four sources and the pendulum drawing)
    js 3 panel echoes (`theta1 <deg>`, `theta2 <deg>`, `energy <e>`) -> `route` -> the controls (not silent: the pattr of each control keeps the value, and the
        engine ignores a message that repeats its current value, which ends the loop; the engine's header says so)
Controls: each control -> plain `pattr f_pendulum_lfo_<name>` -> `prepend <name>` -> js; the pattr's output also goes `prepend set` back into the control, so a
preset recall moves it (the f_lfo and f_util_vary pattern). The engine's defaults equal the controls' initial values, so no loadbang push is needed.
Outlets: 0 texture (1x1 float32, RGBA = angle 1, angle 2, speed 1, speed 2), 1 a gray 1x1 float32 texture (the `source` menu's value, R = G = B, alpha 1, like f_lfo's), 2 a list of the four values.

Widget roles (vsynth-bpatcher parameters-and-ui.md "Widget roles and panel layout"):
  Speed, Energy, Depth, Offset: primary, live.dial, first row (rule 1: they set the character, reached for live).
  Theta 1, Theta 2: secondary live.numbox, row 2 (rule 3, no number box on the first row). EXCEPTION to rule 2c (circular quantities are dials): they are start
    settings set once, Energy is the primary start control, and the readout in degrees matters more than a dial.
  Source and Map: live.menu (rule 2a, discrete choices of 4 and 2). Output (Uni / Bi): a two-state live.text, as f_lfo's bipolar. Restart: a textbutton.
  Primaries: 4 (rule 1 allows 0 to 5).

    python3 src/f_pendulum_lfo/build_pendulum_lfo_patcher.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "build"))
from skin import apply_skin  # noqa: E402  (one look for toggles and buttons)

OUT = Path(__file__).resolve().parents[2] / "package" / "patchers" / "f_pendulum_lfo.maxpat"
boxes, lines = [], []
FONT = "Ableton Sans Light"
LIGHT = [0.8, 0.8, 0.8, 1.0]
# Panel rows (.specify/ui_layout/, 2026-12-28): menus under the title, the display above the dials, number boxes, buttons last.
W, H = 200, 336
HINTS = {'source': 'Which of the four values the gray texture (outlet 1) carries: Angle 1, Angle 2, Speed 1 or Speed 2. The color texture (outlet 0) and the list (outlet 2) always carry all four', 'speed': 'Pendulum steps per second (fixed step of 0.02 time units): 0 holds the pendulum, 100 is two time units a second', 'energy': 'Where it starts: 0 hangs at rest and stays still, 1 is balanced on top. From about 0.4 up it can flip over and never settles. Changing it restarts and puts both arms at the same angle', 'depth': 'How much of the 0 to 1 range the four outputs use: 0 holds each at Offset', 'offset': 'The center of that range: 0.5 is the middle', 'theta1': 'Start angle of the upper arm in degrees from hanging straight down. Changing it restarts and updates Energy', 'theta2': 'Start angle of the lower arm in degrees from hanging straight down. Changing it restarts and updates Energy', 'map': 'Angle outputs: Sin is 0.5 + 0.5 sin(angle), smooth through a full turn; Wrapped is the angle as a fraction of a turn, which jumps from 1 back to 0 at the boundary', 'bipolar': 'Uni: the outputs run 0 to 1. Bi: they run -1 to 1, for modulation inlets that expect it'}      # the controls' tooltips (the library gives every control one)
TH0 = 126.86989764584402        # acos(1 - 2 * 0.8) in degrees: the default energy 0.8 (tasks.md T005)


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


def dial(name, prect, lo, hi, init, rect, hint=""):
    add({"id": "c_" + name, "maxclass": "live.dial", "activedialcolor": [0.8, 0.8, 0.8, 1.0], "fontname": FONT, "numinlets": 1, "numoutlets": 2, "outlettype": ["", "float"], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect,
         "saved_attribute_attributes": {"valueof": {"parameter_initial": [init], "parameter_initial_enable": 1, "parameter_linknames": 1, "parameter_longname": name,
                                                    "parameter_mmax": hi, "parameter_mmin": lo, "parameter_modmode": 3, "parameter_shortname": name,
                                                    "parameter_type": 0, "parameter_unitstyle": 1}},
         "showname": 0, "varname": name, "hint": hint})


def flonum(name, prect, lo, hi, init, rect, hint=""):
    """live.numbox as build_patcher.numbox_box makes it (float: parameter_type 0, unitstyle 1), presentation height 15"""
    prect = [prect[0], prect[1], prect[2], 15.0]
    add({"id": "c_" + name, "maxclass": "live.numbox", "fontname": FONT, "numinlets": 1, "numoutlets": 2, "outlettype": ["", "float"], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect,
         "saved_attribute_attributes": {"valueof": {"parameter_initial": [init], "parameter_initial_enable": 1, "parameter_linknames": 1,
                                                    "parameter_longname": name, "parameter_mmax": float(hi), "parameter_mmin": float(lo), "parameter_modmode": 0,
                                                    "parameter_shortname": name, "parameter_type": 0, "parameter_unitstyle": 1}},
         "varname": name, "hint": hint})


def menu(name, items, prect, rect, hint=""):
    """live.menu as build_patcher.menu_box makes it (parameter_enum, parameter_type 2, outlet 0 the index)"""
    add({"id": "c_" + name, "maxclass": "live.menu", "fontname": FONT, "numinlets": 1, "numoutlets": 3, "outlettype": ["", "", "float"], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect,
         "saved_attribute_attributes": {"valueof": {"parameter_enum": items, "parameter_initial": [0.0], "parameter_initial_enable": 1, "parameter_linknames": 1,
                                                    "parameter_longname": name, "parameter_mmax": float(len(items) - 1), "parameter_mmin": 0.0, "parameter_modmode": 0,
                                                    "parameter_shortname": name, "parameter_type": 2, "parameter_unitstyle": 0}},
         "varname": name, "hint": hint})


def text_button(name, off, on, prect, rect, hint=""):
    """live.text two-state button as build_patcher.text_button_box makes it"""
    add({"id": "c_" + name, "maxclass": "live.text", "fontname": FONT, "fontsize": 9.5, "numinlets": 1, "numoutlets": 2, "outlettype": ["", ""], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect, "text": off, "texton": on,
         "saved_attribute_attributes": {"valueof": {"parameter_enum": [off, on], "parameter_initial": [0.0], "parameter_initial_enable": 1, "parameter_linknames": 1,
                                                    "parameter_longname": name, "parameter_mmax": 1.0, "parameter_mmin": 0.0, "parameter_modmode": 0,
                                                    "parameter_shortname": name, "parameter_type": 1, "parameter_unitstyle": 0}},
         "varname": name, "hint": hint})


def bypass_pill(pw):
    """the library's bypass: bypass_toggle.js, 18 x 12 at (pw - 22, 5), varname bypass (build_patcher.bypass_jsui_box). 1 = bypassed (red)."""
    add({"id": "c_bypass", "maxclass": "jsui", "filename": "bypass_toggle.js", "hint": "Bypass", "numinlets": 1, "numoutlets": 1, "outlettype": [""], "presentation": 1,
         "patching_rect": [pw - 22.0, 5.0, 18.0, 12.0], "presentation_rect": [pw - 22.0, 5.0, 18.0, 12.0], "valuepopuplabel": 1, "varname": "bypass"})


def persist(name, x, y):
    """control c_<name> -> pattr -> prepend <name> -> js, and pattr -> prepend set -> control"""
    obj("pt_" + name, "pattr f_pendulum_lfo_" + name, [x, y, 150, 22], 1, 3, ["", "", ""])
    obj("p_" + name, "prepend " + name, [x, y + 30, 90, 22], 1, 1)
    obj("s_" + name, "prepend set", [x + 100, y + 30, 70, 22], 1, 1)
    ln("c_" + name, 0, "pt_" + name, 0); ln("pt_" + name, 0, "p_" + name, 0); ln("p_" + name, 0, "js", 0)
    ln("pt_" + name, 0, "s_" + name, 0); ln("s_" + name, 0, "c_" + name, 0)


# ---- presentation surface ----
add({"id": "bg", "maxclass": "panel", "angle": 270.0, "background": 1, "bgcolor": [0.0, 0.0, 0.0, 1.0], "border": 1, "bordercolor": [0.0, 0.03529411765, 0.2274509804, 1.0],
     "mode": 0, "numinlets": 1, "numoutlets": 0, "patching_rect": [600, 20, W, H], "presentation": 1, "presentation_rect": [0, 0, W, H], "proportion": 0.5})
for dot_id, y, hint in (("obj-19f", 5.0, "Takes: no vecfield or tensor"), ("obj-19g", 12.0, "Outputs: no vecfield or tensor")):
    add({"id": dot_id, "maxclass": "panel", "background": 0, "bgcolor": [0.28, 0.28, 0.28, 1.0], "border": 0, "mode": 0, "hint": hint, "numinlets": 1, "numoutlets": 0,
         "patching_rect": [600, 250 + y, 5.0, 5.0], "presentation": 1, "presentation_rect": [4.0, y, 5.0, 5.0], "rounded": 6})
add({"id": "title", "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": [600, 20, 70, 21], "text": "Pendulum", "fontname": FONT, "fontsize": 12.0,
     "presentation": 1, "presentation_rect": [10.5, 0.0, 70.0, 21.0]})
# title bar: the source menu (which value the gray texture on outlet 1 carries) and the bypass pill
com("l_source", "Source", [600, 40, 40, 16], [4, 21, 44, 16])
menu("source", ["Angle 1", "Angle 2", "Speed 1", "Speed 2"], [60, 22, 70, 15], [600, 60, 70, 20], hint=HINTS["source"])
bypass_pill(W)
# row 1: the primary dials, each with a label comment in a strip above it (as f_lfo)
for k, (nm, lab, lo, hi, init) in enumerate((("speed", "Speed", 0.0, 200.0, 100.0), ("energy", "Energy", 0.0, 1.0, 0.8), ("depth", "Depth", 0.0, 1.0, 1.0),
                                              ("offset", "Offset", 0.0, 1.0, 0.5))):
    x = 14.5 + 48 * k
    dial(nm, [x, 210, 27, 43], lo, hi, init, [600 + 60 * k, 120, 50, 60], hint=HINTS[nm])
    add({"id": "l_" + nm, "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": [600 + 60 * k, 100, 40, 16], "text": lab, "fontname": FONT, "fontsize": 9.5,
         "textcolor": LIGHT, "textjustification": 1, "presentation": 1, "presentation_rect": [x - 11.5, 194.0, 50, 16.0]})
# row 2: the secondary controls (rule 3: no number boxes on the first row)
com("l_theta1", "Theta 1", [600, 190, 40, 16], [6, 256, 44, 14]); flonum("theta1", [6, 270, 44, 16], -180.0, 180.0, TH0, [600, 210, 50, 22], hint=HINTS["theta1"])
com("l_theta2", "Theta 2", [660, 190, 40, 16], [54, 256, 44, 14]); flonum("theta2", [54, 270, 44, 16], -180.0, 180.0, TH0, [660, 210, 50, 22], hint=HINTS["theta2"])
com("l_map", "Angle map", [720, 190, 50, 16], [4, 40, 56, 16]); menu("map", ["Sin", "Wrapped"], [60, 41, 70, 15], [720, 210, 60, 20], hint=HINTS["map"])
com("l_bipolar", "Output", [800, 190, 40, 16], [4, 59, 44, 16]); text_button("bipolar", "Uni", "Bi", [60, 60, 40, 16], [800, 210, 40, 20], hint=HINTS["bipolar"])
# the display (Phase 3): the engine sends state / range / active / clear on its outlet 2; the jsui keeps a history buffer and holds no physics
add({"id": "disp", "maxclass": "jsui", "filename": "f_pendulum_lfo_display.js", "numinlets": 1, "numoutlets": 0, "patching_rect": [900, 20, 110, 118],
     "presentation": 1, "presentation_rect": [6, 80, 188, 110], "hint": "the pendulum, and the four sources over the last few seconds"})
# row 3: restart
add({"id": "l_restart", "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": [860, 250, 50, 16], "text": "Restart", "fontname": FONT, "fontsize": 9.5,
     "textcolor": LIGHT, "textjustification": 1, "presentation": 1, "presentation_rect": [3, 289, 50, 16.0]})
add({"id": "restart", "maxclass": "button", "numinlets": 1, "numoutlets": 1, "outlettype": ["bang"], "patching_rect": [860, 270, 24, 24], "presentation": 1,
     "presentation_rect": [16, 305, 24, 24], "hint": "Back to the start angles, with both speeds at 0"})

# ---- persistence: one plain pattr per setting ----
for k, nm in enumerate(("speed", "energy", "theta1", "theta2", "source", "map", "depth", "offset", "bipolar")):
    persist(nm, 20 + 190 * (k % 5), 430 + 90 * (k // 5))

# bypass: the library's way (f_lfo's note: the pill is kept by an `autopattr`, not a pattr chain of ours)
obj("p_bypass", "prepend bypass", [20, 420, 90, 22], 1, 1); ln("c_bypass", 0, "p_bypass", 0); ln("p_bypass", 0, "js", 0)
obj("autop", "autopattr", [140, 420, 60, 22], 1, 4, ["", "", "", ""], varname="f_pendulum_lfo_autopattr")

# ---- engine, outputs, tick ----
add({"id": "in0", "maxclass": "inlet", "numinlets": 0, "numoutlets": 1, "outlettype": [""], "patching_rect": [20, 20, 30, 30], "comment": "control messages"})
obj("js", "js f_pendulum_lfo.js", [20, 70, 150, 22], 1, 5, varname="eng"); ln("in0", 0, "js", 0)
obj("draw", "r draw", [200, 20, 60, 22], 0, 1); msg("tick", "tick", [200, 50, 40, 22]); ln("draw", 0, "tick", 0); ln("tick", 0, "js", 0)
msg("restm", "restart", [20, 400, 60, 22]); ln("restart", 0, "restm", 0); ln("restm", 0, "js", 0)
# the first refresh, after the load delay: range, active, the echoes (the controls' initial values already equal the engine's defaults)
obj("ld", "loadbang", [270, 20, 60, 22], 1, 1, ["bang"]); obj("dly", "delay 300", [340, 20, 60, 22], 1, 1, ["bang"]); msg("refm", "refresh", [410, 20, 60, 22])
ln("ld", 0, "dly", 0); ln("dly", 0, "refm", 0); ln("refm", 0, "js", 0)
# outputs: the matrix list first (the cell), then the outlet-0 list: `t b l` sends the list to the module outlet, then bangs the matrix
obj("cellp", "prepend setcell 0 0 val", [20, 130, 160, 22], 1, 1); ln("js", 1, "cellp", 0)
obj("mx", "jit.matrix 4 float32 1 1", [20, 195, 150, 22], 1, 2, ["jit_matrix", ""]); ln("cellp", 0, "mx", 0)
obj("tex", "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", [20, 230, 330, 22], 1, 2, ["jit_gl_texture", ""]); ln("mx", 0, "tex", 0)
obj("tr", "t b l", [200, 130, 50, 22], 1, 2, ["bang", ""]); ln("js", 0, "tr", 0); ln("tr", 0, "mx", 0)
# the gray texture (outlet 1): the `source` value as R = G = B, alpha 1, a 1x1 float32 texture like f_lfo's (js outlet 4 -> `t b f` -> setcell -> matrix -> texture)
obj("trg", "t b f", [260, 130, 50, 22], 1, 2, ["bang", "float"]); ln("js", 4, "trg", 0)
msg("setg", "setcell 0 0 val 1. $1 $1 $1", [260, 160, 170, 22]); ln("trg", 1, "setg", 0)
obj("mxg", "jit.matrix 4 float32 1 1", [260, 195, 150, 22], 1, 2, ["jit_matrix", ""]); ln("setg", 0, "mxg", 0); ln("trg", 0, "mxg", 0)
obj("texg", "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", [260, 230, 330, 22], 1, 2, ["jit_gl_texture", ""]); ln("mxg", 0, "texg", 0)
add({"id": "out0", "maxclass": "outlet", "numinlets": 1, "numoutlets": 0, "patching_rect": [20, 270, 30, 30], "comment": "texture (1x1 float32: angle 1, angle 2, speed 1, speed 2 in R G B A)"})
add({"id": "out1", "maxclass": "outlet", "numinlets": 1, "numoutlets": 0, "patching_rect": [100, 270, 30, 30], "comment": "gray texture (1x1 float32): the source menu's value in R G B, alpha 1"})
add({"id": "out2", "maxclass": "outlet", "numinlets": 1, "numoutlets": 0, "patching_rect": [180, 270, 30, 30], "comment": "list: angle 1, angle 2, speed 1, speed 2"})
ln("tex", 0, "out0", 0); ln("texg", 0, "out1", 0); ln("tr", 1, "out2", 0)
# panel echoes: js outlet 3 -> route -> the controls
obj("rt", "route theta1 theta2 energy", [300, 70, 170, 22], 1, 4, ["", "", "", ""]); ln("js", 3, "rt", 0); ln("js", 2, "disp", 0)
ln("rt", 0, "c_theta1", 0); ln("rt", 1, "c_theta2", 0); ln("rt", 2, "c_energy", 0)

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
