"""f_crossover -- stage renderer shared by definition.py and the benches.

`codebox_blur.gen` is a template: one stage = one axis of one pass of one ladder level. render_blur() fills the
@@ tokens. Stage K of a level has closed-form pass variance clamp(V - cum, 0, cap) (see the template header).
"""
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
K_HALF = math.sqrt(math.log(2.0) / 2.0) / math.pi
N_PASSES = 7            # stages per level per axis; capacity sum 4 * (4^7 - 1) / 3 = 21844, sigma up to ~147 px


def cum_cap(k):
    return 4.0 * (4.0 ** k - 1.0) / 3.0, 4.0 ** (k + 1)


def render_blur(axis, k, level):
    """axis 0 horizontal, 1 vertical; k the pass index 0..N_PASSES-1; level 1 (sigma_hm) or 2 (the extra sigma)."""
    assert axis in (0, 1) and 0 <= k < N_PASSES and level in (1, 2)
    cum, cap = cum_cap(k)
    text = (HERE / "codebox_blur.gen").read_text()
    # the horizontal pass reads `height` only as a zero term: render_dim sends both sizes to every stage and the
    # module contract wants each declared Param read
    tap = ("vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height)" if axis == 0
           else "vec(norm.x, refl_edge(norm.y + dpx / height))")
    var = "sig_hm * sig_hm" if level == 1 else "sig_ml * sig_ml - sig_hm * sig_hm"
    for tok, val in (("@@KHALF@@", f"{K_HALF:.9f}"), ("@@LEVELVAR@@", var), ("@@CUM@@", f"{cum:.1f}"),
                     ("@@CAP@@", f"{cap:.1f}"), ("@@TAPVEC@@", tap)):
        text = text.replace(tok, val)
    assert "@@" not in text.replace("@@ tokens", "")
    return text
