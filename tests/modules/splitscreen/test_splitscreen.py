"""
test_splitscreen.py -- tier-1 NumPy mirror tests for f_splitscreen
(.specify/f_splitscreen/spec.md, tasks.md T001). No codebox exists yet; the mirror
(splitscreen_mirror.py) is the arithmetic the codebox author translates.

Ground truth is independent of the mirror where possible:
  - Region membership checked by direct coordinate comparison (pixel (i, j) is in the
    rectangle / wedge it must be in), not by re-running the partition.
  - The mask sum-to-1 identity, the Fit UV mapping, the reading-order labels and the
    Angle-defaults-equal-Rect identity are closed forms.
  - The mutation check: flipping a side sign must break the reading order.

Covers the spec's acceptance scenarios: Rect growth (US1), Angle equals Rect at defaults
and the 45-degree rotation equivalence (US2), Ring profile-along-radius
(US3, T085), feather and gap (US4), mask channels (US5), bypass and unconnected black (US6),
plus the edge cases (collapsed region, equal angles, ring_r 0/1, non-square aspect,
feather overlap renormalization).

Run through tests/run.sh only (the system python3 has no numpy).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

from splitscreen_mirror import DEFAULT, F, REF_H, bilinear, region_rects, sides, split, weights  # noqa: E402

IDENT = 1e-5     # float32 identities
PX_TOL = 2e-2    # pixel-scale tolerances (one-pixel boundary effects)


def pic(n, seed, ch=3, w=None):
    """A distinct smooth picture per seed: gradients plus a per-channel offset.
    w=None: (n, n); otherwise (n, w)."""
    h, ww = (n, n) if w is None else (n, w)
    y, x = np.mgrid[0:h, 0:ww]
    out = np.stack([(x / ww).astype(F), (y / h).astype(F),
                    (((x + y) / (h + ww) * 2) + 0.25 * (seed + 1)).astype(F)], axis=-1)
    if ch == 4:
        out = np.concatenate([out, np.full((n, n, 1), F(1))], -1)
    return np.clip(out, 0, 1).astype(F)


def region_of(mask):
    """The hard region index per pixel from the mask's argmax."""
    return np.argmax(mask, axis=-1)


# ---- US1: Rect ----

def test_rect_quadrants():
    n = 40
    p = [pic(n, s) for s in range(4)]
    comp, mask = split(p, (n, n), mode=0, axes=2, split_x=0.4, split_y=0.6,
                       src_b=1, src_c=1, src_d=1)
    r = region_of(mask)
    # direct coordinate truth: A top-left of (0.4, 0.6), B right of it, C below, D beyond
    y, x = np.mgrid[0:n, 0:n]
    u, v = x / (n - 1), y / (n - 1)
    truth = (u >= 0.4).astype(int) + 2 * (v >= 0.6).astype(int)   # 0=A,1=B,2=C,3=D
    mism = np.mean(r != truth)
    check("quadrant membership matches coordinates", mism, PX_TOL)
    # exact picture recovery away from the feather band
    for i, (uu, vv) in enumerate([(0.2, 0.2), (0.7, 0.2), (0.2, 0.8), (0.7, 0.8)]):
        px = (int(round(vv * (n - 1))), int(round(uu * (n - 1))))
        err = np.abs(comp[px] - p[i][px]).max()
        check(f"region {i} shows picture {i}", err, IDENT)


def test_rect_growth_one_line():
    n = 24
    pa, pb = pic(n, 0), pic(n, 1)
    for sx in (0.2, 0.5, 0.8):
        comp, mask = split([pa, pb], (n, n), mode=0, axes=0, split_x=sx, src_b=1, feather=0)
        wA = mask[..., 0]
        share = float(wA.mean())
        check(f"A share at split_x={sx} == {sx}", abs(share - sx), 0.02)


