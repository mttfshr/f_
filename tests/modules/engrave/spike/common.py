"""common.py -- the shared runner for candidates A, B, C and E (flat tone 0.5, 512 px, pitch 0.03).

Run a candidate:  uv run --no-project --with numpy --with scipy --with pillow python3 cand_x.py   (from this folder)
Writes out/<name>.png (rows = fields, columns = variants) and out/<name>.txt.
"""
import time
from pathlib import Path

import numpy as np

import fields as f
import metrics as mt
from cand_d_phase import N, P, T, SHIFT, measure

OUT = Path(__file__).parent / "out"


def along(name, shift=(0.0, 0.0)):
    return f.decode(f.tensor(name, N, shift))[0].astype(float)


def cover(v):
    """Ink where v > 0 (tone 0.5), with a texel-wide ramp."""
    gy, gx = np.gradient(v)
    return np.clip(v / np.maximum(np.hypot(gx, gy), 1e-9) + 0.5, 0.0, 1.0)


def run(tag, variants, names=f.NAMES):
    """variants: [(label, fn(name, shift) -> ink image)]."""
    from PIL import Image
    OUT.mkdir(exist_ok=True)
    lines = ["field      variant      area  angle   has  space    cv gap95  stab     s"]
    sheet = []
    for name in names:
        tiles = []
        for label, fn in variants:
            t0 = time.time()
            img = fn(name, (0.0, 0.0))
            secs = time.time() - t0
            m = measure(name, img)
            stab = mt.stability(img, fn(name, SHIFT), T)
            lines.append(f"{name:10s} {label:10s} {m['area']:6.3f} {m['angle']:6.1f} {m['has']:5.2f} {m['space']:6.2f} "
                         f"{m['cv']:5.2f} {m['gap95']:5.2f} {stab:5.3f} {secs:5.2f}")
            print(lines[-1], flush=True)
            tiles.append(np.pad(img, 4, constant_values=0.5))
        sheet.append(np.concatenate(tiles, axis=1))
    im = Image.fromarray((255 * (1 - np.concatenate(sheet, axis=0))).astype(np.uint8))
    im.resize((390 * len(variants), 390 * len(names)), Image.LANCZOS).save(OUT / f"{tag}.png")
    (OUT / f"{tag}.txt").write_text("\n".join(lines) + "\n")
