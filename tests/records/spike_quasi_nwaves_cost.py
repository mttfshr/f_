"""spike_quasi_nwaves_cost.py -- T052: cost of the 7-wave codebox against the committed 5-wave one (git 73cb9f65).

One pass at 1920x1080, chain 8 (the bench's slot count). When the bench is not GPU bound only an upper bound exists.
Run: tests/bench.sh -q tests/records/spike_quasi_nwaves_cost.py
"""
import subprocess
import sys

import numpy as np

import paths as _paths  # noqa: E402
import benchclient as bc  # noqa: E402
from harness import note, run  # noqa: E402

PATH = "src/f_quasi/codebox_quasi.gen"
NEW = (_paths.REPO / PATH).read_text()
OLD = subprocess.run(["git", "show", f"73cb9f65:{PATH}"], cwd=_paths.REPO, capture_output=True, text=True,
                     check=True).stdout
PINNED = dict(zoom=0.0, drift=0.0, density=2.0, envelope=0.6, bands=3.0, angle=0.0, gain=1.0, zoom_clk=0.0,
              drift_clk=0.0, src_mode=0.0, bypass_gate=0.0, width=1920.0, height=1080.0)
BLANK = np.zeros((4, 4, 4), np.float32)


def test_cost():
    for label, code, extra in (("5-wave (committed)", OLD, {}), ("7-wave, waves 5", NEW, dict(waves=5.0)),
                               ("7-wave, waves 7", NEW, dict(waves=7.0))):
        r = bc.measure(code, [BLANK], dim=(1920, 1080), chain=8, params={**PINNED, **extra})
        note(label, {k: r.get(k) for k in ("status", "chain", "gpu_bound", "frame_ms", "frame_ms_k0",
                                           "ms_per_pass", "ms_per_pass_upper_bound")})
        assert r["status"] == "ok", r


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
