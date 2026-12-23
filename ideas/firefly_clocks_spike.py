"""Clocks that nudge each other when they fire: how wide is the range between random and locked, and is it worth hearing? 2026-12-22, Claude, offline. Nothing in Max.
Model: pulse-coupled clocks (the firefly model), from model memory, not checked. Each clock fills from 0 to 1 and fires; every firing pushes the others a little, more when they are nearly full.
Worked once per draw tick, as f_lfo does, so all the timing below is what a message-rate script would give. Ours: negative coupling as a dial, the ring, the measures.
LIMITS, written before the first run (8 clocks, about 1 per second, 60 ticks a second):
  C1 the in-between range (pulses neither scattered nor locked: togetherness 0.4 to 0.9, and moving by at least 0.1 over time) covers at least 25% of the Coupling dial.
  C2 in it, which clocks land together changes at least once every 10 s.   C3 togetherness within 0.1 at 30, 60, 120 and 1000 ticks a second.
  C4 Coupling from 0 to full locks within 4 s; back to 0 comes apart within 10 s.   C5 no clock ever fires twice within 0.3 of its own period.
Run from the repo root: uv run --no-project --with numpy --with pillow --with numba python3 ideas/firefly_clocks_spike.py [sweep dial clip]
"""
import sys
import numpy as np
from numba import njit
B, E = 3., np.exp(3.) - 1


@njit
def run(freq, eps, fps, ring, seed, phase):
    """eps: total push per firing at each tick (shared among the listeners). Returns phases per tick and the list of (tick, clock)."""
    n = len(freq); p = phase.copy(); P = np.zeros((len(eps), n)); ev = []; fired = np.zeros(n, np.bool_)
    for t in range(len(eps)):
        fired[:] = False; q = []
        for i in range(n):
            p[i] += freq[i] / fps
            if p[i] >= 1: fired[i] = True; q.append(i)
        k = 0
        while k < len(q):                                                          # firings can set off others in the same tick
            i = q[k]; k += 1; ev.append((t, i))
            for j in range(n):
                if fired[j] or j == i or (ring and min((i - j) % n, (j - i) % n) != 1): continue
                x = np.log(1 + E * p[j]) / B + eps[t] / (2 if ring else n - 1); p[j] = (np.exp(B * max(x, 0.)) - 1) / E
                if p[j] >= 1: fired[j] = True; q.append(j)
        for i in range(n):
            if fired[i]: p[i] = min(max(p[i] - 1, 0.), freq[i] / fps)
        P[t] = p
    return P, ev


def freqs(n=8, spread=.2, rate=1., seed=0): r = np.random.default_rng(seed); f = np.linspace(-1, 1, n); r.shuffle(f); return rate * np.exp(.5 * spread * f)       # spread .2 = slowest to fastest about 20% apart
def together(P): return np.abs(np.exp(2j * np.pi * P).mean(1))


def groups(ev, fps, n, gap=.05):
    """share of clocks landing with at least one other within 50 ms, and how often the partners change"""
    t = np.array([a for a, _ in ev]) / fps; c = np.array([b for _, b in ev]); cut = np.flatnonzero(np.diff(t) > gap) + 1; G = [(a[0], frozenset(b)) for a, b in zip(np.split(t, cut), np.split(c, cut))]
    big = [(a, g) for a, g in G if len(g) > 1]; ch = sum(1 for (_, g), (_, h) in zip(big, big[1:]) if not (g <= h or h <= g or not (g & h))); return sum(len(g) for _, g in big) / len(c), ch, len(G)


def one(e, spread, fps=60, secs=120, ring=False, seed=0, n=8):
    f = freqs(n, spread, 1., seed); ph = np.random.default_rng(seed + 50).random(n); P, ev = run(f, np.full(int(secs * fps), float(e)), fps, ring, 0, ph); h = int(20 * fps); R = together(P[h:]); k = np.ones(int(fps)) / fps; Rs = np.convolve(R, k, "valid"); late = [(a, b) for a, b in ev if a >= h]
    s, ch, _ = groups(late, fps, n); mg = 9.
    for i in range(n):
        a = np.array([x for x, y in ev if y == i]) / fps
        if len(a) > 1: mg = min(mg, np.diff(a).min() * f[i])
    return R.mean(), np.percentile(Rs, 95) - np.percentile(Rs, 5), s, ch / (secs - 20) * 10, mg, len(ev) / secs / n


