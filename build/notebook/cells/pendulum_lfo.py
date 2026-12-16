"""pendulum_lfo cell adapter: steps tests/modules/f_pendulum_lfo/pendulum_lfo_mirror.py unmodified (f_pendulum_lfo). Not the Max patch.

The module's engine at one display frame (1/60 s) per step: a double pendulum, four outputs (angle 1, angle 2, speed 1, speed 2)
after the window, drawn as the pendulum with a trail of its tip and a trace of the four values. Energy sets the start at Reseed,
as the module's Energy dial sets its start. `twin` adds a second pendulum started 0.000001 degree away from the first: the two
agree for a while and then part. The module's textures and list are not shown; the traces are what its outlets carry.
"""
import numpy as np
import pendulum_lfo_mirror as m

HIST = 128           # trace samples, one every 3 frames (50 ms), as the module's display
TRAIL = 70
COL = {"a1": (60, 200, 190), "a2": (245, 150, 50), "s1": (200, 200, 215), "s2": (225, 110, 190), "twin": (130, 130, 150)}


def init(ctx):
    th = m.energy_to_theta(float(ctx.params["energy"]))
    main = m.Engine(th, th)
    twin = m.Engine(th + 1e-6 / m.DEG, th)
    return {"main": main, "twin": twin, "acc_t": 0, "hist": [], "thist": [], "trail": [], "ttrail": []}


def _tip(y, cx, cy, L):
    x1, y1 = cx + L * np.sin(y[0]), cy + L * np.cos(y[0])
    return x1, y1, x1 + L * np.sin(y[1]), y1 + L * np.cos(y[1])


def step(state, ctx):
    p = ctx.params
    speed = float(p["speed"])
    for k in ("main", "twin"):
        state[k].tick(1.0 / 60.0, speed)
    wr = p["map"] == "Wrapped"
    kw = dict(wrapped=wr, depth=float(p["depth"]), offset=float(p["offset"]), bipolar=p["bipolar"] == "Bi")
    if ctx.t % 3 == 0:
        state["hist"].append(state["main"].out(**kw)); state["hist"] = state["hist"][-HIST:]
        state["thist"].append(state["twin"].out(**kw)); state["thist"] = state["thist"][-HIST:]
    state["kw"] = kw
    state["trail"].append(state["main"].y[:2]); state["trail"] = state["trail"][-TRAIL:]
    state["ttrail"].append(state["twin"].y[:2]); state["ttrail"] = state["ttrail"][-TRAIL:]
    return state


def _dot(img, x, y, c, r=1):
    xi, yi = int(round(x)), int(round(y))
    h, w = img.shape[:2]
    img[max(0, yi - r):min(h, yi + r + 1), max(0, xi - r):min(w, xi + r + 1)] = c


def _line(img, x0, y0, x1, y1, c, r=0):
    n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
    for i in range(n + 1):
        t = i / max(n, 1)
        _dot(img, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, c, r)


def _draw_pendulum(img, y, cx, cy, L, c1, c2):
    x1, y1, x2, y2 = _tip(y, cx, cy, L)
    _line(img, cx, cy, x1, y1, c1)
    _line(img, x1, y1, x2, y2, c2)
    _dot(img, cx, cy, (230, 230, 230), 2)
    _dot(img, x1, y1, c1, 2)
    _dot(img, x2, y2, c2, 3)


def render(state, ctx):
    n = ctx.n
    img = np.full((n, n, 3), 18, np.uint8)
    ph = int(n * 0.58)
    cx, cy, L = n / 2.0, ph / 2.0, (min(n, ph) / 2.0 - 6) / 2.0
    twin_on = ctx.params["twin"] == "On"
    for trail, base in ((state["ttrail"], COL["twin"]), (state["trail"], COL["a2"])):
        if trail is state["ttrail"] and not twin_on:
            continue
        for i, y in enumerate(trail):
            f = 0.15 + 0.85 * (i + 1) / len(trail)
            _dot(img, *_tip(y, cx, cy, L)[2:], tuple(int(f * v + (1 - f) * 18) for v in base), 0)
    if twin_on:
        _draw_pendulum(img, state["twin"].y, cx, cy, L, (95, 95, 115), COL["twin"])
    _draw_pendulum(img, state["main"].y, cx, cy, L, COL["a1"], COL["a2"])
    # traces of the four values over the last HIST samples, in the lower part; range 0..1 or -1..1 from the window's own range
    top, bot = ph + 6, n - 4
    img[ph + 2:ph + 3, :] = 40
    bip = state.get("kw", {}).get("bipolar", False)
    lo, hi = (-1.0, 1.0) if bip else (0.0, 1.0)
    hist = state["hist"]
    if hist:
        xs = np.linspace(2, n - 3, HIST)[-len(hist):]
        for k, key in enumerate(("a1", "a2", "s1", "s2")):
            col = COL[key]
            pts = [(xs[i], bot - (hist[i][k] - lo) / (hi - lo) * (bot - top)) for i in range(len(hist))]
            for (xa, ya), (xb, yb) in zip(pts, pts[1:]):
                _line(img, xa, ya, xb, yb, col)
        if twin_on and state["thist"]:
            th = state["thist"]
            pts = [(xs[i], bot - (th[i][0] - lo) / (hi - lo) * (bot - top)) for i in range(len(th))]
            for (xa, ya), (xb, yb) in zip(pts, pts[1:]):
                _line(img, xa, ya, xb, yb, COL["twin"])
    return np.ascontiguousarray(img)


def info(state, ctx):
    e = state["main"]
    s = "%.1f s, %d steps" % (ctx.t / 60.0, e.steps)
    if ctx.params["twin"] == "On":
        s += ", twin apart by %.3g deg" % (abs(e.y[0] - state["twin"].y[0]) * m.DEG)
    return s
