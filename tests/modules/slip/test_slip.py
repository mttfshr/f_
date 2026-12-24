"""
test_slip.py -- f_slip offline (tasks T004 to T006): the shipped script (package/javascript/f_slip.js, run in Node) against the
Python lock, its limits from the spec, and the NumPy mirror of the picture stages.  Nothing here runs Max.

Run:  tests/run.sh -q tests/modules/slip/test_slip.py
"""
import functools
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np

from harness import check, note, run, skip  # noqa: E402

import slip_mirror as m
from gpu_sim import F32

SCRIPT = Path(__file__).with_name("run_script.js")
ROWS, PX = 540, 960                 # shifts are judged in pixels of a 960-wide picture, as in the offline tests
VIDEOS = {"flat": [[[.5] * ROWS, [.5] * ROWS]], "black": [[[0.] * ROWS, [0.] * ROWS]]}


def bad(cond):
    return 0.0 if cond else 1.0


def node(jobs, **videos):
    """Runs the jobs in the script.  A job names its video: one of VIDEOS, video(kind), or one passed in here."""
    if not shutil.which("node"):
        skip("node not installed")
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        names = {j["strips"] for j in jobs if j["strips"]}
        json.dump({"videos": {n: videos.get(n) or VIDEOS.get(n) or video(n) for n in names}, "jobs": jobs}, f)
    try:
        r = subprocess.run(["node", str(SCRIPT), f.name], capture_output=True, text=True)
    finally:
        os.unlink(f.name)
    if r.returncode:
        raise AssertionError(r.stderr[-800:])
    return json.loads(r.stdout)


@functools.lru_cache(None)
def video(kind, secs=16):
    """Two made-up videos as brightness strips, 30 a second: soft bars that drift and flicker.  Stand-ins: real footage is not in the repo."""
    rng = np.random.default_rng({"a": 1, "b": 2}[kind])
    y, out = np.arange(ROWS) / ROWS, []
    n = 9
    c, w, a, v, f, p = rng.random(n), rng.uniform(.03, .2, n), rng.uniform(-.4, .4, n), rng.uniform(-.12, .12, n), rng.uniform(.1, 1.2, n), rng.random(n) * 6.3
    for i in range(secs * 30):
        t = i / 30
        bars = sum(a[j] * (.6 + .4 * np.sin(6.3 * f[j] * t + p[j])) / (1 + np.exp((np.abs((y - c[j] - v[j] * t + .5) % 1 - .5) - w[j]) * 80)) for j in range(n))
        e = np.clip(.45 + bars + .03 * np.sin(40 * y + 3 * t), 0, 1)
        out.append([np.round(e, 4).tolist(), np.round(np.clip(.45 + .5 * bars, 0, 1), 4).tolist()])
    return out


def job(fps=60, secs=1, **k):
    k.setdefault("strips", "flat")
    return dict(dict(fps=fps, frames=int(round(secs * fps)), warm=400), **k)


# ---- the lock: T004 ----------------------------------------------------------------------------------------------

def test_same_shifts_as_the_python():
    cases = [(0, .5, .3, 0, 0), (.5, .5, .7, .65, .4), (1, .25, .7, 1, .8), (.75, 0, 1, 1, 0), (.25, 1, .3, .4, -1), (.5, .5, 0, .1, 0), (.5, .5, .3, .2, 0)]
    v, frames, jobs, want, slips = video("a"), 90, [], [], 0
    for fps in (30, 60):
        for c in cases:
            kw = dict(zip(("grip", "damping", "pull", "detune", "roll"), c))
            jobs.append(job(fps, strips="a", keep=1, at={"0": list(kw.items()), "15": [["hit"]], "60": [["hit", .7, -1]]}, frames=frames))      # controls after the warm-up, so the lock starts at rest
            s, r = m.Lock(fps), []
            for i in range(frames):
                if i == 15: s.hit()
                if i == 60: s.hit(-.7)
                r.append(s.frame(*[np.array(a, F32).astype(float) for a in v[i]], **kw))
            want.append(r)
    off = roll = 0.
    for r, w in zip(node(jobs), want):
        d = np.array(r["S"]) - np.array([a for a, _ in w]); off = max(off, np.abs(d - np.round(d)).max()); slips += sum(r["laps"])
        d = np.array(r["roll"]) - np.array([b for _, b in w]); roll = max(roll, np.abs(d - np.round(d)).max())
    note("slips in these runs", slips)
    check("rows, widths", off, 1e-6)
    check("roll, heights", roll, 1e-9)


def test_still_when_locked():
    for r, g in zip(node([job(secs=10, set=dict(grip=g), whole=1) for g in (0, .5, 1)]), (0, .5, 1)):
        check(f"shift and roll with nothing disturbing it, Grip {g}", max(max(r["widest"]), max(map(abs, r["roll"]))), 0)


