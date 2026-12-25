"""A draining soap film as something to play: do weight, draining and popping add what a flow plus a color map cannot? 2026-12-22, Claude, offline. Nothing in Max.
MODEL. A film in a closed frame, 256 x 144 flow cells, 512 x 288 thickness cells; h is thickness in microns, lengths are in frame widths, y points down.
  flow       u_t + (u.grad)u = -grad p + Weight .5 (h-.3)/max(h,.3) + gestures - u + 5e-4 lap u,  div u = 0        thick sinks, thin rises (force balance: Monier 2025); slip walls
  thickness  h_t + (u+w).grad h = -h div w - Drain .25 h^(5/2) + feed + 4e-6 lap h                                   draining law from Monier 2025; w is the push of an opening hole
  feed       uneven thick liquid (.6) enters along the edges facing up; patches of thin film (.05) come off the edges facing down (stands for marginal regeneration)
  pop        an edge distance phi (hole where phi < 0) opens for .5 s at V = .145 sqrt(.4/h) widths/s (Taylor-Culick: thin film opens faster), then closes at a rate set by Heal.
             The swept liquid piles into a thick rim (up to 1.0, the rest is lost); the closed hole is new film .04 thick, which is light and rises. Four holes at once, one per texture channel, each with its own clock; a fifth replaces the oldest. The hole does not drift with the flow.
  color      two-beam interference, reflected light sin^2(2 pi 1.33 h / wavelength), summed over wavelength with the Wyman fit to the eye's response; averaged over a 12% range of path (a broad light), or one lamp color (589 nm) instead
  picture    bright = warm = thin: h is pulled to .65 - .6 brightness at Hold per second (a made-up coupling)
CONTROL "chain": same flow solver with f_vf_fluid's default damping (drag .3, viscosity 6e-5), same color map, start and gestures, thickness only carried (no weight, drain, feed, pop); it stands for f_vf_fluid + f_vf_advect + a color map.
CONTROL "fed": also has the drain, feed and pop, and lacks only the weight.
CHANGED after runs (limits untouched). By eye, from stills: film about three times thinner, the feed gathered into separate streams, weight centered on .3, broad light, rim capped at 1.0, a diffusion bug fixed.
  After the first full run, which missed L2 (frame to frame .20 to .24, spread .06), L4 (closed in .2 to .5 of Heal) and L7 at Hold .5 and 4: slower and thicker flow (weight 2 to .5, drag .5 to 1, viscosity
  1e-4 to 5e-4), wider feed streams, less diffusion; the hole edge closes by a slope step (its speed then matched to Heal: it had closed in .7 of it) and is no longer carried; overlapping pops had cut each other into angular shapes, so each hole got its own channel; "chain" got f_vf_fluid's own damping, which favors it.
  2026-12-23, after the gap tests (at the end of the file): the hole opened 1.5 times larger in area at 30 fps, because its speed was read inside its own rim; it now reads the film .035 ahead, with V .21 to .145 and the closing speed
  .088 to .077 to keep the size and time of the clip. Tall and square frames were too even in thickness (L2 spread .12 to .14); the feed band now widens with the film's height along gravity (no change at 16:9 upright).
LIMITS, written before the first run and never changed. Picture difference = rms difference over the untouched twin's std, all color channels.
  L1 finite, h within 0..4, speed under 3 widths/s for 5 minutes at 16 dial corners (Drain 0/1, Feed 0/1, Weight 0/2, tilt 0/90 deg) while being stirred and popped every 5 s.
  L2 untouched, 60 to 90 s, 3 seeds: changes at least 30% over 2 s; frame to frame at most 15%; picture std at least .08; 10 to 90% spread of h at least .15.
  L3 each gesture (stir, tilt, blow, pop): 10% within .5 s and 40% within 3 s, 3 seeds, worst one counts.
  L4 a pop closes (hole area under 5% of its peak) within 25% of Heal, counted from the end of opening, for Heal 1, 3 and 8 s.
  L5 against "chain", 60 s after the last gesture: the film's change over 2 s is at least 3 times the chain's. Against "fed": at least 2 times.
  L6 thin rises: correlation of h with downward speed at least .2 in the film, and within .1 of zero in "fed".
  L7 a held picture: correlation of brightness with thinness at least .5 after 10 s, still changing at least 20% over 2 s.
  L8 at most 12 passes a frame.
COST (counted, not measured): flow 7 (carry + forces, 4 transforms, spectral step, hold), thickness 2 (step, hold), edge distance of four holes 2 (step, hold), color 1 = 12. f_vf_fluid is 8 by the same count.
SOURCES (opened 2026-12-22)
- Thin-film interference (Wikipedia), https://en.wikipedia.org/wiki/Thin-film_interference. License: CC BY-SA 4.0. Took: formula (path 2 n d cos, half-wave shift).
- Soap Film Drainage Using a Centrifugal Thin Film Balance (Monier, Gutierrez, Claudet, Celestini, Brouzet, Raufaste), https://arxiv.org/html/2511.08194v2. License: CC BY 4.0. Took: formulas (h^(5/2) thinning, force on a patch by thickness contrast).
- Self-similar and Universal Dynamics in Drainage of Mobile Soap Films (Monier, Gauci, Claudet, Celestini, Brouzet, Raufaste), https://ar5iv.labs.arxiv.org/html/2401.03931. License: none stated on the page. Took: idea (thin elements form at the frame and rise), thickness range.
- Holes and cracks in rigid foam films (Petit, Le Merrer, Biance), https://ar5iv.arxiv.org/html/1503.06197. License: none stated on the page. Took: formula (Taylor-Culick speed).
- Simple Analytic Approximations to the CIE XYZ Color Matching Functions (Wyman, Sloan, Shirley), JCGT 2(2) 2013, https://www.haralick.org/DV/XYZJCGT.pdf. License: CC BY-ND 3.0. Took: constants (equation 2).
- Optimized Setup for 2D Convection Experiments in Thin Liquid Films (Winkler, Abel), https://ar5iv.labs.arxiv.org/html/1510.09097. License: none stated on the page. Took: nothing.
- From model memory, not checked: index 1.33, XYZ to sRGB matrix, slip-wall sine/cosine projection, front growth by a ring of samples, Catmull-Rom sampling.
Run from the repo root: PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/soap_film_spike.py numbers|clip|gaps
"""
import os, sys, subprocess
from itertools import product
import numpy as np
from scipy import fft
from numba import njit

