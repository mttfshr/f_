"""bitfield cell adapter: calls tests/modules/bitfield/bitfield_mirror.py unmodified (f_bitfield). Not the Max patch.

Class G: integer arithmetic on the pixel cell and a frame clock; no input is patched in.
"""
import bitfield_mirror as m

FORMULAS = ["XOR", "AND", "OR", "Blocks", "Two counters", "Base digits"]


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.bitfield(
        formula_sel=FORMULAS.index(p["formula"]),
        num_a=int(p["amount"]),
        bit_mask=int(p["mask"]),
        cells=int(p["cells"]),
        time_step=int(ctx.t * p["speed"]),
        mod_n=int(p["wrap"]),
        bit_show=int(p["bit"]),
        color_on=int(p["color"] == "on"),
        width=ctx.n,
        height=ctx.n,
    )
    return ctx.viz.tex_to_rgb(out)
