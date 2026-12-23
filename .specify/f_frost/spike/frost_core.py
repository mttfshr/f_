"""Offline planning core for f_frost (2026-12-22, Claude). Method: C. Reiter's snow crystal model, read in the preprint
(spec.md Sources); melting, topping up, seeding and the drive are ours. Hex cells: odd rows sit half a cell to the right,
rows are sqrt(3)/2 of a cell apart, reads past the frame are clamped. Not the shipped mirror (tasks.md T004)."""
import numpy as np
from numba import njit, prange
from scipy.ndimage import gaussian_filter
R3 = np.sqrt(3) / 2


def grid(cells_down_screen, aspect):
    """cells_down_screen = frame height in cell widths. Returns columns, rows."""
    return int(round(cells_down_screen * aspect)), int(round(cells_down_screen / R3))


def centers(gw, gh):
    """cell centers in frame heights (x to the right, y down)"""
    j, i = np.mgrid[0:gh, 0:gw].astype(np.float32); return (i + .25 + .5 * (j % 2)) / (gh * R3), (j + .5) / gh


@njit(inline="always")
def six(a, j, i, gh, gw):
    o = j & 1; u = max(j - 1, 0); d = min(j + 1, gh - 1); l = max(i - 1, 0); r = min(i + 1, gw - 1); p = max(i - 1 + o, 0); q = min(i + o, gw - 1)
    return a[j, l], a[j, r], a[u, p], a[u, q], a[d, p], a[d, q]


@njit(parallel=True, cache=True)
def step(s, age, hot, rnd, beta, top, gamma, melt, seeds, alpha, out, free, dt):
    gh, gw = s.shape
    for j in prange(gh):                                              # vapor free to move: 0 on ice and beside it
        for i in range(gw):
            a, b, c, d, e, f = six(s, j, i, gh, gw); free[j, i] = -1. if max(s[j, i], a, b, c, d, e, f) >= 1 else s[j, i]
    for j in prange(gh):
        for i in range(gw):
            a, b, c, d, e, f = six(free, j, i, gh, gw); near = (max(a, 0.) + max(b, 0.) + max(c, 0.) + max(d, 0.) + max(e, 0.) + max(f, 0.)) / 6
            if free[j, i] < 0: n = s[j, i] + .5 * alpha * near + gamma
            else: n = s[j, i] + .5 * alpha * (near - s[j, i]) + top * (beta - s[j, i])
            if hot[j, i] and s[j, i] < 1: n = min(n, .99)                # no freezing in the warm (else single cells flash on the rim)
            if hot[j, i] and n > beta: n = n - melt if n - melt >= 1 else beta   # melted water leaves, or it refreezes in the next gap
            if not hot[j, i] and free[j, i] >= 0 and rnd[j, i] < seeds: n = 1.
            n = min(n, 1.6); age[j, i] = (age[j, i] + dt if s[j, i] >= 1 else 0.) if n >= 1 else 0.; out[j, i] = n


class Frost:
    def __init__(m, gw, gh, beta=.45, top=.02, gamma=0., melt=.06, seeds=2e-6, start=.0006, alpha=1., sps=60, seed=0):
        m.r = np.random.default_rng(seed); m.p = [np.float32(x) for x in (beta, top, gamma, melt)]; m.seeds = seeds; m.al = np.float32(alpha); m.dt = np.float32(1 / sps)
        m.s = np.full((gh, gw), beta, np.float32); m.age = np.zeros((gh, gw), np.float32); m.hot = np.zeros((gh, gw), bool); m.t = m.s.copy(); m.f = m.s.copy()
        if start: m.s[m.r.random((gh, gw)) < start] = 1
    def run(m, n):
        for _ in range(n):
            rnd = m.r.random(m.s.shape, np.float32) if m.seeds else np.ones_like(m.s)
            step(m.s, m.age, m.hot, rnd, m.p[0], m.p[1], m.p[2], m.p[3], np.float32(m.seeds), m.al, m.t, m.f, m.dt); m.s, m.t = m.t, m.s
        return m


