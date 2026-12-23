"""Playing the light-seeking branches: dragging the root, cutting, speed, linger, planting. 2026-12-22, Claude, offline. Builds on light_branches_spike.py; the moves are ours. Nothing in Max.
Drag: the root moves and every segment longer than its set length is pulled in behind its parent, like a rope. Cut: the nearest segment to a point and all beyond it drop and fade; the stump regrows.
LIMITS, written before the first run:
  P1 playable, as frost (spec): seen within 0.5 s, 40% different within 3 s, against a twin left alone.   P2 one second after a two-second drag ends, at least 70% of lit points are reached.
  P3 no segment ever longer than 1.5 times its set length.   P4 after a cut near the root, 70% of lit points are reached again within 2 s.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/light_branches_play.py [moves limits perform]
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from light_branches_spike import *


@njit
def rope(order, px, py, par):
    for n in order:
        p = par[n]
        if p < 0: continue
        dx, dy = px[n] - px[p], py[n] - py[p]; d = np.hypot(dx, dy)
        if d > D: px[n], py[n] = px[p] + dx * D / d, py[p] + dy * D / d


class Play(Tree):
    def __init__(s, **k): super().__init__(**k); s.fall = []
    def order(s): o = np.flatnonzero(s.live); return o[np.argsort(s.depth[o], kind="stable")]
    def drag(s, x, y, root=0):
        s.px[root], s.py[root] = x, y; rope(s.order(), s.px, s.py, s.par); c = s.cover >= 0; k = s.cover[c]; far = (s.px[k] - s.tx[c]) ** 2 + (s.py[k] - s.ty[c]) ** 2 > (1.6 * KD) ** 2; s.cover[np.flatnonzero(c)[far]] = -1
    def cut(s, x, y):
        o = np.flatnonzero(s.live & (s.par >= 0))
        if not len(o): return
        n0 = o[((s.px[o] - x) ** 2 + (s.py[o] - y) ** 2).argmin()]; gone = np.zeros(CAP, bool); gone[n0] = True
        for n in s.order():
            if s.par[n] >= 0 and gone[s.par[n]]: gone[n] = True
        g = np.flatnonzero(gone); c = s.tips(); s.fall.append([s.px[g].copy(), s.py[g].copy(), s.px[s.par[g]].copy(), s.py[s.par[g]].copy(), c[g], 0.]); s.kids[s.par[n0]] -= 1; s.live[g] = False; s.kids[g] = 0; s.idle[g] = 0; s.free[s.nf[0]:s.nf[0] + len(g)] = g; s.nf[0] += len(g); s.cover[np.isin(s.cover, g)] = -1
    def cut_depth(s, f):
        o = s.order(); c = s.tips(); big = o[c[o] >= max(c[o].max() * .5, 1)]; n = big[min(int(f * len(big)), len(big) - 1)]; s.cut(s.px[n], s.py[n])   # f along the main trunk, 0 = root
    def plant(s, x, y): s.nf[0] -= 1; n = s.free[s.nf[0]]; s.px[n], s.py[n], s.par[n], s.kids[n], s.depth[n], s.age[n], s.live[n] = x, y, -1, 0, 0, 0, True; return n
    def uproot(s, n):
        g = np.flatnonzero(s.live & (s.par == n)); [s.cut(s.px[k], s.py[k]) for k in g if s.live[k]]; s.live[n] = False; s.free[s.nf[0]] = n; s.nf[0] += 1
    def tips(s):
        o = s.order()[::-1]; c = np.zeros(CAP); c[o] = s.kids[o] == 0
        for n in o:
            if s.par[n] >= 0: c[s.par[n]] += c[n]
        return c
    def step(s, p):
        super().step(p)
        for f in s.fall: f[5] += 1 / 30
        s.fall = [f for f in s.fall if f[5] < 1.2]
    def view(s, H=540):
        im = super().view(H)
        for x, y, x0, y0, c, t in s.fall:                                          # drops, turns a little, fades
            m = len(x); a = .5 * t; ox, oy = x0[0], y0[0]; r = lambda u, v: (ox + (u - ox) * np.cos(a) - (v - oy) * np.sin(a), oy + (u - ox) * np.sin(a) + (v - oy) * np.cos(a) + .9 * t * t); X1, Y1 = r(x, y); X0, Y0 = r(x0, y0)
            im = np.maximum(im, raster(np.r_[X1, X0], np.r_[Y1, Y0], np.r_[np.arange(m, 2 * m), np.full(m, -1)], np.r_[np.minimum(.45 + .16 * np.sqrt(c), 3.5), np.zeros(m)] * H / 540, np.full(2 * m, .8 * (1 - t / 1.2)), np.ones(2 * m, bool), H, H * 16 // 9))
        return im
    def reached(s): return float((s.cover[s.lit] >= 0).mean()) if s.lit.any() else 1.
    def longest(s): o = np.flatnonzero(s.live & (s.par >= 0)); return float(np.hypot(s.px[o] - s.px[s.par[o]], s.py[o] - s.py[s.par[o]]).max() / D) if len(o) else 0.


SCENE = lambda t: np.maximum(light(.5 + .06 * np.sin(t), .35), light(1.3, .4 + .06 * np.sin(1.3 * t), .16))
def moves():
    M = {"Drag the root 0.5 across in 1 s": lambda b, i: b.drag(.89 + .5 * min((i + 1) / 30, 1), .99) if i < 30 else None, "Cut near the root": lambda b, i: b.cut_depth(.08) if i == 0 else None, "Cut a twig (at a light)": lambda b, i: b.cut(1.3, .3) if i == 0 else None,
         "Speed 2 to 6": lambda b, i: setattr(b, "speed", 6), "Speed 2 to 0": lambda b, i: setattr(b, "speed", 0), "Linger 0.15 to 2 s": lambda b, i: setattr(b, "wait", 2.), "Never pull back": lambda b, i: setattr(b, "back", False),
         "Plant a second root": lambda b, i: b.plant(.2, .99) if i == 0 else None, "Plant one, uproot the first": lambda b, i: (b.plant(.2, .99), b.uproot(0)) if i == 0 else None}
    for sc, f in (("calm lights", SCENE), ("swept light", sweep)):
        for n, act in M.items():
            a, b = Play(), Play(); d = []
            for i in range(240): p = f(i / 30); a.step(p); b.step(p)
            for i in range(90): act(b, i); p = f(8 + i / 30); a.step(p); b.step(p); v = a.view(); d.append(float(np.sqrt(((v - b.view()) ** 2).mean()) / v.std()))
            d = np.array(d); first = (np.argmax(d > .1) + 1) / 30 if (d > .1).any() else 99; print(f"{sc:11} {n:32} first seen {first:5.2f} s | most different within 3 s {100 * d.max():.0f}% | {'playable' if first <= .5 and d.max() >= .4 else 'not yet'}", flush=True)


def limits():
    s = Play(); L = 0.; R = []
    for i in range(240): s.step(SCENE(i / 30))
    for i in range(150):
        t = i / 30
        if i < 60: s.drag(.89 + .6 * np.sin(np.pi * t), .99 - .4 * abs(np.sin(np.pi * t)))
        s.step(SCENE(8 + t)); L = max(L, s.longest()); R.append(s.reached())
    print(f"P2 reached during the drag, lowest {100 * min(R[:60]):.0f}%; 1 s after it {100 * R[89]:.0f}% | P3 longest segment {L:.2f} of its set length")
    for sp in (2, 4, 6):
        s = Play(speed=sp); [s.step(SCENE(i / 30)) for i in range(240)]; s.cut_depth(.08); back = None
        for i in range(150):
            s.step(SCENE(8 + i / 30))
            if back is None and i > 1 and s.reached() >= .7: back = (i + 1) / 30
        print(f"P4 speed {sp}: 70% reached again {back} s after a cut near the root")


def perform():
    from real_clip import Out
    from PIL import Image, ImageDraw, ImageFont
    s = Play(); o = Out("branches_played", 1280, 720); r = np.random.default_rng(3); roots = [0]; font = ImageFont.load_default(24)
    for i in range(66 * 30):
        t = i / 30; beat = i % 15 == 0; s.speed, s.wait = 2, .15; p = SCENE(t)
        if t < 7: n = "Two lights, one root"
        elif t < 15: n = "Drag the root along the ground"; s.drag(.89 + .7 * np.sin(1.6 * (t - 7)), .99)
        elif t < 22: n = "Swing the root around"; a = 2.2 * (t - 15); k = min(t - 15, 1, 22 - t); s.drag(.89 + .7 * np.sin(12.8) * (1 - k) + .45 * k * np.sin(a), .99 - .42 * k * (1 - np.cos(a)) / 1.3)
        elif t < 32: n, s.speed = "Cut on the beat, stump regrows", 5; (s.cut_depth(r.uniform(.05, .8)) if i % 30 == 0 else None)
        elif t < 40: n, s.speed = "Lights trade places on the beat", 6; p = light(.45, .35) if (i // 15) % 2 else light(1.35, .4)
        elif t < 48: n, s.speed, s.wait = "The same, with Linger 1.5 s", 6, 1.5; p = light(.45, .35) if (i // 15) % 2 else light(1.35, .4)
        elif t < 56: n = "A swept light, Speed in bursts"; s.speed = 8 if i % 15 < 5 else 0; p = sweep(t)
        elif t < 63:
            n, s.speed = "Plant a root and uproot the last, on the beat", 6
            if i % 30 == 0: roots.append(s.plant(r.uniform(.15, 1.6), .99)); s.uproot(roots.pop(0))
        else: n, p = "Lights out", 0 * X
        s.step(p); v = s.view(720); g = np.asarray(Image.fromarray((255 * p).clip(0, 255).astype(np.uint8)).resize((1280, 720), 2)) / 255.; im = Image.fromarray((255 * np.maximum(v, .16 * g)).clip(0, 255).astype(np.uint8)); ImageDraw.Draw(im).text((16, 12), n, fill=255, font=font); o.add(np.asarray(im) / 255.)
    o.end()


if __name__ == "__main__":
    for k in sys.argv[1:] or ["moves", "limits", "perform"]: globals()[k]()
