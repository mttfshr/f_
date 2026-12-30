"""Tier 2 for f_vf_warp: the codebox in definition.py on the GPU against vf_warp_mirror, one row per edge mode.

Run:  tests/bench.sh -q tests/modules/vf_warp/bench_vf_warp.py
"""
import runpy
import sys

import numpy as np

import benchclient as bc
import vf_warp_mirror as m
from harness import check, run
from paths import REPO

SIZE = (48, 64)      # h, w: not square, so an x / y mix-up shows


def code():
    return runpy.run_path(str(REPO / "src" / "f_vf_warp" / "definition.py"))["patcher"]["codebox"]


def _cases():
    """(label, source, field, tolerance)."""
    h, w = SIZE
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    u, v = (x + 0.5) / w, (y + 0.5) / h
    one = np.ones(SIZE, np.float32)
    noise = np.random.default_rng(0).uniform(0, 1, SIZE + (4,)).astype(np.float32)
    smooth = np.stack([0.5 + 0.5 * np.sin(2 * np.pi * u), 0.5 + 0.5 * np.sin(2 * np.pi * v), u * 0 + 0.25, one],
                      axis=-1).astype(np.float32)
    u, v = u.astype(np.float32), v.astype(np.float32)
    # uniform field on white noise: single reads, 8-bit interpolation weights
    yield "uniform +", noise, np.full(SIZE + (4,), 0.8, np.float32), 2e-3
    yield "uniform -", noise, np.full(SIZE + (4,), 0.2, np.float32), 2e-3
    # varying field on a smooth source, crossing the edges without minifying: a read that steps more than a texel
    # per pixel turns nearest and reads up to half a texel off (seen here at 2.4x, 3.2e-2)
    for label, c in (("varying +", 0.7), ("varying -", 0.3)):
        field = np.stack([c - 0.15 * (u - 0.5), c - 0.15 * (v - 0.5), one * 0.5, one], axis=-1).astype(np.float32)
        yield label, smooth, field, 5e-4


def _off_seam(field, gain):
    """Pixels whose read is over 2 texels from a frame edge. In Wrap the coordinate jumps across the frame at the
    seam, so those pixels read nearest (2.2e-2 on a smooth source, 0.48 on white noise, 2026-12-30)."""
    h, w = SIZE
    u = (np.arange(w) + 0.5)[None, :] / w + (field[..., 0] - 0.5) * 2 * gain
    v = (np.arange(h) + 0.5)[:, None] / h + (field[..., 1] - 0.5) * 2 * gain
    return (np.abs(u - np.round(u)) * w > 2) & (np.abs(v - np.round(v)) * h > 2)


def test_edge_modes_match_the_mirror():
    for mode, name in enumerate(("clear", "clamp", "wrap", "mirror")):
        for label, src, field, tol in _cases():
            params = {"gain": 0.71, "mix_pct": 100.0, "src_vecfield": 1.0, "bypass_gate": 0.0, "edge_mode": mode}
            out, r = bc.run_pass(code(), [src, field], params=params)
            check(f"{name} {label}: status ok", 0 if r["status"] == "ok" else 1, 0)
            ref = m.vf_warp(src, field, gain=0.71, edge_mode=mode)[0]
            err = np.abs(out - ref).max(axis=-1)
            if name == "wrap":
                err = err[_off_seam(field, 0.71)]
            check(f"{name} {label}: GPU vs mirror", err.max(), tol)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
