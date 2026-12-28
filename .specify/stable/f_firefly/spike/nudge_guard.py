"""f_firefly: does an outside beat pull the groups into time (nudge), and can a guard stop a clock going silent? 2026-12-22, Claude, offline. Nothing in Max. Builds on ideas/firefly_nearfar_spike.py.
Guard: each clock keeps a tally of the cycle share it has been pushed back since it last fired; pushes past the budget are ignored. So silence is at most 1 + budget of its own periods, by construction.
Nudge: on a beat every clock is pulled forward by the same amount, like a pull from a neighbor.
LIMITS, written before the first run (8 clocks, Coupling .3, Balance 1, Spread .5 unless said):
  W1 longest silence at most 4 periods over Coupling 0 to .38, Balance 0 to 1.25, Spread 0 to 1, 12 seeds.   W2 with the guard, grouped over at least 40% of the Coupling dial at Balance 1 and all eight in under 5% of rounds, at Spread .2, .5, 1.
  W3 at the defaults the guard changes how often neighbors land together by at most 5 points.
  G1 at one nudge strength, firings within 50 ms of a beat at least 3 times chance for beats from .8 to 1.25 of the clocks' rate.   G2 there, groups survive: neighbors together at least 35%, all eight under 20% of rounds, near at least 2 times far.
  G3 the pull is gone (under 1.5 times chance) within 5 s of the beat stopping.   G4 no double firing under .3 of a period.
GAPS, 2026-12-23 (T002, T003; run `gaps lockbreak`). Limits written before the first run. Guard on (budget 2), Coupling .3, Balance 1, Spread .5 unless said, 12 seeds averaged, 120 s after 20 s.
  Grouped, as story 1: neighbors together at least 35%, all eight under 5% of rounds, links changing at least once per 10 s; and neighbors together at least twice as often as at Coupling 0.
  Together means within .05 of a period (50 ms at Rate 1), or one frame if that is longer. At Rate 4 one frame is .067 of a period, so chance is higher there; that is why Coupling 0 is run beside it.
  R1 Rate 4 at 60 fps; if it misses, the highest Rate that passes.   R2 frame rates 24, 30, 50, an uneven 60 and 120, steps of at most 1/60 s, one firing per clock per frame: grouped, and neighbors within 5 points of 60 fps.
  R3 Spread 0: grouped.   K1 locked at Balance 0 (all eight together in at least 90% of rounds over the last 10 s), then Balance 1: the last round with all eight together starts within 2 s, on every one of 12 seeds.
  CHANGED after the first run (limits untouched): K1 had missed at Spread 0 (2 of 12 seeds) and .2 (1 of 12), since eight clocks firing on one step never push each other; now UNLOCK gives them a small fixed offset.
Run from the repo root: uv run --no-project --with numpy --with pillow --with numba python3 .specify/stable/f_firefly/spike/nudge_guard.py [guard nudge clip]
"""
import sys, os
sys.path.insert(0, "ideas")
from firefly_clocks_spike import *


@njit
def rung(freq, eps, bal, kick, budget, fps, phase):
    n = len(freq); p = phase.copy(); ev = []; fired = np.zeros(n, np.bool_); debt = np.zeros(n); far = n - 3
    for t in range(len(eps)):
        fired[:] = False; q = []
        for i in range(n):
            p[i] += freq[i] / fps
            if kick[t] > 0 and p[i] < 1: p[i] = (np.exp(B * (np.log(1 + E * p[i]) / B + kick[t])) - 1) / E
            if p[i] >= 1: fired[i] = True; q.append(i)
        k = 0
        while k < len(q):
            i = q[k]; k += 1; ev.append((t, i))
            for j in range(n):
                if fired[j] or j == i: continue
                near = min((i - j) % n, (j - i) % n) == 1; w = eps[t] / 2 if near else -eps[t] * bal[t] / far
                new = (np.exp(B * max(np.log(1 + E * p[j]) / B + w, 0.)) - 1) / E
                if new < p[j]: new = max(new, p[j] - max(budget - debt[j], 0.)); debt[j] += p[j] - new
                p[j] = new
                if p[j] >= 1: fired[j] = True; q.append(j)
        for i in range(n):
            if fired[i]: p[i] = min(max(p[i] - 1, 0.), freq[i] / fps); debt[i] = 0
    return p, ev


