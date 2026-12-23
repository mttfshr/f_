"""plan_checks.py -- checks behind plan.md, 2026-12-22, Claude, offline NumPy. Nothing in Max.
The planned layer: 640 x 360 grid, elasticity K = 4 texels^2 at Scale 1, blur 3 texels (radius 9), edges clamped (not wrapped), 6 time units per
second of real time split over 8 steps, each step capped at 1.7 / (8 K + 9). Force form: ideas/picture_materials_followup.py lcstep.
Force: field x min(12.5 m, 1), which at field 2 is lc_fringe2 exactly; the follow-up used 25 m.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow python3 .specify/f_lc_panel/spike/plan_checks.py <limits|memory|ghost|stable|lights|grain>
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../ideas"))
import picture_materials_spike as S
import numpy as np
from scipy.ndimage import correlate1d, zoom
from PIL import Image
GW, GH = 640, 360
R = 9; k = np.arange(-R - 1, R + 2); w = np.where(np.abs(k) <= R, np.exp(-k ** 2 / (2 * 3. ** 2)), 0); w /= w.sum()
KB = w[1:-1].astype(np.float32); d = np.zeros(2 * R + 3); d[1:-1] = (w[:-2] - w[2:]) / 2; d[0] = -w[1] / 2; d[-1] = w[-2] / 2   # central difference of the blur
KD = d.astype(np.float32); up = lambda p: zoom(p, 2, order=1, mode="nearest", grid_mode=True).astype(np.float32); down = lambda a: a.reshape(GH // 2, 2, GW // 2, 2).mean((1, 3))


def force(p, field=2., thr=.01, ramp=12.5):
    c = lambda a, ke, ax: correlate1d(a, ke, axis=ax, mode="nearest")
    gx, gy = c(c(p, KD, 1), KB, 0) * 2, c(c(p, KB, 1), KD, 0) * 2       # brightness per 1/180 of the height
    m = np.hypot(gx, gy) + 1e-6
    return (np.stack([gx * gx - gy * gy, 2 * gx * gy]) / m ** 2 * np.minimum(m * ramp, 1) * field * (m > thr)).astype(np.float32)


def lap(q, wrap=False):
    e = np.pad(q, ((0, 0), (1, 1), (1, 1)), mode="wrap" if wrap else "edge"); return e[:, 1:-1, 2:] + e[:, 1:-1, :-2] + e[:, 2:, 1:-1] + e[:, :-2, 1:-1] - 4 * q


def frame(q, f, rest=.02, K=4., sec=1 / 30, n=8, wrap=False, cap=True, dt=None):
    h = dt or 6 * min(sec, .1) / n; h = np.float32(min(h, 1.7 / (8 * K + 9)) if cap else h); g = f.copy(); g[0] += rest
    for _ in range(n): q = q + h * (np.float32(K) * lap(q, wrap) + q * (1 - (q ** 2).sum(0)) + g)
    return q


def start(seed=0): return np.kron(.3 * np.random.default_rng(seed).normal(size=(2, GH // 2, GW // 2)), np.ones((1, 2, 2))).astype(np.float32)
look = lambda q, a=0.: np.clip((q[1] * np.cos(2 * a) - q[0] * np.sin(2 * a)) ** 2, 0, 1)


def limits(ramp=12.5):
    ca, cb = S.clip("A"), S.clip("C"); F = S.features(ca); med = None; rms = lambda a, b: float(np.sqrt(((a - b) ** 2).mean()))
    def play(c, keep=None):
        q = start(); o = []
        for i, p in enumerate(c): q = frame(q, force(up(p), ramp=ramp)); o.append(down(look(q)).astype(np.float32))
        return o
    O = play(ca); O2 = play(cb[:241]); OX = play([S.scene("C", i / 30 % 4) for i in range(150)]); sd = np.array([o.std() for o in O]); med = np.median(sd[60:])
    print(f"limits, planned layer, ramp {ramp}: FILTER {100 * S.fit(F, O):.1f}% (<80) ALIVE {sd[60:].min() / med:.2f} (>.25) MEMORY {rms(O[240], O2[240]) / med:.2f} (>.10) FOLLOWS {rms(O[149], OX[-1]) / med:.2f} (>.5)", flush=True)


def memory():
    """The spike's MEMORY limit (over .10) for one difference at a time between the spike's two force forms and the planned layer."""
    rms = lambda a, b: float(np.sqrt(((a - b) ** 2).mean())); ca, cb = S.clip("A"), S.clip("C")
    def go(step, st, lk):
        out = []
        for c in (ca, cb):
            q = st(); o = []
            for p in c[:300]: q = step(q, p); o.append(lk(q))
            out.append(o)
        med = np.median([o.std() for o in out[0][60:]]); return [round(rms(out[0][i], out[1][i]) / med, 3) for i in (179, 210, 240, 299)]
    import picture_materials_followup as P
    small = lambda: .3 * np.random.default_rng(0).normal(size=(2, S.H, S.W)).astype(np.float32); sl = lambda q: np.clip(q[1] ** 2, 0, 1)
    def spike2(q, p): m = S.LC2(1); m.q = q; m.step(p); return m.q
    print("memory at the join, 1 s, 2 s, 4 s after; spike lc_fringe2 (ramp to 2 at .08):", go(spike2, small, sl), flush=True)
    print("  320 grid, follow-up force (ramp to 2 at .04):", go(lambda q, p: P.lcstep(q, p, .02), small, sl), flush=True)
    for name, kw, fk in (("ramp 25", {}, dict(ramp=25.)), ("ramp 12.5", {}, dict(ramp=12.5)), ("ramp 12.5, wrapped edges", dict(wrap=True), dict(ramp=12.5)), ("ramp 25, field 1", {}, dict(field=1., ramp=25.)), ("ramp 12.5, rest .01", dict(rest=.01), dict(ramp=12.5))):
        print(f"  planned layer, {name}:", go(lambda q, p: frame(q, force(up(p), **fk), **kw), start, lambda q: down(look(q))), flush=True)


def ghost(rest):
    for fps in (30, 60):
        q = start()
        for i in range(6 * fps): q = frame(q, force(up(S.scene("B", 6 + i / fps))), rest, sec=1 / fps)
        c0 = look(q).std(); r0 = (q[1] ** 2).std(); z = 0 * q; half = raw = None
        for i in range(40 * fps):
            q = frame(q, z, rest, sec=1 / fps)
            if raw is None and (q[1] ** 2).std() < r0 / 2: raw = (i + 1) / fps
            if look(q).std() < c0 / 2: half = (i + 1) / fps; break
        print(f"ghost: rest {rest} at {fps} fps: half in {half} s on the clipped panel, {raw} s on the unclipped square (the follow-up's measure)", flush=True)


def stable():
    ca = S.clip("A")
    for K, field, sec, cap, n in ((1, 4, .1, 1, 8), (4, 2, 1 / 30, 1, 8), (4, 4, .1, 1, 8), (16, 4, .1, 1, 8), (16, 2, 1 / 60, 1, 8), (4, 4, 1 / 30, 0, 4), (4, 2, 1 / 30, 0, 4)):
        q = start()
        with np.errstate(all="ignore"):
            for i in range(200):
                f = force(up(ca[i + 120]), field); q = frame(q, f, K=float(K), sec=sec, cap=cap, n=n)
        h = 6 * min(sec, .1) / n; h = min(h, 1.7 / (8 * K + 9)) if cap else h; a = frame(q, f, K=float(K), cap=False, n=1, dt=h); b = frame(a, f, K=float(K), cap=False, n=1, dt=h)
        ch = np.abs(b - 2 * a + q).max()                               # large = values flipping back and forth from step to step
        print(f"stable: K {K} field {field} frame {sec * 1000:.0f} ms cap {cap} steps {n}: step {h:.4f} step x K {h * K:.3f} real speed {h * n / (6 * sec):.2f} finite {np.isfinite(q).all()} |q| max {np.sqrt((q ** 2).sum(0)).max():.2f} flip {ch:.4f}", flush=True)


def lights():
    Y, X = np.mgrid[0:GH, 0:GW]; X, Y = (X + .5) * 2, (Y + .5) * 2
    ss = lambda t: np.clip(t, 0, 1) ** 2 * (3 - 2 * np.clip(t, 0, 1))
    for period in (30.,):
        q = start(); O = []; shots = []
        for i in range(90 * 30):
            a = 2 * np.pi * i / 30 / period; cx, cy = 330 * np.cos(a), 150 * np.sin(a)
            p = np.maximum(ss((240 - np.hypot(X - 640 - cx, Y - 360 - cy)) / 100), ss((200 - np.hypot(X - 640 + cx, Y - 360 + cy)) / 100)).astype(np.float32)
            q = frame(q, force(p))
            if i % 15 == 0: O.append(look(q))
            if i % 540 == 539: shots.append(np.vstack([p, look(q), look(q, np.pi / 8)]))
        O = np.array(O); print(f"lights, orbit {period:.0f} s: contrast min {O[20:].std((1, 2)).min():.2f}, mean {O[20:].mean():.2f}, share brighter than .2 {(O[20:] > .2).mean():.2f}, change per half second {np.sqrt((np.diff(O[20:], axis=0) ** 2).mean()):.3f}", flush=True)
        Image.fromarray((255 * np.clip(np.hstack(shots), 0, 1)).astype(np.uint8)).save(f"{sys.argv[2]}/lights_{period:.0f}.png")


def grain():
    r = np.random.default_rng(1)
    for sd in (.02, .05, .1):
        for name, tap in (("one tap", 1), ("3 x 3 mean", 3)):
            n = (r.normal(size=(3 * GH, 3 * GW)) * sd).astype(np.float32) + .5
            p = n[1::3, 1::3] if tap == 1 else n.reshape(GH, 3, GW, 3).mean((1, 3))
            print(f"grain {sd} at 1080p, {name}: share of texels over Edge", {t: round(float((np.abs(force(p, 1, t)).sum(0) > 0).mean()), 3) for t in (.005, .01, .02, .04)}, flush=True)


if __name__ == "__main__": ghost(float(sys.argv[2])) if sys.argv[1] == "ghost" else limits(float(sys.argv[2])) if sys.argv[1] == "limits" and len(sys.argv) > 2 else globals()[sys.argv[1]]()
