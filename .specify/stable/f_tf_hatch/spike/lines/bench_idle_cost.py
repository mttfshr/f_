"""SPIKE T101 (f_tf_hatch Lines style): what do the five new passes cost when the style is Strokes, and when it is Lines?

Each new codebox is measured twice: wrapped in `if (lines_on > 0.5)` with lines_on 0 (idle, the Strokes case) and 1.
A pass at the loop grid (960 x 540) is hidden under the bench's own frame time, so it is measured at 3840 x 2160
(16 times the texels) and divided by 16; that scaling is an inference. Needs Max with tests/bench/bench.maxpat open
and no other render running.
  tests/bench.sh -q .specify/stable/f_tf_hatch/spike/lines/bench_idle_cost.py
"""
GROUP = "spike"
ORDER = 999

import paths as _paths  # noqa: F401
import re
import sys
from pathlib import Path

import numpy as np

import benchclient as bc
from harness import check, note, run

HERE = Path(__file__).resolve().parent
REPO = _paths.REPO
F32 = np.float32
W, H = 3840, 2160          # measured size
SCALE = 16.0               # texels at W x H over texels at 960 x 540

E1 = REPO / "src" / "f_tf_hatch" / "codebox_stage_e1.gen"
STAGES = (("blur_h", HERE / "blur_h.gen", 1, {"soften": 12.0, "wide": 960.0}),
          ("blur_v", HERE / "blur_v.gen", 1, {"soften": 12.0, "tall": 540.0}),
          ("axis", E1, 1, {"angle_offset": 0.0, "structure_floor": 0.1}),
          ("along", HERE / "along.gen", 2, {"spacing": 12.0, "inject": 0.02, "restart": 0.0, "wide": 960.0, "tall": 540.0}),
          ("across", HERE / "across.gen", 2, {"spacing": 12.0, "bite": 4.0, "wide": 960.0, "tall": 540.0}))


def wrapped(path):
    """The codebox with its body inside `if (lines_on > 0.5)`: functions and Params stay at the top."""
    head, body, depth, in_fn = [], [], 0, False
    for line in path.read_text().splitlines():
        if line.startswith("//"):
            continue
        if depth == 0 and re.match(r"\w+\(.*\)\s*\{", line):
            in_fn = True
        if in_fn or line.startswith("Param "):
            head.append(line)
        else:
            body.append(line)
        if in_fn:
            depth += line.count("{") - line.count("}")
            in_fn = depth > 0
    body = "\n".join(body)
    out = re.search(r"^out1 = (.*);$", body, re.M).group(1)
    body = re.sub(r"^out1 = .*;$", "res = " + out + ";", body, flags=re.M)
    return "\n".join(head + ["Param lines_on(0.0);", "res = vec(0.0, 0.0, 0.0, 1.0);", "if (lines_on > 0.5) {", body, "}",
                             "out1 = res;"])


def test_idle_and_active_cost():
    rng = np.random.default_rng(0)
    tex = [rng.random((540, 960, 4)).astype(F32) for _ in range(2)]
    totals = {0.0: 0.0, 1.0: 0.0}
    for name, path, n_in, params in STAGES:
        code = wrapped(path)
        for on in (0.0, 1.0):
            r = bc.measure(code, tex[:n_in], dim=(W, H), chain=8, params=dict(params, lines_on=on))
            resolved = "ms_per_pass" in r
            ms = r.get("ms_per_pass", r.get("ms_per_pass_upper_bound"))
            if ms is None:
                raise RuntimeError(f"{name}: no timing: {r}")
            totals[on] += ms / SCALE
            note(f"{name} lines_on={int(on)}: {ms:.3f} ms at {W}x{H} ({'measured' if resolved else 'upper bound'}), "
                 f"/16 = {ms / SCALE:.3f} ms", "")
    note("FIVE PASSES, idle (Strokes), ms at 960x540", round(totals[0.0], 3))
    note("FIVE PASSES, active (Lines), ms at 960x540", round(totals[1.0], 3))
    check("readings taken", 0, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
