"""
bench_sirds_module_cost.py -- what the built f_sirds (13 jit.gl.pix) costs a frame at 1920 x 1080 and 3840 x 2160 (tasks.md T001).
NOT a gate: a record. Target for a typical module: 2 ms at 1080p (.specify/plan.md).

The pattern texture sets the module's size (@adapt 1), so it is fed at the size measured, with vs_render at the same size. Frames are
asked for at 1000 fps and the frame time is read over windows of 60 frames with 0, 1 and several copies, all getting the pattern and
depth. A copy that fits inside the bench's own frame time does not show, so the per-copy figure is the slope between 1 copy and the
most copies; "1 copy minus none" is printed too.

Needs Max with tests/bench/bench_module.maxpat (it opens it), in the foreground, every Vsynth patch closed.
Run:  tests/bench.sh -q tests/modules/sirds/bench_sirds_module_cost.py
"""
GROUP = "record"
ORDER = 204

import json
import sys

import numpy as np

import benchclient as bc
import jxf
import modulebench as mb
import paths as _paths
from harness import check, note, run

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

WINDOW, WINDOWS = 60, 5


def wrapper(copies):
    """`copies` modules on the same two inlets. With none, a plain cord keeps the outlet fed."""
    w = mb.make_wrapper("f_sirds.maxpat", 2, 1)["patcher"]
    if copies == 0:
        w["boxes"] = [b for b in w["boxes"] if b["box"]["id"] in ("rin1", "sout1")]
        w["lines"] = [{"patchline": {"source": ["rin1", 0], "destination": ["sout1", 0]}}]
    for k in range(2, copies + 1):
        w["boxes"].append({"box": {"id": f"mod{k}", "maxclass": "bpatcher", "name": "f_sirds.maxpat", "numinlets": 2,
                                   "numoutlets": 1, "varname": f"bench_module{k}",
                                   "patching_rect": [20.0 + 60 * k, 400.0, 50.0, 50.0]}})
        w["lines"] += [{"patchline": {"source": [f"rin{i + 1}", 0], "destination": [f"mod{k}", i]}} for i in (0, 1)]
    return {"patcher": w}


def frame_ms(w, h, copies, textures):
    cr.ensure_bench()
    job, job_dir = bc.new_job("module", warmup=60, settle=6, timeout_ms=300000)
    job["wrapper"] = f"mjob_{job['id']}.maxpat"
    job["inputs"] = []
    for i, a in enumerate(textures):
        jxf.write_rgba(job_dir / f"in{i + 1}.jxf", a)
        job["inputs"].append(f"in{i + 1}.jxf")
    marks = [dict(mark=f"t{k}", wait=WINDOW) for k in range(WINDOWS + 1)]
    job["segments"] = [dict(vsctl=[["dim", w, h], ["fps", 1000]], params=[["depth_factor", 0.15]], wait=90,
                            snap="look")] + marks
    job["restore"] = [["fps", 60], ["dim", 640, 640]]
    path = bc.BENCH_DIR / job["wrapper"]
    path.write_text(json.dumps(wrapper(copies)))
    r = bc.run_job(job, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in (r.get("errors") or []) if "getattr" not in e]
    assert not errs, f"max errors: {errs[:4]}"
    size = jxf.read_rgba(job_dir / "look_out1.jxf").shape
    assert size == (h, w, 4), f"the module drew at {size}, not {w} x {h}"
    ms = [(r[f"t{k + 1}"]["ms"] - r[f"t{k}"]["ms"]) / (r[f"t{k + 1}"]["frame"] - r[f"t{k}"]["frame"])
          for k in range(WINDOWS)]
    return float(np.median(ms))


def rows(label, w, h, counts):
    rng = np.random.default_rng(1)
    tex = [rng.random((h, w, 4)).astype(np.float32) for _ in range(2)]
    for t in tex:
        t[..., 3] = 1.0
    t = {}
    for c in counts:
        t[c] = frame_ms(w, h, c, tex)
        note(f"{label}, {c} copies: median ms a frame", round(t[c], 2))
    most = counts[-1]
    note(f"{label}: 1 copy minus none, ms (hidden if under the bench's own frame time)", round(t[1] - t[0], 2))
    note(f"{label}: per copy, slope from 1 to {most} copies, ms", round((t[most] - t[1]) / (most - 1), 2))
    check(f"{label}: figures came back (0 = yes)", float(not all(v > 0 for v in t.values())), 0)


def test_cost_1080p():
    rows("1920 x 1080", 1920, 1080, (0, 1, 4, 8))


def test_cost_4k():
    rows("3840 x 2160", 3840, 2160, (0, 1, 2, 4))


if __name__ == "__main__":
    sys.exit(run(globals()))
