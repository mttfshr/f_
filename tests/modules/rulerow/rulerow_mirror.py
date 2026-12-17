"""float32 NumPy mirror of src/f_rulerow/codebox_step.gen and codebox_view.gen."""
import numpy as np

import gpu_sim as g

F = np.float32
S = 512
STEP = dict(row_rule=30, cells=256, tick=0, reset_num=1, spark_num=0, seed_sel=0, src_seed=0, edge_off=0)
VIEW = dict(cells=256, width=256, height=256, bypass_gate=0)


def _mod(a, m):
    a, m = np.asarray(a, F), F(m)
    r = a - np.floor(a / m) * m
    r = np.where(r >= m, r - m, r)
    return np.where(r < 0, r + m, r).astype(F)


def seed_bits(x, num):
    """The random seed row's cells for columns x."""
    x = np.asarray(x, F)
    h = _mod(x + _mod(F(num) * F(1367), 4093) + F(1), 4093)
    h = _mod(h * h + F(1741), 4093)
    h = _mod(h * h + _mod(x * F(577) + F(101), 4093), 4093)
    h = _mod(h * h + F(3217), 4093)
    return (h < 2046).astype(F)


def new_row(row, rule, n, edge_off=0):
    """The row (512 values) that follows `row`."""
    xi = np.arange(S)
    lx, rx = xi - 1, xi + 1
    left = row[np.clip(np.where(lx < 0, n - 1, lx), 0, S - 1)]
    right = row[np.clip(np.where(rx >= n, 0, rx), 0, S - 1)]
    if edge_off:
        left = np.where(lx < 0, F(0), left)
        right = np.where(rx >= n, F(0), right)
    idx = 4 * (left > 0.5) + 2 * (row > 0.5) + (right > 0.5)
    return np.where(xi < n, (rule >> idx) & 1, 0).astype(F)


def new_state():
    return np.zeros((S, S, 4), F)


def texture_bits(tex, n):
    """The cells the texture seed switches on: its middle row, luma above 0.5."""
    u = (np.arange(S, dtype=F) + F(0.5)) / F(n) + F(0.00001)
    t = g.nearest(tex, u, F(0.50001))
    luma = F(0.299) * t[..., 0] + F(0.587) * t[..., 1] + F(0.114) * t[..., 2]
    return ((luma > 0.5) & (np.arange(S) < n)).astype(F)


def step(state, tex=None, **params):
    """One pass of the step stage: (512, 512, 4) in, the next state out."""
    p = {**STEP, **params}
    rule = min(max(int(p["row_rule"]), 0), 255)
    n = min(max(int(p["cells"]), 1), S)
    mid = n // 2
    tick, tag, spark = F(int(p["tick"])), F(int(p["reset_num"]) + 2), F(int(p["spark_num"]))

    cell = state[..., 0]
    shifted = np.empty((S, S), F)
    shifted[:-1] = cell[1:]
    shifted[-1] = new_row(cell[-1], rule, n, p["edge_off"])
    nxt = np.where(state[..., 1] != tick, shifted, cell)
    x = np.arange(S)
    from_tex = int(p["seed_sel"]) == 2 and p["src_seed"] > 0.5
    lit = texture_bits(tex, n) if from_tex else (x == mid).astype(F)
    if state[-1, 0, 2] != spark:
        nxt[-1] = np.where(lit > 0.5, F(1) - nxt[-1], nxt[-1])

    bits = seed_bits(x, int(p["reset_num"])) if int(p["seed_sel"]) == 1 else lit
    seeded = np.zeros((S, S), F)
    seeded[-1] = np.where(x < n, bits, 0)
    nxt = np.where(state[..., 3] != tag, seeded, nxt)

    out = np.empty((S, S, 4), F)
    out[..., 0] = nxt
    out[..., 1], out[..., 2], out[..., 3] = tick, spark, tag
    return out


def view(state, **params):
    """The view stage's output, (height, width, 4)."""
    p = {**VIEW, **params}
    w, h = int(p["width"]), int(p["height"])
    n = F(min(max(int(p["cells"]), 1), min(w, S)))
    nx, ny, _, _ = g.grid(h, w)
    px, py = np.floor(nx * F(w)), np.floor(ny * F(h))
    from_bottom = F(h - 1) - py
    xi = np.floor(((F(2) * px + F(1)) * n + F(0.5)) / F(2 * w)).astype(int)
    up = np.floor(((F(2) * from_bottom + F(1)) * n + F(0.5)) / F(2 * w)).astype(int)
    v = state[np.clip(S - 1 - up, 0, S - 1), xi, 0]
    v = np.where((up < S) & (p["bypass_gate"] < 0.5), v > 0.5, False).astype(F)
    return np.stack([v, v, v, np.ones_like(v)], axis=-1)
