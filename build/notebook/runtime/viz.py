"""viz.py -- shared display helpers for notebook cells. Textures in, uint8 (h, w, 3) out.

Display choices only (hue ramps, scalings); none of this is mirrored Max math.
"""
import numpy as np


def _u8(a):
    return (np.clip(a, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)


def hsv_to_rgb(h, s, v):
    """h, s, v: float arrays in 0..1 (h wraps). Returns float32 (..., 3) in 0..1."""
    h = np.mod(h, 1.0) * 6.0
    i = np.floor(h).astype(np.int32) % 6
    f = h - np.floor(h)
    p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
    r = np.choose(i, [v, q, p, p, t, v])
    g = np.choose(i, [t, v, v, q, p, p])
    b = np.choose(i, [p, p, t, v, v, q])
    return np.stack([r, g, b], axis=-1).astype(np.float32)


def tex_to_rgb(t):
    """An RGBA or RGB float texture: clip RGB to 0..1 and quantize."""
    return _u8(np.asarray(t)[..., :3])


def scalar_to_rgb(a, lo=0.0, hi=1.0):
    """A 2-D array (or a texture's R channel) on one fixed dark-blue to yellow ramp."""
    a = np.asarray(a)
    if a.ndim == 3:
        a = a[..., 0]
    x = np.clip((a - lo) / max(hi - lo, 1e-12), 0.0, 1.0)
    rgb = np.stack([np.clip(1.6 * x - 0.3, 0, 1), np.clip(1.4 * x - 0.1, 0, 1) ** 1.2,
                    np.clip(0.55 + 0.6 * x - 1.4 * x * x, 0, 1)], axis=-1)
    return _u8(rgb)


def signed_to_rgb(a, scale=1.0):
    """A signed 2-D array: negative blue, positive orange, zero black; |a| = scale is full."""
    a = np.asarray(a)
    if a.ndim == 3:
        a = a[..., 0]
    x = np.clip(a / scale, -1.0, 1.0)
    pos, neg = np.clip(x, 0, 1), np.clip(-x, 0, 1)
    return _u8(np.stack([pos, 0.55 * pos + 0.45 * neg, neg], axis=-1))


def vec_to_rgb(t, gain=1.0):
    """An f_vecfield_type.md texture (R, G encoded v * 0.5 + 0.5): hue is direction, value is magnitude."""
    t = np.asarray(t, dtype=np.float32)
    vx, vy = (t[..., 0] - 0.5) * 2.0, (t[..., 1] - 0.5) * 2.0
    mag = np.sqrt(vx * vx + vy * vy)
    hue = np.arctan2(vy, vx) / (2 * np.pi)
    return _u8(hsv_to_rgb(hue, np.ones_like(mag), np.clip(mag * gain, 0, 1)))


def tensor_to_rgb(t, packed=False):
    """An f_tensor_type.md texture. Outlet 0 (raw: Jxx, Jxy * 0.5 + 0.5, Jyy): hue is the dominant axis,
    value is the trace (clipped), saturation is coherence. packed=True reads outlet 1 (cos 2t, sin 2t
    packed, B trace, A coherence)."""
    t = np.asarray(t, dtype=np.float32)
    if packed:
        c, s = (t[..., 0] - 0.5) * 2.0, (t[..., 1] - 0.5) * 2.0
        theta2 = np.arctan2(s, c)
        val, coh = t[..., 2], t[..., 3]
    else:
        jxx, jxy, jyy = t[..., 0], (t[..., 1] - 0.5) * 2.0, t[..., 2]
        trace = jxx + jyy
        root = np.sqrt((jxx - jyy) ** 2 + 4 * jxy * jxy)
        theta2 = np.arctan2(2 * jxy, jxx - jyy)
        val, coh = trace, root / np.maximum(trace, 1e-6)
    hue = theta2 / (2 * np.pi)
    return _u8(hsv_to_rgb(hue, np.clip(coh, 0, 1), np.clip(val, 0, 1)))
