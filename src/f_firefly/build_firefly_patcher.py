"""Builds package/patchers/f_firefly.maxpat (T009). A hand-built control module on the pattern of src/f_lfo/build_lfo_patcher.py
(no jit.gl.pix, so it is out_of_scope in tests/build/drift_baseline.json; this script is the source, and a hand edit in Max is to be
written back here). Spec: .specify/stable/f_firefly/spec.md.

Signal flow:  r draw -> `tick` -> js f_firefly.js -> outlet 0 jit_matrix -> jit.gl.texture vsynth (8 x 1 float32) -> outlet 0
                                                  -> outlets 1 to 8 bangs -> outlets 1 to 8;  outlet 9 count -> outlet 9;  outlet 10 clock numbers -> outlet 10
                                                  -> outlet 11 -> jsui f_firefly_display.js
Panel: Rate, Coupling, Balance dials (ridden), Spread number box (set), Scatter and Nudge buttons, the ring, the bypass pill, a Clocks menu (8, 12, 16) in the title bar.

    python3 src/f_firefly/build_firefly_patcher.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "build"))
from skin import apply_skin  # noqa: E402  (one look for toggles and buttons)

OUT = Path(__file__).resolve().parents[2] / "package" / "patchers" / "f_firefly.maxpat"
boxes, lines = [], []


FONT = "Ableton Sans Light"
LIGHT = [0.8, 0.8, 0.8, 1.0]
W, H = 254, 114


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
    add({"id": "c_" + name, "maxclass": "live.dial", "fontname": FONT, "numinlets": 1, "numoutlets": 2, "outlettype": ["", "float"], "parameter_enable": 1,
         "patching_rect": rect, "presentation": 1, "presentation_rect": prect,
         "saved_attribute_attributes": {"valueof": {"parameter_initial": [init], "parameter_initial_enable": 1, "parameter_linknames": 1, "parameter_longname": name,
                                                    "parameter_mmax": hi, "parameter_mmin": lo, "parameter_modmode": 3, "parameter_shortname": name,
                                                    "parameter_type": 0, "parameter_unitstyle": 1}},
         "showname": showname, "varname": name})


def bypass_pill(pw):
    """the library's bypass: bypass_toggle.js, 18 x 12 at (pw - 22, 5), varname bypass (build_patcher.bypass_jsui_box). 1 = bypassed (red)."""
    add({"id": "c_bypass", "maxclass": "jsui", "filename": "bypass_toggle.js", "hint": "Bypass", "numinlets": 1, "numoutlets": 1, "outlettype": [""], "presentation": 1,
         "patching_rect": [pw - 22.0, 5.0, 18.0, 12.0], "presentation_rect": [pw - 22.0, 5.0, 18.0, 12.0], "valuepopuplabel": 1, "varname": "bypass"})


def persist(name, x, y, setmsg="set"):
    """control c_<name> -> pattr -> prepend <name> -> js, and pattr -> prepend set -> control"""
    obj("pt_" + name, "pattr f_firefly_" + name, [x, y, 110, 22], 1, 3, ["", "", ""])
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
add({"id": "title", "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": [600, 20, 60, 21], "text": "Firefly", "fontname": FONT, "fontsize": 12.0,
     "presentation": 1, "presentation_rect": [10.5, 0.0, 70.0, 21.0]})
bypass_pill(W)
add({"id": "disp", "maxclass": "jsui", "filename": "f_firefly_display.js", "numinlets": 1, "numoutlets": 0, "patching_rect": [900, 20, 84, 84],
     "presentation": 1, "presentation_rect": [164, 22, 84, 84], "hint": "the clocks: neighbors in the ring pull each other"})

HINTS = {"rate": "average speed of a clock, Hz", "coupling": "how hard a firing pulls its two neighbors", "balance": "how hard a firing pushes the other five, as a share of the pull; 0 lets them lock",
         "spread": "how different the clocks' speeds are"}
for k, (nm, lo, hi, init, x) in enumerate((("rate", 0.05, 4.0, 1.0, 8), ("coupling", 0.0, 0.38, 0.3, 58), ("balance", 0.0, 1.25, 1.0, 108))):
    dial(nm, [x, 38, 46, 46], lo, hi, init, [600 + 60 * k, 120, 50, 60], showname=0)
    boxes[-1]["box"]["hint"] = HINTS[nm]
    add({"id": "l_" + nm, "maxclass": "comment", "numinlets": 1, "numoutlets": 0, "patching_rect": [600 + 60 * k, 100, 50, 16], "text": nm.capitalize(), "fontname": FONT, "fontsize": 9.5,
         "textcolor": LIGHT, "textjustification": 1, "presentation": 1, "presentation_rect": [x - 2, 21.0, 50, 16.0]})

