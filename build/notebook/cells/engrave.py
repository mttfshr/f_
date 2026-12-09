"""engrave cell adapter: calls tests/modules/engrave/engrave_mirror.py unmodified. Not the Max patch.

The mirror is the whole chain: blur the picture, cut it into tone areas, find each area's line direction, settle the line
phases (one alignment sweep per frame, as the module does), then draw the marks. The slow parts are cached: the blur and
masks while the picture and the area count are unchanged, the line field while its controls are unchanged, and the drawn
frame while nothing it depends on changed. The vecfield inlet and the tone range are not mirrored here."""
import numpy as np
import engrave_mirror as m

SETTLE = 40            # sweeps after which the lines are taken as settled; the module settles in a few seconds
VIEWS = ["print", "ink mask", "across", "along"]
FIELD_KEYS = ("line_angle", "angle_spread", "spacing")
ALIGN_KEYS = ("pitch", "length", "lattice")


def init(ctx):
    return {"pic": None, "lum": None, "masks": None, "field_key": None, "field": None,
            "state": np.zeros(m.STATE_DIM + (4,), np.float32), "sweeps": 0, "align_key": None,
            "draw_key": None, "img": None, "info": ""}


def _key(p, names):
    return tuple(float(p[k]) for k in names)


def step(st, ctx):
    p = ctx.params
    areas = int(round(p["areas"]))
    aspect = 1.0
    pic_key = (hash(ctx.src.tobytes()), areas)
    if st["pic"] != pic_key:
        lum_h = m.pre_blur(ctx.src, aspect, 0.005, 0, True)
        st["lum"] = m.pre_blur(lum_h, aspect, 0.005, 1, False)
        first = m.mask_blur(st["lum"], aspect, areas, 0, True)
        st["masks"] = m.mask_blur(first, aspect, areas, 1, False)
        st["pic"], st["field_key"], st["draw_key"] = pic_key, None, None
    fkey = _key(p, FIELD_KEYS)
    if st["field_key"] != fkey:
        st["field"] = m.field_stage(st["lum"], st["masks"], aspect, areas, float(p["line_angle"]), float(ctx.fixed["bend"]),
                                    spacing=float(p["spacing"]), spread=float(p["angle_spread"]))
        st["field_key"], st["draw_key"] = fkey, None
        st["sweeps"] = min(st["sweeps"], SETTLE // 2)     # the lines re-settle from where they are
    akey = _key(p, ALIGN_KEYS)
    if st["align_key"] != akey:
        st["align_key"], st["sweeps"] = akey, min(st["sweeps"], SETTLE // 2)
    if st["sweeps"] < SETTLE:
        st["state"] = m.align(st["state"], st["field"], ctx.n, ctx.n, float(p["pitch"]),
                              length=float(p["length"]), lattice=float(p["lattice"]))
        st["sweeps"] += 1
        st["draw_key"] = None
    return st


def render(st, ctx):
    p = ctx.params
    dkey = (st["pic"], st["field_key"], st["align_key"], st["sweeps"], p["view"], p["areas"])
    if st["draw_key"] != dkey:
        out = m.draw(st["state"], st["field"], st["lum"], ctx.src, maps=True, pitch=float(p["pitch"]),
                     areas=int(round(p["areas"])), length=float(p["length"]), lattice=float(p["lattice"]),
                     angle_spread=float(p["angle_spread"]))
        v = VIEWS.index(p["view"])
        if v == 0:
            st["img"] = ctx.viz.tex_to_rgb(out[0])
        else:
            plane = out[1] if v == 1 else out[v]
            st["img"] = ctx.viz.tex_to_rgb(np.stack([plane, plane, plane, np.ones_like(plane)], -1))
        st["draw_key"] = dkey
    return st["img"]


def info(st, ctx):
    return "settling %d / %d" % (min(st["sweeps"], SETTLE), SETTLE) if st["sweeps"] < SETTLE else "settled"
