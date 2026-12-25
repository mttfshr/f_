"""soap_mirror.py -- tier-1 NumPy mirror of f_soap (spec, plan: .specify/stable/f_soap/; T010). Float32, one function per codebox, in plan order:

  wall                                       2W x 2H    the mask on inlet 3 as a wall: R = 1 where film can be, G / B = wall just above / below
  carry -> fx -> fy -> spec -> iy -> ix      flow, W x H cells (long side 256)      R = u, G = v, long sides a second, y down
  hole                                       2W x 2H    one hole a channel: distance to its edge, under 0 inside, held to +-BAND
  film                                       2W x 2H    R = thickness in microns, G = distance to the nearest hole's edge
  table                                      2048 x 1   thickness 0..4 to linear color
  look                                       render size, three outlets

The model and its constants come from ideas/soap_film_spike.py; test_soap.py holds this file to it (reference.npz).
Lengths are in long sides. The transforms are dst_mirror.py's.

Differences from the spike, all on purpose:
  - The feed's streams and the start film are fixed sines moved by one clock (DRIFT are whole hundredths, so the clock wraps at
    200 pi s without a jump). The spike drew them at random per seed.
  - On the frame of a pop the hole stage only draws the small round hole (age < 0); it starts growing on the next frame.
  - A push message is an impulse (Clock.push), so its strength does not depend on how often messages arrive.
Clock is the Python twin of package/javascript/f_soap.js.
"""
from dataclasses import dataclass, field, replace

import numpy as np

import dst_mirror as dst
from gpu_sim import F32, grid, sample, store_float32, texture

LONG = 256                                             # flow cells along the long side
MODES = 128                                            # waves kept along the long side; the finer ones are damped out within a frame or two (P-16)
OPEN, VC, BAND, AHEAD = .5, .145, .02, .035            # seconds of opening; edge speed at .4 microns; see hole(); film read this far ahead
POP_R, FADE = .008, .012                               # radius a pop starts at; reach of an opening edge's push, and of the feed at 16:9
DT_MAX = 1 / 30
STEPS = 2048                                           # of the color table
PUSH_GAIN, PUSH_RATE, PUSH_MOST, SPOTS = 10., 120., 10., 4      # Clock.push
CLOCK_WRAP = 200 * np.pi
REACH, SHARE = (.003, .008, .016, .03), (.35, .3, .22, .13)        # how far up and down gravity a wall feeds the film, long sides, and how much
GRAY = 4.                                              # drag of a gray mask, a second: GRAY (1 - m) / m, so .8 adds 1, .4 adds 6 and black stops the film
# six sines a stream: cycles per long side, phase, radians a second. Row 0 the thick feed, row 1 the thin patches
FREQ = np.array([[2.3, 4.1, 5.9, 8.2, 10.7, 13.4], [2.9, 3.7, 6.6, 7.9, 11.3, 12.8]])
PHASE = np.array([[.4, 2.9, 5.1, 1.7, 3.8, .9], [4.4, 1.2, 3.3, 5.7, .2, 2.4]])
DRIFT = np.array([[.31, -.74, 1.12, -.47, .88, -1.05], [-.63, .97, -.28, 1.17, -.91, .52]])
# the start film's unevenness: eight plane waves, cycles per long side across and down, and how the seed turns each
WAVES = np.array([[3.1, -4.2, 1.7, 4.8, -2.6, .9, -3.7, 2.2], [-1.4, 2.3, 4.6, .8, -3.9, -2.8, 1.1, 3.4],
                  [1.13, 2.37, 3.71, 4.93, 5.59, 6.17, 7.43, 8.89]])


@dataclass(frozen=True)
class Dials:
    drain: float = .5
    feed: float = .5
    weight: float = 1.
    hold: float = 1.5
    force: float = 1.                                  # acceleration of a full vecfield, long sides a second squared
    flow: float = 1.
    lamp: float = 1.


