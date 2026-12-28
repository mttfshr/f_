"""
bench_meander_module.py -- the built f_meander in the live module bench (tasks.md T012): the script, its two meshes, their captures and the
readback together, which neither the codebox bench nor the offline tests can see.  640 x 640 render, and once 1280 x 720.

Checked: with nothing patched it draws and moves; the line and the mask agree (the mask's edge is under the line, and the line is on the
mask's edge); a picture bright in one top corner keeps the line in that corner (so nothing is flipped on the way round); Speed, Width and
Restart reach the script; a new frame shape starts over; bypass stops the script; two copies do not affect each other.  The script's time in
Max is noted.  Bypass pictures are in tests/contracts/bench_modules.py.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/meander/bench_meander_module.py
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

sys.path.insert(0, str(Path(__file__).parent))
import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
from gpu_sim import F32
from harness import check, note, run

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

N = 640
MAXLOG = Path.home() / "Library/Application Support/Cycling '74/Max 9/Logs/Max.log"
BLACK = np.zeros((4, 4, 4), F32)
LINE, MASK = 1, 2                           # the bench counts outlets from 1
MS = r"\] ms ([\d.e-]+) ([\d.e-]+) ([\d.e-]+) (\d+)"


def yes(cond):
    return 0.0 if cond else 1.0


def two_copies():
    """Copy 1 gets the messages, copy 2 nothing; outlet 0 of each is captured, as 1 and 2."""
    w = mb.make_wrapper("f_meander.maxpat", 2, 1)["patcher"]
    w["boxes"].append({"box": {"id": "mod2", "maxclass": "bpatcher", "name": "f_meander.maxpat", "numinlets": 2, "numoutlets": 2,
                               "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}})
    w["boxes"].append({"box": {"id": "sout2", "maxclass": "newobj", "text": "s bench_mout2", "numinlets": 1, "numoutlets": 0,
                               "patching_rect": [400.0, 280.0, 95.0, 22.0]}})
    w["lines"].append({"patchline": {"source": ["mod2", 0], "destination": ["sout2", 0]}})
    return {"patcher": w}


def play(segments, picture=None, wrapper=None, restore=()):
    """Segments: (messages, frames to wait, snapshot name or None[, messages to vs_render]).  Returns {snapshot: {outlet from 1: h x w}}."""
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=30, settle=6, timeout_ms=120000)
    images = [BLACK] + ([] if picture is None else [picture])
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", [f"in{i + 1}.jxf" for i in range(len(images))]
    q["segments"] = [dict(params=s[0], wait=s[1], **({"snap": s[2]} if s[2] else {}), **({"vsctl": s[3]} if len(s) > 3 else {})) for s in segments]
    q["restore"] = list(restore)
    for name, im in zip(q["inputs"], images):
        jxf.write_rgba(d / name, np.asarray(im, F32))
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(wrapper or mb.make_wrapper("f_meander.maxpat", 2, 2)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    return {s: {k: jxf.read_rgba(d / f"{s}_out{k}.jxf")[..., 0].astype(np.float64) for k in ks} for s, ks in (r.get("outputs") or {}).items()}


def grown(v, r):
    """True within r pixels of a true pixel"""
    out = np.zeros(v.shape, bool)
    for i in range(-r, r + 1):
        for j in range(-r, r + 1):
            if i * i + j * j <= r * r:
                out |= np.roll(v, (i, j), (0, 1))
    return out


def edge(mask):
    m = mask > .5
    return (m != np.roll(m, 1, 0)) | (m != np.roll(m, 1, 1))


def agree(shot, name, width=10):
    """Line and mask come from the same points by two meshes: a flip, a shift or a lost triangle parts them."""
    line, e = shot[LINE] > .5, edge(shot[MASK])
    r = int(np.ceil(width / 2 * line.shape[0] / 720)) + 2
    note(f"{name}: pixels of line, of the mask's edge, inside the mask", (int(line.sum()), int(e.sum()), int((shot[MASK] > .5).sum())))
    check(f"{name}: there is a line and an inside (0 = yes)", yes(line.sum() > 200 and (shot[MASK] > .5).sum() > 200), 0)
    check(f"{name}: share of the mask's edge not under the line", (e & ~line).sum() / max(e.sum(), 1), .01)
    check(f"{name}: share of the line away from the mask's edge", (line & ~grown(e, r)).sum() / max(line.sum(), 1), .01)


@functools.lru_cache(None)
def main_run():
    return play([([], 400, "a"), ([], 200, "b"), ([["speed", 0]], 20, "still"), ([], 90, "still2"), ([["width", 30]], 20, "wide"),
                 ([["width", 10], ["restart"]], 30, None), ([["speed", 1]], 40, "restarted")])


def test_unconnected():
    out = main_run()
    for s in ("a", "b"):
        agree(out[s], s)
    a, b = out["a"][LINE] > .5, out["b"][LINE] > .5
    check("it moves: 200 frames apart, share of pixels that changed, short of .2", max(0, .2 - (a ^ b).sum() / max(a.sum(), 1)), 0)


def test_controls_reach_the_script():
    out = main_run()
    check("Speed 0 holds still", np.abs(out["still"][LINE] - out["still2"][LINE]).max(), 0)
    a, b = (float((out[s][LINE] > .5).sum()) for s in ("still2", "wide"))
    note("pixels of line at Width 10 and 30", (a, b))
    check("Width 30 is at least twice as many (0 = yes)", yes(b > 2 * a), 0)
    agree(out["wide"], "Width 30", 30)
    c = float((out["restarted"][LINE] > .5).sum())
    note("pixels of line before Restart, and after", (a, c))
    check("Restart starts a small ring (0 = yes)", yes(c < .7 * a), 0)


def corner(h, w, right):
    im = np.zeros((h, w, 4), F32); im[..., 3] = 1
    im[:h // 2, slice(w // 2, w) if right else slice(0, w // 2), :3] = 1
    return im


def test_a_picture_leads_it():
    for right, name in ((0, "top left"), (1, "top right")):
        out = play([([["speed", 4], ["grow", .1]], 600, "a")], corner(N, N, right))["a"]
        agree(out, f"bright {name}")
        v = out[LINE] > .5
        h, w = N // 2, N // 2
        q = dict(tl=v[:h + 16, :w + 16].sum(), tr=v[:h + 16, w - 16:].sum())
        share = q["tr" if right else "tl"] / max(v.sum(), 1)
        note(f"{name}: share of the line in the lit quarter", round(float(share), 3))
        # the lit quarter is a quarter of the frame, and a flip would leave the line next to none of it; the dark gives points up slowly, so not all
        check(f"{name}: share of the line in the lit quarter, short of .7", max(0, .7 - share), 0)


def test_another_frame_shape():
    try:
        out = play([([["speed", 4], ["grow", .1]], 600, "before"), ([["speed", 1]], 30, "changed", [["dim", 1280, 720]]),
                    ([["speed", 4]], 600, "after")], restore=[["dim", N, N]])
    finally:
        time.sleep(.5)
    for k in (LINE, MASK):
        check(f"outlet {k - 1} is 1280 x 720 (0 = yes)", yes(out["after"][k].shape == (720, 1280)), 0)
    a, b = (float((out[s][LINE] > .5).sum()) for s in ("changed", "after"))
    note("pixels of line 30 frames after the change, and 600 later", (a, b))
    check("it started over (0 = yes)", yes(a < .5 * b), 0)
    agree(out["after"], "1280 x 720")


def timing_lines(start):
    with open(MAXLOG, "rb") as f:
        f.seek(start)
        return re.findall(MS, f.read().decode("utf8", "replace"))


def test_script_time():
    """NF-001 (4 ms, step and drawing) is read at 2,000 points by hand (T016); here the figures are only noted, with the point count."""
    start = MAXLOG.stat().st_size
    play([([["timing", 1], ["grow", .1]], 1500, None), ([["speed", 4]], 1500, None), ([["timing", 0]], 5, None)])
    time.sleep(.5)
    ms = [tuple(map(float, q)) for q in timing_lines(start)]
    note("ms per frame: step, drawing, slowest call, points (per 5 s; the second half at Speed 4)", ms)
    check("windows logged, at least two (0 = yes)", yes(len(ms) >= 2), 0)


def test_bypass_stops_the_script():
    def lines(on):
        r = mb.bench_eval(f'(function () {{ var j = bypassJsui(); j.message("int", {on}); return !!j; }})()')
        assert r.get("ok") and r["value"], r
        start = MAXLOG.stat().st_size
        time.sleep(12)
        return len(timing_lines(start))
    play([([["timing", 1]], 60, None)])
    off, on = lines(1), lines(0)
    note("timing lines in 12 s: bypassed, running", (off, on))
    check("bypassed", off, 0)
    check("running again (0 = yes)", yes(on >= 1), 0)


def test_two_copies():
    out = play([([["width", 30], ["speed", 0]], 200, "a"), ([], 200, "b")], wrapper=two_copies())
    thick = {k: int((~grown(~(out["b"][k] > .5), 8)).sum()) for k in (1, 2)}        # what is left 8 pixels inside the line: only a wide one
    moved = {k: int(((out["a"][k] > .5) ^ (out["b"][k] > .5)).sum()) for k in (1, 2)}
    note("pixels 8 inside the line, copy 1 (Width 30, Speed 0) and copy 2 (defaults)", thick)
    note("pixels changed in 200 frames", moved)
    check("copy 1 is wide (0 = yes)", yes(thick[1] > 500), 0)
    check("copy 2 is not", thick[2], 50)
    check("copy 1 holds still", moved[1], 0)
    check("copy 2 moves (0 = yes)", yes(moved[2] > 500), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
