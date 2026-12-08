"""levels_check.py -- area-defined engraving built only from steps a shader can do, with style controls (2026-12-07).

  1. blur the tone and cut it into LEVELS (the areas);
  2. direction per level: a fixed angle for the level, bent by the gradient of that level's blurred mask (masks of up to
     four levels fit one RGBA blur);
  3. three phases per level, the three slots the module's state already has: across, along, cross;
  4. dots, dashes and lines all come from the ONE along phase, by taking whole multiples of it (stays continuous).
Controls: length, mix, swell, hairline, bend. Approximation in this mock: each level's lines settle over the whole
frame and are then cut by the mask (the shader would let a kernel talk only to kernels of its own level).
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, median_filter
from skimage import data

import engrave_mirror as m

F32 = np.float32
N, P = 1080, 0.0095
AA = 1.0 / (P * N)
CUTS = [0.22, 0.45, 0.66]  # four levels
ANGLES = [62.0, 18.0, 128.0, 0.0]  # line direction per level, darkest first (degrees; 0 = horizontal)
ALONG = 9.0  # along-phase pitch, in line pitches
src = np.asarray(Image.fromarray(data.camera()).resize((N, N), Image.BICUBIC), float) / 255
dark = np.clip((1 - gaussian_filter(median_filter(src, 5), 1.5) - 0.12) * 1.15, 0, 1)
level = np.digitize(gaussian_filter(median_filter(src, 5), 5), CUTS)
rng = np.random.default_rng(5)


def noise(sigma):
    v = gaussian_filter(rng.standard_normal((N, N)), sigma)
    return v / v.std()


stagger, wob, grain = 0.22 * noise(P * N * 0.7), noise(3), noise(3)
paper = np.array([0.94, 0.91, 0.83]) + 0.015 * (noise(1.0) + noise(8.0))[..., None]
INK = np.array([0.10, 0.08, 0.09])


def level_tensor(i, bend):
    soft = gaussian_filter((level == i).astype(float), 22)
    gy, gx = np.gradient(soft)
    g = np.hypot(gx, gy)
    scale = bend / (np.percentile(g, 95) + 1e-9)
    a = np.radians(ANGLES[i] + 90.0)
    nx, ny = np.cos(a) + scale * gx, np.sin(a) + scale * gy
    r = np.maximum(np.hypot(nx, ny), 1e-9)
    nx, ny = nx / r, ny / r
    return np.stack([0.5 * nx * nx, 0.5 * nx * ny * 0.5 + 0.5, 0.5 * ny * ny, np.ones_like(nx)], -1).astype(F32)


def phases(bend):
    out = []
    for i in range(len(CUTS) + 1):
        t = level_tensor(i, bend)
        three = []
        for pitch, off in ((P, 0.0), (P * ALONG, 90.0), (P * 1.5, 62.0)):
            offs = (off,) * 3
            state = m.settle(t, N, N, pitch, 60, offsets=offs)
            three.append(m.draw(state, t, np.ones((N, N, 4), F32), pitch, offsets=offs, parts=True)[1][..., 0])
        out.append(three)
        print("  level", i, flush=True)
    stacked = np.array(out)  # level, phase, y, x
    return [np.take_along_axis(stacked[:, k], level[None], 0)[0] for k in range(3)]


def segments(along, n, duty):
    s = n * along + stagger
    d = np.abs(s - np.round(s))
    return np.sqrt(np.clip(1 - (d / (duty / 2)) ** 2, 0, 1))


def render(ph, length, mix, swell, hairline, cross_amt=1.0):
    across, along, cross = ph
    d = np.abs(across + 0.02 * wob)
    t = np.clip(dark + 0.03 * grain, 0, 1)
    width = np.where(t > 0.07, hairline + (0.9 - hairline) * t ** swell, 0.0)

    def draw(w):
        return np.clip((w / 2 - d) / AA + 0.5, 0, 1) * (w > 0.02)

    # one mark everywhere: its length set by `length` (1 = unbroken, 0 = flicks)
    if length >= 0.99:
        single = draw(width)
    else:
        n = int(round(3.0 ** (1 - length) * (1 if length > 0.5 else 1.4)))
        single = draw(width * segments(along, max(n, 1), 0.8 + 0.18 * length))
    # mark by tone: dots, dashes, lines
    mixed = np.select([t < 0.10, t < 0.28, t < 0.48],
                      [0 * t, draw(np.full_like(t, 0.42) * segments(along, 6, 0.55)),
                       draw((0.2 + 0.5 * t) * segments(along, 3, 0.8))],
                      draw(width * segments(along, 1, 0.96)))
    ink = single + (mixed - single) * mix
    c = np.clip((np.maximum(t - 0.74, 0) * 1.6 / 2 - np.abs(cross)) / (1.0 / (1.5 * P * N)) + 0.5, 0, 1) * (t > 0.755)
    ink = np.maximum(ink, c * cross_amt)
    # outlines where the level changes
    ly, lx = np.gradient(gaussian_filter(level.astype(float), 0.7))
    ink = np.maximum(ink, np.clip((np.hypot(lx, ly) - 0.22) * 2.5, 0, 1) * 0.9)
    return paper + (INK - paper) * ink[..., None]


LOOKS = [("engraving mix", dict(length=1.0, mix=1.0, swell=1.6, hairline=0.08)),
         ("short flicks", dict(length=0.0, mix=0.0, swell=1.3, hairline=0.1, cross_amt=0.0)),
         ("swell and hairline", dict(length=1.0, mix=0.0, swell=1.6, hairline=0.07, cross_amt=0.0))]

if __name__ == "__main__":
    out = Path(__file__).parent / "out"
    ph = phases(0.8)
    sheet = Image.new("RGB", (3 * N, N + 60), "white")
    crops = Image.new("RGB", (3 * N, N + 60), "white")
    for i, (name, kw) in enumerate(LOOKS):
        img = Image.fromarray((255 * np.clip(render(ph, **kw), 0, 1)).astype(np.uint8))
        for target, tile in ((sheet, img), (crops, img.crop((200, 80, 740, 620)).resize((N, N), Image.LANCZOS))):
            ImageDraw.Draw(target).text((i * N + 16, 10), name, fill="black", font_size=40)
            target.paste(tile.crop((0, 0, N - 8, N)), (i * N, 60))
        img.save(out / f"levels_{name.split()[0]}.png")
    sheet.save(out / "levels_looks.png")
    crops.save(out / "levels_looks_crop.png")
