"""rain_glass_spike.py -- rain on glass with trails, sagging drops and merged outlines, played. 2026-12-22, Claude, offline NumPy. Nothing in Max.
Idea: ideas/rain_on_glass.md. The earlier list (perfect circles, no trails): the rain part of ideas/moving_dots_spike.py. Method from model memory, not checked; no shader or page was opened.

MODEL (lengths in frame heights, 60 steps a second)
  List: each drop has a place, velocity, water (radius cubed), stretch (size and direction), a seed. Rain lands small drops; fine mist feeds the ones there; all dry slowly.
  Hold and slip: a drop holds until its pull (radius squared, times gravity plus gust) beats its grip. Grip varies by drop and by place, and is lower on a wet track (a coarse grid the script keeps).
  Running: it stretches, wanders with the glass, takes in what it touches, and leaves beads behind. A bead starts small and fills as the thin film around it drains in.
  Merging: water adds, the new drop starts stretched along the line between the two. Held drops keep their odd shape for seconds, running ones pull back fast.
  Drawing: every drop adds a smooth bump to one float texture (sum, and sum times radius). A threshold on the sum is the outline, so close drops join by a neck; fixed unevenness in the glass moves the threshold.
  Film: one feedback pass keeps the larger of its own thinning copy and a short stroke behind each running drop; uneven thinning breaks it up. It is a picture of the water waiting in the beads, not a second store.
  Light: the slope of the height moves the picture lookup (a strong lens: a small upside-down view). The glass between drops stays sharp.
WHERE IT LEAVES THE MAX DESIGN: (1) bumps are added, not drawn with the largest on top, so it needs additive blending into a float capture; (2) the pear shape needs a mesh with its own corners per drop, not one shared sprite;
  (3) the lookup uses smaller copies of the picture chosen by how much the drop shrinks it (mip levels), which a pix codebox does not have by itself; (4) landing by picture needs a small readback of the picture (64 x 36) to the script.
CONTROL: same list and same lens, but round bumps with the largest on top, no stretch, no beads, no film, even glass.

LIMITS, written before the first run
  D1 at 60, 250 and 600 drops a second, over the last 5 of 6 minutes: never over 2,000 drops, cover varies under 20% (std / mean), nothing not-a-number.
  D2 water: landed = ran off + dried + remains, within 0.1%.
  G1 each gesture is seen within 0.5 s (picture differs 10% from an untouched twin, rms / picture std) and G2 reaches 40% within 3 s; worst of 3 seeds.
     Drops cover only part of the picture, so alongside: the same difference as a share of what two unrelated panes give, and the share of wet area that differs. A twin with one drop nudged shows how much is only chaos.
  F1 a strip wiped by the finger is back to 70% of its cover within 20 s at 250 drops a second.
  S1 outlines: median misfit to the equal-area circle (1 - overlap / union), drops over 8 px radius at 720p, at least .12 and at least 3 times the control's.
  S2 one drop on dry glass leaves a joined trail at least 3 radii long while running, and that trail is in 3 or more pieces 2 s after it passed.
  T1 list step at 250 a second, compiled: median under 1 ms, 99% under 2 ms. (v8 will be slower; not timed.)
CHANGED AFTER A RUN (the limits above are untouched): run 1 used the drops' own print as the film, and each frame's print showed, so trails looked like feathers; now a stroke along the path.
  The finger's edge in the film was a hard step and drew a thin line; now a ramp. Landing by picture used brightness cubed, too weak to see; now to the 6th; the clip uses the dark parts, as drops on plain white cannot be seen. Drops the finger leaves in the control are now round too. Added alongside: S1 for lone drops, F1 held for 2 s, P (picture against cover).
GAPS, 2026-12-23 (.specify/stable/f_rain T001, T002; run `gaps`). Limits written before the first run:
  W1 a wider finger, same .7 s wipe: 10% of the picture changed within .5 s and 40% within 3 s, worst of 3 seeds (as G1, G2). W2 a wiped strip as wide as the finger is back to 70% of its cover within 20 s, 3 seeds (as F1). Radii .045 (the clip Matt saw), .07, .09, .12.
  E1 edge shading at full: over plain parts of the garage door and the white sky, drops change the picture (rms against the bare picture) at least twice as much as at Edge 0. E2 elsewhere that change grows by at most 10%. Half is reported.
     Plain: local spread under .04 within .03 of the height; elsewhere: over .08. Edge 0 is the version Matt saw, which already has a slight darkening on the steepest slopes.
  CHANGED after the first `gaps` run (limits untouched): EDGE .45 to .83; E1 had missed at 1.45 (door) and 1.75 (sky), then at .8 by a hair (door 1.997).
Run from the repo root: PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/rain_glass_spike.py numbers|clip
"""
import os, subprocess, sys, time
import numpy as np
from numba import njit, prange
from scipy.ndimage import gaussian_filter, label, find_objects
from PIL import Image, ImageDraw, ImageFont

LOOK = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "scratch/experiments/look")
WX, DT, CAP, RC, T0 = 16 / 9, 1 / 60, 6000, .024, .3          # width, step, list size, radius that runs on average glass, outline threshold
X, Y, VX, VY, VOL, FEED, E1, E2, SEED, RUN, DIST, AGE = range(12)
LANDED, OFF, DRIED = range(3)
EDGE = .83                                                    # darkening at Edge 1 on the steepest slope
GH, GW = 54, 96                                               # script's coarse grids: wet track, glass, picture


def noise(h, w, sig, seed):
    n = gaussian_filter(np.random.default_rng(seed).standard_normal((h, w)), sig, mode="wrap"); return (n / n.std()).clip(-2, 2)
GLASS = noise(GH, GW, 1.2, 5)


@njit
def rnd(D, i):
    D[i, SEED] = (D[i, SEED] * 997.13 + .61803) % 1.; return D[i, SEED]


