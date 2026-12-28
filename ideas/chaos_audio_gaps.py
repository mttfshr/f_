"""f_attractor, three gaps before the build: a Bright dial, level jumps, switching circuits. 2026-12-23, Claude, offline NumPy. Nothing in Max. Builds on ideas/chaos_audio_spike.py (.specify/stable/f_attractor T001 to T003).

BRIGHT, three ways, all run on the finished left and right signals (b = the dial):
  lowpass  two one-poles in a row; cutoff from the note itself (b 0) up to 20 kHz (b 1, which is the sound in the first clip). Level made up by the filter's own loss at the note.
  tilt     one split at 3 times the note; the lows and highs turned against each other by up to 14 dB; b .5 is the first clip's sound. Same make-up.
  blend    each channel moves between two of the circuit's voltages, darker to brighter. Third voltage: chua z, duffing the force v', lorenz y. Which is darker is measured.
LEVEL JUMPS, two fixes, run on the output and the dial's own movement:
  dip      while the dial is away from its own slow copy (60 ms), the gain drops, up to 9 dB, eased over 2 ms.
  limiter  the output is held 2 ms; its gain falls ahead of any peak over 1.15 times the settled peak for that dial place (a table), and recovers in 60 ms.
SWITCH: old circuit fades out over 5 ms, the new one starts and fades in over 10 ms. Start: the fixed start point, or a settled state from a table over the dial.

LIMITS, written before the first run:
  B1 power above 2 kHz as a share of all power moves by at least 12 dB over the dial, for every circuit, dial place and note (110, 220, 440 Hz).  B2 loudness (RMS of both channels) within 3 dB over the dial, same cases.
  B3 the note at the tone place moves by at most 5 cents.  Reported: how far the figure moves from the unfiltered one (0 to 1; .30 was the limit for two figures to count as different).
  J1 the 72 dial jumps of L6: peak within 100 ms at most 3 dB over the louder settled peak; J2 biggest second difference at most 1.5 times the settled one. Duffing and Lorenz must pass; Chua must not get worse than its limit.
  S1, S2 the same two numbers over all 6 switches x 4 dial places x 3 notes x 2 starts (144).  S3 level within 3 dB of settled by .1 s after the switch.
CHANGED AFTER THE FIRST RUN (limits untouched): run 1 showed almost nothing above 2 kHz to turn up or down (60 to 150 dB under the whole at 110 and 220 Hz; Duffing below what the measure can see), so B1 can pass on a change nobody hears.
  Added a fourth way, `fold`: sin(g x), which makes new overtones; none at b 0, up to 2.6 radians on a steady tone at b 1, level made up from the formula for a sine. Added a report (no limit): power above 4 times the note, dark end to bright end.
  B2 had missed: the low-pass now starts at 1.5 times the note, not 1, and the tilt turns by up to 11 dB, not 14.
Run from the repo root: PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/chaos_audio_gaps.py [bright jumps switch clip]
"""
import sys
sys.path.insert(0, "ideas")
from chaos_audio_spike import *

ok = lambda b: "ok  " if b else "MISS"
NOTES = (110., 220., 440.)


@njit
def pole(x, a):
    y = np.empty_like(x); s = x[0]
    for i in range(len(x)): s += a[i] * (x[i] - s); y[i] = s
    return y
coef = lambda fc, n: np.broadcast_to(1 - np.exp(-TWOPI * np.minimum(fc, 20000.) / SR), n).copy()
def gain1(fc, f): a = 1 - np.exp(-TWOPI * np.minimum(fc, 20000.) / SR); return a / np.abs(1 - (1 - a) * np.exp(-1j * TWOPI * f / SR)), a / (1 - (1 - a) * np.exp(-1j * TWOPI * f / SR))


def third(name, o_in, d, hz, secs, seed=0):
    """The circuit's third voltage beside the usual two, at the same RMS."""
    k = NAMES.index(name); s = fresh(name, seed); T = tables(name); n = int(secs * SR); D = np.full(n, float(d)); H = np.full(n, float(hz)); o, v = volts(k, T, D, H, s); v = v - pole(v, coef(8., n)); return o, v * RMS / v[SR:].std()

