"""
probe_cancel.py -- probe for the bench_phasemag opposite-phase failure (tasks.md Record, T040). NOT a test: it prints.
B = A rolled by half the frame, hybrid 50: at odd-parity bins (kx + ky odd) the two unit phasors are exact opposites,
so the swap stage should write zero there. Measures what the GPU writes at odd and even bins against the mirror.
Run:  tests/bench.sh -q tests/modules/phasemag/probe_cancel.py   (Matt's go given for T040 follow-up; Max foreground)
"""
GROUP = "probe"
ORDER = 999

import paths as _paths  # noqa: F401

import numpy as np

import benchclient as bc
from harness import note, run
import bench_phasemag as bp
import phasemag_mirror as pm
from phasemag_mirror import F32


def test_probe():
    a, _ = bp.pair()
    b = np.roll(a, (bp.S // 2, bp.S // 2), (0, 1))
    got = bp.gpu_chain(a, b, out_range=1, hybrid=50.0, upto="swap")      # (256, 256, 4): R, G = Re, Im of out_hat
    ga = bp.cm.box_minify(a[..., 0], bp.G)
    gb = bp.cm.box_minify(b[..., 0], bp.G)
    want = pm.swap_bins(np.fft.fft2(ga).astype(np.complex64), np.fft.fft2(gb).astype(np.complex64), 0.5, 0.5)
    mag = np.abs(np.fft.fft2(ga)).astype(np.float64)
    gc = got[..., 0].astype(np.float64) + 1j * got[..., 1].astype(np.float64)
    k = np.add.outer(np.arange(bp.G), np.arange(bp.G)) % 2
    for name, sel in (("odd (should cancel)", k == 1), ("even", k == 0)):
        d = np.abs(gc - want)[sel]
        r = np.abs(gc)[sel] / np.maximum(mag[sel], 1e-12)
        note(f"{name}: |GPU - mirror| max / mean", (float(d.max()), float(d.mean())))
        note(f"{name}: |GPU out_hat| / |A_hat| max / median", (float(r.max()), float(np.median(r))))
        note(f"{name}: mirror |out_hat| / |A_hat| max", float((np.abs(want)[sel] / np.maximum(mag[sel], 1e-12)).max()))


if __name__ == "__main__":
    bc.require_bench()
    import sys
    sys.exit(run(globals()))
