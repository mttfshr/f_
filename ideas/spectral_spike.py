"""spectral_spike.py -- do three spectral ideas hold up at 256 x 256 in gray? (2026-12-22, Claude, offline NumPy; methods from model memory)
  propagate   the picture as an aperture, moved by an angular-spectrum phase           ideas/propagate.md
  freeze      hold a moment's magnitudes, let the phases move                          ideas/spectral_freeze.md
  freqshift   shift every spatial frequency by a constant, keep one sideband           .specify/f_freqshift/spec.md (its Phase 0 spike)
LIMITS, written before the first run:
  P1 a grating of period a images itself at 2 a^2 / lambda (correlation over .95) and is shifted half a period at half that.
  P2 the 256 grid agrees with a 512 grid of the same scene (correlation over .9) at the distances where the picture has changed.
  P3 simple filters of the picture explain under 80% of it.   P4 speckle contrast (std / mean) within 10% of 1, the textbook value.
  Z1 contrast of the frozen picture stays between half and twice its start for 60 s.
  Z2 is it a chain? f_phasemag (held picture for magnitude, moving noise for phase) is the rival; same kind of texture = histogram and spectrum match.
  Z3 the frame edge: share of energy on the two spectrum axes, with and without a Hann window (a cross is the seam).
  F1 peaks land at f + k only.   F2 on pictures, single sideband differs from the ring modulator by more than 20% of contrast AFTER the best linear fit.
Run: uv run --no-project --with numpy --with scipy --with pillow python3 ideas/spectral_spike.py
"""
import numpy as np
from picture_materials_spike import *
OUT2 = os.path.join(ROOT, "scratch/experiments/spectral"); os.makedirs(OUT2, exist_ok=True)
N = 256; f2, i2 = np.fft.fft2, np.fft.ifft2
sq = lambda a, n=N: np.asarray(Image.fromarray((255 * a).clip(0, 255).astype(np.uint8)).resize((n, n), Image.LANCZOS), np.float32) / 255
k = np.fft.fftfreq(N) * N; KX, KY = np.meshgrid(k, k); cor = lambda a, b: float(np.corrcoef(a.ravel(), b.ravel())[0, 1])
def save(n, ims): Image.fromarray((255 * np.hstack(ims)).clip(0, 255).astype(np.uint8)).save(f"{OUT2}/{n}.png")
def r2(o, p):
    gy, gx = np.gradient(p); F = np.stack([p, p * p, *[blur(p, s) for s in (1, 2, 4, 8, 16)], lap(p), np.hypot(gx, gy), blur(p, 1) ** 2, lap(blur(p, 2)), (p > .45) * 1., 1 + 0 * p], -1).reshape(-1, 13)
    w = np.linalg.lstsq(F[::2], o.ravel()[::2], rcond=None)[0]; return 1 - ((F[1::2] @ w - o.ravel()[1::2]) ** 2).mean() / o.var()
def prop(p, z, n=N, ph=None):                              # z = phase (cycles) at spatial frequency 32 cycles per frame
    kk = np.fft.fftfreq(n) * n; a, b = np.meshgrid(kk, kk); amp = np.sqrt(np.clip(p, 0, 1)) * (1 if ph is None else np.exp(1j * ph)); return np.abs(i2(f2(amp) * np.exp(-2j * np.pi * z * (a * a + b * b) / 1024))) ** 2
Yn, Xn = np.mgrid[0:N, 0:N]
pics = {"gravel": G[100:356, 200:456], "scene": sq(scene("A", 2.5)), "small light": sq(scene("C", 1.))}

print("PROPAGATE")
a = 16; g = ((Xn % a) < a / 2) * 1.; zT = 1024 * (a / N) ** 2 * 1.0          # phase z q^2/1024 whole at every harmonic q = m N/a
print(f"  P1 self image: correlation {cor(prop(g, zT), g):.3f}; half way, against the grating shifted half a period {cor(prop(g, zT / 2), np.roll(g, a // 2, 1)):.3f}")
big = {"gravel": np.asarray(Image.fromarray((G[100:356, 200:456] * 255).astype(np.uint8)).resize((512, 512), Image.BICUBIC), np.float32) / 255, "scene": sq(scene("A", 2.5), 512), "small light": sq(scene("C", 1.), 512)}
for n, p in pics.items():
    for z in (.1, .3, 1, 3, 10, 30):
        o = prop(p, z); o5 = prop(big[n], z, 512).reshape(256, 2, 256, 2).mean((1, 3)); print(f"  {n:11} z {z:4}: like the picture {cor(o, p):.2f}, filters explain {100 * r2(o, p):4.0f}%, 256 vs 512 {cor(o, o5):.3f}, brightest {o.max():.1f}")
    save("propagate_" + n.replace(" ", "_"), [p] + [prop(p, z) / max(1, np.percentile(prop(p, z), 99.7)) for z in (.3, 1, 3, 10)])
