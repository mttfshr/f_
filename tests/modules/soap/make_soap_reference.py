"""
make_soap_reference.py -- what ideas/soap_film_spike.py does from a fixed start with fixed numbers, so test_soap.py can hold soap_mirror.py to it without
numba (writes reference.npz); and the spike's own limits with the mirror's fixed feed streams and start film in place of its random ones and
without the waves the module leaves out.
Only needed again if the spike or the mirror's constants change.  From the repo root:
PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 tests/modules/soap/make_soap_reference.py [limits]
"""
import multiprocessing
import os
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).parent
sys.path[:0] = [str(HERE.parents[2] / "ideas"), str(HERE), str(HERE.parents[1] / "lib")]
if "limits" not in sys.argv:
    os.environ["SOAP"] = "128,72,60"                    # half the cells keeps the file under a megabyte; nothing in the code depends on the count
import soap_film_spike as R  # noqa: E402
import soap_mirror as m  # noqa: E402


class Turns:
    """Stands in for the spike's random turn of the ring."""
    k = 0

    def uniform(s, lo, hi):
        s.k += 1
        return lo + (hi - lo) * (s.k * .618 % 1)


def fixed(s, seed, clock):
    """The mirror's streams and start film. The spike's tables are read half a cell early, hence the shift."""
    s.f, s.w, s.ps = m.FREQ.copy(), m.DRIFT.copy(), m.PHASE + 2 * np.pi * m.FREQ * .5 / R.TL + m.DRIFT * clock
    s.h = m.start(R.TW, R.TH, seed).astype(float)


def write():
    s = R.Film(0, tilt=20., heal=1., hold=1.5)
    fixed(s, 3., 40.)
    s.r = Turns()
    s.pic = np.add.outer(np.arange(R.TH), np.arange(R.TW)) / (R.TH + R.TW)
    s.pop(.3, .3)
    for i in range(20):
        s.step([(.5, .28, 9., -4., .05)] if i < 10 else [])
    s.pop(.36, .27)                                     # a second hole over the first
    for i in range(8):
        s.step()
    out = dict(turns=s.r.k)
    keep = lambda tag: out.update({f"{tag}_h": s.h.astype(np.float32), f"{tag}_p": s.ph.astype(np.float32), f"{tag}_u": s.u.astype(np.float32), f"{tag}_v": s.v.astype(np.float32),
                                   f"{tag}_ck": s.ck.copy(), f"{tag}_t": s.t})
    keep("a")                                            # both holes opening
    s.step([(.5, .28, 9., -4., .05)])
    keep("a1")
    for i in range(30):
        s.step()
    keep("b")                                            # both closing
    s.step()
    keep("b1")
    np.savez_compressed(HERE / "reference.npz", pic=s.pic.astype(np.float32), white=R.small_table(0., m.STEPS), lamp=R.small_table(1., m.STEPS), **out)
    print({k: np.shape(v) for k, v in out.items()}, "speed", np.hypot(s.u, s.v).max(), "ages", s.ck)


if __name__ == "__main__":
    if "limits" in sys.argv:
        begin = R.Film.__init__

        def init(s, seed=0, **dials):
            begin(s, seed, **dials)
            fixed(s, 7.3 * seed, 100. * seed)
        R.Film.__init__ = init
        R.DEC[(R.kx + 0 * R.ky >= np.pi * m.MODES) | (R.ky + 0 * R.kx >= np.pi * m.MODES)] = 0          # the waves the module leaves out (plan P-16)
        multiprocessing.set_start_method("fork")
        R.numbers()
        R.g_heal()
    else:
        write()
