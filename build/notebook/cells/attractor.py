"""attractor cell adapter: f_attractor's three circuits and its figure.  Not the Max patch, and silent.

The module's mirror (tests/modules/attractor/attractor_mirror.py) is compiled with numba, which a page cannot load, so the circuits (`deriv`, the
four RK4 steps, the DC filter, the table gains) and the figure's lines are written again here from it.  Left out: the limiter, Bright, the
picture push and the fades between circuits.  The tables are the module's own (attractor_tables.py).
"""
import math

import numpy as np

import attractor_tables as t

SR, N, TWOPI = 48000, 4, 2 * math.pi
SAMPLES = SR // 60
SCALE = {"chua": 1.083, "duffing": 1.083, "lorenz": .833}
TAUS = np.array([.55, .35, .2])
TINT = np.array([.5, .75, 1.])
LIGHT, LINES = .04, 800


def chua(x, y, z, p):
    return p * (y - x - (-.72245 * x - .20798 * (abs(x + 1) - abs(x - 1)))), x - y + z, -(14.79032 * y + .01607 * z)


def duffing(x, y, z, p):
    return y, -.3 * y + x - x * x * x + p * math.cos(z), 1.2


def lorenz(x, y, z, p):
    return 10 * (y - x), x * (p - z) - y, x * y - 8 / 3 * z


DERIV = {"chua": chua, "duffing": duffing, "lorenz": lorenz}


def run(circuit, state, p, h, count):
    """count samples from state: (count, 2) of the two channels before DC removal and gain, and the new state"""
    f, third = DERIV[circuit], circuit == "lorenz"
    x, y, z = state
    out = np.empty((count, 2))
    half, sixth = h / 2, h / 6
    for i in range(count):
        ml = mr = 0.0
        for _ in range(N):
            a, b, c = f(x, y, z, p)
            d, e, g = f(x + half * a, y + half * b, z + half * c, p)
            l, m, n = f(x + half * d, y + half * e, z + half * g, p)
            q, r, s = f(x + h * l, y + h * m, z + h * n, p)
            x += sixth * (a + 2 * d + 2 * l + q)
            y += sixth * (b + 2 * e + 2 * m + r)
            z += sixth * (c + 2 * g + 2 * n + s)
            if circuit == "duffing":
                z %= TWOPI
            ml += x / N
            mr += (z if third else y) / N
        out[i] = ml, mr
    return out, (x, y, z)


def settled(circuit, dial):
    s = t.SETTLED[circuit][int(min(max(dial, 0), 1) * 40 + .5)]
    return tuple(s[:3]), np.array(s[3:5])


def lines(D, hist, n, lag, scale, add):
    """LINES lines, from evenly spaced moments of the last n samples to lag samples earlier, each with the same light spread along it"""
    H, W, _ = D.shape
    j = np.arange(LINES)
    a = len(hist) - n + (j + .5) * (n - 1) / LINES
    idx = np.arange(len(hist))
    ends = []
    for at in (a, a - lag):
        ends.append((W / 2 + np.interp(at, idx, hist[:, 0]) * scale * H, H / 2 - np.interp(at, idx, hist[:, 1]) * scale * H))
    (x, y), (X, Y) = ends
    m = np.maximum(np.abs(X - x), np.abs(Y - y)).astype(int) + 1
    who = np.repeat(j, m)
    q = np.arange(len(who)) - np.repeat(np.cumsum(m) - m, m)
    f = (q + (who * .618034) % 1) / m[who]
    cx, cy = x[who] + f * (X - x)[who], y[who] + f * (Y - y)[who]
    ix, iy = np.floor(cx).astype(int), np.floor(cy).astype(int)
    on = (ix >= 0) & (ix < W - 1) & (iy >= 0) & (iy < H - 1)
    ix, iy, ax, ay, share = ix[on], iy[on], (cx - ix)[on], (cy - iy)[on], 1 / m[who][on]
    for dy, dx, w in ((0, 0, (1 - ax) * (1 - ay)), (0, 1, ax * (1 - ay)), (1, 0, (1 - ax) * ay), (1, 1, ax * ay)):
        at = (iy + dy) * W + ix + dx
        D += np.bincount(at, w * share, H * W).reshape(H, W, 1) * add


def init(ctx):
    return {"circuit": None, "D": np.zeros((ctx.n, ctx.n, 3)), "hist": np.zeros((4096, 2))}


def step(st, ctx):
    p = ctx.params
    c, dial = p["circuit"], p["dial"]
    if st["circuit"] != c or ctx.event == "restart":
        st["circuit"] = c
        st["state"], st["dc"] = settled(c, dial)
        st["state"] = (st["state"][0] + .001 * (ctx.seed % 97) / 97, st["state"][1], st["state"][2])
        st["hist"] = np.zeros((4096, 2))
    at = min(max(dial, 0), 1) * 400
    j = min(int(at), 399)
    value = lambda tab: tab[c][j] + (at - j) * (tab[c][j + 1] - tab[c][j])
    hz = p["pitch"]
    h = hz / (value(t.RATE) * SR * N)
    raw, st["state"] = run(c, st["state"], value(t.NUMBER), h, SAMPLES)
    if not np.all(np.abs(raw) < 1e4):                           # a runaway starts again from the stored state
        st["circuit"] = None
        return st
    k = 1 - math.exp(-TWOPI * 8 / SR)
    dc = st["dc"]
    keep = (1 - k) ** np.arange(1, SAMPLES + 1)
    mean = raw.mean(0)
    dc_line = mean + (dc - mean) * keep[:, None]                # the 8 Hz DC filter, over the block's mean
    st["dc"] = dc_line[-1]
    y = (raw - dc_line) * (value(t.GAIN_L), value(t.GAIN_R))
    y = np.sin(y * .2 / (.16 * math.sqrt(2))) * .16 / math.sqrt((1 - .9604) / 2)        # Bright at 0
    st["hist"] = np.concatenate((st["hist"], y))[-4096:]
    gone = np.exp(-1 / 60 / (TAUS * p["fade"]))
    st["D"] *= gone
    lines(st["D"], st["hist"], SAMPLES, min(4000, SR / hz / 3), SCALE[c] * p["size"],
          TINT * LIGHT * ctx.n ** 2 * (1 - np.exp(-SAMPLES / SR / (TAUS * p["fade"]))) / LINES)
    return st


def render(st, ctx):
    d = st["D"]
    if ctx.params["color"] == "gray":
        d = np.repeat((d @ np.array([.299, .587, .114]))[..., None], 3, 2)
    return ((1 - np.exp(-d * ctx.fixed["gain"])) * 255 + .5).astype(np.uint8)
