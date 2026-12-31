"""moving_dots_spike.py -- do dots kept as a list stay coherent while the picture changes? (2026-12-22, Claude, offline; methods from model memory)
  relax   dots spread by a picture (weighted Lloyd), one pass per frame          ideas/seed_distribution_beyond_grid.md
  line    one route through those dots, repaired a little each frame             ideas/one_line_picture.md
  morph   pair the dots of two pictures, cheaply                                 ideas/point_morph.md
  rain    drops that grow, merge and run                                         ideas/rain_on_glass.md
  events  births and deaths of f_nematic's defects                               ideas/point_readers_downstream.md s5
Pictures: the clip of picture_materials_spike.py (disc and bar, then panning gravel, then a small light, then the disc again, then a still).
LIMITS, written before the first run (spacing = frame / sqrt(dots)):
  R1 on the still, median travel per frame under .02 spacing after 3 s.  R2 dot density follows the picture: correlation over .7 in 80% of frames.
  R3 no jumps: 99% of moves under 1 spacing.   L1 under 2% of the line's links change per frame while the picture moves smoothly.
  L2 line at most 15% longer than one repaired to the end.   L3 fewer than 1 crossing per 100 dots.
  M1 cheap pairing travels at most 15% further than the best pairing.   W1 rain: covered area steady within 20% and under 2,000 drops over the last 5 of 10 minutes.
  E1 at least 90% of births and deaths come in opposite pairs close together (the physics demands it, so the rest are tracking errors).
Run: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/moving_dots_spike.py [relax line morph rain events]
"""
import numpy as np
from numba import njit
from scipy.spatial import cKDTree
from scipy.optimize import linear_sum_assignment
from PIL import ImageDraw
from picture_materials_spike import *
OUT3 = os.path.join(ROOT, "scratch/experiments/moving_dots"); os.makedirs(OUT3, exist_ok=True)
n = 1500; SP = np.sqrt(H * W / n); PX = np.stack([X[::2, ::2].ravel() + .5, Y[::2, ::2].ravel() + .5], 1)
want = lambda p: .03 + p[::2, ::2].ravel() ** 1.5                                  # bright = many dots
start = lambda s=0: np.random.default_rng(s).random((n, 2)) * (W, H)


def relax(P, p, move=0, rng=None):
    """One weighted Lloyd pass. move > 0: that many of the emptiest dots jump beside the most crowded ones (they would fade out and in)."""
    w = want(p); i = cKDTree(P).query(PX)[1]; m = np.bincount(i, w, n); Q = np.stack([np.bincount(i, w * PX[:, a], n) for a in (0, 1)], 1) / np.maximum(m, 1e-9)[:, None]; Q = np.where(m[:, None] > 0, Q, P); j = np.zeros(0, int)
    if move:
        o = np.argsort(m); lo, hi = o[:move], o[::-1][:move]; ok = m[lo] < .35 * m[hi]; j = lo[ok]; Q[j] = Q[hi[ok]] + rng.normal(size=(ok.sum(), 2)) * .3 * SP
    return Q, j


