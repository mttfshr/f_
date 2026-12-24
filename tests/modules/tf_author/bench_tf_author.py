"""bench_tf_author.py -- tier 2 for f_tf_author: the real codebox on the GPU against tf_author_mirror.py, and its cost at 1080p
(spec NF-001, 2 ms).  Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/tf_author/bench_tf_author.py"""
GROUP = "regression"
ORDER = 100

import paths as _paths
import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
import tf_author_mirror as m

F = np.float32
CODE = (_paths.REPO / "src/f_tf_author/codebox_author.gen").read_text()
H, W = 90, 160                      # not square, so a swapped width and height shows
OFF = (m.OFF, .5, .5)
ALL = ((1, .2, .2), (2, .8, .3), (3, .4, .8), (4, -.1, .6))
TOL = 2e-5
BANG = np.zeros((H, W, 4), F)


def picture():
    y, x = np.mgrid[0:H, 0:W].astype(F)
    t = np.ones((H, W, 4), F)
    t[..., 0], t[..., 1], t[..., 2] = x / W, y / H, .5 + .5 * np.sin(x * .2)
    return t


def compare(name, mask=None, **kw):
    tex = BANG if mask is None else mask
    outs, r = bc.run_pass(CODE, [BANG, tex], params=m.params(H, W, mask=mask, **kw), all_outputs=True)
    check(f"{name}: status ok", 0 if r["status"] == "ok" else 1, 0)
    for k, ref in enumerate(m.author(H, W, mask=mask, **kw)):
        check(f"{name}: outlet {k}, whole frame", float(np.abs(outs[k] - ref).max()), TOL)


def test_each_type_alone():
    for kind in range(5):
        compare(f"type {kind}", points=((kind, .37, .62), OFF, OFF, OFF), angle=25.)


def test_each_slot():
    for i in range(4):
        p = [OFF] * 4
        p[i] = (m.LOOP, .3, .7)
        compare(f"slot {i}", points=tuple(p))


def test_controls():
    compare("opening settings")
    for kw in (dict(angle=170.), dict(stretch=.3), dict(stretch=0.), dict(core=.2), dict(core=0.), dict(bypass_gate=1)):
        compare(str(kw), points=ALL, **kw)


def test_mask():
    compare("mask", mask=picture(), points=ALL, angle=40.)
    compare("black mask is neutral", mask=BANG)


def test_cost_1080p():
    h, w = 1080, 1920
    t = np.ones((h, w, 4), F)
    r = bc.measure(CODE, [t, t], chain=8, params=m.params(h, w, points=ALL, mask=t))
    check("status ok", 0 if r["status"] == "ok" else 1, 0)
    v = r["ms_per_pass"] if r["gpu_bound"] else r["ms_per_pass_upper_bound"]
    note(f"1080p ms{'' if r['gpu_bound'] else ' (upper bound)'} (NF-001: 2)", v)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
