# Permutation hash from webgl-noise, Copyright (C) 2011 Ashima Arts, (C) 2011-2016 Stefan Gustavson, MIT; see package/licenses/permutation-hash-MIT.txt
"""engrave_mirror.py -- NumPy mirror of the f_engrave shaders, revision 2 (area-defined engraving), float32.

The picture (and optionally a vecfield) comes in. The picture is cut into up to eight tone levels (the areas); each area has its own line direction
and its own line system (kernels only agree with kernels of their own level), so lines stop at area edges.

  pre_h, pre_v   blurred luminance, 640 x 360 (cuts the levels; also the tone)
  mask_h, mask_v the eight level masks (two textures), blurred, 320 x 180 (their gradient bends the lines around an area)
  field          per texel (640 x 360): line axis, level, and the across period in line pitches (the spacing)
  align          one texel per kernel in a fixed 320 x 180 state; R, G, B = phase across / along / cross;
                 A = level * 8 + axis + 4. One sweep per frame, fed back.
  draw           (two shaders, phase and draw) also the across and along phase maps; marks (dots, dashes, lines, flicks, cross, outline) -> print and ink mask

plate (2026-12-25, not in the shaders yet): 0 = Picture, as above; 1 = Plate, for a colored ink on black (an `f_separate`
plate). Its tone is 1 - the brightest channel, so full ink engraves like black and empty areas stay empty; the marks are the
plate's own color at full brightness (blurred color / its brightest channel) on black, so engraved plates add up to one print.
Paper leaves its lightest tones blank; a plate must not, or faint ink is lost. So in Plate mode dots start at FAINT_LO
coverage and grow until FAINT_HI, where they are the ordinary light dots; their area follows the coverage in between.

Lengths are in frame heights; x = norm.x * aspect. Earlier flow-field revision: spike/flow_mirror.py.
"""
import numpy as np
import gpu_sim as g

F32 = np.float32
PI, TWOPI = F32(np.pi), F32(2 * np.pi)
PRE_DIM, MASK_DIM, FIELD_DIM, STATE_DIM = (360, 640), (180, 320), (360, 640), (180, 320)
PITCHES = (1.0, 9.0, 1.5)  # across, along, cross, in line pitches
OFFSETS = (0.0, 90.0, 62.0)
FAINT_LO, FAINT_HI = 0.03, 0.22  # Plate mode: coverage where dots start, and where they reach full size
# line direction per level, darkest first; the lightest used level is horizontal
ANGLES = (62.0, 18.0, 128.0, 0.0)  # up to 4 areas
ANGLES8 = (62.0, 150.0, 18.0, 105.0, 45.0, 128.0, 80.0, 0.0)  # 5 to 8
CUTS = {2: (0.45,), 3: (0.30, 0.55), 4: (0.22, 0.45, 0.66)}
CUTS.update({n: tuple(0.16 + 0.6 * i / (n - 2) for i in range(n - 1)) for n in range(5, 9)})
MASK_SIGMA = 0.02
PAPER = np.array([0.94, 0.91, 0.83], F32)
INK = np.array([0.10, 0.08, 0.09], F32)
DEFAULTS = dict(pitch=0.0095, angle=0.0, bend=0.8, areas=4, smooth=0.005, length=1.0, mix=1.0, swell=1.6,
                hairline=0.08, cross=1.0, outline=0.9, field_amt=1.0, spacing=1.0, order=1.0, drift=0.0, lattice=0.0, tone_lo=0.0, tone_hi=1.0, tone_falloff=0.0, angle_spread=1.0, bypass=0.0, plate=0.0)


def finite(a):
    return np.where(np.isfinite(a), a, F32(0.0)).astype(F32)


def _perm(x):
    v = (F32(34.0) * x + F32(1.0)) * x
    return v - np.floor((v + F32(0.5)) / F32(289.0)) * F32(289.0)


def _wrap289(x):
    return x - np.floor((x + F32(0.5)) / F32(289.0)) * F32(289.0)


def hash01(ix, iy, k):
    return (_perm(_perm(_perm(_wrap289(ix)) + _wrap289(iy)) + F32(k)) + F32(0.5)) / F32(289.0)


