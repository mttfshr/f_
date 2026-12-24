"""crack cell adapter: tests/modules/crack/crack_mirror.py unmodified for the four outlets of f_crack.  Not the Max patch.

The mirror has no film: in the module a script, package/javascript/f_crack.js, dries, breaks and heals it.  `make_net`, `Film`, `trace` and
`tear` below are that script's model in NumPy, all links at once; on the same net it breaks the same links.  pieces.py stands in for the two
meshes.  Lengths are pixels of a frame 720 high, y down; the frame is square.
"""
import numpy as np

import crack_mirror as m
import pieces

H = 720
PASSES, BREAKS, STRENGTH, DRYING = 10, 8, .08, 2.5
HIT_TIME, HIT_R, HIT_PUSH = .25, 90, 20
K = 1                                   # sixtieths of a second a drawn frame


# -- the net --
def scatter(W, h, rng):
    """Random points over the frame and a margin, pushed apart to spacing h"""
    w, t = W + 4 * h, H + 4 * h
    n = int(2 * w * t / (np.sqrt(3) * h * h) + .5)
    P = rng.random((n, 2)) * [w, t]
    for _ in range(14):
        P = P[np.argsort(P[:, 1])]
        last = np.searchsorted(P[:, 1], P[:, 1] + h)
        c = last - np.arange(n) - 1
        i = np.repeat(np.arange(n), c)
        j = i + 1 + np.arange(len(i)) - np.repeat(np.cumsum(c) - c, c)
        d = P[j] - P[i]
        L = np.hypot(d[:, 0], d[:, 1]) + 1e-9
        q = np.where(L < h, .25 * (h - L) / L, 0)[:, None] * d
        for a in (0, 1):
            P[:, a] += np.bincount(j, q[:, a], n) - np.bincount(i, q[:, a], n)
        P = np.clip(P, 0, [w, t])
    return P - 2 * h


def triangles(P):
    """Delaunay triangles by sweeping left to right; a triangle is finished once the sweep has passed its circle"""
    n = len(P)
    X, Y = P[:, 0].tolist() + [-1e5, 640., 1e5], P[:, 1].tolist() + [-1e5, 2e5, -1e5]

    def circle(a, b, c):
        ax, ay = X[a], Y[a]
        bx, by, cx, cy = X[b] - ax, Y[b] - ay, X[c] - ax, Y[c] - ay
        d, B, C = 2 * (bx * cy - by * cx), bx * bx + by * by, cx * cx + cy * cy
        ux, uy = (cy * B - by * C) / d, (bx * C - cx * B) / d
        return a, b, c, ax + ux, ay + uy, ux * ux + uy * uy
    done, front = [], [circle(n, n + 1, n + 2)]
    for i in np.argsort(P[:, 0], kind="stable").tolist():
        x, y, keep, rim = X[i], Y[i], [], {}
        for t in front:
            dx, dy = x - t[3], y - t[4]
            if dx > 0 and dx * dx > t[5]:
                done.append(t)
            elif dx * dx + dy * dy >= t[5]:
                keep.append(t)
            else:
                for u, v in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])):
                    q = (min(u, v), max(u, v))
                    rim[q] = None if q in rim else (u, v)
        front = keep + [circle(*e, i) for e in rim.values() if e]
    return np.array([t[:3] for t in done + front if max(t[:3]) < n])


def weibull(rng, n):
    return STRENGTH * (-np.log(1 - rng.random(n))) ** (1 / 12)


def make_net(W, h, rng):
    """The points, the links between them (A, B: a link's points; T0, T1: the triangles beside it, T1 -1 at the film's edge), the triangles"""
    P = scatter(W, h, rng)
    T = triangles(P)
    side = np.stack([np.hypot(*(P[T[:, a]] - P[T[:, b]]).T) for a, b in ((0, 1), (1, 2), (2, 0))])
    short = side.max(0) < 2.2 * h
    T, wide = T[short], T[~short]
    e = np.sort(np.stack([T, np.roll(T, -1, 1)], -1).reshape(-1, 2), 1)
    t = np.repeat(np.arange(len(T)), 3)
    key = e[:, 0] * len(P) + e[:, 1]
    order = np.argsort(key, kind="stable")
    key, e, t = key[order], e[order], t[order]
    first = np.flatnonzero(np.r_[True, key[1:] != key[:-1]])
    two = np.r_[key[1:] == key[:-1], False][first]
    return {"W": W, "h": h, "X0": P[:, 0], "Y0": P[:, 1], "A": e[first, 0], "B": e[first, 1], "T0": t[first],
            "T1": np.where(two, t[np.minimum(first + 1, len(t) - 1)], -1), "S": weibull(rng, len(first)), "T": T, "wide": wide}


