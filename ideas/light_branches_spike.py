"""Branches that grow toward light, and what happens to old ones when the picture moves (ideas/dendrites_fractal_growth.md, "branches seeking light"). 2026-12-22, Claude, offline.
Space colonization growth from model memory, not checked. Ours: the pulling back, the brightness-to-density rule, the live picture. Nothing in Max.
Points: a jittered grid of about 4,600; each has its own brightness level and is lit while the picture is above it, so brighter areas get denser branches.
Each step every lit point nobody has reached pulls on its nearest node, and pulled nodes sprout one short segment. A point is reached when a node comes within KD.
Pull back: a tip that holds no lit point and pulls toward none is removed after a short wait, then the segment behind it, and so on; points it had reached are free again.
LIMITS, written before the first run:
  B1 share of lit points reached: median at least 70% on moving footage.   B2 tips standing in the dark: median at most 15%.
  B3 a two-minute loop does not pile up: most nodes in the second minute at most 1.1 times the first, and never over 8,000.
  B4 calm: median nodes added plus removed per frame at most 5%.   B5 playable, as frost: a new light is seen within 0.5 s and changes the picture 40% within 3 s.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/light_branches_spike.py [table onscreen touch clips]
"""
import os, sys, subprocess
import numpy as np
from numba import njit, prange
from scipy.ndimage import map_coordinates
O = "scratch/experiments/look"; sys.path.insert(0, O)
A, CAP, D, KD = 16 / 9, 16000, .0085, .0125
Y, X = (np.mgrid[0:90, 0:160] + .5) / 90
light = lambda x, y, r=.14, a=1.: (a * np.exp(-((X - x) ** 2 + (Y - y) ** 2) / (2 * r * r))).astype(np.float32)


@njit(parallel=True, fastmath=True)
def nearest(tx, ty, want, px, py, live, top, idx, dist):
    for t in prange(len(tx)):
        if not want[t]: idx[t] = -1; continue
        b, bi = 1e9, -1
        for n in range(top):
            if live[n]:
                d = (px[n] - tx[t]) ** 2 + (py[n] - ty[t]) ** 2
                if d < b: b, bi = d, n
        idx[t] = bi; dist[t] = b


@njit
def grow(tx, ty, lit, cover, idx, dist, px, py, par, kids, age, depth, live, pull, free, nf, top):
    gx = np.zeros(top); gy = np.zeros(top); near = np.full(top, 1e9); nt = np.full(top, -1); pull[:] = False; add = 0
    for t in range(len(tx)):
        n = idx[t]
        if n < 0: continue
        if dist[t] < KD * KD: cover[t] = n; continue
        r = np.sqrt(dist[t]); gx[n] += (tx[t] - px[n]) / r; gy[n] += (ty[t] - py[n]) / r; pull[n] = True
        if dist[t] < near[n]: near[n] = dist[t]; nt[n] = t
    for n in range(top):
        if nt[n] < 0: continue
        for tryit in range(2):                                                   # the average pull, else straight at the nearest point
            if tryit: a, b = tx[nt[n]] - px[n], ty[nt[n]] - py[n]
            else: a, b = gx[n], gy[n]
            m = np.hypot(a, b)
            if m < 1e-9: continue
            x, y = px[n] + D * a / m, py[n] + D * b / m; ok = True
            if kids[n]:
                for c in range(top):
                    if live[c] and par[c] == n and (px[c] - x) ** 2 + (py[c] - y) ** 2 < (.5 * D) ** 2: ok = False; break
            if ok and nf[0] > 0:
                nf[0] -= 1; c = free[nf[0]]; px[c], py[c], par[c], kids[c], age[c], depth[c], live[c] = x, y, n, 0, 0., depth[n] + 1, True; kids[n] += 1; add += 1; break
    return add


@njit
def retreat(lit, cover, par, kids, age, live, pull, idle, free, nf, dt, wait, runs):
    hold = np.zeros(len(live), np.bool_); gone = 0
    for t in range(len(lit)):
        if cover[t] >= 0 and lit[t]: hold[cover[t]] = True
    for _ in range(runs):
        for n in range(len(live)):
            if not live[n] or kids[n] or par[n] < 0: continue
            if hold[n] or pull[n]: idle[n] = 0.; continue
            idle[n] += dt / runs
            if idle[n] > wait: live[n] = False; idle[n] = 0.; p = par[n]; kids[p] -= 1; idle[p] = wait; free[nf[0]] = n; nf[0] += 1; gone += 1   # the one behind goes next, no new wait
    for t in range(len(lit)):
        if cover[t] >= 0 and not live[cover[t]]: cover[t] = -1
    return gone


