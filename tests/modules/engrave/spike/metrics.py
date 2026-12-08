"""metrics.py -- measurements for the f_engrave spike (task T009; spec SC-001 to SC-005).

`img` is (n, n) ink coverage 0..1; `along` is the field's line axis (radians) at each pixel; `pitch` is in frame
heights. A border of two pitches is ignored everywhere. No thresholds live here: the report gives numbers and Matt
sets the limits (plan, Risks).
"""
import numpy as np


def _margin(n, pitch):
    return int(np.ceil(2 * pitch * n))


def _inner(a, m):
    return a[m:-m, m:-m]


def area_error(img, tone, pitch):
    """SC-001: |inked fraction - mean tone|."""
    m = _margin(img.shape[0], pitch)
    return float(abs(_inner(img, m).mean() - _inner(np.broadcast_to(tone, img.shape), m).mean()))


def _blur(a, sigma_px):
    n = a.shape[0]
    p = int(3 * sigma_px) + 1
    b = np.pad(a, p, mode="reflect")
    fy, fx = np.fft.fftfreq(b.shape[0]), np.fft.rfftfreq(b.shape[1])
    h = np.exp(-2 * (np.pi * sigma_px) ** 2 * (fy[:, None] ** 2 + fx[None, :] ** 2))
    return np.fft.irfft2(np.fft.rfft2(b) * h, s=b.shape)[p:p + n, p:p + n]


def angle_error(img, along, pitch):
    """SC-003: (mean degrees between the drawn lines and the axis, fraction of the frame that has a drawn direction)."""
    n = img.shape[0]
    gy, gx = np.gradient(_blur(img.astype(float), 1.0))
    s = 0.7 * pitch * n
    jxx, jxy, jyy = _blur(gx * gx, s), _blur(gx * gy, s), _blur(gy * gy, s)
    drawn = 0.5 * np.arctan2(2 * jxy, jxx - jyy) + np.pi / 2
    energy = jxx + jyy
    m = _margin(n, pitch)
    energy, d = _inner(energy, m), _inner(drawn - along, m)
    has = energy > 0.1 * np.median(energy[energy > 0]) if (energy > 0).any() else energy > 0
    if not has.any():
        return 90.0, 0.0
    err = np.abs(0.5 * np.angle(np.exp(2j * d[has])))
    return float(np.degrees(err.mean())), float(has.mean())


def _sample(a, x, y):
    n = a.shape[0]
    ix = np.clip((x * n).astype(int), 0, n - 1)
    iy = np.clip((y * n).astype(int), 0, n - 1)
    return a[iy, ix]


def _march(along, x, y, offset, steps, ds):
    """Points along the axis (offset 0) or its normal (offset pi/2), sign kept continuous. Returns (xs, ys, inside)."""
    x, y = x.copy(), y.copy()
    px, py = np.cos(_sample(along, x, y) + offset), np.sin(_sample(along, x, y) + offset)
    xs, ys, ok = [], [], []
    inside = np.ones_like(x, bool)
    for _ in range(steps):
        xs.append(x.copy())
        ys.append(y.copy())
        inside &= (x > 0) & (x < 1) & (y > 0) & (y < 1)
        ok.append(inside.copy())
        a = _sample(along, x, y) + offset
        cx, cy = np.cos(a), np.sin(a)
        sign = np.where(cx * px + cy * py < 0, -1.0, 1.0)
        px, py = cx * sign, cy * sign
        x, y = x + px * ds, y + py * ds
    return np.array(xs), np.array(ys), np.array(ok)


def _seeds(pitch, k=9):
    c = np.linspace(2 * pitch + 0.01, 1 - 2 * pitch - 0.01, k)
    x, y = np.meshgrid(c, c)
    return x.ravel(), y.ravel()


def spacing(img, along, pitch):
    """SC-002: walk across the lines from a grid of seeds and measure center-to-center distances of the inked runs.
    Returns (mean spacing / pitch, coefficient of variation, number of gaps measured)."""
    n = img.shape[0]
    ds = 0.5 / n
    xs, ys, ok = _march(along, *_seeds(pitch), np.pi / 2, int(8 * pitch / ds), ds)
    inked = (_sample(img, np.clip(xs, 0, 1), np.clip(ys, 0, 1)) > 0.25) & ok
    gaps = []
    for col in range(inked.shape[1]):
        v = inked[:, col].astype(np.int8)
        d = np.diff(v)
        starts, ends = np.where(d == 1)[0] + 1, np.where(d == -1)[0] + 1
        ends = ends[ends > starts[0]] if len(starts) else ends[:0]
        centers = [(s + e) / 2 for s, e in zip(starts, ends)]
        gaps.extend(np.diff(centers) * ds / pitch)
    if not gaps:
        return 0.0, 1.0, 0
    g = np.array(gaps)
    return float(g.mean()), float(g.std() / g.mean()), len(g)


def _run_center(v):
    """Middle index of the inked run nearest the window's center (a median over two runs falls between them)."""
    on = np.where(v)[0]
    i = int(on[np.argmin(np.abs(on - len(v) // 2))])
    lo, hi = i, i
    while lo > 0 and v[lo - 1]:
        lo -= 1
    while hi < len(v) - 1 and v[hi + 1]:
        hi += 1
    return (lo + hi) // 2


def continuity(img, along, pitch, length=8.0):
    """SC-004: from inked line centers, follow the axis for `length` pitches and take the longest un-inked run.
    Returns (median, 95th percentile) of that run, in pitches."""
    n = img.shape[0]
    ds = 0.5 / n
    sx, sy = _seeds(pitch, 21)
    # move each seed to the strongest ink within half a pitch across the line
    a = _sample(along, sx, sy) + np.pi / 2
    off = np.linspace(-0.5, 0.5, 41)[:, None] * pitch
    cx, cy = sx + off * np.cos(a), sy + off * np.sin(a)
    v = _sample(img, np.clip(cx, 0, 1), np.clip(cy, 0, 1))
    inked = v > 0.5
    keep = inked.any(axis=0)
    if not keep.any():
        return float(length), float(length)
    pick = [_run_center(inked[:, i]) for i in np.where(keep)[0]]
    x0 = cx[pick, np.where(keep)[0]]
    y0 = cy[pick, np.where(keep)[0]]
    xs, ys, ok = _march(along, x0, y0, 0.0, int(length * pitch / ds), ds)
    gap = (_sample(img, np.clip(xs, 0, 1), np.clip(ys, 0, 1)) <= 0.25) & ok
    run = np.zeros(gap.shape[1])
    longest = np.zeros(gap.shape[1])
    for row in gap:
        run = np.where(row, run + 1, 0)
        longest = np.maximum(longest, run)
    longest *= ds / pitch
    return float(np.median(longest)), float(np.percentile(longest, 95))


def stability(base, moved, tone):
    """SC-005: mean change under a small perturbation, as a fraction of what an unrelated phase would give
    (2 t (1 - t) for lines of duty t). 0 = no change, about 1 = the pattern re-phased."""
    t = float(np.mean(tone))
    return float(np.mean(np.abs(moved - base)) / max(2 * t * (1 - t), 1e-6))


def ideal_lines(s, tone, pitch, n):
    """Draw lines from a line coordinate `s` (frame heights, one line per pitch): |frac| < tone / 2, texel-wide ramp."""
    f = s / pitch
    d = np.abs(f - np.round(f))
    aa = 1.0 / (pitch * n)
    cover = np.clip((tone / 2 - d) / aa + 0.5, 0.0, 1.0) * (tone > 0)
    return np.where(tone >= 1, 1.0, cover)  # tone 1 is a solid, tone 0 is blank
