"""
test_particles_seed.py -- properties of the f_particles seed asset (build/generate_particle_seed.py, package/media/f_particles_seed512.jxf; tasks T017).
Written 2026-11-29 (Claude, offline): every jittered-grid cell holds exactly one position, positions are in [0, 1), u takes every rank value once, positions and u
are uncorrelated with each other and with the texel order, the generator is deterministic, and the shipped file equals what the generator writes.
"""
import sys

import numpy as np

import paths as _paths
from harness import check, run
sys.path.insert(0, str(_paths.REPO / "build"))
sys.path.insert(0, str(_paths.REPO / "tests" / "lib"))
import generate_particle_seed as gs  # noqa: E402
import jxf  # noqa: E402

N = gs.N
SEED = gs.make_seed()


def test_one_position_per_cell():
    cells = np.floor(SEED[..., 0].astype(np.float64) * N).astype(np.int64) * N + np.floor(SEED[..., 1].astype(np.float64) * N).astype(np.int64)
    check("distinct jittered-grid cells (of 512 x 512)", float(len(np.unique(cells))), float(N * N))


def test_positions_in_range():
    check("positions below 1", float(SEED[..., :2].max() < 1.0), 1.0)
    check("positions at or above 0", float(SEED[..., :2].min() >= 0.0), 1.0)
    check("alpha is 1", float(np.abs(SEED[..., 3] - 1.0).max()), 0.0)


def test_u_takes_every_rank_once():
    u = SEED[..., 2].ravel()
    want = (np.arange(N * N) + 0.5) / (N * N)
    check("u sorted equals (k + 0.5) / N^2 (max difference)", float(np.abs(np.sort(u).astype(np.float64) - want).max()), 0.0)


def test_uncorrelated():
    x, y, u = (SEED[..., k].ravel().astype(np.float64) for k in range(3))
    ix = np.tile(np.arange(N), N).astype(np.float64)
    for name, a, b in (("x and u", x, u), ("y and u", y, u), ("x and texel column", x, ix), ("y and texel row", y, np.repeat(np.arange(N), N).astype(np.float64))):
        check(f"|correlation| of {name} below 0.01", abs(float(np.corrcoef(a, b)[0, 1])), 0.01)


def test_deterministic():
    check("two calls are identical", float(np.abs(gs.make_seed() - SEED).max()), 0.0)


def test_shipped_file_equals_the_generator():
    have = jxf.read_rgba(gs.OUT)
    check("the shipped file has the generator's shape and values (max difference)", float(np.abs(have - SEED).max()) if have.shape == SEED.shape else 1.0, 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
