"""NumPy mirror of the codebox in src/f_stipple/definition.py, float32, in the codebox's order of operations.
Written 2026-12-07 from the source; not benched against the GPU. Both hashes are fract(sin(large)), which depends
on the sin() precision, so individual dots are not expected to match the GPU's. The pix stores 8-bit."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _fract(a):
    return a - np.floor(a)


def _mix(a, b, t):
    return a + (b - a) * t


def _smoothstep(e0, e1, x):
    t = np.clip((x - e0) / np.maximum(e1 - e0, F32(1e-6)), F32(0), F32(1))
    return t * t * (F32(3) - F32(2) * t)


def stipple(src, freq=2.0, angle=0.0, anisotropy=0.5, threshold=0.5, softness=0.1, along_phase=0.0,
            across_phase=0.0, zoom=1.0, colorize=0.0, coarseness=20.0, src_mode=1.0, bypass_gate=0.0):
    """Returns (composite, stipple mask, displaced source), the three outlets."""
    h, w = src.shape[:2]
    x, y, _, _ = g.grid(h, w)
    theta = F32(angle) * F32(3.14159265 / 180.0)
    cx, sx = np.cos(theta), np.sin(theta)
    z = F32(max(zoom, 0.001))
    along = (x * cx + y * sx + F32(along_phase)) / z
    across = (-x * sx + y * cx + F32(across_phase)) / z

    col = g.sample(src, x, y)
    luma = col[..., 0]
    warp = luma * F32(threshold)
    prime = F32(43758.5) / F32(max(coarseness, 1.0))
    h_par = _fract(np.sin(along * F32(freq) * prime))
    h_iso = _fract(np.sin((along * F32(127.1) + across * F32(311.7)) * prime))
    field = _mix(h_iso, h_par, F32(anisotropy))

    half = F32(softness) * F32(0.5)
    source = _smoothstep(F32(threshold) - half, F32(threshold) + half, field)
    dither = _smoothstep(field - half, field + half, luma + F32(threshold) - F32(0.5))
    dots = _mix(source, dither, F32(src_mode))

    mask = np.ones((h, w, 4), F32)
    mask[..., :3] = dots[..., None]
    colored = np.ones((h, w, 4), F32)
    colored[..., :3] = col[..., :3] * dots[..., None]
    comp = _mix(mask, colored, F32(colorize * src_mode))

    du, dv = along + warp, across + warp * F32(0.5)
    moved = g.sample(src, np.clip(du * cx - dv * sx, F32(0.001), F32(0.999)),
                     np.clip(du * sx + dv * cx, F32(0.001), F32(0.999)))

    through = _mix(np.array([0, 0, 0, 1], F32), col, F32(src_mode))
    return tuple(g.store_char(_mix(o, through, F32(bypass_gate))) for o in (comp, mask, moved))