@dataclass
class Numbers:
    """What the script sends for one frame."""
    dt: float = 1 / 60
    gx: float = 0.
    gy: float = 1.
    ages: tuple = (1e4,) * 4                           # seconds since each hole's pop; under 0 on the frame of the pop
    at: tuple = ((0., 0.),) * 4                        # where each hole was popped, long sides
    close: float = .077 / 3
    life: float = OPEN + 1.6 * 3
    turn: float = 0.
    clock: float = 0.
    seed: float = 0.
    restart: float = 0.
    spots: tuple = ()                                  # (x, y, vx, vy): velocity added this frame
    pushsize: float = .03


def shape(aspect, long=LONG):
    """(W, H): square cells, the long side fixed (P-4)."""
    return (long, int(np.floor(long / aspect + .5))) if aspect >= 1 else (int(np.floor(long * aspect + .5)), long)


def modes(w, h):
    """Waves kept each way: the same finest wave in both, whatever the shape."""
    k = min(1, MODES / max(w, h))
    return int(np.ceil(w * k)), int(np.ceil(h * k))


def finite(a, other):
    return np.where(np.abs(a) < F32(1e30), a, F32(other)).astype(F32)


# ------------------------------------------------------------------ reading textures at texel positions, edges clamped (P-10)

def tap(tex, i, j):
    h, w = tex.shape[:2]
    k = np.clip(j, 0, h - 1) * w + np.clip(i, 0, w - 1)
    return tex.reshape(h * w, -1)[k]


def linear(tex, x, y):
    i, j = np.floor(x).astype(np.int64), np.floor(y).astype(np.int64)
    f, g = (x - i).astype(F32)[..., None], (y - j).astype(F32)[..., None]
    return (tap(tex, i, j) * (1 - f) + tap(tex, i + 1, j) * f) * (1 - g) + (tap(tex, i, j + 1) * (1 - f) + tap(tex, i + 1, j + 1) * f) * g


def curve(f):
    return (-.5 * f + f * f - .5 * f ** 3, 1 - 2.5 * f * f + 1.5 * f ** 3, .5 * f + 2 * f * f - 1.5 * f ** 3, -.5 * f * f + .5 * f ** 3)


def smooth(tex, x, y, held=True):
    """Catmull-Rom over 16 texels; held: inside the four nearest values, so it cannot overshoot."""
    i, j = np.floor(x).astype(np.int64), np.floor(y).astype(np.int64)
    a, b = curve((x - i).astype(F32)[..., None]), curve((y - j).astype(F32)[..., None])
    s = 0
    for m in range(4):
        s = s + b[m] * sum(a[n] * tap(tex, i + n - 1, j + m - 1) for n in range(4))
    if held:
        four = [tap(tex, i + n, j + m) for m in (0, 1) for n in (0, 1)]
        s = np.clip(s, np.minimum.reduce(four), np.maximum.reduce(four))
    return s.astype(F32)


def rgba(*channels):
    h, w = channels[0].shape
    out = texture(h, w)
    for k, c in enumerate(channels):
        out[..., k] = c
    return out


def averaged(tex, w, h, taps):
    """A render-size texture averaged down to w x h: taps x taps reads a texel (P-11)."""
    nx, ny, _, _ = grid(h, w)
    s = 0
    for j in range(taps):
        for i in range(taps):
            s = s + sample(tex, nx + F32(((i + .5) / taps - .5) / w), ny + F32(((j + .5) / taps - .5) / h), oob="clamp")
    return s / F32(taps * taps)


# ------------------------------------------------------------------ the mask on inlet 3

def bright(tex):
    return np.clip(finite(tex[..., :3] @ np.array([.2126, .7152, .0722], F32), 0), 0, 1)


