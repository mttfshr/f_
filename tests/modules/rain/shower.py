"""shower.py -- the fixed shower test_rain.py and make_reference.py both play: where drops land, the gust and the finger, frame by frame at 60 a second."""
import numpy as np

FRAMES = 600
KEEP = (59, 299, 339, 599)      # steady rain, the end of a gust (from 240), in a wipe (320 to 349), and long after the drips it leaves
WIDE = 16 / 9


def landings(f):
    u = np.random.default_rng([4, f]).random((40 if f == 0 else 8, 4))
    return np.column_stack([u[:, 0] * WIDE, u[:, 1], .004 * (1 + 2.2 * u[:, 2] ** 5) * (5 if f == 0 else 1), u[:, 3]])


def gust(f):
    return 2.5 if 240 <= f < 300 else 0.


def finger(f):
    return (.2 + 1.4 * (f - 320) / 29, .45 + .1 * float(np.sin((f - 320) / 6))) if 320 <= f < 350 else None
