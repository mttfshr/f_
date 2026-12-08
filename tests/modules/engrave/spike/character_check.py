"""character_check.py -- looks for line character and line segments on a ground (mock, 2026-12-07). Not shader code.

Across-line phase from the engrave mirror; segments come from a second phase field at 90 degrees with its own, longer
pitch (on the GPU: one of the unused plate phases in one-ink use), staggered by noise so ends do not line up.
Run as chain_check.py.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter

import chain_check as c
import engrave_mirror as m

F32 = np.float32
N, P = c.N, c.P
OFF = (0.0, 0.0, 0.0)
tensor = c.tensormap(gaussian_filter(c.lum, 30), 16, 1000)
dark = 1 - gaussian_filter(c.lum, 3)
rng = np.random.default_rng(3)
AA = 1.0 / (P * N)


def phase(pitch, offset):
    off = (offset,) * 3
    state = m.settle(tensor, N, N, pitch, 150, offsets=off)
    return m.draw(state, tensor, np.ones((N, N, 4), F32), pitch, offsets=off, parts=True)[1][..., 0]


def noise(sigma):
    v = gaussian_filter(rng.standard_normal((N, N)), sigma)
    return v / v.std()


across = phase(P, 0.0)
along = {k: phase(P * k, 90.0) for k in (8, 3)}
paper = np.array([0.93, 0.89, 0.80]) + 0.018 * (noise(1.0) + noise(6.0))[..., None]
INK = np.array([0.09, 0.08, 0.11])


def cover(width, soft=0.0, wobble=0.0):
    d = np.abs(across + wobble)
    return np.clip((width / 2 - d) / (AA + soft) + 0.5, 0, 1) * (width > 0)


def swell(t):
    """Hairline in the lights, fat in the darks, never quite solid."""
    return np.where(t > 0.04, 0.07 + 0.83 * np.clip(t, 0, 1) ** 1.6, 0.0)


def segments(k, duty):
    """0 at the gaps, rising to 1 mid-segment: multiply into the width for tapered ends."""
    s = along[k] + 0.22 * noise(P * N * 0.8)
    d = np.abs(s - np.round(s))
    return np.sqrt(np.clip(1 - (d / (duty / 2)) ** 2, 0, 1))


def on(ground, ink, a):
    return ground + (np.asarray(ink) - ground) * a[..., None]


white = np.ones((N, N, 3))
wash = on(paper, [0.62, 0.45, 0.33], np.clip(gaussian_filter(dark, 14) * 1.1 - 0.1, 0, 1))
night = np.broadcast_to(np.array([0.08, 0.10, 0.16]), (N, N, 3))
PANELS = [
    ("now: even edge", on(white, [0, 0, 0], cover(np.clip(dark, 0, 1)))),
    ("swell and hairline, on paper", on(paper, INK, cover(swell(dark), soft=0.03, wobble=0.025 * noise(3)))),
    ("long tapered strokes", on(paper, INK, cover(swell(dark) * segments(8, 0.9), soft=0.02))),
    ("short flicks", on(paper, INK, cover(swell(dark) * 1.1 * segments(3, 0.8), soft=0.02))),
    ("strokes over a tone ground", on(wash, INK, cover(swell(np.clip(dark * 1.5 - 0.45, 0, 1)) * segments(8, 0.85)))),
    ("light strokes on a dark ground", on(night, [0.92, 0.88, 0.76], cover(swell(1 - dark) * segments(8, 0.9), soft=0.02))),
]

if __name__ == "__main__":
    S, box = 720, (180, 90, 720, 630)  # a 540 px crop: head and camera
    sheet = Image.new("RGB", (3 * S, 2 * (S + 40)), "white")
    d = ImageDraw.Draw(sheet)
    full = Image.new("RGB", (3 * N, 2 * N), "white")
    for i, (label, img) in enumerate(PANELS):
        im = Image.fromarray((255 * np.clip(img, 0, 1)).astype(np.uint8))
        x, y = (i % 3) * S, (i // 3) * (S + 40)
        d.text((x + 10, y + 8), label, fill="black", font_size=24)
        sheet.paste(im.crop(box).resize((S - 6, S - 6), Image.LANCZOS), (x, y + 40))
        full.paste(im, ((i % 3) * N, (i // 3) * N))
    out = Path(__file__).parent / "out"
    sheet.save(out / "character_check.png")
    full.resize((3 * 720, 2 * 720), Image.LANCZOS).save(out / "character_full.png")