@njit
def cell(x, y): return min(max(int(y * GH), 0), GH - 1), min(max(int(x / WX * GW), 0), GW - 1)


@njit
def step(D, m, land, mist, dry, gx, gy, wet, grip, water, acc):
    """One step. land: rows of x, y, radius, seed. water False = control (no beads, no stretch)."""
    for k in range(len(land)):
        if m < len(D): D[m] = 0.; D[m, X], D[m, Y], D[m, VOL], D[m, SEED] = land[k, 0], land[k, 1], land[k, 2] ** 3, land[k, 3]; acc[LANDED] += D[m, VOL]; m += 1
    ga = np.hypot(gx, gy) + 1e-9; ux, uy = gx / ga, gy / ga; n0 = m; wet *= 1 - DT / 4.
    for i in range(n0):
        d = D[i]; r = d[VOL] ** (1 / 3); g = mist * r * r * DT; d[VOL] += g; acc[LANDED] += g
        g = d[FEED] * min(1, DT / .35); d[FEED] -= g; d[VOL] += g
        g = min(dry * r * DT, d[VOL]); d[VOL] -= g; acc[DRIED] += g; r = d[VOL] ** (1 / 3); d[AGE] += DT
        a, b = cell(d[X], d[Y]); th = (1 + .25 * np.sin(6.28 * d[SEED]) * (d[RUN] == 0) + .18 * GLASS[a, b]) * (1 - .35 * min(wet[a, b], 1.)) * grip[a, b]; q = (r / RC) ** 2 * ga / max(th, .1)
        if d[RUN] == 0 and q > 1 and d[AGE] > .2: d[RUN] = 1; d[DIST] = 0
        elif d[RUN] == 1 and q < .45: d[RUN] = 0
        v = .9 * min(q - .3, 1.6) if d[RUN] else 0.; k = min(1, DT * (5. if d[RUN] else 12.)); tx, ty = v * ux, v * uy
        if d[RUN] and water:                                                      # wander: toward the wetter, smoother side
            px, py = -uy, ux; a1, b1 = cell(d[X] + 1.5 * r * ux + .03 * px, d[Y] + 1.5 * r * uy + .03 * py); a2, b2 = cell(d[X] + 1.5 * r * ux - .03 * px, d[Y] + 1.5 * r * uy - .03 * py)
            s = v * min(max(.5 * (wet[a1, b1] - wet[a2, b2]) - .35 * (GLASS[a1, b1] - GLASS[a2, b2]), -.6), .6); tx += s * px; ty += s * py
        d[VX] += (tx - d[VX]) * k; d[VY] += (ty - d[VY]) * k; sp = np.hypot(d[VX], d[VY])
        if sp < .002: d[VX] = d[VY] = 0.; sp = 0.
        d[X] += d[VX] * DT; d[Y] += d[VY] * DT
        if d[RUN]: wet[a, b] = min(wet[a, b] + 8 * DT, 1.)
        if not water: continue
        if sp > .05: s = min(.55, .7 * sp); c, z, tau = d[VX] / sp, d[VY] / sp, .1
        else: s = .1 * min((r / RC) ** 2, 1.5); c, z, tau = ux, uy, 3.
        d[E1] += (s * (c * c - z * z) - d[E1]) * min(1, DT / tau); d[E2] += (s * 2 * c * z - d[E2]) * min(1, DT / tau)
        if d[RUN] and sp > .05:                                                   # leave a bead every so often
            d[DIST] -= sp * DT
            if d[DIST] <= 0 and m < len(D):
                rb = r * (.16 + .2 * rnd(D, i)); d[DIST] = r * (1.1 + 1.8 * rnd(D, i)); o = D[m]; o[:] = 0.; vb = rb ** 3; d[VOL] -= vb; o[VOL], o[FEED] = .2 * vb, .8 * vb; j = (rnd(D, i) - .5) * .5 * r
                o[X] = d[X] - d[VX] / sp * 1.35 * (r + rb) - j * d[VY] / sp; o[Y] = d[Y] - d[VY] / sp * 1.35 * (r + rb) + j * d[VX] / sp; o[SEED] = rnd(D, i); m += 1
    # contacts: drops linked by grid cell, each cell against itself and half its neighbors
    R = D[:m, VOL] ** (1 / 3); big = R.max() if m else .01; cs = max(2 * big, .02); nx, ny = int((WX + .2) / cs) + 3, int(1.2 / cs) + 3; head = np.full((ny, nx), -1); nxt = np.full(m, -1); al = np.ones(m, np.bool_); tests = 0
    cx = np.empty(m, np.int64); cy = np.empty(m, np.int64)
    for i in range(m): cx[i] = min(max(int((D[i, X] + .1) / cs) + 1, 0), nx - 1); cy[i] = min(max(int((D[i, Y] + .1) / cs) + 1, 0), ny - 1); nxt[i] = head[cy[i], cx[i]]; head[cy[i], cx[i]] = i
    for i in range(m):
        for jy in range(max(cy[i] - 1, 0), min(cy[i] + 2, ny)):
            for jx in range(max(cx[i] - 1, 0), min(cx[i] + 2, nx)):
                j = head[jy, jx]
                while j >= 0:
                    if j > i and al[i] and al[j]:
                        tests += 1; dx, dy = D[j, X] - D[i, X], D[j, Y] - D[i, Y]; s = .95 * (R[i] + R[j]); q2 = dx * dx + dy * dy
                        if q2 < s * s:
                            a, b = (i, j) if D[i, VOL] >= D[j, VOL] else (j, i); va, vb = D[a, VOL], D[b, VOL]; f = vb / (va + vb)
                            if water and q2 > 1e-12: e = .5 * (R[b] / R[a]) ** 2; q1 = 1 / q2; D[a, E1] = (1 - f) * D[a, E1] + f * D[b, E1] + e * (dx * dx - dy * dy) * q1; D[a, E2] = (1 - f) * D[a, E2] + f * D[b, E2] + e * 2 * dx * dy * q1; l = np.hypot(D[a, E1], D[a, E2]); z = min(1., .6 / max(l, 1e-9)); D[a, E1] *= z; D[a, E2] *= z
                            for c in (X, Y, VX, VY): D[a, c] = (1 - f) * D[a, c] + f * D[b, c]
                            D[a, VOL] = va + vb; D[a, FEED] += D[b, FEED]; D[a, RUN] = max(D[a, RUN], D[b, RUN]); D[a, AGE] = max(D[a, AGE], D[b, AGE]); R[a] = D[a, VOL] ** (1 / 3); al[b] = False
                    j = nxt[j]
    c = 0
    for i in range(m):
        if not al[i]: continue
        r = R[i]; w = D[i, VOL] + D[i, FEED]
        if D[i, Y] - r > 1 or D[i, Y] + r < -.02 or D[i, X] - r > WX or D[i, X] + r < 0: acc[OFF] += w
        elif D[i, VOL] < 1e-9 and D[i, FEED] < 1e-9: acc[DRIED] += w
        else:
            if c != i: D[c] = D[i]
            c += 1
    return c, tests


