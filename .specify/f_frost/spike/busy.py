"""Does the ice survive busy video when Slowness is low enough to play (0.1 to 0.4 s)? 2026-12-22, Claude, offline. Straight grid, 270 high, nothing in Max.
Footage (local, scratch/experiments/look): camera = Max's chickens, sunflower with a pan, dust; recut = the same, jumping to another place every half second;
handheld = Max's blading, bball, crashtest, dozer; made up = the first tests' clip, the one that wiped the ice out at Slowness 0.
LIMITS, written before the first run, from 4 s on:  S1 lowest contrast at least 25% of its median (story 1).  S2 never under 15% ice.
Each run first grows 15 s with no picture (added after the first try, where the ice was still growing in when measuring began). Limits unchanged.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 .specify/f_frost/spike/busy.py [table fixes touch clip]
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from play import *
import subprocess
def rows(f):
    r = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", f"{O}/{f}.mp4", "-vf", "scale=160:90:flags=area", "-f", "rawvideo", "-pix_fmt", "gray", "-"], capture_output=True).stdout; return np.frombuffer(r, np.uint8).reshape(-1, 90, 160).astype(np.float32) / 255
def recut(n, k=15, seed=2): r = np.random.default_rng(seed); return [int(j) for c in range(n // k) for s in [r.integers(0, n - k)] for j in range(s, s + k)]
def footage():
    a = rows("source"); return {"camera": a, "recut": a[recut(len(a))], "handheld": rows("handheld"), "made up": np.array(C.clip_frames())}
def run(clip, slow, top, thr=.06, k=3):
    f = F(top=top); f.thr = thr; [f.step(0 * clip[0]) for _ in range(450)]; lag(f, slow); sd, ice = [], []
    for i, p in enumerate(clip):
        f.step(p, k); ice.append((f.s >= 1).mean())
        if i >= 120 and i % 3 == 0: sd.append(f.view().std())
    return min(sd) / np.median(sd), min(ice[120:]), np.median(ice[120:])
def say(q, lo, md): return f"{q:.2f}, {100 * lo:.0f} ({100 * md:.0f})% {'ok' if q >= .25 and lo >= .15 else 'FAIL'}"
def fixes():
    for n, c in footage().items():
        for top in (.02, .005): print(f"{n:9} Slowness 0.2, top-up {top} | " + " | ".join(f"{m}: " + say(*run(c, .2, top, t, k)) for m, t, k in (("Melt .12", .12, 3), ("Melt .2", .2, 3), ("Growth 2", .06, 6), ("Melt .12, Growth 2", .12, 6))), flush=True)
def table():
    for n, c in footage().items():
        for top in (.02, .005):
            print(f"{n:9} top-up {top}: contrast low/median, ice lowest (median) | " + " | ".join(f"{x if x > .01 else 0} s: " + say(*run(c, x, top)) for x in (1.1, .4, .2, .1, 1e-3)), flush=True)
def touch():
    """play.py's light test at Slowness 0.2 s, for a bright and a dim light"""
    for thr in (.06, .09, .12, .2):
        for amp in (.9, .4):
            a, b = F(), F(); a.thr = b.thr = thr; lag(a, .2); lag(b, .2); D = []
            for i in range(600): [f.step(spots(i / 30, A)) for f in (a, b)]
            for i in range(600, 691):
                q = spots(i / 30, A); a.step(q); b.step(np.maximum(q, light(.89, .55, .12, amp)))
                p = a.view(); D.append(float(np.sqrt(((p - b.view()) ** 2).mean()) / p.std()))
            D = np.array(D); print(f"Melt {thr}, light {amp}: first seen {(np.argmax(D > .1) + 1) / 30 if (D > .1).any() else None} s, difference up to 3 s {100 * D.max():.0f}%", flush=True)
def clip():
    from real_clip import Out, grid2
    r = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", f"{O}/handheld.mp4", "-f", "rawvideo", "-pix_fmt", "gray", "-"], capture_output=True).stdout; big = np.frombuffer(r, np.uint8).reshape(-1, 540, 960); S = ((1.1, .06), (.2, .06), (.2, .12)); fs = []
    for sl, th in S: f = F(top=.01); f.thr = th; [f.step(np.zeros((90, 160), np.float32)) for _ in range(450)]; lag(f, sl); fs.append(f)
    o = Out("frost_busy", 1920, 1080)
    for p, small in zip(big, rows("handheld")): [f.step(small) for f in fs]; o.add(grid2(p / 255., *[label(f.view(), f"Slowness {a} s, Melt {b}") for f, (a, b) in zip(fs, S)]))
    o.end()
if __name__ == "__main__":
    for k in sys.argv[1:] or ["table", "fixes", "touch", "clip"]: globals()[k]()