W, H, FPS = map(int, os.environ.get("SOAP", "256,144,60").split(","))      # flow cells and frame rate; the gap tests set this for other frames
TW, TH, DT = 2 * W, 2 * H, 1 / FPS
L, TL = max(W, H), 2 * max(W, H)                                    # cells along the long side, the unit of length (= the width at 16:9)
OPEN, VC, BAND, AHEAD = .5, .145, .02, .035                                       # seconds of opening, front speed at h = .4, half width of the stored edge distance, how far ahead the opening edge reads the film
O = "scratch/experiments/look"
F = np.float32
kx, ky = np.pi * np.arange(W)[None, :] * L / W, np.pi * np.arange(H)[:, None] * L / H
k2 = kx ** 2 + ky ** 2; k2[0, 0] = 1; DEC = np.exp(-DT * (1 + 5e-4 * k2)); DEC_CHAIN = np.exp(-DT * (.3 + 6e-5 * k2))      # the chain keeps f_vf_fluid's own default damping
X, Y = np.meshgrid((np.arange(W) + .5) / L, (np.arange(H) + .5) / L)
XM, A = W / L, H / L                                                # frame width and height


@njit(inline="always")
def bil(a, x, y):
    h, w = a.shape; x = min(max(x, 0.), w - 1.001); y = min(max(y, 0.), h - 1.001); i, j = int(x), int(y); f, g = x - i, y - j
    return (a[j, i] * (1 - f) + a[j, i + 1] * f) * (1 - g) + (a[j + 1, i] * (1 - f) + a[j + 1, i + 1] * f) * g


@njit(fastmath={"contract", "arcp", "reassoc", "nsz"})
def cub(a, x, y):
    """Catmull-Rom, held inside the four nearest values so it cannot overshoot"""
    h, w = a.shape; x = min(max(x, 0.), w - 1.001); y = min(max(y, 0.), h - 1.001); i, j = int(x), int(y); f, g = x - i, y - j
    cx = (-.5 * f + f * f - .5 * f ** 3, 1 - 2.5 * f * f + 1.5 * f ** 3, .5 * f + 2 * f * f - 1.5 * f ** 3, -.5 * f * f + .5 * f ** 3)
    cy = (-.5 * g + g * g - .5 * g ** 3, 1 - 2.5 * g * g + 1.5 * g ** 3, .5 * g + 2 * g * g - 1.5 * g ** 3, -.5 * g * g + .5 * g ** 3)
    s = 0.; i0, i3 = max(i - 1, 0), min(i + 2, w - 1)
    for m in range(4): jj = min(max(j + m - 1, 0), h - 1); s += cy[m] * (cx[0] * a[jj, i0] + cx[1] * a[jj, i] + cx[2] * a[jj, i + 1] + cx[3] * a[jj, i3])
    p, q, r, t = a[j, i], a[j, i + 1], a[j + 1, i], a[j + 1, i + 1]
    return min(max(s, min(p, q, r, t)), max(p, q, r, t))


@njit
def carry(u, v, U, V):
    s = DT * L
    for j in range(H):
        for i in range(W): x, y = i - s * u[j, i], j - s * v[j, i]; U[j, i] = cub(u, x, y); V[j, i] = cub(v, x, y)


