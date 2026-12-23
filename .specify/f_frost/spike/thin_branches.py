"""Can frost's side branches be thinned, so a full frame stops looking engraved? 2026-12-22, Claude, offline. Straight grid, 270 cells high, nothing in Max.
Levers (ours, on top of the rule in frost_core.py):
  beta    starting vapor level (shipped plan: .45)          top    how fast vapor is topped up (.02 a step)
  young   a cell may only freeze beside ice younger than this many seconds, so old flanks stop sprouting (0 = off); ice whose neighbor melted counts as young again
  soft    drawing only: side branches melt into a gray tone (a wider blur), trunks stay sharp
LIMITS, written before the first run:
  T1 hatching at most two thirds of the plan's. Hatching = in 64 px windows of the 540-row picture, share of the fine-detail energy sitting in the one strongest stripe direction and spacing.
  T2 the ice still reaches everywhere cold: at least 90% of cold cells lie within 3% of the frame height of ice, after 40 s.
  T3 after a light leaves, half the ice is back within twice the plan's time.   T4 five minutes unpatched: no blow-up, never under 15% ice.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 .specify/f_frost/spike/thin_branches.py [sweep ...]
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, "scratch/experiments/look"]
import numpy as np
from numba import njit, prange
from scipy.ndimage import gaussian_filter, distance_transform_edt, map_coordinates
import frost_core as C
from frost_core import six, grid, centers, spots, Drive
A, HI, HP, R3, O = 16 / 9, 270, 540, C.R3, "scratch/experiments/look"


@njit(parallel=True)
def step(s, age, grow, hot, rnd, beta, top, melt, seeds, young, out, free, age2, grow2, dt):
    """frost_core.step with Fill 0, plus 'grow': seconds since this ice was last new or last beside a melt"""
    gh, gw = s.shape
    for j in prange(gh):
        for i in range(gw):
            a, b, c, d, e, f = six(s, j, i, gh, gw); m = max(a, b, c, d, e, f); ok = s[j, i] >= 1 or m >= 1
            if young > 0 and s[j, i] < 1 and m >= 1:
                ga, gb, gc, gd, ge, gf = six(grow, j, i, gh, gw); ok = min(ga if a >= 1 else 1e9, gb if b >= 1 else 1e9, gc if c >= 1 else 1e9, gd if d >= 1 else 1e9, ge if e >= 1 else 1e9, gf if f >= 1 else 1e9) < young
            free[j, i] = -1. if ok else s[j, i]
    for j in prange(gh):
        for i in range(gw):
            a, b, c, d, e, f = six(free, j, i, gh, gw); near = (max(a, 0.) + max(b, 0.) + max(c, 0.) + max(d, 0.) + max(e, 0.) + max(f, 0.)) / 6
            n = s[j, i] + .5 * near if free[j, i] < 0 else s[j, i] + .5 * (near - s[j, i]) + top * (beta - s[j, i])
            if free[j, i] >= 0: n = min(n, .99)
            if hot[j, i] and s[j, i] < 1: n = min(n, .99)
            if hot[j, i] and n > beta: n = n - melt if n - melt >= 1 else beta
            if not hot[j, i] and free[j, i] >= 0 and rnd[j, i] < seeds: n = 1.
            n = min(n, 1.6); ice = n >= 1; was = s[j, i] >= 1; out[j, i] = n
            age2[j, i] = age[j, i] + dt if ice and was else 0.
            ha, hb, hc, hd, he, hf = six(hot, j, i, gh, gw); grow2[j, i] = grow[j, i] + dt if ice and was and not (ha or hb or hc or hd or he or hf) else 0.


class F:
    def __init__(s, beta=.45, top=.02, young=0., soft=0., seeds=1., seed=0):
        s.gw, s.gh = grid(HI, A); s.p = np.float32(beta), np.float32(top), np.float32(.06); s.y, s.soft = np.float32(young), soft; s.r = np.random.default_rng(seed); n = HI * HI / R3; s.sd = np.float32(3.9 * seeds / (90 * n)); z = lambda: np.zeros((s.gh, s.gw), np.float32)
        s.s = z() + s.p[0]; s.s[s.r.random((s.gh, s.gw)) < .0006 * (180 / HI) ** 2 * seeds] = 1; s.age, s.grow, s.o, s.f, s.a2, s.g2 = z(), z(), z(), z(), z(), z(); s.d = Drive(1.1)
        y, x = np.mgrid[0:HP, 0:960].astype(np.float32); s.cx, s.cy = (x + .5) / HP * HI, (y + .5) / HP * HI; s.c = centers(s.gw, s.gh)
    def step(s, small, k=3):
        s.d.step(small, 1 / 30); s.w = s.d.at(s.gw, s.gh, A); hot = s.w > getattr(s, "thr", .06)
        for _ in range(k): step(s.s, s.age, s.grow, hot, s.r.random(s.s.shape, np.float32), *s.p, s.sd, s.y, s.o, s.f, s.a2, s.g2, np.float32(1 / 90)); s.s, s.o, s.age, s.a2, s.grow, s.g2 = s.o, s.s, s.a2, s.age, s.g2, s.grow
    def view(s):
        from bent_growth import draw
        v, g = draw((s.s >= 1).astype(np.float32), s.age, s.cx, s.cy); c = np.clip((v - .5) * HP / HI * .9 + .5, 0, 1); t = .3 + .7 * np.exp(-g / 15) * np.clip(g / .8, 0, 1); p = c * t
        if s.soft:                                                              # trunks: where the ice is wider than a side branch
            b = gaussian_filter(p, 3.); wide = np.clip((gaussian_filter(c, 2.) - .62) / .2, 0, 1); p = b * (1 - s.soft) ** 0 * (1 - wide) + p * wide if s.soft >= 1 else p + s.soft * (b * (1 - wide) + p * wide - p)
        return p


def hatch(p, n=64):
    w = np.hanning(n)[:, None] * np.hanning(n)[None]; fy, fx = np.fft.fftfreq(n)[:, None], np.fft.fftfreq(n)[None]; r = np.hypot(fx, fy); band = (r > .06) & (r < .3); out, wt = [], []
    for j in range(0, p.shape[0] - n + 1, n // 2):
        for i in range(0, p.shape[1] - n + 1, n // 2):
            q = p[j:j + n, i:i + n]; q = q - q.mean(); P = np.abs(np.fft.fft2(q * w)) ** 2 * band; S = sum(np.roll(P, (a, b), (0, 1)) for a in (-1, 0, 1) for b in (-1, 0, 1))
            if P.sum() > 0: out.append(2 * S.max() / P.sum()); wt.append(P.sum() ** .5)      # x 2: a stripe has two mirrored peaks
    return float(np.average(out, weights=wt))


def reach(f): d = distance_transform_edt(f.s < 1) / HI; return float((d[f.w < 0] < .03).mean())
VARS = {"plan": {}, "beta .35": dict(beta=.35), "beta .3": dict(beta=.3), "beta .6": dict(beta=.6), "top .005": dict(top=.005), "top .002": dict(top=.002), "top .0005": dict(top=.0005),
        "young .3": dict(young=.3), "young .1": dict(young=.1), "young .04": dict(young=.04), "beta .35, top .005": dict(beta=.35, top=.005), "soft 1": dict(soft=1)}


def sweep(names=None, secs=40, name="_thin"):
    from PIL import Image, ImageDraw
    T = []
    for n, k in (VARS if names is None else {q: VARS[q] for q in names}).items():
        f = F(**k); [f.step(spots(i / 30, A)) for i in range(secs * 30)]; p = f.view()
        print(f"{n:20} hatching {hatch(p):.3f} | ice {100 * (f.s >= 1).mean():.0f}% | cold within reach {100 * reach(f):.0f}% | contrast {p.std():.2f}", flush=True)
        im = Image.fromarray((255 * p[150:510, 200:840]).clip(0, 255).astype(np.uint8)); d = ImageDraw.Draw(im); d.rectangle((0, 0, 170, 14), fill=0); d.text((4, 2), n, fill=255); T.append(np.asarray(im))
    while len(T) % 3: T.append(0 * T[0])
    Image.fromarray(np.vstack([np.hstack(T[i:i + 3]) for i in range(0, len(T), 3)])).save(f"{O}/{name}.png")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["sweep"]: globals()[k]()
