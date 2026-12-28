"""
bench_firefly_module.py -- f_firefly T010: the shipped patcher in the live module bench. The Node check (test_firefly_engine.py)
covers the engine's rules; this covers what only Max can: the patcher loads clean, `r draw` ticks it, the 8 x 1 float32 texture has
its channels in the right order (a Jitter matrix is alpha first), the eight bang outlets and the count agree, bypass holds, two copies
differ, and the script's time against NF-001 (0.2 ms).

Wrapper outlets: 1 copy A's texture; 2 a 3 x 1 float32 matrix made here [bangs seen on outlets 1-8, sum of outlet 9, ms per tick, numbers seen on outlet 10];
3 copy B's texture (no messages). Timing: `timeit` sends 2000 `tick`s to copy A at once and divides the elapsed time by 2000, so it
includes the matrix, texture upload, bangs and display send: an upper bound on the script.

Needs Max with tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Run:  tests/bench.sh -q tests/modules/f_firefly/bench_firefly_module.py
"""
GROUP = "regression"
ORDER = 175

import paths as _paths
import json
import sys

import numpy as np

import benchclient as bc
import jxf
from harness import check, note, run

TICKS = 2000


def wrapper_patch():
    B, L = [], []

    def box(i, maxclass, text, rect, nin, nout, types=None, **kw):
        b = {"id": i, "maxclass": maxclass, "numinlets": nin, "numoutlets": nout, "outlettype": types or [""] * nout, "patching_rect": rect}
        if text is not None:
            b["text"] = text
        b.update(kw)
        B.append({"box": b})

    def new(i, text, x, y, nin=1, nout=1, types=None, **kw):
        box(i, "newobj", text, [x, y, 120.0, 22.0], nin, nout, types, **kw)

    def ln(a, ao, b, bi):
        L.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})

    for i, x, name in (("modA", 20.0, "bench_module"), ("modB", 600.0, "other")):
        box(i, "bpatcher", None, [x, 60.0, 254.0, 114.0], 1, 11, ["jit_gl_texture"] + ["bang"] * 8 + ["int", "int"], name="f_firefly.maxpat", varname=name)
    new("rin", "r bench_min1", 20.0, 20.0, 0, 1)
    new("sel", "route timeit", 140.0, 20.0, 2, 2)
    ln("rin", 0, "sel", 0); ln("sel", 1, "modA", 0)
    # timing: t b b b -> (right) cpuclock start, (middle) uzi of ticks, (left) cpuclock stop
    new("tt", "t b b b", 300.0, 20.0, 1, 3, ["bang"] * 3)
    new("c0", "cpuclock", 420.0, 200.0, 1, 1, ["float"])
    new("c1", "cpuclock", 300.0, 260.0, 1, 1, ["float"])
    new("uz", f"uzi {TICKS}", 360.0, 200.0, 2, 3, ["bang", "bang", "int"])
    box("tk", "message", "tick", [360.0, 230.0, 40.0, 22.0], 2, 1)
    new("sub", "- 0.", 300.0, 290.0, 2, 1, ["float"])
    new("div", f"/ {TICKS}.", 300.0, 320.0, 2, 1, ["float"])
    ln("sel", 0, "tt", 0); ln("tt", 2, "c0", 0); ln("tt", 1, "uz", 0); ln("tt", 0, "c1", 0)
    ln("c0", 0, "sub", 1); ln("c1", 0, "sub", 0); ln("uz", 0, "tk", 0); ln("tk", 0, "modA", 0); ln("sub", 0, "div", 0)
    # counters
    new("cnt", "counter", 20.0, 250.0, 5, 4, ["int", "", "", "int"])
    new("p1", "+ 1", 20.0, 280.0, 2, 1, ["int"])
    for k in range(1, 9):
        ln("modA", k, "cnt", 0)
    ln("cnt", 0, "p1", 0)
    new("tc", "t b i", 150.0, 250.0, 1, 2, ["bang", "int"])
    new("acc", "accum", 150.0, 280.0, 3, 1, ["int"])
    ln("modA", 9, "tc", 0); ln("tc", 1, "acc", 1); ln("tc", 0, "acc", 0)
    new("cn", "counter", 700.0, 250.0, 5, 4, ["int", "", "", "int"])
    new("p2", "+ 1", 700.0, 280.0, 2, 1, ["int"])
    new("tn", "t b", 700.0, 220.0, 1, 1, ["bang"])
    ln("modA", 10, "tn", 0); ln("tn", 0, "cn", 0); ln("cn", 0, "p2", 0)
    for i, (src, col) in enumerate((("p1", 0), ("acc", 1), ("div", 2), ("p2", 3))):
        box(f"set{i}", "message", f"setcell {col} 0 val 1. $1 $1 $1", [20.0 + 180 * i, 360.0, 175.0, 22.0], 2, 1, fontsize=9.0)
        ln(src, 0, f"set{i}", 0); ln(f"set{i}", 0, "mx", 0)
    new("mx", "jit.matrix 4 float32 4 1", 20.0, 400.0, 1, 2, ["jit_matrix", ""])
    new("drw", "r draw", 200.0, 400.0, 0, 1)
    new("tex", "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest", 20.0, 430.0, 1, 2, ["jit_gl_texture", ""])
    ln("drw", 0, "mx", 0); ln("mx", 0, "tex", 0)
    for i, src in enumerate(("modA", "tex", "modB")):
        new(f"out{i}", f"s bench_mout{i + 1}", 20.0 + 160 * i, 470.0, 1, 0)
        ln(src, 0, f"out{i}", 0)
    return {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64", "modernui": 1},
                        "classnamespace": "box", "rect": [100.0, 100.0, 900.0, 520.0], "boxes": B, "lines": L}}