def vnoise(x, y, k):
    ix, iy = np.floor(x), np.floor(y)
    fx, fy = x - ix, y - iy
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a, b = hash01(ix, iy, k), hash01(ix + 1, iy, k)
    c, d = hash01(ix, iy + 1, k), hash01(ix + 1, iy + 1, k)
    return (a + (b - a) * fx) * (1 - fy) + (c + (d - c) * fx) * fy


def _clamped(tex, u, v, fn=g.sample):
    h, w = tex.shape[:2]
    return fn(tex, np.clip(u, 0.5 / w, 1 - 0.5 / w), np.clip(v, 0.5 / h, 1 - 0.5 / h))


def _rgba(*planes):
    return np.stack(np.broadcast_arrays(*planes), -1).astype(F32)


def levels_of(lum, areas):
    return sum((lum > F32(c)).astype(F32) for c in CUTS[areas])


def pre_blur(tex, aspect, sigma, axis, luma, plate=0.0):
    """17-tap Gaussian on one axis, taps every sigma / 3. In plate mode R is the tone and G, B, A carry the blurred color
    (every reader of this texture takes R only, so Picture is untouched)."""
    u, v, _, _ = g.grid(*PRE_DIM)
    total, norm = 0.0, 0.0
    for i in range(-8, 9):
        w = F32(np.exp(-0.5 * (i / 3.0) ** 2))
        step = F32(i * sigma / 3.0)
        s = _clamped(tex, u + step / F32(aspect), v) if axis == 0 else _clamped(tex, u, v + step)
        s = finite(s)
        if plate >= 0.5:
            rgb = np.clip(s[..., :3], 0, 1)
            val = _rgba(F32(1.0) - rgb.max(-1), rgb[..., 0], rgb[..., 1], rgb[..., 2]) if luma else s
            total, norm = total + w * val, norm + w
            continue
        val = s[..., 0] * F32(0.299) + s[..., 1] * F32(0.587) + s[..., 2] * F32(0.114) if luma else s[..., 0]
        total, norm = total + w * val, norm + w
    lum = total / norm
    if plate >= 0.5:
        return lum.astype(F32)
    return _rgba(lum, lum, lum, F32(1.0))


def mask_blur(tex, aspect, areas, axis, first):
    u, v, _, _ = g.grid(*MASK_DIM)
    total, norm = 0.0, 0.0
    for i in range(-9, 10):
        w = F32(np.exp(-0.5 * (i / 3.6) ** 2))
        step = F32(i * MASK_SIGMA / 3.6)
        s = _clamped(tex, u + step / F32(aspect), v) if axis == 0 else _clamped(tex, u, v + step)
        if first:
            lv = levels_of(s[..., 0], areas)
            s = _rgba(*[(lv == k).astype(F32) for k in range(8)])
        total, norm = total + w * s, norm + w
    return (total / norm).astype(F32)


def spacing_mult(lum_tex, u, v, aspect, spacing):
    """Across period in line pitches: darker is tighter, from 0.6 to 1.8, scaled by spacing (0 = even).
    The tone is a 3 x 3 blur of the luminance (taps 0.0236 frame heights apart, sigma about 0.017)."""
    d = F32(0.0236)
    tone = 0.0
    for wy, dy in ((1, -1), (2, 0), (1, 1)):
        for wx, dx in ((1, -1), (2, 0), (1, 1)):
            tone = tone + F32(wx * wy / 16.0) * _clamped(lum_tex, u + dx * d / F32(aspect), v + dy * d)[..., 0]
    loose = F32(0.6) + F32(1.2) * np.clip((tone - F32(0.1)) / F32(0.8), 0, 1)
    return (F32(1.0) + F32(spacing) * (loose - F32(1.0))).astype(F32)


