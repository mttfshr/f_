"""
The patch for Matt's looks at f_meander (.specify/stable/f_meander/tasks.md T013 to T016).  Writes scratch/meander/meander_looks.maxpat, with copies of
the module and its script beside it: Max's package path is the main checkout, so a module that is only on a branch is found no other way.
Run from the repo root:  python3 .specify/max_probes/build_meander_looks.py
"""
import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "scratch" / "meander"
APP = {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1}

boxes, lines = [], []


def box(i, cls, x, y, w, h, nin, nout, otypes=None, **kw):
    b = {"id": i, "maxclass": cls, "numinlets": nin, "numoutlets": nout, "patching_rect": [float(v) for v in (x, y, w, h)], **kw}
    if nout:
        b["outlettype"] = otypes or [""] * nout
    boxes.append({"box": b})


def obj(i, text, x, y, w, nin=1, nout=1, otypes=None):
    box(i, "newobj", x, y, w, 22, nin, nout, otypes, text=text)


def msg(i, text, x, y, w):
    box(i, "message", x, y, w, 22, 2, 1, text=text)


def note(i, text, x, y, w, h=20, **kw):
    box(i, "comment", x, y, w, h, 1, 0, text=text, linecount=max(1, round(h / 15)), **kw)


def head(i, text, x, y, w=300):
    note(i, text, x, y, w, fontface=1)


def toggle(i, x, y, text, w=200):
    box(i, "toggle", x, y, 22, 22, 1, 1, ["int"], parameter_enable=0)
    note(i + "t", text, x + 28, y + 1, w)


def bp(i, name, x, y, w, h, nin=1, nout=1):
    box(i, "bpatcher", x, y, w, h, nin, nout, ["jit_gl_texture"] * nout, name=name, varname=i)


def line(a, b, out=0, inlet=0):
    lines.append({"patchline": {"source": [a, out], "destination": [b, inlet]}})


def pix(i, code, x, y, w, nin=1):
    """A picture drawn by a codebox, following the render size"""
    inner = [{"box": {"id": f"in{k}", "maxclass": "newobj", "text": f"in {k + 1}", "numinlets": 0, "numoutlets": 1, "outlettype": [""],
                      "patching_rect": [22.0 + 200 * k, 20.0, 30.0, 22.0]}} for k in range(nin)]
    inner += [{"box": {"id": "code", "maxclass": "codebox", "code": code, "numinlets": nin, "numoutlets": 1, "outlettype": [""],
                       "patching_rect": [22.0, 60.0, 600.0, 320.0]}},
              {"box": {"id": "out", "maxclass": "newobj", "text": "out 1", "numinlets": 1, "numoutlets": 0, "patching_rect": [22.0, 400.0, 40.0, 22.0]}}]
    cords = [{"patchline": {"source": [f"in{k}", 0], "destination": ["code", k]}} for k in range(nin)]
    cords += [{"patchline": {"source": ["code", 0], "destination": ["out", 0]}}]
    box(i, "newobj", x, y, w, 22, nin, 2, ["jit_gl_texture", ""], text=f"jit.gl.pix vsynth @name meanderlook_{i} @adapt 0 @dim 640 640 @type char",
        varname=f"meanderlook_{i}", patcher={"fileversion": 1, "appversion": APP, "classnamespace": "jit.gen", "rect": [100.0, 100.0, 700.0, 500.0],
                                             "boxes": inner, "lines": cords})


