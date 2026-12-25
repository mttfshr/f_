"""Numbers behind Phase 0 of spec_tensor.md: does grain that follows a tensor go the right way, keep its density, and hide its steps?
Offline NumPy, 2026-12-24, Claude. Not a test and not a mirror of any codebox. Run:
  PYTHONPATH=tests/lib uv run --no-project --with numpy --with pillow python .specify/stable/f_stipple/spike/follow_numbers.py
"""
import numpy as np
import follow as f

H = W = 640


def measured_axis(field, s=12):
    """Direction the lines run (degrees, 0 to 180) and how line-like they are, from the field's own gradients averaged over a window."""
    gy, gx = np.gradient(field)
    k = np.exp(-.5 * (np.arange(-3 * s, 3 * s + 1) / s) ** 2); k /= k.sum()
    def blur(a):
        for ax in (0, 1):
            a = np.apply_along_axis(lambda v: np.convolve(v, k, "same"), ax, a)
        return a
    a, b, c = blur(gx * gx), blur(gx * gy), blur(gy * gy)
    return np.degrees(.5 * np.arctan2(2 * b, a - c)) + 90, np.hypot(a - c, 2 * b) / (a + c)


def off(a, b):
    return np.abs((a - b + 90) % 180 - 90)


y, x = (np.mgrid[0:H, 0:W] + .5) / H
straight = lambda deg: np.full((H, W), np.radians(deg + 90))            # direction across the lines
rings = np.arctan2(y - .5, x - .5)
turning = np.radians(180 * x)                                          # half a turn across the frame, so it crosses the 0/180 seam
one = np.ones((H, W))
inner = (slice(60, -60),) * 2

print("1. TODAY'S LINES: angle asked for against angle seen (Aniso. 1, square 640 frame)")
for co in (20, 60):
    print("  Coarse.", co, {a: round(float(np.median(off(measured_axis(f.today_line(H, W, a, coarseness=co))[0][inner], a + 90)))) for a in (0, 15, 30, 45, 60, 75, 90)}, "degrees off")

print("2. FOLLOWING, Aniso. 1, fully directional tensor: mean degrees off (line-likeness measured)")
for spacing, cap in (("today", 0), ("fold", 0), ("cap", 1.6), ("cap", .8)):
    for n in (8, 12, 16, 24, 48):
        row = {}
        for name, th in (("20", straight(20)), ("70", straight(70)), ("rings", rings), ("turning", turning)):
            m, c = measured_axis(f.field(H, W, th, one, n=n, spacing=spacing, cap=cap, anisotropy=1.))
            row[name] = f"{off(m, np.degrees(th) + 90)[inner].mean():.1f} ({c[inner].mean():.2f})"
        print(f"  {spacing:5} {cap} N={n:2}", row)

print("3. DENSITY: share of white at each Thresh., in points, Follow 1 minus Follow 0 (source mode, Soft. 0.1)")
for an in (.5, 1., 2.):
    for coh in (0., .5, 1.):
        d = [100 * (f.white(f.field(H, W, rings, one * coh, anisotropy=an), t) - f.white(f.field(H, W, rings, one * coh, anisotropy=an, follow=0.), t)) for t in (.2, .35, .5, .65, .8)]
        print(f"  Aniso. {an} directionality {coh}:", np.round(d, 1))

print("4. SEAM: same axis given as 0 and as 180 degrees ->", np.abs(f.field(H, W, straight(0), one) - f.field(H, W, straight(180), one)).max())
import stipple_mirror as sm
src = np.ones((H, W, 4), np.float32); src[..., :3] = x[..., None]
print("5. Follow 0 against the module's mirror:", np.abs(f.dots(src, f.field(H, W, rings, one, follow=0.)) - sm.stipple(src)[1][..., 0]).max(), "(8-bit rounding is 0.002)")

print("6. EVENNESS: white share in 32 px tiles, Thresh. 0.5, Aniso. 1, rings; spread (standard deviation, points) and the worst tile's distance from the mean")
for label, k in (("today", dict(follow=0.)), ("cap 1.6", dict(cap=1.6)), ("cap 0.8", dict(cap=.8)), ("cap 0.8, nearest only", dict(cap=.8, sharp=1.))):
    w = f.sstep(.45, .55, f.field(H, W, rings, one, anisotropy=1., **k)).reshape(20, 32, 20, 32).mean((1, 3)) * 100
    print(f"  {label}: {w.std():.1f}, {np.abs(w - w.mean()).max():.0f}")
