"""pieces.py -- what the captures of f_lines.js and of f_crack's film hold, worked out by formula, all pieces at once.  For the cells branch and
crack: crack_mirror.capture() draws the same meshes one triangle at a time, too slowly for a page.

Lengths are pixels of a frame 720 high, y down, as the scripts write them.
"""
import numpy as np

H = 720


def _boxes(x0, y0, x1, y1, h, w):
    """Every pixel in each box, boxes cut to the frame: which box, column, row"""
    x0, y0 = np.clip(np.floor(x0), 0, w).astype(int), np.clip(np.floor(y0), 0, h).astype(int)
    nx, ny = np.clip(np.ceil(x1), 0, w).astype(int) - x0, np.clip(np.ceil(y1), 0, h).astype(int) - y0
    n = np.maximum(nx, 0) * np.maximum(ny, 0)
    who = np.repeat(np.arange(len(n)), n)
    k = np.arange(len(who)) - np.repeat(np.cumsum(n) - n, n)
    return who, x0[who] + k % np.maximum(nx, 1)[who], y0[who] + k // np.maximum(nx, 1)[who]


def _front(at, value, size):
    """For each pixel the entry with the smallest value: which entries win"""
    best = np.full(size, np.inf)
    np.minimum.at(best, at, value)
    return value == best[at]


def capture(S, h, w, pad):
    """The line mesh: at each pixel the packed color of the piece it is nearest to or deepest inside, zero where none is within pad.
    S: n x 8, x0 y0 x1 y1, a radius at each end, a brightness at each end"""
    out = np.zeros((h * w, 4), np.float32)
    if len(S):
        s = h / H
        S = np.asarray(S, float)
        x0, y0, x1, y1 = (S[:, :4] * s).T
        r0, r1 = np.clip(S[:, 4:6], 0, 31).T
        reach = (np.maximum(r0, r1) + pad) * s
        i, px, py = _boxes(np.minimum(x0, x1) - reach, np.minimum(y0, y1) - reach, np.maximum(x0, x1) + reach, np.maximum(y0, y1) + reach, h, w)
        dx, dy, u, v = (x1 - x0)[i], (y1 - y0)[i], px + .5 - x0[i], py + .5 - y0[i]
        t = np.clip((u * dx + v * dy) / np.maximum(dx * dx + dy * dy, 1e-9), 0, 1)
        past = np.hypot(u - t * dx, v - t * dy) - (r0[i] + (r1 - r0)[i] * t) * s
        near = past < pad * s
        i, k, past = i[near], (py * w + px)[near], past[near]
        win = _front(k, past, h * w)

        def pack(whole, part):
            return (np.round(whole) + (part + .25) / 1.5) / 256
        C = np.stack([pack(8 * r0, x0 / w), pack(200 * S[:, 6], y0 / h), pack(8 * r1, x1 / w), pack(200 * S[:, 7], y1 / h)], 1)
        out[k[win]] = C[i[win]]
    return out.reshape(h, w, 4)


def fill(P, Z, C, h, w):
    """Triangles blended between their corners, the one with the largest z in front.  P: n x 3 x 2 places, Z: n, C: n x 3 x c.  h x w x (c + 1),
    the last 1 where something is drawn"""
    out = np.zeros((h * w, C.shape[2] + 1), np.float32)
    X, Y = P[..., 0] * h / H, P[..., 1] * h / H
    area = (X[:, 1] - X[:, 0]) * (Y[:, 2] - Y[:, 0]) - (X[:, 2] - X[:, 0]) * (Y[:, 1] - Y[:, 0])
    ok = np.abs(area) > 1e-9
    X, Y, Z, C, area = X[ok], Y[ok], Z[ok], C[ok], area[ok]
    i, px, py = _boxes(X.min(1) - .5, Y.min(1) - .5, X.max(1) + .5, Y.max(1) + .5, h, w)
    x, y = X[i] - (px + .5)[:, None], Y[i] - (py + .5)[:, None]
    a = (x[:, 1] * y[:, 2] - x[:, 2] * y[:, 1]) / area[i]
    b = (x[:, 2] * y[:, 0] - x[:, 0] * y[:, 2]) / area[i]
    c = 1 - a - b
    on = (a >= -1e-9) & (b >= -1e-9) & (c >= -1e-9)
    i, k, a, b, c = i[on], (py * w + px)[on], a[on, None], b[on, None], c[on, None]
    win = _front(k, -Z[i], h * w)
    out[k[win], :-1] = (a * C[i, 0] + b * C[i, 1] + c * C[i, 2])[win]
    out[k[win], -1] = 1
    return out.reshape(h, w, -1)
