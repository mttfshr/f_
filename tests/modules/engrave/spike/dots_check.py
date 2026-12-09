"""dots_check.py -- a dot lattice that follows a field (mock, 2026-12-09).

Idea 5 from the discussion: the kernel state already holds continuous phases, so two of them at about one pitch each,
at 90 degrees, make a lattice. Here the along phase's pitch is set to the across pitch (PITCHES[1] = 1), and the
across and along sawtooth maps (draw's phase outlets) give each pixel's position in its lattice cell; a dot is drawn
at each cell center, its size from the tone. Lattice defects are expected where the field has a singularity.

Run (from this folder):
  PYTHONPATH=.. :../../../lib ... see below
  PYTHONPATH=..:../../../lib uv run --no-project --with numpy --with scipy --with pillow --with scikit-image python3 dots_check.py
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, label, center_of_mass
from skimage import data

import engrave_mirror as m

F32 = np.float32
OUT = Path(__file__).parent / "out"
N, P = 1080, 0.0095
PAPER, INK = m.PAPER, m.INK


def rgba(gray):
    a = np.repeat(gray[..., None].astype(F32), 4, -1)
    a[..., 3] = 1
    return a


def vec_from(vx, vy):
    v = np.zeros(vx.shape + (4,), F32)
    v[..., 0], v[..., 1], v[..., 2], v[..., 3] = vx * 0.5 + 0.5, vy * 0.5 + 0.5, 0.5, 1
    return v


def dots(pic, vec, **kw):
    """(print, ink, across map, along map, dark) with a lattice instead of lines."""
    m.PITCHES = (1.0, 1.0, 1.5)
    q = dict(pitch=P, marks=0.0, cross_hatch=0.0, outline=0.0, length=1.0, spacing=0.0, areas=4, bend=0.8)
    q.update(kw)
    r = m.render(pic, sweeps=80, vec=vec, **q)
    out = m.draw(r[2], r[3], r[4], pic, maps=True, **q)
    a, l = out[2] - 0.5, out[3] - 0.5  # cycles from the cell center, -0.5 to 0.5
    lum = r[4][..., 0]
    h, w = pic.shape[:2]
    lum = np.asarray(Image.fromarray(lum).resize((w, h), Image.BILINEAR))
    dark = np.clip((1 - lum - 0.12) * 1.15, 0, 1)
    radius = np.sqrt(dark / np.pi) * 1.05  # area share of the cell, in cell units
    d = np.hypot(a, l)
    aa = 1.0 / (P * h)
    ink = np.clip((radius - d) / aa + 0.5, 0, 1) * (dark > 0.06)
    printed = PAPER + (INK - PAPER) * ink[..., None]
    m.PITCHES = (1.0, 9.0, 1.5)
    return printed.astype(F32), ink, a, l


def lines(pic, vec, **kw):
    m.PITCHES = (1.0, 9.0, 1.5)
    q = dict(pitch=P, marks=0.0, cross_hatch=0.0, outline=0.0, length=3.0, spacing=0.0, areas=4, bend=0.8)
    q.update(kw)
    return m.render(pic, sweeps=80, vec=vec, **q)[0]


def nn_cv(ink, mask=None):
    """Spread of nearest-neighbor distance between dot centers, in pitches (0 = perfect lattice), and the count."""
    lab, n = label(ink > 0.5)
    c = np.array(center_of_mass(ink > 0.5, lab, range(1, n + 1))) / (P * N)
    if mask is not None:
        keep = mask[(c[:, 0] * P * N).astype(int).clip(0, N - 1), (c[:, 1] * P * N).astype(int).clip(0, N - 1)]
        c = c[keep]
    if len(c) < 20:
        return float("nan"), len(c)
    dd = np.hypot(c[:, None, 0] - c[None, :, 0], c[:, None, 1] - c[None, :, 1])
    np.fill_diagonal(dd, 9)
    nn = dd.min(1)
    return float(nn.std() / nn.mean()), len(c)


def img(a):
    return Image.fromarray((np.clip(a[..., :3], 0, 1) * 255).astype(np.uint8))


yy, xx = np.mgrid[0:N, 0:N].astype(F32) / N
flat = rgba(np.full((N, N), 0.45))
# straight field at 30 degrees
ang = np.radians(30)
straight = vec_from(np.full((N, N), np.cos(ang), F32), np.full((N, N), np.sin(ang), F32))
# rings around the center
rx, ry = xx - 0.5, yy - 0.5
rr = np.maximum(np.hypot(rx, ry), 1e-6)
rings = vec_from(-ry / rr, rx / rr)
# photo with a contour field from its blurred luminance
cam = np.asarray(Image.fromarray(data.camera()).resize((N, N), Image.BICUBIC), float) / 255
photo = rgba(cam)
g = gaussian_filter(cam, 10)
gy, gx = np.gradient(g)
mag = np.hypot(gx, gy)
s = np.clip(mag / (np.percentile(mag, 90) + 1e-9), 0, 1)
contour = vec_from(-gy / (mag + 1e-9) * s, gx / (mag + 1e-9) * s)

rows = []
for name, pic, vec in (("straight", flat, straight), ("rings", flat, rings), ("photo", photo, contour)):
    p_d, ink, a, l = dots(pic, vec)
    p_l = lines(pic, vec)
    mask = np.ones((N, N), bool)
    if name == "rings":  # judge away from the singular center
        mask = np.hypot(xx - 0.5, yy - 0.5) > 0.12
    cv, n = nn_cv(ink, mask)
    print(f"{name:9s} dots: {n:5d}, nearest-neighbor spacing cv {cv:.2f}")
    crop = (slice(300, 660), slice(300, 660)) if name == "photo" else (slice(360, 720), slice(360, 720))
    if name == "rings":
        crop = (slice(360, 720), slice(180, 540))
    rows.append(np.concatenate([p_l[crop][..., :3], p_d[crop]], axis=1))
img(np.concatenate(rows, axis=0)).save(OUT / "dots_check.png")
print("done")
