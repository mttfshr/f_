"""attractor_mirror.py -- f_attractor offline (T010): what the gen~, the script and the figure codeboxes are to do, in NumPy and numba.
Circuits, table measurement, figure and limiter follow ideas/chaos_audio_spike.py and ideas/chaos_audio_gaps.py. Offline only: nothing here has run in Max.

Order per sample: dial -> tables (blended by hand); tables and pitch -> two one-poles of 4 ms -> 4 RK4 steps -> mean -> 8 Hz DC filter -> gain and fade
-> limiter, 2 ms look-ahead -> Bright (fold) -> [this pair draws the figure] -> Level, ceiling -> audio outlets.
Two changes to plan.md's chain, found by the tests: the pitch is smoothed like the dial (an instant change of step leaves a corner), and the limiter comes before
the fold (after it, a jump's overshoot had already been folded into sharp edges).
The circuit tables come from package/javascript/f_attractor_tables.json (written by src/f_attractor/tables.py from measure() below), so the tests judge the numbers that ship.

## Sources
- ideas/chaos_audio_spike.py and ideas/chaos_audio_gaps.py (ours), which list the Rizzuti paper and the Wikipedia pages for equations and constants. Took: circuits, table
  measurement, figure, fold, limiter.
- Bessel J0 by its power series; the fade weighting of the figure: from model memory and worked out here, not checked against a reference (J0 is checked only through B's loudness limit).
"""
import json
import os

import numpy as np
from numba import njit, prange

SR = 48000
N = 4                                   # RK4 steps per sample
TWOPI = 2 * np.pi
NAMES = ("chua", "duffing", "lorenz")
RMS = .16                               # each channel's level before Bright
CAP = .9                                # the ceiling that holds whatever happens inside (FR-007)
SCALE = np.array([1.083, 1.083, .833])  # frame heights per unit of output, by circuit: the figure's size, and where the pen reads a picture
ASPECT = 16 / 9
LOOK = 96                               # limiter look-ahead, samples (2 ms)
OVER = 1.15                             # limiter ceiling over the settled peak
RELEASE = .06                           # limiter release, s
PUSH = np.array([.15, .05, 150.])       # picture push at Push 1, by circuit
REACH = np.array([[2.6, .7, 4.], [1.8, 2.2, 1e9], [60., 150., 500.]])
START = np.array([[.1, .1, .1], [.1, .1, 0.], [1., 1., 20.]])
MAPS = {"chua": [(0, 7.4), (.3, 8.49), (.3, 8.505), (.5, 8.79), (.5, 8.81), (.7, 9.13), (.7, 9.2), (1, 10.4)],
        "duffing": [(0, .18), (.3, .264), (.3, .267), (.5, .2915), (.5, .294), (.7, .301), (.7, .43), (1, .497)],
        "lorenz": [(0, 330), (.3, 231), (.3, 229), (.5, 215.6), (.5, 214.5), (.7, 180), (.7, 140), (1, 28)]}
TABLES_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../package/javascript/f_attractor_tables.json")


@njit(inline="always")
def deriv(k, x, y, z, p, u):
    if k == 0:
        return p * (y - x - (-.72245 * x - .20798 * (abs(x + 1) - abs(x - 1)))) + u, x - y + z, -(14.79032 * y + .01607 * z)
    if k == 1:
        return y, -.3 * y + x - x * x * x + p * np.cos(z) + u, 1.2
    return 10 * (y - x), x * (p - z) - y + u, x * y - 8 / 3 * z


@njit(inline="always")
def rk(k, x, y, z, p, h, u):
    a, b, c = deriv(k, x, y, z, p, u)
    d, e, g = deriv(k, x + h / 2 * a, y + h / 2 * b, z + h / 2 * c, p, u)
    l, m, n = deriv(k, x + h / 2 * d, y + h / 2 * e, z + h / 2 * g, p, u)
    q, r, s = deriv(k, x + h * l, y + h * m, z + h * n, p, u)
    x += h / 6 * (a + 2 * d + 2 * l + q)
    y += h / 6 * (b + 2 * e + 2 * m + r)
    z += h / 6 * (c + 2 * g + 2 * n + s)
    return x, y, (z % TWOPI if k == 1 else z)


