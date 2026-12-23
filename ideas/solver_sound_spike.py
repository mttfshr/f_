"""Solver as sound (ideas/solver_sound.md): a circle through a running solver's field, looped at audio rate. 2026-12-22, Claude, offline. Nothing in Max.

Model. Solvers are the existing tier-1 mirrors (f_ks, f_cgl, f_wave_field, f_wc), imported unchanged. One solver frame per video frame (60 fps).
Each frame a circle of 1024 bilinear points is read from the outlet picture (ks luma, cgl outlet 1 R = Re A, wave luma, wc E on a 384 px retinal view;
wc solves at its real 1024), stored 16-bit, mean removed, harmonics above 0.45 of the sample rate at the current pitch dropped, and resampled to a
4096-point wavetable. Audio 48 kHz (800 samples per frame). A frame's loop arrives one frame late. Crossfade = linear from the last loop to the new one
over one frame; hard = switch. Left = circle A, right = circle B (center moved by 0.04, 0.03). Level: one fixed gain per section, no compressor.
From memory, not checked: wavetable playback, band-limiting by truncating the loop's Fourier series. The Max readback delay is assumed, not measured.

LIMITS, written before the first run. Measured on the left channel, 8 s held at G2 = 98 Hz unless stated.
  L1 crossfade: energy at 60 Hz multiples (away from the note's harmonics), and at harmonic +- 60, 120, 180 Hz, each at least 40 dB under the note. Hard reported.
  L2 clear pitch: at least 90% of the power within 3 Hz of a harmonic of the note.
  L3 ks, cgl, wc change over time: median spectrum distance between loops 1 s apart at least .05 (distance = 1 - cosine of harmonic amplitudes 1 to 128).
  L4 solvers differ: every pair's mean spectra at least .10 apart, and at least 2x the larger of the two solvers' first-half to second-half distance.
  L5 a dial change moves the mean spectrum at least 2x the ordinary wandering (same length windows, dial untouched). ks scale 50 to 30, cgl c1 2 to 3.5,
     wave dispersion 1 to 2, wc grain 1 to 0.6; windows are 6 s, starting 6 s after the change.
  L6 no aliasing: a frozen loop at 1568 Hz has everything off its harmonics at least 60 dB down.
  L7 clip: peak -6 to -3 dBFS, section RMS within 3 dB of each other, no sample step at a join bigger than the biggest step elsewhere.

Run from the repo root: PYTHONDONTWRITEBYTECODE=1 uv run --no-project --with numpy --with scipy --with pillow --with numba python3 ideas/solver_sound_spike.py [fields numbers clip]
(fields caches the circle-ready frames as scratch/experiments/look/_ss_*.npy, about 2 GB and 8 minutes; delete them afterwards.)
"""
import sys, os, subprocess, wave
import numpy as np
for p in ("tests/lib", "tests/modules/ks", "tests/modules/cgl", "tests/modules/wave_field", "tests/modules/wc", "scratch/experiments/look"): sys.path.insert(0, p)
import ks_mirror as K, cgl_mirror as C, wave_field_mirror as W, wc_parity_mirror as WC

O = "scratch/experiments/look"; SR = 48000; SPF = 800; F0 = 98.0; NAMES = ("ks", "cgl", "wave", "wc")
TITLE = {"ks": "f_ks", "cgl": "f_cgl (Re A)", "wave": "f_wave_field, struck every 1.5 s", "wc": "f_wc"}
CIRC = {"ks": (.5, .5, .2), "cgl": (.5, .5, .2), "wave": (.62, .57, .2), "wc": (.56, .53, .22)}
u16 = lambda a: (np.clip(a, 0, 1) * 65535 + .5).astype(np.uint16)
save = lambda name, frames: np.save(f"{O}/_ss_{name}.npy", np.stack(frames))
load = lambda name: np.load(f"{O}/_ss_{name}.npy", mmap_mode="r")


