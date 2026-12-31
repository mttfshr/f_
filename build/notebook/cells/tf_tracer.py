"""tf_tracer cell adapter (f_tf_tracer). Not the Max patch.

The module's dots are a script, package/javascript/f_tf_tracer.js; here they are a NumPy port of its two modes. Drift moves all its dots
at once where the script goes one by one. Beads finds the singularities, their exits and the lines with tests/modules/tf_tracer/
tracer_mirror.py unmodified; the covered-line rule, the extra lines and the dots are ported. The field comes from the tf_tensormap mirror
(Drift) or the tf_author mirror (Beads), and pieces.py stands in for the mesh.
"""
import numpy as np

import pieces
import tf_author_mirror as au
import tf_tensormap_mirror as tm
import tracer_mirror as tr

LONG, BLONG, HIST = 128, 96, 32
COH, CROWD, LO, WIDTH, FLOOR, HOLD = .15, 2, .2, .2, .25, .85
TAIL, SIZE, LIFE, FADE = .35, .006, 1.5, .12
BEADS_N, BEADS_SIZE, BEADS_SPEED = 100, .016, .25 / .15
NEAR, CLEAR, SPOT, DT = .025, .12, 1 / 12, 1 / 30

SETS = {
    "loop + delta": ((au.LOOP, .5, .35), (au.DELTA, .5, .7)),
    "loop": ((au.LOOP, .5, .5),),
    "delta": ((au.DELTA, .5, .5),),
    "two loops, two deltas": ((au.LOOP, .5, .35), (au.LOOP, .5, .62), (au.DELTA, .2, .8), (au.DELTA, .8, .8)),
}


def composite(n, A, B, wa, wb, la, lb):
    """Tapered segments laid over each other, as the mesh is: A, B ends in frame heights, half widths, alphas -> coverage (n, n)."""
    clear = np.ones(n * n)
    A, B, wa, wb = A * n, B * n, wa * n, wb * n
    reach = np.maximum(wa, wb) + 1
    i, px, py = pieces._boxes(np.minimum(A[:, 0], B[:, 0]) - reach, np.minimum(A[:, 1], B[:, 1]) - reach,
                              np.maximum(A[:, 0], B[:, 0]) + reach, np.maximum(A[:, 1], B[:, 1]) + reach, n, n)
    d = B - A
    u, v = px + .5 - A[i, 0], py + .5 - A[i, 1]
    t = np.clip((u * d[i, 0] + v * d[i, 1]) / np.maximum((d * d).sum(1)[i], 1e-9), 0, 1)
    past = np.hypot(u - t * d[i, 0], v - t * d[i, 1]) - (wa[i] + (wb - wa)[i] * t)
    a = np.clip(.5 - past, 0, 1) * (la[i] + (lb - la)[i] * t)
    on = a > 0
    np.multiply.at(clear, (py * n + px)[on], 1 - a[on])
    return (1 - clear).reshape(n, n)


