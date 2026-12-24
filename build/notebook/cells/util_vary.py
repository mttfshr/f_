"""util_vary cell adapter: tests/modules/f_util_vary/vary_mirror.py unmodified (f_util_vary).  Not the Max patch.

One control, `turn`, goes to eight destinations, each with a row in the module's table; the eight bars and traces are what the eight outlets
send.  The module changes no pictures: the bars stand in for eight modules, and the roll every two seconds is this page's.
"""
import numpy as np

import plot
import vary_mirror as m

MODES, SIGNS = {"new draw": "u", "drunk": "d"}, {"both ways": "bi", "up": "up", "down": "down"}
AMOUNT, WOBBLE = 50, 40                 # each row's own percentages, which the sliders scale


def init(ctx):
    rows = [m.Row(o, "turn", -1, 1, AMOUNT, 100, WOBBLE, "g1") for o in range(1, 9)]
    v = m.Vary(rows, ctx.seed, {"g1": 0})
    v.base["turn"] = 0.
    return {"vary": v, "past": [], "hue": ctx.viz.hsv_to_rgb(np.arange(8) / 8, np.full(8, .55), np.full(8, .95)), "first": True}


def step(st, ctx):
    v, p = st["vary"], ctx.params
    v.base["turn"], v.corr["g1"] = p["base"], p["corr"]
    v.amount, v.wobble, v.slew = p["amount"], p["wobble"], p["slew"]
    for r in v.rows:
        r.mode, r.sign = MODES[p["mode"]], SIGNS[p["sign"]]
    if st["first"]:                     # the first draw again, now that the settings are in
        v.reseed(ctx.seed)
        st["first"] = False
    elif ctx.event == "roll" or ctx.t % ctx.fixed["every"] == 0:
        v.roll()
    v.tick(1000 / 60)
    st["past"] = (st["past"] + [[v.value(r) for r in v.rows]])[-(ctx.n - 16):]
    return st


def render(st, ctx):
    n, now, base = ctx.n, st["past"][-1], ctx.params["base"]
    img, cell, turn = np.full((n, n, 3), plot.BACK), n // 4, np.radians(80)
    for i in range(8):
        y, x = i // 4 * cell, i % 4 * cell
        box = img[y:y + cell, x:x + cell]
        plot.bar(box, cell / 2, cell / 2, base * turn, cell * .38, cell * .1, (.4, .4, .46), .5)
        plot.bar(box, cell / 2, cell / 2, now[i] * turn, cell * .38, cell * .1, st["hue"][i])
    low = img[n // 2 + 6:n - 8, 8:n - 8]
    low[:] = .11
    plot.curve(low, np.full(low.shape[1], base), (.4, .4, .46), -1, 1, .4)
    for i, v in enumerate(np.array(st["past"]).T):
        plot.curve(low, v, st["hue"][i], -1, 1, .6)
    return plot.finish(img)


def info(st, ctx):
    return "sent: " + " ".join("%.2f" % v for v in st["past"][-1]) if st["past"] else ""
