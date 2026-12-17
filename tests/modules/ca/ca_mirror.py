"""float32 NumPy mirror of src/f_ca/codebox_step.gen, codebox_half.gen and codebox_view.gen."""
import numpy as np

import gpu_sim as g

F = np.float32
P = 4091
COMMON = dict(knob_a=0.0, knob_b=0.5, cells=256, src_seed=0, edge_off=0, tick=0,
              reset_num=1, width=256, height=256)
STEP = dict(COMMON, rule_sel=0, density=0.35, seed_sel=0)
HALF = dict(COMMON)
VIEW = dict(cells=256, width=256, height=256, bypass_gate=0, trail_keep=0.9, decay_amt=0.0)
# born, survive: neighbor counts
RULES = {0: ((3,), (2, 3)), 1: ((3, 6), (2, 3)), 2: ((3, 6, 7, 8), (3, 4, 6, 7, 8)),
         3: ((2,), ()), 4: ((3,), (1, 2, 3, 4, 5))}
ISING = 5
FOREST = 6


def _cube(h):
    return (h * h % P) * h % P


def _chain(p, q, t, salt, num):
    h = _cube((p + salt) % P)
    h = _cube((h + q + 1709) % P)
    h = _cube((h + t % P + num) % P)
    h = _cube((h + t // P + 2939) % P)
    return _cube((h + p * 7 + q * 13) % P)


def rand(x, y, t, num, stream):
    """[0, 1) per cell, generation, reset count and stream."""
    x, y = np.asarray(x, np.int64), np.asarray(y, np.int64)
    salt = (stream * 1367 + 577) % P
    num = num * 911 % P
    h1 = _chain(x, y, int(t), salt, num)
    h2 = _chain(y, x, int(t), (salt + 2053) % P, num)
    return (h1 * P + h2).astype(F) / F(P * P)


def new_state(n=256, rows=256):
    """The state texture: one texel per cell."""
    return np.zeros((rows, n, 4), F)


def size(p):
    w, h = int(p["width"]), int(p["height"])
    n = min(max(int(p["cells"]), 1), w)
    return n, min(max((n * h + w - 1) // w, 1), h)


def _pad(a, off, outside):
    if off:
        return np.pad(a, 1, constant_values=F(outside))
    return np.pad(a, 1, mode="wrap")


def counts(packed):
    """G split into (since on, held as it is)."""
    held = np.floor(packed / 4096)
    return packed - 4096 * held, held


def aged(lit, on, packed, restart=False):
    """The next G: `lit` cells count as on for the trail, `on` cells are not empty, `restart` ones are new."""
    since, held = counts(packed)
    since = np.where(lit, F(1), np.where(since > 0, np.minimum(since + 1, 4095), F(0)))
    held = np.where(on, np.where(restart, F(1), np.minimum(held + 1, 4095)), F(0))
    return (since + 4096 * held).astype(F)


def faded(age, keep):
    return np.where(age > 0.5, np.power(max(F(keep), F(1e-9)), age - 1, dtype=F), F(0)).astype(F)


def still(held, amount):
    keep = max(F(1) - F(amount) * F(amount) * F(amount), F(1e-9))
    return np.where(held > 1.5, np.power(keep, held - 1, dtype=F), F(1)).astype(F)


def neighbors4(c, off, outside=0.5):
    q = _pad(c, off, outside)
    return q[1:-1, :-2] + q[1:-1, 2:] + q[:-2, 1:-1] + q[2:, 1:-1]


def life_count(c, off):
    q = (_pad(c, off, 0) > 0.5).astype(np.int32)
    total = sum(np.roll(np.roll(q, dy, 0), dx, 1) for dy in (-1, 0, 1) for dx in (-1, 0, 1))
    return (total - q)[1:-1, 1:-1]


def _luma(tex, n, rows):
    u = (np.arange(n, dtype=F) + F(0.5)) / F(n) + F(0.00001)
    v = (np.arange(rows, dtype=F) + F(0.5)) / F(rows) + F(0.00001)
    uu, vv = np.meshgrid(u, v)
    t = g.nearest(tex, uu, vv)
    return F(0.299) * t[..., 0] + F(0.587) * t[..., 1] + F(0.114) * t[..., 2]


def spin(cell, field, r, temp, off):
    """The heat bath's answer for every cell at once; the caller keeps one color."""
    s = np.where(cell > 0.5, F(1), F(-1))
    nb = F(2) * neighbors4(cell, off) - F(4)
    q = np.clip(F(2) * s * (nb + field) / temp, -60, 60)
    flip = r < F(1) / (F(1) + np.exp(q))
    on = cell > 0.5
    return np.where(flip, ~on, on).astype(F)


def _temp_field(p, tex, n, rows):
    temp = max(F(5) * F(p["knob_a"]), F(0.01))
    luma = _luma(np.zeros((1, 1, 4), F) if tex is None else tex, n, rows)
    field = F(2) * F(p["knob_b"]) - F(1) + (F(2) * luma - F(1) if p["src_seed"] > 0.5 else F(0))
    return temp, field, luma


def _color(n, rows):
    return (np.arange(n)[None, :] + np.arange(rows)[:, None]) % 2


def step(state, tex=None, **params):
    """One pass of the step stage: (rows, n, 4) in, the next state out."""
    p = {**STEP, **params}
    n, rows = size(p)
    rule, tick, num = int(p["rule_sel"]), int(p["tick"]), int(p["reset_num"])
    ising, forest = rule == ISING, rule == FOREST
    assert state.shape == (rows, n, 4), (state.shape, n, rows)
    cell, trail = state[..., 0], state[..., 1]
    moved = np.floor(state[..., 2] / 2) != tick
    fresh = state[..., 3] != num + 2
    yy, xx = np.mgrid[0:rows, 0:n]
    temp, field, luma = _temp_field(p, tex, n, rows)
    r = rand(xx, yy, tick, num, 1)

    if ising:
        ruled = np.where(_color(n, rows) == 0, spin(cell, field, r, temp, p["edge_off"]), cell)
    elif forest:
        burning = cell > 0.75
        tree = (cell > 0.25) & ~burning
        q = _pad(cell, p["edge_off"], 0) > 0.75
        near = q[1:-1, :-2] | q[1:-1, 2:] | q[:-2, 1:-1] | q[2:, 1:-1]
        a, b = F(p["knob_a"]), F(p["knob_b"])
        grown = np.where(r < F(0.001) + F(0.099) * a * a, F(0.5), F(0))
        standing = np.where(near | (r < b * b * b * b * F(0.0005)), F(1), F(0.5))
        ruled = np.where(burning, F(0), np.where(tree, standing, grown))
    else:
        born, keep = RULES[rule]
        count = life_count(cell, p["edge_off"])
        alive = cell > 0.5
        ruled = np.where(alive, np.isin(count, keep), np.isin(count, born)).astype(F)
        a = F(p["knob_a"])
        ruled = np.where(~alive & (r < a * a * a * F(0.01)), F(1), ruled)

    m, f = moved, fresh
    nxt = np.where(m, ruled, cell)
    lit = nxt > (0.75 if forest else 0.5)
    tr = trail if ising else np.where(m, aged(lit, nxt > 0.25, trail, forest & (nxt > 0.75)), trail)
    from_tex = p["seed_sel"] > 0.5 and p["src_seed"] > 0.5
    seed = (luma > 0.5 if from_tex else rand(xx, yy, 0, num, 0) < F(p["density"])).astype(F)
    nxt = np.where(f, seed * F(0.5) if forest else seed, nxt)
    tr = np.where(f, seed * F(4096 if forest else 4097), tr)

    out = new_state(n, rows)
    out[..., 0] = nxt
    out[..., 1] = tr
    out[..., 2] = 2 * tick + (ising & moved & ~fresh)
    out[..., 3] = num + 2
    return out


def half(state, tex=None, **params):
    """One pass of the half stage."""
    p = {**HALF, **params}
    n, rows = size(p)
    assert state.shape == (rows, n, 4), (state.shape, n, rows)
    out = state.copy()
    out[..., 2] = F(2) * np.floor(state[..., 2] / 2)
    owed = (state[..., 2] % 2) > 0.5
    if not owed.any():
        return out
    cell, trail = state[..., 0], state[..., 1]
    yy, xx = np.mgrid[0:rows, 0:n]
    temp, field, _ = _temp_field(p, tex, n, rows)
    r = rand(xx, yy, int(p["tick"]), int(p["reset_num"]), 2)
    nxt = np.where(owed & (_color(n, rows) == 1), spin(cell, field, r, temp, p["edge_off"]), cell)
    out[..., 0] = nxt
    out[..., 1] = np.where(owed, aged(nxt > 0.5, nxt > 0.5, trail), trail)
    return out


def generation(state, tex=None, **params):
    """One frame of the loop: step, then half."""
    p = {**STEP, **params}
    return half(step(state, tex, **p), tex, **{k: v for k, v in p.items() if k in HALF})


def view(state, **params):
    """The view stage's two outputs, each (height, width, 4)."""
    p = {**VIEW, **params}
    w, h = int(p["width"]), int(p["height"])
    n, rows = size(p)
    assert state.shape == (rows, n, 4), (state.shape, n, rows)
    px, py = np.arange(w)[None, :], np.arange(h)[:, None]
    xi = np.broadcast_to((2 * px + 1) * n // (2 * w), (h, w))
    yi = np.broadcast_to((2 * py + 1) * n // (2 * w), (h, w))
    shown = np.full((h, w), p["bypass_gate"] < 0.5)
    px_ = state[np.clip(yi, 0, rows - 1), xi]
    since, held = counts(px_[..., 1])
    outs = []
    for v in (np.where(shown, px_[..., 0] * still(held, p["decay_amt"]), 0),
              np.where(shown, faded(since, p["trail_keep"]), 0)):
        v = v.astype(F)
        outs.append(np.stack([v, v, v, np.ones_like(v)], axis=-1))
    return outs
