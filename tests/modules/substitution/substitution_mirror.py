"""float32 NumPy mirror of src/f_substitution/codebox_substitution.gen, operation for operation."""
import numpy as np

import gpu_sim as g

F = np.float32
DEFAULTS = dict(sub_rule=150, start_sym=0, sub_levels=6, level_step=0, cells=64, time_step=0,
                width=256, height=256, bypass_gate=0)


def _mod(a, n):
    return a - np.floor(a / F(n)) * F(n)


def _bit(v, k):
    return _mod(np.floor(v / np.floor(np.power(F(2), k) + F(0.5))), 2)


def _rule_bit(base, c, k):
    return np.abs(_bit(base, k) - np.abs(_bit(c, k) - _bit(c, k + F(1))))


def _flat(base, c):
    differ = sum(np.abs(_rule_bit(base, c, F(k)) - _rule_bit(base, c, F(k + 4))) for k in range(4))
    return differ < 0.5


def cell_index(p):
    w, h = int(p["width"]), int(p["height"])
    n = F(min(max(int(p["cells"]), 1), min(w, 512)))
    nx, ny, _, _ = g.grid(h, w)
    px, py = np.floor(nx * F(w)), np.floor(ny * F(h))
    xi = np.floor(((F(2) * px + F(1)) * n + F(0.5)) / F(2 * w))
    yi = np.floor(((F(2) * py + F(1)) * n + F(0.5)) / F(2 * w))
    return xi, yi


def symbols(**params):
    """Each pixel's symbol, 0 or 1."""
    p = {**DEFAULTS, **params}
    xi, yi = cell_index(p)
    rule, step, steps = F(int(p["sub_rule"])), F(int(p["level_step"])), F(int(p["time_step"]))
    n_levels = min(max(int(p["sub_levels"]), 1), 9)
    s = np.full(xi.shape, F(1 if p["start_sym"] > 0.5 else 0), F)
    for i in range(n_levels):
        lv = F(n_levels - 1 - i)
        size = np.floor(np.power(F(2), lv) + F(0.5))
        q = _mod(np.floor(xi / size), 2) + F(2) * _mod(np.floor(yi / size), 2)
        base = _mod(rule + lv * step, 256)
        c = _mod(np.floor(steps / size), 256)
        if c > 0.5 and _flat(base, c):
            c = _mod(c + F(1), 256)
        s = _rule_bit(base, c, F(4) * s + q)
    return s


def substitution(**params):
    """The output, (H, W, 4) float32."""
    p = {**DEFAULTS, **params}
    s = symbols(**p) * F(0 if p["bypass_gate"] > 0.5 else 1)
    return np.stack([s, s, s, np.ones_like(s)], axis=-1)
