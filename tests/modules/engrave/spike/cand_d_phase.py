"""cand_d_phase.py -- candidate D: a global phase solve on a coarse grid (task T013).

Knoppel, Crane, Pinkall, Schroder, "Stripe Patterns on Surfaces", SIGGRAPH 2015, read 2026-12-07 (sections 3 and 4,
Alg. 3, 4, 6, 7), specialized to a flat square grid. One complex psi per node; across edge ij the phase should advance
by omega_ij = (nu / 2) e_ij . (X_i + s_ij X_j), with s_ij = sign(X_i . X_j) and psi_j conjugated when s_ij = -1 (the
line field's double cover). X is the line NORMAL and nu = 2 pi / pitch. On a square grid the cotan weights are 1 on
axis edges and 0 on diagonals.

Two solvers: `solve_exact` (smallest eigenvector, scipy; the paper's answer) and `solve_relax` (local Jacobi sweeps
with per-node normalization, a stand-in for a ping-pong shader; this is NOT from the paper).

Differences from the paper: the frequency-adjusted corner angles of sec. 4.3 are used with bilinear interpolation on
square cells; the nonlinear interpolant for zeros and the subdivision for branch cells are left out (both are counted).

Run:  uv run --no-project --with numpy --with scipy --with pillow python3 cand_d_phase.py   (from this folder)
"""
import time
from pathlib import Path

import numpy as np
import scipy.sparse as sp
from scipy.sparse.linalg import eigsh, splu

import fields as f
import metrics as mt

N, P, T = 512, 0.03, 0.5
SHIFT = (0.002, 0.0013)  # frame heights, about one texel


def grid_axis(name, g, shift=(0.0, 0.0)):
    """Unit line normal (g, g, 2) at g x g nodes spanning the frame, decoded from the N px tensor."""
    along = f.decode(f.tensor(name, N, shift))[0]
    i = np.clip((np.linspace(0, 1, g) * N).astype(int), 0, N - 1)
    a = along[np.ix_(i, i)] + np.pi / 2
    return np.stack([np.cos(a), np.sin(a)], axis=-1)


def link(X, a, b, e):
    """(s, omega) from nodes X[a] to X[b] separated by e = (dx, dy) in frame heights."""
    xa, xb = X[a], X[b]
    s = np.where((xa * xb).sum(-1) >= 0, 1.0, -1.0)
    m = xa + s[..., None] * xb
    return s, (np.pi / P) * (m[..., 0] * e[0] + m[..., 1] * e[1])


def edges(X):
    """[(i, j, s, omega)] over the axis edges, node indices flattened."""
    g = X.shape[0]
    h = 1.0 / (g - 1)
    idx = np.arange(g * g).reshape(g, g)
    out = []
    for a, b, e in (((slice(None), slice(0, -1)), (slice(None), slice(1, None)), (h, 0.0)),
                    ((slice(0, -1), slice(None)), (slice(1, None), slice(None)), (0.0, h))):
        s, w = link(X, a, b, e)
        out.append((idx[a].ravel(), idx[b].ravel(), s.ravel(), w.ravel()))
    return [np.concatenate(v) for v in zip(*out)]


def matrix(X):
    """Real 2N x 2N energy matrix: sum over edges of |psi_j - M psi_i|^2, M a rotation, conjugating when s = -1."""
    i, j, s, w = edges(X)
    c, n = np.cos(w), np.sin(w)
    # s=+1: M = R(w). s=-1: M = R(-w) diag(1, -1).
    M = np.empty((len(i), 2, 2))
    M[:, 0, 0], M[:, 0, 1] = c, np.where(s > 0, -n, -n)
    M[:, 1, 0], M[:, 1, 1] = np.where(s > 0, n, -n), np.where(s > 0, c, -c)
    rows, cols, vals = [], [], []
    for p in range(2):
        rows += [2 * i + p, 2 * j + p]
        cols += [2 * i + p, 2 * j + p]
        vals += [np.ones(len(i))] * 2
        for q in range(2):
            rows += [2 * j + p, 2 * i + q]
            cols += [2 * i + q, 2 * j + p]
            vals += [-M[:, p, q]] * 2
    size = 2 * X.shape[0] ** 2
    return sp.csc_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols))), (size, size))


def _complex(x, g):
    return (x[0::2] + 1j * x[1::2]).reshape(g, g)


def solve_exact(X):
    g = X.shape[0]
    v0 = np.random.default_rng(1).uniform(-1, 1, 2 * g * g)
    _, v = eigsh(matrix(X), k=1, sigma=-1e-4, which="LM", v0=v0)
    return _complex(v[:, 0], g)


def solve_warm(X, psi0, steps=3):
    """Inverse iteration from a previous solution (the paper's Alg. 6, seeded)."""
    g = X.shape[0]
    A = matrix(X)
    lu = splu(A + 1e-4 * sp.identity(A.shape[0], format="csc"))
    x = np.stack([psi0.real, psi0.imag], axis=-1).ravel()
    for _ in range(steps):
        x = lu.solve(x)
        x /= np.linalg.norm(x)
    return _complex(x, g)


