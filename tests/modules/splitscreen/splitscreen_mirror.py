"""float32 NumPy mirror of f_splitscreen (spec: .specify/f_splitscreen/spec.md, tasks T001/T002).

The module is one stateless per-pixel stage, so the mirror IS the reference: the region
partition, feather, gap and Fit-Rect remap in the same arithmetic the codebox will use.

Conventions (settled here 2026-12-18, recorded for the codebox and helpfile):
  - Screen space: x scaled by aspect (w/h) before all line math, so angles read true on
    any frame shape and the ring stays circular (spec FR-004, Q3).
  - A line at screen angle a (0 = horizontal, 90 = vertical, y-down screen) has signed
    distance  s = dy*cos(a) - dx*sin(a)  (dx, dy from the pivot, aspect-corrected);
    the NEGATIVE side (s < 0) is the region-A side: "up-left" of the line (at a=0 the
    top, at a=270 the left; sweeping a from 0 to 90 turns the A-side clockwise).
  - Region index = side(line1) + 2*side(line2)  (side = 0 for s < 0), per FR-006, where
      Rect:  line1 = the X split (side0 = left),  line2 = the Y split (side0 = top)
             -> A top-left, B top-right, C bottom-left, D bottom-right.
      Angle: line1 = the ANGLE-2 line, line2 = the ANGLE-1 line, so the defaults
             angle1 = 0, angle2 = 270 reproduce Rect XY exactly, labels included.
             (The low bit belongs to the second angle; documented in the helpfile.)
             The `lines` menu (One / Two, default Two) turns line1 off for a
             single-line, two-region split (FR-004's "angle2 disableable").
             Ring, RADIAL profile (T085): in5's R channel at v = 0.5 is read
             along the radius, u = fract(r / ring_r) (wrapping bilinear); Wavy
             adds wavy_amp * sin(6 * theta). Input = floor(value * n), n = 2..4
             from the highest connected input. No profile: `rings` even rings
             inside ring_r, A at the center, cycling outward, one more beyond.
             Feather = 16 taps over +/- feather; a gap is drawn where the input
             differs at r - gap and r + gap. No angle line.
  - feather and gap are stated in px at 1080p and are px/1080 of the frame height,
    so the default 1 px feather is one pixel at any render size (FR-008).
  - Weights renormalize: the four region weights sum to 1 everywhere, including where
    feather bands overlap (spec edge case).
  - fit: Reveal samples each input at the pixel's own UV; Fit (Rect only) samples at
    the UV remapped into the region's rectangle (bilinear, clamped).
  - Unconnected inputs (src_* flag 0) are black; bypass passes input A and neutralizes
    the mask (R = 1, rest 0).
"""
import numpy as np

F = np.float32

# ---- defaults (T002 records the choices) ----
DEFAULT = dict(
    mode=0,                      # 0 Rect, 1 Angle, 2 Ring
    axes=2,                      # 0 X, 1 Y, 2 XY (Rect only)
    split_x=0.5, split_y=0.5,
    angle1=0.0, angle2=270.0,    # degrees, screen line directions
    ring_r=0.5,
    rings=1,                     # even-ring count, used with no profile (Ring only)
    profile_mode=0,              # 0 Index, 1 Wavy (Ring only)
    wavy_amp=0.08,               # Wavy: swing of u, six lobes
    feather=1.0,                 # px at 1080p
    gap=0.0,                     # px at 1080p
    gap_color=(0.0, 0.0, 0.0, 1.0),
    fit=0,                       # 0 Reveal, 1 Fit (Rect only)
    lines=1,                     # 0 One line (Angle: angle1 only; Ring: no angle line),
                                #   1 Two (default; FR-004 / FR-005)
    src_a=1.0, src_b=0.0, src_c=0.0, src_d=0.0,   # connected flags
    bypass=0.0,
)
# ---- constants and ranges (T002, 2026-12-18) ----
#   feather: 0..100 px at 1080p, default 1 px (D4)
#   gap:      0..100 px at 1080p, default 0 (off); gap_color default black, opaque
#   angle1/angle2: 0..360 degrees, screen line directions, wrap; defaults 0 / 270
#   ring_r: 0..1, default 0.5; split_x/split_y: 0..1, default 0.5
#   fit: Reveal (0) default; Fit inert outside Rect (D1)
REF_H = 1080.0                   # feather/gap px are stated at this height


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    t = t.astype(F)
    return (t * t * (3 - 2 * t)).astype(F)


def _uv(shape):
    """Texel-CENTRE UV, the GPU `norm` convention: (i + 0.5) / n. The first draft
    used endpoint UV i/(n-1); the first bench run (2026-12-18) showed the two
    disagree wherever a split lands inside the half-texel gap (a boundary texel
    reads the opposite side). The codebox's `norm` is the truth."""
    h, w = shape[:2]
    y, x = np.mgrid[0:h, 0:w]
    return (F(x + 0.5) / F(w)).astype(F), (F(y + 0.5) / F(h)).astype(F), F(w) / F(h)


