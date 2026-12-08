"""cand_e_gabor.py -- candidate E: oriented phasor kernels on a jittered grid (task T014; from memory, no paper read).

Each cell of side CELL pitches holds one kernel: a Gaussian times exp(i (k . (x - c) + phi)), k across the local
lines. A pixel sums the 5 x 5 cells around it (25 kernel taps), flipping (conjugating) kernels whose normal opposes
its own, and draws lines where cos(arg) > 0. "anchored" phi = k . c (stateless, agrees with the frame origin);
"alignN" starts from random phi and pulls each kernel toward its neighbors for N sweeps (needs state or passes).
"""
import numpy as np

import fields as f
from common import N, P, along, cover, run

CELL = 1.0  # pitches
R = 2  # cells each way


def kernels(name, shift, sweeps, phi0=None):
    size = CELL * P
    g = int(np.ceil(1 / size)) + 1
    rng = np.random.default_rng(1)
    j = (np.mgrid[0:g, 0:g].astype(float)[::-1] + 0.2 + 0.6 * rng.uniform(size=(2, g, g))) * size
    cx, cy = j
    a = along(name, shift)
    ang = a[np.clip((cy * N).astype(int), 0, N - 1), np.clip((cx * N).astype(int), 0, N - 1)] + np.pi / 2
    kx, ky = np.cos(ang) * 2 * np.pi / P, np.sin(ang) * 2 * np.pi / P
    if sweeps is None:
        return cx, cy, kx, ky, kx * cx + ky * cy
    phi = rng.uniform(0, 2 * np.pi, (g, g)) if phi0 is None else phi0
    for _ in range(sweeps):
        total = np.exp(1j * phi)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if not (dx or dy):
                    continue
                o = lambda v: np.roll(v, (dy, dx), (0, 1))
                s = np.where(kx * o(kx) + ky * o(ky) < 0, -1.0, 1.0)
                # the neighbor's wave, read at this kernel's center
                there = o(phi) + o(kx) * (cx - o(cx)) + o(ky) * (cy - o(cy))
                near = np.hypot(cx - o(cx), cy - o(cy)) < 3 * size  # drop wrapped neighbors
                total += near * np.exp(1j * s * there)
        phi = np.angle(total)
    return cx, cy, kx, ky, phi


def gabor(sweeps, reach=R, phi0=None, raw=False):
    def fn(name, shift):
        cx, cy, kx, ky, phi = kernels(name, shift, sweeps, phi0)
        g = cx.shape[0]
        x, y = f.coords(N)
        own = along(name, shift) + np.pi / 2
        ox, oy = np.cos(own), np.sin(own)
        col, row = (x / (CELL * P)).astype(int), (y / (CELL * P)).astype(int)
        total = np.zeros((N, N), complex)
        for dy in range(-reach, reach + 1):
            for dx in range(-reach, reach + 1):
                i, k = np.clip(row + dy, 0, g - 1), np.clip(col + dx, 0, g - 1)
                ex, ey = x - cx[i, k], y - cy[i, k]
                s = np.where(kx[i, k] * ox + ky[i, k] * oy < 0, -1.0, 1.0)
                w = np.exp(-(ex * ex + ey * ey) / (CELL * P) ** 2)
                total += w * np.exp(1j * s * (kx[i, k] * ex + ky[i, k] * ey + phi[i, k]))
        c = total.real / np.maximum(np.abs(total), 1e-9)
        return c if raw else cover(c)

    return fn


def followups():
    """9 taps instead of 25, and a warm start: 3 sweeps from the unshifted field's phases (stability only)."""
    import metrics as mt
    from common import OUT, SHIFT, T, measure
    lines = ["field      taps9_cv taps9_angle taps9_gap95  stab_warm3 (25 taps)"]
    for name in f.NAMES:
        m = measure(name, gabor(100, reach=1)(name, (0.0, 0.0)))
        phi = kernels(name, (0.0, 0.0), 100)[4]
        warm = mt.stability(gabor(100)(name, (0.0, 0.0)), gabor(3, phi0=phi)(name, SHIFT), T)
        lines.append(f"{name:10s} {m['cv']:8.2f} {m['angle']:11.1f} {m['gap95']:11.2f} {warm:11.3f}")
        print(lines[-1], flush=True)
    (OUT / "e_followups.txt").write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    run("e_gabor", [("anchored", gabor(None)), ("align10", gabor(10)), ("align100", gabor(100))])
    followups()
