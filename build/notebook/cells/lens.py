"""lens cell adapter: calls tests/modules/lens/lens_mirror.py unmodified (f_lens).

The module is two gpu_sim stages in series (lens_chain): radial distortion, chromatic
aberration, transmission/vignette, ghost images, then a luma-gated halation glow.
Class P: stateless per-frame processor, no texture modulation inlets fed (all *_mod at
0 model unconnected inlets, the module's default operating point).
"""
import lens_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    src = ctx.src if ctx.src is not None else m.g.texture(ctx.n, ctx.n)
    p = ctx.params
    out = m.lens_chain(
        src,
        aberration=float(p["aberration"]),
        distortion=float(p["distortion"]),
        transmission=float(p["transmission"]),
        ghost=float(p["ghost"]),
        ghost_count=round(float(ctx.fixed["ghost_count"])),
        ghost_spacing=float(ctx.fixed["ghost_spacing"]),
        halation=float(p["halation"]),
        halation_threshold=float(p["halation_threshold"]),
    )
    return ctx.viz.tex_to_rgb(out)