@njit(fastmath={"contract", "arcp", "reassoc", "nsz"})
def film(h, ph, ck, u, v, h2, ph2, drain, feed, gx, gy, close, life, turn, na, nb, pic, hold):
    """one step of thickness and edge distance; na, nb are uneven-supply tables along x and y for the thick and the thin edges"""
    pull = 1 - np.exp(-hold * DT); ext = (abs(gx) * XM + abs(gy) * A) / .5625; ca, sa = np.cos(turn + np.arange(16) * np.pi / 8), np.sin(turn + np.arange(16) * np.pi / 8)
    for j in range(TH):
        y = (j + .5) / TL
        for i in range(TW):
            x = (i + .5) / TL; ux, uy = bil(u, x * L - .5, y * L - .5), bil(v, x * L - .5, y * L - .5)
            # edge distance of each hole: ring minimum while opening, ring maximum while closing
            sx, sy = i - DT * ux * TL, j - DT * uy * TL; wx = wy = dv = 0.; low = BAND
            for o in range(4):
                c = ck[o]; p = ph[o, j, i]
                if c > life: p = BAND
                elif c < OPEN or p < BAND * .9999:                   # closing cannot change film that is already whole
                    op = c < OPEN; hs = h[j, i]
                    if op and p < BAND * .98:                        # speed from the film ahead of the rim, so the rim's own build-up (which depends on the frame rate) cannot change it
                        ax = (ph[o, j, min(i + 1, TW - 1)] - ph[o, j, max(i - 1, 0)]); ay = (ph[o, min(j + 1, TH - 1), i] - ph[o, max(j - 1, 0), i]); n = (ax * ax + ay * ay) ** .5 + 1e-9
                        hs = bil(h, i + (AHEAD - p) * TL * ax / n, j + (AHEAD - p) * TL * ay / n)
                    sp = VC * min(max((.4 / max(hs, .05)) ** .5, .8), 1.4) if op else close; r = sp * DT * TL if op else 1.5; b = p
                    for k in range(16): q = bil(ph[o], i + r * ca[k], j + r * sa[k]); b = min(b, q) if op else max(b, q)
                    if op and p < BAND * .98 and p < low:            # the push: outward at the edge's speed, fading over .012 ahead of it
                        ax = (ph[o, j, min(i + 1, TW - 1)] - ph[o, j, max(i - 1, 0)]); ay = (ph[o, min(j + 1, TH - 1), i] - ph[o, max(j - 1, 0), i]); n = (ax * ax + ay * ay) ** .5 + 1e-9
                        e = np.exp(-max(p, 0.) / .012); wx, wy = sp * e * ax / n, sp * e * ay / n; dv = -sp * e / .012 if p > 0 else 0.
                    p = b if op else min(p + (b - p) * sp * DT * TL / r, BAND)
                ph2[o, j, i] = p; low = min(low, p)
            q = cub(h, sx - DT * wx * TL, sy - DT * wy * TL); q = max(q, min(q * (1 - DT * max(dv, -20.)), 1.))
            X_, Y_ = sx - DT * wx * TL, sy - DT * wy * TL; lap = bil(h, X_ - 1, Y_) + bil(h, X_ + 1, Y_) + bil(h, X_, Y_ - 1) + bil(h, X_, Y_ + 1) - 4 * bil(h, X_, Y_); q += DT * 4e-6 * TL * TL * lap
            q -= DT * drain * .25 * max(q, 0.) ** 2 * max(q, 0.) ** .5
            for d, along, up in ((y, x, gy), (A - y, x, -gy), (x, y, gx), (XM - x, y, -gx)):       # top, bottom, left, right; up > 0 where the edge faces up
                if d > .12: continue
                e = np.exp(-d / (.012 * ext)); m = min(int(along * TL), TL - 1)
                if up > 0: q += DT * 8 * feed * up * e * na[m] * (.6 - q)
                else: q += DT * 8 * feed * -up * e * nb[m] * (.05 - q)
            if hold > 0: q += pull * (.65 - .6 * pic[j, i] - q)
            if low < 0: q += (1 - .7 ** (DT * 60)) * (.04 - q)
            h2[j, i] = min(max(q, 0.), 4.)


