"""Chaotic circuit at audio rate, heard and seen at once (ideas/chaotic_circuits.md, ideas/strange_attractor_density.md). 2026-12-22, Claude, offline NumPy. Nothing in Max.

EQUATIONS (t = the circuit's own time; the dial moves one number in each)
  chua     x' = A (y - x - f(x)),  y' = x - y + z,  z' = -(B y + C z),  f(x) = b x + (a - b)/2 (|x+1| - |x-1|);  B 14.79032, C .01607, a -1.13841, b -.72245. Dial: A.
  duffing  x' = v,  v' = -.3 v + x - x^3 + G cos(p),  p' = 1.2. Dial: G. The drive phase p is the note.
  lorenz   x' = 10 (y - x),  y' = x (R - z) - y,  z' = x y - 8/3 z. Dial: R, run downwards (large R is the steady tone).
METHOD. 48 kHz. Fixed-step classic RK4, 4 steps per sample; the output sample is the mean of the 4 (a cheap low-pass). Pitch sets the step: h = hz / (rate * 48000 * 4), rate = cycles per
  unit of circuit time, read from a fixed table over the dial. A second fixed table over the dial sets the gain. A DC blocker sits at 8 Hz.
  Left and right are two of the circuit's voltages; the picture is drawn from those same output samples. If a voltage is not finite or passes 8 times its normal reach, the circuit restarts
  from a fixed start point and the output fades in over 10 ms.

LIMITS, written before the first run (chaos_audio, 2026-12-22). Four dial places stand for the kinds: tone, doubled, rough, noise-like (their dial values are chosen after the scan).
  L1 bounded: 5 minutes at each corner (dial 0 and 1, pitch 40 and 1000 Hz), and 5 minutes of random dial and pitch jumps and sweeps: finite, never restarted. Poked with NaN and with 1e6
     it is back to normal loudness (within 6 dB) in 0.1 s and the output never passes twice its normal peak.
  L2 dial cover: of 201 dial places, steady (period 1), period 2 or 4, and chaotic (largest Lyapunov exponent above .02 per cycle) each hold at least 10% of the travel.
  L3 same kind at every pitch: 40, 220 and 1000 Hz agree on the kind (steady, doubled, chaotic, other) at 90% of the dial places or more.
  L4 pitch: in the steady part the note is within 50 cents of the one asked, at 40, 220 and 1000 Hz. Drift elsewhere is reported, not limited.
  L5 loudness over the dial (RMS of both channels): at most 12 dB from quietest to loudest with the gain table; the figure without it is reported.
  L6 no clicks: over dial jumps between the four places, the biggest second difference within 30 ms of the jump is at most 1.5 times the biggest in the settled sound on either side, and the
     peak within 100 ms at most 3 dB over the louder settled peak.
  L7 figures differ: density pictures (48 x 48, summing to 1) of any two of the four places are at least .30 apart (half the summed difference, 0 to 1) and at least 2 times each one's own wandering.
  L8 a dial move is heard and seen within 0.5 s: 95% of jumps between the four places are nearer the new settled sound (100 ms spectrum) and the new settled picture than the old, and stay so.
  L9 aliasing at 1000 Hz: steady part, everything off the note's harmonics at least 50 dB down; chaotic part, power that folds over at least 50 dB down.
  L10 clip: peak at most -6 dBFS, DC under -50 dBFS in each section, section loudness within 6 dB, no step at a join bigger than the biggest elsewhere.

CHOSEN AFTER THE SCAN, before any limit was run: the dial is reshaped by straight pieces (MAPS), so each kind gets room; two pieces do not meet, on purpose, to skip a gap or a periodic window.
  Places: tone .15, doubled .42, rough .60, noise-like .90. Picture: 60 fps, the density fades with a .35 s time constant.
PICTURE IN THE LOOP (optional, no limit): brightness under the pen in the last finished frame pushes the circuit (added to x', v' or y'). Compared with a steady push of the same average size.

CHANGED AFTER THE FIRST RUN (limits untouched): (1) run 1 clicked on dial jumps, because the smoothed dial crossed the steps in the gain table; now the dial goes to the table unsmoothed and the
  circuit's number, the rate and both gains are each smoothed (two one-poles of 4 ms). (2) L1's normal peak skips the start-up second, kicks inside the bound are reported apart from NaN and 1e6,
  and a start fades in. (3) picture pushes cut (chua .5 to .15, duffing .15 to .05, lorenz 1500 to 150), since a steady push that size already changed the circuit wholesale.
  (4) First clip, at 110 Hz: most of the noise-like power lay under 60 Hz, so the clip now uses 220 Hz, and `numbers` also prints an ear-weighted loudness and the share under half the note (no limit).

Run from the repo root: PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/chaos_audio_spike.py [numbers] [clip]

SOURCES are listed near the end of the file.
"""
import sys, os, subprocess, wave
import numpy as np
from numba import njit, prange

SR = 48000; N = 4; FPS = 60; SPF = 800; TAU = .35; NAMES = ("chua", "duffing", "lorenz"); PLACES = {"tone": .15, "doubled": .42, "rough": .60, "noise-like": .90}; RMS = .16
MAPS = {"chua": [(0, 7.4), (.3, 8.49), (.3, 8.505), (.5, 8.79), (.5, 8.81), (.7, 9.13), (.7, 9.2), (1, 10.4)],
        "duffing": [(0, .18), (.3, .264), (.3, .267), (.5, .2915), (.5, .294), (.7, .301), (.7, .43), (1, .497)],
        "lorenz": [(0, 330), (.3, 231), (.3, 229), (.5, 215.6), (.5, 214.5), (.7, 180), (.7, 140), (1, 28)]}