def stats(ev, f, t0, t1, beat=None, tol=.05):
    n = len(f); t = np.array([a for a, _ in ev]) / 60; c = np.array([k for _, k in ev]); T = [t[(c == i) & (t > t0) & (t < t1)] for i in range(n)]
    if min(len(x) for x in T) < 3: return dict(near=0., far=0., all=0., flips=0., short=9., long=99., on=0.)
    def tog(i, j): k = np.searchsorted(T[j], T[i]); m = len(T[j]) - 1; return np.minimum(np.abs(T[i] - T[j][np.clip(k, 0, m)]), np.abs(T[i] - T[j][np.clip(k - 1, 0, m)])) < tol
    near = [tog(i, (i + 1) % n) for i in range(n)]; fl = 0
    for s in near: m = (np.r_[s[:1], s[:-1]].astype(int) + s + np.r_[s[1:], s[-1:]]) >= 2; fl += np.abs(np.diff(m.astype(int))).sum()
    al = np.concatenate(T); on = 0.
    if beat: d = np.abs(al / beat - np.round(al / beat)) * beat; on = (d < .05).mean() / (.1 / beat)
    return dict(near=np.mean([s.mean() for s in near]), far=np.mean([tog(i, (i + d) % n).mean() for i in range(n) for d in (3, 4)]), all=np.mean(np.all([tog(0, j) for j in range(1, n)], 0)), flips=fl / (t1 - t0) * 10,
                short=min(np.diff(x).min() * v for x, v in zip(T, f)), long=max(np.diff(np.r_[x, t1]).max() * v for x, v in zip(T, f)), on=on)


def go(e, b, spread, seed, budget=1e9, secs=140, kick=None, beat=None, t0=20, t1=None):
    f = freqs(8, spread, 1., seed); N = secs * 60; _, ev = rung(f, np.full(N, float(e)), np.full(N, float(b)), np.zeros(N) if kick is None else kick, budget, 60, np.random.default_rng(seed + 50).random(8)); return stats(ev, f, t0, t1 or secs, beat)
avg = lambda L, k: float(np.mean([x[k] for x in L]))


def guard():
    for bud in (1e9, 1., 2., 2.5):
        name = "no guard" if bud > 1e8 else f"budget {bud}"; worst = (0, None); short = 9.
        for spread in (0, .2, .5, 1.):
            for b in (0, .5, 1, 1.25):
                for e in (.1, .2, .3, .38):
                    for s in range(12):
                        r = go(e, b, spread, s, bud); short = min(short, r["short"])
                        if r["long"] > worst[0]: worst = (r["long"], (e, b, spread))
        print(f"{name}: W1 longest silence {worst[0]:.2f} at Coupling, Balance, Spread {worst[1]}; shortest gap {short:.2f}", flush=True)
        for spread in (.2, .5, 1.):
            R = [[go(e, 1, spread, s, bud) for s in range(6)] for e in np.arange(0, .381, .02)]; g = [avg(x, "near") >= .35 and avg(x, "all") < .2 and avg(x, "flips") >= 1 for x in R]; print(f"   spread {spread}: W2 grouped {100 * np.mean(g):.0f}% of the dial, all eight at most {100 * max(avg(x, 'all') for x in R):.0f}%; W3 at Coupling .3 neighbors together {100 * avg(R[15], 'near'):.0f}%, far {100 * avg(R[15], 'far'):.0f}%", flush=True)


def beats(beat, w, secs): k = np.zeros(secs * 60); k[np.round(np.arange(0, secs, beat) * 60).astype(int).clip(0, secs * 60 - 1)] = w; return k
def nudge(bud=2.):
    for w in (0, .05, .1, .15, .2, .3, .5):
        print(f"nudge {w}:", flush=True)
        for r in (.5, .8, 1., 1.25, 2.):
            beat = np.round(60 / r) / 60; L = [go(.3, 1, .5, s, bud, kick=beats(beat, w, 140), beat=beat) for s in range(8)]; k = beats(beat, w, 140); k[80 * 60:] = 0; M = [go(.3, 1, .5, s, bud, kick=k, beat=beat, t0=85, t1=125) for s in range(8)]
            print(f"   beat at {r:4} of the rate: on the beat {avg(L, 'on'):.1f}x chance (most possible {beat / .1:.0f}x) | near {100 * avg(L, 'near'):.0f}%, far {100 * avg(L, 'far'):.0f}%, all eight {100 * avg(L, 'all'):.0f}% | shortest gap {min(x['short'] for x in L):.2f} | 5 to 45 s after it stops {avg(M, 'on'):.1f}x", flush=True)


