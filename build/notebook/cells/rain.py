"""rain cell adapter: tests/modules/rain/rain_mirror.py unmodified for every picture stage of f_rain (film, water, look, motion, landings).
Not the Max patch.

The mirror has no drops: in the module a script, package/javascript/f_rain.js, moves them.  `_step`, `_finger` and `_lift` below are that
script's model in NumPy, all drops at once where the script goes one at a time, so single drops part ways with it after a while; how many
there are, how much they cover and how many run stay close.  `_capture` adds the drops up by formula where the module draws a mesh.
Lengths are shares of the frame height, y down; the pane is square.
"""
import numpy as np

import rain_mirror as m

X, Y, VX, VY, VOL, FEED, E1, E2, SEED, RUN, DIST, AGE = range(12)      # a drop's numbers, as in the script
CAP, RAIN_CAP, ROWS, RC, FINGER, FLASH = 2000, 1900, 54, .024, .09, .25
DT = 1 / 30                 # one step a drawn frame, the script's longest
GUST, WIPE = 2.2, .8        # seconds a gust and a wipe last


def _uneven(n, sigma, seed):
    """Blurred noise that wraps, spread 1, held to -2..2"""
    a, reach = np.random.default_rng(seed).standard_normal((n, n)), int(np.ceil(4 * sigma))
    for axis in (0, 1):
        a = sum(np.exp(-j * j / (2 * sigma * sigma)) * np.roll(a, j, axis) for j in range(-reach, reach + 1))
    return np.clip(a / a.std(), -2, 2)


def _drops(n):
    return np.zeros((n, 12))


def _cell(x, y, w):
    return np.clip((y * ROWS).astype(int), 0, ROWS - 1), np.clip((x * w).astype(int), 0, w - 1)


def _join(D, R, alive, a, b, dx, dy, q2):
    """The larger drop, a, takes b in"""
    f = D[b, VOL] / max(D[a, VOL] + D[b, VOL], 1e-30)
    if q2 > 1e-12:
        e = .5 * (R[b] / max(R[a], 1e-12)) ** 2 / q2
        e1 = (1 - f) * D[a, E1] + f * D[b, E1] + e * (dx * dx - dy * dy)
        e2 = (1 - f) * D[a, E2] + f * D[b, E2] + e * 2 * dx * dy
        z = min(1, .6 / max(np.hypot(e1, e2), 1e-9))
        D[a, E1], D[a, E2] = e1 * z, e2 * z
    D[a, :4] = (1 - f) * D[a, :4] + f * D[b, :4]
    D[a, VOL] += D[b, VOL]
    D[a, FEED] += D[b, FEED]
    D[a, RUN], D[a, AGE] = max(D[a, RUN], D[b, RUN]), max(D[a, AGE], D[b, AGE])
    R[a], alive[b] = np.cbrt(D[a, VOL]), False


def _touching(D, R):
    """Pairs that overlap, first the lower index, in the script's order"""
    n = len(D)
    order = np.argsort(D[:, Y], kind="stable")
    y = D[order, Y]
    last = np.searchsorted(y, y + .95 * (R[order] + R.max()), "right")
    count = np.maximum(last - np.arange(n) - 1, 0)
    a = np.repeat(np.arange(n), count)
    b = a + 1 + np.arange(len(a)) - np.repeat(np.cumsum(count) - count, count)
    i, j = order[a], order[b]
    hit = np.hypot(D[i, X] - D[j, X], D[i, Y] - D[j, Y]) < .95 * (R[i] + R[j])
    i, j = np.minimum(i, j)[hit], np.maximum(i, j)[hit]
    k = np.lexsort((j, i))
    return i[k], j[k]


