"""
make_reference.py -- writes reference.npz: what step() and finger() of ideas/rain_glass_spike.py do with a fixed shower, so test_rain.py can
hold f_rain.js to it without numba.  Only needed again if the spike changes.  From the repo root:
PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 tests/modules/rain/make_reference.py
"""
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).parent
sys.path[:0] = [str(HERE.parents[2] / "ideas"), str(HERE)]
import rain_glass_spike as R  # noqa: E402
from shower import FRAMES, KEEP, gust, finger, landings  # noqa: E402

D, wet, acc, hold = np.zeros((2000, 12)), np.zeros((R.GH, R.GW)), np.zeros(3), np.array([0., 0., 1., .3])
grip = np.clip(1 + .3 * R.noise(R.GH, R.GW, 6, 11), .4, 1.6)
m, at, out = 0, None, dict(glass=R.GLASS, grip=grip)
for f in range(FRAMES):
    m, _ = R.step(D, m, landings(f), .003, 1.2e-6, gust(f), 1., wet, grip, True, acc)
    p = finger(f)
    if p:
        m = R.finger(D, m, *(at or p), *p, .09, hold, acc)
    elif at:
        m = R.finger(D, m, *at, -1., -1., .09, hold, acc)
    at = p
    if f in KEEP:
        out[f"D{f}"], out[f"w{f}"] = D[:m].astype(np.float32), np.array([*acc, hold[0]])
        print(f, m, int(D[:m, 9].sum()))
np.savez_compressed(HERE / "reference.npz", **out)
