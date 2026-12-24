"""
bench_crack_module.py -- the built f_crack in the live module bench (tasks.md T013): the script, the mesh, its capture and the readback
together, which neither the codebox bench nor the offline tests can see.  640 x 640 render.

Checked: with nothing patched it cracks and holds, with outlet 1 pointing away from the lines of outlet 0, across and down (so neither
its places nor its directions are flipped); outlet 2 running along the lines; outlet 3 dark when settled and lit after Wet; a picture bright in one corner closes that corner and no other (so nothing is flipped on the way round); the lines are as thick and as gray as the exact
drawing's; bypass stops the script; wet and restart; two copies do not
affect each other; the script's time in Max.  Bypass pictures are in tests/contracts/bench_modules.py; a new
frame size or shape is offline only (test_crack.py).

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/crack/bench_crack_module.py
"""
GROUP = "regression"
ORDER = 191

import functools
import json
import re
import sys
import time
from pathlib import Path

import numpy as np

import benchclient as bc
import crack_mirror as m
import jxf
import modulebench as mb
import paths as _paths
from gpu_sim import F32
from harness import check, note, run
from test_crack import saved, torn

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

N = 640
MAXLOG = Path.home() / "Library/Application Support/Cycling '74/Max 9/Logs/Max.log"
BLACK = np.zeros((4, 4, 4), F32)


def yes(cond):
    return 0.0 if cond else 1.0


