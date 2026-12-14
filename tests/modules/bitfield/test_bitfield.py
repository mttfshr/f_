"""
test_bitfield.py -- tier-1 check of the f_bitfield mirror against an independent reference.

Ground truth: the spec's formulas written with Python's own integer operators (^ & | >> %), no
floats and no bit loops. The mirror follows the codebox's float32 arithmetic, so agreement says
that arithmetic is exact. Tolerance 1e-6: integers are exact, only the final division rounds.
"""
import sys

import numpy as np

from harness import check, run  # noqa: E402
from bitfield_mirror import DEFAULTS, bitfield  # noqa: E402

NAMES = ["XOR", "AND", "OR", "blocks", "two counters", "base digits"]
START = [(0, 255), (0, 255), (0, 255), (5, 7), (1, 255), (3, 255)]


def reference(**params):
    """Pure integers, one cell at a time."""
    p = {**DEFAULTS, **params}
    sel, amount, mask, steps = (int(p[k]) for k in ("formula_sel", "num_a", "bit_mask", "time_step"))
    w, h = int(p["width"]), int(p["height"])
    cells = min(max(int(p["cells"]), 1), min(w, 512))
    n = int(p["mod_n"]) if p["mod_n"] > 1 else 256
    out = np.ones((h, w, 4), np.float32)
    seen = {}
    for py in range(h):
        y = (2 * py + 1) * cells // (2 * w)          # the cell holding this pixel's center
        for px in range(w):
            x = (2 * px + 1) * cells // (2 * w)
            if (x, y) not in seen:
                if sel == 0:
                    v = (x ^ (y >> min(amount, 16))) & mask
                elif sel == 1:
                    v = (x & (y >> min(amount, 16))) & mask
                elif sel == 2:
                    v = (x | (y >> min(amount, 16))) & mask
                elif sel == 3:
                    k = ((x >> min(amount, 16)) ^ (y >> min(amount, 16))) & mask
                    v = (x * (1 + k)) % 256
                elif sel == 4:
                    t = y * cells + x + steps * cells     # the whole counter, however large
                    v = ((t % 256) ^ (t % (256 - min(max(amount, 1), 254)))) & mask
                else:
                    base, a, b, place, v = min(max(amount, 2), 16), x, y, 1, 0
                    while a or b:
                        v += place * ((a % base + b % base) % base)
                        a, b, place = a // base, b // base, place * base
                    v &= mask
                v = (v + (0 if sel == 4 else steps)) % n
                rgb = []
                for c in range(3):
                    u = (v + c * (n // 3 if p["color_on"] else 0)) % n
                    s = u / (n - 1)
                    if p["thresh_at"] > 0:
                        s = float(u < p["thresh_at"])
                    if p["bit_show"] > 0:
                        s = float((u >> (int(p["bit_show"]) - 1)) & 1)
                    rgb.append(0.0 if p["bypass_gate"] else s)
                seen[(x, y)] = rgb
            out[py, px, :3] = seen[(x, y)]
    return out


def diff(**params):
    return float(np.abs(bitfield(**params) - reference(**params)).max())


def test_starting_values():
    for sel, (amount, mask) in enumerate(START):
        check(NAMES[sel], diff(formula_sel=sel, num_a=amount, bit_mask=mask), 1e-6)


def test_random_numbers():
    rng = np.random.default_rng(1)
    for sel in range(6):
        worst = 0.0
        for _ in range(12):
            w, h = int(rng.integers(40, 200)), int(rng.integers(30, 120))
            worst = max(worst, diff(
                formula_sel=sel, num_a=int(rng.integers(0, 20)), bit_mask=int(rng.integers(0, 256)),
                width=w, height=h, cells=int(rng.integers(1, 200)),
                time_step=int(rng.integers(0, 2 ** 20)), mod_n=int(rng.integers(0, 257)),
                thresh_at=int(rng.integers(0, 256)) * int(rng.integers(0, 2)),
                bit_show=int(rng.integers(0, 9)) * int(rng.integers(0, 2)), color_on=int(rng.integers(0, 2))))
        check(f"{NAMES[sel]}, 12 random settings", worst, 1e-6)


def test_large_values():
    for sel, (amount, mask) in enumerate(START):
        check(f"{NAMES[sel]}, 512 cells, last step", diff(
            formula_sel=sel, num_a=amount, bit_mask=mask, width=640, height=360, cells=512,
            time_step=2 ** 20 - 1, mod_n=251), 1e-6)


def test_texture_offset():
    """US3: black adds nothing; a tone adds that fraction of the amount, which is the same as a later clock."""
    black = np.zeros((64, 64, 4), np.float32)
    white = np.ones((64, 64, 4), np.float32)
    ramp = np.zeros((64, 64, 4), np.float32)
    ramp[..., 0] = np.linspace(0, 1, 64, dtype=np.float32)
    for sel, (amount, mask) in enumerate(START):
        p = dict(formula_sel=sel, num_a=amount, bit_mask=mask, width=64, height=64, cells=16, time_step=9, mod_n=7)
        check(f"{NAMES[sel]}: black is no inlet", np.abs(bitfield(tex=black, **p) - bitfield(**p)).max(), 0)
        later = reference(**{**p, "time_step": 9 + 40})
        check(f"{NAMES[sel]}: white is 40 steps later", np.abs(bitfield(tex=white, offset_amt=40, **p) - later).max(), 1e-6)
        out = bitfield(tex=ramp, offset_amt=40, **p)
        worst = 0.0
        for cell in range(16):                     # each column of cells reads the ramp at its center
            tone = float(ramp[0, min((2 * cell + 1) * 64 // 32, 63), 0])
            want = reference(**{**p, "time_step": 9 + int(np.floor(np.float32(tone) * np.float32(40) + np.float32(0.5)))})
            cols = slice(cell * 4, cell * 4 + 4)
            worst = max(worst, float(np.abs(out[:, cols] - want[:, cols]).max()))
        check(f"{NAMES[sel]}: a ramp shifts each column by its own tone", worst, 1e-6)


def test_bypass_is_black():
    out = bitfield(bypass_gate=1, width=64, height=64)
    check("bypassed color", float(out[..., :3].max()), 0)
    check("bypassed alpha is 1", float(np.abs(out[..., 3] - 1).max()), 0)


def test_mutation_is_caught():
    """The comparison can fail: AND's output is not XOR's."""
    wrong = np.abs(bitfield(formula_sel=1, width=64, height=64) - reference(formula_sel=0, width=64, height=64)).max()
    check("a swapped operator is visible (0 = yes)", 0 if wrong > 0.1 else 1, 0)


if __name__ == "__main__":
    sys.exit(run(globals()))