@njit
def volts(k, T, D, H, s):
    n = len(D); out = np.zeros((n, 2)); v3 = np.zeros(n); one = np.zeros(1); h1 = np.zeros(1); pic = np.zeros((2, 2))
    for i in range(n):
        one[0] = D[i]; h1[0] = H[i]; out[i] = run(k, T, one, h1, s, pic, 0., False)[0]
        v3[i] = s[2] if k == 0 else s[1] if k == 2 else -.3 * s[1] + s[0] - s[0] ** 3 + s[16] * np.cos(s[2])
    return out, v3


def bright(way, o, b, hz, v3=None, name=None):
    b, hz = np.broadcast_to(b, len(o)), np.broadcast_to(hz, len(o))
    if way == "lowpass":
        fc = 1.5 * hz * (20000 / (1.5 * hz)) ** b; a = coef(fc, len(o)); g = 1 / gain1(fc, hz)[0] ** 2; return np.stack([pole(pole(o[:, c].copy(), a), a) for c in (0, 1)], 1) * g[:, None]
    if way == "tilt":
        a = coef(3 * hz, len(o)); t = 10 ** ((b - .5) * 22 / 20); h = gain1(3 * hz, hz)[1]; g = 1 / np.abs(h / t + (1 - h) * t); lo = np.stack([pole(o[:, c].copy(), a) for c in (0, 1)], 1); return (lo / t[:, None] + (o - lo) * t[:, None]) * g[:, None]
    if way == "fold":
        from scipy.special import j0
        A = .2 * (2.6 / .2) ** b; g = A / (RMS * np.sqrt(2)); return np.sin(o * g[:, None]) * (RMS / np.sqrt((1 - j0(2 * A)) / 2))[:, None]
    dk, br = BLEND[name]; V = np.column_stack([o, v3]); w = np.sqrt(np.stack([1 - b, b], 1)); return np.stack([V[:, dk[c]] * w[:, 0] + V[:, br[c]] * w[:, 1] for c in (0, 1)], 1)
BLEND = {}


def share(o, f=2000):
    P = 0
    for c in (0, 1): fr, q = spec(o[:, c]); P = P + q
    return 10 * np.log10(P[fr > f].sum() / P.sum() + 1e-15)
rmsdB = lambda o: dB(np.sqrt((o ** 2).sum(1).mean()))


def bright_test():
    for name in NAMES:
        S = {}
        for d in PLACES.values():
            for hz in NOTES: o, v = third(name, None, d, hz, 4); S[d, hz] = o[SR:], v[SR:]
        sh = [np.mean([10 * np.log10((lambda q: q[1][q[0] > 2000].sum() / q[1].sum())(spec(np.column_stack(S[k])[:, c])) + 1e-15) for k in S]) for c in (0, 1, 2)]; r = np.argsort(sh); BLEND[name] = ((r[0], r[1]), (r[2], r[2])); print(f"== {name}: share above 2 kHz of its three voltages {', '.join(f'{v:.0f}' for v in sh)} dB; blend goes from {BLEND[name][0]} to {BLEND[name][1]}")
        for way in ("lowpass", "tilt", "blend", "fold"):
            mv, ld, ct, fg, up = [], [], [], [], []
            for (d, hz), (o, v) in S.items():
                R = [bright(way, o, b, hz, v, name)[4800:] for b in (0., .25, .5, .75, 1.)]; q = [share(x) for x in R]; L = [rmsdB(x) for x in R]; mv.append(q[-1] - q[0]); up.append([share(R[j], 4.5 * hz) for j in (0, 4)]); ld.append(np.ptp(L))
                if d == .15: ct.append(max(abs(cents(note(x, hz), note(o[4800:], hz))) for x in R))
                if hz == 220.: base = density(o[4800:])[60:].mean(0); fg.append([tv(density(R[j])[60:].mean(0), base) for j in (0, 4)])
            fg = np.array(fg); print(f"  {way:8} B1 {ok(min(mv) >= 12)} moves {min(mv):.0f} to {max(mv):.0f} dB  B2 {ok(max(ld) <= 3)} loudness within {max(ld):.1f} dB (median {np.median(ld):.1f})  B3 {ok(max(ct) <= 5)} {max(ct):.1f} cents;  figure moves by up to {fg[:, 0].max():.2f} at the dark end, {fg[:, 1].max():.2f} at the bright end;  above 4 times the note, median {np.median(up, 0)[0]:.0f} to {np.median(up, 0)[1]:.0f} dB", flush=True)