class Drive:
    """The picture on a small copy (90 rows): two blurs side by side, then a lag. warm = narrow blur minus wide blur."""
    def __init__(d, lag_s=1.1, narrow=6 / 180, wide=25 / 180, rows=90): d.tau, d.n, d.w, d.h, d.d = lag_s, narrow, wide, rows, None
    def step(d, small, dt):
        x = gaussian_filter(small, d.n * d.h, mode="reflect") - gaussian_filter(small, np.hypot(d.n, d.w) * d.h, mode="reflect")
        d.d = x if d.d is None else d.d + (1 - np.exp(-dt / d.tau)) * (x - d.d); return d.d
    def at(d, gw, gh, aspect):
        from scipy.ndimage import map_coordinates
        cx, cy = centers(gw, gh); return map_coordinates(d.d, [cy * d.h - .5, cx * d.h - .5], order=1, mode="nearest")


def look(f, gw, gh, h, w, mode, y0=0, x0=0, oh=None, ow=None, H=1080):
    """Enlarge a per-cell field f. Pixels are read at H rows; returns the window oh x ow at y0, x0."""
    y, x = np.mgrid[y0:y0 + (oh or h), x0:x0 + (ow or w)].astype(np.float32); cy = (y + .5) / H * gh * R3; cx = (x + .5) / H * gh * R3   # in cell widths
    j0 = np.floor(cy / R3 - .5).astype(int); W = 0; V = 0; best = np.full(cy.shape, 9., np.float32); bv = 0 * best
    for dj in range(-1, 3):
        j = j0 + dj; off = .25 + .5 * (j & 1); i0 = np.floor(cx - off).astype(int)
        for di in range(-1, 3):
            i = i0 + di; d2 = (cx - (i + off)) ** 2 + (cy - (j + .5) * R3) ** 2; v = f[np.clip(j, 0, gh - 1), np.clip(i, 0, gw - 1)]
            if mode == "hex": m = d2 < best; bv = np.where(m, v, bv); best = np.minimum(best, d2)
            else: k = np.maximum(1 - d2 / 1.5, 0) ** 3; W = W + k; V = V + k * v
    return bv if mode == "hex" else V / W


def spots(t, aspect, rows=90, speed=.12, sig=26 / 180, amp=.9):
    """nothing patched: two slow warm spots (scratch/experiments/picture_materials/frost_drift.py), in frame heights"""
    y, x = (np.mgrid[0:rows, 0:int(round(rows * aspect))].astype(np.float32) + .5) / rows; p = 0
    for rx, ry, w, a in ((.36, 1 / 3, 1, 0), (.3, .305, -.7, 2)): p = p + amp * np.exp(-((x - aspect * (.5 + rx * np.cos(speed * w * t + a))) ** 2 + (y - .5 - ry * np.sin(speed * 1.3 * w * t + a)) ** 2) / (2 * sig ** 2))
    return p.astype(np.float32)


def sim(pic, secs, high=360, aspect=16 / 9, sps_per_180=60, lag=1.1, thr=.06, seeds=3.9, gamma=0., fps=30, every=None, melt=.06, beta=.45, start=.0006, seed=0):
    """pic(t) -> small picture, 90 rows. Yields (t, model, warm) once per video frame. seeds = per second per square frame height."""
    gw, gh = grid(high, aspect); sps = sps_per_180 * high / 180; per = int(round(sps / fps)); m = Frost(gw, gh, beta=beta, gamma=gamma, melt=melt, seeds=seeds / (sps * high * high / R3), start=start * (180 / high) ** 2, sps=sps, seed=seed); d = Drive(lag)
    for i in range(int(secs * fps)):
        d.step(pic(i / fps), 1 / fps); w = d.at(gw, gh, aspect); m.hot = w > thr; m.run(per); yield i / fps, m, w


def clip_frames():
    """the picture_materials clip, cut down to 90 rows by area average"""
    import os; sys_path = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../ideas"))
    import sys; sys.path.insert(0, sys_path); import picture_materials_spike as S
    return [np.asarray(p, np.float32).reshape(90, 2, 160, 2).mean((1, 3)) for p in S.clip("A")]
