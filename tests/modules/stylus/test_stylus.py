"""test_stylus.py -- tier-1 check of f_stylus (T006 to T009): package/javascript/f_stylus.js under Node with a Max v8 shim
and a fake clock, its waves played by stylus_mirror.py's player. Offline only: nothing here has run in Max.

The pictures are made here (drifting gratings), not by a solver. The arrival gaps are drawn to fit the percentiles
logged live in T004 (.specify/max_probes/orbit_result_2.txt); only those percentiles were logged, so the spread
between them is assumed. A strip shows the picture two frames old, as logged.

Run:  tests/run.sh -q tests/modules/stylus/test_stylus.py
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import stylus_mirror as M

node = shutil.which("node")
if node is None:
    print("SKIP: node not found; the f_stylus script check was not run")
    sys.exit(0)

SR, NOTE, FR, LATE = M.SR, 98.0, 1000 / 60, 2
H, W = 108, 192
failed = []


def check(ok, what):
    print(("ok   " if ok else "FAIL ") + what)
    if not ok: failed.append(what)


# ---- pictures ----
def gray(a):
    return np.dstack([a, a, a, np.ones_like(a)]).astype(np.float32)


def moving(seed, low, high, n=14):
    """A picture of n drifting gratings, low to high cycles per frame height; t in seconds -> (H, W, 4)."""
    rng = np.random.default_rng(seed)
    k = rng.uniform(low, high, n) * np.exp(2j * np.pi * rng.random(n))
    speed, start, amp = rng.uniform(-3, 3, n), rng.uniform(0, 2 * np.pi, n), rng.uniform(0.4, 1.0, n)
    x, y = np.meshgrid((np.arange(W) + 0.5) / H, (np.arange(H) + 0.5) / H)
    plane = 2 * np.pi * (x[..., None] * k.real + y[..., None] * k.imag) + start
    return lambda t: gray(0.5 + 0.42 * np.tanh(2.0 * (np.cos(plane + speed * t) @ amp) / np.sqrt((amp ** 2).sum())))


def flat(level):
    return lambda t: gray(np.full((H, W), level))


SMOOTH, FINE = moving(3, 1.0, 5.0), moving(4, 6.0, 20.0)
NOISE = gray(np.random.default_rng(5).random((H, W)))


# ---- arrivals ----
def gaps(kind, seconds, seed=1):
    """ms between strips. `steady`: median 17, 99% 39, longest 64. `slowed`: the probe's forced slow stretch, median 19
    with every sixtieth frame held to 125 (130 at most)."""
    rng = np.random.default_rng(seed)
    out, t = [], 0.0
    while t < seconds * 1000:
        if kind == "steady": g = np.interp(rng.random(), [0, 0.01, 0.5, 0.99, 1], [1, 4, 17, 39, 64])
        elif kind == "slowed": g = (130 if len(out) % 600 == 300 else 125) if len(out) % 60 == 30 else rng.uniform(15, 23)
        elif kind == "even": g = FR
        else: g = float(kind)
        out.append(float(g)); t += g
    return out


def arrivals(gs):
    return [float(t) for t in np.round(np.cumsum(gs))]          # Date.now counts whole milliseconds


# ---- script and player ----
def script(ops, strips):
    with tempfile.TemporaryDirectory() as d:
        a, b = os.path.join(d, "in.bin"), os.path.join(d, "out.bin")
        np.asarray(strips, np.float32).tofile(a)
        r = subprocess.run([node, os.path.join(HERE, "run_script.js"), a, b], input=json.dumps(dict(ops=ops)),
                           capture_output=True, text=True)
        assert r.returncode == 0, r.stderr
        d = json.loads(r.stdout)
        assert not d["posts"], d["posts"]
        d["data"] = np.fromfile(b, np.float32).reshape(len(d["writes"]), 2, d["total"])
    return d


def strips_for(picture, times, circle=lambda t: {}, flipped=False):
    """One strip for each arrival time (ms): the picture and circle as they were LATE frames before."""
    out, cache = [], {}
    for t in times:
        seen = max(t - LATE * FR, 0) / 1000
        p, c = picture(seen), circle(seen)
        out.append(M.strip(M.ring(p, **c), flipped))
    return out


def play(times, strips, seconds, player=None, notes=(), fade=None):
    """Runs the script, then the player with each wave written at its arrival time. notes: [(seconds, hz)].
    Returns (audio (n, 2), script result, number of writes into a slot the player could be reading)."""
    d = script([["refresh", 0]] + [["strip", t] for t in times], strips)
    assert d["size"] == [M.SLOTS * M.TOTAL, 2]
    p = player or M.Player(hz=NOTE, level=1.0)
    events = []
    fades = {e[0]: e[3] for e in d["log"] if e[1] == 0 and e[2] == "fade_ms"}
    for (ms, slot), data in zip(d["writes"], d["data"]):
        events.append((int(ms * SR / 1000), "write", (int(slot), data, fades[ms])))
    events += [(int(s * SR), "note", hz) for s, hz in notes]
    events.sort(key=lambda e: e[0])
    out, done, clashes, total = [], 0, 0, int(seconds * SR)
    for at, what, arg in events:
        if at >= total: break
        out.append(p.run(at - done)); done = at
        if what == "note": p.hz = arg; continue
        slot, data, ms = arg
        clashes += slot in p.reading()
        p.buffer[:, slot * M.TOTAL:(slot + 1) * M.TOTAL] = data
        p.slot, p.fade_ms = slot, ms if fade is None else fade
    out.append(p.run(total - done))
    return np.concatenate(out), d, clashes


# ---- measures (the same as ideas/solver_sound_spike.py) ----
def spectrum(x):
    w = np.blackman(len(x)) ** 2
    P = np.abs(np.fft.rfft(x * w, 1 << 19)) ** 2
    return np.arange(len(P)) * SR / (1 << 19), P


def lines(x, f0=NOTE):
    """(60 Hz multiples, harmonics +-60, 120, 180 Hz), both in dB under the note; share of power on the harmonics."""
    f = np.arange((1 << 19) // 2 + 1) * SR / (1 << 19)
    P = np.abs(np.fft.rfft(x * np.hanning(len(x)), 1 << 19)) ** 2
    d = np.abs(f - f0 * np.maximum(np.rint(f / f0), 1))
    note = P[d <= 3].sum()
    m60 = 60 * np.maximum(np.rint(f / 60), 1)
    direct = P[(np.abs(f - m60) <= 2) & (d > 4)].sum()
    taken = np.zeros(len(f), bool)
    for h in range(1, 201):
        for off in (-180, -120, -60, 60, 120, 180):
            c = h * f0 + off
            if 0 < c < f0 * 200:
                a, b = np.searchsorted(f, [c - 2, c + 2]); taken[a:b] = True
    side = P[taken & (d > 4)].sum()
    db = lambda v: 10 * np.log10(v / note + 1e-30)
    return db(direct), db(side), note / P.sum()


def off_harmonic(x, f0):
    """Everything away from the note's harmonics, in dB under the whole."""
    f, P = spectrum(x)
    d = np.abs(f - f0 * np.maximum(np.rint(f / f0), 1))
    return 10 * np.log10(P[d > 6].sum() / P.sum() + 1e-30)


