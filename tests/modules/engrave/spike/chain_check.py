"""chain_check.py -- what the line directions look like for different chains in front of f_engrave (2026-12-07).

A Python stand-in for f_tf_tensormap (3x3 Sobel, box radius, strength) in front of the engrave mirror, one ink,
dark lines on white. "diffused" is not available in Max today: the doubled-angle direction spread with a wide blur.
Run:  PYTHONPATH=../../../lib:..:. uv run --no-project --with numpy --with scipy --with pillow --with scikit-image python3 chain_check.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import correlate, gaussian_filter, uniform_filter
from skimage import data

import engrave_mirror as m

F32 = np.float32
N, P = 1080, 0.012
lum = np.asarray(Image.fromarray(data.camera()).resize((N, N), Image.BICUBIC), float) / 255
KX = np.array([[-1, 0, 1], [-2, 0, 2], [-1, 0, 1]], float)


def tensormap(img, radius, strength):
    gx, gy = correlate(img, KX, mode="nearest"), correlate(img, KX.T, mode="nearest")
    jxx, jxy, jyy = (uniform_filter(v, 2 * radius + 1, mode="nearest") for v in (gx * gx, gx * gy, gy * gy))
    return np.stack([jxx * strength, jxy * strength * 0.5 + 0.5, jyy * strength, np.ones_like(jxx)], -1).astype(F32)


def diffused(img, sigma):
    smooth = gaussian_filter(img, 4)
    gx, gy = correlate(smooth, KX, mode="nearest"), correlate(smooth, KX.T, mode="nearest")
    jxx, jxy, jyy = (gaussian_filter(v, sigma) for v in (gx * gx, gx * gy, gy * gy))
    scale = 0.5 / np.maximum(jxx + jyy, 1e-12)  # every pixel keeps a usable trace
    return np.stack([jxx * scale, jxy * scale * 0.5 + 0.5, jyy * scale, np.ones_like(jxx)], -1).astype(F32)


def engrave(tensor):
    tone = np.ones((N, N, 4), F32)
    tone[..., :3] = (1 - gaussian_filter(lum, 3))[..., None]
    off = (0.0, 0.0, 0.0)
    state = m.settle(tensor, N, N, P, 150, offsets=off)
    return 1 - m.draw(state, tensor, tone, P, offsets=off)[..., 0]


CASES = [("camera straight in (radius 3)", lambda: tensormap(lum, 3, 100)),
         ("radius 16", lambda: tensormap(lum, 16, 100)),
         ("blur 12 px, then radius 16", lambda: tensormap(gaussian_filter(lum, 12), 16, 1000)),
         ("blur 30 px, then radius 16", lambda: tensormap(gaussian_filter(lum, 30), 16, 1000)),
         ("direction spread 60 px (not built)", lambda: diffused(lum, 60))]

if __name__ == "__main__":
    S = 720
    sheet = Image.new("L", (3 * S, 2 * (S + 40)), 255)
    d = ImageDraw.Draw(sheet)
    panels = [("source", lum)] + [(label, engrave(make())) for label, make in CASES]
    for i, (label, img) in enumerate(panels):
        x, y = (i % 3) * S, (i // 3) * (S + 40)
        d.text((x + 10, y + 8), label, fill=0, font_size=24)
        sheet.paste(Image.fromarray((255 * np.clip(img, 0, 1)).astype(np.uint8)).resize((S - 6, S - 6), Image.LANCZOS), (x, y + 40))
    sheet.save(Path(__file__).parent / "out" / "chain_check.png")
