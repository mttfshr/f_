"""NumPy mirror of the codebox in src/f_vf_split/definition.py, float32, in the codebox's order of operations.
Written 2026-12-07 from the source; not yet benched against the GPU."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _read(tex):
    h, w = tex.shape[:2]
    x, y, _, _ = g.grid(h, w)
    return x, y


def vf_split(src, bipolar=0.0, bypass_gate=0.0):
    """Returns (x_out, y_out) as float textures (bipolar values go below 0)."""
    x, y = _read(src)
    s = g.sample(src, x, y)

    def channel(c):
        v = c * (F32(1) - F32(bipolar)) + (c * F32(2) - F32(1)) * F32(bipolar)
        out = np.stack([v, v, v, np.ones_like(v)], axis=-1)
        return (out * (1 - F32(bypass_gate)) + s * F32(bypass_gate)).astype(F32)

    return channel(s[..., 0]), channel(s[..., 1])