@njit(inline="always")
def j0(x):
    """Bessel J0 by its series; good to 1e-9 up to 6."""
    t = 1.
    s = 1.
    q = -x * x / 4
    for i in range(1, 16):
        t *= q / (i * i)
        s += t
    return s


# ---------------------------------------------------------------- the sound
# s: 0-2 voltages, 3-4 DC, 5 fade (0..1), 6 smoothers set, 7 circuit, 8 fading out, 9 restarts, 10 limiter gain, 11 limiter index,
#    12 limiter sum, 13 DC set, 14 last dial, 15 last hz, 16-22 first one-poles, 23-29 second (number, rate, gain L, gain R, peak, Bright, pitch),
#    30-31 the pen (last figure sample), 32 sum of the picture's push
def fresh(circuit, seed=0):
    k = NAMES.index(circuit)
    s = np.zeros(33)
    s[:3] = START[k]
    s[:2] *= 1 + .3 * np.random.default_rng(seed).random(2)
    s[7] = k
    s[10] = 1
    s[12] = LOOK
    s[15] = 220
    lim = np.zeros((4, LOOK))           # need, held gain, delayed left, delayed right
    lim[:2] = 1
    return s, lim


def load_settled(ST, s, k, d):
    i = int(min(max(d, 0.), 1.) * 40 + .5)
    s[0:5] = ST[k, i]
    s[13] = 1


load_settled_njit = njit(load_settled)


@njit(nogil=True)
def kernel(T, ST, s, lim, dial, hz, circ, bright, level, ext, pic, push, limit):
    """One block. dial, hz, circ, bright, level, ext (a steady push, per sample) are arrays. pic with push != 0 also pushes by the brightness under the pen,
    read every sample (Matt, 2026-12-27; plan P-9): the script holds the small picture in a buffer~ and renews it once a frame. The picture covers the
    frame, so the pen's place in it is the figure's place in the frame. limit False leaves the limiter out (used to measure the table's peaks).
    Returns (audio out, the pair the figure is drawn from), each (n, 2)."""
    n = len(dial)
    out = np.zeros((n, 2))
    fig = np.zeros((n, 2))
    g4 = 1 - np.exp(-1 / (.004 * SR))
    dcg = 1 - np.exp(-TWOPI * 8 / SR)
    rel = 1 - np.exp(-1 / (RELEASE * SR))
    ph, pw = pic.shape
    val = np.zeros(7)
    for i in range(n):
        d = dial[i] if np.isfinite(dial[i]) else s[14]
        d = min(max(d, 0.), 1.)
        note = hz[i] if np.isfinite(hz[i]) and hz[i] > 0 else s[15]
        s[14] = d
        s[15] = note
        k = int(s[7])
        if int(circ[i]) != k:
            s[8] = 1
        if s[8] > 0 and s[5] <= 0:          # faded out: take the new circuit from its stored settled state
            k = int(circ[i])
            s[7] = k
            s[8] = 0
            s[6] = 0
            load_settled_njit(ST, s, k, d)
        v = d * 400
        j = min(int(v), 399)
        fr = v - j
        for q in range(5):
            val[q] = T[k, q, j] + fr * (T[k, q, j + 1] - T[k, q, j])
        val[5] = min(max(bright[i], 0.), 1.)
        val[6] = note
        for q in range(7):
            if s[6] == 0:
                s[16 + q] = val[q]
                s[23 + q] = val[q]
            s[16 + q] += g4 * (val[q] - s[16 + q])
            s[23 + q] += g4 * (s[16 + q] - s[23 + q])
        s[6] = 1
        p, rate, gl, gr, peak, b, note = s[23], s[24], s[25], s[26], s[27], s[28], s[29]
        h = note / (rate * SR * N)
        u = ext[i]
        if push != 0:
            a = min(max((.5 + s[30] * SCALE[k] / ASPECT) * (pw - 1), 0.), pw - 1.001)
            c = min(max((.5 - s[31] * SCALE[k]) * (ph - 1), 0.), ph - 1.001)
            ia = int(a)
            ic = int(c)
            a -= ia
            c -= ic
            seen = push * PUSH[k] * ((pic[ic, ia] * (1 - a) + pic[ic, ia + 1] * a) * (1 - c) + (pic[ic + 1, ia] * (1 - a) + pic[ic + 1, ia + 1] * a) * c)
            u += seen
            s[32] += seen
        x, y, z = s[0], s[1], s[2]
        bad = False
        ml = 0.
        mr = 0.
        for q in range(N):
            x, y, z = rk(k, x, y, z, p, h, u)
            if not (abs(x) < 8 * REACH[k, 0] and abs(y) < 8 * REACH[k, 1] and abs(z) < 8 * REACH[k, 2]):
                bad = True
                break
            ml += x / N
            mr += (z if k == 2 else y) / N
        if bad:
            load_settled_njit(ST, s, k, d)
            x, y, z = s[0], s[1], s[2]
            s[5] = 0
            s[9] += 1
            ml = x
            mr = z if k == 2 else y
        s[0] = x
        s[1] = y
        s[2] = z
        if s[13] == 0:
            s[3] = ml
            s[4] = mr
            s[13] = 1
        s[3] += dcg * (ml - s[3])
        s[4] += dcg * (mr - s[4])
        if s[8] > 0:
            s[5] = max(0., s[5] - 1 / 240)      # 5 ms out
        else:
            s[5] = min(1., s[5] + 1 / 480)      # 10 ms in
        env = np.sin(np.pi / 2 * s[5]) ** 2
        yl = gl * (ml - s[3]) * env
        yr = gr * (mr - s[4]) * env
        if limit:
            c = int(s[11])
            top = max(abs(yl), abs(yr))
            lim[0, c] = min(1., OVER * peak / (top + 1e-12))
            m = lim[0].min()
            s[10] = m if m < s[10] else s[10] + rel * (m - s[10])
            s[12] += s[10] - lim[1, c]
            lim[1, c] = s[10]
            lim[2, c] = yl
            lim[3, c] = yr
            c = (c + 1) % LOOK
            s[11] = c
            gain = s[12] / LOOK
            yl = lim[2, c] * gain               # the oldest held sample: LOOK - 1 samples late
            yr = lim[3, c] * gain
        A = .2 * 13. ** b                       # Bright: a fold, its level made up from the formula for a sine
        fg = A / (RMS * np.sqrt(2.))
        fs = RMS / np.sqrt((1 - j0(2 * A)) / 2)
        yl = np.sin(yl * fg) * fs
        yr = np.sin(yr * fg) * fs
        fig[i, 0] = yl
        fig[i, 1] = yr
        s[30] = yl
        s[31] = yr
        out[i, 0] = min(max(level[i] * yl, -CAP), CAP)
        out[i, 1] = min(max(level[i] * yr, -CAP), CAP)
    return out, fig


