"""ngon cell adapter: calls tests/modules/ngon/ngon_mirror.py unmodified (kaleidoscope fold).

Each pixel's coordinate is folded across two mirror lines (angle 0 and pi/n_mirrors)
by up to 32 alternating reflections, then the source is sampled there, giving a frame
with 2*n_mirrors-fold symmetry. Bypass stays at the mirror default (0), matching
the module's neutral setting: never offered as a control.
"""
import ngon_mirror as m

import gpu_sim as g  # noqa: F401  (imported by the mirror; keeps the flat bundle shape clear)


def init(ctx):
    return None


def render(state, ctx):
    src = ctx.src
    n = ctx.n
    if src.shape[0] != n or src.shape[1] != n:
        # Sample the incoming texture over the square grid at the cell size.
        nx, ny, _, _ = g.grid(n, n)
        src = g.sample(src, nx, ny)
    out = m.ngon(
        src,
        n_mirrors=float(ctx.params["n_mirrors"]),
        rotation=float(ctx.params["rotation"]),
        scale=float(ctx.params["scale"]),
    )
    return ctx.viz.tex_to_rgb(out)
