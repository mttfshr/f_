"""generate_particle_seed.py -- writes package/media/f_particles_seed512.jxf, the seed and respawn source of f_particles
(.specify/stable/f_particles/spec.md D5, tasks T017; the pattern of build/generate_bluenoise.py).

A 512 x 512 float32 RGBA texture (written through jxf.write_rgba, so the planes are in the order Jitter reads them):
  R, G  a position in [0, 1): a JITTERED GRID (cell (i, j) of 512 x 512 holds one position uniformly inside it) whose cells are SHUFFLED across the
        texels, so the set of positions is exactly uniform (one per cell) and texel order carries no spatial information
  B     u in [0, 1): a rank-based uniform, (k + 0.5) / 512^2 for k a shuffled permutation, every value once, independent of the position;
        a particle respawns on a frame when fract(u + rphase) < respawn_pct / 100, so the share is exact to 1 / 512^2
  A     1
Deterministic: a fixed seed. Needs NumPy, so not build/py.sh:
  uv run --no-project --with numpy python3 build/generate_particle_seed.py           write the file
  uv run --no-project --with numpy python3 build/generate_particle_seed.py --check   exit 1 if the file is missing or stale
"""
import os
import sys

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tests", "lib"))
import jxf  # noqa: E402

OUT = os.path.join(ROOT, "package", "media", "f_particles_seed512.jxf")
N, SEED = 512, 20261129


def make_seed(n=N, seed=SEED):
    """(n, n, 4) float32 RGBA indexed [row, column]."""
    rng = np.random.default_rng(seed)
    total = n * n
    cj, ci = np.meshgrid(np.arange(n), np.arange(n), indexing="ij")           # cell row, cell column
    x = ((ci + rng.random((n, n))) / n).ravel()
    y = ((cj + rng.random((n, n))) / n).ravel()
    perm = rng.permutation(total)
    x, y = x[perm], y[perm]
    u = ((rng.permutation(total) + 0.5) / total)
    rgba = np.zeros((total, 4), np.float32)
    rgba[:, 0], rgba[:, 1], rgba[:, 2], rgba[:, 3] = x, y, u, 1.0
    rgba[:, :2] = np.minimum(rgba[:, :2], np.float32(np.nextafter(np.float32(1.0), np.float32(0.0))))
    return rgba.reshape(n, n, 4)


def main(argv):
    want = make_seed()
    if "--check" in argv:
        if not os.path.exists(OUT):
            print(f"missing: {OUT}"); return 1
        have = jxf.read_rgba(OUT)
        if have.shape != want.shape or have.dtype != np.float32 or not np.array_equal(have, want):
            print(f"stale: {OUT}"); return 1
        print(f"up to date: {OUT}"); return 0
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    jxf.write_rgba(OUT, want)
    print(f"wrote {OUT} ({os.path.getsize(OUT)} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
