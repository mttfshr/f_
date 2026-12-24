"""
test_sandpile.py -- f_sandpile's math, offline: the mirror against a literal sandpile, the drops (task T001).
"""
import sys

import numpy as np

from harness import check, note, run  # noqa: E402

from sandpile_mirror import (CLOCK, START_1, START_2, dither, drops, frame, maps_a, maps_b, new_state, no_maps, rain_of,
                             size, step, topple, view)

F = np.float32


def neighbors4(a):
    q = np.pad(a, 1)
    return q[1:-1, :-2] + q[1:-1, 2:] + q[:-2, 1:-1] + q[2:, 1:-1]


def plain(z):
    """One generation of the plain sandpile: (next grains, topplings per side)."""
    t = np.floor(z / 4)
    return z - 4 * t + neighbors4(t), t


def state_of(z, clock=0, num=1):
    s = new_state(z.shape[1], z.shape[0])
    s[..., 0] = z
    s[..., 2] = 8 * clock
    s[..., 3] = num + 2
    return s


def relax(z, one_at_a_time=False):
    """Topple until stable. One grain set per cell per sweep, or all at once."""
    z, sweeps = z.copy(), 0
    while (z >= 4).any():
        if one_at_a_time:
            t = (z >= 4).astype(F)
            z = z - 4 * t + neighbors4(t)
        else:
            z = plain(z)[0]
        sweeps += 1
    return z, sweeps


def literal(z):
    """A plain sandpile: topple cells one by one in scan order."""
    z = z.astype(np.int64).copy()
    h, w = z.shape
    busy = True
    while busy:
        busy = False
        for y in range(h):
            for x in range(w):
                if z[y, x] >= 4:
                    busy = True
                    z[y, x] -= 4
                    for yy, xx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                        if 0 <= yy < h and 0 <= xx < w:
                            z[yy, xx] += 1
    return z


def test_stable_pile_is_order_independent():
    rng = np.random.default_rng(1)
    for h, w in ((7, 11), (1, 5), (9, 9)):
        z = rng.integers(0, 40, (h, w)).astype(F)
        want = literal(z)
        check(f"{w}x{h}: all at once = one cell at a time", int((relax(z)[0] != want).sum()), 0)
        check(f"{w}x{h}: one set per sweep agrees", int((relax(z, True)[0] != want).sum()), 0)


def test_grains_conserved():
    rng = np.random.default_rng(2)
    z = rng.integers(0, 12, (20, 33)).astype(F)
    for _ in range(50):
        nxt, t = plain(z)
        # each toppling on an edge sends one grain out per missing neighbor
        lost = t[0].sum() + t[-1].sum() + t[:, 0].sum() + t[:, -1].sum()
        assert nxt.sum() == z.sum() - lost
        z = nxt
    check("grains held + lost over 50 generations (asserted per step)", 0, 0)


def test_center_pile_is_symmetric():
    z = np.zeros((65, 65), F)
    z[32, 32] = 5000
    out, sweeps = relax(z)
    check("left-right", int((out != out[:, ::-1]).sum()), 0)
    check("up-down", int((out != out[::-1]).sum()), 0)
    check("diagonal", int((out != out.T).sum()), 0)
    note("sweeps for 5000 grains, all at once", sweeps)
    note("sweeps for 5000 grains, one set per sweep", relax(z, True)[1])


def test_owed_count():
    """A frame applies min(new - old, 4) generations, across the clock's wrap too."""
    z = np.zeros((9, 9), F)
    z[4, 4] = 400
    for old, new, want in ((10, 10, 0), (10, 11, 1), (10, 13, 3), (10, 14, 4), (10, 500, 4), (CLOCK - 2, 1, 3)):
        kw = dict(cells=9, width=9, height=9, tick=new, rain_knob=0.0)
        got = frame(state_of(z, clock=old), **kw)
        ref = z
        for _ in range(want):
            ref = plain(ref)[0]
        check(f"clock {old} -> {new}: {want} generations", int((got[..., 0] != ref).sum()), 0)
        check("  nothing still owed, clock stored", int((got[..., 2] != 8 * new).sum()), 0)


def test_reset_and_start():
    kw = dict(cells=256, width=1920, height=1080)
    n, rows = size(kw)
    s = step(new_state(n, rows), tick=7, **kw)
    check("fresh state: nothing owed", int((s[..., 2] != 56).sum()), 0)
    for k, want in ((1, START_1), (2, START_2 - START_1), (3, 1 - START_2)):
        check(f"random start: share of {k}", abs(float((s[..., 0] == k).mean()) - want), 0.01)
    check("empty start", float(step(new_state(n, rows), start_sel=1, **kw)[..., 0].sum()), 0)
    for level in (2, 3):
        s = step(new_state(n, rows), start_sel=level, **kw)
        check(f"level {level} start: every cell at {level}", float(np.abs(s[..., 0] - level).max()), 0)


