"""Faraday waves as a playable envelope: does a cheap model choose its own pattern, and can pitch and loudness play it? 2026-12-22, Claude, offline. Nothing in Max.
MODEL. Audio-rate shaking cannot be resolved at 60 frames a second, so this follows only the slow envelope u of the standing wave (the surface is u times a slow sway).
Near threshold the parametrically driven surface reduces to a Swift-Hohenberg-like equation (from model memory, not checked), with k in units of the pitch's wavenumber k0:
  du/dt = R [ eps u - C (k^2-1)^2 W(k) u + Skew u^2 - (1-s) u^3 + s div(|grad u|^2 grad u) ]        s = .95 Square, Skew u^2 has coefficient 1.2 Skew
eps = loudness minus threshold. k0 follows pitch as f^(2/3), the capillary-wave law (memory). The gradient cubic favors squares (Gertsberg-Sivashinsky form, memory);
the u^2 term favors hexagons (memory); "Second" opens a second neutral ring at 1.93 k0 (Lifshitz-Petrich quasi-crystal form, memory; stands in for a second drive frequency).
Exact linear step per bin, explicit nonlinearity (ETD1), a permanent noise floor of 3e-4 per frame (stands for the liquid's own jitter); an attack also jolts the surface (noise on the pitch's ring, 0.08 per unit rise in loudness).
COST: 2 substeps per 60 fps frame; each is one inverse (u and the packed gradient) and one forward (scalar and packed flux) pair, one f_wave_field-style spectral step, so 2 per frame if the state is held in the spectrum (inferred).
CHANGED after the first run (limits untouched): R 10 to 12 (L1 had missed at 1.78 s); the Square dial no longer jumps at 0+; L2 also prints when the new pattern is visible; clip panels labeled;
the u^2 term is capped at |u| = 2 (L6 had failed: Square 1 with Skew 1 ran away);
silence decays 3 times more gently, and attacks jolt the surface (the rhythmic phrase was almost blank).
LIMITS, written before the first run and not changed (moderate loudness .6, 4 seeds, 256 square):
  L1 from flat, visible (picture std .05) within 1.5 s.   L2 after a pitch step (110 to 220 Hz and back) the new ring outweighs the old within 2 s.   L3 silence: std under 5% of before within 2 s.
  L4 below threshold (loudness .1) stays flat; above it still standing at 60 s.
  L5 at least two clearly different types by dials, same count on all 4 seeds (ring power by angle, 2 deg bins, smoothed 4 deg, peaks over 30% of max 15 deg apart, both half turns: 2 stripes, 4 squares, 6 hexagons, 8+ quasi), read at 8 s and 20 s.
  L6 bounded (|u| < 10, finite) for 5 minutes at every dial corner.   L7 at most 4 spectral steps per frame.
  PLAYABLE per move: rms difference from an untouched twin reaches 10% of the twin picture's std within 0.5 s and 40% within 3 s.
GAPS, 2026-12-23 (.specify/stable/f_faraday T002 to T004). Limits written before the first run:
  ONE STEP: FA_SUB=1 at FA_FPS=60 and 30, against L1 to L6 and PLAYABLE above; L5 as the spec has it (loudness .35, 165 Hz: Square 1 gives 4 and Skew .5 gives 6 on all 4 seeds at 20 s).
  SHAPE: 16:9 and 9:16 on the same 256 grid, the short side's wave numbers scaled, the long side holding the 7 waves at 110 Hz that the clip showed. S1 wave size (power-weighted, within 30 degrees of each axis, 4 seeds) differs by at most 5% across against down.
  TOP: the highest pitch where L5 as the spec has it still passes, at each shape.
  PICTURE: P1 wave strength (rms) where the picture drives at .8 or more is at least 5 times that where it drives at .1 or less, after 8 s, on a disc, a real still and moving footage (worst of the last 4 s).
  CHANGED after the first run (limits untouched): P1 had missed on real footage (2.8 to 4.0 times), waves leaking into the dark; dark parts now damped CALM (8) times harder; at 4 the lowest pitch still missed (4.6). FA_CALM=1 is the first run.
  L6 had failed at one step: at 30 fps with Square 1 and Skew 1 at full loudness, and at either rate with Second as well; now the squared slope in the gradient cubic is capped (FA_CAP, 3; 4 also held, 6 did not). With Second it still runs away; Second is out of scope for the module. `inscope` is L6 again over more settings without Second.
Run from the repo root: PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/faraday_spike.py [table types moves phrase quasi bounded clip]
"""
import sys, os, subprocess, wave
import numpy as np
from scipy import fft

