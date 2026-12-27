"""
tf_hatch_lines_mirror.py -- NumPy mirror of hatch's Lines style (.specify/stable/f_tf_hatch/spec_lines.md, T102).

One function per stage: blur (both passes), `axis` (hatch's own stage_e1), along, across, draw. `run` closes the loop.
Coordinates are texel units of the loop grid, texel centres at +0.5. The state is fed back once per frame.
"""
import numpy as np

import gpu_sim as g
import tf_hatch_mirror as m

F32 = np.float32
STEPS = 8               # along: taps per direction
TAPS = 7                # across: taps per side
TAP_STEP = 0.09         # across: tap spacing, in spacings
S1, S2 = 5.78, 23.12    # across: 2 sigma^2 of the narrow and wide Gaussians, in taps
NOISE_ZOOM = 1.0


def _uv(h, w):
    y, x = np.mgrid[0:h, 0:w].astype(F32)
    return (x + F32(0.5)) / F32(w), (y + F32(0.5)) / F32(h)


def _clamped(tex, u, v):
    return g.sample(tex, u, v, oob="clamp")


def blur(tex, soften, vertical, size):
    """blur_h / blur_v: 9 Gaussian taps, stride soften/4 texels of the `size`-texel grid."""
    h, w = size
    u, v = _uv(h, w)
    st = F32(soften * 0.25 / (h if vertical else w))
    acc = _clamped(tex, u, v).astype(F32)
    wsum = F32(1.0)
    for k in range(1, 5):
        wk = F32(np.exp(-k * k / 8.0))
        for sg in (1, -1):
            du, dv = (0, sg * k * st) if vertical else (sg * k * st, 0)
            acc = acc + wk * _clamped(tex, u + du, v + dv)
        wsum += 2 * wk
    return g.store_float32(acc / wsum)


def hash12(a, b):
    return m.hash12(a, b)


def uneven_steps(spacing, steps=STEPS):
    """Step lengths about spacing/5, 0.7 to 1.3 of it by the golden-ratio sequence. Equal steps that are a whole number
    of texels let a ripple of that period through along vertical lines (T102: the zigzag); uneven ones do not."""
    return [spacing / 5.0 * (0.7 + 0.6 * ((k * 0.6180339887) % 1.0)) for k in range(1, steps + 1)]


def along(aux, state, step_px, inject=0.02, restart=0.0, steps=STEPS):
    """Average the previous state along the axis field; a little fixed noise starts it. `aux` = stage_e1's output."""
    h, w = aux.shape[:2]
    u, v = _uv(h, w)
    x0, y0 = u * F32(w), v * F32(h)
    acc = state[..., 0].astype(F32).copy()          # own texel (the codebox samples at norm: a texel centre)
    a0 = g.nearest(aux, u, v)
    ca0, sa0 = _axis(a0)
    for sg in (1, -1):
        px, py = x0.copy(), y0.copy()
        dx, dy = F32(sg) * ca0, F32(sg) * sa0
        for k in range(steps):
            h_k = step_px[k] if np.ndim(step_px) else step_px      # one length, or one per step
            ax, ay = _axis(g.nearest(aux, px / F32(w), py / F32(h)))
            flip = np.where(ax * dx + ay * dy >= 0, F32(1), F32(-1))
            dx, dy = ax * flip, ay * flip
            # midpoint: go in the direction found half a step ahead (straight steps land outside a curve: creep)
            mx = np.clip(np.floor(px + F32(0.5 * h_k) * dx), 0, w - 1) + F32(0.5)
            my = np.clip(np.floor(py + F32(0.5 * h_k) * dy), 0, h - 1) + F32(0.5)
            ax, ay = _axis(g.nearest(aux, (mx / F32(w)).astype(F32), (my / F32(h)).astype(F32)))
            flip = np.where(ax * dx + ay * dy >= 0, F32(1), F32(-1))
            dx, dy = ax * flip, ay * flip
            px = px + F32(h_k) * dx
            py = py + F32(h_k) * dy
            acc = acc + _clamped(state, px / F32(w), py / F32(h))[..., 0]
    rnd = hash12(np.floor(x0), np.floor(y0))
    out = acc / F32(2 * steps + 1) + F32(inject) * (rnd - F32(0.5))
    out = out * F32(1 - restart) + rnd * F32(restart)
    return g.store_float32(np.repeat(out[..., None], 4, -1))