def field_stage(lum_tex, mask_tex, aspect, areas, angle, bend, vec=None, field_amt=1.0, spacing=1.0, spread=1.0):
    u, v, _, _ = g.grid(*FIELD_DIM)
    lv = levels_of(_clamped(lum_tex, u, v)[..., 0], areas)
    k = lv.astype(int)
    d = F32(1.0 / MASK_DIM[0])

    def own(uu, vv):
        return np.take_along_axis(_clamped(mask_tex, uu, vv), k[..., None], -1)[..., 0]

    gx = (own(u + d / F32(aspect), v) - own(u - d / F32(aspect), v)) / (2 * d)
    gy = (own(u, v + d) - own(u, v - d)) / (2 * d)
    table = ANGLES if areas <= 4 else ANGLES8
    # spread 1 = each area its own direction; 0 = every area the same (horizontal, then turned by angle)
    a = np.radians(np.array(table, F32))[np.clip(k + len(table) - areas, 0, len(table) - 1)] * F32(spread) + F32(np.radians(angle)) + PI / 2
    scale = F32(bend * MASK_SIGMA * 2.5)
    nx, ny = np.cos(a) + scale * gx, np.sin(a) + scale * gy
    theta = np.arctan2(ny, nx + F32(1e-7)) - PI / 2
    c2, s2 = np.cos(2 * theta), np.sin(2 * theta)
    if vec is not None:  # lines run along the vectors, as strongly as the vector is long
        s = finite(_clamped(vec, u, v))
        vx, vy = (s[..., 0] - F32(0.5)) * 2 * F32(aspect), (s[..., 1] - F32(0.5)) * 2      # on screen, in frame heights
        wt = F32(field_amt) * np.clip(np.sqrt(vx * vx + vy * vy) * 4, 0, 1)
        phi = np.arctan2(vy, vx + F32(1e-7)) + F32(np.radians(angle))
        c2, s2 = c2 + (np.cos(2 * phi) - c2) * wt, s2 + (np.sin(2 * phi) - s2) * wt
    axis = F32(0.5) * np.arctan2(s2, c2 + F32(1e-7))
    return _rgba(axis, lv, spacing_mult(lum_tex, u, v, aspect, spacing), F32(1.0))


def prepare(picture, pitch, angle, bend, areas, smooth, field_amt=1.0, spacing=1.0, angle_spread=1.0, vec=None, plate=0.0, **_):
    """Everything before the feedback loop: (blurred luminance, field)."""
    h, w = picture.shape[:2]
    aspect = w / h
    lum = pre_blur(pre_blur(picture, aspect, smooth, 0, True, plate), aspect, smooth, 1, False, plate)
    mask = mask_blur(mask_blur(lum, aspect, areas, 0, True), aspect, areas, 1, False)
    return lum, field_stage(lum, mask, aspect, areas, angle, bend, vec, field_amt, spacing, angle_spread)


def pitch_used(aspect, pitch):
    return max(pitch, 1.0 / STATE_DIM[0], aspect / STATE_DIM[1])


def grid_dim(width, height, pitch):
    p = pitch_used(width / height, pitch)
    return int(np.ceil(1.0 / p - 1e-4)), int(np.ceil(width / height / p - 1e-4))


def centers(ix, iy, p):
    return ((ix + F32(0.35) + F32(0.3) * hash01(ix, iy, 0)) * F32(p),
            (iy + F32(0.35) + F32(0.3) * hash01(ix, iy, 1)) * F32(p))


def _state_at(state, ix, iy):
    return g.nearest(state, (ix + F32(0.5)) / F32(STATE_DIM[1]), (iy + F32(0.5)) / F32(STATE_DIM[0]))


def _decode(a):
    level = np.floor(a / F32(8.0))
    return level, a - level * F32(8.0) - F32(4.0)


def _normal(axis, offset):
    a = axis + PI / 2 + F32(np.radians(offset))
    return np.cos(a), np.sin(a)


def pitches(length, lattice=0.0):
    """Across, along, cross periods in line pitches; length above 1 stretches the along period, and lattice brings
    it down (geometrically) to one pitch, so the across and along phases make a dot lattice."""
    return (PITCHES[0], float((PITCHES[1] * max(length, 1.0)) ** (1.0 - lattice)), PITCHES[2])