def test_drop_rate():
    """Small chances per cell must still come out right: rain is grains per generation over the grid."""
    for n, rows, knob in ((256, 144, 0.25), (256, 144, 0.4), (256, 144, 1.0), (256, 256, 0.4), (640, 360, 0.4)):
        p = dict(rain_knob=knob, spread_amt=1.0, src_map=0)
        gens = 1500
        got = np.zeros((rows, n))
        per_gen = []
        for gen in range(gens):
            d = drops(p, gen, 1, 1.0, n, rows)
            got += d
            per_gen.append(d.sum())
        rain = float(rain_of(knob))
        label = f"{n}x{rows} rain {rain:.2f}"
        check(f"{label}: mean grains per generation, relative error", abs(np.mean(per_gen) / rain - 1), 0.1)
        ratio = float(np.var(per_gen) / rain)
        check(f"{label}: variance / mean (1 for independent drops)", abs(ratio - 1), 0.25)
        total = got.sum()
        for axis, name in ((0, "columns"), (1, "rows")):
            bands = np.array([b.sum() for b in np.array_split(got.sum(axis=axis), 8)])
            shares = np.array([len(b) for b in np.array_split(np.arange(got.sum(axis=axis).size), 8)])
            expect = total * shares / shares.sum()
            check(f"{label}: eighths by {name}, worst deviation in sigmas",
                  float(np.max(np.abs(bands - expect) / np.sqrt(expect))), 4)
        # hits per cell over time are binomial: a hash that spaces them evenly has too little spread
        chance = total / (gens * n * rows)
        spread = float(got.var() / (gens * chance * (1 - chance)))
        check(f"{label}: spread of hits per cell / binomial", abs(spread - 1), 0.05)
        lam = total / (n * rows)
        hit = 1 - np.exp(-lam)
        check(f"{label}: share of cells ever hit, against independent drops",
              abs(float((got > 0).mean()) - hit), 0.02)


