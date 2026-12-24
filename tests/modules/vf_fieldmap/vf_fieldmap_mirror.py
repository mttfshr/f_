"""NumPy mirror of the codebox in src/f_vf_fieldmap/definition.py, float32, in the codebox's order of operations.
Written 2026-12-07 from the source. `width` and `height` are the render size (the source texture's own size if not given)."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _read(tex):
    h, w = tex.shape[:2]
    x, y, _, _ = g.grid(h, w)
    return x, y


def vf_fieldmap(src, gain=4.0, scale=0.004, rotate=0.0, thresh=0.0, bypass_gate=0.0, width=None, height=None):
    x, y = _read(src)
    s = F32(scale)
    sx = s * F32(height or src.shape[0]) / F32(width or src.shape[1])
    u = x * (F32(1) - F32(2) * sx) + sx
    v = y * (F32(1) - F32(2) * s) + s

    def lum(a, b):
        t = g.sample(src, a, b)
        return t[..., 0] * F32(0.299) + t[..., 1] * F32(0.587) + t[..., 2] * F32(0.114)

    gx = (lum(u + sx, v) - lum(u - sx, v)) * F32(gain)
    gy = (lum(u, v + s) - lum(u, v - s)) * F32(gain)
    a = F32(rotate * np.pi / 180.0)
    rx, ry = gx * np.cos(a) - gy * np.sin(a), gx * np.sin(a) + gy * np.cos(a)
    rx = rx / (F32(width or src.shape[1]) / F32(height or src.shape[0]))      # x is a fraction of the frame width
    k = F32(1) / np.maximum(np.maximum(np.abs(rx), np.abs(ry)), F32(1))
    out = np.empty(src.shape[:2] + (4,), F32)
    out[..., 0] = rx * k * F32(0.5) + F32(0.5)
    out[..., 1] = ry * k * F32(0.5) + F32(0.5)
    out[..., 2], out[..., 3] = 0.5, 1.0
    neutral = np.array([0.5, 0.5, 0.5, 1.0], F32)
    out = np.where((F32(thresh) >= lum(u, v))[..., None], neutral, out)
    return (out * (1 - F32(bypass_gate)) + neutral * F32(bypass_gate)).astype(F32)
