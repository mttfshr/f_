"""float32 NumPy mirror of src/f_sandpile/codebox_maps_a.gen, codebox_maps_b.gen, codebox_step.gen and codebox_view.gen."""
import numpy as np

import gpu_sim as g

F = np.float32
P = 4091
CLOCK = 1048576
STAGES = 4
# random start: a cell gets 1 grain below the first bound, 2 below the second, else 3
START_1, START_2 = 0.2, 0.5
_GRID = dict(cells=256, width=256, height=256)
MAPS_A = dict(_GRID, depth_amt=0.5, src_map=0, src_thr=0)
MAPS_B = dict(_GRID, wind_amt=1.0, src_mask=0, src_wind=0)
STEP = dict(_GRID, rain_knob=0.4, spread_amt=1.0, start_sel=0, decay_amt=0.0, tick=0, reset_num=1, leak_amt=0.0)
VIEW = dict(_GRID, bypass_gate=0, trail_keep=0.9, decay_amt=0.0, depth_amt=0.5, src_thr=0)
# dither multipliers (x, y, generation) for wind x, wind y and leak
DITHER = dict(wx=(1619, 3011, 2531), wy=(2087, 1213, 1747), leak=(911, 2713, 3329))


def _cube(h):
    return (h * h % P) * h % P