def clip():
    """eight clocks over a kick (the nudge) and a soft hat between kicks; Coupling .3, Balance 1, Spread .5, guard on"""
    import subprocess, wave
    O = "scratch/experiments/look"; sys.path.insert(0, O)
    from real_clip import Out
    from PIL import Image, ImageDraw, ImageFont
    n = 8; f = freqs(n, .5, 1., 1); r = np.random.default_rng(4); p = r.random(n); ev = []; lab = []; BT = []; T = 0
    S = [("Drum on its own, no nudge", 10, 1., 0, 1), ("Nudge 0.1 on every beat", 18, 1., .1, 1), ("Nudge 0.2", 12, 1., .2, 1), ("Nudge 0.5", 8, 1., .5, 1), ("Nudge off", 8, 1., 0, 1), ("Nudge 0.1, slower beat", 15, 1.25, .1, 1), ("Nudge 0.1, faster beat", 12, .8, .1, 1), ("Nudge 0.5 on every fourth beat only", 16, 1., .5, 4)]
    for name, secs, beat, w, every in S:
        N = secs * 60; at = np.round(np.arange(0, secs - 1e-6, beat) * 60).astype(int); k = np.zeros(N); k[at[::every]] = w; p, v = rung(f, np.full(N, .3), np.ones(N), k, 2., 60, p); ev += [(T + a, b) for a, b in v]; BT += [(T + a, i % every == 0 and w > 0) for i, a in enumerate(at)]; lab += [name] * N; T += N
    sr = 44100; A = np.zeros((int((T / 60 + 1.5) * sr), 2)); hz = 220 * 2 ** (np.array([0, 3, 5, 7, 10, 12, 15, 17]) / 12); t = np.arange(int(.7 * sr)) / sr
    def put(at, w, pan): k = int(at / 60 * sr); A[k:k + len(w), 0] += w * (1 - pan); A[k:k + len(w), 1] += w * pan
    for a, b in ev: put(a, np.exp(-t * 9) * (np.sin(2 * np.pi * hz[b] * t) + .3 * np.sin(4 * np.pi * hz[b] * t) * np.exp(-t * 12)) * np.minimum(t * 400, 1), .2 + .6 * b / 7)
    kd = 2.2 * np.exp(-t * 11) * np.sin(2 * np.pi * (48 * t + 5 * (1 - np.exp(-t * 28)))); u = t[:int(.08 * sr)]; ht = np.diff(r.normal(size=len(u) + 1)) * np.exp(-u * 70) * .22
    for (a, _), nx in zip(BT, BT[1:] + [(T, 0)]): put(a, kd, .5); put((a + nx[0]) / 2, ht, .5)
    A = np.tanh(A * .33) * .9; W = wave.open(f"{O}/_ng.wav", "wb"); W.setnchannels(2); W.setsampwidth(2); W.setframerate(sr); W.writeframes((A * 32767).astype("<i2").tobytes()); W.close()
    o = Out("_ng", 1280, 720); font = ImageFont.load_default(24); hits = np.full(n, -999.); k = kb = 0; lb = -999; an = np.arange(n) / n * 2 * np.pi - np.pi / 2; X, Y = 640 + 190 * np.cos(an), 290 + 190 * np.sin(an)
    for i in range(0, T, 2):
        while k < len(ev) and ev[k][0] <= i: hits[ev[k][1]] = ev[k][0]; k += 1
        while kb < len(BT) and BT[kb][0] <= i: lb = BT[kb][0]; kb += 1
        im = Image.new("L", (1280, 720)); d = ImageDraw.Draw(im); g = np.exp(-(i - hits) / 60 * 6); q = 30 + 30 * np.exp(-(i - lb) / 60 * 6); d.ellipse([640 - q, 290 - q, 640 + q, 290 + q], outline=int(50 + 150 * (q - 30) / 30), width=3)
        for a in range(n): b = (a + 1) % n; d.line([X[a], Y[a], X[b], Y[b]], fill=int(66 + 90 * max(g[a], g[b])), width=3)
        for a in range(n): q = 20 + 26 * g[a]; d.ellipse([X[a] - q, Y[a] - q, X[a] + q, Y[a] + q], fill=int(40 + 215 * g[a]))
        for a, on in BT[max(0, kb - 12):kb]:
            x = 1240 - (i - a) / 360 * 1200
            if x > 40: d.line([x, 550, x, 696], fill=110 if on else 45, width=1)
        for a, b in ev[max(0, k - 120):k]:
            x = 1240 - (i - a) / 360 * 1200
            if x > 40: d.rectangle([x - 2, 560 + b * 16, x + 2, 572 + b * 16], fill=220)
        d.text((16, 12), lab[i], fill=255, font=font); o.add(np.asarray(im) / 255.)
    o.end(); subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f"{O}/_ng.mp4", "-i", f"{O}/_ng.wav", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", f"{O}/firefly_beat.mp4"], check=True); os.remove(f"{O}/_ng.wav"); os.remove(f"{O}/_ng.mp4"); print("clip", T / 60, "s,", len(ev), "notes")