NOPIC = np.zeros((2, 2))


def table_arrays(tables=None):
    """(3, 5, 401): number, rate, gain L, gain R, settled peak. (3, 41, 5): x, y, z, DC L, DC R."""
    if tables is None:
        with open(TABLES_PATH) as f:
            tables = json.load(f)
    T = np.array([[tables[c][key] for key in ("number", "rate", "gain_l", "gain_r", "peak")] for c in NAMES])
    ST = np.array([tables[c]["settled"] for c in NAMES])
    return T, ST


class Synth:
    """A held instance. play() takes scalars or per-sample arrays and carries the state on."""

    def __init__(s, circuit, T, ST, seed=0, settled=None):
        s.T, s.ST = T, ST
        s.circuit = NAMES.index(circuit)
        s.s, s.lim = fresh(circuit, seed)
        if settled is not None:
            load_settled(ST, s.s, s.circuit, settled)

    def play(s, dial, hz=220., secs=None, circuit=None, bright=0., level=1., steady=0., pic=NOPIC, push=0., limit=True, both=False):
        n = int(round(secs * SR)) if secs else max(np.size(v) for v in (dial, hz, circuit, bright, steady) if v is not None)
        arr = lambda v: np.broadcast_to(np.asarray(v, float), n).copy()
        if circuit is not None and not isinstance(circuit, np.ndarray):
            circuit = NAMES.index(circuit)
        if circuit is not None:
            s.circuit = circuit if np.ndim(circuit) == 0 else int(circuit[-1])
        c = arr(s.circuit if circuit is None else circuit)
        out, fig = kernel(s.T, s.ST, s.s, s.lim, arr(dial), arr(hz), c, arr(bright), arr(level), arr(steady), pic, float(push), limit)
        return (out, fig) if both else out

    restarts = property(lambda s: int(s.s[9]))


