"""
test_substitution.py -- f_substitution's math, offline: the mirror against a literal integer expansion.
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402

from substitution_mirror import symbols


def rule_in_use(rule, step, level, time):
    """The rule one level uses, written out in integers."""
    base = (rule + level * step) % 256
    c = (time >> level) % 256
    drift = lambda n: base ^ (n ^ (n >> 1))
    r = drift(c)
    if c > 0 and (r & 15) == (r >> 4):
        r = drift((c + 1) % 256)
    return r


def expand(rule, start=0, levels=6, step=0, time=0, cells=64):
    """Replace every symbol by its block, coarsest level first, then tile to the cell count."""
    grid = np.array([[start]])
    for level in range(levels - 1, -1, -1):
        r = rule_in_use(rule, step, level, time)
        blocks = np.array([[[(r >> (4 * s + 2 * y + x)) & 1 for x in (0, 1)] for y in (0, 1)] for s in (0, 1)])
        n = grid.shape[0]
        grid = blocks[grid].transpose(0, 2, 1, 3).reshape(2 * n, 2 * n)
    reps = cells // grid.shape[0] + 1
    return np.tile(grid, (reps, reps))[:cells, :cells]


def mirror(rule, start=0, levels=6, step=0, time=0, cells=64):
    return symbols(sub_rule=rule, start_sym=start, sub_levels=levels, level_step=step, time_step=time,
                   cells=cells, width=cells, height=cells)


def test_every_rule_and_start():
    wrong = sum(int((mirror(r, s) != expand(r, s)).any()) for r in range(256) for s in (0, 1))
    check("rule and start pairs that differ, of 512", wrong, 0)


def test_levels_steps_and_time():
    rng = np.random.default_rng(1)
    wrong = 0
    for _ in range(300):
        kw = dict(rule=int(rng.integers(256)), start=int(rng.integers(2)), levels=int(rng.integers(1, 10)),
                  step=int(rng.integers(256)), time=int(rng.integers(2 ** 20)), cells=int(rng.integers(1, 97)))
        wrong += int((mirror(**kw) != expand(**kw)).any())
    check("random settings that differ, of 300", wrong, 0)


def test_known_figures():
    y, x = np.mgrid[0:256, 0:256]
    parity = sum(((x >> k) & 1) + ((y >> k) & 1) for k in range(8)) % 2
    check("rule 150 is Thue-Morse", (mirror(150, 0, 8, cells=256) != parity).sum(), 0)
    check("rule 112 from B is Sierpinski", (mirror(112, 1, 8, cells=256) != ((x & y) == 0)).sum(), 0)


def test_drift():
    flat = lambda r: (r & 15) == (r >> 4)
    seen = sum(flat(rule_in_use(b, 0, 0, t)) for b in range(256) for t in range(1, 256))
    check("flat rules reached by drifting", seen, 0)
    # the clock wraps at 2^20: every level is back at its own rule, one bit from where it was
    worst = max(bin(rule_in_use(150, 0, lv, 2 ** 20 - 1) ^ rule_in_use(150, 0, lv, 0)).count("1") for lv in range(9))
    check("bits changed at the clock wrap (at most 2 where a flat rule was skipped)", worst, 2)


def test_bit_order_matters():
    """A mutation check: the reference with x and y swapped must not match."""
    check("swapped axes match (0 = no)", int((mirror(2) == expand(2).T).all()), 0)   # 7 is its own transpose; 2 is not


if __name__ == "__main__":
    sys.exit(run(globals()))
