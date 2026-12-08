"""NumPy mirror of CODEBOX in src/f_masonry/definition.py (the same text the shipped patch holds, checked 2026-12-07),
float32, in the codebox's order of operations. Written 2026-12-07; not benched against the GPU.
Not mirrored: the three modulation inlets (all *_mod_amt_* at 0). `aspect` is w / h here; inside a live pix `dim`
may read 1 (gate G-masonry's square-output bug), which is the same thing for a square frame. The hashes are
fract(sin(x) * k), so colors, drift and skipped courses are not expected to match the GPU's one for one."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _fract(a):
    return a - np.floor(a)


def _hash(v):
    return _fract(np.sin(v) * F32(43758.5453))


def _mix(a, b, t):
    return a + (b - a) * t


def masonry(h, w, courses=8.0, bond=8.0, offset=0.0, angle=0.0, mortar=0.5, softness=0.0, regularity=1.0, drift=0.0,
            phase=0.0, speed_var=0.0, skip=1.0, width=0.5, roundness=0.0, course_color=0.0, brick_color=0.0,
            course_seed=0.0, brick_seed=0.0, src=None, bypass_gate=0.0):
    """Returns (composite, mask), the two outlets."""
    x, y, _, _ = g.grid(h, w)
    theta = F32(angle) * F32(np.pi / 180.0)
    ct, st = np.cos(theta), np.sin(theta)
    aspect = F32(w) / F32(h)
    px, py = x * aspect, y
    along = px * ct + py * st
    across = -px * st + py * ct
    cscale, bscale = F32(max(courses, 0.001)), F32(max(bond, 0.001))
    band = np.floor(across * cscale)
    cs, bs = F32(np.floor(course_seed)), F32(np.floor(brick_seed))

    base = along * bscale + band * F32(offset)
    band_hash = _fract(np.sin((band + cs) * F32(419.2)) * F32(43758.5))
    base = base + F32(phase) * (F32(1) + (band_hash - F32(0.5)) * F32(speed_var) * F32(2))
    slot0 = np.floor(base)

    drift_scale, pri_scale = F32(drift) * F32(0.5), (F32(1) - F32(regularity)) * F32(0.6)

    def candidate(s):
        d = _hash((s + bs) * F32(269.5) + band * F32(183.3)) - F32(0.5)
        p = _hash((s + bs) * F32(91.7) + band * F32(233.1)) - F32(0.5)
        rd = np.abs(base - (s + F32(0.5) + d * drift_scale))
        return rd - p * pri_scale, rd

    bd_m, rd_m = candidate(slot0 - F32(1))
    bd_0, rd_0 = candidate(slot0)
    bd_p, rd_p = candidate(slot0 + F32(1))
    take0 = bd_m >= bd_0
    slot = np.where(take0, slot0, slot0 - F32(1))
    bd = np.where(take0, bd_0, bd_m)
    rd = np.where(take0, rd_0, rd_m)
    takep = bd >= bd_p
    slot = np.where(takep, slot0 + F32(1), slot)
    rd = np.where(takep, rd_p, rd)

    cont = (_fract(np.sin((band + cs) * F32(591.3)) * F32(43758.5)) >= F32(1.0 - skip)).astype(F32)
    across_d = np.abs(_fract(across * cscale) - F32(0.5)) * F32(2)

    def unit(v, hi=1.0):
        return F32(min(max(v, 0.0), hi))

    width_e = max(unit(width, 2.0), F32(0.01))
    across_d = across_d / width_e
    along_d = rd * F32(2)
    final = _mix(np.maximum(along_d, across_d),
                 np.sqrt(along_d * along_d + across_d * across_d) * F32(0.7071), unit(roundness))

    band_col = [_hash((band + cs) * F32(k)) for k in (127.1, 91.3, 43.1)]
    mark_col = [_hash((slot + bs) * F32(a) + (band + cs) * F32(b))
                for a, b in ((127.1, 311.7), (57.2, 91.3), (123.7, 43.1))]

    size = F32(1) - unit(mortar)
    one_px = F32(1.0 / 640.0)
    aa_across = np.hypot(-st * one_px * aspect, ct * one_px) * cscale / width_e
    aa_along = np.hypot(ct * one_px * aspect, st * one_px) * bscale
    soft = F32(max(unit(softness), aa_across, aa_along))
    t = np.clip((final - (size + soft)) / (F32(-2) * soft), F32(0), F32(1))
    mark = t * t * (F32(3) - F32(2) * t) * cont

    comp = np.ones((h, w, 4), F32)
    for c in range(3):
        fg = mark * _mix(F32(1), mark_col[c], unit(brick_color))
        bg = _mix(F32(0), band_col[c], unit(course_color))
        comp[..., c] = _mix(bg, fg, mark)
    mask = np.ones((h, w, 4), F32)
    mask[..., :3] = mark[..., None]

    through = np.array([0, 0, 0, 1], F32) if src is None else g.sample(src, x, y)
    b = F32(bypass_gate)
    return tuple(_mix(o, through, b).astype(F32) for o in (comp, mask))
