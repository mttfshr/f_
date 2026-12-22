#!/usr/bin/env python3
"""NumPy spike for ideas/homeostat.md: can the defect count of f_cgl be held by steering eps?

    uv run --no-project --with numpy --with scipy --with matplotlib python3 ideas/homeostat_spike.py check|response|loop|swing|lfo|all

Offline, CPU. Solver: the f_cgl step (cgl_mirror.ref_merged_step's scheme, float64, 256 x 256, L 200, dt 0.1,
c1 2 = the module defaults), one step per frame. Count: plus and minus windings per 2 x 2 loop, as
f_singularities counts them. Times are quoted in seconds at 60 fps. Output: scratch/experiments/homeostat/.
"""
import os, sys, json, time
for v in ("OMP_NUM_THREADS", "VECLIB_MAXIMUM_THREADS", "OPENBLAS_NUM_THREADS"):
    os.environ.setdefault(v, "1")
from multiprocessing import Pool
import numpy as np
import scipy.fft as sfft

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
for p in ("tests/lib", "tests/modules/cgl", "tests/modules/singularities"):
    sys.path.insert(0, os.path.join(ROOT, p))
from cgl_mirror import cubic_exact, derive_c3, kgrid2  # noqa: E402
from singularities_mirror import winding_xy  # noqa: E402

OUT = os.path.join(ROOT, "scratch", "experiments", "homeostat")
N, L, DT, FPS = 256, 200.0, 0.1, 60
K2 = kgrid2(N, L)


class Cgl:
    def __init__(self, seed, start="noise", c1=2.0):
        self.rng = np.random.default_rng(seed)
        self.set_c1(c1)
        self.seed(start)

    def set_c1(self, c1):
        self.c1 = c1
        self.lin = np.exp((1.0 - (1.0 + 1j * c1) * K2) * DT)

    def seed(self, start):                       # the module's seed_values
        n = (self.rng.random((2, N, N)) * 2 - 1) * np.sqrt(3.0)
        z = n[0] + 1j * n[1]
        self.A = 0.5 * z if start == "noise" else 1.0 + 0.05 * z

    def frame(self, eps):
        c3 = derive_c3(self.c1, eps)
        self.A = cubic_exact(np.fft.ifft2(np.fft.fft2(self.A) * self.lin * np.exp(1j * c3 * DT)), DT, c3)

    def count(self):
        return int(np.abs(winding_xy(self.A.real, self.A.imag)).sum())


def _cross(ar, ai, br, bi):                      # singularities_mirror.edge's tie rule, one edge direction
    cr = ar * bi - ai * br
    p, q = ai > 0, bi > 0
    return ((~p & q & (cr > 0)).astype(np.int8) - (p & ~q & (cr < 0)).astype(np.int8))


class FastCgl(Cgl):
    """The same step in complex64 (float32, as the GPU runs it), with each loop edge computed once.
    `check` compares it with Cgl before the loop runs use it."""

    def set_c1(self, c1):
        super().set_c1(c1)
        self.lin = self.lin.astype(np.complex64)

    def seed(self, start):
        super().seed(start)
        self.A = self.A.astype(np.complex64)

    def frame(self, eps):
        c3 = derive_c3(self.c1, eps)
        A = sfft.ifft2(sfft.fft2(self.A) * self.lin) * np.complex64(np.exp(1j * c3 * DT))
        s = 1.0 + 2.0 * DT * (A.real ** 2 + A.imag ** 2)
        ph, f = -0.5 * c3 * np.log(s), 1.0 / np.sqrt(s)
        rot = np.empty_like(A)
        rot.real, rot.imag = f * np.cos(ph), f * np.sin(ph)
        self.A = A * rot

    def count(self):
        r, i = self.A.real, self.A.imag
        h = _cross(r, i, np.roll(r, -1, 1), np.roll(i, -1, 1))
        v = _cross(r, i, np.roll(r, -1, 0), np.roll(i, -1, 0))
        return int(np.abs(h + np.roll(v, -1, 1) - np.roll(h, -1, 0) - v).sum())


