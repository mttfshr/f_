"""f_epaper planning check (2026-12-22, Claude, offline NumPy): do timed pushes give the spec's ghosts, and does noise flip texels?
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow python3 .specify/f_epaper/spike/time_and_noise.py [ghost noise lights]
Imports the clip and class EP from ideas/; needs the local, gitignored gravel photo under scratch/.
"""
import sys, os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
sys.path.insert(0, os.path.join(ROOT, "ideas"))
import numpy as np
from PIL import Image
from scipy.ndimage import uniform_filter
from picture_materials_spike import scene, H, W, X, Y
from picture_materials_followup import EP
RB = np.sqrt(2.6)
PNG = sys.argv[-1] if sys.argv[-1].endswith(".png") else os.path.join(ROOT, "scratch/experiments/picture_materials/epaper_noise.png")
PUSHES = 30.0                                                    # one push = 1/30 s, as the spike


class Panel:
    """Exact push: dx/dn = +-0.13 (1 - 2.6 (x-.5)^2). Per draw: push for the elapsed time, then answer if an update is due."""
    def __init__(s, drive=5, grain=0., rate=5., thr=.45, ign=.12, carry=True, shape=(H, W)):
        s.x = np.full(shape, .5); s.t = np.zeros(shape); s.left = np.zeros(shape); s.last = np.full(shape, .5); s.ph = 1.
        s.d, s.r, s.thr, s.ign, s.carry = drive, rate, thr, ign, carry; s.mob = 1 - grain / 2 + grain * np.random.default_rng(0).random(shape); s.answers = 0; s.since = 0.
    def step(s, p, dt, refresh=False):
        s.ph += dt * s.r; due = s.ph >= 1 - 1e-6; s.ph -= np.floor(s.ph + 1e-6) if due else 0
        if refresh: s.t = (p > s.thr) * 1.; s.x = s.t.copy(); s.last = p.copy(); s.left[:] = 0; return s.x
        n = dt * PUSHES; use = np.minimum(s.left, n)
        if due and s.carry: use = np.where(s.left <= 2 * n, s.left, use)      # nearly done: finish it now, so it can answer
        T = np.tanh(RB * .13 * s.mob * use) * np.sign(s.t - .5); u = RB * (s.x - .5); s.x = np.clip(.5 + (u + T) / (1 + u * T) / RB, 0, 1); s.left = s.left - use
        if due:
            ch = (np.abs(p - s.last) > s.ign) & (s.left <= 1e-4); s.t = np.where(ch, p > s.thr, s.t) * 1.; s.left = np.where(ch, s.d, s.left); s.last = np.where(ch, p, s.last); s.ch = ch; s.answers += ch.mean()
        return s.x


def times(kind, T, seed=1):
    if kind == "uneven":
        r = np.random.default_rng(seed); d = r.choice([1 / 60, 1 / 30, 1 / 20], size=int(T * 60), p=[.6, .3, .1]); return d[np.cumsum(d) <= T]
    return np.full(int(round(T * kind)), 1 / kind)


def ghost():
    print("contrast 2 s after a cut from 6 s of gravel to black (spec: 1-3 .34, 5 .29, 8 .14, 12 .02)")
    D = (1, 2, 3, 5, 8, 10, 12)
    for g in (.5, 0):
        row = []
        for d in D:
            m = EP(d, g); [m.step(scene("B", 6 + i / 30)) for i in range(180)]; [m.step(0 * X) for i in range(60)]; row.append(m.x.std())
        print(f"grain {g} spike's own, 30 fps :", *(f"{v:.3f}" for v in row))
        for k in (24, 30, 60, 120, "uneven"):
            row = []
            for d in D:
                m = Panel(d, g); t = 6.
                for dt in times(k, 6): t += dt; m.step(scene("B", t), dt)
                for dt in times(k, 2, 2): m.step(0 * X, dt)
                row.append(m.x.std())
            print(f"grain {g} timed, {k!s:>6} fps    :", *(f"{v:.3f}" for v in row))
    print("answers per second when every texel always changes (flicker 0/1 per update), Rate 5: with / without finishing early")
    for d in (3, 5, 6, 8, 12, 16):
        o = []
        for k in (30, 60, "uneven"):
            for c in (True, False):
                m = Panel(d, 0, carry=c, shape=(1, 1)); f = 0.
                for dt in times(k, 20):
                    m.step(np.full((1, 1), f), dt)
                    f = 1. - m.last[0, 0]                          # always differs from what it last answered
                o.append(f"{m.answers / 20:.2f}")
        print(f"  drive {d}: 30 fps {o[0]}/{o[1]}  60 fps {o[2]}/{o[3]}  uneven {o[4]}/{o[5]}")


