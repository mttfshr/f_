"""
bench_blur_chain_cost.py -- f_blur T004: what the chain of .specify/stable/f_blur/plan.md costs in vs_render at 1920 x 1080,
before any module exists. NOT a gate.

For each Width a scratch bpatcher is written into tests/bench/ holding the real chain of jit.gl.pix objects (the three
codeboxes, sizes from the mirror's plan, no gates or script). It runs 0, 4, 8 and 12 copies with the frame clock asked for
1000 fps, twice, the second time in reverse order; a run is the median of its windows and ms per copy is the least-squares
slope on copies. (With 0, 1, 2 and 4 copies run once the noise was larger than the signal: `20261231-173829-bench.log`.) The first copy's output is compared with the
mirror, so a Param that did not arrive cannot pass as a cheap run. The last rows resize the halving textures by one pixel
every 100 ms, to size what crossing a level costs. The script's own time is not in here.

Needs Max with tests/bench/bench_module.maxpat able to open and every Vsynth patch closed.
Run:  tests/bench.sh -q tests/modules/blur/bench_blur_chain_cost.py
"""
GROUP = "record"
ORDER = 191

import json
import sys

import paths as _paths

import numpy as np

import benchclient as bc
import genjit
import jxf
import modulebench as mb
from harness import check, note, run
import blur_mirror as m

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402

W, H = 1920, 1080
F32 = np.float32
COPIES = (0, 4, 8, 12)
WINDOW, WINDOWS = 60, 7
WIDTHS = (0.002, 0.005, 0.05, 0.2)          # 0.002 is the dearest level 0 case: two full-size blur passes
SRC = _paths.REPO / "src" / "f_blur"


def stage_size(n, level, levels):
    return -(-n // 2 ** level) + m.MARGIN * 2 ** (levels - level)


def box(i, text, x, y, nin=1, nout=1, cls="newobj"):
    b = {"id": i, "maxclass": cls, "numinlets": nin, "numoutlets": nout, "outlettype": [""] * nout,
         "patching_rect": [float(x), float(y), 150.0, 22.0]}
    if cls in ("newobj", "message"):
        b["text"] = text
    return {"box": b}


def cord(a, ao, b, bi):
    return {"patchline": {"source": [a, ao], "destination": [b, bi]}}


def chain_patch(width, sweep=False):
    levels, sigma = m.plan(width, H)
    boxes = [box("in", "", 20, 20, 0, 1, "inlet"), box("out", "", 20, 600, 1, 0, "outlet"),
             box("t", "t l l", 20, 50, 1, 2), box("lb", "loadbang", 400, 20), box("dl", "delay 500", 400, 50, 2, 1)]
    lines = [cord("in", 0, "t", 0), cord("lb", 0, "dl", 0)]
    stages, size = [], (W, H)
    for k in range(1, levels + 1):
        dst = stage_size(W, k, levels), stage_size(H, k, levels)
        stages.append((f"down{k}", "down", dst, f"src_w {size[0]}, src_h {size[1]}, dst_w {dst[0]}, dst_h {dst[1]}"))
        size = dst
    for name, vertical in (("blurh", 0), ("blurv", 1)):
        stages.append((name, "blur", size, f"tex_w {size[0]}, tex_h {size[1]}, sigma {sigma}, vertical {vertical}"))
    stages.append(("last", "out", (W, H), f"tex_w {size[0]}, tex_h {size[1]}, ren_w {W}, ren_h {H}, level {levels}, "
                                          "gain 1., charge 0, bypass_gate 0"))
    prev = None
    for n, (name, code, dim, params) in enumerate(stages):
        nin = 2 if code == "out" else 1
        boxes.append(box(name, f"jit.gl.pix vsynth @gen blurcost_{code} @adapt 0 @dim {dim[0]} {dim[1]} @type float32",
                         20, 90 + 40 * n, nin, 2))
        boxes.append(box(f"p_{name}", params, 400, 90 + 40 * n, 2, 1, "message"))
        lines += [cord("dl", 0, f"p_{name}", 0), cord(f"p_{name}", 0, name, 0)]
        lines.append(cord(prev, 0, name, 0) if prev else cord("t", 0, name, 0))
        prev = name
    lines += [cord("t", 1, "last", 1), cord("last", 0, "out", 0)]          # the source reaches `last` before the chain
    if sweep:
        boxes += [box("go", "1", 700, 20, 2, 1, "message"), box("mt", "metro 100", 700, 50, 2, 1),
                  box("tg", "toggle", 700, 80, 1, 1), box("sl", "select 1 0", 700, 110, 2, 3)]
        boxes[-2]["box"].pop("text", None)
        boxes[-2]["box"]["maxclass"] = "toggle"
        lines += [cord("dl", 0, "go", 0), cord("go", 0, "mt", 0), cord("mt", 0, "tg", 0), cord("tg", 0, "sl", 0)]
        for n, (name, code, dim, _) in enumerate(stages):
            if code == "out":
                continue
            for side, grow in ((0, 1), (1, 0)):
                i = f"d{side}_{name}"
                boxes.append(box(i, f"dim {dim[0] + grow} {dim[1] + grow}", 850 + 160 * side, 90 + 40 * n, 2, 1, "message"))
                lines += [cord("sl", side, i, 0), cord(i, 0, name, 0)]
    return {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 1, "revision": 4, "architecture": "x64",
                                                        "modernui": 1},
                        "classnamespace": "box", "rect": [100.0, 100.0, 900.0, 700.0], "boxes": boxes, "lines": lines}}


