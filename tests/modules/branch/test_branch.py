"""
test_branch.py -- f_branch offline (tasks T005 to T010): the shipped script (package/javascript/f_branch.js and f_lines.js, run in Node) against
the one it came from, its limits from .specify/stable/f_branch/spec.md, and its meshes against the NumPy mirror.  Nothing here runs Max.

Run:  tests/run.sh -q tests/modules/branch/test_branch.py
The camera and handheld clips are local files (scratch/experiments/look/speed/, not in git); without them those checks are left out, and a note says so.
"""
import functools
import json
import os
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np

from harness import check, note, run, skip  # noqa: E402

sys.path.insert(0, str(Path(__file__).parent))
import branch_mirror as m

SCRIPT = Path(__file__).with_name("run_script.js")
WIDE, SQUARE, TALL = 16 / 9, 1., 9 / 16
SEGMENTS, REACHED, DARK, LONG, YOUNG, LIT = range(6)            # the columns of run_script.js look()


def bad(cond):
    return 0.0 if cond else 1.0


def node(jobs):
    if not shutil.which("node"):
        skip("node not installed")

    def one(j):
        r = subprocess.run(["node", str(SCRIPT), json.dumps(j)], capture_output=True, text=True)
        if r.returncode:
            raise AssertionError(r.stderr[-800:])
        out = json.loads(r.stdout)
        if out.get("missing"):
            note("clip not on this machine, left out", j["clip"])
        elif "rows" in out:
            out["rows"] = np.array(out["rows"], float)
        return out
    with ThreadPoolExecutor(6) as pool:
        return list(pool.map(one, jobs))


def play(aspect=WIDE, fps=60, secs=60, clip="sweep", **k):
    k["at"] = {str(s): v for s, v in k.get("at", {}).items()}
    return dict(do="play", aspect=aspect, fps=fps, secs=secs, clip=clip, **k)


# ---- growth: T005, T007 ------------------------------------------------------------------------------------------

def test_same_tree_as_the_spike():
    for clip, r in zip(("sweep", "flash", "camera", "handheld"), node([dict(do="same", clip=c, frames=900) for c in ("sweep", "flash", "camera", "handheld")])):
        if r.get("missing"): continue
        note(f"{clip}: most segments", r["most"])
        check(f"{clip}: segment count differs by", r["count"], 0)
        check(f"{clip}: segments apart by, frame heights", r["place"], 1e-12)


@functools.lru_cache(None)
def clips():
    names = [(c, f) for c in ("sweep", "camera", "handheld") for f in (30, 60)]
    return [(c, f, r) for (c, f), r in zip(names, node([play(clip=c, fps=f, secs=120, set=dict(density=.35 if c == "handheld" else .5)) for c, f in names])) if not r.get("missing")]


def test_follows_the_light():
    for c, f, r in clips():
        R, name = r["rows"][30:], f"{c} at {f}"                  # ten rows a second, from 3 s
        h = len(R) // 2
        check(f"{name}: faults", r["bad"], 0)
        check(f"{name}: bright points reached, short of .7", max(0, .7 - np.median(R[:, REACHED])), 0)
        check(f"{name}: tips in the dark", np.median(R[:, DARK]), .15)
        note(f"{name}: reached, segments (median, most in each half), script ms (median, worst)", [round(float(v), 2) for v in (np.median(R[:, REACHED]), np.median(R[:, SEGMENTS]), R[:h, SEGMENTS].max(), R[h:, SEGMENTS].max(), r["ms"], r["worst"])])
        if c == "sweep":                                         # the camera clips are shorter than two minutes and do not repeat
            check(f"{name}: most segments in the second minute over the first", R[h:, SEGMENTS].max() / R[:h, SEGMENTS].max(), 1.1)
        check(f"{name}: over the limit", max(0, r["most"] - 4000), 0)


def test_handheld_thins_out_at_the_limit():
    """Spec D5: this clip wants about 6,600 segments and gets 4,000, so at the default Density it misses the 70% limit.  Lower Density, as
    the panel's note says, brings it back (above, at .35)."""
    r, = node([play(clip="handheld", fps=30, secs=120)])
    if r.get("missing"): return
    note("reached at the default Density (limit elsewhere .7)", round(float(np.median(r["rows"][30:, REACHED])), 2))
    check("not at the segment limit, so something else holds it back", bad(np.median(r["rows"][30:, SEGMENTS]) > 3900), 0)
    check("the limit is announced", bad(any("limit" in t for t in r["texts"])), 0)


def test_same_at_30_and_60():
    got = {(c, f): np.median(r["rows"][30:], 0) for c, f, r in clips()}
    for c in {c for c, _ in got}:
        a, b = got[c, 30], got[c, 60]
        check(f"{c}: segments, 30 against 60", abs(a[SEGMENTS] / b[SEGMENTS] - 1), .1)
        check(f"{c}: reached, 30 against 60", abs(a[REACHED] - b[REACHED]), .1)


