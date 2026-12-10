"""S1: shared offline NumPy experiment for the cross-synthesis specs
(.specify/cross_synthesis/overview.md, S1). Claude, offline, 2026-12-09.

Material is SYNTHETIC (Matt gave no image pair): A = structure at several scales
(blobs, shapes, strokes), B = texture (white grain, fine stripes). Results are
numbers plus montage PNGs in scratch/cross_synthesis_s1/ for Matt to look at.
Numbers are proxies; the judgment "does B's grain follow A's layout" is by eye.

Run: uv run --no-project --with numpy --with scipy --with pillow python3 \
         tests/modules/cross_synthesis/spike/s1_cross_synthesis.py
"""
import os
import numpy as np
from scipy.ndimage import gaussian_filter
from PIL import Image

N = 256
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "..", "..", "scratch", "cross_synthesis_s1")
os.makedirs(OUT, exist_ok=True)


def norm01(x):
    lo, hi = x.min(), x.max()
    return (x - lo) / (hi - lo + 1e-12)


def corr(a, b):
    a = a.ravel() - a.mean()
    b = b.ravel() - b.mean()
    return float((a @ b) / (np.sqrt((a @ a) * (b @ b)) + 1e-12))


def make_A(rng):
    yy, xx = np.mgrid[0:N, 0:N] / N
    blobs = gaussian_filter(rng.standard_normal((N, N)), 14, mode="wrap")
    img = 0.35 * norm01(blobs)
    for _ in range(6):  # discs
        cx, cy, r = rng.uniform(0.15, 0.85, 2).tolist() + [rng.uniform(0.04, 0.14)]
        img += 0.5 * (((xx - cx) ** 2 + (yy - cy) ** 2) < r * r)
    img += 0.4 * ((abs(xx - 0.5) < 0.04) & (yy > 0.2) & (yy < 0.8))  # bar
    for k in range(4):  # strokes
        x0 = 0.1 + 0.2 * k
        img += 0.4 * ((abs(xx - x0 - 0.3 * yy) < 0.012) & (yy > 0.05))
    return norm01(gaussian_filter(img, 1.0, mode="wrap"))


def make_B_grain(rng):
    g = rng.standard_normal((N, N))
    g = g + 0.8 * gaussian_filter(rng.standard_normal((N, N)), 1.5, mode="wrap") * 2
    return norm01(g)


def make_B_stripes(rng):
    yy, xx = np.mgrid[0:N, 0:N]
    s = np.sin(2 * np.pi * (xx * 0.18 + yy * 0.07)) + 0.5 * np.sin(2 * np.pi * (xx * 0.05 - yy * 0.31))
    s = s + 0.6 * rng.standard_normal((N, N))
    return norm01(s)


# ---------- vocoder (spatial, 3 bands) ----------
SIG = (1.0, 3.0, 9.0)


def split(x):
    g = [x] + [gaussian_filter(x, s, mode="reflect") for s in SIG]
    bands = [g[i] - g[i + 1] for i in range(3)]
    return bands, g[3]  # bands (fine to coarse), residual


def env(band, s):
    return gaussian_filter(np.abs(band), 2 * s, mode="reflect")


def vocode(A, B, form, eps=0.02, clamp=8.0):
    bA, _ = split(A)
    bB, resB = split(B)
    out = resB.copy()
    for k in range(3):
        eA, eB = env(bA[k], SIG[k]), env(bB[k], SIG[k])
        if form == "gain":
            gain = eA / (eA.mean() + 1e-12)
        else:  # normalized
            gain = eA / (eB + eps)
        out += bB[k] * np.clip(gain, 0, clamp)
    return out, bA, bB


def vocoder_report(name, A, B):
    print(f"\n[vocoder] {name}")
    res = {}
    for form in ("gain", "normalized"):
        out, bA, bB = vocode(A, B, form)
        bO, _ = split(out)
        print(f"  form={form}: out range [{out.min():.2f}, {out.max():.2f}] (input 0..1)")
        for k in range(3):
            eA, eB, eO = env(bA[k], SIG[k]), env(bB[k], SIG[k]), env(bO[k], SIG[k])
            print(f"    band {k} (sigma {SIG[k]:g}): env corr with A: B alone {corr(eB, eA):+.2f} -> out {corr(eO, eA):+.2f}"
                  f" | fine detail kept (band corr out vs B) {corr(bO[k], bB[k]):+.2f}")
        res[form] = out
    return res


# ---------- phase / magnitude ----------
def swap(A, B):
    FA, FB = np.fft.fft2(A - A.mean()), np.fft.fft2(B - B.mean())
    mag = np.abs(FA) * np.exp(1j * np.angle(FB))
    return np.real(np.fft.ifft2(mag))


def hann2(n):
    w = np.hanning(n)
    return np.outer(w, w)


def swap_windowed(A, B):
    return swap(A * hann2(N), B * hann2(N))


