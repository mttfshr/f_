"""
rain_mirror.py -- NumPy mirror of f_rain's picture stages (.specify/stable/f_rain/plan.md): the mesh added up in the capture as the GPU does it, and the
codeboxes after it: film, water, half (three times), look and motion.  Pictures are h x w or h x w x channels, row 0 at the top.
"""
import numpy as np

T0, BUMP, TILE = .3, 128, 256
FINGER_EDGE, BEND, EDGE = .045, .13, .83


def _table():
    c = (np.arange(BUMP) + .5) / BUMP * 2 - 1
    k = np.maximum(0, 1 - c[None] ** 2 - c[:, None] ** 2)
    return np.stack([k * k, k * k, k], -1)


def linear(a, x, y, wrap=False):
    """a sampled at texture places x, y (0 to 1), linear, held at the borders or wrapped"""
    h, w = a.shape[:2]
    x, y = x * w - .5, y * h - .5
    i, j = np.floor(x).astype(int), np.floor(y).astype(int)
    u, v = x - i, y - j
    if a.ndim == 3: u, v = u[..., None], v[..., None]
    fx, fy = (lambda q: q % w, lambda q: q % h) if wrap else (lambda q: np.clip(q, 0, w - 1), lambda q: np.clip(q, 0, h - 1))
    return (a[fy(j), fx(i)] * (1 - u) + a[fy(j), fx(i + 1)] * u) * (1 - v) + (a[fy(j + 1), fx(i)] * (1 - u) + a[fy(j + 1), fx(i + 1)] * u) * v


def capture(V, T, C, w, h, table=None):
    """A mesh, every triangle added: color times the bump texture (or another table).  V corners x 3 (-1..1, y up), T x 2, C x 4.  h x w x as many as the table has (R G B A)"""
    out, table = None, _table() if table is None else table
    out = np.zeros((h, w, table.shape[-1]))
    X, Y = (V[:, 0].reshape(-1, 3).astype(float) + 1) / 2 * w, (1 - V[:, 1].reshape(-1, 3).astype(float)) / 2 * h
    T, color = T.reshape(-1, 3, 2).astype(float), C.reshape(-1, 3, 4)[..., :table.shape[-1]].astype(float)
    area = (X[:, 1] - X[:, 0]) * (Y[:, 2] - Y[:, 0]) - (X[:, 2] - X[:, 0]) * (Y[:, 1] - Y[:, 0])
    for t in np.flatnonzero(np.abs(area) > 1e-9):
        x, y = X[t], Y[t]
        if area[t] < 0: x, y = x[[0, 2, 1]], y[[0, 2, 1]]
        turn = [0, 1, 2] if area[t] > 0 else [0, 2, 1]
        tt, cc = T[t][turn], color[t][turn]
        x0, x1 = max(0, int(np.ceil(x.min() - .5))), min(w, int(np.floor(x.max() - .5)) + 1)
        y0, y1 = max(0, int(np.ceil(y.min() - .5))), min(h, int(np.floor(y.max() - .5)) + 1)
        if x0 >= x1 or y0 >= y1: continue
        px, py, on, b = np.arange(x0, x1) + .5, np.arange(y0, y1)[:, None] + .5, True, []
        for k in range(3):                          # a pixel on an edge two triangles share goes to one of them
            p, q = (k + 1) % 3, (k + 2) % 3
            ex, ey = x[q] - x[p], y[q] - y[p]
            e = ex * (py - y[p]) - ey * (px - x[p])
            on = on & ((e > 0) | ((e == 0) & (ey < 0 or (ey == 0 and ex > 0))))
            b.append(e / abs(area[t]))
        if not on.any(): continue
        u, v = (sum(b[k] * tt[k, c] for k in range(3))[on] for c in (0, 1))
        out[y0:y1, x0:x1][on] += sum(b[k][on][:, None] * cc[k] for k in range(3)) * linear(table, u, v)
    return out


def comet_table():
    """The texture of the second mesh: one minus the squared distance from the middle, in R G B A"""
    return np.repeat(_table()[..., 2:], 4, -1)


def comets(drops, h, w):
    """The second capture by formula, from the drops (n x 12, as f_rain.js keeps them): strength, and strength times the speed across and down"""
    x, y = places(h, w)
    s, sx, sy = np.zeros((3, h, w))
    for d in drops:
        v = np.hypot(d[2], d[3])
        if v < .03: continue
        W, ax, ay = 1.6 * np.cbrt(d[4]), d[2] / v, d[3] / v
        along, side = (x - d[0]) * ax + (y - d[1]) * ay, (y - d[1]) * ax - (x - d[0]) * ay
        k = np.where(along >= 0, 1 - (along ** 2 + side ** 2) / W ** 2, (1 - side ** 2 / W ** 2) * np.maximum(1 + along / (.3 * v), 0))
        k = np.where(np.abs(side) < W, np.maximum(k, 0), 0)
        s += k; sx += k * np.clip(d[2], -2, 2); sy += k * np.clip(d[3], -2, 2)
    return s, sx, sy


def landings(cap, on=1):
    """codebox_motion, second out"""
    a = np.minimum(cap[..., 3], 1) * on
    return np.stack([a, a, a, np.ones_like(a)], -1)


def motion(cap, gain=1.):
    """codebox_motion: the comets' mean speed, fading with their strength, as an f_vecfield"""
    h, w = cap.shape[:2]
    s = cap[..., 2]
    k = np.where(s > 1e-4, np.minimum(s, 1) * 4 * gain, 0)
    v = [(cap[..., c] / np.maximum(s, 1e-4) - .5) * k * min(w, h) / n for c, n in ((0, w), (1, h))]
    far = np.maximum(1, np.hypot(*v))
    return np.stack([v[0] / far * .5 + .5, v[1] / far * .5 + .5, np.full((h, w), .5), np.ones((h, w))], -1)


