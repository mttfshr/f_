"""
soap_frame.py -- f_soap T015: the eight heavy stages together in one frame, each once, at their own sizes. Times the
codeboxes in src/f_soap ("new") against the ones of commit f36fb1dd ("old", before the reads were cut) in turn, in the same run, since frame
times drift from run to run. Earlier results: soap_frame_result_1.txt (T008, stand-ins), soap_frame_result_2.txt (T015, the old codeboxes).

Makes a scratch copy of the codebox bench (scratch/probes/soap_bench/, same ports) whose eight slots each hold a different
stage, runs it at an unlocked frame rate, then closes it and opens the normal bench again. Nothing is extrapolated: the
frame time, the bench's own work included, is a ceiling for these eight stages. About 6 minutes, silent, Max in front.
Run from the repo root (Max open):
    . tests/_log.sh; uv run --no-project --with numpy python3 .specify/max_probes/soap_frame.py
"""
import json
import shutil
import subprocess
import sys

import numpy as np

import benchclient as bc
import jxf
import paths
import soap_mirror as m
from bench_soap import code as shipped, flow, flt
from genjit import write_genjit

HOLD = "out1 = nearest(in1, norm);"
OLD = "f36fb1dd"
OPENING = {f"age_{k}": .2 for k in "abcd"}                    # four holes opening at once: the most work
CLOSED = {f"ring_{k}": 0 for k in "abcd"}                     # no hole anywhere: most frames
NORMAL = bc.BENCH_DIR
HERE = paths.REPO / "scratch" / "probes" / "soap_bench"
OUT = paths.REPO / "scratch" / "probes" / "soap_frame_result.txt"
lines = []


def code(stage):
    if stage == "hold":
        return HOLD
    if stage.startswith("old "):
        name = stage[4:]
        name = f"dst_{name}" if name in ("fx", "fy", "iy", "ix") else name
        return subprocess.run(["git", "show", f"{OLD}:src/f_soap/codebox_{name}.gen"], cwd=paths.REPO, check=True, capture_output=True, text=True).stdout
    return shipped(stage)


def noise(h, w, seed, lo=0.0, hi=1.0):
    return np.random.default_rng(seed).uniform(lo, hi, (h, w, 4)).astype(np.float32)


def say(s):
    print(s, flush=True)
    lines.append(s)
    OUT.write_text("\n".join(lines) + "\n")


def make_copy():
    shutil.rmtree(HERE, ignore_errors=True)
    HERE.mkdir(parents=True)
    js = (NORMAL / "bench.js").read_text()
    for old, new in (('p.message("dim", job.dim[0], job.dim[1]);', 'p.message("dim", job.slots[s - 1].dim[0], job.slots[s - 1].dim[1]);'),
                     ('p.message("gen", job.gen);', 'p.message("gen", job.slots[s - 1].gen);'),
                     ("    var params = job.params || {};\n    for (var s = 1; s <= activeSlots; s++) {\n",
                      "    for (var s = 1; s <= activeSlots; s++) {\n        var params = job.slots[s - 1].params;\n")):
        assert js.count(old) == 1, old
        js = js.replace(old, new)
    js = js.replace("    setupSlots(1);\n    loadInputs();\n    startWatchdog();", "    setupSlots(job.slots.length);\n    loadInputs();\n    startWatchdog();")
    (HERE / "soap_frame_bench.js").write_text(js)
    pat = json.loads((NORMAL / "bench.maxpat").read_text())
    box = {b["box"].get("varname"): b["box"] for b in pat["patcher"]["boxes"]}
    script = [b["box"] for b in pat["patcher"]["boxes"] if b["box"].get("text") == "js bench.js"]
    assert len(script) == 1
    script[0]["text"] = "js soap_frame_bench.js"
    gates = {box[n]["id"] for n in ("bench_gate", "bench_gate2", "bench_gate3", "bench_gate4")}
    moved = 0
    for ln in pat["patcher"]["lines"]:                       # pictures are taken from the last slot (plain copies fill the slots after the one looked at)
        ln = ln["patchline"]
        if ln["source"][0] == box["bench_p1"]["id"] and ln["destination"][0] in gates:
            ln["source"][0] = box["bench_p8"]["id"]
            moved += 1
    assert moved == 4, moved
    (HERE / "soap_frame_bench.maxpat").write_text(json.dumps(pat))
    shutil.copy(NORMAL / "bench_default.genjit", HERE)


