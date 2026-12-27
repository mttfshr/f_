import json, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[4] / "build"))
import build_patcher as bp

boxes, lines = [], []


def add(i, x, y, w=None, h=22, cls="newobj", nin=1, nout=1, **kw):
    b = {"id": i, "maxclass": cls, "numinlets": nin, "numoutlets": nout, "patching_rect": [x, y, w or 100, h]}
    if nout:
        b["outlettype"] = [""] * nout
    b.update(kw)
    boxes.append({"box": b})


def obj(i, x, y, text, nin=1, nout=1, w=None, **kw):
    add(i, x, y, w or 7 * len(text) + 16, nin=nin, nout=nout, text=text, **kw)


def msg(i, x, y, text, w=None):
    add(i, x, y, w or 7 * len(text) + 16, cls="message", nin=2, nout=1, text=text)


def note(i, x, y, text, w=300, h=20, big=False):
    add(i, x, y, w, h, cls="comment", nout=0, text=text, linecount=max(1, h // 18), **({"fontsize": 14.0, "fontface": 1} if big else {}))


def num(i, x, y, lo=None, hi=None):
    kw = {}
    if lo is not None:
        kw.update(minimum=lo, maximum=hi)
    add(i, x, y, 56, cls="flonum", nout=2, **kw)


def bpatch(i, x, y, name, w, h, nin=1, nout=1):
    add(i, x, y, w, h, cls="bpatcher", nin=nin, nout=nout, name=name, bgmode=0, border=0, lockeddragscroll=1, offset=[0.0, 0.0], viewvisibility=1)


def wire(a, ao, b, bi):
    lines.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})


def pix(i, x, y, gen, dim, n_in=1, w=330):
    code = (HERE / f"{gen}.gen").read_text()
    mods = [{} for _ in range(n_in)]
    add(i, x, y, w, nin=n_in, nout=2, text=f"jit.gl.pix vsynth @name strp_{i} @adapt 0 @dim {dim} @type float32",
        patcher=bp.gen_subpatcher(code, "processor", mod_inlets=mods, n_outlets=1, driving_inlet=True))
    boxes[-1]["box"]["outlettype"] = ["jit_gl_texture", ""]


# 0 render
note("t", 20, 8, "STRIPES: continuous lines along a tensor field (scratch test; f_tf_hatch unchanged)", 700, 22, big=True)
bpatch("render", 20, 36, "vs_render.maxpat", 590, 240)

# 1 picture
note("n1", 640, 36, "1. Pick a picture: a still (menu; TURN makes it rotate) or the camera", 520, 20, big=True)
stills = sorted(p.stem[len("f_still_"):] for p in (HERE.parents[4] / "package/media/stills").glob("*.png"))
items = []
for s in stills:
    items += [s, ","]
add("menu", 640, 64, 110, cls="umenu", nout=3, items=items[:-1], parameter_enable=0)
obj("lbm", 640, 92, "loadbang", 1, 1)
msg("pickinit", 640, 118, str(stills.index("fruit")))
obj("sym", 640, 146, "sprintf importmovie f_still_%s.png", 1, 1)
obj("draw", 900, 92, "r draw", 0, 1)
add("mat", 640, 176, 300, nout=2, text="jit.matrix strp_pic 4 char 960 540")
pix("src", 640, 206, "src", "960 540", 1)
note("n1t", 990, 64, "turn", 40)
add("turnon", 1035, 64, 24, 24, cls="toggle", parameter_enable=0)
obj("gate", 990, 100, "gate", 2, 1)
obj("cnt", 990, 128, "counter 0 62831", 5, 4)
obj("sc", 990, 156, "* 0.002", 2, 1)
obj("pang", 990, 184, "prepend param ang", 1, 1)
wire("menu", 1, "sym", 0)
wire("lbm", 0, "pickinit", 0)
wire("pickinit", 0, "menu", 0)
wire("sym", 0, "mat", 0)
wire("draw", 0, "mat", 0)
wire("mat", 0, "src", 0)
wire("turnon", 0, "gate", 0)
wire("draw", 0, "gate", 1)
wire("gate", 0, "cnt", 0)
wire("cnt", 0, "sc", 0)
wire("sc", 0, "pang", 0)
wire("pang", 0, "src", 0)
bpatch("cam", 1170, 36, "vs_camera_s.maxpat", 214, 252)
note("n1c", 1170, 292, "source:  1 still   2 camera (turn the camera on first)", 320)
msg("s1", 1170, 316, "1", 30)
msg("s2", 1210, 316, "2", 30)
obj("srcsw", 1170, 346, "switch 2 1", 3, 1)
for m in ("s1", "s2"):
    wire(m, 0, "srcsw", 0)