def check(pool=None):
    """Same count on the same field; same state after 60 frames; cost per frame."""
    a, b = Cgl(1), FastCgl(1)
    for _ in range(60):
        a.frame(-1.0); b.frame(-1.0)
    err = float(np.abs(a.A - b.A).max())
    same = True
    for e in (-1.5, -0.5, 0.25):
        for _ in range(60):
            b.frame(e)
        a.A = b.A
        same &= a.count() == b.count()
    t = time.time()
    for _ in range(200):
        b.frame(-1.0); b.count()
    print(f"CHECK state difference after 60 frames {err:.1e}; counts equal: {same}; {(time.time() - t) * 5:.2f} ms per frame")
    assert same and err < 1e-2


def control(job):
    """eps moves at speed * (count - target) / 100 per second, clamped to [-1.5, 0.5], on a count 2 frames old."""
    s = FastCgl(job["seed"], job.get("start", "noise"))
    eps, c, e = job.get("eps0", -0.5), [], []
    for i in range(job["secs"] * FPS):
        if i == 60 * FPS and job.get("hit"):
            s.set_c1(3.0) if job["hit"] == "c1" else s.seed(job["hit"])
        s.frame(eps)
        c.append(s.count()); e.append(eps)
        eps = float(np.clip(eps + job["speed"] / FPS * (c[max(0, i - 2)] - job["target"]) / 100.0, -1.5, 0.5))
    return dict(job, count=c, eps=e)


def loop(pool):
    check()
    jobs = [dict(kind="hold", target=t, speed=v, seed=s, secs=120)
            for t in (20, 60, 100, 150, 190) for v in (0.05, 0.3, 2.0) for s in (1, 2)]
    jobs += [dict(kind="hit", target=t, speed=0.3, seed=1, secs=120, hit=h) for t in (60, 150) for h in ("noise", "uniform", "c1")]
    jobs += [dict(kind="cold", target=t, speed=0.3, seed=1, secs=120, start="uniform", eps0=0.5) for t in (60, 150)]
    r = pool.map(control, jobs, 1)
    json.dump(r, open(os.path.join(OUT, "loop.json"), "w"))
    print("LOOP, 1 s smoothing. Last 60 s: mean, 5th to 95th percentile; swings = crossings of target from below by")
    print("a band of 15 percent; share of time at each eps limit; eps range")
    for x in r:
        c = np.convolve(x["count"], np.ones(60) / 60, "same")[:-30]
        t = c[60 * FPS:]; e = np.array(x["eps"])[60 * FPS:]
        lo = hi = 0; st = None
        for v in t:
            if v > 1.15 * x["target"] and st != "h":
                hi += st == "l"; st = "h"
            elif v < 0.85 * x["target"]:
                st = "l"
        print(f"  {x['kind']:4s} target {x['target']:3d} speed {x['speed']:4.2f} s{x['seed']} {x.get('hit') or '':7s} "
              f"mean {t.mean():5.0f}  [{np.percentile(t, 5):.0f}, {np.percentile(t, 95):.0f}]  swings {hi}  "
              f"at -1.5 {np.mean(e <= -1.499):.0%}  at 0.5 {np.mean(e >= 0.499):.0%}  eps [{e.min():+.2f}, {e.max():+.2f}]"
              + (f"  count at 0/1/3/5/10/20/40 s after: {[round(c[int((60 + k) * FPS)]) for k in (0, 1, 3, 5, 10, 20, 40)]}" if x["kind"] == "hit" else "")
              + (f"  first at target: {np.argmax(c >= x['target']) / FPS:.0f} s" if x["kind"] == "cold" else ""))


