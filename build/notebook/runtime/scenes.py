"""scenes.py -- drawn pictures for f_: input sources in the notebook cells, the thumbnails made from
those cells, and the stills in package/media/stills (build/export_stills.py).

Each scene is f(x, y, t) -> (r, g, b) arrays, y down in 0..1. x is in the same units as y: 0..1 for a
square, wider on both sides for a wide picture, so shapes keep their proportions. All drawn here.
"""
import numpy as np


def _fill(x, color):
    return np.repeat(np.array(color, np.float32)[None, None, :], x.shape[0], 0).repeat(x.shape[1], 1)


def _paint(img, mask, color):
    m = np.clip(mask, 0, 1)[..., None]
    return img * (1 - m) + np.asarray(color, np.float32) * m


def _edge(d, x):
    """Antialiased coverage of the region where d < 0."""
    return np.clip(0.5 - d * x.shape[0], 0, 1)


def _disc(x, y, cx, cy, r):
    return _edge(np.hypot(x - cx, y - cy) - r, x)


def _box(x, y, x0, y0, x1, y1):
    return _edge(np.maximum(np.maximum(x0 - x, x - x1), np.maximum(y0 - y, y - y1)), x)


def _sphere(img, x, y, cx, cy, r, color):
    nx, ny = (x - cx) / r, (y - cy) / r
    nz = np.sqrt(np.clip(1 - nx * nx - ny * ny, 0, 1))
    lit = np.clip(-0.5 * nx - 0.6 * ny + 0.62 * nz, 0, 1)
    shade = np.asarray(color, np.float32) * (0.18 + 0.9 * lit)[..., None] + 0.5 * (lit ** 14)[..., None]
    m = _disc(x, y, cx, cy, r)[..., None]
    return img * (1 - m) + shade * m


def _span(x):
    """Left and right edges of the picture (0 and 1 for a square)."""
    a = x.shape[1] / x.shape[0]
    return 0.5 - a / 2, 0.5 + a / 2


def sunset(x, y, t):
    img = np.stack([0.95 - 0.1 * y, 0.25 + 0.75 * y, 0.55 - 0.35 * y], -1)
    img = _paint(img, _disc(x, y, 0.62, 0.4, 0.2), (1.0, 0.93, 0.5))
    far = 0.66 - 0.2 * np.abs(((x * 2.3 + 0.2) % 1) - 0.5)
    img = _paint(img, _edge(far - y, x), (0.35, 0.1, 0.38))
    near = 0.82 - 0.34 * np.clip(0.4 - np.abs(x - 0.25), 0, 1)
    img = _paint(img, _edge(near - y, x), (0.06, 0.03, 0.12))
    water = _edge(0.84 - y, x) * (np.sin(y * 170 + 3 * np.sin(x * 9)) > 0.2) * (np.abs(x - 0.62) < 0.22)
    return _paint(img, water, (1.0, 0.6, 0.25))


def city(x, y, t):
    img = np.stack([0.02 + 0.1 * y, 0.04 + 0.12 * y, 0.16 + 0.22 * y], -1)
    img = _paint(img, _disc(x, y, 0.8, 0.16, 0.08), (0.95, 0.95, 0.85))
    rng = np.random.RandomState(3)
    x0 = float(np.floor(x.min() * 10) / 10)
    while x0 < x.max():
        w, top = 0.1 + 0.09 * rng.rand(), 0.25 + 0.45 * rng.rand()
        body = _box(x, y, x0, top, x0 + w - 0.012, 1.1)
        img = _paint(img, body, (0.03, 0.03, 0.07))
        col, row = np.floor((x - x0) / 0.033), np.floor((y - top) / 0.05)
        pane = (((x - x0) / 0.033) % 1 > 0.35) & (((y - top) / 0.05) % 1 > 0.45)
        on = np.sin(col * 12.9 + row * 78.2 + x0 * 37.7) > 0.1
        hue = np.where((np.sin(col * 3.1 + x0 * 11) > 0.55)[..., None], (0.3, 0.9, 1.0), (1.0, 0.75, 0.25))
        m = (body * (pane & on))[..., None]
        img = img * (1 - m) + hue * m
        x0 += w
    return img


def blocks(x, y, t):
    img = _fill(x, (0.93, 0.9, 0.82))
    for rect, c in [((0, 0, 0.36, 0.55), (0.85, 0.13, 0.1)), ((0.36, 0.0, 0.72, 0.22), (0.1, 0.25, 0.7)),
                    ((0.72, 0.4, 1, 0.74), (0.98, 0.8, 0.1)), ((0.0, 0.55, 0.22, 1), (0.1, 0.25, 0.7)),
                    ((0.22, 0.78, 0.6, 1), (0.98, 0.8, 0.1)), ((0.6, 0.74, 1, 1), (0.05, 0.05, 0.06))]:
        x0, y0, x1, y1 = rect
        img = _paint(img, _box(x, y, -9 if x0 == 0 else x0, y0, 10 if x1 == 1 else x1, y1), c)
    for a in (0.36, 0.72):
        img = _paint(img, _box(x, y, a - 0.015, 0, a + 0.015, 1), (0.05, 0.05, 0.06))
    for b in (0.22, 0.55, 0.78):
        img = _paint(img, _box(x, y, -9, b - 0.015, 10, b + 0.015), (0.05, 0.05, 0.06))
    return img