def two_copies():
    """Copy 1 gets the messages, copy 2 nothing; outlet 0 of each is captured, as 1 and 3."""
    w = mb.make_wrapper("f_crack.maxpat", 2, 2)["patcher"]
    w["boxes"].append({"box": {"id": "mod2", "maxclass": "bpatcher", "name": "f_crack.maxpat", "numinlets": 2, "numoutlets": 2,
                               "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}})
    for k in (3, 4):
        w["boxes"].append({"box": {"id": f"sout{k}", "maxclass": "newobj", "text": f"s bench_mout{k}", "numinlets": 1, "numoutlets": 0,
                                   "patching_rect": [200.0 * k, 280.0, 95.0, 22.0]}})
        w["lines"].append({"patchline": {"source": ["mod2", k - 3], "destination": [f"sout{k}", 0]}})
    return {"patcher": w}


def play(segments, picture=None, wrapper=None):
    """Segments: (messages, frames to wait, snapshot name or None).  Returns {snapshot: {outlet number from 1: array}}."""
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=30, settle=6, timeout_ms=120000)
    images = [BLACK] + ([] if picture is None else [picture])
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", [f"in{i + 1}.jxf" for i in range(len(images))]
    q["segments"] = [dict(params=p, wait=w, **({"snap": s} if s else {})) for p, w, s in segments]
    for name, im in zip(q["inputs"], images):
        jxf.write_rgba(d / name, np.asarray(im, F32))
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(wrapper or mb.make_wrapper("f_crack.maxpat", 2, 4)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    return {s: {k: jxf.read_rgba(d / f"{s}_out{k}.jxf").astype(np.float64) for k in ks} for s, ks in (r.get("outputs") or {}).items()}


@functools.lru_cache(None)
def main_run():
    return play([([], 900, "a"), ([], 420, "b"), ([["wet"]], 6, "wet"), ([], 400, "again"), ([["restart"]], 400, "restarted")])


def drawn(shot, k=1):
    return shot[k][..., 0]


def test_unconnected():
    out = main_run()
    for s in ("a", "b"):
        v = drawn(out[s])
        note(f"{s}: share of the frame drawn, brightest", (round(float(v.mean()), 4), round(float(v.max()), 3)))
        check(f"{s}: it has cracked (0 = yes)", yes(v.mean() > .005), 0)
        check(f"{s}: brightest", abs(v.max() - 1), .02)
    check("it holds: change in 7 s, share of what is drawn", np.abs(drawn(out["a"]) - drawn(out["b"])).mean() / drawn(out["a"]).mean(), .3)


def vec(shot, k=2):
    return (shot[k][..., :2] - .5) * 2


def test_field_points_away_from_the_lines():
    """The two outlets against each other.  Offline, from the mirrors on three films, the same number gives the spread."""
    want = []
    for s in (1, 2, 3):
        _, V, C, *_ = torn(aspect=1, secs=15, pic="black", seed=s)
        lines = m.exact(saved(aspect=1, secs=15, pic="black", seed=s)[1], N, N) > .5
        want.append([q.mean() for q in m.opening(m.field(m.capture(V, C, N, N, smooth=True)), lines, 5)])
    out = main_run()["a"]
    got = [q.mean() for q in m.opening(vec(out), drawn(out) > .5, 5)]
    note("spreading over 10 pixels at the lines, across and down: offline", np.round(want, 3).tolist())
    note("in Max", np.round(got, 3).tolist())
    for k, name in enumerate(("across", "down")):
        check(f"{name}, off by", abs(got[k] / np.mean([q[k] for q in want]) - 1), .35)
    check("B .5, A 1", max(np.abs(out[2][..., 2] - .5).max(), np.abs(out[2][..., 3] - 1).max()), 0)
    check("it holds: most change in 7 s", np.abs(vec(main_run()["b"]) - vec(out)).max(), .05)


def staying(v, lines, d=8):
    """Share of line pixels from which a step of d pixels along the field, and one across it, still lands on a line (within a pixel)"""
    fat = lines.copy()
    for a in (0, 1):
        fat = fat | np.roll(fat, 1, a) | np.roll(fat, -1, a)
    y, x = np.nonzero(lines[d:-d, d:-d])
    y, x = y + d, x + d
    u = v[y, x] / np.maximum(np.hypot(*v[y, x].T), 1e-6)[:, None]
    return [fat[np.round(y + d * q).astype(int), np.round(x + d * p).astype(int)].mean() for p, q in ((u[:, 0], u[:, 1]), (-u[:, 1], u[:, 0]))]


def test_flow_runs_along_the_lines():
    """A flip of either axis would send slanted lines off themselves.  Offline, from the mirror on three films, the same numbers."""
    want = []
    for s in (1, 2, 3):
        _, S, V, C, *_ = saved(aspect=1, secs=15, pic="black", seed=s)
        want.append(staying(m.flow(m.capture(V, C, N, N))[0], m.exact(S, N, N) > .5))
    got = staying(vec(main_run()["a"], 3), drawn(main_run()["a"]) > .5)
    note("still on a line after 8 pixels, along and across: offline", np.round(want, 3).tolist())
    note("in Max", np.round(got, 3).tolist())
    check("along, off by", abs(got[0] - np.mean([q[0] for q in want])), .1)
    check("across, off by", abs(got[1] - np.mean([q[1] for q in want])), .1)


def test_flash():
    out = play([([["fade", 1]], 900, "still"), ([["wet"]], 90, "new"), ([], 600, "old")])
    note("brightest on outlet 3: settled, 1.5 s after Wet, 11 s after", [round(float(drawn(out[s], 4).max()), 3) for s in ("still", "new", "old")])
    check("settled", max(drawn(out["still"], 4).max(), drawn(out["old"], 4).max()), .01)
    check("just broken: brightest, short of .5", max(0, .5 - drawn(out["new"], 4).max()), 0)


def test_field_is_smooth_inside_a_plate():
    """Flat triangles (no smooth_shading) would leave most neighboring pixels exactly equal; the mirror gives .13 to .15."""
    v = vec(main_run()["a"])
    check("neighbors exactly equal, share", (np.abs(np.diff(v[..., 0], axis=1)) == 0).mean(), .4)


def test_gain():
    out = play([([["gain", 0.5]], 900, "half"), ([["gain", -0.5]], 30, "minus"), ([["gain", 0]], 30, "none")])
    check("Gain -.5 is the opposite of .5", np.abs(vec(out["half"]) + vec(out["minus"])).max(), .02)
    check("Gain .5 is not nothing (0 = yes)", yes(np.abs(vec(out["half"])).max() > .1), 0)
    check("Gain 0", np.abs(vec(out["none"])).max(), 0)


def test_wet_and_restart():
    out = main_run()
    check("wet: lines left, share of before", drawn(out["wet"]).mean() / drawn(out["b"]).mean(), .02)
    for s in ("again", "restarted"):
        check(f"{s}: cracked (0 = yes)", yes(drawn(out[s]).mean() > .005), 0)


def test_a_picture_heals_where_it_is_bright():
    """Bright at the top left only: a flip on either axis, anywhere on the way round, would close another corner."""
    im = np.zeros((N, N, 4), F32); im[..., 3] = 1; im[:N // 2, :N // 2, :3] = 1
    out = play([([], 700, "corner"), ([["heal", 0], ["steer", 0]], 400, "off")], im)
    v, w, h, e = drawn(out["corner"]), np.hypot(*np.moveaxis(vec(out["corner"]), 2, 0)), N // 2, 40
    parts = {n: v[a, b].mean() for n, a, b in (("top left", slice(0, h - e), slice(0, h - e)), ("top right", slice(0, h - e), slice(h + e, N)),
                                               ("bottom left", slice(h + e, N), slice(0, h - e)), ("bottom right", slice(h + e, N), slice(h + e, N)))}
    note("lines drawn", {k: round(float(q), 4) for k, q in parts.items()})
    least = min(q for k, q in parts.items() if k != "top left")
    check("the other corners are cracked (0 = yes)", yes(least > .005), 0)
    check("top left, share of the least of the others", parts["top left"] / least, .02)
    check("outlet 1: strength at the top left, share of the bottom right", w[:h - 2 * e, :h - 2 * e].mean() / w[h + e:, h + e:].mean(), .2)
    check("Heal off: it cracks there too (0 = yes)", yes(drawn(out["off"])[:h - e, :h - e].mean() > .005), 0)


def test_lines_as_the_exact_drawing():
    """No picture and Heal off, so the film settles.  Another seed than offline: only amounts can be compared.  25 percent: one film
    against another; three offline films give the spread."""
    v = drawn(play([([["heal", 0], ["width", 1]], 900, "v")])["v"])
    want = [m.exact(saved(aspect=1, secs=15, pic=None, seed=s, set=dict(heal=0, width=1))[1], N, N) for s in (1, 2, 3)]
    a, b = [q.mean() for q in want], [((q > .02) & (q < .98)).sum() / (q > .02).sum() for q in want]
    note("offline: share drawn, share of it gray", ([round(float(q), 4) for q in a], [round(float(q), 3) for q in b]))
    note("in Max", (round(float(v.mean()), 4), round(float(((v > .02) & (v < .98)).sum() / (v > .02).sum()), 3)))
    check("share drawn, off by", abs(v.mean() / np.mean(a) - 1), .25)
    check("soft edges, share off by", abs(((v > .02) & (v < .98)).sum() / (v > .02).sum() / np.mean(b) - 1), .25)


def timed(segments, **k):
    """Runs the job and returns the script's own lines from Max's log: (film, drawing, slowest call) in ms, one per 5 s"""
    start = MAXLOG.stat().st_size
    out = play(segments, **k)
    time.sleep(.5)
    with open(MAXLOG, "rb") as f:
        f.seek(start)
        text = f.read().decode("utf8", "replace")
    return out, [tuple(map(float, q)) for q in re.findall(r"\] ms ([\d.e-]+) ([\d.e-]+) ([\d.e-]+)", text)]


def test_script_time():
    """NF-001, 4 ms, film and drawing together, at the defaults: 25 s with a restart in it."""
    _, ms = timed([([["timing", 1]], 700, None), ([["restart"]], 900, None), ([["timing", 0]], 5, None)])
    note("ms per frame: film, drawing, slowest call", ms)
    check("windows logged, at least four (0 = yes)", yes(len(ms) >= 4), 0)
    check("slowest window, ms", max((a + b for a, b, _ in ms), default=99), 4)


def test_bypass_stops_the_script():
    def lines(on):
        r = mb.bench_eval(f'(function () {{ var j = bypassJsui(); j.message("int", {on}); return !!j; }})()')
        assert r.get("ok") and r["value"], r
        start = MAXLOG.stat().st_size
        time.sleep(12)
        with open(MAXLOG, "rb") as f:
            f.seek(start)
            return len(re.findall(rb"\] ms [\d.e-]+ [\d.e-]+ [\d.e-]+", f.read()))
    play([([["timing", 1]], 60, None)])
    off, on = lines(1), lines(0)
    note("timing lines in 12 s: bypassed, running", (off, on))
    check("bypassed", off, 0)
    check("running again (0 = yes)", yes(on >= 1), 0)


def test_two_copies():
    out = play([([["shrink", 0]], 30, None), ([["wet"]], 300, "two")], wrapper=two_copies())["two"]
    check("copy 1, no shrink: lines", drawn(out, 1).mean(), 1e-4)
    check("copy 2 is cracked (0 = yes)", yes(drawn(out, 3).mean() > .005), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