def fields():
    def ks(s, n, L=lambda i: 50.):
        out = []
        for i in range(n): s, e = K.ks_frame(s, K.Params(rate=1., fast_fft=True, L=L(i))); out.append(u16(e[..., 0]))
        return s, out
    s, _ = ks(K.seed_state(256, 256, 1), 1500)
    s, a = ks(s, 1320); save("ks", a)
    save("ks_ctl", ks(s, 720)[1]); save("ks_dial", ks(s, 720, lambda i: 30.)[1]); save("ks_play", ks(s, 600, lambda i: 30. if 120 <= i < 360 else 50.)[1]); print("ks done", flush=True)

    def cgl(s, n, c1=2.):
        out = []
        for i in range(n): s = C.cgl_frame(s, C.Params(c1=c1)); out.append(u16(.5 + .5 * s[..., 0]))
        return s, out
    rng = np.random.default_rng(2); s = C.from_complex(.5 * ((rng.random((256, 256)) - .5) + 1j * (rng.random((256, 256)) - .5)) * 3.46)
    s, _ = cgl(s, 900); s, a = cgl(s, 2400); save("cgl", a); save("cgl_ctl", cgl(s, 720)[1]); save("cgl_dial", cgl(s, 720, 3.5)[1]); print("cgl done", flush=True)

    def wav(s, n, t0=0, disp=1.):
        out = []; p = W.Params(damping=.2, edge=.5, dispersion=disp, fast_fft=True)
        for i in range(t0, t0 + n): s, l, _ = W.wave_frame(s, p, strike=i % 90 < 3); out.append(u16(l[..., 0]))
        return s, out
    s, _ = wav(W.new_state(256, 256), 270); s, a = wav(s, 600, 270); save("wave", a)
    save("wave_ctl", wav(s, 720, 870)[1]); save("wave_dial", wav(s, 720, 870, 2.)[1]); print("wave done", flush=True)

    def wc(s, n, t0, grain=1.):
        out = []
        for i in range(t0, t0 + n): s = WC.module_frame(s, i, grain=grain); out.append(u16(WC.encode(s, 384, 384)[..., 0]))
        return s, out
    s, _ = wc(WC.seed_state(1024, np.random.default_rng(3)), 900, 0); s, a = wc(s, 720, 900); save("wc", a)
    save("wc_ctl", wc(s, 720, 1620)[1]); save("wc_dial", wc(s, 720, 1620, .6)[1]); print("wc done", flush=True)


def circle(F, cx, cy, r, wrap, M=1024):
    """F: (n, h, w) uint16; cx, cy, r scalars or per frame. Returns (n, M) loops in field units 0..1, mean removed."""
    n, h, w = F.shape; th = 2 * np.pi * np.arange(M) / M; L = np.zeros((n, M))
    cx, cy, r = (np.broadcast_to(v, n) for v in (cx, cy, r))
    for i in range(n):
        x = (cx[i] + r[i] * np.cos(th)) * w - .5; y = (cy[i] + r[i] * np.sin(th)) * h - .5; x0 = np.floor(x).astype(int); y0 = np.floor(y).astype(int); fx = x - x0; fy = y - y0
        ix = (lambda a: a % w) if wrap else (lambda a: np.clip(a, 0, w - 1)); iy = (lambda a: a % h) if wrap else (lambda a: np.clip(a, 0, h - 1))
        A = np.asarray(F[i]); v = (A[iy(y0), ix(x0)] * (1 - fx) * (1 - fy) + A[iy(y0), ix(x0 + 1)] * fx * (1 - fy) + A[iy(y0 + 1), ix(x0)] * (1 - fx) * fy + A[iy(y0 + 1), ix(x0 + 1)] * fx * fy) / 65535
        L[i] = v - v.mean()
    return L


def render(loops, f0=F0, cross=True):
    """loops (n, M) -> audio of n * SPF samples; f0 a number or per sample. Frame n plays loop n-2 -> n-1."""
    n = len(loops); f = np.broadcast_to(f0, n * SPF); ph = np.r_[0, np.cumsum(f)[:-1]] / SR % 1 * 4096; i = ph.astype(int); fr = ph - i
    X = np.fft.rfft(loops); out = np.zeros(n * SPF); ramp = np.arange(SPF) / SPF
    for k in range(n):
        s = slice(k * SPF, (k + 1) * SPF); Kmax = min(511, int(.45 * SR / f[s].max()))
        def play(j):
            Z = X[max(j, 0)].copy(); Z[0] = 0; Z[Kmax + 1:] = 0; t = np.fft.irfft(Z, 4096) * 4
            return t[i[s] % 4096] * (1 - fr[s]) + t[(i[s] + 1) % 4096] * fr[s]
        out[s] = play(k - 2) * (1 - ramp) + play(k - 1) * ramp if cross else play(k - 1)
    return out