REACH = np.array([[2.6, .7, 4.], [1.8, 2.2, 1e9], [60., 150., 500.]])          # normal reach of each voltage (the drive phase is wrapped, never tested)
START = np.array([[.1, .1, .1], [.1, .1, 0.], [1., 1., 20.]]); TWOPI = 2 * np.pi


@njit(inline="always")
def f(k, x, y, z, p, u):
    if k == 0: return p * (y - x - (-.72245 * x - .20798 * (abs(x + 1) - abs(x - 1)))) + u, x - y + z, -(14.79032 * y + .01607 * z)
    if k == 1: return y, -.3 * y + x - x * x * x + p * np.cos(z) + u, 1.2
    return 10 * (y - x), x * (p - z) - y + u, x * y - 8 / 3 * z

@njit(inline="always")
def rk(k, x, y, z, p, h, u):
    a, b, c = f(k, x, y, z, p, u); d, e, g = f(k, x + h / 2 * a, y + h / 2 * b, z + h / 2 * c, p, u); l, m, n = f(k, x + h / 2 * d, y + h / 2 * e, z + h / 2 * g, p, u); q, r, s = f(k, x + h * l, y + h * m, z + h * n, p, u)
    x += h / 6 * (a + 2 * d + 2 * l + q); y += h / 6 * (b + 2 * e + 2 * m + r); z += h / 6 * (c + 2 * g + 2 * n + s)
    return x, y, (z % TWOPI if k == 1 else z)

@njit(parallel=True)
def scan(k, P, hz, rate, cycles):
    """Per dial place at the real step size: period (0 = none up to 16), largest Lyapunov exponent per cycle, cycles per unit time, std of each voltage."""
    n = len(P); per = np.zeros(n, np.int64); lam = np.zeros(n); rt = np.zeros(n); sd = np.zeros((n, 3))
    for i in prange(n):
        x, y, z = START[k]; p = P[i]; h = hz / (rate[i] * SR * N); K = int(cycles * SR * N / hz)
        for _ in range(2 * K): x, y, z = rk(k, x, y, z, p, h, 0.)
        X, Y, Z = x + 1e-8, y, z; L = 0.; pts = np.zeros((400, 2)); c = 0; first = last = 0.; zm = 0; dz = 0.; m = np.zeros(3); m2 = np.zeros(3)
        for j in range(K):
            a, b, g = rk(k, x, y, z, p, h, 0.); A, B, G = rk(k, X, Y, Z, p, h, 0.); dg = G - g
            if k == 1: dg = (dg + np.pi) % TWOPI - np.pi
            d = np.sqrt((A - a) ** 2 + (B - b) ** 2 + dg ** 2) + 1e-300; L += np.log(d / 1e-8); r = 1e-8 / d; X = a + (A - a) * r; Y = b + (B - b) * r; Z = g + dg * r
            if dz > 0 and g - z <= 0: zm += 1
            dz = g - z
            hit = (y < 0 <= b) if k == 0 else (g < z) if k == 1 else (x < 0 <= a)
            if hit:
                w = -y / (b - y) if k == 0 else (TWOPI - z) / (1.2 * h) if k == 1 else -x / (a - x); u = z + w * (g - z)
                if c < 400: pts[c, 0] = (y + w * (b - y)) if k == 2 else x + w * (a - x); pts[c, 1] = y + w * (b - y) if k == 1 else u
                if c == 0: first = j + w
                last = j + w; c += 1
            x, y, z = a, b, g
            for q, v in enumerate((x, y, z)): m[q] += v; m2[q] += v * v
        sd[i] = np.sqrt(np.maximum(m2 / K - (m / K) ** 2, 0)); rt[i] = zm / 2 / (K * h) if k == 2 else (c - 1) / ((last - first) * h) if c > 2 else rate[i]
        lam[i] = L / (K * h) / rt[i]; cc = min(c, 400); tol = .01 * max(sd[i, 0], sd[i, 1])
        for q in range(1, 17):
            if cc > q + 20 and np.max(np.abs(pts[q:cc] - pts[:cc - q])) < tol: per[i] = q; break
    return per, lam, rt, sd

def kinds(per, lam): return np.where(per == 1, 0, np.where((per == 2) | (per == 4), 1, np.where((per == 0) & (lam > .02), 2, 3)))
def pmap(name, d): return np.interp(d, *np.array([(a + 1e-9 * i, b) for i, (a, b) in enumerate(MAPS[name])]).T)

GRID = np.linspace(0, 1, 401); _T = {}
def tables(name):
    """The fixed tables gen~ would hold in Data: the circuit's number, its rate and the left and right gain, over the dial. Measured once, smoothed in the chaotic part."""
    if name not in _T:
        k = NAMES.index(name); P = pmap(name, GRID); r = np.interp(GRID, [0, .5, 1], {"chua": (.48, .44, .45), "duffing": (.191,) * 3, "lorenz": (2.5, 2., .67)}[name])
        for _ in range(2): _, _, r, sd = scan(k, P, 220., r, 300)
        sm = lambda v: np.where(GRID > .5, np.concatenate([np.convolve(np.pad(s, 5, mode="edge"), np.ones(11) / 11, "valid") for s in (v[:201], v[201:281], v[281:])]), v)
        if k == 1: r[:] = 1.2 / TWOPI
        q = np.array([[sd[i, 0], sd[i, 2] if k == 2 else sd[i, 1]] for i in range(401)]); _T[name] = np.array([P, sm(r), RMS / sm(q[:, 0]), RMS / sm(q[:, 1])])
    return _T[name]

