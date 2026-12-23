"""Is the growth playable? 2026-12-22, Claude, offline, after Matt: "frostlike growth that hopefully feels expressive or performable". Straight grid, 270 high, nothing in Max.
Each move is made 20 s into a run and compared with a twin that has the same random numbers and is left alone.
  first seen = seconds until the two pictures differ by 10% of the picture's own contrast;   size = that difference 1, 3 and 8 s after the move.
A MOVE COUNTS AS PLAYABLE (written before the first run) if it is first seen within 0.5 s and reaches 40% within 3 s.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 .specify/f_frost/spike/play.py [moves perform lights limits]
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from thin_branches import *
Y, X = (np.mgrid[0:90, 0:160] + .5) / 90
light = lambda x, y, r=.12, a=.9: (a * np.exp(-((X - x) ** 2 + (Y - y) ** 2) / (2 * r * r))).astype(np.float32)
def lag(f, v): f.d.tau = v
def vap(f, beta=None, top=None): f.p = (np.float32(beta or f.p[0]), np.float32(top or f.p[1]), f.p[2])
def clear(f): f.s[:] = f.p[0]; f.age[:] = 0; f.grow[:] = 0; f.s[np.random.default_rng(9).random(f.s.shape) < .0006 * (180 / HI) ** 2] = 1
def strike(f, x=.89, y=.5, n=1):                                              # melt a disc at once and leave a seed in its middle
    cx, cy = f.c; z = np.hypot(cx - x, cy - y); f.s[z < .18] = f.p[0]; f.age[z < .18] = 0; f.s.flat[z.argmin()] = 1
# name: (setup, the move, growth steps a frame after it, extra light after it)
MOVES = {"light on, Slowness 1.1 s": (None, None, 3, 1), "light on, Slowness 0.2 s": (lambda f: lag(f, .2), None, 3, 1), "light on, Slowness 0": (lambda f: lag(f, 1e-3), None, 3, 1),
         "Growth 1 to 0 (hold)": (None, None, 0, 0), "Growth 1 to 2": (None, None, 6, 0), "Growth 1 to 4": (None, None, 12, 0),
         "Vapor .45 to .35": (None, lambda f: vap(f, .35), 3, 0), "Vapor .45 to .65": (None, lambda f: vap(f, .65), 3, 0), "top-up .02 to .002": (None, lambda f: vap(f, top=.002), 3, 0),
         "Seeds x 20": (None, lambda f: setattr(f, "sd", f.sd * 20), 3, 0), "young 0 to .1 s": (None, lambda f: setattr(f, "y", np.float32(.1)), 3, 0),
         "Clear": (None, clear, 3, 0), "Strike (melt a disc, seed its middle)": (None, strike, 3, 0)}
def moves():
    for n, (pre, act, k, lit) in MOVES.items():
        a, b = F(), F()
        for f in (a, b):
            if pre: pre(f)
        for i in range(600):
            for f in (a, b): f.step(spots(i / 30, A))
        if act: act(b)
        D = []
        for i in range(600, 600 + 241):
            q = spots(i / 30, A); a.step(q); b.step(np.maximum(q, light(.89, .55)) if lit else q, k)
            if i < 630 or i % 5 == 0: p = a.view(); D.append(((i - 599) / 30, float(np.sqrt(((p - b.view()) ** 2).mean()) / p.std())))
        t, d = np.array(D).T; first = t[np.argmax(d > .1)] if (d > .1).any() else 99; at = [float(np.interp(s, t, d)) for s in (1, 3, 8)]
        print(f"{n:38} first seen {first:5.2f} s | size at 1, 3, 8 s: " + ", ".join(f"{100 * v:.0f}%" for v in at) + (" | playable" if first <= .5 and d[t <= 3.01].max() >= .4 else " | not yet"), flush=True)
def label(p, t):
    from PIL import Image, ImageDraw, ImageFont
    im = Image.fromarray((255 * p).clip(0, 255).astype(np.uint8)); d = ImageDraw.Draw(im); d.rectangle((0, 0, 14 + 11 * len(t), 30), fill=0); d.text((8, 4), t, fill=255, font=ImageFont.load_default(20)); return np.asarray(im) / 255
def perform():
    """a scripted performance: nothing patched in, every change is a move"""
    from real_clip import Out
    f = F(); lag(f, .2); o = Out("frost_played", 960, 540); r = np.random.default_rng(4); z = np.zeros((90, 160), np.float32); hit = lambda: strike(f, r.uniform(.2, 1.58), r.uniform(.2, .8))
    for i in range(54 * 30):
        t = i / 30; k, q = 3, z
        if t < 6: n = "Clear, then Growth 1"; (clear(f) if i == 0 else None)
        elif t < 9: n, k = "Growth 4", 12
        elif t < 11: n, k = "Growth 0 (hold)", 0
        elif t < 20: n = "Strikes on a beat, vapor topped up fast"; (hit() if i % 15 == 0 else None)
        elif t < 32: n = "Same strikes, vapor topped up slowly"; vap(f, top=.001); (hit() if i % 15 == 0 else None)
        elif t < 43: n = "A light swept by hand, top-up fast, Vapor high"; vap(f, .6, .02); a = 1.3 * (t - 32); q = light(.89 + .65 * np.sin(a), .5 + .33 * np.sin(1.7 * a), .07)
        else:
            n = "Clear, then Growth in bursts on the beat"; k = 14 if i % 15 < 4 else 0
            if i == 43 * 30: clear(f); vap(f, .45, .005)
        f.step(q, k); o.add(label(f.view(), n))
    o.end()
def lights():
    """one quick light, three Slowness settings"""
    from real_clip import Out, grid2
    S = (1.1, .4, .1); fs = [F(top=.005) for _ in S]; [lag(f, s) for f, s in zip(fs, S)]; o = Out("frost_played_light", 1920, 1080); y, x = (np.mgrid[0:540, 0:960] + .5) / 540
    for i in range(30 * 30):
        t = i / 30; a = .9 * max(t - 6, 0); on = t > 6 and (t < 20 or (t % 1) < .35); cx, cy = .89 + .65 * np.sin(a), .5 + .33 * np.sin(1.7 * a); q = light(cx, cy, .08) * on; [f.step(q) for f in fs]
        big = .9 * np.exp(-((x - cx) ** 2 + (y - cy) ** 2) / (2 * .08 ** 2)) * on; o.add(grid2(label(big, "the light (flashing from 20 s)"), *[label(f.view(), f"Slowness {s} s") for f, s in zip(fs, S)]))
    o.end()
def limits():
    """thin_branches.py limits T3 and T4 for the vapor top-up"""
    for top in (.02, .005, .002, .001):
        f = F(top=top); L = light(.89, .5, .1); rec = []; cx, cy = f.c; z = np.hypot(cx - .89, cy - .5) < .12
        for i in range(90 * 30): f.step(L * (900 <= i < 1500)); rec.append((f.s[z] >= 1).mean())
        r = np.array(rec); w = r[1500:] > r[899] / 2; back = np.argmax(w) / 30 if w.any() else None
        f = F(top=top); ice = []
        for i in range(9000): f.step(spots(i / 30, A)); ice.append((f.s >= 1).mean())
        print(f"top-up {top}: half the ice back {back} s after the light leaves | five minutes: ice {100 * min(ice[300:]):.0f} to {100 * max(ice[300:]):.0f}%, finite {np.isfinite(f.s).all()}", flush=True)
if __name__ == "__main__":
    for k in sys.argv[1:] or ["moves"]: globals()[k]()