def test_reaches_a_new_light_and_lets_go():
    """Story 1: dark, then a light half a second in view, then dark again."""
    r, = node([play(clip="flash", secs=9, all=True)])       # bright, dark and light by turns of 1.5 s
    R = r["rows"]
    lit, dark, gone = R[int(.5 * 60)], R[int(2.9 * 60)], R[int(5.9 * 60)]
    note("segments .5 s into the bright frame, 1.4 s after it goes", (lit[SEGMENTS], dark[SEGMENTS]))
    check("nothing grown in .5 s", bad(lit[SEGMENTS] > 50), 0)
    check("left 1.4 s after the light goes, share", dark[SEGMENTS] / R[:90, SEGMENTS].max(), .1)


def test_dark_withdraws_to_the_root():
    r, = node([play(clip="black", secs=5)])
    check("segments with no light", r["most"], 0)
    r, = node([play(clip="nan", secs=5)])
    check("a picture of nothing: faults and segments", r["bad"] + r["most"], 0)
    r, = node([play(clip=None, secs=12, at={8: [["patched", 1], ["linger", 0]]}, all=True)])
    note("lights off by patching a picture that never comes: segments held", r["rows"][-1, SEGMENTS])
    check("faults", r["bad"], 0)


def test_level_and_density():
    few, some, many = [np.median(r["rows"][40:, LIT]) for r in node([play(clip="calm", secs=8, set=dict(level=v)) for v in (.7, .3, .1)])]
    note("lit points at Level .7, .3, .1", (few, some, many))
    check("Level up does not thin", bad(few < some < many), 0)
    a, b, c = [np.median(r["rows"][40:, SEGMENTS]) for r in node([play(clip="calm", secs=8, set=dict(density=v)) for v in (.2, .5, 1)])]
    note("segments at Density .2, .5, 1", (a, b, c))
    check("Density up does not thicken", bad(a < b < c), 0)


# ---- handling: T006, T008 ----------------------------------------------------------------------------------------

def test_dragged_like_a_rope():
    for name, k in (("along the ground", {}), ("swung", dict(swing=True))):
        for f in (30, 60):
            r, = node([play(clip="calm", fps=f, secs=13, drag=[8, 10], all=True, **k)])
            R = r["rows"]
            during, after = R[8 * f:10 * f], R[11 * f]
            note(f"{name} at {f}: reached at worst during the drag, 1 s after", (round(during[:, REACHED].min(), 2), round(after[REACHED], 2)))
            check(f"{name} at {f}: longest segment over its set length", R[:, LONG].max(), 1.5)
            check(f"{name} at {f}: reached 1 s after, short of .7", max(0, .7 - after[REACHED]), 0)
            check(f"{name} at {f}: faults", r["bad"], 0)


MOVES = {"drag": dict(drag=[8, 9]), "cut near the root": dict(at={8.02: [["cut", .5, .93]]}), "cut at a light": dict(at={8.02: [["cut", .73, .5]]}),
         "cut": dict(at={8.02: [["cut"]]}), "replant": dict(at={8.02: [["replant", .15, .99]]})}


def test_every_move_shows():
    rs = node([play(clip="sweep", fps=30, secs=11, twin=8, **k) for k in MOVES.values()])
    for name, r in zip(MOVES, rs):
        d = np.array(r["diff"])
        seen = (np.argmax(d > .1) + 1) / 30 if (d > .1).any() else 99
        note(f"{name}: seen after, s; most different within 3 s", (round(seen, 2), round(d.max(), 2)))
        check(f"{name}: seen after, s", seen, .5)
        check(f"{name}: difference short of .4", max(0, .4 - d.max()), 0)
        check(f"{name}: faults", r["bad"], 0)


def test_cut_and_replant_regrow():
    for name, move in (("cut near the root", ["cut", .5, .93]), ("replant", ["replant", .2, .99])):
        for f in (30, 60):
            r, = node([play(clip="calm", fps=f, secs=12, at={8: [move]}, all=True)])
            R = r["rows"][8 * f:]
            check(f"{name} at {f}: nothing fell", bad(r["fallen"] > 50), 0)
            check(f"{name} at {f}: reached at once after, which means it was not cut off", R[0, REACHED], .5)
            back = np.argmax(R[:, REACHED] >= .7) / f if (R[:, REACHED] >= .7).any() else 99
            check(f"{name} at {f}: 70% reached again after, s", back, 2)


def test_cut_on_every_beat():
    r, = node([play(clip="calm", secs=30, at={.5 * i: [["cut"]] for i in range(1, 60)})])
    check("faults", r["bad"], 0)
    check("over the limit", max(0, r["most"] - 4000), 0)
    note("segments, median", np.median(r["rows"][:, SEGMENTS]))
    check("never grows back", bad(np.median(r["rows"][:, SEGMENTS]) > 50), 0)


