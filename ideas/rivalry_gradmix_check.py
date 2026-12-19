#!/usr/bin/env python3
"""Check for .specify/stable/f_gradmix/spec.md: the gradient-domain result as 'plain mix plus a smooth correction'.

Run (from the repo root):
    uv run --no-project --with numpy --with scipy --with pillow python3 ideas/rivalry_gradmix_check.py

Written 2026-12-18 (Claude offline). With mix = B + (A - B) w, the gradient of the plain mix is w grad A + (1 - w) grad B
plus (A - B) grad w. So the picture rebuilt from w grad A + (1 - w) grad B (spike 2's 'grad') equals the plain mix plus a
correction c that solves  laplacian(c) = - div((A - B) grad w).  c is driven by grad w only, so it is smooth: it can be solved
on a coarse grid and added to the full-resolution plain mix, which keeps the pictures' detail. This script checks that
numerically (discrete differences are not an exact product rule, so equality is approximate): direct rebuild, correction at
full size, correction solved at 1/2 and 1/4 size and magnified.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rivalry_nonmask_spike as ns  # noqa: E402

h, N, F = ns.h, ns.N, ns.F


def solve_at(rhs, scale):
    """Poisson solve of laplacian(c) = rhs, on a grid reduced by `scale` (box average), magnified back (bilinear, wrapped)."""
    n = N // scale
    r = rhs.reshape(n, scale, n, scale, -1).mean((1, 3)) if scale > 1 else rhs
    ky, kx = np.fft.fftfreq(n)[:, None], np.fft.fftfreq(n)[None, :]
    lam = (2 * np.cos(2 * np.pi * kx) - 2) + (2 * np.cos(2 * np.pi * ky) - 2)
    lam[0, 0] = 1.0
    f = np.fft.fft2(r, axes=(0, 1)) / lam[..., None]
    f[0, 0, :] = 0
    c = np.fft.ifft2(f, axes=(0, 1)).real
    if scale == 1:
        return c.astype(F)
    # the discrete laplacian on the coarse grid is 'scale' times larger per cell: rescale to the fine grid's units
    c = c * scale * scale
    g = (np.arange(N) + 0.5) / scale - 0.5
    i0 = np.floor(g).astype(int)
    fr = (g - i0)[:, None, None].astype(F)
    rows = c[i0 % n] * (1 - fr) + c[(i0 + 1) % n] * fr
    fc = (g - i0)[None, :, None].astype(F)
    return (rows[:, i0 % n] * (1 - fc) + rows[:, (i0 + 1) % n] * fc).astype(F)


def main():
    for pname in ("noise/rings", "gradient/bars"):
        a, b = (x[..., :3] for x in h.pictures(pname))
        res = ns.grad_outputs(a, b, soft_list=(0.3,), at=(300,))
        direct, plain, w = res[0.3]
        w3 = w[..., None]
        wx, wy = ns.grad(w3)
        # forward differences: grad(w A) = w grad A + A(i+1) grad w, so the (A - B) factor is read one cell ahead
        dab = a - b
        dx, dy = np.roll(dab, -1, 1) * wx, np.roll(dab, -1, 0) * wy
        rhs = -(dx - np.roll(dx, 1, 1) + dy - np.roll(dy, 1, 0))
        print(pname, "(mean abs difference to the direct rebuild; the plain mix is %.3f away)" % float(np.abs(plain - direct).mean()))
        mean_fix = (direct - plain).mean((0, 1))
        for scale in (1, 2, 4, 8):
            c = solve_at(rhs, scale)
            out = plain + c - c.mean((0, 1)) + mean_fix
            print("   correction solved at 1/%d size: mean abs %.4f  max abs %.3f" % (scale, float(np.abs(out - direct).mean()), float(np.abs(out - direct).max())))


if __name__ == "__main__":
    main()
