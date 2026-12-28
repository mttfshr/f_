"""meander cell adapter: tests/modules/meander/meander_mirror.py unmodified for the picture stage, the line drawing and the mask of f_meander.
Not the Max patch.

The mirror has no growth: in the module a script, package/javascript/f_meander.js, grows the line.  `Line` below is that script's model in
NumPy (the pushes and pulls all points at once, the adding and dropping one point at a time, as the script does).  pieces.py stands in for the
line mesh.  The frame is square, 720 high in the script's units.
"""
import numpy as np

import meander_mirror as m
import pieces

H, CAP, RING, WAIT = 720, 1800, 60, 10
PUSH, FULL, DRIFT, EASE, LAP = .25, 4, .1, .03, 1800


class Line:
    def __init__(self, spacing, seed, cx, cy):
        self.R, self.L, self.s = spacing, spacing / 3, seed & 0xffffffff or 1
        k = max(8, int(2 * np.pi * RING / self.L + .5))
        t = 2 * np.pi * np.arange(k) / k
        q = RING * (1 + .04 * np.array([self.rand() - .5 for _ in range(k)]))
        self.P, self.lit = np.stack([cx + q * np.cos(t), cy + q * np.sin(t)], 1).astype(np.float32), 1.

    def rand(self):
        self.s = (self.s * 1664525 + 1013904223) & 0xffffffff
        return self.s / 4294967296

    def forces(self, stiff, drift):
        P, R, L, n = self.P.astype(float), self.R, self.L, len(self.P)
        side = int(np.ceil(H / R))
        cell = np.clip((P / R).astype(int), 0, side - 1)
        key = cell[:, 1] * side + cell[:, 0]
        order = np.argsort(key, kind="stable")
        ks = key[order]
        at = key[:, None] + np.array([dy * side + dx for dy in (-1, 0, 1) for dx in (-1, 0, 1)])
        ok = np.stack([(cell[:, 0] + dx >= 0) & (cell[:, 0] + dx < side) for dy in (-1, 0, 1) for dx in (-1, 0, 1)], 1)
        lo, hi = np.searchsorted(ks, at.ravel()), np.searchsorted(ks, at.ravel(), "right")
        num = np.where(ok.ravel(), hi - lo, 0)
        i = np.repeat(np.repeat(np.arange(n), 9), num)
        j = order[np.repeat(lo, num) + np.arange(len(i)) - np.repeat(np.cumsum(num) - num, num)]
        d = P[i] - P[j]
        d2 = (d * d).sum(1)
        keep = (d2 < R * R) & (d2 >= 1e-12) & (j != i) & (j != (i - 1) % n) & (j != (i + 1) % n)
        i, d, dist = i[keep], d[keep], np.sqrt(d2[keep])
        w = 1 - dist / R
        F = np.stack([np.bincount(i, d[:, 0] / dist * w, n), np.bincount(i, d[:, 1] / dist * w, n)], 1)
        press = np.bincount(i, w, n)
        F *= (PUSH * L / (1 + .5 * press))[:, None]
        a, b = np.roll(P, 1, 0), np.roll(P, -1, 0)
        F += stiff * ((a + b) / 2 - P)
        for other in (a, b):
            e = other - P
            r = np.hypot(e[:, 0], e[:, 1])
            r[r == 0] = 1
            F += e * (.3 * (r - L) / r)[:, None]
        edge = R / 2
        F += .3 * np.maximum(edge - P, 0) - .3 * np.maximum(P - H + edge, 0)
        F += drift
        f = np.hypot(F[:, 0], F[:, 1])
        lim = .25 * L
        F *= np.where(f > lim, lim / np.maximum(f, 1e-9), 1)[:, None]
        return F, press

    def step(self, grow, shrink, stiff, light, drift=(0, 0)):
        F, press = self.forces(stiff, drift)
        hard = self.R / 4
        self.P = np.clip(self.P + F.astype(np.float32), hard, H - hard).astype(np.float32)
        P, L, n = self.P, self.L, len(self.P)
        v = light(P)
        self.lit = float((v > .5).mean())
        e = np.roll(P, -1, 0).astype(float) - P
        d = np.hypot(e[:, 0], e[:, 1]).tolist()
        span = ((np.roll(P, -1, 0).astype(float) - np.roll(P, 1, 0)) ** 2).sum(1).tolist()
        pts, mid, vl, pr = P.tolist(), (P + e / 2).tolist(), v.tolist(), press.tolist()
        out, left, cut = [], n, False
        for i in range(n):
            x = vl[i]
            if not cut and left > 40 and self.rand() < shrink * max(0, 1 - 2 * x) and span[i] < 5 * L * L:
                cut = True
                left -= 1
                continue
            cut = False
            out.append(pts[i])
            r = grow * max(0, 1 - pr[i] / FULL) * max(0, 2 * x - 1)
            if len(out) + n - i < CAP and (d[i] > 2.2 * L or (d[i] > 1.6 * L and pr[i] < FULL and x > .5) or (d[i] > .7 * L and self.rand() < r)):
                out.append(mid[i])
        self.P = np.array(out, np.float32)


