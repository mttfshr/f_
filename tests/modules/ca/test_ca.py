"""
test_ca.py -- f_ca's math, offline: the mirror against literal automata, the hash, Ising (tasks T001, T002).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

from ca_mirror import (FOREST, ISING, P, RULES, generation, half, life_count, neighbors4, new_state, rand, size, spin,
                       step, view)

F = np.float32


def grid(cells, n=64, rows=64):
    """A running state holding `cells` [(x, y), ...], reset count applied, clock 0."""
    s = new_state(n, rows)
    for x, y in cells:
        s[y, x, 0] = 1
    s[..., 3] = 3
    return s


def on(s):
    return {(int(x), int(y)) for y, x in zip(*np.nonzero(s[..., 0] > 0.5))}


def literal(cells, born, keep, n, rows, wrap):
    cells = [[int((x, y) in cells) for x in range(n)] for y in range(rows)]

    def at(x, y):
        if wrap:
            return cells[y % rows][x % n]
        return cells[y][x] if 0 <= x < n and 0 <= y < rows else 0

    out = set()
    for y in range(rows):
        for x in range(n):
            c = sum(at(x + dx, y + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy)
            if c in (keep if cells[y][x] else born):
                out.add((x, y))
    return out


def run_steps(s, k, **kw):
    for t in range(1, k + 1):
        s = step(s, tick=t, **kw)
    return s


def test_life_rules_against_literal():
    rng = np.random.default_rng(1)
    for rule, (born, keep) in RULES.items():
        wrong = 0
        for edge_off in (0, 1):
            for n, h in ((17, 11), (8, 8), (3, 2)):
                s = new_state(n, h)
                s[..., 0] = rng.random((h, n)) < 0.4
                s[..., 3] = 3
                kw = dict(rule_sel=rule, cells=n, width=n, height=h, edge_off=edge_off)
                for t in range(1, 7):
                    want = literal(on(s), born, keep, n, h, not edge_off)
                    s = step(s, tick=t, **kw)
                    wrong += int(on(s) != want)
        check(f"rule {rule}: steps that differ from the literal automaton", wrong, 0)


def test_known_patterns():
    kw = dict(cells=64, width=64, height=64)
    glider = [(1, 0), (2, 1), (0, 2), (1, 2), (2, 2)]
    check("glider moves (1, 1) in 4 steps",
          len(on(run_steps(grid(glider), 4, **kw)) ^ {(x + 1, y + 1) for x, y in glider}), 0)
    check("glider comes back after crossing the wrapped grid",
          len(on(run_steps(grid(glider), 256, **kw)) ^ set(glider)), 0)
    block = [(5, 5), (6, 5), (5, 6), (6, 6)]
    check("block holds", len(on(run_steps(grid(block), 5, **kw)) ^ set(block)), 0)
    blinker = [(5, 6), (6, 6), (7, 6)]
    check("blinker turns", len(on(run_steps(grid(blinker), 1, **kw)) ^ {(6, 5), (6, 6), (6, 7)}), 0)
    check("blinker returns", len(on(run_steps(grid(blinker), 2, **kw)) ^ set(blinker)), 0)


def test_trail():
    s = grid([(5, 5)])
    s[5, 5, 1] = 4097
    kw = dict(cells=64, width=64, height=64)
    worst = 0.0
    for t in range(1, 30):
        s = step(s, tick=t, **kw)
        worst = max(worst, abs(float(s[5, 5, 1] - (t + 1))))
        assert (step(s, tick=t, **kw) == s).all()
    check("a lone cell's age counts generations, not frames", worst, 0)
    cells, trail = view(s, trail_keep=0.9, decay_amt=0.5, **kw)
    check("the trail is 0.9 per generation", abs(float(trail[5, 5, 0]) - 0.9 ** 29), 1e-6)
    check("decay leaves no glow where a cell is off", float(cells[5, 5, 0]), 0)
    check("a cell never on has no trail, even at 1", float(view(s, trail_keep=1.0, **kw)[1][0, 0, 0]), 0)


def test_decay():
    kw = dict(cells=64, width=64, height=64)
    block = [(5, 5), (6, 5), (5, 6), (6, 6)]
    glider = [(21, 20), (22, 21), (20, 22), (21, 22), (22, 22)]
    s = grid(block + glider)
    for x, y in block + glider:
        s[y, x, 1] = 4097
    s = run_steps(s, 40, **kw)
    cells = view(s, decay_amt=0.5, **kw)[0][..., 0]
    check("a block has faded by 1/8 per generation", abs(float(cells[5, 5]) - 0.875 ** 40), 1e-6)
    moved = [float(cells[y + 10, x + 10]) for x, y in glider]
    check("a glider stays bright (shortfall of its dimmest cell)", max(0.0, 0.4 - min(moved)), 0)
    check("no decay at 0", abs(float(view(s, **kw)[0][5, 5, 0]) - 1), 0)


def test_events_and_size():
    kw = dict(cells=40, width=40, height=20)
    s = step(new_state(40, 20), **kw)
    check("a fresh state seeds at the density", abs(s[..., 0].mean() - 0.35), 0.08)
    check("trail starts as the cells", np.abs(s[..., 1] - 4097 * s[..., 0]).max(), 0)
    check("rows cover the render (16:9 at 256 cells)", abs(size(dict(cells=256, width=1920, height=1080))[1] - 144), 0)
    check("rows round up", abs(size(dict(cells=10, width=30, height=20))[1] - 7), 0)
    check("same aspect, same grid", abs(size(dict(cells=64, width=640, height=360))[1]
                                        - size(dict(cells=64, width=1920, height=1080))[1]), 0)
    check("one cell per pixel", float(size(dict(cells=1920, width=1920, height=1080)) != (1920, 1080)), 0)
    check("cells stop at the render width", float(size(dict(cells=3840, width=640, height=360)) != (640, 360)), 0)
    a, b = step(s, reset_num=2, **kw), step(s, reset_num=3, **kw)
    check("two resets differ (shortfall)", max(0.0, 0.3 - float((a[..., 0] != b[..., 0]).mean())), 0)
    tex = np.zeros((20, 40, 4), F)
    tex[:, 20:, :3] = 1
    t = step(s, tex, reset_num=2, seed_sel=1, src_seed=1, **kw)
    check("texture seed: the light half", np.abs(t[..., 0] - tex[..., 0]).max(), 0)


def test_birth_noise():
    kw = dict(cells=256, width=256, height=256)
    s = run_steps(grid([], 256, 256), 1, **kw)
    check("no noise at 0", s[..., 0].sum(), 0)
    s = run_steps(grid([], 256, 256), 1, knob_a=1.0, **kw)
    check("about 1 in 100 born at full", abs(s[..., 0].mean() - 0.01), 0.002)


def test_hash():
    yy, xx = np.mgrid[0:256, 0:256]
    frames = np.array([rand(xx, yy, t, 1, 1) for t in range(64)])
    hist = np.histogram(frames, bins=64, range=(0, 1))[0] / frames.size * 64
    note("largest bin error", float(np.abs(hist - 1).max()))
    check("histogram is flat", float(np.abs(hist - 1).max()), 0.03)
    z = frames - 0.5
    var = float((z * z).mean())
    for name, a, b in (("x neighbor", z[:, :, 1:], z[:, :, :-1]), ("y neighbor", z[:, 1:], z[:, :-1]),
                       ("diagonal", z[:, 1:, 1:], z[:, :-1, :-1]), ("next generation", z[1:], z[:-1]),
                       ("mirror x/y", z, z.transpose(0, 2, 1))):
        c = float((a * b).mean()) / var
        if name == "mirror x/y":
            d = np.arange(256)
            c = float((z * z.transpose(0, 2, 1))[:, d[:, None] != d[None, :]].mean()) / var
        check(f"correlation, {name}", abs(c), 0.01)
    for lag in (2, 3, 8, 64):
        check(f"correlation, x lag {lag}", abs(float((z[:, :, lag:] * z[:, :, :-lag]).mean())) / var, 0.01)
    for name, other in (("stream", rand(xx, yy, 0, 1, 2)), ("reset", rand(xx, yy, 0, 2, 1)),
                        ("generation + 4091", rand(xx, yy, P, 1, 1))):
        check(f"correlation across {name}", abs(float(((other - 0.5) * z[0]).mean())) / var, 0.02)
    rare = sum(int((rand(xx, yy, t, 1, 1) < 1e-4).sum()) for t in range(64, 320))
    note("events at p = 1e-4 (expected 1678)", rare)
    check("rare events arrive at their rate", abs(rare / 1677.7 - 1), 0.1)


def energy(c):
    s = 2 * c - 1
    return float(-(s * (2 * neighbors4(c, 0) - 4)).mean() / 2)


def anneal(temp, gens=600, n=64, start=None, knob_b=0.5, tex=None, src=0, measure=200):
    kw = dict(rule_sel=ISING, cells=n, width=n, height=n, knob_a=temp / 5, knob_b=knob_b, src_seed=src)
    s = step(new_state(n, n), tex, **{**kw, "density": 0.5 if start is None else start})
    e, m = [], []
    for t in range(1, gens + 1):
        s = generation(s, tex, tick=t, **kw)
        if t > gens - measure:
            e.append(energy(s[:n, :n, 0]))
            m.append(2 * float(s[:n, :n, 0].mean()) - 1)
    return s, float(np.mean(e)), float(np.mean(np.abs(m)))


def test_ising_parallel_update_misbehaves():
    n = 32
    board = ((np.arange(n)[None, :] + np.arange(n)[:, None]) % 2).astype(F)
    a, b = board.copy(), board.copy()
    for t in range(1, 41):
        a = spin(a, F(0), rand(*np.meshgrid(np.arange(n), np.arange(n)), t, 1, 1), F(0.5), 0)
    check("all at once: energy stays at the worst, +2", abs(energy(a) - 2), 0.05)
    s = new_state(n, n)
    s[..., 0] = b
    s[..., 3] = 3
    for t in range(1, 41):
        s = generation(s, rule_sel=ISING, cells=n, width=n, height=n, knob_a=0.1, tick=t)
    check("in two halves: it relaxes below -1.5", max(0.0, energy(s[:n, :n, 0]) + 1.5), 0)


def test_ising_temperatures():
    _, e_cold, m_cold = anneal(1.0, start=1.0)
    _, e_crit, m_crit = anneal(2.269, gens=1500, start=1.0, measure=1000)
    _, e_hot, m_hot = anneal(5.0)
    note("energy cold / critical / hot", (e_cold, e_crit, e_hot))
    note("|magnetization| cold / critical / hot", (m_cold, m_crit, m_hot))
    check("cold energy is the exact -1.997", abs(e_cold + 1.997), 0.01)
    check("critical energy is near the exact -sqrt 2", abs(e_crit + 2 ** 0.5), 0.05)
    check("hot energy is near the series value -0.43", abs(e_hot + 0.43), 0.03)
    check("order: cold high, critical between, hot low",
          float(not (m_cold > 0.98 and m_hot < 0.1 and m_hot < m_crit < m_cold)), 0)
    _, e_early, _ = anneal(1.0, gens=2, measure=1)
    _, e_late, _ = anneal(1.0, gens=200, measure=1)
    check("domains grow from a random start (shortfall)", max(0.0, 0.3 - (e_early - e_late)), 0)


def test_ising_field_texture():
    tex = np.zeros((64, 64, 4), F)
    tex[:, 32:, :3] = 1
    s, _, _ = anneal(1.5, gens=200, tex=tex, src=1, measure=1)
    left, right = float(s[:64, 2:30, 0].mean()), float(s[:64, 34:62, 0].mean())
    check("dark half goes down, light half up", left + (1 - right), 0.05)


def test_ising_pending_flag():
    kw = dict(rule_sel=ISING, cells=32, width=32, height=32, knob_a=0.5)
    s = generation(new_state(32, 32), **kw)
    a = step(s, tick=1, **kw)
    check("step leaves the second color owed", np.abs(a[..., 2] - 3).max(), 0)
    b = half(a, cells=32, width=32, height=32, knob_a=0.5, tick=1)
    check("half clears it", np.abs(b[..., 2] - 2).max(), 0)
    check("a held tick changes nothing", float((generation(b, tick=1, **kw) != b).sum()), 0)


def literal_forest(c, wrap, r, grow, light):
    rows, n = c.shape
    out = np.zeros_like(c)
    for y in range(rows):
        for x in range(n):
            near = False
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                u, v = x + dx, y + dy
                if wrap:
                    u, v = u % n, v % rows
                if 0 <= u < n and 0 <= v < rows and c[v, u] == 1:
                    near = True
            if c[y, x] == 0.5:
                out[y, x] = 1 if near or r[y, x] < light else 0.5
            elif c[y, x] == 0:
                out[y, x] = 0.5 if r[y, x] < grow else 0
    return out


def test_forest_against_literal():
    rng = np.random.default_rng(2)
    n, h = 19, 13
    yy, xx = np.mgrid[0:h, 0:n]
    wrong = 0
    for edge_off in (0, 1):
        s = new_state(n, h)
        s[..., 0] = rng.integers(0, 3, (h, n)) / 2
        s[..., 3] = 3
        for t in range(1, 9):
            want = literal_forest(s[..., 0], not edge_off, rand(xx, yy, t, 1, 1), 0.001 + 0.099 * 0.64,
                                  0.0005)
            s = step(s, rule_sel=FOREST, tick=t, cells=n, width=n, height=h, edge_off=edge_off, knob_a=0.8,
                     knob_b=1.0)
            wrong += int((s[..., 0] != want).any())
    check("steps that differ from the literal forest", wrong, 0)


def test_forest_behavior():
    kw = dict(rule_sel=FOREST, cells=64, width=64, height=64)
    s = step(new_state(64, 64), **kw)
    check("the seed is trees at the density", abs(float((s[:64, :64, 0] == 0.5).mean()) - 0.35), 0.03)
    check("no trail at the seed", float(view(s, cells=64, width=64, height=64)[1][..., 0].sum()), 0)
    burned = 0
    for t in range(1, 1501):
        s = step(s, tick=t, knob_a=0.3, knob_b=0.0, **kw)
        burned += int((s[..., 0] == 1).sum())
    check("lightning 0: nothing burns", burned, 0)
    check("lightning 0: the forest fills (empty share)", float((s[:64, :64, 0] == 0).mean()), 0.01)
    s[10, 10, 0] = 1
    s = step(s, tick=1501, knob_a=0.3, knob_b=0.0, **kw)
    check("fire reaches the four side neighbors",
          float((s[[9, 11, 10, 10], [10, 10, 9, 11], 0] != 1).sum()), 0)
    check("the diagonal is not yet alight", float(s[11, 11, 0] == 1), 0)
    check("the burned cell is empty, its trail fading", abs(float(s[10, 10, 0])) + float(s[10, 11, 1] != 4097), 0)


def test_view():
    s = new_state(8, 5)
    s[1, 3, :2] = (1, 4097)
    cells, trail = view(s, cells=8, width=32, height=20)
    want = np.zeros((20, 32))
    want[4:8, 12:16] = 1
    check("square cells, first row at the top", (cells[..., 0] != want).sum(), 0)
    check("trail on the second output", np.abs(trail[..., 0] - want).max(), 0)
    check("same cells at twice the size",
          (view(s, cells=8, width=64, height=40)[0][..., 0] != want.repeat(2, 0).repeat(2, 1)).sum(), 0)
    check("bypass is black", view(s, cells=8, width=32, height=20, bypass_gate=1)[0][..., :3].sum(), 0)
    s[1, 3, :2] = (0.5, 4096)    # a tree that has not burned
    check("a tree is mid gray", abs(float(view(s, cells=8, width=32, height=20)[0][4, 12, 0]) - 0.5), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
