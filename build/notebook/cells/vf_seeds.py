"""vf_seeds cell adapter: runs the whole chain of tests/modules/vf_seeds/vf_seeds_mirror.py. Not the Max patch.
The mark shape (a soft teardrop standing in for the shape inlet) is made here and is not part of the mirror."""
import numpy as np
import vf_seeds_mirror as m

VIEWS = ["color", "mask", "seed coord"]


def init(ctx):
    n = 64
    c = (np.arange(n, dtype=np.float32) + 0.5) / n * 2.0 - 1.0
    x, y = np.meshgrid(c, c)
    half = 0.25 + 0.65 * (x + 1.0) / 2.0
    v = np.clip((1.0 - np.sqrt((x / 0.95) ** 2 + (y / half) ** 2)) * 4.0, 0.0, 1.0)
    shape = np.ones((n, n, 4), np.float32)
    shape[..., :3] = v[..., None]
    return shape


def render(shape, ctx):
    p = ctx.params
    field = ctx.src2
    kw = dict(density=float(p["density"]), jitter=float(p["jitter"]))
    a = m.search_stage(field, m.SALTS_A, **kw)
    b = m.search_stage(field, m.SALTS_B, active_blend=1.0 if p["bomb"] == "on" else 0.0, **kw)
    first, second, coord = m.merge_stage(a[0], a[1], a[2], b[0], b[1], b[2])
    if p["view"] == "seed coord":
        return ctx.viz.tex_to_rgb(coord)
    ranks = [m.render_stage(c, shape, field, drive=ctx.src, size=float(p["size"]), stretch=float(p["stretch"]),
                            strength=float(p["strength"]), color_mode=float(p["color_mode"]))
             for c in (first, second)]
    out = m.composite_stage(ranks[0], ranks[1])
    return ctx.viz.tex_to_rgb(out[VIEWS.index(p["view"])])
