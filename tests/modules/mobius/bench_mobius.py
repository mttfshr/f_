"""
bench_mobius.py -- tier-2: f_mobius's codebox on the GPU against mobius_mirror.py
(.specify/stable/f_mobius/tasks.md T023). Written 2026-12-28 (Claude).

Every Param is pinned in every job (PINNED plus the case's deltas). The source is made of
cosines, so its first and last texels are equal and the GPU's wrapping sample() agrees with
the mirror's clamping one across the fract seam.

Which texel filter: the first run (2026-12-28) showed sample() reading NEAREST where the warp shrinks
the picture and bilinear where it enlarges it (jit-gen-codebox, sampling.md). That is the GPU's choice
per pixel, so each pixel is compared with whichever of the two mirrors is closer.

TOL       2e-3: hardware 8-bit interpolation weights plus float32 reciprocal rounding.
TIE_FRAC  1e-3 of pixels may miss both: a coordinate exactly on a texel boundary can round to either
          side (measured at most 1e-4 of pixels). No miss may exceed one texel step (TEXEL).

Run:  tests/bench.sh -q tests/modules/mobius/bench_mobius.py     (Max in front)
"""
GROUP = "regression"
ORDER = 210

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

from mobius_mirror import mobius

CODE = (REPO / "src" / "f_mobius" / "codebox_mobius.gen").read_text()
F = np.float32
N = 256
TOL = 2e-3
TIE_FRAC = 1e-3
TEXEL = 1.5e-2
PINNED = dict(cx=0.5, cy=0.5, rotate=0.0, zoom=0.5, invert=0.0, inv_path=0.0, bypass=0.0)


def source(w, h):
    y, x = np.mgrid[0:h, 0:w]
    u, v = (x + 0.5) / w * 2 * np.pi, (y + 0.5) / h * 2 * np.pi
    t = np.ones((h, w, 4), F)
    t[..., 0] = 0.5 + 0.5 * np.cos(u)
    t[..., 1] = 0.5 + 0.5 * np.cos(v)
    t[..., 2] = 0.5 + 0.25 * np.cos(2 * u) * np.cos(v)
    return t


def nearest(tex, u, v):
    h, w = tex.shape[:2]
    return tex[np.floor(v * h).astype(int) % h, np.floor(u * w).astype(int) % w]


def case(label, w=N, h=N, **delta):
    src = source(w, h)
    params = dict(PINNED, **delta)
    out, r = bc.run_pass(CODE, [src], dim=(w, h), params=params, timeout_ms=60000)
    for e in r["errors"]:
        print(f"      error text: {e}")
    check(f"{label}: status ok", 0 if r["status"] == "ok" else 1, 0)
    bil, near = (np.abs(out.astype(np.float64) - mobius(src, sampler=f, **params)).max(-1) for f in (None, nearest))
    d = np.minimum(bil, near)
    note(f"{label}: share read nearest / bilinear only", f"{(bil > near).mean():.3f} / {(near > bil).mean():.3f}")
    check(f"{label}: pixels off both mirrors", float((d > TOL).mean()), TIE_FRAC)
    check(f"{label}: worst miss within a texel", float(d.max()), TEXEL)


def test_identity_and_affine():
    case("neutral")
    case("rotate and zoom", rotate=0.13, zoom=0.62)
    case("off centre", cx=0.3, cy=0.7, rotate=0.4, zoom=0.45)


def test_mobius_path():
    case("Mobius inv 0.5", invert=0.5)
    case("Mobius inv 1", invert=1.0)
    case("Mobius inv 0.3, rotated, zoomed, off centre", invert=0.3, rotate=0.2, zoom=0.6, cx=0.4)


def test_joukowski_path():
    case("Joukowski inv 0.5", inv_path=1.0, invert=0.5)
    case("Joukowski inv 1", inv_path=1.0, invert=1.0)
    case("Joukowski inv 3", inv_path=1.0, invert=3.0)


def test_bypass_and_wide():
    case("bypass", bypass=1.0, invert=0.7, rotate=0.2)
    case("wide frame", w=384, h=216, invert=0.5, rotate=0.1)


def test_cost():
    h, w = 1080, 1920
    big = [source(w, h)]
    for name, extra in (("default", {}), ("Mobius inv 0.5", dict(invert=0.5))):
        out = bc.measure(CODE, big, dim=(w, h), chain=8, params=dict(PINNED, **extra), timeout_ms=120000)
        for e in out["errors"]:
            print(f"      error text: {e}")
        check(f"cost {name}: status ok", 0 if out["status"] == "ok" else 1, 0)
        if out.get("gpu_bound"):
            note(f"cost {name} ms/pass", f"{out['ms_per_pass']:.3f}")
        else:
            note(f"cost {name} ms/pass upper bound", f"<= {out['frame_ms_k0'] / out['chain']:.3f}")


if __name__ == "__main__":
    sys.exit(run(globals()))
