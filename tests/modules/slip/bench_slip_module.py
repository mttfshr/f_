"""
bench_slip_module.py -- the built f_slip in the live module bench (tasks.md T010, T011): the script, the readback, the strip and
the stages together, which neither the codebox bench nor the offline tests can see.  640 x 640 render, one still picture, so
every settled answer is known.

Checked: locked with Pull 0 the output is the input; both outlets show the same strip; the strip read back is the edge stage
(P-3: does a texture one pixel wide survive the readback); Pull and Feedback bend the picture as the script does offline from the
same brightness; Hit's direction; Roll; two copies do not affect each other; the script's time in Max.
Bypass is in tests/contracts/bench_modules.py.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/slip/bench_slip_module.py
"""
GROUP = "regression"
ORDER = 190

import functools
import json
import re
import sys
from pathlib import Path

import numpy as np

import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
import slip_mirror as m
from gpu_sim import F32
from harness import check, note, run
from test_slip import job as script_job, node

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

N, ROWS = 640, m.ROWS
MAXLOG = Path.home() / "Library/Application Support/Cycling '74/Max 9/Logs/Max.log"
REST = [["grip", .5], ["damping", .5], ["pull", 0], ["detune", 0], ["roll", 0], ["feedback", 0]]


@functools.lru_cache(None)
def picture():
    """Noise, so a wrong pixel shows, under soft bands that differ from the left to the right, so the two brightness columns differ."""
    y, x = np.mgrid[:N, :N] / N
    im = .35 * np.random.default_rng(5).random((N, N, 4)) + (.32 + .3 * np.sin(11 * y + 2.5 * x) * (.4 + .6 * x))[..., None]
    im[..., 3] = 1
    return im.astype(F32)


