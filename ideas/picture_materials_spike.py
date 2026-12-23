"""picture_materials_spike.py -- when a moving picture drives a material with memory, is it more than a filter? (2026-12-22, Claude, offline NumPy)

Six small models, all from model memory (equations not looked up), one made-up clip (no real video):
  lc_electrode, lc_fringe  2D liquid crystal (f_nematic's state, no flow), crossed polarizers     ideas/f_lc_panel.md
  developer                silver grows from exposure, uses up a diffusing developer, film advances   ideas/developer_latent_image.md
  liesegang                light feeds a reagent that precipitates in bands above a threshold          same note
  epaper                   pigment moved only by timed pulses where the picture changed               ideas/e_paper.md
  sensor                   charge wells that overflow along the column                                 ideas/sensor_blooming.md
  frost                    ice grows in the dark, melts in light, feeds on vapor                       ideas/frost.md
  swift                    Swift-Hohenberg, picture sets where the pattern exists                      ideas/f_swift.md
Clip: A 0-6 s disc and bar over a ramp; B 6-12 s gravel, panning; C 12-16 s dark with one small light; A again 16-20 s; then a still, 20-26 s.

LIMITS, written before the first run:
  FILTER  the best linear mix of simple filters (now, 3 lags, 3 blurs, lagged blurs, edges, squares, thresholds), fitted on half the
          frames and scored on the rest, must explain LESS than 80% of the output's variance. 80% or more = a chain of filters does it.
  ALIVE   output contrast never falls below 25% of its median after the first 2 s.
  MEMORY  two runs with different first 6 s, then the same picture: still differ by more than 10% of output contrast 2 s later.
  FOLLOWS the output changes with the picture: runs on two different pictures differ by more than half the output contrast.
  STILL   reported, not judged: does it keep moving on a still picture?
Look is not judged by numbers: Matt watches the clips.
Run: uv run --no-project --with numpy --with scipy --with pillow python3 ideas/picture_materials_spike.py [names]
"""
import glob, os, sys, time, subprocess
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "scratch/experiments/picture_materials")
H, W, FPS = 180, 320, 30
Y, X = np.mgrid[0:H, 0:W].astype(np.float32)
G = np.asarray(Image.open(next(glob.iglob(os.path.join(ROOT, "scratch/cross_synthesis_s1/inputs/gravel/**/*.jp*g"), recursive=True))).convert("L").resize((640, 480)), np.float32) / 255
blur = lambda a, s: gaussian_filter(a, s, mode="nearest")
lap = lambda a: np.roll(a, 1, -1) + np.roll(a, -1, -1) + np.roll(a, 1, -2) + np.roll(a, -1, -2) - 4 * a
soft = lambda d: np.clip(.5 - d, 0, 1)


def scene(k, t):
    if k == "A":
        cx, cy = 160 + 95 * np.sin(1.1 * t), 90 + 45 * np.sin(1.7 * t + 1)
        im = .15 + .3 * X / W; im = np.maximum(im, .95 * soft(np.hypot(X - cx, Y - cy) - 30))
        b = 60 + 40 * t % 240; return np.where(np.abs(X - b) < 9, .02, im).astype(np.float32)
    if k == "B":
        x0, y0 = int(20 + 22 * t) % 300, int(60 + 40 * np.sin(.6 * t)); return G[y0:y0 + H, x0:x0 + W]
    return (.03 + .9 * soft(np.hypot(X - (60 + 45 * t), Y - 90 - 40 * np.sin(1.5 * t)) - 14)).astype(np.float32)


def clip(first="A"):
    f = []
    for i in range(26 * FPS):
        t = i / FPS
        f.append(scene(first, t) if t < 6 else scene("B", t) if t < 12 else scene("C", t - 12) if t < 16 else scene("A", min(t, 20)))
    return f


class LC:
    def __init__(s, fringe): s.q = .3 * np.random.default_rng(0).normal(size=(2, H, W)).astype(np.float32); s.fr = fringe
    def step(s, p):
        if s.fr:
            b = blur(p, 1.5); gy, gx = np.gradient(b); m = np.hypot(gx, gy) + 1e-6; f = np.stack([gx * gx - gy * gy, 2 * gx * gy]) / m ** 2 * np.minimum(m * 25, 2.)
        else: f = np.stack([0 * p, 2.5 * p * p])                     # field axis at 45 degrees
        rest = np.array([.12, 0], np.float32)[:, None, None]
        for _ in range(4): s.q += .1 * (1.6 * lap(s.q) + s.q * (1 - (s.q ** 2).sum(0)) + f + rest)
        return np.clip(s.q[1] ** 2, 0, 1)                            # polarizers along the rest axis