def wall(mask, w, h, n, taps=4):
    """w x h: the film's cells. mask: any size, white = film, or None: no wall anywhere (P-18)."""
    one, zero = np.ones((h, w), F32), np.zeros((h, w), F32)
    if mask is None:
        return rgba(one, zero, zero, one)
    nx, ny, _, _ = grid(h, w)
    long = max(w, h)
    solid = lambda x, y: 1 - np.minimum(4 * bright(sample(mask, x, y, oob="clamp")), 1)     # gray is not wall: only near black feeds
    up, down = zero, zero
    for r, s in zip(REACH, SHARE):
        dx, dy = F32(r * n.gx * long / w), F32(r * n.gy * long / h)
        up = up + F32(s) * solid(nx - dx, ny - dy)
        down = down + F32(s) * solid(nx + dx, ny + dy)
    return rgba(bright(averaged(mask, w, h, taps)), up, down, one)


# ------------------------------------------------------------------ flow

def carry(flow, film, field_tex, n, d, taps=8, walls=None):
    """The flow carries itself, then: weight, the vecfield on inlet 1 (None: empty), the script's pushes."""
    h, w = flow.shape[:2]
    if n.restart:
        return texture(h, w)
    long = max(w, h)
    nx, ny, ix, iy = grid(h, w)
    s = F32(n.dt * long)
    q = smooth(flow[..., :2], ix - s * flow[..., 0], iy - s * flow[..., 1])
    t = film[..., 0]
    hc = (t[::2, ::2] + t[1::2, ::2] + t[::2, 1::2] + t[1::2, 1::2]) / 4
    pull = F32(n.dt * .5 * d.weight) * (hc - F32(.3)) / np.maximum(hc, F32(.3))
    u, v = q[..., 0] + pull * F32(n.gx), q[..., 1] + pull * F32(n.gy)
    if field_tex is not None:
        mid = sample(field_tex, nx, ny, oob="clamp")
        gate = np.abs(mid[..., 2] - F32(.5)) < .25                           # a real vecfield has .5 in blue, an empty inlet 0
        a = averaged(field_tex, w, h, taps)
        k = F32(2 * n.dt * d.force)
        # a vecfield counts in frame widths and heights; the push is on screen
        u = u + np.where(gate, finite(a[..., 0] - F32(.5), 0) * k * F32(w / long), 0)
        v = v + np.where(gate, finite(a[..., 1] - F32(.5), 0) * k * F32(h / long), 0)
    x, y = (ix + F32(.5)) / F32(long), (iy + F32(.5)) / F32(long)
    for sx, sy, vx, vy in n.spots:
        e = np.exp(((x - F32(sx)) ** 2 + (y - F32(sy)) ** 2) / F32(-2 * n.pushsize ** 2))
        u, v = u + F32(vx) * e, v + F32(vy) * e
    if walls is not None:                                                    # nothing moves inside a wall; gray drags, as much at any frame rate
        a = walls[..., 0]
        c = (a[::2, ::2] + a[1::2, ::2] + a[::2, 1::2] + a[1::2, 1::2]) / 4
        keep = np.where(c > .001, np.exp(F32(-n.dt * GRAY) * (1 - c) / np.maximum(c, F32(.001))), 0).astype(F32)
        u, v = u * keep, v * keep
    return rgba(u, v)


def transform(key, st, size=None):
    out = store_float32(dst.stage(key, st, size))
    return finite(out, 0) if key == "ix" else out


def spec(st, n, w, h):
    """Per wavenumber of a w x h flow: the part that would pile liquid up is taken out, the rest is damped."""
    long = max(w, h)
    _, _, mx, my = grid(*st.shape[:2])
    kx, ky = F32(np.pi * long / w) * mx, F32(np.pi * long / h) * my
    k2 = kx * kx + ky * ky
    q = (kx * st[..., 0] + ky * st[..., 1]) / np.maximum(k2, F32(1))
    g = np.exp(F32(-n.dt) * (1 + F32(5e-4) * k2))
    return rgba((st[..., 0] - kx * q) * g, (st[..., 1] - ky * q) * g)