def align(state, field, width, height, pitch, length=1.0, order=1.0, lattice=0.0):
    aspect = width / height
    p = pitch_used(aspect, pitch)
    rows, cols = grid_dim(width, height, pitch)
    _, _, ix, iy = g.grid(rows, cols)
    cx, cy = centers(ix, iy, p)
    here = _clamped(field, cx / F32(aspect), cy, g.nearest)
    axis, level = here[..., 0], here[..., 1]
    own = _state_at(state, ix, iy)
    flip = np.where(np.cos(axis - _decode(own[..., 3])[1]) < 0, F32(-1.0), F32(1.0))
    near = []
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx or dy:
                jx, jy = ix + F32(dx), iy + F32(dy)
                inside = ((jx >= 0) & (jx < cols) & (jy >= 0) & (jy < rows)).astype(F32)
                ox, oy = centers(jx, jy, p)
                st = _state_at(state, jx, jy)
                lv, ax = _decode(st[..., 3])
                wt = inside * np.exp(0 - ((cx - ox) ** 2 + (cy - oy) ** 2) / F32(0.49 * p * p))
                wt = wt * np.where(lv == level, F32(1.0), F32(0.02)) * F32(order)
                mj = _clamped(field, ox / F32(aspect), oy, g.nearest)[..., 2]
                near.append((wt, cx - ox, cy - oy, ax, st, mj))
    full = np.zeros(STATE_DIM + (4,), F32)
    out = full[:rows, :cols]
    out[..., 3] = level * F32(8.0) + axis + F32(4.0)
    for c, (mult, offset) in enumerate(zip(pitches(length, lattice), OFFSETS)):
        k = TWOPI / F32(p * mult)
        nx, ny = _normal(axis, offset)
        phi = flip * own[..., c]
        # order below 1 pulls the kernel toward its own random phase: Gabor noise instead of stripes
        anchor = TWOPI * hash01(ix, iy, F32(2 + c))
        re = np.cos(phi) * F32(0.3) + F32(3.0 * (1 - order)) * np.cos(anchor)
        im = np.sin(phi) * F32(0.3) + F32(3.0 * (1 - order)) * np.sin(anchor)
        for wt, ex, ey, ax, st, mj in near:
            mx, my = _normal(ax, offset)
            s = np.where(nx * mx + ny * my < 0, F32(-1.0), F32(1.0))
            kk = k / mj if c == 0 else k
            there = st[..., c] + kk * (mx * ex + my * ey)
            re, im = re + wt * np.cos(there), im + wt * s * np.sin(there)
        out[..., c] = np.arctan2(im, re + F32(1e-7))
    return full


def settle(field, width, height, pitch, sweeps, state=None, length=1.0, order=1.0, lattice=0.0):
    if state is None:
        state = np.zeros(STATE_DIM + (4,), F32)
    for _ in range(sweeps):
        state = align(state, field, width, height, pitch, length, order, lattice)
    return state


