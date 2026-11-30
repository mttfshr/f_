"""tf_hatch cell adapter: renders tests/modules/tf_hatch/tf_hatch_mirror.py unmodified
(streaked streamline hatching from a tensor texture). Not the Max patch.

The mirror's `chain` does the whole module: decode + presence (E1), the streamline march
with procedural blob impulses (E2), normalize/style/encode (E3). The stroke-texture inlet
and its prefilter are not offered here: the notebook sources have no image texture wired
to this cell, so the default blob-noise path is used.
"""
import tf_hatch_mirror as m


def render(state, ctx):
    tex = ctx.src
    density = float(ctx.params["density"])
    n_steps = int(ctx.params["steps"])
    fill = m.fill_from_density(density)
    out0, _out1 = m.chain(
        tex,
        angle_offset=float(ctx.params["angle"]),
        n_steps=n_steps,
        length=float(ctx.params["length"]),
        grain=float(ctx.params["grain"]),
        persist="mix",
        contrast=float(ctx.params["contrast"]),
        line=float(ctx.params["line"]),
        coh_floor=float(ctx.params["cohfloor"]),
        seed=int(ctx.seed),
        fill=fill,
        noise="blobs",
        prefilter=1,  # no texture inlet: the pre-stage applies only to textures
    )
    return ctx.viz.tex_to_rgb(out0)


def init(ctx):
    return None  # stateless: stage_e1..e3 are pure per-frame functions of ctx.src
