#!/usr/bin/env python3
"""Spike for ideas/homeostat.md: the per-area memory of homeostat_gs_spike.py on two other solvers, f_fn and f_wc.

    uv run --no-project --with numpy --with numba --with scipy --with pillow python3 ideas/homeostat_others_spike.py check|levels|regions

Offline, CPU, float32. Equations and constants from the tier-1 mirrors (tests/modules/fn, tests/modules/wc), compared by `check`.
  fn: 640 x 360, 8 substeps a frame, eps 0.08, Noise kicks 0.002; the knob is Excite (a = 0.7 - 0.25 x), set per area.
      f_fn has no inlet for this today. Activity: u > 0.
  wc: 512 x 512 solver grid (the module's is 1024), shown unwrapped; the knob is the drive s added to E, set per area, which
      f_wc's pulse inlet can do. Activity: E > 0.3.
Seconds at 60 fps. Output: scratch/experiments/homeostat/others_*.png
"""
import os, sys, time
from multiprocessing import Pool
import numpy as np
import numba as nb
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
for p in ("tests/lib", "tests/modules/ca", "tests/modules/fn", "tests/modules/wc"):
    sys.path.insert(0, os.path.join(ROOT, p))
import fn_mirror as fm  # noqa: E402
import wc_parity_mirror as wm  # noqa: E402

OUT = os.path.join(ROOT, "scratch", "experiments", "homeostat")
FPS, BL, F = 60, 8, np.float32


@nb.njit(fastmath=True, cache=True)
def fn_sub(u, v, nu, nv, a, dt, eps, b):
    h, w = u.shape
    for y in range(h):
        n, s = (y - 1) % h, (y + 1) % h
        for x in range(w):
            l = x - 1 if x else w - 1
            r = x + 1 if x < w - 1 else 0
            c, d = u[y, x], v[y, x]
            lap = u[n, x] + u[s, x] + u[y, l] + u[y, r] - F(4) * c
            p = c + dt * (c - c * c * c / F(3) - d + lap)
            q = d + dt * eps * (c + a[y, x] - b * d)
            nu[y, x] = min(max(p, F(-2.5)), F(1.8))
            nv[y, x] = min(max(q, F(-1.5)), F(1.5))