@njit
def finger(D, m, x0, y0, x1, y1, R, st, acc):
    """Sweep drops under the finger into st[0] (held water); let it go as drops along both edges. st[1] distance to the next one, st[2] side, st[3] seed. Lifted: x1 < 0."""
    if x1 < 0:                                                                    # lifted: what is left drips off below it
        n = 0
        while st[0] > 1e-9 and m < len(D) and n < 6: v = min(st[0], (.02) ** 3) if n < 5 else st[0]; D[m] = 0.; D[m, X], D[m, Y], D[m, VOL], D[m, SEED] = x0 + (n - 2.5) * .3 * R, y0 + R * (.9 + .15 * (n % 2)), v, (st[3] + .37 * n) % 1.; st[0] -= v; m += 1; n += 1
        return m
    dx, dy = x1 - x0, y1 - y0; L = np.hypot(dx, dy); c = 0
    for i in range(m):
        t = 0. if L < 1e-9 else min(max(((D[i, X] - x0) * dx + (D[i, Y] - y0) * dy) / (L * L), 0.), 1.); d = np.hypot(D[i, X] - x0 - t * dx, D[i, Y] - y0 - t * dy)
        if d < R + .3 * D[i, VOL] ** (1 / 3): st[0] += D[i, VOL] + D[i, FEED]
        else:
            if c != i: D[c] = D[i]
            c += 1
    m = c; st[1] -= L
    if L > 1e-9 and st[1] <= 0 and st[0] > (.006) ** 3 and m < len(D):
        v = min(max(.3 * st[0], min(st[0], .009 ** 3)), .026 ** 3); r = v ** (1 / 3); st[2] = -st[2]; st[3] = (st[3] * 997.13 + .618) % 1.; o = (R + r * 1.1) * st[2]
        D[m] = 0.; D[m, X], D[m, Y], D[m, VOL], D[m, SEED] = x1 - dy / L * o, y1 + dx / L * o, v, st[3]; D[m, E1] = .3 * (dx * dx - dy * dy) / L ** 2; D[m, E2] = .6 * dx * dy / L ** 2; m += 1; st[0] -= v; st[1] = .02 + .05 * st[3]
    return m


@njit
def strokes(D, m, film):
    """The film left by each running drop: a round-ended stroke from where it was three steps ago, .8 of its radius to each side."""
    H, W = film.shape
    for i in range(m):
        vx, vy = D[i, VX], D[i, VY]; sp = np.hypot(vx, vy)
        if sp < .03: continue
        r = D[i, VOL] ** (1 / 3); w = .8 * r * np.exp(-np.hypot(D[i, E1], D[i, E2])); x1, y1 = D[i, X], D[i, Y]; dx, dy = -3 * DT * vx, -3 * DT * vy; q = dx * dx + dy * dy
        for y in range(max(int((min(y1, y1 + dy) - w) * H), 0), min(int((max(y1, y1 + dy) + w) * H) + 2, H)):
            for x in range(max(int((min(x1, x1 + dx) - w) * H), 0), min(int((max(x1, x1 + dx) + w) * H) + 2, W)):
                u, v = (x + .5) / H - x1, (y + .5) / H - y1; t = min(max((u * dx + v * dy) / q, 0.), 1.); k = ((u - t * dx) ** 2 + (v - t * dy) ** 2) / (w * w)
                if k < 1: film[y, x] = max(film[y, x], .35 * r * (1 - k))


@njit
def splat(D, m, S, G, gx, gy, water):
    """Add each drop's bump: S the sum, G the sum times radius. Control: largest height on top, in S."""
    H, W = S.shape; S[:] = 0; G[:] = 0; ga = np.hypot(gx, gy) + 1e-9
    for i in range(m):
        r = D[i, VOL] ** (1 / 3); cx, cy = D[i, X] * H - .5, D[i, Y] * H - .5; q = 1.49 * r * H if water else r * H; l = np.hypot(D[i, E1], D[i, E2]) if water else 0.; e = np.exp(l); an = .5 * np.arctan2(D[i, E2], D[i, E1]); c, s = np.cos(an), np.sin(an); dn = (c * gx + s * gy) / ga; sp = np.hypot(D[i, VX], D[i, VY])
        sag = min(.5, .28 * (r / RC) ** 2 + .35 * sp) * dn if water else 0.; b = q * e * 1.25 + 1
        for y in range(max(int(cy - b), 0), min(int(cy + b) + 2, H)):
            for x in range(max(int(cx - b), 0), min(int(cx + b) + 2, W)):
                dx, dy = (x - cx) / q, (y - cy) / q
                if not water:
                    k = dx * dx + dy * dy
                    if k < 1: S[y, x] = max(S[y, x], r * (1 - k)); G[y, x] = 1
                    continue
                u, v = (c * dx + s * dy) / e, (-s * dx + c * dy) * e; v /= max(1 + sag * u * 1.5, .3); k = u * u + v * v    # wider at the low end
                if k < 1: w = (1 - k) ** 2; S[y, x] += w; G[y, x] += w * r