def tensor(img):
    """The tensor map at the grid's size (half the cell's): the module's runs at the render size."""
    k = max(1, img.shape[0] // LONG)
    img = img.reshape(img.shape[0] // k, k, img.shape[1] // k, k, 4).mean((1, 3), dtype=np.float32)
    return tm.stage_c(tm.stage_b(tm.stage_b(tm.stage_a(img), 3, 0), 3, 1))[0]


class Drift:
    def __init__(self, seed, count):
        self.rng = np.random.default_rng(seed)
        self.P, self.H, self.T = np.zeros((count, 2)), np.zeros((count, 2)), np.zeros((HIST, count, 2))
        self.age, self.end, self.rank = np.zeros(count), np.zeros(count), np.zeros(count)
        self.way = np.where(np.arange(count) % 2, -1., 1.)
        self.head, self.last, self.src = 0, None, None
        self.moved = np.zeros((LONG, LONG))

    def read(self, src):
        g = tr.Grid(tensor(src), LONG)
        t = g.tr
        self.m, self.E = g.m, np.where(g.valid & (np.abs(g.m) > COH * t), np.sqrt(np.maximum(t, 0)), 0)
        v = np.stack([(t - g.m.real) / 2, (t + g.m.real) / 2, -g.m.imag / 4])       # Jxx, Jyy, Jxy

        def size(q):
            return np.sqrt(q[0] ** 2 + q[1] ** 2 + 2 * q[2] ** 2)
        if self.last is not None:
            d = size(v - self.last) / (size(v) + size(self.last) + FLOOR)
            self.moved = np.maximum(self.moved * HOLD ** 2, np.clip((d - LO) / WIDTH, 0, 1))
        self.last, self.src = v, src

    def heading(self, p, h):
        u, v = np.clip(p[:, 0] * LONG - .5, 0, LONG - 1.001), np.clip(p[:, 1] * LONG - .5, 0, LONG - 1.001)
        i, j = u.astype(int), v.astype(int)
        a, b = u - i, v - j
        m = self.m[j, i] * (1 - a) * (1 - b) + self.m[j, i + 1] * a * (1 - b) + self.m[j + 1, i] * (1 - a) * b + self.m[j + 1, i + 1] * a * b
        t = .5 * np.angle(m)
        d = np.stack([np.cos(t), np.sin(t)], 1)
        return d * np.where((d * h).sum(1) < 0, -1., 1.)[:, None]

    def cell(self, p):
        q = np.clip((p * LONG).astype(int), 0, LONG - 1)
        return q[:, 1] * LONG + q[:, 0]

    def step(self, speed, threshold):
        live = self.age < self.end
        born = np.flatnonzero(~live)
        cells = np.flatnonzero(self.E.ravel() > threshold)
        if len(born) and len(cells):
            occ = np.bincount(self.cell(self.P[live]), minlength=LONG * LONG)
            k = self.rng.choice(cells, len(born))
            order = np.argsort(k, kind="stable")                                     # how many before it want the same cell
            ks = k[order]
            turn = np.empty(len(k), int)
            turn[order] = np.arange(len(k)) - np.searchsorted(ks, ks)
            ok = occ[k] + turn < CROWD
            born, k = born[ok], k[ok]
            p = (np.stack([k % LONG, k // LONG], 1) + self.rng.random((len(k), 2))) / LONG
            self.P[born] = p
            self.H[born] = self.heading(p, self.way[born, None] * np.array([1, .3]))
            self.age[born] = 0
            self.end[born] = LIFE * (.6 + .8 * self.rng.random(len(born)))
            self.rank[born] = .9 * self.rng.random(len(born))
            self.T[:, born] = p
        old = np.flatnonzero(live)
        p, s = self.P[old], speed * DT
        d = self.heading(p, self.H[old])
        d = self.heading(p + .5 * s * d, d)
        p = p + s * d
        self.P[old], self.H[old] = p, d
        self.age[old] += DT
        out = (self.E.ravel()[self.cell(p)] < .6 * threshold) | (p < 0).any(1) | (p > 1).any(1)
        self.end[old] = np.where(out, np.minimum(self.end[old], self.age[old] + .2), self.end[old])
        self.head = (self.head + 1) % HIST
        self.T[self.head] = self.P

    def draw(self, n, motion):
        w = 1 - motion + motion * self.moved.ravel()[self.cell(self.P)]
        shown = np.minimum(1, 10 * (w - self.rank))
        i = np.flatnonzero((self.age < self.end) & (shown > 0))
        fade = shown[i] * np.clip(np.minimum(self.age[i] / .15, (self.end[i] - self.age[i]) / .2), 0, 1)
        back = max(1, min(HIST - 1, round(TAIL / DT)))
        m, t = self.T[(self.head - back // 2) % HIST, i], self.T[(self.head - back) % HIST, i]
        half = np.full(len(i), SIZE / 2)
        self.shown = len(i)
        return composite(n, np.concatenate([self.P[i] + self.H[i] * SIZE / 2, m]), np.concatenate([m, t]),
                         np.concatenate([half, .7 * half]), np.concatenate([.7 * half, .2 * half]),
                         np.concatenate([fade, .6 * fade]), np.concatenate([.6 * fade, 0 * fade]))


def covered(paths, sing, p):
    q = p[::8]
    q = q[np.min([np.hypot(*(q - s[:2]).T) for s in sing], 0) >= CLEAR] if sing else q
    if not len(q) or not paths:
        return 0
    kept = np.concatenate([k[::3] for k in paths])
    return (np.hypot(q[:, None, 0] - kept[:, 0], q[:, None, 1] - kept[:, 1]).min(1) < NEAR).mean()


def trace(raw, extra):
    g = tr.Grid(raw, BLONG)
    sing = g.singularities()[:32]
    paths = []
    for i in sorted(range(len(sing)), key=lambda k: sing[k][2] == 2):
        for phi in g.exits(sing[i]):
            p = tr.from_exit(g, sing, i, phi)[0]
            if len(paths) < 64 and covered(paths, sing, p) < .7:
                paths.append(p)
    spots = np.array([(x, y) for y in np.arange(SPOT / 2, 1, SPOT) for x in np.arange(SPOT / 2, 1, SPOT)])
    gap = np.full(len(spots), 1e9)
    for s in sing:
        gap = np.minimum(gap, np.hypot(*(spots - s[:2]).T))

    def shorten(p):
        q = p[::8]
        return np.minimum(gap, np.hypot(spots[:, None, 0] - q[:, 0], spots[:, None, 1] - q[:, 1]).min(1))
    for p in paths:
        gap = shorten(p)
    for _ in range(extra):
        k = int(np.argmax(gap))
        if gap[k] < NEAR or len(paths) >= 64:
            break
        p = tr.through(g, sing, *spots[k])
        gap[k] = 0
        paths.append(p)
        gap = shorten(p)
    return sing, paths


def beads(n, sing, paths, travel, speed):
    """Count spread over the lines by length, each dot out and back; smaller and fainter near a singularity."""
    lens = [tr.lengths(p) for p in paths]
    total, run, done, parts = sum(d[-1] for d in lens), 0, 0, []
    for p, d in zip(paths, lens):
        run += d[-1]
        to = round(BEADS_N * run / total)
        k, done = to - done, to
        if not k or d[-1] <= 0:
            continue
        u = travel + 2 * d[-1] * np.arange(k) / k

        def at(v):
            m = np.mod(v, 2 * d[-1])
            m = np.where(m < d[-1], m, 2 * d[-1] - m)
            return np.stack([np.interp(m, d, p[:, 0]), np.interp(m, d, p[:, 1])], 1), m
        P, m = at(u)
        ahead = at(u + .002)[0] - P
        H = ahead / np.maximum(np.hypot(*ahead.T), 1e-9)[:, None]
        parts.append((P, H, at(u - speed * TAIL / 2)[0], at(u - speed * TAIL)[0]))
    if not parts:
        return np.zeros((n, n))
    P, H, M, E = (np.concatenate(x) for x in zip(*parts))
    near = np.min([np.hypot(*(P - s[:2]).T) for s in sing], 0) if sing else np.full(len(P), 1e9)
    t = np.clip(near / FADE, 0, 1)
    f = t * t * (3 - 2 * t)
    w = BEADS_SIZE / 2 * (.4 + .6 * f)
    return composite(n, np.concatenate([P + H * w[:, None], M]), np.concatenate([M, E]), np.concatenate([w, .7 * w]),
                     np.concatenate([.7 * w, .2 * w]), np.concatenate([f, .6 * f]), np.concatenate([.6 * f, 0 * f]))


def init(ctx):
    return {"seed": ctx.seed, "drift": None, "key": None, "travel": 0.}


def step(state, ctx):
    p = ctx.params
    if p["mode"] == "drift":
        count = int(p["count"])
        d = state["drift"]
        if d is None or len(d.age) != count:
            d = state["drift"] = Drift(state["seed"], count)
        if d.src is not ctx.src:
            d.read(ctx.src)
        else:
            d.moved *= HOLD ** 2
        d.step(p["speed"], p["threshold"])
    else:
        state["drift"] = None
        key = (p["points"], int(p["extra"]))
        if state["key"] != key:
            raw = au.author(ctx.n, ctx.n, points=SETS[key[0]])[0]
            state["key"], state["sing"], state["paths"] = key, *trace(raw, key[1])[:2]
        state["travel"] += DT * p["speed"] * BEADS_SPEED
    return state


def render(state, ctx):
    p = ctx.params
    if p["mode"] == "drift":
        v = state["drift"].draw(ctx.n, p["motion"])
    else:
        v = beads(ctx.n, state["sing"], state["paths"], state["travel"], p["speed"] * BEADS_SPEED)
    v = v[..., None].astype(np.float32)
    under = ctx.src[..., :3] * (1 - v) if p["show"] == "over picture" and p["mode"] == "drift" else 0
    return (np.clip(under + v, 0, 1) * 255 + .5).astype(np.uint8) * np.ones((1, 1, 3), np.uint8)


def info(state, ctx):
    if ctx.params["mode"] == "drift":
        return "%d dots" % getattr(state["drift"], "shown", 0)
    return "%d singularities, %d lines" % (len(state["sing"]), len(state["paths"]))
