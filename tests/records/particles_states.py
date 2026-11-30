#!/usr/bin/env python3
"""Writes the seed state textures for the f_particles scatter bench (T2.2), from the tier 1 NumPy model.

    uv run --no-project --with numpy python3 tests/records/particles_states.py

Chladni note 60 (as tests/records/spike_particles.py), particles started uniformly in the annulus (kind "u0"), and the same particles after
100 and 400 steps of the TRUE node-seeking velocity (kinds "c100", "c400": positions after 100 / 400 moves). Each state is an N x N float32
array (N x N x 4: R = x, G = y in [0, 1), B = 0, A = 1) in scratch/experiments/particles_spike/states/ (gitignored), plus meta.json with the
share of particles within 1.5 texels of the nodal lines (the tier 1 measure) per state. N = 256 and 512 get all three kinds; N = 1024 gets "u0".
Written 2026-11-29 (Claude, offline).
"""
import json, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import spike_particles as sp  # noqa: E402

ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "scratch", "experiments", "particles_spike", "states")
F32 = np.float32


def pack(px, py, n):
    s = np.zeros((n, n, 4), F32)
    s[..., 0] = ((px / sp.W) % 1.0).reshape(n, n).astype(F32)
    s[..., 1] = ((py / sp.H) % 1.0).reshape(n, n).astype(F32)
    s[..., 3] = 1
    return s


def main():
    os.makedirs(OUT, exist_ok=True)
    T = sp.field(60.0)
    dmap, _ = sp.nodal_distance(T)
    mask = sp.annulus()
    vel = sp.velocity_fields(T)["TRUE"]
    meta = {}
    for n in (256, 512, 1024):
        npart = n * n
        rng = np.random.default_rng(sp.RNG_SEED)
        px, py = sp.seed(npart, rng, mask)
        np.save(os.path.join(OUT, f"state_{n}_u0.npy"), pack(px, py, n))
        meta[f"{n}_u0"] = {"share_near": sp.share_near(px, py, dmap)[0]}
        if n == 1024:
            continue
        for steps in (100, 400):
            _, qx, qy = sp.run_particles(T, vel, npart, {steps - 1}, mask, dmap)      # run_particles moves once after the last frame it records
            np.save(os.path.join(OUT, f"state_{n}_c{steps}.npy"), pack(qx, qy, n))
            meta[f"{n}_c{steps}"] = {"share_near": sp.share_near(qx, qy, dmap)[0]}
        print(f"N={n}: " + ", ".join(f"{k} {v['share_near']:.3f}" for k, v in meta.items() if k.startswith(str(n))), flush=True)
    with open(os.path.join(OUT, "meta.json"), "w") as f:
        json.dump(meta, f, indent=1)
    np.save(os.path.join(OUT, "dmap256.npy"), dmap)
    print("wrote", OUT)


if __name__ == "__main__":
    sys.exit(main())