def fresh(name, seed=0):
    s = np.zeros(20); k = NAMES.index(name); s[:3] = START[k]; s[:2] *= 1 + .3 * np.random.default_rng(seed).random(2); s[3] = -1; s[8] = -1; return s

@njit
def run(k, T, D, H, s, pic, push, over):
    """D dial and H pitch per sample; s: voltages, smoothed dial, DC left/right, fade, restarts, first-sample flag, last output. Returns (n, 2), or every RK4 step when over."""
    n = len(D); out = np.zeros((n * N if over else n, 2)); g = 1 - np.exp(-1 / (.004 * SR)); q4 = np.zeros(4); dcg = 1 - np.exp(-TWOPI * 8 / SR); rch = REACH[k]; w = np.zeros((N, 2)); ph, pw = pic.shape
    for i in range(n):
        v = min(max(D[i], 0.), 1.) * 400; j = min(int(v), 399); fr = v - j
        for q in range(4):
            q4[q] = T[q, j] + fr * (T[q, j + 1] - T[q, j])
            if s[3] < 0: s[12 + q] = s[16 + q] = q4[q]
            s[12 + q] += g * (q4[q] - s[12 + q]); s[16 + q] += g * (s[12 + q] - s[16 + q])
        s[3] = 1; p = s[16]; rate = s[17]; gl = s[18]; gr = s[19]
        h = H[i] / (rate * SR * N); u = 0.
        if push != 0:
            a = min(max((s[9] / 1.3 + .5) * (pw - 1), 0.), pw - 1.001); b = min(max((.5 - s[10] / 1.3) * (ph - 1), 0.), ph - 1.001); ia = int(a); ib = int(b); a -= ia; b -= ib
            u = push * ((pic[ib, ia] * (1 - a) + pic[ib, ia + 1] * a) * (1 - b) + (pic[ib + 1, ia] * (1 - a) + pic[ib + 1, ia + 1] * a) * b); s[11] += u
        x, y, z = s[0], s[1], s[2]; bad = False; ml = mr = 0.
        for q in range(N):
            x, y, z = rk(k, x, y, z, p, h, u)
            if not (abs(x) < 8 * rch[0] and abs(y) < 8 * rch[1] and abs(z) < 8 * rch[2]): bad = True; break
            w[q, 0] = x; w[q, 1] = z if k == 2 else y; ml += w[q, 0] / N; mr += w[q, 1] / N
        if bad:
            x, y, z = START[k]; s[6] = 0; s[7] += 1; ml = x; mr = z if k == 2 else y; w[:, 0] = ml; w[:, 1] = mr; s[8] = -1
        s[0] = x; s[1] = y; s[2] = z
        if s[8] < 0: s[4] = ml; s[5] = mr; s[8] = 0
        s[4] += dcg * (ml - s[4]); s[5] += dcg * (mr - s[5]); s[6] = min(1., s[6] + 1 / 480)
        s[9] = gl * (ml - s[4]) * s[6]; s[10] = gr * (mr - s[5]) * s[6]
        if over:
            for q in range(N): out[i * N + q, 0] = gl * (w[q, 0] - s[4]) * s[6]; out[i * N + q, 1] = gr * (w[q, 1] - s[5]) * s[6]
        else: out[i, 0] = s[9]; out[i, 1] = s[10]
    return out

NOPIC = np.zeros((2, 2))
def play(name, d, hz, secs=None, s=None, pic=NOPIC, push=0., over=False):
    n = int(secs * SR) if secs else max(np.size(d), np.size(hz)); s = fresh(name) if s is None else s
    return run(NAMES.index(name), tables(name), np.broadcast_to(np.asarray(d, float), n).copy(), np.broadcast_to(np.asarray(hz, float), n).copy(), s, pic, push, over), s

@njit
def splat(D, o, q, scale):
    """Add the pen's path to the density D: every audio sample carries the same light, spread evenly along its segment. q = previous point."""
    h, w = D.shape
    for i in range(len(o)):
        x = w / 2 + o[i, 0] * scale; y = h / 2 - o[i, 1] * scale; m = int(max(abs(x - q[0]), abs(y - q[1])) * 1.5) + 1
        for j in range(m):
            t = (j + 1) / m; a = q[0] + t * (x - q[0]); b = q[1] + t * (y - q[1]); ia = int(np.floor(a)); ib = int(np.floor(b))
            if 0 <= ia < w - 1 and 0 <= ib < h - 1: a -= ia; b -= ib; D[ib, ia] += (1 - a) * (1 - b) / m; D[ib, ia + 1] += a * (1 - b) / m; D[ib + 1, ia] += (1 - a) * b / m; D[ib + 1, ia + 1] += a * b / m
        q[0] = x; q[1] = y