class Film:
    def __init__(self, net, rng):
        self.__dict__.update(net)
        self.rng, n, k, nt = rng, len(self.X0), len(self.A), len(self.T)
        self.S = self.S.copy()
        self.X, self.Y, self.HX, self.HY = self.X0.copy(), self.Y0.copy(), self.X0.copy(), self.Y0.copy()
        self.VX, self.VY = np.zeros((2, n))
        self.L0 = np.hypot(self.X0[self.A] - self.X0[self.B], self.Y0[self.A] - self.Y0[self.B])
        self.R, self.alive = self.L0.copy(), np.ones(k, bool)
        self.MX, self.MY = (self.X0[self.A] + self.X0[self.B]) / 2, (self.Y0[self.A] + self.Y0[self.B]) / 2
        self.deg = np.bincount(self.A, minlength=n) + np.bincount(self.B, minlength=n)
        self.gone, self.first = np.zeros(nt + 1, int), np.zeros(nt + 1)      # the last is for T1 = -1 and stays 0
        self.born, self.ran = np.zeros(k), np.ones(k, int)
        self.now = self.dry = 0.
        self.soaked, self.hits = 0, []

    def open(self, e):
        """Break a link, noting when and which way the crack ran: from what was cracked already"""
        u, v = self.T0[e], self.T1[e]
        a, b = self.gone[u] > 0, v >= 0 and self.gone[v] > 0
        self.ran[e] = (-1 if a and self.first[u] < self.first[v] else 1) if a == b else 1 if a else -1
        self.born[e] = self.now
        if not a:
            self.first[u] = self.now
        if v >= 0 and not b:
            self.first[v] = self.now
        self.alive[e] = False
        self.deg[self.A[e]] -= 1
        self.deg[self.B[e]] -= 1
        self.gone[u] += 1
        if v >= 0:
            self.gone[v] += 1

    def mend(self, e):
        self.alive[e] = True
        np.add.at(self.deg, self.A[e], 1)
        np.add.at(self.deg, self.B[e], 1)
        np.subtract.at(self.gone, self.T0[e], 1)
        np.subtract.at(self.gone, self.T1[e][self.T1[e] >= 0], 1)
        self.S[e] = weibull(self.rng, len(e))

    def lengths(self):
        dx, dy = self.X[self.B] - self.X[self.A], self.Y[self.B] - self.Y[self.A]
        return dx, dy, np.hypot(dx, dy)

    def surface(self, k):
        """Under a hit the surface is pushed outward from the point and springs back"""
        self.HX, self.HY = self.X0.copy(), self.Y0.copy()
        for q in self.hits:
            push = HIT_PUSH * np.sin(np.pi * min(1, (q[2] + k / 120) / HIT_TIME))
            dx, dy = self.X0 - q[0], self.Y0 - q[1]
            f = push / HIT_R * np.exp(1 - (np.hypot(dx, dy) + 1e-6) / HIT_R)
            self.HX += f * dx
            self.HY += f * dy
            q[2] += k / 60
        self.hits = [q for q in self.hits if q[2] < HIT_TIME - 1e-6]

    def step(self, pic, k, shrink, bond, creep, run, level=.5):
        A, B, n = self.A, self.B, len(self.X)
        self.now += k / 60
        self.dry = min(1, self.dry + k / (60 * DRYING))
        goal, creep = 1 - shrink * self.dry, 1 if self.dry < 1 else 1 - (1 - creep) ** k
        lit = np.zeros(len(A), bool) if pic is None else m.looked(pic, self.MX / self.W, self.MY / H, level) > .5
        self.surface(k)
        wet = lit | (self.soaked > 0)
        self.soaked = max(self.soaked - 1, 0)
        if wet.any():                                           # wet: the crack closes and the pull goes
            back = np.flatnonzero(wet & ~self.alive)
            if len(back):
                self.mend(back)
            self.R[wet] = self.lengths()[2][wet]
        self.R += creep * (self.L0 * goal - self.R)
        on = np.flatnonzero(self.alive)
        a, b, R = A[on], B[on], self.R[on]
        ab = np.concatenate([a, b])
        d = 1 / (.75 * np.maximum(self.deg + bond, 1))
        for _ in range(PASSES):
            dx, dy = self.X[b] - self.X[a], self.Y[b] - self.Y[a]
            L = np.sqrt(dx * dx + dy * dy) + 1e-9
            q = (L - R) / L
            dx *= q
            dy *= q
            fx = bond * (self.HX - self.X) + np.bincount(ab, np.concatenate([dx, -dx]), n)
            fy = bond * (self.HY - self.Y) + np.bincount(ab, np.concatenate([dy, -dy]), n)
            self.VX = .85 * self.VX + d * fx
            self.VY = .85 * self.VY + d * fy
            self.X = self.X + self.VX
            self.Y = self.Y + self.VY
        pull = self.lengths()[2] / self.R - 1
        tip = (self.gone[self.T0] == 1) | (self.gone[self.T1] == 1)     # beside one break a link is weaker: this is what makes cracks run
        s = self.S * np.where(tip, run, 1)
        over = np.flatnonzero(self.alive & (pull > s) & (pull >= self.S * run * .5))
        used, left = set(), max(1, int(BREAKS * k + .5))
        for e in over[np.argsort(-(pull[over] / s[over]), kind="stable")]:      # the most overloaded first, no two sharing a point
            if A[e] in used or B[e] in used:
                continue
            used.update((A[e], B[e]))
            self.open(e)
            left -= 1
            if not left:
                break


