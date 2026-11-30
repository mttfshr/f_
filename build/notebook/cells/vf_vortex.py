"""vf_vortex cell adapter: renders tests/modules/vf_vortex/vf_vortex_mirror.py unmodified (f_vf_vortex). Not the Max patch.

Stateless one-pass vector field: the module's vortex_pix mirrored by vortex(). Display is
ctx.viz.vec_to_rgb over the encoded f_vecfield texture (R = fx*0.5+0.5, G likewise; 0.5 = zero).
No mod textures in this cell (the mirror's unconnected inlet reads 0,0,0,1), so the *_amt depths
are held at their 0 defaults.
"""
import vf_vortex_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    field = m.vortex(
        ctx.n, ctx.n,
        cx=float(ctx.params["cx"]),
        cy=float(ctx.params["cy"]),
        convergence=float(ctx.params["convergence"]),
        curl=float(ctx.params["curl"]),
        falloff=float(ctx.params["falloff"]),
        bypass=float(ctx.params["bypass"]),
    )
    return ctx.viz.vec_to_rgb(field, float(ctx.params["gain"]))
