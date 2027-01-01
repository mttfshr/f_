"""
bench_blur.py -- f_blur (.specify/stable/f_blur/tasks.md T003): the codeboxes on the GPU through the codebox bench, against the
NumPy mirror in blur_mirror.py, stage by stage and as a whole chain (the chain is a Python loop over jobs, wired as
.specify/stable/f_blur/plan.md says the patcher will be). Every Param is pinned in every job.

Tolerances:
  TOL_READ   stages made of point reads at texel centres: float32 arithmetic only.
  TOL_LINEAR the enlarge, which reads through hardware bilinear taps (8-bit weights): up to about 1/512 of the step
             between neighboring texels, so 1.7e-3 on the noise texture it is fed alone, about 1e-4 in the chain.

Run:  tests/bench.sh -q tests/modules/blur/bench_blur.py
"""
GROUP = "regression"
ORDER = 167

import sys

import paths as _paths  # noqa: F401  (puts the tests/lib folders on sys.path)

import numpy as np

import benchclient as bc
from harness import check, run
import blur_mirror as m

F32 = np.float32
_CODE = {k: (_paths.REPO / "src" / "f_blur" / f"codebox_{k}.gen").read_text() for k in ("down", "blur", "out")}
TOL_READ = 5e-6
TOL_LINEAR = 2e-3
SIZES = ((180, 321), (359, 639))          # (height, width)


def noise(h, w, seed=0):
    t = np.random.default_rng(seed).random((h, w, 4)).astype(F32)
    t[..., 3] = 1
    return t


def down(tex, dw, dh):
    p = {"src_w": tex.shape[1], "src_h": tex.shape[0], "dst_w": dw, "dst_h": dh}
    return bc.run_pass(_CODE["down"], [tex], dim=(dw, dh), params=p)[0]


def blur_pass(tex, sigma, vertical):
    h, w = tex.shape[:2]
    p = {"tex_w": w, "tex_h": h, "sigma": float(sigma), "vertical": vertical}
    return bc.run_pass(_CODE["blur"], [tex], dim=(w, h), params=p)[0]


def out_pass(small, src, levels, gain=1.0, charge=0, bypass=0):
    h, w = src.shape[:2]
    p = {"tex_w": small.shape[1], "tex_h": small.shape[0], "ren_w": w, "ren_h": h, "level": levels,
         "gain": float(gain), "charge": charge, "bypass_gate": bypass}
    return bc.run_pass(_CODE["out"], [small, src], dim=(w, h), params=p)[0]


def stage_size(n, level, levels):
    return -(-n // 2 ** level) + m.MARGIN * 2 ** (levels - level)


def chain(src, width, **kw):
    h, w = src.shape[:2]
    levels, sigma = m.plan(width, h)
    a = src
    for k in range(1, levels + 1):
        a = down(a, stage_size(w, k, levels), stage_size(h, k, levels))
    a = blur_pass(blur_pass(a, sigma, 0), sigma, 1)
    return out_pass(a, src, levels, **kw)


def err(a, b, planes=4):
    assert a.shape[:2] == b.shape[:2], (a.shape, b.shape)
    return np.abs(a[..., :planes] - b[..., :planes]).max()


def test_halving():
    """The first halving reads the source past its edges; later ones read the halving before."""
    for h, w in SIZES:
        src = noise(h, w)
        for levels in (1, 4):
            extra = m.MARGIN * 2 ** levels
            dw, dh = stage_size(w, 1, levels), stage_size(h, 1, levels)
            wide = np.pad(src, ((0, extra + 4), (0, extra + 4), (0, 0)), mode="symmetric")
            check(f"{w}x{h}, first of {levels}", err(down(src, dw, dh), m.halve(wide)[:dh, :dw]), TOL_READ)
        odd = noise(47, 61, 1)
        check("a later one, odd sizes", err(down(odd, 31, 24), m.halve(odd)), TOL_READ)


def test_blur_pass():
    for h, w in ((47, 61), (20, 9)):                  # the second is narrower than the 25 taps
        tex = noise(h, w, 2)
        for sigma in (0.0, 0.7, 2.0, 3.9):
            for vertical, axis in ((0, 1), (1, 0)):
                got = blur_pass(tex, sigma, vertical)
                check(f"{w}x{h} sigma {sigma} {'down' if vertical else 'across'}",
                      err(got, m.gauss(tex, sigma, axis)), TOL_READ)


def test_enlarge():
    src = noise(180, 321)
    for levels in (1, 3, 5):
        small = noise(stage_size(180, levels, levels), stage_size(321, levels, levels), 3)
        tall = 180 + m.MARGIN * 2 ** levels, 321 + m.MARGIN * 2 ** levels
        want = m.enlarge(small[..., :3], levels, *tall)[:180, :321]
        got = out_pass(small, src, levels)
        check(f"level {levels}", err(got, want, 3), TOL_LINEAR)
        check(f"level {levels}: alpha 1", np.abs(got[..., 3] - 1).max(), 0)


def test_chain():
    for h, w in SIZES:
        src = noise(h, w, 4)
        src[:, w // 2:, :3] *= 0.2
        for width in (0.0, 0.005, 0.03, 0.1, 0.2):
            check(f"{w}x{h} Width {width} ({m.plan(width, h)[0]} halvings)",
                  err(chain(src, width), m.blur(src, width=width)), TOL_LINEAR)


def test_a_dot_and_the_controls():
    h, w = 359, 639
    src = np.zeros((h, w, 4), F32)
    src[100, 200, 0] = 1
    src[h - 1, w - 1, 1] = 1                          # in the far corner
    sigma = 0.05 * h
    peak = 20 / (2 * np.pi * sigma ** 2)
    got = chain(src, 0.05, gain=20.0, charge=1)
    check("Charge and Gain, share of one dot's height",
          err(got, m.blur(src, width=0.05, gain=20.0, charge=1)) / peak, 0.02)
    check("bypass returns the source", err(chain(src, 0.05, bypass=1), src), TOL_READ)


if __name__ == "__main__":
    sys.exit(run(globals()))
