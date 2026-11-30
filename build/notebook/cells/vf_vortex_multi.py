"""vf_vortex_multi cell adapter: steps tests/modules/vf_vortex_multi/vf_vortex_multi_mirror.py unmodified.
Class G, stateless generator: one call per frame, three-site additive vortex field, f_vecfield encoding."""
import vf_vortex_multi_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = ctx.params
    out = m.vortex_multi(
        None, None, None, None,
        h=ctx.n, w=ctx.n,
        s1_conv=float(p["s1_conv"]), s1_curl=float(p["s1_curl"]),
        s2_cx=float(p["s2_cx"]), s2_conv=float(p["s2_conv"]), s2_curl=float(p["s2_curl"]),
        s3_conv=float(p["s3_conv"]), s3_curl=float(p["s3_curl"]),
        falloff=float(p["falloff"]),
    )
    return ctx.viz.vec_to_rgb(out, 1.0)
