"""The spike metrics read an ideal engraving as ideal, and catch each fault (task T009).

Run:  tests/run.sh tests/modules/engrave/spike/test_metrics.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import fields as f  # noqa: E402
import metrics as mt  # noqa: E402

N, P, T = 512, 0.03, 0.5


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def _ideal(name, shift=(0.0, 0.0)):
    x, y = f.coords(N, shift)
    if name == "F2_rings":
        s = np.hypot(x - 0.5007, y - 0.5003)
    else:
        a = np.radians(float(name[3:]))
        s = -x * np.sin(a) + y * np.cos(a)
    return mt.ideal_lines(s, T, P, N)


def test_decode_recovers_the_axis():
    for name in f.NAMES:
        along, coh = f.decode(f.tensor(name, 64))
        err = np.abs(np.angle(np.exp(2j * (along - f.axis(name, *f.coords(64)))))) / 2
        check(name, err.max(), 1e-3)
        check(name + " coherence", np.abs(coh - 1).max(), 1e-3)


def test_ideal_lines_measure_as_ideal():
    for name in ("F1_0", "F1_23", "F1_90", "F2_rings"):
        img, along = _ideal(name), f.axis(name, *f.coords(N))
        check(name + " area", mt.area_error(img, T, P), 0.01)
        check(name + " angle deg", mt.angle_error(img, along, P)[0], 2.0)
        mean, cv, count = mt.spacing(img, along, P)
        ok(name + " spacing", abs(mean - 1) < 0.03 and cv < 0.05 and count > 100)
        check(name + " gap", mt.continuity(img, along, P)[1], 0.1)


def test_gap_is_zero_at_any_phase():
    along = f.axis("F1_45", *f.coords(N))
    for k in range(8):
        img = _ideal("F1_45", (0, k / 8 * P * np.sqrt(2)))
        check(f"phase {k}/8 gap", mt.continuity(img, along, P)[1], 0.1)


def test_faults_are_caught():
    along = f.axis("F1_0", *f.coords(N))
    x, y = f.coords(N)
    ok("wrong angle", mt.angle_error(_ideal("F1_23"), along, P)[0] > 15)
    dashed = _ideal("F1_0") * ((x / (3 * P)) % 1.0 < 0.5)
    ok("broken lines", mt.continuity(dashed, along, P)[1] > 1.0)
    uneven = mt.ideal_lines(y + 0.4 * P * np.sin(2 * np.pi * y / (5 * P)), T, P, N)
    ok("uneven spacing", mt.spacing(uneven, along, P)[1] > 0.15)
    ok("blank has no direction", mt.angle_error(np.zeros((N, N)), along, P)[1] == 0)


def test_tone_extremes_are_exact():
    x = f.coords(64)[0]
    ok("tone 0", mt.ideal_lines(x, 0.0, P, 64).max() == 0)
    ok("tone 1", mt.ideal_lines(x, 1.0, P, 64).min() == 1)


def test_stability_scale():
    base = _ideal("F1_0")
    check("identical", mt.stability(base, _ideal("F1_0"), T), 1e-9)
    ok("small shift is small", mt.stability(base, _ideal("F1_0", (0, 0.05 * P)), T) < 0.25)
    ok("half-pitch shift is a re-phase", mt.stability(base, _ideal("F1_0", (0, 0.5 * P)), T) > 1.5)


if __name__ == "__main__":
    sys.exit(run(globals()))
