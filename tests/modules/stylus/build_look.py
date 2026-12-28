"""build_look.py -- writes scratch/stylus/stylus_look.maxpat, the patch Matt plays for tasks.md T016 and T017: f_ks or f_cgl
into two copies of f_stylus.  f_stylus's patcher and scripts are copied beside it, because Max loads the f_ package from the
main checkout, which does not have the module until this branch is merged.

    python3 tests/modules/stylus/build_look.py
"""
import json
import os
import shutil

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
OUT = os.path.join(ROOT, "scratch/stylus")
VER = dict(major=9, minor=1, revision=4, architecture="x64", modernui=1)
B, L = [], []


def box(i, cls, x, y, w, h, ni, no, **k):
    b = dict(id=i, maxclass=cls, numinlets=ni, numoutlets=no, patching_rect=[float(x), float(y), float(w), float(h)], **k)
    if no: b.setdefault("outlettype", [""] * no)
    B.append({"box": b})


def obj(i, text, x, y, w, ni, no, **k): box(i, "newobj", x, y, w, 22, ni, no, text=text, **k)
def msg(i, text, x, y, w): box(i, "message", x, y, w, 22, 2, 1, text=text)
def note(i, text, x, y, w, h=20): box(i, "comment", x, y, w, h, 1, 0, text=text)
def panel(i, name, x, y, w, h, ni, no): box(i, "bpatcher", x, y, w, h, ni, no, name=name, viewvisibility=1, bgmode=1, border=0, enablehscroll=0, enablevscroll=0, offset=[0.0, 0.0])
def c(a, o, b, i=0): L.append({"patchline": {"source": [a, o], "destination": [b, i]}})


def build():
    os.makedirs(OUT, exist_ok=True)
    for f in ("package/patchers/f_stylus.maxpat", "package/javascript/f_stylus.js", "package/javascript/f_stylus_display.js"):
        shutil.copy(os.path.join(ROOT, f), OUT)

    note("n1", "1. Turn the render module ON.  2. Click the speaker for audio.  3. Raise Volume slowly.", 30, 10, 640)
    panel("rnd", "vs_render.maxpat", 700, 40, 95, 147, 1, 1)

    note("n2", "4. Picture: f_ks, then f_cgl.", 30, 40, 250)
    panel("ks", "f_ks.maxpat", 30, 65, 190, 88, 1, 1)
    panel("cgl", "f_cgl.maxpat", 250, 65, 193, 143, 1, 2)
    msg("s1", "1", 480, 65, 30); note("n3", "f_ks", 515, 66, 40)
    msg("s2", "2", 480, 95, 30); note("n4", "f_cgl", 515, 96, 40)
    obj("sw", "switch 2 1", 30, 235, 80, 3, 1); c("s1", 0, "sw"); c("s2", 0, "sw"); c("ks", 0, "sw", 1); c("cgl", 0, "sw", 2)

    note("n5", "7. Untick to freeze the picture: the tone should hold.", 160, 235, 330)
    box("tg", "toggle", 130, 233, 24, 24, 1, 1, outlettype=["int"])
    obj("gate", "gate 1 1", 30, 270, 60, 2, 1); c("tg", 0, "gate"); c("sw", 0, "gate", 1)

    note("n6", "5. Play notes. 6. Then move and resize the circle on the panel (X, Y, Radius, Width).", 30, 300, 520)
    for k, (name, n) in enumerate((("G1", 31), ("G2", 43), ("C3", 48), ("G3", 55), ("C5", 72))):
        msg(f"m{k}", f"note {n}", 30 + 70 * k, 325, 60); c(f"m{k}", 0, "st1")
    panel("st1", "f_stylus.maxpat", 30, 360, 196, 168, 1, 3)
    note("n7", "8. A chord: give the second copy another note and raise its Level.", 260, 340, 420)
    msg("c2", "note 50", 260, 362, 60); c("c2", 0, "st2")
    msg("l0", "level 0", 330, 362, 55); c("l0", 0, "st2")
    msg("l2", "level 0.25", 395, 362, 70); c("l2", 0, "st2")
    panel("st2", "f_stylus.maxpat", 260, 395, 196, 168, 1, 3)
    c("gate", 0, "st1"); c("gate", 0, "st2")

    panel("prev", "vs_preview.maxpat", 490, 360, 236, 249, 1, 1); c("st1", 0, "prev")

    # both copies into one master volume, clipped, so a mistake cannot be painfully loud
    note("n8", "Volume (starts low)", 30, 600, 140)
    box("vol", "slider", 30, 625, 200, 22, 1, 1, orientation=1, size=128.0)
    obj("lm", "loadmess 40", 250, 600, 80, 1, 1); c("lm", 0, "vol")
    obj("ex", "expr ($f1/127.)*($f1/127.)", 250, 625, 170, 1, 1); c("vol", 0, "ex")
    obj("pk", "pack 0. 30", 430, 625, 65, 2, 1); c("ex", 0, "pk")
    obj("ln", "line~", 510, 625, 40, 2, 2, outlettype=["signal", "bang"]); c("pk", 0, "ln")
    box("dac", "ezdac~", 30, 710, 45, 45, 2, 0)
    for k, side in enumerate("lr"):
        x = 120 + 190 * k
        obj("m" + side, "*~", x, 665, 40, 2, 1, outlettype=["signal"]); obj("cl" + side, "clip~ -0.5 0.5", x, 695, 90, 3, 1, outlettype=["signal"])
        c("st1", k + 1, "m" + side); c("st2", k + 1, "m" + side); c("ln", 0, "m" + side, 1); c("m" + side, 0, "cl" + side); c("cl" + side, 0, "dac", k)
    # starting state: f_ks, picture running, the second copy silent
    obj("ld", "loadbang", 570, 270, 60, 1, 1, outlettype=["bang"]); obj("dl", "delay 500", 640, 270, 65, 2, 1, outlettype=["bang"])
    msg("one", "1", 640, 300, 30); c("ld", 0, "dl"); c("dl", 0, "one"); c("one", 0, "tg"); c("dl", 0, "s1"); c("dl", 0, "l0"); c("dl", 0, "c2")

    ids = {b["box"]["id"]: b["box"] for b in B}
    assert len(ids) == len(B)
    for line in L:
        (a, o), (b, i) = line["patchline"]["source"], line["patchline"]["destination"]
        assert o < ids[a]["numoutlets"] and i < ids[b]["numinlets"], line
    path = os.path.join(OUT, "stylus_look.maxpat")
    with open(path, "w") as f:
        json.dump({"patcher": dict(fileversion=1, appversion=VER, classnamespace="box", rect=[60.0, 80.0, 830.0, 790.0], boxes=B, lines=L)}, f, indent=1)
    print(path, len(B), "boxes", len(L), "cords")


if __name__ == "__main__":
    build()
