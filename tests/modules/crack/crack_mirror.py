"""
crack_mirror.py -- NumPy mirror of f_crack's picture stages (.specify/f_crack/plan.md): the mesh as the GPU draws it (nearest triangle on top),
the line codebox that reads the capture, and the wetness codebox.  exact() is the answer the line picture is judged against.
"""
import numpy as np

from gpu_sim import F32, grid

H = 720                             # the script's frame height; W = 720 x aspect
VERTS, BAND_HALF, BAND_SOFT = 84, .1, .04


def capture(V, C, w, h):
    """The depth-tested mesh, flat colors, no antialiasing, all zero where nothing is drawn.  V: corners x 3 (-1..1, y up), C: corners x 4."""
    out, depth = np.zeros((h, w, 4), F32), np.zeros((h, w))
    T = V.reshape(-1, 3, 3).astype(float)
    X, Y, Z = (T[:, :, 0] + 1) / 2 * w, (1 - T[:, :, 1]) / 2 * h, T[:, :, 2]
    area = (X[:, 1] - X[:, 0]) * (Y[:, 2] - Y[:, 0]) - (X[:, 2] - X[:, 0]) * (Y[:, 1] - Y[:, 0])
    for t in np.flatnonzero(np.abs(area) > 1e-9):
        x, y, z = X[t], Y[t], Z[t]
        x0, x1 = max(0, int(np.ceil(x.min() - .5))), min(w, int(np.floor(x.max() - .5)) + 1)
        y0, y1 = max(0, int(np.ceil(y.min() - .5))), min(h, int(np.floor(y.max() - .5)) + 1)
        if x0 >= x1 or y0 >= y1: continue
        px, py = np.arange(x0, x1) + .5, np.arange(y0, y1)[:, None] + .5
        a = ((x[1] - px) * (y[2] - py) - (x[2] - px) * (y[1] - py)) / area[t]
        b = ((x[2] - px) * (y[0] - py) - (x[0] - px) * (y[2] - py)) / area[t]
        c = 1 - a - b
        d = a * z[0] + b * z[1] + c * z[2]
        on = (a >= -1e-9) & (b >= -1e-9) & (c >= -1e-9) & (d > depth[y0:y1, x0:x1])
        depth[y0:y1, x0:x1][on] = d[on]
        out[y0:y1, x0:x1][on] = C[t * 3]
    return out


def line(cap):
    """codebox_line: distance to the piece named by the pixel's color, as a soft-edged line with a radius at each end"""
    h, w = cap.shape[:2]
    nx, ny, _, _ = grid(h, w)
    s, fw, fh = F32(h / H), F32(w), F32(h)
    k = cap * F32(256)
    whole = np.floor(k)
    part = (k - whole) * F32(1.5) - F32(.25)
    ax, ay, bx, by = part[..., 0] * fw, part[..., 1] * fh, part[..., 2] * fw, part[..., 3] * fh
    ra, rb = whole[..., 0] / F32(8) * s, whole[..., 2] / F32(8) * s
    dx, dy, px, py = bx - ax, by - ay, nx * fw, ny * fh
    along = np.clip(((px - ax) * dx + (py - ay) * dy) / np.maximum(dx * dx + dy * dy, F32(1e-6)), 0, 1)
    d = np.hypot(px - ax - along * dx, py - ay - along * dy)
    bright = (whole[..., 1] + (whole[..., 3] - whole[..., 1]) * along) / F32(200)
    return np.where(k[..., 0] + k[..., 2] > 0, np.clip(F32(.5) - (d - (ra + (rb - ra) * along)), 0, 1) * bright, 0)


def exact(S, w, h):
    """The same picture from the list of pieces, every piece tried at every pixel near it"""
    out, s = np.zeros((h, w)), h / H
    for x0, y0, x1, y1, r0, r1, b0, b1 in S.astype(float) * [s, s, s, s, s, s, 1, 1]:
        r = max(r0, r1) + 1
        i0, i1 = max(0, int(min(x0, x1) - r)), min(w, int(max(x0, x1) + r) + 1)
        j0, j1 = max(0, int(min(y0, y1) - r)), min(h, int(max(y0, y1) + r) + 1)
        if i0 >= i1 or j0 >= j1: continue
        px, py, dx, dy = np.arange(i0, i1) + .5, np.arange(j0, j1)[:, None] + .5, x1 - x0, y1 - y0
        t = np.clip(((px - x0) * dx + (py - y0) * dy) / max(dx * dx + dy * dy, 1e-9), 0, 1)
        v = np.clip(.5 - (np.hypot(px - x0 - t * dx, py - y0 - t * dy) - (r0 + (r1 - r0) * t)), 0, 1) * (b0 + (b1 - b0) * t)
        out[j0:j1, i0:i1] = np.maximum(out[j0:j1, i0:i1], v)
    return out


def wetness(pic, nx, ny, level, heal=1, band_y=-1., soak=0):
    """codebox_wet at places nx, ny (0..1): over .5 exactly where the script wets the film.  pic: h x w brightness"""
    h, w = pic.shape
    fx, fy = np.clip(nx * w - .5, 0, w - 1.001), np.clip(ny * h - .5, 0, h - 1.001)
    i, j = fx.astype(int), fy.astype(int)
    a, b = fx - i, fy - j
    v = (pic[j, i] * (1 - a) + pic[j, i + 1] * a) * (1 - b) + (pic[j + 1, i] * (1 - a) + pic[j + 1, i + 1] * a) * b
    light = np.clip(.5 + 2 * (v - level), 0, 1) * heal
    band = np.clip(.5 + (BAND_HALF - np.abs(ny - band_y)) / BAND_SOFT, 0, 1) * (band_y > -.5)
    return np.maximum(np.maximum(light, band), soak)


PIC, TAPS, LUMA = 64, 8, np.array([.299, .587, .114])


def pic(im, own=1, lap=0., size=None):
    """codebox_pic: the picture (h x w x 4) or the two lights, as brightness on a 64 x 64 grid"""
    h, w = size or im.shape[:2]
    c = (np.arange(PIC) + .5) / PIC
    if own:
        at = lambda n: np.floor((c[:, None] + ((np.arange(TAPS) + .47) / TAPS - .5) / PIC) * n).astype(int).ravel()
        L = im[..., :3].astype(float) @ LUMA
        return L[np.ix_(at(h), at(w))].reshape(PIC, TAPS, PIC, TAPS).mean((1, 3))
    wide = H * w / h
    s, gx, gy = min(wide, H) / H, .258 * wide * np.cos(2 * np.pi * lap), .208 * H * np.sin(2 * np.pi * lap)
    x, y = np.meshgrid(c * wide, c * H)

    def soft(cx, cy, r):
        q = np.clip((r + 50 - np.hypot(x - cx, y - cy) / s) / 100, 0, 1)
        return q * q * (3 - 2 * q)
    return np.maximum(soft(wide / 2 + gx, H / 2 + gy, 190), soft(wide / 2 - gx, H / 2 - gy, 150))
