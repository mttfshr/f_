"""Can the ice grow along curves, so a full frame stops looking engraved? 2026-12-22, Claude, offline. Method ours, map from model memory.
The grid lives in its own bent space: w = (exp(c z) - 1) / c with z the screen point (complex, frame heights, centered). It turns the grid by Im(c z) and
scales it by exp(Re(c z)) without shearing, and its inverse is z = log(1 + c w) / c, so warmth can be read, and the ice drawn, exactly. c = i x turn: one dial.
"rough" varies the vapor level from place to place (smooth noise, +-25%).
LIMITS, written before the first run:
  B1 six-fold order of edge directions over the frame (1 = every edge on the same three directions) at most half of the straight grid's.
  B2 a hole is where its light is: center within 1% of the frame height of the straight version's.
  B3 ferns between half and twice their normal size everywhere.   B4 at most 1.6 times the cells of the straight grid (cost).
  B5 five minutes unpatched: ice 30 to 95%, and on real footage contrast stays over 25% of its median.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 .specify/f_frost/spike/bent_growth.py [measure spacings clips]
"""
import os, sys, types
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, "scratch/experiments/look"]
import numpy as np
from numba import njit, prange
from scipy.ndimage import map_coordinates, gaussian_filter
import frost_core as C
src = open(f"{HERE}/frost_core.py").read().replace("cache=True", "cache=False").replace("top * (beta - s[j, i])", "top * (beta[j, i] - s[j, i])").replace("n > beta: n = n - melt if n - melt >= 1 else beta", "n > beta[j, i]: n = n - melt if n - melt >= 1 else beta[j, i]")
R = types.ModuleType("rough_core"); R.__file__ = f"{HERE}/frost_core.py"; exec(src, R.__dict__)
A, HI, R3 = 16 / 9, 270, C.R3


@njit(parallel=True, fastmath=True)
def draw(ice, age, cx, cy):
    """the plan's P-9 weights at given cell-width coordinates: (smoothed ice flag, mean age)"""
    gh, gw = ice.shape; V = np.zeros(cx.shape, np.float32); G = np.zeros(cx.shape, np.float32)
    for y in prange(cx.shape[0]):
        for x in range(cx.shape[1]):
            j0 = int(np.floor(cy[y, x] / R3 - .5)); W = 1e-9; v = 0.; g = 0.
            for j in range(j0 - 1, j0 + 3):
                off = .25 + .5 * (j & 1); i0 = int(np.floor(cx[y, x] - off))
                for i in range(i0 - 1, i0 + 3):
                    k = max(1 - ((cx[y, x] - i - off) ** 2 + (cy[y, x] - (j + .5) * R3) ** 2) / 1.5, 0.) ** 3
                    if k > 0: q = ice[min(max(j, 0), gh - 1), min(max(i, 0), gw - 1)]; W += k; v += k * q; g += k * q * age[min(max(j, 0), gh - 1), min(max(i, 0), gw - 1)]
            V[y, x] = v / W; G[y, x] = g / max(v, 1e-6)
    return V, G


class Bent:
    def __init__(s, turn=0., rough=0., H=540, seed=0):
        s.H, W = H, H * 16 // 9; c = 1j * turn; f = (lambda z: (np.exp(c * z) - 1) / c) if turn else (lambda z: z); inv = (lambda w: np.log(1 + c * w) / c) if turn else (lambda w: w)
        y, x = np.mgrid[0:H, 0:W]; z = (x + .5) / H - A / 2 + 1j * ((y + .5) / H - .5); w = f(z); m = 0 if not turn else 4 / HI
        lo = complex(w.real.min() - m, w.imag.min() - m); wd, ht = w.real.max() + m - lo.real, w.imag.max() + m - lo.imag
        s.gw, s.gh = int(round(wd * HI)), int(round(ht * HI / R3)); s.cx, s.cy = ((w.real - lo.real) * HI).astype(np.float32), ((w.imag - lo.imag) * HI).astype(np.float32); s.scale = np.exp(-turn * z.imag)   # cells per screen length, times HI
        j, i = np.mgrid[0:s.gh, 0:s.gw]; q = inv(lo + (i + .25 + .5 * (j % 2)) / HI + 1j * (j + .5) * R3 / HI); s.sx, s.sy = q.real + A / 2, q.imag + .5
        core = R if rough else C; n = HI * HI / R3; s.m = core.Frost(s.gw, s.gh, seeds=3.9 / (90 * n), start=.0006 * (180 / HI) ** 2, sps=90, seed=seed); s.d = C.Drive(1.1)
        if rough: g = gaussian_filter(np.random.default_rng(7).normal(size=(s.gh, s.gw)), 12); s.m.p[0] = (.45 * (1 + rough * np.clip(g / g.std() / 2, -1, 1))).astype(np.float32); s.m.s[s.m.s < 1] = s.m.p[0][s.m.s < 1]
        s.off = (s.sx < 0) | (s.sx > A) | (s.sy < 0) | (s.sy > 1)
    def step(s, small):
        s.d.step(small, 1 / 30); w = map_coordinates(s.d.d, [np.clip(s.sy, 0, 1) * 90 - .5, np.clip(s.sx, 0, A) * 90 - .5], order=1, mode="nearest"); s.m.hot = w > .06; s.m.run(3)
    def flag(s): ice = (s.m.s >= 1).astype(np.float32); v, g = draw(ice, s.m.age, s.cx, s.cy); return np.clip((v - .5) * s.H / HI / s.scale * .9 + .5, 0, 1), g
    def view(s): c, g = s.flag(); return c * (.3 + .7 * np.exp(-g / 15) * np.clip(g / .8, 0, 1))


