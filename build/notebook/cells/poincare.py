"""poincare cell adapter: renders tests/modules/poincare/poincare_mirror.py unmodified. Not the Max patch.

f_poincare folds a Poincare disk with the symmetry group of the {p,q} regular tiling: each screen
point is repeatedly inverted in the tiling's edge circles, and the settled position is drawn as a UV
tile (R = u, G = v, B = u v). The mirror's `render` runs the whole codebox pipeline (mode A = whole
p-circle tile, mode B = wedge-fold sliver, camera, rim fade).
"""
import poincare_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    p = float(ctx.params["p"])
    q = float(ctx.params["q"])
    nx, ny = m.norm_grid(ctx.n, ctx.n)
    rgb, settled, rr = m.render(
        nx, ny,
        mode=ctx.params["mode"] == "b",
        p=p, q=q,
        tile_scale=float(ctx.params["tile_scale"]),
        iters=int(ctx.params["iters"]),
        rim_fade=float(ctx.params["rim_fade"]),
        cam_x=float(ctx.params["cam_x"]),
        cam_y=float(ctx.params["cam_y"]),
        rot=0.0,
    )
    return (rgb * 255.0).astype("uint8")
