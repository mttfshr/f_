"""Sync loss as a signal with state (ideas/sync_loss_state.md): offline spike, 2026-12-22, Claude. Nothing run in Max.

MODEL. Horizontal: a second-order phase-locked loop stepped once per row (540 rows, 30 fps, state carried across
frames). State: E = pulse phase minus loop phase (in lines), v = the loop's learned rate. Detector
f = sin(2 pi (E + d)) / 2 pi, d = the shift of this row's pulse. E += delta - v - Kp f; v += Ki f, |v| <= R (the
oscillator's tuning range). Kp = 2 zeta wn, Ki = wn^2. A missing pulse gives f = 0 and v leaks to 0. The row is drawn
at offset -wrap(E) * width, linear interpolation, wrap-around. Vertical: the same loop once per frame, slower.
Brightness disturbance: d = Pull * (mean of the previous row's right eighth - its slow average), the video just before
the sync pulse leaking into it. Feedback takes that brightness from the output instead of the source.
Controls 0..1: grip (wn = 2.5e-4 * 12^g rad/row), damp (zeta = 0.1..1.3; 0.5 on the dial = 0.7), pull, detune
(delta = 0..8e-4 line/row), roll (vertical detune, 0..0.06 frame/frame), hit (a kick of phase and rate, both loops).

FROM MODEL MEMORY, NOT CHECKED: the PLL equations, sinusoidal detector, hold/pull-in behavior, TV sync separators.

## Sources
- ideas/sync_loss_state.md and ideas/media_artifacts_map.md (taste filter), read 2026-12-22. License: ours. Took: idea.
- Phase-locked loops and TV sync behavior: model memory, not checked. License: none. Took: formula.

AFTER THE FIRST RUN (limits and model unchanged): L3 MISSED at grip .5 (intermittent over 2% of the dial). Only the
clip's section 6 changed, Detune .30-.55 (never slipped) to .45-.63.

LIMITS (written before the first run, not changed afterwards):
 L1 still: nothing disturbed, |offset| < 0.1 px horizontally and vertically for 10 s at grip 0, .5, 1.
 L2 hit (0.25 line), damp .5: time until it stays within 1 px: 1.5 to 4 s at grip 0, <= 0.3 s at grip 1, ratio >= 10.
 L3 Detune dial at grip .5, pull .3 on source.mp4, 20 s: "intermittent" = 2% to 50% of frames slipping (some row
    more than 0.25 line off) in at least 2 separate bursts. That range is >= 15% of the dial, with a clean one below
    and a mostly slipping one above.
 L4 content: offsets (all rows, all frames, 20 s) from the two clips at the same settings correlate |r| < 0.3.
 L5 history: the same frozen frame after two different 5 s histories: offsets differ by > 1 px rms at its 1st frame.
 L6 bounded: 5 min at all 16 corners of grip, damp, pull, detune (feedback on, hits and dropouts): finite, rates in range.
 Playable (per move, against an untouched twin): rms picture difference 10% of the picture's std within 0.5 s,
 40% within 3 s.

Run from the repo root:
 PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/sync_loss_spike.py [measure] [clip]
"""
import sys, subprocess
import numpy as np
from numba import njit

sys.path.insert(0, "scratch/experiments/look")
W, H, FPS = 960, 540, 30
R, RV, DMAX, RMAX, LEAK = 3e-4, .03, 8e-4, .06, 1 / 3000
REST = dict(grip=.5, damp=.5, pull=0., detune=0., roll=0., feedback=False, drop=(0, 0))

def read(name):
    p = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-i", f"scratch/experiments/look/{name}.mp4", "-vf", f"scale={W}:{H}:flags=area,format=gray", "-f", "rawvideo", "-pix_fmt", "gray", "-"], stdout=subprocess.PIPE)
    out = []
    while len(b := p.stdout.read(W * H)) == W * H: out.append(np.frombuffer(b, np.uint8).reshape(H, W))
    return np.stack(out)