def sweep():
    EP = (-.8, -.4, -.2, -.1, 0, .02, .05, .1, .15, .2, .3, .4, .6, .8, 1.2)
    for ring in (False, True):
        for spread in (.05, .2, .5, 1.):
            print(f"{'ring' if ring else 'all to all'}, spread {spread}: push: togetherness (moves by), clocks landing together, partner changes per 10 s, shortest gap in own periods")
            for e in EP:
                r = np.mean([one(e, spread, ring=ring, seed=s) for s in range(4)], 0); mn = min(one(e, spread, ring=ring, seed=s)[4] for s in range(4)); mid = .4 <= r[0] <= .9 and r[1] >= .1
                print(f"   {e:5.2f}: {r[0]:.2f} ({r[1]:.2f}), {100 * r[2]:3.0f}%, {r[3]:4.1f}, {mn:.2f}, rate x{r[5]:.2f} {'  <- in between' if mid else ''}", flush=True)
    print("C3 ticks a second 30 / 60 / 120 / 1000, spread .2:", {e: [round(float(np.mean([one(e, .2, fps=k, seed=s)[0] for s in range(4)])), 2) for k in (30, 60, 120, 1000)] for e in (0, .05, .1, .2, .4)})


def locktime(ring, spread, sd, push=.5):
    """C4 from the firings: seconds until all 8 land within 50 ms of each other and keep doing so; seconds after release until a firing group is short of 8.
    (First version used togetherness, which dips between firings for uneven clocks even when locked, and read about 20 s.)"""
    _, ev = run(freqs(8, spread, 1., sd), np.r_[np.zeros(1200), np.full(1200, push), np.zeros(1200)], 60, ring, 0, np.random.default_rng(sd + 50).random(8)); t = np.array([a for a, _ in ev]) / 60; c = np.array([b for _, b in ev]); cut = np.flatnonzero(np.diff(t) > .05) + 1
    G = [(a[0], len(set(b))) for a, b in zip(np.split(t, cut), np.split(c, cut))]; short = [a for a, k in G if 20 <= a < 39.9 and k < 8]; off = [a for a, k in G if a >= 40 and k < 8]; return (max(short) - 20 if short else 0, off[0] - 40 if off else 99)


def dial():
    """C1, C2, C5 on a fine dial, 0 to .5 in steps of .02, 6 seeds; then C4"""
    EP = np.arange(0, .501, .02)
    for ring in (False, True):
        for spread in (.2, .5, 1.):
            R = np.array([np.array([one(e, spread, ring=ring, seed=s) for s in range(6)]) for e in EP]); m = R.mean(1); mid = (m[:, 0] >= .4) & (m[:, 0] <= .9) & (m[:, 1] >= .1); g = R[:, :, 4].min(1)
            w = f"{EP[mid].min():.2f} to {EP[mid].max():.2f}, partner changes per 10 s {m[mid, 3].min():.1f} to {m[mid, 3].max():.1f}" if mid.any() else "none"
            T = [locktime(ring, spread, sd) for sd in range(6)]
            T = np.array(T); bad = EP[g < .3]
            print(f"{'ring' if ring else 'all '} spread {spread}: C1 in between {100 * mid.mean():.0f}% of the dial ({w}) | C5 gaps under .3 from {bad.min() if len(bad) else 'nowhere'} | C4 locks in {np.median(T[:, 0]):.1f} s (worst {T[:, 0].max():.1f}), apart in {np.median(T[:, 1]):.1f} s (worst {T[:, 1].max():.1f})", flush=True)


