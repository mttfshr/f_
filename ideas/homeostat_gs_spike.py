#!/usr/bin/env python3
"""Spike for ideas/homeostat.md: can a loop on f_gs's Regime balance it between gliders and maze?

    uv run --no-project --with numpy --with numba --with scipy --with pillow python3 ideas/homeostat_gs_spike.py check|step|loop|wind|gusts|regions|apart|ribbons

Offline, CPU, float32. f_gs at its defaults (Scale 3, Rate 1), 640 x 360 grid, 32 substeps a frame; equations and
regimes from tests/modules/gs/gs_mirror.py (`check` compares). Seconds are at 60 fps. Coverage = share of texels
with u > 0.1. Output: scratch/experiments/homeostat/gs_*.
"""
import json, os, sys, time
from multiprocessing import Pool
import numpy as np
import numba as nb
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
for p in ("tests/lib", "tests/modules/gs"):
    sys.path.insert(0, os.path.join(ROOT, p))
import gs_mirror as gs  # noqa: E402

OUT = os.path.join(ROOT, "scratch", "experiments", "homeostat")
H, W, SC, FPS, SUB = 360, 640, 3.0, 60, 32
DT = np.float32(gs.step_dt(SC, 1.0))


@nb.njit(fastmath=True, cache=True)
def substep(u, v, nu, nv, a, b, dt, ih2):
    h, w = u.shape
    one, two, four = np.float32(1), np.float32(2), np.float32(4)
    ab = a + b
    for y in range(h):
        n, s = (y - 1) % h, (y + 1) % h
        uc, un, us, vc, vn, vs = u[y], u[n], u[s], v[y], v[n], v[s]
        ou, ov = nu[y], nv[y]
        for x in range(1, w - 1):
            r = uc[x] * uc[x] * vc[x]
            ou[x] = uc[x] + ((un[x] + us[x] + uc[x - 1] + uc[x + 1] - four * uc[x]) * ih2 + r - ab * uc[x]) * dt
            ov[x] = vc[x] + ((vn[x] + vs[x] + vc[x - 1] + vc[x + 1] - four * vc[x]) * two * ih2 + a * (one - vc[x]) - r) * dt
        for x in (0, w - 1):
            l, q = (x - 1) % w, (x + 1) % w
            r = uc[x] * uc[x] * vc[x]
            ou[x] = uc[x] + ((un[x] + us[x] + uc[l] + uc[q] - four * uc[x]) * ih2 + r - ab * uc[x]) * dt
            ov[x] = vc[x] + ((vn[x] + vs[x] + vc[l] + vc[q] - four * vc[x]) * two * ih2 + a * (one - vc[x]) - r) * dt


@nb.njit(fastmath=True, cache=True)
def substep_map(u, v, nu, nv, A, B, dt, ih2):
    """substep with feed and kill per texel (f_gs's map inlet)."""
    h, w = u.shape
    one, two, four = np.float32(1), np.float32(2), np.float32(4)
    for y in range(h):
        n, s = (y - 1) % h, (y + 1) % h
        uc, un, us, vc, vn, vs, a, b = u[y], u[n], u[s], v[y], v[n], v[s], A[y], B[y]
        ou, ov = nu[y], nv[y]
        for x in range(1, w - 1):
            r = uc[x] * uc[x] * vc[x]
            ou[x] = uc[x] + ((un[x] + us[x] + uc[x - 1] + uc[x + 1] - four * uc[x]) * ih2 + r - (a[x] + b[x]) * uc[x]) * dt
            ov[x] = vc[x] + ((vn[x] + vs[x] + vc[x - 1] + vc[x + 1] - four * vc[x]) * two * ih2 + a[x] * (one - vc[x]) - r) * dt
        for x in (0, w - 1):
            l, q = (x - 1) % w, (x + 1) % w
            r = uc[x] * uc[x] * vc[x]
            ou[x] = uc[x] + ((un[x] + us[x] + uc[l] + uc[q] - four * uc[x]) * ih2 + r - (a[x] + b[x]) * uc[x]) * dt
            ov[x] = vc[x] + ((vn[x] + vs[x] + vc[l] + vc[q] - four * vc[x]) * two * ih2 + a[x] * (one - vc[x]) - r) * dt