def two_copies():
    """Copy 1 gets the messages and the picture, copy 2 only the picture; outlets 0 and 1 of each are captured in that order."""
    w = mb.make_wrapper("f_slip.maxpat", 1, 2)["patcher"]
    b = lambda i, text, nin, nout, x, y: w["boxes"].append({"box": {"id": i, "maxclass": "newobj", "text": text, "numinlets": nin,
        "numoutlets": nout, "outlettype": [""] * nout, "patching_rect": [float(x), float(y), 160.0, 22.0]}})
    c = lambda s, so, d, di: w["lines"].append({"patchline": {"source": [s, so], "destination": [d, di]}})
    w["boxes"].append({"box": {"id": "mod2", "maxclass": "bpatcher", "name": "f_slip.maxpat", "numinlets": 1, "numoutlets": 2,
                               "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}})
    b("pick", "routepass jit_gl_texture", 1, 2, 500, 30)
    c("rin1", 0, "pick", 0), c("pick", 0, "mod2", 0)
    for k in (3, 4):
        b(f"sout{k}", f"s bench_mout{k}", 1, 0, 200 * k, 280)
        c("mod2", k - 3, f"sout{k}", 0)
    return {"patcher": w}


def play(segments, wrapper=None, image=None):
    """Segments: (messages, frames to wait, snapshot name or None).  Returns {snapshot: {outlet number from 1: array}}."""
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=60, settle=6, timeout_ms=90000)
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", ["in1.jxf"]
    q["segments"] = [dict(params=p, wait=w, **({"snap": s} if s else {})) for p, w, s in segments]
    jxf.write_rgba(d / "in1.jxf", picture() if image is None else image)
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(wrapper or mb.make_wrapper("f_slip.maxpat", 1, 2)))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"
    return {s: {k: jxf.read_rgba(d / f"{s}_out{k}.jxf").astype(np.float64) for k in ks} for s, ks in (r.get("outputs") or {}).items()}


# As text and planes 1 and 2 only: Max writes at most 32 KB in one go.
READBACK = """(function () {
    var o = collect(moduleSubpatcher(), function (b) { return b.maxclass === "jit.gl.asyncread"; }, [])[0];
    var a = new JitterMatrix(String(o.getattr("out_name"))), d = a.dim, rows = [];
    for (var y = 0; y < d[1]; y++) { var c = a.getcell(0, y); rows.push(c[1].toPrecision(9) + " " + c[2].toPrecision(9)); }
    return { dim: d, planes: a.planecount, type: a.type, rows: rows.join(" ") };
})()"""


@functools.lru_cache(None)
def main_run():
    """One long job, then the last readback matrix, which belongs to the Pull snapshot."""
    out = play([(REST, 500, "locked"),
                ([["detune", .4]], 400, "lean"),
                ([["detune", 0]], 400, None), ([["hit"]], 3, "hit"),
                ([["hit", 0]], 400, None), ([["hit", 1, -1]], 3, "back"),
                ([["roll", 0]], 400, None), ([["roll", 1]], 2, "roll"),
                ([["roll", 0], ["pull", 1], ["feedback", 1]], 900, "feedback"),
                ([["feedback", 0]], 900, "pull")])
    back = mb.bench_eval(READBACK)
    assert back.get("ok"), back
    return out, back["value"]


def shift(shot):
    """Outlet 1 as shifts in picture widths, one per picture row"""
    return shot[2][:, 0, 0] - .5


def moved(im, s):
    x = np.arange(N) - np.asarray(s)[:, None] * N
    i = np.floor(x).astype(int); f = (x - i)[..., None]; r = np.arange(N)[:, None]
    return im[r, i % N] * (1 - f) + im[r, (i + 1) % N] * f


def around(d):
    return np.abs(d - np.round(d)).max()


def test_locked_output_is_the_input():
    """8 s after load. The load itself disturbs the lock (Pull starts at .3); after 3 s a roll too small to see is left, 7e-6 on noise."""
    a = main_run()[0]["locked"]
    check("picture, all channels", np.abs(a[1] - picture()).max(), 0)
    check("outlet 1 is 0.5", np.abs(a[2][..., :3] - .5).max(), 0)


def test_both_outlets_show_the_same_strip():
    """5e-4: as in bench_slip.py, float32 positions on noise"""
    a = main_run()[0]["lean"]
    s = shift(a)
    note("lean at Detune .4: smallest and largest shift, widths", (round(s.min(), 4), round(s.max(), 4)))
    check("the picture leans (0 = yes)", 0.0 if np.abs(s).max() > .01 else 1.0, 0)
    check("outlet 1 is the same across", np.ptp(a[2][..., 0], axis=1).max(), 0)
    check("picture against outlet 1's shifts", np.abs(a[1] - moved(picture(), s)).max(), 5e-4)


def test_readback_is_the_edge_stage():
    v = main_run()[1]
    note("readback", (v["dim"], v["planes"], v["type"]))
    check("size and planes as the script expects (0 = yes)", 0.0 if v["dim"] == [1, ROWS] and v["planes"] == 4 and v["type"] == "float32" else 1.0, 0)
    g, t = np.array(v["rows"].split(), float).reshape(ROWS, 2), m.edge(picture())[:, 0]
    check("plane 1 against the right eighth", np.abs(g[:, 0] - t[:, 0]).max(), 1e-6)
    check("plane 2 against the whole row", np.abs(g[:, 1] - t[:, 1]).max(), 1e-6)


def expected(im):
    """The shifts the script settles on offline, given this still picture at 60 frames a second"""
    e = m.edge(im.astype(F32))[:, 0]
    r = node([script_job(60, 20, warm=0, strips="still", keep=1, set=dict(grip=.5, damping=.5, pull=1))], still=[[e[:, 0].tolist(), e[:, 1].tolist()]])[0]
    return m.rowshift(r["S"][-1], N)


def test_pull_and_feedback_bend_as_offline():
    """5 percent of the bend: Max's frame length is measured, not exactly 1/60 s"""
    out = main_run()[0]
    plain, fed = expected(picture()), expected(out["feedback"][1])
    size = np.abs(plain).max()
    note("largest shift offline, widths: Pull, Feedback", (round(size, 4), round(np.abs(fed).max(), 4)))
    check("the picture bends (0 = yes)", 0.0 if size > .005 else 1.0, 0)
    check("Pull 1, off the offline strip, share of the bend", around(shift(out["pull"]) - plain) / size, .05)
    check("Feedback, driven by the moved picture, share of the bend", around(shift(out["feedback"]) - fed) / size, .05)
    note("Feedback against the strip without it, share of the bend", round(around(shift(out["feedback"]) - plain) / size, 3))


def test_hit_and_roll():
    out = main_run()[0]
    a, b = shift(out["hit"]).mean(), shift(out["back"]).mean()
    note("mean shift three frames after a hit, and after one the other way", (round(a, 3), round(b, 3)))
    check("both are large (0 = yes)", 0.0 if min(abs(a), abs(b)) > .1 else 1.0, 0)
    check("opposite ways (0 = yes)", 0.0 if a * b < 0 else 1.0, 0)
    r = out["roll"]
    check("Roll moves no row sideways", np.abs(shift(r)).max(), 1e-6)
    d = np.arange(0, .2, .25 / N)               # heights downward
    err = [np.abs(r[1] - m.move(picture(), np.zeros(ROWS), -x)).mean() for x in d]
    note("full Roll, two frames in: heights down, mean difference", (round(float(d[int(np.argmin(err))]), 4), round(min(err), 5)))
    check("a positive Roll moves the picture down (0 = yes)", 0.0 if d[int(np.argmin(err))] > .01 and min(err) < .02 else 1.0, 0)


def test_two_copies():
    """On black Pull does nothing, so the copy that gets no messages must stay exactly still."""
    black = np.zeros((N, N, 4), F32); black[..., 3] = 1
    out = play([(REST + [["detune", .4]], 200, None), ([["hit"]], 3, "two")], two_copies(), black)["two"]
    check("four outlets captured (0 = yes)", 0.0 if set(out) == {1, 2, 3, 4} else 1.0, 0)
    check("copy 1 moves (0 = yes)", 0.0 if np.abs(out[2][..., 0] - .5).max() > .05 else 1.0, 0)
    check("copy 2 stays still", np.abs(out[4][..., :3] - .5).max(), 0)


def test_script_time():
    """NF-001, 1 ms: the script's own 5 s averages, read from Max's log, while it slips with every control up.
    The log leaves out the name of the `print`. The unpacking of the readback is not in this number."""
    start = MAXLOG.stat().st_size
    play([(REST + [["grip", .2], ["pull", 1], ["detune", .9], ["roll", .5], ["timing", 1]], 1400, None), ([["timing", 0]], 5, None)])
    with open(MAXLOG, "rb") as f:
        f.seek(start)
        ms = [float(x) for x in re.findall(r"info\] \[\d+\] ms ([\d.e-]+)", f.read().decode("utf8", "replace"))]
    note("ms per frame, 5 s averages", ms)
    check("windows logged, at least two (0 = yes)", 0.0 if len(ms) >= 2 else 1.0, 0)
    check("slowest window, ms", max(ms), 1.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