def step(x):
    return float(np.abs(np.diff(x, axis=0)).max())


# ---- the two picture passes ----
wide = M.ring(gray(np.tile(np.linspace(0, 1, W), (H, 1))), radius=0.2, width=0.0)
tall = M.ring(gray(np.tile(np.linspace(0, 1, H)[:, None], (1, W))), radius=0.2, width=0.0)
rx, ry = np.ptp(wide[0, :, 0]) * (W - 1) / 2, np.ptp(tall[0, :, 0]) * (H - 1) / 2
check(abs(rx - ry) < 0.6 and abs(ry - 0.2 * H) < 0.6, f"ring: round on a wide frame, {rx:.1f} by {ry:.1f} pixels for a radius of {0.2 * H:.1f}")
edge = M.ring(gray(np.tile(np.linspace(0, 1, W), (H, 1))), cx=1.0, width=0.0)[0, :, 0]
check(edge.max() > 0.999 and np.mean(edge > 0.999) > 0.45, f"ring: off the edge the edge value is held ({100 * np.mean(edge > 0.999):.0f}% of the circle)")
both = M.ring(SMOOTH(0), width=0.0)
check(np.array_equal(both[0, :, 0], both[1, :, 0]) and not np.array_equal(*M.ring(SMOOTH(0), width=0.5)[:, :, 0]),
      "ring: the two rows are the same at Width 0 and differ at 0.5")
