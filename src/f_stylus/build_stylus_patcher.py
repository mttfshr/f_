"""Builds package/patchers/f_stylus.maxpat (.specify/stable/f_stylus/tasks.md T014). Built by a script of its own (plan P-1): the
module carries both texture and audio cords, which no archetype of build_patcher.py does, so it is on
tests/build/drift_baseline.json as out_of_scope. This script is the source; a hand edit in Max is to be written back here.
The box helpers are build_patcher.py's, so the panel matches the other modules.

    picture -> routepass -> vs_inState -> ring pix (1024 x 2) -> asyncread -> v8 f_stylus.js -> buffer~, gen~, display
                                       -> show pix (the circles) -> outlet 0
    gen~ (codebox_play.gen) -> outlets 1 (left) and 2 (right)

Each copy has its own buffer~ (#0_stylus_wave); gen~ is pointed at it by a `wave <name>` message at load.

    build/py.sh src/f_stylus/build_stylus_patcher.py
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "build"))
import build_patcher as bp

OUT = ROOT / "package" / "patchers" / "f_stylus.maxpat"
PW, PH = 196, 168
VER = dict(major=9, minor=1, revision=4, architecture="x64", modernui=1)
boxes, lines = [], []


def ln(a, ao, b, bi=0): lines.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})


def obj(i, text, x, y, w, nin, nout, types=None, **kw):
    boxes.append(bp.box(i, maxclass="newobj", text=text, numinlets=nin, numoutlets=nout, outlettype=types or [""] * nout,
                        patching_rect=[float(x), float(y), float(w), 22.0], **kw))
    return i


def gen(i, text, code, x, y, w, kind, nout, types, **kw):
    """A gen object holding one codebox, with an `in 1` (the player needs one even to receive messages)."""
    inner = [{"box": dict(id="i0", maxclass="newobj", numinlets=0, numoutlets=1, outlettype=[""], patching_rect=[22.0, 20.0, 35.0, 22.0], text="in 1")},
             {"box": dict(id="cb", maxclass="codebox", code=code, fontface=0, fontname="<Monospaced>", fontsize=12.0, numinlets=1,
                          numoutlets=nout, outlettype=[""] * nout, patching_rect=[22.0, 60.0, 640.0, 460.0])}]
    inner += [{"box": dict(id=f"o{k}", maxclass="newobj", numinlets=1, numoutlets=0, patching_rect=[22.0 + 60 * k, 540.0, 40.0, 22.0], text=f"out {k + 1}")} for k in range(nout)]
    cords = [{"patchline": dict(source=["i0", 0], destination=["cb", 0])}]
    cords += [{"patchline": dict(source=["cb", k], destination=[f"o{k}", 0])} for k in range(nout)]
    sub = dict(fileversion=1, appversion=VER, classnamespace=kind, rect=[100.0, 100.0, 720.0, 620.0], boxes=inner, lines=cords)
    return obj(i, text, x, y, w, 1, len(types), types, patcher=sub, **kw)


def pix(i, attrs, stage, x, y):
    code = (HERE / f"codebox_{stage}.gen").read_text()
    return gen(i, f"jit.gl.pix vsynth @name #0_stylus_{stage}{attrs}", code, x, y, 420, "jit.gen", 1, ["jit_gl_texture", ""], varname=f"#0_stylus_{stage}")


def comment(i, text, rect, **kw):
    boxes.append(bp.box(i, maxclass="comment", text=text, fontname=bp.FONT, fontsize=bp.FONT_LABEL, textjustification=1, numinlets=1,
                        numoutlets=0, patching_rect=[900.0, rect[1], rect[2], rect[3]], presentation=1, presentation_rect=rect, **kw))


# name, label, min, max, default, hint. Dials are the things played; number boxes set how it behaves.
DIALS = [("pitch", "Pitch", 24.0, 96.0, 43.0, "The note played. As messages: note 43, or hz 98"),
         ("radius", "Radius", 0.02, 0.5, 0.2, "Size of the circle, as a share of the picture's height"),
         ("center_x", "X", 0.0, 1.0, 0.5, "Where the circle sits, left to right"),
         ("center_y", "Y", 0.0, 1.0, 0.5, "Where the circle sits, top to bottom")]
NUMS = [("width", "Width", 0.0, 1.0, 0.5, "How far the right channel's circle sits from the left's. 0 is mono"),
        ("glide", "Glide ms", 0.0, 2000.0, 0.0, "Time to slide to a new note"),
        ("level", "Level", 0.0, 1.0, 0.25, "Loudness")]
CONTROLS = DIALS + NUMS


def widgets():
    ids, params = {}, {}
    for n, (name, label, lo, hi, default, hint) in enumerate(CONTROLS):
        p = {"name": name, "type": "float", "min": lo, "max": hi, "default": default, "label": label, "hint": hint}
        dial = n < len(DIALS)
        b = (bp.dial_box if dial else bp.numbox_box)(n, p, "none")["box"]
        del b["param_connect"]                                   # these drive messages, not a pix attribute
        if dial:
            x, ctl, lbl = 26 + 48 * n, [13.5, 84.0, 27.0, 43.0], 68.0
            if name == "pitch":
                b["saved_attribute_attributes"]["valueof"]["parameter_unitstyle"] = 8          # shown as a note name
        else:
            x, ctl, lbl = 34 + 64 * (n - len(DIALS)), [20.0, 147.0, 40.0, 15.0], 131.0
        b["presentation_rect"] = [x - ctl[0], ctl[1], ctl[2], ctl[3]]
        boxes.append({"box": b})
        comment(f"lbl-{name}", label, [x - 25.0, lbl, 50.0, 18.0], varname=f"lbl_{name}")
        ids[name] = b["id"]
        params[b["id"]] = [name, name, 0]
    return ids, params


def build():
    boxes.clear(); lines.clear()
    defn = {"archetype": "processor"}
    boxes.extend([bp.panel_box(PW, PH), bp.title_box("Stylus", bp.title_x(defn)), *bp.dot_boxes(defn, 0.0)])
    boxes.extend([bp.inlet_box("picture / control"), bp.routepass_box()])
    boxes.extend(bp.instate_boxes(with_pre=False))
    ln(bp.OBJ_INLET, 0, bp.OBJ_ROUTEPASS); ln(bp.OBJ_ROUTEPASS, 0, bp.OBJ_INSTATE)

    # outlets, left to right: picture, left audio, right audio
    for k, (i, c) in enumerate(((bp.OBJ_OUTLET, "picture with the circles"), ("obj-201", "audio left (signal)"), ("obj-202", "audio right (signal)"))):
        boxes.append(bp.box(i, maxclass="outlet", comment=c, index=0, numinlets=1, numoutlets=0, patching_rect=[30.0 + 90 * k, 700.0, 30.0, 30.0]))

    # picture path and sound path
    pix("ring", " @adapt 0 @dim 1024 2 @type float32", "ring", 30, 300)
    pix("show", " @adapt 0 @dim 1280 720", "show", 470, 300)
    ln(bp.OBJ_INSTATE, 0, "show"); ln(bp.OBJ_INSTATE, 0, "ring"); ln("show", 0, bp.OBJ_OUTLET)
    obj("read", "jit.gl.asyncread vsynth @enable 1", 30, 340, 200, 1, 2, ["jit_matrix", ""])
    obj("js", "v8 f_stylus.js #0_stylus_wave", 30, 380, 200, 1, 3)
    obj("buf", "buffer~ #0_stylus_wave 100 2", 250, 420, 180, 1, 2, ["float", "bang"])
    gen("play", "gen~", (HERE / "codebox_play.gen").read_text(), 30, 460, 120, "dsp.gen", 2, ["signal", "signal"])
    ln("ring", 0, "read"); ln("read", 0, "js"); ln("js", 0, "play"); ln("js", 1, "buf"); ln("play", 0, "obj-201"); ln("play", 1, "obj-202")
    obj("own", "loadmess wave #0_stylus_wave", 170, 460, 180, 1, 1); ln("own", 0, "play")

    # the frame's size (`dim` reads 1 in a live pix): fw and fh to both passes, and the circles' picture follows it
    size = [{"name": n, "type": "internal"} for n in ("fw", "fh")]
    extra, cords = bp.build_render_dim({"width_param": "fw", "height_param": "fh", "param_stages": ["ring", "show"], "size_stages": ["show"]},
                                       {"ring": "ring", "show": "show"}, None, size,
                                       [{"id": "ring", "pix_attrs": "@adapt 0"}, {"id": "show", "pix_attrs": "@adapt 0"}])
    boxes.extend(extra); lines.extend(cords)

    # display
    boxes.append(bp.box("disp", maxclass="jsui", filename="f_stylus_display.js", varname="wave_display", numinlets=1, numoutlets=0,
                        hint="One cycle of the sound: left bright, right dim", patching_rect=[900.0, 400.0, 184.0, 44.0],
                        presentation=1, presentation_rect=[6.0, 22.0, 184.0, 44.0]))
    ln("js", 2, "disp")
    obj("dspq", "dspstate~", 600, 420, 70, 1, 4, ["int", "float", "int", "int"])
    obj("dspp", "prepend dsp", 600, 450, 80, 1, 1); ln("dspq", 0, "dspp"); ln("dspp", 0, "disp")
    obj("ld2", "loadbang", 600, 390, 60, 1, 1, ["bang"]); ln("ld2", 0, "dspq")

    # controls
    ids, params = widgets()
    names = [c[0] for c in CONTROLS]
    route = names + ["note", "hz"]
    obj(bp.OBJ_ROUTE, "route " + " ".join(route), 200, 130, 420, 1, len(route) + 1); ln(bp.OBJ_ROUTEPASS, 2, bp.OBJ_ROUTE)
    for k, n in enumerate(names):
        ln(bp.OBJ_ROUTE, k, ids[n])
    obj("ftom", "ftom 0.", 660, 130, 50, 2, 1, ["float"]); ln(bp.OBJ_ROUTE, route.index("note"), ids["pitch"])
    ln(bp.OBJ_ROUTE, route.index("hz"), "ftom"); ln("ftom", 0, ids["pitch"])
    obj("mtof", "mtof", 30, 200, 40, 1, 1); obj("p_pitch", "prepend hz", 30, 230, 70, 1, 1)
    ln(ids["pitch"], 0, "mtof"); ln("mtof", 0, "p_pitch"); ln("p_pitch", 0, "play")
    for k, (n, msg) in enumerate((("glide", "glide"), ("level", "level"))):
        obj(f"p_{n}", f"prepend {msg}", 120 + 100 * k, 230, 90, 1, 1); ln(ids[n], 0, f"p_{n}"); ln(f"p_{n}", 0, "play")
    for k, (n, param) in enumerate((("radius", "radius"), ("center_x", "center_x"), ("center_y", "center_y"), ("width", "stereo_width"))):
        obj(f"p_{n}", f"prepend param {param}", 340 + 170 * k, 230, 160, 1, 1); ln(ids[n], 0, f"p_{n}")
        ln(f"p_{n}", 0, "ring"); ln(f"p_{n}", 0, "show")

    # bypass: the picture passes, the sound fades, the script stops
    bid = bp.bypass_jsui_id(len(CONTROLS))
    boxes.append(bp.bypass_jsui_box(bid, "none", PW))
    obj("p_gate", "prepend param bypass_gate", 340, 270, 160, 1, 1); ln(bid, 0, "p_gate"); ln("p_gate", 0, "show")
    obj("p_gate2", "prepend bypass_gate", 510, 270, 130, 1, 1); ln(bid, 0, "p_gate2"); ln("p_gate2", 0, "play")
    obj("p_byp", "prepend bypass", 650, 270, 100, 1, 1); ln(bid, 0, "p_byp"); ln("p_byp", 0, "js"); ln("p_byp", 0, "disp")

    boxes.extend([bp.autopattr_box("stylus"), *bp.modulesize_boxes()])
    chain = (bp.OBJ_LOADBANG, bp.OBJ_GETATTR, bp.OBJ_THISPATCHER, bp.OBJ_ZLSLICE)
    for a, b in zip(chain, chain[1:]):
        ln(a, 0, b)
    ln(bp.OBJ_ZLSLICE, 1, bp.OBJ_PRETAM); ln(bp.OBJ_PRETAM, 0, bp.OBJ_MODULESIZE)

    have = {b["box"]["id"]: b["box"] for b in boxes}
    assert len(have) == len(boxes), "duplicate ids"
    for line in lines:
        (a, o), (b, i) = line["patchline"]["source"], line["patchline"]["destination"]
        assert o < have[a]["numoutlets"] and i < have[b]["numinlets"], line
    params.update({"parameterbanks": {"0": {"index": 0, "name": "", "parameters": ["-"] * 8, "buttons": ["-"] * 8}}, "inherited_shortname": 1})
    patcher = dict(fileversion=1, appversion=VER, classnamespace="box", rect=[100.0, 100.0, 1100.0, 800.0], openinpresentation=1,
                   boxes=boxes, lines=lines, parameters=params, autosave=0)
    return {"patcher": patcher}


if __name__ == "__main__":
    OUT.write_text(json.dumps(build(), indent="\t"), encoding="utf-8")
    print("wrote", OUT, len(boxes), "boxes", len(lines), "cords")
