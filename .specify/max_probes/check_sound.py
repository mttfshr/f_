"""Judges the recordings the two sound probes make. uv run --no-project --with numpy python3 .specify/max_probes/check_sound.py FOLDER   (scratch/probes for Matt's run)
Orbit limits (f_orbit spec): 90% of the power on the note's harmonics; frame-rate buzz 40 dB under the note. Attractor: note within 50 cents where steady, no step at a jump over 1.5 times the settled one, kinds as chosen, no clipping."""
import sys, os, wave
import numpy as np
D = sys.argv[1]; dB = lambda v: 20 * np.log10(np.maximum(v, 1e-12)); ok = lambda b: "ok  " if b else "MISS"

def load(f, mk):
    w = wave.open(f, "rb"); sr, nc, n, sw = w.getframerate(), w.getnchannels(), w.getnframes(), w.getsampwidth(); assert sw == 2, sw
    a = np.frombuffer(w.readframes(n), "<i2").reshape(-1, nc) / 32768.; m = np.round(a[:, mk] * 100).astype(int); print(f"{os.path.basename(f)}: {n / sr:.1f} s, {sr} Hz, sections {sorted(set(m[m > 0].tolist()))}"); return a, m, sr
def spec(x, sr): W = np.blackman(len(x)); return np.fft.rfftfreq(len(x), 1 / sr), np.abs(np.fft.rfft(x * W)) / W.sum() * 2
def tone(x, sr, hz, fps):
    """Share of power on the harmonics; the loudest frame-rate line against the whole note; the biggest step."""
    x = x - x.mean(); fr, A = spec(x, sr); P = A ** 2; k = np.round(fr / hz); on = (np.abs(fr - k * hz) < 3) & (k > 0); note = np.sqrt(P[on].sum() / 1.727); w = []        # 1.727 = noise bandwidth of the window
    for f in [fps * j for j in range(1, 40)] + [h * hz + s * fps * j for h in range(1, 60) for j in (1, 2, 3) for s in (-1, 1)]:
        if f > 15 and abs(f - round(f / hz) * hz) > 5: m = np.abs(fr - f) < 1.5; w.append(A[m].max())
    return P[on].sum() / P[fr > 15].sum(), dB(max(w)) - dB(note), dB(np.sqrt((x ** 2).mean())), np.abs(np.diff(x)).max()

def orbit():
    a, m, sr = load(f"{D}/orbit_rec.wav", 3); names = {1: "ks, Vsynth's reader", 2: "ks, crossfade", 3: "cgl, Vsynth's reader", 4: "cgl, crossfade", 7: "cgl, frozen", 8: "cgl, slow frames"}
    for s, nm in names.items():
        i = np.flatnonzero(m == s); i = i[(i > i[0] + sr) & (i < i[-1] - sr // 2)]; ch = 0 if s in (1, 3) else 1; p, b, r, d = tone(a[i, ch], sr, 98., 60.)
        print(f"  {nm:22} {ok(p >= .9 and b <= -40)} on the note {100 * p:.2f}%, frame buzz {b:.0f} dB, level {r:.0f} dB, biggest step {d:.3f}, peak {np.abs(a[i, ch]).max():.2f}" + ("" if ch == 0 else f", left/right likeness {np.corrcoef(a[i, 1], a[i, 2])[0, 1]:.2f}"))
def pitch(x, sr, hz):
    fr, A = spec(x[:4 * sr], sr); q = np.flatnonzero((fr > .7 * hz) & (fr < 1.45 * hz)); j = q[A[q].argmax()]; l = np.log(A[j - 1:j + 2] + 1e-30); return 1200 * np.log2((fr[j] + .5 * (l[0] - l[2]) / (l[0] - 2 * l[1] + l[2]) * fr[1]) / hz)
def share(x, sr, hz, div): fr, A = spec(x - x.mean(), sr); P = A ** 2; f = hz / div; k = np.round(fr / f); on = (np.abs(fr - k * f) < 3) & (k > 0); return P[on].sum() / P[fr > 15].sum()
def attractor():
    a, m, sr = load(f"{D}/attractor_rec.wav", 2); cut = lambda s: (lambda i: a[i[(i > i[0] + sr // 2) & (i < i[-1] - sr // 5)]][:, :2])(np.flatnonzero(m == s))
    for s, nm, hz, kind in ((2, "steady .15", 220., 1), (3, "doubled .42", 220., 2), (4, "rough .60", 220., 0), (5, "noise-like .90", 220., 0), (6, "55 Hz", 55., 1), (7, "880 Hz", 880., 1)):
        x = cut(s); c = pitch(x[:, 0], sr, hz); s1, s2 = share(x[:, 0], sr, hz, 1), share(x[:, 0], sr, hz, 2); good = (s1 > .999 and abs(c) < 50) if kind == 1 else (s2 > .99 and s2 - s1 > .001 and abs(c) < 50) if kind == 2 else s2 < .99
        print(f"  {nm:15} {ok(good)} {c:+.0f} cents, on the note {100 * s1:.2f}%, with the half note {100 * s2:.2f}%, level {dB(x[:, 0].std()):.1f} and {dB(x[:, 1].std()):.1f} dB, peak {np.abs(x).max():.2f}, DC {dB(abs(x.mean(0)).max()):.0f} dB")
    j = np.flatnonzero(m == 9); x = a[j][:, 0]; d2 = np.abs(np.diff(x, 2)); lv = {}; jump = []; near = int(.03 * sr); half = sr // 2
    for q in range(1, len(x) // half): jump.append(d2[max(0, q * half - near):q * half + near].max()); lv.setdefault(q % 4, []).append(d2[q * half + half // 3:q * half + half * 9 // 10].max())
    big = max(jump) / max(max(v) for v in lv.values()); print(f"  jumps           {ok(big <= 1.5)} sharpest corner near a jump is {big:.2f} times the sharpest settled one")
    q = np.flatnonzero(m == 1); print(f"  sweep           {ok(np.abs(a[q][:, :2]).max() < .9)} peak {np.abs(a[q][:, :2]).max():.2f}")
for n, f in (("orbit", orbit), ("attractor", attractor)):
    if os.path.exists(f"{D}/{n}_rec.wav"): f()