class Gs:
    def __init__(self, seed):
        xy = np.stack([np.random.default_rng(seed).integers(0, W, gs.N_SEED), np.random.default_rng(seed + 50).integers(0, H, gs.N_SEED)], 1)
        t = gs.seed_field(H, W, xy, seed)
        self.u, self.v = t[..., 0].copy(), t[..., 1].copy()
        self.p, self.q = self.u.copy(), self.v.copy()

    def frame(self, regime, n=SUB):
        a, b = gs.feed_kill(regime)
        for _ in range(n):
            substep(self.u, self.v, self.p, self.q, a, b, DT, np.float32(1 / SC ** 2))
            self.u, self.p, self.v, self.q = self.p, self.u, self.q, self.v

    def frame_map(self, regime, luma, mix, n=SUB):
        """A gray map (R = G = luma) at `mix` percent: gs_mirror.map_feed_kill."""
        a0, b0 = gs.feed_kill(regime)
        t = np.float32(mix / 100)
        A = a0 * (1 - t) + np.float32(0.1) * luma * t
        B = b0 * (1 - t) + (np.float32(0.04) + np.float32(0.06) * luma) * t
        for _ in range(n):
            substep_map(self.u, self.v, self.p, self.q, A, B, DT, np.float32(1 / SC ** 2))
            self.u, self.p, self.v, self.q = self.p, self.u, self.q, self.v

    def cover(self):
        return float((self.u > 0.1).mean())


def strip(name, rows):
    """rows: [(label, [(caption, u), ...])] -> one PNG of small stills."""
    from PIL import Image, ImageDraw
    w, h, top = 320, 180, 18
    im = Image.new("L", (max(len(r[1]) for r in rows) * (w + 6), len(rows) * (h + 2 * top + 6)), 255)
    d = ImageDraw.Draw(im)
    for j, (label, pics) in enumerate(rows):
        y = j * (h + 2 * top + 6)
        d.text((4, y + 3), label, fill=0)
        for i, (cap, u) in enumerate(pics):
            im.paste(Image.fromarray((np.clip(u * gs.GAIN, 0, 1) * 255).astype(np.uint8)).resize((w, h)), (i * (w + 6), y + top))
            d.text((i * (w + 6) + 4, y + top + h + 2), cap, fill=0)
    im.save(os.path.join(OUT, name))


def check(pool=None):
    f = Gs(1)
    t = gs.state_tex(f.u, f.v)
    for _ in range(3 * SUB):
        t = gs.step_stage(t, regime=0.5, h=SC, rate=1.0)
    for _ in range(3):
        f.frame(0.5)
    err = max(np.abs(t[..., 0] - f.u).max(), np.abs(t[..., 1] - f.v).max())
    t0 = time.time()
    for _ in range(30):
        f.frame(0.5)
    print(f"CHECK against gs_mirror after 96 substeps: {err:.1e}; {(time.time() - t0) / 30 * 1000:.1f} ms per frame")
    assert err < 1e-4


