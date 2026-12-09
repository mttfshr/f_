"""spacing_check.py -- line spacing that follows tone: none, per area, continuous (mock, 2026-12-09).

Uses spacing_mirror.py (engrave_mirror.py plus a per-kernel across period kept in the field's B channel).
Run (from this folder):
  PYTHONPATH=../../../lib uv run --no-project --with numpy --with scipy --with pillow --with scikit-image python3 spacing_check.py
"""
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image
from skimage import data

import spacing_mirror as sm

F32 = np.float32
OUT = Path(__file__).parent / "out"


def render(pic, mode, **kw):
    sm.SPACING = mode
    t0 = time.time()
    r = sm.render(pic, sweeps=80, pitch=0.0095, **kw)
    print(f"  {mode}: {time.time() - t0:.0f}s", flush=True)
    return r


def to_img(a):
    return Image.fromarray((np.clip(a[..., :3], 0, 1) * 255).astype(np.uint8))


def rgba(gray):
    a = np.repeat(gray[..., None].astype(F32), 4, -1)
    a[..., 3] = 1
    return a


N = 1080
cam = np.asarray(Image.fromarray(data.camera()).resize((N, N), Image.BICUBIC), float) / 255
photo = rgba(cam)
ramp = rgba(np.tile(np.linspace(0.08, 0.92, 1080)[None, :], (1080, 1)))

for name, pic, kw in (("photo", photo, {}), ("ramp", ramp, dict(marks=0.0, cross_hatch=0.0, outline=0.0, length=3.0))):
    print(name)
    tiles = []
    for mode in ("none", "area", "cont"):
        printed, ink = render(pic, mode, **kw)[:2]
        tiles.append(printed)
        if name == "ramp":
            cols = [float(ink[:, i * 108:(i + 1) * 108].mean()) for i in range(10)]
            print("   ink by tenth:", " ".join(f"{c:.2f}" for c in cols))
            on = ink > 0.5  # line starts met walking down a column, per tenth: more = tighter lines
            runs = [float(np.mean([(np.diff(on[:, c].astype(int)) == 1).sum() for c in range(i * 108 + 10, (i + 1) * 108 - 10, 8)]))
                    for i in range(10)]
            print("   line starts per column:", " ".join(f"{r:5.0f}" for r in runs))
    sheet = np.concatenate(tiles if name == "photo" else [t[380:620] for t in tiles], axis=1 if name == "photo" else 0)
    to_img(sheet).save(OUT / f"spacing_{name}.png")
    if name == "photo":  # a crop of the face and coat at full size
        crop = np.concatenate([t[260:620, 300:660] for t in tiles], axis=1)
        to_img(crop).save(OUT / "spacing_photo_crop.png")
print("done")
