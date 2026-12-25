"""Prototype of f_stipple's Follow (spec_tensor.md, Phase 0). Offline NumPy, 2026-12-24, Claude. A sketch, not a mirror of any codebox.

Today: field = mix(iso, par, Aniso.), then a threshold. Here only `par` is swapped, point by point, for one of:
  - today's own par                       with chance 1 - Follow
  - a second, directionless hash          with chance Follow * (1 - directionality)
  - lines in one of the two nearest of N fixed directions, the nearer one more often, with chance Follow * directionality
Every candidate is fract(sin(.)), so the values are spread the same way whichever is picked, and density should not move.
A direction and the same direction plus 180 degrees are the same entry in the set, so there is no seam.

Sources: ours (src/f_stipple/definition.py; hash12 from the f_tf_hatch mirror, which credits Hoskins). Picking instead of averaging: from
model memory, not checked."""
import sys
from pathlib import Path
import numpy as np
R = Path(__file__).resolve().parents[4]
for d in ("stipple", "tf_hatch", "tf_tensormap"):
    sys.path.insert(0, str(R / "tests/modules" / d))
from tf_hatch_mirror import hash12    # noqa: E402
F = np.float32


def fs(a):
    s = np.sin(np.asarray(a, F))
    return s - np.floor(s)


def grid(H, W):
    y, x = np.mgrid[0:H, 0:W].astype(F)
    return (x + F(.5)) / F(W), (y + F(.5)) / F(H), x, y


def today_line(H, W, angle=0., freq=2., coarseness=20.):
    x, y, _, _ = grid(H, W)
    c, s = F(np.cos(F(np.radians(angle)))), F(np.sin(F(np.radians(angle))))
    return fs((x * c + y * s) * F(freq) * (F(43758.5) / F(coarseness)))


def field(H, W, across, coh, follow=1., anisotropy=.5, angle=0., freq=2., coarseness=20., n=16, spacing="cap", sharp=0., cap=.8):
    """across: the tensor's angle, radians, across the lines. coh: directionality 0 to 1. Angle adds to the tensor's direction.
    spacing: how fast the line hash runs, in radians per pixel. "today" as the module does; "fold" the spacing today's lines show at Angle 0
    once the pixel grid has sampled them; "cap" today's, but never faster than `cap`. sharp: 0 picks directions in proportion, 1 always the nearest."""
    x, y, ix, iy = grid(H, W)
    prime = F(43758.5) / F(coarseness)
    c, s = F(np.cos(F(np.radians(angle)))), F(np.sin(F(np.radians(angle))))
    al, ac = x * c + y * s, -x * s + y * c
    iso = fs((al * F(127.1) + ac * F(311.7)) * prime)
    par = fs(al * F(freq) * prime)
    w = freq * float(prime) / H
    if spacing == "fold":
        w = abs((w + np.pi) % (2 * np.pi) - np.pi)
    elif spacing == "cap":
        w = min(w, cap)
    k = ((across + np.radians(angle)) / np.pi * n) % n
    base = np.floor(k)
    frac = np.clip((k - base - .5) / max(1 - sharp, 1e-6) + .5, 0, 1)
    k = (base + (hash12(ix + 11, iy + 53) < frac)) % n
    th = k * np.pi / n
    line = fs(((ix + F(.5)) * np.cos(th) + (iy + F(.5)) * np.sin(th)) * w)
    iso2 = fs((x * F(269.5) + y * F(183.3)) * prime)
    new = np.where(hash12(ix + 71, iy + 29) < coh, line, iso2)
    second = np.where(hash12(ix + 131, iy + 97) < follow, new, par)
    return (iso + (second - iso) * F(anisotropy)).astype(F)


def sstep(a, b, v):
    t = np.clip((v - a) / np.maximum(b - a, 1e-6), 0, 1)
    return t * t * (3 - 2 * t)


def white(fld, t, soft=.1):
    return float(sstep(t - soft / 2, t + soft / 2, fld).mean())


def dots(src, fld, t=.5, soft=.1):
    return sstep(fld - soft / 2, fld + soft / 2, src[..., 0] + t - .5)


def decode(raw):
    d, b, tr = raw[..., 0] - raw[..., 2], 2 * (raw[..., 1] - .5) * 2, raw[..., 0] + raw[..., 2]
    return .5 * np.arctan2(b, d), np.where(tr > 1e-6, np.hypot(d, b) / np.maximum(tr, 1e-6), 0)
