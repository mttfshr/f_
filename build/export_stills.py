#!/usr/bin/env -S uv run --script
# /// script
# dependencies = ["numpy"]
# ///
"""
export_stills.py -- write the drawn scenes (build/notebook/runtime/scenes.py) as PNGs for Max patches:
package/media/stills/f_still_<name>.png.

    uv run build/export_stills.py
"""
import struct
import sys
import zlib
from pathlib import Path

import numpy as np

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "build" / "notebook" / "runtime"))
import scenes  # noqa: E402

OUT = REPO_ROOT / "package" / "media" / "stills"
WIDTH, HEIGHT = 1280, 720
SQUARE = ("tiles", "leaves")    # also written HEIGHT x HEIGHT, for patches with a square render
T = 40    # the frame the moving scenes are taken at


def png(rgb):
    h, w, _ = rgb.shape
    raw = b"".join(b"\0" + row.tobytes() for row in rgb)

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))

    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def render(name, width=WIDTH):
    y = (np.arange(HEIGHT, dtype=np.float32) + 0.5) / HEIGHT
    x = (np.arange(width, dtype=np.float32) + 0.5 - width / 2) / HEIGHT + 0.5
    xx, yy = np.meshgrid(x, y)
    img = scenes.SCENES[name](xx, yy, T)
    return (np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name in scenes.SCENES:
        (OUT / f"f_still_{name}.png").write_bytes(png(render(name)))
    for name in SQUARE:
        (OUT / f"f_still_{name}_square.png").write_bytes(png(render(name, HEIGHT)))
    print(f"{len(scenes.SCENES) + len(SQUARE)} stills in {OUT.relative_to(REPO_ROOT)}")


if __name__ == "__main__":
    main()