def spectrum(x):
    P = np.abs(np.fft.rfft(x * np.hanning(len(x)), 1 << 19)) ** 2; return np.arange(len(P)) * SR / (1 << 19), P


def lines(x, f0=F0):
    f, P = spectrum(x); d = np.abs(f - f0 * np.maximum(np.rint(f / f0), 1)); note = P[d <= 3].sum()
    m60 = 60 * np.maximum(np.rint(f / 60), 1); direct = P[(np.abs(f - m60) <= 2) & (d > 4)].sum()
    side = 0.; taken = np.zeros(len(f), bool); top = int(f0 * 200)
    for h in range(1, 201):
        for off in (-180, -120, -60, 60, 120, 180):
            c = h * f0 + off
            if c > 0 and c < top: a, b = np.searchsorted(f, [c - 2, c + 2]); taken[a:b] = True
    side = P[taken & (d > 4)].sum()
    db = lambda v: 10 * np.log10(v / note + 1e-30)
    return db(direct), db(side), note / P.sum()


amp = lambda L: np.abs(np.fft.rfft(L))[..., 1:129]
mean_amp = lambda L: np.sqrt((amp(L) ** 2).mean(0))
dist = lambda a, b: 1 - float(a @ b / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-30))
WRAP = lambda n: n != "wc"


def numbers():
    stream = {n: load(n) for n in NAMES}; loops = {n: circle(stream[n][:480], *CIRC[n], WRAP(n)) for n in NAMES}
    print("L1/L2 per solver: 60 Hz lines / sidebands, dB under note (crossfade | hard); share of power on harmonics")
    for n in NAMES:
        r = [lines(render(loops[n], cross=c)) for c in (True, False)]; frozen = lines(render(np.repeat(loops[n][200:201], 480, 0)))
        print(f"  {n:4} cross {r[0][0]:6.1f} / {r[0][1]:6.1f}  hard {r[1][0]:6.1f} / {r[1][1]:6.1f} | on harmonics {100 * r[0][2]:.1f}% (hard {100 * r[1][2]:.1f}%) | frozen loop floor {frozen[0]:.0f} / {frozen[1]:.0f} dB")
    print("shape of the sound (loop harmonics): strongest harmonic, share of power in harmonics 1-3, median and 5-95% centroid (harmonic number), L3 distance 1 s apart, half-to-half distance")
    half = {}
    for n in NAMES:
        L = circle(stream[n][:600], *CIRC[n], WRAP(n)); A = amp(L); P = A ** 2; m = P.mean(0); cen = (P * np.arange(1, 129)).sum(1) / (P.sum(1) + 1e-30)
        half[n] = dist(mean_amp(L[:300]), mean_amp(L[300:])); d1 = [dist(A[i], A[i + 60]) for i in range(0, 540, 15)]; rms = L.std(1)
        flat = np.exp(np.log(m[:64] + 1e-30).mean()) / m[:64].mean()
        print(f"  {n:4} strongest h{m.argmax() + 1}, h1-3 {100 * m[:3].sum() / m.sum():.0f}%, centroid {np.median(cen):.1f} ({np.percentile(cen, 5):.1f} to {np.percentile(cen, 95):.1f}), L3 {np.median(d1):.3f}, half {half[n]:.3f}, flatness {flat:.3f}, loop rms {np.percentile(rms, 5):.4f} to {np.percentile(rms, 95):.4f}")
    M = {n: mean_amp(circle(stream[n][:600], *CIRC[n], WRAP(n))) for n in NAMES}
    print("L4 pairs:", ", ".join(f"{a}-{b} {dist(M[a], M[b]):.3f} ({dist(M[a], M[b]) / max(half[a], half[b], 1e-9):.1f}x)" for i, a in enumerate(NAMES) for b in NAMES[i + 1:]))
    print("L5 dial: change vs control, wandering (control early vs late, and control vs the stream before it)")
    for n in NAMES:
        c, d = (mean_amp(circle(load(f"{n}_{k}")[360:], *CIRC[n], WRAP(n))) for k in ("ctl", "dial")); early = mean_amp(circle(load(f"{n}_ctl")[:360], *CIRC[n], WRAP(n)))
        before = mean_amp(circle(stream[n][-360:], *CIRC[n], WRAP(n))); w = max(dist(c, early), dist(before, early))
        print(f"  {n:4} change {dist(c, d):.3f}  wandering {w:.3f}  ratio {dist(c, d) / max(w, 1e-9):.1f}")
    print("L6 frozen loop at 1568 Hz, off-harmonic power:", ", ".join(f"{n} {10 * np.log10(1 - lines(render(np.repeat(loops[n][200:201], 240, 0), 1568.), 1568.)[2] + 1e-30):.0f} dB" for n in NAMES))