def _step(D, wet, glass, slick, o, dt, wide=1.):
    """step() of the script for all drops: grow, dry, hold or run, leave beads, join.  Returns the drops that are left"""
    ga = np.hypot(o["gx"], 1.) + 1e-9
    ux, uy, rc, gw = o["gx"] / ga, 1 / ga, RC * o["size"], wet.shape[1]
    wet *= 1 - dt / 4
    if not len(D):
        return D
    r = np.cbrt(D[:, VOL])
    D[:, VOL] += o["mist"] * r * r * dt
    g = D[:, FEED] * min(1, dt / .35)
    D[:, FEED] -= g
    D[:, VOL] += g
    D[:, VOL] -= np.minimum(o["dry"] * r * dt, D[:, VOL])
    D[:, AGE] += dt
    r = np.cbrt(D[:, VOL])

    k = _cell(D[:, X] / wide, D[:, Y], gw)
    th = (1 + .25 * np.sin(6.28 * D[:, SEED]) * (D[:, RUN] == 0) + .18 * glass[k]) * (1 - .35 * np.minimum(wet[k], 1)) * slick[k] * o["grip"]
    q = (r / rc) ** 2 * ga / np.maximum(th, .1)
    go, stay = (D[:, RUN] == 0) & (q > 1) & (D[:, AGE] > .2), (D[:, RUN] == 1) & (q < .45)
    D[go, RUN], D[go, DIST], D[stay, RUN] = 1, 0, 0
    run = D[:, RUN] == 1
    v = np.where(run, .9 * np.minimum(q - .3, 1.6), 0)
    ax, ay = D[:, X] + 1.5 * r * ux, D[:, Y] + 1.5 * r * uy
    a, b = _cell((ax - .03 * uy) / wide, ay + .03 * ux, gw), _cell((ax + .03 * uy) / wide, ay - .03 * ux, gw)
    s = v * np.clip(.5 * (wet[a] - wet[b]) - .35 * (glass[a] - glass[b]), -.6, .6)      # toward the wetter, smoother side
    f = np.minimum(1, dt * np.where(run, 5, 12))
    D[:, VX] += (v * ux - s * uy - D[:, VX]) * f
    D[:, VY] += (v * uy + s * ux - D[:, VY]) * f
    sp = np.hypot(D[:, VX], D[:, VY])
    still = sp < .002
    D[still, VX] = D[still, VY] = sp[still] = 0
    D[:, X] += D[:, VX] * dt
    D[:, Y] += D[:, VY] * dt
    np.add.at(wet, (k[0][run], k[1][run]), 8 * dt)
    np.minimum(wet, 1, out=wet)

    fast, e = sp > .05, np.maximum(sp, 1e-9)
    s = np.where(fast, np.minimum(.55, .7 * sp), .1 * np.minimum((r / rc) ** 2, 1.5))
    a, b = np.where(fast, D[:, VX] / e, ux), np.where(fast, D[:, VY] / e, uy)
    f = np.minimum(1, dt / np.where(fast, .1, 3))
    D[:, E1] += (s * (a * a - b * b) - D[:, E1]) * f
    D[:, E2] += (s * 2 * a * b - D[:, E2]) * f

    lead = run & fast                                       # these leave a bead every so often
    D[lead, DIST] -= sp[lead] * dt
    i = np.flatnonzero(lead & (D[:, DIST] <= 0))[:max(CAP - len(D), 0)]
    if len(i):
        u = []
        for _ in range(4):
            D[i, SEED] = (D[i, SEED] * 997.13 + .61803) % 1
            u.append(D[i, SEED].copy())
        rb = r[i] * (.16 + .2 * u[0])
        D[i, DIST] = r[i] * (1.1 + 1.8 * u[1])
        D[i, VOL] -= rb ** 3
        back, side = 1.35 * (r[i] + rb), (u[2] - .5) * .5 * r[i]
        B = _drops(len(i))
        B[:, X], B[:, Y] = D[i, X] - a[i] * back - side * b[i], D[i, Y] - b[i] * back + side * a[i]
        B[:, VOL], B[:, FEED], B[:, SEED] = .2 * rb ** 3, .8 * rb ** 3, u[3]
        D = np.concatenate([D, B])

    R, alive = np.cbrt(D[:, VOL]), np.ones(len(D), bool)
    for i, j in zip(*_touching(D, R)):
        if alive[i] and alive[j]:
            dx, dy = D[j, X] - D[i, X], D[j, Y] - D[i, Y]
            q2, far = dx * dx + dy * dy, .95 * (R[i] + R[j])
            if q2 < far * far:
                _join(D, R, alive, *((i, j) if D[i, VOL] >= D[j, VOL] else (j, i)), dx, dy, q2)
    alive &= (D[:, Y] - R <= 1) & (D[:, Y] + R >= -.02) & (D[:, X] - R <= wide) & (D[:, X] + R >= 0)
    alive &= (D[:, VOL] >= 1e-9) | (D[:, FEED] >= 1e-9)
    return D[alive]