def solve_relax(X, iters, psi0=None):
    g = X.shape[0]
    i, j, s, w = edges(X)
    rot = np.exp(1j * w)
    if psi0 is None:
        z = np.exp(2j * np.pi * np.random.default_rng(1).uniform(size=g * g))
    else:
        z = psi0.ravel() / np.maximum(np.abs(psi0.ravel()), 1e-12)
    flip = s < 0
    for _ in range(iters):
        to_j = np.where(flip, np.conj(rot * z[i]), rot * z[i])
        to_i = np.where(flip, np.conj(rot) * np.conj(z[j]), np.conj(rot) * z[j])
        tot = z * 1.0  # damping: keep one share of the old value
        for node, val in ((j, to_j), (i, to_i)):
            tot = tot + np.bincount(node, val.real, g * g) + 1j * np.bincount(node, val.imag, g * g)
        z = tot / np.maximum(np.abs(tot), 1e-12)
    return z.reshape(g, g)


def coordinate(X, psi):
    """(line coordinate s in frame heights at N x N pixels, stats)."""
    g = X.shape[0]
    h = 1.0 / (g - 1)
    lo, hi = slice(0, -1), slice(1, None)
    c0, c1, c2, c3 = (lo, lo), (lo, hi), (hi, lo), (hi, hi)

    def sigma(a, b, e):
        s, w = link(X, a, b, e)
        zb = np.where(s > 0, psi[b], np.conj(psi[b]))
        return s, w - np.angle(np.exp(1j * w) * psi[a] * np.conj(zb))

    s01, d01 = sigma(c0, c1, (h, 0.0))
    s02, d02 = sigma(c0, c2, (0.0, h))
    s13, d13 = sigma(c1, c3, (0.0, h))
    s23, d23 = sigma(c2, c3, (h, 0.0))
    a0 = np.angle(psi[c0])
    a1, a2 = a0 + d01, a0 + d02
    a3 = a1 + s01 * d13
    branch = s01 * s13 * s02 * s23 < 0
    zero = ~branch & (np.abs(a2 + s02 * d23 - a3) > 1.0)

    p = (np.arange(N) + 0.5) / N * (g - 1)
    k = np.clip(p.astype(int), 0, g - 2)
    t = p - k
    ky, kx = k[:, None], k[None, :]
    ty, tx = t[:, None], t[None, :]
    a = ((a0[ky, kx] * (1 - tx) + a1[ky, kx] * tx) * (1 - ty) + (a2[ky, kx] * (1 - tx) + a3[ky, kx] * tx) * ty)
    return a / (2 * np.pi) * P, {"branch": int(branch.sum()), "zero": int(zero.sum())}


def draw(X, psi, tone=T):
    s, stats = coordinate(X, psi)
    return mt.ideal_lines(s, tone, P, N), stats


def measure(name, img):
    along = f.decode(f.tensor(name, N))[0]
    ang, has = mt.angle_error(img, along, P)
    mean, cv, _ = mt.spacing(img, along, P)
    return {"area": mt.area_error(img, T, P), "angle": ang, "has": has, "space": mean, "cv": cv,
            "gap95": mt.continuity(img, along, P)[1]}


def main():
    from PIL import Image
    out = Path(__file__).parent / "out"
    out.mkdir(exist_ok=True)
    head = "field       grid solver   area  angle   has  space    cv gap95 branch zero stab_cold stab_warm     s"
    print(head)

    def row(name, g, solver, img, stats, cold, warm, secs):
        m = measure(name, img)
        print(f"{name:10s} {g:5d} {solver:7s} {m['area']:5.3f} {m['angle']:6.1f} {m['has']:5.2f} {m['space']:6.2f} "
              f"{m['cv']:5.2f} {m['gap95']:5.2f} {stats['branch']:6d} {stats['zero']:4d} {cold:>9s} {warm:>9s} "
              f"{secs:5.2f}", flush=True)

    sheet = []
    for name in f.NAMES:
        tiles = []
        for g in (33, 65, 129):
            X, Xm = grid_axis(name, g), grid_axis(name, g, SHIFT)
            t0 = time.time()
            psi = solve_exact(X)
            secs = time.time() - t0
            img, stats = draw(X, psi)
            cold = mt.stability(img, draw(Xm, solve_exact(Xm))[0], T)
            warm = mt.stability(img, draw(Xm, solve_warm(Xm, psi))[0], T)
            row(name, g, "exact", img, stats, f"{cold:.3f}", f"{warm:.3f}", secs)
            if g == 65:
                tiles.append(img)
        X, Xm = grid_axis(name, 65), grid_axis(name, 65, SHIFT)
        psi, done = None, 0
        for iters in (50, 200, 2000):
            t0 = time.time()
            psi = solve_relax(X, iters - done, psi)
            done = iters
            img, stats = draw(X, psi)
            warm = mt.stability(img, draw(Xm, solve_relax(Xm, 20, psi))[0], T)
            row(name, 65, f"rx{iters}", img, stats, "-", f"{warm:.3f}", time.time() - t0)
            tiles.append(img)
        sheet.append(np.concatenate([np.pad(t, 4, constant_values=0.5) for t in tiles], axis=1))
    Image.fromarray((255 * (1 - np.concatenate(sheet, axis=0))).astype(np.uint8)).resize(
        (4 * 390, len(f.NAMES) * 390), Image.LANCZOS).save(out / "d_phase.png")
    print("sheet:", out / "d_phase.png")


if __name__ == "__main__":
    main()