wire("src", 0, "srcsw", 1)
wire("cam", 0, "srcsw", 2)
bpatch("pvs", 1400, 36, "vs_preview.maxpat", 156, 174)
wire("srcsw", 0, "pvs", 0)

# 2 field
note("n2", 20, 300, "2. The line field (unchanged modules). Turn Strength up if lines vanish.", 600, 20, big=True)
bpatch("tm", 20, 328, "f_tf_tensormap.maxpat", 155, 98, 1, 2)
bpatch("sm", 190, 328, "f_tf_smooth.maxpat", 155, 98)
wire("srcsw", 0, "tm", 0)
wire("tm", 0, "sm", 0)
note("n2s", 360, 330, "soften: blurs the FIELD (not the picture)", 250)
num("soften", 360, 352, 0.0, 64.0)
obj("psoft", 360, 378, "prepend param soften", 1, 1)
note("n2t", 500, 378, "turn: 0 along edges, 1 across", 190)
num("turn", 500, 352, -1.0, 1.0)
obj("pturn", 500, 400, "prepend param turn", 1, 1)
pix("bh", 20, 440, "blur_h", "960 540")
pix("bv", 20, 470, "blur_v", "960 540")
pix("axis", 20, 500, "axis", "960 540")
wire("sm", 0, "bh", 0)
wire("bh", 0, "bv", 0)
wire("bv", 0, "axis", 0)
wire("soften", 0, "psoft", 0)
wire("psoft", 0, "bh", 0)
wire("psoft", 0, "bv", 0)
wire("turn", 0, "pturn", 0)
wire("pturn", 0, "axis", 0)

# 3 stripes
note("n3", 20, 545, "3. The stripes: smear along the lines, sharpen across, feed back", 600, 20, big=True)
for i, (rn, x, y) in enumerate((("spacing", 30, 575), ("inject", 130, 575), ("restart", 230, 575))):
    obj(f"ra_{rn}", x, y, f"r strp_{rn}", 0, 1, w=92)
pix("along", 20, 610, "along", "960 540", 2)
for rn, x in (("spacing", 30), ("bite", 130)):
    obj(f"rc_{rn}", x, 645, f"r strp_{rn}", 0, 1, w=92)
pix("across", 20, 680, "across", "960 540", 2)
for rn, x in (("tone", 30), ("cutoff", 130)):
    obj(f"rs_{rn}", x, 720, f"r strp_{rn}", 0, 1, w=92)
pix("show", 20, 760, "show", "1280 720", 3)
wire("axis", 0, "along", 0)
wire("axis", 0, "across", 1)
wire("axis", 0, "show", 2)
wire("along", 0, "across", 0)
wire("across", 0, "along", 1)
wire("across", 0, "show", 0)
wire("srcsw", 0, "show", 1)
for rn in ("spacing", "inject", "restart"):
    wire(f"ra_{rn}", 0, "along", 0)
for rn in ("spacing", "bite"):
    wire(f"rc_{rn}", 0, "across", 0)
for rn in ("tone", "cutoff"):
    wire(f"rs_{rn}", 0, "show", 0)

ctl = [("spacing", "spacing (px of 540): 6 to 40", 6.0, 40.0, 12.0),
       ("bite", "bite: how hard it sharpens (2 to 8)", 1.0, 10.0, 4.0),
       ("tone", "tone: 0 even lines, 1 width follows picture", 0.0, 1.0, 0.0),
       ("cutoff", "floor: hide lines where picture is flat", 0.0, 1.0, 0.05),
       ("inject", "noise fed in: more = restless", 0.0, 0.3, 0.02)]
