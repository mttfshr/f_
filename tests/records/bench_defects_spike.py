"""
bench_defects_spike.py -- f_defects_spike tier 2 (ideas/f_defects_spike.md): the scratch defect-reader codebox
tests/records/codebox_defects_spike.gen on the GPU, against the NumPy detector of spike_defects.py, plus the cost
rows for stop rule 3. A RECORD, not a gate for a shipped module (nothing here ships).

WRITTEN 2026-11-28 (Claude, offline); first run is the one in the spike note. Tolerances: the detector is discrete,
so GPU and NumPy must agree on EVERY texel (mismatch count 0); the cost rows are records.

Rows:
  parity_real     3 states per regime (PT, DT, STAB, FRZ) from scratch/experiments/defects_spike/states_*.npy (the
                  NumPy tier's own states), D10-encoded as outlet 2 is: GPU marks == NumPy marks on the same texture
  parity_stress   white complex noise (dense, under-sampled windings), a uniform field (no marks), a +/- vortex pair
                  centered on exact texel centers (exact (0, 0) texels: the half-open tie convention)
  parity_render   an upsampled 1080 x 1920 input (the render-size outlet): the pass at that size, and its counts equal
                  the solver-grid counts (the NumPy tier found they do)
  cost            ms per pass at 256 x 256, 1024 x 1024 and 1920 x 1080, with an empty pass as the floor; escalated
                  to chain 16 and 32 as in bench_cgl_cost (the bench clamps to 8 slots, bench-test-authoring 9)

Needs Max with tests/bench/bench.maxpat open and Matt's go (Max foreground, nothing else benching).
Run:  tests/bench.sh -q tests/records/bench_defects_spike.py
"""
GROUP = "record"
ORDER = 179

import sys

import paths as _paths
import numpy as np

import benchclient as bc
import cgl_mirror as cm
import spike_defects as sd
from cgl_mirror import F32
from harness import check, note, run

HERE = _paths.REPO / "tests" / "records"
CODE = (HERE / "codebox_defects_spike.gen").read_text()
STATES = _paths.REPO / "scratch" / "experiments" / "defects_spike"
DT = 0.1
EMPTY = "out1 = in1;"          # the floor: an empty pass


def say(msg):
    note(msg, "")


def encode(A):
    """Outlet 2 as the module emits it: D10, exp(dt/2) scaling, clamp, offset (256 x 256, float32)."""
    return cm.vec_encode(cm.from_complex(A), dt=DT)


def numpy_marks(tex):
    re, im = sd.decode(tex)
    w = sd.w_cross(re, im)
    return w > 0, w < 0


def gpu_marks(tex):
    h, w = tex.shape[:2]
    out, r = bc.run_pass(CODE, [tex], dim=(w, h), params={}, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"defect pass failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out[..., 0] > 0.5, out[..., 1] > 0.5, out


def mismatch(tex, label):
    gp, gm, out = gpu_marks(tex)
    npp, nmi = numpy_marks(tex)
    n = int(((gp != npp) | (gm != nmi)).sum())
    if n:
        # diagnose, so a first run says what the convention is instead of just failing
        variants = {"swap +/-": int(((gp != nmi) | (gm != npp)).sum()),
                    "flip rows": int(((gp[::-1] != npp) | (gm[::-1] != nmi)).sum()),
                    "flip rows + swap": int(((gp[::-1] != nmi) | (gm[::-1] != npp)).sum())}
        say(f"{label} mismatch {n} of {gp.size}; other conventions: {variants}")
    say(f"{label}: GPU +{int(gp.sum())} -{int(gm.sum())}, NumPy +{int(npp.sum())} -{int(nmi.sum())}")
    check(f"{label} GPU vs NumPy marks, mismatching texels", n, 0)
    return int(gp.sum()), int(gm.sum())


def test_parity_real():
    for regime in ("PT", "DT", "STAB", "FRZ"):
        path = STATES / f"states_{regime}.npy"
        if not path.exists():
            raise AssertionError(f"{path} missing: run tests/records/spike_defects.py first (it saves the states)")
        states = np.load(path)
        for idx in (0, 4, 9):
            A = states[idx]
            n_plus, n_minus = mismatch(encode(A), f"{regime}[{idx}]")
            ref_p, ref_m = sd.count_pm(sd.w_ref(A)[0])
            say(f"{regime}[{idx}] float64 reference: +{ref_p} -{ref_m}")
            check(f"{regime}[{idx}] GPU counts vs the float64 reference, difference", abs(n_plus - ref_p) + abs(n_minus - ref_m), 0)


def test_parity_stress():
    n = 256
    rng = np.random.default_rng(7)
    noise = 0.5 * (rng.standard_normal((n, n)) + 1j * rng.standard_normal((n, n)))
    mismatch(encode(noise), "white noise")
    p, m = mismatch(encode(np.ones((n, n), complex)), "uniform field")
    check("uniform field marks", p + m, 0)
    y, x = np.mgrid[0:n, 0:n].astype(float)
    z1 = (x - 64) + 1j * (y - 64)                      # exact zero on the texel (64, 64)
    z2 = (x - 192) + 1j * (y - 192)
    A = z1 * np.conj(z2)
    A = A / np.abs(A).max()
    p, m = mismatch(encode(A), "vortex pair on texel centers")
    note("vortex pair (+ at (64,64), - at (192,192)): GPU found", f"+{p} -{m} (seam windings, if any, count too)")


def test_parity_render():
    A = np.load(STATES / "states_DT.npy")[4]
    ref = sd.count_pm(sd.w_ref(A)[0])
    up = cm.vec_encode(cm.upsample_periodic(cm.from_complex(A), 1080, 1920), dt=DT)
    p, m = mismatch(up, "DT[4] at 1080x1920")
    note("DT[4] solver-grid reference counts", ref)
    check("render-size counts vs the solver grid, difference", abs(p - ref[0]) + abs(m - ref[1]), 0)


def cost(code, tex, size):
    r = None
    for chain in (8, 16, 32):
        r = bc.measure(code, [tex], dim=size, chain=chain, params={})
        if r.get("gpu_bound"):
            return r["ms_per_pass"], True, r["frame_ms_k0"]
    return r.get("ms_per_pass_upper_bound", float("nan")), False, r.get("frame_ms_k0", float("nan"))


def test_cost_report():
    A = np.load(STATES / "states_DT.npy")[4]
    base = cm.from_complex(A)
    sizes = [("256x256 (solver grid)", encode(A), (256, 256)),
             ("1024x1024", cm.vec_encode(cm.upsample_periodic(base, 1024, 1024), dt=DT), (1024, 1024)),
             ("1920x1080", cm.vec_encode(cm.upsample_periodic(base, 1080, 1920), dt=DT), (1920, 1080))]
    solver_ms = None
    for label, tex, size in sizes:
        ms, resolved, k0 = cost(CODE, tex, size)
        floor_ms, floor_res, _ = cost(EMPTY, tex, size)
        kind = "resolved" if resolved else "UPPER BOUND"
        fkind = "resolved" if floor_res else "upper bound"
        say(f"{label}: defect pass {ms:.3f} ms per pass ({kind}); empty pass {floor_ms:.3f} ms ({fkind}); "
             f"frame at K = 0 {k0:.2f} ms")
        if solver_ms is None:
            solver_ms = ms
    note("stop rule 3 (about 0.5 ms per frame at the solver grid): worst case read", f"{solver_ms:.3f} ms")
    check("defect pass at the solver grid, ms per pass (a resolved number or an upper bound)", solver_ms, 0.5)


if __name__ == "__main__":
    sys.exit(run(globals()))
