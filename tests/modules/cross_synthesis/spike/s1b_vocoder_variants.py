"""S1b: more spatial-vocoder options on the real pair (portrait A, gravel B).
Claude, offline, 2026-12-10, at Matt's request ("see more vocoder options").

S1 found the 3-band vocoder on the real pair weak: the portrait showed only as soft
blur patches. This script varies, one at a time: band count and top sigma, the
gain vs normalized form, and where the residual (the lowpass left after the bands)
comes from. Numbers are proxies; the look is Matt's. Outputs a labeled montage in
scratch/cross_synthesis_s1/ (gitignored).

Run: uv run --no-project --with numpy --with scipy --with pillow python3 \
         tests/modules/cross_synthesis/spike/s1b_vocoder_variants.py
"""
import os
import sys
import numpy as np
from scipy.ndimage import gaussian_filter
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(__file__))
import s1_cross_synthesis as s1  # noqa: E402  (main() is guarded)

N = s1.N
OUT = s1.OUT


def split(x, sigs):
    g = [x] + [gaussian_filter(x, s, mode="reflect") for s in sigs]
    return [g[i] - g[i + 1] for i in range(len(sigs))], g[-1]


def env(band, s):
    return gaussian_filter(np.abs(band), 2 * s, mode="reflect")


def vocode(A, B, sigs, form, resid, eps=0.02, clamp=8.0):
    """resid: fraction of the lowpass residual taken from A (0 = B's, 1 = A's)."""
    bA, rA = split(A, sigs)
    bB, rB = split(B, sigs)
    out = (1 - resid) * rB + resid * rA
    for k, sg in enumerate(sigs):
        eA, eB = env(bA[k], sg), env(bB[k], sg)
        gain = eA / (eA.mean() + 1e-12) if form == "gain" else eA / (eB + eps)
        out = out + bB[k] * np.clip(gain, 0, clamp)
    return out


S3 = (1.0, 3.0, 9.0)          # S1's setting
S6 = (1.0, 2.0, 4.0, 8.0, 16.0, 32.0)

VARIANTS = [
    ("3 band, gain (S1)", S3, "gain", 0.0),
    ("6 band to 32, gain", S6, "gain", 0.0),
    ("6 band to 32, normalized", S6, "normalized", 0.0),
    ("6 band, gain, A's lowpass", S6, "gain", 1.0),
    ("6 band, norm., A's lowpass", S6, "normalized", 1.0),
    ("6 band, gain, 50% A lowpass", S6, "gain", 0.5),
]


def stretch(i):
    if 0 <= i.min() and i.max() <= 1:
        return i
    lo, hi = np.percentile(i, [1, 99])
    return np.clip((i - lo) / (hi - lo + 1e-12), 0, 1)


def main():
    A = s1.load_gray(os.path.join(OUT, "inputs", "nasa", "collins.jpg"), top=0.04)
    B = s1.load_gray(os.path.join(OUT, "inputs", "gravel", "gravel.jpg"))
    if A is None or B is None:
        sys.exit("inputs missing in scratch/cross_synthesis_s1/inputs/")
    bA, _ = split(A, S6)
    panels = [("A: portrait", A), ("B: gravel", B)]
    for name, sigs, form, resid in VARIANTS:
        o = vocode(A, B, sigs, form, resid)
        eo = [env(b, sg) for b, sg in zip(split(o, sigs)[0], sigs)]
        ea = [env(b, sg) for b, sg in zip(split(A, sigs)[0], sigs)]
        print(f"{name:30s} range [{o.min():+.2f}, {o.max():+.2f}]  corr(out, A) {s1.corr(o, A):+.2f}  "
              f"corr(out, B) {s1.corr(o, B):+.2f}  env corr with A per band "
              + " ".join(f"{s1.corr(x, y):+.2f}" for x, y in zip(eo, ea)))
        panels.append((name, stretch(o)))
    cols = 4
    rows = (len(panels) + cols - 1) // cols
    font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 15)
    im = Image.new("L", (cols * N, rows * (N + 22)), 255)
    d = ImageDraw.Draw(im)
    for i, (name, p) in enumerate(panels):
        x, y = (i % cols) * N, (i // cols) * (N + 22)
        d.text((x + 4, y + 3), name, fill=0, font=font)
        im.paste(Image.fromarray((np.clip(p, 0, 1) * 255).astype(np.uint8)), (x, y + 22))
    path = os.path.join(OUT, "vocoder_variants_real.png")
    im.save(path)
    print("wrote", os.path.relpath(path))


if __name__ == "__main__":
    main()