@njit
def rows(E, v, slow, b, off, delta, kp, ki, pull, d0, d1):
    """one frame of the horizontal loop; b = brightness before each row's pulse; off = offsets in lines"""
    for n in range(b.shape[0]):
        d = pull * (b[n] - slow); slow += (b[n] - slow) / 2160.
        if d0 <= n < d1: f = 0.; v -= v / 3000.
        else: f = np.sin(2 * np.pi * (E + d)) / (2 * np.pi)
        E += delta - v - kp * f; v = min(max(v + ki * f, -3e-4), 3e-4)
        E -= np.floor(E + .5); off[n] = -E
    return E, v, slow

def shift(img, off, roll):
    """row y shows picture row y + roll (vertical wrap), moved sideways by off[y] lines"""
    y = (np.arange(H) + roll * H) % H; y0 = y.astype(int); fy = (y - y0).astype(np.float32)[:, None]
    a = img[y0] * (1 - fy) + img[(y0 + 1) % H] * fy
    x = (np.arange(W) - off[:, None] * W) % W; x0 = x.astype(int) % W; fx = (x - np.floor(x)).astype(np.float32); i = np.arange(H)[:, None]
    return a[i, x0] * (1 - fx) + a[i, (x0 + 1) % W] * fx

class Sync:
    def __init__(s): s.E = s.v = s.Ev = s.vv = 0.; s.slow = s.slowv = None; s.prev = None; s.off = np.zeros(H); s.roll = 0.
    def hit(s, size=1., sign=1): s.E += .25 * size * sign; s.v = float(np.clip(s.v - .5 * R * size * sign, -R, R)); s.Ev += .12 * size * sign
    def frame(s, img, grip, damp, pull, detune, roll, feedback, drop, render=True):
        """img float 0..1 (540, 960); returns the picture (or None). Offsets are left in s.off (lines), s.roll (frames)"""
        src = s.prev if feedback and s.prev is not None else img
        right = src[:, -W // 8:].mean(1).astype(np.float64); b = np.roll(right, 1)
        if s.slow is None: s.slow, s.slowv = float(b.mean()), float(src[-H // 8:].mean())
        wn = 2.5e-4 * 12 ** grip; z = float(np.interp(damp, (0, .5, 1), (.1, .7, 1.3)))
        s.E, s.v, s.slow = rows(s.E, s.v, s.slow, b, s.off, DMAX * detune, 2 * z * wn, wn * wn, pull, drop[0], drop[1])
        bot = float(src[-H // 8:].mean()); d = .15 * pull * (bot - s.slowv); s.slowv += (bot - s.slowv) / 8
        wv = .05 * 6 ** grip; lost = drop[1] - drop[0] > H // 2
        f = 0. if lost else np.sin(2 * np.pi * (s.Ev + d)) / (2 * np.pi)
        if lost: s.vv *= .8
        s.Ev += RMAX * roll - s.vv - 2 * z * wv * f; s.vv = float(np.clip(s.vv + wv * wv * f, -RV, RV)); s.Ev -= np.floor(s.Ev + .5); s.roll = -s.Ev
        if not (render or feedback): return None
        s.prev = shift(img, s.off, s.roll); return s.prev

def F(a): return a.astype(np.float32) / 255

def offsets(clip, secs=20, s=None, **kw):
    """offsets in px for every row and frame (no picture)"""
    s = s or Sync(); c = dict(REST, **kw); out = []
    for i in range(int(secs * FPS)): s.frame(F(clip[i % len(clip)]) if c["feedback"] else clip[i % len(clip)] / 255., render=False, **c); out.append(s.off * W)
    return np.array(out), s

def bursts(x): return int((np.diff(np.r_[0, x.astype(int)]) == 1).sum())

def measure():
    A, B = read("source"), read("handheld"); Af = A / 255.
    flat = np.full((1, H, W), 128, np.uint8)
    print("L1 still")
    for g in (0, .5, 1):
        s = Sync(); m = 0
        for i in range(300): s.frame(A[i] / 255., render=False, **dict(REST, grip=g)); m = max(m, np.abs(s.off * W).max(), abs(s.roll * H))
        print(f"  grip {g}: max {m:.4f} px", "pass" if m < .1 else "MISS")
    print("L2 hit recovery, last time outside 1 px (horizontal; vertical in brackets)")
    def rec(g, damp=.5):
        s = Sync(); s.hit(); h = v = 0.
        for i in range(600):
            s.frame(A[0] / 255., render=False, **dict(REST, grip=g, damp=damp)); k = np.nonzero(np.abs(s.off * W) > 1)[0]
            if len(k): h = (i + (k[-1] + 1) / H) / FPS
            if abs(s.roll * H) > 1: v = (i + 1) / FPS
        return h, v
    T = {g: rec(g) for g in (0, .25, .5, .75, 1)}
    for g, (h, v) in T.items(): print(f"  grip {g}: {h:.2f} s [{v:.2f} s]")
    print(f"  ratio {T[0][0] / T[1][0]:.1f}", "pass" if 1.5 <= T[0][0] <= 4 and T[1][0] <= .3 and T[0][0] / T[1][0] >= 10 else "MISS")
    print("  damping at grip .5: " + ", ".join(f"damp {d} -> {rec(.5, d)[0]:.2f} s" for d in (0, .25, .5, 1)))
    print("L3 detune sweep, grip .5 pull .3 on source: slipping frames %, bursts")
    for pull, g in ((.3, .5), (0, .5), (.3, .2), (.3, .8)):
        D = np.arange(0, 1.001, .025); res = []
        for d in D:
            o, _ = offsets(A, 20, pull=pull, detune=d, grip=g); sl = np.abs(o).max(1) > W / 4; res.append((sl.mean(), bursts(sl)))
        inter = [d for d, (p, n) in zip(D, res) if .02 <= p <= .5 and n >= 2]
        frac = len(inter) * .025
        print(f"  pull {pull} grip {g}: intermittent at {[float(round(x, 3)) for x in inter]} = {100 * frac:.0f}% of dial" + ((" pass" if frac >= .15 else " MISS") if (pull, g) == (.3, .5) else ""))
        print("    " + " ".join(f"{d:.2f}:{100 * p:.0f}/{n}" for d, (p, n) in zip(D[::2], res[::2])))
    print("L4 content dependence: r between offsets from the two clips (20 s, first 3 s dropped)")
    for name, kw in (("pull .3", dict(pull=.3)), ("pull .7", dict(pull=.7)), ("pull .7 grip 1", dict(pull=.7, grip=1)), ("pull .5 feedback", dict(pull=.5, feedback=True)), ("pull .3 detune .4", dict(pull=.3, detune=.4))):
        a, _ = offsets(A, **kw); b, _ = offsets(B, **kw); a, b = a[90:], b[90:]; r = np.corrcoef(a.ravel(), b.ravel())[0, 1]
        print(f"  {name:20} r = {r:+.2f} | rms offset {np.sqrt((a * a).mean()):.1f} / {np.sqrt((b * b).mean()):.1f} px, max {np.abs(a).max():.0f}", "pass" if abs(r) < .3 else "MISS")
    print("L5 history: frozen frame 600 of source after 5 s of source vs 5 s of handheld")
    for name, kw in (("pull .3", dict(pull=.3)), ("pull .7", dict(pull=.7)), ("pull .7 grip 0", dict(pull=.7, grip=0.)), ("detune .4 pull .3", dict(detune=.4, pull=.3))):
        o = []
        for clip in (A, B):
            _, s = offsets(clip, 5, **kw); q, _ = offsets(A[600:601], 2, s=s, **kw); o.append(q)
        d = np.sqrt(((o[0] - o[1]) ** 2).mean(1))
        print(f"  {name:20} diff at frame 1: {d[0]:.1f} px, at 0.5 s: {d[14]:.1f}, at 2 s: {d[-1]:.2f}", "pass" if d[0] > 1 else "MISS")
    print("L6 bounded, 5 min per corner")
    bad = 0; C = A[::10] / 255.
    for k in range(16):
        g, dm, p, de = [(k >> j) & 1 for j in range(4)]; s = Sync(); vmax = 0
        for i in range(9000):
            if i % 45 == 0: s.hit(1, 1 if i % 90 else -1)
            fb = i % 300 == 0 or k in (5, 15)          # render feedback only now and then, always on two corners
            s.frame(C[i % len(C)], g, dm, float(p), float(de), float(de), fb, (100, 500) if i % 70 < 10 else (0, 0), render=False); vmax = max(vmax, abs(s.v) / R, abs(s.vv) / RV)
            if not np.isfinite(s.off).all() or np.abs(s.off).max() > .5: bad += 1; break
    print(f"  {bad} corners failed", "pass" if not bad else "MISS")
    print("Moves against an untouched twin (difference / picture std) on source from 8 s")
    def move(name, base, new=None, hit=False):
        a, b = Sync(), Sync(); D = []; ca = dict(REST, **base); cb = dict(ca, **(new or {}))
        for i in range(150, 240): p = F(A[i]); a.frame(p, **ca); b.frame(p, **ca)
        if hit: b.hit()
        for i in range(240, 331):
            p = F(A[i]); x = a.frame(p, **ca); y = b.frame(p, **cb); D.append(np.sqrt(((x - y) ** 2).mean()) / x.std())
        D = np.array(D); t = np.arange(1, 92) / FPS; first = t[np.argmax(D > .1)] if (D > .1).any() else 99
        print(f"  {name:34} seen {first:5.2f} s | 1 s {100 * D[29]:.0f}%, 3 s {100 * D[89]:.0f}%, peak by 3 s {100 * D[:90].max():.0f}%", "playable" if first <= .5 and D[:90].max() >= .4 else "no")
    move("Hit", {}, hit=True)
    move("Pull 0 to .3", {}, dict(pull=.3)); move("Pull 0 to .7", {}, dict(pull=.7)); move("Pull 0 to 1", {}, dict(pull=1.))
    move("Detune 0 to .3", {}, dict(detune=.3)); move("Detune 0 to .6", {}, dict(detune=.6))
    move("Roll 0 to .4", {}, dict(roll=.4)); move("Roll 0 to .8", {}, dict(roll=.8))
    move("Grip .5 to 0 (pull .7)", dict(pull=.7), dict(grip=0.)); move("Grip .5 to 1 (pull .7)", dict(pull=.7), dict(grip=1.))
    move("Damp .5 to 0 (pull .7)", dict(pull=.7), dict(damp=0.))
    move("Dropout rows 0-270 (clean)", {}, dict(drop=(0, 270))); move("Dropout rows 0-270 (detune .3)", dict(detune=.3), dict(drop=(0, 270)))
    move("Feedback on (pull .7)", dict(pull=.7), dict(feedback=True))
    print("Overlap: a fixed sine (30 px, 2.3 cycles/frame, 0.5 Hz) or fixed noise row offset")
    y = np.arange(H) / H
    sine = np.array([30 * np.sin(2 * np.pi * (2.3 * y + .5 * i / FPS)) for i in range(600)])
    print(f"  across clips r = 1.00 by construction, history difference 0.0 px; loop rows above: see L4, L5")
    for name, kw in (("pull .7", dict(pull=.7)), ("pull .7 damp 0", dict(pull=.7, damp=0.)), ("detune .6", dict(detune=.6))):
        o, _ = offsets(A, **kw); o = o[90:]; M = np.stack([np.sin(2 * np.pi * 2.3 * y), np.cos(2 * np.pi * 2.3 * y)], 1)
        step = np.abs(np.diff(o, axis=1)); step = step[step < W / 2]
        # best single travelling sine per frame: how much of the offset it explains
        k = np.fft.rfft(o - o.mean(1, keepdims=True), axis=1); P = np.abs(k) ** 2; top = (P.max(1) / np.maximum(P.sum(1), 1e-9)).mean()
        lum = A[90:600].astype(float)[:, :, -W // 8:].mean(2); r = np.corrcoef(o.ravel(), np.roll(lum - lum.mean(), 1, 1).ravel())[0, 1]
        print(f"  {name:16} row-to-row step 99th pct {np.percentile(step, 99):.2f} px | one spatial frequency holds {100 * top:.0f}% (sine 100%) | r with current row brightness {r:+.2f}")
    print("Cost: 540 loop steps per frame plus one row-shift pass")
    import time
    s = Sync(); b = np.random.rand(H); off = np.zeros(H); t = time.perf_counter()
    for i in range(3000): rows(0., 0., .5, b, off, 1e-4, 2e-3, 1e-6, .3, 0, 0)
    print(f"  compiled loop {1e6 * (time.perf_counter() - t) / 3000:.1f} us per frame")

def label(a, t):
    from PIL import Image, ImageDraw, ImageFont
    im = Image.fromarray((255 * a).clip(0, 255).astype(np.uint8)).resize((1280, 720), Image.BICUBIC); d = ImageDraw.Draw(im); font = ImageFont.load_default(24); d.rectangle((0, 0, 20 + d.textlength(t, font=font), 36), fill=0); d.text((10, 5), t, fill=255, font=font); return np.asarray(im) / 255

def clip():
    from real_clip import Out
    A, B = read("source"), read("handheld"); s = Sync(); o = Out("sync_played", 1280, 720); log = []
    for i in range(84 * FPS):
        t = i / FPS; c = dict(REST); img = F(A[i % 900] if t < 30 or 48 <= t < 66 else B[i % len(B)])
        beat = lambda every: i % every == 0
        if t < 5: n = "1. Still: locked"
        elif t < 16: c["pull"] = min((t - 5) / 9, 1); n = f"2. Pull rising {c['pull']:.2f}: the picture bends itself"
        elif t < 23: c["grip"] = 1.; n = "3. Hits on a beat, strong Grip"; s.hit(1, 1 if (i // 45) % 2 else -1) if beat(45) else None
        elif t < 30: c["grip"] = 0.; n = "4. Same hits, weak Grip"; s.hit(1, 1 if (i // 45) % 2 else -1) if beat(45) else None
        elif t < 38: c.update(grip=.6, damp=0.); n = "5. Damping low: it rings"; s.hit(.8) if i in (30 * FPS + 5, 34 * FPS) else None
        elif t < 48: c.update(pull=.3, detune=.45 + .18 * (t - 38) / 10); n = f"6. Detune raised {c['detune']:.2f}, Pull .3: near the limit"
        elif t < 55: c.update(pull=.3, detune=.85); n = "7. Detune .85: slipping constantly"
        elif t < 59: n = "8. Detune let go: it catches"
        elif t < 66:
            c["roll"] = .75 if t < 63 else 0.; n = "9. Vertical: roll" if t < 63 else "9. Vertical: let go, it catches"
        elif t < 74: c.update(pull=.8, feedback=True, grip=.7); n = "10. Output fed back as the source of the pull"; s.hit(.5) if i == 68 * FPS else None
        elif t < 77: c.update(detune=.2, drop=(60, 400) if (t % 1) < .4 else (0, 0)); n = "11. Dropouts, Detune .2: pulses missing"
        else: n = "COMPARISON: plain sine row offset, no loop"
        y = s.frame(img, **c)
        if t >= 77: y = shift(img, 30 * np.sin(2 * np.pi * (2.3 * np.arange(H) / H + .5 * t)) / W, 0.)
        log.append(s.off.copy() * W)
        o.add(label(y, n))
    o.end()
    L = np.abs(np.array(log))
    for a, b in ((0, 5), (5, 16), (16, 23), (23, 30), (30, 38), (38, 48), (48, 55), (55, 59), (59, 66), (66, 74), (74, 77)):
        q = L[a * FPS:b * FPS]; print(f"clip {a:2}-{b:2} s: rms offset {np.sqrt((q ** 2).mean()):6.1f} px, max {q.max():4.0f}, frames slipping {100 * (q.max(1) > W / 4).mean():.0f}%")

if __name__ == "__main__":
    for k in sys.argv[1:] or ["measure"]: globals()[k]()
