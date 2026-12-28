"""test_attractor.py -- tier-1: f_attractor's circuits, tables and figure against the spec's limits (tasks.md T011, T012). Offline only: the mirror, not Max.

Run:  tests/run.sh -q tests/modules/attractor/test_attractor.py      (a few minutes; needs numba, which uv adds by itself)

LIMITS, written before the first run of this file (2026-12-27). K, P, C, L, B, R, G, H, F below name them in the output.
  T  tables.json is what tables.py writes today.
  K  FR-004: of 201 dial places, steady, doubled and chaotic each hold at least 10%, at 40, 220 and 1000 Hz, on every circuit.
  P  story 2: in the steady part the note is within 50 cents of the one asked, at 40, 220 and 1000 Hz, with Bright 0 and 1.
  C  FR-006, story 3: on dial jumps, pitch jumps and every circuit switch (6 switches x 21 dial places x 3 notes), the biggest second difference within 30 ms is at most 1.5 times
     the settled one (no click), the peak within 100 ms at most 3 dB over the louder settled peak, and after a switch the level is within 3 dB of settled by 0.1 s.
  L  FR-005: loudness over the dial (101 places; 110, 220, 440 Hz; Bright 0 and 1) within 3 dB, on each circuit.
  B  Bright (D5): loudness within 3 dB over its travel; the steady note moves at most 5 cents. (Its 12 dB brightness limit is not tested: Matt accepted that miss, 2026-12-23.)
  R  FR-007: 5 minutes at each corner and 5 minutes of jumps and sweeps: finite, no restart, never over the ceiling. After a bad number in a voltage it is back within 6 dB
     in 0.1 s and never passes twice its normal peak. A bad number on the dial or pitch is ignored.
  G  story 4: brightness under the pen changes the sound more than a steady push of the same average size (four dial places, a picture of bars), on each circuit and place.
  H  story 4: under a hard push the level stays under the ceiling.
  F  FR-011, FR-008: the figure's light at 30 and 60 fps within 5% in total and .10 in shape (half the summed difference; .30 was the limit for two figures to differ);
     the square frame equals the middle of the wide one; it fades in the same time at both rates; Fade changes its steady brightness by at most 10%; a steady figure is
     neither white (99.5th percentile of lit screen pixels at most .95) nor faint (at least .2); and what is drawn is the outlets' own samples.
"""
import os
import sys

try:
    import numba  # noqa: F401
except ImportError:                             # tests/run.sh gives NumPy only
    if os.environ.get("F_ATTRACTOR_REEXEC"):
        raise
    os.environ["F_ATTRACTOR_REEXEC"] = "1"
    os.execvp("uv", ["uv", "run", "--no-project", "--with", "numpy", "--with", "numba", "python3", os.path.abspath(__file__)])

from concurrent.futures import ThreadPoolExecutor

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "../../../src/f_attractor"))
import attractor_mirror as m
import tables as tables_script

SR, NAMES, NOTES = m.SR, m.NAMES, m.NOTES
PLACES = {"tone": .15, "doubled": .42, "rough": .60, "noise-like": .90}
T, ST = m.table_arrays()
pool = ThreadPoolExecutor(os.cpu_count())
failed = []


def check(ok, what):
    print(("ok   " if ok else "FAIL ") + what, flush=True)
    if not ok:
        failed.append(what)


def synth(c, d, seed=0):
    return m.Synth(c, T, ST, seed, settled=d)


dB = lambda v: 20 * np.log10(np.maximum(v, 1e-15))
rms = lambda o: dB(np.sqrt((o ** 2).sum(1).mean()))


def note(o, hz):
    W = np.blackman(len(o))
    P = np.abs(np.fft.rfft(o[:, 0] * W, len(o) * 4)) ** 2
    fr = np.fft.rfftfreq(len(o) * 4, 1 / SR)
    q = np.flatnonzero((fr > .7 * hz) & (fr < 1.45 * hz))
    i = q[P[q].argmax()]
    a, b, c = np.log(P[i - 1:i + 2] + 1e-300)
    return fr[i] + .5 * (a - c) / (a - 2 * b + c) * fr[1]


cents = lambda a, b: 1200 * np.log2(a / b)


def edge_peak(o, J):
    dd = np.abs(np.diff(o, 2, axis=0)).max(1)
    edge = dd[J - 2:J + 1440].max() / max(dd[SR:J - 300].max(), dd[J + SR:].max())
    peak = dB(np.abs(o[J:J + 4800]).max() / max(np.abs(o[SR:J]).max(), np.abs(o[J + SR:]).max()))
    return edge, peak


