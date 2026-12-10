"""Writes the f_convolve test images next to this script: IRs (512 x 512, white on black, centered) and one sparse source
(1024 x 1024). Sizes are integer multiples of the 256 grid, so the module's minify is exact.
Run:  uv run --no-project --with numpy --with pillow python3 tests/modules/convolve/testimages/make_images.py"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
N = 512


def save(name, img):
    img.save(HERE / name)
    print("wrote", name)


def canvas(n=N):
    img = Image.new("L", (n, n), 0)
    return img, ImageDraw.Draw(img)


c = N // 2
# star: five-point, filled
img, d = canvas()
pts = [(c + (230 if i % 2 == 0 else 95) * math.sin(i * math.pi / 5), c - (230 if i % 2 == 0 else 95) * math.cos(i * math.pi / 5)) for i in range(10)]
d.polygon(pts, fill=255)
save("ir_star.png", img)
# ring
img, d = canvas()
d.ellipse([c - 200, c - 200, c + 200, c + 200], fill=255)
d.ellipse([c - 160, c - 160, c + 160, c + 160], fill=0)
save("ir_ring.png", img)
# disc
img, d = canvas()
d.ellipse([c - 120, c - 120, c + 120, c + 120], fill=255)
save("ir_disc.png", img)
# soft Gaussian (a blur)
y, x = np.mgrid[0:N, 0:N]
g = np.exp(-((y - c) ** 2 + (x - c) ** 2) / (2 * 30.0 ** 2))
save("ir_gaussian.png", Image.fromarray((g * 255).astype(np.uint8)))
# sparse source: dots of three sizes, a short line, a dot near the right edge (Wrap leaks it to the left), one near the bottom
S = 1024
img = Image.new("L", (S, S), 0)
d = ImageDraw.Draw(img)
for (x0, y0, r) in [(250, 260, 10), (520, 200, 6), (760, 330, 14), (330, 640, 8), (600, 560, 4), (840, 700, 10), (1000, 500, 12), (480, 1000, 10)]:
    d.ellipse([x0 - r, y0 - r, x0 + r, y0 + r], fill=255)
d.line([(120, 860), (300, 800)], fill=255, width=7)
save("source_sparse.png", img)
