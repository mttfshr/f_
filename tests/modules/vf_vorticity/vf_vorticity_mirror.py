"""NumPy mirror of the codebox in src/f_vf_vorticity/definition.py, float32, in the codebox's order of operations.
Written 2026-12-07 from the source; checked against the GPU 2026-12-24 (bench_vf_vorticity.py). Out-of-range reads wrap, as gpu_sim measured for
a pix fed by a pix. `dim` is a Param here: what it reads live inside the pix is not reliable."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def vf_vorticity(field, confinement=0.1, step_mode=0, step_n=1024.0, dim=(1.0, 1.0), bypass=0.0,
                 width=None, height=None):
    """Returns the one outlet, an encoded vecfield. width / height default to the field's own size (the render size)."""
    h, w = field.shape[:2]
    u, v, _, _ = g.grid(h, w)
    rw, rh = F32(width or w), F32(height or h)
    asp = rw / np.maximum(rh, F32(1))
    nx, ny = [(rw, rh), dim, (256.0, 256.0), (step_n, step_n)][int(step_mode)]
    sx, sy = F32(1.0) / F32(nx), F32(1.0) / F32(ny)

    def comp(a, b, c):
        return (g.sample(field, a, b)[..., c] - F32(0.5)) * F32(2)

    def curl(a, b):
        return ((comp(a + sx, b, 1) - comp(a - sx, b, 1)) / (F32(2) * sx * asp)
                - (comp(a, b + sy, 0) - comp(a, b - sy, 0)) * asp / (F32(2) * sy))

    wc = curl(u, v)
    dx = (curl(u + sx, v) - curl(u - sx, v)) / (F32(2) * sx * asp)
    dy = (curl(u, v + sy) - curl(u, v - sy)) / (F32(2) * sy)
    mag = np.maximum(np.sqrt(dx * dx + dy * dy), F32(0.00001))
    out_x = comp(u, v, 0) + F32(confinement) * (dy / mag) * wc / asp
    out_y = comp(u, v, 1) + F32(confinement) * (-(dx / mag)) * wc

    result = np.empty((h, w, 4), F32)
    result[..., 0] = out_x * F32(0.5) + F32(0.5)
    result[..., 1] = out_y * F32(0.5) + F32(0.5)
    result[..., 2], result[..., 3] = 0.5, 1.0
    b = F32(bypass)
    return (result * (1 - b) + g.sample(field, u, v) * b).astype(F32)
