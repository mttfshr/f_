"""test_faraday.py -- tier-1 tests of tests/modules/faraday/faraday_mirror.py (.specify/stable/f_faraday/tasks.md, T007 and T008).

The limits are the spike's (ideas/faraday_spike.py L1 to L6, P1), set before this file was written. Ground truth for one step
is `reference_step`, float64 and written straight from the equation, without the packing.

    tests/run.sh -q tests/modules/faraday/test_faraday.py                 about a minute
    BENCH_SLOW=1 tests/run.sh -q tests/modules/faraday/test_faraday.py    adds five minutes of play at every dial corner
"""
import sys
from itertools import product
from multiprocessing import Pool

import numpy as np

from harness import check, note, run, slow
import faraday_mirror as M
from faraday_mirror import N, Params, Sheet, cycles

KINDS = {"stripes": {}, "squares": dict(square=1.0), "hexagons": dict(skew=1.0)}
SEEDS = range(4)
contrast = lambda u: float(np.clip(0.5 + 0.4 * u, 0, 1).std())     # .05 counts as visible


def fan(fn, jobs):
    with Pool(min(len(jobs), 10)) as pool:
        return pool.map(fn, jobs, 1)


def bins(aspect=1.0, n=N):
    m = np.fft.fftfreq(n) * n
    return np.meshgrid(m * max(1 / aspect, 1), m * max(aspect, 1))


def ring_power(u, hz):
    X, Y = bins()
    return float((np.abs(np.fft.fft2(u)) ** 2)[np.abs(np.hypot(X, Y) / cycles(hz) - 1) < 0.15].sum())