rng = np.random.default_rng(0); s0, s1 = (rng.normal(size=(N, N)) for _ in range(2)); bl = lambda q: (lambda b: b / b.std())(gaussian_filter(q, 2, mode="wrap"))
S = [prop(0 * g + 1, 3, ph=4 * (np.cos(t) * bl(s0) + np.sin(t) * bl(s1))) for t in np.linspace(0, .6, 7)]
print("  P4 speckle contrast", [round(float(x.std() / x.mean()), 2) for x in S], "like the first frame", [round(cor(S[0], x), 2) for x in S]); save("speckle", [S[0] / 4, S[2] / 4, S[6] / 4, prop(pics["scene"], 3, ph=4 * bl(s0)) / 3])

print("FREEZE")
hann = np.outer(np.sin(np.pi * (np.arange(N) + .5) / N) ** 2, np.sin(np.pi * (np.arange(N) + .5) / N) ** 2)
nz = f2(rng.normal(size=(N, N))); ph0 = nz / np.abs(nz); om = np.angle(f2(rng.normal(size=(N, N)))) / 3      # odd in k, so the picture stays real
def ode(w): return (w - np.roll(w[::-1, ::-1], 1, (0, 1))) / 2
r = np.hypot(KX, KY); disp = ode(np.where((KY > 0) | ((KY == 0) & (KX > 0)), 1, -1) * r / 40)
for n, p in pics.items():
    m = p.mean(); Fp = f2(p - m); ax = lambda F: float((np.abs(F[0]) ** 2).sum() + (np.abs(F[:, 0]) ** 2).sum()) / float((np.abs(F) ** 2).sum()); Fh = f2((p - m) * hann)
    print(f"  {n:11} Z3 energy on the axes: plain {100 * ax(Fp):.0f}%, Hann {100 * ax(Fh):.0f}%")
    for nm, w in (("each its own rate", ode(om)), ("waves, rate by size", disp)):
        O = [np.real(i2(Fp * np.exp(1j * w * t))) for t in (0, .5, 2, 8, 30, 60)]
        print(f"    {nm:20}: contrast / start {[round(float(o.std() / p.std()), 2) for o in O]}, like the picture {[round(cor(o, p), 2) for o in O]}"); save(f"freeze_{n.replace(' ', '_')}_{nm.split()[0]}", [m + o for o in O[:5]])
    o = np.real(i2(Fp * np.exp(1j * ode(om) * 60))); q = np.real(i2(np.abs(Fp) * ph0)); hs = [np.percentile(x / x.std(), (1, 10, 50, 90, 99)) for x in (o, q)]
    print(f"    Z2 against f_phasemag with noise: histogram points {np.round(hs[0], 2)} and {np.round(hs[1], 2)}; spectra equal by construction")

print("FREQSHIFT")
def shift(p, kx, ky, side):
    F = f2(p); half = (KX * kx + KY * ky) > 0; edge = (KX * kx + KY * ky) == 0
    if side: F = F * (2 * half + edge)
    e = np.exp(2j * np.pi * (kx * Xn + ky * Yn) / N); return np.real(i2(F) * e)
t = np.cos(2 * np.pi * 20 * Xn / N) + np.cos(2 * np.pi * 40 * Xn / N)
for side in (0, 1): A = np.abs(f2(shift(t, 7, 0, side)))[0, :N // 2]; print("  F1", ("ring modulator", "single sideband")[side], "peaks at", np.nonzero(A > .1 * A.max())[0].tolist())
for n, p in pics.items():
    for kx, ky in ((3, 0), (12, 5), (40, 0)):
        s, q = shift(p, kx, ky, 1), shift(p, kx, ky, 0); B = np.stack([q.ravel(), np.ones(q.size), p.ravel()], 1); w = np.linalg.lstsq(B, s.ravel(), rcond=None)[0]; print(f"  F2 {n:11} shift {kx},{ky}: unlike the ring modulator {float((s.ravel() - B @ w).std() / s.std()):.2f}")
    save("freqshift_" + n.replace(" ", "_"), [p] + [.5 + .7 * shift(p, *c) for c in ((12, 5, 1), (12, 5, 0), (40, 0, 1), (40, 0, 0))])