def step_run(job):
    """Hold each regime of `path` for `secs` in turn."""
    f, cov, mov, pics = Gs(job["seed"]), [], [], []
    for k, r in enumerate(job["path"]):
        for i in range(job["secs"]):
            prev = f.u.copy()
            for _ in range(FPS):
                f.frame(r)
            cov.append(f.cover()); mov.append(float(np.abs(f.u - prev).mean() / max(f.u.mean(), 1e-6)))
            if i + 1 in (job["secs"] // 4, job["secs"]):
                pics.append((f"{len(cov)} s, regime {r:g}, cover {cov[-1]:.0%}", f.u.copy()))
    return dict(job, cover=cov, move=mov), pics


def step(pool):
    check()
    names = {0: "gliders", 1: "maze", 2: "worms", 3: "mitosis", 4: "chaos"}
    paths = [(0, 1, 0), (0, 0.5, 0), (0, 2, 0), (4, 1, 4), (4, 0.5, 3), (3, 1, 3)]
    r = pool.map(step_run, [dict(path=p, secs=40, seed=1) for p in paths], 1)
    for x, _ in r:
        s = x["secs"]
        print(f"  {' > '.join(names.get(k, f'regime {k}') for k in x['path']):28s} cover every 10 s "
              f"{[round(c * 100) for c in x['cover'][9::10]]}  change per s {[round(m, 2) for m in x['move'][9::10]]}")
    strip("gs_step.png", [(" > ".join(names.get(k, f"regime {k}") for k in x["path"]), p) for x, p in r])


def loop_run(job):
    """Regime 0 (gliders) to 1 (maze). Loop: the spec's rule, coverage 2 frames late. LFO: a sine over the same range."""
    f, reg, cov, regs, pics, mov = Gs(job["seed"]), 0.5, [], [], [], []
    for i in range(job["secs"] * FPS):
        if job["src"] == "sine":
            reg = 0.5 - 0.5 * np.cos(2 * np.pi * i / FPS / job["period"])
        f.frame(reg)
        cov.append(f.cover()); regs.append(float(reg))
        if job["src"] == "loop":
            reg = float(np.clip(reg - job["speed"] / FPS * (cov[max(0, i - 2)] - job["target"]), 0, 1))
        if i % FPS == 0:
            prev = f.u.copy()
        elif i % FPS == FPS - 1:
            mov.append(float(np.abs(f.u - prev).mean() / max(f.u.mean(), 1e-6)))
        left = job["secs"] - (i + 1) / FPS
        if left < job.get("show", 32) and (i + 1) % (FPS * job.get("show", 32) // 8) == 0:
            pics.append((f"{(i + 1) / FPS:.0f} s, regime {regs[-1]:.2f}, cover {cov[-1]:.0%}", f.u.copy()))
    return dict(job, cover=cov, regime=regs, move=mov), pics


def report(r, name):
    print("Second half, 1 s steps: coverage low / mean / high, Regime low / high, times coverage rose through its middle, died")
    rows = []
    for x, p in r:
        c, g = np.array(x["cover"]), np.array(x["regime"])
        h = len(c) // 2
        q = c[h::FPS]; mid = (q.max() + q.min()) / 2
        ups = int(((q[:-1] < mid) & (q[1:] >= mid)).sum()) if np.ptp(q) > 0.1 else 0
        dead = np.flatnonzero(c < 0.002)
        lab = f"loop, target {x['target']:.0%}, speed {x['speed']:g}" if x["src"] == "loop" else f"sine LFO, {x['period']} s"
        print(f"  {lab:30s} s{x['seed']}  {q.min():4.0%} / {q.mean():4.0%} / {q.max():4.0%}   {g[h:].min():.2f} / {g[h:].max():.2f}   "
              f"cycles {ups:2d}   {'died at %.0f s' % (dead[0] / FPS) if len(dead) else 'alive'}   every 5 s {[round(v * 100) for v in c[::5 * FPS]]}")
        rows.append((f"{lab}, seed {x['seed']}", p))
    strip(name, rows)


def loop(pool):
    jobs = [dict(src="loop", target=t, speed=v, seed=1, secs=100) for t in (0.3, 0.45, 0.6) for v in (0.5, 2, 8)]
    jobs += [dict(src="sine", period=p, seed=1, secs=100) for p in (13, 30)]
    r = pool.map(loop_run, jobs, 1)
    json.dump([x for x, _ in r], open(os.path.join(OUT, "gs_loop.json"), "w"))
    report(r, "gs_loop.png")


def video(sec, clip=700):
    """A stand-in for video: a slow fade, a scene cut every 9 s, and three soft blobs moving across. 0.02 to 0.9."""
    shot = int(sec // 9)
    r = np.random.default_rng(clip + shot)
    base = 0.12 + 0.35 * r.random() + 0.10 * np.sin(2 * np.pi * sec / 14)
    out = np.full((H, W), base, np.float32)
    x, y = np.arange(W, dtype=np.float32), np.arange(H, dtype=np.float32)
    for _ in range(3):
        cx, cy, vx, vy, sz, amp = r.random() * W, r.random() * H, r.normal() * 40, r.normal() * 25, 50 + 60 * r.random(), 0.45 * (r.random() * 2 - 0.7)
        t = sec - 9 * shot
        dx = (x - cx - vx * t + W / 2) % W - W / 2
        dy = (y - cy - vy * t + H / 2) % H - H / 2
        out += np.float32(amp) * np.exp(-dy ** 2 / (2 * sz ** 2))[:, None] * np.exp(-dx ** 2 / (2 * sz ** 2))[None, :]
    return np.clip(out, 0.02, 0.9).astype(np.float32)


CALM = 20                                                      # seconds before Hold is pressed and the wind starts


def wind_run(job):
    """Set Regime by hand, wait, press Hold (target = coverage now), then the wind starts. speed 0 = the dial stays put."""
    f, reg, cov, regs, pics = Gs(job["seed"]), job["regime"], [], [], []
    for i in range((CALM + job["secs"]) * FPS):
        if i == CALM * FPS:
            target = float(np.mean(cov[-FPS:]))
        if i < CALM * FPS:
            f.frame(reg)
        else:
            f.frame_map(reg, video(i / FPS - CALM, job.get("clip", 700)), job["mix"])
        cov.append(f.cover()); regs.append(float(reg))
        if i >= CALM * FPS:
            reg = float(np.clip(reg - job["speed"] / FPS * (cov[i - 2] - target), 0, 1))
        sec = (i + 1) / FPS - CALM
        if sec == int(sec) and int(sec) in (0, 6, 12, 20, 28, 36, 44, 52, 60):
            pics.append((f"{sec:.0f} s, regime {regs[-1]:.2f}, cover {cov[-1]:.0%}", f.u.copy()))
    return dict(job, cover=cov, regs=regs, target=target), pics


def check_map():
    f, lum = Gs(1), video(3.0)
    t, m = gs.state_tex(f.u, f.v), np.ones((H, W, 4), np.float32)
    m[..., 0] = m[..., 1] = lum
    for _ in range(SUB):
        t = gs.step_stage(t, regime=0.5, h=SC, rate=1.0, map_tex=m, mix=30.0)
    f.frame_map(0.5, lum, 30.0)
    err = max(np.abs(t[..., 0] - f.u).max(), np.abs(t[..., 1] - f.v).max())
    print(f"CHECK map path against gs_mirror after {SUB} substeps: {err:.1e}")
    assert err < 1e-4


def wind(pool):
    check_map()
    jobs = [dict(regime=g, mix=m, speed=v, seed=1, secs=60) for g in (0.25, 0.75) for m in (15, 30, 50) for v in (0, 2, 8)]
    r = pool.map(wind_run, jobs, 1)
    json.dump([x for x, _ in r], open(os.path.join(OUT, "gs_wind.json"), "w"))
    print("60 s of wind. Coverage held at Hold; mean miss; time within 8 points; low / high; time with the dial at a limit")
    rows = []
    for x, p in r:
        c, g = np.array(x["cover"])[CALM * FPS:], np.array(x["regs"])[CALM * FPS:]
        miss = np.abs(c - x["target"])
        dead = np.flatnonzero(c < 0.002)
        who = "locked dial" if x["speed"] == 0 else f"autopilot {x['speed']}"
        print(f"  start {x['regime']}, wind {x['mix']:2d}%, {who:12s} hold {x['target']:4.0%}  miss {miss.mean() * 100:4.1f}  within {np.mean(miss < 0.08):4.0%}  "
              f"{c.min():4.0%} / {c.max():4.0%}  at limit {np.mean((g <= 0) | (g >= 1)):4.0%}  {'alive' if not len(dead) else ('DIED at' if c[-1] < 0.002 else 'nearly died at') + ' %.0f s' % (dead[0] / FPS)}  "
              f"every 5 s {[round(v * 100) for v in c[::5 * FPS]]}")
        rows.append((f"start {x['regime']}, wind {x['mix']}%, {who}", p))
    strip("gs_wind.png", rows)


def gusts(pool):
    """The strongest wind on five more made-up clips: does the autopilot save the pattern?"""
    r = pool.map(wind_run, [dict(regime=0.25, mix=50, speed=v, seed=k, clip=1000 * k, secs=60) for k in range(2, 7) for v in (0, 8)], 1)
    for x, _ in r:
        c = np.array(x["cover"])[CALM * FPS:]
        print(f"  clip {x['clip']}, {'locked dial' if x['speed'] == 0 else 'autopilot 8':12s} hold {x['target']:4.0%}  miss {np.abs(c - x['target']).mean() * 100:4.1f}  "
              f"low {c.min():6.1%}  end {c[-1]:4.0%}  every 5 s {[round(v * 100) for v in c[::5 * FPS]]}")


BL = 8                                                         # control grid: 8 x 8 texel blocks, 45 x 80


@nb.njit(cache=True)
def spread(r, h, w):
    """Periodic bilinear upsample of the control grid to the solver grid."""
    ch, cw = r.shape
    out = np.empty((h, w), np.float32)
    for y in range(h):
        fy = (y + 0.5) * ch / h - 0.5
        y0 = int(np.floor(fy)); ty = fy - y0
        for x in range(w):
            fx = (x + 0.5) * cw / w - 0.5
            x0 = int(np.floor(fx)); tx = fx - x0
            a, b, c, d = r[y0 % ch, x0 % cw], r[y0 % ch, (x0 + 1) % cw], r[(y0 + 1) % ch, x0 % cw], r[(y0 + 1) % ch, (x0 + 1) % cw]
            out[y, x] = (a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty
    return out


def blur_kernel(sigma):
    """Gaussian on the control grid (sigma in solver texels), as a periodic Fourier factor; sigma 0 = whole-frame mean."""
    ky, kx = np.fft.fftfreq(H // BL)[:, None], np.fft.rfftfreq(W // BL)[None, :]
    if sigma == 0:
        g = np.zeros((H // BL, W // BL // 2 + 1)); g[0, 0] = 1.0
        return g
    return np.exp(-2 * np.pi ** 2 * (sigma / BL) ** 2 * (kx ** 2 + ky ** 2))


FLOW_AT = 30                                                   # seconds before the flow starts
CY, CX = np.meshgrid((np.arange(H // BL) + 0.5) * BL, (np.arange(W // BL) + 0.5) * BL, indexing="ij")


def flow_field(kind, v):
    """(vx, vy) on the control grid, texels per second, peak v."""
    if kind == "wind":
        return np.full(CX.shape, float(v)), np.zeros(CX.shape)
    if kind == "vortex":
        dx, dy, R = CX - W / 2, CY - H / 2, 90.0
        k = v / R * np.exp(0.5 * (1 - (dx ** 2 + dy ** 2) / R ** 2))
        return -k * dy, k * dx
    a, b = 2 * np.pi * CX * 2 / W, 2 * np.pi * CY / H             # cells: four counter-turning swirls, periodic
    return v * np.sin(a) * np.cos(b), -v * np.cos(a) * np.sin(b) * (2 / W) / (1 / H)


def stripes(job, sec):
    """A plain Regime picture with no memory: hard-ish stripes or rings, still, scrolling or wound by the vortex."""
    x, y, t = CX - W / 2, CY - H / 2, max(0.0, sec - FLOW_AT)
    if job.get("flow") == "wind":
        x = x - job["v"] * t
    elif job.get("flow") == "vortex":
        th = -job["v"] / 90.0 * np.exp(0.5 * (1 - (x ** 2 + y ** 2) / 90.0 ** 2)) * t
        x, y = x * np.cos(th) - y * np.sin(th), x * np.sin(th) + y * np.cos(th)
    d = np.hypot(x, y) if job.get("rings") else x
    return np.clip(0.5 + 2.0 * np.sin(2 * np.pi * d / job["period"]), 0, 1)


def region_run(job):
    """Each area remembers its own recent coverage (a fading average, `tau` seconds) and sets its own Regime, 0 to 1.
    fixed:  Regime 0.5 everywhere (the control)
    lean:   Regime = 0.5 - gain * (memory - 0.42): busy areas are calmed in proportion
    tire:   an area is pushed toward maze until its memory passes 0.52, then toward gliders until it falls below 0.30;
            Regime takes `ramp` seconds to cross the range"""
    f, kern = Gs(job["seed"]), blur_kernel(job.get("sigma", 24))
    mem, reg = np.zeros((H // BL, W // BL)), np.full((H // BL, W // BL), 0.5)
    rising, every, cs, rs, cov, pics = np.ones_like(mem, bool), 4, [], [], [], []
    rng, pace = np.random.default_rng(job["seed"] + 300), 1.0

    def patchy():                                              # a smooth random field, values spread evenly over 0..1
        n = np.fft.irfft2(np.fft.rfft2(rng.standard_normal(mem.shape)) * blur_kernel(45), s=mem.shape)
        return (n.ravel().argsort().argsort() / (n.size - 1)).reshape(n.shape)

    if job.get("start") == "mixed":                            # areas begin at different points of the cycle
        reg, rising = patchy(), patchy() > 0.5
        mem += 0.41
    if job.get("uneven"):                                      # some areas tire and recover faster than others
        pace = 1 + job["uneven"] * (2 * patchy() - 1)
    for i in range(job["secs"] * FPS):
        if i % every == 0:
            c = (f.u > 0.1).reshape(H // BL, BL, W // BL, BL).mean((1, 3))
            loc = np.fft.irfft2(np.fft.rfft2(c) * kern, s=c.shape)
            if job["kind"] in ("lean", "tire"):
                mem += (loc - mem) * (1 - np.exp(-pace * every / FPS / job["tau"]))
            if job["kind"] == "tire" and job.get("flow") and i >= FLOW_AT * FPS and i % 12 == 0:
                vx, vy = flow_field(job["flow"], job["v"])       # carry the memory, the Regime and the push along the flow
                at = [(CY - vy * 12 / FPS) / BL - 0.5, (CX - vx * 12 / FPS) / BL - 0.5]
                go = lambda z: ndimage.map_coordinates(z, at, order=3, mode="grid-wrap")
                mem, reg, rising = go(mem), np.clip(go(reg), 0, 1), go(rising.astype(float)) > 0.5
            if job["kind"] == "stripes":
                reg = stripes(job, i / FPS)
            if job["kind"] == "lean":
                reg = np.clip(0.5 - job["gain"] * (mem - 0.42), 0, 1)
            elif job["kind"] == "tire":
                rising = np.where(mem > 0.52, False, np.where(mem < 0.30, True, rising))
                reg = np.clip(reg + np.where(rising, 1, -1) * pace * every / FPS / job["ramp"], 0, 1)
            a, b = np.interp(reg, [0, 1], [gs.REGIMES[0][0], gs.REGIMES[1][0]]), np.interp(reg, [0, 1], [gs.REGIMES[0][1], gs.REGIMES[1][1]])
            A, B = spread(a.astype(np.float32), H, W), spread(b.astype(np.float32), H, W)
        for _ in range(SUB):
            substep_map(f.u, f.v, f.p, f.q, A, B, DT, np.float32(1 / SC ** 2))
            f.u, f.p, f.v, f.q = f.p, f.u, f.q, f.v
        if i % FPS == FPS - 1:
            c = (f.u > 0.1).reshape(H // BL, BL, W // BL, BL).mean((1, 3))
            cs.append(np.fft.irfft2(np.fft.rfft2(c) * blur_kernel(job.get("look", 24)), s=c.shape)); rs.append(reg.copy()); cov.append(f.cover())
        left = job["secs"] - (i + 1) / FPS
        if left < 40 and (i + 1) % (5 * FPS) == 0:
            pics.append((f"{(i + 1) / FPS:.0f} s, cover {f.cover():.0%}, regime {reg.min():.2f} to {reg.max():.2f}", f.u.copy()))
    return dict(job, cover=cov, regs=np.array(rs)) if job.get("look") else dict(job, cover=cov), np.array(cs), pics


def regions(pool):
    jobs = [dict(kind="fixed"), dict(kind="lean", tau=2, gain=4), dict(kind="lean", tau=2, gain=12), dict(kind="lean", tau=10, gain=4),
            dict(kind="lean", tau=10, gain=12), dict(kind="tire", tau=2, ramp=4), dict(kind="tire", tau=6, ramp=4),
            dict(kind="tire", tau=2, ramp=4, sigma=60), dict(kind="tire", tau=2, ramp=4, sigma=0), dict(kind="tire", tau=1, ramp=8)]
    r = pool.map(region_run, [dict(j, seed=1, secs=90) for j in jobs], 1)
    print("Last 45 s, local coverage (24 texel blur), points: difference between areas at one moment; change of one area over")
    print("time; share of areas that crossed 42 percent upward at least once, and mean crossings; whole-frame coverage low / high")
    rows = []
    for x, c, p in r:
        t = c[45:] * 100
        up = ((t[:-1] < 42) & (t[1:] >= 42) & (np.ptp(t, 0) > 15)).sum(0)
        lab = {"fixed": "fixed Regime 0.5", "lean": f"lean, memory {x.get('tau')} s, gain {x.get('gain')}",
               "tire": f"tire, memory {x.get('tau')} s, ramp {x.get('ramp')} s, reach {x.get('sigma', 24) or 'whole frame'}"}[x["kind"]]
        cv = np.array(x["cover"][45:])
        print(f"  {lab:46s} areas {t.std((1, 2)).mean():4.1f}  time {t.std(0).mean():4.1f}  crossed {np.mean(up > 0):4.0%} x{up.mean():.1f}   frame {cv.min():4.0%} / {cv.max():4.0%}")
        rows.append((lab, p))
    strip("gs_regions.png", rows)


def apart(pool):
    """`tire` again, with the areas started out of step or given different speeds: do they stay different?"""
    T = dict(kind="tire", tau=2, ramp=4, secs=90)
    jobs = [("out of step", dict(T, start="mixed", seed=k)) for k in (1, 2, 3)]
    jobs += [("out of step, memory 6 s", dict(T, start="mixed", tau=6, seed=1)), ("out of step, reach 60", dict(T, start="mixed", sigma=60, seed=1)),
             ("out of step, reach 10", dict(T, start="mixed", sigma=10, seed=1))]
    jobs += [("uneven speeds 40%", dict(T, uneven=0.4, seed=k)) for k in (1, 2, 3)] + [("both", dict(T, start="mixed", uneven=0.4, seed=1))]
    r = pool.map(region_run, [j for _, j in jobs], 1)
    print("Local coverage, points: difference between areas, averaged over each 15 s; then one area over time and the whole")
    print("frame's low / high, last 45 s. (All in step: areas about 3. Fixed Regime: areas about 4)")
    rows = []
    for (lab, _), (x, c, p) in zip(jobs, r):
        d = (c * 100).std((1, 2)); cv = np.array(x["cover"][45:])
        print(f"  {lab:26s} s{x['seed']}  areas {[round(float(d[k:k + 15].mean()), 1) for k in range(0, 90, 15)]}  time {(c[45:] * 100).std(0).mean():4.1f}  frame {cv.min():4.0%} / {cv.max():4.0%}")
        rows.append((f"{lab}, seed {x['seed']}", p))
    strip("gs_apart.png", rows)


def ribbons(pool):
    """Is the memory needed (plain stripes instead), and can the ribbons drift (the memory carried along a flow)?"""
    T = dict(kind="tire", tau=2, ramp=4, start="mixed", sigma=60)
    S = dict(kind="stripes")
    jobs = [("plain stripes, still, 107 texels", dict(S, period=W / 6)), ("plain stripes, still, 53 texels", dict(S, period=W / 12)),
            ("plain rings, still", dict(S, period=W / 6, rings=1)), ("plain stripes, scrolling 10", dict(S, period=W / 6, flow="wind", v=10)),
            ("plain stripes in a vortex 15", dict(S, period=W / 6, flow="vortex", v=15)),
            ("ribbons, wind 10", dict(T, flow="wind", v=10)), ("ribbons, wind 25", dict(T, flow="wind", v=25)),
            ("ribbons in a vortex 15", dict(T, flow="vortex", v=15)), ("thin ribbons in a vortex 15", dict(T, flow="vortex", v=15, sigma=24)),
            ("ribbons in four cells 15", dict(T, flow="cells", v=15))]
    r = pool.map(region_run, [dict(j, seed=1, secs=90, look=12) for _, j in jobs], 1)
    print("Coverage at 12 texel blur, points. Contrast between areas at 28 / 45 / 60 / 75 / 89 s; likeness (correlation) of the frame to")
    print("itself 5 s later before and after the flow starts; contrast of the Regime map at 28 and 89 s; sideways speed, texels per s")
    rows = []
    for (lab, j), (x, c, p) in zip(jobs, r):
        con = [round(float(c[k].std() * 100), 1) for k in (28, 45, 60, 75, 89)]
        like = lambda a, b: np.mean([np.corrcoef(c[k].ravel(), c[k + 5].ravel())[0, 1] for k in range(a, b)])
        sp = []
        for k in range(50, 84):
            q = np.fft.irfft((np.fft.rfft(c[k + 5] - c[k + 5].mean(), axis=1) * np.conj(np.fft.rfft(c[k] - c[k].mean(), axis=1))).sum(0), n=W // BL)
            sh = int(np.argmax(np.where(np.minimum(np.arange(W // BL), W // BL - np.arange(W // BL)) * BL <= 45 * 3, q, -1e9)))
            sp.append((sh if sh <= W // BL // 2 else sh - W // BL) * BL / 5)
        rg = x["regs"]
        print(f"  {lab:34s} contrast {con}  likeness {like(18, 25):.2f} > {like(50, 84):.2f}  map {rg[28].std():.2f} > {rg[89].std():.2f}  sideways {np.median(sp):+.0f}  "
              f"frame {min(x['cover'][45:]):.0%} / {max(x['cover'][45:]):.0%}")
        rows.append((lab, p))
    strip("gs_ribbons.png", rows)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    t0 = time.time()
    Gs(1).frame(0)                                             # compile once, before the workers start
    Gs(1).frame_map(0, video(0.0), 10); spread(np.zeros((H // BL, W // BL), np.float32), H, W)
    with Pool(10) as pool:
        globals()[sys.argv[1]](pool)
    print(f"{time.time() - t0:.0f} s wall")
