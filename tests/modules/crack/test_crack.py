"""
test_crack.py -- f_crack offline (tasks T005 to T009): the shipped script (package/javascript/f_crack.js and f_lines.js, run in Node) against the
spike it came from, its limits from .specify/stable/f_crack/spec.md, and its mesh against the NumPy mirror.  Nothing here runs Max.

Run:  tests/run.sh -q tests/modules/crack/test_crack.py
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

import crack_mirror as m

SCRIPT = Path(__file__).with_name("run_script.js")
WIDE, SQUARE, TALL = 16 / 9, 1., 9 / 16


def bad(cond):
    return 0.0 if cond else 1.0


def node(jobs):
    if not shutil.which("node"):
        skip("node not installed")

    def one(j):
        r = subprocess.run(["node", str(SCRIPT), json.dumps(j)], capture_output=True, text=True)
        if r.returncode:
            raise AssertionError(r.stderr[-800:])
        return json.loads(r.stdout)
    with ThreadPoolExecutor(6) as pool:
        return list(pool.map(one, jobs))


def play(aspect=WIDE, fps=60, secs=60, pic="lights", **k):
    at = {str(s): v for s, v in k.pop("at", {}).items()}
    return dict(do="play", aspect=aspect, fps=fps, secs=secs, pic=pic, at=at, **k)


# ---- the film: T005, T006 ----------------------------------------------------------------------------------------

def test_same_film_as_the_spike():
    base = dict(do="same", frames=1500, spacing=40, bond=.1, shrink=.1, run=.5, steer=0)
    rs = node([dict(base, seed=1), dict(base, seed=2, spacing=22, bond=.05, shrink=.2, run=.4, steer=1), dict(base, seed=3, spacing=60, run=1)])
    note("line pieces compared, most", max(r["n"] for r in rs))
    check("nets differ in size", max(r["sizes"] for r in rs), 0)
    check("points, pixels", max(r["points"] for r in rs), 1e-6)
    check("links that differ", max(r["links"] for r in rs), 0)
    check("line pieces, pixels", max(r["pieces"] for r in rs), 1e-6)


@functools.lru_cache(None)
def five_minutes():
    shapes = [(a, f) for a in (WIDE, SQUARE, TALL) for f in (30, 60)]
    return shapes, node([play(a, f, 300, marks=[5], seed=i + 1) for i, (a, f) in enumerate(shapes)])


def test_cracks_at_every_shape_and_rate():
    for (a, f), r in zip(*five_minutes()):
        h, name = np.array(r["directions"]), f"{a:.2f} at {f}"
        check(f"{name}: faults", r["bad"], 0)
        check(f"{name}: cracked at 5 s, share short of .05", max(0, .05 - r["shares"][0]), 0)
        check(f"{name}: connected, short of .7", max(0, .7 - r["connected"]), 0)
        check(f"{name}: changed over the last third, short of .25", max(0, .25 - r["changed"]), 0)
        note(f"{name}: directions, most over mean", h.max() / h.mean())


def test_directions_do_not_follow_the_net():
    rs = node([play(WIDE, 60, 40, seed=s, set=dict(spacing=24)) for s in range(11, 17)])
    for r in rs:
        h = np.array(r["directions"])
        check("busiest direction over the mean", h.max() / h.mean(), 2)


def test_same_look_at_30_and_60():
    _, rs = five_minutes()
    for i in (0, 2, 4):
        check("cracked share, 30 against 60", abs(rs[i]["dark"] / rs[i + 1]["dark"] - 1), .25)


# ---- the picture: T007 -------------------------------------------------------------------------------------------

def test_picture():
    steer, *more, heal, none = node([play(secs=60, pic="halves", seed=s, set=dict(heal=0, steer=1)) for s in range(1, 5)] + [play(secs=60), play(secs=30, pic=None)])
    for r in (steer, *more):
        check("Steer: bright cracks per dark crack", r["lit"] / r["dark"], 1 / 3)
    check("Heal: cracks left under the lights, share of those outside", heal["lit"] / heal["dark"], .02)
    check("a still picture: change over the last third", steer["changed"], .02)
    check("no picture yet: it still cracks", bad(none["share"] > .05 and not none["bad"]), 0)


def test_nothing_patched_cracks_once_and_holds():
    for r in node([play(aspect=a, fps=f, pic="black", marks=[5], seed=s) for a, f, s in ((WIDE, 60, 1), (TALL, 30, 2))]):
        check("faults", r["bad"], 0)
        check("cracked at 5 s, share short of .05", max(0, .05 - r["shares"][0]), 0)
        check("change over the last third", r["changed"], .02)


def test_a_picture_of_nothing():
    r, = node([play(secs=5, pic="nan")])
    check("faults", r["bad"], 0)


# ---- playing it: T008 --------------------------------------------------------------------------------------------

ENDS = dict(shrink=(0, .2), bond=(.01, .2), dry=(0, 1), run=(.3, 1), spacing=(16, 60), width=(.1, 3), level=(0, 1), heal=(0, 1), steer=(0, 1), reach=(2, 60), fade=(.05, 5))


def test_both_ends_of_every_control():
    jobs = [play(fps=30, secs=300, set={k: v}) for k, ends in ENDS.items() for v in ends]
    jobs.append(play(fps=30, secs=300, set=dict(spacing=16, shrink=.2, bond=.2, width=3)))
    rs = node(jobs)
    check("faults", sum(r["bad"] for r in rs), 0)
    check("most line pieces", max(r["most"] for r in rs), 6000)
    check("farthest a point strays, spacings", max(r["widest"] for r in rs), 2)
    check("the limit is announced", bad(any("limit" in t for t in rs[-1]["texts"])), 0)


def test_dry():
    marks = [39.9] + [40 + .25 * i for i in range(1, 161)]                   # on a still film: moving lights change the answer with where they are
    back = []
    for r in node([play(secs=80, pic="black", set=dict(dry=d), at={40: [["wet"]]}, marks=marks) for d in (0, .5, 1)]):
        s = r["shares"]
        back.append(next((.25 * i for i in range(3, len(s)) if s[i] >= .8 * s[0]), 99))
    note("seconds from wet to 80% cracked, Dry 0, .5, 1", back)
    check("the middle, seconds", back[1], 5)
    check("not in order", bad(back[0] > back[1] > back[2]), 0)


def test_hit():
    got = [h for r in node([dict(do="hits", seed=s, size=1, wait=.5) for s in (1, 2, 3, 4)]) for h in r]
    note("reach, hit radii", " ".join(f"{h[0]:.1f}" for h in got))
    note("reach at least 2 radii, of 12", sum(h[0] >= 2 for h in got))
    check("a star, not a hole: hits short of 3 directions, of 12", sum(h[1] < 3 for h in got), 2)
    hits = {20 + .5 * i: [["hit", (i * .618) % 1, (i * .377 + .2) % 1]] for i in range(60)}
    a, b = node([play(secs=50, seed=5, at=hits), play(secs=50, seed=5)])
    check("one every half second: cracked share over the untouched film's", a["share"] / b["share"], 2)
    check("faults", a["bad"], 0)


def test_moves_together():
    at = {5: [["shrink", .2]], 8: [["spacing", 17]], 8.1: [["spacing", 60]], 10: [["dim", 500, 500]], 12: [["dim", 1000, 1000]], 13: [["hit", .5, .5], ["wet"], ["hit", "x", 2], ["hit"], ["hit", "bang"]],
          15: [["restart"], ["restart"]], 15.05: [["dim", 1080, 1920], ["width", 3]], 18: [["shrink", "x"], ["shrink", 0]]}
    r, = node([play(secs=25, at=at, tick=.4)])
    check("faults", r["bad"], 0)
    check("frame shape and spacing at the end", abs(r["W"] - 405) + abs(r["h"] - 60), 0)


def test_restart_keeps_the_old_film_until_the_new_one_is_ready():
    marks = [9.9, 10 + 1 / 60, 10 + 2 / 60, 15]
    r, = node([play(secs=15, tick=.4, set=dict(spacing=16), at={10: [["restart"]]}, marks=marks)])
    s = r["shares"]
    note("frames before the first film", r.get("waited"))
    check("gone at once", bad(s[1] > .5 * s[0] and s[2] > .5 * s[0]), 0)
    check("new one not cracked after 5 s", bad(s[3] > .05), 0)


def test_a_new_shape_starts_over_and_a_new_size_does_not():
    marks = [9.9, 10.1, 11.9, 12.1]
    r, = node([play(secs=13, at={10: [["dim", 960, 540]], 12: [["dim", 720, 720]]}, marks=marks)])
    s = r["shares"]
    check("same shape, half the size: change of the cracked share", abs(s[1] / s[0] - 1), .1)
    check("another shape: cracked share left", s[3] / s[2], .2)


# ---- the pictures: T009 ------------------------------------------------------------------------------------------

def saved(**k):
    with tempfile.NamedTemporaryFile(suffix=".bin", delete=False) as f:
        pass
    try:
        r, = node([play(mesh=f.name, **k)])
        d = np.fromfile(f.name, np.float32)
    finally:
        os.unlink(f.name)
    n, (pw, ph), out = r["segs"], r["pic"], []
    for size in (n * 8, n * 84 * 3, n * 84 * 4, r["m"], r["m"], r["m"], pw * ph):
        out.append(d[:size]); d = d[size:]
    S, V, C, MX, MY, LIT, pic = out
    return r, S.reshape(-1, 8), V.reshape(-1, 3), C.reshape(-1, 4), MX, MY, LIT, pic.reshape(ph, pw)


def test_line_picture():
    for name, a, size, sets in (("thin", WIDE, (640, 360), {}), ("wide, uneven", WIDE, (640, 360), dict(width=3, shrink=.2)), ("tall", TALL, (405, 720), dict(width=1))):
        r, S, V, C, *_ = saved(aspect=a, secs=20, set=sets)
        got, want = m.line(m.capture(V, C, *size)), m.exact(S, *size)
        e = np.abs(got - want)
        note(f"{name}: pieces, covered share", (len(S), round(float(want.mean()), 4)))
        check(f"{name}: share of line pixels off by more than .1", (e > .1).sum() / (want > 0).sum(), .002)
        check(f"{name}: mean error over line pixels", e.sum() / (want > 0).sum(), size[1] / m.H / 32)       # radii are kept to 1/8 pixel: off by 1/32 on average


def test_flow_and_flash_picture():
    """Both against every piece tried at 4,000 pixels."""
    rng = np.random.default_rng(2)
    for name, a, (w, h), sets, reach in (("defaults", WIDE, (640, 360), {}, 20), ("far, wide", WIDE, (640, 360), dict(width=3, reach=60, fade=5), 60), ("tall", TALL, (405, 720), dict(reach=30, fade=5), 30)):
        r, S, V, C, *_ = saved(aspect=a, secs=6, pic="black", set=sets)
        v, f = m.flow(m.capture(V, C, w, h), reach)
        y, x = rng.integers(0, h, 4000), rng.integers(0, w, 4000)
        ev, ef = m.flow_error(S, w, h, reach, y, x, v[y, x], f[y, x])
        note(f"{name}: share of the frame with flow, with flash", [round(float(q), 3) for q in ((np.hypot(v[..., 0], v[..., 1]) > .05).mean(), (f > .05).mean())])
        check(f"{name}: flow off by more than .05, share", (ev > .05).mean(), .02)
        check(f"{name}: flash off by more than .05, share", (ef > .05).mean(), .02)


def test_the_flow_runs_on_along_a_crack():
    for r in node([play(secs=s, pic=p, aspect=a, seed=n) for s, p, a, n in ((20, "black", WIDE, 1), (20, "black", TALL, 2), (60, "lights", WIDE, 3))]):
        on, later = r["through"]
        note("where two cracked links meet: runs through, share", round(on, 3))
        check("does not run through, share", 1 - on, .3)
        check("runs from newer to older, share (a crack that meets an older one flows on along it)", 1 - later, .1)


def test_flash():
    """A flash when the film breaks, none when it has settled, and one where it is hit."""
    marks = [2, 24.9, 25.6, 45]
    r, = node([play(secs=45, pic="black", marks=marks, at={25: [["wet"]], 25.4: [["hit", .25, .5]]})])
    early, still, struck, after = r["fresh"]
    note("brightest piece at 2 s, settled, .2 s after a hit, settled", [round(q[0], 4) for q in r["fresh"]])
    check("breaking: brightest", 1 - early[0], .1)
    check("settled: brightest", max(still[0], after[0]), .01)
    check("hit: brightest", 1 - struck[0], .1)
    n, x, y = struck[2]
    note("new breaks after the hit, and their middle", (n, round(x), round(y)))
    check("their distance from the hit, hit radii", np.hypot(x - .25 * r["W"], y - 360) / 90, 1)


def torn(**k):
    """The film's mesh at the end of a run, with its points and links"""
    with tempfile.NamedTemporaryFile(suffix=".bin", delete=False) as f:
        pass
    try:
        r, = node([play(field=f.name, **k)])
        d = np.fromfile(f.name, np.float32)
    finally:
        os.unlink(f.name)
    out = []
    for size in (r["corners"] * 3, r["corners"] * 4, r["n"], r["n"], r["n"], r["n"], r["m"], r["m"], r["m"]):
        out.append(d[:size]); d = d[size:]
    V, C, X, Y, X0, Y0, A, B, alive = out
    return r, V.reshape(-1, 3), C.reshape(-1, 4), X, Y, X0, Y0, A.astype(int), B.astype(int), alive > 0


