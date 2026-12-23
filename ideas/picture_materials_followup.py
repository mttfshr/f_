"""picture_materials_followup.py -- the open questions of three specs (f_lc_panel, e-paper, frost), 2026-12-22, Claude, offline NumPy.
Same clip and limits as picture_materials_spike.py. Extra limits, written before the first run:
  lc     L1 one dial (rest pull) must move the ghost time over at least a 4x range, monotonically.
         L2 the same settings at 2x the grid, scaled, must look the same: contrast and mean within 15%.
         L3 report the largest step that stays bounded with the field on.
  epaper E1 against REAL rivals (threshold then f_dynamics-style slew; hold at 5 frames a second then threshold; slew then threshold), best of a
         parameter grid, on the exact clip: the rival must leave more than 20% of the variance unexplained.
         E2 drive time must change how much ghost is left by at least 3x. E3 a full refresh removes at least 90% of the ghost.
  frost  F1 with a slowed drive picture, contrast stays over 25% of its median on the clip (it failed with the raw one).
         F2 on a still picture it must keep changing for 5 minutes with ice left standing (30 to 95% of the dark area), with ageing on.
Run: uv run --no-project --with numpy --with scipy --with pillow python3 ideas/picture_materials_followup.py [lc epaper frost]
"""
import sys
import picture_materials_spike as S
from picture_materials_spike import *


def video(name, frames, left):
    h, w = frames[0].shape
    pr = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "gray", "-s", f"{2 * w}x{h}", "-r", str(FPS), "-i", "-", "-vf", "scale=1280:-2:flags=neighbor", "-pix_fmt", "yuv420p", "-crf", "16", f"{OUT}/{name}.mp4"], stdin=subprocess.PIPE)
    for a, b in zip(left, frames): pr.stdin.write((255 * np.hstack([a, b])).clip(0, 255).astype(np.uint8).tobytes())
    pr.stdin.close(); pr.wait()


def lcstep(q, p, rest, field=2., K=1.0, dt=.1, n=2, thr=.01, px=1.):
    b = blur(p, 1.5 * px); gy, gx = np.gradient(b); gx, gy = gx * px, gy * px; m = np.hypot(gx, gy) + 1e-6
    f = np.stack([gx * gx - gy * gy, 2 * gx * gy]) / m ** 2 * np.minimum(m * 25, 1) * field * (m > thr); f[0] += rest
    for _ in range(n): q = q + dt * (K * lap(q) + q * (1 - (q ** 2).sum(0)) + f)
    return q


