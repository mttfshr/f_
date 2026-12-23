"""Does real-world video noise erase the ghosts, and what stops it? 2026-12-22, Claude, offline. 1080p, Drive 5, Rate 5, no grain.
Test: the panel shows a bird frame, then the picture cuts to flat dark gray (0.2) carrying noise, for 10 s. A clean cut leaves the ghost standing.
Noise: per texel; coarse (blurred 2 and 4 px); "webcam" = noise at 640 x 360, H.264, enlarged; "low bitrate" = noise at 1080p squeezed by H.264.
Ways to read the picture: raw; 3 x 3 mean (plan P-8); 3 x 3 taps spread 2, 4 or 6 px apart; "wait" = a texel answers only if two updates in a row
show the change, in the same direction (its place is kept as a negative count of pushes left, so no new texture).
LIMITS, written before the first run:
  N1 ghost after 10 s at least 80% of the clean one.   N2 under 0.5% of texels answer per update once settled (last 5 s).
  N3 real motion still marks the panel: on the clean bird footage, share of gray texels within 25% of the 3 x 3 version's.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 .specify/f_epaper/spike/video_noise.py [test clip]
"""
import os, sys, subprocess
sys.path.insert(0, "scratch/experiments/look")
import numpy as np
from numba import njit, prange
from scipy.ndimage import gaussian_filter
from real_clip import Out, read, grid2
W, H, B = 1920, 1080, np.float32(np.sqrt(2.6))


@njit(parallel=True, fastmath=True)
def taps(p, d):
    if d == 0: return p.copy()
    o = np.empty_like(p); h, w = p.shape
    for j in prange(h):
        for i in range(w):
            s = 0.
            for a in (-d, 0, d):
                for b in (-d, 0, d): s += p[min(max(j + a, 0), h - 1), min(max(i + b, 0), w - 1)]
            o[j, i] = s / 9
    return o


@njit(parallel=True, fastmath=True)
def step(x, t, left, last, p, n, due, drive, wait):
    c = 0
    for j in prange(x.shape[0]):
        for i in range(x.shape[1]):
            l = left[j, i]
            if l > 0:
                use = l if (due and l <= 2) else min(l, n); T = np.tanh(B * .13 * use) * (1. if t[j, i] > .5 else -1.); u = B * (x[j, i] - .5); x[j, i] = min(max(.5 + (u + T) / (1 + u * T) / B, 0.), 1.); left[j, i] = l - use
            if due and left[j, i] <= 1e-4:
                d = p[j, i] - last[j, i]; s = (1. if d > 0 else -1.) if abs(d) > .12 else 0.
                if s == 0: left[j, i] = 0.
                elif not wait or left[j, i] == -1.5 - .5 * s: t[j, i] = 1. if p[j, i] > .45 else 0.; left[j, i] = drive; last[j, i] = p[j, i]; c += 1   # -2 = was up, -1 = was down
                else: left[j, i] = -1.5 - .5 * s
    return c / x.size


READ = {"raw": (0, 0), "3x3": (1, 0), "3x3 spread 2": (2, 0), "spread 4": (4, 0), "spread 6": (6, 0), "wait": (0, 1), "3x3 + wait": (1, 1), "spread 4 + wait": (4, 1)}


def codec(frames, w, h, args):
    f = "scratch/experiments/look/_n.mp4"; e = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "gray", "-s", f"{w}x{h}", "-r", "30", "-i", "-", "-pix_fmt", "yuv420p", *args, f], stdin=subprocess.PIPE)
    for a in frames: e.stdin.write((255 * a).clip(0, 255).round().astype(np.uint8).tobytes())
    e.stdin.close(); e.wait(); r = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-i", f, "-vf", f"scale={W}:{H}:flags=bicubic", "-f", "rawvideo", "-pix_fmt", "gray", "-"], stdout=subprocess.PIPE)
    while len(b := r.stdout.read(W * H)) == W * H: yield np.frombuffer(b, np.uint8).reshape(H, W).astype(np.float32) / 255
    os.remove(f)