N, SUB, FPS, R, C, TH, Q = 256, int(os.environ.get("FA_SUB", 2)), int(os.environ.get("FA_FPS", 60)), 12., 4., .2, np.sqrt(2 + np.sqrt(3))
O = "scratch/experiments/look"
ky = (np.fft.fftfreq(N) * N).astype(np.float32)[:, None]; kx = (np.fft.rfftfreq(N) * N).astype(np.float32)[None, :]; kk = np.sqrt(kx ** 2 + ky ** 2)
CAP = float(os.environ.get("FA_CAP", 3))                          # ceiling on the squared slope in the gradient cubic
CALM = float(os.environ.get("FA_CALM", 8))
SX = SY = 1.
def shape(sx, sy):
    """Frame shape: scale each side's wave numbers, so k counts waves per long side."""
    global SX, SY, kx, ky, kk
    SX, SY = sx, sy; ky = (np.fft.fftfreq(N) * N * sy).astype(np.float32)[:, None]; kx = (np.fft.rfftfreq(N) * N * sx).astype(np.float32)[None, :]; kk = np.sqrt(kx ** 2 + ky ** 2)
SHAPES = {"1:1": (1., 1.), "16:9": (1., 16 / 9), "9:16": (16 / 9, 1.)}
cycles = lambda hz: 7 * (hz / 110) ** (2 / 3)                      # waves across the sheet


class Sheet:
    def __init__(s, seed=0): s.r = np.random.default_rng(seed); s.u = np.zeros((N, N), np.float32); s.last = 0.

    def frame(s, hz, loud, square=0., skew=0., second=0.):
        k0 = np.float32(cycles(hz)); K2 = (kk / k0) ** 2; dt = 1 / FPS / SUB
        e = np.asarray(loud, np.float32) - TH; e = (e / .8).astype(np.float32)
        if e.ndim: e = np.where(e < 0, CALM * e, e)                 # a picture's dark parts are held down harder than silence is
        eb = float(e.max())                                         # uniform part is exact; a picture's local shortfall goes with the nonlinearity
        W = 1 - second + second * ((K2 - Q * Q) / (Q * Q - 1)) ** 2
        L = R * (eb - C * (K2 - 1) ** 2 * W); E = np.exp(L * dt); P = np.where(np.abs(L) > 1e-4, (E - 1) / np.where(L == 0, 1, L), dt).astype(np.float32) * R
        g = np.float32(.95 * square)                              # share of the gradient cubic; squares win above about .75
        al = np.float32(1.2 * skew); ikx = (1j * kx / k0).astype(np.complex64); iky = (1j * ky / k0).astype(np.complex64)
        now = float(np.mean(loud)); rise = max(now - s.last, 0.); s.last = now
        s.u += (3e-4 * s.r.standard_normal((N, N))).astype(np.float32)
        if rise > 0:                                                # the attack's jolt: noise on the pitch's own ring (and the second tone's), so it is smooth and cannot upset the step
            j = fft.irfft2(fft.rfft2(s.r.standard_normal((N, N)).astype(np.float32)) * (np.exp(-((np.sqrt(K2) - 1) / .2) ** 2) + second * np.exp(-((np.sqrt(K2) - Q) / .3) ** 2)), (N, N)); s.u += np.float32(.08 * rise / j.std()) * j
        U = fft.rfft2(s.u)
        for _ in range(SUB):
            u = s.u; n = (e - eb) * u + al * np.minimum(u * u, 4) - (1 - g) * u * u * u
            F = fft.rfft2(n)
            if g > 0:
                ux, uy = fft.irfft2(ikx * U, (N, N)), fft.irfft2(iky * U, (N, N)); m = g * np.minimum(ux * ux + uy * uy, CAP); F += ikx * fft.rfft2(m * ux) + iky * fft.rfft2(m * uy)
            U = E * U + P * F; s.u = fft.irfft2(U, (N, N))
        return s.u


