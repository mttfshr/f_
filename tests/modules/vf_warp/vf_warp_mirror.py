"""NumPy mirror of the codebox in src/f_vf_warp/definition.py, float32, in the codebox's order of operations.
Written 2026-12-07 from the source; edge_mode added 2026-12-30."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _read(tex):
    h, w = tex.shape[:2]
    x, y, _, _ = g.grid(h, w)
    return x, y


def vf_warp(src, field, gain=0.0, mix_pct=100.0, src_vecfield=1.0, bypass_gate=0.0, edge_mode=1):
    """Returns (composite, warped)."""
    x, y = _read(src)
    f = g.sample(field, x, y)
    ox = (f[..., 0] - F32(0.5)) * F32(2) * F32(gain)
    oy = (f[..., 1] - F32(0.5)) * F32(2) * F32(gain)
    if src_vecfield < 0.5:
        ox, oy = ox * 0, oy * 0
    u, v = x + ox, y + oy
    lo, hi = F32(0.001), F32(0.999)
    if edge_mode == 2:
        warped = g.sample(src, u, v)            # boundmode="wrap" is the default out-of-range behavior
    elif edge_mode == 3:
        fold = lambda t: F32(1) - np.abs(F32(1) - np.mod(np.abs(t), F32(2)))
        warped = g.sample(src, fold(u), fold(v), oob="clamp")
    else:
        warped = g.sample(src, np.clip(u, lo, hi), np.clip(v, lo, hi))
        if edge_mode == 0:
            inside = (u >= 0) & (u <= 1) & (v >= 0) & (v <= 1)
            warped = warped * inside[..., None].astype(F32)
    dry = g.sample(src, x, y)
    k, b = F32(mix_pct / 100.0), F32(bypass_gate)
    comp = dry * (1 - k) + warped * k
    return (comp * (1 - b) + dry * b).astype(F32), (warped * (1 - b) + dry * b).astype(F32)
