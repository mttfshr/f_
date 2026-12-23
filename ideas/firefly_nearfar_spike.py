"""Firefly clocks with f_wc's kind of wiring: the two neighbors pull together, the five farther clocks push apart. 2026-12-22, Claude, offline. Nothing in Max. Idea only from f_wc, no code or constants.
Coupling = total pull from a firing onto its neighbors; Balance = total push onto the far ones, as a share of it (0 = the plain ring of firefly_clocks_spike.py).
"Together" here: a firing with the partner's nearest firing within 50 ms. Two unrelated clocks at one a second score about 10%.
A setting is GROUPED if neighbors are together at least 35% of the time, all eight land together in under 20% of rounds, and neighbor links make or break at least once per 10 s.
LIMITS, written before the first run (Coupling 0 to .38, 8 clocks, 6 seeds), at one fixed Balance:
  N1 grouped over at least 40% of the Coupling dial at spread .2, .5 and 1.   N2 neighbors together at least 3 times as often as clocks 3 or 4 apart, in the grouped range.
  N3 never locked: all eight together in under 5% of rounds at any Coupling.   N4 no clock fires twice within .3 of its own period, or falls silent for over 4 of them.
Run from the repo root: uv run --no-project --with numpy --with pillow --with numba python3 ideas/firefly_nearfar_spike.py [table clip]
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from firefly_clocks_spike import *


@njit
def runw(freq, eps, bal, fps, phase):
    n = len(freq); p = phase.copy(); ev = []; fired = np.zeros(n, np.bool_); far = max(n - 3, 1)
    for t in range(len(eps)):
        fired[:] = False; q = []
        for i in range(n):
            p[i] += freq[i] / fps
            if p[i] >= 1: fired[i] = True; q.append(i)
        k = 0
        while k < len(q):
            i = q[k]; k += 1; ev.append((t, i))
            for j in range(n):
                if fired[j] or j == i: continue
                w = eps[t] / 2 if min((i - j) % n, (j - i) % n) == 1 else -eps[t] * bal[t] / far
                x = np.log(1 + E * p[j]) / B + w; p[j] = (np.exp(B * max(x, 0.)) - 1) / E
                if p[j] >= 1: fired[j] = True; q.append(j)
        for i in range(n):
            if fired[i]: p[i] = min(max(p[i] - 1, 0.), freq[i] / fps)
    return p, ev


def measure(e, b, spread, seed, secs=140, n=8):
    f = freqs(n, spread, 1., seed); N = secs * 60; _, ev = runw(f, np.full(N, float(e)), np.full(N, float(b)), 60, np.random.default_rng(seed + 50).random(n))
    t = np.array([a for a, _ in ev]) / 60; c = np.array([k for _, k in ev]); T = [t[(c == i) & (t > 20)] for i in range(n)]; gaps = [np.diff(np.r_[T[i], secs]) * f[i] for i in range(n)]
    if min(len(x) for x in T) < 3: return 0., 0., 0., 0., 9., 99., len(ev) / secs / n                 # a clock went silent for good
    def tog(i, j): k = np.searchsorted(T[j], T[i]); d = np.minimum(np.abs(T[i] - T[j][np.clip(k, 0, len(T[j]) - 1)]), np.abs(T[i] - T[j][np.clip(k - 1, 0, len(T[j]) - 1)])); return d < .05
    near = [tog(i, (i + 1) % n) for i in range(n)]; far = np.mean([tog(i, (i + d) % n).mean() for i in range(n) for d in (3, 4)]); flips = 0
    for s in near: m = (np.r_[s[:1], s[:-1]].astype(int) + s + np.r_[s[1:], s[-1:]]) >= 2; flips += np.abs(np.diff(m.astype(int))).sum()      # single odd rounds do not count as a change
    allin = np.mean(np.all([tog(0, j) for j in range(1, n)], 0)); return np.mean([s.mean() for s in near]), far, allin, flips / (secs - 20) * 10, min(g[:-1].min() for g in gaps), max(g.max() for g in gaps), len(ev) / secs / n


def table():
    EP = np.arange(0, .381, .02)
    for b in (0, .5, 1, 1.25, 1.5, 2, 3):
        for spread in (.2, .5, 1.):
            R = np.array([np.array([measure(e, b, spread, s) for s in range(6)]) for e in EP]); m = R.mean(1); g = (m[:, 0] >= .35) & (m[:, 2] < .2) & (m[:, 3] >= 1); h = m[g] if g.any() else m[:1] * np.nan
            print(f"Balance {b:<3} spread {spread}: N1 grouped {100 * g.mean():3.0f}% of the dial ({EP[g].min() if g.any() else 0:.2f} to {EP[g].max() if g.any() else 0:.2f}) | N2 near/far {h[:, 0].mean() * 100:.0f}/{h[:, 1].mean() * 100:.0f}% = {h[:, 0].mean() / h[:, 1].mean():.1f}x, links change {h[:, 3].min():.1f} to {h[:, 3].max():.1f} per 10 s | N3 most rounds all eight {100 * m[:, 2].max():.0f}% | N4 shortest, longest gap {R[:, :, 4].min():.2f}, {R[:, :, 5].max():.2f} (over 4 from Coupling {EP[R[:, :, 5].max(1) > 4].min() if (R[:, :, 5] > 4).any() else 'nowhere'}) | rate at .3 x{m[15, 6]:.2f}", flush=True)
    print("no Coupling, for scale: near, far, all, link changes:", [round(float(x), 2) for x in np.mean([measure(0, 0, .5, s) for s in range(6)], 0)[:4]])


def clip():
    """plain ring against near/far, same eight clocks and notes; bright links pull, faint ones push"""
    import subprocess, wave
    O = "scratch/experiments/look"; sys.path.insert(0, O)
    from real_clip import Out
    from PIL import Image, ImageDraw, ImageFont
    n = 8; f = freqs(n, .5, 1., 1); r = np.random.default_rng(4); p = r.random(n); ev = []; lab = []; EPS = []; BAL = []; T = 0; hold = lambda a, s: np.full(int(s * 60), float(a)); ramp = lambda a, b, s: np.linspace(a, b, int(s * 60))
    S = [("Neighbors pull only: Coupling 0 to 0.38", ramp(0, .38, 14), hold(0, 14), 0), ("Neighbors pull, far ones push: Coupling 0 to 0.38", ramp(0, .38, 14), hold(1, 14), 0), ("Held at 0.3, pull only", hold(.3, 8), hold(0, 8), 0), ("Held at 0.3, pull and push", hold(.3, 16), hold(1, 16), 0),
         ("Balance swept 0 to 1.25 and back", hold(.3, 16), np.r_[ramp(0, 1.25, 8), ramp(1.25, 0, 8)], 0), ("Balance 0 and 1, switched every 2 s", hold(.3, 12), np.tile(np.r_[hold(0, 2), hold(1, 2)], 3), 0), ("Scattered every 2 s, pull and push", hold(.3, 12), hold(1, 12), 120)]
    for name, e, b, sc in S:
        w = sc or len(e)
        for i in range(0, len(e), w):
            if sc or name.startswith("Neighbors"): p = r.random(n)
            p, v = runw(f, e[i:i + w], b[i:i + w], 60, p); ev += [(T + a, k) for a, k in v]; T += len(e[i:i + w])
        EPS += list(e); BAL += list(b); lab += [name] * len(e)
    sr = 44100; A = np.zeros((int((T / 60 + 1.5) * sr), 2)); hz = 220 * 2 ** (np.array([0, 3, 5, 7, 10, 12, 15, 17]) / 12); t = np.arange(int(.7 * sr)) / sr
    for a, b in ev: k = int(a / 60 * sr); w = np.exp(-t * 9) * (np.sin(2 * np.pi * hz[b] * t) + .3 * np.sin(4 * np.pi * hz[b] * t) * np.exp(-t * 12)) * np.minimum(t * 400, 1); pan = .2 + .6 * b / 7; A[k:k + len(t), 0] += w * (1 - pan); A[k:k + len(t), 1] += w * pan
    A = np.tanh(A * .35) * .9; W = wave.open(f"{O}/_nf.wav", "wb"); W.setnchannels(2); W.setsampwidth(2); W.setframerate(sr); W.writeframes((A * 32767).astype("<i2").tobytes()); W.close()
    o = Out("_nf", 1280, 720); font = ImageFont.load_default(24); hits = np.full(n, -999.); k = 0; an = np.arange(n) / n * 2 * np.pi - np.pi / 2; X, Y = 640 + 190 * np.cos(an), 290 + 190 * np.sin(an)
    for i in range(0, T, 2):
        while k < len(ev) and ev[k][0] <= i: hits[ev[k][1]] = ev[k][0]; k += 1
        im = Image.new("L", (1280, 720)); d = ImageDraw.Draw(im); g = np.exp(-(i - hits) / 60 * 6)
        for a in range(n):
            for b in range(a):
                near = a - b in (1, n - 1); q = EPS[i] * (1 if near else .4 * BAL[i]); d.line([X[a], Y[a], X[b], Y[b]], fill=int(min(255, 220 * q + 300 * q * max(g[a], g[b]))), width=4 if near else 1)
        for a in range(n): q = 20 + 26 * g[a]; d.ellipse([X[a] - q, Y[a] - q, X[a] + q, Y[a] + q], fill=int(40 + 215 * g[a]))
        for a, b in ev[max(0, k - 120):k]:
            x = 1240 - (i - a) / 360 * 1200
            if x > 40: d.rectangle([x - 2, 560 + b * 16, x + 2, 572 + b * 16], fill=210)
        d.text((16, 12), lab[i], fill=255, font=font); d.text((16, 44), f"Coupling {EPS[i]:.2f}   Balance {BAL[i]:.2f}", fill=170, font=font); o.add(np.asarray(im) / 255.)
    o.end(); subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f"{O}/_nf.mp4", "-i", f"{O}/_nf.wav", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", f"{O}/firefly_nearfar.mp4"], check=True); os.remove(f"{O}/_nf.wav"); os.remove(f"{O}/_nf.mp4"); print("clip", T / 60, "s,", len(ev), "notes")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["table"]: globals()[k]()
