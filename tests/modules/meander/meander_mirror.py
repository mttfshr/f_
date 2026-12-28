"""
meander_mirror.py -- NumPy mirror of f_meander's picture stages (.specify/f_meander/plan.md): the two meshes the script writes, as the GPU
draws them, and the codeboxes that will read the captures (not written yet: Phase 2 mirrors these).

The line is drawn with f_lines.js, so its mesh and codebox are f_crack's (crack_mirror.py).  The mask is a fan of triangles added together;
a pixel is inside where its count is odd.
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "crack"))
from crack_mirror import VERTS, capture, exact, line  # noqa: E402,F401

H = 720


def load(dump):
    """The arrays run_script.js saved: points (n x 2), pieces (n x 8), line vertices and colors, mask vertices"""
    a, n, i = np.fromfile(dump["file"], np.float32), dump["n"], 0

    def take(count, shape):
        nonlocal i
        out = a[i:i + count].reshape(shape)
        i += count
        return out
    X, Y = take(n, n), take(n, n)
    return (np.stack([X, Y], 1), take(n * 8, (n, 8)), take(n * VERTS * 3, (-1, 3)), take(n * VERTS * 4, (-1, 4)), take(n * 9, (-1, 3)))


def count(V, w, h):
    """The additive mesh: how many triangles cover each pixel center.  Vertices snapped to 1/256 pixel; an edge shared by two triangles
    gives its pixels to exactly one of them (top-left rule)."""
    out = np.zeros((h, w), np.int32)
    T = V.reshape(-1, 3, 3).astype(np.float32)
    X = np.round((T[:, :, 0] + 1).astype(float) * w / 2 * 256).astype(np.int64)
    Y = np.round((1 - T[:, :, 1]).astype(float) * h / 2 * 256).astype(np.int64)
    for x, y in zip(X, Y):
        area = (x[1] - x[0]) * (y[2] - y[0]) - (y[1] - y[0]) * (x[2] - x[0])
        if area == 0:
            continue
        if area < 0:
            x, y = x[[0, 2, 1]], y[[0, 2, 1]]
        x0, x1 = max(0, x.min() // 256), min(w, x.max() // 256 + 1)
        y0, y1 = max(0, y.min() // 256), min(h, y.max() // 256 + 1)
        if x0 >= x1 or y0 >= y1:
            continue
        px, py = np.arange(x0, x1) * 256 + 128, (np.arange(y0, y1) * 256 + 128)[:, None]
        on = True
        for i, j in ((1, 2), (2, 0), (0, 1)):
            dx, dy = x[j] - x[i], y[j] - y[i]
            e = dx * (py - y[i]) - dy * (px - x[i])
            on = on & (e >= (0 if dy < 0 or (dy == 0 and dx > 0) else 1))
        out[y0:y1, x0:x1] += on
    return out


def mask(V, w, h):
    """The mask pix: mod(r + g, 2), with the script's color (1, 0, 0, 1) on every corner"""
    return count(V, w, h) % 2


def inside(P, w, h):
    """Exact even-odd test at pixel centers, from the points (script units), in double precision"""
    s = h / H
    x, y = P[:, 0].astype(float) * s, P[:, 1].astype(float) * s
    x1, y1 = np.roll(x, -1), np.roll(y, -1)
    out = np.zeros((h, w), np.int32)
    for ax, ay, bx, by in zip(x, y, x1, y1):
        if ay == by:
            continue
        r0, r1 = max(0, int(np.ceil(min(ay, by) - .5))), min(h, int(np.ceil(max(ay, by) - .5)))
        if r0 >= r1:
            continue
        cut = ax + (np.arange(r0, r1) + .5 - ay) / (by - ay) * (bx - ax)
        col = np.clip(np.ceil(cut - .5).astype(int), 0, w)          # pixels from here to the right are past this link
        for r, c in zip(range(r0, r1), col):
            out[r, c:] += 1
    return out % 2


def near(P, w, h, reach=1.):
    """1 where the center line is within `reach` pixels"""
    s, out = h / H, np.zeros((h, w), bool)
    a = P.astype(float) * s
    for (ax, ay), (bx, by) in zip(a, np.roll(a, -1, 0)):
        i0, i1 = max(0, int(min(ax, bx) - reach - 1)), min(w, int(max(ax, bx) + reach + 2))
        j0, j1 = max(0, int(min(ay, by) - reach - 1)), min(h, int(max(ay, by) + reach + 2))
        if i0 >= i1 or j0 >= j1:
            continue
        px, py, dx, dy = np.arange(i0, i1) + .5, np.arange(j0, j1)[:, None] + .5, bx - ax, by - ay
        t = np.clip(((px - ax) * dx + (py - ay) * dy) / max(dx * dx + dy * dy, 1e-9), 0, 1)
        out[j0:j1, i0:i1] |= np.hypot(px - ax - t * dx, py - ay - t * dy) <= reach
    return out