# T ---------------------------------------------------------------
with open(m.TABLES_PATH) as f:
    check(f.read() == tables_script.text(tables_script.build()), "T  tables.json is what tables.py writes")

# K ---------------------------------------------------------------
d201 = np.linspace(0, 1, 201)
steady = {}
for k, c in enumerate(NAMES):
    P, R = m.pmap(c, d201), np.interp(d201, m.GRID, T[k, 1])
    for hz in (40., 220., 1000.):
        per, lam, _, _ = m.scan(k, P, hz, R, 400)
        K = m.kinds(per, lam)
        sh = [(K == j).mean() for j in range(3)]
        check(min(sh) >= .1, f"K  {c} at {hz:.0f} Hz: steady {100 * sh[0]:.0f}%, doubled {100 * sh[1]:.0f}%, chaotic {100 * sh[2]:.0f}%")
        if hz == 220.:
            steady[c] = [d for d, q in zip(d201, K) if q == 0 and d <= .3][::6]

# P ---------------------------------------------------------------
for c in NAMES:
    for hz in (40., 220., 1000.):
        e = list(pool.map(lambda a: abs(cents(note(synth(c, a[0]).play(a[0], hz, 5., bright=a[1])[SR:], hz), hz)), [(d, b) for d in steady[c] for b in (0., 1.)]))
        check(max(e) <= 50, f"P  {c} at {hz:.0f} Hz: steady note off by at most {max(e):.1f} cents")


# C ---------------------------------------------------------------
def dial_jump(a):
    c, x, y, r, b = a
    hz = NOTES[r % 3]
    s = synth(c, PLACES[x], r)
    s.play(PLACES[x], hz, 1.5 + .0137 * r, bright=b)
    D = np.r_[np.full(2 * SR, PLACES[x]), np.full(3 * SR, PLACES[y])]
    return edge_peak(s.play(D, hz, bright=b), 2 * SR)


def pitch_jump(a):
    c, d, h0, h1, b = a
    s = synth(c, d)
    s.play(d, h0, 1.5, bright=b)
    H = np.r_[np.full(2 * SR, h0), np.full(3 * SR, h1)]
    return edge_peak(s.play(d, H, bright=b), 2 * SR)


def switch(a):
    x, y, d, hz, b = a
    s = synth(x, d)
    s.play(d, hz, 1.5, bright=b)
    J = 2 * SR
    C = np.r_[np.full(J, float(NAMES.index(x))), np.full(3 * SR, float(NAMES.index(y)))]
    o = s.play(d, hz, circuit=C, bright=b)
    e, p = edge_peak(o, J)
    base = np.array([rms(o[-2 * SR + i:-2 * SR + i + 2400]) for i in range(0, 2 * SR - 2400, 480)])
    L = np.array([rms(o[J + i:J + i + 2400]) for i in range(0, SR, 480)])
    far = np.flatnonzero((L < base.min() - 3) | (L > base.max() + 3))
    return e, p, (far[-1] + 1) * .01 if len(far) else 0.


for b in (0., 1.):
    for c in NAMES:
        q = np.array(list(pool.map(dial_jump, [(c, x, y, r, b) for x in PLACES for y in PLACES if x != y for r in range(6)])))
        check(q[:, 0].max() <= 1.5 and q[:, 1].max() <= 3, f"C  {c}, Bright {b:.0f}, {len(q)} dial jumps: edge {q[:, 0].max():.2f} times, extra level {q[:, 1].max():+.1f} dB")
        q = np.array(list(pool.map(pitch_jump, [(c, d, h0, h1, b) for d in PLACES.values() for h0, h1 in ((110., 220.), (440., 220.), (220., 329.63), (55., 880.), (880., 55.))])))
        check(q[:, 0].max() <= 1.5 and q[:, 1].max() <= 3, f"C  {c}, Bright {b:.0f}, {len(q)} pitch jumps: edge {q[:, 0].max():.2f} times, extra level {q[:, 1].max():+.1f} dB"
              f" (over: {(q[:, 0] > 1.5).sum()} edge, {(q[:, 1] > 3).sum()} level)")
    jobs = [(x, y, d, hz, b) for x in NAMES for y in NAMES if x != y for d in np.linspace(0, 1, 21) for hz in NOTES]
    q = np.array(list(pool.map(switch, jobs)))
    check(q[:, 0].max() <= 1.5 and q[:, 1].max() <= 3 and q[:, 2].max() <= .1,
          f"C  Bright {b:.0f}, {len(q)} switches: edge {q[:, 0].max():.2f} times, extra level {q[:, 1].max():+.1f} dB, level settled after {q[:, 2].max():.2f} s"
          f" (over: {(q[:, 0] > 1.5).sum()} edge, {(q[:, 1] > 3).sum()} level, {(q[:, 2] > .1).sum()} late)")

