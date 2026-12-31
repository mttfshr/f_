"""
bench_tracer_module.py -- the built f_tf_tracer in the live module bench (tasks.md T017): the field stage, the readback, the script, the
mesh, its capture and the two outlet stages together, which neither the codebox bench nor the offline tests can see.  640 x 640 render,
and once 1280 x 720.

Checked: dots lie on the two edges of a made tensor and nowhere else (the edges sit where a flip would show); they move; outlet 1 is the
picture with outlet 0's dots over it, and the dots alone with no picture; a zero tensor and an unpatched inlet 0 give none; Count, Size and
Motion reach the script; in Beads mode dots lie on the lines the offline script traces from the same field, and the mode's
own Count comes and goes with it; a new frame shape starts over on the edges; bypass stops the script.  The script's time in Max is noted.  Bypass
pictures are in tests/contracts/bench_modules.py.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/tf_tracer/bench_tracer_module.py
"""
GROUP = "regression"
ORDER = 192

import functools
import json
import re
import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tf_author"))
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
DOTS, OVER = 1, 2                           # the bench counts outlets from 1
TIMES = r"fps ([\d.e+-]+) dots (\d+) frame_ms ([\d.e+-]+) read_ms ([\d.e+-]+) reads (\d+) slowest_ms (\d+)"


def yes(cond):
    return 0.0 if cond else 1.0


