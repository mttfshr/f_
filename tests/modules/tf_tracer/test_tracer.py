"""
test_tracer.py -- f_tf_tracer offline (tasks T011, T012, T019): the shipped script's Drift and Beads math (package/javascript/f_tf_tracer.js, run in
Node) on fields written out directly, so that every edge is known.  Nothing here runs Max.

Run:  tests/run.sh -q tests/modules/tf_tracer/test_tracer.py

Fields are grids of the raw tensor (planes A R G B: 1, Jxx, Jxy * .5 + .5, Jyy).  An edge is a band whose tensor is s^2 n n^T, n the edge's
normal, so its strength is s and its marks run along it.  Lengths are frame heights.
"""
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "lib"))
from harness import check, note, run, skip  # noqa: E402

sys.path.insert(0, str(Path(__file__).parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tf_author"))

SCRIPT = Path(__file__).with_name("run_script.js")
WIDE, SQUARE, TALL = 16 / 9, 1.0, 9 / 16
DT = 1 / 60
BAND = 0.015          # half width of a made edge


def grid_of(aspect):
    return (128, max(8, round(128 / aspect))) if aspect >= 1 else (max(8, round(128 * aspect)), 128)


def cells(aspect):
    """Cell centres in frame heights: x, y."""
    gw, gh = grid_of(aspect)
    return np.meshgrid((np.arange(gw) + 0.5) / gw * aspect, (np.arange(gh) + 0.5) / gh)


def field(aspect, edges):
    """edges: (mask, nx, ny, strength), later ones on top."""
    x, y = cells(aspect)
    jxx, jxy, jyy = np.zeros_like(x), np.zeros_like(x), np.zeros_like(x)
    for mask, nx, ny, s in edges:
        nx, ny = np.broadcast_to(nx, x.shape), np.broadcast_to(ny, x.shape)
        jxx[mask], jxy[mask], jyy[mask] = (s * s * nx * nx)[mask], (s * s * nx * ny)[mask], (s * s * ny * ny)[mask]
    return np.stack([np.ones_like(x), jxx, jxy * 0.5 + 0.5, jyy], -1).astype(np.float32)


def level(aspect, y0, s=1.0):
    """A horizontal edge at height y0."""
    x, y = cells(aspect)
    return np.abs(y - y0) < BAND, 0.0, 1.0, s


def ring(aspect, cx, cy, r, s=1.0):
    x, y = cells(aspect)
    d = np.hypot(x - cx, y - cy)
    d = np.maximum(d, 1e-9)
    return np.abs(d - r) < BAND, (x - cx) / d, (y - cy) / d, s


def play(fields, frames, shots, aspect=WIDE, moved=(), seed=7, dt=DT, mode="drift", room=12, **opts):
    if not shutil.which("node"):
        skip("node not installed")
    with tempfile.TemporaryDirectory() as tmp:
        np.stack(fields).astype(np.float32).tofile(f"{tmp}/fields.bin")
        job = dict(fields=f"{tmp}/fields.bin", mode=mode, aspect=aspect, seed=seed, dt=dt, opts=opts, frames=frames, shots=list(shots), moved=list(moved), room=room)
        Path(f"{tmp}/job.json").write_text(json.dumps(job))
        r = subprocess.run(["node", str(SCRIPT), f"{tmp}/job.json"], capture_output=True, text=True)
    if r.returncode:
        raise AssertionError(r.stderr[-1500:])
    out = json.loads(r.stdout)
    out["shots"] = {int(k): v for k, v in out["shots"].items()}
    return out


def dots(shot):
    """(n, 7): slot, born, x, y, age, end, drawn area."""
    return np.array(shot["dots"], float).reshape(-1, 7)


def keeping(d):
    """Dots that are not fading out."""
    return d[d[:, 5] - d[:, 4] > 0.2]


def bad(cond):
    return 0.0 if cond else 1.0


def test_stays_on_a_moving_edge():
    frames = [field(WIDE, [ring(WIDE, 0.5 + 0.1 * k * DT, 0.5, 0.3)]) for k in range(180)]
    out = play(frames, 180, [118, 119, 179], count=600, speed=0.2)
    d = keeping(dots(out["shots"][179]))
    off = np.abs(np.hypot(d[:, 2] - (0.5 + 0.1 * 179 * DT), d[:, 3] - 0.5) - 0.3)
    note("dots alive; farthest from the edge (heights)", (len(d), round(float(off.max()), 3)))
    check("enough dots (0 = yes)", bad(len(d) > 150), 0)
    check("farthest dot from the edge", off.max(), BAND + 2 / 72)
    a, b = dots(out["shots"][118]), dots(out["shots"][119])
    same = {(r[0], r[1]): r[2:4] for r in a}
    moves = [np.hypot(*(r[2:4] - same[(r[0], r[1])])) for r in b if (r[0], r[1]) in same]
    check("longest move in one frame", max(moves), 0.2 * DT * 1.001)


def test_no_births_off_the_edges():
    out = play([field(WIDE, [level(WIDE, 0.5)])], 30, [29], count=500)
    d = dots(out["shots"][29])
    check("farthest dot from the only edge", np.abs(d[:, 3] - 0.5).max(), BAND + 1 / 72)


def test_weakened_edge_fades_out():
    strong, weak = field(WIDE, [level(WIDE, 0.5, 1.0)]), field(WIDE, [level(WIDE, 0.5, 0.2)])
    out = play([strong] * 60 + [weak], 90, [59, 65, 89], count=500)
    n = [len(dots(out["shots"][f])) for f in (59, 65, 89)]
    note("dots before, 0.1 s after and 0.5 s after", n)
    check("fading, not gone at once (0 = yes)", bad(n[1] > 0.5 * n[0]), 0)
    check("gone", n[2], 0)


def test_threshold_keeps_the_stronger_edge():
    f = field(WIDE, [level(WIDE, 0.25, 0.7), level(WIDE, 0.75, 1.5)])
    low = dots(play([f], 30, [29], threshold=0.5, count=500)["shots"][29])
    high = dots(play([f], 30, [29], threshold=1.0, count=500)["shots"][29])
    check("both edges carry dots at 0.5 (0 = yes)", bad((low[:, 3] < 0.5).any() and (low[:, 3] > 0.5).any()), 0)
    check("dots on the weak edge at 1.0", (high[:, 3] < 0.5).sum(), 0)
    check("the strong one still has them (0 = yes)", bad(len(high) > 50), 0)


def test_half_set_off_each_way():
    out = play([field(WIDE, [level(WIDE, 0.5)])], 41, [20, 40], count=400, life=8)
    a, b = dots(out["shots"][20]), dots(out["shots"][40])
    same = {(r[0], r[1]): r[2] for r in a}
    step = np.array([r[2] - same[(r[0], r[1])] for r in b if (r[0], r[1]) in same])
    share = (step > 0).mean()
    note("share moving right", round(float(share), 2))
    check("away from half and half", abs(share - 0.5), 0.1)


def drawn(out, k, top=None):
    """Dots of shot k that are drawn, on the top or bottom edge if asked."""
    d = dots(out["shots"][k])
    d = d[d[:, 6] > 0]
    return len(d) if top is None else int(((d[:, 3] < 0.5) == top).sum())


def test_motion():
    x, _ = cells(WIDE)

    def frame(k):                                     # the lower edge is still; the upper one flickers along its length
        mask, nx, ny, s = level(WIDE, 0.25)
        return field(WIDE, [(mask & ((x * 8 + k / 3).astype(int) % 2 == 0), nx, ny, s), level(WIDE, 0.75)])
    frames = [frame(k) for k in range(180)]
    at = {m: play(frames, 151, [150], motion=m, count=600) for m in (0, 1)}
    still, moving = drawn(at[1], 150, False), drawn(at[1], 150, True)
    note("dots drawn at Motion 1: still edge, changing edge", (still, moving))
    check("none on the still edge at Motion 1", still, 0)
    check("dots on the changing edge (0 = yes)", bad(moving > 30), 0)
    check("at Motion 0 both have them (0 = yes)", bad(drawn(at[0], 150, False) > 30 and drawn(at[0], 150, True) > 30), 0)


def test_motion_thins_still_edges():
    """A still edge shows about 1 - Motion of its dots, whether Count fills the edges or falls far short of them."""
    frames = [field(WIDE, []), field(WIDE, [level(WIDE, 0.5)])]      # it appears once: what is left of that change must not count
    for count in (3000, 100):
        n = [drawn(play(frames, 300, [299], motion=m, count=count), 299) for m in (0, 0.5, 0.75, 1)]
        note(f"Count {count}: dots drawn at Motion 0, .5, .75, 1", n)
        check(f"Count {count}: enough at Motion 0 (0 = yes)", bad(n[0] > 80), 0)
        check(f"Count {count}: about half at .5", abs(n[1] / n[0] - 0.5), 0.12)
        check(f"Count {count}: about a quarter at .75", abs(n[2] / n[0] - 0.25), 0.1)
        check(f"Count {count}: none at 1", n[3], 0)


def test_change_measure_is_the_probes():
    import probe_motion as p
    rng = np.random.default_rng(3)
    x, _ = cells(WIDE)
    frames = [field(WIDE, [level(WIDE, 0.3, 1.0 + 0.6 * rng.random()), ring(WIDE, 0.9 + 0.02 * k, 0.6, 0.2)]) for k in range(6)]
    got = np.array(play(frames, 6, [], moved=[5], dt=1 / 30, count=10)["moved"]["5"])
    raw = np.stack(frames).astype(np.float64)
    tensor = np.stack([raw[..., 1], raw[..., 3], (raw[..., 2] - 0.5) * 2], 1)
    want = p.changed(p.field_change(tensor.astype(np.float32), True, 0), 0.2, 0.2)[5].ravel()
    check("largest difference from probe_motion", np.abs(got - want).max(), 1e-4)


def test_frame_shapes():
    for name, aspect in (("16:9", WIDE), ("1:1", SQUARE), ("9:16", TALL)):
        out = play([field(aspect, [ring(aspect, aspect / 2, 0.5, 0.25)])], 60, [59], aspect=aspect, count=400)
        d = keeping(dots(out["shots"][59]))
        off = np.abs(np.hypot(d[:, 2] - aspect / 2, d[:, 3] - 0.5) - 0.25)
        check(f"{name}: grid (0 = as asked)", bad(tuple(out["grid"]) == grid_of(aspect)), 0)
        check(f"{name}: farthest dot from the ring", off.max(), BAND + 2 * max(aspect, 1) / 128)


def test_no_field_no_dots():
    x, _ = cells(WIDE)
    zero = np.zeros(x.shape + (4,), np.float32)                                     # an all-zero texture: G = 0 is not Jxy = -1
    flat = np.stack([np.ones_like(x), np.full_like(x, 1), np.full_like(x, 0.5), np.full_like(x, 1)], -1)      # strong, no one direction
    nan = np.full(x.shape + (4,), np.nan, np.float32)
    for name, f in (("all zero", zero), ("isotropic", flat), ("not a number", nan)):
        check(f"dots on {name}", play([f], 30, [29], count=500)["shots"][29]["alive"], 0)


def test_one_cell_does_not_pile_up():
    x, _ = cells(WIDE)
    mask = np.zeros(x.shape, bool)
    mask[36, 64] = True
    out = play([field(WIDE, [(mask, 0.0, 1.0, 1.0)])], 120, range(60, 120), count=3000)
    check("most dots at once from one cell", max(s["alive"] for s in out["shots"].values()), 30)


def test_controls_at_both_ends():
    f = field(WIDE, [ring(WIDE, 0.9, 0.5, 0.3)])
    ends = dict(threshold=(0.01, 2), motion=(0, 1), count=(10, 8000), speed=(0, 2), life=(0.1, 8), tail=(0, 0.5), size=(0.001, 0.06))
    for name, pair in ends.items():
        for v in pair:
            s = play([f], 20, [19], **{name: v})["shots"][19]
            check(f"{name} {v}: corners finite, dead dots empty (0 = yes)", bad(s["finite"] and s["deadZero"]), 0)
    check("threshold 2 over an edge of strength 1: dots", play([f], 20, [19], threshold=2)["shots"][19]["alive"], 0)
    still = dots(play([f], 20, [19], speed=0, count=100, motion=0)["shots"][19])
    check("at Speed 0 every dot still has an area (0 = yes)", bad(len(still) > 0 and (still[:, 6] > 0).all()), 0)
    over = play([f], 2, [1], count=1e9, size="not a number")["opts"]
    check("out of range and not a number are brought in (0 = yes)", bad(over["count"] == 8000 and over["size"] == 0.006), 0)


# ---- Beads ----------------------------------------------------------------------------------------------------------
def authored(points, angle, h=1080, w=1920):
    """An f_tf_author field averaged onto Beads' grid as codebox_field does it, planes A R G B."""
    import tf_author_mirror as am
    import tracer_mirror as tm
    g = tm.field(am.author(h, w, points, angle)[0], 96, max(8, round(96 * h / w)))
    return np.concatenate([g[..., 3:], g[..., :3]], -1).astype(np.float32)


def truth(points, angle, aspect, x, y):
    import tf_author_mirror as am
    t = np.radians(angle)
    for kind, px, py in points:
        if kind != am.OFF:
            t = t + am.TURN[kind] * np.arctan2(y - py, x - px * aspect)
    return t


def beads(fields, frames=4, shots=(3,), **opts):
    return play(fields, frames, shots, mode="beads", **opts)


def angle_error(paths, points, angle, sing):
    """Degrees between each path step and the formula, away from the singularities and inside the frame."""
    out = []
    for p in map(np.array, paths):
        mid, d = (p[1:] + p[:-1]) / 2, np.diff(p, axis=0)
        far = (np.hypot(*d.T) > 1e-4) & (mid[:, 0] > 0) & (mid[:, 0] < WIDE) & (mid[:, 1] > 0) & (mid[:, 1] < 1)
        for x, y, *_ in sing:
            far &= np.hypot(mid[:, 0] - x, mid[:, 1] - y) > 0.04
        a = truth(points, angle, WIDE, mid[far, 0], mid[far, 1]) - np.arctan2(d[far, 1], d[far, 0])
        out += list(np.degrees(np.arcsin(np.minimum(1, np.abs(np.sin(a))))))
    return np.array(out)


def test_beads_against_the_author_formula():
    import tf_author_mirror as am
    cases = {
        "default": (am.DEFAULT, 0),
        "angle 40": (am.DEFAULT, 40),
        "two loops two deltas": (((am.LOOP, .35, .35), (am.DELTA, .65, .65), (am.LOOP, .7, .3), (am.DELTA, .3, .7)), 23),
        "loop delta cross": (((am.LOOP, .5, .35), (am.CROSS, .5, .7), (am.DELTA, .25, .5), (am.OFF, 0, 0)), 20),
        "whorl 90": (((am.WHORL, .5, .5), (am.OFF, 0, 0), (am.OFF, 0, 0), (am.OFF, 0, 0)), 90),
    }
    turn = {am.LOOP: 1, am.DELTA: -1, am.WHORL: 2, am.CROSS: -2}
    for name, (points, angle) in cases.items():
        s = beads([authored(points, angle)], extra=8)["shots"][3]
        true = [(px * WIDE, py, turn[k]) for k, px, py in points if k != am.OFF]
        check(f"{name}: singularities found", abs(len(s["sing"]) - len(true)), 0)
        off, kinds, exits = 0, 0, 0
        for x, y, t in true:
            q = min(s["sing"], key=lambda q: np.hypot(q[0] - x, q[1] - y))
            off = max(off, float(np.hypot(q[0] - x, q[1] - y)))
            kinds += q[2] != t
            exits += q[3] != {1: 1, -1: 3, 2: 4, -2: 4}[t]
        check(f"{name}: farthest from its set place (heights)", off, 0.01)
        check(f"{name}: wrong kind", kinds, 0)
        check(f"{name}: wrong number of exits", exits, 0)
        err = angle_error(s["paths"], points, angle, s["sing"])
        note(f"{name}: paths, degrees from the formula (99th percentile, worst)", (len(s["paths"]), round(float(np.percentile(err, 99)), 2), round(float(err.max()), 2)))
        check(f"{name}: worst angle from the formula (degrees)", err.max(), 2)


def along_one_way():
    """A field whose marks are all level: no singularities."""
    x = np.ones((54, 96))                                              # Beads' grid at 16:9
    return np.stack([x, 0 * x, 0.5 * x, x], -1).astype(np.float32)


def test_beads_even_grain():
    with_extra = beads([along_one_way()], extra=8)["shots"][3]
    check("singularities", len(with_extra["sing"]), 0)
    check("lines", abs(len(with_extra["paths"]) - 8), 0)
    d = np.array(with_extra["dots"])
    check("dots (Count, 100)", abs(len(d) - 100), 0)
    ys = sorted({round(float(y), 3) for y in d[:, 3]})
    check("lines at different heights (0 = yes)", bad(len(ys) == 8), 0)
    none = beads([along_one_way()], extra=0)["shots"][3]
    check("dots with Extra 0", len(none["dots"]), 0)


def test_beads_more_singularities_than_the_cap():
    x, y = np.meshgrid((np.arange(96) + 0.5) / 96 * WIDE, (np.arange(54) + 0.5) / 54)
    m = np.ones(x.shape, complex)
    for k in range(48):                                               # 8 x 6 loops and deltas, alternating
        i, j = k % 8, k // 8
        u = (x - (i + 0.5) * WIDE / 8) + 1j * (y - (j + 0.5) / 6)
        u = u / np.maximum(np.abs(u), 1e-9)
        m *= u if (i + j) % 2 == 0 else np.conj(u)
    # m = (Jyy - Jxx) - 2i Jxy, trace 1
    f = np.stack([np.ones_like(x), (1 - m.real) / 2, -m.imag / 4 + 0.5, (1 + m.real) / 2], -1).astype(np.float32)
    s = beads([f], extra=32)["shots"][3]
    note("singularities kept, lines", (len(s["sing"]), len(s["paths"])))
    check("singularities kept", abs(len(s["sing"]) - 32), 0)
    check("lines over the cap", max(0, len(s["paths"]) - 64), 0)
    check("corners finite (0 = yes)", bad(s["finite"]), 0)


def test_beads_out_and_back():
    import tf_author_mirror as am
    f = authored(am.DEFAULT, 0)
    out = beads([f], frames=600, shots=range(4, 600, 5), extra=0, count=40, speed=1.0)
    d = np.array([out["shots"][k]["dots"] for k in sorted(out["shots"])])          # shot, dot, columns
    paths = [np.array(p) for p in out["shots"][4]["paths"]]
    off = max(np.min(np.hypot(*(paths[int(r[1])] - r[2:4]).T)) for r in d[::10].reshape(-1, 7))
    check("farthest dot from its line (heights)", off, 0.004)
    check("every dot goes both ways (0 = yes)", bad(all(set(d[:, i, 6]) == {1, -1} for i in range(d.shape[1]))), 0)
    sing = out["shots"][4]["sing"]
    near = np.min([np.hypot(d[..., 2] - q[0], d[..., 3] - q[1]) for q in sing], axis=0)
    check("faintest fade far from a singularity (from 1)", 1 - d[..., 4][near > 0.121].min(), 1e-3)
    check("strongest fade on a singularity (0 = yes)", bad(d[..., 4][near < 0.01].size and d[..., 4][near < 0.01].max() < 0.03), 0)


def test_beads_duplicates_and_tails():
    import tf_author_mirror as am
    f = authored(am.DEFAULT, 0)
    n = len(beads([f], extra=0)["shots"][3]["paths"])
    note("lines from the four exits of the default field", n)
    check("the line joining the Loop and the Delta is drawn once (0 = yes)", bad(n == 3), 0)
    short, long = (np.array(beads([f], tail=t, fade=0)["shots"][3]["dots"])[:, 5].mean() for t in (0, 0.35))
    check("a Tail draws more than none (0 = yes)", bad(long > 3 * short), 0)


def test_beads_retrace_only_on_change():
    import tf_author_mirror as am
    one, two = authored(am.DEFAULT, 0), authored(am.DEFAULT, 40)
    check("retraces over 40 frames of one field", abs(beads([one], 40, (39,))["shots"][39]["retraces"] - 1), 0)
    changing = beads([one if k % 2 else two for k in range(40)], 40, (39,))["shots"][39]["retraces"]
    note("retraces over 40 frames of a field changing every frame", changing)
    check("more than every other frame", max(0, changing - 20), 0)
    later = beads([one] * 10 + [two], 30, (29,))["shots"][29]
    check("retraces after one change", abs(later["retraces"] - 2), 0)


def test_beads_no_field_and_the_ends():
    zero, nan = np.zeros((54, 96, 4), np.float32), np.full((54, 96, 4), np.nan, np.float32)
    for name, f in (("all zero", zero), ("not a number", nan)):
        check(f"dots on {name}", len(beads([f])["shots"][3]["dots"]), 0)
    import tf_author_mirror as am
    f = authored(am.DEFAULT, 0)
    ends = dict(count=(10, 8000), speed=(0, 2), extra=(0, 32), fade=(0, 0.3), tail=(0, 0.5), size=(0.001, 0.06))
    for name, pair in ends.items():
        for v in pair:
            s = beads([f], **{name: v})["shots"][3]
            check(f"{name} {v}: corners finite, the rest empty (0 = yes)", bad(s["finite"] and s["deadZero"]), 0)
    check("Count is the number of dots", abs(len(beads([f], count=777)["shots"][3]["dots"]) - 777), 0)
    still = np.array(beads([f], speed=0, tail=0, fade=0)["shots"][3]["dots"])
    check("at Speed 0 every dot still has an area (0 = yes)", bad((still[:, 5] > 0).all()), 0)


def test_each_mode_keeps_its_own():
    """The script's Max side, with Max's own calls stubbed: Count, Speed and Size per mode, and a mode change starts over and
    shows that mode's controls."""
    if not shutil.which("node"):
        skip("node not installed")
    program = """
const fs = require("fs"), vm = require("vm");
const sent = [], box = { outlet: (n, ...a) => sent.push([n, ...a]), notifyclients: () => {}, JitterMatrix: class {} };
const boxes = {};
box.patcher = { getnamed: n => (boxes[n] = boxes[n] || { hidden: 0 }) };
const hidden = () => Object.keys(boxes).filter(n => boxes[n].hidden && !n.startsWith("lbl_")).sort();
vm.createContext(box);
vm.runInContext(fs.readFileSync(process.argv[1], "utf8"), box);
const run = s => vm.runInContext(s, box);
const dials = () => { const d = sent.filter(m => m[0] === 4).map(m => m.slice(1)); sent.length = 0; return d; };
const grid = () => sent.filter(m => m[0] === 2 && m[1] === "dim").map(m => m.slice(2)).pop();
const out = {};
run("loadbang()"); out.hidden_at_load = hidden();
run("dim(1280, 720); count(500); speed(0.5); size(0.01)"); out.drift = grid(); sent.length = 0;
run("mode(1)"); out.beads = grid(); out.first = dials(); out.hidden_in_beads = hidden();
out.labels_too = Object.keys(boxes).every(n => n.startsWith("lbl_") || boxes[n].hidden === boxes["lbl_" + n].hidden);
run("count(64); mode(0)"); out.back = dials();
run("mode(0)"); out.same = dials();
run("mode(1)"); out.again = dials();
out.saved = run("getvalueof()");
run("setvalueof(10, 1, 0.02, 20, 2, 0.03)"); out.restored = dials();
process.stdout.write(JSON.stringify(out));
"""
    js = Path(__file__).resolve().parents[3] / "package/javascript/f_tf_tracer.js"
    r = subprocess.run(["node", "-e", program, str(js)], capture_output=True, text=True)
    if r.returncode:
        raise AssertionError(r.stderr[-1500:])
    out = json.loads(r.stdout)

    def shown(c, s, z):
        return [["count", c], ["speed", s], ["size", z]]
    want = dict(hidden_at_load=["extra", "fade"], hidden_in_beads=["life", "motion", "threshold"], labels_too=True, drift=[128, 72], beads=[96, 54], first=shown(100, 0.25, 0.016), back=shown(500, 0.5, 0.01), same=[],
                again=shown(64, 0.25, 0.016), saved=[500, 0.5, 0.01, 64, 0.25, 0.016], restored=shown(20, 2, 0.03))
    for key, value in want.items():
        note(key, out[key])
        check(f"{key} (0 = as expected)", bad(out[key] == value), 0)


# ---- the center map (tasks_map.md, T026) -------------------------------------------------------------------------------
def squares(shot):
    """(n, 9): slot, center x, y, half width, half height, R, G, B, A.  Frame heights, y down."""
    return np.array(shot["squares"], float).reshape(-1, 9)


def check_squares(name, sq, aspect, at):
    """at: slot -> (x, y) of its dot."""
    want = np.array([at[int(s)] for s in sq[:, 0]])
    check(f"{name}: square center from its dot", np.abs(sq[:, 1:3] - want).max(), 1e-5)
    check(f"{name}: width against height", np.abs(sq[:, 3] - sq[:, 4]).max(), 1e-5)
    check(f"{name}: color R, G from the center (x / aspect, y)", np.abs(sq[:, 5:7] - want / [aspect, 1]).max(), 1e-5)
    check(f"{name}: color B from the half width", np.abs(sq[:, 7] - sq[:, 3]).max(), 1e-5)
    check(f"{name}: color A from 1", np.abs(sq[:, 8] - 1).max(), 0)


def test_map_drift_squares():
    for name, aspect in (("16:9", WIDE), ("9:16", TALL)):
        f = field(aspect, [ring(aspect, aspect / 2, 0.3, 0.2)])          # above the middle: a flipped y would show
        s = play([f], 90, [89], aspect=aspect, count=300, motion=0, mark=0.1, life=1)["shots"][89]
        d, sq = dots(s), squares(s)
        check(f"{name}: enough squares (0 = yes)", bad(len(sq) > 100), 0)
        check_squares(name, sq, aspect, {int(r[0]): r[2:4] for r in d})
        fade = {int(r[0]): max(0, min(1, r[4] / 0.15, (r[5] - r[4]) / 0.2)) for r in d}
        check(f"{name}: half width from half of Mark times the dot's fade", max(abs(r[3] - 0.05 * fade[int(r[0])]) for r in sq), 1e-5)
        check(f"{name}: some are fading, some full (0 = yes)", bad(sq[:, 3].min() < 0.04 and sq[:, 3].max() > 0.0499), 0)


def test_map_beads_squares():
    import tf_author_mirror as am
    s = beads([authored(am.DEFAULT, 0)], mark=0.1, count=200, fade=0.12)["shots"][3]
    d, sq = np.array(s["dots"]), squares(s)
    check("enough squares (0 = yes)", bad(len(sq) > 150), 0)
    check_squares("beads", sq, WIDE, {int(r[0]): r[2:4] for r in d})
    check("half width from half of Mark times the dot's fade", max(abs(r[3] - 0.05 * d[int(r[0]), 4]) for r in sq), 1e-5)


def test_map_follows_motion_and_mark_0_is_empty():
    frames = [field(WIDE, []), field(WIDE, [level(WIDE, 0.5)])]
    check("squares on a still edge at Motion 1", len(squares(play(frames, 300, [299], motion=1, mark=0.1, count=100)["shots"][299])), 0)
    for mode, f in (("drift", field(WIDE, [level(WIDE, 0.5)])), ("beads", along_one_way())):
        off = play([f], 30, [29], mode=mode, count=100, mark=0)["shots"][29]
        on = play([f], 30, [29], mode=mode, count=100, mark=0.1)["shots"][29]
        check(f"{mode}: squares at Mark 0", len(squares(off)), 0)
        check(f"{mode}: squares at Mark 0.1 (0 = some)", bad(len(squares(on)) > 0), 0)
        check(f"{mode}: the dots' own corners changed by Mark", np.abs(np.array(on["corners"]) - off["corners"]).max(), 0)


def test_map_is_sent_only_while_on():
    """The script's Max side: outlets 5 and 6 stay quiet at Mark 0, run while it is over 0, and send one empty frame as it
    goes back to 0."""
    if not shutil.which("node"):
        skip("node not installed")
    program = """
const fs = require("fs"), vm = require("vm");
let sent = [], made = 0;
const held = {};
class JitterMatrix { constructor() { this.name = "m" + made++; } copyarraytomatrix(a) { held[this.name] = a.every(x => x === 0); } freepeer() {} }
const box = { outlet: (n, ...a) => sent.push([n, ...a]), notifyclients: () => {}, JitterMatrix };
vm.createContext(box);
vm.runInContext(fs.readFileSync(process.argv[1], "utf8"), box);
const run = s => vm.runInContext(s, box);
run("dim(1280, 720); count(10)");
const frame = () => { sent = []; run("bang()"); return sent.filter(m => m[0] === 5 || m[0] === 6).map(m => [m[0], held[m[2]]]); };
const out = { never: frame() };
run("mark(0.05)"); out.on = frame().map(m => m[0]); out.on2 = frame().map(m => m[0]);
run("mark(0)"); out.off = frame(); out.after = frame();
process.stdout.write(JSON.stringify(out));
"""
    js = Path(__file__).resolve().parents[3] / "package/javascript/f_tf_tracer.js"
    r = subprocess.run(["node", "-e", program, str(js)], capture_output=True, text=True)
    if r.returncode:
        raise AssertionError(r.stderr[-1500:])
    out = json.loads(r.stdout)
    want = dict(never=[], on=[6, 5], on2=[6, 5], off=[[6, out["off"][0][1] if out["off"] else None], [5, True]], after=[])
    for key, value in want.items():
        note(key, out[key])
        check(f"{key} (0 = as expected)", bad(out[key] == value), 0)


# ---- links between dots (tasks_links.md, T031) -------------------------------------------------------------------------
LINKER = """
const fs = require("fs"), vm = require("vm");
const box = {};
vm.createContext(box);
vm.runInContext(fs.readFileSync(process.argv[1], "utf8") + "\\nthis.K = { makeLinker, control };", box);
const linker = box.K.makeLinker(16 / 9);
const out = JSON.parse(fs.readFileSync(0, "utf8")).map(step => {
    const opts = {};
    for (const k of ["bonds", "link", "snap"]) opts[k] = box.K.control(k, step[k]);
    const n = step.dots.length, [x, y, dx, dy, f] = [0, 1, 2, 3, 4].map(c => Float32Array.from(step.dots, d => d[c]));
    linker.run(opts, n, x, y, dx, dy, f, Int32Array.from(step.dots, d => d[5]));
    const V = new Float32Array(n * 63), C = new Float32Array(n * 84);
    linker.draw(step.size, n * 12, n, V, C);
    return { links: Array.from({ length: linker.n }, (_, k) => [linker.A[k], linker.B[k]]),
        corners: Array.from(V.subarray(n * 36)), alpha: Array.from(C.subarray(n * 48)).filter((v, i) => i % 4 === 3) };
});
process.stdout.write(JSON.stringify(out));
"""


def linker(*steps):
    """Each step: dict(dots=[dot(..)], bonds, link, snap, size), run in order by one linker."""
    if not shutil.which("node"):
        skip("node not installed")
    js = Path(__file__).resolve().parents[3] / "package/javascript/f_tf_tracer.js"
    r = subprocess.run(["node", "-e", LINKER, str(js)], input=json.dumps(list(steps)), capture_output=True, text=True)
    if r.returncode:
        raise AssertionError(r.stderr[-1500:])
    return json.loads(r.stdout)


def dot(x, y, f=1.0, born=1, way=0.0):
    """A dot whose line runs at `way` degrees."""
    return [x, y, float(np.cos(np.radians(way))), float(np.sin(np.radians(way))), f, born]


def step(dots, bonds=0, link=0.1, snap=3, size=0.01):
    return dict(dots=dots, bonds=bonds, link=link, snap=snap, size=size)


def pair(gap, **kw):
    """Two dots one above the other, so sideways to their level lines."""
    return step([dot(0.5, 0.2), dot(0.5, 0.2 + gap)], **kw)


def test_link_forms_inside_link_and_not_outside():
    check("links just inside Link", abs(len(linker(pair(0.099))[0]["links"]) - 1), 0)
    check("links just outside Link", len(linker(pair(0.101))[0]["links"]), 0)
    check("links with a hidden dot", len(linker(step([dot(0.5, 0.2), dot(0.5, 0.25, f=0)]))[0]["links"]), 0)
    check("links at a tiny Link", len(linker(pair(0.05, link=1e-5))[0]["links"]), 0)


def test_across_refuses_a_dot_ahead():
    def at(deg, way_b=0.0, bonds=1):
        t = np.radians(deg)
        return len(linker(step([dot(0.5, 0.3), dot(0.5 + 0.08 * np.cos(t), 0.3 + 0.08 * np.sin(t), way=way_b)], bonds=bonds))[0]["links"])
    check("Across: links to a dot ahead", at(0), 0)
    check("Across: links at 55 degrees", at(55), 0)
    check("Across: links at 65 degrees", abs(at(65) - 1), 0)
    check("Across: links when only one of the two is sideways", at(90, way_b=90), 0)
    check("Any: links to a dot ahead", abs(at(0, bonds=0) - 1), 0)
    held = linker(step([dot(0.5, 0.3), dot(0.5, 0.38)], bonds=1), step([dot(0.5, 0.3), dot(0.62, 0.3)], bonds=1))
    check("a held link may turn to lie ahead", abs(len(held[1]["links"]) - 1), 0)


def test_link_holds_past_link_and_breaks_past_snap():
    out = linker(pair(0.08), pair(0.29), pair(0.31), pair(0.29))
    check("links held at 0.29 (Link 0.1, Snap 3)", abs(len(out[1]["links"]) - 1), 0)
    check("links past 0.3", len(out[2]["links"]), 0)
    check("broken links do not come back beyond Link", len(out[3]["links"]), 0)


def test_link_goes_with_its_dot():
    def then(**change):
        return len(linker(pair(0.08), step([dot(0.5, 0.2), dot(0.5, 0.4, **change)]))[1]["links"])
    check("links held to the same dot", abs(then() - 1), 0)
    check("links after rebirth", then(born=2), 0)
    check("links after it is hidden", then(f=0), 0)
    fewer = linker(pair(0.08), step([dot(0.5, 0.2)]))
    check("links after Count drops the dot", len(fewer[1]["links"]), 0)


def test_at_most_three_links_a_dot():
    rng = np.random.default_rng(5)
    crowd = [dot(0.5 + x, 0.5 + y) for x, y in rng.uniform(-0.02, 0.02, (60, 2))]
    out = linker(step(crowd), step(crowd))
    for s in out:
        degree = np.bincount(np.array(s["links"]).ravel(), minlength=60)
        check("most links on one dot", degree.max(), 3)
        check("a pair linked twice", len(s["links"]) - len({tuple(sorted(p)) for p in s["links"]}), 0)
    star = [dot(0.5, 0.5)] + [dot(0.5 + r, 0.5) for r in (0.09, 0.02, -0.07, -0.03, 0.05)]
    mates = sorted(b for a, b in linker(step(star))[0]["links"] if a == 0)
    check("the nearest three are taken first (0 = yes)", bad(mates == [2, 4, 5]), 0)


def test_links_are_cleared_by_bonds_and_link_0():
    for name, change in (("Bonds", dict(bonds=1)), ("Link 0", dict(link=0))):
        out = linker(pair(0.08), pair(0.2), pair(0.2, **change), pair(0.2))
        check(f"{name}: held before (0 = yes)", bad(len(out[1]["links"]) == 1), 0)
        check(f"{name}: links after the change", len(out[2]["links"]), 0)
        check(f"{name}: links after going back", len(out[3]["links"]), 0)


def test_link_stroke():
    s = linker(pair(0.05, size=0.01, link=0.1, snap=3))[0]
    q = np.array(s["corners"]).reshape(-1, 3)[:6]
    width = abs(q[0, 0] - q[1, 0]) / 2 * WIDE          # the link is upright, so its width is along x
    near = 0.05 / 0.3
    check("width: 0.35 of the dot, thinned by stretch", abs(width - 0.01 * 0.35 * (1 - 0.5 * near)), 1e-6)
    check("alpha: faded by stretch", abs(s["alpha"][0] - (1 - 0.85 * near ** 2)), 1e-6)
    faint = linker(step([dot(0.5, 0.2, f=0.4), dot(0.5, 0.25)]))[0]
    check("no brighter than the fainter dot", max(0, max(faint["alpha"]) - 0.4), 1e-6)


def test_links_in_both_modes():
    import tf_author_mirror as am
    # Beads on the authored default: on straight level lines no dot is sideways of another within Link
    cases = (("drift", field(WIDE, [ring(WIDE, 0.9, 0.5, 0.3)]), 600), ("beads", authored(am.DEFAULT, 0), 400))
    for mode, f, count in cases:
        kw = dict(mode=mode, count=count, room=21, motion=0)
        off = play([f], 30, [29], link=0, **kw)["shots"][29]
        check(f"{mode}: links at Link 0", len(off["links"]), 0)
        check(f"{mode}: area written past the dots at Link 0", np.abs(off["corners"][count * 36:]).max(), 0)
        for bonds in (0, 1):
            on = play([f], 30, [29], link=0.05, bonds=bonds, **kw)["shots"][29]
            v = np.array(on["corners"])
            drawn_ = v[count * 36:].reshape(-1, 18)
            note(f"{mode}, bonds {bonds}: links", len(on["links"]))
            check(f"{mode}, bonds {bonds}: draws links (0 = yes)", bad(len(on["links"]) > 5 and drawn_.any(1).sum() == len(on["links"])), 0)
            check(f"{mode}, bonds {bonds}: corners finite (0 = yes)", bad(np.isfinite(v).all()), 0)
            check(f"{mode}, bonds {bonds}: the dots' own corners changed", np.abs(v[:count * 36] - off["corners"][:count * 36]).max(), 0)
    for link, snap in ((0.3, 1), (0.3, 8), (0.001, 8)):
        s = play([cases[0][1]], 20, [19], count=8000, room=21, link=link, snap=snap)["shots"][19]
        check(f"Link {link}, Snap {snap}: corners finite (0 = yes)", bad(s["finite"]), 0)


def test_link_max_side():
    """The mesh holds 21 corners a dot only while Link is over 0; a change of Mode or shape, or no tensor, drops the links;
    timing reports them."""
    if not shutil.which("node"):
        skip("node not installed")
    program = """
const fs = require("fs"), vm = require("vm");
let sent = [], sizes = [], now = 1000;
class JitterMatrix {
    constructor(a, b, n) {
        if (n === undefined) { Object.assign(this, { planecount: 4, type: "float32", dim: [128, 72] }); return; }
        this.name = "m" + n; sizes.push(n);
    }
    copyarraytomatrix() {} freepeer() {}
    copymatrixtoarray(raw) {                        // a level edge across the middle
        for (let k = 0; k < 128 * 72; k++) { const y = (k / 128) | 0; raw.set([1, 0, 0.5, y >= 35 && y <= 37 ? 1 : 0], 4 * k); }
    }
}
const box = { outlet: (n, ...a) => sent.push([n, ...a]), notifyclients: () => {}, JitterMatrix, Date: { now: () => now } };
box.patcher = { getnamed: () => null };
vm.createContext(box);
vm.runInContext(fs.readFileSync(process.argv[1], "utf8"), box);
const run = s => vm.runInContext(s, box);
const frames = n => { for (let i = 0; i < n; i++) { run('jit_matrix("grid")'); now += 16; run("bang()"); } };
const held = () => run("sim.linker.n");
const mesh = () => sizes.filter(n => n === 500 * 12 || n === 500 * 21).map(n => n / 500);
const out = {};
run("dim(1280, 720); count(500); motion(0)"); frames(20); out.off = [mesh(), held()];
sizes = []; run("link(0.05); snap(4); bonds(0)"); frames(20); out.on = [mesh(), held() > 20];
out.opts = [run("opts.link"), run("opts.snap"), run("opts.bonds")];
sent = []; run("timing(1)"); now += 5000; run("bang()");
const line = sent.find(m => m[0] === 3); out.timing = line[line.indexOf("links") + 1] === held();
run("connected(0)"); out.unpatched = held(); run("connected(1)"); frames(20);
run("dim(720, 720)"); out.shape = held(); run("dim(1280, 720)"); frames(20);
out.before_mode = held() > 20; run("mode(1)"); out.mode = held();
run("mode(0)"); frames(20); sizes = []; run("link(0)"); frames(1); out.back = [mesh(), held()];
run("link(9); snap(0); bonds(7)"); out.clamped = [run("opts.link"), run("opts.snap"), run("opts.bonds")];
process.stdout.write(JSON.stringify(out));
"""
    js = Path(__file__).resolve().parents[3] / "package/javascript/f_tf_tracer.js"
    r = subprocess.run(["node", "-e", program, str(js)], capture_output=True, text=True)
    if r.returncode:
        raise AssertionError(r.stderr[-1500:])
    out = json.loads(r.stdout)
    want = dict(off=[[12, 12], 0], on=[[21, 21], True], opts=[0.05, 4, 0], timing=True, unpatched=0, shape=0,
                before_mode=True, mode=0, back=[[12, 12], 0], clamped=[0.3, 1, 1])
    for key, value in want.items():
        note(key, out[key])
        check(f"{key} (0 = as expected)", bad(out[key] == value), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
