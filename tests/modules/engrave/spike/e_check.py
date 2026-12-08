"""e_check.py -- candidate E at the real size: 1080 px, pitch 0.012 (about 13 px), moving fields and a photograph.

Run:  uv run --no-project --with numpy --with scipy --with pillow --with scikit-image python3 e_check.py
"""
import numpy as np
from scipy.ndimage import gaussian_filter, sobel

import cand_d_phase as d
import cand_e_gabor as e
import common
import fields as f
import metrics as mt

N, P, T = 1080, 0.012, 0.5
d.N, d.P, e.N, e.P, common.N, common.P = N, P, N, P, N, P
OUT = d.Path(__file__).parent / "out"
base_along = e.along


def ink(c, tone):
    """Lines of duty `tone` from cos(phase), texel-wide ramp (|s| < tone / 2)."""
    gy, gx = np.gradient(c)
    v = c - np.cos(np.pi * tone)
    return np.where(tone >= 1, 1.0, np.clip(v / np.maximum(np.hypot(gx, gy), 1e-6) + 0.5, 0, 1) * (tone > 0))


def settle(lines):
    lines.append("settling at 1080/0.012, 9 taps: field sweeps cv angle gap95")
    for name in ("F1_23", "F2_rings", "F3_bend", "F5_saddle"):
        phi, done = None, 0
        for sweeps in (30, 100, 300):
            phi = e.kernels(name, (0, 0), sweeps - done, phi)[4]
            done = sweeps
            m = d.measure(name, e.gabor(0, 1, phi)(name, (0, 0)))
            lines.append(f"{name:10s} {sweeps:4d} {m['cv']:5.2f} {m['angle']:5.1f} {m['gap95']:5.2f}")
            print(lines[-1], flush=True)


def motion(lines, frames=90):
    """One sweep per frame while the field drifts about 1 texel per frame. `change` is the frame-to-frame stability
    figure (0 = still, about 1 = jumped)."""
    lines.append(f"motion, 1 sweep per frame, {frames} frames: field median_change worst_change end_cv")
    for name in ("F2_rings", "F3_bend", "F5_saddle"):
        phi = e.kernels(name, (0, 0), 100)[4]
        prev, change = None, []
        for k in range(frames):
            shift = (k / N, 0.4 * k / N)
            phi = e.kernels(name, shift, 1, phi)[4]
            img = e.gabor(0, 1, phi)(name, shift)
            if prev is not None:
                change.append(mt.stability(prev, img, T))
            prev = img
        e.along = lambda n_, s_: base_along(n_, shift)
        m = d.measure(name, img)
        e.along = base_along
        lines.append(f"{name:10s} {np.median(change):13.3f} {np.max(change):12.3f} {m['cv']:6.2f}")
        print(lines[-1], flush=True)


def photo():
    from PIL import Image
    from skimage import data
    lum = np.asarray(Image.fromarray(data.camera()).resize((N, N), Image.BICUBIC), float) / 255
    smooth = gaussian_filter(lum, 2.0)
    gx, gy = sobel(smooth, 1), sobel(smooth, 0)
    sheets = []
    for sigma in (8.0, 24.0):
        jxx, jxy, jyy = (gaussian_filter(v, sigma) for v in (gx * gx, gx * gy, gy * gy))
        doubled = (jxx - jyy) + 2j * jxy
        coh = np.abs(doubled) / np.maximum(jxx + jyy, 1e-9)
        w = np.clip((coh - 0.1) / 0.2, 0, 1) * np.clip((jxx + jyy) / 1e-3, 0, 1)
        # line axis = gradient axis + 90 deg (doubled: negate); weak structure falls back to 45 deg
        v = w * -doubled / np.maximum(np.abs(doubled), 1e-9) + (1 - w) * np.exp(1j * np.pi / 2)
        axis = 0.5 * np.angle(v)
        e.along = lambda n_, s_, a=axis: a
        c = e.gabor(300, 1, raw=True)("photo", (0, 0))
        sheets.append(ink(c, 1 - gaussian_filter(lum, 3.0)))
        e.along = base_along
    src = lum
    row = np.concatenate([src, 1 - sheets[0], 1 - sheets[1]], axis=1)
    Image.fromarray((255 * row).astype(np.uint8)).save(OUT / "e_photo.png")


if __name__ == "__main__":
    lines = []
    photo()
    settle(lines)
    motion(lines)
    (OUT / "e_check.txt").write_text("\n".join(lines) + "\n")