def _finger(D, x0, y0, x1, y1, hold, size):
    """Drops under the stroke are held; they are let go along both of its edges.  hold: water, distance to the next drop, side, seed"""
    dx, dy = x1 - x0, y1 - y0
    L = np.hypot(dx, dy)
    t = np.clip(((D[:, X] - x0) * dx + (D[:, Y] - y0) * dy) / max(L * L, 1e-18), 0, 1)
    under = np.hypot(D[:, X] - x0 - t * dx, D[:, Y] - y0 - t * dy) < FINGER + .3 * np.cbrt(D[:, VOL])
    hold[0] += D[under, VOL].sum() + D[under, FEED].sum()
    D = D[~under]
    hold[1] -= L
    if L <= 1e-9 or hold[1] > 0 or hold[0] <= (.006 * size) ** 3 or len(D) >= CAP:
        return D
    v = min(max(.3 * hold[0], min(hold[0], (.009 * size) ** 3)), (.026 * size) ** 3)
    hold[2], hold[3] = -hold[2], (hold[3] * 997.13 + .618) % 1
    o, B = (FINGER + np.cbrt(v) * 1.1) * hold[2], _drops(1)
    B[0, [X, Y, VOL, SEED]] = x1 - dy / L * o, y1 + dx / L * o, v, hold[3]
    B[0, [E1, E2]] = .3 * (dx * dx - dy * dy) / (L * L), .6 * dx * dy / (L * L)
    hold[0] -= v
    hold[1] = .02 + .05 * hold[3]
    return np.concatenate([D, B])


def _lift(D, x, y, hold, size):
    """What the finger still holds drips off below it"""
    B = []
    for n in range(6):
        if hold[0] <= 1e-9 or len(D) + len(B) >= CAP:
            break
        b = np.zeros(12)
        v = min(hold[0], (.02 * size) ** 3) if n < 5 else hold[0]
        b[[X, Y, VOL, SEED]] = x + (n - 2.5) * .3 * FINGER, y + FINGER * (.9 + .15 * (n % 2)), v, (hold[3] + .37 * n) % 1
        hold[0] -= v
        B.append(b)
    return np.concatenate([D, B]) if B else D