def test_spread():
    """Rain sets the total whatever the circle's size, and nothing lands outside it."""
    n, rows = 64, 48
    yy, xx = np.mgrid[0:rows, 0:n]
    far = np.sqrt((xx - n // 2) ** 2 + (yy - rows // 2) ** 2)
    for amt in (0.05, 0.2, 0.3, 0.6, 0.9, 1.0):
        total = sum(drops(dict(rain_knob=0.6, spread_amt=amt), gen, 1, 1.0, n, rows) for gen in range(2000))
        reach = amt * 40                                        # half the 64 x 48 diagonal
        check(f"spread {amt}: grains against the rain, relative error",
              abs(float(total.sum()) / (2000 * 64 * 0.6 ** 3) - 1), 0.06)
        check(f"spread {amt}: grains outside the circle", float(total[far > reach + 0.6].sum()), 0)


def test_drop_weight_and_center():
    n, rows = 256, 144
    tex = np.zeros((360, 640, 4), F)
    tex[:, :320] = 1
    left = right = 0.0
    weight = maps_a(rain=tex, src_map=1, cells=n, width=1920, height=1080)[..., 0]
    for gen in range(500):
        d = drops(dict(rain_knob=0.5, spread_amt=1.0), gen, 1, weight, n, rows)
        left += d[:, :128].sum()
        right += d[:, 128:].sum()
    check("black half gets no grains", float(right), 0)
    check("white half gets half the rain, relative error", abs(left / (500 * float(rain_of(0.5)) / 2) - 1), 0.1)
    total = sum(drops(dict(rain_knob=0.4, spread_amt=0.0), gen, 1, 1.0, n, rows) for gen in range(1000))
    check("center: only the middle cell", float(total.sum() - total[rows // 2, n // 2]), 0)
    check("center: the rain as whole grains, relative error",
          abs(float(total.sum()) / (1000 * float(rain_of(0.4))) - 1), 0.02)


def test_faded_cells_start_over():
    n, rows = 32, 24
    kw = dict(cells=n, width=n, height=rows, rain_knob=0.0, tick=1, decay_amt=1.0, start_sel=3)    # life 55
    s = step(new_state(n, rows), cells=n, width=n, height=rows, start_sel=1)    # empty, reset applied
    s[5, 5, :2] = (1, 55)      # quiet 55 generations after this one
    s[5, 9, :2] = (1, 40)
    s[5, 13, :2] = (1, 0)      # never toppled
    out = step(s, **kw)
    check("faded out: sand restarted", abs(float(out[5, 5, 0]) - 3), 0)
    check("  and counts as never toppled", float(out[5, 5, 1]), 0)
    check("still fading: kept", abs(float(out[5, 9, 0]) - 1) + abs(float(out[5, 9, 1]) - 41), 0)
    check("never toppled: kept", abs(float(out[5, 13, 0]) - 1), 0)
    check("decay 0: nothing starts over", abs(float(step(s, **{**kw, "decay_amt": 0.0})[5, 5, 0]) - 1), 0)


def test_view_and_trail():
    s = new_state(8, 5)
    s[1, 3, :2] = (7, 1)
    s[2, 4, :2] = (1, 3)
    heights, trail = view(s, cells=8, width=32, height=20, trail_keep=0.5)
    check("3 or more is white", abs(float(heights[4, 12, 0]) - 1), 0)
    check("one grain is a third", abs(float(heights[8, 16, 0]) - 1 / 3), 1e-6)
    check("toppled just now is full", abs(float(trail[4, 12, 0]) - 1), 0)
    check("two generations ago is a quarter", abs(float(trail[8, 16, 0]) - 0.25), 0)
    check("never toppled is black", float(trail[0, 0, 0]), 0)
    check("bypass is black", float(view(s, cells=8, width=32, height=20, bypass_gate=1)[0][..., :3].sum()), 0)
    faded = view(s, cells=8, width=32, height=20, decay_amt=1.0)[0]
    check("decay 1: toppled just now keeps its gray", abs(float(faded[4, 12, 0]) - 1), 0)
    check("decay 1: two generations quiet, x 0.9 x 0.9", abs(float(faded[8, 16, 0]) - 0.81 / 3), 1e-6)
    s[0, 0, 0] = 2
    check("decay: a cell that never toppled fades out",
          float(view(s, cells=8, width=32, height=20, decay_amt=0.3)[0][0, 0, 0]), 1e-6)


G = dict(cells=64, width=64, height=48)    # a 64 x 48 grid


def used(seed, k=1, top=12, **kw):
    n, rows = size({**G, **kw})
    s = state_of(np.random.default_rng(seed).integers(0, top, (rows, n)).astype(F))
    s[..., 1] = 4096 * (k - 1)
    return s


def maps_of(k=None, inside=None, wx=0.0, wy=0.0):
    m = no_maps(64, 48)
    if k is not None:
        m[..., 1] = k + 8
    if inside is not None:
        m[..., 1] -= 8 * (1 - inside)
    m[..., 2], m[..., 3] = wx, wy
    return m


def test_all_off_is_the_plain_sandpile():
    s = used(10)
    ref = s[..., 0]
    for t in range(1, 41):
        s = step(s, tick=t, rain_knob=0.0, **G)
        ref = plain(ref)[0]
    check("40 generations, cells that differ", int((s[..., 0] != ref).sum()), 0)


def test_lumps():
    for k in (2, 3):
        z = np.zeros((48, 64), F)
        z[24, 32] = 4 * k - 1
        s = used(1, k=k)
        s[..., 0] = z
        kw = dict(tick=1, rain_knob=0.0, **G)
        held = step(s, maps_of(k=np.full((48, 64), k, F)), **kw)
        check(f"k {k}: 4k - 1 grains stay", int((held[..., 0] != z).sum()), 0)
        s[24, 32, 0] = 4 * k
        gone = step(s, maps_of(k=np.full((48, 64), k, F)), **kw)
        check(f"k {k}: 4k grains go, k to each side",
              float(np.abs(gone[[23, 25, 24, 24], [32, 32, 31, 33], 0] - k).sum() + gone[24, 32, 0]), 0)


def test_grains_conserved_inside():
    """With mixed lumps and wind, away from edges nothing is gained or lost."""
    rng = np.random.default_rng(4)
    k = rng.integers(1, 4, (48, 64)).astype(F)
    wx, wy = (rng.integers(-1024, 1025, (48, 64)).astype(F) / 1024 for _ in range(2))
    z = np.zeros((48, 64), F)
    z[20:28, 28:36] = rng.integers(0, 60, (8, 8))
    total = z.sum()
    worst, low = 0.0, 0.0
    for gen in range(12):
        t, got = topple(z, k, np.ones((48, 64), F), wx, wy, gen)
        z = z - 4 * t + got
        worst = max(worst, abs(float(z.sum() - total)))
        low = min(low, float(z.min()))
    check("grains changed, lumps and wind", worst, 0)
    check("no negative cell", low, 0)


def test_mask():
    inside = np.ones((48, 64), F)
    inside[:, 32:] = 0
    m = maps_of(inside=inside)
    s = used(5)
    frozen = s[:, 32:, 0].copy()
    for t in range(1, 30):
        s = step(s, m, tick=t, rain_knob=1.0, **G)
    check("masked cells keep their sand", int((s[:, 32:, 0] != frozen).sum()), 0)
    heights, trail = view(s, m, cells=64, width=64, height=48)
    check("masked cells are black on both outlets", float(heights[:, 32:, :3].sum() + trail[:, 32:, :3].sum()), 0)


def test_new_lump_size_scales():
    s = used(6, top=4)
    z = s[..., 0].copy()
    bright = step(s, maps_of(k=np.full((48, 64), 3, F)), **G)
    check("k 1 -> 3 with the clock held: sand x 3", int((bright[..., 0] != 3 * z).sum()), 0)
    back = step(bright, maps_of(), **G)
    check("and back", int((back[..., 0] != z).sum()), 0)


def test_dither_rate_and_wind():
    """The dither moves |w| of the lumps on average, per cell over time and over the grid at once."""
    for which in ("wx", "wy", "leak"):
        d = np.stack([dither(which, gen, 64, 48) for gen in range(4091)])
        for w in (0.1, 0.5, 0.9):
            share = np.floor(F(w) + d)
            check(f"{which} {w}: each cell moves that share over time", float(np.abs(share.mean(0) - w).max()), 0.001)
            check(f"{which} {w}: the grid moves that share each generation",
                  float(np.abs(share.mean((1, 2)) - w).max()), 0.05)
    right = left = 0.0
    for gen in range(1000):
        one = np.zeros((48, 64), F)
        one[24, 32] = 4
        got = topple(one, np.ones((48, 64), F), np.ones((48, 64), F), np.full((48, 64), 0.5, F),
                     np.zeros((48, 64), F), gen)[1]
        right, left = right + got[24, 33], left + got[24, 31]
    check("wind 0.5: grains to the right per toppling", abs(right / 1000 - 1.5), 0.02)
    check("  and to the left", abs(left / 1000 - 0.5), 0.02)


def test_leak_rate():
    s = used(7, top=40)
    got = sum(float(topple(s[..., 0], np.ones((48, 64), F), np.ones((48, 64), F), 0 * s[..., 0], 0 * s[..., 0], gen)[1]
                    .sum()) for gen in range(5))
    from sandpile_mirror import leaked
    arriving = topple(s[..., 0], np.ones((48, 64), F), np.ones((48, 64), F), 0 * s[..., 0], 0 * s[..., 0], 0)[1]
    for leak in (0.2, 0.6, 1.0):
        lost = sum(float(leaked(arriving, leak, gen).sum()) for gen in range(400))
        check(f"leak {leak}: share lost, relative error", abs(lost / (400 * arriving.sum()) / (0.1 * leak * leak) - 1),
              0.05)
    note("grains arriving in the leak test", got)


def test_maps():
    tex = np.zeros((48, 64, 4), F)
    tex[:, 32:] = 1
    a = maps_a(thr=tex, src_thr=1, depth_amt=1.0, **G)
    check("threshold: dark k 1, bright k 3", float(np.abs(a[:, :32, 1] - 1).sum() + np.abs(a[:, 32:, 1] - 3).sum()), 0)
    check("depth 0: k 1", float(np.abs(maps_a(thr=tex, src_thr=1, depth_amt=0.0, **G)[..., 1] - 1).sum()), 0)
    b = maps_b(a, mask=tex, src_mask=1, **G)
    check("mask: inside adds 8", float(np.abs(b[:, :32, 1] - 1).sum() + np.abs(b[:, 32:, 1] - 11).sum()), 0)
    field = np.zeros((48, 64, 4), F)
    field[..., 0] = 0.5                     # x zero, y full (down)
    field[..., 1] = 1.0
    field[..., 2] = 0.5
    for amt in (1.0, 0.5, 0.0):
        b_ = maps_b(a, wind=field, src_wind=1, wind_amt=amt, **G)
        check(f"wind {amt}: the field's strength",
              float(np.abs(b_[..., 2]).sum() + np.abs(b_[..., 3] - amt).sum()), 0)
    field[..., 0], field[..., 1] = 0.5 + 0.2 * 48 / 64, 0.7                       # 45 degrees on screen
    b_ = maps_b(a, wind=field, src_wind=1, wind_amt=1.0, **G)
    check("45 degrees on screen: as much wind across as down", float(np.abs(b_[..., 2] - b_[..., 3]).max()), 1 / 1024)
    field[..., 0], field[..., 1] = 1.0, 0.75                                     # x is 64 / 48 on screen, y 0.5
    b_ = maps_b(a, wind=field, src_wind=1, wind_amt=1.0, **G)
    check("a wind past 1 keeps its direction", float(np.abs(b_[..., 2] - 1).max() + np.abs(b_[..., 3] - 0.5 * 48 / 64).max()), 1 / 1024)
    check("no field: no wind", float(np.abs(maps_b(a, wind_amt=1.0, **G)[..., 2:]).sum()), 0)
    black = maps_b(a, wind=np.zeros((48, 64, 4), F), src_wind=1, **G)
    check("vs_black on the wind inlet is no wind", float(np.abs(black[..., 2:]).sum()), 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