SHAPE = """Param wide(640);
Param tall(640);
low = min(wide, tall);
x = (norm.x - 0.5) * wide / low;
y = (norm.y - 0.5) * tall / low;
"""
DISC_BAR = SHAPE + """disc = clamp((0.28 - sqrt((x + 0.18) * (x + 0.18) + y * y)) * low + 0.5, 0, 1);
bar = min(clamp((0.08 - abs(x - 0.27)) * low + 0.5, 0, 1), clamp((0.4 - abs(y)) * low + 0.5, 0, 1));
v = max(disc, bar);
out1 = vec(v, v, v, 1);"""
RING = SHAPE + """r = sqrt(x * x + y * y);
v = min(clamp((0.44 - r) * low + 0.5, 0, 1), clamp((r - 0.24) * low + 0.5, 0, 1));
out1 = vec(v, v, v, 1);"""
MOVING = "Param phase(0);\n" + SHAPE + """cx = 0.3 * cos(phase * twopi);
cy = 0.22 * sin(phase * twopi);
v = clamp((0.25 - sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy))) * low + 0.5, 0, 1);
out1 = vec(v, v, v, 1);"""
# two flat colors, so the hard edge of the mask is what shows
MIX = """m = sample(in3, norm).x;
a = sample(in1, norm).x * 0.85 + 0.15;
b = sample(in2, norm).x * 0.85 + 0.15;
out1 = vec(mix(b * 0.1, a, m), mix(b * 0.35, a * 0.55, m), mix(b * 0.9, a * 0.15, m), 1);"""

head("h1", "1. Turn the render on", 20, 10, 180)
bp("render", "vs_render.maxpat", 20, 34, 97, 146)

head("h2", "2. The large window shows", 20, 196, 200)
for k, (n, t) in enumerate(((1, "the line (outlet 0)"), (2, "the mask (outlet 1)"), (3, "the picture going in"), (4, "two pictures mixed by the mask"))):
    msg(f"w{n}", str(n), 20, 220 + 26 * k, 28)
    note(f"w{n}t", t, 54, 221 + 26 * k, 200)
    line(f"w{n}", "sw")

head("h3", "3. Picture into the module", 280, 10, 250)
for k, (n, t) in enumerate(((0, "nothing: its own two lights"), (1, "a disc and a bar"), (2, "a ring"), (3, "a moving disc"),
                            (4, "the camera (turn it on, below)"))):
    msg(f"s{n}", str(n), 280, 34 + 26 * k, 28)
    note(f"s{n}t", t, 314, 35 + 26 * k, 200)
    line(f"s{n}", "src")
toggle("cuts", 280, 170, "cut between 1 and 2 every 8 s", 210)
obj("met", "metro 8000", 280, 198, 75, 2, 1, ["bang"])
obj("flip", "counter 1 2", 280, 224, 75, 5, 4, ["int", "", "", "int"])
line("cuts", "met"); line("met", "flip"); line("flip", "src")

pix("a", DISC_BAR, 530, 34, 300)
pix("b", RING, 860, 34, 300)
pix("c", MOVING, 1190, 34, 300)
for i, x in (("a", 530), ("b", 860), ("c", 1190)):
    bp("p" + i, "vs_preview.maxpat", x, 70, 156, 174)
    line(i, "p" + i)
bp("cam", "vs_camera_s.maxpat", 1560, 34, 220, 250)

obj("src", "switch 4 0", 280, 270, 120, 5, 1)
for k, i in enumerate(("pa", "pb", "pc", "cam")):
    line(i, "src", 0, k + 1)

head("h4", "4. The module: controls are on its panel", 280, 306, 300)
bp("mod", "f_meander.maxpat", 280, 330, 156, 208, 2, 2)
line("src", "mod", 0, 1)
msg("restart", "restart", 450, 330, 55)
line("restart", "mod")
bp("pline", "vs_preview.maxpat", 280, 552, 156, 174)
bp("pmask", "vs_preview.maxpat", 450, 552, 156, 174)
line("mod", "pline"); line("mod", "pmask", 1, 0)

head("h5", "5. Frame shape (10 s each, then back to square)", 640, 306, 320)
for k, (t, m) in enumerate((("tall, 9:16", "dim 720 1280"), ("wide, 16:9", "dim 1280 720"), ("square", "dim 640 640"))):
    msg(f"d{k}", m, 640, 330 + 26 * k, 100)
    note(f"d{k}t", t, 746, 331 + 26 * k, 120)
    line(f"d{k}", "render")