def _axis(a):
    """Unit axis from an aux sample; an unset axis (0, 0) falls back to horizontal."""
    c, s = a[..., 0], a[..., 1]
    n = np.sqrt(c * c + s * s)
    ok = n > F32(1e-6)
    return (np.where(ok, c / np.maximum(n, F32(1e-6)), F32(1)).astype(F32),
            np.where(ok, s / np.maximum(n, F32(1e-6)), F32(0)).astype(F32))


def across(smear, aux, spacing, bite=4.0):
    """Difference of Gaussians across the lines, around 0.5. The result is the state."""
    h, w = aux.shape[:2]
    u, v = _uv(h, w)
    ca, sa = _axis(g.nearest(aux, u, v))
    stx = -sa * F32(spacing * TAP_STEP / w)
    sty = ca * F32(spacing * TAP_STEP / h)
    a1 = a2 = smear[..., 0].astype(F32)
    s1 = s2 = 1.0
    for k in range(1, TAPS + 1):
        pair = (_clamped(smear, u + k * stx, v + k * sty)[..., 0]
                + _clamped(smear, u - k * stx, v - k * sty)[..., 0])
        w1, w2 = F32(np.exp(-k * k / S1)), F32(np.exp(-k * k / S2))
        a1, a2 = a1 + w1 * pair, a2 + w2 * pair
        s1, s2 = s1 + 2 * w1, s2 + 2 * w2
    out = np.clip(F32(0.5) + F32(bite) * (a1 / F32(s1) - a2 / F32(s2)), 0, 1).astype(F32)
    return g.store_float32(np.repeat(out[..., None], 4, -1))


def draw(state, aux, line=0.0, contrast=0.5, picture=None, tone=0.0, bypass=0.0):
    """E3 in Lines style: (styled, soft field), both gated by presence. State and aux are read at the output's texels."""
    h, w = state.shape[:2]
    u, v = _uv(h, w)
    s = g.nearest(state, u, v)[..., 0]
    vv = np.clip((s - F32(0.5)) * F32(0.6 + 1.4 * contrast) + F32(0.5), 0, 1)
    if picture is not None and tone > 0:
        p = g.sample(picture, u, v)
        lum = F32(0.2126) * p[..., 0] + F32(0.7152) * p[..., 1] + F32(0.0722) * p[..., 2]
        thr = F32(0.5) * F32(1 - tone) + np.clip(F32(1) - lum, F32(0.08), F32(0.92)) * F32(tone)
        vv = np.clip(vv + F32(0.5) - thr, 0, 1)
    wd = F32(0.5 + (0.03 - 0.5) * line)
    hard = m._smoothstep(F32(0.5) - wd, F32(0.5) + wd, vv)
    styled = vv + (hard - vv) * F32(line)
    pres = g.nearest(aux, u, v)[..., 3] * F32(1 - bypass)
    return (styled * pres).astype(F32), (vv * pres).astype(F32)


def run(tensor, frames, spacing=10.0, step_px=None, bite=4.0, inject=0.02, angle_offset=0.0, floor=0.0,
        soften=0.0, state=None, keep=()):
    """Close the loop for `frames` frames. Returns (state, aux, {frame: state} for the frames in `keep`)."""
    size = tensor.shape[:2]
    if soften > 0:
        tensor = blur(blur(tensor, soften, False, size), soften, True, size)
    aux = m.stage_e1(tensor, angle_offset, floor, "unsigned_nearest")
    if state is None:
        state = np.zeros(size + (4,), F32)
    step_px = uneven_steps(spacing) if step_px is None else step_px
    kept = {}
    for i in range(1, frames + 1):
        state = across(along(aux, state, step_px, inject), aux, spacing, bite)
        if i in keep:
            kept[i] = state[..., 0].copy()
    return state, aux, kept
