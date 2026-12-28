"""attractor_bench.py -- f_attractor tier 2 (tasks.md T015): the fade, look and small-picture codeboxes on the GPU against the mirror, at a non-square size,
and the cost of fade and look at 1080p. The lines themselves are a mesh, which the codebox bench cannot draw: their light and cost come from the recording
patch (T016).

NOT REGISTERED YET: to join `tests/bench.sh`, rename to bench_attractor.py and add to tests/lib/benchdeps.py, beside the other codebox benches:
    "bench_attractor": _MACHINERY + ["src/f_attractor/codebox_*.gen", "tests/modules/attractor/attractor_mirror.py"],
(It has this name because every tests/**/bench_*.py must have that entry, and the session that wrote it was not to edit that file.)

Every job pins every Param. Tolerances: fade and look are one read a pixel at its own center and then arithmetic, 1e-5; the small picture sums 16 bilinear reads,
whose 8-bit weights put each off by up to 1e-4 of the neighbors' difference, 1e-3 on a smooth source.

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/attractor/attractor_bench.py
"""
GROUP = "regression"
ORDER = 331

import os
import sys

import paths as _paths

import numpy as np

import benchclient as bc
from harness import check, note, run

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try:
    import attractor_mirror as m        # its sound half needs numba; the picture functions do not
except ImportError:
    import types
    sys.modules["numba"] = types.SimpleNamespace(njit=lambda *a, **k: a[0] if a and callable(a[0]) else (lambda f: f), prange=range)
    import attractor_mirror as m

code = lambda n: (_paths.REPO / "src" / "f_attractor" / f"codebox_{n}.gen").read_text()
H, W = 180, 320


def smooth(phase, h=H, w=W, top=1.):
    x = ((np.arange(w, dtype=np.float32) + .5) / w)[None, :]
    y = ((np.arange(h, dtype=np.float32) + .5) / h)[:, None]
    img = np.ones((h, w, 4), np.float32)
    for c in range(3):
        img[..., c] = top * (.5 + .4 * np.sin((3 + c) * x + phase) * np.cos((5 - c) * y))
    return img


def gpu(name, inputs, params, dim=None):
    out, r = bc.run_pass(code(name), inputs, dim=dim or (inputs[0].shape[1], inputs[0].shape[0]), params=params, timeout_ms=30000)
    if r["status"] != "ok" or out is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return out


def worst(a, b):
    return float(np.abs(np.asarray(a, np.float64) - b).max())


def test_fade():
    new, old = smooth(0., top=5.), smooth(2., top=8.)
    for keep in ((.97, .95, .92), (.5, .25, 0.)):
        check(f"fade, keep {keep}", worst(gpu("fade", [new, old], dict(kr=keep[0], kg=keep[1], kb=keep[2])), m.fade(new, old, keep)), 1e-5)


def test_fade_drops_a_bad_number():
    new, old = smooth(0.), smooth(2.)
    old[40:50, 60:70, 0] = 1e9
    check("fade, a huge old value", worst(gpu("fade", [new, old], dict(kr=.9, kg=.9, kb=.9)), m.fade(new, old, (.9, .9, .9))), 1e-5)


def test_look():
    light = smooth(1., top=4.)
    for gray, bypass in ((0., 0.), (1., 0.), (0., 1.)):
        check(f"look, gray {gray:.0f}, bypass {bypass:.0f}", worst(gpu("look", [light], dict(gray=gray, bypass_gate=bypass)), m.look(light, gray, bypass)), 1e-5)


def test_small_picture():
    src = smooth(.5)
    check("small picture from 320 x 180", worst(gpu("pic", [src], {}, dim=(128, 72)), m.small_picture(src)), 1e-3)


def test_cost_1080():
    new, old = smooth(0., 1080, 1920), smooth(2., 1080, 1920)
    for name, inputs, params in (("fade", [new, old], dict(kr=.97, kg=.95, kb=.92)), ("look", [new], dict(gray=0., bypass_gate=0.))):
        r = bc.measure(code(name), inputs, chain=8, params=params)
        ms = r.get("ms_per_pass", r.get("ms_per_pass_upper_bound"))
        note(f"{name} at 1920 x 1080: {'' if r.get('gpu_bound') else 'at most '}{ms:.3f} ms a pass")


if __name__ == "__main__":
    run(globals())
