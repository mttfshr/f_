"""T001: how coarse can the grid be? Author fields, against their formula. A record, not a test.
Run: uv run --no-project --with numpy python3 tests/modules/tf_tracer/probe_grid.py"""
import sys
import time
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "tf_author"), str(HERE.parents[1] / "lib")]
import tf_author_mirror as am  # noqa: E402
import tracer_mirror as tm  # noqa: E402

CASES = {
    "default": (am.DEFAULT, 0),
    "angle 40": (am.DEFAULT, 40),
    "loop delta cross": (((am.LOOP, .5, .35), (am.CROSS, .5, .7), (am.DELTA, .25, .5), (am.OFF, 0, 0)), 20),
    "whorl 90": (((am.WHORL, .5, .5), (am.OFF, 0, 0), (am.OFF, 0, 0), (am.OFF, 0, 0)), 90),
    "two loops two deltas": (((am.LOOP, .35, .35), (am.DELTA, .65, .65), (am.LOOP, .7, .3), (am.DELTA, .3, .7)), 23),
}


def truth_angle(points, angle, asp, x, y):
    t = np.radians(angle)
    for kind, px, py in points:
        if kind != am.OFF:
            t = t + am.TURN[kind] * np.arctan2(y - py, x - px * asp)
    return t


def run(h, w, longs=(48, 64, 96, 128), cases=CASES):
    asp = w / h
    for name, (points, angle) in cases.items():
        raw, _ = am.author(h, w, points, angle)
        true = [(px * asp, py, k) for k, px, py in points if k != am.OFF]
        for long in longs:
            t0 = time.time()
            g = tm.Grid(raw, long)
            sing = g.singularities()
            paths, exits = [], []
            for i, s in enumerate(sing):
                e = g.exits(s)
                exits.append((s[2], len(e)))
                paths += [tm.from_exit(g, sing, i, phi)[0] for phi in e]
            err = [min(np.hypot(px - s[0], py - s[1]) for s in sing) if sing else 9 for px, py, _ in true]
            ang = []
            for p in paths:
                mid = (p[1:] + p[:-1]) / 2
                d = np.diff(p, axis=0)
                far = np.ones(len(mid), bool)
                for px, py, _ in true:
                    far &= np.hypot(mid[:, 0] - px, mid[:, 1] - py) > 0.04
                far &= (np.hypot(*d.T) > 1e-4) & (mid[:, 0] > 0) & (mid[:, 0] < asp) & (mid[:, 1] > 0) & (mid[:, 1] < 1)
                a = truth_angle(points, angle, asp, mid[far, 0], mid[far, 1]) - np.arctan2(d[far, 1], d[far, 0])
                ang += list(np.degrees(np.arcsin(np.minimum(1, np.abs(np.sin(a))))))
            print(f"{w}x{h} {name:22s} grid {g.gw}x{g.gh}: found {len(sing)}/{len(true)}, exits {sorted(exits)}, "
                  f"position err max {max(err) * 100:.2f}% of height, angle err p99 {np.percentile(ang, 99) if ang else -1:.2f} "
                  f"max {max(ang) if ang else -1:.2f} deg, {time.time() - t0:.1f}s")


if __name__ == "__main__":
    run(360, 640)
    run(640, 360, longs=(96,))
