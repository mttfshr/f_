"""
bench_branch_module_cost.py -- one and two copies of the built f_branch in vs_render at 1920 x 1080 (tasks.md T018, spec.md NF-001).

Both copies get the same picture and messages and all their outlets are computed.  Two pictures: none (the module's own lights, the defaults)
and white at Density 1, Level 0, the most segments the controls give.  For each:
    asked for 60 fps    frame time over windows of 2 s: does it hold 60?
    asked for 1000 fps  frame time with nothing holding it back; the difference between 0, 1 and 2 copies is what a copy costs
    script              growth and drawing in ms a frame, and the slowest call, from the script's own lines in Max's log
Frame time covers what the whole machine does, the bench's own render included, so 0 copies is measured too.

Gates: the script at the defaults (NF-001, 4 ms a copy) and 60 fps held with one copy at the heavy setting.  The rest is a record.
Needs Max with tests/bench/bench_module.maxpat able to open and every Vsynth patch closed: a second vs_render shares the context.
Run:  tests/bench.sh -q tests/modules/branch/bench_branch_module_cost.py
"""
GROUP = "record"
ORDER = 190

import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
import modulebench as mb
from bench_branch_module import MAXLOG, play, yes
from harness import check, note, run

import re

W, H = 1920, 1080
WINDOW, WINDOWS = 120, 8
HEAVY = [["density", 1], ["level", 0]]


def wrapper(copies):
    """`copies` modules on the same inlets.  Without one, a plain cord keeps the first outlet fed"""
    w = mb.make_wrapper("f_branch.maxpat", 2, 4)["patcher"]
    if copies == 0:
        w["boxes"] = [b for b in w["boxes"] if b["box"]["id"] in ("rin1", "sout1")]
        w["lines"] = [{"patchline": {"source": ["rin1", 0], "destination": ["sout1", 0]}}]
    if copies == 2:
        w["boxes"].append({"box": {"id": "mod2", "maxclass": "bpatcher", "name": "f_branch.maxpat", "numinlets": 2, "numoutlets": 4,
                                   "varname": "bench_module2", "patching_rect": [500.0, 60.0, 300.0, 200.0]}})
        w["lines"] += [{"patchline": {"source": [f"rin{i + 1}", 0], "destination": ["mod2", i]}} for i in (0, 1)]
    return {"patcher": w}


def measured(copies, fps, heavy):
    """[ms a frame in each window], [(growth, drawing, slowest) lines of the script]"""
    marks = [dict(mark=f"t{k}", wait=WINDOW) for k in range(WINDOWS + 1)]
    segments = [dict(vsctl=[["dim", W, H], ["fps", fps]], params=(HEAVY if heavy else []) + [["timing", 1]], wait=400)] + marks
    start = MAXLOG.stat().st_size
    r = play(segments, np.ones((H, W, 4), np.float32) if heavy else None, wrapper(copies), [["fps", 60], ["dim", 640, 640]], raw=True)
    time.sleep(.5)
    with open(MAXLOG, "rb") as f:
        f.seek(start)
        text = f.read().decode("utf8", "replace")
    assert "couldn't get context" not in text, "Max lost the drawing context during the run"
    ms = [(r[f"t{k + 1}"]["ms"] - r[f"t{k}"]["ms"]) / (r[f"t{k + 1}"]["frame"] - r[f"t{k}"]["frame"]) for k in range(WINDOWS)]
    return ms, [tuple(map(float, q)) for q in re.findall(r"\] ms ([\d.e-]+) ([\d.e-]+) ([\d.e-]+)", text)]


def rows(heavy):
    name = "white, Density 1" if heavy else "defaults"
    free, held, script = {}, {}, {}
    for copies in (0, 1, 2):
        held[copies], script[copies] = measured(copies, 60, heavy)
        free[copies], _ = measured(copies, 1000, heavy)
        note(f"{name}, {copies} copies, asked for 60: frames a second, mean and worst 2 s", (round(1000 / np.mean(held[copies]), 1), round(1000 / max(held[copies]), 1)))
        note(f"{name}, {copies} copies, asked for 1000: ms a frame, mean and worst 2 s", (round(float(np.mean(free[copies])), 2), round(max(free[copies]), 2)))
        note(f"{name}, {copies} copies: script lines, growth + drawing a copy, slowest call", [(round(a + b, 2), c) for a, b, c in script[copies]])
    note(f"{name}: what the first and the second copy add, ms a frame", [round(float(np.mean(free[k]) - np.mean(free[k - 1])), 2) for k in (1, 2)])
    return held, script


def test_defaults():
    held, script = rows(False)
    for copies in (1, 2):
        check(f"{copies} copies: script lines logged (0 = yes)", yes(len(script[copies]) >= copies), 0)
        check(f"{copies} copies: script, worst line, ms a copy (NF-001)", max((a + b for a, b, _ in script[copies]), default=99), 4)


def test_heavy():
    held, _ = rows(True)
    check("one copy: worst 2 s, frames a second short of 58 (NF-001: 60 held)", max(0, 58 - 1000 / max(held[1])), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