# -- the meshes --
def trace(g, width, fade):
    """Broken links as smooth lines through the gaps, n x 8 as f_lines.js reads them.  A line runs between triangle centers and, at the film's
    edge, link middles"""
    e, nt = np.flatnonzero(~g.alive), len(g.T)
    if not len(e):
        return np.zeros((0, 8))
    n = len(e)
    u, v = g.T0[e], np.where(g.T1[e] >= 0, g.T1[e], nt + np.arange(n))
    x, y = np.zeros((2, nt + n))
    x[:nt], y[:nt] = g.X[g.T].mean(1), g.Y[g.T].mean(1)
    x[nt:], y[nt:] = (g.X[g.A[e]] + g.X[g.B[e]]) / 2, (g.Y[g.A[e]] + g.Y[g.B[e]]) / 2
    apart = np.hypot(g.X[g.B[e]] - g.X[g.A[e]], g.Y[g.B[e]] - g.Y[g.A[e]]) - g.R[e]
    r = np.clip(width * g.h * (.05 + .175 * np.clip(apart / (.35 * g.h), 0, 1)), .5, 31)
    f, ran = np.exp((g.born[e] - g.now) / fade), g.ran[e]

    # what meets at each node, up to three: the other node, the link's radius and brightness, and whether the crack ran out of here (1) or in (-1)
    here = np.stack([u, v], 1).ravel()
    order = np.argsort(here, kind="stable")
    cnt = np.bincount(here, minlength=nt + n)
    slot = np.empty(2 * n, int)
    slot[order] = np.arange(2 * n) - np.repeat(np.cumsum(cnt) - cnt, cnt)
    to, wide, lit, way = np.zeros((nt + n, 3), int), np.zeros((nt + n, 3)), np.zeros((nt + n, 3)), np.zeros((nt + n, 3), int)
    to[here, slot], wide[here, slot] = np.stack([v, u], 1).ravel(), np.repeat(r, 2)
    lit[here, slot], way[here, slot] = np.repeat(f, 2), np.stack([ran, -ran], 1).ravel()
    rad = np.where(cnt == 1, np.maximum(.5, .3 * wide[:, 0]), wide.sum(1) / np.maximum(cnt, 1))
    met, some = np.arange(3) < cnt[:, None], cnt >= 2
    for _ in range(2):                                          # ends stay, everything between moves toward its neighbors
        x, y = (np.where(some, .5 * p + .5 * (p[to] * met).sum(1) / np.maximum(cnt, 1), p) for p in (x, y))

    a, b = np.where(ran < 0, v, u), np.where(ran < 0, u, v)
    s0, s1 = np.where(cnt[a] == 2, .25, 0), np.where(cnt[b] == 2, .75, 1)
    dx, dy, dr = x[b] - x[a], y[b] - y[a], rad[b] - rad[a]
    out = [np.column_stack([x[a] + dx * s0, y[a] + dy * s0, x[a] + dx * s1, y[a] + dy * s1, rad[a] + dr * s0, rad[a] + dr * s1, f, f])]
    c = np.flatnonzero(cnt == 2)                                # corners between two links are cut at the quarter points
    second = np.where((way[c, 0] != way[c, 1]) | (lit[c, 1] >= lit[c, 0]), 1, 0)       # where two start or end here, the newer decides
    leaves = np.where(way[c, second] > 0, second, 1 - second)
    i, o = to[c, 1 - leaves], to[c, leaves]
    out.append(np.column_stack([x[c] + (x[i] - x[c]) * .25, y[c] + (y[i] - y[c]) * .25, x[c] + (x[o] - x[c]) * .25, y[c] + (y[o] - y[c]) * .25,
                                rad[c] + (rad[i] - rad[c]) * .25, rad[c] + (rad[o] - rad[c]) * .25, lit[c, 1 - leaves], lit[c, leaves]]))
    return np.concatenate(out)


