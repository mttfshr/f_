"""
bench_timemap_cost.py -- f_timemap cost at 1920 x 1080 in vs_render, uncapped (fps 1000).

Frame time with 0, 4, 8 and 12 chained instances (121 frames each, about 1 GB each at this size).  The slope
is the cost of one instance, including the per-frame copy into the store.  A record, not a gate.
"""
GROUP = "record"
ORDER = 195

import sys

import numpy as np

import paths as _paths
from harness import check, note, run
sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "timemap"))
import bench_timemap as bt  # noqa: E402
import jxf  # noqa: E402

W, H, FRAMES = 1920, 1080, 600


def wrapper(k):
    boxes = [{"box": {"id": "rin", "maxclass": "newobj", "text": "r bench_min1", "numinlets": 0, "numoutlets": 1,
                      "outlettype": [""], "patching_rect": [20.0, 20.0, 85.0, 22.0]}},
             {"box": {"id": "sout", "maxclass": "newobj", "text": "s bench_mout1", "numinlets": 1, "numoutlets": 0,
                      "patching_rect": [20.0, 900.0, 95.0, 22.0]}}]
    lines, prev = [], "rin"
    for i in range(k):
        boxes.append({"box": {"id": f"mod{i}", "maxclass": "bpatcher", "name": "f_timemap.maxpat", "numinlets": 2,
                              "numoutlets": 1, "outlettype": [""], "patching_rect": [20.0, 60.0 + 200 * i, 150.0, 120.0]}})
        lines.append({"patchline": {"source": [prev, 0], "destination": [f"mod{i}", 0]}})
        prev = f"mod{i}"
    lines.append({"patchline": {"source": [prev, 0], "destination": ["sout", 0]}})
    return {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64",
                                                       "modernui": 1},
                        "classnamespace": "box", "rect": [100.0, 100.0, 500.0, 700.0], "boxes": boxes, "lines": lines}}


def frame_ms(k):
    frame = np.random.default_rng(0).integers(0, 256, (H, W, 4)).astype(np.float32) / np.float32(255)
    segs = [{"vsctl": [["dim", W, H], ["fps", 1000]], "wait": 200},
            {"mark": "t0", "wait": FRAMES},
            {"mark": "t1", "wait": 1, "snap": "end"}]
    res, d = bt.job_run(segs, {"in.jxf": frame}, wrapper(k), restore=[["fps", 60], ["dim", 640, 640]],
                        timeout_ms=180000)
    if res.get("status") == "stalled" or bt.real_errors(res):
        raise RuntimeError(f"{k} instances: {res.get('status')} {res.get('errors')}")
    out = jxf.read_rgba(d / "end_out1.jxf")
    # unpatched map and Offset 0: every instance must pass the live frame through, at the render size
    check(f"{k} instances: output is {W} x {H}", float(out.shape[:2] != (H, W)), 0.0)
    check(f"{k} instances: output is the input", float(np.abs(out[..., :3] - frame[..., :3]).mean()), 0.01)
    return (res["t1"]["ms"] - res["t0"]["ms"]) / (res["t1"]["frame"] - res["t0"]["frame"])


def test_cost():
    ms = {k: frame_ms(k) for k in (0, 4, 8, 12)}
    for k, v in ms.items():
        note(f"{k} instances: ms per frame", f"{v:.2f}")
    for k in (4, 8, 12):
        note(f"per instance from {k}", f"{(ms[k] - ms[0]) / k:.2f} ms")
    check("cost measured (four runs completed)", float(len(ms) != 4), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
