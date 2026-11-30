"""
particles_splat_mirror.py -- NumPy mirror of the f_particles scatter (package/code/f_particles_points.jxs, spike T2.2): each particle
at position (x, y) in [0, 1) deposits its weight into an r x r capture with bilinear (tent) weights from the UNsnapped position:
pixel k gets 1 - |k + 0.5 - x r| in each axis (the fragment program, as in tests/modules/caustic/scatter_mirror.py ref_scatter).
Pixels outside the frame are dropped (a particle within half a pixel of the border loses a share; there is no wrap in the draw).
Returns the capture in framebuffer coordinates, row = y pixel; the matrix the bench reads back may be flipped vertically (the
orientation probe in the bench decides, as f_caustic's out_flip did). Written 2026-11-29 (Claude, offline).
"""
import numpy as np

F32 = np.float32


def splat(px, py, r, weight=1.0):
    px = np.asarray(px, F32).ravel()
    py = np.asarray(py, F32).ravel()
    fx = (px.astype(np.float64) * r - 0.5)
    fy = (py.astype(np.float64) * r - 0.5)
    x0, y0 = np.floor(fx), np.floor(fy)
    tx, ty = fx - x0, fy - y0
    x0, y0 = x0.astype(np.int64), y0.astype(np.int64)
    img = np.zeros(r * r, np.float64)
    for ox, oy, wt in ((0, 0, (1 - tx) * (1 - ty)), (1, 0, tx * (1 - ty)), (0, 1, (1 - tx) * ty), (1, 1, tx * ty)):
        x, y = x0 + ox, y0 + oy
        ok = (x >= 0) & (x < r) & (y >= 0) & (y < r)
        img += np.bincount((y * r + x)[ok], weights=(wt * weight)[ok], minlength=r * r)
    return img.reshape(r, r).astype(F32)
