"""
bench_timemap.py -- tier 2 for f_timemap on the SHIPPED patcher (module bench, segments timeline).

Frames are told apart by their gray level.  The store is filled with A, then fed B for about 30 frames and
frozen, so delays under about 30 read B and longer ones read A.  Exact frame counts are not assumed.
"""
GROUP = "regression"
ORDER = 194

import json
import sys

import numpy as np

import paths as _paths
import benchclient as bc
import jxf
import modulebench as mb
from harness import check, note, run

N = 64
# gray levels k/255: exact through the 8-bit store
A, B, C = 40, 200, 120


def gray(v):
    x = np.full((N, N, 4), np.float32(v) / np.float32(255), np.float32)
    x[..., 3] = 1.0
    return x


def ramp():
    x = gray(0)
    x[..., :3] = np.linspace(0, 1, N, dtype=np.float32)[None, :, None]
    return x


def real_errors(res):
    # `getattr` on load is the library-wide moduleSize message (gates row P-console)
    return [e for e in res.get("errors", []) if e != "jpatcher: doesn't understand getattr"]


def job_run(segments, inputs, wrapper, restore=(), timeout_ms=60000):
    """inputs: {filename: array}; the first two names are loaded into inlets 0 and 1."""
    bc.reopen(ports=bc.MODULE_PORTS, patch="bench_module.maxpat")
    job, job_dir = bc.new_job("module", warmup=20, settle=6, timeout_ms=timeout_ms)
    job["wrapper"] = f"mjob_{job['id']}.maxpat"
    for name, arr in inputs.items():
        jxf.write_rgba(job_dir / name, arr)
    job["inputs"] = list(inputs)[:2]
    job["segments"], job["restore"] = segments, list(restore)
    path = bc.BENCH_DIR / job["wrapper"]
    path.write_text(json.dumps(wrapper, indent=2))
    res = bc.run_job(job, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    return res, job_dir


def test_reads():
    p = lambda **kw: [[k, v] for k, v in kw.items()]
    segs = [
        {"params": p(depth=120, offset=0, interp=0, freeze=0), "wait": 220, "snap": "fill"},
        {"inputs": ["b.jxf"], "wait": 30},
        {"params": p(freeze=1), "wait": 10, "snap": "m0"},
        {"inputs": [None, "m1.jxf"], "wait": 10, "snap": "m1"},
        {"inputs": [None, "ramp.jxf"], "wait": 10, "snap": "step"},
        {"params": p(interp=1), "wait": 10, "snap": "blend"},
        {"params": p(interp=0, depth=0, offset=90), "wait": 10, "snap": "off90"},
        {"params": p(offset=5), "wait": 10, "snap": "off5"},
        {"inputs": ["c.jxf"], "params": p(offset=0), "wait": 20, "snap": "frozen"},
        {"params": p(freeze=0), "wait": 10, "snap": "live"},
        {"params": [["reset"], ["offset", 120]], "wait": 5, "snap": "reset"},
    ]
    inputs = {"a.jxf": gray(A), "m0.jxf": gray(0), "b.jxf": gray(B), "c.jxf": gray(C),
              "m1.jxf": gray(255), "ramp.jxf": ramp()}
    res, d = job_run(segs, inputs, mb.make_wrapper("f_timemap.maxpat", 2, 1))
    errs = real_errors(res)
    note("status / console", f"{res.get('status')} {res.get('errors')}")
    check("job ran with no Max errors beyond the known load line", float(res.get("status") == "stalled" or bool(errs)), 0.0)

    def img(tag):
        return jxf.read_rgba(d / f"{tag}_out1.jxf")[..., 0] * 255.0

    def flat(tag, v, label):
        check(f"{label} (gray {v})", float(np.max(np.abs(img(tag) - v))), 1.0)

    flat("fill", A, "filled store reads A at every delay")
    flat("m0", B, "map 0 is the newest frame")
    flat("m1", A, "map 1 is Depth 120 back")
    row = img("step")[img("step").shape[0] // 2]
    edge = float(np.argmax(np.abs(row - A) < 2)) / row.size
    note("ramp map: B-to-A edge", f"x = {edge:.3f}, i.e. about {edge * 120:.0f} frames back")
    check("ramp map: left is B, right is A, one edge", float(not (abs(row[0] - B) < 2 and abs(row[-1] - A) < 2
                                                                   and 0.15 < edge < 0.45)), 0.0)
    mid = lambda r: int(np.sum((np.abs(r - A) > 2) & (np.abs(r - B) > 2)))
    check("Step has no in-between grays", float(mid(row)), 0.0)
    blend = img("blend")[img("blend").shape[0] // 2]
    note("Blend in-between pixels", mid(blend))
    check("Blend mixes the two frames at the edge", float(mid(blend) == 0), 0.0)
    flat("off90", A, "Offset 90 reads A")
    flat("off5", B, "Offset 5 reads B")
    flat("frozen", B, "frozen ignores a new input")
    flat("live", C, "Depth 0, Offset 0 is the input")
    flat("reset", C, "after Reset, Offset 120 is limited to the frames written")


if __name__ == "__main__":
    sys.exit(run(globals()))