def lc():
    ca = clip("A"); flat = 0 * ca[0] + .3
    print("LC ghost: gravel for 6 s, then a flat picture; seconds until contrast drops to half, and to 10%")
    for rest in (.003, .01, .02, .05, .12, .3):
        q = .3 * np.random.default_rng(0).normal(size=(2, H, W)).astype(np.float32)
        for i in range(180): q = lcstep(q, scene("B", 6 + i / FPS), rest)
        c0 = (q[1] ** 2).std(); t = []
        for i in range(60 * FPS):
            q = lcstep(q, flat, rest); t.append((q[1] ** 2).std() / c0)
        t = np.array(t); f = lambda v: (np.argmax(t < v) / FPS if (t < v).any() else 99)
        print(f"  rest {rest}: half {f(.5):5.1f} s, tenth {f(.1):5.1f} s")
    for field in (.5, 1, 2, 4):
        q = .3 * np.random.default_rng(0).normal(size=(2, H, W)).astype(np.float32)
        for i in range(600): q = lcstep(q, ca[i], .02, field)
        print(f"  field {field}: at 20 s contrast {(q[1] ** 2).std():.3f}, |q| max {np.sqrt((q ** 2).sum(0)).max():.2f}")
    for dt, K in ((.1, 1), (.2, 1), (.24, 1), (.3, 1), (.1, 2), (.1, 2.4), (.05, 4)):
        q = .3 * np.random.default_rng(0).normal(size=(2, H, W)).astype(np.float32)
        with np.errstate(all="ignore"):
            for i in range(240): q = lcstep(q, ca[i + 120], .02, 2., K, dt)
        hf = float(np.abs(lap(q[1])).mean() / (np.abs(q[1]).mean() + 1e-9)); print(f"  step {dt} K {K} (dt K = {dt * K:.2f}): finite {np.isfinite(q).all()}, |q| max {np.nanmax(np.sqrt((q ** 2).sum(0))):.2f}, texel roughness {hf:.2f}")
    r = []
    for s in (1, 2):                                      # twice the grid: K x4 in texels, substeps up to hold dt K
        q = np.kron(.3 * np.random.default_rng(0).normal(size=(2, H, W)).astype(np.float32), np.ones((1, s, s), np.float32)); o = []
        for i in range(360):
            q = lcstep(q, np.kron(ca[i + 60], np.ones((s, s), np.float32)), .02, 2., s * s, .1 / (2 if s == 2 else 1), 2 * (2 if s == 2 else 1), px=s); o.append(q[1] ** 2)
        r.append([np.mean([x.std() for x in o[60:]]), np.mean([x.mean() for x in o[60:]])])
    print("  grid 1x vs 2x: contrast, mean", np.round(r, 3).tolist(), "ratio", np.round(np.array(r[1]) / r[0], 2).tolist())


class EP(EPaper):
    def __init__(s, pulses=5, grain=.5, every=6): super().__init__(); s.pu, s.ev = pulses, every; s.mob = 1 - grain / 2 + grain * np.random.default_rng(0).random((H, W)).astype(np.float32)
    def step(s, p, flash=False):
        s.i += 1
        if flash: s.tgt = (p > .45) * 1.; s.x = s.tgt.astype(np.float32).copy(); s.last = p.copy(); s.left[:] = 0
        elif s.i % s.ev == 1:
            ch = (np.abs(p - s.last) > .12) & (s.left <= 0); s.tgt = np.where(ch, (p > .45) * 1., s.tgt); s.left = np.where(ch, s.pu, s.left); s.last = np.where(ch, p, s.last)
        on = s.left > 0; s.x = np.clip(s.x + np.where(on, np.sign(s.tgt - .5), 0) * .13 * s.mob * (.35 + 2.6 * s.x * (1 - s.x)), 0, 1).astype(np.float32); s.left = s.left - on; return s.x