class Film:
    def __init__(s, seed=0, **dials):
        s.d = dict(drain=.5, feed=.5, weight=1., tilt=0., heal=3., hold=0.); s.d.update(dials); s.r = np.random.default_rng(seed); s.t = 0.
        s.u = np.zeros((H, W)); s.v = np.zeros((H, W)); s.ph = np.full((4, TH, TW), BAND); s.ck = np.full(4, 1e4); s.k = 0; s.pic = np.zeros((TH, TW)); s.mode = "film"
        s.ps = s.r.uniform(0, 2 * np.pi, (2, 6)); s.f = s.r.uniform(2, 14, (2, 6)); s.w = s.r.uniform(-1.2, 1.2, (2, 6))
        y, x = np.mgrid[0:TH, 0:TW] / TL; n = sum(np.sin(2 * np.pi * (a * x + b * y) + c) for a, b, c in zip(s.r.uniform(-5, 5, 8), s.r.uniform(-5, 5, 8), s.r.uniform(0, 6, 8)))
        s.h = np.clip(.05 + .45 * y / A + .02 * n, .03, 2)

    def twin(s, mode=None):
        t = Film(0); t.__dict__.update({k: (v.copy() if isinstance(v, (np.ndarray, dict)) else v) for k, v in s.__dict__.items()}); t.mode = mode or s.mode; return t

    def pop(s, x, y):
        if s.mode == "chain": return
        X2, Y2 = np.meshgrid((np.arange(TW) + .5) / TL, (np.arange(TH) + .5) / TL); r = np.hypot(X2 - x, Y2 - y); s.ph[s.k] = np.clip(r - .008, -BAND, BAND); s.ck[s.k] = 0.; s.k = (s.k + 1) % 4

    def step(s, push=()):
        """push: list of (x, y, ax, ay, radius), acceleration in widths/s^2"""
        d = s.d; g = np.radians(d["tilt"]); gx, gy = np.sin(g), np.cos(g); full = s.mode != "chain"; U, V = np.empty_like(s.u), np.empty_like(s.v); carry(s.u, s.v, U, V)
        if s.mode == "film" and d["weight"] > 0:
            hc = s.h.reshape(H, 2, W, 2).mean((1, 3)); b = DT * .5 * d["weight"] * (hc - .3) / np.maximum(hc, .3); U += b * gx; V += b * gy
        for x, y, ax, ay, r in push: e = DT * np.exp(-((X - x) ** 2 + (Y - y) ** 2) / (2 * r * r)); U += ax * e; V += ay * e
        a = fft.dct(fft.dst(U, 2, axis=1, norm="ortho"), 2, axis=0, norm="ortho"); b = fft.dst(fft.dct(V, 2, axis=1, norm="ortho"), 2, axis=0, norm="ortho")
        P, Q = np.zeros((H, W)), np.zeros((H, W)); P[:, 1:] = a[:, :-1]; Q[1:, :] = b[:-1, :]      # line both up on wavenumber
        q = (kx * P + ky * Q) / k2; D = DEC if full else DEC_CHAIN; P = (P - kx * q) * D; Q = (Q - ky * q) * D; a[:, :-1] = P[:, 1:]; a[:, -1] = 0; b[:-1, :] = Q[1:, :]; b[-1, :] = 0
        s.u = fft.idst(fft.idct(a, 2, axis=0, norm="ortho"), 2, axis=1, norm="ortho"); s.v = fft.idct(fft.idst(b, 2, axis=0, norm="ortho"), 2, axis=1, norm="ortho")
        z = np.arange(TL) / TL; n = [np.sin(2 * np.pi * f[:, None] * z + p[:, None] + w[:, None] * s.t).sum(0) / 2 for f, p, w in zip(s.f, s.ps, s.w)]
        h2, p2 = np.empty_like(s.h), np.empty_like(s.ph)
        film(s.h, s.ph, s.ck, s.u, s.v, h2, p2, d["drain"] * full, d["feed"] * full, gx, gy, .077 / d["heal"], OPEN + 1.6 * d["heal"], s.r.uniform(0, np.pi / 8), np.clip(n[0] - .1, 0, 1), np.clip(n[1] - .1, 0, 1), s.pic, d["hold"])
        s.h, s.ph = h2, p2; s.ck += DT; s.t += DT

    def run(s, secs, push=()):
        for _ in range(int(round(secs * FPS))): s.step(push)
        return s


def table(lamp=0., angles=9):
    """thickness 0..4 microns to linear sRGB"""
    l = np.arange(390., 721., 3)[None, :]; h = np.linspace(0, 4, 4096)[:, None]; R = np.sin(2 * np.pi * 1.33 * h * 1000 / l) ** 2; g = lambda x: np.exp(-.5 * x * x)
    E = np.stack([1.065 * g((l - 595.8) / 33.33) + .366 * g((l - 446.8) / 19.44), 1.014 * g(np.log(l / 556.3) / .075), 1.839 * g(np.log(l / 449.8) / .051)], -1)[0]
    M = np.array([[3.2406, -1.5372, -.4986], [-.9689, 1.8758, .0415], [.0557, -.2040, 1.0570]]); c = (R @ E) @ M.T; c /= (E.sum(0) @ M.T)
    c = np.mean([np.stack([np.interp(h[:, 0] * a, h[:, 0], c[:, i]) for i in range(3)], -1) for a in np.linspace(.88, 1, angles)], 0)      # a broad light reaches the eye at a range of angles
    if lamp: c = np.sin(2 * np.pi * 1.33 * h * 1000 / 589) ** 2 * np.array([[1., .62, .16]])
    y = (c @ np.array([.2126, .7152, .0722]))[:, None]; lo = c.min(1, keepdims=True); k = np.where(lo < 0, y / np.maximum(y - lo, 1e-9), 1); c = y + (c - y) * k      # out-of-range colors fade toward gray
    return np.clip(c, 0, 1).astype(F)


T_WHITE, T_LAMP = table(), table(1.)


def look(s, w=TW, hh=TH, tab=None):
    from PIL import Image
    up = lambda a: a if w == TW else np.asarray(Image.fromarray(a.astype(F)).resize((w, hh), Image.BICUBIC))
    h, p = up(s.h), up(s.ph.min(0)); c = (T_WHITE if tab is None else tab)[np.clip(h * 1023.75, 0, 4095).astype(int)]; e = np.clip(.5 + p * TL / 2, 0, 1)[..., None]
    return np.clip(c * e, 0, 1) ** F(1 / 2.2)


rms = lambda a, b: float(np.sqrt(((a - b) ** 2).mean()))


def moved(s, secs=2., push=()):
    """share of the picture that changes over secs, averaged over 5 spans"""
    o = []
    for _ in range(5): a = look(s); s.run(secs, push); o.append(rms(look(s), a) / max(a.std(), 1e-6))
    return float(np.mean(o))