# ---- unconnected, controls: T009 ---------------------------------------------------------------------------------

def test_five_minutes_unconnected():
    shapes = [(a, f) for a in (WIDE, SQUARE, TALL) for f in (30, 60)]
    for (a, f), r in zip(shapes, node([play(a, f, 300, clip=None, seed=i + 1) for i, (a, f) in enumerate(shapes)])):
        R, name = r["rows"], f"{a:.2f} at {f}"
        check(f"{name}: faults", r["bad"], 0)
        check(f"{name}: at 2 s, reached short of .7", max(0, .7 - R[19, REACHED]), 0)
        check(f"{name}: fewest segments after 2 s, short of 100", max(0, 100 - R[20:, SEGMENTS].min()), 0)
        check(f"{name}: a second without new growth", bad(R[20:, YOUNG].min() > 0), 0)
        note(f"{name}: segments median and most, script ms", (np.median(R[:, SEGMENTS]), r["most"], round(r["ms"], 2)))


ENDS = dict(speed=(0, 3), linger=(0, 5), level=(0, .9), density=(.05, 1), width=(.3, 5), reach=(2, 60), fade=(.05, 5))


def test_both_ends_of_every_control():
    jobs = [play(fps=30, secs=300, clip=None, set={k: v}) for k, ends in ENDS.items() for v in ends]
    jobs.append(play(fps=30, secs=300, clip="flash", set=dict(density=1, level=0, speed=3, linger=5, width=5)))
    rs = node(jobs)
    check("faults", sum(r["bad"] for r in rs), 0)
    check("most segments, falling ones included", max(r["most"] for r in rs), 4000)
    check("the limit is announced", bad(any("limit" in t for t in rs[-1]["texts"])), 0)


def test_speed_0_holds():
    r, = node([play(clip="sweep", secs=20, at={8: [["speed", 0]]}, still=[8.1, 20], all=True)])
    check("moved while held", r["moved"], 0)
    check("nothing to see", bad(r["rows"][-1, SEGMENTS] > 100), 0)


def test_linger_holds_both_of_two_lights():
    """Two lights trading places every half second: the fewest segments seen, as a share of the most."""
    short, long = node([play(clip="trade", secs=20, set=dict(linger=v), all=True) for v in (0, 1.5)])
    a, b = (r["rows"][600:, SEGMENTS].min() / r["rows"][600:, SEGMENTS].max() for r in (short, long))
    note("kept through a change of lights, share, Linger 0 and 1.5 s", (round(float(a), 2), round(float(b), 2)))
    check("Linger 1.5 lets go of", 1 - b, .1)
    check("Linger 0 holds as much", bad(a < .8 * b), 0)


def test_a_pause_gives_no_burst():
    """Half a minute's stop while the tree is growing: it goes on as if there had been none."""
    a, b = node([play(clip="flash", secs=1.4, all=True), play(clip="flash", secs=1.4, all=True, pause=[.5, 30])])
    x, y = a["rows"][:, SEGMENTS], b["rows"][:, SEGMENTS]
    note("most segments added in a frame, without and with the pause", (np.diff(x).max(), np.diff(y).max()))
    check("segments apart from the run without a pause, share", (np.abs(x - y) / np.maximum(x, 50)).max(), .1)
    check("still growing when it stopped", bad(x[-1] > 1.3 * x[29]), 0)


def test_messages_together():
    at = {3: [["root", .2, .9], ["root", "x", 2], ["root", 5, -3]], 3.5: [["cut", "x", 1], ["cut", "bang"], ["cut"], ["cut"]], 4: [["replant", .5, .5], ["root", .6, .6], ["cut"]], 5: [["dim", 500, 500]], 6: [["dim", 1000, 1000]],
          7: [["restart"], ["restart"], ["cut"]], 8: [["patched", 1]], 9: [["patched", 0]], 10: [["density", .05]], 11: [["density", 1], ["speed", "x"]], 12: [["timing", 1]]}
    r, = node([play(clip=None, secs=20, at=at)])
    check("faults", r["bad"], 0)
    check("no timing", bad(len(r.get("timing", [])) == 3), 0)


# ---- the pictures: T010 ------------------------------------------------------------------------------------------

def saved(**k):
    with tempfile.NamedTemporaryFile(suffix=".bin", delete=False) as f:
        pass
    try:
        r, = node([play(mesh=f.name, **k)])
        d = np.fromfile(f.name, np.float32)
    finally:
        os.unlink(f.name)
    (nb, nt, n), out = r["sizes"], []
    for size, c in ((nb * 8, 8), (nb * 252, 3), (nb * 336, 4), (nt * 8, 8), (nt * 252, 3), (nt * 336, 4), (n * 3, 3)):
        out.append(d[:size].reshape(-1, c)); d = d[size:]
    return out


