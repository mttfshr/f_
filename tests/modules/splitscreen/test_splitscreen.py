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
and the 45-degree rotation equivalence (US2), Ring disc/ring and the crossed ring
(US3), feather and gap (US4), mask channels (US5), bypass and unconnected black (US6),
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


def ring_imgs(p, prof):
    """The ring call's image list: pad the picture list to four entries (the
    mirror reads sources as imgs[0..3]) and put the profile at slot 5
    (imgs[4] is the profile's slot)."""
    q = list(p) + [None] * (4 - len(p))
    return q + [prof]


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
    """Angle mode always runs both lines (no axes menu); the one-line case is Rect's.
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


# ---- US3: Ring ----

def uniform_profile(value, w=8, h=8):
    """A constant profile texture: every band thickness = base * value."""
    return np.full((h, w, 3), F(value), F)



def test_ring_bullseye_and_collapse():
    """rings=4, thick bands (a connected uniform profile): the A/B/C/D bullseye.
    rings=1 with NO profile: the plain disc/ring (A in, B out — the original
    semantics live on at a single ring). The no-line rule: the partition has
    no angle dependence at all."""
    n = 48
    p = [pic(n, s) for s in range(4)]
    prof = plateau_profile([1.0, 0.75, 0.5, 0.25])
    comp, mask = split(ring_imgs(p, prof), (n, n), mode=2, rings=4,
                       ring_r=0.4, thickness=1.0, src_b=1, src_c=1, src_d=1, feather=0)
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    r = np.sqrt((x - 0.5) ** 2 + (y - 0.5) ** 2)
    # ABSOLUTE radii: ring k = ring_r x tap k (radii 0.4, 0.3, 0.2, 0.1) and each
    # ring carries its own input (ring k -> input k-1 mod 4). Drawn outside-in:
    # A(0.3..0.4), B(0.2..0.3), C(0.1..0.2), D(r<0.1), outside = A's input + 1 = B.
    zones = [((r < 0.08), 3), ((r > 0.12) & (r < 0.18), 2), ((r > 0.22) & (r < 0.28), 1),
             ((r > 0.32) & (r < 0.38), 0), (r > 0.42, 1)]
    for sel, inp in zones:
        check(f"rings=4 bullseye zone shows input {inp}",
              float(np.abs(comp[sel] - p[inp][sel]).max()), IDENT)
    comp2, _ = split(ring_imgs(p, prof), (n, n), mode=2, rings=4,
                     ring_r=0.4, thickness=1.0, angle1=137, src_b=1, src_c=1,
                     src_d=1, feather=0)
    check("Ring has no angle dependence (no line)", float(np.abs(comp - comp2).max()), IDENT)
    comp3, mask3 = split(p, (n, n), mode=2, rings=1, ring_r=0.3, src_b=1,
                         src_c=1, src_d=1, feather=0)
    inner3 = r < 0.28
    outer3 = r > 0.32
    check("no profile, rings=1: disc A", float(np.abs(comp3[inner3] - p[0][inner3]).max()), IDENT)
    check("no profile, rings=1: outside B", float(np.abs(comp3[outer3] - p[1][outer3]).max()),
          IDENT)
    check("no profile partition sums to 1", float(np.abs(mask3.sum(-1) - 1).max()), IDENT)


def test_ring_pivot_legacy():
    """The rings still follow the pivot (the old US3 pivot case, asserted on the
    rings=4 bullseye whose innermost visible band is well inside the box)."""
    n = 32
    prof = plateau_profile([1.0, 0.75, 0.5, 0.25])
    comp, mask = split(ring_imgs([pic(n, 0)], prof), (n, n), mode=2, rings=4, ring_r=0.4,
                       thickness=1.0, split_x=0.7, split_y=0.7,
                       src_a=1, feather=0)
    # absolute radii 0.4, 0.3, 0.2, 0.1: the innermost band (ring 4 = input D)
    # is r < 0.1 about the pivot at (0.7, 0.7); probe box within r < 0.02 of it
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    near = (np.abs(x - 0.7) < 0.012) & (np.abs(y - 0.7) < 0.012)
    check("disc follows the pivot", 1.0 - float(mask[near][..., 3].mean()), 0.1)


# ---- US4: feather and gap ----# ---- US4: feather and gap ----

def test_feather_smooths_and_sums():
    n = 64
    pa, pb = pic(n, 0), pic(n, 1)
    comp, mask = split([pa, pb], (n, n), mode=0, axes=0, split_x=0.5,
                      src_b=1, feather=8)    # 8 px at 1080p ref -> 8*64/1080 uv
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
    # gap 6 px at 1080p on a 48-texel frame: 6*48/1080 ~ 0.27 px in uv; use px math:
    # the divider is |u-0.5| < gap_px/(w-1)? No: gap scales with height/1080 too.
    # Just assert the center column differs from both pictures and sits near gap_color.
    center = comp[n // 3]
    d = float(np.abs(center - np.array(col, F)).max())
    # gap_uv = 6*48/1080 = 0.267 px -> may cover no full texel; allow either
    note("center column gap distance", f"{d:.3f} (gap 6px at 48-texel render is sub-texel)")
    comp2, _ = split([pa, pb], (n, n), mode=0, axes=0, split_x=0.5, src_b=1,
                     feather=0, gap=60, gap_color=col)
    center2 = comp2[n // 3]
    check("large gap draws the divider color",
          float(np.abs(center2 - np.array(col, F)).max()), 0.05)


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


# ---- lines menu (FR-004 / FR-005) ----

def test_angle_one_line():
    """lines One in Angle mode: only the angle-1 line runs -> two wedge regions."""
    n = 32
    pa, pb = pic(n, 0), pic(n, 1)
    comp, mask = split([pa, pb], (n, n), mode=1, angle1=0, angle2=270, lines=0,
                       src_b=1, feather=0)
    # the surviving line is angle2's (270 = vertical), so this equals Rect X
    comp2, mask2 = split([pa, pb], (n, n), mode=0, axes=0, src_b=1, feather=0)
    check("Angle lines One (angle2=270) equals Rect X",
          float(np.abs(comp - comp2).max()), IDENT)
    check("Angle lines One: only regions A/B used",
          float(mask[..., 2:].sum()), 0.5)


def test_ring_lines_one_disc_only():
    """lines One in Ring mode: disc/ring only, two regions (spec US3 scenario 1)."""
    n = 48
    pa, pb = pic(n, 0), pic(n, 1)
    _, mask = split([pa, pb], (n, n), mode=2, ring_r=0.3, lines=0, src_b=1, feather=0)
    check("Ring lines One: only A (inside) and B (outside) used",
          float(mask[..., 2:].sum()), 0.5)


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


def test_nonsquare_ring_circular():
    """The ring must stay circular on screen (aspect-corrected radius)."""
    h, w = 60, 120
    _, mask = split([pic(h, s, w=w) for s in range(4)]
                    + [plateau_profile([1.0, 0.75, 0.5, 0.25])], (h, w),
                    mode=2, rings=4, ring_r=0.4, thickness=1.0,
                    src_a=1, src_b=1, src_c=1, src_d=1, feather=0)
    y, x = np.mgrid[0:h, 0:w]
    x = x / (w - 1)
    y = y / (h - 1)
    # boundary along the horizontal axis: at distance 0.4 of the frame WIDTH? No:
    # screen-circular means radius in y-normalized units times aspect in x.
    # Find the flip along the mid row: it must sit at u = 0.5 +/- 0.4*(w/h)... in
    # aspect space; in u units the boundary is at 0.5 +/- 0.4*(w/h)/asp = 0.5 +/- 0.4*(w/h)*(h/w)=0.5+/-0.4? No:
    # u*asp - 0.5*asp = r -> u = 0.5 +/- r/asp * ... asp = w/h -> u = 0.5 +/- 0.4.
    row = mask[h // 2]
    nonA = row[..., 1] + row[..., 2] + row[..., 3] > 0.5   # the ring bands (B, C, D)
    crossings = np.where(np.diff(nonA.astype(int)) != 0)[0]
    # absolute radii 0.4..0.1, each ring its own input: on the mid row the
    # mask's B/C/D set is broken by ring 1's OWN band (A, r 0.3..0.4):
    # flips at u = 0.5 - 0.35 = 0.3 edge... r/asp: 0.3 and 0.4 -> u = 0.3, 0.35: 0.3, 0.35, 0.65, 0.7
    check("ring circular on screen: band edges at u = 0.3/0.35/0.65/0.7",
          float(np.abs(crossings / (w - 1) - np.array([0.3, 0.35, 0.65, 0.7])).max()), 0.03)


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


# ---- US7: multi-ring (2026-12-18) ----


def uniform_profile(value, w=8, h=8):
    """A constant profile texture: every band thickness = base * value."""
    return np.full((h, w, 3), F(value), F)


def plateau_profile(values, h=8, m=2):
    """A profile whose ring-k tap reads exactly values[k-1] under the ring
    path's u = k/(n+1) mapping: with w = m(n+1) the tap lands at x = km - 1/2,
    i.e. it bilinearly averages texels km-1 and km -- so pair k occupies
    exactly those two columns (the tap can only ever straddle a pair; it
    cannot sit on one texel centre when w is a multiple of n+1)."""
    n = len(values)
    w = m * (n + 1)
    a = np.full((h, w, 3), F(values[0]), F)        # rim columns (uv > last tap) pad v1:
                                                   # no rim tap is read past ring 1... the
                                                   # wrap at u=1 re-enters col w-1: keep it
    for k, v in enumerate(values, start=1):
        a[:, m * k - 1:m * k + 1, :] = F(v)        # pair k: texels km-1, km
    a[:, 0, :] = F(values[0])                      # pair 1's left neighbor (uv ~ 0)
    return a


def ring_radii(d):
    """The boundary radii the mirror derives (absolute profile-as-radius, the
    radar sweep): ring k = ring_r * tap_k, outermost first (recomputes the
    path's loop for assertion)."""
    n = int(d["rings"])
    pv = F(d.get("_pv", 1.0))
    return [F(d["ring_r"]) * F(d["thickness"]) * pv for _ in range(n)]


def test_ring_eight():
    """rings=8, a linear profile (0.125..1.0 across its taps) x thickness 1.0:
    the same 9-zone bullseye as the cumulative draft, cycling A/B/C/D twice
    innermost outward, wrapped zone = A outside -- the radar-sweep semantics."""
    n = 48
    p = [pic(n, s) for s in range(4)]
    vals8 = [1.0, 0.875, 0.75, 0.625, 0.5, 0.375, 0.25, 0.125]
    comp, mask = split(ring_imgs(p, plateau_profile(vals8)), (n, n), mode=2, rings=8,
                       ring_r=0.4, thickness=1.0, src_b=1, src_c=1, src_d=1, feather=0)
    # absolute radii: ring k = 0.4 * vals8[k-1] -- outermost first in this list
    # (0.4, 0.35, ... 0.05; equal bands 0.05, the same geometry the cumulative
    # look had, now as profile-as-radius)
    rr = [F(0.4) * v for v in vals8]
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    r = np.sqrt((x - 0.5) ** 2 + (y - 0.5) ** 2)
    for k in range(8):                       # bands innermost outward: ring (8-k)'s
                                             # input = (8-k-1) mod 4
        hi_r = rr[7 - k]
        lo_r = rr[8 - k] if k > 0 else 0.0
        sel = (r < hi_r - 0.012) & (r > lo_r + 0.012)
        inp = (8 - k - 1) % 4
        check(f"rings=8 band {k} shows ring {8-k}'s input {inp}",
              float(np.abs(comp[sel] - p[inp][sel]).max()), IDENT)
    sel = r > rr[0] + 0.012
    check("rings=8 outside wraps to ring 1's input + 1 (B)",
          float(np.abs(comp[sel] - p[1][sel]).max()), IDENT)
    check("rings=8 mask sums to 1", float(np.abs(mask.sum(-1) - 1).max()), IDENT)


def test_ring_cycles_mod4():
    """rings=5 (one past a full cycle): five bands A..D,A innermost outward
    and the outermost region wraps to B -- the mod-4 continuation."""
    n = 48
    p = [pic(n, s) for s in range(4)]
    prof = plateau_profile([1.0, 0.8, 0.6, 0.4, 0.2])
    comp, mask = split(ring_imgs(p, prof), (n, n), mode=2, rings=5,
                       ring_r=0.5, thickness=1.0, src_b=1, src_c=1, src_d=1, feather=0)
    rr = [F(0.5) * v for v in (1.0, 0.8, 0.6, 0.4, 0.2)]   # outermost first
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    r = np.sqrt((x - 0.5) ** 2 + (y - 0.5) ** 2)
    for k in range(5):
        hi_r = rr[4 - k]                               # the band's OUTER edge radius
        lo_r = rr[5 - k] if k > 0 else 0.0              # the band's INNER edge radius
        sel = (r < hi_r - 0.02) & (r > lo_r + 0.02)
        inp = (5 - k - 1) % 4
        check(f"rings=5 band {k} shows ring {5-k}'s input {inp}",
              float(np.abs(comp[sel] - p[inp][sel]).max()), IDENT)
    sel = r > rr[0] + 0.02
    check("outermost zone wraps to input B (rings=5)",
          float(np.abs(comp[sel] - p[1][sel]).max()), IDENT)


def test_ring_profile_nonuniform():
    """Each ring reads its own profile column: uneven columns move individual
    rings independently (the radar sweep), NESTED-CLAMPED so rings never
    cross: a ring's drawn radius = min(its tap, the ring outside it). The
    uneven fixture halves ring 2's tap: its boundary clamps at 0.2 while
    rings 3/4 draw at 0.4 (their taps are 1.0) -- a stripe pinched shut. No
    sort: the boundary list stays in ring order; band ownership is per ring."""
    n = 48
    prof = plateau_profile([1.0, 0.5, 1.0, 1.0])
    p = [pic(n, s) for s in range(4)]
    _, mask = split(ring_imgs(p, prof), (n, n), mode=2, rings=4, ring_r=0.4,
                    thickness=1.0, src_b=1, src_c=1, src_d=1,
                    src_a=1, feather=0)
    # clamp walk outermost-in (sbs[0] = ring 1 outermost): ring1 0.4 (A);
    # ring2 0.2 (B); ring3 min(0.4, 0.2) = 0.2 (C, pinched); ring4 0.2 (D).
    # Bands ownership: 0.2..0.4 = ring1 = A; r < 0.2 = ring4 (D, the innermost
    # drawn boundary). A zero-radius ring (clamp-closed) contributes a
    # zero-width band; ring4 sits on top of ring2/3.
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    r = np.sqrt((x - 0.5) ** 2 + (y - 0.5) ** 2)
    zones = [(r < 0.18, 3), ((r > 0.22) & (r < 0.38), 0)]
    for sel, idx in zones:
        check(f"nonuniform profile zone shows input {idx}",
              float(np.abs(mask[sel].argmax(-1) - idx).mean()), 0.02)
    # rings 3 and 4's collapsed boundaries: beyond 0.4 = outside = input
    # (wrap = the outermost boundary's ring input (A) + 1 = B)
    check("nonuniform: collapsed rings vanish into the wrap (B)",
          1.0 - float(mask[r > 0.45].argmax(-1).mean()), 0.02)
    # an even profile of the same scale: ring 2 back to 0.4: all four at 0.4
    # (all collapsed): the frame is A everywhere, B/C/D gone -- "moves the boundary"
    _, mask_even = split(p + [plateau_profile([1.0, 1.0, 1.0, 1.0])], (n, n),
                         mode=2, rings=4, ring_r=0.4, thickness=1.0, src_b=1,
                         src_c=1, src_d=1, src_a=1, feather=0)
    moved = float(np.abs(mask - mask_even).max())
    check("uneven profile moves the boundary", 1 if moved > 0.4 else 0, 1)


def test_ring_index_vs_wavy():
    """Wavy mode moves the boundaries with the angle; the partition still sums
    to 1, the composite differs from index mode, and near the pivot the
    region is A either way."""
    n = 64
    p = [pic(n, s) for s in range(4)]
    pv = 0.8
    # thickness 0.04: t = 0.032 per band, all 8 radii stay positive (thicker
    # profiles drive inner radii negative: those bands collapse into the pivot
    # and the innermost VISIBLE band cycles past A -- a real behavior, not a bug)
    c1, m1 = split(ring_imgs(p, uniform_profile(pv)), (n, n), mode=2, rings=8, ring_r=0.4,
                   thickness=0.04, profile_mode=1, wavy_amp=0.25,
                   src_b=1, src_c=1, src_d=1, feather=0)
    c2, m2 = split(ring_imgs(p, uniform_profile(pv)), (n, n), mode=2, rings=8, ring_r=0.4,
                   thickness=0.04, profile_mode=0,
                   src_b=1, src_c=1, src_d=1, feather=0)
    check("wavy partition sums to 1", float(np.abs(m1.sum(-1) - 1).max()), IDENT)
    # a CONSTANT profile makes wavy == index (the resample hits the same value);
    # the divergence check needs a ramped profile:
    wav = uniform_profile(0.0)
    for c in range(8):
        wav[:, c] = F(c) / F(7)
    cw1, _ = split(ring_imgs(p, wav), (n, n), mode=2, rings=8, ring_r=0.4, thickness=0.04,
                   profile_mode=1, wavy_amp=0.25, src_b=1, src_c=1, src_d=1, feather=0)
    cw2, _ = split(ring_imgs(p, wav), (n, n), mode=2, rings=8, ring_r=0.4, thickness=0.04,
                   profile_mode=0, src_b=1, src_c=1, src_d=1, feather=0)
    check("ramped profile: wavy differs from index", float(np.abs(cw1 - cw2).max()) > 0.05, 1)
    # wavy_amp 0.25 with rings=8: u varies by +/- 0.25 over the turn, boundaries
    # breathe; the profile texture is CONSTANT so the Wavy readback stays 0.2 and the
    # boundary radii are angle-independent per-band... at a constant profile, wavy only
    # resamples the constant -> the partition equals index mode. Point the check at a
    # NON-constant profile instead:
    wav = uniform_profile(0.0)
    # ramp: column u holds 0 (left) .. 1 (right): thick where bright
    for c in range(8):
        wav[:, c] = F(c) / F(7)
    cw1, mw1 = split(ring_imgs(p, wav), (n, n), mode=2, rings=1, ring_r=0.4, thickness=0.2,
                     profile_mode=1, wavy_amp=0.25, src_a=1, feather=0)
    cw2, mw2 = split(ring_imgs(p, wav), (n, n), mode=2, rings=1, ring_r=0.4, thickness=0.2,
                     profile_mode=0, src_a=1, feather=0)
    check("ramped profile: wavy moves boundaries", float(np.abs(cw1 - cw2).max()) > 0.05, 1)
    check("ramped profile: wavy sums to 1", float(np.abs(mw1.sum(-1) - 1).max()), IDENT)
    # the ramped profile on the wavy case: u(0 degrees) = tap(1) - 0.25/(rings+1) = .125
    # - .125 = 0 -> the boundary at the 0-degree row is at radius 0 (the +x axis is
    # INSIDE A: the mask reads A there); at the mid row's dx .03 the angle is ~0, so
    # A. Wavy's real assertion above (composite differs) carries the semantics; this
    # probe pins the +x-axis read of the ramp: A inside the ramp-zero line:
    near = mw1[n // 2, n // 2 - 1]          # r = .016, at 180 degrees:
                                            # u = .125 + .25*(-0.5) = 0 too (clip) -> A
    check("wavy at the ramp-zero axes: A", 1.0 - float(near[0]), 0.5)


def test_ring_no_profile_even():
    """No profile (Matt 2026-12-19: "nothing on 5 should show 8 equally sized
    rings"): the rings spread EVENLY from the pivot to ring_r -- boundary k of
    rings (1-based, outermost first) at ring_r * (rings + 1 - k)/rings, each ring
    keeping its own input, the beyond region ring 1's input + 1 = B. rings=1 is
    unchanged (the plain disc/ring at ring_r, pinned in
    test_ring_bullseye_and_collapse)."""
    n = 32
    p = [pic(n, s) for s in range(4)]
    y, x = np.mgrid[0:n, 0:n] / (n - 1)
    r = np.sqrt((x - 0.5) ** 2 + (y - 0.5) ** 2)
    # rings=2, ring_r 0.3: boundaries at 0.3 (ring 1) and 0.15 (ring 2) ->
    # disc B (ring 2's input), shell A, beyond B.
    comp, mask = split(p, (n, n), mode=2, rings=2, ring_r=0.3,
                       src_b=1, src_c=1, src_d=1, feather=0)
    check("no profile, rings=2: disc B (ring 2's input)",
          float(np.abs(comp[r < 0.13] - p[1][r < 0.13]).max()), IDENT)
    check("no profile, rings=2: shell A",
          float(np.abs(comp[(r > 0.17) & (r < 0.28)] - p[0][(r > 0.17) & (r < 0.28)]).max()),
          IDENT)
    check("no profile, rings=2: outside B (ring 1's input + 1)",
          float(np.abs(comp[r > 0.32] - p[1][r > 0.32]).max()), IDENT)
    check("no profile partition sums to 1",
          float(np.abs(mask.sum(-1) - 1).max()), IDENT)
    # rings=4, ring_r 0.4: boundaries at 0.4, 0.3, 0.2, 0.1 -- the SAME geometry
    # as the plateau-profile bullseye (taps 1.0, 0.75, 0.5, 0.25), inputs
    # D, C, B, A innermost-out and B beyond.
    comp4, mask4 = split(p, (n, n), mode=2, rings=4, ring_r=0.4,
                         src_b=1, src_c=1, src_d=1, feather=0)
    zones = [(r < 0.08, 3), ((r > 0.12) & (r < 0.18), 2), ((r > 0.22) & (r < 0.28), 1),
             ((r > 0.32) & (r < 0.38), 0), (r > 0.42, 1)]
    for sel, inp in zones:
        check(f"no profile, rings=4 zone shows input {inp}",
              float(np.abs(comp4[sel] - p[inp][sel]).max()), IDENT)
    check("no profile rings=4 partition sums to 1",
          float(np.abs(mask4.sum(-1) - 1).max()), IDENT)


def test_ring_profile_animates_thickness():
    """A larger profile value grows its band: the LFO/texture hook."""
    n = 48
    p = [pic(n, s) for s in range(4)]
    areas = []
    for pv in (0.5, 1.0):
        _, m = split(ring_imgs(p, uniform_profile(pv)), (n, n), mode=2, rings=1, ring_r=0.4,
                     thickness=0.2, src_b=1, src_c=1, src_d=1, feather=0)
        areas.append(float(m[..., 1].sum()))     # mid band = input B
    check("thicker profile grows its band", 1 if areas[1] > areas[0] else 0, 1)


if __name__ == "__main__":
    sys.exit(run(globals()))
