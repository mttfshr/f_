"""Builds package/patchers/f_brush.maxpat: a source of brush pictures for f_tf_hatch's second inlet. A menu (built-in
shapes, Browse..., Folder...), a drop area and Invert, in the manner of Vsynth's movie source. The menu logic is
package/javascript/f_brush.js; the pictures come from make_brushes.py. Not expressible in definition.py (menu, drop
area, script), so this script is the source and build/drift.py checks it through build().

    build/py.sh src/f_brush/build_brush_patcher.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "build"))
from skin import apply_skin  # noqa: E402  (one look for toggles and buttons)

OUT = Path(__file__).resolve().parents[2] / "package" / "patchers" / "f_brush.maxpat"
FONT = "Ableton Sans Light"
LIGHT = [0.8, 0.8, 0.8, 1.0]
W, H = 150, 104
CODE = "Param invert(0);\nv = dot(sample(in1, norm), vec(0.299, 0.587, 0.114, 0.0));\nv = mix(v, 1.0 - v, invert) * sample(in1, norm).w;\nout1 = vec(v, v, v, 1.0);\n"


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
        add(i, "newobj", [x, y, w or max(40, 6.5 * len(text)), 22], nin, nout, types, text=text, **kw)

    def ln(a, ao, b, bi):
        lines.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})

    # ---- panel ----
    add("bg", "panel", [500, 20, W, H], 1, 0, pres=[0, 0, W, H], angle=270.0, background=1, bgcolor=[0.0, 0.0, 0.0, 1.0], border=1,
        bordercolor=[0.0, 0.03529411765, 0.2274509804, 1.0], mode=0, proportion=0.5)
    for dot_id, y, hint in (("obj-19f", 5.0, "Takes: no vecfield or tensor"), ("obj-19g", 12.0, "Outputs: no vecfield or tensor")):
        add(dot_id, "panel", [500, 250 + y, 5.0, 5.0], 1, 0, pres=[4.0, y, 5.0, 5.0], background=0, bgcolor=[0.28, 0.28, 0.28, 1.0], border=0, mode=0, hint=hint, rounded=6)
    add("title", "comment", [500, 140, 100, 21], 1, 0, pres=[10.5, 0.0, 92.0, 21.0], text="Brush", fontname=FONT, fontsize=12.0, textcolor=LIGHT)
    add("menu", "umenu", [20, 150, 130, 20], 1, 3, ["int", "", ""], pres=[8.0, 25.0, 134.0, 20.0], items=[], fontname=FONT, fontsize=10.0,
        hint="built-in brushes, your own picture, or a folder of them")
    # earlier in the list is nearer the front
    add("droptext", "comment", [500, 215, 134, 18], 1, 0, pres=[8.0, 57.0, 134.0, 17.0], text="drop a picture or folder", textjustification=1,
        fontname=FONT, fontsize=9.0, textcolor=LIGHT)
    add("drop", "dropfile", [500, 240, 134, 30], 1, 2, ["", ""], pres=[8.0, 50.0, 134.0, 30.0])
    add("dropbg", "panel", [500, 180, 134, 30], 1, 0, pres=[8.0, 50.0, 134.0, 30.0], bgcolor=[0.08, 0.08, 0.08, 1.0], border=1, bordercolor=[0.3, 0.3, 0.3, 1.0], mode=0)
    add("inv", "live.text", [500, 300, 46, 16], 1, 2, ["", ""], pres=[8.0, 84.0, 46.0, 15.0], parameter_enable=1, varname="invert", text="Invert", texton="Invert",
        hint="for black drawings on white", saved_attribute_attributes={"valueof": {"parameter_enum": ["off", "on"], "parameter_initial": [0],
        "parameter_initial_enable": 1, "parameter_longname": "invert", "parameter_mmax": 1, "parameter_modmode": 0, "parameter_shortname": "invert", "parameter_type": 2}})

    # ---- plumbing ----
    add("in0", "inlet", [20, 20, 30, 30], 0, 1, comment="control: brush <n>, path <file or folder>, invert <0/1>")
    obj("rt", "route brush path invert", 20, 60, 4, 4)
    obj("pb", "prepend brush", 20, 90, 1, 1)
    obj("pp", "prepend path", 130, 90, 1, 1)
    obj("js", "js f_brush.js", 130, 220, 1, 4, varname="brushes")
    obj("lb", "loadbang", 300, 60, 1, 1, ["bang"])
    obj("dl", "deferlow", 300, 90, 1, 1)
    add("init", "message", [300, 120, 40, 22], 2, 1, text="init")
    obj("pc", "prepend choose", 20, 180, 1, 1)
    obj("pt", "pattr brush_path", 300, 260, 1, 3, ["", "", ""], varname="brush_path")
    obj("pp2", "prepend path", 300, 290, 1, 1)
    obj("ap", "autopattr", 420, 260, 1, 4, ["", "", "", ""], varname="brush_autopattr")
    obj("sel", "select 0 1", 300, 320, 1, 3, ["bang", "bang", ""])
    obj("od", "opendialog", 300, 350, 1, 2, ["", "bang"])
    obj("of", "opendialog fold", 420, 350, 1, 2, ["", "bang"])
    obj("mx", "jit.matrix #0_brush_m 4 char 256 256", 130, 260, 1, 2, ["jit_matrix", ""], w=220)
    obj("draw", "r draw", 20, 260, 0, 1)
    obj("tb", "t b", 20, 290, 1, 1, ["bang"])
    obj("piv", "prepend param invert", 200, 320, 1, 1)
    gbox = lambda i, m, rect, nin, nout, **kw: {"box": dict({"id": i, "maxclass": m, "numinlets": nin, "numoutlets": nout, "patching_rect": rect, "outlettype": [""] * nout}, **kw)}
    gen = {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1}, "classnamespace": "jit.gen",
           "rect": [100.0, 100.0, 600.0, 450.0],
           "boxes": [gbox("g-in", "newobj", [20, 20, 30, 22], 0, 1, text="in 1"), gbox("g-code", "codebox", [20, 60, 520, 200], 1, 1, code=CODE),
                     gbox("g-out", "newobj", [20, 280, 40, 22], 1, 0, text="out 1")],
           "lines": [{"patchline": {"source": ["g-in", 0], "destination": ["g-code", 0]}}, {"patchline": {"source": ["g-code", 0], "destination": ["g-out", 0]}}]}
    add("pix", "newobj", [130, 390, 360, 22], 1, 2, ["jit_gl_texture", ""], text="jit.gl.pix vsynth @name #0_brush_pix @adapt 0 @dim 256 256", patcher=gen)
    add("out0", "outlet", [130, 440, 30, 30], 1, 0, comment="brush texture (to Hatch's second inlet)")

    ln("in0", 0, "rt", 0); ln("rt", 0, "pb", 0); ln("rt", 1, "pp", 0); ln("rt", 2, "inv", 0)
    ln("pb", 0, "js", 0); ln("pp", 0, "js", 0)
    ln("lb", 0, "dl", 0); ln("dl", 0, "init", 0); ln("init", 0, "js", 0)
    ln("menu", 0, "pc", 0); ln("pc", 0, "js", 0)
    ln("drop", 0, "pp", 0); ln("od", 0, "pp", 0); ln("of", 0, "pp", 0)
    ln("js", 0, "menu", 0); ln("js", 1, "mx", 0); ln("js", 2, "pt", 0); ln("js", 3, "sel", 0)
    ln("pt", 0, "pp2", 0); ln("pp2", 0, "js", 0)
    ln("sel", 0, "od", 0); ln("sel", 1, "of", 0)
    ln("draw", 0, "tb", 0); ln("tb", 0, "mx", 0)
    ln("mx", 0, "pix", 0); ln("inv", 0, "piv", 0); ln("piv", 0, "pix", 0)
    ln("pix", 0, "out0", 0)

    apply_skin(boxes)
    ids = [b["box"]["id"] for b in boxes]
    assert len(ids) == len(set(ids)), "duplicate ids"
    for l in lines:
        for e in (l["patchline"]["source"][0], l["patchline"]["destination"][0]):
            assert e in ids, e
    return {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1},
                        "classnamespace": "box", "rect": [100.0, 100.0, 700.0, 520.0], "openinpresentation": 1, "boxes": boxes, "lines": lines,
                        "parameters": {"inv": ["invert", "invert", 0], "inherited_shortname": 1}, "autosave": 0}}


if __name__ == "__main__":
    OUT.write_text(json.dumps(build(), indent="\t", ensure_ascii=False), encoding="utf-8")
    print("wrote", OUT)
