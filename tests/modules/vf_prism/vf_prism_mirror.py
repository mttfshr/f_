"""NumPy mirror of src/f_vf_prism/codebox_v17.gen, float32, in the codebox's order of operations (the eleven taps are
a loop here). Written 2026-12-07 from the source; checked against the GPU 2026-12-24 (bench_vf_prism.py). The pix is @type char, so every
outlet is stored 8-bit."""
import numpy as np
import gpu_sim as g

F32 = np.float32
WEIGHTS = [F32(v) for v in (0.0093, 0.0280, 0.0660, 0.1220, 0.1747, 0.2000)]
LO, HI = F32(0.001), F32(0.999)


def _mix(a, b, t):
    return a + (b - a) * t


def vf_prism(src, field, reach=0.05, spread=0.1, threshold=0.7, threshold_width=0.1, feather=0.1, gain=1.0,
             mix_pct=100.0, src_vecfield=1.0, bypass_gate=0.0, width=None, height=None, size=None):
    """Returns (composite, prism layer, dispersion vecfield). The two mod inlets are not mirrored (unconnected).
    width / height default to the output's size, `size` (h, w), which defaults to the source's own."""
    h, w = size or src.shape[:2]
    x, y, _, _ = g.grid(h, w)
    base = g.sample(src, x, y)
    raw = g.sample(field, x, y)
    connected = F32(1.0 if src_vecfield >= 0.5 else 0.0)
    live = (raw[..., 0] + raw[..., 1] >= F32(0.02)).astype(F32)
    fx = (raw[..., 0] - F32(0.5)) * F32(2) * connected * live
    fy = (raw[..., 1] - F32(0.5)) * F32(2) * connected * live
    r = F32(min(max(reach, 0.0), 0.3))
    s = F32(min(max(spread, 0.0), 0.5))
    asp = F32(width or w) / np.maximum(F32(height or h), F32(1))
    fxs = fx * asp                                       # on screen, in frame heights
    mag = np.maximum(np.sqrt(fxs * fxs + fy * fy), F32(0.0001))
    px, py = -fy / mag / asp, fxs / mag
    step = F32(feather) * (np.sin(s) * r * mag)

    rot = [(np.cos(s), np.sin(s)), (F32(1), F32(0)), (np.cos(-s), np.sin(-s))]  # R, G, B
    # each channel's displacement in frame fractions: turned on screen, x divided by the aspect again
    off = [((fx * cs - fy * sn / asp) * r, (fx * asp * sn + fy * cs) * r) for cs, sn in rot]
    lo, hi = F32(threshold), F32(threshold + threshold_width)
    layer = np.zeros((h, w, 3), F32)
    for c, (ox, oy) in enumerate(off):
        for k in range(-5, 6):
            tx, ty = x + px * F32(k) * step, y + py * F32(k) * step
            val = g.sample(src, np.clip(tx - ox, LO, HI), np.clip(ty - oy, LO, HI))[..., c]
            t = np.clip((val - lo) / np.maximum(hi - lo, F32(1e-6)), F32(0), F32(1))
            layer[..., c] += t * t * (F32(3) - F32(2) * t) * WEIGHTS[5 - abs(k)]

    driven = np.clip(base[..., :3] + layer * F32(gain), F32(0), F32(1))
    comp = base.copy()
    comp[..., :3] = _mix(base[..., :3], driven, F32(mix_pct / 100.0))
    prism = np.ones((h, w, 4), F32)
    prism[..., :3] = layer

    cx = sum(layer[..., c] * ox for c, (ox, _) in enumerate(off))
    cy = sum(layer[..., c] * oy for c, (_, oy) in enumerate(off))
    vec = np.empty((h, w, 4), F32)
    vec[..., 0] = np.clip(cx * F32(4) + F32(0.5), 0, 1)
    vec[..., 1] = np.clip(cy * F32(4) + F32(0.5), 0, 1)
    vec[..., 2], vec[..., 3] = 0.5, 1.0
    through = vec.copy()
    through[..., 0] = _mix(F32(0.5), raw[..., 0], connected)
    through[..., 1] = _mix(F32(0.5), raw[..., 1], connected)

    b = F32(bypass_gate)
    return tuple(g.store_char(_mix(a, z, b)) for a, z in ((comp, base), (prism, base), (vec, through)))