def test_pictures():
    """Every outlet against every piece tried, at 3,000 pixels where something is drawn."""
    rng = np.random.default_rng(2)
    for name, a, (w, h), k, reach in (("defaults", WIDE, (640, 360), {}, 20.), ("full size, a piece falling", WIDE, (1280, 720), dict(at={5.7: [["cut", .5, .8]]}), 20.),
                                      ("tall, wide lines", TALL, (405, 720), dict(set=dict(width=3, reach=50, fade=3)), 50.)):
        S, V, C, E, TV, TC, _ = saved(clip=None, aspect=a, secs=6, **k)
        caps = dict(line=(S, m.capture(V, C, w, h)), tips=(E, m.capture(TV, TC, w, h)))
        for what in ("line", "tips", "flash", "flow"):
            P, cap = caps["tips" if what == "tips" else "line"]
            got = m.stage(what, cap, reach)
            y, x = np.nonzero(np.abs(got).max(-1) > 0 if got.ndim == 3 else got > 0)
            pick = rng.integers(0, len(y), 3000)
            y, x = y[pick], x[pick]
            e = m.error(what, P, w, h, y, x, got[y, x], reach)
            note(f"{name}, {what}: pieces, share of the frame, worst error", (len(P), round(float((np.abs(got) > 0).mean()), 3), round(float(e.max()), 3)))
            check(f"{name}, {what}: off by more than .1, share", (e > .1).mean(), .01)


def test_every_tip_has_its_dot():
    w, h = 1280, 720
    _, _, _, E, TV, TC, tips = saved(clip=None, secs=6)
    got = m.stage("tips", m.capture(TV, TC, w, h))
    inside = (tips[:, 0] > 0) & (tips[:, 0] < WIDE) & (tips[:, 1] > 0) & (tips[:, 1] < 1)
    y, x = np.floor(tips[inside, 1] * h).astype(int), np.floor(tips[inside, 0] * h).astype(int)
    v = got[y, x]
    note("tips, dimmest and brightest dot", (int(inside.sum()), round(float(v.min()), 2), round(float(v.max()), 2)))
    check("tips without a dot", (v < .35).sum(), 0)
    want = .4 + .6 * np.exp(-tips[inside, 2] / .5)
    check("brightness at a tip against its age, median error", np.median(np.abs(v - want)), .05)


def test_the_flow_runs_outward():
    S, V, C, *_ = saved(clip="calm", secs=6)
    f = m.stage("flow", m.capture(V, C, 640, 360))
    at = lambda x, y: f[int(y * 360) - 3:int(y * 360) + 4, int(x * 640) - 3:int(x * 640) + 4]
    up = f[330:350, 280:360]
    note("just above the root: mean flow, right and down", [round(float(q), 2) for q in up.reshape(-1, 2).mean(0)])
    check("just above the root the flow does not point up", bad(up[..., 1].mean() < 0), 0)
    L = np.hypot(f[..., 0], f[..., 1])
    check("longest", L.max(), 1.0001)


def test_the_flow_keeps_its_direction_on_a_wide_frame():
    """On the line of a piece at 45 degrees in pixels the vector, taken as shares of the width and height, is 45 degrees in pixels too."""
    for w, h in ((640, 360), (360, 640), (360, 360)):
        one = np.ones(1)
        v = m.STAGES["flow"](0 * one, one, one, 30 * one, 30 * one, w, h, 20., 1.).reshape(-1)
        check(f"{w} x {h}: pixels across less pixels down", abs(v[0] * w - v[1] * h) / min(w, h), 1e-6)
        check(f"{w} x {h}: the vector is there", bad(v[0] > .1), 0)


def test_no_whiskers_at_the_joints():
    """Without mesh.tuck() in f_branch.js: .021 and .029, with it .002 and .003."""
    for secs in (5, 9):
        _, V, C, *_ = saved(clip=None, aspect=SQUARE, secs=secs)
        check(f"at {secs} s: flow pixels unlike both neighbors, share", m.whiskers(m.stage("flow", m.capture(V, C, 640, 640))), .008)


def test_flash_is_new_growth():
    early, late = saved(clip="calm", secs=1, set=dict(speed=.5))[0], saved(clip="halves", secs=20)[0]
    note("newest piece while growing, and under a still picture", (round(float(early[:, 7].max()), 3), round(float(late[:, 7].max()), 4)))
    check("growing: newest piece short of 1", 1 - early[:, 7].max(), .1)
    check("settled: newest piece", late[:, 7].max(), .01)


if __name__ == "__main__":
    sys.exit(run(globals()))