def swap_tiles(A, B, t=32):
    out = np.zeros((N, N))
    wsum = np.zeros((N, N))
    w = hann2(t)
    for y in range(0, N - t + 1, t // 2):
        for x in range(0, N - t + 1, t // 2):
            pa = A[y:y + t, x:x + t]
            pb = B[y:y + t, x:x + t]
            FA = np.fft.fft2(pa * w - (pa * w).mean())
            FB = np.fft.fft2(pb * w - (pb * w).mean())
            r = np.real(np.fft.ifft2(np.abs(FA) * np.exp(1j * np.angle(FB))))
            out[y:y + t, x:x + t] += r * w
            wsum[y:y + t, x:x + t] += w * w
    return out / np.maximum(wsum, 1e-6)


def phasemag_report(name, A, B):
    print(f"\n[phase/magnitude] {name}: output = magnitude of A with phase of B")
    outs = {}
    for label, fn in (("global", swap), ("hann", swap_windowed), ("tiles32", swap_tiles)):
        o = fn(A, B)
        outs[label] = o
        print(f"  {label:8s}: corr with phase source B {corr(o, B):+.2f}, corr with magnitude source A {corr(o, A):+.2f}")
    return outs


# ---------- mid / side ----------
def midside_report(A, B):
    print("\n[mid/side] round trip, corrected decode A'=M+(S'-0.5), B'=M-(S'-0.5)")
    M = (A + B) / 2
    S = 0.5 + (A - B) / 2
    A2, B2 = M + (S - 0.5), M - (S - 0.5)
    print(f"  float exact: max err A {np.abs(A2 - A).max():.2e}, B {np.abs(B2 - B).max():.2e}")
    q = lambda x: np.round(np.clip(x, 0, 1) * 255) / 255
    Mq, Sq = q(M), q(S)
    A3, B3 = Mq + (Sq - 0.5), Mq - (Sq - 0.5)
    print(f"  8-bit M and S' stored: max err A {np.abs(A3 - A).max() * 255:.2f}/255, B {np.abs(B3 - B).max() * 255:.2f}/255"
          f" (target <= 1/255; note 1/255 bound is 1.0 here)")
    # the note's original (wrong) decode, for the record
    Aw = M + 2 * (S - 0.5)
    print(f"  note's original decode A'=M+2(S'-0.5): max err {np.abs(Aw - A).max():.2f} (confirms the correction)")
    for k in (0.0, 1.0, 3.0):
        Sk = 0.5 + k * (S - 0.5)
        Ak, Bk = M + (Sk - 0.5), M - (Sk - 0.5)
        over = float(((Ak < 0) | (Ak > 1) | (Bk < 0) | (Bk > 1)).mean())
        same = " (both outputs equal M)" if k == 0 and np.allclose(Ak, Bk) else ""
        print(f"  S scaled x{k:g}: outputs outside 0..1 on {over * 100:.1f}% of pixels{same}")


def load_gray(path, top=0.5):
    """Square crop (horizontal center; `top` = fraction of leftover height above the crop) -> N x N gray 0..1."""
    if not os.path.exists(path):
        return None
    im = Image.open(path).convert("L")
    w, h = im.size
    s = min(w, h)
    x0 = (w - s) // 2
    y0 = int((h - s) * top)
    im = im.crop((x0, y0, x0 + s, y0 + s)).resize((N, N), Image.LANCZOS)
    return np.asarray(im, dtype=np.float64) / 255.0


def save(name, imgs):
    def pn(i):  # percentile stretch for outputs outside 0..1 (edge weights can spike)
        if 0 <= i.min() and i.max() <= 1:
            return i
        lo, hi = np.percentile(i, [1, 99])
        return np.clip((i - lo) / (hi - lo + 1e-12), 0, 1)
    row = np.concatenate([pn(i) for i in imgs], axis=1)
    Image.fromarray((np.clip(row, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, name))


def main():
    rng = np.random.default_rng(12345)
    A = make_A(rng)
    pairs = {"A shapes / B grain": make_B_grain(rng), "A shapes / B stripes": make_B_stripes(rng)}
    for i, (name, B) in enumerate(pairs.items()):
        v = vocoder_report(name, A, B)
        save(f"vocoder_{i}.png", [A, B, v["gain"], v["normalized"]])
        p = phasemag_report(name, A, B)
        save(f"phasemag_{i}.png", [A, B, p["global"], p["hann"], p["tiles32"]])
    midside_report(A, list(pairs.values())[0])

    # Real pair (Matt's OK 2026-12-09): public-domain NASA portrait and gravel photo,
    # downloaded by hand into scratch/cross_synthesis_s1/inputs/ (see overview.md S1 results).
    nasa = load_gray(os.path.join(OUT, "inputs", "nasa", "collins.jpg"), top=0.04)
    gravel = load_gray(os.path.join(OUT, "inputs", "gravel", "gravel.jpg"))
    if nasa is not None and gravel is not None:
        v = vocoder_report("REAL: A portrait / B gravel", nasa, gravel)
        save("vocoder_real.png", [nasa, gravel, v["gain"], v["normalized"]])
        p1 = phasemag_report("REAL: magnitude gravel, phase portrait", gravel, nasa)
        save("phasemag_real_gravelmag_portraitphase.png", [gravel, nasa, p1["global"], p1["hann"], p1["tiles32"]])
        p2 = phasemag_report("REAL: magnitude portrait, phase gravel", nasa, gravel)
        save("phasemag_real_portraitmag_gravelphase.png", [nasa, gravel, p2["global"], p2["hann"], p2["tiles32"]])
        midside_report(nasa, gravel)
    print(f"\nmontages in {os.path.relpath(OUT)} (cols: A, B, then outputs)")


if __name__ == "__main__":
    main()