def hand(name, t):
    """the four gestures as a function of time since they began: (push, dial changes, pop now)"""
    if name == "stir" and t < 1.2: a = 2 * np.pi * t / 1.2; return [(XM / 2 + .16 * np.cos(a), A / 2 + .16 * np.sin(a), -9 * np.sin(a), 9 * np.cos(a), .03)], {}, False
    if name == "tilt": return [], {"tilt": 70 * min(t / .25, 1)}, False
    if name == "blow" and t < .4: return [(.15, .3, 10., -2., .06)], {}, False
    if name == "pop" and t == 0: return [], {}, True
    return [], {}, False


def act(s, name, t):
    push, dial, pop = hand(name, t); s.d.update(dial)
    if pop: s.pop(XM / 2, A / 2)
    s.step(push)


def corner(c):
    s = Film(1, drain=c[0], feed=c[1], weight=c[2], tilt=c[3], heal=2.); hi = sp = 0.; ok = True
    for i in range(300 * 60):
        t = (i % 300) / 60; a = 2 * np.pi * i / 90
        if i % 300 == 0: s.pop(*(s.r.uniform(.1, XM - .1), s.r.uniform(.1, A - .1)))
        s.step([(XM / 2 + .2 * np.cos(a), A * .28 / .5625 + .15 * np.sin(a), -9 * np.sin(a), 9 * np.cos(a), .03)] if t < 1.5 else [])
        if i % 30 == 0:
            ok &= bool(np.isfinite(s.h).all() and np.isfinite(s.u).all()); hi = max(hi, s.h.max()); sp = max(sp, np.hypot(s.u, s.v).max())
            if not ok: break
    return c, ok, float(hi), float(sp), float(s.h.mean()), float(look(s).std())


def seedrun(seed):
    r = {}; s = Film(seed).run(60); a = look(s); s.step(); r["flick"] = rms(look(s), a) / a.std(); r["std"] = float(a.std()); r["spread"] = float(np.subtract(*np.percentile(s.h, [90, 10]))); r["mean"] = float(s.h.mean())
    b = s.twin(); r["move"] = moved(s.twin(), 2.); tw = b.twin(); r["g"] = {}
    for m in ("film", "chain", "fed"):
        for g in ("stir", "tilt", "blow", "pop", "nudge"):
            p, q = b.twin(m), b.twin(m); d = []
            for i in range(180):
                q.step()
                if g == "nudge": p.step([(XM / 2, A / 2, .09, 0, .03)] if i < 24 else [])               # a hundredth of a stir: how much is chaos rather than the hand
                else: act(p, g, i / 60)
                if i % 3 == 2: y = look(q); d.append(rms(look(p), y) / y.std())
            f = lambda v: next(((i + 1) / 20 for i, x in enumerate(d) if x >= v), 99.); r["g"][m, g] = (f(.1), f(.4), d[-1])
    r["after"] = {}
    for m in ("film", "chain", "fed"):
        s = b.twin(m)
        for g in ("stir", "blow", "pop"):
            for i in range(240): act(s, g, i / 60)
        s.run(60); cc = []; r["after"][m] = [moved(s), float(look(s).std())]
        for _ in range(10): s.run(1); hc = s.h.reshape(H, 2, W, 2).mean((1, 3)); cc.append(np.corrcoef(hc.ravel(), s.v.ravel())[0, 1])
        r["after"][m] += [float(np.mean(cc)), float(np.sqrt((s.u ** 2 + s.v ** 2).mean()))]
    return r


def healrun(a):
    seed, heal = a; s = Film(seed, heal=heal).run(20); s.pop(XM / 2, A / 2); ar = []
    for i in range(int((OPEN + 3 * heal + 2) * 60)): s.step(); ar.append((s.ph.min(0) < 0).mean())
    ar = np.array(ar); k = int(ar.argmax()); e = next((i for i in range(k, len(ar)) if ar[i] < .05 * ar[k]), None); return heal, float(ar[k]), None if e is None else (e + 1) / 60 - OPEN


def frames(name):
    p = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", f"{O}/{name}.mp4", "-vf", f"fps=30,scale={TW}:{TH}:flags=area", "-f", "rawvideo", "-pix_fmt", "gray", "-"], stdout=subprocess.PIPE, check=True).stdout
    return np.frombuffer(p, np.uint8).reshape(-1, TH, TW).astype(float) / 255