# ---------------------------------------------------------------- the tables (read by src/f_attractor/tables.py)
def pmap(circuit, d):
    return np.interp(d, *np.array([(a + 1e-9 * i, b) for i, (a, b) in enumerate(MAPS[circuit])]).T)


@njit(parallel=True)
def scan(k, P, hz, rate, cycles):
    """Per dial place at the real step size: period (0 = none up to 16), largest Lyapunov exponent per cycle, cycles per unit time, std of each voltage."""
    n = len(P)
    per = np.zeros(n, np.int64)
    lam = np.zeros(n)
    rt = np.zeros(n)
    sd = np.zeros((n, 3))
    for i in prange(n):
        x, y, z = START[k]
        p = P[i]
        h = hz / (rate[i] * SR * N)
        K = int(cycles * SR * N / hz)
        for _ in range(2 * K):
            x, y, z = rk(k, x, y, z, p, h, 0.)
        X, Y, Z = x + 1e-8, y, z
        L = 0.
        pts = np.zeros((400, 2))
        c = 0
        first = 0.
        last = 0.
        zm = 0
        dz = 0.
        m = np.zeros(3)
        m2 = np.zeros(3)
        for j in range(K):
            a, b, g = rk(k, x, y, z, p, h, 0.)
            A, B, G = rk(k, X, Y, Z, p, h, 0.)
            dg = G - g
            if k == 1:
                dg = (dg + np.pi) % TWOPI - np.pi
            d = np.sqrt((A - a) ** 2 + (B - b) ** 2 + dg ** 2) + 1e-300
            L += np.log(d / 1e-8)
            r = 1e-8 / d
            X = a + (A - a) * r
            Y = b + (B - b) * r
            Z = g + dg * r
            if dz > 0 and g - z <= 0:
                zm += 1
            dz = g - z
            hit = (y < 0 <= b) if k == 0 else (g < z) if k == 1 else (x < 0 <= a)
            if hit:
                w = -y / (b - y) if k == 0 else (TWOPI - z) / (1.2 * h) if k == 1 else -x / (a - x)
                u = z + w * (g - z)
                if c < 400:
                    pts[c, 0] = (y + w * (b - y)) if k == 2 else x + w * (a - x)
                    pts[c, 1] = y + w * (b - y) if k == 1 else u
                if c == 0:
                    first = j + w
                last = j + w
                c += 1
            x, y, z = a, b, g
            for q, v in enumerate((x, y, z)):
                m[q] += v
                m2[q] += v * v
        sd[i] = np.sqrt(np.maximum(m2 / K - (m / K) ** 2, 0))
        rt[i] = zm / 2 / (K * h) if k == 2 else (c - 1) / ((last - first) * h) if c > 2 else rate[i]
        lam[i] = L / (K * h) / rt[i]
        cc = min(c, 400)
        tol = .01 * max(sd[i, 0], sd[i, 1])
        for q in range(1, 17):
            if cc > q + 20 and np.max(np.abs(pts[q:cc] - pts[:cc - q])) < tol:
                per[i] = q
                break
    return per, lam, rt, sd


def kinds(per, lam):
    """0 steady, 1 doubled, 2 chaotic, 3 other."""
    return np.where(per == 1, 0, np.where((per == 2) | (per == 4), 1, np.where((per == 0) & (lam > .02), 2, 3)))


GRID = np.linspace(0, 1, 401)
NOTES = (110., 220., 440.)


def levels(o):
    """Level of each 50 ms window, every 10 ms, in dB."""
    return np.array([10 * np.log10((o[i:i + 2400] ** 2).sum(1).mean() + 1e-30) for i in range(0, len(o) - 2399, 480)])