@njit
def veil(D, o, lag, scale, hist):
    """The figure's body: light spread evenly along the straight line from each sample to the one lag samples earlier (a delay line). hist = the last samples of the frame before."""
    h, w = D.shape; H = np.concatenate((hist, o)); n0 = len(hist)
    for i in range(2 * len(o) - 1):
        t = i / 2; a = n0 + t; b = a - lag; ia = int(a - .5); fa = a - .5 - ia; ia = min(ia, len(H) - 2); ib = int(b - .5); fb = b - .5 - ib
        x = w / 2 + (H[ia, 0] * (1 - fa) + H[ia + 1, 0] * fa) * scale; y = h / 2 - (H[ia, 1] * (1 - fa) + H[ia + 1, 1] * fa) * scale; X = w / 2 + (H[ib, 0] * (1 - fb) + H[ib + 1, 0] * fb) * scale; Y = h / 2 - (H[ib, 1] * (1 - fb) + H[ib + 1, 1] * fb) * scale
        m = int(max(abs(X - x), abs(Y - y))) + 1; j0 = (i * .618034) % 1.
        for j in range(m):
            t = (j + j0) / m; c = x + t * (X - x); d = y + t * (Y - y); ic = int(np.floor(c)); id_ = int(np.floor(d))
            if 0 <= ic < w - 1 and 0 <= id_ < h - 1: c -= ic; d -= id_; D[id_, ic] += (1 - c) * (1 - d) / m; D[id_, ic + 1] += c * (1 - d) / m; D[id_ + 1, ic] += (1 - c) * d / m; D[id_ + 1, ic + 1] += c * d / m

def density(o, size=48):
    """Faded 48 x 48 picture at every video frame, each summing to 1."""
    n = len(o) // SPF; D = np.zeros((size, size)); q = np.array([size / 2 + o[0, 0] * size / 1.3, size / 2 - o[0, 1] * size / 1.3]); out = np.zeros((n, size * size))
    for i in range(n): D *= np.exp(-1 / FPS / TAU); splat(D, o[i * SPF:(i + 1) * SPF], q, size / 1.3); out[i] = D.ravel() / D.sum()
    return out

def bands(o, hop=960, win=4800):
    """100 ms spectra, both channels, amplitude in sixth-octave bands 30 Hz to 16 kHz."""
    E = 30 * 2 ** (np.arange(56) / 6); fr = np.fft.rfftfreq(win, 1 / SR); ix = np.digitize(fr, E); W = np.hanning(win); out = []
    for i in range(0, len(o) - win + 1, hop): P = (np.abs(np.fft.rfft(o[i:i + win] * W[:, None], axis=0)) ** 2).sum(1); out.append(np.sqrt(np.bincount(ix, P, 57)[1:56]))
    return np.array(out)

dB = lambda v: 20 * np.log10(np.maximum(v, 1e-15)); cosd = lambda A, b: 1 - A @ b / (np.linalg.norm(A, axis=-1) * np.linalg.norm(b) + 1e-30); tv = lambda A, b: .5 * np.abs(A - b).sum(-1)
def spec(x, pad=1): W = np.blackman(len(x)); P = np.abs(np.fft.rfft(x * W, len(x) * pad)) ** 2; return np.fft.rfftfreq(len(x) * pad, 1 / SR), P
def note(o, hz, lo=.7, hi=1.45):
    fr, P = spec(o[:, 0], 4); m = np.flatnonzero((fr > lo * hz) & (fr < hi * hz)); i = m[P[m].argmax()]; a, b, c = np.log(P[i - 1:i + 2] + 1e-300); return fr[i] + .5 * (a - c) / (a - 2 * b + c) * fr[1]
cents = lambda a, b: 1200 * np.log2(a / b)