def lookup(field, level):
    """Brightness at points of the frame, blended between the grid's cells; level sets what counts as bright"""
    h, w = field.shape

    def at(P):
        x, y = np.clip(P[:, 0] * w / H - .5, 0, w - 1.001), np.clip(P[:, 1] * h / H - .5, 0, h - 1.001)
        i, j = x.astype(int), y.astype(int)
        a, b = x - i, y - j
        v = (field[j, i] * (1 - a) + field[j, i + 1] * a) * (1 - b) + (field[j + 1, i] * (1 - a) + field[j + 1, i + 1] * a) * b
        return np.clip(.5 + 2 * (v - level), 0, 1)
    return at


def patches(field):
    big = np.pad(field, 2, mode="edge")
    return sum(big[a:a + field.shape[0], b:b + field.shape[1]] for a in range(5) for b in range(5))


def centers(field):
    h, w = field.shape
    return ((np.arange(w) + .5) / w * H)[None, :] + 0 * field, ((np.arange(h) + .5) / h * H)[:, None] + 0 * field


def brightest(field):
    X, Y = centers(field)
    v = (patches(field) - .001 * np.hypot(X - H / 2, Y - H / 2) / H)[2:-2, 2:-2]
    j, i = np.unravel_index(v.argmax(), v.shape)
    at = (X[j + 2, i + 2], Y[j + 2, i + 2]) if v.max() > 0 else (H / 2, H / 2)
    return tuple(float(np.clip(c, 80, H - 80)) for c in at)


def drifting(line, field, level, was):
    """The velocity of a starved ring, toward the nearest lit area with room (px in 1/60 s)"""
    n = len(line.P)
    starved = np.clip((.2 - line.lit) / .1, 0, 1) * np.clip((160 - n) / 80, 0, 1)
    goal = np.zeros(2)
    lit = field > level
    if starved > 0 and lit.any():
        X, Y = centers(field)
        c = line.P.astype(float).mean(0)
        d2 = np.where(lit, (X - c[0]) ** 2 + (Y - c[1]) ** 2, np.inf)
        roomy = np.where(patches(field) / 25 > level, d2, np.inf)
        best = roomy if np.isfinite(roomy).any() else d2
        j, i = np.unravel_index(best.argmin(), best.shape)
        to = np.array([X[j, i], Y[j, i]]) - c
        far = np.hypot(*to)
        if far > 1:
            goal = to * starved * DRIFT * H / 60 * min(1, far / 40) / far
    return was + EASE * (goal - was)


def init(ctx):
    return {"line": None, "vel": np.zeros(2), "lap": 0.0, "waited": 0, "spacing": None}


def step(st, ctx):
    p = ctx.params
    picture = p["light"] == "input picture"
    st["lap"] = (st["lap"] + p["speed"] / LAP) % 1
    field = st["field"] = m.pic(ctx.src, H, H, src_pic=picture, lap=st["lap"])
    if st["line"] is None or st["spacing"] != p["spacing"] or ctx.event == "restart":
        st["spacing"], st["vel"] = p["spacing"], np.zeros(2)
        st["line"] = Line(p["spacing"], ctx.seed * 7919 + ctx.t + 1, *brightest(field))
    line, steps = st["line"], int(round(p["speed"]))
    if steps:
        st["vel"] = drifting(line, field, p["level"], st["vel"])
        light = lookup(field, p["level"])
        for _ in range(steps):
            line.step(p["grow"], ctx.fixed["shrink"], p["stiffness"], light, st["vel"] / steps)
    return st


def render(st, ctx):
    n, p, P = ctx.n, ctx.params, st["line"].P
    r = p["width"] / 2
    S = np.column_stack([P, np.roll(P, -1, 0), np.full((len(P), 2), r), np.ones((len(P), 2))])
    ink = m.line(pieces.capture(S, n, n, 2))
    show = p["show"]
    if show == "line":
        v = np.repeat(ink[..., None], 3, -1)
    elif show == "inside mask":
        v = np.repeat(m.inside(P, n, n)[..., None], 3, -1).astype(np.float32)
    else:
        field = st["field"]
        under = field[np.arange(n) * field.shape[0] // n][:, np.arange(n) * field.shape[1] // n]
        v = np.repeat((.35 * under)[..., None], 3, -1)
        v += ink[..., None] * (1 - v)
    return (np.clip(v, 0, 1) * 255 + .5).astype(np.uint8)


def info(st, ctx):
    return "%d points" % len(st["line"].P)