# ------------------------------------------------------------------ holes

def slope(holes, o):
    """Direction away from hole o, from its neighbors."""
    p = np.pad(holes[..., o], 1, mode="edge")
    ax, ay = p[1:-1, 2:] - p[1:-1, :-2], p[2:, 1:-1] - p[:-2, 1:-1]
    r = np.sqrt(ax * ax + ay * ay) + F32(1e-9)
    return ax / r, ay / r


def edge_speed(holes, film, o, ax, ay):
    """Thin film opens faster. It is read AHEAD of the edge, past the rim (P-5a)."""
    h, w = holes.shape[:2]
    _, _, ix, iy = grid(h, w)
    p = holes[..., o]
    far = np.where(p < BAND * .98, (AHEAD - p) * max(w, h), 0).astype(F32)
    hs = linear(film[..., :1], ix + far * ax, iy + far * ay)[..., 0]
    return F32(VC) * np.clip(np.sqrt(F32(.4) / np.maximum(hs, F32(.05))), F32(.8), F32(1.4))


def hole(holes, film, n):
    """Each hole's edge distance: smallest value on a ring while it opens, largest while it closes."""
    h, w = holes.shape[:2]
    long = max(w, h)
    _, _, ix, iy = grid(h, w)
    out = np.full((h, w, 4), F32(BAND))
    if n.restart:
        return out
    for o, age in enumerate(n.ages):
        p = holes[..., o]
        if age < 0:                                    # popped on this frame
            r = np.hypot((ix + F32(.5)) / long - F32(n.at[o][0]), (iy + F32(.5)) / long - F32(n.at[o][1]))
            out[..., o] = np.clip(r - F32(POP_R), -F32(BAND), F32(BAND))
        elif age <= n.life:
            opening = age < OPEN
            sp = edge_speed(holes, film, o, *slope(holes, o)) if opening else F32(n.close)
            r = sp * F32(n.dt * long) if opening else F32(1.5)
            b = p
            for k in range(16):
                a = n.turn + k * np.pi / 8
                q = linear(holes[..., o:o + 1], ix + r * F32(np.cos(a)), iy + r * F32(np.sin(a)))[..., 0]
                b = np.minimum(b, q) if opening else np.maximum(b, q)
            out[..., o] = b if opening else np.minimum(p + (b - p) * F32(n.close * n.dt * long / 1.5), F32(BAND))
    return finite(out, BAND)


# ------------------------------------------------------------------ thickness

def streams(along, clock, row):
    s = 0
    for f, p, w in zip(FREQ[row], PHASE[row], DRIFT[row]):
        s = s + np.sin(F32(2 * np.pi * f) * along + F32(p) + F32(w * clock))
    return np.clip(s * F32(.5) - F32(.1), 0, 1)


def start(w, h, seed):
    """A fresh film: thin at the top, thick at the bottom."""
    long = max(w, h)
    _, ny, ix, iy = grid(h, w)
    s = 0
    for a, b, c in WAVES.T:
        s = s + np.sin(F32(2 * np.pi) * (F32(a) * (ix + F32(.5)) + F32(b) * (iy + F32(.5))) / long + F32(c * seed))
    return np.clip(F32(.05) + F32(.45) * ny + F32(.02) * s, F32(.03), F32(2))