pix("mix", MIX, 640, 552, 300, 3)
line("pa", "mix", 0, 0); line("pb", "mix", 0, 1); line("pmask", "mix", 0, 2)

obj("sw", "switch 4 1", 20, 760, 100, 5, 1)
line("pline", "sw", 0, 1); line("pmask", "sw", 0, 2); line("src", "sw", 0, 3); line("mix", "sw", 0, 4)
bp("out", "vs_output.maxpat", 20, 800, 157, 22, 1, 0)
line("sw", "out")

head("h6", "6. A second copy, on its own", 1000, 306, 190)
toggle("two", 1000, 330, "give it the ring", 150)
obj("g2", "gate 1 0", 1000, 362, 60, 2, 1)
bp("mod2", "f_meander.maxpat", 1000, 394, 156, 208, 2, 2)
bp("p2", "vs_preview.maxpat", 1000, 616, 156, 174)
line("two", "g2"); line("pb", "g2", 0, 1); line("g2", "mod2", 0, 1); line("mod2", "p2")

head("h7", "7. Timing in the Max console, every 5 s", 1200, 306, 270)
toggle("tm", 1200, 330, "on", 60)
obj("ptm", "prepend timing", 1200, 362, 95)
line("tm", "ptm"); line("ptm", "mod"); line("ptm", "mod2")

# the pictures follow the render shape; the moving disc goes round in 20 s
obj("rdim", "r dim", 530, 260, 40, 0, 1)
obj("pdim", "route dim", 580, 260, 62, 1, 2)
msg("mdim", "dim $1 $2, param wide $1, param tall $2", 650, 260, 230)
line("rdim", "pdim"); line("pdim", "mdim")
for i in ("a", "b", "c"):
    line("mdim", i)
obj("mdim2", "prepend dim", 900, 260, 80)
line("pdim", "mdim2"); line("mdim2", "mix")
obj("draw", "r draw", 1190, 250, 50, 0, 1, ["bang"])
obj("bb", "t b b", 1245, 250, 40, 1, 2, ["bang", "bang"])
obj("n", "counter 0 1199", 1290, 250, 90, 5, 4, ["int", "", "", "int"])
obj("ph", "/ 1200.", 1385, 250, 55, 2, 1, ["float"])
msg("mph", "param phase $1", 1445, 250, 95)
line("draw", "bb"); line("bb", "n", 1, 0); line("n", "ph"); line("ph", "mph"); line("mph", "c"); line("bb", "c")
line("draw", "a"); line("draw", "b")

head("h8", "Opening settings", 210, 760, 150)
obj("lb", "loadbang", 210, 784, 60, 1, 1, ["bang"])
msg("open", "1", 280, 784, 28)
msg("open0", "0", 314, 784, 28)
line("lb", "open"); line("lb", "open0"); line("open", "sw"); line("open0", "src")

OUT.mkdir(parents=True, exist_ok=True)
patch = {"patcher": {"fileversion": 1, "appversion": APP, "classnamespace": "box", "rect": [30.0, 70.0, 1760.0, 900.0],
                     "boxes": boxes, "lines": lines}}
(OUT / "meander_looks.maxpat").write_text(json.dumps(patch, indent="\t"))
shutil.copy(ROOT / "package" / "patchers" / "f_meander.maxpat", OUT)
shutil.copy(ROOT / "package" / "javascript" / "f_meander.js", OUT)

ids = [b["box"]["id"] for b in boxes]
assert len(ids) == len(set(ids)), "duplicate ids"
by = {b["box"]["id"]: b["box"] for b in boxes}
for l in lines:
    (s, so), (d, di) = l["patchline"]["source"], l["patchline"]["destination"]
    assert so < by[s]["numoutlets"] and di < by[d]["numinlets"], (s, so, d, di)
print(OUT / "meander_looks.maxpat", len(boxes), "boxes", len(lines), "cords")