def tensor():
    """Two edges of strength 1 on a flat frame: an upright one in the top half, left of center; a level one low on the right."""
    t = np.zeros((N, N, 4), F32); t[..., 1], t[..., 3] = .5, 1
    t[:N // 2, 128:160, 0] = 1
    t[448:480, N // 2:, 2] = 1
    return t


def zero():
    t = np.zeros((N, N, 4), F32); t[..., 1], t[..., 3] = .5, 1
    return t


def picture():
    p = np.random.default_rng(5).random((N, N, 4)).astype(F32); p[..., 3] = 1
    return p


def near_edges(h, w):
    """Where a dot of the default size may be: each edge with 12 pixels beside it and 30 past its ends (a dot fades out over 0.2 s)"""
    y, x = (np.mgrid[0:h, 0:w] + .5) / np.array([h, w], float)[:, None, None]
    ux, uy = 12 / N, 30 / N
    return (((x > .2 - ux) & (x < .25 + ux) & ((y < .5 + uy) | (y > 1 - uy)))
            | ((y > .7 - ux) & (y < .75 + ux) & ((x > .5 - uy) | (x < uy))))


def on_edges(v, name):
    lit = v > .25
    note(f"{name}: lit pixels", int(lit.sum()))
    check(f"{name}: there are dots (0 = yes)", yes(lit.sum() > 500), 0)
    check(f"{name}: share of lit pixels away from the two edges", (lit & ~near_edges(*v.shape)).sum() / max(lit.sum(), 1), .01)
    h, w = v.shape
    for part, box in (("upright edge", lit[:h // 2, :w // 2]), ("level edge", lit[h // 2:, w // 2:])):
        check(f"{name}: dots on the {part} (0 = yes)", yes(box.sum() > 100), 0)


def play(segments, tensor, picture=None, wrapper=None, restore=()):
    """Segments: (messages, frames to wait, snapshot name or None[, messages to vs_render]).  Returns {snapshot: {outlet from 1: h x w}}."""
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=30, settle=6, timeout_ms=120000)
    images = [tensor] + ([] if picture is None else [picture])
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", [f"in{i + 1}.jxf" for i in range(len(images))]
    q["segments"] = [dict(params=s[0], wait=s[1], **({"snap": s[2]} if s[2] else {}), **({"vsctl": s[3]} if len(s) > 3 else {})) for s in segments]
    q["restore"] = list(restore)
    for name, im in zip(q["inputs"], images):
        jxf.write_rgba(d / name, np.asarray(im, F32))
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(wrapper or mb.make_wrapper("f_tf_tracer.maxpat", 2, 2)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    return {s: {k: jxf.read_rgba(d / f"{s}_out{k}.jxf")[..., 0].astype(np.float64) for k in ks} for s, ks in (r.get("outputs") or {}).items()}


@functools.lru_cache(None)
def main_run():
    # at the default Count the two edges fill solid, so movement and Size are read at 200 dots
    return play([([], 240, "a"), ([["count", 200]], 150, "few"), ([], 40, "few_later"), ([["size", .03]], 180, "big"),
                 ([["count", 3000], ["size", .006], ["motion", 1]], 360, "moving_only"), ([["motion", .5]], 180, "back")], tensor())


def lit(out, s, k=DOTS):
    return float((out[s][k] > .25).sum())


def test_dots_on_the_edges():
    out = main_run()
    for s in ("a", "back"):
        on_edges(out[s][DOTS], s)
    a, b = out["few"][DOTS] > .25, out["few_later"][DOTS] > .25
    check("they move: 40 frames apart, share of pixels that changed, short of .2", max(0, .2 - (a ^ b).sum() / max(a.sum(), 1)), 0)
    check("with no picture, outlet 1 is the dots", np.abs(out["a"][OVER] - out["a"][DOTS]).max(), 2 / 255)


def test_controls_reach_the_script():
    out = main_run()
    a, few, big, still = (lit(out, s) for s in ("a", "few_later", "big", "moving_only"))
    note("lit pixels: defaults, Count 200, the same at Size .03, Motion 1 on a still field", (a, few, big, still))
    check("Count 200 lights under half as many (0 = yes)", yes(few < .5 * a), 0)
    check("Size .03 lights at least half again as many (0 = yes)", yes(big > 1.5 * few), 0)
    check("Motion 1 on a still field leaves none", still, 0)


def test_over_a_picture():
    pic = picture()
    out = play([([], 240, "a")], tensor(), pic)["a"]
    on_edges(out[DOTS], "picture patched, outlet 0")
    v = out[DOTS]
    # both outlets are 8-bit, and a dot's soft edge is rounded in each
    check("outlet 1 is the picture with outlet 0's dots over it", np.abs(out[OVER] - (pic[..., 0] * (1 - v) + v)).max(), 3 / 255)


def test_nothing_to_draw():
    out = play([([], 240, "a")], zero())["a"]
    check("a zero tensor gives no dots", out[DOTS].max(), 0)
    w = mb.make_wrapper("f_tf_tracer.maxpat", 2, 2)
    p = w["patcher"]
    p["lines"] = [x for x in p["lines"] if x["patchline"]["source"] != ["rin1", 0]]
    out = play([([], 240, "a")], tensor(), picture(), wrapper=w)["a"]
    check("nothing on inlet 0 gives no dots", out[DOTS].max(), 0)


def test_another_frame_shape():
    try:
        out = play([([], 120, "before"), ([], 240, "after", [["dim", 1280, 720]])], tensor(), restore=[["dim", N, N]])
    finally:
        time.sleep(.5)
    for k in (DOTS, OVER):
        check(f"outlet {k - 1} is 1280 x 720 (0 = yes)", yes(out["after"][k].shape == (720, 1280)), 0)
    on_edges(out["after"][DOTS], "1280 x 720")


def test_beads():
    """f_tf_author's default field. Where the lines should be comes from the script run offline on the grid mirror."""
    import tf_author_mirror as am
    import test_tracer as tt
    raw = am.author(N, N, am.DEFAULT, 0)[0]
    paths = tt.beads([tt.authored(am.DEFAULT, 0, N, N)], aspect=1.0)["shots"][3]["paths"]
    near = np.zeros((N, N), bool)
    yy, xx = np.mgrid[-10:11, -10:11]
    disc = np.argwhere(xx * xx + yy * yy <= 100) - 10
    for x, y in (pt for path in paths for pt in path):
        r, c = (disc + [int(y * N), int(x * N)]).T
        keep = (r >= 0) & (r < N) & (c >= 0) & (c < N)
        near[r[keep], c[keep]] = True
    out = play([([["mode", 1]], 240, "beads"), ([], 40, "later"), ([["count", 400]], 120, "more"),
                ([["mode", 0]], 240, "drift"), ([["mode", 1]], 180, "again")], raw)
    v = {k: o[DOTS] > .25 for k, o in out.items()}
    note("lines traced offline; lit pixels in Beads, at Count 400, in Drift, in Beads again",
         (len(paths), int(v["beads"].sum()), int(v["more"].sum()), int(v["drift"].sum()), int(v["again"].sum())))
    check("Beads: there are dots (0 = yes)", yes(v["beads"].sum() > 500), 0)
    check("Beads: share of lit pixels off the traced lines", (v["beads"] & ~near).sum() / max(v["beads"].sum(), 1), .01)
    check("they move (0 = yes)", yes((v["beads"] ^ v["later"]).sum() > .2 * v["beads"].sum()), 0)
    check("Count 400 lights over twice as many (0 = yes)", yes(v["more"].sum() > 2 * v["beads"].sum()), 0)
    check("Drift, back at its own Count of 3000, lights more than Beads at 400 (0 = yes)", yes(v["drift"].sum() > v["more"].sum()), 0)
    check("Beads again has its 400 (share of difference from before)", abs(v["again"].sum() / max(v["more"].sum(), 1) - 1), .25)


def timing_lines(start):
    with open(MAXLOG, "rb") as f:
        f.seek(start)
        return re.findall(TIMES, f.read().decode("utf8", "replace"))


def test_script_time():
    """Only noted here; the five-minute reading is T018's."""
    start = MAXLOG.stat().st_size
    play([([["timing", 1]], 1500, None), ([["timing", 0]], 5, None)], tensor())
    time.sleep(.5)
    t = [tuple(map(float, q)) for q in timing_lines(start)]
    note("per 5 s: fps, dots, script ms a frame, grid read ms a read, reads, slowest frame ms", t)
    check("windows logged, at least two (0 = yes)", yes(len(t) >= 2), 0)


def test_bypass_stops_the_script():
    def lines(on):
        r = mb.bench_eval(f'(function () {{ var j = bypassJsui(); j.message("int", {on}); return !!j; }})()')
        assert r.get("ok") and r["value"], r
        start = MAXLOG.stat().st_size
        time.sleep(12)
        return len(timing_lines(start))
    play([([["timing", 1]], 60, None)], tensor())
    off, on = lines(1), lines(0)
    note("timing lines in 12 s: bypassed, running", (off, on))
    check("bypassed", off, 0)
    check("running again (0 = yes)", yes(on >= 1), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
