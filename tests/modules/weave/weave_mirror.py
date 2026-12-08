"""NumPy mirror of the codebox in src/f_weave/definition.py, float32, in the codebox's order of operations.
Written 2026-12-07 from the source; not benched against the GPU. The hashes are fract(sin(x) * 43758.5453), so the
irregular variants are not expected to match the GPU mark for mark. The three tagged modulation textures are not
mirrored (nothing tagged). The pix is @type char, so the outlet is stored 8-bit."""
import numpy as np
import gpu_sim as g

F32 = np.float32


def _fract(a):
    return a - np.floor(a)


def _mix(a, b, t):
    return a + (b - a) * t


def _smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), F32(0), F32(1))  # edges are reversed here (e0 > e1), never equal
    return t * t * (F32(3) - F32(2) * t)


def _hash21(a, b):
    return _fract(np.sin(a * F32(127.1) + b * F32(311.7)) * F32(43758.5453))


def _vnoise(a, b):
    ia, ib = np.floor(a), np.floor(b)
    fa, fb = a - ia, b - ib
    sa, sb = fa * fa * (F32(3) - F32(2) * fa), fb * fb * (F32(3) - F32(2) * fb)
    one = F32(1)
    return _mix(_mix(_hash21(ia, ib), _hash21(ia + one, ib), sa),
                _mix(_hash21(ia, ib + one), _hash21(ia + one, ib + one), sa), sb)


def weave(h, w, across_tex=None, along_tex=None, density=0.5, angle=0.0, weight=0.1, marklen=0.3, offset=0.5,
          phase=0.0, softness=0.0, variant=0, irreg=0.5, nscale=0.5, bypass=0.0):
    """Returns the one outlet. across_tex / along_tex stand for a connected inlet 0 / inlet 1."""
    x, y, _, _ = g.grid(h, w)
    a = F32(angle) * F32(np.pi)
    cs, sn = np.cos(a), np.sin(a)
    tex = None if across_tex is None else g.sample(across_tex, x, y)
    across = x * cs + y * sn if tex is None else tex[..., 0]
    along = x * -sn + y * cs if along_tex is None else g.sample(along_tex, x, y)[..., 0]
    scale = F32(2.0 ** (density * 5.0 - 1.0 + 4.0 * max(density - 0.5, 0.0)))

    vi = int(variant + 0.5)
    w_wob, w_smooth, w_hash = F32(vi in (1, 4)), F32(vi in (2, 4)), F32(vi == 3)
    k = F32(0.125 * 2.0 ** (nscale * 5.0))
    wt, ir, ml = [F32(min(max(v, 0.0), 1.0)) for v in (weight, irreg, marklen)]

    u0 = across * scale
    v0 = along * scale + F32(phase)
    wob = (_vnoise(u0 * k, v0 * k) - F32(0.5)) * F32(2)
    u = u0 + wob * ir * F32(0.4) * w_wob
    dist_line = np.abs(_fract(u) - F32(0.5))

    line = np.floor(u)
    line_hash = _fract(np.sin(line * F32(127.1)) * F32(43758.5453)) * F32(min(max(offset, 0.0), 1.0))
    pos = along * scale + F32(phase) + line_hash
    dist_mark = np.abs(_fract(pos) - F32(0.5))

    seed = _hash21(line, F32(3)) * F32(97)
    sm_w = (_vnoise(pos * k, seed) - F32(0.5)) * F32(2)
    sm_l = (_vnoise(pos * k + F32(41), seed + F32(13)) - F32(0.5)) * F32(2)
    mark_idx = np.floor(pos)
    hs_w = (_hash21(mark_idx, line) - F32(0.5)) * F32(2)
    hs_l = (_hash21(mark_idx + F32(17), line + F32(5)) - F32(0.5)) * F32(2)
    w_e = np.clip(wt * (F32(1) + ir * (sm_w * w_smooth + hs_w * w_hash)), F32(0), F32(1))
    l_e = np.clip(ml * (F32(1) + ir * (sm_l * w_smooth + hs_l * w_hash)), F32(0), F32(1))

    def edge(extent, dist):
        s, aa = F32(softness), F32(0.01)
        outer = extent + s * extent
        inner = np.minimum(extent * max(F32(1) - s, F32(0)), outer - aa)
        return _smoothstep(outer, inner, dist)

    mark = edge(w_e, dist_line) * edge(l_e, dist_mark)
    out = np.ones((h, w, 4), F32)
    out[..., :3] = mark[..., None] if tex is None else tex[..., :3] * mark[..., None]
    black = np.array([0, 0, 0, 1], F32)
    return g.store_char(_mix(out, black, F32(bypass)))