pic = lambda u: np.clip(.5 + .4 * u, 0, 1)


def ringpow(u, hz, w=.15):
    F = np.abs(fft.rfft2(u)) ** 2; return float(F[np.abs(kk / cycles(hz) - 1) < w].sum())


def peaks(u, hz, rings=(1.,)):
    F = np.abs(fft.fft2(u)) ** 2; k = np.fft.fftfreq(N) * N; X, Y = np.meshgrid(k * SX, k * SY); r = np.hypot(X, Y) / cycles(hz); m = np.abs(r - 1) < .2
    h = np.bincount(((np.degrees(np.arctan2(Y[m], X[m])) % 180) // 2).astype(int), F[m], 90)[:90]
    g = np.exp(-.5 * (np.arange(-6, 7) / 2) ** 2); h = np.convolve(np.r_[h[-6:], h, h[:6]], g / g.sum(), "valid")
    got = []
    for i in np.argsort(h)[::-1]:
        if h[i] < .3 * h.max(): break
        if h[i] >= h[i - 1] and h[i] >= h[(i + 1) % 90] and all(min(abs(i - j), 90 - abs(i - j)) * 2 >= 15 for j in got): got.append(i)
    share = sum(h[(np.arange(-3, 4) + i) % 90].sum() for i in got) / h.sum()
    return 2 * len(got), float(share)


def run(s, secs, **kw):
    for _ in range(int(secs * FPS)): s.frame(**kw)
    return s


def table():
    base = dict(hz=165., loud=.6)
    for name, kw in (("stripes", {}), ("squares", dict(square=1.)), ("hexagons", dict(skew=1.))):
        kw = {**base, **kw}; r1, r2, r2b, r3, r4, r5 = [], [], [], [], [], []
        for seed in range(4):
            s = Sheet(seed); t = next((i / FPS for i in range(600) if pic(s.frame(**kw)).std() > .05), 99); r1.append(t)
            for a, b, out in ((110., 220., r2), (220., 110., r2b)):
                s = run(Sheet(seed), 6, **{**kw, "hz": a}); got = 99
                for i in range(360):
                    u = s.frame(**{**kw, "hz": b})
                    if ringpow(u, b) > ringpow(u, a): got = (i + 1) / FPS; break
                out.append(got)
                seen = 99
                for i in range(360):                               # also: the new pitch's own pattern at visible contrast, counted from the step
                    if ringpow(s.u, b) > ringpow(s.u, a) and pic(s.u).std() > .05: seen = got + i / FPS; break
                    s.frame(**{**kw, "hz": b})
                r5.append(seen)
            s = run(Sheet(seed), 6, **kw); sd = s.u.std(); got = 99
            for i in range(600):
                if s.frame(**{**kw, "loud": 0.}).std() < .05 * sd: got = (i + 1) / FPS; break
            r3.append(got)
            low = run(Sheet(seed), 10, **{**kw, "loud": .1}); hi = run(Sheet(seed), 60, **kw); r4.append((float(pic(low.u).std()), float(pic(hi.u).std())))
        print(f"{name:9} L1 visible after {max(r1):.2f} s | L2 up {max(r2):.2f} s, down {max(r2b):.2f} s (new one visible {max(r5):.2f} s) | L3 silent after {max(r3):.2f} s | L4 picture std below threshold {max(a for a, _ in r4):.4f}, at 60 s {min(b for _, b in r4):.3f}", flush=True)


def types():
    for hz in (165., 330.):
        for name, kw in (("Square 0", {}), ("Square .5", dict(square=.5)), ("Square 1", dict(square=1.)), ("Skew .5", dict(skew=.5)), ("Skew 1", dict(skew=1.)), ("Second 1", dict(second=1.)), ("Second 1 Skew 1", dict(second=1., skew=1.))):
            for loud in (.35, .6):
                a, b = [], []
                for seed in range(4):
                    s = run(Sheet(seed), 8, hz=hz, loud=loud, **kw); a.append(peaks(s.u, hz)); run(s, 12, hz=hz, loud=loud, **kw); b.append(peaks(s.u, hz))
                print(f"{hz:.0f} Hz loud {loud} {name:16} peaks at 8 s {[p for p, _ in a]} at 20 s {[p for p, _ in b]} (share of ring power in peaks {np.mean([q for _, q in b]):.2f}, std {s.u.std():.2f})", flush=True)


def quasi():
    """the slow two-tone case, well past L5's reading times (added after the first run)"""
    for loud in (.22, .24):
        for seed in range(4):
            s = Sheet(seed); out = []
            for t in (20, 20, 50): run(s, t, hz=165., loud=loud, second=1., skew=1.); out.append(peaks(s.u, 165.)[0])
            print(f"second tone, loudness {loud}, seed {seed}: peaks at 20, 40, 90 s {out}", flush=True)


def phrase():
    notes = [(t, d, f, l) for b in (0, 4, 8) for t, d, f, l in ((b, .7, 147, .9), (b + 1, .35, 220, .7), (b + 1.5, .35, 220, .5), (b + 2, 1.4, 196, 1.), (b + 3.5, .4, 294, .8))]
    s = Sheet(3); sd = []; H, A = np.full(12 * FPS, 147.), np.zeros(12 * FPS)
    for t, d, f, l in notes: i, j = int(t * FPS), min(int((t + d) * FPS), 12 * FPS); H[i:] = f; A[i:j] = l
    for i in range(12 * FPS): sd.append(pic(s.frame(H[i], A[i], square=1.)).std())
    print("phrase: peak picture std during each note", [round(float(max(sd[int(t * FPS):int((t + d) * FPS)])), 2) for t, d, f, l in notes], "(.05 counts as visible; added after the first run)")


def moves():
    base = dict(hz=165., loud=.6)
    M = [("pitch 165 to 196 (a minor third)", {}, dict(hz=196.)), ("pitch 165 to 330 (octave)", {}, dict(hz=330.)), ("pitch 165 to 170 (a quarter tone)", {}, dict(hz=170.)), ("loudness .6 to 1", {}, dict(loud=1.)), ("loudness .6 to .35", {}, dict(loud=.35)),
         ("loudness .6 to 0", {}, dict(loud=0.)), ("Square 0 to 1", {}, dict(square=1.)), ("Square 1 to 0", dict(square=1.), dict(square=0.)), ("Skew 0 to 1", {}, dict(skew=1.)), ("Skew 1 to 0", dict(skew=1.), dict(skew=0.)), ("Second 0 to 1", dict(skew=1.), dict(second=1.))]
    for name, a, b in M:
        t1, t2 = [], []
        for seed in range(4):
            s = run(Sheet(seed), 6, **{**base, **a}); t = Sheet(seed); t.u = s.u.copy(); t.r.bit_generator.state = s.r.bit_generator.state; d = []
            for i in range(180):
                p, q = pic(t.frame(**{**base, **a, **b})), pic(s.frame(**{**base, **a})); d.append(np.sqrt(((p - q) ** 2).mean()) / max(q.std(), 1e-6))
            first = lambda x: next((( i + 1) / FPS for i, v in enumerate(d) if v >= x), 99); t1.append(first(.1)); t2.append(first(.4))
        print(f"{name:34} 10% after {max(t1):5.2f} s, 40% after {max(t2):5.2f} s : {'PLAYABLE' if max(t1) <= .5 and max(t2) <= 3 else 'no'}", flush=True)


def corner(c):
    hz, loud, sq, sk, se = c; s = Sheet(1); hi = 0.
    for i in range(300 * FPS):
        s.frame(hz, loud, sq, sk, se)
        if i % 60 == 59:
            m = float(np.abs(s.u).max()); hi = max(hi, m) if np.isfinite(m) else 1e9
            if not np.isfinite(m) or m > 100: break
    return c, hi, float(s.u.std())


def bounded():
    from itertools import product
    from multiprocessing import Pool
    with Pool(12) as p: out = p.map(corner, list(product((55., 880.), (0., 1.), (0., 1.), (0., 1.), (0., 1.))), 1)
    for c, hi, sd in out:
        if c[1] > 0: print(f"  hz {c[0]:.0f} loud {c[1]} square {c[2]} skew {c[3]} second {c[4]}: max |u| {hi:.2f}, std at end {sd:.2f}")
    print(f"L6 over {len(out)} corners, 300 s each: largest |u| {max(h for _, h, _ in out):.2f}; largest std in the silent corners {max(sd for c, _, sd in out if c[1] == 0):.5f}")


def l5(hz, secs=20):
    a = [peaks(run(Sheet(k), secs, hz=hz, loud=.35, square=1.).u, hz)[0] for k in range(4)]; b = [peaks(run(Sheet(k), secs, hz=hz, loud=.35, skew=.5).u, hz)[0] for k in range(4)]
    return a == [4] * 4 and b == [6] * 4, a, b


def shapes():
    ok = lambda b: "ok  " if b else "MISS"
    for name, v in SHAPES.items():
        shape(*v)
        for hz in (110., 165., 330., 660.):
            for dial, kw in (("Square 1", dict(square=1.)), ("Skew .5", dict(skew=.5))):
                P = sum(np.abs(np.fft.fft2(run(Sheet(k), 8, hz=hz, loud=.6, **kw).u)) ** 2 for k in range(4)); f = np.fft.fftfreq(N) * N; X, Y = np.meshgrid(f * SX, f * SY); K = np.hypot(X, Y); an = np.degrees(np.arctan2(np.abs(Y), np.abs(X))); m = np.abs(K / cycles(hz) - 1) < .3
                a, d = [(P * K)[m & w].sum() / P[m & w].sum() / cycles(hz) for w in (an < 30, an > 60)]; q = a / d
                print(f"S1 {ok(abs(q - 1) <= .05)} {name} {hz:.0f} Hz {dial}: waves across {a:.3f}, down {d:.3f} of what pitch asks; ratio {q:.3f}", flush=True)
        for hz in (82., 110., 147., 165., 196., 220., 262., 330., 440.): g, a, b = l5(hz); print(f"TOP {ok(g)} {name} {hz:.0f} Hz ({N / cycles(hz):.0f} points a wave): Square 1 {a}, Skew .5 {b}", flush=True)
    shape(1., 1.)


def picture():
    sys.path.insert(0, O)
    from real_clip import read
    ok = lambda b: "ok  " if b else "MISS"; src = list(read(256, 144)); D = lambda p: np.pad(np.clip((p - .3) * 2.5, 0, 1), ((56, 56), (0, 0)), "edge"); y, x = np.mgrid[:N, :N] - 128
    disc = (np.hypot(x, y) < 60).astype(np.float32); ratio = lambda u, d: float(np.sqrt((u[d >= .8] ** 2).mean() / (u[d <= .1] ** 2).mean()))
    for hz in (110., 196., 330.):
        for name, get in (("disc", lambda i: disc), ("still", lambda i: D(src[0])), ("moving", lambda i: D(src[(i * 30 // FPS) % len(src)]))):
            q = []
            for k in range(4):
                s = Sheet(k)
                for i in range(8 * FPS):
                    d = get(i); s.frame(hz, d, 1.)
                    if i == 8 * FPS - 1 or (name == "moving" and i >= 4 * FPS and i % 10 == 0): q.append(ratio(s.u, d))
            print(f"P1 {ok(min(q) >= 5)} {hz:.0f} Hz {name}: bright {min(q):.1f} times the dark at worst, median {np.median(q):.1f}; bright {100 * (d >= .8).mean():.0f}%, dark {100 * (d <= .1).mean():.0f}% of the frame", flush=True)


def spec5(): print(f"L5 {l5(165.)}  at 8 s {l5(165., 8)}")


def corner2(c):
    hz, loud, sq, sk, sh, pic_ = c; shape(*SHAPES[sh]); s = Sheet(1); hi = 0.; y, x = np.mgrid[:N, :N] - 128; d = loud * (np.hypot(x, y) < 60) if pic_ else loud
    for i in range((60 if pic_ else 300) * FPS):
        s.frame(hz, d, sq, sk)
        if i % 30 == 29:
            m = float(np.abs(s.u).max()); hi = max(hi, m) if np.isfinite(m) else 1e9
            if hi > 100: break
    return c, hi


def inscope():
    from itertools import product
    from multiprocessing import Pool
    with Pool(8) as p: out = p.map(corner2, list(product((55., 330., 1200.), (.6, 1.), (.5, .8, 1.), (0., .5, 1.), ("1:1",), (False,))) + list(product((55., 1200.), (1.,), (1.,), (0., 1.), ("16:9", "9:16"), (False, True))), 1)
    w = max(out, key=lambda v: v[1]); print(f"L6 {'ok  ' if w[1] < 10 else 'MISS'} {FPS} fps, {SUB} step: {len(out)} settings, largest |u| {w[1]:.2f} at pitch, loudness, Square, Skew, shape, picture {w[0]}; over 10: {[c for c, h in out if h >= 10]}")


def upsample(a, w, h):
    from PIL import Image
    return np.asarray(Image.fromarray(np.pad(a, 4, "wrap").astype(np.float32)).resize((w, h), Image.BICUBIC, box=(4, 4, 4 + a.shape[1], 4 + a.shape[0])))


def look(u, sway, w=1280, h=720):
    """height picture lit by its slope; the middle 144 rows of the sheet, so nothing is stretched"""
    a = upsample((u * sway)[56:200], w, h); gy, gx = np.gradient(a); sc = w / 256 * cycles(165) / 7
    lit = (gx * -.6 + gy * -.8) * sc * 1.6
    return np.clip(.45 + .22 * a + .33 * np.tanh(lit), 0, 1)


def clip():
    sys.path.insert(0, O)
    from real_clip import Out, read
    from PIL import Image, ImageDraw, ImageFont
    font, small = ImageFont.load_default(28), ImageFont.load_default(22)
    n = lambda s: int(s * FPS); hold = lambda v, s: np.full(n(s), float(v)); ramp = lambda a, b, s: np.linspace(a, b, n(s))
    def env(notes, secs):                                           # (start, length, hz, loud)
        H, A = np.full(n(secs), notes[0][2], float), np.zeros(n(secs))
        for t, d, f, l in notes: i, j = n(t), min(n(t + d), n(secs)); H[i:] = f; A[i:j] = l
        return H, A
    S = []                                                          # caption, hz, loud, dials, sway depth
    def sec(cap, H, A, sq=0, sk=0, se=0, flip=False): S.append((cap, H, A, sq, sk, se, flip))
    sec("Silence, then a note begins (stripes: Square 0, Skew 0)", hold(165, 7), np.r_[hold(0, 2), hold(.65, 5)])
    f = np.repeat([165, 220, 294, 220, 110, 165], n(2.5)); sec("Pitch steps, one every 2.5 s (Square 1)", f.astype(float), hold(.7, 15), sq=1)
    sec("Pitch glide up two octaves and back (Square 1)", np.r_[110 * 2 ** ramp(0, 2, 6), 110 * 2 ** ramp(2, 0, 6)], hold(.7, 12), sq=1)
    sec("Loudness: swell, hold, decay to silence (Skew 1)", hold(147, 12), np.r_[ramp(.1, 1, 5), hold(1, 2), ramp(1, 0, 4), hold(0, 1)], sk=1)
    notes = [(t, d, f, l) for b in (0, 4, 8) for t, d, f, l in ((b, .7, 147, .9), (b + 1, .35, 220, .7), (b + 1.5, .35, 220, .5), (b + 2, 1.4, 196, 1.), (b + 3.5, .4, 294, .8))]
    H, A = env(notes, 12); sec("A rhythmic phrase of notes (Square 1)", H, A, sq=1)
    sec("Pattern types: stripes, squares, hexagons, and a two-tone quasi-crystal", hold(165, 10), hold(.65, 10), sq="quad")
    sec("The real surface flips up and down: full sway at 1.5 per second (Square 1)", hold(165, 6), hold(.75, 6), sq=1, flip=True)
    src = list(read(256, 144))
    sec("Picture sets local loudness: waves stand only where it is bright (Square 1)", np.r_[hold(196, 7), hold(294, 7)], hold(1, 14), sq=1, se=0)
    s = Sheet(3); quad = None; o = Out("_fa_v", 1280, 720); H_all, A_all = [], []; T = 0; ph = 0.
    for cap, H, A, sq, sk, se, flip in S:
        if sq == "quad": quad = [(Sheet(3), {}), (Sheet(3), dict(square=1.)), (Sheet(3), dict(skew=1.)), (run(Sheet(0), 40, hz=165, loud=.22, second=1., skew=1.), dict(second=1., skew=1., loud=.22))]
        picture = cap.startswith("Picture")
        if picture: s = Sheet(5)
        for i in range(len(H)):
            hz, loud = H[i], A[i]; ph += 2 * np.pi * 1.5 / FPS; sway = np.cos(ph) if flip else .9 + .1 * np.cos(ph)
            if sq == "quad": us = [q.frame(hz, **{"loud": loud, **kw}) for q, kw in quad]
            elif picture:
                p = src[(T * 30 // FPS) % len(src)]; drive = np.pad(np.clip((p - .3) * 2.5, 0, 1), ((56, 56), (0, 0)), "edge"); u = s.frame(hz, loud * drive, sq, sk, se)
            else: u = s.frame(hz, loud, sq, sk, se)
            if T % 2 == 0:
                if sq == "quad":
                    v = [look(q, sway, 640, 360) for q in us]; a = np.vstack([np.hstack(v[:2]), np.hstack(v[2:])]); a[358:362] = 0; a[:, 638:642] = 0
                    a = Image.fromarray((a * 255).clip(0, 255).astype(np.uint8)); d = ImageDraw.Draw(a)
                    for j, t_ in enumerate(("stripes (Square 0)", "squares (Square 1)", "hexagons (Skew 1)", "quasi-crystal: two tones, loudness .22, settled 40 s earlier")):
                        x_, y_ = 640 * (j % 2) + 8, 360 * (j // 2) + 328; d.rectangle([x_ - 4, y_ - 2, x_ + 8 + d.textlength(t_, font=small), y_ + 28], fill=0); d.text((x_, y_), t_, fill=255, font=small)
                    a = np.asarray(a) / 255.
                else: a = look(u, sway)
                if picture: a = a.copy(); a[520:, 920:] = upsample(p, 360, 200)
                im = Image.fromarray((a * 255).clip(0, 255).astype(np.uint8)); d = ImageDraw.Draw(im); d.rectangle([0, 0, 1280, 78], fill=0)
                d.text((16, 8), cap, fill=255, font=font); d.text((16, 46), f"pitch {hz:5.0f} Hz    loudness {loud:.2f}" + ("    (picture at lower right)" if picture else ""), fill=180, font=small)
                o.add(np.asarray(im) / 255.)
            H_all.append(hz); A_all.append(loud); T += 1
        print(f"{(T - len(H)) / FPS:5.1f} to {T / FPS:5.1f} s  {cap}", flush=True)
    o.end()
    sr = 44100; t = np.arange(int(T / FPS * sr)) / sr; tf = np.arange(T) / FPS
    hz = np.interp(t, tf, H_all); amp = np.interp(t, tf, A_all)
    k = int(.012 * sr); amp = np.convolve(amp, np.ones(k) / k, "same"); hz = np.convolve(np.pad(hz, k, "edge"), np.ones(k) / k, "same")[k:-k]
    phi = 2 * np.pi * np.cumsum(hz) / sr; y = (np.sin(phi) + .25 * np.sin(2 * phi) + .1 * np.sin(3 * phi)) * amp; y *= .6 / np.abs(y).max(); y[:k] *= np.linspace(0, 1, k); y[-k:] *= np.linspace(1, 0, k)
    W = wave.open(f"{O}/_fa_a.wav", "wb"); W.setnchannels(1); W.setsampwidth(2); W.setframerate(sr); W.writeframes((y * 32767).astype("<i2").tobytes()); W.close()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f"{O}/_fa_v.mp4", "-i", f"{O}/_fa_a.wav", "-c:v", "libx264", "-crf", "21", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "160k", "-shortest", f"{O}/faraday_played.mp4"], check=True)
    os.remove(f"{O}/_fa_v.mp4"); os.remove(f"{O}/_fa_a.wav")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["table"]: globals()[k]()