def clip():
    """what it sounds and looks like: eight plucked notes, a flash per firing, the last 6 s as a score below"""
    import os, subprocess, wave
    O = "scratch/experiments/look"; sys.path.insert(0, O)
    from real_clip import Out
    from PIL import Image, ImageDraw, ImageFont
    n = 8; f = freqs(n, .5, 1., 1); r = np.random.default_rng(4); p = r.random(n); ev = []; lab = []; EPS = []; RING = []; T = 0
    ramp = lambda a, b, s: np.linspace(a, b, int(s * 60)); hold = lambda a, s: np.full(int(s * 60), float(a))
    S = [("No coupling: eight clocks on their own", False, hold(0, 8), 0), ("Everyone hears everyone, Coupling 0 to 0.3", False, ramp(0, .3, 14), 0), ("Coupling back to 0", False, hold(0, 7), 0), ("Each hears two neighbors, Coupling 0 to 0.4", True, ramp(0, .4, 20), 0),
         ("Neighbors, Coupling held at 0.15", True, hold(.15, 14), 0), ("Negative Coupling: they avoid each other", True, hold(-.4, 10), 0), ("Coupling on and off every 2 s", False, np.tile(np.r_[hold(.4, 2), hold(0, 2)], 3), 0), ("Scattered every 2 s, Coupling pulls them back", True, hold(.3, 12), 120)]
    for name, ring, e, sc in S:
        for i in range(0, len(e), sc or len(e)):
            if sc: p = r.random(n)
            q = e[i:i + (sc or len(e))]; P, v = run(f, q, 60, ring, 0, p); p = P[-1].copy(); ev += [(T + a, b) for a, b in v]; T += len(q)
        EPS += list(e); RING += [ring] * len(e); lab += [name] * len(e)
    sr = 44100; A = np.zeros((int((T / 60 + 1.5) * sr), 2)); hz = 220 * 2 ** (np.array([0, 3, 5, 7, 10, 12, 15, 17]) / 12); t = np.arange(int(.7 * sr)) / sr
    for a, b in ev: k = int(a / 60 * sr); w = np.exp(-t * 9) * (np.sin(2 * np.pi * hz[b] * t) + .3 * np.sin(4 * np.pi * hz[b] * t) * np.exp(-t * 12)) * np.minimum(t * 400, 1); pan = .2 + .6 * b / 7; A[k:k + len(t), 0] += w * (1 - pan); A[k:k + len(t), 1] += w * pan
    A = np.tanh(A * .35) * .9; W = wave.open(f"{O}/_fire.wav", "wb"); W.setnchannels(2); W.setsampwidth(2); W.setframerate(sr); W.writeframes((A * 32767).astype("<i2").tobytes()); W.close()
    o = Out("_fire", 1280, 720); font = ImageFont.load_default(24); hits = np.full(n, -999.); k = 0; an = np.arange(n) / n * 2 * np.pi - np.pi / 2; X, Y = 640 + 190 * np.cos(an), 290 + 190 * np.sin(an)
    for i in range(0, T, 2):
        while k < len(ev) and ev[k][0] <= i: hits[ev[k][1]] = ev[k][0]; k += 1
        im = Image.new("L", (1280, 720)); d = ImageDraw.Draw(im); g = np.exp(-(i - hits) / 60 * 6)
        for a in range(n):
            for b in range(a):
                if not RING[i] or (a - b) in (1, n - 1): d.line([X[a], Y[a], X[b], Y[b]], fill=int(18 + 200 * abs(EPS[i]) * max(g[a], g[b])), width=2)
        for a in range(n): q = 20 + 26 * g[a]; d.ellipse([X[a] - q, Y[a] - q, X[a] + q, Y[a] + q], fill=int(40 + 215 * g[a]))
        for a, b in ev[max(0, k - 120):k]:
            x = 1240 - (i - a) / 360 * 1200
            if x > 40: d.rectangle([x - 2, 560 + b * 16, x + 2, 572 + b * 16], fill=210)
        d.text((16, 12), lab[i], fill=255, font=font); d.text((16, 44), f"Coupling {EPS[i]:.2f}", fill=170, font=font); o.add(np.asarray(im) / 255.)
    o.end(); subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f"{O}/_fire.mp4", "-i", f"{O}/_fire.wav", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", f"{O}/firefly_clocks.mp4"], check=True); os.remove(f"{O}/_fire.wav"); os.remove(f"{O}/_fire.mp4"); print("clip", T / 60, "s,", len(ev), "notes")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["sweep", "dial"]: globals()[k]()