def swing(pool):
    """Does the swing at a low target last? Target 60, 5 minutes. Writes swing.png (needs matplotlib)."""
    r = pool.map(control, [dict(kind="swing", target=60, speed=v, seed=s, secs=300) for v in (0.3, 2.0) for s in (1, 2, 3)], 1)
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, ax = plt.subplots(6, 1, figsize=(12, 13), sharex=True)
    for a, x in zip(ax, r):
        c = np.convolve(x["count"], np.ones(60) / 60, "same")[:-30]
        t, st, ups = np.arange(len(c)) / FPS, "h", []
        for k, v in enumerate(c):
            if v < 45:
                st = "l"
            elif v > 80 and st == "l":
                st = "h"; ups.append(k / FPS)
        print(f"  speed {x['speed']} s{x['seed']}: bursts (below 45 to above 80) at {[round(u) for u in ups]} s")
        a.plot(t, c, color="#1f5fa8", lw=1); a.axhline(60, color="#888", lw=.7)
        a.set_ylabel("count"); a.set_title(f"target 60, speed {x['speed']}, seed {x['seed']} (orange: eps, right axis)", fontsize=9)
        b = a.twinx(); b.plot(np.arange(len(x["eps"])) / FPS, x["eps"], color="#d9772b", lw=.8); b.set_ylim(-1.6, .6)
    ax[-1].set_xlabel("seconds at 60 fps"); fig.tight_layout(); fig.savefig(os.path.join(OUT, "swing.png"), dpi=80)


def lfo_run(job):
    """eps from f_lfo's Sine or Wobble (f_lfo.js: cosine glides between random points, each 0.5 to 1.5 nominal
    lengths) mapped from 0..1 to -1.5..0.5, or from the loop (target 60, speed 2)."""
    if job["src"] == "loop":
        return dict(job, **{k: v for k, v in control(dict(target=60, speed=2.0, seed=job["seed"], secs=job["secs"])).items() if k in ("count", "eps")})
    s, r, c, e = FastCgl(job["seed"]), np.random.default_rng(100 + job["seed"]), [], []
    a, b, pos, ln = r.random(), r.random(), 0.0, 0.5 + r.random()
    for i in range(job["secs"] * FPS):
        if job["src"] == "sine":
            v = 0.5 - 0.5 * np.sin(2 * np.pi * job["hz"] * i / FPS)
        else:
            pos += job["hz"] / FPS
            if pos >= ln:
                pos -= ln; a, b, ln = b, r.random(), 0.5 + r.random()
            v = a + (b - a) * (0.5 - 0.5 * np.cos(np.pi * pos / ln))
        lo = job.get("lo", -1.5)                    # f_lfo's `curve`, then the scale object
        eps = lo + (0.5 - lo) * v ** (4.0 ** job.get("curve", 0.0))
        s.frame(eps); c.append(s.count()); e.append(eps)
    return dict(job, count=c, eps=e)


def lfo(pool):
    """Is the pulse more than an LFO on eps? 3 minutes each; the first minute is left out."""
    kinds = [("loop", 0), ("sine", 0.075), ("sine", 0.05), ("wobble", 0.15)]
    r = pool.map(lfo_run, [dict(src=k, hz=h, seed=s, secs=180) for k, h in kinds for s in (1, 2, 3)]
                 + [dict(src="sine", hz=0.075, seed=s, secs=180, lo=l, curve=c) for l in (-1.5, -1.35, -1.2) for c in (0.0, -0.5, -1.0)
                    if (l, c) != (-1.5, 0.0) for s in (1, 2, 3)], 1)
    json.dump(r, open(os.path.join(OUT, "lfo.json"), "w"))
    print("LFO against the loop, 1 s smoothing: count low / median / high (5, 50, 95 percent), bursts (below 45 to")
    print("above 80), gaps between bursts, burst peaks")
    for x in r:
        c = np.convolve(x["count"], np.ones(60) / 60, "same")[60 * FPS:-30]
        st, ups, peaks = "h", [], []
        for k, v in enumerate(c):
            if v < 45:
                st = "l"
            elif v > 80 and st == "l":
                st = "h"; ups.append(k / FPS); peaks.append(v)
            if ups and st == "h":
                peaks[-1] = max(peaks[-1], v)
        print(f"  {x['src']:6s} {x['hz']:5.3f} Hz lo {x.get('lo', -1.5):+.2f} curve {x.get('curve', 0):+.1f} s{x['seed']}  {np.percentile(c, 5):4.0f} /{np.percentile(c, 50):4.0f} /{np.percentile(c, 95):4.0f}  "
              f"bursts {len(ups):2d}  gaps {[round(g) for g in np.diff(ups)]}  peaks {[round(q) for q in peaks]}")


