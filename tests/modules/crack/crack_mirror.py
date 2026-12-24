"""
crack_mirror.py -- NumPy mirror of f_crack's picture stages (.specify/stable/f_crack/plan.md): the mesh as the GPU draws it (nearest triangle on top),
the line, flow and field codeboxes that read the captures, and the picture codebox.  exact() is the answer the line picture is judged against.
"""
import numpy as np

from gpu_sim import F32, grid

H = 720                             # the script's frame height; W = 720 x aspect
VERTS = 84


def capture(V, C, w, h, smooth=False):
    """The depth-tested mesh, flat colors, no antialiasing, all zero where nothing is drawn.  V: corners x 3 (-1..1, y up), C: corners x 4.
    smooth: colors blended between the corners, as with @smooth_shading 1"""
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
        out[y0:y1, x0:x1][on] = (a[..., None] * C[t * 3] + b[..., None] * C[t * 3 + 1] + c[..., None] * C[t * 3 + 2])[on] if smooth else C[t * 3]
    return out


def nearest(cap):
    """What both line codeboxes read from the capture: is a piece there, its direction in pixels, how far past its edge the pixel is, its brightness"""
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
    return k[..., 0] + k[..., 2] > 0, dx, dy, d - (ra + (rb - ra) * along), bright


def line(cap):
    """codebox_line: distance to the piece named by the pixel's color, as a soft-edged line with a radius at each end"""
    there, _, _, past, _ = nearest(cap)
    return np.where(there, np.clip(F32(.5) - past, 0, 1), 0)


def glow(past, reach, h):
    q = np.clip(1 - np.maximum(0, past) / max(reach * h / H, 1e-4), 0, 1)
    return q * q * (3 - 2 * q)


def flow(cap, reach=20., gain=1.):
    """codebox_flow: the field along the cracks, decoded (h x w x 2), and the flash"""
    h, w = cap.shape[:2]
    there, dx, dy, past, bright = nearest(cap)
    near, L = np.where(there, glow(past, reach, h), 0), np.maximum(np.hypot(dx, dy), 1e-4)
    v = np.stack([dx / L * min(w, h) / w, dy / L * min(w, h) / h], 2) * near[..., None] * gain
    return v / np.maximum(1, np.hypot(v[..., :1], v[..., 1:])), near * bright


def flow_error(S, w, h, reach, y, x, v, f):
    """How far flow() is, at pixels y, x, from the answer of the nearest piece, every piece tried.  Outside a bend two pieces are equally near,
    and radii are packed to 1/8 pixel, so any piece within 1/8 pixel of the nearest counts: the closest answer is taken, one piece for both."""
    s, all_ = h / H, []
    for x0, y0, x1, y1, r0, r1, b0, b1 in S.astype(float) * [s, s, s, s, s, s, 1, 1]:
        dx, dy = x1 - x0, y1 - y0
        L = max(np.hypot(dx, dy), 1e-4)
        t = np.clip(((x + .5 - x0) * dx + (y + .5 - y0) * dy) / L ** 2, 0, 1)
        past = np.hypot(x + .5 - x0 - t * dx, y + .5 - y0 - t * dy) - (r0 + (r1 - r0) * t)
        near = glow(past, reach, h)
        ev = np.hypot(dx / L * min(w, h) / w * near - v[:, 0], dy / L * min(w, h) / h * near - v[:, 1])
        all_.append((past, ev, np.abs((b0 + (b1 - b0) * t) * near - f)))
    past, ev, ef = np.moveaxis(np.array(all_), 1, 0)
    far = past > past.min(0) + .125
    k = np.argmin(np.maximum(ev, ef) + far * 1e9, 0), np.arange(len(x))
    return ev[k], ef[k]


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
        v = np.clip(.5 - (np.hypot(px - x0 - t * dx, py - y0 - t * dy) - (r0 + (r1 - r0) * t)), 0, 1)
        out[j0:j1, i0:i1] = np.maximum(out[j0:j1, i0:i1], v)
    return out


def field(cap, gain=1.):
    """codebox_field, decoded: h x w x 2, x right and y down, no longer than 1"""
    v = (cap[..., :2] - F32(.5)) * F32(24 * gain) * (cap[..., 3:] > .5)
    return v / np.maximum(1, np.hypot(v[..., :1], v[..., 1:]))


def opening(v, at, d):
    """Across and down: how much the field v spreads over d pixels each way from the pixels in the mask"""
    y, x = np.nonzero(at[d:-d, d:-d])
    y, x = y + d, x + d
    return v[y, x + d, 0] - v[y, x - d, 0], v[y + d, x, 1] - v[y - d, x, 1]


def looked(pic, nx, ny, level):
    """What the script reads from the picture at places nx, ny (0..1): over .5 heals.  pic: h x w brightness"""
    h, w = pic.shape
    fx, fy = np.clip(nx * w - .5, 0, w - 1.001), np.clip(ny * h - .5, 0, h - 1.001)
    i, j = fx.astype(int), fy.astype(int)
    a, b = fx - i, fy - j
    v = (pic[j, i] * (1 - a) + pic[j, i + 1] * a) * (1 - b) + (pic[j + 1, i] * (1 - a) + pic[j + 1, i + 1] * a) * b
    return np.clip(.5 + 2 * (v - level), 0, 1)


PIC, TAPS, LUMA = 64, 8, np.array([.299, .587, .114])


def pic(im):
    """codebox_pic: the picture (h x w x 4) as brightness on a 64 x 64 grid"""
    h, w = im.shape[:2]
    c = (np.arange(PIC) + .5) / PIC
    at = lambda n: np.floor((c[:, None] + ((np.arange(TAPS) + .47) / TAPS - .5) / PIC) * n).astype(int).ravel()
    L = im[..., :3].astype(float) @ LUMA
    return L[np.ix_(at(h), at(w))].reshape(PIC, TAPS, PIC, TAPS).mean((1, 3))