pic = SMOOTH(0)
shown = M.show(pic)
check(np.array_equal(M.show(pic, bypass=1), pic) and 100 < np.any(shown != pic, axis=2).sum() < 0.1 * H * W,
      "show: the picture with the circle on it; bypass is exact")

# ---- the script ----
ts = arrivals(gaps("even", 0.2))
st = strips_for(FINE, ts)
d = script([["refresh", 0]] + [["strip", t] for t in ts], st)
check(d["log"][0][1:] == [1, "sizeinsamps", M.SLOTS * M.TOTAL, 2] and d["total"] == M.TOTAL, "script: asks the buffer~ for its size")
want = np.array([[M.waves(s[0, :, 1]), M.waves(s[1, :, 1])] for s in st])
err = np.abs(d["data"] - want).max()
check(len(d["writes"]) == len(ts) and err < 1e-6, f"script: waves match numpy, worst difference {err:.1e} over {len(d['writes'])} strips")
tags = [(e[1], e[2]) for e in d["log"] if e[0] == ts[3]]
check(tags == [(0, "fade_ms"), (0, "slot")] and [int(s) for _, s in d["writes"][:4]] == [1, 2, 3, 4],
      "script: fade, then slot; slots in turn, starting clear of the silent one")
d2 = script([["refresh", 0]] + [["strip", t] for t in ts], strips_for(FINE, ts, flipped=True))
check(np.array_equal(d["data"], d2["data"]), "script: the same waves when the rows come back upside down")
d3 = script([["refresh", 0], ["bypass", 1, 1], ["strip", 10], ["bypass", 20, 0], ["resize", 30], ["strip", 40], ["strip", 57]], st[:2])
check(len(d3["writes"]) == 1 and d3["writes"][0][0] == 57, "script: nothing while bypassed; a lost buffer size is asked for again")
check(float(np.median(d["ms"])) < 20, f"script: {np.median(d['ms']):.2f} ms a strip under Node (with the shim writing to disk; not a measure of Max)")

# fade follows the gaps
def fade_at(g):
    ts = arrivals([g] * 60)                                    # sixty strips: long enough to settle
    d = script([["refresh", 0]] + [["strip", t] for t in ts], strips_for(flat(0.5), ts))
    return [e[3] for e in d["log"] if e[1:3] == [0, "fade_ms"]][-1]
got = [fade_at(g) for g in (2.0, 17.0, 33.0, 400.0)]
check(got[0] == 8 and abs(got[1] - 17) < 1 and abs(got[2] - 33) < 1 and got[3] > 99,
      "script: fade follows the gap, 8 to 100 ms: " + ", ".join(f"{g:.0f}" for g in got))