for k, (name, label, lo, hi, init) in enumerate(ctl):
    y = 575 + k * 30
    obj(f"i_{name}", 420, y, f"loadmess {init}", 1, 1, w=90)
    num(f"c_{name}", 515, y, lo, hi)
    obj(f"p_{name}", 578, y, f"prepend param {name}", 1, 1, w=140)
    obj(f"s_{name}", 724, y, f"s strp_{name}", 1, 0, w=92)
    note(f"l_{name}", 822, y, label, 290)
    wire(f"i_{name}", 0, f"c_{name}", 0)
    wire(f"c_{name}", 0, f"p_{name}", 0)
    wire(f"p_{name}", 0, f"s_{name}", 0)
for name, init, x in (("soften", 12.0, 360), ("turn", 0.0, 500)):
    obj(f"i_{name}", x, 426 if name == "soften" else 448, f"loadmess {init}", 1, 1, w=90)
    wire(f"i_{name}", 0, name, 0)
add("re", 420, 740, 24, 24, cls="button", parameter_enable=0)
note("ren", 450, 742, "start over (watch the lines grow)", 250)
obj("tbb", 420, 770, "t b b", 1, 2)
obj("del", 420, 800, "delay 120", 2, 1, w=70)
msg("r1", 520, 800, "param restart 1")
msg("r0", 420, 830, "param restart 0")
obj("sre", 540, 830, "s strp_restart", 1, 0, w=100)
wire("re", 0, "tbb", 0)
wire("tbb", 1, "r1", 0)
wire("tbb", 0, "del", 0)
wire("del", 0, "r0", 0)
wire("r1", 0, "sre", 0)
wire("r0", 0, "sre", 0)

# render on at load
obj("lbr", 330, 282, "loadbang", 1, 1)
obj("dr", 400, 282, "delay 500", 2, 1, w=70)
msg("en", 480, 282, "enable 1")
wire("lbr", 0, "dr", 0)
wire("dr", 0, "en", 0)
wire("en", 0, "render", 0)

# 4 compare
note("n4", 1020, 420, "4. Big window:  1 stripes   2 today's hatch   3 picture", 450, 20, big=True)
msg("v1", 1020, 448, "1", 30)
msg("v2", 1060, 448, "2", 30)
msg("v3", 1100, 448, "3", 30)
bpatch("hatch", 1400, 420, "f_tf_hatch.maxpat", 191, 149, 2, 2)
obj("view", 1020, 590, "switch 3 1", 4, 1)
bpatch("out", 1020, 625, "vs_output.maxpat", 256, 176, 1, 0)
wire("sm", 0, "hatch", 0)
for m in ("v1", "v2", "v3"):
    wire(m, 0, "view", 0)
wire("show", 0, "view", 1)
wire("view", 0, "out", 0)
wire("hatch", 0, "view", 2)
wire("srcsw", 0, "view", 3)
obj("lbv", 1150, 448, "loadbang", 1, 1)
obj("dv", 1150, 478, "delay 300", 2, 1, w=64)
msg("init1", 1150, 508, "1", 30)
wire("lbv", 0, "dv", 0)
wire("dv", 0, "init1", 0)
wire("init1", 0, "view", 0)
wire("init1", 0, "srcsw", 0)

bpatch("pvshow", 1300, 625, "vs_preview.maxpat", 156, 174)
wire("show", 0, "pvshow", 0)
bpatch("pvview", 1465, 625, "vs_preview.maxpat", 156, 174)
wire("view", 0, "pvview", 0)
note("pvn", 1300, 804, "stripes                                 big window's feed", 320)

patch = {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1},
                     "classnamespace": "box", "rect": [30.0, 70.0, 1620.0, 880.0], "boxes": boxes, "lines": lines}}
ids = [b["box"]["id"] for b in boxes]
assert len(ids) == len(set(ids))
for l in lines:
    assert l["patchline"]["source"][0] in ids and l["patchline"]["destination"][0] in ids, l
out = HERE.parents[4] / "scratch" / "stripes_looks.maxpat"
out.write_text(json.dumps(patch, indent="\t"))
print(out)