class Fn:
    shape, lo, hi = (360, 640), 0.0, 1.0

    def __init__(self, seed):
        s = fm.seed_spiral(*self.shape, cores=3)
        s = np.roll(s, seed * 37, 1)
        self.u, self.v, self.n = s[..., 0].copy(), s[..., 1].copy(), 0
        self.p, self.q, self.rng = self.u.copy(), self.v.copy(), np.random.default_rng(seed)

    def frame(self, knob, noise=0.002):
        if noise:
            m = self.rng.random((self.shape[0] // 4, self.shape[1] // 4)) < noise
            self.u[np.repeat(np.repeat(m, 4, 0), 4, 1)] = F(fm.UE)
        a = (F(0.7) - F(0.25) * knob).astype(F)
        for _ in range(fm.SUBSTEPS):
            fn_sub(self.u, self.v, self.p, self.q, a, F(fm.DTMAX), F(fm.EPS), F(fm.B))
            self.u, self.p, self.v, self.q = self.p, self.u, self.q, self.v

    def active(self):
        return self.u > 0

    def picture(self):
        return np.clip((self.u + 1.2) / 3, 0, 1)


class Wc:
    shape, lo, hi = (512, 512), 0.0, 0.6

    def __init__(self, seed):
        s = wm.seed_state(self.shape, np.random.default_rng(seed))
        self.e, self.i = s[..., 0].copy(), s[..., 1].copy()
        k = wm.half_kernel()
        self.k = [np.concatenate([k[:0:-1, c], k[:, c]]) for c in (0, 1)]
        self.k = [q / q.sum() for q in self.k]

    def frame(self, s):
        c = []
        for z, k in ((self.e, self.k[0]), (self.i, self.k[1])):
            z = wm.q(ndimage.convolve1d(z, k, axis=1, mode="wrap"))
            c.append(wm.q(ndimage.convolve1d(z, k, axis=0, mode="wrap")))
        ve = wm.F(F(wm.AEE) * c[0] - F(wm.AIE) * c[1] - F(wm.HE) + s)
        vi = wm.F(F(wm.AEI) * c[0] - F(wm.AII) * c[1] - F(wm.HI))
        self.e = wm.q(self.e + (ve - self.e) * F(0.1))
        self.i = wm.q(self.i + (vi - self.i) * F(0.05))

    def active(self):
        return self.e > 0.3

    def picture(self):
        return np.clip(self.e, 0, 1)


SOLVERS = dict(fn=Fn, wc=Wc)


def check(pool=None):
    f = Fn(1)
    s = np.stack([f.u, f.v], -1)
    for _ in range(3):
        f.frame(np.full(f.shape, 0.8, F), noise=0)
        for _ in range(fm.SUBSTEPS):
            s = fm.step(s, a=0.5)
    e1 = float(np.abs(s[..., 0] - f.u).max())
    w = Wc(1)
    t = wm.seed_state(w.shape, np.random.default_rng(1))
    for _ in range(3):
        t = wm.step(t, 0, s=F(0.6)); w.frame(F(0.6))
    e2 = float(np.abs(t[..., 0] - w.e).max())
    for g in (f, w):
        k = np.full(g.shape, 0.4, F); t0 = time.time()
        for _ in range(20):
            g.frame(k)
        print(f"CHECK {type(g).__name__}: {(time.time() - t0) * 50:.1f} ms per frame")
    print(f"CHECK difference from the mirrors: fn {e1:.1e}, wc {e2:.1e} (one 8-bit level is 3.9e-03)")
    assert e1 < 1e-3 and e2 < 0.008


def kernel(shape, sigma):
    h, w = shape[0] // BL, shape[1] // BL
    ky, kx = np.fft.fftfreq(h)[:, None], np.fft.rfftfreq(w)[None, :]
    return np.exp(-2 * np.pi ** 2 * (sigma / BL) ** 2 * (kx ** 2 + ky ** 2))


def blocks(z):
    h, w = z.shape
    return z.reshape(h // BL, BL, w // BL, BL).mean((1, 3))


def smooth(c, k):
    return np.fft.irfft2(np.fft.rfft2(c) * k, s=c.shape)


def run(job):
    """fixed: one knob value everywhere. tire: an area is pushed to the `up` end of the knob until its memory of its own
    activity passes `hi`, then to the other end until it falls below `lo`; `ramp` seconds to cross the knob."""
    f = SOLVERS[job["solver"]](job["seed"])
    k_in, k_look = kernel(f.shape, job.get("sigma", 24)), kernel(f.shape, 12)
    rng = np.random.default_rng(job["seed"] + 300)
    small = (f.shape[0] // BL, f.shape[1] // BL)

    def patchy():
        n = smooth(rng.standard_normal(small), kernel(f.shape, 45))
        return (n.ravel().argsort().argsort() / (n.size - 1)).reshape(small)

    knob = np.full(small, float(job.get("knob", 0.5)))
    if job["kind"] == "tire":
        lo, hi, up = job["lo"], job["hi"], job.get("up", 1)
        mixed = job.get("start") == "mixed"
        knob = f.lo + (f.hi - f.lo) * (patchy() if mixed else knob)
        rising = patchy() > 0.5 if mixed else np.ones(small, bool)
        mem = np.full(small, (lo + hi) / 2)
    if job["kind"] == "stripes":                               # a fixed picture on the knob, no memory
        x = (np.arange(small[1]) + 0.5) / small[1]
        knob = f.lo + (f.hi - f.lo) * np.tile(np.clip(0.5 + 2 * np.sin(2 * np.pi * x * job["count"]), 0, 1), (small[0], 1))
    cs, pics, every, secs = [], [], 4, job["secs"]
    for i in range(secs * FPS):
        if i % every == 0:
            if job["kind"] == "tire":
                mem += (smooth(blocks(f.active()), k_in) - mem) * (1 - np.exp(-every / FPS / job["tau"]))
                rising = np.where(mem > hi, False, np.where(mem < lo, True, rising))
                knob = np.clip(knob + np.where(rising, up, -up) * (f.hi - f.lo) * every / FPS / job["ramp"], f.lo, f.hi)
            full = ndimage.zoom(knob, BL, order=1, mode="grid-wrap", grid_mode=True).astype(F)
        f.frame(full)
        if i % FPS == FPS - 1:
            cs.append(smooth(blocks(f.active()), k_look))
        left = secs - (i + 1) / FPS
        if left < 40 and (i + 1) % (5 * FPS) == 0:
            pics.append((f"{(i + 1) / FPS:.0f} s, active {f.active().mean():.0%}, knob {knob.min():.2f} to {knob.max():.2f}", f.picture()))
    return job, np.array(cs), pics


def strip(name, rows):
    from PIL import Image, ImageDraw
    w, top = 300, 18
    hs = [int(r[1][0][1].shape[0] / r[1][0][1].shape[1] * w) + 2 * top + 6 for r in rows]
    im = Image.new("L", (max(len(r[1]) for r in rows) * (w + 6), sum(hs)), 255)
    d, y = ImageDraw.Draw(im), 0
    for (label, pics), hh in zip(rows, hs):
        d.text((4, y + 3), label, fill=0)
        for i, (cap, u) in enumerate(pics):
            im.paste(Image.fromarray((u * 255).astype(np.uint8)).resize((w, hh - 2 * top - 6)), (i * (w + 6), y + top))
            d.text((i * (w + 6) + 4, y + hh - top - 4), cap, fill=0)
        y += hh
    im.save(os.path.join(OUT, name))


def levels(pool):
    """How active each solver settles at fixed knob values: where to put the two thresholds."""
    check()
    jobs = [dict(solver="fn", kind="fixed", knob=k, seed=1, secs=60) for k in (0, 0.25, 0.5, 0.75, 1)]
    jobs += [dict(solver="wc", kind="fixed", knob=k, seed=1, secs=60) for k in (0, 0.1, 0.2, 0.3, 0.45, 0.6)]
    r = pool.map(run, jobs, 1)
    for j, c, _ in r:
        print(f"  {j['solver']} knob {j['knob']:4.2f}  active percent at 5/15/30/45/60 s {[round(float(c[k].mean()) * 100, 1) for k in (4, 14, 29, 44, 59)]}")
    strip("others_levels.png", [(f"{j['solver']}, knob {j['knob']} everywhere", p) for j, _, p in r])


def regions(pool):
    fn = dict(solver="fn", secs=90, seed=1)
    wc = dict(solver="wc", secs=60, seed=1)
    ft, wt = dict(fn, kind="tire", start="mixed", lo=0.21, hi=0.28), dict(wc, kind="tire", start="mixed", lo=0.15, hi=0.35)
    jobs = [("fixed knob 0.5", dict(fn, kind="fixed", knob=0.5)), ("plain stripes", dict(fn, kind="stripes", count=6)),
            ("memory 2 s, reach 24", dict(ft, tau=2, ramp=4)), ("memory 2 s, reach 60", dict(ft, tau=2, ramp=4, sigma=60)),
            ("memory 6 s, reach 60", dict(ft, tau=6, ramp=4, sigma=60)),
            ("fixed drive 0.25", dict(wc, kind="fixed", knob=0.25)), ("plain stripes", dict(wc, kind="stripes", count=4)),
            ("quiet areas driven up, memory 2 s", dict(wt, tau=2, ramp=4, sigma=40)), ("quiet areas driven down, memory 2 s", dict(wt, tau=2, ramp=4, sigma=40, up=-1)),
            ("quiet areas driven up, memory 6 s", dict(wt, tau=6, ramp=8, sigma=40))]
    r = pool.map(run, [j for _, j in jobs], 1)
    print("Local activity, 12 texel blur, points: difference between areas, first / last 15 s; change of one area over the last 30 s;")
    print("likeness of the frame to itself 5 s and 15 s later, last 30 s; whole-frame activity low / high, last 30 s")
    rows = []
    for (lab, j), (_, c, p) in zip(jobs, r):
        c = c * 100; e = c[-30:]
        like = lambda g: np.mean([np.corrcoef(e[k].ravel(), e[k + g].ravel())[0, 1] for k in range(30 - g)])
        m = e.mean((1, 2))
        print(f"  {j['solver']} {lab:38s} areas {c[:15].std((1, 2)).mean():4.1f} > {c[-15:].std((1, 2)).mean():4.1f}  time {e.std(0).mean():4.1f}  likeness {like(5):5.2f} {like(15):5.2f}  frame {m.min():3.0f} / {m.max():3.0f}")
        rows.append((f"{j['solver']}: {lab}", p))
    strip("others_regions.png", rows)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    t0 = time.time()
    Fn(1).frame(np.full(Fn.shape, 0.8, F))                     # compile once
    if sys.argv[1] == "check":
        check()
    else:
        with Pool(10) as pool:
            globals()[sys.argv[1]](pool)
    print(f"{time.time() - t0:.0f} s wall")