def film(old, before, holes, flow, picture, n, d, taps=4, walls=None):
    """old: thickness; before, holes: edge distances of the last frame and of this one; picture: render size, or None."""
    h, w = old.shape[:2]
    long = max(w, h)
    if n.restart:
        return rgba(start(w, h, n.seed), np.full((h, w), F32(BAND)))
    nx, ny, ix, iy = grid(h, w)
    dt = F32(n.dt)
    step = F32(n.dt * long)
    uv = sample(flow, nx, ny, oob="clamp")
    # the push of an opening edge, strongest at the edge; where holes overlap, the innermost one counts
    wx, wy, squeeze, low = np.zeros((h, w), F32), np.zeros((h, w), F32), np.zeros((h, w), F32), np.full((h, w), F32(BAND))
    for o, age in enumerate(n.ages):
        if 0 <= age < OPEN:
            p = before[..., o]
            on = (p < BAND * .98) & (p < low)
            ax, ay = slope(before, o)
            push = edge_speed(before, old, o, ax, ay) * np.exp(np.maximum(p, 0) / F32(-FADE))
            wx, wy = np.where(on, push * ax, wx), np.where(on, push * ay, wy)
            squeeze = np.where(on, np.where(p > 0, push / F32(FADE), 0), squeeze)
        low = np.minimum(low, holes[..., o])
    room = np.ones((h, w), F32) if walls is None else walls[..., 0]
    free = np.minimum(room * 4, 1)                                                       # gray has slowed the flow already; only near black is the film held
    x, y = ix - step * (uv[..., 0] + wx) * free, iy - step * (uv[..., 1] + wy) * free
    t = old[..., :1]
    q = smooth(t, x, y)[..., 0]
    q = np.maximum(q, np.minimum(q * (1 + dt * np.minimum(squeeze, 20)), 1))           # swept liquid piles up, to 1 micron
    at = lambda a, b: linear(t, x + a, y + b)[..., 0]
    q = q + F32(n.dt * 4e-6 * long * long) * (at(-1, 0) + at(1, 0) + at(0, -1) + at(0, 1) - 4 * at(0, 0))
    r = np.maximum(q, 0)
    q = q - F32(n.dt * d.drain * .25) * r * r * np.sqrt(r)
    # feed: thick liquid from edges that face up, patches of thin film from edges that face down (P-5b: the band's width)
    X, Y, wide, high = (ix + F32(.5)) / long, (iy + F32(.5)) / long, w / long, h / long
    band = FADE * (abs(n.gx) * wide + abs(n.gy) * high) / .5625
    for far, along, up in ((Y, X, n.gy), (high - Y, X, -n.gy), (X, Y, n.gx), (wide - X, Y, -n.gx)):
        k = np.where(far < .12, np.exp(far / F32(-band)), 0) * F32(n.dt * 8 * d.feed * abs(up))
        q = q + k * streams(along, n.clock, 0 if up > 0 else 1) * (F32(.6 if up > 0 else .05) - q)
    if walls is not None:                                                               # the same from the walls' own edges
        along = X * F32(n.gy) - Y * F32(n.gx)
        q = q + F32(n.dt * 8 * d.feed) * walls[..., 1] * streams(along, n.clock, 0) * (F32(.6) - q)
        q = q + F32(n.dt * 8 * d.feed) * walls[..., 2] * streams(along, n.clock, 1) * (F32(.05) - q)
    if picture is not None:                                                             # bright = warm = thin
        lum = averaged(picture, w, h, taps)[..., :3] @ np.array([.2126, .7152, .0722], F32)
        q = q + F32(1 - np.exp(-d.hold * n.dt)) * (F32(.65) - F32(.6) * np.clip(finite(lum, 0), 0, 1) - q)
    q = np.where(low < 0, q + F32(1 - .7 ** (n.dt * 60)) * (F32(.04) - q), q)           # new film in the hole
    q = np.clip(finite(q, .3), 0, 4)
    return rgba(np.where(room < F32(.02), start(w, h, n.seed), q), low)                  # fresh film waits inside a wall, in case it moves


# ------------------------------------------------------------------ color

