"""
bench_nematic.py -- f_nematic tier 2, PHASE 1 (tasks.md T033): the real codebox file src/f_nematic/codebox_enc.gen run on
the GPU through the codebox bench and diffed against the NumPy mirror (nematic_mirror.kinematic_render, encode_outlets).
WRITTEN OFFLINE, NOT RUN: a bench run needs Matt's go, Max with tests/bench/bench.maxpat open and Max in the foreground.

The codebox is a stateless generator, one pass, three outlets: raw tensor, packed tensor, schlieren. Every job pins every
Param (the bench keeps a Param's last value between jobs: bench-test-authoring #2). The render size comes from the
width / height Params (render_dim drives them in the module).

Tolerances are STARTING POINTS (inferred, calibrate at the first run): the field passes angles up to about 25 rad through
cos / sin, atan2 and tanh on the GPU, so 1e-3 on the tensor channels; the packed R, G divide by |c| + 1e-7 and are compared
only where S > 0.1 (a division by a tiny |c| near a core amplifies float noise by design).

Run (with Matt's go):  tests/bench.sh -q tests/modules/nematic/bench_nematic.py
"""
GROUP = "regression"
ORDER = 175            # integers only

import paths as _paths
import numpy as np

import benchclient as bc
from harness import check, note, run

import nematic_mirror as nm

CODE = (_paths.REPO / "src" / "f_nematic" / "codebox_enc.gen").read_text()
H, W = 144, 256
BLANK = np.zeros((H, W, 4), np.float32)
PINNED = dict(defects=1.0, ph=0.0, look=0.0, bypass_gate=0.0, width=float(W), height=float(H))
CASES = {
    "one pair": dict(defects=1.0, ph=0.0),
    "two pairs, phase 0.37, look 20": dict(defects=2.0, ph=0.37, look=20.0),
    "four pairs, phase 0.81, look 135": dict(defects=4.0, ph=0.81, look=135.0),
}
TOL_TENSOR = 1e-3
TOL_PACKED = 2e-3


def gpu(params):
    p = {**PINNED, **params}
    outs, r = bc.run_pass(CODE, [BLANK, BLANK], dim=(W, H), params=p, timeout_ms=30000, all_outputs=True)
    if r["status"] != "ok" or outs[0] is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def mirror(params):
    p = {**PINNED, **params}
    q = nm.kinematic_render(H, W, p["defects"], p["ph"])
    return q, nm.encode_outlets(q, p["look"], p["bypass_gate"])


def worst(a, b):
    a = np.asarray(a, np.float64)
    if not np.isfinite(a).all():
        return float("inf")
    return float(np.abs(a - np.asarray(b, np.float64)).max())


def test_compiles_and_runs_all_three_outlets():
    outs = gpu({})
    for i, name in enumerate(("raw tensor", "packed tensor", "schlieren")):
        assert outs[i] is not None, f"outlet {i + 1} ({name}) is silent"
        check(f"{name} outlet finite", 0 if np.isfinite(outs[i]).all() else 1, 0)


def test_outlets_match_mirror():
    for label, params in CASES.items():
        outs = gpu(params)
        q, (raw, packed, sch) = mirror(params)
        S = np.minimum(np.sqrt((q * q).sum(0)), 1.0)
        m = S > 0.1
        check(f"[{label}] raw RGB vs mirror", worst(outs[0][..., :3], raw[..., :3]), TOL_TENSOR)
        check(f"[{label}] raw alpha is 1", worst(outs[0][..., 3], 1.0), 0.0)
        check(f"[{label}] packed R, G vs mirror (S > 0.1)", worst(outs[1][..., :2][m], packed[..., :2][m]), TOL_PACKED)
        check(f"[{label}] packed B is 1", worst(outs[1][..., 2], 1.0), 1e-6)
        check(f"[{label}] packed A (coherence) vs mirror", worst(outs[1][..., 3], packed[..., 3]), TOL_TENSOR)
        check(f"[{label}] schlieren RGB vs mirror", worst(outs[2][..., :3], sch[..., :3]), TOL_TENSOR)
        check(f"[{label}] schlieren alpha is 1", worst(outs[2][..., 3], 1.0), 0.0)


def test_raw_decodes_to_the_director_on_the_gpu():
    """The documented decode of the GPU's raw outlet gives trace 1, coherence = S and the structure axis = the mirror's
    director (US1-1), independent of the mirror's own emission code."""
    params = CASES["two pairs, phase 0.37, look 20"]
    outs = gpu(params)
    q, _ = mirror(params)
    jxx, jxy, jyy = nm.decode_raw(outs[0].astype(np.float64))
    tr, coh, th = nm.eigen_axis(jxx, jxy, jyy)
    S = np.minimum(np.sqrt((q * q).sum(0)), 1.0)
    m = S > 0.3
    check("GPU raw: trace 1", worst(tr, 1.0), 1e-3)
    check("GPU raw: coherence = S", worst(coh[m], S[m]), 2e-3)
    check("GPU raw: structure axis = director (S > 0.3)", float(nm.axis_error(th, nm.director(q))[m].max()), 5e-3)


def test_bypass_states_are_exact():
    """bypass_gate = 1: raw the neutral tensor (0, 0.5, 0, 1), packed (0.5, 0.5, 0, 0), schlieren black, A = 1 (N17)."""
    outs = gpu(dict(bypass_gate=1.0))
    check("bypass: raw is (0, 0.5, 0, 1)", worst(outs[0], np.array([0, 0.5, 0, 1.0])), 1e-6)
    check("bypass: packed is (0.5, 0.5, 0, 0)", worst(outs[1], np.array([0.5, 0.5, 0, 0])), 1e-6)
    check("bypass: schlieren is black, A = 1", worst(outs[2], np.array([0, 0, 0, 1.0])), 1e-6)


def test_phase_wraps_on_the_gpu():
    """ph 0.25 and ph 1.25 are the same frame (closed paths; binary fractions, exact in float32), to trig rounding."""
    a, b = gpu(dict(defects=3.0, ph=0.25)), gpu(dict(defects=3.0, ph=1.25))
    check("ph 0.25 vs 1.25: all three outlets", max(worst(a[i], b[i]) for i in range(3)), 2e-3)


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