def quiet_start(c, T, ST, i, y):
    """A state to start from whose first second, at every note, is no quieter or louder than the circuit usually is (within 1.5 dB of the 5th and 95th
    percentile over 10 s). Chaos has rare quiet stretches, and every switch starts from this one state: Lorenz at dial 1 dipped 4.6 dB, .56 s after every
    switch. Moves on along the path until it passes; keeps the best of 20."""
    k, d = NAMES.index(c), i / 40
    best, state = np.inf, None
    for _ in range(20):
        at = ST.copy()
        at[k, i] = y.s[:5]
        worst = 0.
        for hz in NOTES:
            z = Synth(c, T, at, settled=d)
            usual = levels(z.play(d, hz, 11., limit=False)[SR:])
            lo, hi = np.percentile(usual, [5, 95])
            first = levels(Synth(c, T, at, settled=d).play(d, hz, 1.1, limit=False)[int(.1 * SR):])
            worst = max(worst, lo - first.min(), first.max() - hi)
        if worst < best:
            best, state = worst, at[k, i].copy()
        if worst <= 1.5:
            break
        y.play(d, 220., .37, limit=False)
    return state


def measure():
    """Every number the gen~ holds in Data, measured offline. Slow (about a minute)."""
    T = np.zeros((3, 5, 401))
    ST = np.zeros((3, 41, 5))
    for k, c in enumerate(NAMES):
        P = pmap(c, GRID)
        r = np.interp(GRID, [0, .5, 1], {"chua": (.48, .44, .45), "duffing": (.191,) * 3, "lorenz": (2.5, 2., .67)}[c])
        for _ in range(2):
            _, _, r, sd = scan(k, P, 220., r, 300)

        def smooth(v):                  # in the chaotic part only; the jumps between pieces of the dial stay
            if c == "duffing" and v is r:
                return np.full(401, 1.2 / TWOPI)
            s = np.concatenate([np.convolve(np.pad(part, 5, mode="edge"), np.ones(11) / 11, "valid") for part in (v[:201], v[201:281], v[281:])])
            return np.where(GRID > .5, s, v)

        if c == "duffing":
            r[:] = 1.2 / TWOPI
        T[k, 0] = P
        T[k, 1] = smooth(r)
        T[k, 2] = RMS / smooth(sd[:, 0])
        T[k, 3] = RMS / smooth(sd[:, 2] if k == 2 else sd[:, 1])

    T[:, 4] = 1e9                       # no limiter yet
    for k, c in enumerate(NAMES):       # settled states, on the path at 220 Hz
        for i in range(41):
            y = Synth(c, T, ST)
            y.play(i / 40, 220., 4., limit=False)
            ST[k, i] = quiet_start(c, T, ST, i, y)
    for k, c in enumerate(NAMES):       # settled peak over the dial: the worst of three notes, widened by two places each way
        v = []
        for d in np.linspace(0, 1, 101):
            v.append(max(np.abs(Synth(c, T, ST, settled=d).play(d, hz, 2.5, limit=False)[SR // 2:]).max() for hz in NOTES))
        wide = [max(v[max(0, i - 2):i + 3]) for i in range(101)]
        T[k, 4] = np.interp(GRID, np.linspace(0, 1, 101), wide)
    return T, ST


# ---------------------------------------------------------------- the figure
LINES = 800
TAUS = np.array([.55, .35, .2])         # red, green, blue: blue goes first, so old light turns warm
TINT = np.array([.5, .75, 1.])
LIGHT = .04                             # total light of a steady figure, in squared frame heights


@njit
def lines(D, hist, n, count, lag, scale, add):
    """count lines, from evenly spaced moments of the last n samples to lag samples earlier; each carries the same light add[c], spread evenly along it."""
    H, W, _ = D.shape
    end = len(hist)
    for j in range(count):
        t = end - n + (j + .5) * (n - 1) / count
        u = t - lag
        a = int(t)
        fa = t - a
        b = int(u)
        fb = u - b
        x = W / 2 + (hist[a, 0] * (1 - fa) + hist[a + 1, 0] * fa) * scale * H
        y = H / 2 - (hist[a, 1] * (1 - fa) + hist[a + 1, 1] * fa) * scale * H
        X = W / 2 + (hist[b, 0] * (1 - fb) + hist[b + 1, 0] * fb) * scale * H
        Y = H / 2 - (hist[b, 1] * (1 - fb) + hist[b + 1, 1] * fb) * scale * H
        m = int(max(abs(X - x), abs(Y - y))) + 1
        j0_ = (j * .618034) % 1.
        for q in range(m):
            f = (q + j0_) / m
            cx = x + f * (X - x)
            cy = y + f * (Y - y)
            ix = int(np.floor(cx))
            iy = int(np.floor(cy))
            if 0 <= ix < W - 1 and 0 <= iy < H - 1:
                ax = cx - ix
                ay = cy - iy
                for c in range(3):
                    v = add[c] / m
                    D[iy, ix, c] += (1 - ax) * (1 - ay) * v
                    D[iy, ix + 1, c] += ax * (1 - ay) * v
                    D[iy + 1, ix, c] += (1 - ax) * ay * v
                    D[iy + 1, ix + 1, c] += ax * ay * v


class Figure:
    """The fading light. A frame's share of it is 1 - (what is left of the old), so a steady figure settles to the same brightness whatever
    the frame rate and Fade are (FR-011), and a short frame adds less (plan P-7). Fade scales the three times."""

    def __init__(s, circuit, width=480, height=270, fade=1.):
        s.D = np.zeros((height, width, 3))
        s.hist = np.zeros((8192, 2))
        s.k = NAMES.index(circuit)
        s.fade = fade

    def frame(s, samples, hz, gap=None):
        """samples: what arrived since the last frame (the pair before Level). gap: seconds since it, when nothing or less arrived."""
        n = len(samples)
        gap = n / SR if gap is None else gap
        keep = np.exp(-gap / (TAUS * s.fade))
        s.D *= keep
        if n > 1:
            s.hist = np.concatenate((s.hist, samples))[-8192:]
            add = TINT * LIGHT * s.D.shape[0] ** 2 * (1 - np.exp(-n / SR / (TAUS * s.fade))) / LINES
            lines(s.D, s.hist[-8192:], min(n, 4000), LINES, min(4000., SR / hz / 3), SCALE[s.k], add)
        return s.D

    def look(s, gain=1., gray=False):
        d = s.D
        if gray:
            d = np.repeat(d @ np.array([.299, .587, .114])[:, None], 3, 2)
        return 1 - np.exp(-d * gain)


# ---------------------------------------------------------------- the picture codeboxes (pictures are (H, W, 4) float32)
def fade(new, old, keep):
    """codebox_fade.gen: keep = (kr, kg, kb)."""
    k = np.asarray(keep, np.float32)
    old = np.where(np.abs(old[..., :3]) < 100000, old[..., :3], 0)
    out = np.ones_like(new)
    out[..., :3] = old * k + new[..., :3] * (1 - k)
    return out


def look(light, gray=False, bypass=False):
    """codebox_look.gen."""
    d = light[..., :3]
    if gray:
        d = np.repeat((d @ np.array([.299, .587, .114], np.float32))[..., None], 3, -1)
    out = np.ones_like(light)
    out[..., :3] = (1 - np.exp(-d)) * (0 if bypass else 1)
    return out


def small_picture(src, width=128, height=72):
    """codebox_pic.gen: brightness, each cell the mean of 4 x 4 bilinear reads."""
    h, w = src.shape[:2]
    lum = src[..., :3] @ np.array([.299, .587, .114], np.float32)
    at = lambda n, size, cells: ((((np.arange(cells) + .5) / cells)[:, None] + ((np.arange(n) + .5) / n - .5) / cells).ravel() * size - .5)
    x, y = at(4, w, width), at(4, h, height)
    ix, iy = np.clip(np.floor(x).astype(int), 0, w - 2), np.clip(np.floor(y).astype(int), 0, h - 2)
    fx, fy = np.clip(x - ix, 0, 1), np.clip(y - iy, 0, 1)
    v = ((lum[np.ix_(iy, ix)] * (1 - fx) + lum[np.ix_(iy, ix + 1)] * fx) * (1 - fy)[:, None]
         + (lum[np.ix_(iy + 1, ix)] * (1 - fx) + lum[np.ix_(iy + 1, ix + 1)] * fx) * fy[:, None])
    v = v.reshape(height, 4, width, 4).mean((1, 3)).astype(np.float32)
    out = np.ones((height, width, 4), np.float32)
    out[..., :3] = v[..., None]
    return out
