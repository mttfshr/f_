"""branch cell adapter: tests/modules/branch/branch_mirror.py unmodified for the four outlets of f_branch.  Not the Max patch.

The mirror has no tree: in the module a script, package/javascript/f_branch.js, grows it.  `Tree` below is that script's model in NumPy, all
points and segments at once; from the same points and light it grows the same tree.  pieces.py stands in for the line mesh.  Lengths are
shares of the frame height, y down; the frame is square.
"""
import numpy as np

import branch_mirror as m
import pieces

H, CAP, ROWS = 720, 4000, 72
D, KD = .0085, .0125                    # a segment's length; a point this near a segment's end is reached
LAG, STICKY, PULL, SEARCHES = .1, .06, 90, 600
AGE, FALL, TIP_AGE, TIP_HELD = 1.5, 1.2, .5, .4
DT = 1 / 60


def points(rng, cols=ROWS, wide=1.):
    """Points over the frame, one at a random place in each cell, in an order whose first part, however long, is spread evenly"""
    j, i = np.mgrid[:ROWS, :cols].reshape(2, -1)
    a, b, rank = i & 7, j & 7, 0
    for bit, k in ((4, 1), (2, 4), (1, 16)):
        rank = rank + k * (2 * (((a ^ b) & bit) > 0) + ((b & bit) > 0))
    r = rng.random((4, len(i)))
    order = np.argsort(rank + r[0], kind="stable")
    return ((i + r[1]) / cols * wide)[order], ((j + r[2]) / ROWS)[order], r[3][order]