def _windows(cx, cy, reach, h, w):
    """The pixels around each place, drops of a like size together: which drop, where x, where y, which pixel"""
    half = np.ceil(reach * h).astype(int) + 1
    half = np.where(half > 4, (half + 3) // 4 * 4, half)
    for s in np.unique(half):
        i = np.flatnonzero(half == s)
        d = np.arange(-s, s + 1)
        px, py = (np.floor(c[i] * h).astype(int)[:, None, None] + g for c, g in ((cx, d[None, None, :]), (cy, d[None, :, None])))
        on = (px >= 0) & (px < w) & (py >= 0) & (py < h)
        px, py = np.broadcast_arrays(px, py)
        who = np.broadcast_to(i[:, None, None], px.shape)[on]
        yield who, (px[on] + .5) / h, (py[on] + .5) / h, py[on] * w + px[on]


def _capture(D, o, h, w):
    """What the module's drop mesh adds up to: the bumps, the bumps times their radius, the strokes that feed the film"""
    out = np.zeros((3, h * w))
    if len(D):
        r, sp = np.cbrt(D[:, VOL]), np.hypot(D[:, VX], D[:, VY])
        e, an = np.exp(np.hypot(D[:, E1], D[:, E2])), .5 * np.arctan2(D[:, E2], D[:, E1])
        c, s = np.cos(an), np.sin(an)
        sag = np.minimum(.5, .28 * (r / (RC * o["size"])) ** 2 + .35 * sp) * (c * o["gx"] + s) / np.hypot(o["gx"], 1)
        q = 1.49 * r
        for i, x, y, k in _windows(D[:, X], D[:, Y], q * e * 1.25, h, w):
            dx, dy = (x - D[i, X]) / q[i], (y - D[i, Y]) / q[i]
            u, v = (c[i] * dx + s[i] * dy) / e[i], (c[i] * dy - s[i] * dx) * e[i]
            g = np.maximum(1 - u * u - (v / np.maximum(1 + 1.5 * sag[i] * u, .3)) ** 2, 0) ** 2
            out[0] += np.bincount(k, g, h * w)
            out[1] += np.bincount(k, g * r[i], h * w)
        M = np.flatnonzero(sp >= .03)
        if len(M):
            path, wd = max(.05, 1.5 * DT), .8 * r[M] / e[M]
            ex, ey = -path * D[M, VX], -path * D[M, VY]
            for i, x, y, k in _windows(D[M, X] + ex / 2, D[M, Y] + ey / 2, wd + np.hypot(ex, ey) / 2, h, w):
                dx, dy = x - D[M[i], X], y - D[M[i], Y]
                t = np.clip((dx * ex[i] + dy * ey[i]) / (ex[i] ** 2 + ey[i] ** 2), 0, 1)
                g = np.maximum(1 - ((dx - t * ex[i]) ** 2 + (dy - t * ey[i]) ** 2) / wd[i] ** 2, 0)
                out[2] += np.bincount(k, .35 * r[M[i]] * g, h * w)
    return np.moveaxis(out.reshape(3, h, w), 0, -1)


def _second(D, marks, h, w):
    """The module's second capture: comets on the running drops, and in alpha a disc where each drop landed"""
    s, sx, sy = m.comets(D, h, w)
    a = np.zeros(h * w)
    if len(marks):
        big = 3 * marks[:, 2]
        for i, x, y, k in _windows(marks[:, 0], marks[:, 1], big, h, w):
            g = np.maximum(1 - ((x - marks[i, 0]) ** 2 + (y - marks[i, 1]) ** 2) / big[i] ** 2, 0)
            a += np.bincount(k, g * (1 - marks[i, 3] / FLASH), h * w)
    return np.stack([sx / 4 + .5 * s, sy / 4 + .5 * s, s, a.reshape(h, w)], -1)


def _steer(st, src, land, slip):
    """The picture sets where drops land and where they let go, as makeSteering() of the script"""
    if not land and not slip:
        return np.ones((ROWS, ROWS)), None
    b = np.clip(m.pic(src), 0, 1)
    u = b if slip > 0 else 1 - b
    slick = 1 + abs(slip) * (np.clip(1.9 - 2.2 * u, .25, 1.9) - 1)
    likely = (b ** 6 if land > 0 else (1 - b) ** 2) + .001
    return slick, np.cumsum(likely) if land else None


def _shower(st, p, total):
    rng = st["rng"]
    n = min(60, int(p["rain"] * 9 / 16 * DT + rng.random()), RAIN_CAP - len(st["D"]))
    if n <= 0:
        return
    x, y, u = rng.random((3, n))
    if total is not None:
        by = rng.random(n) < abs(p["land"])
        k = np.minimum(np.searchsorted(total, rng.random(n) * total[-1]), ROWS * ROWS - 1)
        x, y = np.where(by, (k % ROWS + x) / ROWS, x), np.where(by, (k // ROWS + y) / ROWS, y)
    _land(st, x, y, .004 * p["size"] * (1 + 2.2 * u ** 5))


def _land(st, x, y, r):
    B = _drops(len(x))
    B[:, X], B[:, Y], B[:, VOL], B[:, SEED] = x, y, r ** 3, st["rng"].random(len(x))
    st["D"] = np.concatenate([st["D"], B])
    st["marks"] = np.concatenate([st["marks"], np.column_stack([x, y, r, np.zeros(len(x))])])[-1000:]


def init(ctx):
    n, rng = ctx.n, np.random.default_rng(ctx.seed)
    st = {"D": _drops(0), "marks": np.zeros((0, 4)), "rng": rng, "wet": np.zeros((ROWS, ROWS)), "glass": _uneven(ROWS, 1.2, 5),
          "tile": _uneven(256, .007 * 256, 9), "film": np.zeros((n, n)), "z": np.zeros((n, n)), "gust": 0., "wipe": 0., "at": None,
          "hold": np.array([0., 0., 1., .3])}
    x, y, u = rng.random((3, 260))                          # the glass is already wet; in the module it starts dry
    _land(st, x, y, ctx.params["size"] * (.004 + .016 * u ** 3))
    st["marks"] = np.zeros((0, 4))
    return st


def step(st, ctx):
    p, size, h = ctx.params, ctx.params["size"], ctx.n
    clear = ctx.event == "clear"
    if clear:
        st.update(D=_drops(0), marks=np.zeros((0, 4)), wipe=0., at=None)
        st["wet"][:], st["hold"][0] = 0, 0
    if ctx.event == "gust":
        st["gust"] = GUST
    if ctx.event == "finger":
        st["wipe"], st["at"] = WIPE, None
    o = {"mist": 1.2e-5 * p["rain"] * size, "dry": 1.2e-6 * size * size, "gx": p["wind"], "grip": p["grip"], "size": size}
    if st["gust"] > 0:
        st["gust"] = max(st["gust"] - DT, 0)
        o["gx"] += 3 * np.sqrt(max(np.sin(np.pi * (1 - st["gust"] / GUST)), 0))
    slick, total = _steer(st, ctx.src, p["land"], p["slip"])
    st["marks"][:, 3] += DT
    st["marks"] = st["marks"][st["marks"][:, 3] < FLASH]
    _shower(st, p, total)
    st["D"] = _step(st["D"], st["wet"], st["glass"], slick, o, DT)
    stroke = None
    if st["wipe"] > 0:                                      # the finger draws a wave from left to right
        t = 1 - st["wipe"] / WIPE
        x, y = .1 + .8 * t, .5 + .16 * np.sin(7 * t)
        x0, y0 = st["at"] or (x, y)
        st["D"] = _finger(st["D"], x0, y0, x, y, st["hold"], size)
        stroke, st["at"], st["wipe"] = (x0, y0, x, y, FINGER), (x, y), max(st["wipe"] - DT, 0)
        if st["wipe"] < 1e-6:
            st["wipe"], st["at"] = 0., None
            st["D"] = _lift(st["D"], x, y, st["hold"], size)
    cap = _capture(st["D"], o, h, h)
    st["film"] = m.film(st["film"], cap, st["tile"], DT, size, stroke, clear)
    st["z"] = m.water(cap, st["film"], st["tile"])
    return st


def render(st, ctx):
    show, viz = ctx.params["show"], ctx.viz
    if show in ("landings", "motion"):
        cap = _second(st["D"], st["marks"], ctx.n, ctx.n)
        return viz.tex_to_rgb(m.landings(cap)) if show == "landings" else viz.vec_to_rgb(m.motion(cap))
    seen, alone, bend = m.look3(ctx.src, st["z"], ctx.params["lens"], ctx.fixed["edge"])
    return viz.vec_to_rgb(bend) if show == "bend" else viz.tex_to_rgb(alone if show == "rain alone" else seen)


def info(st, ctx):
    return "%d drops, %d running" % (len(st["D"]), int(st["D"][:, RUN].sum()))