@njit
def dip(o, D, depth, full, tau):
    n = len(o); out = np.empty_like(o); a = 1 - np.exp(-1 / (tau * SR)); g = 1 - np.exp(-1 / (.002 * SR)); s = D[0]; e1 = e2 = 0.
    for i in range(n): s += a * (D[i] - s); t = min(abs(D[i] - s) / full, 1.); e1 += g * (t - e1); e2 += g * (e1 - e2); out[i] = o[i] * 10 ** (-depth * e2 / 20)
    return out

@njit
def limiter(o, C, rel):
    """C the ceiling per sample. Look-ahead 96 samples: the lowest gain needed over the next 2 ms, averaged over 2 ms, so it arrives in time without a corner."""
    n = len(o); A = 96; need = np.ones(n); r = 1 - np.exp(-1 / (rel * SR)); out = np.zeros_like(o); hold = np.ones(n); s = 1.
    for i in range(n): p = max(abs(o[i, 0]), abs(o[i, 1])); need[i] = min(1., C[i] / (p + 1e-12))
    for i in range(n): m = need[max(0, i - A + 1):i + 1].min(); s = m if m < s else s + r * (m - s); hold[i] = s
    c = 0.; buf = np.ones(A); c = float(A)
    for i in range(n):
        c += hold[i] - buf[i % A]; buf[i % A] = hold[i]
        if i >= A - 1: out[i] = o[i - A + 1] * c / A
    return out