class Tree:
    def __init__(self, tx, ty, tu, root, wide=1., cap=CAP):
        self.tx, self.ty, self.tu, self.wide, self.cap = tx, ty, tu, wide, cap
        N, M = cap + 1, len(tx)
        self.px, self.py, self.age, self.idle = np.zeros((4, N))
        self.par, self.kids, self.depth = np.full(N, -1), np.zeros(N, int), np.zeros(N, int)
        self.live, self.pull = np.zeros((2, N), bool)
        self.lit, self.cover, self.near, self.dist = np.zeros(M, bool), np.full(M, -1), np.full(M, -1), np.zeros(M)
        self.seen = np.zeros(M, int)
        self.free = list(range(N - 1, 0, -1))
        self.px[0], self.py[0], self.live[0], self.top = *root, True, 1
        self.active = self.moved = self.cursor = 0
        self.grow = self.back = 0.
        self.soft, self.falling = None, []

    @property
    def n(self):
        return self.cap - len(self.free)

    # -- the picture --
    def look(self, pic, dt):
        if self.soft is None:
            self.soft = pic.astype(np.float32)
        else:
            self.soft += ((1 - np.exp(-dt / LAG)) * (pic - self.soft)).astype(np.float32)

    def light(self, level):
        a, h, w = self.soft, *self.soft.shape
        t = slice(0, self.active)
        x = np.clip(self.tx[t] * w / self.wide - .5, 0, w - 1)
        y = np.clip(self.ty[t] * h - .5, 0, h - 1)
        i, j = np.minimum(x.astype(int), w - 2), np.minimum(y.astype(int), h - 2)
        u, v = x - i, y - j
        b = (a[j, i] * (1 - u) + a[j, i + 1] * u) * (1 - v) + (a[j + 1, i] * (1 - u) + a[j + 1, i + 1] * u) * v
        self.lit[t] = b > np.maximum(level + (.95 - level) * self.tu[t] - STICKY * self.lit[t], .01)

    def search(self, t):
        """The nearest segment of each point in t"""
        k = np.flatnonzero(self.live[:self.top])
        for q in np.array_split(t, len(t) // 128 + 1):
            d = (self.px[k] - self.tx[q, None]) ** 2 + (self.py[k] - self.ty[q, None]) ** 2
            b = d.argmin(1)
            self.near[q], self.dist[q] = k[b], d[np.arange(len(q)), b]
        self.seen[t] = self.moved

    def waiting(self):
        """The lit points nobody has reached, once they know their nearest segment"""
        a, left = self.active, SEARCHES
        want = self.lit[:a] & (self.cover[:a] < 0)
        near = self.near[:a]
        near[~want | (near < 0) | ~self.live[near]] = -1
        new = np.flatnonzero(want & (near < 0))[:left]
        if len(new):
            self.search(new)
            left -= len(new)
        wait = np.flatnonzero(self.near[:a] >= 0)
        if self.moved and left and len(wait):                   # after a drag the nearest may be another: looked up again as searches allow
            k = (np.arange(len(wait)) + self.cursor + 1) % len(wait)
            old = k[self.seen[wait[k]] != self.moved][:left]
            if len(old):
                self.search(wait[old])
                self.cursor = int(old[-1])
        return wait

    # -- growth --
    def toward(self, i, a, b):
        """A step from the segments i in the directions a, b: where, and whether no child stands there already"""
        r = np.hypot(a, b)
        ok = r >= 1e-9
        r = np.maximum(r, 1e-9)
        x, y = self.px[i] + D * a / r, self.py[i] + D * b / r
        at = np.full(self.top, -1)
        at[i] = np.arange(len(i))
        c = np.flatnonzero(self.live[:self.top] & (self.par[:self.top] >= 0))
        k = at[self.par[c]]
        c, k = c[k >= 0], k[k >= 0]
        taken = (self.px[c] - x[k]) ** 2 + (self.py[c] - y[k]) ** 2 < .25 * D * D
        ok[k[taken]] = False
        return x, y, ok

    def grow_once(self, wait):
        tx, ty, top = self.tx, self.ty, self.top
        self.pull[:top] = False
        i, d = self.near[wait], self.dist[wait]
        got = d < KD * KD
        self.cover[wait[got]], self.near[wait[got]] = i[got], -1
        wait, i, d = wait[~got], i[~got], d[~got]
        if not len(wait):
            return wait
        r = np.sqrt(d)
        gx = np.bincount(i, (tx[wait] - self.px[i]) / r, top)
        gy = np.bincount(i, (ty[wait] - self.py[i]) / r, top)
        self.pull[i] = True
        order = np.lexsort((d, i))
        s, first = np.unique(i[order], return_index=True)       # the segments pulled on, and the nearest point of each
        t = wait[order[first]]
        x, y, ok = self.toward(s, gx[s], gy[s])                 # the average pull, else straight at the nearest point
        x2, y2, ok2 = self.toward(s, tx[t] - self.px[s], ty[t] - self.py[s])
        x, y, ok = np.where(ok, x, x2), np.where(ok, y, y2), ok | ok2
        s, x, y = s[ok], x[ok], y[ok]
        fallen = sum(len(q["x"]) for q in self.falling)
        n = max(min(len(s), self.cap - self.n - fallen), 0)
        s, x, y = s[:n], x[:n], y[:n]
        if not n:
            return wait
        c = np.array([self.free.pop() for _ in range(n)])
        self.px[c], self.py[c], self.par[c], self.depth[c] = x, y, s, self.depth[s] + 1
        self.kids[c] = self.age[c] = self.idle[c] = 0
        self.live[c], self.pull[c] = True, False
        self.kids[s] += 1
        self.top = max(top, int(c.max()) + 1)
        e = (x - tx[wait, None]) ** 2 + (y - ty[wait, None]) ** 2    # only the new segments can be nearer than the one a point knows
        b = e.argmin(1)
        e = e[np.arange(len(wait)), b]
        near = e < self.dist[wait]
        self.dist[wait[near]], self.near[wait[near]] = e[near], c[b[near]]
        return wait

    # -- pulling back --
    def erase(self, i):
        self.live[i] = self.pull[i] = False
        self.idle[i] = 0
        self.free.append(int(i))

    def shrink(self):
        self.top = int(np.flatnonzero(self.live[:self.top])[-1]) + 1

    def pull_back(self, runs, tick, linger):
        """Tips that hold no lit point and are pulled by none go after a while, and then the ones behind them with no new wait"""
        a = self.active
        kept = self.pull.copy()
        kept[self.cover[:a][(self.cover[:a] >= 0) & self.lit[:a]]] = True
        for _ in range(runs):
            t = slice(0, self.top)
            tip = self.live[t] & (self.kids[t] == 0) & (self.par[t] >= 0)
            self.idle[t][tip & kept[t]] = 0
            loose = np.flatnonzero(tip & ~kept[t])
            self.idle[loose] += tick
            todo = loose[self.idle[loose] > linger].tolist()
            while todo:
                i = todo.pop(0)                                 # lowest index first, as the script goes through them
                p = int(self.par[i])
                self.idle[p] = linger
                self.kids[p] -= 1
                self.erase(i)
                if p > i and self.kids[p] == 0 and self.par[p] >= 0:
                    if kept[p]:
                        self.idle[p] = 0
                    else:
                        todo = sorted(todo + [p])
        self.loosen()
        self.shrink()

    def loosen(self):
        for a in (self.cover, self.near):
            a[(a >= 0) & ~self.live[a]] = -1

    # -- handling --
    def levels(self):
        """The live segments, one list for each distance from the root"""
        k = np.flatnonzero(self.live[:self.top])
        k = k[np.argsort(self.depth[k], kind="stable")]
        return np.split(k, np.flatnonzero(np.diff(self.depth[k])) + 1)

    def thick(self, levels):
        """Radius at Width 1, in pixels of a frame 720 high, from how many tips a segment carries"""
        self.tips = tips = np.where(self.kids == 0, 1., 0.)
        for k in levels[:0:-1]:
            np.add.at(tips, self.par[k], tips[k])
        return np.minimum(.45 + .16 * np.sqrt(tips), 3.5) * H / 540

    def drag(self, x, y):
        """Like a rope: too far from its parent, a segment is pulled in behind it"""
        if x == self.px[0] and y == self.py[0]:
            return
        px, py = self.px, self.py
        px[0], py[0] = x, y
        self.moved += 1
        for k in self.levels()[1:]:
            p = self.par[k]
            dx, dy = px[k] - px[p], py[k] - py[p]
            f = np.minimum(D / np.maximum(np.hypot(dx, dy), 1e-12), 1)
            px[k], py[k] = np.where(f < 1, px[p] + dx * f, px[k]), np.where(f < 1, py[p] + dy * f, py[k])
        a = np.arange(self.active)
        t = a[self.near[a] >= 0]
        self.dist[t] = (px[self.near[t]] - self.tx[t]) ** 2 + (py[self.near[t]] - self.ty[t]) ** 2
        t = a[self.cover[a] >= 0]
        c = self.cover[t]
        self.cover[t[(px[c] - self.tx[t]) ** 2 + (py[c] - self.ty[t]) ** 2 > 2.56 * KD * KD]] = -1

    def cut_trunk(self, f):
        """f: 0 to 1 along the segments that carry at least half as many tips as the thickest.  That one and all beyond it fall"""
        levels = self.levels()
        r = self.thick(levels)
        if len(levels) < 2:
            return
        k = np.concatenate(levels[1:])
        trunk = k[self.tips[k] >= self.tips[k].max() / 2]
        root = trunk[min(len(trunk) - 1, int(f * len(trunk)))]
        gone = np.zeros(len(self.live), bool)
        gone[root] = True
        for q in levels[1:]:
            gone[q] |= gone[self.par[q]]
        k = np.concatenate([[root], k[gone[k] & (k != root)]])
        p = self.par[k]
        self.falling.append({"t": 0., "x": self.px[k], "y": self.py[k], "x0": self.px[p], "y0": self.py[p], "r": r[k]})
        self.kids[p[0]] -= 1
        for i in k:
            self.erase(i)
        self.loosen()
        self.shrink()

    def step(self, pic, dt, speed, linger, level, density):
        for q in self.falling:
            q["t"] += dt
        self.falling = [q for q in self.falling if q["t"] < FALL]
        self.look(pic, dt)
        a = max(1, min(len(self.tx), int(len(self.tx) * density + .5)))
        self.lit[a:], self.cover[a:], self.near[a:] = False, -1, -1
        self.active = a
        self.light(level)
        self.age[:self.top] += dt
        if speed <= 0:
            self.grow = self.back = 0.
            return
        wait = self.waiting()
        self.grow += dt * speed / D + 1e-9
        while self.grow >= 1:
            wait = self.grow_once(wait)
            self.grow -= 1
        rate = PULL * min(1, 2 * speed)
        self.back += dt * rate + 1e-9
        runs = int(self.back)
        self.back -= runs
        if runs:
            self.pull_back(runs, 1 / rate, linger)

    # -- the lists of pieces --
    def branches(self, width, fade):
        levels = self.levels()
        r = self.thick(levels) * width
        k = np.concatenate(levels)
        p = np.where(self.par[k] < 0, k, self.par[k])
        age = self.age[k]
        out = [np.column_stack([self.px[p] * H, self.py[p] * H, self.px[k] * H, self.py[k] * H, np.minimum(r[p], 1.25 * r[k]), r[k],
                                .45 + .55 * np.exp(-age / AGE), np.where(self.par[k] < 0, 0, np.exp(-age / fade))])]
        for q in self.falling:                                  # drops, turns a little, fades
            t, ox, oy = q["t"], q["x0"][0], q["y0"][0]
            c, s, down = np.cos(.5 * t), np.sin(.5 * t), .9 * t * t
            u0, v0, u, v = q["x0"] - ox, q["y0"] - oy, q["x"] - ox, q["y"] - oy
            one = np.ones(len(u))
            out.append(np.column_stack([(ox + u0 * c - v0 * s) * H, (oy + u0 * s + v0 * c + down) * H, (ox + u * c - v * s) * H, (oy + u * s + v * c + down) * H,
                                        q["r"] * width, q["r"] * width, .8 * max(0, 1 - t / FALL) * one, 0 * one]))
        return np.concatenate(out)

    def ends(self):
        k = np.flatnonzero(self.live[:self.top] & (self.kids[:self.top] == 0))
        b, r = TIP_HELD + (1 - TIP_HELD) * np.exp(-self.age[k] / TIP_AGE), np.full(len(k), m.TIP_R)
        return np.column_stack([self.px[k] * H, self.py[k] * H, self.px[k] * H, self.py[k] * H, r, r, b, b])


def lights(t, n=90):
    """Two soft lights going round in 40 s, as when nothing is patched"""
    q, c = 2 * np.pi * t / 40, (np.arange(n) + .5) / n

    def one(x, y, r):
        return np.exp(-((c[:, None] - y) / r) ** 2 / 2) * np.exp(-((c - x) / r) ** 2 / 2)
    return np.maximum(one(.5 + .29 * np.cos(q), .40 + .17 * np.sin(q), .13), one(.5 - .29 * np.cos(q), .42 - .17 * np.sin(q), .09))


def init(ctx):
    rng = np.random.default_rng(ctx.seed)
    return {"tree": Tree(*points(rng), (ctx.params["root"], .99)), "rng": rng, "clock": 0., "light": np.zeros((90, 90))}


def step(st, ctx):
    p, tree = ctx.params, st["tree"]
    st["clock"] += DT
    st["light"] = lights(st["clock"]) if p["light"] == "two lights" else np.clip(m.pic(ctx.src), 0, 1)
    if ctx.event == "cut":
        tree.cut_trunk(.05 + .75 * st["rng"].random())
    gap = p["root"] - tree.px[0]                                # the slider jumps; the root goes there at a hand's speed
    if gap:
        tree.drag(p["root"] if abs(gap) < .03 else tree.px[0] + .03 * np.sign(gap), .99)
    tree.step(st["light"], DT, p["speed"], p["linger"], p["level"], p["density"])
    return st


def render(st, ctx):
    n, show, tree, viz = ctx.n, ctx.params["show"], st["tree"], ctx.viz
    if show == "tips":
        g = m.stage("tips", pieces.capture(tree.ends(), n, n, 1))
    else:
        reach = ctx.fixed["reach"]
        cap = pieces.capture(tree.branches(ctx.params["width"], ctx.fixed["fade"]), n, n, reach if show in ("flow", "flash") else 2)
        if show == "flow":
            v = m.stage("flow", cap, reach)
            return viz.vec_to_rgb(np.dstack([v * .5 + .5, np.full((n, n), .5), np.ones((n, n))]))
        g = m.stage("flash" if show == "flash" else "line", cap, reach)
    rgb = np.repeat(g[..., None], 3, 2)
    if show == "branches over the light":
        i = (np.arange(n) * 90 // n)
        rgb = np.maximum(rgb, st["light"][i][:, i, None] * np.array([.42, .27, .08]))
    return viz.tex_to_rgb(np.dstack([rgb, np.ones((n, n))]))


def info(st, ctx):
    t = st["tree"]
    return "%d segments, %d tips" % (t.n, int((t.live & (t.kids == 0)).sum()))