def static(job):
    eps, start, seed = job
    s, c = Cgl(seed, start), []
    for _ in range(90 * FPS):
        s.frame(eps); c.append(s.count())
    return dict(eps=eps, start=start, seed=seed, count=c)


def ramp(job):
    """Settle at -1.5, sweep up to 0.5 and back down, each way in `secs`."""
    secs, seed = job
    s = Cgl(seed)
    for _ in range(20 * FPS):
        s.frame(-1.5)
    n = secs * FPS
    path = np.concatenate([np.linspace(-1.5, 0.5, n), np.linspace(0.5, -1.5, n)])
    c = []
    for e in path:
        s.frame(e); c.append(s.count())
    return dict(secs=secs, seed=seed, eps=path.tolist(), count=c)


def step(job):
    """30 s at eps a, then 60 s at eps b."""
    a, b, seed = job
    s, c = Cgl(seed), []
    for i in range(90 * FPS):
        s.frame(a if i < 30 * FPS else b); c.append(s.count())
    return dict(a=a, b=b, seed=seed, count=c)


def response(pool):
    E = [-1.5, -1.25, -1.0, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5]
    r1 = pool.map_async(static, [(e, st, s) for e in E for st in ("noise", "uniform") for s in (1, 2)], 1)
    r2 = pool.map_async(ramp, [(t, s) for t in (30, 120) for s in (1, 2)], 1)
    r3 = pool.map_async(step, [(a, b, s) for a, b in ((-1.5, -0.5), (-0.5, -1.5), (-1.0, 0.25), (0.25, -1.0)) for s in (1, 2)], 1)
    r = dict(static=r1.get(), ramp=r2.get(), step=r3.get())
    json.dump(r, open(os.path.join(OUT, "response.json"), "w"))
    print("STATIC mean (sd) of the last 30 s; first time at zero")
    for x in r["static"]:
        c = np.array(x["count"]); t = c[-30 * FPS:]
        z = np.flatnonzero(c[60:] == 0)
        print(f"  eps {x['eps']:+.2f} {x['start']:7s} s{x['seed']}  {t.mean():6.1f} ({t.std():4.1f})  at 5/15/30/60 s "
              f"{[int(c[k * FPS]) for k in (5, 15, 30, 60)]}  zero {'-' if not len(z) else round((z[0] + 60) / FPS, 1)}")
    print("RAMP count at eps, up then down")
    for x in r["ramp"]:
        n = x["secs"] * FPS; c = np.array(x["count"], float)
        sm = lambda i: c[max(0, i - 30):i + 30].mean()
        for name, f in (("up  ", lambda e: int((e + 1.5) / 2 * (n - 1))), ("down", lambda e: int(n + (0.5 - e) / 2 * (n - 1)))):
            print(f"  {x['secs']:3d} s each way s{x['seed']} {name}", [(e, round(sm(f(e)))) for e in E])
    print("STEP: mean before, mean of last 15 s, seconds to cover 63% and 90% (1 s smoothing)")
    for x in r["step"]:
        c = np.convolve(x["count"], np.ones(60) / 60, "same")
        a, b = c[20 * FPS:29 * FPS].mean(), c[-16 * FPS:-FPS].mean()
        q = (c[30 * FPS:] - a) / (b - a)
        print(f"  {x['a']:+.2f} -> {x['b']:+.2f} s{x['seed']}: {a:.0f} -> {b:.0f}, "
              f"{np.argmax(q > .63) / FPS:.1f} s, {np.argmax(q > .9) / FPS:.1f} s")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    what = sys.argv[1] if len(sys.argv) > 1 else "all"
    t0 = time.time()
    with Pool(max(1, os.cpu_count() - 2)) as pool:
        for name in ("check", "response", "loop", "swing", "lfo"):
            if what in (name, "all") and name in globals():
                globals()[name](pool)
    print(f"{time.time() - t0:.0f} s wall")