def wrapper(name, copies):
    w = mb.make_wrapper(f"{name}.maxpat", 1, 1)["patcher"]
    if copies == 0:
        w["boxes"] = [b for b in w["boxes"] if b["box"]["id"] in ("rin1", "sout1")]
        w["lines"] = [cord("rin1", 0, "sout1", 0)]
    for k in range(2, copies + 1):
        w["boxes"].append({"box": {"id": f"mod{k}", "maxclass": "bpatcher", "name": f"{name}.maxpat", "numinlets": 1,
                                   "numoutlets": 1, "outlettype": [""], "patching_rect": [20.0 + 320 * k, 60.0, 300.0, 200.0]}})
        w["lines"].append(cord("rin1", 0, f"mod{k}", 0))
    return {"patcher": w}


def measure(name, copies, picture, snap):
    """(mean ms a frame, the first copy's output or None)"""
    job, job_dir = bc.new_job("module", warmup=30, settle=6, timeout_ms=180000)
    job["wrapper"] = f"mjob_{job['id']}.maxpat"
    job["inputs"] = ["in1.jxf"]
    jxf.write_rgba(job_dir / "in1.jxf", picture)
    segments = [dict(vsctl=[["dim", W, H], ["fps", 1000]], wait=300)]
    segments += [dict(mark=f"t{k}", wait=WINDOW) for k in range(WINDOWS + 1)]
    if snap:
        segments.append(dict(snap="a", wait=8))
    job["segments"] = segments
    job["restore"] = [["fps", 60], ["dim", 640, 640]]
    path = bc.BENCH_DIR / job["wrapper"]
    path.write_text(json.dumps(wrapper(name, copies)))
    r = bc.run_job(job, job_dir, ports=bc.MODULE_PORTS)
    for old in bc.BENCH_DIR.glob("mjob_*.maxpat"):
        if old != path:
            old.unlink()
    errs = [e for e in r.get("errors") or [] if "getattr" not in e]
    assert not errs, errs[:4]
    ms = float(np.median([(r[f"t{k + 1}"]["ms"] - r[f"t{k}"]["ms"]) / (r[f"t{k + 1}"]["frame"] - r[f"t{k}"]["frame"])
                          for k in range(WINDOWS)]))
    got = jxf.read_rgba(job_dir / "a_out1.jxf") if snap else None
    return ms, got


def row(name, picture, want):
    """(the times by run, ms a copy, the spread of the runs about the line, the first copy's output)"""
    times, got = [], None
    for copies in COPIES + COPIES[::-1]:
        ms, out = measure(name, copies, picture, snap=copies == COPIES[1] and want and got is None)
        times.append(ms)
        got = out if out is not None else got
    x = np.array(COPIES + COPIES[::-1], float)
    fit = np.polyfit(x, times, 1)
    return times, float(fit[0]), float(np.abs(times - np.polyval(fit, x)).max()), got


def test_cost():
    picture = np.random.default_rng(0).random((H, W, 4)).astype(F32)
    picture[..., 3] = 1
    made = []
    try:
        for code in ("down", "blur", "out"):
            path = bc.BENCH_DIR / f"blurcost_{code}.genjit"
            genjit.write_genjit(path, (SRC / f"codebox_{code}.gen").read_text(), min_inputs=1)
            made.append(path)
        names = []
        for width, sweep in [(w, False) for w in WIDTHS] + [(0.05, True)]:
            name = f"blurcost_chain_{int(width * 1000)}{'_sweep' if sweep else ''}"
            path = bc.BENCH_DIR / f"{name}.maxpat"
            path.write_text(json.dumps(chain_patch(width, sweep)))
            made.append(path)
            names.append((name, width, sweep))
        cr.ensure_bench()
        cr.refresh_file_db(3.0, new_files=True)
        static = {}
        for name, width, sweep in names:
            levels = m.plan(width, H)[0]
            times, slope, off, got = row(name, picture, not sweep)
            text = ", ".join(f"{t:.2f}" for t in times)
            if sweep:
                note(f"Width {width}, resizing every 100 ms (ms a frame at {COPIES} copies and back: {text})",
                     f"{slope:.2f} ms a copy, farthest run {off:.2f} off the line, {slope - static[width]:+.2f} on the still chain")
                continue
            static[width] = slope
            note(f"Width {width}, {levels} halvings, {levels + 3} pix (ms a frame at {COPIES} copies and back: {text})",
                 f"{slope:.2f} ms a copy, farthest run {off:.2f} off the line")
            want = m.blur(picture, width=width)
            check(f"Width {width}: the measured chain's output is the mirror's", np.abs(got - want)[..., :3].max(), 5e-3)
    finally:
        for path in made:
            path.unlink(missing_ok=True)


if __name__ == "__main__":
    sys.exit(run(globals()))