def places(h, w):
    """x, y of every pixel in frame heights"""
    y, x = np.mgrid[:h, :w] + .5
    return x / h, y / h


def film(before, cap, tile, dt, size=1., wipe=None, clear=False):
    """codebox_film: the larger of what was there and the new strokes, thinning unevenly; wiped under the finger.  wipe: x0 y0 x1 y1 radius"""
    h, w = before.shape
    x, y = places(h, w)
    f = np.zeros_like(before) if clear else before
    if wipe and wipe[4] > 0:
        x0, y0, x1, y1, r = wipe
        dx, dy = x1 - x0, y1 - y0
        t = np.clip(((x - x0) * dx + (y - y0) * dy) / (dx * dx + dy * dy + 1e-12), 0, 1)
        f = np.minimum(f, .02 * np.clip((np.hypot(x - x0 - t * dx, y - y0 - t * dy) - r) / FINGER_EDGE, 0, 1))
    f = np.maximum(f, cap[..., 2])
    return np.maximum(f * (1 - 1.2 * dt) - dt * .004 * size * (1 + .45 * linear(tile, x, y, True)), 0)


def water(cap, film_, tile):
    """codebox_water: the height, frame heights.  The outline is where the summed bumps pass a threshold, moved a little by the glass"""
    S, G = cap[..., 0], cap[..., 1]
    q = np.sqrt(T0) + .05 * linear(tile, *places(*S.shape), True)
    drops = np.clip((np.sqrt(S) - q) / (1 - q), 0, 1.3) * G / np.maximum(S, 1e-6)
    return np.maximum(np.where(S > .05, drops, 0), film_)


def half(a):
    """codebox_half: one linear sample at the middle of each new pixel, so the mean of four where the size is even"""
    h, w = a.shape[0] // 2, a.shape[1] // 2
    y, x = np.mgrid[:h, :w] + .5
    return linear(a, x / w, y / h)


def pic(im):
    """codebox_pic: the picture (h x w x 4) as brightness on a grid 54 high"""
    h, w = im.shape[:2]
    gw = int(54 * w / h + .5)
    at = lambda cells, n: np.floor(((np.arange(cells) + .5)[:, None] / cells + ((np.arange(8) + .47) / 8 - .5) / cells) * n).astype(int).ravel()
    return (im[..., :3] @ [.299, .587, .114])[np.ix_(at(54, h), at(gw, w))].reshape(54, 8, gw, 8).mean((1, 3))


def _shift(a, dx, dy):
    h, w = a.shape
    return a[np.clip(np.arange(h) + dy, 0, h - 1)][:, np.clip(np.arange(w) + dx, 0, w - 1)]


def look(pic, z, lens=1., edge=.5):
    return look3(pic, z, lens, edge)[0]


def look3(pic, z, lens=1., edge=.5, mix=0.):
    """codebox_look: the picture through the water; the drops alone, over mix percent of the picture; the bend as an f_vecfield.  The slope moves the lookup, the more it squeezes the picture the smaller the copy it reads,
    and steep water is darker"""
    h, w = z.shape
    copies = [pic]
    for _ in range(3): copies.append(half(copies[-1]))
    gx, gy = (_shift(z, 1, 0) - _shift(z, -1, 0)) * h / 2, (_shift(z, 0, 1) - _shift(z, 0, -1)) * h / 2
    k = np.where(z > 0, 1.3 / (1 + .3 * np.hypot(gx, gy)), 0)
    ox, oy, F = gx * k, gy * k, BEND * lens
    squeeze = 1 + F * h * .5 * np.maximum(np.hypot(_shift(ox, 1, 0) - _shift(ox, -1, 0), _shift(oy, 1, 0) - _shift(oy, -1, 0)), np.hypot(_shift(ox, 0, 1) - _shift(ox, 0, -1), _shift(oy, 0, 1) - _shift(oy, 0, -1)))
    level = np.clip(np.log2(squeeze) - .7, 0, 2.999)
    x, y = places(h, w)
    x, y = (x + F * ox) * h / w, y + F * oy
    fold = lambda v: 1 - np.abs(1 - np.abs(v))      # past the border the picture runs back
    x, y = np.clip(fold(x), 0, 1), np.clip(fold(y), 0, 1)
    near = [linear(c, x, y) for c in copies]
    n = np.floor(level).astype(int)
    f = level - n
    pick = lambda m: np.take_along_axis(np.stack(near), m[None] if pic.ndim == 2 else np.broadcast_to(m[None, ..., None], (1,) + pic.shape), 0)[0]
    s = np.hypot(ox, oy)
    q = np.clip((s - .5) / 1.5, 0, 1)
    dim = (1 - .3 * np.clip((s - 1.2) / .8, 0, 1)) * (1 - edge * EDGE * q * q * (3 - 2 * q))
    a = np.clip(z * h / 1.5, 0, 1)
    if pic.ndim == 3: f, a, dim = f[..., None], a[..., None], np.stack([dim, dim, dim, np.ones_like(dim)], -1)      # alpha is not darkened
    dry, drops = pic * (1 - a), a * dim * (pick(n) * (1 - f) + pick(n + 1) * f)
    vx, vy = ox * h / w * BEND / .5, oy * BEND / .5
    far = np.maximum(1, np.hypot(vx, vy))
    return dry + drops, dry * mix / 100 + drops, np.stack([vx / far * .5 + .5, vy / far * .5 + .5, np.full((h, w), .5), np.ones((h, w))], -1)