def clip():
    from real_clip import Out
    from PIL import Image, ImageDraw, ImageFont
    n_ = lambda s: int(s * 60); S = []      # (caption, subcaption(i), solver, frames, cx, cy, r, f0 per frame, cross per frame)
    def sec(cap, name, F, cx=None, cy=None, r=None, f0=F0, cross=True, sub=None):
        n = len(F); c = CIRC[name]; v = lambda x, d: np.broadcast_to(d if x is None else x, n).astype(float)
        S.append((cap, sub or (lambda i: ""), name, F, v(cx, c[0]), v(cy, c[1]), v(r, c[2]), v(f0, F0), np.broadcast_to(cross, n)))
    held = dict(ks=10, cgl=10, wave=10, wc=12)
    for i, name in enumerate(NAMES): sec(f"{i + 1}. {TITLE[name]}: held G2 (98 Hz)", name, load(name)[:n_(held[name])])
    ab = (np.arange(n_(8)) // 120) % 2 == 0
    sec("5. f_cgl: crossfade against hard switching, 2 s each", "cgl", load("cgl")[600:1080], cross=ab, sub=lambda i: "CROSSFADE" if ab[i] else "HARD SWITCH")
    r = np.interp(np.arange(600), [0, 300, 599], [.06, .42, .06]); sec("6. f_ks: circle radius swept", "ks", load("ks")[720:1320], r=r, sub=lambda i: f"radius {r[i]:.2f}")
    t = np.arange(600) / 600; cx = .5 + .27 * np.sin(2 * np.pi * t); cy = .5 + .27 * np.sin(4 * np.pi * t)
    sec("7. f_cgl: circle moved across the field", "cgl", load("cgl")[1080:1680], cx=cx, cy=cy, sub=lambda i: f"center {cx[i]:.2f}, {cy[i]:.2f}")
    sec("8. f_ks: scale dial 50, then 30, then 50", "ks", load("ks_play"), sub=lambda i: f"scale {30 if 120 <= i < 360 else 50}")
    notes = [0, 3, 5, 7, 10, 7, 5, 3, 0, 12, 10, 7, 5, 7, 3, 0]; hz = np.repeat(F0 * 2 ** (np.array(notes) / 12), 45)
    sec("9. f_cgl: a short melody on the same circle", "cgl", load("cgl")[1680:2400], f0=hz, sub=lambda i: f"{hz[i]:.0f} Hz")

    audio = []; shown = []
    for cap, sub, name, F, cx, cy, r, f0, cross in S:
        ch = []; L = None
        for off in ((0, 0), (.04, .03)):
            loops = circle(F, cx + off[0], cy + off[1], r, WRAP(name)); L = loops if L is None else L; f = np.repeat(f0, SPF); a = render(loops, f, True)
            if not cross.all():
                w = np.convolve(np.repeat(cross.astype(float), SPF), np.ones(480) / 480, "same"); w[:240] = 1; a = a * w + render(loops, f, False) * (1 - w)
            ch.append(a)
        a = np.array(ch).T; fade = np.sin(np.linspace(0, np.pi / 2, 2400)) ** 2; a[:2400] *= fade[:, None]; a[-2400:] *= fade[::-1, None]; audio.append(a); shown.append(L)
    rms = [np.sqrt((a ** 2).mean()) for a in audio]; crest = [np.abs(a).max() / r_ for a, r_ in zip(audio, rms)]; top = 10 ** (-4 / 20); R = top / max(crest)
    audio = [a * R / r_ for a, r_ in zip(audio, rms)]; A = np.concatenate(audio)
    db = lambda v: 20 * np.log10(v + 1e-12); joins = np.cumsum([len(a) for a in audio])[:-1]; step = np.abs(np.diff(A[:, 0])); near = np.zeros(len(step), bool)
    for j in joins: near[j - 2400:j + 2400] = True
    print(f"L7 peak {db(np.abs(A).max()):.2f} dBFS, section RMS {', '.join(f'{db(np.sqrt((a ** 2).mean())):.1f}' for a in audio)}; crest {', '.join(f'{db(c):.1f}' for c in crest)} dB; biggest step at joins {step[near].max():.3f}, elsewhere {step[~near].max():.3f}")
    print("  loudness inside sections, 400 ms windows, max - min dB:", ", ".join(f"{np.ptp([db(np.sqrt((a[i:i + 19200] ** 2).mean())) for i in range(4800, len(a) - 24000, 4800)]):.1f}" for a in audio))
    print("  left/right correlation:", ", ".join(f"{np.corrcoef(a.T)[0, 1]:.2f}" for a in audio))
    w = wave.open(f"{O}/_ss.wav", "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((A * 32767).astype("<i2").tobytes()); w.close()
    o = Out("_ss", 1280, 720); font = ImageFont.load_default(26); small = ImageFont.load_default(20); T = 0.
    for (cap, sub, name, F, cx, cy, r, f0, cross), a in zip(S, audio):
        print(f"  {T:5.1f} to {T + len(F) / 60:5.1f} s  {cap}"); T += len(F) / 60
        for i in range(0, len(F), 2):
            im = Image.new("L", (1280, 720)); d = ImageDraw.Draw(im); X0, Y0, Z = 390, 56, 500
            im.paste(Image.fromarray((np.asarray(F[i]) >> 8).astype(np.uint8)).resize((Z, Z), Image.BILINEAR), (X0, Y0))
            for (ox, oy), g in (((.04, .03), 1), ((0, 0), 2)):
                for dx in ((-1, 0, 1) if WRAP(name) else (0,)):
                    for dy in ((-1, 0, 1) if WRAP(name) else (0,)):
                        x = X0 + (cx[i] + ox + dx) * Z; y = Y0 + (cy[i] + oy + dy) * Z; q = r[i] * Z; th = np.linspace(0, 2 * np.pi, 181); px = x + q * np.cos(th); py = y + q * np.sin(th)
                        for k in range(180):
                            if X0 <= px[k] < X0 + Z and Y0 <= py[k] < Y0 + Z and (g == 2 or k % 4 < 2):
                                d.line([px[k], py[k], px[k + 1], py[k + 1]], fill=0, width=g * 3); d.line([px[k], py[k], px[k + 1], py[k + 1]], fill=255, width=g)
            m = int(2 * SR / f0[i]); s0 = i * SPF; per = SR / f0[i]; ph = (np.sum(f0[:i]) * SPF / SR) % 1; s0 += int((1 - ph) * per); seg = a[s0:s0 + m, 0]
            d.line([40, 640, 1240, 640], fill=60)
            if len(seg) > 2: d.line([(40 + 1200 * k / (len(seg) - 1), 640 - 74 * v / np.abs(a).max()) for k, v in enumerate(seg)], fill=235, width=2)
            d.text((16, 12), cap, fill=255, font=font); d.text((16, 56), sub(i), fill=200, font=small); d.text((1000, 560), "two periods, left", fill=140, font=small); o.add(np.asarray(im) / 255.)
    o.end()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f"{O}/_ss.mp4", "-i", f"{O}/_ss.wav", "-c:v", "copy", "-c:a", "aac", "-b:a", "256k", "-shortest", f"{O}/solver_sound.mp4"], check=True)
    os.remove(f"{O}/_ss.wav"); os.remove(f"{O}/_ss.mp4"); print(f"clip {T:.0f} s -> {O}/solver_sound.mp4")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["fields", "numbers", "clip"]: globals()[k]()
