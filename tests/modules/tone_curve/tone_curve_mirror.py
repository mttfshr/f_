"""NumPy mirror of src/f_tone_curve/codebox_tone_curve.gen, float32, in the codebox's order of operations.
Written 2026-12-07 from the source; not yet benched against the GPU."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _read(tex):
    h, w = tex.shape[:2]
    x, y, _, _ = g.grid(h, w)
    return x, y


def _smoothstep(e0, e1, x):
    if e0 == e1:  # undefined in GLSL; taken as a hard step (inferred, not probed)
        return (x >= e0).astype(F32)
    t = np.clip((x - F32(e0)) / F32(e1 - e0), 0, 1)
    return t * t * (F32(3) - F32(2) * t)


def tone_curve(src, shadows=0.0, midtones=0.0, highlights=0.0, low_mid=0.33, mid_high=0.67, edge_falloff=0.0, bypass=0.0):
    x, y = _read(src)
    s = g.sample(src, x, y)
    rgb = s[..., :3]
    lm, mh = min(low_mid, mid_high), max(low_mid, mid_high)
    lum = F32(0.299) * rgb[..., 0] + F32(0.587) * rgb[..., 1] + F32(0.114) * rgb[..., 2]
    sw = F32(1) - _smoothstep(lm - edge_falloff, lm + edge_falloff, lum)
    hw = _smoothstep(mh - edge_falloff, mh + edge_falloff, lum)
    mw = np.maximum(F32(1) - sw - hw, 0)
    lift = F32(shadows) * sw + F32(midtones) * mw + F32(highlights) * hw
    out = np.clip(rgb + lift[..., None], 0, 1)
    eff = F32(1.0 - bypass)
    res = s.copy()
    res[..., :3] = rgb * (1 - eff) + out * eff
    return res.astype(F32)
