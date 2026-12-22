"""
bench_vf_seeds_module.py -- the built f_vf_seeds in the live module bench (.specify/stable/f_jam/tasks.md T016), 640 x 640:
marks on the items of a center map, and the module's own seeds when inlet 4 is unconnected.

Needs Max with tests/bench/bench_module.maxpat open and Vsynth performance patches closed.
Run:  tests/bench.sh -q tests/modules/vf_seeds/bench_vf_seeds_module.py
"""
GROUP = "regression"
ORDER = 189

import functools
import sys

import numpy as np

import paths as _paths

sys.path.insert(0, str(_paths.REPO / "tests" / "modules" / "caustic"))
import caustic_runner as cr                 # noqa: E402
from gpu_sim import F32, grid               # noqa: E402
from harness import check, note, run        # noqa: E402

N = 640


def flat(*rgb):
    t = np.ones((N, N, 4), F32)
    t[..., :3] = rgb
    return t


def centers():
    """16 items on a grid, two radii, 0.1 and 0.05."""
    x, y, _, _ = grid(N, N)
    ix, iy = np.floor(x * 4), np.floor(y * 4)
    c = np.ones((N, N, 4), F32)
    c[..., 0], c[..., 1], c[..., 2] = (ix + 0.5) / 4, (iy + 0.5) / 4, np.where((ix + iy) % 2 == 0, 0.1, 0.05)
    return c


@functools.lru_cache(None)
def job(with_map):
    """White shape, field pointing right; mod and color inlets fed neutral, so inlet 4 can be reached."""
    cr.ensure_bench()                 # the codebox bench may have been the last one open
    cr.refresh_file_db(1.0)
    inputs = [flat(1, 1, 1), flat(1, 0.5, 0.5)] + ([flat(0, 0, 0), flat(0, 0, 0), centers()] if with_map else [])
    res, out = cr.run(inputs, [], "f_vf_seeds.maxpat", n_out=3, settings="size 0.2, density 0.3, jitter 0.5, bomb 0", warmup=90, settle=6)
    errs = [e for e in (res.get("errors") or []) if "getattr" not in e]
    assert not errs, f"max errors: {errs[:4]}"
    a = out.get("base") or {}
    assert {1, 2, 3} <= set(a), f"outlets captured: {sorted(a)}"
    return [a[k].astype(np.float64) for k in (1, 2, 3)]


def test_marks_sit_on_the_map_items():
    _, mask, coord = job(True)
    c = centers()
    x, y, _, _ = grid(N, N)
    d = np.maximum(np.abs(x - c[..., 0]), np.abs(y - c[..., 1])) - c[..., 2]
    sure = np.abs(d) > 1.0 / N                      # leave out the pixel the edge runs through
    check("seed coord against the map", np.abs(coord[..., :2] - c[..., :2]).max(), 1e-6)
    check("mask: squares as wide as the items, share of pixels wrong", ((mask[..., 0] > 0.5) != (d < 0))[sure].mean(), 0)


def test_unconnected_it_uses_its_own_seeds():
    _, mask, coord = job(False)
    n = len(np.unique(coord[..., :2].reshape(-1, 2), axis=0))
    note("seeds with inlet 4 unconnected", n)
    check("many seeds, none of them the map's 16", 0.0 if n > 16 else 1.0, 0)
    check("no black-map seed at (0, 0)", (np.abs(coord[..., :2]).max(-1) == 0).mean(), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
