"""Tier-1 checks of the f_tone_curve mirror against closed forms.

Run:  tests/run.sh tests/modules/tone_curve/test_tone_curve.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import tone_curve_mirror as m  # noqa: E402


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)

def _gray(v):
    t = np.full((4, 4, 4), v, np.float32)
    t[..., 3] = 1
    return t


def test_each_band_lifts_only_itself():
    for v, want in ((0.2, 0.3), (0.5, 0.7), (0.8, 0.5)):
        out = m.tone_curve(_gray(v), shadows=0.1, midtones=0.2, highlights=-0.3)
        ok(f"lift at {v}", np.allclose(out[..., :3], want, atol=1e-6))


def test_neutral_and_bypass():
    ok("neutral", np.allclose(m.tone_curve(_gray(0.4)), _gray(0.4)))
    ok("bypass", np.allclose(m.tone_curve(_gray(0.4), midtones=0.5, bypass=1.0), _gray(0.4)))

if __name__ == "__main__":
    sys.exit(run(globals()))
