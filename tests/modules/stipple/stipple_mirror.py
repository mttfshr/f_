"""NumPy mirror of src/f_stipple/codebox_stipple.gen (with no tensor, also of the codebox before it), float32, in the codebox's order of operations.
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


DIRECTIONS = 16
CAP = 0.8       # fastest the followed lines run, radians a pixel


def hash12(a, b):
    x, y = _fract(np.asarray(a, F32) * F32(0.1031)), _fract(np.asarray(b, F32) * F32(0.1031))
    z = x
    d = x * (y + F32(33.33)) + y * (z + F32(33.33)) + z * (x + F32(33.33))
    x, y, z = x + d, y + d, z + d
    return _fract((x + y) * z)


def followed(tensor, h_par, theta, step, dx, dy, follow, directions=DIRECTIONS):
    """The hash that stands in for the parallel one: lines along the tensor, or one random phase per pixel where it has no direction.
    step: radians a pixel. dx, dy: the slide, in frames."""
    h, w = tensor.shape[:2]
    x, y, ix, iy = g.grid(h, w)
    a, b, c = tensor[..., 0], tensor[..., 1], tensor[..., 2]
    total, p, q = a + c, a - c, (b - F32(0.5)) * F32(4)
    patched = (total >= 1e-6) | (b >= 0.25)
    directional = np.where(total >= 1e-6, np.clip(np.sqrt(p * p + q * q) / np.maximum(total, F32(1e-6)), 0, 1), 0)
    slot = (F32(0.5) * np.arctan2(q, p + F32(1e-7)) + theta) * F32(directions / np.pi) % directions
    low = np.floor(slot)
    k = (low + (hash12(ix + 11, iy + 53) < slot - low)) % directions * F32(np.pi / directions)
    px, py = (x + dx) * F32(w), (y + dy) * F32(h)
    line = _fract(np.sin((px * np.cos(k) + py * np.sin(k)) * F32(step)))
    free = _fract(np.sin(hash12(np.floor(px) + F32(197), np.floor(py) + F32(151)) * F32(6.2831853)))
    new = np.where(hash12(ix + 71, iy + 29) < directional, line, free)
    return np.where(patched & (hash12(ix + 131, iy + 97) < follow), new, h_par).astype(F32)


def stipple(src, freq=2.0, angle=0.0, anisotropy=0.5, threshold=0.5, softness=0.1, along_phase=0.0,
            across_phase=0.0, zoom=1.0, colorize=0.0, coarseness=20.0, src_mode=1.0, bypass_gate=0.0,
            tensor=None, follow=1.0, cap=CAP, directions=DIRECTIONS):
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
    if tensor is not None:
        h_par = followed(tensor, h_par, theta, min(freq * float(prime) / (float(z) * h), cap),
                         F32(along_phase * cx - across_phase * sx), F32(along_phase * sx + across_phase * cx), follow, directions)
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
