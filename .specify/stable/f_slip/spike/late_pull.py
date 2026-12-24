"""f_slip: does it still feel like the clip at 60 frames a second, with the picture's pull arriving late, and can Detune have a wide now-and-then zone? 2026-12-22, Claude, offline. Nothing in Max.
Extends ideas/sync_loss_spike.py (30 fps, no delay, called "the clip" below). Here every rate is per second, so the loop's gains per row shrink as the frame rate rises.
Pull at 60 fps, three candidates: "plain" (same setting), "twice" (setting doubled), "per row" (the brightness part of the correction keeps its 30 fps size per row, the rest is per second).
Detune, new dial, from the loop's own math (a loop whose learned rate is at its limit R slips sqrt(x^2 - h^2) times per row, x = detune - R, h = kp / 2 pi; from model memory, checked here by counting):
  0 to .15 the loop can learn it and re-centers; .15 to .55 it leans up to a quarter width, slowly over the last part, where the picture's pull can tip it; .55 to .8 slips .1 to 1 a second; .8 to 1 up to 4 a second.
AFTER THE FIRST RUN (limits unchanged): "plain" Pull matched the clip, so it is used from S3 on. S4 also shows the clip itself and runs started 1 px apart (they converge). The first dial (lean to .4, slips .1 to 1 over .4 to .75) missed S6 at high Grip, so the tipping point got more travel.
LIMITS, written before the first run:
  S1 at 60 fps, recovery after a hit within 15% of the clip at Grip 0, .25, .5, .75, 1.   S2 with one Pull candidate, bend size (rms) within 25% of the clip at Pull .3 and .7, on both videos.
  S3 pull 1, 2 or 3 frames late at 60 fps: bend size within 20% of no delay, and the same bends (alike at least .8 once shifted by the delay).   S4 the same with Feedback on: size within 30%, finite for 5 minutes at Grip 0 and 1.
  S5 the two videos still bend differently (alike under .3) at 2 frames late.   S6 slips .1 to 1.2 times a second over at least 15% of the Detune dial at Grip 0, .25, .5, .75, 1, Pull .3, both videos, with no slips below it and more above.   S7 undisturbed: under .1 px.
Run from the repo root: uv run --no-project --with numpy --with scipy --with pillow --with numba python3 .specify/stable/f_slip/spike/late_pull.py [numbers detune clip]
"""
import sys, subprocess
sys.path.insert(0, "ideas"); sys.path.insert(0, "scratch/experiments/look")
from sync_loss_spike import *
from collections import deque


@njit
def rows2(E, v, slow, b, off, delta, kp, ki, kpull, pull, rl, k):
    slips = 0
    for n in range(b.shape[0]):
        d = pull * (b[n] - slow); slow += (b[n] - slow) * k / 2160.
        f0 = np.sin(2 * np.pi * E) / (2 * np.pi); f = np.sin(2 * np.pi * (E + d)) / (2 * np.pi)
        E += delta - v - kp * f0 - kpull * (f - f0); v = min(max(v + ki * f, -rl), rl)
        w = np.floor(E + .5); slips += int(abs(w)); E -= w; off[n] = -E
    return E, v, slow, slips


def dial(d, kp, rl, fps, top=4):
    """Detune 0..1 to lines per row"""
    h = kp / (2 * np.pi); per = 1 / (540 * fps)
    if d <= .15: return rl * d / .15
    if d <= .25: return rl + h * .8 * (d - .15) / .1
    if d <= .55: return rl + h * (.8 + .2 * (d - .25) / .3)
    r = .1 * 10 ** ((d - .55) / .25) if d <= .8 else top ** ((d - .8) / .2)
    return rl + np.hypot(h, r * per)