def noise():
    mean3 = lambda a: uniform_filter(a, 3, mode="nearest")
    print("noise: still picture (scene A at 2.5 s), 5 s settle, then 10 s at 30 fps, drive 5")
    st = scene("A", 2.5)
    for ign in (.12, .05):
        for sg in (0, .01, .02, .04, .06, .1):
            for name, f in (("raw", lambda a: a), ("3x3 mean", mean3)):
                r = np.random.default_rng(3); m = Panel(5, 0, ign=ign); nz = lambda p: f(np.clip(p + sg * r.normal(size=p.shape), 0, 1))
                for i in range(150): m.step(nz(st), 1 / 30)
                a0 = m.answers; x0 = m.x.copy(); flips = np.zeros((H, W)); lt = m.t.copy()
                for i in range(300): m.step(nz(st), 1 / 30); flips += m.t != lt; lt = m.t.copy()
                near = np.abs(st - .45) < .05
                print(f"  ignore {ign} sigma {sg:<4} {name:8}: answers {100 * (m.answers - a0) / 50:7.3f}% of texels per update; target flips per texel in 10 s {flips.mean():.3f}, near Threshold {flips[near].mean() if near.any() else 0:.3f}; change {np.sqrt(((m.x - x0) ** 2).mean()):.3f}")
    print("noise: ghost 2 s and 10 s after a cut to dark gray 0.2, drive 5")
    for sg in (0, .02, .04, .06, .1):
        for name, f in (("raw", lambda a: a), ("3x3 mean", mean3)):
            r = np.random.default_rng(3); m = Panel(5, 0); nz = lambda p: f(np.clip(p + sg * r.normal(size=p.shape), 0, 1)); o = []
            for i in range(180): m.step(nz(scene("B", 6 + i / 30)), 1 / 30)
            for i in range(300):
                m.step(nz(0 * X + .2), 1 / 30)
                if i in (59, 299): o.append(m.x.std())
            print(f"  sigma {sg:<4} {name:8}: {o[0]:.3f} {o[1]:.3f}")
    # stills on the moving clip
    rows = []
    for sg, f in ((0, lambda a: a), (.04, lambda a: a), (.04, mean3), (.08, lambda a: a), (.08, mean3)):
        r = np.random.default_rng(3); m = Panel(5, 0); fr = []
        for i in range(16 * 30):
            t = i / 30; p = scene("A", t) if t < 6 else scene("B", t) if t < 12 else scene("C", t - 12); m.step(f(np.clip(p + sg * r.normal(size=p.shape), 0, 1)), 1 / 30)
            if i in (75, 165, 201, 330, 390, 465): fr.append(m.x.copy())
        rows.append(np.hstack(fr))
    Image.fromarray((255 * np.vstack(rows)).astype(np.uint8)).save(PNG)


def disc_pic(lap, soft=100.):
    """The two orbiting lights of scratch/lines/codebox_pic.gen; soft = edge width in 720ths of the frame height (100 there)."""
    px, py = (X + .5) / W * 1280, (Y + .5) / H * 720; cx, cy = 330 * np.cos(2 * np.pi * lap), 150 * np.sin(2 * np.pi * lap)
    q = lambda r, sx: np.clip((r - 50 + soft / 2 - np.hypot(px - 640 - sx * cx, py - 360 - sx * cy)) / soft, 0, 1); s = lambda a: a * a * (3 - 2 * a); return np.maximum(s(q(240, 1)), s(q(200, -1)))


def lights():
    rows = []
    for soft in (100, 30, 8):
        for period in (12, 20, 30):
            m = Panel(5, 0); fr = []; mid = []
            for i in range(60 * 30):
                m.step(disc_pic(i / 30 / period, soft), 1 / 30)
                if i in (400, 1000, 1799): fr.append(m.x.copy())
                if i > 600 and i % 10 == 0: mid.append(((m.x > .1) & (m.x < .9)).mean())
            print(f"lights, edge {soft}/720, lap {period} s, drive 5: share of the panel left mid gray {np.mean(mid):.3f}"); rows.append(np.hstack(fr))
    Image.fromarray((255 * np.vstack(rows)).astype(np.uint8)).save(PNG.replace(".png", "_lights.png"))


if __name__ == "__main__":
    for k in [a for a in sys.argv[1:] if not a.endswith(".png")] or ["ghost", "noise", "lights"]: globals()[k]()