# L ---------------------------------------------------------------
for c in NAMES:
    for b in (0., 1.):
        for hz in NOTES:
            d101 = np.linspace(0, 1, 101)
            v = np.array(list(pool.map(lambda d: rms(synth(c, d).play(d, hz, 4., bright=b)[SR:]), d101)))
            check(np.ptp(v) <= 3, f"L  {c} at {hz:.0f} Hz, Bright {b:.0f}: {np.ptp(v):.1f} dB over the dial (quietest at {d101[v.argmin()]:.2f}, loudest at {d101[v.argmax()]:.2f})")

# B ---------------------------------------------------------------
for c in NAMES:
    spread, moved = [], []
    for d in PLACES.values():
        for hz in NOTES:
            R = [synth(c, d).play(d, hz, 4., bright=b)[SR:] for b in (0., .25, .5, .75, 1.)]
            spread.append(np.ptp([rms(o) for o in R]))
            if d == .15:
                moved.append(max(abs(cents(note(o, hz), note(R[0], hz))) for o in R))
    check(max(spread) <= 3 and max(moved) <= 5, f"B  {c}: loudness within {max(spread):.1f} dB over Bright, steady note moves {max(moved):.1f} cents")


# R ---------------------------------------------------------------
def corner(a):
    c, d, hz = a
    s = synth(c, d)
    o = s.play(d, hz, 300.)
    return s.restarts, np.isfinite(o).all(), np.abs(o).max()


def wander(c):
    rng = np.random.default_rng(1)
    n = 300 * SR
    D, H, B = np.zeros(n), np.zeros(n), np.zeros(n)
    i = 0
    while i < n:
        k = min(int(rng.uniform(.02, 2) * SR), n - i)
        x, y = rng.random(2)
        D[i:i + k] = np.linspace(x, y, k) if rng.random() < .5 else x
        H[i:i + k] = 40 * 25 ** rng.random()
        B[i:i + k] = rng.random()
        i += k
    s = synth(c, D[0])
    o = s.play(D, H, bright=B)
    return s.restarts, np.isfinite(o).all(), np.abs(o).max()


for c in NAMES:
    q = list(pool.map(corner, [(c, d, hz) for d in (0., 1.) for hz in (40., 1000.)])) + [wander(c)]
    check(sum(r[0] for r in q) == 0 and all(r[1] for r in q) and max(r[2] for r in q) <= m.CAP,
          f"R  {c}, 25 minutes at the corners and jumping: {sum(r[0] for r in q)} restarts, peak {max(r[2] for r in q):.2f}")
    normal = max(np.abs(synth(c, d).play(d, 220., 20.)[SR:]).max() for d in PLACES.values())
    back, peak, finite, n_restart = [], 0., True, 0
    for v in (np.nan, 1e6, np.inf, -1e6):
        for d in PLACES.values():
            for ax in range(3):
                if c == "duffing" and ax == 2 and np.isfinite(v):      # the drive phase wraps: a big one is not a fault
                    continue
                s = synth(c, d)
                before = s.play(d, 220., 2.)
                s.s[ax] = v
                o = s.play(d, 220., 1.)
                back.append(rms(o[4800:9600]) - rms(before[SR:]))
                peak = max(peak, np.abs(o).max())
                finite &= bool(np.isfinite(o).all())
                n_restart += s.restarts
    check(finite and max(np.abs(back)) <= 6 and peak <= 2 * normal,
          f"R  {c} after a bad number ({len(back)} pokes, {n_restart} restarts): level 0.1 s later {min(back):+.1f} to {max(back):+.1f} dB, highest peak {peak:.2f} (normal {normal:.2f})")
    s = synth(c, .42)
    D, H = np.full(SR, .42), np.full(SR, 220.)
    D[100:200], H[300:400], H[500:600] = np.nan, np.nan, np.inf
    o = s.play(D, H)
    check(s.restarts == 0 and np.isfinite(o).all(), f"R  {c}: a bad number on the dial or pitch is ignored ({s.restarts} restarts)")


# G, H ------------------------------------------------------------
def bands(o, win=4800):
    E = 30 * 2 ** (np.arange(56) / 6)
    ix = np.digitize(np.fft.rfftfreq(win, 1 / SR), E)
    W = np.hanning(win)
    out = [np.sqrt(np.bincount(ix, (np.abs(np.fft.rfft(o[i:i + win] * W[:, None], axis=0)) ** 2).sum(1), 57)[1:56]) for i in range(0, len(o) - win + 1, 960)]
    return np.mean(out, 0)


