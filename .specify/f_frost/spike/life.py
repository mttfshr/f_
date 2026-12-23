"""Planning checks 2, f_frost, 2026-12-22, Claude, offline: the shipped candidate (Fill 0, clamped edges, hex rows) on the clip, unconnected, a still picture, a passing light."""
import sys
from frost_core import *
def out(m): return np.where(m.s >= 1, .5 + .5 * np.minimum((m.s - 1) / .6, 1), .25 * m.s / .45 * .5)
def clip():
    ca = clip_frames()
    for high in (180, 360):
        for lag in (.2, 1.1, 3.3):
            for thr in (.06,):
                sd, ice = [], []
                for t, m, w in sim(lambda t: ca[min(int(round(t * 30)), len(ca) - 1)], 26, high, lag=lag, thr=thr): sd.append(out(m).std()); ice.append((m.s >= 1).mean())
                sd = np.array(sd); print(f"CLIP {high} high, lag {lag} s: lowest contrast / median {sd[60:].min() / np.median(sd[60:]):.2f} (limit 0.25); ice at 5, 11, 15, 20, 26 s {[round(100 * ice[int(t * 30) - 1]) for t in (5, 11, 15, 20, 26)]}%", flush=True)
def bare():
    for high in (180, 360):
        for g in (0., .0015):
            ice, gap, fin = [], [], True
            for t, m, w in sim(lambda t: spots(t, 16 / 9), 300, high, gamma=g):
                i = m.s >= 1; ice.append(i.mean()); fin &= bool(np.isfinite(m.s).all())
                if round(t * 30) % 1800 == 1799: gap.append(round(100 * float((~i[w < -.02]).mean())))
            print(f"BARE {high} high, fill {g}: ice {100 * min(ice[300:]):.0f} to {100 * max(ice[300:]):.0f}% from 10 s on, gaps in the cold part each minute {gap}%, finite {fin}", flush=True)
def light():
    # a light stands for 20 s on a frozen frame, then goes: how long until half its hole is refrozen
    a = 16 / 9; y, x = (np.mgrid[0:90, 0:160] + .5) / 90; L = (.9 * np.exp(-((x - .89) ** 2 + (y - .5) ** 2) / (2 * .1 ** 2))).astype(np.float32)
    for lag in (.2, 1.1, 3.3):
        rec = []
        for t, m, w in sim(lambda t: L * (30 <= t < 50), 80, 360, lag=lag):
            cx, cy = centers(m.s.shape[1], m.s.shape[0]); z = np.hypot(cx - .89, cy - .5) < .12; rec.append((m.s[z] >= 1).mean())
        r = np.array(rec); full = r[29 * 30]; melt = np.argmax(r[900:] < full / 2) / 30; back = np.argmax(r[1500:] > full / 2) / 30
        print(f"LIGHT lag {lag}: ice there {100 * full:.0f}% before, half gone {melt:.1f} s after it comes on, lowest {100 * r[900:1530].min():.0f}%, half back {back:.1f} s after it leaves", flush=True)
for k in sys.argv[1:] or ["clip", "bare", "light"]: globals()[k]()
