"""NumPy mirror of src/f_vf_flow/codebox_flow.gen, float32, in the codebox's order of operations.
Written 2026-12-07 from the source; not yet benched against the GPU."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _read(tex):
    h, w = tex.shape[:2]
    x, y, _, _ = g.grid(h, w)
    return x, y


def vf_flow(src, angle=0.0, spread=0.5, bypass_gate=0.0):
    x, y = _read(src)
    twopi = F32(2 * np.pi)
    theta = F32(angle) * twopi + (g.sample(src, x, y)[..., 0] - F32(0.5)) * F32(spread) * twopi
    out = np.empty(src.shape[:2] + (4,), F32)
    out[..., 0] = np.cos(theta) * F32(0.5) + F32(0.5)
    out[..., 1] = np.sin(theta) * F32(0.5) + F32(0.5)
    out[..., 2], out[..., 3] = 0.5, 1.0
    neutral = np.array([0.5, 0.5, 0.5, 1.0], F32)
    return (out * (1 - F32(bypass_gate)) + neutral * F32(bypass_gate)).astype(F32)