# no slot is written while it can be read: slow frames, then a burst of fast ones, and very fast ones
for name, g in (("slow then a burst", gaps(100.0, 1.5) + gaps(3.0, 0.5) + gaps("slowed", 1)), ("144 a second", gaps(7.0, 2)),
                ("500 a second", gaps(2.0, 1))):
    ts = arrivals(g)
    _, d, clashes = play(ts, strips_for(flat(0.5), ts), ts[-1] / 1000)
    check(clashes == 0 and len(d["writes"]) > 0.5 * min(len(ts), 100),
          f"slots, {name}: {clashes} writes into a slot being read, {len(d['writes'])} of {len(ts)} strips used")

# ---- story 1: hear the picture ----
SECS = 4.0
for pname, picture in (("broad picture", SMOOTH), ("fine picture", FINE)):
    for kind in ("steady", "slowed"):
        ts = arrivals(gaps(kind, SECS))
        x, d, clashes = play(ts, strips_for(picture, ts), SECS)
        x = x[SR // 4:]
        for ch, side in enumerate(("left", "right")):
            direct, sides, share = lines(x[:, ch])
            check(share >= 0.90 and direct <= -40 and sides <= -40,
                  f"{pname}, {kind} arrivals, {side}: {100 * share:.1f}% on the note (90), 60 Hz {direct:.0f} dB and beside the harmonics {sides:.0f} dB (-40)")
        check(clashes == 0 and np.abs(x).max() > 0.05, f"{pname}, {kind}: sounding, peak {np.abs(x).max():.2f}, no clashes")

# the tone moves with the picture, and crossfading is what keeps it clean
ts = arrivals(gaps("steady", SECS))
st = strips_for(SMOOTH, ts)
x = play(ts, st, SECS)[0]
amp = lambda a: np.abs(np.fft.rfft(x[int(a * SR):int((a + 0.5) * SR), 0] * np.hanning(SR // 2)))[:4000]
change = 1 - float(amp(1.0) @ amp(2.0) / np.linalg.norm(amp(1.0)) / np.linalg.norm(amp(2.0)))
check(change > 0.02, f"the tone changes over a second (distance {change:.3f})")
faded, hard = lines(x[SR // 4:, 0])[1], lines(play(ts, st, SECS, fade=1.0)[0][SR // 4:, 0])[1]
check(hard > faded + 6, f"control: with a 1 ms fade the buzz beside the harmonics rises from {faded:.0f} to {hard:.0f} dB")

# a frozen picture holds its tone; flat pictures are silent
ts = arrivals(gaps("steady", 3))
x = play(ts, strips_for(lambda t: SMOOTH(0), ts), 3)[0][SR // 2:]
a, b = x[:SR], x[SR:2 * SR]
# Loud enough to bend, the ceiling leaves a small constant offset (inaudible): measured apart from the tone.
offset, tone = x[:, 0].mean(), off_harmonic(x[:, 0] - x[:, 0].mean(), NOTE)
check(tone < -80 and abs(offset) < 0.05 and abs(np.abs(a).max() - np.abs(b).max()) < 1e-3 and step(x) <= 1.001 * step(a),
      f"frozen picture: one steady tone, {tone:.0f} dB off the harmonics, offset {offset:+.3f} of full scale")
for level in (0.0, 0.3, 1.0):
    x = play(ts, strips_for(flat(level), ts), 1)[0]
    check(np.abs(x).max() < 1e-6, f"flat picture at {level}: silent (peak {np.abs(x).max():.1e})")

# ---- story 2: play it ----
ts = arrivals(gaps("even", 1.0))
worst = 0.0
for pname, picture in (("broad", SMOOTH(0)), ("noise", NOISE)):
    st = strips_for(lambda t: picture, ts)
    for a_hz, b_hz in ((98, 196), (98, 1568), (1568, 98), (440, 466), (41, 2000), (2000, 40), (165, 175)):
        at = 0.5003
        x = play(ts, st, 1.0, player=M.Player(hz=a_hz, level=1.0), notes=[(at, b_hz)])[0]
        before, jump, after = x[int(0.2 * SR):int(0.5 * SR)], x[int(0.5 * SR):int(0.53 * SR)], x[int(0.6 * SR):]
        ratio = step(jump) / max(step(before), step(after))
        worst = max(worst, ratio)
        if ratio > 1.05: print(f"     {pname} {a_hz} to {b_hz} Hz: step {ratio:.2f} times the wave's own")
check(worst <= 1.05, f"note jumps: biggest step {worst:.2f} times the wave's own")

at, ts = 0.5, arrivals(gaps("even", 1.0))
for name, c0, c1 in (("radius 0.1 to 0.35", dict(radius=0.1), dict(radius=0.35)), ("radius 0.45 to 0.05", dict(radius=0.45), dict(radius=0.05)),
                     ("center across the frame", dict(cx=0.2, cy=0.3), dict(cx=0.8, cy=0.7)), ("width 0 to 1", dict(width=0.0), dict(width=1.0))):
    for pname, picture in (("broad", SMOOTH(0)), ("noise", NOISE)):
        x = play(ts, strips_for(lambda t: picture, ts, lambda t: c0 if t < at else c1), 1.0)[0]
        before, jump, after = x[int(0.2 * SR):int(0.5 * SR)], x[int(0.5 * SR):int(0.65 * SR)], x[int(0.7 * SR):]
        ratio = step(jump) / max(step(before), step(after))
        check(ratio <= 1.05, f"{name}, {pname}: step {ratio:.2f} times the wave's own")


def half(t):
    a = np.zeros((H, W)); a[:, W // 2:] = 1.0
    return gray(a if t >= 0.5 else a * 0)


for level in (1.0, 10.0):
    x = play(ts, strips_for(half, ts), 1.0, player=M.Player(level=level))[0]
    check(0.3 < np.abs(x).max() <= 0.9, f"black, then a hard half-white edge, at level {level:g}: peak {np.abs(x).max():.2f} (ceiling 0.9)")

# the soft ceiling is straight to half scale and has no corner
xs = np.linspace(-3, 3, 6001)
ys = np.array([M.ceiling(v) for v in xs])
check(np.array_equal(ys[np.abs(xs) <= 0.5], xs[np.abs(xs) <= 0.5]) and np.abs(ys).max() <= 0.9 and np.diff(np.diff(ys)).min() > -1e-3,
      f"ceiling: straight to 0.5, {np.abs(ys).max():.3f} at most")

# bypass fades to silence
p = M.Player(level=1.0)
st = strips_for(lambda t: SMOOTH(0), ts)
x = play(ts, st, 0.5, player=p)[0]
p.bypass = 1
y = p.run(SR // 2)
check(np.abs(y[SR // 4:]).max() < 1e-6 and step(np.concatenate([x[-SR // 10:], y])) <= 1.05 * step(x[-SR // 10:]),
      "bypass fades to silence with no step")

# no aliasing from 40 to 2000 Hz: one wave held, everything off the harmonics 60 dB down.
# THE LIMIT IS CHECKED BELOW HALF SCALE ONLY, where the ceiling is straight. Where it bends it makes harmonics of its
# own that fold back, and 60 dB is missed: the line after the checks reports by how much. Accepted by Matt, 2026-12-27.
NOTES = (40, 41, 43, 55, 82.4, 98, 165, 175, 247, 440, 698, 987, 1318.5, 1568, 2000)
hard_edge = gray((np.arange(W)[None, :].repeat(H, 0) > W * 0.55).astype(float))
for pname, picture in (("broad", SMOOTH(0)), ("fine", FINE(0)), ("noise", NOISE), ("hard edge", hard_edge)):
    d = script([["refresh", 0], ["strip", 17]], [M.strip(M.ring(picture))])
    res = []
    for hz in NOTES:
        p = M.Player(hz=hz, level=0.25)
        p.buffer[:, :M.TOTAL] = d["data"][0]
        x = p.run(SR)[:, 0]
        assert np.abs(x).max() < 0.5, "the ceiling would distort this measure"
        res.append((off_harmonic(x, hz), hz))
    worst, at_hz = max(res)
    check(worst <= -60, f"aliasing, {pname} picture, 40 to 2000 Hz: worst {worst:.0f} dB at {at_hz:g} Hz (-60)")

# ---- the codeboxes' own text against the mirror ----
from gen_numpy import run_gen
from play_codebox import Codebox

SRC = os.path.join(HERE, "../../../src/f_stylus/")
code = {n: open(SRC + f"codebox_{n}.gen").read() for n in ("ring", "show")}
pic = np.random.default_rng(9).random((H, W, 4)).astype(np.float32)
for c in (dict(), dict(center_x=0.9, center_y=0.2, radius=0.45, stereo_width=1.0)):
    got = run_gen(code["ring"], M.PTS, 2, pic, aspect=W / H, **c)[0]
    kw = {dict(center_x="cx", center_y="cy", stereo_width="width").get(k, k): v for k, v in c.items()}
    want = M.ring(pic, **kw)
    err = np.abs(got[..., [0, 2]] - want[..., [0, 2]]).max()
    check(err < 1e-4 and np.all(got[..., 3] == 1), f"codebox_ring against the mirror {kw or 'at the defaults'}: worst {err:.1e}")
    for gate in (0, 1):
        got = run_gen(code["show"], W, H, pic, bypass_gate=gate, **c)[0]
        want = M.show(pic, bypass=gate, **kw)
        off = np.mean(np.abs(got - want).max(axis=2) > 1e-4)
        check(off < 0.002 and (not gate or off == 0), f"codebox_show against the mirror, bypass {gate}: {100 * off:.2f}% of pixels differ")

# the player: waves arriving, slot changes, note jumps both ways, glide, level, bypass
waves = np.zeros((2, M.SLOTS * M.TOTAL), np.float32)
for s, p in enumerate((SMOOTH(0), FINE(0), NOISE), start=1):
    d = script([["refresh", 0], ["strip", 17]], [M.strip(M.ring(p))])
    waves[:, s * M.TOTAL:(s + 1) * M.TOTAL] = d["data"][0]
p = M.Player(level=0.8)
p.buffer[:] = waves
p.va = p.vb = 0                                               # the codebox starts there, and silent
p.gain = p.gate = 0.0
box = Codebox(SRC + "codebox_play.gen", waves)
box.set(level=0.8)
steps = [dict(slot=1), dict(hz=1568.0), dict(slot=2, fade_ms=40.0), dict(slot=3), dict(hz=41.0),
         dict(glide=20.0, hz=880.0), dict(level=3.0), dict(bypass=1)]
worst, peak = 0.0, 0.0
for change in [dict()] + steps:
    for k, v in change.items():
        setattr(p, k, v)
        box.set(**{dict(bypass="bypass_gate").get(k, k): v})
    a, b = box.run(1500), p.run(1500)
    worst, peak = max(worst, np.abs(a - b).max()), max(peak, np.abs(a).max())
check(worst < 1e-9 and peak > 0.3, f"codebox_play against the mirror over {len(steps)} changes: worst {worst:.1e}, peak {peak:.2f}")

res = []
d = script([["refresh", 0], ["strip", 17]], [M.strip(M.ring(FINE(0)))])
for hz in NOTES:
    p = M.Player(hz=hz, level=1.0)
    p.buffer[:, :M.TOTAL] = d["data"][0]
    x = p.run(SR)[:, 0]
    res.append((off_harmonic(x - x.mean(), hz), hz))
print(f"note aliasing with the ceiling bending (fine picture, level 1), over 60 dB, accepted: worst {max(res)[0]:.0f} dB at {max(res)[1]:g} Hz")

print(f"{len(failed)} failed" if failed else "all passed")
sys.exit(1 if failed else 0)
