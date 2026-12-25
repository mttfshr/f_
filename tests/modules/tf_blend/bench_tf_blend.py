"""bench_tf_blend.py -- tier 2 for f_tf_blend: the real codebox on the GPU against tf_blend_mirror.py, and its cost at 1080p
(spec NF-001, 2 ms).  Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/tf_blend/bench_tf_blend.py"""
GROUP = "regression"
ORDER = 100

import paths as _paths
import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
import tf_blend_mirror as m

F = np.float32
CODE = (_paths.REPO / "src/f_tf_blend/codebox_blend.gen").read_text()
H, W = 90, 160
TOL = 2e-5
BLACK = np.zeros((H, W, 4), F)


def field(seed, top):
    """Random valid tensors, strengths from near 0 to `top`."""
    r = np.random.default_rng(seed)
    s, d, c = r.random((H, W)) ** 4 * top, r.random((H, W)) * 2 * np.pi, r.random((H, W))
    t = np.ones((H, W, 4), F)
    t[..., 0], t[..., 1], t[..., 2] = s / 2 * (1 + c * np.cos(d)), s / 4 * c * np.sin(d) + .5, s / 2 * (1 - c * np.cos(d))
    return t


A, B = field(1, 60.), field(2, 3.)


def picture():
    y, x = np.mgrid[0:H, 0:W].astype(F)
    t = np.ones((H, W, 4), F)
    t[..., 0], t[..., 1], t[..., 2] = x / W, y / H, .5 + .5 * np.sin(x * .2)
    return t


def compare(name, a=A, b=B, **kw):
    """Error relative to 1 + the size of the value: A runs up to 60."""
    tex = [BLACK if t is None else t for t in (a, b, kw.get("picture"))]
    outs, r = bc.run_pass(CODE, [BLACK, *tex], params=m.params(**kw), all_outputs=True)
    check(f"{name}: status ok", 0 if r["status"] == "ok" else 1, 0)
    for k, ref in enumerate(m.blend(a, b, H, W, **kw)):
        check(f"{name}: outlet {k}, whole frame", float((np.abs(outs[k] - ref) / (1 + np.abs(ref))).max()), TOL)


def test_modes():
    for mode, name in enumerate(m.NAMES):
        compare(name, mode=mode)
        compare(f"{name}, dials, Level off", mode=mode, in1=.7, in2=-.4, master=.8, level=0)


def test_empty_inlets():
    for mode, name in enumerate(m.NAMES):
        compare(f"{name}, only A", b=None, mode=mode)
        compare(f"{name}, only B", a=None, mode=mode)
    compare("nothing patched", a=None, b=None)


def test_picture_and_bypass():
    compare("picture on In 2", mode=m.TURN, in1=-.6, picture=picture())
    compare("bypass", mode=m.TURN, in1=.3, master=.5, bypass_gate=1)


def test_cost_1080p():
    h, w = 1080, 1920
    t = np.ones((h, w, 4), F)
    for mode in (m.FILL, m.TURN):
        r = bc.measure(CODE, [t, t, t, t], chain=8, params=m.params(mode=mode, picture=t))
        check(f"{m.NAMES[mode]}: status ok", 0 if r["status"] == "ok" else 1, 0)
        v = r["ms_per_pass"] if r["gpu_bound"] else r["ms_per_pass_upper_bound"]
        note(f"{m.NAMES[mode]}, 1080p ms{'' if r['gpu_bound'] else ' (upper bound)'} (NF-001: 2)", v)


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
