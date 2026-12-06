"""
bench_singularities_cost.py -- cost report for f_singularities (tasks.md T024). A record, NOT a gate: the target is set by Matt afterwards.

Records ms per pass of each stage at 256 x 256 and at 1920 x 1080: detect, hdist and shade, the last two at the module's default
size (1% of the frame height) and at the cap (size 3, which is 16 texels at 1080p and 7.7 at 256), where the loops are
longest. The whole chain per frame is the three summed by hand. Orientation: the spike's scratch detector read 0.418 ms (an
UPPER BOUND at the bench floor) at 256 x 256; f_cgl is 3.47 ms per frame and f_ks 2.39 ms.

Method (bench-test-authoring 9): measure() with chain 8; a row is either GPU bound (a resolved ms per pass) or an UPPER BOUND at the
bench's per-frame floor, and the report prints which. The heavier spread stages are the ones likely to resolve; the detector
probably will not, as in the spike.
Needs Max with tests/bench/bench.maxpat open and Matt's go (Max foreground, nothing else benching).
Run:  tests/bench.sh -q tests/modules/singularities/bench_singularities_cost.py
"""
GROUP = "record"
ORDER = 180

import sys

import paths as _paths
import numpy as np

import benchclient as bc
import singularities_mirror as dm
from singularities_mirror import F32
from harness import note, run

SRC = _paths.REPO / "src" / "f_singularities"
CODE = {k: (SRC / f"codebox_{k}.gen").read_text() for k in ("detect", "hdist", "shade")}


def inputs(h, w):
    r = np.random.default_rng(1)
    field = dm.encode_xy(0.5 * r.standard_normal((h, w)), 0.5 * r.standard_normal((h, w)))
    p, m = dm.detect(field)
    marks = np.dstack([p, m, np.zeros_like(p), np.ones_like(p)]).astype(F32)
    return field, marks


def params(stage, w, h, size):
    return {"detect": {"width": w, "height": h},
            "hdist": {"size": size, "width": w, "height": h},
            "shade": {"size": size, "soft": 0.5, "charge": 0.0, "bypass_gate": 0.0, "width": w, "height": h}}[stage]


def one(stage, tex, w, h, size):
    r = bc.measure(CODE[stage], [tex], dim=(w, h), chain=8, params=params(stage, w, h, size))
    if r.get("gpu_bound"):
        return r["ms_per_pass"], True
    return r.get("ms_per_pass_upper_bound", float("nan")), False


def test_cost_report():
    for w, h in ((256, 256), (1920, 1080)):
        field, marks = inputs(h, w)
        total_default, total_cap, all_resolved = 0.0, 0.0, True
        for size in (1.0, 3.0):
            row = {}
            for stage in ("detect", "hdist", "shade"):
                tex = field if stage == "detect" else marks if stage == "hdist" else np.dstack(
                    [dm.hdist(dm.detect(field)[0], int(np.ceil(dm.size_texels(h, size)))),
                     dm.hdist(dm.detect(field)[1], int(np.ceil(dm.size_texels(h, size)))),
                     np.zeros((h, w)), np.ones((h, w))]).astype(F32)
                ms, resolved = one(stage, tex, w, h, size)
                row[stage] = (ms, resolved)
                all_resolved &= resolved
            tot = sum(v[0] for v in row.values())
            kinds = {k: ("resolved" if v[1] else "UPPER BOUND") for k, v in row.items()}
            note(f"{w}x{h} size {size}% chain", f"detect {row['detect'][0]:.3f} ({kinds['detect']}), hdist {row['hdist'][0]:.3f} "
                 f"({kinds['hdist']}), shade {row['shade'][0]:.3f} ({kinds['shade']}); sum {tot:.3f} ms per frame")
            if size == 1.0:
                total_default = tot
            else:
                total_cap = tot
        note(f"{w}x{h} summary", f"default {total_default:.3f} ms, at the cap {total_cap:.3f} ms; "
             f"{'all resolved' if all_resolved else 'at least one row is an upper bound at the bench floor'}")


if __name__ == "__main__":
    sys.exit(run(globals()))
