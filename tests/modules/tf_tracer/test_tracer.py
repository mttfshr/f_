"""
test_tracer.py -- f_tf_tracer offline (tasks T011, T012): the shipped script's Drift math (package/javascript/f_tf_tracer.js, run in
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


def play(fields, frames, shots, aspect=WIDE, moved=(), seed=7, dt=DT, **opts):
    if not shutil.which("node"):
        skip("node not installed")
    with tempfile.TemporaryDirectory() as tmp:
        np.stack(fields).astype(np.float32).tofile(f"{tmp}/fields.bin")
        job = dict(fields=f"{tmp}/fields.bin", aspect=aspect, seed=seed, dt=dt, opts=opts, frames=frames, shots=list(shots), moved=list(moved))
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


if __name__ == "__main__":
    sys.exit(run(globals()))