class Developer:
    def __init__(s): s.d = np.ones((H, W), np.float32); s.ag = np.zeros((H, W), np.float32)
    def step(s, p):
        for _ in range(4):
            r = .5 * p * s.d * (1 - s.ag); s.d += .2 * lap(s.d) - 1.0 * r * .5 + .004 * (1 - s.d); s.ag += .25 * r - .006 * s.ag
        return np.clip(s.ag * 1.3, 0, 1)


class Liesegang:
    def __init__(s): s.a = np.zeros((H, W), np.float32); s.b = np.ones((H, W), np.float32); s.c = s.a.copy(); s.s = .01 * np.random.default_rng(0).random((H, W)).astype(np.float32)
    def step(s, p):
        for _ in range(8):
            s.a += .2 * lap(s.a) + .05 * (p > .6) * (2 - s.a) - .002 * s.a
            r = .05 * s.a * s.b; s.a -= r; s.b += .02 * lap(s.b) - r + .0015 * (1 - s.b); s.c += .1 * lap(s.c) + r
            pr = np.where((s.c > .35) | (s.s > .15), .15 * np.maximum(s.c - .05, 0), 0) ; s.c -= pr; s.s += pr - .003 * s.s
        return np.clip(s.s, 0, 1)


class EPaper:
    def __init__(s): s.x = np.full((H, W), .5, np.float32); s.last = s.x.copy(); s.left = np.zeros((H, W)); s.tgt = s.x.copy(); s.i = 0; s.mob = .75 + .5 * np.random.default_rng(0).random((H, W)).astype(np.float32)
    def step(s, p):
        s.i += 1
        if s.i % 6 == 1:                                             # the controller refreshes 5 times a second
            ch = (np.abs(p - s.last) > .12) & (s.left <= 0); s.tgt = np.where(ch, (p > .45) * 1., s.tgt); s.left = np.where(ch, 5, s.left); s.last = np.where(ch, p, s.last)
        on = s.left > 0; dr = np.where(on, np.sign(s.tgt - .5), 0) * .13 * s.mob
        s.x = np.clip(s.x + dr * (.35 + 2.6 * s.x * (1 - s.x)), 0, 1).astype(np.float32); s.left = s.left - on
        return s.x


class Sensor:
    def __init__(s): s.q = np.zeros((H, W), np.float32)
    def step(s, p):
        s.q = s.q * .25 + p ** 2.2 * 3.0
        for _ in range(60):
            o = np.maximum(s.q - 1, 0) * .5; s.q = s.q - o; s.q[1:] += .5 * o[:-1]; s.q[:-1] += .5 * o[1:]
        return np.clip(s.q, 0, 1)


class Frost:
    """Reiter's snowflake automaton on a hex grid stored skew-free (odd rows shifted half a cell), plus melting by light."""
    def __init__(s): r = np.random.default_rng(0); s.r = r; s.s = np.full((H, W), .45, np.float32); s.ice = r.random((H, W)) < .0006; s.s[s.ice] = 1
    def nb(s, a):
        e = np.arange(H)[:, None] % 2 == 0; L, R = np.roll(a, 1, 1), np.roll(a, -1, 1); up, dn = np.roll(a, 1, 0), np.roll(a, -1, 0)
        return [L, R, up, dn, np.where(e, np.roll(up, 1, 1), np.roll(up, -1, 1)), np.where(e, np.roll(dn, 1, 1), np.roll(dn, -1, 1))]
    def step(s, p):
        for _ in range(2):
            rec = s.ice | np.any(s.nb(s.ice), 0); u = np.where(rec, 0, s.s); v = np.where(rec, s.s, 0)
            u = u + .5 * (sum(s.nb(u)) / 6 - u) + .02 * (.45 - u) * ~rec; s.s = u + v + np.where(rec, .0015, 0)
            hot = p > .4; s.s = np.where(hot, s.s - .06 * (s.s > .45), s.s); s.s = np.minimum(s.s, 1.6)
            new = ~hot & (s.r.random((H, W)) < 2e-6); s.s = np.where(new, 1., s.s); s.ice = s.s >= 1
        return np.clip(np.where(s.ice, .35 + .5 * (s.s - 1) / .6 + .15, .25 * s.s / .45 * .5), 0, 1).astype(np.float32)


