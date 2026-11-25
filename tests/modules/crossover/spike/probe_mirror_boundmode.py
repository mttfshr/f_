"""
probe_mirror_boundmode.py -- f_crossover T017: what does the crossover blur use for its mirror edge?

The recorded facts (skill jit-gen-codebox, references/sampling.md, bench 2026-11-14; tests/records/
bench_boundmode_probes.py B1): the default out-of-range read WRAPS; boundmode="clamp" clamps on x and y;
boundmode="mirror" mirrors on x only and read as WRAP on y below 0 (above 1 not probed). This probe settles
what was left open and tests the idiom the crossover codebox will use:

  M1 native mirror   boundmode="mirror" on x and on y, coordinates below 0 AND above 1: is y still wrap, and is
                     mirror above 1 on either axis what a reflection predicts?
  M2 hand reflection rx = 1 - abs(1 - mod(abs(c), 2)), read with boundmode="clamp" (the spec's edge rule for the
                     reflected coordinate itself): does it reproduce a symmetric reflection about the frame edge
                     on x and on y, below 0 and above 1?

Inputs reach the codebox pix-to-pix, as in every probe. Record, not a regression gate: tests print measured facts
and assert only that the bench is still reachable afterwards.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh tests/modules/crossover/spike/probe_mirror_boundmode.py -q
"""
GROUP = "record"

import sys

import numpy as np

import benchclient as bc
from gpu_sim import grid
from harness import check, note, run

F32 = np.float32
N = 64


def _ramp(h, w):
    """R = x, G = y at texel centres, B = 0, A = 1: a sampled value is its own coordinate."""
    nx, ny, _, _ = grid(h, w)
    t = np.zeros((h, w, 4), F32)
    t[..., 0], t[..., 1], t[..., 3] = nx, ny, 1.0
    return t


def _reflect(c):
    """Symmetric reflection about the frame edges 0 and 1 (what a mirror boundary means)."""
    return 1.0 - np.abs(1.0 - np.mod(np.abs(c), 2.0))


def _pass(code, src, label):
    out, r = bc.run_pass(code, [src])
    if r["status"] != "ok":
        note(f"{label}: DID NOT COMPILE", "; ".join(r["errors"]) or r["status"])
        bc.ensure_healthy()
        return None
    return out


def _regions(axis_vals, shift_lo=-0.25, shift_hi=0.25):
    """For texel-centre coordinates nx, the selections whose shifted coordinate lies well outside the frame:
    (-0.2, -0.05) with a -0.25 shift, and (1.05, 1.2) with a +0.25 shift. Returns [(shift, mask, shifted)]."""
    out = []
    for shift, lo, hi in ((shift_lo, -0.2, -0.05), (shift_hi, 1.05, 1.2)):
        c = axis_vals + shift
        m = (c > lo) & (c < hi)
        out.append((shift, m, c[m]))
    return out


def _classify(got, expectations, tol):
    errs = {k: float(np.abs(got - v).max()) for k, v in expectations.items()}
    hits = [k for k, e in errs.items() if e < tol]
    verdict = hits[0].upper() if len(hits) == 1 else ("AMBIGUOUS " + "/".join(hits) if hits else "NEITHER")
    return verdict, {k: round(v, 5) for k, v in errs.items()}


def test_m1_native_mirror_both_edges():
    """boundmode="mirror" on x and y, below 0 and above 1, against what clamp, wrap and a mirror predict."""
    srcs = {"x": _ramp(8, N), "y": _ramp(N, 8)}
    for axis in ("x", "y"):
        src = srcs[axis]
        nv = src[0, :, 0] if axis == "x" else src[:, 0, 1]
        for shift, mask, c in _regions(nv):
            sign = "+" if shift > 0 else "-"
            coord = (f"vec(norm.x {sign} {abs(shift)}, norm.y, 0)" if axis == "x"
                     else f"vec(norm.x, norm.y {sign} {abs(shift)}, 0)")
            out = _pass(f'out1 = sample(in1, {coord}, boundmode="mirror");\n', src, f"mirror {axis} {shift:+}")
            if out is None:
                continue
            got = out[0, mask, 0] if axis == "x" else out[mask, 0, 1]
            exp = {"clamp": np.clip(c, 0.5 / N, 1 - 0.5 / N), "wrap": np.mod(c, 1.0), "mirror": _reflect(c)}
            verdict, errs = _classify(got, exp, 2e-3)
            note(f"native mirror, {axis}, coord {'<0' if shift < 0 else '>1'}: {verdict}", errs)
    check("bench reachable after M1", 0 if bc.ping() else 1, 0)


def test_m2_hand_reflection_idiom():
    """rx = 1 - abs(1 - mod(abs(c), 2)) then sample(..., boundmode="clamp"): the crossover's mirror edge."""
    srcs = {"x": _ramp(8, N), "y": _ramp(N, 8)}
    worst = 0.0
    for axis in ("x", "y"):
        src = srcs[axis]
        nv = src[0, :, 0] if axis == "x" else src[:, 0, 1]
        for shift, mask, c in _regions(nv):
            sign = "+" if shift > 0 else "-"
            if axis == "x":
                code = (f"rx = norm.x {sign} {abs(shift)};\n"
                        "rx = 1.0 - abs(1.0 - mod(abs(rx), 2.0));\n"
                        'out1 = sample(in1, vec(rx, norm.y, 0), boundmode="clamp");\n')
            else:
                code = (f"ry = norm.y {sign} {abs(shift)};\n"
                        "ry = 1.0 - abs(1.0 - mod(abs(ry), 2.0));\n"
                        'out1 = sample(in1, vec(norm.x, ry, 0), boundmode="clamp");\n')
            out = _pass(code, src, f"hand reflection {axis} {shift:+}")
            if out is None:
                worst = max(worst, 1.0)
                continue
            got = out[0, mask, 0] if axis == "x" else out[mask, 0, 1]
            err = float(np.abs(got - _reflect(c)).max())
            note(f"hand reflection, {axis}, coord {'<0' if shift < 0 else '>1'}: max error vs reflection", round(err, 5))
            worst = max(worst, err)
    note("worst hand-reflection error (tolerance 2e-3, the 8-bit interpolation weight floor)", round(worst, 5))
    check("bench reachable after M2", 0 if bc.ping() else 1, 0)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