_P = {}
def peaks_(name):
    """Settled peak over the dial, the worst of three notes, smoothed upward: a fixed table."""
    if name not in _P: g = np.linspace(0, 1, 101); v = np.array([max(np.abs(play(name, d, hz, 2.5)[0][SR // 2:]).max() for hz in NOTES) for d in g]); _P[name] = g, np.array([v[max(0, i - 2):i + 3].max() for i in range(101)])
    return _P[name]
def ceiling(name, D): v = 1.15 * np.interp(D, *peaks_(name)); a = coef(1 / (TWOPI * .004), len(D)); return pole(pole(v, a), a)
def fix(way, o, name, D): return o if way == "none" else dip(o, D, 9., .25, .06) if way == "dip" else limiter(o, ceiling(name, D), .06) if way == "limiter" else limiter(dip(o, D, 6., .25, .06), ceiling(name, D), .06)


def edge_peak(o, J, back=2):
    dd = np.abs(np.diff(o, 2, axis=0)).max(1); return dd[J - back:J + 1440].max() / max(dd[SR:J - 300].max(), dd[J + SR:].max()), dB(np.abs(o[J:J + 4800]).max() / max(np.abs(o[SR:J]).max(), np.abs(o[J + SR:]).max()))


def jumps():
    for name in NAMES:
        runs = []
        for a in PLACES:
            for b in PLACES:
                for r in range(6 if a != b else 0): hz = NOTES[r % 3]; s = fresh(name, r); play(name, PLACES[a], hz, 1.5 + .0137 * r, s); D = np.r_[np.full(2 * SR, PLACES[a]), np.full(3 * SR, PLACES[b])]; runs.append((play(name, D, hz, None, s)[0], D))
        for way in ("none", "dip", "limiter", "both"):
            q = np.array([edge_peak(fix(way, o, name, D), 2 * SR) for o, D in runs]); st = [rmsdB(fix(way, o, name, D)[SR:2 * SR]) - rmsdB(o[SR:2 * SR]) for o, D in runs[::6]]
            print(f"{name:8} {way:8} J1 {ok(q[:, 1].max() <= 3)} peak {q[:, 1].max():+.1f} dB (over 3 in {(q[:, 1] > 3).sum()} of 72)  J2 {ok(q[:, 0].max() <= 1.5)} edge {q[:, 0].max():.2f} times (median {np.median(q[:, 0]):.2f});  settled level changes by {min(st):+.2f} to {max(st):+.2f} dB", flush=True)


_S = {}
def settled(name, d, hz):
    """A state on the settled path: voltages, DC and smoothed dial, as a table over the dial would hold."""
    i = round(d * 40)
    if (name, i) not in _S: s = fresh(name); play(name, i / 40, 220., 2.); play(name, i / 40, 220., 2., s); _S[name, i] = s.copy()
    s = _S[name, i].copy(); s[6] = 0; s[3] = -1; return s


def switch(a, b, d, hz, start, r=0, pre=2., post=3.):
    n = int(.005 * SR); J = int(pre * SR); s = fresh(a, r); play(a, d, hz, 1.5 + .0137 * r, s); o1 = play(a, d, hz, pre + .005, s)[0]; o1[J:] *= np.cos(np.linspace(0, np.pi / 2, n))[:, None] ** 2
    s2 = settled(b, d, hz) if start == "settled" else fresh(b, r); s2[6] = 1.; o2 = play(b, d, hz, post - .005, s2)[0]; m = int(.01 * SR); o2[:m] *= np.sin(np.linspace(0, np.pi / 2, m))[:, None] ** 2; return np.concatenate([o1, o2]), J


def switch_test():
    for start in ("fixed", "settled"):
        for way in ("none", "limiter"):
            Q, lab = [], []
            for a in NAMES:
                for b in NAMES:
                    for d in PLACES.values() if a != b else ():
                        for r in range(6):
                            hz = NOTES[r % 3]; o, J = switch(a, b, d, hz, start, r)
                            if way == "limiter": C = np.r_[np.full(J, 1.15 * np.interp(d, *peaks_(a))), np.full(len(o) - J, 1.15 * np.interp(d, *peaks_(b)))]; o = limiter(o, C, .06)
                            e, p = edge_peak(o, J); L = np.array([rmsdB(o[J + i:J + i + 2400]) for i in range(0, 2 * SR, 480)]); base = np.array([rmsdB(o[-2 * SR + i:-2 * SR + i + 2400]) for i in range(0, 2 * SR - 2400, 480)]); far = np.flatnonzero((L < base.min() - 3) | (L > base.max() + 3)); Q.append((e, p, (far[-1] + 1) * .01 if len(far) else 0.)); lab.append(f"{a} to {b}")
            Q, lab = np.array(Q), np.array(lab); who = lambda m: ", ".join(f"{l} {m[lab == l].sum()}" for l in dict.fromkeys(lab) if m[lab == l].any()) or "none"
            print(f"start {start:7} {way:8} S1 {ok(Q[:, 1].max() <= 3)} peak {Q[:, 1].max():+.1f} dB (over 3: {who(Q[:, 1] > 3)})  S2 {ok(Q[:, 0].max() <= 1.5)} edge {Q[:, 0].max():.2f} (over: {who(Q[:, 0] > 1.5)})  S3 {ok(Q[:, 2].max() <= .1)} level settled after {Q[:, 2].max():.2f} s at worst (late: {who(Q[:, 2] > .1)})", flush=True)


def clip2():
    """T004: Bright three ways on each circuit, then circuits switched under a held note. The figure is drawn from the finished sound."""
    from PIL import Image, ImageDraw, ImageFont
    O = "scratch/experiments/look"; S = []; n = lambda t: int(t * SR); hz = 220.
    b = np.interp(np.arange(n(5)) / SR, [0, .5, 2.5, 4.5, 5], [0, 0, 1, 0, 0])
    for i, (way, cap) in enumerate((("lowpass", "1. Bright as a low-pass filter (full = the sound you heard before)"), ("tilt", "2. Bright as a tilt (half = the sound you heard before)"), ("fold", "3. Bright as a fold, which adds overtones (none = the sound you heard before)"))):
        for k in NAMES: s = fresh(k); play(k, .42, hz, 2., s); S.append((f"{cap}", k, bright(way, play(k, .42, hz, 5., s)[0], b, hz), b, k))
    seq = [("chua", .15), ("lorenz", .15), ("duffing", .15), ("chua", .42), ("lorenz", .42), ("duffing", .6), ("lorenz", .6), ("chua", .9), ("duffing", .9), ("lorenz", .9)]; out = []
    for i, (k, d) in enumerate(seq):
        s = settled(k, d, hz); s[6] = 1.; o = play(k, d, hz, 2.005, s)[0]; o = limiter(o, np.full(len(o), 1.15 * np.interp(d, *peaks_(k))), .06); m, f_ = n(.01), n(.005); o[:m] *= np.sin(np.linspace(0, np.pi / 2, m))[:, None] ** 2; o[n(2.):] = 0; o[n(2.) - f_:n(2.)] *= np.cos(np.linspace(0, np.pi / 2, f_))[:, None] ** 2; S.append(("4. Switching circuits under a held note, limiter on", f"{k}, dial {d:.2f}", o[:n(2.)], None, k))
    g = 10 ** (-7 / 20) / max(np.abs(o).max() for _, _, o, _, _ in S); fade = np.sin(np.linspace(0, np.pi / 2, n(.03))) ** 2; A = []
    for cap, _, o, b_, _ in S:
        o = o * g
        if b_ is not None: o[:len(fade)] *= fade[:, None]; o[-len(fade):] *= fade[::-1, None]
        A.append(o)
    T = np.concatenate(A); w = wave.open(f"{O}/_ag.wav", "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((T * 32767).astype("<i2").tobytes()); w.close()
    ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "1280x720", "-r", "60", "-i", "-", "-i", f"{O}/_ag.wav", "-pix_fmt", "yuv420p", "-crf", "17", "-preset", "fast", "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", f"{O}/attractor_gaps.mp4"], stdin=subprocess.PIPE)
    big, small = ImageFont.load_default(26), ImageFont.load_default(20); scr = Screen(scale=700)
    for (cap, sub, o, b_, k) in S:
        if b_ is not None: scr = Screen(scale=600 if k == "lorenz" else 780)
        for i in range(len(o) // SPF):
            F = scr.frame(o[i * SPF:(i + 1) * SPF], hz); im = Image.fromarray((F * 255).astype(np.uint8)); d = ImageDraw.Draw(im); d.text((16, 12), cap, fill=(255,) * 3, font=big); d.text((16, 48), sub.capitalize() + (f"    Bright {b_[i * SPF]:.2f}" if b_ is not None else ""), fill=(190,) * 3, font=small)
            if b_ is not None: d.rectangle([16, 80, 16 + 300 * b_[i * SPF], 88], fill=(200,) * 3); d.rectangle([16, 80, 316, 88], outline=(90,) * 3)
            ff.stdin.write(im.tobytes())
    ff.stdin.close(); ff.wait(); os.remove(f"{O}/_ag.wav"); e = np.abs(np.diff(T, axis=0)).max(1); J = np.cumsum([len(o) for o in A])[:-1]; print(f"clip {len(T) / SR:.0f} s, peak {dB(np.abs(T).max()):.1f} dBFS, section loudness {[round(float(rmsdB(o)), 1) for o in A]}, biggest step at joins {max(e[j - 50:j + 50].max() for j in J):.4f}, anywhere {e.max():.4f}")


if __name__ == "__main__":
    for a in sys.argv[1:] or ["bright", "jumps", "switch"]: {"bright": bright_test, "jumps": jumps, "switch": switch_test, "clip": lambda: clip2()}[a]()
