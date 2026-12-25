"""Checks on follow_numbers.py's own measurements. Offline NumPy, 2026-12-24, Claude. Run as follow_numbers.py.
A: is the gradient method biased? Lines at an exactly known angle (one direction, no picking, no second hash).
B: direction from the strongest spatial frequency instead, on the straight fields. C: evenness at tones other than the middle one."""
import numpy as np
import follow as f
H = W = 640
y, x = (np.mgrid[0:H, 0:W] + .5) / H
one = np.ones((H, W))


def grad_axis(a, pre=0.):
    if pre:
        k = np.exp(-.5 * (np.arange(-8, 9) / pre) ** 2); k /= k.sum()
        for ax in (0, 1):
            a = np.apply_along_axis(lambda v: np.convolve(v, k, "same"), ax, a)
    gy, gx = (g[60:-60, 60:-60] for g in np.gradient(a))
    return np.degrees(.5 * np.arctan2(2 * (gx * gy).sum(), (gx * gx).sum() - (gy * gy).sum())) % 180


def peak_axis(a):
    n = np.hanning(H)
    F = np.abs(np.fft.fftshift(np.fft.fft2((a - a.mean()) * n[:, None] * n)))
    i, j = np.unravel_index(F.argmax(), F.shape)
    return np.degrees(np.arctan2(i - H // 2, j - W // 2)) % 180


off = lambda a, b: abs((a - b + 90) % 180 - 90)
print("A. exact lines: degrees off by gradient | gradient after a 1.5 px blur | strongest frequency")
_, _, ix, iy = f.grid(H, W)
for w in (1.6, .8, .4):
    for deg in (0, 10, 20, 30, 45, 70):
        t = np.radians(deg)
        a = f.fs(((ix + .5) * np.cos(t) + (iy + .5) * np.sin(t)) * w)
        print(f"  {w} rad/px at {deg:2}: {off(grad_axis(a), deg):5.1f} | {off(grad_axis(a, 1.5), deg):5.1f} | {off(peak_axis(a), deg):5.1f}")
print("B. Follow on straight fields, strongest frequency: worst and mean degrees off over 0 to 175 in steps of 5")
for cap in (1.6, .8):
    for n in (8, 12, 16, 24):
        e = [off(peak_axis(f.field(H, W, np.full((H, W), np.radians(d)), one, n=n, cap=cap, anisotropy=1.)), d) for d in range(0, 180, 5)]
        print(f"  cap {cap} N={n}: {max(e):.1f}, {np.mean(e):.1f}")
print("C. rings, Aniso. 1, 16 directions: worst 16 px tile's distance from the mean, in points of white, by Thresh.")
rings = np.arctan2(y - .5, x - .5)
for cap in (1.6, .8, .4):
    a = f.field(H, W, rings, one, cap=cap, anisotropy=1.)
    r = {}
    for t in (.2, .35, .5, .65, .8):
        w = f.sstep(t - .05, t + .05, a).reshape(40, 16, 40, 16).mean((1, 3)) * 100
        r[t] = round(float(np.abs(w - w.mean()).max()))
    print(f"  cap {cap}:", r)