def fruit(x, y, t):
    img = np.stack([0.08 + 0.05 * y, 0.1 + 0.1 * y, 0.22 + 0.2 * y], -1)
    img = _paint(img, _edge(0.68 - y, x), (0.45, 0.28, 0.16))
    img = _sphere(img, x, y, 0.3, 0.55, 0.23, (0.9, 0.12, 0.1))
    img = _sphere(img, x, y, 0.7, 0.5, 0.26, (1.0, 0.6, 0.05))
    img = _sphere(img, x, y, 0.52, 0.76, 0.17, (0.45, 0.8, 0.15))
    return _sphere(img, x, y, 0.56, 0.24, 0.12, (0.6, 0.2, 0.75))


def petals(x, y, t):
    img = np.stack([0.02 + 0.05 * x, 0.25 + 0.25 * y, 0.35 + 0.3 * x], -1)
    for cx, cy, r, c in [(0.34, 0.36, 0.33, (1.0, 0.98, 0.92)), (0.76, 0.7, 0.27, (1.0, 0.45, 0.65)),
                         (0.78, 0.18, 0.17, (1.0, 0.85, 0.1)), (0.18, 0.84, 0.19, (1.0, 0.55, 0.1))]:
        d, a = np.hypot(x - cx, y - cy), np.arctan2(y - cy, x - cx)
        img = _paint(img, _edge(d - r * (0.55 + 0.45 * np.abs(np.cos(a * 5))), x), c)
        img = _paint(img, _disc(x, y, cx, cy, r * 0.27), (0.45, 0.2, 0.05))
    return img


def letter(x, y, t):
    img = _fill(x, (0.97, 0.86, 0.2))
    ink = (0.07, 0.07, 0.12)
    ring = np.abs(np.hypot(x - 0.46, y - 0.3) - 0.14) - 0.075
    img = _paint(img, _edge(ring, x) * (y < 0.3), ink)
    img = _paint(img, _box(x, y, 0.245, 0.29, 0.395, 0.86), ink)
    img = _paint(img, _box(x, y, 0.15, 0.42, 0.56, 0.53), ink)
    img = _paint(img, _box(x, y, 0.52, 0.76, 0.9, 0.86), (0.9, 0.15, 0.25))
    return _paint(img, _disc(x, y, 0.76, 0.4, 0.13), (0.1, 0.45, 0.85))


def stripes(x, y, t):
    cols = np.array([(0.12, 0.1, 0.25), (0.9, 0.3, 0.2), (0.97, 0.62, 0.15), (0.98, 0.9, 0.7),
                     (0.1, 0.6, 0.6)], np.float32)
    k = np.floor((x + 0.7 * y + 0.06 * np.sin(y * 9)) * 9).astype(int) % len(cols)
    return cols[k]


def peaks(x, y, t):
    img = np.stack([0.75 - 0.35 * y, 0.92 - 0.2 * y, 1.0 - 0.1 * y], -1)
    img = _paint(img, _disc(x, y, 0.22, 0.2, 0.1), (1.0, 1.0, 0.95))
    for base, amp, f, ph, c in [(0.55, 0.3, 1.7, 0.1, (0.45, 0.62, 0.78)), (0.7, 0.26, 2.4, 0.55, (0.2, 0.42, 0.55)),
                                (0.84, 0.2, 3.1, 0.9, (0.07, 0.22, 0.3))]:
        top = base - amp * (0.5 - np.abs(((x * f + ph) % 1) - 0.5))
        img = _paint(img, _edge(top - y, x), c)
        if base < 0.6:
            img = _paint(img, _edge(top - y, x) * _edge(y - top - 0.06, x) * (top < 0.45), (1, 1, 1))
    return img


def tiles(x, y, t):
    k = 6.0
    wx, wy = x * k + 0.12 * np.sin(y * 11), y * k + 0.12 * np.sin(x * 13)
    cell = (np.floor(wx) + np.floor(wy)) % 2
    img = np.where((cell > 0)[..., None], (0.05, 0.55, 0.68), (0.35, 0.82, 0.85)).astype(np.float32)
    grout = (np.abs(wx - np.round(wx)) < 0.06) | (np.abs(wy - np.round(wy)) < 0.06)
    img = _paint(img, grout, (0.93, 0.97, 0.95))
    return _paint(img, _disc(x, y, 0.62, 0.4, 0.17), (0.95, 0.35, 0.25))


