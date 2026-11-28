"""
bench_nematic_cost.py -- cost report for f_nematic (tasks.md T092, spec N21 / NF-002). NOT a gate.

Records ms per pass of each shipped codebox: the solver stages (dft fx as the DFT representative, flow, rhs, upd, nl) at the solver
size 128 x 128 and, for scale, at 256 x 256 and 512 x 512 (the loop is O(N) per texel, so a pass grows about N^3: the f_ks DFT
pass measured about 0.5 ms at 256, f_ks.md); and the render stage `enc` (three outlets, source Active and Kinem, active and bypassed)
at 512 x 512 and 1920 x 1080. The whole chain per frame is then: 8 DFT passes + flow + rhs + upd + nl + enc (+ the small hold, seed, pass), summed
by hand from these rows (the module's own frame cost is not measured here).

Method (bench-test-authoring 9): the bench has 8 chain slots, so chain=8 is requested and measure() divides by the chain it ran. A row is
either "GPU bound" (a resolved ms per pass) or an UPPER BOUND at the bench's own per-frame floor; the report prints which. At 128 x 128 most
rows are expected to be upper bounds (the pass fits inside the CPU overhead): the 256 and 512 rows then give the scaling.
The target is set by Matt from these numbers.

Runs: 5 stages x 3 sizes + 2 sources x 2 states x 2 render sizes = 23 measure() calls, about 1 s each plus compile and warm-up.
Needs Max with tests/bench/bench.maxpat open and Matt's go.
Run:  tests/bench.sh -q tests/modules/nematic/bench_nematic_cost.py
"""
GROUP = "record"
ORDER = 177

import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import note, run

SRC = _paths.REPO / "src" / "f_nematic"
CODE = {k: (SRC / f"codebox_{k}.gen").read_text() for k in ("dft_fx", "flow", "rhs", "upd", "nl", "enc")}
rng = np.random.default_rng(1)

PAR = {"flow": dict(zeta=2.0, gam=0.1, L=64.0),
       "rhs": dict(zeta=2.0, lam=0.0, rate=0.2, L=64.0, reseed=0.0),
       "upd": dict(zeta=2.0, lam=0.0, rate=0.2, L=64.0),
       "dft_fx": {}, "nl": {}}
ENC = dict(source=0.0, defects=2.0, ph=0.3, look=0.0, bypass_gate=0.0)


def tex(w, h):
    t = rng.normal(0.0, 0.5, (h, w, 4)).astype(np.float32)
    t[..., 1] = 0.0
    t[..., 3] = 0.0
    return t


def one(code, inputs, dim, params):
    r = bc.measure(code, inputs, dim=dim, chain=8, params=params)
    if r.get("gpu_bound"):
        return r["ms_per_pass"], True
    return r.get("ms_per_pass_upper_bound", float("nan")), False


def test_cost_report():
    for n in (128, 256, 512):
        t = tex(n, n)
        for stage, ins in (("dft_fx", [t]), ("flow", [t]), ("rhs", [t, t, tex(n, n)]), ("upd", [t]), ("nl", [t])):
            ms, bound = one(CODE[stage], ins, (n, n), PAR[stage])
            print(f"    ...  solver {n:3d} x {n:3d}  {stage:7s} {ms:8.3f} ms/pass{'' if bound else ' (UPPER BOUND)'}")
            note(f"solver {n} {stage} (ms/pass){'' if bound else ', upper bound'}", ms)
    for label, w, h in (("512 x 512", 512, 512), ("1080p", 1920, 1080)):
        ins = [tex(w, h), tex(w, h)]
        for src, sname in ((0.0, "Active"), (1.0, "Kinem")):
            cells = []
            for byp in (0.0, 1.0):
                ms, bound = one(CODE["enc"], ins, (w, h), {**ENC, "source": src, "bypass_gate": byp, "width": float(w), "height": float(h)})
                cells.append(f"{'bypassed' if byp else 'active  '} {ms:7.3f} ms{'' if bound else ' (UPPER BOUND)'}")
                note(f"enc {label} {sname} {'bypassed' if byp else 'active'} (ms/pass){'' if bound else ', upper bound'}", ms)
            print(f"    ...  enc {label:10s} {sname:7s} " + "   ".join(cells))


if __name__ == "__main__":
    sys.exit(run(globals()))
