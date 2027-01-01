"""NumPy mirror of f_blur, written before the codebox (.specify/f_blur/tasks.md T001, 2026-12-31). float32.

Stages: `levels` halvings, a Gaussian across, a Gaussian down (both at the small size), one enlarge back to render size
with Gain and Charge. Width is sigma as a share of the frame height.

- **Halving** weighs source pixels 2i-1 .. 2i+2 by 1, 3, 3, 1 (over 8) on each axis, so a pixel is split between its two
  nearest small texels by distance and its center does not move. A plain 2 x 2 average moves it by up to half a small
  texel: 14 to 24% error against the exact Gaussian in the T001 trial, where this has under 1%. Size is ceil(n / 2), so
  small texel i always sits at source pixel 2i + 0.5, odd sizes included. On the GPU: 4 bilinear reads, 0.75 source
  pixel each way from that point.
- **Blur**: 25 taps (RADIUS 12), whatever the level, weights normalized.
- **Enlarge**: cubic B-spline (on the GPU, 4 bilinear reads), whose blur is the same wherever a pixel falls between
  small texels. With no halving the small texture is read as it is.
- **Edges mirror** (B3, Matt 2026-12-31). Top and left: a position is folded back at 0 (`at`), exact, since texel
  centers fold onto texel centers at every level. Bottom and right: `n / 2^levels` can end part way through a texel,
  where folding is only approximate (a corner dot was 54% off at 360 rows). So the small textures extend `MARGIN` small
  texels past the frame, filled from the mirrored source by the first halving, and nothing folds there.
- The blur the halvings and the enlarge add is taken off the Gaussian's sigma (`plan`).

Sources (ideas, from model memory, no code read): [1, 3, 3, 1] halving as in "dual filtering" (M. Bjorge, SIGGRAPH
2015); cubic B-spline in 4 bilinear reads (Sigg and Hadwiger, GPU Gems 2 ch. 20). See .specify/f_blur/spec.md.
"""
import numpy as np

F32 = np.float32
SIGMA_LOW = 2.0      # halve while the sigma left over stays at least this many small texels
RADIUS = 12          # taps each side: 3 sigma at the widest small-texel sigma (just under 2 * SIGMA_LOW)
MARGIN = RADIUS + 3  # small texels kept past the bottom and right edges: the taps, plus the enlarge's reach


def plan(width, height):
    """(levels, sigma in small texels) for a Width and a render height."""
    sigma = float(width) * height
    levels = 0
    while sigma >= SIGMA_LOW * 2 ** (levels + 1):
        levels += 1
    if levels == 0:
        return 0, sigma
    f = 2.0 ** levels
    added = (f * f - 1) / 4 + f * f / 3      # variance in source pixels: the halvings, then the enlarge
    return levels, float(np.sqrt(sigma * sigma - added) / f)


def _along(w, axis):
    return w.astype(F32).reshape((-1, 1, 1) if axis == 0 else (1, -1, 1))


def at(a, x, edge, axis):
    """Read `a` along `axis` at positions `x` (texel i is centered on i + 0.5), mirrored at 0 and at `edge`, linear
    between texels."""
    x = np.mod(x, 2 * edge)
    x = np.where(x > edge, 2 * edge - x, x)
    p = np.clip(x - 0.5, 0, a.shape[axis] - 1)
    i = np.floor(p).astype(int)
    t = _along(p - i, axis)
    j = np.minimum(i + 1, a.shape[axis] - 1)
    return np.take(a, i, axis=axis) * (F32(1) - t) + np.take(a, j, axis=axis) * t


def halve(a, level, height, width):
    """From `level` to `level + 1`. height and width are the render size."""
    for axis, n in ((0, height), (1, width)):
        edge = n / 2 ** level
        x = 2 * np.arange(-(-n // 2 ** (level + 1))) + 0.5
        a = (at(a, x - 1, edge, axis) + F32(3) * (at(a, x, edge, axis) + at(a, x + 1, edge, axis))
             + at(a, x + 2, edge, axis)) / F32(8)
    return a


def gauss(a, sigma, edge, axis):
    k = np.arange(-RADIUS, RADIUS + 1)
    w = np.exp(-(k / max(sigma, 1e-3)) ** 2 / 2).astype(F32)
    w /= w.sum()
    x = np.arange(a.shape[axis]) + 0.5
    out = np.zeros_like(a)
    for ki, wi in zip(k, w):
        if wi:
            out += wi * at(a, x + ki, edge, axis)
    return out


def enlarge(a, levels, height, width):
    if levels == 0:
        return a
    for axis, n in ((0, height), (1, width)):
        edge = n / 2 ** levels
        x = (np.arange(n) + 0.5) / 2 ** levels - 0.5
        i = np.floor(x)
        t = x - i
        weights = ((1 - t) ** 3, 3 * t ** 3 - 6 * t ** 2 + 4, -3 * t ** 3 + 3 * t ** 2 + 3 * t + 1, t ** 3)
        a = sum(_along(w / 6, axis) * at(a, i + o + 0.5, edge, axis) for o, w in zip((-1, 0, 1, 2), weights))
    return a


def blur(src, width=0.02, gain=1.0, charge=0, bypass=0):
    """src is (h, w, 4). Returns (h, w, 4) float32, alpha 1. Bypass returns src."""
    src = np.asarray(src, F32)
    if bypass:
        return src.copy()
    h, w = src.shape[:2]
    levels, sigma = plan(width, h)
    extra = MARGIN * 2 ** levels if levels else 0
    a = np.pad(src[..., :3], ((0, extra), (0, extra), (0, 0)), mode="symmetric")      # the source, mirrored
    tall, wide = h + extra, w + extra
    for level in range(levels):
        a = halve(a, level, tall, wide)
    for axis, n in ((1, wide), (0, tall)):
        a = gauss(a, sigma, n / 2 ** levels, axis)
    a = enlarge(a, levels, tall, wide)[:h, :w]
    if charge:
        a = np.repeat(F32(0.5) + F32(gain) * (a[..., 0:1] - a[..., 1:2]), 3, axis=2)
    else:
        a = a * F32(gain)
    out = np.ones((h, w, 4), F32)
    out[..., :3] = a
    return out
