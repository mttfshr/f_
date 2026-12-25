#!/usr/bin/env python3
"""T012, T014, T015 of .specify/stable/f_particles/tasks.md (NumPy, offline, Claude, 2026-11-29): follow-ups to tests/records/spike_particles.py.

    uv run --no-project --with numpy python3 tests/records/spike_particles_followup.py

T015/T014a  Descend with a gradient taken from out3 = clamp(|T| * gain, 0, 1): how much of the annulus is clamped (|T| * gain >= 1) at notes 40, 60, 80, and the
            convergence (share within 1.5 texels of the nodal lines) at frames 100, 200, 400 for gain 0.25, 0.5, 1, 2, 4, 20 against the true gradient.
T014b       Speed taper near a node: v = -STEP * grad / max(|grad|, c) with c = the median gradient magnitude in the annulus (speed shrinks where the gradient is
            small) against the constant-speed step: share on the line and the mean step length of on-line particles at frame 400 (the jitter across the line).
T012        Respawn positions from a shuffled jittered grid read at a frame-dependent offset: uniformity of the respawned positions (chi-square on a 16 x 16 grid) and
            whether a respawned particle lands near the one it replaced.
"""
import os, sys, time
os.environ.setdefault("OMP_NUM_THREADS", "1")
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import spike_particles as sp  # noqa: E402

NPART = 65536
FRAMES = (100, 200, 400)


def out3_velocity(T, gain):
    out3 = np.clip(np.abs(T) * gain, 0.0, 1.0)
    gx, gy = sp.central_grad(out3)
    m = np.maximum(np.hypot(gx, gy), 1e-9)
    return (-sp.STEP * gx / m, -sp.STEP * gy / m), float(((np.abs(T) * gain) >= 1.0)[sp.annulus()].mean())


def share_after(T, vel, mask, dmap, frames=FRAMES, n=NPART):
    out, px, py = sp.run_particles(T, vel, n, set(frames), mask, dmap)
    return {f: out[f][0] for f in frames}


def main():
    t0 = time.time()
    mask = sp.annulus()
    for note in (40.0, 60.0, 80.0):
        T = sp.field(note)
        dmap, _ = sp.nodal_distance(T)
        print(f"== note {note:.0f}: |T| in the annulus: median {np.median(np.abs(T)[mask]):.3f}, 95th {np.percentile(np.abs(T)[mask], 95):.3f}, max {np.abs(T)[mask].max():.2f}", flush=True)
        true = sp.velocity_fields(T)["TRUE"]
        r = share_after(T, true, mask, dmap)
        print(f"   TRUE                    " + ", ".join(f"{f}:{r[f]:.3f}" for f in FRAMES), flush=True)
        for gain in (0.25, 0.5, 1.0, 2.0, 4.0, 20.0):
            vel, clamped = out3_velocity(T, gain)
            r = share_after(T, vel, mask, dmap)
            print(f"   out3 gain {gain:>5}: clamped {clamped*100:5.1f}% of annulus; " + ", ".join(f"{f}:{r[f]:.3f}" for f in FRAMES), flush=True)
        # taper
        A = np.abs(T)
        gx, gy = sp.central_grad(A)
        mag = np.hypot(gx, gy)
        c = float(np.median(mag[mask]))
        taper = (-sp.STEP * gx / np.maximum(mag, c), -sp.STEP * gy / np.maximum(mag, c))
        for name, vel in (("constant step", true), ("tapered (c = median |grad|)", taper)):
            out, px, py = sp.run_particles(T, vel, NPART, {399}, mask, dmap)
            d = sp.bilerp(dmap, px, py)
            on = d <= sp.NEAR
            ux, uy = sp.bilerp(vel[0], px, py), sp.bilerp(vel[1], px, py)
            step = np.hypot(ux, uy)[on]
            print(f"   {name:28s}: share on line {on.mean():.3f}, median distance {np.median(d):.3f} texel, mean step of on-line particles {step.mean():.3f} texel", flush=True)

    # T012: respawn from a shuffled jittered grid at a frame-dependent offset
    n = 512
    rng = np.random.default_rng(5)
    ci, cj = np.meshgrid(np.arange(n), np.arange(n))
    seed_x = ((ci + rng.random((n, n))) / n).ravel()
    seed_y = ((cj + rng.random((n, n))) / n).ravel()
    perm = rng.permutation(n * n)
    seed_x, seed_y = seed_x[perm], seed_y[perm]
    N2 = n * n
    hist = np.zeros((16, 16))
    near = []
    for frame in range(200):
        off = (frame * 7919 + 13) % N2
        idx = np.nonzero(rng.random(N2) < 0.01)[0]
        src = (idx + off) % N2
        rx, ry = seed_x[src], seed_y[src]
        h, _, _ = np.histogram2d(ry, rx, bins=16, range=[[0, 1], [0, 1]])
        hist += h
        # a respawned particle's own seed position (its index) against the position it was respawned to
        near.append(np.mean(np.hypot(rx - seed_x[idx], ry - seed_y[idx]) < 0.01))
    exp = hist.sum() / 256
    chi2 = float(((hist - exp) ** 2 / exp).sum())
    print(f"T012 respawn: {int(hist.sum())} respawns over 200 frames; chi-square on 16x16 = {chi2:.0f} (255 degrees of freedom, expected about 255, 95th percentile about 293); "
          f"share landing within 0.01 of its own seed: {np.mean(near):.5f} (uniform expectation {np.pi*1e-4:.5f})")
    print(f"total {time.time() - t0:.0f} s")


if __name__ == "__main__":
    sys.exit(main())