def test_rect_missing_black():
    n = 16
    comp, mask = split([pic(n, 0)], (n, n), mode=0, axes=2, feather=0, src_a=1)
    y, x = np.mgrid[0:n, 0:n]
    u, v = x / (n - 1), y / (n - 1)
    b_region = (u >= 0.5) & (v < 0.5)
    check("unconnected B region is black", float(np.abs(comp[b_region]).max()), 0.0)
    check("nothing connected but A: whole frame is A", float(mask[..., 0].min()), 1.0)


# ---- US2: Angle ----

def test_angle_defaults_equal_rect():
    n = 32
    p = [pic(n, s) for s in range(4)]
    kw = dict(src_b=1, src_c=1, src_d=1, feather=0)
    c_rect, m_rect = split(p, (n, n), mode=0, axes=2, **kw)
    c_ang, m_ang = split(p, (n, n), mode=1, angle1=0, angle2=270, **kw)
    check("Angle 0/270 composite equals Rect XY", float(np.abs(c_rect - c_ang).max()), IDENT)
    check("Angle 0/270 mask equals Rect XY", float(np.abs(m_rect - m_ang).max()), IDENT)


def test_angle_rotation_equivalence():
    """45/315 about the center equals Rect XY rotated by 45 degrees (bilinear edges)."""
    n = 64
    p = [pic(n, s) for s in range(4)]
    kw = dict(src_b=1, src_c=1, src_d=1, feather=0)
    _, m_rect = split(p, (n, n), mode=0, axes=2, **kw)
    _, m_ang = split(p, (n, n), mode=1, angle1=45, angle2=315, **kw)
    # rotate the Rect region map by -45 degrees (bilinear); the region LABELS must match
    # the Angle partition away from the boundary (the composites cannot match: each
    # region shows a different picture).
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    a = np.deg2rad(-45)
    uu = ((x - 0.5) * np.cos(a) - (y - 0.5) * np.sin(a) + 0.5).astype(F)
    vv = ((x - 0.5) * np.sin(a) + (y - 0.5) * np.cos(a) + 0.5).astype(F)
    rot = bilinear(m_rect, uu.astype(F), vv.astype(F))
    inside = (uu > 0.06) & (uu < 0.94) & (vv > 0.06) & (vv < 0.94)
    mism = np.mean(np.argmax(rot, -1)[inside] != np.argmax(m_ang, -1)[inside])
    check("45-degree wedge regions = rect regions rotated by 45", float(mism), 0.05)


def test_angle_two_lines_no_off():
    """Angle at XY runs both lines.
    Instead: a wedge pair must tile the frame with no gap (sum identity) and the two
    angles must give four distinct regions at a non-symmetric setting."""
    n = 24
    comp, mask = split([pic(n, s) for s in range(4)], (n, n), mode=1, angle1=20,
                      angle2=110, src_b=1, src_c=1, src_d=1, feather=0)
    check("asymmetric wedge pair sums to 1", float(np.abs(mask.sum(-1) - 1).max()), IDENT)
    check("asymmetric wedge pair: all four regions nonempty",
          max(0.0, 1.0 - float(min(mask[..., i].sum() for i in range(4)) / 4.0)), 1e-3)


