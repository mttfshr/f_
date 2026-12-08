"""Tier-1 checks of the f_weave mirror against closed forms.

Run:  tests/run.sh tests/modules/weave/test_weave.py
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
import weave_mirror as m  # noqa: E402

N = 64
STEP = 1.0 / 255.0


def ok(label, cond):
    check(label, 0.0 if cond else 1.0, 0.5)


def test_full_marklen_gives_plain_lines_of_the_stated_width():
    # angle 0, marklen 1: stripes in x; density 0.5 is 2^1.5 cells; coverage is about twice the weight
    out = m.weave(N, N, marklen=1.0, weight=0.2)[..., 0]
    ok("constant down each column", np.abs(out - out[:1]).max() == 0)
    d = np.abs(((np.arange(N) + 0.5) / N * 2.0 ** 1.5) % 1.0 - 0.5)
    t = np.clip((d - 0.2) / -0.01, 0, 1)
    check("profile", np.abs(out[0] - t * t * (3 - 2 * t)).max(), STEP)


def test_zero_weight_and_bypass_are_black():
    ok("weight 0", m.weave(N, N, weight=0.0)[..., :3].max() == 0)
    ok("bypass", m.weave(N, N, weight=0.5, bypass=1.0)[..., :3].max() == 0)


def test_across_texture_replaces_the_coordinate_and_tints():
    flat = np.zeros((N, N, 4), np.float32)
    flat[..., 0], flat[..., 1] = 0.5 / 2.0 ** 1.5, 0.5  # on a line center everywhere
    out = m.weave(N, N, across_tex=flat, marklen=1.0)
    check("flat tint", np.abs(out[..., 1] - 0.5).max(), STEP)


def test_variants_change_the_marks_only_with_irreg():
    base = m.weave(N, N, weight=0.2, density=0.8)
    for v in (1, 2, 3, 4):
        ok("variant %d at depth 0" % v, np.abs(m.weave(N, N, weight=0.2, density=0.8, variant=v, irreg=0.0) - base).max() == 0)
        ok("variant %d at depth 1" % v, np.abs(m.weave(N, N, weight=0.2, density=0.8, variant=v, irreg=1.0) - base).max() > 0.5)


if __name__ == "__main__":
    sys.exit(run(globals()))