def table(lamp):
    """STEPS x 1, thickness 4 i / (STEPS - 1): two-beam interference summed over the spectrum, for a light seen over a 12% range of path (exact
    average, P-8), or one yellow lamp. Linear light. Fit to the eye: Wyman, Sloan and Shirley 2013, equation 2."""
    h = np.linspace(0, 4, STEPS)[:, None]
    l = np.arange(390., 721., 3)[None, :]
    k = 4 * np.pi * 1330 * h / (589 if lamp else l)
    if lamp:
        c = (.5 - .5 * np.cos(k)) * np.array([[1., .62, .16]])
    else:
        bump = lambda z: np.exp(-.5 * z * z)
        refl = .5 - .5 * np.cos(.94 * k) * np.where(k > 1e-6, np.sin(.06 * k) / np.maximum(.06 * k, 1e-9), 1)
        eye = np.stack([1.065 * bump((l - 595.8) / 33.33) + .366 * bump((l - 446.8) / 19.44), 1.014 * bump(np.log(l / 556.3) / .075),
                        1.839 * bump(np.log(l / 449.8) / .051)], -1)[0]
        to_rgb = np.array([[3.2406, -1.5372, -.4986], [-.9689, 1.8758, .0415], [.0557, -.2040, 1.0570]]).T
        c = refl @ eye @ to_rgb / (eye.sum(0) @ to_rgb)
    y, lo = c @ np.array([[.2126], [.7152], [.0722]]), c.min(1, keepdims=True)
    c = y + (c - y) * np.where(lo < 0, y / np.maximum(y - lo, 1e-9), 1)                 # colors out of range fade toward gray
    return store_float32(np.concatenate([np.clip(c, 0, 1), np.ones((STEPS, 1))], 1))[None]


def look(old, tab, flow, w, h, d, bypass=False, mask=None):
    """(film in color, thickness as gray, flow as a vecfield) at the render size w x h."""
    one, zero = np.ones((h, w), F32), np.zeros((h, w), F32)
    if bypass:
        return rgba(zero, zero, zero, one), rgba(zero, zero, zero, one), rgba(one / 2, one / 2, one / 2, one)
    gh, gw = old.shape[:2]
    nx, ny, _, _ = grid(h, w)
    x, y = nx * F32(gw) - F32(.5), ny * F32(gh) - F32(.5)
    both = smooth(old[..., :2], x, y, held=False)
    t = np.clip(both[..., 0], 0, 4)
    edge = np.clip(F32(.5) + both[..., 1] * F32(max(gw, gh) / 2), 0, 1)
    cut = one if mask is None else bright(sample(mask, nx, ny, oob="clamp"))
    tp = t * F32((STEPS - 1) / 4)
    c = linear(tab, tp, zero)[..., :3] * (edge * cut)[..., None]
    c = np.clip(c, 0, 1) ** F32(1 / 2.2)
    long, uv = max(flow.shape[:2]), sample(flow, nx, ny, oob="clamp")
    u, v = cut * uv[..., 0] * F32(d.flow * long / flow.shape[1]), cut * uv[..., 1] * F32(d.flow * long / flow.shape[0])     # frame widths, heights a second
    m = np.maximum(1, np.maximum(np.abs(u), np.abs(v)))
    g = t * F32(.5)                                                                      # 2 microns is white
    g = np.minimum(g, 1) * cut
    return rgba(c[..., 0], c[..., 1], c[..., 2], one), rgba(g, g, g, one), \
        rgba(F32(.5) + F32(.5) * u / m, F32(.5) + F32(.5) * v / m, one / 2, one)


# ------------------------------------------------------------------ the whole chain

@dataclass
class Soap:
    aspect: float = 16 / 9
    long: int = LONG
    d: Dials = field(default_factory=Dials)
    seed: float = 0.

    def __post_init__(s):
        s.w, s.h = shape(s.aspect, s.long)
        s.flow, s.holes = texture(s.h, s.w), np.full((2 * s.h, 2 * s.w, 4), F32(BAND))
        s.film = rgba(start(2 * s.w, 2 * s.h, s.seed), np.full((2 * s.h, 2 * s.w), F32(BAND)))

    def step(s, n, field_tex=None, picture=None, mask=None):
        walls = None if mask is None else wall(mask, 2 * s.w, 2 * s.h, n)
        st = carry(s.flow, s.film, field_tex, n, s.d, walls=walls)
        mw, mh = modes(s.w, s.h)
        st = spec(transform("fy", transform("fx", st, mw), mh), n, s.w, s.h)
        st = transform("ix", transform("iy", st, s.h), s.w)
        new = hole(s.holes, s.film, n)
        s.film = film(s.film, s.holes, new, st, picture, n, s.d, walls=walls)
        s.flow, s.holes = st, new
        return s

    def set(s, **k):
        s.d = replace(s.d, **k)
        return s