@njit(parallel=True)
def height(S, G, film, rough, water, h):
    H, W = S.shape; q0 = np.sqrt(T0)
    for y in prange(H):
        for x in range(W):
            if not water: p = 0.; h[y, x] = S[y, x]; continue
            f = max(film[y, x] - DT * (1.2 * film[y, x] + .004 * (1 + .45 * rough[y, x])), 0.); p = 0.
            if S[y, x] > .05: z = q0 + .05 * rough[y, x]; p = min(max((np.sqrt(S[y, x]) - z) / (1 - z), 0.), 1.3) * G[y, x] / S[y, x]
            film[y, x] = f; h[y, x] = max(p, f)


@njit
def tap(P, y, x, c):
    h, w = P.shape[0], P.shape[1]; y = abs(y); x = abs(x); y = y if y <= h - 1 else max(2 * (h - 1) - y, 0.); x = x if x <= w - 1 else max(2 * (w - 1) - x, 0.); a, b = int(y), int(x); fy, fx = y - a, x - b; a1, b1 = min(a + 1, h - 1), min(b + 1, w - 1)
    return (P[a, b, c] * (1 - fx) + P[a, b1, c] * fx) * (1 - fy) + (P[a1, b, c] * (1 - fx) + P[a1, b1, c] * fx) * fy


@njit(parallel=True)
def light(h, P0, P1, P2, P3, P4, out, edge=0.):
    H, W = h.shape; F = .13; P = (P0, P1, P2, P3, P4); ox = np.zeros((H, W), np.float32); oy = np.zeros((H, W), np.float32)
    for y in prange(H):
        for x in range(W):
            if h[y, x] > 0:
                gx = (h[y, min(x + 1, W - 1)] - h[y, max(x - 1, 0)]) * H / 2; gy = (h[min(y + 1, H - 1), x] - h[max(y - 1, 0), x]) * H / 2; l = np.hypot(gx, gy); k = 1.3 / (1 + .3 * l); ox[y, x] = gx * k; oy[y, x] = gy * k   # steep edges bend less than in proportion
    for y in prange(H):
        for x in range(W):
            if h[y, x] <= 0:
                for c in range(3): out[y, x, c] = P0[y, x, c]
                continue
            x1, x0, y1, y0 = min(x + 1, W - 1), max(x - 1, 0), min(y + 1, H - 1), max(y - 1, 0)
            j = 1 + F * H * .5 * max(np.hypot(ox[y, x1] - ox[y, x0], oy[y, x1] - oy[y, x0]), np.hypot(ox[y1, x] - ox[y0, x], oy[y1, x] - oy[y0, x])); lv = min(max(np.log2(j) - .7, 0.), 3.999); n = int(lv); f = lv - n
            sy, sx = y + F * H * oy[y, x], x + F * H * ox[y, x]; a = min(h[y, x] * H / 1.5, 1.); e = np.hypot(ox[y, x], oy[y, x]); dim = 1 - .3 * min(max((e - 1.2) / .8, 0.), 1.)
            z = min(max((e - .5) / 1.5, 0.), 1.); dim *= 1 - edge * EDGE * z * z * (3 - 2 * z)              # Edge: darker where the water is steep, so near the outline
            for c in range(3):
                v = 0.
                for q in range(2):
                    L = P[n + q]; s = 2. ** (n + q); w = f if q else 1 - f
                    if w > 0: v += w * tap(L, (sy + .5) / s - .5, (sx + .5) / s - .5, c)
                out[y, x, c] = P0[y, x, c] * (1 - a) + a * v * dim