cosd = lambda a, b: 1 - a @ b / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-30)
yy, xx = np.mgrid[:128, :128] / 127.
bars = (np.sin(xx * 6 * np.pi) > 0).astype(float)
for c in NAMES:
    cells = []
    for name, d in PLACES.items():
        base = bands(synth(c, d).play(d, 220., 6.)[SR:])
        o, u = m.push_by_frame(synth(c, d), d, 220., 6., bars, 1.)
        flat = synth(c, d).play(d, 220., 6., push=u.mean())
        cells.append((name, cosd(bands(o[SR:]), base), cosd(bands(flat[SR:]), base)))
    check(all(a > b for _, a, b in cells), f"G  {c}, read once a frame (plan P-9), picture/steady push: " + ", ".join(f"{n} {a:.4f}/{b:.4f}" for n, a, b in cells))
    cells = []
    for name, d in PLACES.items():                                  # for comparison only: read every sample, as the clip Matt heard did
        base = bands(synth(c, d).play(d, 220., 6.)[SR:])
        o, fig = synth(c, d).play(d, 220., 6., pic=bars, amount=m.PUSH[NAMES.index(c)], both=True)
        mean = m.PUSH[NAMES.index(c)] * np.mean([m.under_pen(bars, s) for s in fig[::7]])
        flat = synth(c, d).play(d, 220., 6., push=mean)
        cells.append((name, cosd(bands(o[SR:]), base), cosd(bands(flat[SR:]), base)))
    print(f"     {c}, for comparison, read every sample: " + ", ".join(f"{n} {a:.4f}/{b:.4f}" for n, a, b in cells))
    worst = 0.
    for d in PLACES.values():
        for level_push in (1., 10.):
            o, _ = m.push_by_frame(synth(c, d), d, 220., 4., np.ones((128, 128)), level_push)
            worst = max(worst, np.abs(o).max()) if np.isfinite(o).all() else np.inf
    check(worst <= m.CAP, f"H  {c}: highest peak under a hard push {worst:.2f} (ceiling {m.CAP})")


# F ---------------------------------------------------------------
def draw(c, sound, fps, width=480, fade=1., hz=220.):
    f = m.Figure(c, width, 270, fade)
    spf = SR // fps
    last = []
    for i in range(len(sound) // spf):
        f.frame(sound[i * spf:(i + 1) * spf], hz)
        if i >= len(sound) // spf - fps:
            last.append(f.D.copy())
    return f, np.mean(last, 0)


for c in NAMES:
    s = synth(c, .15)
    out, sound = s.play(.15, 220., 6., level=.3, both=True)
    check(np.array_equal(out, np.clip(.3 * sound, -m.CAP, m.CAP)), f"F  {c}: the figure's samples are the outlets' own, before Level")
    f60, a = draw(c, sound, 60)
    f30, b = draw(c, sound, 30)
    total = b.sum() / a.sum()
    shape = .5 * np.abs(a / a.sum() - b / b.sum()).sum()
    check(abs(total - 1) <= .05 and shape <= .10, f"F  {c}: 30 against 60 fps, total light {total:.3f} times, shape differs by {shape:.3f}")
    _, sq = draw(c, sound, 60, width=270)
    mid = a[:, 105:375]
    check(np.abs(mid - sq).max() <= .01 * a.max(), f"F  {c}: 1:1 is the middle of 16:9 (worst pixel differs by {100 * np.abs(mid - sq).max() / a.max():.2f}% of the brightest)")
    left = []
    for f, fps in ((f60, 60), (f30, 30)):
        before = f.D.sum(2).sum()
        for _ in range(fps // 2):
            f.frame(np.zeros((0, 2)), 220., gap=1 / fps)
        left.append(f.D.sum() / before)
    check(abs(left[0] / left[1] - 1) <= .02, f"F  {c}: light left half a second after the sound stops {left[0]:.3f} at 60 fps, {left[1]:.3f} at 30")
    r = [draw(c, sound, 60, fade=x)[1].sum() / a.sum() for x in (.5, 2.)]
    check(all(abs(x - 1) <= .1 for x in r), f"F  {c}: Fade halved or doubled changes the steady light {r[0]:.3f}, {r[1]:.3f} times")
    px = f60
    px.D = a
    v = px.look()[..., 2]
    top = np.percentile(v[v > .02], 99.5)
    check(.2 <= top <= .95, f"F  {c}: a steady figure's bright pixels reach {top:.2f} of white (lit share of the frame {100 * (v > .02).mean():.1f}%)")

print(f"{len(failed)} failed" if failed else "all ok")
sys.exit(1 if failed else 0)