def peak_count(u, hz):
    """Directions on the pitch's ring, both half turns: 2 stripes, 4 squares, 6 hexagons (the spike's counter)."""
    F = np.abs(np.fft.fft2(u)) ** 2
    X, Y = bins()
    m = np.abs(np.hypot(X, Y) / cycles(hz) - 1) < 0.2
    h = np.bincount(((np.degrees(np.arctan2(Y[m], X[m])) % 180) // 2).astype(int), F[m], 90)[:90]
    g = np.exp(-0.5 * (np.arange(-6, 7) / 2) ** 2)
    h = np.convolve(np.r_[h[-6:], h, h[:6]], g / g.sum(), "valid")
    got = []
    for i in np.argsort(h)[::-1]:
        if h[i] < 0.3 * h.max():
            break
        if h[i] >= h[i - 1] and h[i] >= h[(i + 1) % 90] and all(min(abs(i - j), 90 - abs(i - j)) * 2 >= 15 for j in got):
            got.append(i)
    return 2 * len(got)


def smooth_field(n, seed, amp=1.0, detail=9):
    r = np.random.default_rng(seed)
    X, Y = bins(n=n)
    u = np.fft.ifft2(np.fft.fft2(r.standard_normal((n, n))) * np.exp(-(np.hypot(X, Y) / detail) ** 2)).real
    return amp * u / u.std()


# ---------------------------------------------------------------- one step

def reference_step(u, p, pic):
    n = len(u)
    kx, ky = (a / float(cycles(p.hz)) for a in bins(p.aspect, n))
    half = lambda a: np.where(np.abs(np.abs(a) - np.abs(a).max()) < 1e-9, 0, a)       # no slope at the unpaired bin
    grad = lambda f, k: np.fft.ifft2(1j * half(k) * np.fft.fft2(f)).real
    e = (p.loud - 0.2) / 0.8
    here = e
    if pic is not None:
        here = (p.loud * np.clip((pic - 0.3) * 2.5, 0, 1) - 0.2) / 0.8
        here = np.where(here < 0, 8 * here, here)
    g = 0.95 * p.square
    ux, uy = grad(u, kx), grad(u, ky)
    q = g * np.minimum(ux ** 2 + uy ** 2, 3)
    f = (here - e) * u + 1.2 * p.skew * np.minimum(u * u, 4) - (1 - g) * u ** 3 + grad(q * ux, kx) + grad(q * uy, ky)
    L = 12 * (e - 4 * (kx ** 2 + ky ** 2 - 1) ** 2)
    U = np.exp(L * p.dt) * np.fft.fft2(u) + 12 * np.expm1(L * p.dt) / L * np.fft.fft2(f)
    v = np.fft.ifft2(U).real
    return v, grad(v, kx), grad(v, ky)


def one_step(u, p, pic):
    """The mirror's own stages from a given height, noise floor off: real -> fx fy -> spec -> iy ix."""
    ux, uy = slopes(u, p)
    lin = M.texture(*u.shape)
    lin[..., 0], lin[..., 1], lin[..., 2] = u, ux, uy
    floor, M.FLOOR = M.FLOOR, M.F32(0)
    try:
        hold = M._fft2(M.real_stage(lin, p, pic), p.fast_fft)
    finally:
        M.FLOOR = floor
    return M._fft2(M.spec_stage(hold, p), p.fast_fft, inverse=True)


def slopes(u, p):
    out = []
    for a in bins(p.aspect, len(u)):
        k = np.where(np.isclose(np.abs(a), np.abs(a).max()), 0, a) / float(cycles(p.hz))
        out.append(np.fft.ifft2(1j * k * np.fft.fft2(u)).real)
    return out


def test_one_step_matches_the_equation():
    """Every term, frame shape and the picture, against float64. This is what proves the packing."""
    y, x = np.mgrid[:N, :N] / N
    pic = (0.5 + 0.5 * np.sin(6 * x) * np.cos(5 * y)).astype(np.float32)
    for asp, sq, sk, pc in ((1.0, 0, 0, None), (16 / 9, 1, 0, None), (9 / 16, 0.5, 0.7, None), (16 / 9, 1, 1, pic)):
        p = Params(hz=196.0, loud=0.8, square=sq, skew=sk, aspect=asp)
        u = smooth_field(N, 3, 0.8)
        got, want = one_step(u, p, pc), reference_step(u, p, pc)
        for name, a, b in zip(("height", "slope across", "slope down"), np.moveaxis(got[..., :3], -1, 0), want):
            check(f"aspect {asp:.2f} Square {sq} Skew {sk} {'picture' if pc is not None else ''}: {name}", np.abs(a - b).max(), 1e-4)


def test_fast_transform_matches_the_gpu_loop():
    n = 32
    p = Params(hz=30.0, square=1.0, skew=0.5)
    u = smooth_field(n, 1, 0.5)
    a, b = (one_step(u, p.with_(fast_fft=f), None) for f in (True, False))
    check("np.fft against the per-pixel loop, 32 square", np.abs(a - b).max(), 1e-4)


def test_jolt_is_real_and_the_right_size():
    """P-7: with (u + i ux) packed, noise that is not a real picture would leak between height and slope."""
    for hz, asp in ((165.0, 1.0), (330.0, 16 / 9)):
        p = Params(hz=hz, loud=1.0, aspect=asp)
        stds = []
        for salt in range(12):
            lin = M._fft2(M.spec_stage(M.texture(N, N), p, rise=1.0, salt=salt), True, inverse=True)
            stds.append(lin[..., 0].std())
        ux, uy = slopes(lin[..., 0].astype(np.float64), p)
        check(f"{hz:.0f} Hz: slope outputs are the slopes of the height", max(np.abs(lin[..., 1] - ux).max(), np.abs(lin[..., 2] - uy).max()), 1e-5)
        check(f"{hz:.0f} Hz: fourth channel empty", np.abs(lin[..., 3]).max(), 1e-5)
        check(f"{hz:.0f} Hz: jolt size, relative to {float(M.JOLT)}", abs(np.mean(stds) / float(M.JOLT) - 1), 0.15)


# ---------------------------------------------------------------- played

def _timings(job):
    kind, seed = job
    p = Params(hz=165.0, loud=0.6, **KINDS[kind])
    first = lambda cond, s, q, secs=10: next(((i + 1) * q.dt for i in range(int(secs / q.dt)) if cond(s.frame(q))), 99.0)
    appear = first(lambda u: contrast(u) > 0.05, Sheet(seed), p)
    change = []
    for a, b in ((110.0, 220.0), (220.0, 110.0)):
        s = Sheet(seed).run(6, p.with_(hz=a))
        change.append(first(lambda u: ring_power(u, b) > ring_power(u, a) and contrast(u) > 0.05, s, p.with_(hz=b)))
    s = Sheet(seed).run(6, p)
    before = s.u.std()
    flat = first(lambda u: u.std() < 0.05 * before, s, p.with_(loud=0.0))
    low = contrast(Sheet(seed).run(10, p.with_(loud=0.1)).u)
    return kind, appear, max(change), flat, low


def test_playing_times():
    out = fan(_timings, list(product(KINDS, SEEDS)))
    for kind in KINDS:
        rows = np.array([o[1:] for o in out if o[0] == kind]).max(axis=0)
        check(f"{kind}: seconds until a pattern shows", rows[0], 1.5)
        check(f"{kind}: seconds until a new pitch has taken over and shows", rows[1], 2.0)
        check(f"{kind}: seconds until silence is flat", rows[2], 2.0)
        check(f"{kind}: contrast below the threshold loudness", rows[3], 0.01)


def _type(job):
    dials, seed = job
    return peak_count(Sheet(seed).run(20, Params(hz=165.0, loud=0.35, **dict(dials))).u, 165.0)


def test_squares_and_hexagons():
    """Loudness .35, 165 Hz, read at 20 s on four starts (spec, story 3)."""
    sq, hx = (("square", 1.0),), (("skew", 0.5),)
    got = fan(_type, [(sq, s) for s in SEEDS] + [(hx, s) for s in SEEDS])
    note("directions, Square 1 then Skew .5", got)
    check("starts that are not squares", sum(g != 4 for g in got[:4]), 0)
    check("starts that are not hexagons", sum(g != 6 for g in got[4:]), 0)


def _growth(job):
    fps, seed = job
    p = Params(hz=165.0, loud=0.4, square=1.0, dt=1 / fps)
    s, last, t = Sheet(seed), 0.0, 0
    while t < 10:                                          # time to half the settled size, between frames
        now = float(s.frame(p).std())
        t += p.dt
        if now >= 0.3:
            return t - p.dt * (now - 0.3) / (now - last)
        last = now
    return 99.0


def test_frame_rate_does_not_change_growth():
    got = fan(_growth, [(f, s) for f in (60, 30) for s in range(8)])
    a, b = np.mean(got[:8]), np.mean(got[8:])
    note("seconds to std .3 at 60 and 30 fps, mean of 8 starts", (round(a, 3), round(b, 3)))
    check("growth time, 30 against 60 fps", abs(b / a - 1), 0.10)


def _picture(job):
    hz, name, seed = job
    y, x = np.mgrid[:N, :N] - N / 2
    if name == "disc":
        pic = (np.hypot(x, y) < 60).astype(np.float32)
    else:
        pic = np.clip(0.5 + 0.35 * smooth_field(N, 40 + seed, detail=4), 0, 1).astype(np.float32)
    p = Params(hz=hz, loud=1.0, square=1.0)
    u, d = Sheet(seed).run(8, p, pic).u, M.picture_drive(pic)
    return float(np.sqrt((u[d >= 0.8] ** 2).mean() / (u[d <= 0.1] ** 2).mean()))


def test_picture_places_the_waves():
    """T004's limit: bright parts at least 5 times the dark. The soft picture is made up; real footage was run in T004.
    Its blobs are coarser than a wave on purpose. Changed after the first run (limit untouched): with detail 9 (about 6 blobs
    across, against 7 waves at 110 Hz) the ratio was 3.6, and the spike gives the same on the same picture (3.7), so it is the
    model's limit, not the mirror's: waves cannot follow detail finer than themselves."""
    jobs = [(hz, name, s) for hz in (110.0, 196.0, 330.0) for name in ("disc", "soft") for s in SEEDS]
    got = fan(_picture, jobs)
    for hz in (110.0, 196.0, 330.0):
        for name in ("disc", "soft"):
            worst = min(g for g, j in zip(got, jobs) if j[:2] == (hz, name))
            note(f"{hz:.0f} Hz, {name}: bright over dark at worst", round(worst, 1))
            check(f"{hz:.0f} Hz, {name}: 5 over that", 5 / worst, 1.0)


# ---------------------------------------------------------------- outlets

def test_outlets():
    p = Params(hz=165.0, square=1.0, aspect=16 / 9)
    s = Sheet(2).run(3, p)
    h = M.encode_height(s.lin, p.with_(sway=0.0))[..., 0].astype(np.float64)
    v = M.encode_slope(s.lin, p.with_(sway=0.0)).astype(np.float64)
    vx, vy = (v[..., 0] * 2 - 1) * p.aspect, v[..., 1] * 2 - 1
    u = s.u.astype(np.float64)
    # slope against the height's own differences, on screen: both sides per wave, so the same scale
    d = lambda ax, k: (np.roll(u, -1, ax) - np.roll(u, 1, ax)) * N / (4 * np.pi) * k / float(cycles(p.hz))
    gx, gy = d(1, 1.0), d(0, p.aspect)
    m = np.hypot(gx, gy)
    big = m > 0.2 * m.max()
    cos = (gx * vx + gy * vy)[big] / (m * np.hypot(vx, vy))[big]
    check("slope direction against the height's differences, 1 - cos", 1 - cos.min(), 0.02)
    check("slope length against the height's differences", np.abs(np.hypot(vx, vy) - np.tanh(m)).max(), 0.05)
    check("height outlet is .5 + .4 u", np.abs(h - np.clip(0.5 + 0.4 * u, 0, 1)).max(), 1e-6)
    b, bv = M.encode_height(s.lin, p, bypass=True), M.encode_slope(s.lin, p, bypass=True)
    check("bypass: black, alpha 1", np.abs(b - [0, 0, 0, 1]).max(), 0)
    check("bypass: neutral vecfield", np.abs(bv - [0.5, 0.5, 0.5, 1]).max(), 0)
    check("tall frame stays in range", float(np.abs(M.encode_slope(s.lin * 20, p.with_(aspect=9 / 16)) - 0.5).max()), 0.5)


def test_sway_only_scales_the_way_out():
    p = Params(square=1.0)
    a, b = Sheet(1).run(1, p.with_(sway=0.0)), Sheet(1).run(1, p.with_(sway=1.0))
    check("solver state, Sway 0 against 1", np.abs(a.hold - b.hold).max(), 0)
    full = p.with_(sway=1.0)
    up, down = M.encode_height(a.lin * 0.5, full, 0.0), M.encode_height(a.lin * 0.5, full, 0.5)
    check("a full sway turns the picture over", np.abs(up[..., 0] + down[..., 0] - 1).max(), 1e-6)
    check("default sway stays between .8 and 1", max(1 - M.sway_factor(p, 0.0), 0.8 - M.sway_factor(p, 0.5)), 1e-6)


def test_restart_and_bad_values():
    p = Params(square=1.0)
    s = Sheet(0).run(1, p)
    bad = s.hold.copy()
    bad[3, 4, 0], bad[9, 9, 2] = np.nan, np.inf
    check("a NaN in the state does not spread", float(not np.isfinite(M.frame(bad, p)[0]).all()), 0)
    check("restart leaves only the noise floor", M.frame(s.hold, p, restart=True)[1].std(), 1e-6)


def _corner(job):
    hz, loud, sq, sk, asp, fps, secs = job
    p, s, worst = Params(hz=hz, loud=loud, square=sq, skew=sk, aspect=asp, dt=1 / fps), Sheet(1), 0.0
    for i in range(int(secs * fps)):
        u = s.frame(p)
        if i % 30 == 29:
            worst = max(worst, float(np.abs(u).max()))
    return worst, job


CORNERS = [(hz, 1.0, sq, sk, asp) for hz in (55.0, 880.0) for sq in (0.0, 1.0) for sk in (0.0, 1.0) for asp in (1.0, 16 / 9)]


def _bounded(secs, rates):
    worst, job = max(fan(_corner, [c + (f, secs) for c in CORNERS for f in rates]))
    note("largest height, at (pitch, loudness, Square, Skew, aspect, fps, seconds)", (round(worst, 2), job))
    # the state is clamped at U_CAP, so the limit sits well under it: touching the clamp is a failure
    check(f"largest height over {len(CORNERS) * len(rates)} corners, {secs} s", worst, 7.0)


def test_bounded_10_seconds():
    _bounded(10, (30,))


@slow
def test_bounded_five_minutes():
    _bounded(300, (30, 60))


if __name__ == "__main__":
    sys.exit(run(globals()))