com("l_spread", "Spread", [600, 190, 40, 16], [8, 85, 44, 14])
add({"id": "c_spread", "maxclass": "live.numbox", "fontname": FONT, "numinlets": 1, "numoutlets": 2, "outlettype": ["", "float"], "parameter_enable": 1,
     "patching_rect": [600, 210, 50, 22], "presentation": 1, "presentation_rect": [8, 100, 44, 15], "hint": HINTS["spread"], "varname": "spread",
     "saved_attribute_attributes": {"valueof": {"parameter_initial": [0.5], "parameter_initial_enable": 1, "parameter_linknames": 1, "parameter_longname": "spread",
                                                "parameter_mmax": 1.0, "parameter_mmin": 0.0, "parameter_modmode": 0, "parameter_shortname": "spread",
                                                "parameter_type": 0, "parameter_unitstyle": 1}}})
for k, (nm, x, hint) in enumerate((("scatter", 58, "throw every clock to a random place in its cycle"), ("nudge", 108, "pull every clock closer to firing; use on a beat"))):
    add({"id": "b_" + nm, "maxclass": "textbutton", "text": nm, "mode": 0, "numinlets": 1, "numoutlets": 3, "outlettype": ["", "", "int"], "patching_rect": [680 + 60 * k, 210, 50, 22],
         "presentation": 1, "presentation_rect": [x, 99, 46, 16], "fontname": FONT, "fontsize": 9.0, "hint": hint})
    msg("m_" + nm, nm, [680 + 60 * k, 240, 50, 22]); ln("b_" + nm, 0, "m_" + nm, 0); ln("m_" + nm, 0, "js", 0)

add({"id": "c_clockmenu", "maxclass": "live.menu", "fontname": FONT, "numinlets": 1, "numoutlets": 3, "outlettype": ["", "", "float"], "parameter_enable": 1,
     "patching_rect": [820, 210, 60, 20], "presentation": 1, "presentation_rect": [108, 2, 46, 15], "hint": "how many clocks", "varname": "clockmenu",
     "saved_attribute_attributes": {"valueof": {"parameter_enum": ["8", "12", "16"], "parameter_initial": [0.0], "parameter_initial_enable": 1, "parameter_linknames": 1,
                                                "parameter_longname": "clockmenu", "parameter_mmax": 2.0, "parameter_mmin": 0.0, "parameter_modmode": 0,
                                                "parameter_shortname": "clockmenu", "parameter_type": 2, "parameter_unitstyle": 0}}})
com("l_clocks", "Clocks", [760, 190, 40, 16], [66, 2, 42, 15])

# ---- persistence ----
for k, nm in enumerate(("rate", "coupling", "balance", "spread", "clockmenu")):
    persist(nm, 20 + 190 * k, 420)
obj("p_bypass", "prepend bypass", [20, 500, 90, 22], 1, 1); ln("c_bypass", 0, "p_bypass", 0); ln("p_bypass", 0, "js", 0)
obj("autop", "autopattr", [140, 500, 60, 22], 1, 4, ["", "", "", ""], varname="f_firefly_autopattr")

# ---- engine, outputs, tick ----
add({"id": "in0", "maxclass": "inlet", "numinlets": 0, "numoutlets": 1, "outlettype": [""], "patching_rect": [20, 20, 30, 30], "comment": "messages: clocks rate spread coupling balance scatter nudge bypass"})
obj("js", "js f_firefly.js", [20, 70, 615, 22], 1, 12, varname="eng"); ln("in0", 0, "js", 0); ln("js", 11, "disp", 0)
obj("draw", "r draw", [200, 20, 60, 22], 0, 1); msg("tick", "tick", [270, 20, 40, 22]); ln("draw", 0, "tick", 0); ln("tick", 0, "js", 0)
obj("ld", "loadbang", [340, 20, 60, 22], 1, 1, ["bang"]); obj("dly", "delay 300", [410, 20, 60, 22], 1, 1, ["bang"]); ln("ld", 0, "dly", 0)
msg("refm", "refresh", [480, 20, 60, 22]); ln("dly", 0, "refm", 0); ln("refm", 0, "js", 0)
obj("tex", "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", [20, 120, 330, 22], 1, 2, ["jit_gl_texture", ""]); ln("js", 0, "tex", 0)
add({"id": "out0", "maxclass": "outlet", "numinlets": 1, "numoutlets": 0, "patching_rect": [20, 160, 30, 30], "comment": "texture, one texel per clock, float32: red how full, green flash"})
ln("tex", 0, "out0", 0)
for i in range(1, 11):
    add({"id": "out%d" % i, "maxclass": "outlet", "numinlets": 1, "numoutlets": 0, "patching_rect": [40 + 55 * i, 160, 30, 30],
         "comment": "bang: clock %d" % i if i < 9 else ("int: how many clocks fired on this frame" if i == 9 else "int: the number of each clock that fired")})
    ln("js", i, "out%d" % i, 0)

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
