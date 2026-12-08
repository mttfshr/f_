"""NumPy mirror of src/f_grain/codebox_grain.gen, float32, in the codebox's order of operations.
Written 2026-12-07 from the source; not benched against the GPU. Every random choice is fract(sin(x) * 43758.5453),
which depends on the sin() precision, so individual grains are not expected to match the GPU's."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _hash(v):
    h = np.sin(np.asarray(v, F32)) * F32(43758.5453)
    return h - np.floor(h)


def _mix(a, b, t):
    return a + (b - a) * t


def _smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), F32(0), F32(1))
    return t * t * (F32(3) - F32(2) * t)


def grain(src, density=0.5, gain=1.0, size=0.0, size_var=0.0, shape=0.5, softness=0.0, jitter=0.0, fade=0.0,
          ch_diverge=0.0, luma_gate=0.0, displace=0.0, edge_mode=2, field=0.0, sv_seed=0.0, era_clock=0.0,
          mix_pct=100.0, src_mode=1.0, bypass_gate=0.0):
    """Returns (composite, grain mask, displaced source), the three outlets."""
    h, w = src.shape[:2]
    x, y, _, _ = g.grid(h, w)
    read = g.sample(src, x, y)
    gray = np.array([0.5, 0.5, 0.5, 1.0], F32)
    base = _mix(gray, read, F32(src_mode)).astype(F32)

    res = F32(4096.0)
    scale = F32(2.0 ** (12.0 * size))
    px = x * res * F32(w / h) / scale
    py = y * res / scale
    icx, icy = np.floor(px), np.floor(py)
    f0 = F32(np.floor(field))
    f1, bf = f0 + F32(1), F32(field) - f0

    best = second = bgx = bgy = None
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            cx, cy = icx + F32(dx), icy + F32(dy)
            jx = _mix(_hash((cx + f0) * F32(17543.2) + (cy + f0) * F32(8976.5)) - F32(0.5),
                      _hash((cx + f1) * F32(17543.2) + (cy + f1) * F32(8976.5)) - F32(0.5), bf)
            jy = _mix(_hash((cx + f0) * F32(5432.1) + (cy + f0) * F32(13579.8)) - F32(0.5),
                      _hash((cx + f1) * F32(5432.1) + (cy + f1) * F32(13579.8)) - F32(0.5), bf)
            ex = px - (cx + F32(0.5) + jx * F32(jitter))
            ey = py - (cy + F32(0.5) + jy * F32(jitter))
            d = ex * ex + ey * ey
            gx, gy = (cx + F32(0.5)) / res, (cy + F32(0.5)) / res
            if best is None:
                best, second, bgx, bgy = d, np.full_like(d, 9999.0), gx, gy
                continue
            near = d <= best
            second = np.where(near, best, np.minimum(second, d))
            bgx, bgy = np.where(near, gx, bgx), np.where(near, gy, bgy)
            best = np.where(near, d, best)
    nearest, next_d = np.sqrt(best), np.sqrt(second)

    ux = x + (_hash(bgx * F32(127.1) + bgy * F32(311.7)) - F32(0.5)) * F32(displace)
    uy = y + (_hash(bgx * F32(269.5) + bgy * F32(183.3)) - F32(0.5)) * F32(displace)
    inside = ((ux >= 0) & (ux <= 1) & (uy >= 0) & (uy <= 1)).astype(F32)
    disp_mask = F32(1)
    if edge_mode < 2:  # 0 clear, 1 clamp
        ux, uy = np.clip(ux, F32(0), F32(1)), np.clip(uy, F32(0), F32(1))
        if edge_mode < 1:
            disp_mask = inside
    elif edge_mode == 2:  # wrap
        ux, uy = ux - np.floor(ux), uy - np.floor(uy)
    else:  # mirror
        ux, uy = [F32(1) - np.abs((u * F32(0.5) - np.floor(u * F32(0.5))) * F32(2) - F32(1)) for u in (ux, uy)]

    p1 = _hash(bgx * F32(127.1) + bgy * F32(311.7))
    p2 = _hash(p1 * F32(263.77))
    era_raw = F32(era_clock) + p2
    era = np.floor(era_raw)
    phase = era_raw - era
    value = _hash(era * F32(127.1) + p1 * F32(311.7))
    col_g = _hash(bgx * F32(91.3) + bgy * F32(57.2)) - F32(0.5)
    col_b = _hash(bgx * F32(43.1) + bgy * F32(123.7)) - F32(0.5)
    sign = _hash(era * F32(263.7) + p1 * F32(419.2)) * F32(2) - F32(1)

    ramp = F32(max(min(fade * 0.125, 0.5), 0.001))
    intensity = np.minimum(_smoothstep(F32(0), ramp, phase), F32(1) - _smoothstep(F32(1) - ramp, F32(1), phase))

    boundary = (nearest + next_d) * F32(0.5)
    shape_t = _mix(nearest / np.maximum(boundary, F32(0.001)), nearest / F32(0.5), F32(shape))
    sv0 = F32(np.floor(sv_seed))
    sv1, svf = sv0 + F32(1), F32(sv_seed) - sv0
    size_a = _hash((bgx + sv0) * F32(213.7) + (bgy + sv0) * F32(157.3))
    size_b = _hash((bgx + sv1) * F32(213.7) + (bgy + sv1) * F32(157.3))
    cell = _mix(F32(1), _mix(size_a, size_b, svf), F32(size_var))
    shape_t = shape_t / np.maximum(cell, F32(0.001))
    feather = F32(_mix(0.02, 0.5, softness))
    falloff = F32(1) - _smoothstep(F32(1) - feather, F32(1), shape_t)

    visible = (value >= F32(1.0 - density)).astype(F32)
    cover = visible * falloff * intensity
    moved = _mix(base, g.sample(src, ux, uy), (cover * disp_mask)[..., None]).astype(F32)

    luma = F32(0.299) * base[..., 0] + F32(0.587) * base[..., 1] + F32(0.114) * base[..., 2]
    weight = _mix(F32(1) - luma, luma, F32(luma_gate * 0.5 + 0.5))
    weight = np.power(np.maximum(weight, F32(0)), F32(_mix(1.0, 3.0, abs(luma_gate))))
    luma_mod = _mix(F32(1), weight, F32(min(abs(luma_gate) * 2.0, 1.0)))
    layer = np.stack([sign, sign + col_g * F32(ch_diverge), sign + col_b * F32(ch_diverge)], axis=-1)
    layer = layer * (cover * F32(gain) * luma_mod)[..., None]

    comp = moved.copy()
    driven = np.clip(moved[..., :3] + layer, F32(0), F32(1))
    comp[..., :3] = _mix(moved[..., :3], driven, F32(mix_pct / 100.0))
    raw = np.ones_like(moved)
    raw[..., :3] = (sign * cover)[..., None]

    black = np.array([0, 0, 0, 1], F32)
    through = _mix(black, read, F32(src_mode))
    return tuple(_mix(o, through, F32(bypass_gate)).astype(F32) for o in (comp, raw, moved))
