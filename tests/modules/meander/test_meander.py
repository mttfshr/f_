"""
test_meander.py -- f_meander offline (tasks T005 to T007): the shipped script (package/javascript/f_meander.js and f_lines.js, run in Node)
against the spike it came from, its limits from .specify/stable/f_meander/spec.md, and its meshes against the NumPy mirror.  Nothing here runs Max.

Run:  tests/run.sh -q tests/modules/meander/test_meander.py

Limits, written before the first run (most are the spike's: breathe.js, spike/offline_d2_d3/RESULT.md):
  moving pictures (orbit, breath, still)  bright/dark density >= 3 and layout change >= 20% per 300 steps, after step 1,200
  every run                               no crossing, no point outside the frame, at most 3,000 points
  cut, a light held 3,600 steps           each of 3 jumps ends regrown: density >= 3 with at least 200 points (fewer in narrow frames,
                                          in proportion to the lights' area)
  bars                                    regrown at least once in every 1,800-step lap after step 1,200
  no jump                                 no point leaves the line of the step before by more than a step's limit (spacing / 12)
  drift                                   its velocity changes by at most 10% of full speed in a step
  full dark                               count constant, ring radius varies < 1%, center moves < 1 px; light elsewhere: regrown in 3,600
  stiffness 0 to 0.3, growth off          at most 2% of point-steps reverse direction (buzzing); 0.5 and 1.0 are run to show the measure sees it
                                          (the range was 0 to 0.5 before the first run; capped by Matt, 2026-12-27)
  line picture                            against the exact nearest piece: worst 0.25, at most 0.1% of line pixels off by more than 0.1
  mask                                    no wrong pixel farther than 1 px from the center line
  codeboxes (their own text, in NumPy)    within 1e-4 of the mirror (line and mask: of the mirror's picture from the same capture)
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

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "lib"))
from harness import check, note, run, skip  # noqa: E402

sys.path.insert(0, str(Path(__file__).parent))
import meander_mirror as m  # noqa: E402
from gen_numpy import run_gen  # noqa: E402

SCRIPT = Path(__file__).with_name("run_script.js")
WIDE, SQUARE, TALL = 16 / 9, 1.0, 9 / 16
SHAPES = dict(wide=WIDE, square=SQUARE, tall=TALL)
MAXP = 3000


def bad(cond):
    return 0.0 if cond else 1.0


def node(jobs):
    if not shutil.which("node"):
        skip("node not installed")

    def one(j):
        r = subprocess.run(["node", str(SCRIPT), json.dumps(j)], capture_output=True, text=True)
        if r.returncode:
            raise AssertionError(r.stderr[-1200:])
        return json.loads(r.stdout)
    with ThreadPoolExecutor(max(2, (os.cpu_count() or 4) - 2)) as pool:
        return list(pool.map(one, jobs))


def play(pic, frames, aspect=WIDE, seed=1, **k):
    return dict(do="play", pic=pic, frames=frames, aspect=aspect, seed=seed, **k)


def clean(label, r):
    check(f"{label}: crossings", r["crossings"], 0)
    check(f"{label}: points outside", r["outside"], 0)
    check(f"{label}: bad mesh values", r["bad"], 0)
    check(f"{label}: points over {MAXP}", max(0, r["most"] - MAXP), 0)


def regrown(r, start, end, need):
    """Steps after `start` to the first sample with density >= 3 and `need` points, or -1"""
    for s in r["samples"]:
        if start < s[0] <= end and s[2] >= 3 and s[1] >= need:
            return s[0] - start
    return -1


def test_same_line_as_the_spike():
    for seed, r in zip((1, 2), node([dict(do="same", seed=s, steps=3000) for s in (1, 2)])):
        check(f"seed {seed}: first step that differs from grow.js ({r['most']} points at most)", r["differs"], 0)


def test_messages():
    r = node([dict(do="basics")])[0]
    for k in ("silentWithoutDim", "silentWithoutPicture", "starts", "keeps", "holds", "sameSpacingKeeps", "spacingRestarts",
              "shapeRestarts", "restarts", "ignores", "nanSafe"):
        check(k, bad(r[k]), 0)
    check("grid asked for at 16:9", bad(r["grid"] == ["param gw 64", "param gh 36", "dim 64 36"]), 0)
    check("grid asked for at 9:16", bad(r["tallGrid"] == ["param gw 36", "param gh 64", "dim 36 64"]), 0)
    check("lap after 200 frames of lights at speed 1", abs(r["lap"] - 200 / 1800), 0.002)
    check("new spacing", abs(r["newSpacing"] - 60), 0)
    check("tall frame width", abs(r["tall"] - 405), 0)
    check("restart away from the light, px", np.hypot(r["restartAt"][0] - 1050, r["restartAt"][1] - 180), 40)
    check("step after a 30 s stall, past one step's limit, px", r["stall"], 0.01)


# ---- moving pictures: story 1 -------------------------------------------------------------------------------------

def test_follows_moving_pictures():
    cases = [(pic, shape, seed) for pic in ("orbit", "breath", "still") for shape in SHAPES for seed in (1, 2, 3)]
    for (pic, shape, seed), r in zip(cases, node([play(p, 7200, SHAPES[s], n, jumps=n == 1) for p, s, n in cases])):
        label = f"{pic} {shape} seed {seed}"
        late = [s for s in r["samples"] if s[0] >= 1200]
        ratio = min(s[2] for s in late)
        cells = [set(s[3]) for s in late if len(s) > 3]
        change = min(1 - len(a & b) / len(a | b) for a, b in zip(cells, cells[1:]))
        note(label, f"density {ratio:.1f}, change {100 * change:.0f}%, points {r['few']} to {r['most']}, node {r['median']:.2f} ms")
        check(f"{label}: 3 - least density ratio", 3 - ratio, 0)
        check(f"{label}: 0.2 - least change", 0.2 - change, 0)
        check(f"{label}: jump past the step limit, px", r["jump"], 0.01)
        clean(label, r)


# ---- cuts and dark: story 3 ----------------------------------------------------------------------------------------

def test_reaches_the_light_after_a_cut():
    cases = [(shape, seed) for shape in SHAPES for seed in (1, 2, 3)]
    for (shape, seed), r in zip(cases, node([play("cut", 14400, SHAPES[s], n, hold=3600, jumps=n == 1) for s, n in cases])):
        label, need = f"cut {shape} seed {seed}", 200 * min(1, SHAPES[shape] * 720 / 1280)
        took = [regrown(r, k * 3600, (k + 1) * 3600, need) for k in (1, 2, 3)]
        note(label, f"steps to regrown after the jumps {took} (need {need:.0f} points), points {r['few']} to {r['most']}")
        check(f"{label}: jumps never reached", sum(t < 0 for t in took), 0)
        check(f"{label}: drift velocity change per step", r["dv"], 0.10)
        check(f"{label}: jump past the step limit, px", r["jump"], 0.01)
        clean(label, r)


def test_comes_back_on_moving_bars():
    cases = [(shape, seed) for shape in SHAPES for seed in (1, 2, 3)]
    for (shape, seed), r in zip(cases, node([play("bars", 12000, SHAPES[s], n) for s, n in cases])):
        label, need = f"bars {shape} seed {seed}", 200 * min(1, SHAPES[shape] * 720 / 1280)
        laps = [regrown(r, t, t + 1800, need) for t in range(1200, 12000 - 1799, 1800)]
        note(label, f"steps into each lap to regrown {laps}")
        check(f"{label}: laps never regrown", sum(t < 0 for t in laps), 0)
        clean(label, r)


def test_turns_and_waits_in_the_dark():
    jobs = [play("turn", 3600, seed=s, jumps=True) for s in (1, 2, 3)] + [play("dark", 7800, seed=s) for s in (1, 2, 3)]
    out = node(jobs)
    for seed, r in zip((1, 2, 3), out[:3]):
        check(f"turn seed {seed}: drift velocity change per step", r["dv"], 0.10)
        check(f"turn seed {seed}: jump past the step limit, px", r["jump"], 0.01)
        clean(f"turn seed {seed}", r)
    for seed, r in zip((1, 2, 3), out[3:]):
        d, label = np.array(r["dark"]), f"dark seed {seed}"
        check(f"{label}: change in point count", np.ptp(d[:, 0]), 0)
        check(f"{label}: ring radius variation", np.ptp(d[:, 1]) / d[0, 1], 0.01)
        check(f"{label}: center movement, px", np.hypot(np.ptp(d[:, 2]), np.ptp(d[:, 3])), 1)
        back = regrown(r, 4200, 7800, 200)
        note(label, f"{int(d[0, 0])} points, radius {d[0, 1]:.0f} px; light elsewhere: regrown after {back} steps")
        check(f"{label}: light returns and is not reached", bad(back >= 0), 0)
        clean(label, r)


# ---- controls: story 4, T006 ----------------------------------------------------------------------------------------

ENDS = dict(grow=(0, 0.2), shrink=(0.001, 0.3), spacing=(24, 90), stiffness=(0, 0.3), speed=(1, 4), width=(1, 60), level=(0, 1))


def test_every_control_at_both_ends():
    sets = [{k: v} for k, ends in ENDS.items() for v in ends]
    sets += [dict(grow=0.2, shrink=0.001, spacing=24, speed=4, stiffness=s) for s in (0, 0.3)]
    sets += [dict(grow=0.2, shrink=0.3, spacing=24, speed=4), dict(grow=0.2, shrink=0.001, spacing=90, speed=4, stiffness=0.3)]
    cases = [(s, pic, shape) for s in sets for pic, shape in (("orbit", "wide"), ("white", "wide"), ("orbit", "tall"))]
    out = node([play(p, 4000, SHAPES[sh], set=s, every=1) for s, p, sh in cases])
    worst = dict(crossings=0, outside=0, bad=0, over=0)
    for (s, pic, shape), r in zip(cases, out):
        for k in ("crossings", "outside", "bad"):
            worst[k] += r[k]
        worst["over"] = max(worst["over"], r["most"] - MAXP)
        if r["crossings"] or r["outside"] or r["bad"]:
            note(f"{s} {pic} {shape}", f"crossings {r['crossings']}, outside {r['outside']}, bad {r['bad']}")
    note("runs", f"{len(cases)} of 4,000 frames; most points {max(r['most'] for r in out)}")
    check("crossings, every step of every run", worst["crossings"], 0)
    check("points outside", worst["outside"], 0)
    check("bad mesh values", worst["bad"], 0)
    check(f"points over {MAXP}", max(0, worst["over"]), 0)


def test_no_buzzing():
    """A packed line buzzes from about 0.32 up, so the control stops at 0.3.  Every case is run and printed before anything is checked."""
    spacings = (24, 30, 36, 60, 90)
    cases = [(s, sp) for s in (0, 0.15, 0.3, 0.5, 1.0) for sp in spacings]
    out = dict(zip(cases, node([dict(do="buzz", stiffness=s, spacing=sp) for s, sp in cases])))
    for (s, sp), r in out.items():
        note(f"stiffness {s}, spacing {sp}", f"reversing {100 * r['share']:.2f}% of {r['pairs']} point-steps, {r['moved']:.3f} px a step, {r['n']} points")
    check("cases with too little to measure", sum(r["pairs"] <= 1000 for r in out.values()), 0)
    for s in (0, 0.15, 0.3):
        check(f"stiffness {s}: worst share reversing over {len(spacings)} spacings", max(out[s, sp]["share"] for sp in spacings), 0.02)
    check("the measure misses the buzz at 0.5", bad(min(out[0.5, sp]["share"] for sp in spacings) > 0.5), 0)


def test_full_line_says_so():
    r = node([play("white", 4000, set=dict(grow=0.2, spacing=24))])[0]
    check("never says the line is full", bad(any(t[1] for t in r["texts"])), 0)
    check("says it more than once while full", sum(1 for t in r["texts"] if t[1]), 1)


# ---- the meshes: T007 -------------------------------------------------------------------------------------------------

@functools.lru_cache(None)
def dumps():
    """Lines saved by the script: a following line, a packed line at the cap, one shrinking in the dark, a tall frame"""
    tmp = tempfile.mkdtemp(prefix="meander_")
    jobs = [play("orbit", 1800, dump=dict(path=f"{tmp}/orbit", frames=[1800])),
            play("white", 3000, set=dict(grow=0.2, spacing=24), dump=dict(path=f"{tmp}/full", frames=[3000])),
            play("fade", 1500, dump=dict(path=f"{tmp}/fade", frames=[900, 960, 1100, 1500])),
            play("orbit", 1800, TALL, dump=dict(path=f"{tmp}/tall", frames=[1800]))]
    names = ("orbit", "full", "fade", "tall")
    return {f"{n} {d['frame']}": d for n, r in zip(names, node(jobs)) for d in r["dumps"]}


def size(dump, height):
    return int(round(height * dump["W"] / 720)), height


def test_line_picture():
    every = dumps()
    for name, height in (("orbit 1800", 1080), ("orbit 1800", 720), ("full 3000", 1080), ("fade 1100", 720), ("tall 1800", 1280)):
        d = every[name]
        P, S, V, C, _ = m.load(d)
        w, h = size(d, height)
        got, want = m.line(m.capture(V, C, w, h)), m.exact(S, w, h)
        err = np.abs(got - want)
        note(f"{name} at {w} x {h}", f"{len(P)} points, worst {err.max():.3f}")
        check(f"{name} {w} x {h}: worst", err.max(), 0.25)
        check(f"{name} {w} x {h}: share of line pixels off by more than 0.1", (err > 0.1).sum() / max(1, (want > 0).sum()), 0.001)


def test_mask():
    every = dumps()
    for name, height in (("orbit 1800", 1080), ("full 3000", 1080), ("full 3000", 720), ("fade 900", 720), ("fade 960", 720),
                         ("fade 1100", 720), ("fade 1500", 720), ("tall 1800", 1280)):
        d = every[name]
        P, _, _, _, F = m.load(d)
        w, h = size(d, height)
        got, want = m.mask(F, w, h), m.inside(P, w, h)
        wrong = (got != want) & ~m.near(P, w, h)
        note(f"{name} at {w} x {h}", f"{len(P)} points, {100 * want.mean():.0f}% inside, {int((got != want).sum())} pixels differ on the line")
        check(f"{name} {w} x {h}: wrong pixels away from the line", wrong.sum(), 0)


def codebox(name):
    return (Path(__file__).resolve().parents[3] / "src" / "f_meander" / f"codebox_{name}.gen").read_text()


def test_picture_codebox():
    rng = np.random.default_rng(1)
    bang = np.zeros((1, 1, 4), np.float32)
    for fw, fh in ((1920, 1080), (1001, 563), (720, 1280), (640, 640)):
        gw, gh = m.grid_size(fw, fh)
        im = rng.random((fh, fw, 4)).astype(np.float32)
        for src, lap in ((1, 0.0), (0, 0.0), (0, 0.3)):
            got = run_gen(codebox("pic"), gw, gh, bang, im, fw=fw, fh=fh, gw=gw, gh=gh, src_pic=src, lap=lap)[0]
            want = m.pic(im, fw, fh, src, lap)
            check(f"{fw} x {fh}, src_pic {src}, lap {lap}: error", np.abs(got[..., 0] - want).max(), 1e-4)
        lit = (m.pic(im, fw, fh, 0) > 0.5).mean()
        check(f"{fw} x {fh}: share lit by the two lights, outside .02 to .6", bad(0.02 < lit < 0.6), 0)


def test_line_and_mask_codeboxes():
    every = dumps()
    for name, height in (("orbit 1800", 720), ("fade 1100", 720), ("tall 1800", 1280)):
        d = every[name]
        _, _, V, C, F = m.load(d)
        w, h = size(d, height)
        cap = m.capture(V, C, w, h)
        layers = np.zeros((h, w, 4), np.float32)
        layers[..., 0] = layers[..., 3] = m.count(F, w, h)
        for gate in (0, 1):
            line = run_gen(codebox("line"), w, h, cap, fw=w, fh=h, bypass_gate=gate)[0]
            mask = run_gen(codebox("mask"), w, h, layers, bypass_gate=gate)[0]
            check(f"{name}, bypass {gate}: line error", np.abs(line[..., 0] - m.line(cap) * (1 - gate)).max(), 1e-4)
            check(f"{name}, bypass {gate}: mask error", np.abs(mask[..., 0] - m.mask(F, w, h) * (1 - gate)).max(), 1e-4)


if __name__ == "__main__":
    sys.exit(run(globals()))