UNLOCK = .1                                                     # all eight on one step with Balance up: each starts its next cycle ahead by its own fixed share of this
@njit
def rungdt(freq, eps, bal, dt, sub, budget, phase):
    """rung() with its own step lengths; sub[t] is the frame step t belongs to. A clock is reported once per frame."""
    n = len(freq); p = phase.copy(); ev = []; fired = np.zeros(n, np.bool_); debt = np.zeros(n); far = n - 3; last = np.full(n, -1)
    for t in range(len(dt)):
        fired[:] = False; q = []
        for i in range(n):
            p[i] += freq[i] * dt[t]
            if p[i] >= 1: fired[i] = True; q.append(i)
        k = 0
        while k < len(q):
            i = q[k]; k += 1
            if last[i] != sub[t]: ev.append((sub[t], i)); last[i] = sub[t]
            for j in range(n):
                if fired[j] or j == i: continue
                near = min((i - j) % n, (j - i) % n) == 1; w = eps[t] / 2 if near else -eps[t] * bal[t] / far
                new = (np.exp(B * max(np.log(1 + E * p[j]) / B + w, 0.)) - 1) / E
                if new < p[j]: new = max(new, p[j] - max(budget - debt[j], 0.)); debt[j] += p[j] - new
                p[j] = new
                if p[j] >= 1: fired[j] = True; q.append(j)
        for i in range(n):
            if fired[i]: p[i] = min(max(p[i] - 1, 0.), freq[i] * dt[t]) + (UNLOCK * min(bal[t], 1.) * (5 * i % 8) / 7 if fired.all() else 0.); debt[i] = 0
    return p, ev


# play() uses rungdt
def play(rate, fps, spread, seed, e=.3, bal=lambda t: 1., secs=140, uneven=False):
    f = freqs(8, spread, rate, seed); r = np.random.default_rng(seed + 9); fd = np.full(int(secs * fps), 1 / fps); fd = fd * r.uniform(.5, 1.5, len(fd)) if uneven else fd
    end = np.cumsum(fd); k = np.ceil(fd * 60 - 1e-9).astype(int); sub = np.repeat(np.arange(len(fd)), k); dt = np.repeat(fd / k, k)
    _, ev = rungdt(f, np.full(len(dt), float(e)), np.array([bal(v) for v in np.cumsum(dt)], float), dt, sub, 2., np.random.default_rng(seed + 50).random(8))
    return f, [(end[a] * 60, c) for a, c in ev]                     # stats() wants sixtieths of a second


def gaps():
    ok = lambda b: "ok  " if b else "MISS"
    def test(rate, fps, spread, **kw):
        tol = max(.05 / rate, 1.01 / fps); L, Z = [[(lambda f, ev: stats(ev, f, 20, 140, tol=tol))(*play(rate, fps, spread, s, e, **kw)) for s in range(12)] for e in (.3, 0.)]; n, a, c, z = avg(L, "near"), avg(L, "all"), avg(L, "flips"), avg(Z, "near")
        return n >= .35 and a < .05 and c >= 1 and n >= 2 * z, n, f"neighbors {100 * n:.0f}% (Coupling 0: {100 * z:.0f}%), far {100 * avg(L, 'far'):.0f}%, all eight {100 * a:.1f}%, changes {c:.1f} per 10 s, shortest gap {min(x['short'] for x in L):.2f}, longest {max(x['long'] for x in L):.1f}"
    for rate in (.05, .25, 1, 2, 2.5, 3, 4):
        if rate < 1: g, _, t = test(rate, 60, .5, secs=140) if rate > .2 else (None, 0, "not run: under 7 firings per clock in the window")
        else: g, _, t = test(rate, 60, .5)
        print(f"R1 {'    ' if g is None else ok(g)} Rate {rate}, 60 fps: {t}", flush=True)
    base = test(1, 60, .5)[1]
    for fps, un in ((24, False), (30, False), (50, False), (60, True), (120, False)): g, n, t = test(1, fps, .5, uneven=un); print(f"R2 {ok(g and abs(n - base) <= .05)} {fps} fps{' uneven' if un else ''}: {t}", flush=True)
    for spread in (0, .02, .1): g, _, t = test(1, 60, spread); print(f"R3 {ok(g)} Spread {spread}: {t}", flush=True)


def lockbreak():
    for spread in (0, .2, .5):
        last, was = [], []
        for s in range(12):
            f, ev = play(1, 60, spread, s, bal=lambda t: float(t >= 40), secs=60); t = np.array([a for a, _ in ev]) / 60; c = np.array([k for _, k in ev]); T0 = t[c == 0]
            al = np.array([all((np.abs(t[c == j] - v) < .05).any() for j in range(1, 8)) for v in T0]); was.append(al[(T0 > 30) & (T0 < 40)].mean()); x = T0[(T0 >= 40) & al]; last.append(x.max() - 40 if len(x) else 0.)
        print(f"K1 {'ok  ' if min(was) >= .9 and max(last) <= 2 else 'MISS'} Spread {spread}: locked in {100 * min(was):.0f}% of rounds before at worst; last round with all eight together, s after Balance goes to 1: {[round(float(v), 1) for v in last]}", flush=True)


if __name__ == "__main__":
    for k in sys.argv[1:] or ["guard", "nudge"]: globals()[k]()