class Swift:
    def __init__(s):
        s.u = .1 * np.random.default_rng(0).normal(size=(H, W)); k = lambda n: 2 * np.pi * np.fft.fftfreq(n); k0 = 2 * np.pi / 9
        k2 = (k(H)[:, None] ** 2 + k(W)[None] ** 2) / k0 ** 2; s.den = 1 + .5 * (1 - k2) ** 2
    def step(s, p):
        r = -.35 + 1.1 * p
        for _ in range(2): s.u = np.fft.ifft2(np.fft.fft2(s.u + .5 * (r * s.u + .6 * s.u ** 2 - s.u ** 3)) / s.den).real
        s.u += .002 * np.random.default_rng(int(1e6 * abs(s.u[0, 0])) % 9999).normal(size=(H, W)); return np.clip(.5 + .45 * s.u, 0, 1).astype(np.float32)


MODELS = dict(lc_electrode=lambda: LC(0), lc_fringe=lambda: LC(1), developer=Developer, liesegang=Liesegang, epaper=EPaper, sensor=Sensor, frost=Frost, swift=Swift)


# Round 2: ONE retry per idea that failed or misbehaved in round 1. Same limits; changes chosen from the round 1 stills, before running.
class LC2(LC):                                                       # weaker rest and field, slower: ghosts should last longer
    def step(s, p):
        if s.fr:
            b = blur(p, 1.5); gy, gx = np.gradient(b); m = np.hypot(gx, gy) + 1e-6; f = np.stack([gx * gx - gy * gy, 2 * gx * gy]) / m ** 2 * np.minimum(m * 25, 2.) * (m > .01)
        else: f = np.stack([0 * p, .5 * p * p])
        rest = np.array([.02 if s.fr else .15, 0], np.float32)[:, None, None]
        for _ in range(2): s.q += .1 * (1.0 * lap(s.q) + s.q * (1 - (s.q ** 2).sum(0)) + f + rest)
        return np.clip(s.q[1] ** 2, 0, 1)


class Developer2(Developer):                                         # developer used up faster, spreads wider, returns slower: stronger edges
    def step(s, p):
        for _ in range(6):
            r = .5 * p * s.d ** 2 * (1 - s.ag); s.d = np.clip(s.d + .24 * lap(s.d) - 2.0 * r + .004 * (1 - s.d), 0, 1); s.ag += .5 * r - .004 * s.ag
        return np.clip(s.ag * 2.2, 0, 1)


class Liesegang2(Liesegang):                                         # precipitation slower than spreading, so bands can be wider than a pixel
    def step(s, p):
        for _ in range(8):
            s.a += .2 * lap(s.a) + .05 * (p > .6) * (2 - s.a) - .002 * s.a
            r = .05 * s.a * s.b; s.a -= r; s.b += .02 * lap(s.b) - r + .0015 * (1 - s.b); s.c += .2 * lap(s.c) + r
            pr = np.where((s.c > .35) | (s.s > .05), .02 * np.maximum(s.c - .05, 0), 0); s.c -= pr; s.s += pr - .003 * s.s
        return np.clip(s.s, 0, 1)


class Sensor2(Sensor):                                               # overflow travels much further
    def step(s, p):
        s.q = s.q * .5 + p ** 2.2 * 4.0
        for _ in range(500):
            o = np.maximum(s.q - 1, 0) * .5; s.q = s.q - o; s.q[1:] += .5 * o[:-1]; s.q[:-1] += .5 * o[1:]
        return np.clip(s.q, 0, 1)


class Frost2(Frost):                                                 # melts where lighter than its surroundings, not above a fixed level
    def step(s, p): return super().step(np.where(p > blur(p, 25) + .08, 1., 0.))


MODELS2 = dict(lc_electrode2=lambda: LC2(0), lc_fringe2=lambda: LC2(1), developer2=Developer2, liesegang2=Liesegang2, sensor2=Sensor2, frost2=Frost2)


