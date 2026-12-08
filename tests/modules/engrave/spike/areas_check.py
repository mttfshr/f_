"""areas_check.py -- lines that DEFINE the areas of a picture (mock, 2026-12-07). Not shader code.

The picture is cut into areas; each area gets its own line system that stops at its edge, set by the area's own
shape (principal axis, bent around an "inflated" version of the shape). The mark follows tone: blank, dots, short
strokes, lines, crossed lines. Thin outlines where neighboring areas differ.
Two ways to cut areas: "segmented" (graph segmentation, a CPU step) and "bands" (tone bands, shader friendly).
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter, label, median_filter
from skimage import data
from skimage.segmentation import felzenszwalb, find_boundaries

import engrave_mirror as m

F32 = np.float32
N, P = 1080, 0.0095
AA = 1.0 / (P * N)
src = np.asarray(Image.fromarray(data.camera()).resize((N, N), Image.BICUBIC), float) / 255
lum = median_filter(src, 5)
dark = np.clip((1 - gaussian_filter(lum, 1.5) - 0.12) * 1.15, 0, 1)
rng = np.random.default_rng(5)
INK = np.array([0.10, 0.08, 0.09])


def noise(sigma):
    v = gaussian_filter(rng.standard_normal((N, N)), sigma)
    return v / v.std()


stagger = {k: 0.22 * noise(P * N * 0.7) for k in ("dot", "dash", "long")}
paper = np.array([0.94, 0.91, 0.83]) + 0.015 * (noise(1.0) + noise(8.0))[..., None]


def region_tensor(mask):
    """Direction field of one area: normal = across its long axis, bent by the inflated shape."""
    ys, xs = np.nonzero(mask)
    cov = np.cov(np.stack([xs, ys]))
    w, v = np.linalg.eigh(cov)
    elong = 1 - w[0] / max(w[1], 1e-9)
    major = v[:, 1] if elong > 0.25 else np.array([1.0, -0.8]) / np.hypot(1, 0.8)
    normal = np.array([-major[1], major[0]])
    h = np.sqrt(distance_transform_edt(mask) + 1.0)
    h = gaussian_filter(h, 14)
    gy, gx = np.gradient(h)
    g = np.percentile(np.hypot(gx, gy)[mask], 90) + 1e-9
    nx, ny = normal[0] + 0.8 * gx / g, normal[1] + 0.8 * gy / g
    r = np.maximum(np.hypot(nx, ny), 1e-9)
    nx, ny = nx / r, ny / r
    return np.stack([0.5 * nx * nx, 0.5 * nx * ny * 0.5 + 0.5, 0.5 * ny * ny, np.ones_like(nx)], -1).astype(F32)


def phase(tensor, pitch, offset):
    off = (offset,) * 3
    state = m.settle(tensor, N, N, pitch, 60, offsets=off)
    return m.draw(state, tensor, np.ones((N, N, 4), F32), pitch, offsets=off, parts=True)[1][..., 0]


def stroke(across, width, along=None, duty=1.0, shift=0.0):
    if along is not None:
        s = along + shift
        d = np.abs(s - np.round(s))
        width = width * np.sqrt(np.clip(1 - (d / (duty / 2)) ** 2, 0, 1))
    return np.clip((width / 2 - np.abs(across)) / AA + 0.5, 0, 1) * (width > 0.02)


def marks(tensor):
    """Ink coverage for one area's line system, mark type chosen by tone."""
    across = phase(tensor, P, 0.0)
    short = phase(tensor, P * 1.4, 90.0)
    mid = phase(tensor, P * 3.5, 90.0)
    long_ = phase(tensor, P * 9, 90.0)
    cross = phase(tensor, P * 1.5, 62.0)
    dots = stroke(across, np.full_like(dark, 0.42), short, 0.55, stagger["dot"])
    dashes = stroke(across, 0.2 + 0.5 * dark, mid, 0.8, stagger["dash"])
    lines = stroke(across, 0.1 + 0.75 * dark, long_, 0.96, stagger["long"])
    t = dark + 0.03 * noise(3)
    out = np.select([t < 0.10, t < 0.27, t < 0.46], [0.0 * t, dots, dashes], lines)
    return np.maximum(out, np.where(t > 0.74, stroke(cross, (t - 0.74) * 1.6), 0.0))


def engrave(regions):
    ink = np.zeros((N, N))
    for r in np.unique(regions):
        mask = regions == r
        ink[mask] = marks(region_tensor(mask))[mask]
    mean = np.zeros(int(regions.max()) + 1)
    for r in np.unique(regions):
        mean[r] = src[regions == r].mean()
    shade = gaussian_filter(mean[regions], 2.0)
    gy, gx = np.gradient(shade)
    edge = find_boundaries(regions, mode="thick") & (np.hypot(gx, gy) > 0.025)
    ink = np.maximum(ink, np.clip(gaussian_filter(edge.astype(float), 0.8) * 1.4, 0, 1))
    return paper + (INK - paper) * ink[..., None]


def segmented():
    return felzenszwalb(gaussian_filter(lum, 1.0), scale=900, sigma=1.0, min_size=2500)


def bands():
    q = np.digitize(gaussian_filter(lum, 7), [0.18, 0.40, 0.58, 0.74])
    out, n = np.zeros_like(q), 0
    for level in range(5):
        lab, k = label(q == level)
        out[lab > 0] = lab[lab > 0] + n
        n += k
    out = out.astype(int)
    sizes = np.bincount(out.ravel())
    small = sizes[out] < 1500
    if small.any():  # give slivers to the nearest big area
        i = distance_transform_edt(small, return_distances=False, return_indices=True)
        out = out[i[0], i[1]]
    return np.unique(out, return_inverse=True)[1].reshape(out.shape)


if __name__ == "__main__":
    out = Path(__file__).parent / "out"
    for name, make in (("segmented", segmented), ("bands", bands)):
        regions = make()
        print(name, len(np.unique(regions)), "areas", flush=True)
        img = Image.fromarray((255 * np.clip(engrave(regions), 0, 1)).astype(np.uint8))
        img.save(out / f"areas_{name}.png")
        img.crop((200, 80, 740, 620)).resize((1080, 1080), Image.LANCZOS).save(out / f"areas_{name}_crop.png")
