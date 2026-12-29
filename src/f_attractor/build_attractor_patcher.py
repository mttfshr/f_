"""Builds package/patchers/f_attractor.maxpat (tasks.md T017; plan P-1): one gen~ circuit, heard at outlets 1 and 2 and drawn at outlet 0. It has both audio and
texture cables, which definition.py cannot express, so this script is the source and build/drift.py checks it through build(). A hand edit in Max is written back here.

    build/py.sh src/f_attractor/build_attractor_patcher.py

Frame order, from r draw (`t b b` fires right to left): jit.catch~ hands the script the samples since the last frame, then the script draws them.
The script: package/javascript/f_attractor.js. The wiring was first run in tests/modules/attractor/record/ (T016).
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "build"))
import build_patcher as bp  # noqa: E402

OUT = ROOT / "package" / "patchers" / "f_attractor.maxpat"
VER = {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1}
W, H = 156, 182

# name, label, kind, min, max, default, (x, y) in the panel, more. Menus on top, then the dials (primaries), then the number boxes (rules 1 to 3).
CONTROLS = [
    ("circuit", None, "menu", 0, 2, 0, (48, 22), {"options": ["Chua", "Duffing", "Lorenz"], "hint": "which circuit"}),
    ("gray", None, "menu", 0, 1, 0, (48, 41), {"options": ["Warm", "Gray"], "hint": "color of the figure; gray for coloring downstream"}),
    ("hz", "Pitch", "dial", 40, 1000, 220, (14, 78), {"exponent": 2.5, "hint": "Hz; messages: hz, note"}),
    ("chaos", "Chaos", "dial", 0, 1, 0.15, (64, 78), {"hint": "steady tone, doubled, chaos"}),
    ("bright", "Bright", "dial", 0, 1, 0, (114, 78), {"hint": "adds overtones"}),
    ("fade", "Fade", "numbox", 0.25, 4, 1, (4, 138), {"exponent": 2, "hint": "how long old light stays"}),
    ("size", "Size", "numbox", 0.2, 2, 1, (42, 138), {"hint": "size of the figure"}),
    ("push", "Push", "numbox", 0, 1, 0, (80, 138), {"hint": "how hard the picture at inlet 1 pushes the circuit"}),
    ("level", "Level", "numbox", 0, 1, 0.25, (118, 138), {"hint": "loudness of outlets 1 and 2"}),
]


def code(name):
    return (HERE / name).read_text()


def build():
    boxes, lines = [], []

    def add(i, maxclass, rect, nin, nout, types=None, pres=None, **kw):
        b = {"id": i, "maxclass": maxclass, "numinlets": nin, "numoutlets": nout, "patching_rect": rect}
        if nout:
            b["outlettype"] = types or [""] * nout
        if pres:
            b.update(presentation=1, presentation_rect=pres)
        b.update(kw)
        boxes.append({"box": b})

    def obj(i, text, x, y, nin, nout, types=None, w=None, **kw):
        add(i, "newobj", [x, y, w or max(40, int(6.5 * len(text))), 22], nin, nout, types, text=text, **kw)

    def ln(a, ao, b, bi=0):
        lines.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})

    def gen(i, text, source, ni, no, x, y, w, kind):
        inner = [{"box": {"id": "g-in%d" % k, "maxclass": "newobj", "numinlets": 0, "numoutlets": 1, "outlettype": [""], "patching_rect": [22 + 60 * k, 20, 35, 22], "text": "in %d" % (k + 1)}} for k in range(ni)]
        inner.append({"box": {"id": "g-code", "maxclass": "codebox", "code": source, "fontname": "<Monospaced>", "fontsize": 12.0, "numinlets": ni, "numoutlets": no,
                              "outlettype": [""] * no, "patching_rect": [22, 60, 640, 460]}})
        inner += [{"box": {"id": "g-out%d" % k, "maxclass": "newobj", "numinlets": 1, "numoutlets": 0, "patching_rect": [22 + 60 * k, 540, 40, 22], "text": "out %d" % (k + 1)}} for k in range(no)]
        cords = [{"patchline": {"source": ["g-in%d" % k, 0], "destination": ["g-code", k]}} for k in range(ni)]
        cords += [{"patchline": {"source": ["g-code", k], "destination": ["g-out%d" % k, 0]}} for k in range(no)]
        sub = {"fileversion": 1, "appversion": VER, "classnamespace": kind, "rect": [100, 100, 720, 620], "boxes": inner, "lines": cords}
        audio = kind == "dsp.gen"
        obj(i, text, x, y, ni, no if audio else 2, ["signal"] * no if audio else ["jit_gl_texture", ""], w=w, patcher=sub)

    def pix(i, name, source, ni, x, y, dim="640 640"):
        gen(i, "jit.gl.pix vsynth @name #0_attractor_%s @adapt 0 @dim %s @type float32" % (name, dim), code(source), ni, 1, x, y, 430, "jit.gen")

    # ---- panel ----
    defn = {"archetype": "source", "mod_inlets": [{"name": "picture"}], "outlets": [{}]}
    boxes.append(bp.panel_box(W, H))
    boxes.extend(bp.dot_boxes(defn, 0.0))
    boxes.append(bp.title_box("Attractor", bp.title_x(defn)))
    boxes.append(bp.bypass_jsui_box("bypass", "", W))
    for n, (name, label, kind, lo, hi, default, (x, y), more) in enumerate(CONTROLS):
        p = dict({"name": name, "type": "float", "min": lo, "max": hi, "default": default}, **more)
        if label:
            p["label"] = label
        make = {"menu": bp.menu_box, "dial": bp.dial_box, "numbox": bp.numbox_box}[kind]
        b = make(n, p, "none")
        box = b["box"]
        del box["param_connect"]                       # the controls feed the script, not a pix
        size = {"menu": [100, 15], "dial": [27, 43], "numbox": [34, 15]}[kind]
        box["presentation_rect"] = [x, y, *size]
        if kind == "numbox" and "exponent" in p:
            box["saved_attribute_attributes"]["valueof"]["parameter_exponent"] = float(p["exponent"])
        box["id"] = "c_" + name
        boxes.append(b)
        if label:
            wide, up = (50, 18) if kind == "dial" else (40, 16)     # the number boxes' labels stay inside the panel
            add("l_" + name, "comment", [700 + 50 * n, 20, wide, 18], 1, 0, pres=[x + size[0] / 2 - wide / 2, y - up, wide, 18], text=label,
                fontname=bp.FONT, fontsize=bp.FONT_LABEL, textjustification=1)
    for i, text, y in (("l_circuit", "Circuit", 21), ("l_gray", "Color", 40)):      # menu rows: the label left of the menu
        add(i, "comment", [700, 90 + y, 44, 18], 1, 0, pres=[4, y, 44, 18], text=text, fontname=bp.FONT, fontsize=bp.FONT_LABEL)
    add("note", "comment", [700, 60, 150, 18], 1, 0, pres=[3, 162, 150, 18], text="", fontname=bp.FONT, fontsize=bp.FONT_LABEL, textjustification=1,
        textcolor=[0.9, 0.55, 0.2, 1.0])

    # ---- controls ----
    add("in0", "inlet", [20, 20, 30, 30], 0, 1, comment="control: circuit, chaos, hz, note, bright, fade, size, push, level, gray, bypass")
    add("in1", "inlet", [700, 300, 30, 30], 0, 1, comment="picture that pushes the circuit (optional)")
    keys = ["circuit", "chaos", "hz", "note", "bright", "fade", "size", "push", "level", "gray", "bypass"]
    obj("route", "route " + " ".join(keys), 20, 60, len(keys) + 1, len(keys) + 1, w=560)
    ln("in0", 0, "route")
    obj("mtof", "mtof", 250, 90, 1, 1)
    for k, key in enumerate(keys):
        if key == "note":
            ln("route", k, "mtof")
            ln("mtof", 0, "c_hz")
        else:
            ln("route", k, "bypass" if key == "bypass" else "c_" + key)
    obj("js", "v8 f_attractor.js #0", 220, 360, 1, 5)
    for k, name in enumerate([c[0] for c in CONTROLS] + ["bypass"]):
        src = "bypass" if name == "bypass" else "c_" + name
        obj("p_" + name, "prepend " + name, 20 + 100 * (k % 5), 130 + 30 * (k // 5), 1, 1)
        ln(src, 0, "p_" + name)
        ln("p_" + name, 0, "js")
    # once loaded, each control says its value (the first frame comes after)
    obj("lb", "loadbang", 620, 100, 1, 1, ["bang"])
    obj("dl", "deferlow", 620, 130, 1, 1, ["bang"])
    ln("lb", 0, "dl")
    for name in [c[0] for c in CONTROLS]:
        ln("dl", 0, "c_" + name)
    obj("ap", "autopattr", 620, 160, 1, 4, ["", "", "", ""], varname="attractor_autopattr")

    # ---- audio ----
    for i, (name, chans) in enumerate((("tab", 5), ("st", 5), ("pic", 1))):
        obj("buf_" + name, "buffer~ #0_att_%s 100 %d" % (name, chans), 420 + 180 * i, 330, 1, 2, ["float", "bang"], w=170)
    gen("circ", "gen~", code("codebox_circuit.gen"), 1, 5, 220, 400, 250, "dsp.gen")
    ln("js", 2, "circ")
    add("outl", "outlet", [520, 440, 30, 30], 1, 0, comment="left audio")
    add("outr", "outlet", [580, 440, 30, 30], 1, 0, comment="right audio")
    obj("draw", "r draw", 20, 300, 0, 1)
    obj("order", "t b b", 20, 330, 1, 2, ["bang", "bang"])
    obj("catch", "jit.catch~ 2 @mode 0", 220, 440, 2, 2, ["jit_matrix", ""], w=130)
    obj("pa", "prepend aud", 220, 470, 1, 1)
    ln("draw", 0, "order")
    ln("circ", 2, "catch")
    ln("circ", 3, "catch", 1)
    ln("order", 1, "catch")
    ln("catch", 0, "pa")
    ln("pa", 0, "js")
    ln("order", 0, "js")
    # the audio rate, and the panel's note while audio is off (nothing runs without it: the circuit lives in the audio)
    obj("lb2", "loadbang", 860, 300, 1, 1, ["bang"])
    obj("dsp", "dspstate~", 860, 330, 1, 4, ["int", "float", "int", "int"])
    obj("psr", "prepend sr", 960, 360, 1, 1)
    obj("sel", "select 0 1", 860, 360, 1, 3, ["bang", "bang", ""])
    add("off", "message", [860, 390, 100, 22], 2, 1, text="set audio is off")
    add("on", "message", [970, 390, 40, 22], 2, 1, text="set")
    ln("lb2", 0, "dsp")
    ln("dsp", 1, "psr")
    ln("psr", 0, "js")
    ln("dsp", 0, "sel")
    ln("sel", 0, "off")
    ln("sel", 1, "on")
    ln("off", 0, "note")
    ln("on", 0, "note")

    # ---- picture ----
    mesh = ("jit.gl.mesh #0_attractor_node @smooth_shading 1 @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @cull_face 0"
            " @transform_reset 2 @depth_enable 0 @blend_enable 1 @blend_mode 1 1")
    obj("mesh", mesh, 20, 520, 9, 2, w=900)
    ln("js", 1, "mesh", 3)
    ln("js", 0, "mesh")
    obj("node", "jit.gl.node vsynth @name #0_attractor_node @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0", 20, 550, 1, 3, ["jit_gl_texture", "", ""], w=600)
    pix("fade", "fade", "codebox_fade.gen", 2, 20, 580)
    pix("hold", "hold", "codebox_hold.gen", 1, 480, 580)
    pix("look", "look", "codebox_look.gen", 1, 20, 610)
    add("out0", "outlet", [20, 650, 30, 30], 1, 0, comment="texture out")
    ln("node", 0, "fade")
    ln("fade", 0, "hold")
    ln("hold", 0, "fade", 1)
    ln("fade", 0, "look")
    ln("look", 0, "out0")
    ln("js", 3, "fade")
    ln("js", 4, "look")
    ln("circ", 0, "outl")
    ln("circ", 1, "outr")

    # the render size: r dim already sends the whole message, `dim W H`
    obj("rdim", "r dim", 960, 500, 0, 1)
    obj("lb3", "loadbang", 1060, 500, 1, 1, ["bang"])
    add("d0", "message", [1060, 530, 80, 22], 2, 1, text="dim 640 640")
    ln("lb3", 0, "d0")
    for target in ("js", "node", "fade", "hold", "look"):
        ln("rdim", 0, target)
        ln("d0", 0, target)

    # the picture at inlet 1, small, for the push
    obj("inst", "vs_inState", 700, 340, 1, 2, ["", ""])
    pix("pic", "pic", "codebox_pic.gen", 1, 700, 370, "128 72")
    obj("rd", "jit.gl.asyncread vsynth @enable 1", 700, 400, 1, 2, ["jit_matrix", ""], w=220)
    obj("pp", "prepend pic", 700, 430, 1, 1)
    ln("in1", 0, "inst")
    ln("inst", 0, "pic")
    ln("pic", 0, "rd")
    ln("rd", 0, "pp")
    ln("pp", 0, "js")

    boxes.extend(bp.modulesize_boxes())
    for a, ao, b in ((bp.OBJ_LOADBANG, 0, bp.OBJ_GETATTR), (bp.OBJ_GETATTR, 0, bp.OBJ_THISPATCHER), (bp.OBJ_THISPATCHER, 0, bp.OBJ_ZLSLICE),
                     (bp.OBJ_ZLSLICE, 1, bp.OBJ_PRETAM), (bp.OBJ_PRETAM, 0, bp.OBJ_MODULESIZE)):
        ln(a, ao, b)

    ids = {b["box"]["id"]: b["box"] for b in boxes}
    assert len(ids) == len(boxes), "duplicate ids"
    for l in lines:
        (a, ao), (b, bi) = l["patchline"]["source"], l["patchline"]["destination"]
        assert ao < ids[a]["numoutlets"] and bi < ids[b]["numinlets"], l
    parameters = {"c_" + c[0]: [c[0], c[0], 0] for c in CONTROLS}
    parameters["inherited_shortname"] = 1
    return {"patcher": {"fileversion": 1, "appversion": VER, "classnamespace": "box", "rect": [80.0, 80.0, 1200.0, 720.0], "openinpresentation": 1,
                        "boxes": boxes, "lines": lines, "parameters": parameters, "autosave": 0}}


if __name__ == "__main__":
    OUT.write_text(json.dumps(build(), indent="\t", ensure_ascii=False), encoding="utf-8")
    print("wrote", OUT)
