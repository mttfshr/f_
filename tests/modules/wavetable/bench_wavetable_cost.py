"""
bench_wavetable_cost.py -- cost report for f_wavetable (T073, NF-001, G19). NOT a gate.

ms per pass of the shipped codebox (src/f_wavetable/codebox_wavetable.gen, optional slots aliased as in
bench_wavetable.variant) at 512 x 512 and 1920 x 1080: Wavetable mode (no mods; all four mods patched; table B
blended), Additive at harmonics 16 and 64, active and bypassed. Float32 table, 128 x 4.

Method (bench-test-authoring 9): chain=8; a row is GPU bound (resolved ms per pass) or an UPPER BOUND at the
bench's own per-frame floor (about 5 ms at 1080p); the report prints which. Target is set by Matt from these numbers.
Needs Max with tests/bench/bench.maxpat open and Matt's go (standing go for this session).
Run:  tests/bench.sh -q tests/modules/wavetable/bench_wavetable_cost.py
"""
GROUP = "record"
ORDER = 164

import sys

import paths as _paths
import numpy as np

import benchclient as bc
from harness import note, run

from bench_wavetable import PINNED, variant

rng = np.random.default_rng(1)
SIZES = [("512 x 512", 512, 512), ("1080p", 1920, 1080)]


def tab():
    t = rng.uniform(0.0, 1.0, (4, 128, 4)).astype(np.float32)
    t[..., 3] = 1.0
    return t


def one(code, inputs, dim, params):
    r = bc.measure(code, inputs, dim=dim, chain=8, params=params)
    if r.get("gpu_bound"):
        return r["ms_per_pass"], True
    return r.get("ms_per_pass_upper_bound", float("nan")), False


def test_cost_report():
    cases = [
        ("Wavetable, no mods", dict(), {}, 1),
        ("Wavetable, A+B blend + pos/FM/PM", dict(table_b=2, pos=3, fm=4, pm=4), dict(tbl_blend=0.5, b_on=1.0, fm=1.0, pm=0.5), 4),
        ("Additive 16", dict(), dict(wt_mode=1.0, harmonics=16.0), 1),
        ("Additive 64", dict(), dict(wt_mode=1.0, harmonics=64.0), 1),
    ]
    for label, w, h in SIZES:
        for name, slots, params, nin in cases:
            inputs = [tab() for _ in range(max(nin, 1))]
            if nin == 4:   # modulators: smooth ramps
                x = np.tile(np.linspace(0, 1, w, dtype=np.float32), (h, 1))
                for k in (1, 2, 3):
                    inputs[k] = np.stack([x, x, x, np.ones_like(x)], -1)
            code = variant(**slots)
            cells = []
            for byp in (0.0, 1.0):
                p = {**PINNED, "width": float(w), "height": float(h), **params, "bypass_gate": byp}
                ms, bound = one(code, inputs, (w, h), p)
                cells.append(f"{'bypassed' if byp else 'active  '} {ms:7.3f} ms{'' if bound else ' (UPPER BOUND)'}")
                note(f"{label} {name} {'bypassed' if byp else 'active'} (ms/pass)"
                     f"{'' if bound else ', upper bound'}", ms)
            print(f"    ...  {label:10s} {name:34s} " + "   ".join(cells))


def test_cost_accumulate_stages():
    """T085 (written 2026-11-26, not run): the two extra passes Accumulate adds and that run all the time, the step stage and
    the hold identity, at both sizes; plus the primary reading the state in Accumulate. Report only."""
    from bench_wavetable import step_code, PINNED_STEP
    hold = "out1 = nearest(in2, norm);\n"
    for label, w, h in SIZES:
        st = np.zeros((h, w, 4), np.float32)
        st[..., 3] = 2.0
        rate = np.tile(np.linspace(0, 1, w, dtype=np.float32), (h, 1))
        rate = np.stack([rate, rate, rate, np.ones_like(rate)], -1)
        for name, code, inputs, params in (
                ("step", step_code(), [rate, st], dict(PINNED_STEP)),
                ("hold", hold, [st, st], {}),
                ("primary, Accumulate", variant(state=2), [tab(), st], {**PINNED, "width": float(w), "height": float(h), "phase_mode": 1.0})):
            ms, bound = one(code, inputs, (w, h), params)
            print(f"    ...  {label:10s} {name:22s} {ms:7.3f} ms{'' if bound else ' (UPPER BOUND)'}")
            note(f"{label} {name} (ms/pass)" + ("" if bound else ", upper bound"), ms)


if __name__ == "__main__":
    sys.exit(run(globals()))
