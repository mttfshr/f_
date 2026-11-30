"""
particles_mirror.py -- float32 NumPy mirror of tests/records/codebox_particles_spike.gen (f_particles spike, T2.1).
Hand translation in the codebox's own order of operations; nothing parses the codebox. Written 2026-11-29 (Claude, offline).

step(state, vel, fw, fh, vscale): state (n, n, 4) float32, R, G = position in [0, 1) (periodic); vel (fh, fw, 4) float32,
R, G = velocity in texels of the velocity field per frame. Returns the new state, B = 0, A = 1.
"""
import numpy as np

F32 = np.float32


def _wrap(x, hi):
    """GenExpr wrap(x, 0, hi) on float32 integers: x - floor(x / hi) * hi."""
    return (x - np.floor(x / F32(hi)) * F32(hi)).astype(F32)


def step(state, vel, fw, fh, vscale=1.0):
    fw, fh, vscale = F32(fw), F32(fh), F32(vscale)
    px, py = state[..., 0].astype(F32), state[..., 1].astype(F32)
    fx = (px * fw - F32(0.5)).astype(F32)
    fy = (py * fh - F32(0.5)).astype(F32)
    x0, y0 = np.floor(fx).astype(F32), np.floor(fy).astype(F32)
    tx, ty = (fx - x0).astype(F32), (fy - y0).astype(F32)
    xa, xb = _wrap(x0, fw), _wrap(x0 + F32(1), fw)
    ya, yb = _wrap(y0, fh), _wrap(y0 + F32(1), fh)
    ia, ib, ja, jb = xa.astype(int), xb.astype(int), ya.astype(int), yb.astype(int)

    def blend(ch):
        v = vel[..., ch].astype(F32)
        row_a = (v[ja, ia] * (F32(1) - tx) + v[ja, ib] * tx).astype(F32)
        row_b = (v[jb, ia] * (F32(1) - tx) + v[jb, ib] * tx).astype(F32)
        return (row_a * (F32(1) - ty) + row_b * ty).astype(F32)

    vx, vy = blend(0), blend(1)
    npx = (px + vscale * vx / fw).astype(F32)
    npy = (py + vscale * vy / fh).astype(F32)
    npx = (npx - np.floor(npx)).astype(F32)
    npy = (npy - np.floor(npy)).astype(F32)
    out = np.zeros(state.shape, F32)
    out[..., 0], out[..., 1], out[..., 3] = npx, npy, 1
    return out
