"""Writes tests/modules/attractor/try/attractor_try.maxpat: the built f_attractor wired to hear and see it before its branch is merged. Max's installed package is
the main checkout's, which lacks the module and its script, so this copies the patcher, script and tables beside the try-out patch (not committed).
Run from the repo root: python3 .specify/max_probes/build_attractor_try.py"""
import json
import os
import shutil

import build_attractor_record as r

OUT = os.path.join(r.ROOT, "tests/modules/attractor/try")


def build():
    p = r.Patch()
    note = lambda i, text, x, y, w: p.box(i, text, x, y, w, 1, 0, "comment")
    note("t1", "1. Turn the render module ON.  2. Click the speaker.  3. Raise Volume. Then: sweep Chaos, play Pitch, try each circuit on a held note, raise Push, bypass.", 30, 10, 900)
    p.bp("rnd", "vs_render.maxpat", 30, 40, 95., 147., 1, 1)
    p.box("m", None, 160, 40, 156., 2, 3, "bpatcher", 168., name="f_attractor.maxpat", viewvisibility=1, bgmode=1, border=1, offset=[0., 0.], outlettype=["jit_gl_texture", "signal", "signal"])
    note("t2", "4. A message box below moves the module from outside.", 340, 40, 330)
    for k, msg in enumerate(("note 57", "note 69", "circuit 2, chaos 0.9", "chaos 0.15", "gray 1", "gray 0", "bypass 1", "bypass 0")):
        p.box("s%d" % k, msg, 340 + 150 * (k % 2), 66 + 26 * (k // 2), 140, 2, 1, "message")
        p.c("s%d" % k, 0, "m")
    bars = "v = switch(sin(norm.x * 6 * pi) > 0, 1, 0) + sample(in1, norm).x * 0;\nout1 = vec(v, v, v, 1);\n"
    note("t3", "Picture for Push: bars (already wired to inlet 1)", 30, 230, 300)
    p.box("draw", "r draw", 30, 256, 50, 0, 1)
    p.box("tb", "t b", 30, 282, 30, 1, 1, outlettype=["bang"])
    p.pix("bars", "attractor_try_bars", bars, 1, 30, 308, "320 180")
    p.c("draw", 0, "tb")
    p.c("tb", 0, "bars")
    p.c("bars", 0, "m", 1)
    p.bp("prev", "vs_preview.maxpat", 160, 345, 236., 249., 1, 1)
    p.c("m", 0, "prev")
    p.box("dac", None, 640, 200, 45, 2, 0, "ezdac~", 45.)
    note("t4", "Volume", 700, 180, 60)
    p.box("vol", None, 700, 205, 200, 1, 1, "slider", orientation=1, size=128.)
    p.box("ex", "expr ($f1/127.)*($f1/127.)", 700, 232, 160, 1, 1)
    p.box("pk", "pack 0. 30", 700, 258, 70, 2, 1)
    p.box("ln", "line~", 780, 258, 40, 2, 2, outlettype=["signal", "bang"])
    p.c("vol", 0, "ex")
    p.c("ex", 0, "pk")
    p.c("pk", 0, "ln")
    for i, k in enumerate("lr"):
        p.box("mul" + k, "*~", 640 + 60 * i, 290, 40, 2, 1, outlettype=["signal"])
        p.c("m", i + 1, "mul" + k)
        p.c("ln", 0, "mul" + k, 1)
        p.c("mul" + k, 0, "dac", i)
    os.makedirs(OUT, exist_ok=True)
    for src in ("package/patchers/f_attractor.maxpat", "package/javascript/f_attractor.js", "package/javascript/f_attractor_tables.json"):
        shutil.copy(os.path.join(r.ROOT, src), OUT)
    with open(os.path.join(OUT, ".gitignore"), "w") as f:
        f.write("# copied in by .specify/max_probes/build_attractor_try.py\nf_attractor.maxpat\nf_attractor.js\nf_attractor_tables.json\n")
    path = os.path.join(OUT, "attractor_try.maxpat")
    with open(path, "w") as f:
        json.dump({"patcher": dict(fileversion=1, appversion=r.VER, classnamespace="box", rect=[60., 80., 1000., 660.], boxes=p.B, lines=p.L)}, f, indent=1)
    ids = {b["box"]["id"]: b["box"] for b in p.B}
    for l in p.L:
        (a, o), (b, i) = l["patchline"]["source"], l["patchline"]["destination"]
        assert o < ids[a]["numoutlets"] and i < ids[b]["numinlets"], l
    print(os.path.normpath(path))


if __name__ == "__main__":
    build()
