"""singularities_mirror.py -- tier-1 NumPy mirror for the not-yet-built f_singularities module
(spec .specify/stable/f_singularities/spec.md, plan ADR-1 to ADR-5; tasks T009).

Input: a texture (h, w, 4) whose R, G are a signed 2-vector, 0.5 + 0.5 * (x, y), zero = 0.5 (the f_cgl outlet 2,
f_nematic packed outlet and f_vecfield encoding). Three stages, as in the plan:
  detect  winding of each 2 x 2 loop by signed crossings of the positive real axis; NO atan2 (f_cgl spec D12).
          Loop order: this texel, the next column, the next row and column, the next row. That is counterclockwise
          in array coordinates (x right, row index up), the order of nematic_mirror.winding(), so a plus mark is a
          +1/2 defect there (pinned by a test). The spike's scratch codebox used the opposite order.
  hdist   per texel, the smallest horizontal distance to a mark in its row within +-radius (sentinel radius + 1)
  shade   the minimum over rows within +-radius of sqrt(hdist^2 + dy^2), which is the exact Euclidean distance to
          the nearest mark; a soft disc of radius `size`; the charge filter; the two outlets; bypass.
All neighbors wrap (periodic). `bug=` switches in one named mistake for the mutation checks.

Provenance: detector from tests/records/spike_defects.py (w_cross, first=1) and codebox_defects_spike.gen, which
matched NumPy texel for texel on 16 inputs on the GPU; the spread stages are NEW and untested against a GPU.
"""
import numpy as np

F32 = np.float32
R_MAX = 16                       # plan ADR-2: the cap on the spread loop (a documented limit of the module)


def decode(tex):
    return (tex[..., 0] - F32(0.5)) * F32(2.0), (tex[..., 1] - F32(0.5)) * F32(2.0)


def corners(a, first=1):
    """00, the step along `first`, both steps, the step along the other axis (periodic)."""
    p1 = np.roll(a, -1, first)
    return a, p1, np.roll(p1, -1, 1 - first), np.roll(a, -1, 1 - first)


def edge(ar, ai, br, bi, bug=None):
    """+1 for a counterclockwise crossing of the positive real axis along a -> b, -1 for clockwise (half-open on Im)."""
    cr = ar * bi - ai * br
    if bug == "closed_tie":              # NOT a bug: the other consistent tie rule (the crossing is counted on the arriving edge)
        up = (ai < 0) & (bi >= 0) & (cr > 0)
        dn = (bi < 0) & (ai >= 0) & (cr < 0)
    elif bug == "open_both":             # a bug: ties are dropped, so a crossing that lands exactly on the axis is lost
        up = (ai < 0) & (bi > 0) & (cr > 0)
        dn = (bi < 0) & (ai > 0) & (cr < 0)
    else:
        up = (ai <= 0) & (bi > 0) & (cr > 0)
        dn = (bi <= 0) & (ai > 0) & (cr < 0)
    return up.astype(np.int8) - dn.astype(np.int8)


def winding_xy(re, im, bug=None):
    first = 0 if bug == "swap_loop" else 1
    R, I = corners(re, first), corners(im, first)
    return sum(edge(R[k], I[k], R[(k + 1) % 4], I[(k + 1) % 4], bug) for k in range(4)).astype(int)


def detect(tex, bug=None):
    """(plus, minus) boolean mark arrays."""
    re, im = decode(tex)
    re = np.where(np.abs(re) < 1e30, re, F32(0.0))          # FR-007: non-finite maps to 0 (NaN < 1e30 is false)
    im = np.where(np.abs(im) < 1e30, im, F32(0.0))
    w = winding_xy(re, im, bug)
    plus, minus = w > 0, w < 0
    if bug == "swap_sign":
        plus, minus = minus, plus
    if bug == "no_wrap":                                     # forget the seam plaquettes
        for m in (plus, minus):
            m[-1, :] = False
            m[:, -1] = False
    return plus, minus


def hdist(marks, radius):
    """Smallest |dx| <= radius to a mark in the same row (periodic); radius + 1 where there is none."""
    d = np.full(marks.shape, float(radius + 1))
    for dx in range(-radius, radius + 1):
        hit = np.roll(marks, -dx, 1)
        d = np.where(hit, np.minimum(d, abs(dx)), d)
    return d


def distance(dx, radius, bug=None):
    """Exact Euclidean distance to the nearest mark among the rows within +-radius (> radius means none)."""
    best = np.full(dx.shape, np.inf)
    for dy in range(-radius, radius + 1):
        row = np.roll(dx, -dy, 0)
        d = np.abs(row) + abs(dy) if bug == "taxicab" else np.sqrt(row ** 2 + float(dy * dy))
        best = np.minimum(best, d)
    return best


def coverage(d, size, soft):
    """1 inside size * (1 - soft), 0 at and beyond size, a smoothstep between; soft = 0 is a hard edge (d <= size)."""
    e0 = size * (1.0 - soft)
    t = np.clip((d - e0) / max(size - e0, 1e-6), 0.0, 1.0)
    return 1.0 - t * t * (3.0 - 2.0 * t)


def size_texels(h, size_pct):
    """D4: `size` is a percent of the frame height; the spread loop caps it at R_MAX texels."""
    return min(size_pct / 100.0 * h, float(R_MAX))


def chain(tex, size_pct=1.0, soft=0.5, charge=0, bypass=0.0, bug=None):
    """The whole module. charge: 0 Both, 1 Plus, 2 Minus. Returns (out0 marks, out1 signed marks), float32 (h, w, 4)."""
    h, w = tex.shape[:2]
    size = size_texels(h, size_pct)
    radius = int(np.ceil(size))
    plus, minus = detect(tex, bug)
    dp = distance(hdist(plus, radius), radius, bug)
    dm = distance(hdist(minus, radius), radius, bug)
    cp = coverage(dp, size, soft) * (1.0 if charge != 2 else 0.0)
    cm = coverage(dm, size, soft) * (1.0 if charge != 1 else 0.0)
    m = np.maximum(cp, cm)
    out0 = np.stack([m, m, m, np.ones_like(m)], axis=-1).astype(F32)
    out1 = np.stack([cp, cm, np.zeros_like(cp), np.ones_like(cp)], axis=-1).astype(F32)
    if bypass >= 0.5:
        out0 = np.broadcast_to(np.array([0, 0, 0, 1], F32), out0.shape).copy()
        out1 = out0.copy()
    return out0, out1


def encode_xy(re, im):
    """A texture from a field given as float components in [-1, 1]."""
    t = np.zeros(re.shape + (4,), F32)
    t[..., 0] = F32(0.5) + F32(0.5) * re.astype(F32)
    t[..., 1] = F32(0.5) + F32(0.5) * im.astype(F32)
    t[..., 2] = F32(0.5)
    t[..., 3] = F32(1.0)
    return t