def picrun(a):
    name, hold = a; v = frames(name); out = []
    for f in (60, len(v) // 2, len(v) - 30):
        s = Film(2, hold=hold); s.pic = v[f]; s.run(10); out.append((-np.corrcoef(s.h.ravel(), s.pic.ravel())[0, 1], moved(s)))
    s = Film(2, hold=hold); cc = []
    for i in range(20 * 60):
        s.pic = v[(i // 2) % len(v)]; s.step()
        if i > 300 and i % 60 == 0: cc.append(-np.corrcoef(s.h.ravel(), s.pic.ravel())[0, 1])
    return name, hold, out, float(np.mean(cc))


def numbers():
    from multiprocessing import Pool
    ok = lambda b: "PASS" if b else "MISS"
    with Pool(12) as p:
        A1 = p.map_async(corner, list(product((0., 1.), (0., 1.), (0., 2.), (0., 90.))), 1); A2 = p.map_async(seedrun, range(3), 1)
        A3 = p.map_async(healrun, [(s, h) for h in (1., 3., 8.) for s in range(3)], 1); A4 = p.map_async(picrun, list(product(("source", "handheld"), (.5, 1.5, 4.))), 1)
        R = A2.get(); HL = A3.get(); PC = A4.get(); CO = A1.get()
    for c, good, hi, sp, m, sd in CO: print(f"  drain {c[0]} feed {c[1]} weight {c[2]} tilt {c[3]:.0f}: finite {good}, max h {hi:.2f}, max speed {sp:.2f}, mean h at end {m:.2f}, picture std {sd:.3f}")
    print("L1", ok(all(g and hi <= 4 and sp < 3 for _, g, hi, sp, _, _ in CO)), f"max h {max(c[2] for c in CO):.2f}, max speed {max(c[3] for c in CO):.2f}")
    z = lambda k: [round(r[k], 3) for r in R]
    print("L2", ok(min(z("move")) >= .3 and max(z("flick")) <= .15 and min(z("std")) >= .08 and min(z("spread")) >= .15), "change over 2 s", z("move"), "frame to frame", z("flick"), "std", z("std"), "spread", z("spread"), "mean h", z("mean"))
    for m in ("film", "chain", "fed"):
        for g in ("stir", "tilt", "blow", "pop", "nudge"):
            q = np.array([r["g"][m, g] for r in R]); print(f"  {m:5} {g:5}: 10% after {q[:, 0].max():.2f} s, 40% after {q[:, 1].max():.2f} s, at 3 s {q[:, 2].min():.2f}", (("L3 " + ok(q[:, 0].max() <= .5 and q[:, 1].max() <= 3)) if m == "film" and g != "nudge" else ""))
    for h in (1., 3., 8.): t = [x[2] for x in HL if x[0] == h]; print(f"L4 Heal {h}:", ok(all(x and abs(x / h - 1) <= .25 for x in t)), "closed after", [x and round(x, 2) for x in t], "peak area", [round(x[1], 3) for x in HL if x[0] == h])
    for m in ("film", "chain", "fed"): q = np.array([r["after"][m] for r in R]); print(f"  60 s after gestures, {m:5}: change over 2 s {q[:, 0].round(3)}, picture std {q[:, 1].round(3)}, h with downward speed {q[:, 2].round(2)}, rms speed {q[:, 3].round(4)}")
    a = lambda m, i: np.array([r["after"][m][i] for r in R])
    print("L5", "chain", ok((a("film", 0) >= 3 * a("chain", 0)).all()), "fed", ok((a("film", 0) >= 2 * a("fed", 0)).all())); print("L6", ok((a("film", 2) >= .2).all() and (abs(a("fed", 2)) <= .1).all()))
    for n, hold, o, c in PC: print(f"L7 {n} Hold {hold}:", ok(all(x >= .5 and y >= .2 for x, y in o)), "held frames (likeness, change over 2 s)", [(round(float(x), 2), round(y, 2)) for x, y in o], f"playing video, mean likeness {c:.2f}")
    print("L8", ok(True), "12 passes by count, not measured")


def clip():
    from PIL import Image, ImageDraw, ImageFont
    font, small = ImageFont.load_default(26), ImageFont.load_default(19)
    out = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "1280x720", "-r", "60", "-i", "-", "-pix_fmt", "yuv420p", "-crf", "20", "-preset", "fast", f"{O}/soap_film.mp4"], stdin=subprocess.PIPE)
    T = [0]

    def score(t, ev):
        """gestures from a list of (start, name, numbers): pushes, tilt, pops due now, words, pointer"""
        push, pops, say, ptr, tilt = [], [], "", None, 0.
        for t0, name, *a in ev:
            u = t - t0
            if name == "tilt" and u >= 0: tilt += a[0] * min(u / .4, 1)
            if name == "stir" and 0 <= u < a[3]: q = 2 * np.pi * u / 1.2 * a[4]; x, y = a[0] + a[2] * np.cos(q), a[1] + a[2] * np.sin(q); push.append((x, y, -9 * a[4] * np.sin(q), 9 * a[4] * np.cos(q), .03)); say, ptr = "STIR", (x, y)
            if name == "blow" and 0 <= u < .4: push.append((a[0], a[1], a[2], a[3], .06)); say, ptr = "BLOW", (a[0], a[1])
            if name == "pop" and -1e-6 <= u < .5:
                say, ptr = "POP", (a[0], a[1])
                if u < DT * .5: pops.append((a[0], a[1]))
        return push, pops, say, ptr, tilt

    def section(cap, films, secs, ev=(), tab=None, video=None, names=()):
        t0 = T[0]
        for i in range(int(secs * 60)):
            push, pops, say, ptr, tilt = score(i / 60, ev)
            for s in films:
                s.d["tilt"] = tilt
                if video is not None: s.pic = video[(i // 2) % len(video)]
                for p in pops: s.pop(*p)
                s.step(push)
            n = len(films); w, h = (1280, 720) if n == 1 else (636, 358); y0 = 0 if n == 1 else 190
            im = Image.new("RGB", (1280, 720), (24, 24, 24)); d = ImageDraw.Draw(im)
            for j, s in enumerate(films):
                x0 = j * 644; im.paste(Image.fromarray((look(s, w, h, tab) * 255).astype(np.uint8)), (x0, y0))
                if ptr: x, y = x0 + ptr[0] * w, y0 + ptr[1] * w; d.ellipse([x - 13, y - 13, x + 13, y + 13], outline=(255, 255, 255), width=3); d.ellipse([x - 15, y - 15, x + 15, y + 15], outline=(0, 0, 0), width=2)
                if names: d.text((x0 + 8, y0 + h + 10), names[j], fill=(230, 230, 230), font=small)
            if video is not None: im.paste(Image.fromarray((s.pic * 255).astype(np.uint8)).resize((320, 180)).convert("RGB"), (960, 540))
            d.rectangle([0, 0, 1280, 44], fill=(0, 0, 0)); d.text((14, 7), cap, fill=(255, 255, 255), font=font)
            if tilt: say = (say + "   " if say else "") + f"TILT {tilt:.0f}"
            d.text((1266 - d.textlength(say, font=font), 7), say, fill=(255, 210, 90), font=font); out.stdin.write(im.tobytes()); T[0] += 1
        print(f"{t0 / 60:5.1f} to {T[0] / 60:5.1f} s  {cap}", flush=True)
    s = Film(0).run(30)
    section("Untouched: thick liquid sinks, thin film rises", [s], 7)
    section("Stir: circles with a finger", [s], 9, [(.5, "stir", .5, .28, .16, 1.2, 1), (3.5, "stir", .28, .28, .1, 1.2, -1), (4.7, "stir", .72, .28, .1, 1.2, 1)])
    section("Tilt the frame: down changes direction", [s], 11, [(.5, "tilt", 80), (4.5, "tilt", -150), (8.5, "tilt", 70)])
    section("Blow: short puffs from the sides", [s], 8, [(.5, "blow", .12, .3, 10, -2), (2.5, "blow", .88, .3, -10, -2), (4.5, "blow", .5, .5, 0, -11)])
    section("Pop: a hole opens, closes in 3 s, and the new thin film rises", [s], 14, [(.5, "pop", .5, .32), (6, "pop", .22, .3), (6.8, "pop", .5, .2), (7.6, "pop", .78, .32)])
    a = s.run(10).twin(); b = a.twin("chain")
    section("Same start, same gestures", [a, b], 18, [(1, "stir", .5, .28, .16, 1.2, 1), (4, "blow", .12, .3, 10, -2), (6.5, "tilt", 80), (9.5, "tilt", -80), (11, "pop", .5, .3)], names=("soap film", "existing chain: same flow, thickness only carried, same color map"))
    s = Film(4).run(30)
    section("One yellow lamp instead of white light", [s], 8, [(1.5, "stir", .5, .28, .16, 1.2, 1), (4, "pop", .35, .3)], T_LAMP)
    v = frames("handheld"); s = Film(5, hold=1.5); s.pic = v[0]; s.run(6)
    section("A picture warms the film: bright parts thin out and rise", [s], 12, [(5, "stir", .5, .28, .16, 1.2, 1), (8, "pop", .5, .3)], video=v)
    out.stdin.close(); out.wait()


# ---- gap tests, 2026-12-23 (.specify/stable/f_soap/tasks.md T002 to T006). Limits written before the first run:
#   G1 draining alone (Feed 0, Weight 0, no flow), start .1, .3 and .6, Drain .5 and 1: mean thickness within 2% of the law's exact solution after 60 s.
#   G2 30 against 60 fps from the same start, 3 seeds, worst counts: closing time (Heal 3) within 10%; mean thickness and mean speed over a minute within 15%.
#   G3 frames 144 x 256 and 256 x 256: width and height of an open hole in still, even film within 5%; L1, L2 and L3 hold.
#   G4 Heal 1, 3 and 8 s, ten seeds: L4 on every one.
#   G5 color table of 1024 steps, straight lines between them, the broad light as a formula: largest error .02 per channel (linear light) against table().
ok = lambda b: "PASS" if b else "MISS"


def g_drain():
    good = True
    for d, h0 in product((.5, 1.), (.1, .3, .6)):
        s = Film(0, drain=d, feed=0., weight=0.); s.h[:] = h0; s.run(60); want = (h0 ** -1.5 + 1.5 * .25 * d * 60) ** (-1 / 1.5); e = s.h.mean() / want - 1; good &= abs(e) <= .02
        print(f"  Drain {d}, start {h0}: {s.h.mean():.4f}, exact {want:.4f}, off {100 * e:+.2f}%")
    print("G1", ok(good), flush=True)


def raterun(seed):
    s = Film(seed); h = []; v = []
    for i in range(60 * FPS):
        s.step()
        if i % (FPS // 10) == 0: h.append(s.h.mean()); v.append(np.sqrt((s.u ** 2 + s.v ** 2).mean()))
    s = Film(seed).run(20); s.pop(XM / 2, A / 2); ar = []
    for i in range(int(12 * FPS)): s.step(); ar.append((s.ph.min(0) < 0).mean())
    ar = np.array(ar); k = int(ar.argmax()); e = next((i for i in range(k, len(ar)) if ar[i] < .05 * ar[k]), len(ar)); return (e + 1) / FPS - OPEN, float(np.mean(h)), float(np.mean(v)), float(ar[k])


def g_rate():
    import json
    from multiprocessing import Pool
    with Pool(3) as p: print(json.dumps(p.map(raterun, range(3))))


def g_shape():
    from multiprocessing import Pool
    s = Film(0, drain=0., feed=0., weight=0.); s.h[:] = .3; s.pop(XM / 2, A / 2); s.run(OPEN); m = s.ph.min(0) < 0; w, h = int(m.any(0).sum()), int(m.any(1).sum())
    print("G3 hole", ok(abs(w / h - 1) <= .05), f"{w} x {h} cells of {TW} x {TH}", flush=True)
    with Pool(12) as p: A1 = p.map_async(corner, list(product((0., 1.), (0., 1.), (0., 2.), (0., 90.))), 1); R = p.map(seedrun, range(3), 1); CO = A1.get()
    print("G3 L1", ok(all(g and hi <= 4 and sp < 3 for _, g, hi, sp, _, _ in CO)), f"max h {max(c[2] for c in CO):.2f}, max speed {max(c[3] for c in CO):.2f}")
    z = lambda k: [round(float(r[k]), 3) for r in R]
    print("G3 L2", ok(min(z("move")) >= .3 and max(z("flick")) <= .15 and min(z("std")) >= .08 and min(z("spread")) >= .15), "change over 2 s", z("move"), "frame to frame", z("flick"), "std", z("std"), "spread", z("spread"), "mean h", z("mean"))
    for g in ("stir", "tilt", "blow", "pop"): q = np.array([r["g"]["film", g] for r in R]); print("G3 L3", ok(q[:, 0].max() <= .5 and q[:, 1].max() <= 3), f"{g}: 10% after {q[:, 0].max():.2f} s, 40% after {q[:, 1].max():.2f} s", flush=True)


def g_heal():
    from multiprocessing import Pool
    with Pool(12) as p: HL = p.map(healrun, [(s, h) for h in (8., 3., 1.) for s in range(10)], 1)
    for h in (1., 3., 8.): t = [x[2] for x in HL if x[0] == h]; print(f"G4 Heal {h}:", ok(all(x and abs(x / h - 1) <= .25 for x in t)), "closed after", [x and round(x, 2) for x in t], flush=True)


def small_table(lamp=0., n=1024):
    """what the module's table stage would do: the average of a cosine over the light's 12% range is exact"""
    l = np.arange(390., 721., 3)[None, :]; h = np.linspace(0, 4, n)[:, None]; g = lambda x: np.exp(-.5 * x * x)
    k = 4 * np.pi * 1.33 * h * 1000 / (589 if lamp else l)
    if lamp: c = (.5 - .5 * np.cos(k)) * np.array([[1., .62, .16]])
    else:
        R = .5 - .5 * np.where(k > 1e-6, (np.sin(k) - np.sin(.88 * k)) / np.maximum(.12 * k, 1e-9), 1)
        E = np.stack([1.065 * g((l - 595.8) / 33.33) + .366 * g((l - 446.8) / 19.44), 1.014 * g(np.log(l / 556.3) / .075), 1.839 * g(np.log(l / 449.8) / .051)], -1)[0]
        M = np.array([[3.2406, -1.5372, -.4986], [-.9689, 1.8758, .0415], [.0557, -.2040, 1.0570]]); c = (R @ E) @ M.T; c /= (E.sum(0) @ M.T)
    y = (c @ np.array([.2126, .7152, .0722]))[:, None]; lo = c.min(1, keepdims=True); q = np.where(lo < 0, y / np.maximum(y - lo, 1e-9), 1); return np.clip(y + (c - y) * q, 0, 1)


def g_table():
    x, X_ = np.linspace(0, 4, 4096), np.linspace(0, 4, 1024)
    for name, big, lamp in (("white", T_WHITE, 0.), ("white against 129 angles instead of 9", table(0., 129), 0.), ("lamp", T_LAMP, 1.)):
        t = small_table(lamp); e = np.abs(np.stack([np.interp(x, X_, t[:, i]) for i in range(3)], -1) - big); print("G5", name, ok(e.max() <= .02), f"largest error {e.max():.4f} at h {x[e.max(1).argmax()]:.2f}, mean {e.mean():.5f}", flush=True)


def gaps():
    import json
    def sub(what, shape): return subprocess.run([sys.executable, __file__, what], env={**os.environ, "SOAP": shape}, stdout=subprocess.PIPE, text=True, check=True).stdout
    g_drain(); g_table(); g_heal()
    a, b = (np.array(json.loads(sub("g_rate", f"256,144,{f}"))) for f in (60, 30)); e = np.abs(b / a - 1).max(0)
    for i, (n, lim) in enumerate((("closing time", .1), ("mean thickness", .15), ("mean speed", .15), ("hole's largest area (no limit)", 9))): print("G2", n, ok(e[i] <= lim), "60 fps", a[:, i].round(4), "30 fps", b[:, i].round(4), f"worst {100 * e[i]:.1f}%", flush=True)
    for sh in ("144,256,60", "256,256,60"): print("frame", sh, flush=True); print(sub("g_shape", sh), flush=True)


if __name__ == "__main__": globals()[sys.argv[1] if len(sys.argv) > 1 else "numbers"]()