def recovery(r, fps, start):
    s = np.abs(np.array(r["S"]))[start:].ravel() * PX
    k = np.nonzero(s > 1)[0]
    return (k[-1] + 1) / (ROWS * fps) if len(k) else 0.


def test_recovery_range_and_frame_rate():
    grips, rates = (0, .5, 1), (30, 60)
    res = node([job(f, 6, set=dict(grip=g), at={"0": [["hit"]]}, keep=1, whole=1) for g in grips for f in rates])
    t = np.array([recovery(r, f, 0) for r, f in zip(res, rates * 3)]).reshape(3, 2)
    note("seconds at 30 and 60 frames a second, Grip 0, .5, 1", np.round(t, 3).tolist())
    check("weakest Grip against strongest, at least 10 to 1 (0 = yes)", bad(t[0, 1] >= 10 * t[2, 1]), 0)
    check("30 against 60 frames a second", np.abs(t[:, 0] / t[:, 1] - 1).max(), .02)


DIAL = np.arange(0, 1.001, .025)


@functools.lru_cache(None)
def slips(kind, grip, damping=.5, dial=tuple(DIAL), secs=26):
    """Slips a second at each Detune, Pull .3, the first 6 s left out"""
    return np.array([sum(r["laps"][360:]) / (secs - 6) for r in node([job(60, secs, warm=0, hold=2, strips=kind,
                    set=dict(grip=grip, damping=damping, pull=.3, detune=float(d))) for d in dial])])


def test_now_and_then_zone():
    for kind in "ab":
        r = slips(kind, .5); z = (r >= .1) & (r <= 1.2)
        note(f"video {kind}: share of the Detune dial that slips .1 to 1.2 times a second", round(z.mean(), 3))
        check(f"video {kind}: at least 15% (0 = yes)", bad(z.mean() >= .15), 0)


def test_grip_catches():
    """D6: slipping at Grip .5, held at .75, slipping again back at .5"""
    for kind in "ab":
        res = node([job(60, 45, warm=0, hold=2, strips=kind, set=dict(grip=.5, pull=.3, detune=d), at={"1200": [["grip", .75]], "1800": [["grip", .5]]}) for d in (.7, .8, .9)])
        for r, d in zip(res, (.7, .8, .9)):
            a, b, c = sum(r["laps"][:1200]), sum(r["laps"][1320:1800]), sum(r["laps"][1800:])
            note(f"video {kind}, Detune {d}: slips before, held, after", [a, b, c])
            check("caught, and only then (0 = yes)", bad(a > 0 and b == 0 and c > 0), 0)


def test_detune_breaks_a_strong_grip():
    """D7, at Damping .5"""
    for kind in "ab":
        check(f"video {kind}: full Detune slips at least once a second at Grip .75 (0 = yes)", bad(slips(kind, .75, dial=(1.,))[0] >= 1), 0)
        check(f"video {kind}: slips at Grip 1, any Detune", slips(kind, 1, dial=(.6, .8, .9, 1.)).max(), 0)


# ---- the picture's pull: T005 ------------------------------------------------------------------------------------

def test_two_pictures_bend_differently():
    for p in (.3, .7):
        a, b = (np.array(r["S"])[180:].ravel() for r in node([job(60, 14, warm=0, hold=2, strips=k, set=dict(pull=p), keep=1) for k in "ab"]))
        note(f"Pull {p}: size of the bends, px", [round(float(np.sqrt((x * x).mean()) * PX), 1) for x in (a, b)])
        check(f"alike at Pull {p}", abs(np.corrcoef(a, b)[0, 1]), .3)


def test_black_or_no_picture_gives_no_pull():
    for name, s in (("black", "black"), ("none", None)):
        r = node([job(secs=3, set=dict(pull=1), strips=s)])[0]
        check(f"shift, {name}", max(max(r["widest"]), max(map(abs, r["roll"]))), 0)
    r = node([job(secs=3, set=dict(pull=1), strips="black", at={"30": [["hit"]]})])[0]
    check("a hit still works on black (0 = yes)", bad(max(r["widest"]) > .2), 0)


def test_five_minutes_at_every_corner():
    v = [[list(e), list(w)] for e, w in video("a")[::10]]
    v[7][0][100] = None; v[9][1][ROWS - 5] = None; v[11][0][3] = 1e9; v[13][0][50] = -5     # None arrives as not-a-number
    jobs = []
    for k in range(32):
        g, d, p, t, r = (float(k >> j & 1) for j in range(5))
        at = {str(i): [["hit", 2, 1 if i % 90 else -1]] + ([["wait", 4000]] if i % 1800 == 0 else []) for i in range(45, 9000, 45)}
        jobs.append(job(30, 300, warm=0, strips="rough", set=dict(grip=g, damping=d, pull=p, detune=t, roll=r), at=at, whole=1))
    res = node(jobs, rough=v)
    check("values not finite", sum(r["bad"] for r in res), 0)
    note("widest shift, widths", round(max(max(r["widest"]) for r in res), 2))
    check("roll stays within half a height (0 = yes)", bad(max(max(map(abs, r["roll"])) for r in res) <= .5), 0)
    note("ms per frame, Node", round(float(np.mean([r["ms"] for r in res])), 4))


