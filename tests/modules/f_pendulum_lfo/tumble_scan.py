"""tumble_scan.py -- f_pendulum_lfo tasks.md T004: where does a double pendulum started at rest by `energy` begin to flip, and how well
does RK4 at DT 0.02 hold the energy in float64? Offline, tier 1. Oracle: tests/modules/pendulum_field/pf_mirror.py (accel, rk4, energy).

Start: both arms at theta = acos(1 - 2 e), speeds 0 (spec story 3, ADR-6), 4096 energies e = (i + 0.5) / 4096. Run 12,000 RK4 steps of DT 0.02
(60 s at 200 steps/s; the first 3,000 steps are 60 s at 50 steps/s). Flip = |theta2| > pi, unwrapped (the field's definition, pf_mirror.flip_stage);
also reported for theta1. Energy drift |E(t) - E(0)| / 6 is read every 100 steps.

Run:  uv run --no-project --with numpy python3 tests/modules/f_pendulum_lfo/tumble_scan.py
"""
import os
import sys
import numpy as np

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "pendulum_field"))
import pf_mirror as pm  # noqa: E402

N, STEPS, EVERY = 4096, 12000, 100
e = (np.arange(N) + 0.5) / N
th = np.arccos(1 - 2 * e)
y = (th.copy(), th.copy(), np.zeros(N), np.zeros(N))
E0 = pm.energy(*y)
# the seed energy must equal -2 cos th - cos th = (6 e - 3): the plan's energy formula (E + 3) / 6 = e
seed_err = np.max(np.abs((E0 + 3) / 6 - e))
first2 = np.zeros(N, dtype=np.int64)      # first step with |theta2| > pi (0 = none)
first1 = np.zeros(N, dtype=np.int64)
drift = []
wmax = 0.0
for k in range(1, STEPS + 1):
    y = pm.rk4(y, pm.DT)
    f2 = (np.abs(y[1]) > np.pi) & (first2 == 0)
    first2[f2] = k
    f1 = (np.abs(y[0]) > np.pi) & (first1 == 0)
    first1[f1] = k
    wmax = max(wmax, float(np.max(np.abs(y[2:]))))
    if k % EVERY == 0:
        drift.append(np.abs(pm.energy(*y) - E0) / 6)
drift = np.array(drift)
print("seed check: max |(E0 + 3) / 6 - energy| = %.2e (expected ~1e-16)" % seed_err)
print("max |omega| seen over all starts and steps: %.2f (the module clamps at 60)" % wmax)


def frac(first, steps, mask):
    return float(np.mean((first[mask] > 0) & (first[mask] <= steps)))


bins = [(0, 0.2), (0.2, 0.3), (0.3, 0.4), (0.4, 0.5), (0.5, 0.6), (0.6, 0.7), (0.7, 0.8), (0.8, 0.9), (0.9, 1.0001)]
print("\nfraction of starts whose lower arm (theta2) has flipped, by energy bin")
print("%-12s %8s %8s %8s %8s %8s" % ("energy", "5 s", "15 s", "60 s", "n", "median flip s"))
for lo, hi in bins:
    m = (e >= lo) & (e < hi)
    row = []
    for sec in (5, 15, 60):
        row.append(frac(first2, sec * 50, m))        # 50 steps/s
    fl = first2[m][first2[m] > 0]
    med = ("%.1f" % (np.median(fl) / 50)) if len(fl) else "-"
    print("%-12s %8.2f %8.2f %8.2f %8d %8s" % ("%.1f to %.1f" % (lo, min(hi, 1)), row[0], row[1], row[2], int(m.sum()), med))
for sec_steps, label in ((3000, "60 s at 50 steps/s"), (12000, "60 s at 200 steps/s")):
    fl = (first2 > 0) & (first2 <= sec_steps)
    print("\nlowest energy that flips within %s: %s" % (label, ("%.4f" % e[fl].min()) if fl.any() else "none"))
    for thr in (0.05, 0.5, 0.95):
        # smallest bin lower edge (0.02 wide) from which at least thr of the starts flip, scanning upward
        edges = np.arange(0, 1, 0.02)
        hit = None
        for lo in edges:
            m = (e >= lo) & (e < lo + 0.02)
            if m.any() and np.mean(fl[m]) >= thr:
                hit = lo
                break
        print("   first 0.02-wide energy bin with >= %d%% flipped: %s" % (int(thr * 100), ("%.2f" % hit) if hit is not None else "none"))
fa = (first1 > 0) & (first1 <= 3000)
print("\ntheta1 (upper arm) flipped within 60 s at 50 steps/s: %.3f of all starts; lowest energy %s" % (fa.mean(), ("%.4f" % e[fa].min()) if fa.any() else "none"))
print("\nrelative energy drift |E(t) - E(0)| / 6 (all starts), by time")
for steps in (3000, 12000):
    d = drift[: steps // EVERY]
    last = d[-1]
    print("  after %5d steps: median %.2e  p99 %.2e  max %.2e   (worst over the whole run: %.2e)" % (steps, np.median(last), np.percentile(last, 99), last.max(), d.max()))
hi = e > 0.8
print("  energy > 0.8 only, after 12000 steps: median %.2e  p99 %.2e  max %.2e" % (np.median(drift[-1][hi]), np.percentile(drift[-1][hi], 99), drift[-1][hi].max()))