def pyramid(p):
    L = [p]
    for _ in range(4): p = L[-1]; p = p[:p.shape[0] // 2 * 2, :p.shape[1] // 2 * 2]; L.append(((p[::2, ::2] + p[1::2, ::2] + p[::2, 1::2] + p[1::2, 1::2]) / 4).astype(np.float32))
    return L
def coarse(p): g = p.mean(2); return np.asarray(Image.fromarray(g).resize((GW, GH), Image.BOX))


class Pane:
    def __init__(s, seed=0, H=360, water=True):
        s.D = np.zeros((CAP, 12)); s.m = 0; s.acc = np.zeros(3); s.wet = np.zeros((GH, GW)); s.grip = np.ones((GH, GW)); s.rng = np.random.default_rng(seed); s.water = water; s.rate, s.gx, s.gy = 250., 0., 1.; s.where = None; s.hold = np.array([0., 0., 1., .3]); s.at = None; s.tests = 0; s.edge = 0.
        W = H * 16 // 9; s.S, s.G, s.film, s.h = (np.zeros((H, W), np.float32) for _ in range(4)); s.rough = noise(H, W, .007 * H, 9).astype(np.float32); s.out = np.zeros((H, W, 3), np.float32)
    def step(s):
        u = s.rng.random((60, 5)); n = min(int(s.rate * DT + u[0, 4]), 60); u = u[:n]                       # the same random numbers whatever is played
        x, y = u[:, 0] * WX, u[:, 1]
        if s.where is not None: c = np.cumsum(s.where.ravel()); k = np.minimum(np.searchsorted(c, u[:, 0] * c[-1]), GH * GW - 1); x, y = (k % GW + u[:, 1]) / GW * WX, (k // GW + u[:, 4]) / GH
        s.m, s.tests = step(s.D, s.m, np.column_stack([x, y, .004 * (1 + 2.2 * u[:, 2] ** 5), u[:, 3]]), 1.2e-5 * s.rate, 1.2e-6, s.gx, s.gy, s.wet, s.grip, s.water, s.acc)
    def touch(s, x, y, R=.045):
        """Finger at x, y this step, or None when lifted. Also wipes the film."""
        if x is None:
            if s.at: s.m = finger(s.D, s.m, *s.at, -1., -1., R, s.hold, s.acc)
            s.at = None; return
        x0, y0 = s.at or (x, y); s.m = finger(s.D, s.m, x0, y0, x, y, R, s.hold, s.acc); s.at = (x, y); H, W = s.h.shape; yy, xx = np.ogrid[:H, :W]; yy, xx = yy / H, xx / H; dx, dy = x - x0, y - y0; t = np.clip(((xx - x0) * dx + (yy - y0) * dy) / (dx * dx + dy * dy + 1e-12), 0, 1); np.minimum(s.film, .02 * np.clip(np.hypot(xx - x0 - t * dx, yy - y0 - t * dy) - R, 0, .045) / .045, out=s.film, casting='unsafe')
    def draw(s): splat(s.D, s.m, s.S, s.G, s.gx, s.gy, s.water); strokes(s.D, s.m, s.film) if s.water else None; height(s.S, s.G, s.film, s.rough, s.water, s.h); return s.h
    def view(s, pyr): s.draw(); light(s.h, *pyr, s.out, s.edge); return s.out
    def cover(s, x0=0, x1=WX, y0=0, y1=1): d = s.D[:s.m]; k = (d[:, X] >= x0) & (d[:, X] < x1) & (d[:, Y] >= y0) & (d[:, Y] < y1); return float(np.pi * (d[k, VOL] ** (2 / 3)).sum() / (x1 - x0) / (y1 - y0))
    def water_error(s): d = s.D[:s.m]; return abs(s.acc[LANDED] - s.acc[OFF] - s.acc[DRIED] - d[:, VOL].sum() - d[:, FEED].sum() - s.hold[0]) / s.acc[LANDED]


def read(name, w, h, start=0, n=1e9):
    p = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-ss", str(start), "-i", f"{LOOK}/{name}.mp4", "-vf", f"scale={w}:{h}", "-r", "30", "-frames:v", str(int(n)), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE); k = 0
    while k < n and len(b := p.stdout.read(w * h * 3)) == w * h * 3: yield (np.frombuffer(b, np.uint8).reshape(h, w, 3) / np.float32(255)); k += 1
    p.stdout.close(); p.terminate()
bright = lambda p: coarse(p) ** 6 + .001                                       # where drops land
dark = lambda p: (1 - coarse(p)).clip(0, 1) ** 2 + .001                        # the other way round, for the crane on white
slick = lambda p: np.clip(1.9 - 2.2 * coarse(p), .25, 1.9)                     # grip: bright lets go, dark holds


def misfit(h, H, D=None):
    """With D: only outlines that hold one drop."""
    lab, n = label(h); out = []
    if D is not None: q = lab[(D[:, Y] * H).astype(int).clip(0, H - 1), (D[:, X] * H).astype(int).clip(0, h.shape[1] - 1)]; many = np.bincount(q, minlength=n + 1)
    for k, b in enumerate(find_objects(lab)):
        a = lab[b] == k + 1; A = a.sum(); r = np.sqrt(A / np.pi)
        if D is not None and many[k + 1] != 1: continue
        if r < 8 * H / 720 or b[0].start == 0 or b[1].start == 0 or b[0].stop == h.shape[0] or b[1].stop == h.shape[1]: continue
        y, x = np.nonzero(a); c = (y - y.mean()) ** 2 + (x - x.mean()) ** 2 <= r * r; i = c.sum(); out.append(1 - i / (2 * A - i))
    return out


def numbers():
    ok = lambda b: "ok  " if b else "MISS"; t00 = time.time(); w = Pane(); [w.step() for _ in range(5)]
    for rate in (60, 250, 600):
        s = Pane(1); s.rate = rate; R, ms = [], []
        for i in range(360 * 60):
            t = time.perf_counter(); s.step(); ms.append(1000 * (time.perf_counter() - t))
            if i % 30 == 29: R.append((s.m, s.cover(), (s.D[:s.m, RUN] > 0).sum(), s.tests))
        r = np.array(R)[120:]; cv = r[:, 1].std() / r[:, 1].mean(); fin = np.isfinite(s.D[:s.m]).all(); a = s.acc / s.acc[0]; lo, hi = np.percentile(ms, (50, 99))
        print(f"D1 {ok(r[:, 0].max() <= 2000 and cv < .2 and fin)} rate {rate}: drops {r[:, 0].min():.0f} to {r[:, 0].max():.0f}, cover {100 * r[:, 1].mean():.1f}% varying {100 * cv:.0f}%, running {r[:, 2].mean():.1f} (none in {100 * (r[:, 2] == 0).mean():.0f}% of looks), finite {fin}\nD2 {ok(s.water_error() < 1e-3)} error {100 * s.water_error():.2g}%; ran off {100 * a[1]:.0f}%, dried {100 * a[2]:.0f}% of the water\nT1 {ok(lo < 1 and hi < 2) if rate == 250 else '    '} list step {lo:.2f} ms median, {hi:.2f} ms 99%, {r[:, 3].mean():.0f} contact tests", flush=True)
    M = {}
    for water in (True, False):
        E, E1_ = [], []
        for sd in range(3):
            s = Pane(sd, 720, water); [s.step() for _ in range(1500)]
            for i in range(600):
                s.step(); s.draw()
                if i % 120 == 119: k = s.S > T0 if water else s.h > 0; E += misfit(s.h > .0006 if water else k, 720); E1_ += misfit(k, 720, s.D[:s.m])
        M[water] = np.median(E); print(f"S1 {'new' if water else 'control'}: misfit to a circle, median {M[water]:.3f}, 10 to 90% {np.percentile(E, 10):.3f} to {np.percentile(E, 90):.3f}, {len(E)} drops; lone drops without film {np.median(E1_):.3f} ({len(E1_)})")
    print(f"S1 {ok(M[True] >= .12 and M[True] >= 3 * M[False])} {M[True] / M[False]:.1f} times the control")
    for r0 in (.03, .036):
        s = Pane(0, 720); s.rate = 0; s.D[0] = 0; s.D[0, [X, Y, VOL, SEED, AGE]] = .9, .08, r0 ** 3, .3, 1.; s.m = 1; best = 0.; pieces = None; band = None
        for i in range(480):
            s.step(); s.draw(); d = s.D[:s.m]; k = int(d[:, VOL].argmax()) if s.m else 0
            lab, n = label(s.h > .0004); y, x = int(d[k, Y] * 720), int(d[k, X] * 720)
            if d[k, RUN] and 0 <= y < 720 and lab[y, min(x, 1279)]: yy = np.nonzero((lab == lab[y, min(x, 1279)]).any(1))[0]; best = max(best, (d[k, Y] - yy.min() / 720) / r0 - 1.3)
            if band is None and d[k, Y] > .4: band, when = True, i
            if band and i == when + 120: pieces = len({v for v in np.unique(lab[int(.12 * 720):int(.4 * 720)]) if v})
        print(f"S2 {ok(best >= 3 and (pieces or 0) >= 3)} one drop, radius {r0}: joined trail {best:.1f} radii; pieces between .12 and .40 of the height 2 s after passing: {pieces}")
    for sd in range(3):
        s = Pane(sd); C = []
        for i in range(2400): s.step(); C.append(s.cover(.3, 1.5, .455, .545)) if i > 1200 else None
        c0 = np.mean(C); back = None; low = 9; Z = []
        for i in range(40): s.step(); s.touch(.2 + 1.4 * i / 39, .5)
        s.touch(None, None)
        for i in range(2400):
            s.step(); c = s.cover(.3, 1.5, .455, .545); low = min(low, c); Z.append(c)
            if back is None and c >= .7 * c0: back = i / 60
        z = np.convolve(Z, np.ones(120) / 120, 'valid') >= .7 * c0; held = (np.argmax(z) + 119) / 60 if z.any() else 99
        print(f"F1 {ok(back is not None and back <= 20)} seed {sd}: strip cover {100 * c0:.0f}%, lowest after the wipe {100 * low:.1f}%, back to 70% in {back and round(back, 1)} s, as a 2 s mean {held:.1f} s", flush=True)
    p = next(read("handheld", 640, 360, 23.5, 1)); g = coarse(p); lo, hi = np.percentile(g, (33, 67)); C = {}
    for n, w_ in (("anywhere", None), ("on the bright", bright(p)), ("on the dark", dark(p))):
        s = Pane(2); s.where = w_; s.rate = 450; C[n] = np.zeros(2)
        for i in range(2400):
            s.step()
            if i > 600 and i % 20 == 0: d = s.D[:s.m]; a = g[(d[:, Y] * GH).astype(int).clip(0, GH - 1), (d[:, X] / WX * GW).astype(int).clip(0, GW - 1)]; ar = np.pi * d[:, VOL] ** (2 / 3); C[n] += ar[a >= hi].sum() / (g >= hi).sum(), ar[a <= lo].sum() / (g <= lo).sum()
        print(f"P  crane picture, landing {n}: cover in the bright third is {C[n][0] / C[n][1]:.1f} times the dark third's")
    vid = [pyramid(p) for p in read("source", 640, 360, 0, 150)]; maps = [bright(v[0]) for v in vid]; slk = [slick(v[0]) for v in vid]
    def act(n, s, i):
        if n == "rain 100 to 600": s.rate = 600
        if n == "rain 250 to 0": s.rate = 0
        if n == "gust right 2.5": s.gx = 2.5
        if n == "wipe across, .7 s": s.touch(.2 + 1.4 * i / 41, .45 + .1 * np.sin(i / 6)) if i < 42 else s.touch(None, None)
        if n == "picture lands drops": s.where = maps[min(60 + i // 2, 149)]
        if n == "picture lets drops go": s.grip = slk[min(60 + i // 2, 149)]
        if n == "(one drop nudged)" and i == 0: s.D[s.m // 2, X] += .002
    V = lambda s, i: s.view(vid[min(60 + i // 2, 149)]).copy(); rms = lambda a, b: float(np.sqrt(((a - b) ** 2).mean()))
    top = {}
    for r0 in (100, 250):
        q = []
        for sd in range(3):
            a, b = Pane(sd), Pane(sd + 50); a.rate = b.rate = r0
            for i in range(1500): a.step(); b.step(); (a.draw(), b.draw()) if i > 1400 else None
            va, vb = V(a, 0), V(b, 0); q.append(rms(va, vb) / va.std())
        top[r0] = np.mean(q); print(f"G  two unrelated panes at rate {r0} differ by {100 * top[r0]:.0f}% of the picture's std")
    for n in ("rain 100 to 600", "rain 250 to 0", "gust right 2.5", "wipe across, .7 s", "picture lands drops", "picture lets drops go", "(one drop nudged)"):
        Q = []
        for sd in range(3):
            P = [Pane(sd), Pane(sd)]; r0 = 100 if "100" in n else 250; d, e = [], []
            for s in P:
                s.rate = r0
                for i in range(1500): s.step(); s.draw() if i > 1400 else None
            for i in range(180):
                act(n, P[1], i); [s.step() for s in P]; a, b = V(P[0], i), V(P[1], i); d.append(rms(a, b) / a.std()); ka, kb = P[0].h > .0006, P[1].h > .0006; e.append((ka ^ kb).sum() / max((ka | kb).sum(), 1))
            d = np.array(d); Q.append(((np.argmax(d > .1) + 1) / 60 if (d > .1).any() else 99, d.max(), e[29], max(e)))
        q = np.array(Q); f, g = q[:, 0].max(), q[:, 1].min(); print(f"G1 {ok(f <= .5)} G2 {ok(g >= .4)} {n:22} 10% after {f:5.2f} s; most in 3 s {100 * g:.0f}% ({100 * g / top[r0]:.0f}% of unrelated panes); wet area that differs {100 * q[:, 2].min():.0f}% at .5 s, {100 * q[:, 3].min():.0f}% at most", flush=True)
    print(f"total {time.time() - t00:.0f} s")


def gaps():
    ok = lambda b: "ok  " if b else "MISS"; rms = lambda a, b: float(np.sqrt(((a - b) ** 2).mean()))
    vid = [pyramid(p) for p in read("source", 640, 360, 0, 150)]; V = lambda s, i: s.view(vid[min(60 + i // 2, 149)]).copy()
    for R in (.045, .07, .09, .12):
        Q, B = [], []
        for sd in range(3):
            P = [Pane(sd), Pane(sd)]; d = []
            for s in P:
                for i in range(1500): s.step(); s.draw() if i > 1400 else None
            for i in range(180):
                P[1].touch(.2 + 1.4 * i / 41, .45 + .1 * np.sin(i / 6), R) if i < 42 else P[1].touch(None, None, R)
                [s.step() for s in P]; a, b = V(P[0], i), V(P[1], i); d.append(rms(a, b) / a.std())
            d = np.array(d); Q.append(((np.argmax(d > .1) + 1) / 60 if (d > .1).any() else 99, d.max(), P[1].water_error()))
            s = Pane(sd); C = []; y0, y1 = .5 - R, .5 + R
            for i in range(2400): s.step(); C.append(s.cover(.3, 1.5, y0, y1)) if i > 1200 else None
            for i in range(40): s.step(); s.touch(.2 + 1.4 * i / 39, .5, R)
            s.touch(None, None, R); back = 99; low = 9; Z = []
            for i in range(2400):
                s.step(); c = s.cover(.3, 1.5, y0, y1); low = min(low, c); Z.append(c)
                if back == 99 and c >= .7 * np.mean(C): back = i / 60
            z = np.convolve(Z, np.ones(120) / 120, 'valid') >= .7 * np.mean(C); B.append((back, (np.argmax(z) + 119) / 60 if z.any() else 99, low / np.mean(C)))
        q, b = np.array(Q), np.array(B)
        print(f"W1 {ok(q[:, 0].max() <= .5 and q[:, 1].min() >= .4)} radius {R}: 10% after {q[:, 0].max():.2f} s, most in 3 s {', '.join(f'{100 * v:.0f}%' for v in q[:, 1])}; water error {100 * q[:, 2].max():.2g}%\nW2 {ok(b[:, 0].max() <= 20)} back to 70% in {b[:, 0].max():.1f} s at worst, as a 2 s mean {b[:, 1].max():.1f} s; lowest {100 * b[:, 2].min():.0f}% of usual cover", flush=True)
    for name, at in (("garage door", 12.6), ("white sky", 22.9)):
        p = next(read("handheld", 1280, 720, at, 1)); L = pyramid(p); g = p.mean(2); sg = .03 * 720; sd_ = np.sqrt(np.maximum(gaussian_filter(g * g, sg) - gaussian_filter(g, sg) ** 2, 0)); flat, rest = sd_ < .04, sd_ > .08; T = {}
        s = Pane(4, 720)
        for i in range(1500): s.step(); s.draw() if i > 1300 else None
        for e in (0., .5, 1.): s.edge = e; v = s.out; light(s.h, *L, v, e); T[e] = rms(v[flat], p[flat]), rms(v[rest], p[rest])
        f, o = [T[1.][k] / T[0.][k] for k in (0, 1)]
        print(f"E1 {ok(f >= 2)} {name}: plain part ({100 * flat.mean():.0f}% of the frame) changes {f:.2f} times as much at full, {T[.5][0] / T[0.][0]:.2f} at half (rms {T[0.][0]:.4f}, {T[.5][0]:.4f}, {T[1.][0]:.4f})\nE2 {ok(o <= 1.1)} elsewhere ({100 * rest.mean():.0f}%) {o:.2f} times at full, {T[.5][1] / T[0.][1]:.2f} at half", flush=True)


def edges():
    """Stills: Edge 0, half and full, side by side, over both plain pictures."""
    for name, at in (("door", 12.6), ("sky", 22.9)):
        L = pyramid(next(read("handheld", 1280, 720, at, 1))); s = Pane(4, 720)
        for i in range(1500): s.step(); s.draw() if i > 1300 else None
        v = []
        for e in (0., .5, 1.): light(s.h, *L, s.out, e); v.append(s.out[60:560, 60:560] if name == "door" else s.out[200:700, 0:500]); v[-1] = v[-1].copy()
        Image.fromarray((255 * np.hstack(v)).clip(0, 255).astype(np.uint8)).save(f"{LOOK}/_rain_edge_{name}.png")


def gapclip():
    """T003: four finger widths at once, then Edge at none, half and full."""
    H, W = 720, 1280; font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 24)
    ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", "60", "-i", "-", "-pix_fmt", "yuv420p", "-crf", "18", "-preset", "fast", f"{LOOK}/rain_gaps.mp4"], stdin=subprocess.PIPE)
    def put(im, labels):
        q = Image.fromarray((255 * im).clip(0, 255).astype(np.uint8)); dr = ImageDraw.Draw(q)
        for x, y, t in labels: dr.rectangle((x, y, x + 20 + dr.textlength(t, font=font), y + 36), fill=(0, 0, 0)); dr.text((x + 10, y + 5), t, fill=(255, 255, 255), font=font)
        ff.stdin.write(q.tobytes())
    hand = lambda t0, n: (lambda L: lambda k: L[k % (2 * n - 2) if k % (2 * n - 2) < n else 2 * n - 2 - k % (2 * n - 2)])([pyramid(p) for p in read("handheld", W, H, t0, n)])
    birds = [pyramid(p) for p in read("source", W, H, 0, 270)]; RR = (.045, .07, .09, .12); P = [Pane(4, H) for _ in RR]
    for s in P: s.rate = 300; [s.step() for _ in range(1200)]
    for i in range(14 * 60):
        t = i / 60; f = (None, None)
        if 1 <= t < 1.8: f = (.15 + 1.45 * (t - 1) / .8, .3)
        elif 2.6 <= t < 5: f = (.2 + 1.4 * (t - 2.6) / 2.4, .62 + .2 * np.sin(9 * (t - 2.6)))
        elif 9 <= t < 11: z = 6.8 * (t - 9) / 2; f = (.89 + .28 * np.sin(z), .5 - .28 * np.cos(z))
        v = []
        for s, R in zip(P, RR): s.step(); s.touch(*f, R); v.append(pyramid(s.view(birds[(i // 2) % 270]))[1].copy())
        put(np.vstack([np.hstack(v[:2]), np.hstack(v[2:])]), [(640 * (k % 2), 360 * (k // 2), n) for k, n in enumerate(("Finger .045 (the clip you saw)", ".07", ".09 (passes)", ".12 (passes)"))])
    for at, n, x0 in ((12.6, 95, 0), (22.9, 110, 0)):
        pic_ = hand(at, n); s = Pane(4, H); s.rate = 300
        for i in range(1200): s.step(); s.draw() if i > 1000 else None
        for i in range(9 * 60):
            s.step(); L = pic_(i // 2); s.edge = 0.; v = [s.view(L)[:, 427:853].copy()]
            for e in (.5, 1.): light(s.h, *L, s.out, e); v.append(s.out[:, 427:853].copy())
            im = np.hstack(v + [v[-1][:, :2]]); im[:, 425:427] = im[:, 851:853] = 1; put(im, [(0, 0, "Edge none (as you saw)"), (427, 0, "Edge half"), (853, 0, "Edge full")])
    ff.stdin.close(); ff.wait()


SECTIONS = [(0, "Steady rain on the glass"), (9, "Rain hard..."), (15, "...and stop"), (20, "Gusts: right, left, right"), (31, "A finger wipes the pane, and it fills again"), (45, "Left: old round drops, no trails.  Right: new"), (57, "The picture decides where drops land: dry pane, rain only on the crane"), (69, "The picture decides where drops let go: bright parts are slick"), (80, None)]
def clip(only=None):
    """only: list of seconds; saves stills there and no video."""
    H, W = 720, 1280; font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 26); T = SECTIONS[-1][0]; a, b = Pane(4, H), Pane(4, H, False)
    birds = list(read("source", W, H, 0, 270)); flower = list(read("source", W, H, 10, 290)); hand = list(read("handheld", W, H, 12.6, 95)); crane = list(read("handheld", W, H, 22.9, 110)); pp = lambda L, k: L[k % (2 * len(L) - 2) if k % (2 * len(L) - 2) < len(L) else 2 * len(L) - 2 - k % (2 * len(L) - 2)]
    if not only: ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", "60", "-i", "-", "-pix_fmt", "yuv420p", "-crf", "18", "-preset", "fast", f"{LOOK}/rain_glass.mp4"], stdin=subprocess.PIPE)
    for _ in range(1200): a.step(); b.step()
    for i in range(T * 60):
        if i == 57 * 60: a = Pane(8, H)                                             # a dry pane, so the landing pattern shows
        t = i / 60; name = [n for t0, n in SECTIONS if t0 <= t][-1]; k = i // 2
        p = pp(birds, k) if t < 20 else pp(flower, k) if t < 31 else pp(hand, k) if t < 45 else pp(birds, k) if t < 57 else pp(crane, k) if t < 69 else pp(flower, k)
        for s in (a, b):
            s.rate = 250 if t < 9 else 900 if t < 15 else 0 if t < 20 else 500 if 45 <= t < 57 else 300; s.gx, s.gy, s.where, s.grip = 0., 1., None, np.ones((GH, GW))
            if 20 <= t < 31 or 51 <= t < 55: q = (t - 20) % 3.6 if t < 31 else t - 51; s.gx = (2.6 if t < 23.6 or t > 27.2 else -2.6) * (np.sin(np.pi * min(q / 2.2, 1)) ** .5 if q < 2.2 else 0)
            if 57 <= t < 69: s.where, s.rate = dark(p), 450
            if t >= 69: s.grip, s.rate = slick(p), 400
        f = (None, None)
        if 32 <= t < 32.8: f = (.15 + 1.45 * (t - 32) / .8, .3)
        elif 33.6 <= t < 36: f = (.2 + 1.4 * (t - 33.6) / 2.4, .62 + .2 * np.sin(9 * (t - 33.6)))
        elif 40 <= t < 42: z = 6.8 * (t - 40) / 2; f = (.89 + .28 * np.sin(z), .5 - .28 * np.cos(z))
        for s in ((a, b) if t < 57 else (a,)): s.step(); s.touch(*f)
        L = pyramid(p); im = a.view(L)
        if 45 <= t < 57: v = b.view(L); im = np.hstack([v[:, 320:960], im[:, 320:960]]); im[:, 639:641] = 1
        if only and not any(abs(t - o) < 1e-6 for o in only): continue
        q = Image.fromarray((255 * im).clip(0, 255).astype(np.uint8)); dr = ImageDraw.Draw(q); dr.rectangle((0, 0, 24 + dr.textlength(name, font=font), 42), fill=(0, 0, 0)); dr.text((12, 7), name, fill=(255, 255, 255), font=font)
        if only: q.save(f"{LOOK}/_rain_{t:05.1f}.png")
        else: ff.stdin.write(q.tobytes())
    if not only: ff.stdin.close(); ff.wait()


if __name__ == "__main__":
    for k in sys.argv[1:] or ["numbers"]: clip([float(v) for v in k[7:].split(",")]) if k.startswith("stills=") else {"numbers": numbers, "clip": clip, "gaps": gaps, "edges": edges, "gapclip": gapclip}[k]()