def numbers():
    KN = ("steady", "doubled", "chaotic", "other"); d201 = np.linspace(0, 1, 201); ok = lambda b: "ok  " if b else "MISS"
    for name in NAMES:
        k = NAMES.index(name); T = tables(name); print(f"\n== {name}", flush=True); rng = np.random.default_rng(1)
        # L1
        bad = 0; top = 0.; norm = max(np.abs(play(name, d, 220., 20)[0][SR:]).max() for d in PLACES.values())
        for d in (0., 1.):
            for hz in (40., 1000.): o, s = play(name, d, hz, 300); bad += s[7] + (not np.isfinite(o).all()); top = max(top, np.abs(o).max())
        n = 300 * SR; D = np.zeros(n); H = np.zeros(n); i = 0
        while i < n: m = int(rng.uniform(.02, 2) * SR); m = min(m, n - i); a, b = rng.random(2); D[i:i + m] = np.linspace(a, b, m) if rng.random() < .5 else a; H[i:i + m] = 40 * 25 ** rng.random(); i += m
        o, s = play(name, D, H); bad += s[7] + (not np.isfinite(o).all()); rec = []; pk = 0
        for v in (np.nan, 1e6, np.inf):
            for d in PLACES.values():
                for ax in range(2): a, s = play(name, d, 220., 2.); s[ax] = v; o2, s = play(name, d, 220., 1., s); rec.append(dB(o2[4800:9600].std()) - dB(a[SR:].std())); pk = max(pk, np.abs(o2).max()); bad += (not np.isfinite(o2).all())
        kick = []; kp = 0.
        for m in (2, 4, 7):
            for d in PLACES.values(): a, s = play(name, d, 220., 1.); s[0] = m * REACH[k, 0]; o2, s = play(name, d, 220., 1., s); kick.append(s[7]); kp = max(kp, np.abs(o2).max())
        print(f"L1 {ok(bad == 0 and np.abs(rec).max() < 6 and pk < 2 * norm)} restarts or bad samples in 25 min: {bad:.0f}; peak {top:.2f} corners, {np.abs(o).max():.2f} jumps and sweeps (normal {norm:.2f}); after NaN, 1e6, inf: level 0.1 s later {min(rec):+.1f} to {max(rec):+.1f} dB, highest peak {pk:.2f}; x kicked to 2, 4, 7 times its reach: restarts {[int(sum(kick[4 * i:4 * i + 4])) for i in range(3)]} of 4, highest peak {kp:.2f}", flush=True)
        # L2, L3
        P = pmap(name, d201); R = np.interp(d201, GRID, T[1]); K = {}
        for hz in (40., 220., 1000.): per, lam, rt, _ = scan(k, P, hz, R, 400); K[hz] = kinds(per, lam); (hz == 220.) and (keep := (per, lam, rt))
        per, lam, rt = keep; sh = [(K[220.] == j).mean() for j in range(4)]; agree = np.mean((K[40.] == K[220.]) & (K[1000.] == K[220.])); runs = "".join("1" if p == 1 else "2" if p == 2 else "4" if p == 4 else "x" if l > .02 else "o" for p, l in zip(per, lam))
        print(f"L2 {ok(min(sh[:3]) >= .1)} " + ", ".join(f"{a} {100 * b:.0f}%" for a, b in zip(KN, sh)) + f"; Lyapunov per cycle, median of rough part {np.median(lam[101:141]):.2f}, noise-like {np.median(lam[141:]):.2f}\n     {runs}")
        print(f"L3 {ok(agree >= .9)} 40, 220 and 1000 Hz agree at {100 * agree:.0f}% of places (40 against 220: {100 * np.mean(K[40.] == K[220.]):.0f}%, 1000 against 220: {100 * np.mean(K[1000.] == K[220.]):.0f}%)", flush=True)
        # L4
        st = [d for d, q in zip(d201, K[220.]) if q == 0 and d <= .3][::6]; e = {hz: [cents(note(play(name, d, hz, 5.)[0][SR:], hz), hz) for d in st] for hz in (40., 220., 1000.)}; w = max(np.abs(v).max() for v in e.values())
        print(f"L4 {ok(w <= 50)} steady part, worst error in cents: " + ", ".join(f"{hz:.0f} Hz {np.abs(v).max():.1f}" for hz, v in e.items()) + "; strongest line near the note elsewhere: " + ", ".join(f"{lab} {np.median(c):+.0f} (worst {c[np.abs(c).argmax()]:+.0f})" for lab, c in ((lab, np.array([cents(note(play(name, d, 220., 5.)[0][SR:], 220.), 220.) for d in np.linspace(a, b, 9)])) for lab, a, b in (("doubled", .31, .49), ("rough", .51, .69), ("noise-like", .71, 1.)))))
        def share(d): o = play(name, d, 220., 5.)[0][SR:]; fr, P = spec(o[:, 0]); return 100 * P[(np.abs(fr - 220 * np.rint(fr / 220)) < 3) & (fr > 100)].sum() / P.sum()
        print("     share of left-channel power on the note's own harmonics: " + ", ".join(f"{a} {share(d):.0f}%" for a, d in PLACES.items()))
        # L5
        L = []; G = []
        for d in d201[::4]: o = play(name, d, 220., 4.)[0][SR:]; g = [np.interp(d, GRID, T[j]) for j in (2, 3)]; L.append(dB(np.sqrt((o ** 2).sum(1).mean()))); G.append(dB(np.sqrt(((o[:, 0] / g[0] * T[2, 60]) ** 2 + (o[:, 1] / g[1] * T[3, 60]) ** 2).mean())))
        cr = [dB(np.abs(o).max() / o.std()) for o in (play(name, d, 220., 4.)[0][SR:] for d in PLACES.values())]
        print(f"L5 {ok(np.ptp(L) <= 12)} loudness spread {np.ptp(L):.1f} dB with the gain table, {np.ptp(G):.1f} dB without; peak over RMS at the four places {', '.join(f'{c:.1f}' for c in cr)} dB", flush=True)
        ear = []
        for hz in (110., 220., 440.):
            r = []
            for d in PLACES.values(): o = play(name, d, hz, 6.)[0][SR:]; q = [spec(o[:, c]) for c in (0, 1)]; fr = q[0][0] + 1e-9; Pw = q[0][1] + q[1][1]; A = 12194 ** 2 * fr ** 4 / ((fr ** 2 + 20.6 ** 2) * np.sqrt((fr ** 2 + 107.7 ** 2) * (fr ** 2 + 737.9 ** 2)) * (fr ** 2 + 12194 ** 2)); r.append((10 * np.log10((Pw * A * A).sum() / Pw.sum()) + 2, 100 * Pw[fr < .45 * hz].sum() / Pw.sum(), (Pw * fr).sum() / Pw.sum() / hz))
            ear.append(f"{hz:.0f} Hz " + ", ".join(f"{a - r[0][0]:+.1f} dB ({b:.0f}%, {c:.1f})" for a, b, c in r))
        print("     A-weighted loudness against the tone at equal RMS (share of power under .45 of the note, spectral center in notes): " + "; ".join(ear))
        # L6, L8
        c2 = []; pks = []; hear = []; see = []; names = list(PLACES); lab = []
        for a in names:
            for b in names:
                if a == b: continue
                for r in range(6):
                    hz = (110., 220., 440.)[r % 3]; s = fresh(name, r); play(name, PLACES[a], hz, 1.5 + .0137 * r, s); D = np.r_[np.full(2 * SR, PLACES[a]), np.full(3 * SR, PLACES[b])]; o, s = play(name, D, hz, None, s); J = 2 * SR
                    dd = np.abs(np.diff(o, 2, axis=0)).max(1); c2.append(dd[J - 2:J + 1440].max() / max(dd[SR:J - 10].max(), dd[J + SR:].max())); pks.append(dB(np.abs(o[J:J + 4800]).max() / max(np.abs(o[SR:J]).max(), np.abs(o[J + SR:]).max())))
                    B = bands(o); B /= np.linalg.norm(B, axis=1)[:, None] + 1e-30; t = (np.arange(len(B)) * 960 + 4800) / SR - 2; old = B[(t > -1.5) & (t <= 0)].mean(0); new = B[t > 1.5].mean(0); far = np.flatnonzero((t > 0) & (cosd(B, new) >= cosd(B, old))); hear.append(t[far[-1]] + .02 if len(far) else 0.)
                    F = density(o); t = (np.arange(len(F)) + 1) / FPS - 2; old = F[(t > -.5) & (t <= 0)].mean(0); new = F[t > 2].mean(0); far = np.flatnonzero((t > 0) & (tv(F, new) >= tv(F, old))); see.append(t[far[-1]] + 1 / FPS if len(far) else 0.); lab.append(f"{a} to {b}")
        hear, see, lab = np.array(hear), np.array(see), np.array(lab); slow = lambda v: ", ".join(f"{l} {(v[lab == l] > .5).sum()}/6" for l in dict.fromkeys(lab) if (v[lab == l] > .5).any()) or "none"
        print(f"L6 {ok(max(c2) <= 1.5 and max(pks) <= 3)} 72 jumps: biggest second difference {max(c2):.2f} times the settled sound (median {np.median(c2):.2f}), highest peak {max(pks):+.1f} dB (over 3 dB in {np.sum(np.array(pks) > 3)}, {', '.join(dict.fromkeys(lab[np.array(pks) > 3])) or 'none'})")
        F = {a: density(play(name, d, 220., 12.)[0]) [120:] for a, d in PLACES.items()}; m = {a: v[::60].mean(0) for a, v in F.items()}; own = {a: max(tv(v[60:-60:60], v[120::60])) if len(v) else 0 for a, v in F.items()}
        prs = [(a, b, tv(m[a], m[b])) for i, a in enumerate(names) for b in names[i + 1:]]
        print(f"L7 {ok(all(x >= .3 and x >= 2 * max(own[a], own[b]) for a, b, x in prs))} " + ", ".join(f"{a}/{b} {x:.2f}" for a, b, x in prs) + "; own wandering (1 s apart, worst) " + ", ".join(f"{a} {v:.2f}" for a, v in own.items()))
        print(f"L8 {ok((hear <= .5).mean() >= .95 and (see <= .5).mean() >= .95)} heard within .5 s {100 * (hear <= .5).mean():.0f}% (median {np.median(hear):.2f} s, worst {hear.max():.2f}), seen {100 * (see <= .5).mean():.0f}% (median {np.median(see):.2f} s, worst {see.max():.2f}); slow to hear: {slow(hear)}; slow to see: {slow(see)}", flush=True)
        # L9 and the highest pitch
        def off(hz):
            w = []
            for d in (.02, .1, .15, .22, .28):
                o = play(name, d, hz, 5.)[0][2 * SR:]; f0 = note(o, hz)
                for c in (0, 1): fr, P = spec(o[:, c]); on = np.abs(fr - f0 * np.rint(fr / f0)) < 6; w.append(10 * np.log10(P[~on].sum() / P.sum()))
            return max(w)
        def fold(hz):
            w = []
            for d in (.55, .65, .8, .9, 1.):
                o = play(name, d, hz, 3., over=True)[0][SR * N:]
                for c in (0, 1): P = np.abs(np.fft.rfft(o[:, c] * np.blackman(len(o)))) ** 2; fr = np.fft.rfftfreq(len(o), 1 / SR / N); H2 = (np.sin(np.pi * fr / SR) / (N * np.sin(np.pi * fr / SR / N) + 1e-30)) ** 2; H2[0] = 1; w.append(10 * np.log10((P * H2)[fr > SR / 2].sum() / (P * H2).sum()))
            return max(w)
        a, b = off(1000.), fold(1000.); print(f"L9 {ok(a <= -50 and b <= -50)} at 1000 Hz: steady, off the harmonics {a:.0f} dB; chaotic, folded power {b:.0f} dB")
        for hz in (2000., 4000., 8000., 16000.):
            q = scan(k, P[::5], hz, R[::5], 400); ag = np.mean(kinds(q[0], q[1]) == K[220.][::5]); s7 = sum(play(name, d, hz, 5.)[1][7] for d in d201[::10]); er = max(abs(cents(note(play(name, d, hz, 3.)[0][SR:], hz), hz)) for d in (.02, .15, .28))
            print(f"     {hz:.0f} Hz: restarts {s7:.0f}, same kind as at 220 Hz {100 * ag:.0f}%, steady part off by {er:.0f} cents, aliasing {off(hz):.0f} / {fold(hz):.0f} dB", flush=True)
        # picture in the loop
        yy, xx = np.mgrid[:128, :128] / 127.; bars = (np.sin(xx * 6 * np.pi) > 0).astype(float); amt = {"chua": .15, "duffing": .05, "lorenz": 150.}[name]
        for lab_, src in (("own figure", None), ("drawn bars", bars)):
            r = []
            for pn, d in PLACES.items():
                base = play(name, d, 220., 4.)[0]; o, u = loop(name, np.full(4 * SR, d), 220., amt, src); st_ = play(name, d, 220., 4., None, np.ones((2, 2)), u)[0]; ref = play(name, d, 220., 4., fresh(name, 5))[0]
                m = lambda q: bands(q[SR:]).mean(0); v = lambda q: density(q)[60:].mean(0); tw = lambda a, b: min(tv(a, b), tv(a[::-1], b)); r.append(f"{pn} {cosd(m(o), m(base)):.3f}/{tw(v(o), v(base)):.2f} (steady push {cosd(m(st_), m(base)):.3f}/{tw(v(st_), v(base)):.2f}, other start {cosd(m(ref), m(base)):.3f}/{tw(v(ref), v(base)):.2f})")
            print(f"  picture, {lab_}, sound/figure change: " + "; ".join(r), flush=True)