@njit
def raster(px, py, par, w, g, live, H, W):
    im = np.zeros((H, W), np.float32)
    for n in range(len(live)):
        p = par[n]
        if not live[n] or p < 0: continue
        x0, y0, x1, y1 = px[p] * H, py[p] * H, px[n] * H, py[n] * H; r = w[n]; dx, dy = x1 - x0, y1 - y0; L = dx * dx + dy * dy + 1e-9
        for j in range(max(int(min(y0, y1) - r - 1), 0), min(int(max(y0, y1) + r + 2), H)):
            for i in range(max(int(min(x0, x1) - r - 1), 0), min(int(max(x0, x1) + r + 2), W)):
                u = min(max(((i + .5 - x0) * dx + (j + .5 - y0) * dy) / L, 0.), 1.); d = np.hypot(i + .5 - x0 - u * dx, j + .5 - y0 - u * dy); v = g[n] * min(max(r + .5 - d, 0.), 1.)
                if v > im[j, i]: im[j, i] = v
    return im


class Tree:
    def __init__(s, back=True, speed=2, lag=.1, roots=((.89, .99),), seed=0, wait=.15, runs=3):
        r = np.random.default_rng(seed); h = 51; j, i = np.mgrid[0:h, 0:int(h * A)]; s.tx = ((i + r.random(i.shape)) / h).ravel(); s.ty = ((j + r.random(i.shape)) / h).ravel(); s.lev = .3 + .65 * r.random(len(s.tx))
        s.back, s.speed, s.lag, s.wait, s.runs = back, speed, lag, wait, runs; z = lambda t=float: np.zeros(CAP, t)
        s.px, s.py, s.par, s.kids, s.age, s.depth, s.live, s.pull, s.idle = z(), z(), z(int) - 1, z(int), z(), z(int), z(bool), z(bool), z()
        for n, (x, y) in enumerate(roots): s.px[n], s.py[n], s.live[n] = x, y, True
        s.free = np.arange(CAP)[::-1].copy(); s.nf = np.array([CAP - len(roots)]); s.lit = np.zeros(len(s.tx), bool); s.cover = np.full(len(s.tx), -1); s.p = None; s.churn = 0.
    def step(s, small):
        s.p = small.astype(np.float32) if s.p is None else s.p + (1 - np.exp(-1 / 30 / s.lag)) * (small - s.p); v = map_coordinates(s.p, [s.ty * 90 - .5, s.tx * 90 - .5], order=1, mode="nearest"); s.lit = v > s.lev - .06 * s.lit; add = gone = 0; before = s.live.sum()
        s.age[s.live] += 1 / 30; idx = np.empty(len(s.tx), int); dist = np.empty(len(s.tx))
        for _ in range(s.speed):
            top = int(np.flatnonzero(s.live).max()) + 1; nearest(s.tx, s.ty, s.lit & (s.cover < 0), s.px, s.py, s.live, top, idx, dist); add += grow(s.tx, s.ty, s.lit, s.cover, idx, dist, s.px, s.py, s.par, s.kids, s.age, s.depth, s.live, s.pull, s.free, s.nf, top)
        if s.back: gone = retreat(s.lit, s.cover, s.par, s.kids, s.age, s.live, s.pull, s.idle, s.free, s.nf, 1 / 30, s.wait, s.runs)
        s.churn = (add + gone) / before
    def stats(s):
        tips = s.live & (s.kids == 0) & (s.par >= 0); v = map_coordinates(s.p, [s.py[tips] * 90 - .5, s.px[tips] * 90 - .5], order=1, mode="nearest")
        return s.live.sum(), (s.cover[s.lit] >= 0).mean() if s.lit.any() else 1., (v < .24).mean() if tips.any() else 0., s.churn
    def view(s, H=540):
        o = np.flatnonzero(s.live); o = o[np.argsort(-s.depth[o])]; c = np.zeros(CAP); c[o] = s.kids[o] == 0
        for n in o:
            if s.par[n] >= 0: c[s.par[n]] += c[n]
        return raster(s.px, s.py, s.par, np.minimum(.45 + .16 * np.sqrt(c), 3.5) * H / 540, .45 + .55 * np.exp(-s.age / 1.5), s.live, H, H * 16 // 9)


def video(f, h, w):
    r = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", f"{O}/{f}.mp4", "-vf", f"scale={w}:{h}:flags=area", "-f", "rawvideo", "-pix_fmt", "gray", "-"], capture_output=True).stdout; return np.frombuffer(r, np.uint8).reshape(-1, h, w)
def sweep(t, k=.8): return light(.89 + .65 * np.sin(k * t), .45 + .33 * np.sin(1.7 * k * t))
FIVE = ((.2, .99), (.6, .99), (.89, .99), (1.2, .99), (1.6, .99))


def table():
    cam, hand = video("source", 90, 160) / 255., video("handheld", 90, 160) / 255.; loop = [sweep(i / 30) for i in range(3600)]
    for n, clip in (("light, two minutes", loop), ("camera clips", cam), ("handheld", hand)):
        for m, k in (("pulls back", {}), ("pulls back, five roots", dict(roots=FIVE)), ("never pulls back", dict(back=False))):
            s = Tree(**k); R = []
            for p in clip: s.step(p); R.append(s.stats())
            R = np.array(R)[90:]; h = len(R) // 2; print(f"{n:19} {m:23} B1 reached {100 * np.median(R[:, 1]):.0f}% | B2 tips in the dark {100 * np.median(R[:, 2]):.0f}% | B3 nodes median {np.median(R[:, 0]):.0f}, most {R[:h, 0].max():.0f} then {R[h:, 0].max():.0f} | B4 changed per frame {100 * np.median(R[:, 3]):.1f}%", flush=True)


def onscreen():
    """added after the first run: B2 above compares tips with the smoothed picture that drives them. This one uses the picture on screen, against chance (the dark share of the frame)"""
    for n, clip in (("light", [sweep(i / 30) for i in range(900)]), ("birds", video("source", 90, 160)[:300] / 255.), ("flower, pan", video("source", 90, 160)[300:600] / 255.), ("dust", video("source", 90, 160)[600:] / 255.), ("handheld", video("handheld", 90, 160) / 255.)):
        s = Tree(roots=FIVE, speed=4); R = []
        for i, p in enumerate(clip):
            s.step(p)
            if i >= 60: t = s.live & (s.kids == 0) & (s.par >= 0); v = map_coordinates(p, [s.py[t] * 90 - .5, s.px[t] * 90 - .5], order=1, mode="nearest"); R.append(((v < .24).mean(), (p < .24).mean(), v.mean(), p.mean()))
        r = np.mean(R, 0); print(f"{n:12} tips on dark {100 * r[0]:.0f}%, by chance {100 * r[1]:.0f}% | brightness under tips {r[2]:.2f}, whole frame {r[3]:.2f}", flush=True)


def export():
    """points, pictures and this mirror's segment counts, for light_branches_speed.js. flashes = the whole frame jumps between bright, dark and the lights, the worst case"""
    d = f"{O}/speed/"; os.makedirs(d, exist_ok=True); s = Tree(); np.concatenate([s.tx, s.ty, s.lev]).tofile(d + "points.bin"); fl = [((0 * X + 1.) if (i // 45) % 3 == 0 else 0 * X if (i // 45) % 3 == 1 else sweep(i / 30)) for i in range(600)]
    for n, c in (("light", [sweep(i / 30) for i in range(1200)]), ("camera", video("source", 90, 160) / 255.), ("handheld", video("handheld", 90, 160) / 255.), ("flashes", fl)):
        c = np.asarray(c, np.float32); c.tofile(d + n + ".bin"); s = Tree(roots=FIVE, speed=4); k = []
        for p in c: s.step(p); k.append(s.live.sum())
        np.array(k, np.int32).tofile(d + n + "_n.bin"); print(n, len(c), "frames, most segments", max(k), flush=True)


def touch():
    for speed in (1, 2, 4):
        a, b = Tree(speed=speed), Tree(speed=speed); D_ = []; hit = None; q = light(.45, .5)
        for i in range(240): a.step(q); b.step(q)
        for i in range(120):
            a.step(q); b.step(np.maximum(q, light(1.35, .4))); v = a.view(); D_.append(float(np.sqrt(((v - b.view()) ** 2).mean()) / v.std())); on = b.lit & (np.hypot(b.tx - 1.35, b.ty - .4) < .15)
            if hit is None and (b.cover[on] >= 0).mean() > .5: hit = (i + 1) / 30
        n0 = b.live.sum(); off = None
        for i in range(150):
            b.step(q)
            if off is None and b.live.sum() < a.live.sum() + .1 * (n0 - a.live.sum()): off = (i + 1) / 30
        D_ = np.array(D_); print(f"speed {speed}: new light first seen {(np.argmax(D_ > .1) + 1) / 30 if (D_ > .1).any() else None} s, difference by 3 s {100 * D_[:90].max():.0f}%, light half filled {hit} s | after it goes, 90% pulled back in {off} s", flush=True)


def clips():
    from real_clip import Out, grid2
    from PIL import Image
    big = lambda p: np.asarray(Image.fromarray((255 * p).clip(0, 255).astype(np.uint8)).resize((960, 540), 2)) / 255.
    a, b, c = Tree(), Tree(back=False), Tree(roots=FIVE, speed=4); o = Out("branches_light", 1920, 1080)
    for i in range(40 * 30):
        t = i / 30; p = sweep(t) if t < 24 else (light(.35, .35, .12) if int(t) % 2 else light(1.4, .4, .12)) if t < 34 else 0 * X
        for s in (a, b, c): s.step(p)
        o.add(grid2(big(p), a.view(), c.view(), b.view()))
    o.end()
    for f in ("source", "handheld"):
        a, c = Tree(speed=4), Tree(roots=FIVE, speed=4); o = Out(f"branches_{f}", 1920, 1080)
        for p in video(f, 540, 960) / 255.:
            q = p.reshape(90, 6, 160, 6).mean((1, 3)); a.step(q); c.step(q); v = c.view(); o.add(grid2(p, a.view(), v, np.maximum(.35 * p, v)))
        o.end()


if __name__ == "__main__":
    for k in sys.argv[1:] or ["table", "onscreen", "touch", "clips"]: globals()[k]()