def test_pull_field():
    for name, a, size, sets in (("defaults", WIDE, (1280, 720), {}), ("coarse, strong", WIDE, (640, 360), dict(spacing=60, shrink=.2, bond=.01)), ("tall, fine", TALL, (405, 720), dict(spacing=20))):
        w, h = size
        r, V, C, X, Y, X0, Y0, A, B, alive = torn(aspect=a, secs=20, pic="black", set=sets)
        cap = m.capture(V, C, w, h, smooth=True)
        check(f"{name}: share of the frame without film", 1 - cap[..., 3].mean(), 0)
        i, j = np.floor(X / r["W"] * w).astype(int), np.floor(Y / m.H * h).astype(int)
        on = (i >= 0) & (i < w) & (j >= 0) & (j < h)
        got = (cap[j[on], i[on], :2] - .5) * (r["W"], m.H)
        e = np.hypot(got[:, 0] - (X - X0)[on], got[:, 1] - (Y - Y0)[on])
        note(f"{name}: at the film's points, error in pixels, median and most; pull, median", [round(float(q), 2) for q in (np.median(e), e.max(), np.median(np.hypot(X - X0, Y - Y0)[on]))])
        check(f"{name}: at the film's points, median error, pixels", np.median(e), .5)
        ux, uy = X0[B] - X0[A], Y0[B] - Y0[A]
        L, mx, my = np.hypot(ux, uy), (X[A] + X[B]) / 2, (Y[A] + Y[B]) / 2
        ux, uy = ux / L, uy / L
        v, d = m.field(cap, .3), 4                    # a low Gain, so nothing is cut to full strength
        note(f"{name}: share of the frame at full strength, Gain 1", round(float((np.hypot(*np.moveaxis(m.field(cap), 2, 0)) > .999).mean()), 3))
        def across(sel):
            p = [(np.floor((my + s * d * uy)[sel] / m.H * h).astype(int), np.floor((mx + s * d * ux)[sel] / r["W"] * w).astype(int)) for s in (-1, 1)]
            ok = np.all([(y >= 0) & (y < h) & (x >= 0) & (x < w) for y, x in p], 0)
            q = [v[y[ok], x[ok]] for y, x in p]
            return ((q[1] - q[0]) * np.stack([ux[sel][ok], uy[sel][ok]], 1)).sum(1)
        wide = ((X - X0)[B] - (X - X0)[A]) * ux + ((Y - Y0)[B] - (Y - Y0)[A]) * uy > 2         # some cracks have shut again in the film itself
        cracks, held = across(~alive & wide), across(alive)
        note(f"{name}: field spreading over 8 pixels, median: at cracks, at whole links", [round(float(np.median(q)), 3) for q in (cracks, held)])
        check(f"{name}: cracks open by over 2 pixels that the field does not point away from, share", (cracks <= 0).mean(), .1)
        check(f"{name}: spreading at whole links, share of that at cracks", abs(np.median(held)) / np.median(cracks), .2)
        flip = m.field(cap, -.3)
        check(f"{name}: a negative Gain is the opposite", np.abs(flip + v).max(), 1e-6)


def test_no_pull_no_field():
    r, V, C, *_ = torn(secs=10, pic="black", set=dict(shrink=0))
    check("strongest", np.abs(m.field(m.capture(V, C, 320, 180, smooth=True))).max(), 1e-3)


def test_healed_half_is_still():
    """The bright half of a still picture closes and its pull goes; a strip beside the dark half is still dragged by it."""
    r, V, C, *_ = torn(secs=30, pic="halves")
    v = np.hypot(*np.moveaxis(m.field(m.capture(V, C, 640, 360, smooth=True)), 2, 0))
    note("field strength, dark and bright quarters", (round(float(v[:, :160].mean()), 3), round(float(v[:, 480:].mean()), 4)))
    check("bright quarter against the dark one", v[:, 480:].mean() / v[:, :160].mean(), .1)


def test_the_script_reads_the_picture():
    r, *_, MX, MY, LIT, pic = saved(secs=20, set=dict(level=.4))
    w = m.looked(pic, MX / r["W"], MY / m.H, .4)
    check("brightness at the links", np.abs(w - LIT).max(), 1e-3)


if __name__ == "__main__":
    sys.exit(run(globals()))