def loop(name, D, hz, amt, src=None, s=None):
    """One video frame at a time: the pen reads the last finished picture. src None = its own figure."""
    n = len(D) // SPF; hz = np.broadcast_to(hz, len(D)); s = fresh(name) if s is None else s; F = np.zeros((128, 128)); q = np.array([64., 64.]); out = []; s[11] = 0
    for i in range(n):
        pic = src if src is not None else np.minimum(1., F / (np.sort(F.ravel())[-160] + 1e-9)); c = slice(i * SPF, (i + 1) * SPF); o, s = play(name, D[c], hz[c], None, s, pic, amt); F *= np.exp(-1 / FPS / TAU); splat(F, o, q, 128 / 1.3); out.append(o)
    return np.concatenate(out), s[11] / len(D)



class Screen:
    """1280 x 720 picture of the output samples. Two densities with different fades: fresh light is cool, older light is warm, so a still figure is near white and a moving one leaves color.
    body 0 = the pen's path alone (x against y); body 1 = mostly the veil, lines from each sample to the one 0.3 of a cycle earlier, with the path faint on top."""
    def __init__(s, W=1280, H=720, scale=900, body=1.): s.D = np.zeros((2, H, W)); s.V = np.zeros((2, H, W)); s.q = None; s.scale = scale; s.body = body; s.h = None
    def frame(s, o, hz=110.):
        from scipy.ndimage import gaussian_filter as G
        if s.q is None: s.q = [np.array([s.D.shape[2] / 2 + o[0, 0] * s.scale, s.D.shape[1] / 2 - o[0, 1] * s.scale]) for _ in (0, 1)]; s.h = np.repeat(o[:1], 2400, 0)
        v = []; lag = min(.3 * SR / hz, 2390)
        for D, V, q, t in zip(s.D, s.V, s.q, (.10, .60)):
            D *= np.exp(-1 / FPS / t); splat(D, o, q, s.scale); E = D * (.35 / t); E = G(E, 1.1) + .35 * G(E, 7, truncate=2.5); L = np.log1p(6 * E) / np.log1p(84)
            if s.body: V *= np.exp(-1 / FPS / t); veil(V, o, lag, s.scale, s.h); L = .35 * L + .95 * (1 - np.exp(-1.15 * G(V * (.35 / t), .7)))
            v.append(L)
        s.h = np.concatenate((s.h, o))[-2400:]; a, b = v; return np.clip(np.stack([.35 * a + .75 * b, .60 * a + .45 * b, .85 * a + .20 * b], -1), 0, 1)