def _chain(p, q, t, salt, num):
    h = _cube((p + salt) % P)
    h = _cube((h + q + 1709) % P)
    h = _cube((h + t % P + num) % P)
    h = _cube((h + t // P + 2939) % P)
    return _cube((h + p * 7 + q * 13) % P)


def rand(x, y, t, num, stream):
    """[0, 1) per cell, generation, reset count and stream.

    The f_ca hash with one change: its high digit is a permutation of 0 .. 4090 over 4091 generations of one
    cell, so rare events came evenly spaced. Adding the second chain to it breaks that."""
    x, y = np.asarray(x, np.int64), np.asarray(y, np.int64)
    salt = (stream * 1367 + 577) % P
    num = num % P * 911 % P
    h1 = _chain(x, y, int(t), salt, num)
    h2 = _chain(y, x, int(t), (salt + 2053) % P, num)
    return ((h1 + h2) % P * P + h2).astype(F) / F(P * P)


def new_state(n=256, rows=256):
    """The state texture: one texel per cell. R grains, G since toppled + 4096 x (k - 1), B 8 x clock + owed,
    A reset + 2."""
    return np.zeros((rows, n, 4), F)


def size(p):
    w, h = int(p["width"]), int(p["height"])
    n = min(max(int(p["cells"]), 1), w)
    return n, min(max((n * h + w - 1) // w, 1), h)


def rain_of(knob):
    return F(64) * F(knob) * F(knob) * F(knob)


def _tex(tex, n, rows):
    u = (np.arange(n, dtype=F) + F(0.5)) / F(n) + F(0.00001)
    v = (np.arange(rows, dtype=F) + F(0.5)) / F(rows) + F(0.00001)
    uu, vv = np.meshgrid(u, v)
    return g.nearest(np.zeros((1, 1, 4), F) if tex is None else tex, uu, vv)


def _luma(t):
    return F(0.299) * t[..., 0] + F(0.587) * t[..., 1] + F(0.114) * t[..., 2]


def maps_a(rain=None, thr=None, **params):
    """Rain weight and lump size per cell: (rows, n, 4) with R weight, G k."""
    p = {**MAPS_A, **params}
    n, rows = size(p)
    out = new_state(n, rows)
    out[..., 0] = _luma(_tex(rain, n, rows)) if p["src_map"] > 0.5 else 1
    out[..., 1] = 1
    if p["src_thr"] > 0.5:
        out[..., 1] = 1 + np.floor(F(2) * F(p["depth_amt"]) * _luma(_tex(thr, n, rows)) + F(0.5))
    out[..., 3] = 1
    return out


def maps_b(a, mask=None, wind=None, **params):
    """Adds the mask to G (k + 8 inside) and puts the wind in B, A."""
    p = {**MAPS_B, **params}
    n, rows = size(p)
    assert a.shape == (rows, n, 4), (a.shape, n, rows)
    inside = np.ones((rows, n), F)
    if p["src_mask"] > 0.5:
        inside = (_luma(_tex(mask, n, rows)) >= 0.5).astype(F)
    t = _tex(wind, n, rows)
    real = (p["src_wind"] > 0.5) & (np.abs(t[..., 2] - F(0.5)) < 0.25)    # vs_black has B = 0
    out = a.copy()
    out[..., 1] = a[..., 1] + 8 * inside
    wx = np.where(real, F(p["wind_amt"]) * (t[..., 0] - F(0.5)) * F(2) * (F(n) / F(rows)), F(0))      # on screen: the cells are square
    wy = np.where(real, F(p["wind_amt"]) * (t[..., 1] - F(0.5)) * F(2), F(0))
    kk = F(1) / np.maximum(np.maximum(np.abs(wx), np.abs(wy)), F(1))                                 # past 1: shortened, not turned
    for i, v in enumerate((wx, wy)):
        out[..., 2 + i] = np.floor(np.clip(v * kk, -1, 1) * F(1024) + F(0.5)) / F(1024)
    return out


def no_maps(n, rows):
    """The maps with nothing patched and no wind: weight 1, k 1, inside."""
    return maps_b(maps_a(cells=n, width=n, height=rows), cells=n, width=n, height=rows)


def dither(which, gen, n, rows):
    """[0, 1) per cell and generation; a neighbor can compute it from the indices."""
    a, b, c = DITHER[which]
    yy, xx = np.mgrid[0:rows, 0:n]
    return ((xx * a % P + yy * b % P + gen % P * c % P) % P).astype(F) / F(P)


def _from(sent, dy, dx):
    """What the neighbor at (y + dy, x + dx) sent; nothing beyond the edges."""
    q = np.pad(sent, 1)
    return q[1 + dy:q.shape[0] - 1 + dy, 1 + dx:q.shape[1] - 1 + dx]


def part(count, share, unit, d):
    """floor(count x share / unit + d), split as the codebox does it."""
    high = np.floor(count / F(unit))
    low = count - high * F(unit)
    return (high * share + np.floor(low * share / F(unit) + d)).astype(F)


def topple(z, k, inside, wx, wy, gen):
    """One generation: (topplings per side t, grains arriving in each cell)."""
    rows, n = z.shape
    t = np.floor((z + F(0.5)) / (4 * k)) * k * inside
    out = {}
    for name, w in (("wx", wx), ("wy", wy)):
        m = part(t, np.floor(np.abs(w) * F(1024) + F(0.5)), 1024, dither(name, gen, n, rows))
        m = np.minimum(m, t)
        out[name] = np.where(w < 0, -m, m)
    got = (_from(t + out["wx"], 0, -1) + _from(t - out["wx"], 0, 1)
           + _from(t + out["wy"], -1, 0) + _from(t - out["wy"], 1, 0))
    return t, got


def leaked(got, leak, gen):
    rows, n = got.shape
    chance = np.floor(F(0.1) * F(leak) * F(leak) * F(4096) + F(0.5))    # in 4096ths
    return part(got, chance, 4096, dither("leak", gen, n, rows))


def circle_area(r, r2, n, rows):
    """Cells the drop circle covers: counted row by row up to radius 12, then the area cut off by the grid."""
    mx, my = n // 2, rows // 2
    if r <= 12:
        count = 0
        for dy in range(-12, 13):
            if F(dy * dy) <= r2 and 0 <= my + dy < rows:
                half = int(np.floor(np.sqrt(max(r2 - F(dy * dy), F(0)))))
                count += min(n - 1, mx + half) - max(0, mx - half) + 1
        return F(count)

    def seg(d):
        d = F(d)
        return r * r * np.arccos(min(d / r, F(1))) - d * np.sqrt(max(r * r - d * d, F(0))) if r > d else F(0)

    return F(3.14159265359) * r * r - F(2) * seg(n * 0.5) - F(2) * seg(rows * 0.5)


def drops(p, gen, num, weight, n, rows):
    """Grains dropped on each cell in generation `gen`."""
    yy, xx = np.mgrid[0:rows, 0:n]
    r = rand(xx, yy, gen, num, 1)
    amt = F(p["spread_amt"])
    reach = amt * np.sqrt(F(n * n + rows * rows)) * F(0.5)
    reach2 = reach * reach + F(0.25)
    everywhere = amt > F(0.999)
    area = F(n * rows) if everywhere else max(circle_area(reach, reach2, n, rows), F(1))
    landing = everywhere | ((xx - n // 2) ** 2 + (yy - rows // 2) ** 2 <= reach2)
    share = F(rain_of(p["rain_knob"])) / area * np.asarray(weight, F)
    whole = np.floor(share)
    return np.where(landing, whole + (r < share - whole), 0).astype(F)


def start_heights(n, rows, num, sel=0, gen=0):
    """The sand each cell starts with: random, nothing (sel 1), or level at 2 or 3."""
    if sel > 1.5:
        return np.full((rows, n), np.floor(sel + 0.5), F)
    if sel > 0.5:
        return np.zeros((rows, n), F)
    yy, xx = np.mgrid[0:rows, 0:n]
    r = rand(xx, yy, gen, num, 0)
    return np.where(r < F(START_1), F(1), np.where(r < F(START_2), F(2), F(3))).astype(F)


def step(state, maps=None, **params):
    """One pass of the step stage: (rows, n, 4) in, the next state out."""
    p = {**STEP, **params}
    n, rows = size(p)
    tick, num = int(p["tick"]), int(p["reset_num"])
    assert state.shape == (rows, n, 4), (state.shape, n, rows)
    if maps is None:
        maps = no_maps(n, rows)
    z, packed, b, tag = (state[..., i] for i in range(4))
    weight, g_map, wx, wy = (maps[..., i] for i in range(4))
    inside = (g_map >= 8).astype(F)
    k_map = g_map - 8 * inside
    k_old = np.floor(packed / 4096) + 1
    since = packed - 4096 * (k_old - 1)
    old = np.floor(b / 8).astype(np.int64)
    owed_old = (b - 8 * old).astype(np.int64)
    fresh = tag != num + 2
    owed = np.where(old != tick, np.minimum((tick - old) % CLOCK, STAGES), owed_old)
    run = (owed > 0) & ~fresh
    live = inside > 0

    z_next, since_next = z.copy(), since.copy()
    # every cell of a running grid owes the same count; loop over the values only to stay general
    for k_owed in np.unique(owed[run]):
        here = run & (owed == k_owed) & live
        gen = (tick - int(k_owed) + 1) % CLOCK
        t, got = topple(z, k_old, inside, wx, wy, gen)
        got = got - leaked(got, p["leak_amt"], gen)
        nxt = z - 4 * t + got + drops(p, gen, num, weight, n, rows)
        z_next = np.where(here, nxt, z_next)
        aged = np.where(t > 0, F(1), np.where(since > 0, np.minimum(since + 1, 4095), F(0)))
        since_next = np.where(here, aged, since_next)

    # a new lump size scales the sand, running or not
    k_next = np.where(live, k_map, k_old)
    whole_k = np.floor((z_next + F(0.5)) / k_old)
    rest_k = z_next - whole_k * k_old
    scaled = whole_k * k_next + np.floor((2 * rest_k * k_next + k_old + F(0.5)) / (2 * k_old))
    z_next = np.where(k_next != k_old, scaled, z_next)

    # a cell that toppled and has since faded out starts over, once
    decay = F(p["decay_amt"])
    life = np.floor(F(55.4) / max(decay * decay, F(0.000001)))
    spent = np.zeros((rows, n), bool)
    if decay > 0:
        spent = run & live & (since_next > 0) & (since_next - 1 >= life)
    for gen_done in np.unique((tick - owed + 1)[spent] % CLOCK):
        here = spent & ((tick - owed + 1) % CLOCK == gen_done)
        z_next = np.where(here, start_heights(n, rows, num, p["start_sel"], int(gen_done)) * k_next, z_next)
    since_next = np.where(spent, F(0), since_next)

    seed = start_heights(n, rows, num, p["start_sel"]) * k_map
    out = new_state(n, rows)
    out[..., 0] = np.where(fresh, seed, z_next)
    out[..., 1] = np.where(fresh, 4096 * (k_map - 1), since_next + 4096 * (k_next - 1))
    out[..., 2] = 8 * tick + np.where(run, owed - 1, 0)
    out[..., 3] = num + 2
    return out


def frame(state, maps=None, **params):
    """One rendered frame of the loop: the four step stages."""
    for _ in range(STAGES):
        state = step(state, maps, **params)
    return state


def view(state, maps=None, **params):
    """The view stage's two outputs, each (height, width, 4)."""
    p = {**VIEW, **params}
    w, h = int(p["width"]), int(p["height"])
    n, rows = size(p)
    assert state.shape == (rows, n, 4), (state.shape, n, rows)
    if maps is None:
        maps = no_maps(n, rows)
    px, py = np.arange(w)[None, :], np.arange(h)[:, None]
    xi = np.broadcast_to((2 * px + 1) * n // (2 * w), (h, w))
    yi = np.broadcast_to((2 * py + 1) * n // (2 * w), (h, w))
    at = np.clip(yi, 0, rows - 1)
    px_ = state[at, xi]
    shown = (p["bypass_gate"] < 0.5) & (maps[at, xi][..., 1] >= 8)
    since = px_[..., 1] % 4096
    top = 4 * (1 + np.floor(F(2) * F(p["depth_amt"]) + F(0.5)) if p["src_thr"] > 0.5 else 1) - 1
    heights = np.minimum(px_[..., 0], top) / F(top)
    quiet = np.where(since > 0.5, since - 1, F(4095))
    heights = heights * np.power(F(1) - F(0.1) * F(p["decay_amt"]) * F(p["decay_amt"]), quiet, dtype=F)
    trail = np.where(since > 0.5, np.power(max(F(p["trail_keep"]), F(1e-9)), since - 1, dtype=F), F(0))
    outs = []
    for v in (heights, trail):
        v = np.where(shown, v, 0).astype(F)
        outs.append(np.stack([v, v, v, np.ones_like(v)], axis=-1))
    return outs