def noise(kind, secs=10):
    r = np.random.default_rng(3); n = secs * 30; g = lambda h, w: r.standard_normal((h, w), np.float32)
    def soft(sd, s):
        for _ in range(0, n, 6): a = gaussian_filter(g(H, W), s) if s else g(H, W); yield .2 + sd * a / a.std()          # only update frames matter
    if kind == "clean": return (np.full((H, W), .2, np.float32) for _ in range(0, n, 6))
    if kind.startswith("webcam"): sd = float(kind.split()[1]); return (f for i, f in enumerate(codec((.2 + sd * g(360, 640) for _ in range(n)), 640, 360, ["-crf", "26"])) if i % 6 == 0)
    if kind == "low bitrate": return (f for i, f in enumerate(codec((.2 + .1 * g(H, W) for _ in range(n)), W, H, ["-b:v", "4M", "-preset", "fast"])) if i % 6 == 0)
    sd, s = map(float, kind.split()[1:]); return soft(sd, s)


def test():
    bird = next(read(W, H)); clean = {}
    for kind in ("clean", "grain .06 0", "grain .06 2", "grain .06 4", "grain .1 2", "webcam .06", "webcam .12", "low bitrate"):
        S = {}; ans = {k: [] for k in READ}; sd = []
        for k, (d, w) in READ.items(): q = taps(bird, d); t = (q > .45).astype(np.float32); S[k] = [t.copy(), t, 0 * t, q.copy()]
        for p in noise(kind):
            sd.append(p.std()); P = {d: taps(p, d) for d in {d for d, _ in READ.values()}}
            for k, (d, w) in READ.items(): ans[k].append(step(*S[k], P[d], 6., True, 5., w))
        out = []
        for k in READ:
            step(*S[k], P[READ[k][0]], 6., False, 5., READ[k][1]); g = S[k][0].std(); clean.setdefault(k, g); a = 100 * np.mean(ans[k][25:]); keep = g / clean[k]; out.append(f"{k}: {100 * keep:.0f}% {a:.2f}% {'ok' if keep >= .8 and a < .5 else 'FAIL'}")
        print(f"{kind:12} (noise reaching the panel {np.mean(sd):.3f}) ghost kept, answering: " + " | ".join(out), flush=True)
    S = {}; gray = {k: [] for k in READ}
    for i, p in enumerate(read(W, H)):
        if i >= 300: break
        for k, (d, w) in READ.items():
            q = taps(p, d) if i % 6 == 0 else p
            if k not in S: t = (q > .45).astype(np.float32); S[k] = [t.copy(), t, 0 * t, q.copy()]
            step(*S[k], q, 1., i % 6 == 0, 5., w)
            if i >= 60 and i % 30 == 0: gray[k].append(((S[k][0] > .1) & (S[k][0] < .9)).mean())
    r = np.mean(gray["3x3"]); print("N3 gray share on clean birds:", {k: f"{100 * np.mean(v):.1f}% {'ok' if abs(np.mean(v) / r - 1) < .25 else 'FAIL'}" for k, v in gray.items()}, flush=True)


def clip():
    """the 30 s test footage as a dark, noisy webcam would send it"""
    r = np.random.default_rng(5); src = (np.clip(p * .8 + .06 * r.standard_normal((360, 640), np.float32), 0, 1) for p in read(640, 360)); o = Out("epaper_noisy", W, H); S = {}; V = ("3x3", "spread 6", "spread 4 + wait"); sm = lambda a: a.reshape(540, 2, 960, 2).mean((1, 3))
    for i, p in enumerate(codec(src, 640, 360, ["-crf", "26"])):
        for k in V:
            d, w = READ[k]; q = taps(p, d) if i % 6 == 0 else p
            if k not in S: t = (q > .45).astype(np.float32); S[k] = [t.copy(), t, 0 * t, q.copy()]
            step(*S[k], q, 1., i % 6 == 0, 5., w)
        o.add(grid2(sm(p), *[sm(S[k][0]) for k in V]))
    o.end()


if __name__ == "__main__":
    for k in sys.argv[1:] or ["test", "clip"]: globals()[k]()
