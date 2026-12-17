"""
test_rulerow.py -- f_rulerow's math, offline: the mirror against a literal integer automaton.
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

from rulerow_mirror import new_row, new_state, seed_bits, step, view


def reference(row, rule, wrap=True):
    """Wolfram's rule numbering, written out in integers; `row` is a list of 0 / 1."""
    n = len(row)
    cell = lambda i: row[i % n] if wrap else (row[i] if 0 <= i < n else 0)
    return [(rule >> (4 * cell(i - 1) + 2 * cell(i) + cell(i + 1))) & 1 for i in range(n)]


def padded(bits):
    row = np.zeros(512, np.float32)
    row[:len(bits)] = bits
    return row


def test_every_rule():
    rng = np.random.default_rng(1)
    for edge_off in (0, 1):
        wrong = 0
        for rule in range(256):
            for n in (1, 2, 3, 64, 255, 512):
                bits = [int(b) for b in rng.integers(0, 2, n)]
                got = new_row(padded(bits), rule, n, edge_off)
                wrong += int((got != padded(reference(bits, rule, not edge_off))).any())
        check(f"rows that differ, all 256 rules, edge_off {edge_off}", wrong, 0)


def test_history_scrolls():
    s = step(new_state(), row_rule=90, cells=64)
    want = [[int(i == 32) for i in range(64)]]
    check("seed row: one cell in the middle", (s[-1, :, 0] != padded(want[0])).sum(), 0)
    check("rows above the seed are dark", s[:-1, :, 0].sum(), 0)
    for t in range(1, 101):
        s = step(s, row_rule=90, cells=64, tick=t)
        want.append(reference(want[-1], 90))
    wrong = sum(int((s[-1 - k, :, 0] != padded(want[-1 - k])).any()) for k in range(101))
    check("history rows that differ after 100 steps", wrong, 0)


def test_one_change_is_one_event():
    a = step(new_state(), row_rule=30)
    b = step(a, row_rule=30, tick=5)
    c = step(b, row_rule=30, tick=5)
    check("a held tick steps once (frames differ)", (b != c).sum(), 0)
    check("a tick that jumped by 5 adds one row", (b[..., 0].sum(axis=1) > 0).sum(), 2)
    d = step(c, row_rule=0, tick=6, spark_num=1)
    check("step then spark in one frame: newest row is just the spark", d[-1, :, 0].sum(), 1)
    e = step(d, row_rule=0, tick=6, spark_num=1)
    check("a held spark count does nothing more", (d != e).sum(), 0)
    f = step(e, row_rule=30, tick=6, spark_num=1, reset_num=2)
    check("reset clears all but the seed row", f[:-1, :, 0].sum(), 0)
    check("state channels hold tick, spark, reset + 2", np.abs(f[..., 1:] - [6, 1, 4]).max(), 0)


def test_spark_restarts_a_solid_row():
    """With wrap a solid row stays solid under every rule; a flipped cell is the way out."""
    for fill in (0, 1):
        s = step(new_state())
        s[-1, :64, 0] = fill
        u = step(s, cells=64, spark_num=1)
        check(f"spark flips the middle cell of a solid {fill} row", (u[-1, :64, 0] != fill).sum() - 1, 0)
        check("and nothing else in the row", abs(u[-1, 32, 0] - (1 - fill)), 0)


def test_texture_seed():
    tex = np.zeros((48, 64, 4), np.float32)
    tex[24, :, :3] = np.linspace(0, 1, 64, dtype=np.float32)[:, None]      # a ramp on the middle row only
    s = step(new_state(), tex, cells=64, seed_sel=2, src_seed=1)
    check("a ramp seeds its light half", (s[-1, :, 0] != padded([int(i >= 32) for i in range(64)])).sum(), 0)
    u = step(s, tex, cells=64, seed_sel=2, src_seed=1, spark_num=1)
    check("spark flips the cells the row lights", (u[-1, :64, 0] != 0).sum(), 0)
    s = step(new_state(), tex, cells=64, seed_sel=2, src_seed=0)
    check("unpatched falls back to the single cell", (s[-1, :, 0] != padded([int(i == 32) for i in range(64)])).sum(), 0)


def test_fresh_state_seeds():
    for alpha in (0.0, 1.0):
        s = new_state()
        s[..., 3] = alpha
        check(f"a fresh texture with alpha {alpha} is seeded at load", abs(step(s)[-1, :, 0].sum() - 1), 0)


def test_rule_change_keeps_old_rows():
    s = step(new_state(), row_rule=30)
    for t in range(1, 40):
        s = step(s, row_rule=30, tick=t)
    u = step(s, row_rule=110, tick=40)
    check("old rows moved up unchanged", (u[:-1, :, 0] != s[1:, :, 0]).sum(), 0)


def test_random_seed():
    x = np.arange(512)
    rows = np.array([seed_bits(x, num) for num in range(1, 65)])
    note("density over 64 resets", rows.mean())
    check("density is near one half", abs(rows.mean() - 0.5), 0.02)
    check("least and most dense reset stay in range", np.abs(rows.mean(axis=1) - 0.5).max(), 0.1)
    diff = [(rows[i] != rows[j]).mean() for i in range(64) for j in range(i)]
    check("two resets differ in at least 40% of cells (shortfall)", max(0.0, 0.4 - min(diff)), 0)
    lag = [abs((rows[:, :-k] == rows[:, k:]).mean() - 0.5) for k in range(1, 33)]
    check("neighbor agreement at lags 1..32 is near chance", max(lag), 0.03)
    mirrored = max(abs((r[max(0, c - 40):c][::-1] == r[c:c + 40]).mean() - 0.5)
                   for r in rows for c in range(40, 472))
    note("largest mirror agreement excess over 40 cells", mirrored)
    check("no mirrored stretch", float(mirrored > 0.45), 0)
    s = step(new_state(), seed_sel=1, cells=100)
    check("random seed row is the hash, unused columns off",
          (s[-1, :, 0] != padded(seed_bits(np.arange(100), 1))).sum(), 0)


def test_long_run():
    """10 minutes at 60 rows per second, row by row."""
    bits = [int(b) for b in seed_bits(np.arange(61), 3)]
    row = padded(bits)
    wrong = 0
    for _ in range(36000):
        row = new_row(row, 30, 61, 0)
        bits = reference(bits, 30)
        wrong += int((row[:61] != bits).any())
    check("rows that differ over 36000", wrong, 0)


def test_view():
    s = new_state()
    s[-1, 3, 0] = 1
    s[-3, 0, 0] = 1
    out = view(s, cells=8, width=32, height=20)[..., 0]
    want = np.zeros((20, 32))
    want[16:20, 12:16] = 1
    want[8:12, 0:4] = 1
    check("square cells, newest at the bottom (32 x 20)", (out != want).sum(), 0)
    check("same cells at twice the size", (view(s, cells=8, width=64, height=40)[..., 0]
                                           != want.repeat(2, 0).repeat(2, 1)).sum(), 0)
    check("bypass is black", view(s, cells=8, width=32, height=20, bypass_gate=1)[..., :3].sum(), 0)
    s[..., 0] = 1
    tall = view(s, cells=4, width=4, height=600)[..., 0]
    check("rows past the 512 kept are dark", tall[:88].sum() + abs(tall[88:].sum() - 512 * 4), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