def draw(state, field, lum_tex, picture, live=1.0, maps=False, **params):
    """Returns (print (H, W, 4), ink mask (H, W)); with maps, also the across and along phase maps (0 to 1)."""
    q = dict(DEFAULTS, **params)
    h, w = picture.shape[:2]
    if q["bypass"] >= 0.5:
        red = picture[..., 0].copy()
        return (picture.copy(), red, red, red) if maps else (picture.copy(), red)
    aspect = w / h
    p = pitch_used(aspect, q["pitch"])
    rows, cols = grid_dim(w, h, q["pitch"])
    u, v, _, _ = g.grid(h, w)
    x, y = u * F32(aspect), v
    lum = _clamped(lum_tex, u, v)[..., 0]
    level = levels_of(lum, int(q["areas"]))
    axis = _clamped(field, u, v, g.nearest)[..., 0]
    col, row = np.floor(x / F32(p)), np.floor(y / F32(p))
    re, im = [0.0] * 3, [0.0] * 3
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            jx, jy = col + F32(dx), row + F32(dy)
            inside = ((jx >= 0) & (jx < cols) & (jy >= 0) & (jy < rows)).astype(F32)
            cx, cy = centers(jx, jy, p)
            ex, ey = x - cx, y - cy
            st = _state_at(state, jx, jy)
            lv, ax = _decode(st[..., 3])
            wt = inside * np.exp(0 - (ex * ex + ey * ey) / F32(p * p))
            wt = wt * np.where(lv == level, F32(1.0), F32(0.02))
            for c, (mult, offset) in enumerate(zip(pitches(q["length"], q["lattice"]), OFFSETS)):
                nx, ny = _normal(axis, offset)
                mx, my = _normal(ax, offset)
                s = np.where(nx * mx + ny * my < 0, F32(-1.0), F32(1.0))
                mm = _clamped(field, cx / F32(aspect), cy, g.nearest)[..., 2] if c == 0 else 1.0
                ph = TWOPI / (F32(p * mult) * mm) * (mx * ex + my * ey) + st[..., c]
                re[c], im[c] = re[c] + wt * np.cos(ph), im[c] + wt * s * np.sin(ph)
    across, along, cross = [np.arctan2(im[c], re[c] + F32(1e-7)) / TWOPI for c in range(3)]
    mult_px = _clamped(field, u, v, g.nearest)[..., 2]
    across = across + F32(q["drift"])  # slide the lines across by drift line periods (wraps)
    across = across - np.floor(across + F32(0.5))
    aa = F32(1.0 / (p * h)) / mult_px
    nx, ny = _normal(axis, 0.0)
    tone = _clamped(lum_tex, u - across * F32(p) * mult_px * nx / F32(aspect), v - across * F32(p) * mult_px * ny)[..., 0]
    grain = vnoise(x * F32(h / 5.0), y * F32(h / 5.0), 3) - F32(0.5)
    t = np.clip((F32(1.0) - tone - F32(0.12)) * F32(1.15) + F32(0.12) * grain, 0, 1)
    plate = q["plate"] >= 0.5
    # side of a faint dot, 0 to 1; its square is its area (1 everywhere in Picture mode)
    faint = np.sqrt(np.clip((F32(1.0) - tone - F32(FAINT_LO)) / F32(FAINT_HI - FAINT_LO), 0, 1)) if plate else F32(1.0)
    dist = np.abs(across + F32(0.08) * (vnoise(x * F32(h / 7.0), y * F32(h / 7.0), 4) - F32(0.5)))
    stagger = F32(1.1) * (vnoise(x / F32(1.4 * p), y / F32(1.4 * p), 2) - F32(0.5))
    hair, swell = F32(q["hairline"]), F32(q["swell"])
    width = hair + (F32(0.9) - hair) * np.power(np.maximum(t, F32(1e-6)), swell)
    width = width * faint if plate else np.where(t > 0.07, width, F32(0.0))

    def stroke(wd):
        return np.clip((wd * F32(0.5) - dist) / aa + F32(0.5), 0, 1) * (wd > 0.02)

    def seg(n, duty):
        s = F32(n) * along + stagger
        d = np.abs(s - np.floor(s + F32(0.5)))
        return np.sqrt(np.clip(1 - (d / np.maximum(F32(duty * 0.5), F32(1e-4))) ** 2, 0, 1))

    length = q["length"]
    # below 1: a whole number of pieces per period; above 1 the period itself is longer; 3 is unbroken
    pieces = int(np.floor(1.0 / max(length, 0.2) + 0.5)) if length < 1 else 1
    whole = length >= 2.99
    single = stroke(width) if whole else stroke(width * seg(pieces, 0.8 + 0.16 * min(length, 1.0)))
    long_line = stroke(width) if whole else stroke(width * seg(pieces, 0.96))
    light = stroke(F32(0.42) * faint * seg(6 * pieces, F32(0.55) * faint))
    mixed = np.where((t < 0.10) & (not plate), F32(0.0),
                     np.where(t < 0.28, light,
                              np.where(t < 0.48, stroke((F32(0.2) + F32(0.5) * t) * seg(3 * pieces, 0.8)), long_line)))
    ink = single + (mixed - single) * F32(q["mix"])
    caa = F32(1.0 / (p * PITCHES[2] * h))
    crossed = np.clip((np.maximum(t - F32(0.74), 0) * F32(0.8) - np.abs(cross)) / caa + F32(0.5), 0, 1) * (t > 0.755)
    ink = np.maximum(ink, crossed * F32(q["cross"]) * F32(1 - q["lattice"]))
    # lattice: a dot at each cell center, its area a share of the cell (the across period times the along period)
    cell = mult_px * F32(pitches(q["length"], q["lattice"])[1])
    share = np.maximum(t, F32(FAINT_HI) * faint * faint) if plate else t
    radius = np.sqrt(share * cell / F32(np.pi)) * F32(1.05)
    reach = np.hypot(across * mult_px, along * F32(pitches(q["length"], q["lattice"])[1]))
    dots = np.clip((radius - reach) * F32(p * h) + F32(0.5), 0, 1) * (share > (F32(0.0) if plate else F32(0.06)))
    ink = ink + (dots - ink) * F32(q["lattice"])
    # outline: within about a pixel of a level cut, where the luminance actually changes
    du, dv = F32(1.0 / w), F32(1.0 / h)
    gx = (_clamped(lum_tex, u + du, v)[..., 0] - _clamped(lum_tex, u - du, v)[..., 0]) * F32(0.5)
    gy = (_clamped(lum_tex, u, v + dv)[..., 0] - _clamped(lum_tex, u, v - dv)[..., 0]) * F32(0.5)
    slope = np.sqrt(gx * gx + gy * gy)
    gap = np.min([np.abs(lum - F32(c)) for c in CUTS[int(q["areas"])]], axis=0)
    line = np.clip(F32(1.5) - gap / np.maximum(slope, F32(1e-6)), 0, 1) * np.clip(slope * F32(h) / F32(8.0) - 0.5, 0, 1)
    ink = np.maximum(ink, line * F32(q["outline"]))
    # draw only the tones from tone_lo to tone_hi, as f_tone_curve sets its bands (handles sorted, falloff = half-width
    # of the smoothstep); open at 0 and 1. Stack instances to give tone ranges their own looks.
    inside = tone_window(lum, q["tone_lo"], q["tone_hi"], q["tone_falloff"])
    ink = (np.clip(ink, 0, 1) * F32(live) * inside).astype(F32)
    sheet = PAPER + F32(0.05) * (vnoise(x * F32(h / 9.0), y * F32(h / 9.0), 5) - F32(0.5))[..., None]
    printed = (sheet + (INK - sheet) * ink[..., None]) * F32(live)
    if q["plate"] >= 0.5:
        color = _clamped(lum_tex, u, v)[..., 1:4]
        printed = color / np.maximum(color.max(-1, keepdims=True), F32(1e-4)) * ink[..., None]
    out = _rgba(printed[..., 0], printed[..., 1], printed[..., 2], F32(1.0)), ink
    if maps:  # line position as a sawtooth: 0.5 on a line's center, wrapping each period
        return out + ((across + F32(0.5)) * F32(live), (along + F32(0.5)) * F32(live))
    return out


def tone_window(lum, lo, hi, falloff):
    lo, hi = F32(min(lo, hi)), F32(max(lo, hi))
    if falloff < 0.001:
        above = (lum >= lo).astype(F32)
        below = (lum < hi).astype(F32)
    else:
        def smooth(a, b, x):
            t = np.clip((x - a) / (b - a), 0, 1)
            return t * t * (3 - 2 * t)
        above = smooth(lo - F32(falloff), lo + F32(falloff), lum)
        below = F32(1.0) - smooth(hi - F32(falloff), hi + F32(falloff), lum)
    return (above if lo > 0 else F32(1.0)) * (below if hi < 1 else F32(1.0))


def render(picture, sweeps=60, vec=None, **params):
    q = dict(DEFAULTS, **params)
    h, w = picture.shape[:2]
    lum, field = prepare(picture, vec=vec, **q)
    state = settle(field, w, h, q["pitch"], sweeps, length=q["length"], order=q["order"], lattice=q["lattice"])
    return draw(state, field, lum, picture, **params) + (state, field, lum)