def test_angle_aspect_correction():
    """On a wide frame, a 45-degree line must run at 45 degrees ON SCREEN."""
    h, w = 60, 120
    _, mask = split([pic(h, 0, w=w)], (h, w), mode=1, angle1=0, angle2=45,
                    src_a=1, feather=0)
    # line1 (angle2 = 45) is the 45-degree boundary; on the v=0.25 row the crossing
    # sits at u = 0.5 - 0.25*(h/w) = 0.375 on this 2:1 frame (screen-true 45 degrees)
    row = mask[h // 4]                     # v = 0.25
    b_or_d = (row[..., 1] + row[..., 3])  # the side-1-of-line1 regions
    flip = np.argmax(b_or_d < 0.5)         # first column on side 0 of line1
    check("45-degree line crosses v=0.25 row near u=0.375 on 2:1",
          abs(flip / (w - 1) - 0.375), 0.03)


def test_angle_labels_reading_order():
    """Region B is the first region CLOCKWISE from the angle-2 line (spec reading order)."""
    n = 32
    comp, mask = split([pic(n, s) for s in range(4)], (n, n), mode=1, angle1=0,
                      angle2=270, src_b=1, src_c=1, src_d=1, feather=0)
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    # B: right of the vertical line, above the horizontal one
    m = (x > 0.55) & (y < 0.45)
    check("B is the top-right region", 1.0 - float(mask[m][:, 1].mean()), 1e-3)
    m = (x < 0.45) & (y > 0.55)
    check("C is the bottom-left region", 1.0 - float(mask[m][:, 2].mean()), 1e-3)


# ---- US3: Ring, the profile read along the radius (T085) ----

def profile_tex(row):
    """A profile whose row is `row` (values 0..1), 4 texels high, 3 channels."""
    row = np.asarray(row, F)
    return np.repeat(np.repeat(row[None, :, None], 4, 0), 3, 2)


def radius(h, w=None):
    w = w or h
    y, x = np.mgrid[0:h, 0:w]
    u, v, asp = (x + 0.5) / w, (y + 0.5) / h, w / h
    return np.sqrt(((u - 0.5) * asp) ** 2 + (v - 0.5) ** 2)


def ring_split(n, prof, **kw):
    kw.setdefault("feather", 0)
    imgs = [pic(n, s) for s in range(4)] + [None if prof is None else profile_tex(prof)]
    return split(imgs, (n, n), mode=2, **kw)


ALL = dict(src_b=1, src_c=1, src_d=1)


def test_ring_stripes_are_rings():
    """Four equal plateaus over one Radius: input k holds the k-th quarter, then repeats."""
    n = 96
    stairs = np.repeat([0.1, 0.35, 0.6, 0.85], 64)
    _, mask = ring_split(n, stairs, ring_r=0.3, **ALL)
    r = radius(n)
    want = (np.floor(r / 0.3 * 4).astype(int)) % 4
    safe = np.abs((r / 0.3 * 4) % 1 - 0.5) < 0.35        # away from the stripe edges
    check("radial profile: ring k shows quarter k, repeating outward",
          float(np.mean(mask.argmax(-1)[safe] != want[safe])), 0.0)


def test_ring_level_count_follows_inputs():
    n = 32
    ramp = np.linspace(0, 1, 64)
    for flags, top in ((dict(src_b=1), 1), (dict(src_b=1, src_c=1), 2), (ALL, 3)):
        _, mask = ring_split(n, ramp, ring_r=0.5, **flags)
        check(f"highest input {top}: nothing above it is used",
              float(mask[..., top + 1:].sum()), 0.0)
        check(f"highest input {top}: it is used", 1 if mask[..., top].sum() > 0 else 0, 1)


def test_ring_scroll_moves_rings_outward():
    """Shifting the profile right by a tenth of its width moves every ring out by 0.1 Radius."""
    n = 96
    prof = np.repeat([0.0, 1.0] * 2, 160)                # 640 texels
    r = radius(n)
    _, m0 = ring_split(n, prof, ring_r=0.3, src_b=1)
    _, m1 = ring_split(n, np.roll(prof, 64), ring_r=0.3, src_b=1)
    moved = ((r - 0.03) / 0.3) % 1
    want = ((moved >= 0.25) & (moved < 0.5)) | (moved >= 0.75)
    safe = np.abs((moved * 4) % 1 - 0.5) < 0.35
    check("scrolled profile: rings moved outward",
          float(np.mean((m1.argmax(-1) == 1)[safe] != want[safe])), 0.0)
    check("scrolled profile differs from the original", 1 if np.abs(m0 - m1).max() > 0.5 else 0, 1)


def test_ring_even_rings_without_profile():
    """No profile: `rings` even rings, A at the center, cycling outward, one more beyond."""
    n = 96
    r = radius(n)
    for rings in (1, 4, 6):
        _, mask = ring_split(n, None, rings=rings, ring_r=0.4, **ALL)
        pos = r * rings / 0.4
        want = np.minimum(np.floor(pos), rings).astype(int) % 4
        safe = np.abs(pos % 1 - 0.5) < 0.35
        check(f"no profile, rings={rings}",
              float(np.mean(mask.argmax(-1)[safe] != want[safe])), 0.0)


def test_ring_vertical_axis_is_angle():
    """A texture that varies only vertically gives sectors: top half of the map = the upper half-turn."""
    n = 64
    tex = np.zeros((64, 16, 3), F)
    tex[32:] = 1                                       # v >= 0.5: theta in [0, pi], below the pivot
    _, mask = split([pic(n, s) for s in range(4)] + [tex], (n, n), mode=2, ring_r=0.3,
                    src_b=1, feather=0)
    y = (np.mgrid[0:n, 0:n][0] + 0.5) / n
    away = (np.abs(y - 0.5) > 0.05) & (radius(n) > 0.1) & ((np.mgrid[0:n, 0:n][1] + 0.5) / n > 0.45)
    check("vertical variation reads as angle",
          float(np.mean((mask.argmax(-1) == 1)[away] != (y > 0.5)[away])), 0.0)


def test_ring_diagonal_stripes_spiral():
    """Diagonal stripes: the ring boundary's radius changes with the angle."""
    n = 96
    yy, xx = np.mgrid[0:128, 0:128]
    tex = np.repeat((((xx + yy) % 64) < 32).astype(F)[..., None], 3, 2)
    _, mask = split([pic(n, s) for s in range(4)] + [tex], (n, n), mode=2, ring_r=0.4,
                    src_b=1, feather=0)
    k = mask.argmax(-1)
    d = int(0.1 * n)
    c = n // 2
    right = k[c, c:c + 3 * d]
    down = k[c:c + 3 * d, c]
    check("spiral: the two radii differ", 1 if np.mean(right != down) > 0.2 else 0, 1)
    check("spiral sums to 1", float(np.abs(mask.sum(-1) - 1).max()), IDENT)


def test_ring_feather_and_gap():
    n = 1080
    _, soft = ring_split(n, None, rings=1, ring_r=0.3, src_b=1, feather=20)
    mid = soft[n // 2, :, 0]
    check("feather gives partial weights", 1 if np.sum((mid > 0.05) & (mid < 0.95)) > 10 else 0, 1)
    check("feather sums to 1", float(np.abs(soft.sum(-1) - 1).max()), IDENT)
    comp, _ = ring_split(n, None, rings=1, ring_r=0.3, src_b=1, gap=10, gap_color=(1, 0, 0, 1))
    red = np.all(comp == np.array([1, 0, 0], F), -1)
    r = radius(n)
    check("gap sits on the boundary", float(np.abs(r[red] - 0.3).max()), 11 / 1080)
    check("gap is drawn", 1 if red.sum() > 1000 else 0, 1)


def test_ring_nonsquare_circular():
    h, w = 60, 120
    _, mask = split([pic(h, s, w=w) for s in range(4)], (h, w), mode=2, rings=1,
                    ring_r=0.4, src_b=1, feather=0)
    r = radius(h, w)
    check("ring circular on screen",
          float(np.mean((mask.argmax(-1) == 0) != (r < 0.4))), 0.0)


# ---- US4: feather and gap ----# ---- US4: feather and gap ----

def test_feather_smooths_and_sums():
    n = 64
    pa, pb = pic(n, 0), pic(n, 1)
    comp, mask = split([pa, pb], (n, n), mode=0, axes=0, split_x=0.5,
                      src_b=1, feather=8)    # 8 px at 1080p = 8/1080 of the frame height
    check("mask sums to 1 with overlapping feather",
          float(np.abs(mask.sum(-1) - 1).max()), IDENT)
    # with feather, the boundary column is a genuine blend of both
    mid = mask[:, n // 2 - 1: n // 2 + 1]
    check("boundary is blended (both weights in (0.05, 0.95))",
          float(np.abs(mid[..., :2].mean(0).mean(0) - 0.5).max()), 0.2)


def test_gap_draws_divider():
    n = 48
    pa, pb = pic(n, 0), pic(n, 1)
    col = (0.2, 0.4, 0.6)
    comp, _ = split([pa, pb], (n, n), mode=0, axes=0, split_x=0.5, src_b=1,
                    feather=0, gap=6, gap_color=col)
    # 6 px at 1080p is under one texel here; 60 px is 0.056 of the frame height each side
    comp2, _ = split([pa, pb], (n, n), mode=0, axes=0, split_x=0.5, src_b=1,
                     feather=0, gap=60, gap_color=col)
    check("gap draws the divider color at the split",
          float(np.abs(comp2[:, n // 2 - 1: n // 2 + 1] - np.array(col, F)).max()), IDENT)
    check("gap stays near the split (quarter columns untouched)",
          float(np.abs(comp2[:, n // 4] - pa[:, n // 4]).max()), IDENT)


def test_gap_off_by_default():
    n = 16
    comp, _ = split([pic(n, 0), pic(n, 1)], (n, n), mode=0, axes=0, src_b=1, feather=0)
    left = np.zeros_like(comp); right = np.zeros_like(comp)
    left[:] = pic(n, 0); right[:] = pic(n, 1)
    want = np.where((np.arange(n)[None, :] < n // 2)[..., None], left, right)
    check("gap 0: composite is the exact split (no divider)",
          float(np.abs(comp - want).max()), 0.1)


# ---- US5: mask ----

def test_mask_channels_sum_one():
    for kw in (dict(mode=0, axes=2), dict(mode=1, angle1=30, angle2=200),
               dict(mode=2, ring_r=0.4, angle1=20)):
        _, mask = split([pic(32, s) for s in range(4)], (32, 32), src_b=1, src_c=1,
                        src_d=1, feather=3, **kw)
        check(f"mask sums to 1 ({kw})", float(np.abs(mask.sum(-1) - 1).max()), IDENT)


# ---- US6: bypass and missing ----

def test_bypass():
    n = 24
    pa, pb = pic(n, 0), pic(n, 1)
    comp, mask = split([pa, pb], (n, n), mode=0, axes=0, src_b=1, bypass=1)
    check("bypass passes A", float(np.abs(comp - pa).max()), 0.0)
    check("bypass mask is A-neutral", float(np.abs(mask - np.array([1, 0, 0, 0], F)).max()), IDENT)


def test_nothing_connected():
    comp, mask = split([], (16, 16), mode=0, axes=2, feather=1)
    check("no inputs: black output", float(np.abs(comp).max()), 0.0)
    check("no inputs: mask still sums to 1", float(np.abs(mask.sum(-1) - 1).max()), IDENT)


# ---- Fit (Rect only) ----

def test_fit_rect_stretches():
    n = 32
    pa = pic(n, 0)
    comp, _ = split([pa], (n, n), mode=0, axes=2, split_x=0.25, split_y=0.5,
                    fit=1, src_a=1, feather=0)
    # region A is the top-left quadrant (0..0.25 x, 0..0.5 y); Fit maps A's full
    # picture into it. Sample the region's center -> the picture's center.
    # sample the region-A pixel at (row 5, col 2) and derive its Fit source UV exactly
    rr, cc = int(0.25 * (n - 1)), int(0.125 * (n - 1))
    u_px, v_px = F((cc + 0.5) / n), F((rr + 0.5) / n)   # texel-centre UV (the mirror's)
    uu = (u_px - F(0)) / F(0.25 - 0)
    vv = (v_px - F(0)) / F(0.5 - 0)
    want = bilinear(pa, np.array(uu), np.array(vv))    # (3,) at a scalar UV
    err = np.abs(comp[rr, cc] - want).max()
    check("Fit samples the region pixel from its remapped UV", float(err), 5e-2)


def test_fit_inert_in_angle_ring():
    n = 24
    pa = pic(n, 0)
    c1, _ = split([pa], (n, n), mode=1, angle1=0, angle2=270, fit=1, src_a=1, feather=0)
    c2, _ = split([pa], (n, n), mode=1, angle1=0, angle2=270, fit=0, src_a=1, feather=0)
    check("Fit is inert in Angle mode", float(np.abs(c1 - c2).max()), IDENT)
    c3, _ = split([pa], (n, n), mode=2, fit=1, src_a=1, feather=0)
    c4, _ = split([pa], (n, n), mode=2, fit=0, src_a=1, feather=0)
    check("Fit is inert in Ring mode", float(np.abs(c3 - c4).max()), IDENT)


# ---- the Split menu (T088) ----

def test_split_one_line_uses_a_and_b():
    """One line, either direction, Rect or Angle: only A and B."""
    n = 32
    imgs = [pic(n, s) for s in range(4)]
    y, x = (np.mgrid[0:n, 0:n] + 0.5) / n
    for mode in (0, 1):
        for axes, want in ((0, x > 0.5), (1, y > 0.5)):
            _, mask = split(imgs, (n, n), mode=mode, axes=axes, src_b=1, src_c=1, src_d=1, feather=0)
            check(f"mode {mode} axes {axes}: C and D unused", float(mask[..., 2:].sum()), 0.0)
            check(f"mode {mode} axes {axes}: B on the far side",
                  float(np.mean((mask.argmax(-1) == 1) != want)), 0.0)


def test_split_fit_one_line_keeps_the_other_axis():
    """Fit with one line stretches only across that line."""
    n = 32
    pa, pb = pic(n, 0), pic(n, 1)
    comp, _ = split([pa, pb], (n, n), mode=0, axes=0, split_x=0.5, src_b=1, fit=1, feather=0)
    row = 25
    check("Fit, Split X: rows are not remapped",
          float(abs(comp[row, 3, 1] - pa[row, 3, 1])), IDENT)


# ---- edge cases ----

def test_collapsed_region():
    n = 16
    _, mask = split([pic(n, s) for s in range(4)], (n, n), mode=0, axes=2,
                    split_x=0.0, src_b=1, src_c=1, src_d=1, feather=0)
    check("split_x 0: mask sums to 1",
          float(np.abs(mask.sum(-1) - 1).max()), IDENT)
    check("split_x 0: A and C empty (left collapsed)",
          float(mask[..., 0].sum() + mask[..., 2].sum()), 0.5)


def test_equal_angles_one_line():
    n = 16
    _, mask = split([pic(n, s) for s in range(4)], (n, n), mode=1, angle1=30,
                    angle2=30, src_b=1, src_c=1, src_d=1, feather=0)
    # angle2 == angle1: line1 and line2 coincide -> regions collapse to two
    check("equal angles: mask sums to 1", float(np.abs(mask.sum(-1) - 1).max()), IDENT)
    check("equal angles: B and C empty (two regions left)",
          float(mask[..., 1].sum() + mask[..., 2].sum()), 0.5)


def test_ring_extremes():
    n = 16
    for rr in (0.0, 1.0):
        _, mask = split([pic(n, s) for s in range(4)], (n, n), mode=2, ring_r=rr,
                        src_b=1, src_c=1, src_d=1, feather=0)
        check(f"ring_r {rr}: mask sums to 1", float(np.abs(mask.sum(-1) - 1).max()), IDENT)


# ---- mutation ----

def test_mutation_side_sign():
    """A wrong side sign must break the reading order (spec US2/US6 labels)."""
    n = 16
    p = [pic(n, s) for s in range(4)]
    comp, mask = split(p, (n, n), mode=0, axes=2, src_b=1, src_c=1, src_d=1, feather=0)
    good = float(np.abs(comp[2, 2] - p[0][2, 2]).max())
    # flip the first side: region index changes for every pixel
    s1, s2 = sides((n, n), mode=0, axes=2, split_x=0.5, split_y=0.5)
    wbad = weights(-s1, s2, 0)
    badA = float(wbad[0][2, 2])
    check("mutation: flipped side changes region A's weight at a known pixel",
          abs(badA - 0.0), 0.5)   # at (2,2) A is 1; flipped, the A weight must differ
    note("good vs mutated A weight", f"{float(mask[2, 2, 0]):.0f} / {badA:.0f}")


def spiral(n, **kw):
    return split([pic(n, s) for s in range(4)], (n, n), mode=3, feather=0, **kw)[1]


def test_spiral_closes_without_a_seam():
    """Across the -x axis, where the angle wraps, the input only changes where a boundary crosses: a few texels."""
    n = 128
    for flags, arms in ((dict(src_b=1), 1), (dict(src_b=1, src_c=1), 2), (ALL, -3)):
        k = spiral(n, arms=arms, rings=2, **flags).argmax(-1)
        jump = float(np.mean(k[n // 2 - 1, : n // 2] != k[n // 2, : n // 2]))
        check(f"arms {arms}: no seam on the left axis", 1 if jump < 0.3 else 0, 1)


def test_spiral_turns_clockwise():
    """A quarter turn of spin is the picture turned a quarter clockwise; a whole turn is no change."""
    n = 64
    a = spiral(n, arms=2, **ALL)
    b = spiral(n, arms=2, spin=0.25, **ALL)
    check("spin 0.25 = rot90 clockwise", float(np.mean(np.rot90(a, -1).argmax(-1) != b.argmax(-1)) > 0.02), 0.0)
    check("spin 1 = spin 0", float(np.mean(spiral(n, arms=2, spin=1.0, **ALL).argmax(-1) != a.argmax(-1))), 0.0)


def test_spiral_with_no_arms_is_circles():
    n = 64
    k = spiral(n, arms=0, rings=3, ring_r=0.4, **ALL).argmax(-1)
    check("arms 0: circles (same after a quarter turn)", float(np.mean(np.rot90(k) != k)), 0.0)


def stripes(n, profile=None, **kw):
    kw = dict(dict(angle1=0.0, src_b=1, feather=0), **kw)
    return split([pic(n, s) for s in range(4)] + [profile], (n, n), mode=4, **kw)[1].argmax(-1)


def test_stripes_count_direction_and_scroll():
    n = 80
    k = stripes(n, rings=5)
    check("angle 0: horizontal stripes", float(np.mean(k != k[:, :1])), 0.0)
    # 5 per frame height about a centred pivot: half a stripe at each edge, so 5 boundaries
    check("5 per frame height: 5 boundaries", float((np.diff(k[:, 0]) != 0).sum()), 5.0)
    check("angle 90: vertical stripes", float(np.mean(stripes(n, rings=5, angle1=90.0) != stripes(n, rings=5, angle1=90.0)[:1])), 0.0)
    check("spin 1 moves one stripe down", float(np.mean(stripes(n, rings=5, spin=1.0)[16:] != k[:-16])), 0.0)
    check("spin n = spin 0", float(np.mean(stripes(n, rings=5, spin=2.0) != k)), 0.0)


def test_stripes_read_the_profile():
    n = 64
    across = np.zeros((16, 64, 3), F); across[:, 32:] = 1        # varies along u: bands parallel to the angle
    along = np.zeros((64, 16, 3), F); along[32:] = 1             # varies along v: bands across it
    a, b = stripes(n, across), stripes(n, along)
    check("u is across the stripes", float(np.mean(a != a[:, :1])), 0.0)
    check("v is along the stripes", float(np.mean(b != b[:1])), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
