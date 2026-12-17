"""
bench_bitfield.py -- tier-2: src/f_bitfield/codebox_bitfield.gen on the GPU against the NumPy mirror
(tasks T004, T005, T007, T008).

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/bitfield/bench_bitfield.py

The codebox reads its size from the width / height Params, so every job sets them to the output size.
Tolerance 1e-5: the values are exact integers and the only rounding is the final division.
"""
GROUP = "regression"
ORDER = 196

import subprocess
import sys
from pathlib import Path

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

from bitfield_mirror import DEFAULTS, bitfield

CODEBOX = REPO / "src" / "f_bitfield" / "codebox_bitfield.gen"
TOL = 1e-5
NAMES = ["XOR", "AND", "OR", "blocks", "two counters", "base digits"]
START = [(0, 255), (0, 255), (0, 255), (5, 7), (1, 255), (3, 255)]


def render(w=256, h=256, tex=None, **params):
    """Run the codebox with every Param pinned; returns (output, mirror's output)."""
    p = {**DEFAULTS, "width": w, "height": h, **params}
    out, r = bc.run_pass(CODEBOX.read_text(), [np.zeros((h, w, 4), np.float32) if tex is None else tex], params=p)
    for e in r["errors"]:
        print(f"      error text: {e}")
    check("status ok", 0 if r["status"] == "ok" else 1, 0)
    check("output captured", 0 if out is not None else 1, 0)
    return out, bitfield(tex=tex, **p)


def test_formulas_match_mirror():
    for sel, (amount, mask) in enumerate(START):
        out, ref = render(formula_sel=sel, num_a=amount, bit_mask=mask, time_step=37)
        check(f"{NAMES[sel]}: not a black frame", 0 if out[..., :3].max() > 0 else 1, 0)
        check(f"{NAMES[sel]}: GPU vs mirror", np.abs(out - ref).max(), TOL)


def test_display_controls():
    for label, extra in [("modulus", dict(mod_n=7)), ("threshold", dict(thresh_at=100)),
                         ("bit plane", dict(bit_show=3)), ("color", dict(color_on=1))]:
        out, ref = render(formula_sel=0, time_step=5, **extra)
        check(f"{label}: GPU vs mirror", np.abs(out - ref).max(), TOL)


def test_large_values():
    for sel, (amount, mask) in enumerate(START):
        out, ref = render(640, 360, formula_sel=sel, num_a=amount, bit_mask=mask, cells=512,
                          time_step=2 ** 20 - 1, mod_n=251)
        check(f"{NAMES[sel]}: GPU vs mirror", np.abs(out - ref).max(), TOL)
    out, ref = render(formula_sel=0, num_a=16)
    check("shift 16: GPU vs mirror", np.abs(out - ref).max(), TOL)


def test_render_size():
    """US2: the same cells at another size, not square."""
    for w, h in [(256, 256), (640, 360)]:
        out, ref = render(w, h, formula_sel=3, num_a=3, bit_mask=7, cells=64)
        check(f"{w}x{h}: GPU vs mirror", np.abs(out - ref).max(), TOL)


def test_typed_formulas():
    """US4: what f_bitfield_formula.js generates compiles and matches. "x ^ y" must equal the menu's XOR; the long
    one (ten bit operators) is compared with plain integers."""
    def typed(src):
        return subprocess.run(["node", str(Path(__file__).with_name("formula.js")), "code", src],
                              capture_output=True, text=True, check=True).stdout

    p = {**DEFAULTS, "width": 256, "height": 256}
    blank = [np.zeros((256, 256, 4), np.float32)]
    out, r = bc.run_pass(typed("x ^ y"), blank, params=p)
    check("typed x ^ y: status ok", 0 if r["status"] == "ok" else 1, 0)
    check("typed x ^ y equals the menu XOR", np.abs(out - bitfield(**p)).max(), TOL)

    src = "(x^y)&(x|y)^(x&y)|(x^3)&(y|5)^(x&y)|(x^y)"
    out, r = bc.run_pass(typed(src), blank, params=p)
    check("long formula: status ok", 0 if r["status"] == "ok" else 1, 0)
    y, x = np.mgrid[0:256, 0:256]
    want = (eval(src, {"x": x, "y": y}) % 256) / 255.0     # Python ranks & above ^ above |, as C does
    check("long formula: GPU vs integers", np.abs(out[..., 0] - want).max(), TOL)


    out, r = bc.run_pass(typed("z >> 8"), blank, params=p)
    check("z: status ok", 0 if r["status"] == "ok" else 1, 0)
    z = sum((((x >> k) & 1) + 2 * ((y >> k) & 1)) * 4 ** k for k in range(8))
    check("z >> 8: GPU vs integers", np.abs(out[..., 0] - (z >> 8) / 255.0).max(), TOL)


def test_texture_offset():
    """US3: a ramp shifts time column by column; a black input changes nothing."""
    ramp = np.zeros((256, 256, 4), np.float32)
    ramp[..., 0] = np.linspace(0, 1, 256, dtype=np.float32)
    for sel, (amount, mask) in enumerate(START):
        out, ref = render(tex=ramp, formula_sel=sel, num_a=amount, bit_mask=mask, cells=64, time_step=9, offset_amt=200)
        check(f"{NAMES[sel]}: GPU vs mirror", np.abs(out - ref).max(), TOL)
    black, _ = render(tex=np.zeros((256, 256, 4), np.float32), formula_sel=0, offset_amt=1024)
    check("black input is no offset", np.abs(black - bitfield(formula_sel=0, width=256, height=256)).max(), TOL)


def test_bypass():
    out, _ = render(bypass_gate=1)
    check("bypass is black", out[..., :3].max(), 0)


def test_cost():
    """Constitution 7: 2 ms at 1080p. Base digits runs both bit loops, so it is the worst case."""
    for sel in (0, 5):
        p = {**DEFAULTS, "width": 1920, "height": 1080, "formula_sel": sel, "num_a": START[sel][0], "color_on": 1}
        r = bc.measure(CODEBOX.read_text(), [np.zeros((1080, 1920, 4), np.float32)], chain=8, params=p)
        check(f"{NAMES[sel]}: status ok", 0 if r["status"] == "ok" else 1, 0)
        if r["gpu_bound"]:
            note(f"{NAMES[sel]} 1080p ms per pass", r["ms_per_pass"])
        else:
            note(f"{NAMES[sel]} 1080p ms per pass (upper bound)", r["ms_per_pass_upper_bound"])


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