def test_no_seam_between_rows():
    r = node([job(60, 5, set=dict(detune=1, grip=.5), keep=1)])[0]
    s = np.array(r["S"])
    check("the picture did slip (0 = yes)", bad(sum(r["laps"]) > 5), 0)
    check("largest step between neighboring rows, widths", np.abs(np.diff(s, axis=1)).max(), .01)


# ---- the picture stages: T006 ------------------------------------------------------------------------------------

def picture(h, w, seed=3):
    return np.random.default_rng(seed).random((h, w, 4)).astype(F32)


SIZES = ((270, 480), (540, 700), (720, 1280), (1080, 608))


def test_move_leaves_a_locked_picture_alone():
    for h, w in SIZES:
        im = picture(h, w)
        check(f"{w} x {h}, all channels", np.abs(m.move(im, np.zeros(ROWS), 0) - im).max(), 0)


def test_move_whole_pixels_and_whole_widths():
    im = picture(270, 512)                      # 512: a pixel is an exact float
    for px in (1, -37, 256):
        check(f"{px} px", np.abs(m.move(im, np.full(ROWS, px / 512), 0) - np.roll(im, px, 1)).max(), 1e-6)
        check(f"{px} px and three widths", np.abs(m.move(im, np.full(ROWS, px / 512 - 3), 0) - np.roll(im, px, 1)).max(), 1e-6)
    im = picture(256, 480)
    check("roll by 40 rows shows row y + 40", np.abs(m.move(im, np.zeros(ROWS), 40 / 256) - np.roll(im, -40, 0)).max(), 1e-6)


def test_move_matches_the_spike():
    """shift() of ideas/sync_loss_spike.py, the code behind the clip, at its size"""
    h, w = 540, 960
    im = picture(h, w); off = .3 * np.sin(np.arange(h) / 60) + .0007 * np.arange(h); roll = .1234
    y = (np.arange(h) + roll * h) % h; y0 = y.astype(int); fy = (y - y0)[:, None, None]
    a = im[y0] * (1 - fy) + im[(y0 + 1) % h] * fy
    x = (np.arange(w) - off[:, None] * w) % w; x0 = x.astype(int) % w; fx = (x - np.floor(x))[..., None]; i = np.arange(h)[:, None]
    check("against the spike", np.abs(m.move(im, off, roll) - (a[i, x0] * (1 - fx) + a[i, (x0 + 1) % w] * fx)).max(), 2e-3)


def test_map_is_the_shift_that_was_used():
    h, w = 1080, 608
    strip = np.linspace(-1.7, 2.4, ROWS)        # passes whole widths
    x = (np.arange(w) + .5) / w
    im = np.ones((h, w, 4), F32) * (.5 + .4 * np.cos(2 * np.pi * x))[None, :, None].astype(F32)
    f = (m.move(im, strip, 0)[..., 0] * np.exp(2j * np.pi * x)).sum(1)
    d = np.angle(f) / (2 * np.pi) - (m.shiftmap(strip, h, w)[:, 0, 0] - .5)
    check("shift read off the moved picture against outlet 1, widths", np.abs(d - np.round(d)).max(), 1e-4)
    g = m.shiftmap(strip, h, w)[..., 0]
    check("map stays in 0 to 1 (0 = yes)", bad(g.min() >= 0 and g.max() <= 1), 0)
    check("no shift is 0.5", np.abs(m.shiftmap(np.zeros(ROWS), 90, 160)[..., :3] - .5).max(), 0)


def test_edge_reads_the_right_places():
    for h, w in SIZES:
        y, x = np.mgrid[:h, :w]; v = (y + .5) / h; u = (x + .5) / w
        im = np.ones((h, w, 4), F32); im[..., :3] = (.5 + .3 * np.sin(9 * v) + .15 * np.sin(5 * u))[..., None]
        e = m.edge(im); cy = (np.arange(ROWS) + .5) / ROWS
        right = .5 + .3 * np.sin(9 * cy) + .15 * (np.cos(5 * .875) - np.cos(5)) / (5 * .125)
        whole = .5 + .3 * np.sin(9 * cy) + .15 * (1 - np.cos(5)) / 5
        check(f"{w} x {h}, right eighth", np.abs(e[:, 0, 0] - right).max(), .01)
        check(f"{w} x {h}, whole row", np.abs(e[:, 0, 1] - whole).max(), .01)
    im = np.zeros((1080, 1920, 4), F32); im[:, :1680, :3] = 1
    check("the rest of the row does not leak into the right eighth", m.edge(im)[..., 0].max(), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