class Slip:
    def __init__(s, fps=60, mode="plain", late=0, new=True): s.fps, s.mode, s.late, s.new = fps, mode, late, new; s.k = 30 / fps; s.E = s.v = s.Ev = s.vv = 0.; s.slow = s.slowv = None; s.q = deque(maxlen=late + 1); s.off = np.zeros(H); s.roll = 0.; s.prev = None; s.slips = 0
    def hit(s, size=1., sign=1): rl = R * s.k; s.E += .25 * size * sign; s.v = float(np.clip(s.v - .5 * rl * size * sign, -rl, rl)); s.Ev += .12 * size * sign
    def strip(s, src): return np.roll(src[:, -W // 8:].mean(1).astype(np.float64), 1), float(src[-H // 8:].mean())
    def frame(s, img, grip=.5, damp=.5, pull=0., detune=0., roll=0., feedback=False, render=False, pre=None):
        src = s.prev if feedback and s.prev is not None else img
        s.q.append(pre or s.strip(src)); b, bot = s.q[0]; k = s.k
        if s.slow is None: s.slow, s.slowv = float(b.mean()), bot
        wn = 2.5e-4 * 12 ** grip * k; z = float(np.interp(damp, (0, .5, 1), (.1, .7, 1.3))); kp = 2 * z * wn; rl = R * k; kpull = kp / k if s.mode == "per row" else kp; p = pull * (2 if s.mode == "twice" and s.fps > 30 else 1)
        delta = dial(detune, kp, rl, s.fps) if s.new else DMAX * detune * k
        s.E, s.v, s.slow, n = rows2(s.E, s.v, s.slow, b, s.off, delta, kp, wn * wn, kpull, p, rl, k); s.slips += n
        d = .15 * pull * (bot - s.slowv); s.slowv += (bot - s.slowv) * k / 8; wv = .05 * 6 ** grip * k; f = np.sin(2 * np.pi * (s.Ev + d)) / (2 * np.pi)
        s.Ev += RMAX * roll * k - s.vv - 2 * z * wv * f; s.vv = float(np.clip(s.vv + wv * wv * f, -RV * k, RV * k)); s.Ev -= np.floor(s.Ev + .5); s.roll = -s.Ev
        if render or feedback: s.prev = shift(img, s.off, s.roll)
        return s.prev


def go(clip, secs=20, **kw):
    o = {k: kw.pop(k) for k in ("fps", "mode", "late", "new") if k in kw}; e0 = kw.pop("start", 0.); s = Slip(**o); s.E = e0 / W; st = s.fps // 30; out = []
    for i in range(int(secs * s.fps)): s.frame(F(clip[(i // st) % len(clip)]), **kw); out.append(s.off * W)
    return np.array(out), s
rms = lambda a: float(np.sqrt((a * a).mean()))


def rec(g, **o):
    s = Slip(**o); s.hit(); im = np.full((H, W), .5, np.float32); t = 0.
    for i in range(12 * s.fps):
        s.frame(im, grip=g); j = np.nonzero(np.abs(s.off * W) > 1)[0]
        if len(j): t = (i + (j[-1] + 1) / H) / s.fps
    return t


def numbers():
    V = dict(source=read("source"), handheld=read("handheld"))
    o, _ = go(V["source"], 5); print(f"S7 undisturbed: {np.abs(o).max():.4f} px")
    for g in (0, .25, .5, .75, 1): a, b = rec(g, fps=30), rec(g); print(f"S1 Grip {g}: clip {a:.2f} s, 60 fps {b:.2f} s ({100 * (b / a - 1):+.0f}%)")
    for n, v in V.items():
        for p in (.3, .7): a = rms(go(v, fps=30, pull=p)[0][90:]); print(f"S2 {n} Pull {p}: clip {a:.1f} px | " + " | ".join(f"{m} {(r := rms(go(v, mode=m, pull=p)[0][180:])):.1f} ({100 * (r / a - 1):+.0f}%)" for m in ("plain", "twice", "per row")), flush=True)
    for n, v in V.items():
        for g in (.2, .5, 1.):
            a = go(v, pull=.7, grip=g)[0][180:]; print(f"S3 {n} Grip {g}: {rms(a):.1f} px | " + " | ".join(f"{l} late: size {100 * (rms(b := go(v, pull=.7, grip=g, late=l)[0][180:]) / rms(a) - 1):+.0f}%, alike {np.corrcoef(a[:-l].ravel(), b[l:].ravel())[0, 1]:.2f}" for l in (1, 2, 3)), flush=True)
    for n, v in V.items():
        for g in (.2, .5, 1.):
            z = lambda **k: [rms(go(v, pull=.7, grip=g, feedback=True, start=x, **k)[0][90 if k.get("fps") == 30 else 180:]) for x in (0, 1, -1, 2)]; print(f"S4 Feedback {n} Grip {g}, size over 4 starts: clip " + " ".join(f"{x:.0f}" for x in z(fps=30)) + "".join(f" | {l} late " + " ".join(f"{x:.0f}" for x in z(late=l)) for l in (0, 1, 2, 3)), flush=True)
    for g in (0., 1.): b, _ = go(V["source"], 300, pull=1., grip=g, feedback=True, late=2); print(f"S4 five minutes, Feedback, Pull 1, Grip {g}: finite {np.isfinite(b).all()}, size {rms(b):.0f} px")
    a, b = (go(v, pull=.7, late=2)[0][180:] for v in V.values()); print(f"S5 the two videos alike: {np.corrcoef(a.ravel(), b[:len(a)].ravel())[0, 1]:+.2f}")


def detune():
    V = dict(source=read("source"), handheld=read("handheld"))
    for n, v in V.items():
        P = [Slip().strip(F(x)) for x in v]
        for new in ((True, False) if "old" in sys.argv else (True,)):
            for g in (0, .25, .5, .75, 1):
                r = []
                for d in np.arange(0, 1.001, .025):
                    s = Slip(late=2, new=new)
                    for i in range(40 * 60):
                        if i == 600: s.slips = 0
                        s.frame(None, grip=g, pull=.3, detune=d, pre=P[(i // 2) % len(v)])
                    r.append(s.slips / 30)
                r = np.array(r); z = (r >= .1) & (r <= 1.2); D = np.arange(0, 1.001, .025); print(f"S6 {n} {'new' if new else 'old'} dial, Grip {g}: now and then over {100 * z.mean():.0f}% ({D[z].min() if z.any() else 0:.2f} to {D[z].max() if z.any() else 0:.2f}), slips a second at .3 .4 .5 .6 .7 .8 1: {' '.join(f'{x:.2f}' for x in r[[12, 16, 20, 24, 28, 32, 40]])}", flush=True)


def catch():
    """Matt, 2026-12-22: "Let Grip catch it". The dial is laid out for Grip .5 and does not move with Grip.
    LIMITS, before the run: C1 Detune .65: slipping at Grip .5, no slips in the last 8 s after Grip goes to 1, slipping again back at .5.   C2 now and then over at least 15% of the dial at Grip .5.   Other Grips reported."""
    ref = 2 * .7 * 2.5e-4 * 12 ** .5 * .5
    for n in ("source", "handheld"):
        P = [Slip().strip(F(x)) for x in read(n)]
        def run(g, d, secs=40, s=None, i0=0):
            s = s or Slip(late=2, new=False); c = dial(d, ref, R * s.k, 60) / (DMAX * s.k); a = 0
            for i in range(secs * 60):
                if i == secs * 60 // 4: a = s.slips
                s.frame(None, grip=g, pull=.3, detune=c, pre=P[((i + i0) // 2) % len(P)])
            return (s.slips - a) / (secs * .75), s
        for d in (.6, .65, .7, .8, .9, 1.):
            x, s = run(.5, d); y, s = run(.75, d, 11, s); z, s = run(1., d, 11, s); w, s = run(.5, d, 20, s); print(f"C1 {n} Detune {d}: slips a second at Grip .5 {x:.2f}, then .75 {y:.2f}, then 1 {z:.2f}, back at .5 {w:.2f}", flush=True)
        D = np.arange(0, 1.001, .025)
        for g in (0, .25, .5, .75, 1): r = np.array([run(g, d)[0] for d in D]); k = (r >= .1) & (r <= 1.2); print(f"C2 {n} Grip {g}: now and then over {100 * k.mean():.0f}% ({D[k].min() if k.any() else 0:.2f} to {D[k].max() if k.any() else 0:.2f}), first slip at {D[r > 0].min() if (r > 0).any() else 9:.2f}", flush=True)


def breaks():
    """Matt, 2026-12-22: "Let Detune break it". The last fifth of the dial now ends at 6 slips a second at Grip .5, not 4; the rest is unchanged. Dial laid out for Grip .5, Damping .5, as in catch().
    LIMITS, before the run (both videos, Pull .3, 2 frames late, Damping .5): B1 full Detune slips at least once a second at Grip .75.   B2 no slips at Grip 1 at any Detune.   B3 Detune .65 is still caught at Grip .75.   B4 now and then over at least 15% of the dial at Grip .5.   Damping 0, .25 and 1 reported at full Detune."""
    ref = 2 * .7 * 2.5e-4 * 12 ** .5 * .5; D = np.arange(0, 1.001, .025)
    for n in ("source", "handheld"):
        P = [Slip().strip(F(x)) for x in read(n)]
        def run(g, d, damp=.5):
            s = Slip(late=2, new=False); c = dial(d, ref, R * s.k, 60, 6) / (DMAX * s.k); a = 0
            for i in range(2400):
                if i == 600: a = s.slips
                s.frame(None, grip=g, damp=damp, pull=.3, detune=c, pre=P[(i // 2) % len(P)])
            return (s.slips - a) / 30
        for g in (.5, .75, 1.):
            r = np.array([run(g, d) for d in D]); k = (r >= .1) & (r <= 1.2)
            print(f"{n} Grip {g}: first slip at {D[r > 0].min() if (r > 0).any() else 9:.2f}, now and then over {100 * k.mean():.0f}%, slips a second at .65 .8 .85 .9 .95 1: {' '.join(f'{x:.2f}' for x in r[[26, 32, 34, 36, 38, 40]])}", flush=True)
        for z in (0, .25, 1.): print(f"{n} Damping {z}, full Detune, slips a second at Grip .5 .75 .9 1: {' '.join(f'{run(g, 1., z):.2f}' for g in (.5, .75, .9, 1.))}", flush=True)


def clip():
    """left: as in sync_played.mp4 (30 fps, no delay, old Detune dial); right: 60 fps, the pull two frames late, new Detune dial. Same moves on both."""
    from PIL import Image, ImageDraw, ImageFont
    A, B = read("source"), read("handheld"); L, N = Slip(30, new=False), Slip(60, late=2); font, big = ImageFont.load_default(24), ImageFont.load_default(30)
    ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "gray", "-s", "1920x640", "-r", "60", "-i", "-", "-c:v", "libx264", "-crf", "18", "-pix_fmt", "yuv420p", "scratch/experiments/look/slip_compare.mp4"], stdin=subprocess.PIPE)
    S = [(8, "Pull rising: the picture bends itself", A, lambda t: dict(pull=t / 8)), (5, "Hits on a beat, strong Grip", A, lambda t: dict(grip=1.)), (6, "The same hits, weak Grip", A, lambda t: dict(grip=0.)), (10, "Feedback: the bent picture bends itself", B, lambda t: dict(pull=.8, grip=.7, feedback=True)),
         (20, "Detune turned slowly from 0 to 1", A, lambda t: dict(pull=.3, detune=min(t / 19, 1))), (4, "Detune let go: it catches", A, lambda t: {}), (7, "Detune held at 0.65, weak Grip", B, lambda t: dict(pull=.3, detune=.65, grip=.2)), (7, "Detune held at 0.65, stronger Grip", B, lambda t: dict(pull=.3, detune=.65, grip=.7))]
    T = 0; lg = []
    for secs, name, v, f in S:
        L.slips = N.slips = 0
        for i in range(secs * 60):
            t = i / 60; c = f(t); im = F(v[(T // 2) % len(v)])
            if "its" in name and "Grip" in name and i % 90 == 0: [x.hit(1, 1 if (i // 90) % 2 else -1) for x in (L, N)]
            if T % 2 == 0: l = L.frame(im, render=True, **c)
            r = N.frame(im, render=True, **c); g = np.zeros((640, 1920), np.float32); g[100:, :960] = l; g[100:, 960:] = r; g[100:, 958:962] = 0; p = Image.fromarray((g * 255).clip(0, 255).astype(np.uint8)); d = ImageDraw.Draw(p)
            d.text((16, 10), name + (f"  {c['detune']:.2f}" if "slowly" in name else ""), fill=255, font=big); d.text((16, 62), "The clip you saw", fill=170, font=font); d.text((976, 62), "60 frames a second, pull two frames late, new Detune dial", fill=170, font=font); ff.stdin.write(p.tobytes()); T += 1
        print(f"{T / 60 - secs:4.0f} to {T / 60:3.0f} s  {name}: slips left {L.slips}, right {N.slips}", flush=True)
    ff.stdin.close(); ff.wait()


if __name__ == "__main__":
    for k in sys.argv[1:] or ["numbers", "detune"]: globals().get(k, int)()