def epaper():
    ca = clip("A"); ix = range(60, 600, 3)
    def r2(A, B):
        a, b = np.stack([A[i] for i in ix]).ravel(), np.stack([B[i] for i in ix]).ravel(); return np.corrcoef(a, b)[0, 1] ** 2
    for grain in (0, .5):
        m = EP(5, grain); O = [m.step(p).copy() for p in ca]; best = {}
        for a in (1, .5, .2, .08, .03):
            for r in (1, .5, .2, .08, .03, .01, .003):
                v, vt = ca[0] * 0 + .5, ca[0] * 0 + .5; A, B = [], []
                for p in ca:
                    t = (p > .45) * 1.; vt = vt + np.where(t > vt, a, r) * (t - vt); v = v + np.where(p > v, a, r) * (p - v); A.append(vt.astype(np.float32)); B.append((v > .45).astype(np.float32))
                for k, X_ in (("threshold then slew", A), ("slew then threshold", B)): best[k] = max(best.get(k, (0,)), (r2(O, X_), a, r))
        best["hold 5 per second"] = (r2(O, [(ca[i // 6 * 6] > .45) * 1. for i in range(len(ca))]),)
        print(f"EPAPER grain {grain}: best rivals (share explained, attack, release):", {k: tuple(round(float(x), 3) for x in v) for k, v in best.items()})
        if not grain: video("epaper_smooth", O, ca)
    for pu in (1, 2, 3, 5, 8, 12):
        m = EP(pu, .5); [m.step(scene("B", 6 + i / FPS)) for i in range(180)]; blk = 0 * ca[0]
        for i in range(60): o = m.step(blk).copy()
        print(f"  drive {pu} pulses: ghost left 2 s after a cut to black, contrast {o.std():.3f}, mean {o.mean():.3f}; after a full refresh {m.step(blk, True).std():.3f}")


class F3(S.Frost):
    """Ice with an age: cells sublimate after `life` steps (0 = never). The drive picture arrives blurred and slowed."""
    def __init__(s, lag=.03, bl=4, life=0, seeds=2e-6): super().__init__(); s.lag, s.bl, s.life, s.seeds = lag, bl, life, seeds; s.d = None; s.age = np.zeros((H, W), np.float32); s.j = .5 + s.r.random((H, W)).astype(np.float32)
    def step(s, p):
        b = blur(p, s.bl); s.d = b if s.d is None else s.d + s.lag * (b - s.d); hot = s.d > blur(s.d, 25) + .06
        for _ in range(2):
            nb = np.any(s.nb(s.ice), 0); rec = s.ice | nb; u = np.where(rec, 0, s.s); v = np.where(rec, s.s, 0)
            u = u + .5 * (sum(s.nb(u)) / 6 - u) + .02 * (.45 - u) * ~rec; s.s = np.minimum(u + v + np.where(rec, .0015, 0), 1.6); s.s = np.where(hot & (s.s > .45), s.s - .06, s.s)
            new = ~hot & (s.r.random((H, W)) < s.seeds); s.s = np.where(new, 1., s.s); s.ice = s.s >= 1; s.age = np.where(s.ice, s.age + 1, 0)
            if s.life: gone = s.age > s.life * s.j2(); s.s = np.where(gone, .1, s.s); s.ice &= ~gone; s.age = np.where(gone, 0, s.age)
        return np.clip(np.where(s.ice, .5 + .5 * (s.s - 1) / .6, .25 * s.s / .45 * .5), 0, 1).astype(np.float32)
    def j2(s):
        if not hasattr(s, "k"): s.k = np.clip(1 + 1.6 * blur(s.r.normal(size=(H, W)).astype(np.float32), 14) * 14, .4, 1.8)
        return s.k


def frost():
    ca = clip("A")
    for lag, bl in ((1, 0.01), (1, 6), (.1, 6), (.03, 6), (.01, 6), (.01, 14)):
        m = F3(lag, bl); O = [m.step(p).copy() for p in ca]; sd = np.array([o.std() for o in O]); ice = [np.mean(o >= .5) for o in O]
        print(f"FROST lag {lag} blur {bl}: lowest contrast / median {sd[60:].min() / np.median(sd[60:]):.2f}; ice at 5, 11, 15, 20, 26 s: {[round(100 * float(ice[int(t * FPS) - 1])) for t in (5, 11, 15, 20, 26)]}%")
        if lag == .01 and bl == 6: video("frost_slow", O, ca)
    st = scene("A", 2.5)
    for life in (0, 600, 1500, 4000):
        m = F3(1, 4, life, 2e-6 if not life else 6e-6); rec = []; O = []
        for i in range(5 * 60 * FPS):
            o = m.step(st)
            if i % 900 == 899: rec.append((round(100 * float(np.mean(o >= .5))), round(float(np.sqrt(((o - prev) ** 2).mean()) / o.std()), 3)))
            if i % 900 == 884: prev = o.copy()
            if life == 1500 and i % 3 == 0 and i < 2700: O.append(o.copy())
        print(f"FROST still picture, life {life} steps: (ice %, change in half a second) every 30 s: {rec}")
        if O: video("frost_ageing", O, [st] * len(O)); Image.fromarray((255 * np.hstack(O[200::230])).astype(np.uint8)).save(f"{OUT}/frost_ageing.png")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["lc", "epaper", "frost"]: globals()[k]()