def line_sd(u, v, asp, split_x, split_y, a_deg):
    """Signed distance to the line through the pivot at screen angle a_deg.
    Negative = the A side (up-left convention; see module docstring)."""
    dx = u * asp - F(split_x) * asp
    dy = v - F(split_y)
    a = np.deg2rad(a_deg).astype(F)
    return (dy * np.cos(a) - dx * np.sin(a)).astype(F)


def sides(shape, **d):
    """(s1, s2) signed distances for the active mode. Unused lines are -1e3
    (all-negative: their side weight is 1 everywhere, so the region math
    degenerates cleanly to two regions)."""
    u, v, asp = _uv(shape)
    mode = int(d["mode"])
    off = np.full(u.shape, -F(1e3), F)
    if mode == 0:                                   # Rect (Ring has no lines)
        axes = int(d["axes"])
        s1 = ((u - F(d["split_x"])) * asp).astype(F) if axes in (0, 2) else off    # X split, side0 = left
        s2 = (v - F(d["split_y"])) if axes in (1, 2) else off    # Y split, side0 = top
    else:                                           # Angle: line1 = angle2's line
        s1 = line_sd(u, v, asp, d["split_x"], d["split_y"], d["angle2"])
        s2 = (line_sd(u, v, asp, d["split_x"], d["split_y"], d["angle1"])
              if d["lines"] else off)   # lines One: angle2's line alone -> regions A/B
                                    # (T002: the disabled line is angle1's, the reverse
                                    #  of FR-004's wording; the reading order decides)
    return s1.astype(F), s2.astype(F)