VARS = {"straight": (0, 0), "straight, rough": (0, .25), "turn .7": (.7, 0), "turn 1.1": (1.1, 0), "turn 1.1, rough": (1.1, .25)}


def order(c):
    b = gaussian_filter(c, 1.); gy, gx = np.gradient(b); m = gx * gx + gy * gy; t = np.arctan2(gy, gx); return float(abs((m * np.exp(6j * t)).sum()) / m.sum())


def spacing(c):
    """added after the first run, because the edge measure above scores even the straight grid only 0.12: six-fold order of the fern spacing, from the spectrum"""
    P = np.abs(np.fft.fft2(c - gaussian_filter(c, 20))) ** 2; fy, fx = np.fft.fftfreq(c.shape[0])[:, None], np.fft.fftfreq(c.shape[1])[None]; r = np.hypot(fx, fy); k = (r > .02) & (r < .12); a = np.arctan2(fy, fx)[k]
    return float(abs((P[k] * np.exp(6j * a)).sum()) / P[k].sum())


def spacings():
    for n, (t, r) in VARS.items():
        b = Bent(t, r); [b.step(C.spots(i / 30, A)) for i in range(900)]; print(f"{n:16} six-fold order of the fern spacing {spacing(b.flag()[0]):.2f}", flush=True)


def measure():
    y, x = (np.mgrid[0:90, 0:160] + .5) / 90; one = .9 * np.exp(-((x - 1.35) ** 2 + (y - .3) ** 2) / (2 * .1 ** 2)).astype(np.float32); ref = None
    for n, (t, r) in VARS.items():
        b = Bent(t, r); [b.step(one) for _ in range(600)]; c, _ = b.flag(); o = order(c); h = gaussian_filter(c, 12) < .12; Y, X = np.mgrid[0:540, 0:960] / 540; near = h & (np.hypot(X - 1.35, Y - .3) < .3); cen = np.array([X[near].mean(), Y[near].mean()]); ref = cen if ref is None else ref
        b2 = Bent(t, r); ice = []
        for i in range(300 * 30):
            b2.step(C.spots(i / 30, A))
            if i % 30 == 29 and i > 300: ice.append(float((b2.m.s[~b2.off] >= 1).mean()))
        print(f"{n:16} B1 six-fold order {o:.2f} | B2 hole center off by {100 * np.hypot(*(cen - ref)):.2f}% of height | B3 fern size {1 / b.scale.max():.2f} to {1 / b.scale.min():.2f} | B4 cells {b.gw} x {b.gh}, {b.gw * b.gh / (480 * 312):.2f} times | B5 ice {100 * min(ice):.0f} to {100 * max(ice):.0f}%, still finite {np.isfinite(b2.m.s).all()}", flush=True)


def clips():
    from real_clip import Out, read, grid2
    vs = {k: Bent(*VARS[k]) for k in ("straight", "turn .7", "turn 1.1", "turn 1.1, rough")}; o = Out("frost_bent_unpatched", 1920, 1080)
    for i in range(40 * 30):
        for v in vs.values(): v.step(C.spots(i / 30, A))
        o.add(grid2(*[v.view() for v in vs.values()]))
    o.end(); vs = {k: Bent(*VARS[k]) for k in ("turn 1.1", "turn 1.1, rough")}; o = Out("frost_bent_real", 1920, 1080); sd = {k: [] for k in vs}
    for p in read(960, 540):
        L = []
        for k, v in vs.items(): v.step(p.reshape(90, 6, 160, 6).mean((1, 3))); L.append(v.view()); sd[k].append(L[-1].std())
        o.add(grid2(p, *L, np.maximum(p, L[1])))
    o.end(); print("B5 real footage, lowest contrast / median", {k: round(float(min(s[60:]) / np.median(s[60:])), 2) for k, s in sd.items()})


if __name__ == "__main__":
    for k in sys.argv[1:] or ["measure", "spacings", "clips"]: globals()[k]()
