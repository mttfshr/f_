"""Tier-1 checks of the f_blur mirror (.specify/stable/f_blur/tasks.md T001): against the exact Gaussian, and against itself
across a change of the number of halvings.

Run:  tests/run.sh -q tests/modules/blur/test_blur.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import blur_mirror as m  # noqa: E402

SIZES = ((360, 640), (359, 639), (720, 1280), (721, 1277))      # (height, width): 16:9 and odd
ONE_DOT = 0.05       # the spec's limit against the exact Gaussian, as a share of its peak
JUMP = 0.02          # largest step allowed where the number of halvings changes, as a share of the peak


def _dots(h, w, spots):
    """One lit pixel per channel."""
    t = np.zeros((h, w, 4), np.float32)
    for c, (y, x) in enumerate(spots):
        t[y, x, c] = 1
    return t


def _exact(h, w, y, x, sigma):
    """A dot's Gaussian in a picture mirrored at all four edges."""
    def line(n, c):
        i = np.arange(n)
        return sum(np.exp(-((i - d) / sigma) ** 2 / 2) for d in (c, -1 - c, 2 * n - 1 - c))
    return np.outer(line(h, y), line(w, x)) / (2 * np.pi * sigma ** 2)


def _spots(h, w, width):
    """Three places for a dot, differing in where they fall in a block of 2^levels pixels."""
    f = 2 ** m.plan(width, h)[0]
    cy, cx = h // 2 // f * f, w // 2 // f * f
    return ((cy, cx), (cy + f // 2, cx + f // 4), (cy + f - 1, cx + f // 2))


def _dot_error(h, w, width):
    spots = _spots(h, w, width)
    out = m.blur(_dots(h, w, spots), width=width)
    sigma = width * h
    return max(np.abs(out[..., c] - _exact(h, w, y, x, sigma)).max() * 2 * np.pi * sigma ** 2
               for c, (y, x) in enumerate(spots))


def test_one_dot_is_a_gaussian():
    for h, w in SIZES:
        for width in (0.005, 0.05, 0.2):
            check(f"{w}x{h} Width {width} ({m.plan(width, h)[0]} halvings)", _dot_error(h, w, width), ONE_DOT)


def test_every_width():
    for h, w in ((359, 639), (360, 640)):
        worst = max(_dot_error(h, w, float(wd)) for wd in np.linspace(0.005, 0.2, 60))
        check(f"{w}x{h}: 60 widths from 0.005 to 0.2", worst, ONE_DOT)


def test_a_dot_at_the_border():
    """On the border and in the corners the answer is the mirrored picture's, odd sizes included (peak: one dot's)."""
    for h, w in SIZES:
        for width in (0.005, 0.05, 0.2):
            sigma = width * h
            worst = 0
            for spots in (((0, 0), (0, w // 2), (h // 2, 0)), ((h - 1, w - 1), (h - 1, w // 3), (h // 3, w - 1))):
                out = m.blur(_dots(h, w, spots), width=width)
                worst = max(worst, max(np.abs(out[..., c] - _exact(h, w, y, x, sigma)).max() * 2 * np.pi
                                       * sigma ** 2 for c, (y, x) in enumerate(spots)))
            check(f"{w}x{h} Width {width}", worst, ONE_DOT)


def test_a_single_pixel_is_not_lost():
    """Its light all arrives, and the peak does not depend on where in a block it sits."""
    h, w, width = 359, 639, 0.05
    f = 2 ** m.plan(width, h)[0]
    sums, peaks = [], []
    for d in range(f):
        y, x = h // 2 + d, w // 2 + d
        out = m.blur(_dots(h, w, ((y, x),)), width=width)[..., 0]
        sums.append(out.sum(dtype=np.float64))
        peaks.append(out.max())
    check(f"light kept, all {f} places", np.abs(np.array(sums) - 1).max(), 0.005)
    check("peak spread between places", np.ptp(peaks) / np.mean(peaks), 0.02)


def _switches(h):
    """(halvings below, Width just under, Width just over) for each change of level up to Width 0.2."""
    k = 1
    while m.SIGMA_LOW * 2 ** k <= 0.2 * h:
        at = m.SIGMA_LOW * 2 ** k / h
        below, above = at * (1 - 1e-6), at * (1 + 1e-6)
        assert (m.plan(below, h)[0], m.plan(above, h)[0]) == (k - 1, k), "not a change of level"
        yield k, below, above
        k += 1


def test_no_jump_between_levels_one_dot():
    for h, w in ((359, 639), (720, 1280)):
        for k, below, above in _switches(h):
            dots = _dots(h, w, _spots(h, w, above))
            peak = 1 / (2 * np.pi * (above * h) ** 2)
            step = np.abs(m.blur(dots, width=below) - m.blur(dots, width=above))[..., :3].max() / peak
            check(f"{w}x{h} {k - 1} to {k} halvings", step, JUMP)


def test_no_jump_between_levels_picture():
    """The whole frame, border included."""
    rng = np.random.default_rng(0)
    for h, w in ((359, 639), (720, 1280)):
        picture = np.ones((h, w, 4), np.float32)
        picture[..., :3] = rng.random((h, w, 3))
        picture[:, w // 2:, :3] *= 0.2                       # a hard step, with grain on both sides
        for k, below, above in _switches(h):
            step = np.abs(m.blur(picture, width=below) - m.blur(picture, width=above))[..., :3].max()
            check(f"{w}x{h} {k - 1} to {k} halvings", step, JUMP)


def test_color_channels_stay_apart():
    t = _dots(180, 320, ((90, 160),))                        # red only
    for width in (0.005, 0.05, 0.2):
        out = m.blur(t, width=width)
        check(f"Width {width}: green and blue stay empty", np.abs(out[..., 1:3]).max(), 0)
        assert out[..., 0].max() > 0


def test_width_zero_returns_the_input():
    t = np.random.default_rng(1).uniform(-2, 3, (45, 81, 4)).astype(np.float32)
    check("same values, under 0 and over 1 too", np.abs(m.blur(t, width=0)[..., :3] - t[..., :3]).max(), 0)
    check("times Gain", np.abs(m.blur(t, width=0, gain=20)[..., :3] - 20 * t[..., :3]).max(), 1e-5)
    check("bypass", np.abs(m.blur(t, width=0.1, gain=20, charge=1, bypass=1) - t).max(), 0)


def test_flat_stays_flat():
    """The edges mirror, so a flat picture is unchanged out to the border."""
    t = np.full((359, 639, 4), 0.7, np.float32)
    for width in (0.005, 0.05, 0.2):
        check(f"Width {width}", np.abs(m.blur(t, width=width)[..., :3] - 0.7).max(), 1e-5)


def test_charge():
    t = _dots(180, 320, ((90, 120), (90, 200)))              # a red dot and a green dot
    for width in (0.005, 0.05):
        plain = m.blur(t, width=width)
        out = m.blur(t, width=width, gain=20, charge=1)
        want = 0.5 + 20 * (plain[..., 0] - plain[..., 1])
        check(f"Width {width}: 0.5 + Gain * (red - green)", np.abs(out[..., 0] - want).max(), 1e-5)
        check(f"Width {width}: gray", np.abs(out[..., :3] - out[..., :1]).max(), 0)
        assert out[90, 120, 0] > 0.5 > out[90, 200, 0], "red is a hill, green a valley"
    check("black is flat ground", np.abs(m.blur(np.zeros((9, 16, 4)), charge=1)[..., :3] - 0.5).max(), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