def clip():
    from PIL import Image, ImageDraw, ImageFont
    O = "scratch/experiments/look"; n = lambda t: int(t * SR); lin = lambda *p: np.interp(np.arange(n(p[-1][0])) / SR, *zip(*p)); S = []       # caption, sub(second), stereo sound
    pre = lambda k, D: play(k, D[0], 220., 1.)[1]                    # settle before the section starts
    sweep = lambda T: lin((0, 0), (.05 * T, 0), (.5 * T, 1), (.95 * T, 0), (T, 0)); tag = lambda d: "tone" if d < .3 else "doubled" if d < .5 else "rough" if d < .7 else "noise-like"
    def sec(cap, o, sub): S.append((cap, sub, o))
    D = sweep(18); sec("1. Chua's circuit, one held note (220 Hz). Dial goes from tone to chaos and back", play("chua", D, 220., None, pre("chua", D))[0], lambda t, D=D: f"dial {D[n(t)]:.2f}  {tag(D[n(t)])}")
    tune = 220 * 2 ** (np.array([0, 3, 7, 10, 12, 10, 7, 3]) / 12); hz = np.tile(np.repeat(tune, n(.5)), 4); D = np.repeat(list(PLACES.values()), n(4)); sec("2. Chua's circuit, the same short melody at four dial places", play("chua", D, hz, None, pre("chua", D))[0], lambda t, D=D: f"dial {D[n(t)]:.2f}  {tag(D[n(t)])}")
    for i, k in enumerate(NAMES): D = sweep(9); sec(f"3{'abc'[i]}. Three circuits, same note and dial move: {k.capitalize()}", play(k, D, 220., None, pre(k, D))[0], lambda t, D=D: f"dial {D[n(t)]:.2f}  {tag(D[n(t)])}")
    J = np.array([.15, .9, .42, .6, .15, .6, .9, .42, .05, .9, .28, .8, .15, .42, .6, 1.]); D = np.repeat(J, n(.5)); hz = np.repeat(np.tile([220., 220., 220., 329.63], 4), n(.5)); sec("4. Chua's circuit, dial jumps on the beat (120 a minute)", play("chua", D, hz, None, pre("chua", D))[0], lambda t, D=D: f"dial {D[n(t)]:.2f}  {tag(D[n(t)])}")
    D = np.tile(np.repeat([.42, .6], n(2)), 3); part = []; s = None
    yy, xx = np.mgrid[:128, :128] / 127.; bars = (np.sin(xx * 6 * np.pi) > 0).astype(float); s = pre("chua", D)
    for i, (a, src) in enumerate(((0., None), (.15, None), (.15, bars))): part.append(loop("chua", D[n(4 * i):n(4 * i + 4)], 220., a, src, s)[0])
    sec("5. Chua's circuit, brightness under the pen pushes the circuit", np.concatenate(part), lambda t: ("push off", "push from its own figure", "push from a picture of bars (not shown)")[int(t / 4)] + ("  doubled" if t % 4 < 2 else "  rough"))
    fade = np.sin(np.linspace(0, np.pi / 2, n(.15))) ** 2; out = []; T = 0.; g = 10 ** (-7 / 20) / max(np.abs(o).max() for _, _, o in S)
    for cap, _, o in S:
        o = o * g; o[:len(fade)] *= fade[:, None]; o[-len(fade):] *= fade[::-1, None]; out.append(o); w = [dB(np.sqrt((o[i:i + 19200] ** 2).mean())) for i in range(9600, len(o) - 28800, 4800)]
        print(f"  {T:5.1f} to {T + len(o) / SR:5.1f} s  {cap}: peak {dB(np.abs(o).max()):.1f} dBFS, RMS {dB(np.sqrt((o ** 2).mean())):.1f}, 0.4 s windows {min(w):.1f} to {max(w):.1f}, DC {dB(np.abs(o.mean(0)).max()):.0f}, left/right correlation {np.corrcoef(o.T)[0, 1]:.2f}, biggest step {np.abs(np.diff(o, axis=0)).max():.3f}"); T += len(o) / SR
    A = np.concatenate(out); r = [dB(np.sqrt((o ** 2).mean())) for o in out]; step = np.abs(np.diff(A, axis=0)).max(1); near = np.zeros(len(step), bool)
    for j in np.cumsum([len(o) for o in out])[:-1]: near[j - 2400:j + 2400] = True
    dc = max(dB(np.abs(o.mean(0)).max()) for o in out); print(f"L10 {'ok  ' if dB(np.abs(A).max()) <= -6 and dc < -50 and np.ptp(r) <= 6 and step[near].max() <= step[~near].max() else 'MISS'} peak {dB(np.abs(A).max()):.1f} dBFS, worst section DC {dc:.0f} dBFS, section loudness spread {np.ptp(r):.1f} dB, biggest step at joins {step[near].max():.4f}, elsewhere {step[~near].max():.4f}")
    w = wave.open(f"{O}/_ca.wav", "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((A * 32767).astype("<i2").tobytes()); w.close()
    ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "1280x720", "-r", "60", "-i", "-", "-i", f"{O}/_ca.wav", "-pix_fmt", "yuv420p", "-crf", "17", "-preset", "fast", "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", f"{O}/chaos_audio.mp4"], stdin=subprocess.PIPE)
    hzs = lambda cap, i: tune[(i // 30) % 8] if cap[0] == '2' else (220., 220., 220., 329.63)[(i // 30) % 4] if cap[0] == '4' else 220.
    big, small = ImageFont.load_default(26), ImageFont.load_default(20)
    for cap, sub, o in S:
        scr = Screen(scale=600 if 'Lorenz' in cap else 780); ins = Screen(260, 200, 140 if 'Lorenz' in cap else 190, 0.)
        for i in range(len(o) // SPF):
            q = o[i * SPF:(i + 1) * SPF]; F = scr.frame(q, hzs(cap, i)); F[500:700, 1000:1260] = ins.frame(q); im = Image.fromarray((F * 255).astype(np.uint8)); d = ImageDraw.Draw(im); d.text((16, 12), cap, fill=(255,) * 3, font=big); d.text((16, 48), sub(i / FPS), fill=(190,) * 3, font=small); d.text((1040, 690), 'x against y alone', fill=(130,) * 3, font=small); ff.stdin.write(im.tobytes())
    ff.stdin.close(); ff.wait(); os.remove(f"{O}/_ca.wav"); print(f"clip {T:.0f} s -> {O}/chaos_audio.mp4")


# SOURCES (read 2026-12-22 unless stated)
# - Compositional application of a chaotic dynamical system for the synthesis of sounds (Costantino Rizzuti, DAFx25 paper 46), https://dafx25.dii.univpm.it/wp-content/uploads/2025/09/DAFx25_paper_46.pdf. License: CC BY 4.0. Took: formula (Chua's oscillator), constants (Table 1: B, C, a, b, range of A), idea (pitch by step size, RK4 per sample, restart on overflow).
# - Duffing equation (Wikipedia), https://en.wikipedia.org/wiki/Duffing_equation. License: CC BY-SA 4.0. Took: formula, constants (-1, 1, .3, 1.2, range of the drive).
# - Lorenz system (Wikipedia), https://en.wikipedia.org/wiki/Lorenz_system. License: CC BY-SA 4.0. Took: formula, constants (10, 8/3, 28).
# - A bifurcational geometric approach to the problem of chaos transition in the classical Lorenz system (Valery A. Gaiko, 2013), https://arxiv.org/pdf/1307.8315. License: not checked. Took: idea (one steady loop above R 313, doubling below it).
# - Chua's circuit (Wikipedia), https://en.wikipedia.org/wiki/Chua%27s_circuit. License: CC BY-SA 4.0. Took: nothing.
# - Sound and Music from Chua's Circuit (X. Rodet, 1992), https://www2.eecs.berkeley.edu/Pubs/TechRpts/1992/2176.html, title page only. License: not checked. Took: nothing.
# - RK4, one-pole filters, largest Lyapunov exponent from a twin path, line-family drawing: from model memory, not checked. Dial maps, tables and the look: worked out here.


if __name__ == "__main__":
    for a in sys.argv[1:] or ["numbers"]: {"numbers": numbers, "clip": lambda: clip()}[a]()
