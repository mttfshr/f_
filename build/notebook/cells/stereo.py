"""stereo cell adapter: runs tests/modules/stereo/stereo_mirror.py unmodified (f_stereo). Not the Max patch.

f_stereo is a display warper: it maps the flat input texture onto a rotating sphere and
re-renders it as a circular image via the orthographic/stereographic inverse. Stateless
per frame: one mirror call in render, no state."""
import stereo_mirror as m


def init(ctx):
    return None


def render(state, ctx):
    src = ctx.src
    lon = float(ctx.params["lon"])
    lat = float(ctx.params["lat"])
    spin = float(ctx.params["spin"])
    proj = float(ctx.params["proj"])
    circ = 1.0 if ctx.params["circ"] == "circle" else 0.0
    out = m.stereo(src, lon=lon, lat=lat, spin=spin, proj=proj, circ=circ)
    return ctx.viz.tex_to_rgb(out)
