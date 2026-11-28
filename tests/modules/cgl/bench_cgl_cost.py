"""
bench_cgl_cost.py -- cost report for f_cgl (tasks.md T053, spec D20). A record, NOT a gate: the target is set by Matt afterwards.

Records ms per pass of each shipped codebox: the nine solver stages at the solver size 256 x 256 (pass, fx, fy, spec, iy, ix, nl,
and the solver-side total per frame), and the two render-size stages: `enc` (each of the four views, active and bypassed) and `encv`
(active and bypassed) at 512 x 512 and 1920 x 1080. A whole frame is the solver stages plus enc plus encv, summed by hand from these rows
(the module's own frame period is not measured here). Orientation: f_ks 2.39 ms per frame, DFT passes about 0.5 ms (f_ks.md).

Method (bench-test-authoring 9): measure() with chain 8, escalated to 16 and 32 when a row is not GPU bound; a row is either
GPU bound (a resolved ms per pass) or an UPPER BOUND at the bench's per-frame floor, and the report prints which.
Needs Max with tests/bench/bench.maxpat open and Matt's go (Max foreground, nothing else benching).
Run:  tests/bench.sh -q tests/modules/cgl/bench_cgl_cost.py
"""
GROUP = "record"
ORDER = 178

import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import note, run

SRC = _paths.REPO / "src" / "f_cgl"
FILES = {"pass": "codebox_pass.gen", "fx": "codebox_dft_fx.gen", "fy": "codebox_dft_fy.gen", "spec": "codebox_spec.gen",
         "iy": "codebox_dft_iy.gen", "ix": "codebox_dft_ix.gen", "nl": "codebox_nl.gen",
         "enc": "codebox_enc.gen", "encv": "codebox_encv.gen"}
CODE = {k: (SRC / v).read_text() for k, v in FILES.items()}
N = 256
rng = np.random.default_rng(1)
BANG = np.zeros((4, 4, 4), np.float32)
PINNED = {"pass": {"reseed": 0.0, "seedmode": 0.0},
          "fx": {}, "fy": {}, "iy": {}, "ix": {},
          "spec": {"dt": 0.1, "L": 200.0, "c1": 2.0, "eps": -1.0}, "nl": {"dt": 0.1, "c1": 2.0, "eps": -1.0}}
ENC = {"bypass_gate": 0.0, "dt": 0.1, "L": 200.0, "look": 0.0, "twist": 1.0, "gain": 5.0}
VIEWS = ["Hue+Luma", "Phase", "Amplitude", "Gradient"]


def state(n=N):
    t = np.zeros((n, n, 4), np.float32)
    t[..., 0] = rng.normal(0.0, 0.7, (n, n))
    t[..., 1] = rng.normal(0.0, 0.7, (n, n))
    t[..., 3] = 1.0
    return t


def one(code, inputs, dim, params):
    r = None
    for chain in (8, 16, 32):
        r = bc.measure(code, inputs, dim=dim, chain=chain, params=params)
        if r.get("gpu_bound"):
            return r["ms_per_pass"], True
    return r.get("ms_per_pass_upper_bound", float("nan")), False


def test_cost_report():
    st = state()
    total, resolved = 0.0, 0
    plan = [("pass", [BANG, st, state()]), ("fx", [st]), ("fy", [st]), ("spec", [st]), ("iy", [st]), ("ix", [st]), ("nl", [st])]
    for stage, ins in plan:
        ms, bound = one(CODE[stage], ins, (N, N) if stage == "pass" else None, PINNED[stage])
        total += ms
        resolved += bool(bound)
        print(f"    ...  solver {N} x {N}  {stage:5s} {ms:8.3f} ms/pass{'' if bound else ' (UPPER BOUND)'}")
        note(f"solver {N} {stage} (ms/pass){'' if bound else ', upper bound'}", ms)
    print(f"    ...  solver stages summed (pass + 4 DFT + spec + nl; {resolved} of 7 resolved): {total:.3f} ms/frame"
          f"{'' if resolved == 7 else ' (an upper bound)'}")
    note("solver stages summed (ms/frame)", total)
    for label, w, h in (("512 x 512", 512, 512), ("1080p", 1920, 1080)):
        ins = [BANG, st]
        for look, vname in enumerate(VIEWS):
            cells = []
            for byp in (0.0, 1.0):
                ms, bound = one(CODE["enc"], ins, (w, h), {**ENC, "look": float(look), "bypass_gate": byp})
                cells.append(f"{'bypassed' if byp else 'active  '} {ms:7.3f} ms{'' if bound else ' (UPPER BOUND)'}")
                note(f"enc {label} {vname} {'bypassed' if byp else 'active'} (ms/pass){'' if bound else ', upper bound'}", ms)
            print(f"    ...  enc  {label:10s} {vname:9s} " + "   ".join(cells))
        cells = []
        for byp in (0.0, 1.0):
            ms, bound = one(CODE["encv"], ins, (w, h), {"bypass_gate": byp, "dt": 0.1})
            cells.append(f"{'bypassed' if byp else 'active  '} {ms:7.3f} ms{'' if bound else ' (UPPER BOUND)'}")
            note(f"encv {label} {'bypassed' if byp else 'active'} (ms/pass){'' if bound else ', upper bound'}", ms)
        print(f"    ...  encv {label:10s} {'':9s} " + "   ".join(cells))


if __name__ == "__main__":
    sys.exit(run(globals()))