def job(segments):
    bc.reopen(ports=bc.MODULE_PORTS, patch="bench_module.maxpat")
    j, job_dir = bc.new_job("module", warmup=60, settle=6, timeout_ms=60000)
    j["wrapper"] = f"mjob_{j['id']}.maxpat"
    j["inputs"] = []
    j["segments"] = segments
    wrapper = bc.BENCH_DIR / j["wrapper"]
    wrapper.write_text(json.dumps(wrapper_patch(), indent=2))
    r = bc.run_job(j, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != wrapper:
            old.unlink()
    assert r["status"] != "stalled", r["errors"][-3:]
    frames = {tag: {k: jxf.read_rgba(job_dir / f"{tag}_out{k}.jxf") for k in ks} for tag, ks in (r.get("outputs") or {}).items()}
    return frames, r.get("errors") or []


def cells(frames, tag, k, n):
    assert tag in frames and k in frames[tag], f"no {tag} snapshot for outlet {k}: { {t: sorted(v) for t, v in frames.items()} }"
    a = frames[tag][k]
    check(f"{tag} out{k}: float32, 4 planes, {n} cells", float(a.dtype != np.float32 or a.size != 4 * n), 0.0)
    return a.reshape(-1, 4)


START = [0.05, 0.15, 0.25, 0.35, 0.45, 0.55, 0.65, 0.75]


def test_patcher():
    f, errors = job([
        {"params": [["rate", 0.05], ["coupling", 0], ["spread", 0], ["phases"] + START], "wait": 6, "snap": "set"},
        {"params": [["rate", 4], ["coupling", 0.3], ["spread", 0.5]], "wait": 90, "snap": "run1"},
        {"wait": 90, "snap": "run2"},
        {"params": [["bypass", 1]], "wait": 10, "snap": "held1"},
        {"wait": 60, "snap": "held2"},
        {"params": [["bypass", 0]], "wait": 30, "snap": "post"},
        {"params": [["rate", 1], ["timeit"]], "wait": 10, "snap": "timed"},
        {"params": [["clocks", 16], ["rate", 4]], "wait": 10, "snap": "big0"},
        {"wait": 90, "snap": "big1"},
    ])
    if errors:
        note("errors", errors[:5])
    check("no Max errors", float(len(errors)), 0.0)

    t = cells(f, "set", 1, 8)
    note("fills after `phases` at rate 0.05", [round(float(v), 4) for v in t[:, 0]])
    check("R is each clock's fill, clock 0 first", float(np.max(np.abs(t[:, 0] - np.array(START)))), 0.05)   # 6 to 8 frames at 0.05 Hz advance under 0.01
    check("G (flash) 0 before any firing", float(np.max(np.abs(t[:, 1]))), 0.0)
    check("B 0 and A 1", float(max(np.max(np.abs(t[:, 2])), np.max(np.abs(t[:, 3] - 1)))), 0.0)

    c = {tag: cells(f, tag, 2, 4)[:, 0] for tag in ("set", "run1", "run2", "held1", "held2", "post", "timed", "big0", "big1")}
    note("bangs, count sum, numbers", {tag: (float(v[0]), float(v[1]), float(v[3])) for tag, v in c.items()})
    check("`r draw` ticks it: clocks fire", float(c["run2"][0] - c["set"][0] < 8), 0.0)
    check("bangs on outlets 1-8 equal the counts from outlet 9", float(max(abs(v[0] - v[1]) for tag, v in c.items() if not tag.startswith("big"))), 0.0)
    check("bypass: no bangs while held", float(abs(c["held2"][0] - c["held1"][0])), 0.0)
    h1, h2 = cells(f, "held1", 1, 8), cells(f, "held2", 1, 8)
    check("bypass: the texture is unchanged", float(np.max(np.abs(h2 - h1))), 0.0)
    check("bypass 0 resumes", float(np.max(np.abs(cells(f, "post", 1, 8) - h2)) < 1e-3), 0.0)

    check("one number per counted clock", float(max(abs(v[3] - v[1]) for v in c.values())), 0.0)
    d0, d1 = c["big0"], c["big1"]
    check("16 clocks: clocks above 8 send a number and no bang", float((d1[1] - d0[1]) <= (d1[0] - d0[0])), 0.0)
    check("16 clocks: the texture is 16 wide", float(cells(f, "big1", 1, 16).shape[0] != 16), 0.0)
    a, b = cells(f, "run1", 1, 8), cells(f, "run1", 3, 8)
    check("two copies differ", float(np.max(np.abs(a[:, 0] - b[:, 0])) < 1e-3), 0.0)

    ms = float(c["timed"][2])
    note("ms per tick, upper bound on the script (NF-001)", round(ms, 4))
    check("timing measured", float(ms <= 0), 0.0)
    check("at most 0.2 ms per tick", ms, 0.2)


if __name__ == "__main__":
    sys.exit(run(globals()))