def ring_weights(shape, feather_uv, profile, gap_uv=0.0, **d):
    """Ring mode: ((wA, wB, wC, wD), edge). profile: the in5 texture (h, w, c) or None.
    edge is True where the input differs across +/- gap_uv."""
    u, v, asp = _uv(shape)
    dx = u * asp - F(d["split_x"]) * asp
    dy = v - F(d["split_y"])
    r = np.sqrt(dx * dx + dy * dy).astype(F)
    rad = max(F(d["ring_r"]), F(1e-4))
    nb = int(d["rings"])
    nin = 4 if d["src_d"] else 3 if d["src_c"] else 2
    theta = np.arctan2(dy + F(1e-7), dx).astype(F)
    wav = (F(d["wavy_amp"]) * np.sin(theta * F(6))).astype(F) if d["profile_mode"] else F(0)

    def level(ofs):
        rr = np.maximum(r + F(ofs), 0).astype(F)
        if profile is None:
            return (np.minimum(np.floor(rr * F(nb) / rad), nb) % 4).astype(np.int64)
        pos = np.mod(rr / rad + wav, 1.0)
        row = profile[profile.shape[0] // 2, :, 0]
        xf = pos * len(row) - 0.5
        x0 = np.floor(xf)
        fx = xf - x0
        i0 = x0.astype(np.int64) % len(row)
        val = row[i0] * (1 - fx) + row[(i0 + 1) % len(row)] * fx
        return np.clip(np.floor(val * nin), 0, nin - 1).astype(np.int64)

    acc = [np.zeros(r.shape, F) for _ in range(4)]
    for j in range(16):
        k = level(((j + 0.5) / 8 - 1) * feather_uv)
        for i in range(4):
            acc[i] += (k == i)
    ws = tuple((a / F(16)).astype(F) for a in acc)
    edge = level(-gap_uv) != level(gap_uv)
    return ws, edge


def weights(s1, s2, feather_uv):
    """Two-line weights (Rect and Angle; Ring uses ring_weights):
    four region weights (wA, wB, wC, wD), renormalized to sum to 1."""
    f = F(feather_uv)
    if f <= 0:
        w1n = (s1 < 0).astype(F)
        w2n = (s2 < 0).astype(F)
    else:
        w1n = 1 - smoothstep(-f, f, s1)
        w2n = 1 - smoothstep(-f, f, s2)
    wA = w1n * w2n
    wB = (1 - w1n) * w2n
    wC = w1n * (1 - w2n)
    wD = (1 - w1n) * (1 - w2n)
    tot = (wA + wB + wC + wD).astype(F)
    return tuple((w / tot).astype(F) for w in (wA, wB, wC, wD))


def region_rects(split_x, split_y, axes):
    """Region rectangles for Fit (Rect only): (x0, x1, y0, y1) per A, B, C, D.
    None where the region does not exist (one-line axes)."""
    if axes == 0:
        return [(0.0, split_x, 0.0, 1.0), (split_x, 1.0, 0.0, 1.0), None, None]
    if axes == 1:
        return [(0.0, 1.0, 0.0, split_y), (0.0, 1.0, split_y, 1.0), None, None]
    return [(0.0, split_x, 0.0, split_y), (split_x, 1.0, 0.0, split_y),
            (0.0, split_x, split_y, 1.0), (split_x, 1.0, split_y, 1.0)]


def bilinear(tex, uu, vv):
    """Sample tex (h, w, c) at UV in 0..1, clamped edges."""
    h, w = tex.shape[:2]
    # texel-centre UV -> pixel index: (u*w - 0.5), clamped
    xf = np.clip(uu * F(w) - F(0.5), 0, w - 1)
    yf = np.clip(vv * F(h) - F(0.5), 0, h - 1)
    x0 = np.floor(xf).astype(np.int64)
    y0 = np.floor(yf).astype(np.int64)
    x1 = np.minimum(x0 + 1, w - 1)
    y1 = np.minimum(y0 + 1, h - 1)
    fx = (xf - x0).astype(F)[..., None]
    fy = (yf - y0).astype(F)[..., None]
    out = np.zeros(tuple(uu.shape) + (tex.shape[2],), np.float64)
    for (yy, xx), wt in (((y0, x0), (1 - fy) * (1 - fx)), ((y0, x1), (1 - fy) * fx),
                         ((y1, x0), fy * (1 - fx)), ((y1, x1), fy * fx)):
        out += tex[yy, xx].astype(np.float64) * wt
    return out.astype(F)


def split(imgs, shape=None, **d):
    """The whole stage. imgs: up to 4 textures (h, w, c) at the render size;
    shape defaults to the first texture's. Returns (composite, mask); mask
    channels (A, B, C, D) sum to 1. Params as in DEFAULT."""
    d = dict(DEFAULT, **d)
    d.pop("profile", None)          # the profile arrives as imgs[4]; a 'profile' kwarg is not a param
    if shape is None:
        shape = imgs[0].shape[:2]
    h, w = shape[:2]
    mode = int(d["mode"])
    feather_uv = F(d["feather"]) / F(REF_H)
    profile = imgs[4] if len(imgs) > 4 and imgs[4] is not None else None
    gap_uv = F(d["gap"]) / F(REF_H)
    if mode == 2:                                # Ring: the profile along the radius
        (wA, wB, wC, wD), edge = ring_weights(shape, feather_uv, profile, gap_uv, **d)
    else:
        s1, s2 = sides(shape, **d)
        wA, wB, wC, wD = weights(s1, s2, feather_uv)

    u, v, _ = _uv(shape)
    nch = imgs[0].shape[2] if imgs else 3
    flags = [d["src_a"], d["src_b"], d["src_c"], d["src_d"]]
    srcs = [imgs[i] if i < len(imgs) and imgs[i] is not None and flags[i]
            else np.zeros((h, w, nch), F) for i in range(4)]

    if d["fit"] and mode == 0:                      # Fit: Rect only (D1), inert in Ring (multi-ring adds none)
        rects = region_rects(d["split_x"], d["split_y"], int(d["axes"]))
        side1 = (s1 < 0)
        side2 = (s2 < 0)
        for i in range(4):
            if rects[i] is None or not flags[i]:
                continue
            x0, x1, y0, y1 = rects[i]
            m = side1 if i in (0, 2) else ~side1
            m = m & (side2 if i in (0, 1) else ~side2)
            if not m.any():
                continue
            uu = ((u[m] - F(x0)) / F(max(x1 - x0, 1e-6))).astype(F)
            vv = ((v[m] - F(y0)) / F(max(y1 - y0, 1e-6))).astype(F)
            srcs[i] = srcs[i].copy()
            srcs[i][m] = bilinear(imgs[i], uu, vv)

    comp = np.zeros((h, w, nch), np.float64)
    for wi, s in zip((wA, wB, wC, wD), srcs):
        comp += s.astype(np.float64) * wi[..., None]
    comp = comp.astype(F)

    if gap_uv > 0:
        on = np.zeros((h, w), np.float64)
        if mode == 2:
            on = edge.astype(np.float64)
        else:
            for s in (s1, s2):
                if not np.all(s < -F(999)):
                    on = np.maximum(on, (np.abs(s) < gap_uv).astype(np.float64))
        col = np.array(d["gap_color"], np.float64)[:nch]
        comp = (comp.astype(np.float64) * (1 - on[..., None])
                + col * on[..., None]).astype(F)

    mask = np.stack((wA, wB, wC, wD), axis=-1).astype(F)
    if d["bypass"]:
        comp = srcs[0].astype(F).copy()
        mask = np.zeros((h, w, 4), F)
        mask[..., 0] = 1.0
    return comp, mask
