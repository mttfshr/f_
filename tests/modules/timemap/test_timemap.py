"""Tier 1 for f_timemap.  Ground truth: frame i is filled with the value i, so a read must return
newest - delay.  The last test runs the shipped script under node with a stub JitterObject."""
import json
import shutil
import subprocess
import textwrap
import sys

import numpy as np

import paths as _paths
from harness import check, run, skip
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "timemap"))
import timemap_mirror as tm  # noqa: E402

REPO = _paths.REPO


def err(a, b):
    return float(np.max(np.abs(np.asarray(a) - b)))


def filled(n, shape=(2, 5, 1)):
    r = tm.Ring()
    for i in range(n):
        r.push(np.full(shape, float(i)))
    return r


def test_read_is_newest_minus_delay():
    worst = 0.0
    for n in (1, 2, 120, 121, 122, 300):
        for m in (0.0, 0.25, 0.5, 1.0):
            out = tm.read(filled(n), np.full((2, 5), m), depth=40, offset=3)
            worst = max(worst, err(out, n - 1 - min(3 + m * 40, min(n, 121) - 1)))
    check("read = newest - clamped delay, 6 fill counts x 4 map values", worst, 1e-9)


def test_oldest_never_blends_with_newest():
    out = tm.read(filled(150), np.full((2, 5), 1.0), depth=120, offset=120)
    check("max delay gives the oldest stored frame", err(out, 150 - 121), 1e-9)


def test_interp_off_rounds():
    out = tm.read(filled(70), np.full((2, 5), 0.5), depth=5, interp=False)
    check("interp off rounds 2.5 up to 3 frames back", err(out, 69 - 3), 1e-9)


def test_restart_on_size_change_and_reset():
    r = filled(140)
    check("a size change restarts the count", float(r.push(np.zeros((3, 3, 1))) != (0, 1)), 0.0)
    r.reset()
    check("after reset the read is black", err(tm.read(r, np.ones((3, 3))), 0), 0.0)


def test_frozen_keeps_frames_through_a_size_change():
    r = filled(20)
    r.frozen = True
    check("frozen ignores a new size", float(r.push(np.zeros((9, 9, 1))) != (19, 20)), 0.0)
    check("frozen keeps the newest frame", err(tm.read(r, np.zeros((2, 5))), 19), 1e-9)


def test_shipped_script_matches_mirror():
    if not shutil.which("node"):
        skip("node not installed")
    script = (REPO / "package/javascript/f_timemap_ring.js").read_text()
    harness = textwrap.dedent("""
        var autowatch, inlets, outlets, inlet = 0, jsarguments = ["s"], log = [], size = [8, 4];
        function outlet() { var a = Array.prototype.slice.call(arguments); if (a[0] === 1) log.push([a[1], a[2]]); }
        function JitterObject() { this.name = "t"; this.dim = size; this.jit_gl_texture = function () {}; this.freepeer = function () {}; }
    """) + script + textwrap.dedent("""
        function push(n) { for (var i = 0; i < n; i++) jit_gl_texture("x"); }
        push(122); freeze(1); size = [2, 2]; texIn.dim = size; push(1); freeze(0); push(1); reset(); push(1);
        console.log(JSON.stringify(log.slice(121)));
    """)
    got = json.loads(subprocess.run(["node", "-e", harness], capture_output=True, text=True, check=True).stdout)
    check("shipped script: head and written through wrap, freeze, size change, reset",
          float(got != [[0, 121], [0, 121], [0, 1], [0, 1]]), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
