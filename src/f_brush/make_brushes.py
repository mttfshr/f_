"""Writes the built-in brush pictures, package/media/brushes/f_brush_<name>.png (256 x 256, white on black; x runs along the stroke).

    uv run --with numpy --with pillow python3 src/f_brush/make_brushes.py
"""
from pathlib import Path
import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "package" / "media" / "brushes"
N = 256
v, u = (np.mgrid[0:N, 0:N] + 0.5) / (N / 2) - 1
r = np.hypot(u, v)
px = 2 / N


def fill(d):                       # signed distance (negative inside) -> smooth edge
    return np.clip(0.5 - d / px, 0, 1)


def noise(cells, seed):
    g = np.random.default_rng(seed).random((cells + 1, cells + 1))
    t = np.linspace(0, cells, N, endpoint=False)
    i, f = t.astype(int), (t % 1)[None, :]
    a = g[i][:, i] * (1 - f) + g[i][:, i + 1] * f
    b = g[i + 1][:, i] * (1 - f) + g[i + 1][:, i + 1] * f
    return a * (1 - f.T) + b * f.T


lanes = np.random.default_rng(3)
bristle = np.zeros((N, N))
for c, w, a in zip(np.linspace(-0.82, 0.82, 7), lanes.uniform(0.05, 0.085, 7), lanes.uniform(0.7, 0.98, 7)):
    bristle = np.maximum(bristle, fill(np.maximum(np.abs(v - c) - w, np.abs(u) - a)))
BRUSHES = {
    "dot": fill(r - 0.95),
    "ring": fill(np.abs(r - 0.73) - 0.2),
    "square": fill(np.maximum(np.abs(u), np.abs(v)) - 0.78),
    "diamond": fill((np.abs(u) + np.abs(v) - 0.98) / 1.414),
    "cross": fill(np.maximum(np.minimum(np.abs(u), np.abs(v)) - 0.22, r - 0.98)),
    "triangle": fill(np.maximum(np.abs(v) * 0.894 + (u - 0.9) * 0.447, -u - 0.85)),
    "bristles": bristle,
    "chalk": fill(r - 0.95) * np.clip((0.6 * noise(24, 1) + 0.4 * noise(64, 2) - 0.36) * 6, 0, 1),
}
OUT.mkdir(parents=True, exist_ok=True)
for name, a in BRUSHES.items():
    Image.fromarray((a * 255 + 0.5).astype(np.uint8)).convert("RGB").save(OUT / f"f_brush_{name}.png")
print("wrote", len(BRUSHES), "brushes to", OUT)

# the module's picture in f_Launch and the menu bar: four of the shapes (it has no notebook cell for sync_thumbs.py)
tile = [Image.fromarray((BRUSHES[n] * 255 + 0.5).astype(np.uint8)).resize((52, 52), Image.LANCZOS) for n in ("ring", "cross", "triangle", "bristles")]
thumb = Image.new("RGB", (128, 128))
for k, t in enumerate(tile):
    thumb.paste(t.convert("RGB"), (8 + 60 * (k % 2), 8 + 60 * (k // 2)))
thumb.save(OUT.parent / "thumbs" / "f_brush_thumb.png")
