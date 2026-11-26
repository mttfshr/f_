"""f_crossover -- stage renderer shared by definition.py and the benches.

`codebox_blur.gen` is a template: one stage = one axis of one pass of one ladder level. render_blur() fills the
@@ tokens. Stage J of a level does two cascade passes with closed-form variances (see the template header) (see the template header).
"""
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
K_HALF = math.sqrt(math.log(2.0) / 2.0) / math.pi
N_STAGES = 3            # blur pix per level per axis; each does two cascade passes (passes 2J and 2J + 1)
N_PASSES = 2 * N_STAGES  # 6 cascade passes: capacity sum 4 * (4^6 - 1) / 3 = 5460, sigma up to ~74 px (5 cycles at 1920 wide)


def cum_caps(j):
    """Stage j covers passes 2j, 2j + 1: the variance used before it, and the two passes' capacities."""
    k = 2 * j
    return 4.0 * (4.0 ** k - 1.0) / 3.0, 4.0 ** (k + 1), 4.0 ** (k + 2)


def render_blur(axis, j, level):
    """axis 0 horizontal, 1 vertical; j the stage index 0..N_STAGES-1; level 1 (sigma_hm) or 2 (the extra sigma)."""
    assert axis in (0, 1) and 0 <= j < N_STAGES and level in (1, 2)
    cum, capa, capb = cum_caps(j)
    text = (HERE / "codebox_blur.gen").read_text()
    # the horizontal pass reads `height` only as a zero term: render_dim sends both sizes to every stage and the
    # module contract wants each declared Param read
    tap = ("vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height)" if axis == 0
           else "vec(norm.x, refl_edge(norm.y + dpx / height))")
    var = "sig_hm * sig_hm" if level == 1 else "sig_ml * sig_ml - sig_hm * sig_hm"
    for tok, val in (("@@KHALF@@", f"{K_HALF:.9f}"), ("@@LEVELVAR@@", var), ("@@CUM@@", f"{cum:.1f}"),
                     ("@@CAPA@@", f"{capa:.1f}"), ("@@CAPB@@", f"{capb:.1f}"), ("@@TAPVEC@@", tap)):
        text = text.replace(tok, val)
    assert "@@" not in text.replace("@@ tokens", "")
    return text