class Clock:
    """The script's numbers (twin of f_soap.js). x, y run 0 to 1 from the top left."""

    def __init__(s, aspect=16 / 9, long=LONG, rnd=None, tilt=0., heal=3., pushsize=.03):
        w, h = shape(aspect, long)
        s.wide, s.high = w / max(w, h), h / max(w, h)
        s.rnd = rnd or np.random.default_rng(0).random
        s.tilt, s.heal, s.pushsize = tilt, heal, pushsize
        s.ages, s.at, s.next, s.spots, s.fresh = [1e4] * 4, [(0., 0.)] * 4, 0, [], False
        s.clock, s.seed = s.rnd() * CLOCK_WRAP, s.rnd() * 100

    def pop(s, x, y):
        s.ages[s.next], s.at[s.next] = -1., (x * s.wide, y * s.high)
        s.next = (s.next + 1) % 4

    def push(s, x, y, dx, dy):
        """dx, dy: how far the hand moved, in frame widths and heights. Speeds the film up by PUSH_GAIN times that, at most PUSH_RATE a second."""
        lim = lambda v: min(max(v, -1.), 1.)
        x, y, a, b = x * s.wide, y * s.high, PUSH_GAIN * lim(dx) * s.wide, PUSH_GAIN * lim(dy) * s.high
        near = min(s.spots, key=lambda q: np.hypot(q[0] - x, q[1] - y), default=None)
        if near is None or (np.hypot(near[0] - x, near[1] - y) > s.pushsize and len(s.spots) < SPOTS):
            s.spots.append([x, y, a, b])
            return
        m0, m1 = np.hypot(near[2], near[3]), np.hypot(a, b)
        f = m1 / (m0 + m1) if m0 + m1 > 0 else 0
        near[0] += f * (x - near[0])
        near[1] += f * (y - near[1])
        near[2], near[3] = near[2] + a, near[3] + b
        k = min(1, PUSH_MOST / max(np.hypot(near[2], near[3]), 1e-9))
        near[2], near[3] = near[2] * k, near[3] * k

    def restart(s):
        s.ages, s.spots, s.fresh, s.clock, s.seed = [1e4] * 4, [], True, s.rnd() * CLOCK_WRAP, s.rnd() * 100

    def frame(s, dt):
        dt = min(dt, DT_MAX)
        out, left = [], []
        for x, y, a, b in s.spots:
            k = min(1, PUSH_RATE * dt / max(np.hypot(a, b), 1e-9))
            out.append((x, y, a * k, b * k))
            if k < 1 - 1e-9:                           # a rounding crumb would hold one of the spots
                left.append([x, y, a * (1 - k), b * (1 - k)])
        g = np.radians(s.tilt)
        n = Numbers(dt=dt, gx=np.sin(g), gy=np.cos(g), ages=tuple(s.ages), at=tuple(s.at), close=.077 / s.heal, life=OPEN + 1.6 * s.heal,
                    turn=s.rnd() * np.pi / 8, clock=s.clock, seed=s.seed, restart=float(s.fresh), spots=tuple(out), pushsize=s.pushsize)
        s.spots, s.fresh = left, False
        s.ages = [0. if a < 0 else min(a + dt, 1e4) for a in s.ages]
        s.clock = (s.clock + dt) % CLOCK_WRAP
        return n
