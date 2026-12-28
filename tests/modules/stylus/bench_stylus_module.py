"""
bench_stylus_module.py -- the built f_stylus in the live module bench (tasks.md T015): the picture passes with its circles,
and two copies each read their own circle into their own buffer~.  640 x 640 render, one still picture.

The sound itself is not heard here (T013's recording and test_stylus.py cover the player).  Bypass is in
tests/contracts/bench_modules.py.

Max loads the f_ package from the main checkout: in a worktree, until the branch is merged, copy f_stylus.maxpat and its
two .js files into tests/bench/ for the run and delete them after.
Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/stylus/bench_stylus_module.py
"""
GROUP = "regression"
ORDER = 191

import json
import sys
from pathlib import Path

import numpy as np

import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
import stylus_mirror as m
from gpu_sim import F32
from harness import check, note, run

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

N = 640


def picture():
    y, x = np.mgrid[:N, :N] / N
    im = np.empty((N, N, 4), F32)
    im[..., :3] = (0.5 + 0.25 * np.sin(17 * x + 5 * y) + 0.2 * np.sin(9 * y - 13 * x * x))[..., None]
    im[..., 3] = 1
    return im


def two_copies():
    """Copy 1 gets the messages and the picture, copy 2 only the picture."""
    w = mb.make_wrapper("f_stylus.maxpat", 1, 1)["patcher"]
    w["boxes"].append({"box": {"id": "mod2", "maxclass": "bpatcher", "name": "f_stylus.maxpat", "numinlets": 1, "numoutlets": 3,
                               "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}})
    w["boxes"].append({"box": {"id": "pick", "maxclass": "newobj", "text": "routepass jit_gl_texture", "numinlets": 1,
                               "numoutlets": 2, "outlettype": ["", ""], "patching_rect": [500.0, 30.0, 160.0, 22.0]}})
    w["lines"] += [{"patchline": {"source": ["rin1", 0], "destination": ["pick", 0]}},
                   {"patchline": {"source": ["pick", 0], "destination": ["mod2", 0]}}]
    return {"patcher": w}


def play(messages, frames=200):
    cr.ensure_bench()
    cr.refresh_file_db(1.0)
    q, d = bc.new_job("module", warmup=60, settle=6, timeout_ms=60000)
    q["wrapper"], q["inputs"] = f"mjob_{q['id']}.maxpat", ["in1.jxf"]
    q["segments"] = [dict(params=messages, wait=frames, snap="end")]
    jxf.write_rgba(d / "in1.jxf", picture())
    path = bc.BENCH_DIR / q["wrapper"]
    path.write_text(json.dumps(two_copies()))
    r = bc.run_job(q, d, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs and r["status"] in ("ok", "error"), f"{r['status']}: {errs[:4]}"          # "error": only Max's getattr lines
    return jxf.read_rgba(d / "end_out1.jxf").astype(np.float64)


# Slot 1, version 0 of each copy's buffer~, every 64th point of the left channel.  The buffer's name follows the ring pix's.
WAVES = """(function () {
    var w = obj("bench_mslot").subpatcher(), out = {};
    for (var o = w.firstobject; o; o = o.nextobject) {
        if (o.varname !== "bench_module" && o.varname !== "bench_module2") continue;
        var pix = collect(o.subpatcher(), function (b) { return b.maxclass === "jit.gl.pix"; }, []);
        for (var i = 0; i < pix.length; i++) {
            var name = String(pix[i].getattr("name"));
            if (name.indexOf("_stylus_ring") < 0) continue;
            var b = new Buffer(name.replace("_stylus_ring", "_stylus_wave")), v = [];
            for (var k = 0; k < 128; k++) v.push(Number(b.peek(1, 18432 + 64 * k, 1)));
            out[o.varname] = { name: name, frames: b.framecount(), wave: v.join(" ") };
        }
    }
    return out;
})()"""


def expected(radius):
    strip = m.ring(picture(), radius=radius, width=0.5)
    return np.asarray(m.waves(strip[0, :, 0]))[:8192:64]


def test_picture_passes_and_copies_keep_their_own_waves():
    """5e-3 on the waves: the ring is good to 5e-4 in brightness, and the script's gain is 2."""
    out = play([["radius", 0.3]])
    want = m.show(picture(), radius=0.3, width=0.5)
    check("outlet 0: the picture with the circles, share of pixels off", np.mean(np.abs(out - want).max(axis=2) > 2e-3), 0.002)
    back = mb.bench_eval(WAVES)
    assert back.get("ok"), back
    v = back["value"]
    note("buffer~ of each copy", {k: (x["name"], x["frames"]) for k, x in v.items()})
    check("two copies, two buffers (0 = yes)", 0.0 if len({x["name"] for x in v.values()}) == 2 else 1.0, 0)
    for k, radius in (("bench_module", 0.3), ("bench_module2", 0.2)):
        got = np.array(v[k]["wave"].split(), float)
        check(f"{k}: its wave is its own circle's (radius {radius})", np.abs(got - expected(radius)).max(), 5e-3)
    note("the two expected waves differ by up to", round(float(np.abs(expected(0.3) - expected(0.2)).max()), 3))


if __name__ == "__main__":
    sys.exit(run(globals()))