def leaves(x, y, t):
    img = _fill(x, (0.03, 0.12, 0.05))
    rng = np.random.RandomState(11)
    lo, hi = _span(x)
    for _ in range(int(round(46 * (hi - lo)))):
        cx, cy, a = lo + (hi - lo) * rng.rand(), rng.rand(), rng.rand() * np.pi
        u = (x - cx) * np.cos(a) + (y - cy) * np.sin(a)
        v = -(x - cx) * np.sin(a) + (y - cy) * np.cos(a)
        m = _edge((np.hypot(u / 2.6, v) - 0.055), x)
        c = np.array((0.15 + 0.5 * rng.rand(), 0.4 + 0.5 * rng.rand(), 0.08), np.float32)
        img = _paint(img, m, c)
        img = _paint(img, m * _edge(np.abs(v) - 0.004, x), c * 0.45)
    return img


def neon(x, y, t):
    img = _fill(x, (0.01, 0.0, 0.04))
    for d, c in [(np.abs(np.hypot(x - 0.34, y - 0.38) - 0.2), (1.0, 0.1, 0.6)),
                 (np.abs(np.maximum(np.abs(x - 0.66), np.abs(y - 0.64)) - 0.2), (0.1, 0.9, 1.0)),
                 (np.hypot(y - 0.88 + 0.5 * x, np.maximum(np.abs(x - 0.6) - 0.32, 0)), (0.8, 1.0, 0.2))]:
        img = img + np.asarray(c, np.float32) * (np.exp(-(d / 0.016) ** 2) + 0.35 * np.exp(-d / 0.05))[..., None]
    return np.clip(img, 0, 1)


def balls(x, y, t):
    img = np.stack([0.05 + 0.02 * y, 0.05 + 0.02 * x, 0.09 + 0.05 * y], -1)
    for px, py, vx, vy, r, c in [(0.1, 0.2, 7, 4, 0.11, (1.0, 0.25, 0.2)), (0.5, 0.7, -5, 6, 0.14, (0.2, 0.85, 1.0)),
                                 (0.8, 0.4, -6, -5, 0.09, (1.0, 0.85, 0.15)), (0.3, 0.85, 8, -3, 0.07, (0.5, 1.0, 0.3))]:
        cx = 1 - np.abs(1 - (px + vx * t / 1000.0) % 2)
        cy = 1 - np.abs(1 - (py + vy * t / 1000.0) % 2)
        img = _paint(img, _disc(x, y, cx, cy, r), c)
    return img


def stars(x, y, t):
    img = _fill(x, (0.02, 0.02, 0.07))
    rng = np.random.RandomState(5)
    lo, hi = _span(x)
    for i in range(int(round(14 * (hi - lo)))):
        cx, cy = lo + (hi - lo) * ((0.06 + 0.88 * rng.rand() + 0.001 * t) % 1), 0.06 + 0.88 * rng.rand()
        c = [(1.0, 0.9, 0.6), (0.6, 0.85, 1.0), (1.0, 0.5, 0.8)][i % 3]
        img = _paint(img, _disc(x, y, cx, cy, 0.014 + 0.022 * rng.rand()), c)
    return img


def planet(x, y, t):
    img = _fill(x, (0.04, 0.02, 0.1))
    ring = np.abs(np.hypot((x - 0.5) * 0.9 + (y - 0.5) * 0.35, ((y - 0.5) - (x - 0.5) * 0.35) * 3.2) - 0.42) - 0.05
    img = _paint(img, _edge(ring, x), (0.85, 0.7, 0.45))
    img = _sphere(img, x, y, 0.5, 0.5, 0.27, (0.2, 0.75, 0.65))
    return _paint(img, _edge(ring, x) * (y > 0.5 + (x - 0.5) * 0.35), (0.85, 0.7, 0.45))


def balloons(x, y, t):
    img = np.stack([1.0 - 0.1 * y, 0.85 - 0.1 * y, 0.8 - 0.2 * y], -1)
    for cx, cy, r, c in [(0.3, 0.3, 0.2, (0.9, 0.15, 0.2)), (0.7, 0.4, 0.24, (0.1, 0.35, 0.8)),
                         (0.42, 0.68, 0.16, (0.1, 0.6, 0.35))]:
        img = _paint(img, _box(x, y, cx - 0.004, cy, cx + 0.004, cy + 0.34), (0.2, 0.15, 0.15))
        img = _sphere(img, x, y, cx, cy, r, c)
    return img


SCENES = {f.__name__: f for f in
          (sunset, city, blocks, fruit, petals, letter, stripes, peaks, tiles, leaves, neon, balls, stars, planet, balloons)}
ANIMATED = ("balls", "stars")    # move with t; the rest are stills