def tear(g):
    """The film as triangles, each corner colored with how far it has been pulled.  One with a broken link is drawn again in front, cut along its
    cracks, so the pull flips there at once"""
    P, U = np.stack([g.X, g.Y], 1), np.stack([(g.X - g.X0) / g.W, (g.Y - g.Y0) / H], 1)
    every = np.concatenate([g.T, g.wide]) if len(g.wide) else g.T
    tri, color, z = [P[every]], [U[every]], [np.full(len(every), .2)]
    t = np.flatnonzero(g.gone[:-1])
    if len(t):
        n = len(g.X)
        holds = np.sort(np.minimum(g.A, g.B)[~g.alive] * n + np.maximum(g.A, g.B)[~g.alive])

        def link(i, j):
            q = np.minimum(i, j) * n + np.maximum(i, j)
            return holds[np.minimum(np.searchsorted(holds, q), len(holds) - 1)] != q
        T = g.T[t]
        mid = P[T].mean(1)
        for i, j, k in ((0, 1, 2), (1, 0, 2), (2, 0, 1)):
            i, j, k = T[:, i], T[:, j], T[:, k]
            ij, ik, jk = link(i, j), link(i, k), link(j, k)
            J, Q = (ij | (ik & jk))[:, None], (ik | (ij & jk))[:, None]      # which corners still hang together with i
            uc = (U[i] + J * U[j] + Q * U[k]) / (1. + J + Q)
            for o, on in ((j, ij), (k, ik)):
                tri.append(np.stack([P[i], (P[i] + P[o]) / 2, mid], 1))
                color.append(np.stack([U[i], np.where(on[:, None], (U[i] + U[o]) / 2, U[i]), uc], 1))
                z.append(np.full(len(t), .6))
    return np.concatenate(tri), np.concatenate(z), np.concatenate(color) + .5


def lights(t, n=64):
    """Two soft lights going round in 30 s"""
    a, c = 2 * np.pi * t / 30, (np.arange(n) + .5) / n * H
    cx, cy = .258 * H * np.cos(a), .208 * H * np.sin(a)

    def one(x, y, r):
        q = np.clip((r + 50 - np.hypot(c - x, c[:, None] - y)) / 100, 0, 1)
        return q * q * (3 - 2 * q)
    return np.maximum(one(H / 2 + cx, H / 2 + cy, 190), one(H / 2 - cx, H / 2 - cy, 150))


def init(ctx):
    rng = np.random.default_rng(ctx.seed)
    h = int(ctx.params["spacing"] + .5)
    return {"film": Film(make_net(H, h, rng), rng), "rng": rng, "clock": 0., "light": np.zeros((64, 64))}


def step(st, ctx):
    p = ctx.params
    if st["film"].h != int(p["spacing"] + .5):                  # a change starts over, as in the module
        st = init(ctx)
    film = st["film"]
    st["clock"] += K / 60
    kind = p["light"]
    st["light"] = lights(st["clock"]) if kind == "two lights" else np.clip(m.pic(ctx.src), 0, 1) if kind == "input picture" else np.zeros((64, 64))
    if ctx.event == "hit":
        film.hits.append([*(st["rng"].random(2) * .7 + .15) * H, 0.])
    if ctx.event == "wet":
        film.soaked = 2
    film.step(st["light"], K, p["shrink"], p["bond"], .002 * 100 ** p["dry"], p["run"])
    return st


def render(st, ctx):
    n, show, film, viz, reach = ctx.n, ctx.params["show"], st["film"], ctx.viz, ctx.fixed["reach"]

    def field(v):
        return viz.vec_to_rgb(np.dstack([v * .5 + .5, np.full((n, n), .5), np.ones((n, n))]))
    if show == "pull":
        P, z, C = tear(film)
        c = pieces.fill(P, z, C, n, n)
        return field(m.field(np.dstack([c[..., :2], np.full((n, n), .5, np.float32), c[..., 2]])))
    cap = pieces.capture(trace(film, ctx.params["width"], ctx.fixed["fade"]), n, n, 2 if show.startswith("cracks") else reach)
    if show == "flow":
        return field(m.flow(cap, reach)[0])
    g = m.flow(cap, reach)[1] if show == "flash" else m.line(cap)
    rgb = np.repeat(g[..., None], 3, 2)
    if show == "cracks over the light":
        i = np.arange(n) * 64 // n
        rgb = np.maximum(rgb, st["light"][i][:, i, None] * np.array([.10, .24, .38]))
    return viz.tex_to_rgb(np.dstack([rgb, np.ones((n, n))]))


def info(st, ctx):
    g = st["film"]
    return "%d of %d links broken" % (int((~g.alive).sum()), len(g.alive))
