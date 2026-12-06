"""
bench_singularities_count_cost.py -- cost report for the f_singularities count stages (tasks.md T022). A record, NOT a gate.

ms per pass of detect and the four sum stages at 256 x 256 and 1920 x 1080 (the count stage is 1x1: its cost is the bench floor).
The whole chain per frame is the sum by hand. Method (bench-test-authoring 9): measure() with chain 8; a row is either GPU bound
(a resolved ms per pass) or an UPPER BOUND at the bench's per-frame floor, and the report prints which. Orientation: f_singularities' own
chain and detector costs are in tests/modules/singularities/bench_singularities_cost.py's record.
Needs Max with tests/bench/bench.maxpat open and Matt's go (Max foreground, nothing else benching).
Run:  tests/bench.sh -q tests/modules/singularities/bench_singularities_count_cost.py
"""
GROUP = "record"
ORDER = 181

import sys

import paths as _paths
import numpy as np

import benchclient as bc
from singularities_count_mirror import F32
from harness import note, run

SRC = _paths.REPO / "src" / "f_singularities"
CODE = {k: (SRC / f"codebox_{k}.gen").read_text() for k in ("detect", "sum")}
K = 8


def field(h, w):
    r = np.random.default_rng(1)
    t = np.zeros((h, w, 4), F32)
    t[..., 0] = np.clip(0.5 + 0.25 * r.standard_normal((h, w)), 0, 1)
    t[..., 1] = np.clip(0.5 + 0.25 * r.standard_normal((h, w)), 0, 1)
    t[..., 3] = 1
    return t


def one(code, tex, dim, params):
    r = bc.measure(code, [tex], dim=dim, chain=8, params=params)
    if r.get("gpu_bound"):
        return r["ms_per_pass"], True
    return r.get("ms_per_pass_upper_bound", float("nan")), False


def test_cost_report():
    for w, h in ((256, 256), (1920, 1080)):
        rows = []
        ms, res = one(CODE["detect"], field(h, w), (w, h), {"width": w, "height": h})
        rows.append(("detect", ms, res))
        ih, iw = h, w
        for s in range(1, 5):
            oh, ow = -(-ih // K), -(-iw // K)
            tex = np.zeros((ih, iw, 4), F32)
            tex[..., 3] = 1
            ms, res = one(CODE["sum"], tex, (ow, oh), {"in_w": iw, "in_h": ih, "out_w": ow, "out_h": oh})
            rows.append((f"s{s} {iw}x{ih}->{ow}x{oh}", ms, res))
            ih, iw = oh, ow
        total = sum(r[1] for r in rows)
        note(f"{w}x{h} chain", "; ".join(f"{n} {ms:.3f} ({'resolved' if res else 'UPPER BOUND'})" for n, ms, res in rows) + f"; sum {total:.3f} ms per frame")
        note(f"{w}x{h} summary", "all resolved" if all(r[2] for r in rows) else "at least one row is an upper bound at the bench floor")


if __name__ == "__main__":
    sys.exit(run(globals()))
