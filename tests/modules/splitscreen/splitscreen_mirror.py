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
      Ring:  line1 = the ring boundary (side0 = INSIDE, s = r - ring_r),
             line2 = the angle-1 line -> A inner wedge-1, B outer wedge-1,
             C inner wedge-2, D outer wedge-2 (inner/outer x two sides, D2).
             The same `lines` menu turns the angle line off: One = disc/ring
             only, two regions (FR-005).
             Multi-ring (Matt 2026-12-19: "a rings number, each ring's
             thickness controllable"; final semantics his, ABSOLUTE profile-
             as-radius — "that's the radar sweep I meant": boundary k of
             rings sits at ring_r * profile(u = k/(rings+1)), profile =
             in5's R channel, bilinear clamped; INDEX mode: u constant
             per ring; WAVY: u += wavy_amp * (atan2(dy, dx)/2pi), rings
             undulate radially (theta biased at (0,0) like the codebox).
             Thickness base scales all radii (default 1.0: at that a
             white stripe lands its ring at ring_r exactly). A ring's
             column at 0 puts its boundary at the pivot (ring gone),
             at 1 at ring_r: rings travel and sweep, they never change
             thickness. No profile -> EVEN rings (Matt 2026-12-19: "8
             rings should show 8 equally sized rings"): ring k at
             ring_r * (rings+1-k)/rings, so rings=1 keeps the plain
             disc/ring at ring_r and Thickness is inert. The codebox's
             rconn corner-sum probe reads 0 for unconnected AND for a
             connected all-black frame alike — both take the even
             fallback.
  - feather and gap are stated in px at 1080p and scale with render height (h/1080),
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
    rings=1,                     # ring count (Ring only, Matt 2026-12-19: 1..24). Ring k's
                                 # radius = ring_r * thickness * profile at column k;
                                 # inputs cycle A/B/C/D per ring outermost inward; rings=1
                                 # = the old disc/ring.
    thickness=1.0,               # radii are scaled by this (Ring only; 1 = a white
                                 # stripe lands its ring at ring_r)
    profile_mode=0,              # 0 Index, 1 Wavy (Ring only)
    wavy_amp=0.08,               # Wavy: angle-to-u gain, in fractions of a turn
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
    if mode == 0:                                   # Rect
        axes = int(d["axes"])
        s1 = (u - F(d["split_x"])) if axes in (0, 2) else off    # X split, side0 = left
        s2 = (v - F(d["split_y"])) if axes in (1, 2) else off    # Y split, side0 = top
    elif mode == 1:                                 # Angle: line1 = angle2's line
        s1 = line_sd(u, v, asp, d["split_x"], d["split_y"], d["angle2"])
        s2 = (line_sd(u, v, asp, d["split_x"], d["split_y"], d["angle1"])
              if d["lines"] else off)   # lines One: angle2's line alone -> regions A/B
                                    # (T002: the disabled line is angle1's, the reverse
                                    #  of FR-004's wording; the reading order decides)
    else:                                           # Ring: line1 = boundary, line2 = angle1
        s2 = (line_sd(u, v, asp, d["split_x"], d["split_y"], d["angle1"])
              if d["lines"] else off)               # lines One: disc/ring only (FR-005)
        dx = u * asp - F(d["split_x"]) * asp
        dy = v - F(d["split_y"])
        r = np.sqrt(dx * dx + dy * dy).astype(F)
        s1 = (r - F(d["ring_r"])).astype(F)
    return s1.astype(F), s2.astype(F)


def ring_weights(shape, feather_uv, profile, **d):
    """Ring-mode zone weights for any band count plus the optional angle line.

    profile: the in5 texture (h, w, c), R channel, at the render size or any
    size (bilinear, clamped); None = the no-profile EVEN spread: ring k at
    ring_r * (n + 1 - k)/n (Matt 2026-12-19), thickness inert.

    Returns (wA, wB, wC, wD), sbs: the weights renormalized to sum to 1 and
    the N boundary signed distances (sbs[k] = r - r_k for k = 1..N, side0 =
    inside), in the same order the gap check runs.

    Multi-ring, ABSOLUTE profile-as-radius (Matt's radar sweep, 2026-12-19):
    boundary k (1..rings, outermost first) sits at ring_r * profile_k, where
    profile_k = thickness * the profile's R channel sampled at

        Index:  u_k = k / (rings + 1)
        Wavy:   u_k(x, y) = u_k + wavy_amp * theta(x, y) / 2pi
                (theta = aspect-corrected atan2 of the pixel from the pivot,
                biased at (0,0) like the codebox's atan2)

    and the drawn radii then pass the NESTED CLAMP (running min, below), so
    rings never cross. Each ring carries its own input (ring k -> k-1 mod 4;
    the cycle runs A, B, C, D outermost inward); the region beyond the
    outermost boundary continues the cycle (ring 1's input + 1 = B), and the
    center disc carries the innermost ring's input.

    The weights telescope and sum to 1 exactly where no feather band
    straddles two boundaries (the same identity as today's two-line weights)
    and renormalize elsewhere (sum identity, spec edge case)."""
    u, v, asp = _uv(shape)
    # the angle line never acts in Ring (Matt 2026-12-18/19), so (u, v) are only
    # needed for the wavy theta below.
    dx = u * asp - F(d["split_x"]) * asp
    dy = v - F(d["split_y"])
    r = np.sqrt(dx * dx + dy * dy).astype(F)
    f = F(feather_uv)
    n = int(d["rings"])

    def ins(s):
        if f <= 0:
            return (s < 0).astype(F)
        return 1 - smoothstep(-f, f, s)

    # --- the N boundary radii, outermost first (k = 1..n), ABSOLUTE profile-
    # as-radius (Matt's radar sweep, 2026-12-19): boundary k sits at
    # ring_r * profile_k, profile_k = the profile's R channel sampled at
    # u = k/(n+1); Wavy adds wavy_amp * theta/2pi to u first. Boundary 1
    # (outermost) too: a connected profile rescales even the outer boundary
    # (profile 1.0 everywhere = ring_r, the un-scaled look). Index mode: u fixed.
    thet = None
    if profile is not None and d["profile_mode"]:
        thet = np.arctan2(dy + F(1e-7), dx).astype(F)   # (-pi, pi], biased like the codebox
    radii = []
    for k in range(1, n + 1):
        if profile is None:
            # unconnected (Matt 2026-12-19): even rings -- boundary k
            # (outermost first) at ring_r * (n + 1 - k)/n; rings=1 = ring_r
            # (the plain disc/ring, unchanged)
            radii.append((F(d["ring_r"]) * F(n + 1 - k) / F(n)).astype(F))
            continue
        ub = F(k) / F(n + 1)
        if d["profile_mode"]:
            uu = np.clip(ub + F(d["wavy_amp"]) * thet / F(2.0 * np.pi), 0.0, 1.0).astype(F)
        else:
            uu = np.full(dx.shape, ub, F)
        t = bilinear(profile, uu, np.full(uu.shape, F(0.5), F))[..., 0] * F(d["thickness"])
        radii.append((F(d["ring_r"]) * t).astype(F))
    # NESTED CLAMP (the codebox's rule): the drawn radii walk as a running min --
    # rings never cross; a ring whose column rises above its outer neighbor's
    # collapses onto it (a stripe pinching shut; it reopens as the sweep moves).
    _run = F(1e9)
    for k in range(n):
        radii[k] = np.minimum(radii[k], _run).astype(F)
        _run = radii[k]
    sbs = [(r - rk).astype(F) for rk in radii]   # sorted, outermost first

    # --- band weights: boundary list sorted outermost first (sbs[0] outermost);
    # band k (1..n, innermost outward) sits INSIDE boundary (n + 1 - k) and OUTSIDE
    # boundary (n - k), where boundary 0 means "the pivot": band k weight =
    # inside(b_{n+1-k}) - inside(b_{n-k}) (telescoping; exact 1 partition, no
    # cross-terms where feather bands do not overlap). Band k cycles input k mod 4
    # with band n+1 (outside the outermost boundary) = input (n+1) mod 4: rings=1
    # gives A in the disc and B outside, the old behavior.
    # sbs is ordered OUTERMOST first (sbs[0] is the ring_r boundary): inside[k] =
    # inside(sbs[k]) DECREASES as k grows (each further boundary is smaller). Band k
    # (0-based, innermost band first, k = 0..n) then sits between sbs[k] and sbs[k+1]
    # (band 0 = inside the innermost boundary sbs[n]; band n = outside sbs[0]):
    #     band_k = inside_k - inside_{k+1},  inside_0 = 1 (the pivot is inside every
    #     boundary), inside_{n+1} = 0 (outside the outermost).
    inside = [ins(s) for s in sbs]
    acc = [np.zeros_like(r) for _ in range(4)]
    m = len(sbs)                                 # the boundary count (== rings)
    for k in range(0, m + 1):                    # band k (innermost k=0 .. outermost k=n)
        # I_j decreases with j (I_0 = inside the OUTERMOST boundary, biggest);
        # band k = I_{m-1-k} - I_{m-k} with I_{-1} := 1 and I_m := 0.
        # band 0 = I_{m-1} (inside everything), band n = 1 - I_0 (outside everything).
        jk = m - 1 - k                            # the boundary just OUTSIDE band k: index jk;
                                                  # jk = -1 means "outside everything" (band n)
        hi = inside[jk] if jk >= 0 else F(1.0)
        lo = inside[jk + 1] if 0 <= jk + 1 <= m - 1 else F(0.0)
        # the boundary list is not sorted after the clamp; it stays in RING order
        # (sbs[jk] = ring jk+1) and each ring carries its own input jk mod 4;
        # a zero-radius ring (clamp-closed) contributes a zero-width band naturally
        # (its ins() == the next boundary's ins(), the hi - lo term is 0).
        inp = jk % 4 if jk >= 0 else 1            # jk = -1: outside = ring 1's input + 1
                                                  # (ring k -> input k-1 mod 4; ring 1 = A)
        acc[inp] = (acc[inp] + (hi - lo).astype(F))
    wA, wB, wC, wD = acc        # no line in Ring: the bands themselves cycle A/B/C/D
    tot = (wA + wB + wC + wD).astype(F)
    ws = tuple((w / tot).astype(F) for w in (wA, wB, wC, wD))
    return ws, sbs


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
    feather_uv = F(d["feather"]) * F(h) / F(REF_H)
    profile = imgs[4] if len(imgs) > 4 and imgs[4] is not None else None
    if mode == 2:                                # Ring: the multi-ring path
        (wA, wB, wC, wD), sbs_all = ring_weights(shape, feather_uv, profile, **d)
        s1, s2 = None, sbs_all                   # s1 None (no line unless the path puts one there);
                                                 # s2 holds the N boundary distances for the gap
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

    gap_uv = F(d["gap"]) * F(h) / F(REF_H)
    if gap_uv > 0:
        on = np.zeros((h, w), np.float64)
        if mode == 2:
            ring_sds = ring_weights(shape, feather_uv, profile, **d)[1]
        else:
            ring_sds = (s1, s2)
        for s in ring_sds:
            if np.all(np.asarray(s) < -F(999)):
                continue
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
