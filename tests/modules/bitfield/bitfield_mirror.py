"""float32 NumPy mirror of src/f_bitfield/codebox_bitfield.gen, operation for operation."""
import numpy as np

import gpu_sim as g

F = np.float32
DEFAULTS = dict(formula_sel=0, num_a=0, bit_mask=255, cells=256, time_step=0, mod_n=0, thresh_at=0,
                bit_show=0, color_on=0, width=256, height=256, bypass_gate=0)


def _mod(a, n):
    """GenExpr mod() for non-negative a."""
    return a - np.floor(a / F(n)) * F(n)


def _imod(a, n):
    return a - F(n) * np.floor((a + F(0.5)) / F(n))


def _bits(a, b, m, op):
    r = np.zeros_like(a)
    for k in range(8):
        p = F(2 ** k)
        ba, bb = _mod(np.floor(a / p), 2), _mod(np.floor(b / p), 2)
        v = np.abs(ba - bb) if op < 0.5 else (ba * bb if op < 1.5 else np.maximum(ba, bb))
        r = r + p * v * _mod(np.floor(F(m) / p), 2)
    return r


def _digits(x, y, base):
    r, p = np.zeros_like(x), F(1)
    for _ in range(8):
        d = _imod(np.floor((x + F(0.5)) / p), base) + _imod(np.floor((y + F(0.5)) / p), base)
        r = r + p * _imod(d, base)
        p = p * F(base)
    return r


def _shade(c, n, thresh, bit_show, bit_div):
    r = c / F(n - 1)
    if thresh > 0.5:
        r = (c < F(thresh)).astype(F)
    if bit_show > 0.5:
        r = _mod(np.floor(c / F(bit_div)), 2)
    return r


def cell_index(params):
    """Integer cell of every pixel, as the codebox computes it."""
    p = {**DEFAULTS, **params}
    w, h = int(p["width"]), int(p["height"])
    n = F(min(max(int(p["cells"]), 1), min(w, 512)))
    nx, ny, _, _ = g.grid(h, w)
    px, py = np.floor(nx * F(w)), np.floor(ny * F(h))
    xi = np.floor(((F(2) * px + F(1)) * n + F(0.5)) / F(2 * w))
    yi = np.floor(((F(2) * py + F(1)) * n + F(0.5)) / F(2 * w))
    return xi, yi, int(n)


def bitfield(**params):
    """The output, (H, W, 4) float32, as written to a float32 texture."""
    p = {**DEFAULTS, **params}
    sel, amount, mask, steps = (int(p[k]) for k in ("formula_sel", "num_a", "bit_mask", "time_step"))
    xi, yi, n_cells = cell_index(p)
    div_a = F(2 ** min(max(amount, 0), 16))
    period = 256 - min(max(amount, 1), 254)
    base = min(max(amount, 2), 16)

    a, b, op = xi, np.floor(yi / div_a), sel
    if sel > 2.5:
        a, b, op = np.floor(xi / div_a), np.floor(yi / div_a), 0
    if sel > 3.5:
        ras = yi * F(n_cells) + xi
        a = _imod(ras + _imod(F(steps), 256) * F(n_cells), 256)
        b = _imod(ras + _imod(F(steps), period) * F(n_cells), period)
    if sel > 4.5:
        a, b, op = _digits(xi, yi, base), np.full_like(xi, 255), 1
    v = _bits(a, b, mask, op)
    if sel == 3:
        v = _mod(xi * (F(1) + v), 256)

    n = int(p["mod_n"]) if p["mod_n"] > 1.5 else 256
    v = _imod(v + F(steps) * F(0 if sel == 4 else 1), n)

    spread = F(n // 3) * F(1 if p["color_on"] > 0.5 else 0)
    bit_div = F(2.0 ** (int(p["bit_show"]) - 1))
    out = np.ones(xi.shape + (4,), F)
    for c in range(3):
        out[..., c] = _shade(_imod(v + F(c) * spread, n), n, p["thresh_at"], p["bit_show"], bit_div)
    if p["bypass_gate"]:
        out[..., :3] = 0
    return out