def features(cl):
    lag = [0 * cl[0] for _ in range(3)]; out = []
    for p in cl:
        lag = [l + a * (p - l) for l, a in zip(lag, (.3, .08, .02))]; b = [blur(p, s) for s in (2, 6, 18)]
        gy, gx = np.gradient(blur(p, 1)); F = [p, *lag, *b, blur(lag[1], 2), blur(lag[2], 6), np.hypot(gx, gy) * 5, np.abs(p - lag[0]), np.abs(p - lag[1]), blur((p > .6) * 1., 2), (p > .45) * 1., gaussian_filter(p, (18, 1)), p * p, lag[1] ** 2, b[0] ** 2]
        out.append(np.stack(F + [1 + 0 * p], -1).reshape(-1, len(F) + 1)[::7])
    return out


def fit(F, O):
    tr = [i for i in range(60, 600) if (i // 15) % 2 == 0]; te = [i for i in range(60, 600) if (i // 15) % 2]
    A = sum(F[i].T @ F[i] for i in tr); b = sum(F[i].T @ O[i].reshape(-1)[::7] for i in tr); w = np.linalg.solve(A + 1e-3 * np.eye(len(A)), b)
    y = np.concatenate([O[i].reshape(-1)[::7] for i in te]); e = np.concatenate([F[i] @ w for i in te]) - y; return 1 - (e ** 2).mean() / y.var()


def main(names):
    ca, cb, cc = clip("A"), clip("C"), None; F = features(ca); rows = []; keep = {}
    for n in names:
        t = time.time(); m, m2, mx = {**MODELS, **MODELS2}[n](), {**MODELS, **MODELS2}[n](), {**MODELS, **MODELS2}[n]()
        O = [m.step(p).copy() for p in ca]; ms = 1000 * (time.time() - t) / len(ca); O2 = [m2.step(p).copy() for p in cb[:8 * FPS + 1]]; OX = [mx.step(scene("C", i / FPS % 4)).copy() for i in range(5 * FPS)]
        sd = np.array([o.std() for o in O]); med = np.median(sd[60:]); rms = lambda a, b: float(np.sqrt(((a - b) ** 2).mean()))
        R2 = fit(F, O); alive = sd[60:].min() / med; mem = rms(O[8 * FPS], O2[8 * FPS]) / med; mem0 = rms(O[6 * FPS - 1], O2[6 * FPS - 1]) / med; fol = rms(O[5 * FPS - 1], OX[-1]) / med
        still = [rms(O[i], O[i - 15]) / med for i in (21 * FPS, 26 * FPS - 1)]
        print(f"{n:13} FILTER {100 * R2:5.1f}% {'ok ' if R2 < .8 else 'FAIL'} | ALIVE {alive:.2f} {'ok ' if alive > .25 else 'FAIL'} | MEMORY {mem:.2f} (at the join {mem0:.2f}) {'ok ' if mem > .1 else 'FAIL'} | FOLLOWS {fol:.2f} {'ok ' if fol > .5 else 'FAIL'} | STILL change per half second: {still[0]:.3f} after 1 s, {still[1]:.3f} after 6 s | {ms:.0f} ms", flush=True)
        keep[n] = O
        pr = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "gray", "-s", f"{2 * W}x{H}", "-r", str(FPS), "-i", "-", "-vf", "scale=iw*2:ih*2:flags=neighbor", "-pix_fmt", "yuv420p", "-crf", "16", f"{OUT}/{n}.mp4"], stdin=subprocess.PIPE)
        for p, o in zip(ca, O): pr.stdin.write((255 * np.hstack([p, o])).clip(0, 255).astype(np.uint8).tobytes())
        pr.stdin.close(); pr.wait()
    ts = (2.5, 5.5, 6.7, 11, 13, 15.5, 16.7, 25.9)
    Image.fromarray((255 * np.vstack([np.hstack([o[min(int(t * FPS), len(o) - 1)] for t in ts]) for o in [ca, *keep.values()]])).clip(0, 255).astype(np.uint8)).save(f"{OUT}/sheet{'_' + names[0] if len(names) < len(MODELS) else ''}.png")


if __name__ == "__main__": main(sys.argv[1:] or list(MODELS)); sys.argv[1:] or main(list(MODELS2))