def density(P): d = np.zeros((H, W), np.float32); np.add.at(d, (P[:, 1].astype(int).clip(0, H - 1), P[:, 0].astype(int).clip(0, W - 1)), 1); return blur(d, SP)
def follows(P, p): w = np.kron(want(p).reshape(H // 2, W // 2), np.ones((2, 2))); return np.corrcoef(density(P).ravel(), blur(w, SP).ravel())[0, 1]
def draw(P, route=None, s=3):
    im = Image.new("L", (W * s, H * s)); d = ImageDraw.Draw(im)
    if route is not None: d.line([tuple(P[i] * s) for i in [*route, route[0]]], fill=255, width=2)
    else: [d.ellipse([x * s - 3, y * s - 3, x * s + 3, y * s + 3], fill=255) for x, y in P]
    return np.asarray(im, np.float32) / 255


def run_relax():
    ca = clip("A")
    for move in (0, 10, 40):
        P = start(); r = np.random.default_rng(1); [P := relax(P, ca[0])[0] for _ in range(60)]; mv, fo, jumps = [], [], 0
        for i, p in enumerate(ca):
            Q, j = relax(P, p, move, r); d = np.hypot(*(Q - P).T) / SP; d[j] = np.nan; jumps += len(j); mv.append(d); P = Q; fo.append(follows(P, p))
            if move == 40 and i in (75, 250, 400, 779): Image.fromarray((255 * draw(P)).astype(np.uint8)).save(f"{OUT3}/dots_{i}.png")
        fo, mv = np.array(fo), np.array(mv); back = [int(np.argmax(fo[c:] > .7)) if (fo[c:] > .7).any() else -1 for c in (180, 360, 480)]
        print(f"RELAX moving {move:2} a frame: follows over .7 in {100 * (fo > .7).mean():.0f}% of frames (disc {fo[60:180].mean():.2f}, gravel {fo[240:360].mean():.2f}, small light {fo[400:480].mean():.2f}); frames to recover after each cut {back}; still: median travel {np.nanmedian(mv[690:]):.4f} spacing; 99% of moves under {np.nanpercentile(mv, 99):.2f}; {jumps / len(ca):.1f} dots jump per frame, {np.isnan(mv[690:]).sum() / 90:.1f} on the still", flush=True)


@njit(cache=False)
def twoopt(P, R, pos, nb, budget):
    n = len(R); done = 0
    for a in range(n):
        for step in (1, -1):
            i = pos[a]; b = R[(i + step) % n]; dab = np.hypot(P[a, 0] - P[b, 0], P[a, 1] - P[b, 1])
            for c in nb[a]:
                dac = np.hypot(P[a, 0] - P[c, 0], P[a, 1] - P[c, 1])
                if dac >= dab: break
                d = R[(pos[c] + step) % n]
                if dac + np.hypot(P[b, 0] - P[d, 0], P[b, 1] - P[d, 1]) < dab + np.hypot(P[c, 0] - P[d, 0], P[c, 1] - P[d, 1]) - 1e-9:
                    lo, hi = (pos[b], pos[c]) if step == 1 else (pos[a], pos[d])     # reverse b..c (or a..d)
                    L = (hi - lo) % n + 1
                    for k in range(L // 2):
                        x, y = (lo + k) % n, (hi - k) % n; R[x], R[y] = R[y], R[x]; pos[R[x]] = x; pos[R[y]] = y
                    done += 1
                    if done >= budget: return done
                    break
    return done


@njit(cache=False)
def crossings(P, R):
    n = len(R); c = 0
    def o(a, b, d): return (P[b, 0] - P[a, 0]) * (P[d, 1] - P[a, 1]) - (P[b, 1] - P[a, 1]) * (P[d, 0] - P[a, 0])
    for i in range(n):
        a, b = R[i], R[(i + 1) % n]
        for j in range(i + 2, n):
            u, v = R[j], R[(j + 1) % n]
            if v != a and o(a, b, u) * o(a, b, v) < 0 and o(u, v, a) * o(u, v, b) < 0: c += 1
    return c


def fresh(P):
    R = np.lexsort((np.where((P[:, 1] // (SP * 1.5)) % 2 == 0, P[:, 0], -P[:, 0]), P[:, 1] // (SP * 1.5))); pos = np.argsort(R); nb = cKDTree(P).query(P, 9)[1][:, 1:]
    while twoopt(P, R, pos, nb, 10 ** 9): pass
    return R, pos
length = lambda P, R: float(np.hypot(*(P[R] - P[np.roll(R, -1)]).T).sum())
links = lambda R: np.unique(np.sort(np.stack([R, np.roll(R, -1)], 1), 1) @ (n, 1))


def run_line():
    ca = clip("A")
    for move, budget in ((0, 20), (0, 200), (10, 200), (40, 200)):
        P = start(); r = np.random.default_rng(1); [P := relax(P, ca[0])[0] for _ in range(60)]; R, pos = fresh(P); old = links(R); ch, ex, cr = [], [], []
        for i, p in enumerate(ca):
            P, j = relax(P, p, move, r); nb = cKDTree(P).query(P, 9)[1][:, 1:]
            if len(j):                                                               # take the jumpers out, put each back beside its nearest dot
                keep = R[~np.isin(R, j)].tolist(); T = cKDTree(P)
                for q in j:
                    s = set(keep); c = next(x for x in T.query(P[q], 60)[1] if x in s); k = keep.index(c); keep.insert(k + 1, int(q))
                R = np.array(keep); pos = np.argsort(R)
            twoopt(P, R, pos, nb, budget); new = links(R); ch.append(1 - len(np.intersect1d(new, old)) / n); old = new
            if i % 30 == 29: ex.append(length(P, R) / length(P, fresh(P)[0])); cr.append(crossings(P, R))
            if move == 10 and i in (75, 250, 400, 779): Image.fromarray((255 * draw(P, R)).astype(np.uint8)).save(f"{OUT3}/line_{i}.png")
        ch = np.array(ch); print(f"LINE moving {move}, {budget} repairs a frame: links changed per frame: disc {100 * ch[60:180].mean():.1f}%, gravel {100 * ch[240:360].mean():.1f}%, small light {100 * ch[400:480].mean():.1f}%, still {100 * ch[690:].mean():.2f}%; longer than a fresh line by {100 * (np.median(ex) - 1):.0f}% (worst {100 * (max(ex) - 1):.0f}%); crossings median {np.median(cr):.0f}, worst {max(cr)}", flush=True)


@njit(cache=False)
def swaps(A, B, M, tries, seed):
    np.random.seed(seed); n = len(M)
    for _ in range(tries):
        i, j = np.random.randint(n), np.random.randint(n); a, b = B[M[i]] - A[i], B[M[j]] - A[j]; c, d = B[M[j]] - A[i], B[M[i]] - A[j]
        if (c * c).sum() + (d * d).sum() < (a * a).sum() + (b * b).sum(): M[i], M[j] = M[j], M[i]
    return M


def hil(P):
    x, y = (P[:, 0] / W * 255).astype(int), (P[:, 1] / H * 255).astype(int); d = 0 * x; s = 128
    while s:
        rx, ry = (x & s) > 0, (y & s) > 0; d += s * s * ((3 * rx) ^ ry); f = ~ry; x, y = np.where(f & rx, 255 - x, x), np.where(f & rx, 255 - y, y); x, y = np.where(f, y, x), np.where(f, x, y); s //= 2
    return d


def run_morph():
    sets = {}
    for k_, p in (("disc", scene("A", 2.5)), ("gravel", scene("B", 7)), ("light", scene("C", 1))):
        P = start(3); r = np.random.default_rng(4); [P := relax(P, p, 40 if i < 120 else 0, r)[0] for i in range(200)]; sets[k_] = P
    for a, b in (("disc", "gravel"), ("gravel", "light"), ("light", "disc")):
        A, B = sets[a], sets[b][np.random.default_rng(5).permutation(n)]; C = ((A[:, None] - B[None]) ** 2).sum(-1); best = linear_sum_assignment(C)[1]; tr = lambda M: np.sqrt(((A - B[M]) ** 2).sum(1)).mean(); H_ = np.empty(n, int); H_[np.argsort(hil(A))] = np.argsort(hil(B)); res = {"sorted along a curve": tr(H_)}
        for k_ in (3e4, 3e5, 3e6): res[f"then {k_:.0e} swaps"] = tr(swaps(A, B, H_.copy(), int(k_), 0))
        print(f"MORPH {a} to {b}: best pairing travels {tr(best) / SP:.1f} spacings;", {k_: f"+{100 * (v / tr(best) - 1):.0f}%" for k_, v in res.items()}, flush=True)
        if a == "disc": M = swaps(A, B, H_.copy(), 300000, 0); Image.fromarray((255 * np.hstack([draw(A + s * (B[M] - A), None, 2) for s in (0, .25, .5, .75, 1)])).astype(np.uint8)).save(f"{OUT3}/morph.png")


@njit(cache=False)
def rainstep(D, m, dt, rate, grow, rc, hy, wx):
    """D rows: x, y, radius, speed. Coordinates in frame heights. Merge conserves r^3. Returns the new count and the pairs tested."""
    for _ in range(np.random.poisson(rate * dt)):
        if m < len(D): D[m] = np.array([np.random.random() * wx, np.random.random(), .0025 + .002 * np.random.random(), 0.]); m += 1
    for i in range(m):
        D[i, 2] += grow * dt; over = D[i, 2] / rc - 1; tgt = 1.2 * min(over, 1.) if over > 0 else 0.; D[i, 3] += (tgt - D[i, 3]) * min(1, 4 * dt)
        if D[i, 3] > .01: D[i, 1] += D[i, 3] * dt; D[i, 0] += .15 * D[i, 3] * dt * np.sin(37 * D[i, 1] + 9 * i); D[i, 2] = (max(D[i, 2] ** 3 - hy * D[i, 3] * dt * D[i, 2] ** 2, 1e-9)) ** (1 / 3)
    o = np.argsort(D[:m, 1]); E = D[:m][o].copy(); E = np.ascontiguousarray(E); big = E[:, 2].max(); al = np.ones(m); tests = 0
    for i in range(m):
        if al[i] == 0: continue
        for j in range(i + 1, m):
            if E[j, 1] - E[i, 1] > E[i, 2] + big: break
            if al[j] == 0: continue
            tests += 1; s = (E[i, 2] + E[j, 2]) * .9
            if (E[i, 0] - E[j, 0]) ** 2 + (E[i, 1] - E[j, 1]) ** 2 < s * s:
                a, b = (i, j) if E[i, 2] >= E[j, 2] else (j, i); va, vb = E[a, 2] ** 3, E[b, 2] ** 3; E[a, 0] = (E[a, 0] * va + E[b, 0] * vb) / (va + vb); E[a, 1] = max(E[a, 1], (E[a, 1] * va + E[b, 1] * vb) / (va + vb)); E[a, 2] = (va + vb) ** (1 / 3); al[b] = 0
                if b == i: break
    c = 0
    for i in range(m):
        if al[i] and E[i, 1] - E[i, 2] < 1: D[c] = E[i]; c += 1
    return c, tests


def run_rain():
    wx = W / H; yy, xx = np.mgrid[0:360, 0:640] / 360.
    for rate in (60, 250, 800):
        D = np.zeros((6000, 4)); m = 0; rec = []; ms = []
        for i in range(600 * 60):
            t = time.perf_counter(); m, tests = rainstep(D, m, 1 / 60, rate, .0006, .028, .0, wx); ms.append(time.perf_counter() - t)
            if i % 60 == 59: rec.append((m, np.pi * (D[:m, 2] ** 2).sum() / wx, (D[:m, 3] > .05).sum(), tests, D[:m, 2].max()))
        r = np.array(rec)[300:]; print(f"RAIN {rate} new drops a second: drops {r[:, 0].min():.0f} to {r[:, 0].max():.0f}, covered {100 * r[:, 1].mean():.0f}% (spread {100 * r[:, 1].std() / r[:, 1].mean():.0f}%, from {100 * r[:, 1].min():.0f} to {100 * r[:, 1].max():.0f}), running {r[:, 2].mean():.1f}, largest {r[:, 4].max():.3f} of height, contact tests a frame {r[:, 3].mean():.0f}, {1000 * np.median(ms):.2f} ms compiled", flush=True)
        if rate == 250:
            h = np.zeros((360, 640)); 
            for x, y, q, _ in D[:m]: h = np.maximum(h, np.sqrt(np.maximum(q * q - (xx - x) ** 2 - (yy - y) ** 2, 0)))
            gy, gx = np.gradient(h, 1 / 360); bg = np.kron(scene("B", 7), np.ones((2, 2))); L = np.hypot(gx, gy); u, v = (xx - .12 * np.clip(gx, -2, 2)) * 360, (yy - .12 * np.clip(gy, -2, 2)) * 360
            o = np.where(h > 0, bg[v.astype(int).clip(0, 359), u.astype(int).clip(0, 639)] * (1 - .25 * np.clip(L / 2, 0, 1)), blur(bg, 6)); Image.fromarray((255 * o).clip(0, 255).astype(np.uint8)).save(f"{OUT3}/rain.png")


def run_events():
    for p in ("tests/lib", "tests/modules/nematic"): sys.path.insert(0, os.path.join(ROOT, p))
    import nematic_mirror as nm
    N_ = 128
    for zeta in (1., 2., 4.):
        s = nm.Nematic(N_); q = nm.seed_noise(N_, 0); dt = nm.dt_eff(.2, zeta, .7)
        for i in range(1500): q = s.step_C(q, dt, zeta, .7)[0]
        frames = []
        for i in range(1200): q = s.step_C(q, dt, zeta, .7)[0]; w = nm.winding(q); w = w[0] if isinstance(w, tuple) else w; frames.append([np.argwhere(np.sign(np.round(w * 2)) == g).astype(float) for g in (1, -1)])
        for every, lim in ((1, 3), (1, 6), (1, 10), (3, 5), (3, 12), (6, 7), (6, 14)):
            ev, sw, tot = [], 0, 0
            for a, b in zip(frames[:-every:every], frames[every::every]):
                B, D_ = [], []
                for g in (0, 1):
                    A_, C_ = a[g], b[g]; d = np.abs(A_[:, None] - C_[None]); d = np.hypot(*np.moveaxis(np.minimum(d, N_ - d), -1, 0)) if len(A_) and len(C_) else np.zeros((len(A_), len(C_))); i_, j_ = linear_sum_assignment(np.where(d > lim, 1e3, d)) if d.size else (np.zeros(0, int),) * 2; ok = d[i_, j_] <= lim; i_, j_ = i_[ok], j_[ok]; tot += len(i_)
                    if len(i_): e = d[i_].copy(); e[np.arange(len(j_)), j_] = 99; sw += int((e.min(1) < 1.5 * np.maximum(d[i_, j_], 1)).sum()) if e.shape[1] > 1 else 0
                    B.append(np.delete(C_, j_, 0)); D_.append(np.delete(A_, i_, 0))
                for k_, (u, v) in (("birth", B), ("death", D_)):
                    if len(u) + len(v): d = np.abs(u[:, None] - v[None]); d = np.hypot(*np.moveaxis(np.minimum(d, N_ - d), -1, 0)) if len(u) and len(v) else np.zeros((len(u), len(v))); i_, j_ = linear_sum_assignment(d) if d.size else ([], []); ev.append((k_, len(u) + len(v), 2 * int((d[i_, j_] < 6 + 2 * every).sum()) if d.size else 0))
            ne = sum(e[1] for e in ev); np_ = sum(e[2] for e in ev); print(f"EVENTS activity {zeta:.0f}, looking every {every} steps, radius {lim}: defects {np.mean([len(f[0]) + len(f[1]) for f in frames]):.0f}; births and deaths {ne} in 1,200 steps ({ne / 20:.0f} a second at 60 fps), {100 * np_ / max(ne, 1):.0f}% in opposite pairs; matches that could be confused {100 * sw / max(tot, 1):.1f}%", flush=True)


if __name__ == "__main__":
    for k_ in sys.argv[1:] or ["relax", "line", "morph", "rain", "events"]: globals()["run_" + k_]()