def frame(slots, inputs, tag, mode="performance"):
    job, d = bc.new_job(mode, dim=[256, 256], type="float32", warmup=40, chain=len(slots), measure_ms=1500,
                        target_fps=1000, timeout_ms=40000)
    job["slots"], job["inputs"] = [], []
    for i, (box, dim, params) in enumerate(slots):
        g = f"soapframe_{tag}_{i}"
        write_genjit(HERE / f"{g}.genjit", code(box), min_inputs=6, min_outputs=4)
        job["slots"].append({"gen": g, "dim": list(dim), "params": flt(params)})
    for i, a in enumerate(inputs):
        jxf.write_rgba(d / f"in{i + 1}.jxf", a)
        job["inputs"].append(f"in{i + 1}.jxf")
    r = bc.run_job(job, d)
    pic = bc._read_settled(jxf.read_rgba, d / "out.jxf") if mode == "correctness" and r["status"] == "ok" else None
    shutil.rmtree(d, ignore_errors=True)
    if r["status"] != "ok" or r["errors"]:
        say(f"FAIL {tag}: {r['status']} {r['errors'][:4]}")
        sys.exit(1)
    if mode == "correctness":
        return pic
    return 1000 / r["fps"], 1000 / r["fps_baseline_k0"]


def scene(w, h, rw, rh):
    tw, th = 2 * w, 2 * h
    mw, mh = m.modes(w, h)
    f, t = {"grid_w": w, "grid_h": h}, {"grid_w": tw, "grid_h": th}
    # inlet 0 comes from the slot before; inlets 1 to 5 are shared, so some stages read a larger texture than they will (never smaller)
    ins = [flow(h, w, 1), noise(th, tw, 2, 0, .8), noise(rh, rw, 3), noise(rh, rw, 4), noise(rh, rw, 5), flow(h, w, 6)]
    film = ("film", (tw, th), {**t, **OPENING, "pic_taps": 4, "src_picture": 1})
    old = [("carry", (w, h), {**f, "taps": 8}), ("fx", (w, h), {"axis_cells": w}), ("fy", (w, h), {"axis_cells": h}),
           ("iy", (w, h), {"axis_cells": h}), ("ix", (w, h), {"axis_cells": w}), ("hole", (tw, th), {**t, **OPENING}), film, ("look", (rw, rh), t)]
    old = [("old " + k, dim, p) for k, dim, p in old]
    new = [("carry", (w, h), {**f, "taps": 8}), ("fx", (mw, h), {"axis_cells": w, "modes_kept": mw}), ("fy", (mw, mh), {"axis_cells": h, "modes_kept": mh}),
           ("iy", (mw, h), {"axis_cells": h, "modes_kept": mh}), ("ix", (w, h), {"axis_cells": w, "modes_kept": mw}), ("hole", (tw, th), {**t, **OPENING}),
           film, ("look", (rw, rh), t)]
    calm = new[:5] + [("hole", (tw, th), {**t, **CLOSED}), ("film", (tw, th), {**t, "src_picture": 0}), new[7]]      # nothing plugged into the picture inlet
    light = [("spec", (mw, mh), {**f, "modes_w": mw, "modes_h": mh}), ("hold", (w, h), {}), ("hold", (tw, th), {}), ("hold", (tw, th), {}),
             ("table", (2048, 1), {"lamp_on": 0})]
    return ins, new, {"old, 8 stages": old, "new, 8 stages": new, "new, no holes": calm, "old, no look": old[:7], "new, no look": new[:7],
                      "old, 4 looks": old[7:] * 4, "new, 4 looks": new[7:] * 4, "5 light stages": light}


def main():
    make_copy()
    try:
        bc.BENCH_DIR = HERE
        bc.reopen(patch="soap_frame_bench.maxpat")            # closes the open bench first; the copy takes its ports
        for name, size in (("1920 x 1080", (256, 144, 1920, 1080)), ("1080 x 1080", (256, 256, 1080, 1080))):
            ins, all8, sets = scene(*size)
            for n in range(1, 9):                            # is every stage's picture really there?
                pic = frame(all8[:n] + [("hold", all8[n - 1][1], {})] * (8 - n), ins, f"{size[1]}_pic{n}", "correctness")
                ok = pic is not None and pic.shape[:2] == tuple(all8[n - 1][1][::-1]) and np.isfinite(pic).all() and pic[..., :3].std() > 1e-4
                say(f"{'ok  ' if ok else 'FAIL'} {name} picture after {all8[n - 1][0]:5s}: {pic.shape[1]} x {pic.shape[0]}, spread {pic[..., :3].std():.4f}")
                if not ok:
                    sys.exit(1)
            got = {k: [] for k in sets}
            for rep in range(5):
                for i, (k, slots) in enumerate(sets.items()):
                    got[k].append(frame(slots, ins, f"{size[1]}_{i}"))
            for k, v in got.items():
                a, z = np.array(v).T
                say(f"{name}  {k:18s} frame {np.median(a):5.2f} ms ({a.min():.2f} to {a.max():.2f}), empty bench {np.median(z):.2f} ({z.min():.2f} to {z.max():.2f})")
        say("ALL DONE")
    finally:
        bc.BENCH_DIR = NORMAL
        bc.reopen()


if __name__ == "__main__":
    main()
