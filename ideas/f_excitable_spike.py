#!/usr/bin/env python3
"""NumPy spike for ideas/f_excitable_spike.md: explicit real-space excitable media.

Run (from the repo root):
    uv run --no-project --with numpy --with scipy --with matplotlib python3 ideas/f_excitable_spike.py PASS
PASS = kin | alive | motion | distinct | all
Outputs go to scratch/experiments/excitable_spike/ (gitignored): *.json and *.png.

Written 2026-12-17 (Claude offline; no Max, no GPU). Nothing here is measured on the GPU.

STEPPER: forward Euler, 5-point Laplacian on u only (v does not diffuse), float32, one step = one
substep, same as ideas/f_rd_stepper_spike.py. h is model length per texel.
  FHN     du/dt = u - u^3/3 - v + lap(u)/h^2      dv/dt = eps (u + a - b v)
  Barkley du/dt = u(1-u)(u - (v+b)/a)/eps + lap(u)/h^2    dv/dt = u - v
Both are standard textbook forms written from memory (see the note's Sources); the FHN default
(eps 0.08, a 0.7, b 0.8) and the Barkley default (a 0.75, b 0.06, eps 0.02) are the usual ones.
Tips (spiral cores) are counted as plaquettes with nonzero winding of the phase atan2(v - <v>, u - <u>).
"""
import json, os, sys
os.environ.setdefault("OMP_NUM_THREADS", "1")
from multiprocessing import Pool
import numpy as np

OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                    "..", "scratch", "experiments", "excitable_spike"))
os.makedirs(OUT, exist_ok=True)
F32 = np.float32

KIN = {  # name: (eps, a, b, rest/excited threshold on u, h default)
    "fhn": dict(eps=0.08, a=0.5, b=0.8, thr=0.0, h=1.0),
    "fhn_slow": dict(eps=0.02, a=0.5, b=0.6, thr=0.0, h=1.0),   # VisualPDE "FHN-Spirals" constants
    "barkley": dict(eps=0.02, a=0.75, b=0.06, thr=0.5, h=0.4),
}


def lap(f, wrap):
    if wrap:
        return (np.roll(f, 1, 0) + np.roll(f, -1, 0) + np.roll(f, 1, 1) + np.roll(f, -1, 1)) - 4 * f
    p = np.pad(f, 1, mode="edge")
    return (p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]) - 4 * f


def step(kind, u, v, p, dt, wrap=True, drive=None):
    inv = F32(1.0 / (p["h"] ** 2))
    L = lap(u, wrap) * inv
    if kind.startswith("fhn"):
        du = u - u * u * u / 3 - v + L
        dv = F32(p["eps"]) * (u + F32(p["a"]) - F32(p["b"]) * v)
    else:
        du = u * (1 - u) * (u - (v + F32(p["b"])) / F32(p["a"])) / F32(p["eps"]) + L
        dv = u - v
    if drive is not None:
        du = du + drive
    return (u + F32(dt) * du).astype(F32), (v + F32(dt) * dv).astype(F32)


def rest(kind, p):
    """Rest state (u, v). FHN: the real root of -u^3/3 + u (1 - 1/b) - a/b = 0 (v = (u + a)/b). Barkley: (0, 0)."""
    if kind.startswith("fhn"):
        a, b = p["a"], p["b"]
        r = np.roots([-1 / 3, 0, (1 - 1 / b), -a / b])
        r = r[np.abs(r.imag) < 1e-9].real
        u = float(r[0]) if len(r) == 1 else float(r[np.argmin(np.abs(r))])
        return u, (u + a) / b
    return 0.0, 0.0


def excitable(kind, p):
    """True if the rest state is stable (trace of the Jacobian < 0)."""
    if kind.startswith("fhn"):
        ur, _ = rest(kind, p)
        return (1 - ur * ur) - p["eps"] * p["b"] < 0
    return p["b"] > 0


def cross_field_seed(kind, p, N):
    """Broken-wave seed: a wave segment moving right over y < N/2 with a refractory tail behind it, rest
    elsewhere. The two free ends curl into a counter-rotating pair of spirals."""
    ur, vr = rest(kind, p)
    u = np.full((N, N), ur, F32); v = np.full((N, N), vr, F32)
    ue, vt = (1.8, 1.0) if kind.startswith("fhn") else (1.0, 0.5)
    band = 8 if kind.startswith("fhn") else 12
    top = slice(0, N // 2)
    u[top, N // 2 - band:N // 2] = ue
    u[top, :N // 2 - band] = ur
    v[top, :N // 2 - band] = vt
    return u, v


def rest_field(kind, p, N):
    ur, vr = rest(kind, p)
    return np.full((N, N), ur, F32), np.full((N, N), vr, F32)


def tips(u, v, amp=None):
    """Count plaquettes with nonzero phase winding. Plaquettes whose state sits within 5% of the rest
    state (relative to the u range) are ignored, so a quiet field counts 0."""
    amp = amp if amp is not None else (3.0 if float(u.max()) > 1.2 or float(u.min()) < -0.2 else 1.0)
    ph = np.arctan2(v - v.mean(), u - u.mean())
    act = (np.abs(u - np.median(u)) > 0.05 * amp)
    act = act | np.roll(act, -1, 0) | np.roll(act, -1, 1) | np.roll(np.roll(act, -1, 0), -1, 1)

    def d(a, b):
        x = b - a
        return (x + np.pi) % (2 * np.pi) - np.pi
    w = d(ph, np.roll(ph, -1, 1)) + d(np.roll(ph, -1, 1), np.roll(np.roll(ph, -1, 1), -1, 0)) \
        + d(np.roll(np.roll(ph, -1, 1), -1, 0), np.roll(ph, -1, 0)) + d(np.roll(ph, -1, 0), ph)
    return int(((np.abs(w) > np.pi) & act).sum())


def cell_period(kind, p, dt, T=400.0):
    """Peak-to-peak period of a single spatially uniform oscillating cell, if there is one (not used for spirals)."""
    return None


# ------------------------------------------------------------------ pass: kin
def kin_run(cfg):
    kind, eps, h, dt, N, T = cfg
    p = dict(KIN[kind]); p["eps"] = eps; p["h"] = h
    u, v = cross_field_seed(kind, p, N)
    steps = int(T / dt)
    rows = np.linspace(N // 8, N - N // 8, 16).astype(int)
    prev = u[rows, N // 2 + 5 * 0 + 20].copy()
    cr = np.zeros(16)
    tipc = []
    every = max(1, int(round(1.0 / dt)))
    with np.errstate(all="ignore"):
        for i in range(steps):
            u, v = step(kind, u, v, p, dt)
            if i % every == 0:
                cur = u[rows, N // 2 + 20]
                if i * dt > T / 3:
                    cr += (prev < p["thr"]) & (cur >= p["thr"])
                prev = cur.copy()
                if i % (every * 10) == 0:
                    tipc.append(tips(u, v))
    finite = bool(np.isfinite(u).all() and np.isfinite(v).all())
    period = float((T * 2 / 3) / cr.mean()) if finite and cr.mean() > 0 else None
    ex = float((u > p["thr"]).mean()) if finite else None
    np.save(os.path.join(OUT, f"kin_{kind}_{eps}_{h}_{dt}.npy"), u)
    return dict(kind=kind, eps=eps, h=h, dt=dt, finite=finite, period=period,
                tips_end=tipc[-1] if tipc else None, tips_max=max(tipc) if tipc else None, excited=ex)


def wave_speed(kind, eps, h):
    """Planar front speed in texels per model time: strip of excited cells in a long rest strip, no flux."""
    p = dict(KIN[kind]); p["eps"] = eps; p["h"] = h
    ur, vr = rest(kind, p)
    W = 200
    u = np.full((8, W), ur, F32); v = np.full((8, W), vr, F32)
    u[:, :10] = (1.8 if kind.startswith("fhn") else 1.0)
    dt = 0.25 * h * h / 4 if kind.startswith("fhn") else 0.01 * h * h
    dt = min(dt, 0.02)
    pos = []
    for i in range(int(60 / dt)):
        u, v = step(kind, u, v, p, dt, wrap=False)
        if i % 50 == 0:
            idx = np.where(u[4] > p["thr"])[0]
            pos.append((i * dt, idx.max() if len(idx) else -1))
    t = np.array([a for a, b in pos]); x = np.array([b for a, b in pos])
    m = (x > 40) & (x < 180)
    if m.sum() < 4:
        return None
    return float(np.polyfit(t[m], x[m], 1)[0])


def pass_kin():
    N, T = 160, 240.0
    cfgs = []
    for kind, eps, h, dts in [("fhn", 0.08, 1.0, [0.24, 0.2, 0.1, 0.05]),
                              ("fhn", 0.04, 1.0, [0.2, 0.1]),
                              ("fhn", 0.08, 1.5, [0.5, 0.45, 0.2]),
                              ("fhn", 0.08, 0.6, [0.09, 0.07, 0.035]),
                              ("barkley", 0.02, 0.4, [0.04, 0.03, 0.02, 0.01, 0.005]),
                              ("barkley", 0.02, 0.6, [0.09, 0.06, 0.04, 0.02, 0.01]),
                              ("barkley", 0.005, 0.4, [0.02, 0.01, 0.005, 0.0025]),
                              ("barkley", 0.001, 0.4, [0.01, 0.005, 0.0025, 0.00125])]:
        for dt in dts:
            cfgs.append((kind, eps, h, dt, N, T))
    with Pool(min(8, os.cpu_count() or 2)) as pool:
        res = pool.map(kin_run, cfgs)
    speeds = {}
    for kind, eps, h in [("fhn", 0.08, 1.0), ("fhn", 0.04, 1.0), ("fhn", 0.08, 1.5), ("barkley", 0.02, 0.4),
                         ("barkley", 0.02, 0.6), ("barkley", 0.005, 0.4), ("barkley", 0.001, 0.4)]:
        speeds[f"{kind} eps{eps} h{h}"] = wave_speed(kind, eps, h)
    for eps in (0.02, 0.01, 0.005):
        res.append(kin_run(("fhn", eps, 1.0, 0.2, 128, 600.0)))
        print(res[-1])
    json.dump(dict(runs=res, speeds=speeds), open(os.path.join(OUT, "kin.json"), "w"), indent=1)
    for r in res:
        print({k: (round(x, 4) if isinstance(x, float) else x) for k, x in r.items()})
    print("front speed (texels / model time):", speeds)


# --------------------------------------------------------------- pass: sweep (FHN excitability)
def fhn_sweep_run(cfg):
    a, b, eps, N, T, dt = cfg
    kind = "fhn"
    p = dict(KIN["fhn"]); p.update(a=a, b=b, eps=eps)
    ur, vr = rest(kind, p)
    # Jacobian at the rest point: stable iff trace < 0 (det > 0 here)
    tr = (1 - ur * ur) - eps * b           # Jacobian trace at rest: < 0 = excitable, > 0 = bulk oscillator
    u, v = cross_field_seed(kind, p, N)
    ue = 1.8
    tipc = []; exc = []
    with np.errstate(all="ignore"):
        for i in range(int(T / dt)):
            u, v = step(kind, u, v, p, dt)
            if i % int(10 / dt) == 0:
                exc.append(float((u > 0).mean()))
                tipc.append(tips(u, v, 3.0))
    return dict(a=a, b=b, eps=eps, rest_u=round(ur, 3), trace=round(tr, 3), finite=bool(np.isfinite(u).all()),
                tips_mid=tipc[len(tipc) // 2], tips_end=tipc[-1], excited_end=round(exc[-1], 4),
                excited_mean_last_half=round(float(np.mean(exc[len(exc) // 2:])), 4))


def pass_sweep():
    N, T, dt = 128, 500.0, 0.1
    cfgs = [(a, 0.8, eps, N, T, dt) for eps in (0.08, 0.04, 0.02) for a in (0.3, 0.4, 0.5, 0.6, 0.7)] + [(0.5, 0.6, 0.02, N, T, dt)]
    with Pool(min(8, os.cpu_count() or 2)) as pool:
        res = pool.map(fhn_sweep_run, cfgs)
    json.dump(res, open(os.path.join(OUT, "fhn_sweep.json"), "w"), indent=1)
    for r in res:
        print(r)


# ----------------------------------------------------------------- pass: alive
def blob(N, cx, cy, r):
    ys, xs = np.mgrid[0:N, 0:N]
    return (((xs - cx) ** 2 + (ys - cy) ** 2) <= r * r)


def alive_run(cfg):
    name, kind, wrap, N, T, seed = cfg
    rng = np.random.default_rng(seed)
    p = dict(KIN[kind])
    dt = 0.2 if kind.startswith("fhn") else 0.02
    P = 48.0 if kind.startswith("fhn") else 4.1            # spiral period in model time, from the kin pass
    kick = 3.0 if kind.startswith("fhn") else 1.0
    u, v = rest_field(kind, p, N)
    ur, vr = rest(kind, p)
    pace = None
    if name == "none":
        u[blob(N, N // 2, N // 2, 6)] = ur + kick
    elif name in ("vortex", "vortex_wall"):
        u, v = cross_field_seed(kind, p, N)
    elif name == "pacemaker":
        # a small patch with the excitability raised past the oscillation threshold (a: FHN down to 0.0; Barkley b -> 0.0)
        pace = blob(N, N // 3, N // 2, 4)
        u = (u + F32(1e-2) * rng.standard_normal((N, N))).astype(F32)
    elif name.startswith("noise"):
        pass
    frames_dt = 8 * dt                 # model time per frame at 8 substeps
    nsteps = int(T / dt)
    rate = float(name.split("_")[1]) / P if name.startswith("noise") else 0.0   # kicks per model time per 1e4 texels (given per period)
    tr = []
    per = max(1, int(round(P / 20 / dt)))
    with np.errstate(all="ignore"):
        for i in range(nsteps):
            drive = None
            if name.startswith("noise") and i % 8 == 0:
                n = rng.poisson(rate * (N * N / 1e4) * frames_dt)
                if n:
                    m = np.zeros((N, N), bool)
                    for _ in range(n):
                        m |= blob(N, rng.integers(0, N), rng.integers(0, N), 3)
                    u = np.where(m, np.maximum(u, F32(ur + kick)), u).astype(F32)
            if pace is not None:
                pp = dict(p)
                if kind.startswith("fhn"):
                    # patch: a lowered toward oscillation (a < ~0.4 gives a limit cycle for eps .08, b .8)
                    a_map = np.where(pace, F32(0.0), F32(p["a"]))
                    inv = F32(1.0 / p["h"] ** 2)
                    du = u - u ** 3 / 3 - v + lap(u, wrap) * inv
                    dv = F32(p["eps"]) * (u + a_map - F32(p["b"]) * v)
                    u, v = (u + F32(dt) * du).astype(F32), (v + F32(dt) * dv).astype(F32)
                else:
                    b_map = np.where(pace, F32(-0.1), F32(p["b"]))
                    inv = F32(1.0 / p["h"] ** 2)
                    du = u * (1 - u) * (u - (v + b_map) / F32(p["a"])) / F32(p["eps"]) + lap(u, wrap) * inv
                    dv = u - v
                    u, v = (u + F32(dt) * du).astype(F32), (v + F32(dt) * dv).astype(F32)
            else:
                u, v = step(kind, u, v, p, dt, wrap)
            if i % per == 0:
                tr.append((i * dt, float((u > p["thr"]).mean()), tips(u, v)))
    tr = np.array(tr)
    q = len(tr) // 4
    last = tr[-q:]
    snap = u.copy()
    np.save(os.path.join(OUT, f"alive_{name}_{kind}_{'w' if wrap else 'nf'}.npy"), snap)
    return dict(name=name, kind=kind, wrap=wrap, finite=bool(np.isfinite(u).all()),
                excited_last_quarter=float(last[:, 1].mean()), tips_last_quarter=float(last[:, 2].mean()),
                excited_at=[(float(a), round(float(b), 4), int(c)) for a, b, c in tr[:: max(1, len(tr) // 8)]])


def pass_alive():
    N = 192
    cfgs = []
    for kind, T in (("fhn", 600.0), ("barkley", 300.0)):
        cfgs += [("none", kind, True, N, T, 1), ("vortex", kind, True, N, T, 1),
                 ("vortex_wall", kind, False, N, T, 1), ("pacemaker", kind, False, N, T, 1)]
        for rate in (0.3, 1.0, 4.0):
            cfgs.append((f"noise_{rate}", kind, True, N, T, 3))
    with Pool(min(8, os.cpu_count() or 2)) as pool:
        res = pool.map(alive_run, cfgs)
    json.dump(res, open(os.path.join(OUT, "alive.json"), "w"), indent=1)
    for r in res:
        print(r["name"], r["kind"], "wrap" if r["wrap"] else "wall", "finite", r["finite"],
              "excited %.4f tips %.1f" % (r["excited_last_quarter"], r["tips_last_quarter"]))
        print("    ", r["excited_at"])


# ------------------------------------------------------------------- pass: long
def long_run(cfg):
    kind, wrap, seed, T, N = cfg
    rng = np.random.default_rng(seed)
    p = dict(KIN[kind])
    dt = 0.2 if kind == "fhn" else 0.02
    ur, vr = rest(kind, p)
    u, v = cross_field_seed(kind, p, N)
    # random variant: roll the seed, change its length
    L = int(rng.integers(N // 3, 2 * N // 3))
    u2 = np.full((N, N), ur, F32); v2 = np.full((N, N), vr, F32)
    u2[:L] = u[: N // 2][:1].repeat(L, 0) if False else u[0]
    v2[:L] = v[0]
    u, v = np.roll(u2, (int(rng.integers(N)), int(rng.integers(N))), (0, 1)), np.roll(v2, (0, 0), (0, 1))
    # (v rolled with the same shift)
    sh = (int(rng.integers(N)), int(rng.integers(N)))
    u, v = np.roll(u2, sh, (0, 1)), np.roll(v2, sh, (0, 1))
    dead_at = None
    ex = []
    tp = []
    per = int(20 / dt)
    with np.errstate(all="ignore"):
        for i in range(int(T / dt)):
            u, v = step(kind, u, v, p, dt, wrap)
            if i % per == 0:
                f = float((u > p["thr"]).mean())
                ex.append(f)
                tp.append(tips(u, v))
                if f == 0.0 and dead_at is None:
                    dead_at = i * dt
    return dict(kind=kind, wrap=wrap, seed=seed, T=T, finite=bool(np.isfinite(u).all()), dead_at=dead_at,
                excited_last=ex[-1], tips_last=tp[-1], tips_max=max(tp), tips_min_after_100=int(min(tp[5:])))


def pass_long():
    cfgs = []
    for kind, T in (("fhn", 8000.0), ("barkley", 1600.0)):
        for wrap in (True, False):
            for seed in range(4):
                cfgs.append((kind, wrap, seed, T, 128))
    with Pool(min(8, os.cpu_count() or 2)) as pool:
        res = pool.map(long_run, cfgs)
    json.dump(res, open(os.path.join(OUT, "long.json"), "w"), indent=1)
    for r in res:
        print(r)


# ----------------------------------------------------------------- pass: motion
def frames_disc(H, W, speed, n, radius=12, textured=False, seed=0):
    rng = np.random.default_rng(seed)
    ys, xs = np.mgrid[0:H, 0:W]
    bg = None
    if textured:
        from scipy.ndimage import gaussian_filter
        bg = gaussian_filter(rng.random((H, W * 3)), 3)
        bg = (bg - bg.min()) / (bg.max() - bg.min())
    out = []
    for t in range(n):
        cx = (20 + speed * t) % (W - 40) + 20
        img = ((xs - cx) ** 2 + (ys - H / 2) ** 2 <= radius ** 2).astype(F32)
        if textured:
            img = np.clip(0.6 * img + 0.4 * bg[:, int(speed * t) % (2 * W): int(speed * t) % (2 * W) + W], 0, 1)
        out.append(img.astype(F32))
    return out


def lk_mag(a, b, win=7, det_lo=1e-4):
    """Single-scale Lucas-Kanade flow magnitude with a determinant mask (a simple stand-in for f_vf_lk)."""
    from scipy.ndimage import uniform_filter
    Ix = (np.roll(b, -1, 1) - np.roll(b, 1, 1)) / 2
    Iy = (np.roll(b, -1, 0) - np.roll(b, 1, 0)) / 2
    It = b - a
    Sxx, Syy, Sxy = (uniform_filter(Ix * Ix, win), uniform_filter(Iy * Iy, win), uniform_filter(Ix * Iy, win))
    Sxt, Syt = uniform_filter(Ix * It, win), uniform_filter(Iy * It, win)
    det = Sxx * Syy - Sxy ** 2
    ok = det > det_lo * 0.01
    safe = np.where(ok, det, 1.0)
    u = np.where(ok, -(Syy * Sxt - Sxy * Syt) / safe, 0)
    v = np.where(ok, -(Sxx * Syt - Sxy * Sxt) / safe, 0)
    return np.hypot(u, v).astype(F32), ok


def motion_run(cfg):
    stim, speed, textured, gain = cfg
    kind = "fhn"
    p = dict(KIN[kind])
    H, W = 144, 256
    dt = 0.2
    S = 8
    u, v = rest_field(kind, p, 1)
    u = np.full((H, W), u[0, 0], F32); v = np.full((H, W), v[0, 0], F32)
    ur = float(u[0, 0])
    fr = frames_disc(H, W, speed, 260, textured=textured)
    tr = []
    prev = fr[0]
    snap = None
    for t in range(1, 260):
        cur = fr[t]
        if stim == "diff_abs":
            s = np.abs(cur - prev)
        elif stim == "diff_pos":
            s = np.maximum(cur - prev, 0)
        elif stim == "lk":
            m, ok = lk_mag(prev, cur)
            s = np.minimum(m, 4.0) / 4.0
        s = np.where(s > 0.02, s, 0)       # a noise floor
        u = np.minimum(u + F32(gain) * s.astype(F32), F32(1.8)).astype(F32)
        for _ in range(S):
            u, v = step(kind, u, v, p, dt, wrap=False)
        prev = cur
        tr.append(float((u > 0).mean()))
        if t == 150:
            snap = u.copy()
    cx = (20 + speed * 150) % (W - 40) + 20
    row = snap[H // 2]
    ex = np.where(row > 0)[0]
    trail = float(cx - ex.min()) if len(ex) else 0.0
    ahead = float(ex.max() - cx) if len(ex) else 0.0
    np.save(os.path.join(OUT, f"motion_{stim}_{speed}_{int(textured)}.npy"), snap)
    return dict(stim=stim, speed=speed, textured=textured, gain=gain, excited_mean=float(np.mean(tr[100:])),
                excited_max=float(np.max(tr)), trail_len=trail, ahead_len=ahead,
                stim_cells_mean=float((s > 0).mean()))


def pass_motion():
    cfgs = []
    for stim in ("diff_abs", "diff_pos", "lk"):
        for speed in (0.5, 2.0, 6.0):
            cfgs.append((stim, speed, False, 3.0))
    for stim in ("diff_abs", "lk"):
        cfgs.append((stim, 2.0, True, 3.0))
        cfgs.append((stim, 2.0, True, 0.8))
    with Pool(min(8, os.cpu_count() or 2)) as pool:
        res = pool.map(motion_run, cfgs)
    json.dump(res, open(os.path.join(OUT, "motion.json"), "w"), indent=1)
    for r in res:
        print({k: (round(x, 4) if isinstance(x, float) else x) for k, x in r.items()})


# --------------------------------------------------------------- pass: distinct
def cgl_run(N=128, L=100.0, dt=0.1, c1=2.0, eps=-1.0, T=600.0, seed=0):
    rng = np.random.default_rng(seed)
    c3 = np.clip((eps - 1) / c1, -3, 2)
    k = 2 * np.pi * np.fft.fftfreq(N, d=L / N)
    k2 = k[:, None] ** 2 + k[None, :] ** 2
    half = np.exp((1 - (1 + 1j * c1) * k2) * dt / 2)
    A = (0.1 * (rng.standard_normal((N, N)) + 1j * rng.standard_normal((N, N)))).astype(np.complex128)
    for _ in range(int(T / dt)):
        A = np.fft.ifft2(np.fft.fft2(A) * half)
        m = np.abs(A) ** 2
        A = A / np.sqrt(1 + 2 * m * dt) * np.exp(-1j * (c3 / 2) * np.log(1 + 2 * m * dt))
        A = np.fft.ifft2(np.fft.fft2(A) * half)
    return A


def pass_distinct():
    out = {}
    # (1) FHN: collision of two rings annihilates, medium returns to rest
    kind = "fhn"; p = dict(KIN[kind]); N = 192; dt = 0.2
    u, v = rest_field(kind, p, N)
    u[blob(N, N // 3, N // 2, 5)] = 1.8; u[blob(N, 2 * N // 3, N // 2, 5)] = 1.8
    trace = []
    for i in range(int(400 / dt)):
        u, v = step(kind, u, v, p, dt, wrap=True)
        if i % 40 == 0:
            trace.append((i * dt, float((u > 0).mean())))
    out["fhn_two_rings_excited_fraction"] = [(round(a, 1), round(b, 4)) for a, b in trace]
    out["fhn_two_rings_final_excited"] = float((u > 0).mean())
    out["fhn_two_rings_final_u_range"] = (float(u.min()), float(u.max()))
    # (2) FHN one pulse in a quiet medium: quiet after, nothing self-starts
    # (3) CGL: self-sustaining everywhere, excited fraction = fraction with |A| > 0.5
    A = cgl_run()
    out["cgl_fraction_amp_above_half"] = float((np.abs(A) > 0.5).mean())
    out["cgl_amp_min_max"] = (float(np.abs(A).min()), float(np.abs(A).max()))
    # (4) WC mirror (GPLv3, imported to run only): is a quiet WC medium excitable by a local kick?
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tests", "modules", "wc"))
    try:
        import wc_parity_mirror as wc
        n = 128
        rng = np.random.default_rng(0)
        st = wc.seed_state(n, rng)
        # free run with no pulse (s = 0)
        z = np.zeros((n, n), F32)
        for fr in range(800):
            st = wc.step(st, fr, s=F32(0.0))
        e_free = st[..., 0]
        out["wc_free_E_mean_std"] = (float(e_free.mean()), float(e_free.std()))
        # kick a quiet WC: uniform E, no pulse, then a local pulse for 20 frames, then watch
        q = np.zeros((n, n, 4), F32); q[..., 0] = e_free.mean(); q[..., 1] = st[..., 1].mean(); q[..., 3] = 1.0
        for fr in range(800):
            q = wc.step(q, fr, s=F32(0.0))
        base = float(q[..., 0].std())
        kick = np.zeros((n, n), F32); kick[blob(n, n // 2, n // 2, 6)] = 0.6
        sd = []
        for fr in range(800):
            q = wc.step(q, fr, s=kick if fr < 20 else F32(0.0))
            sd.append(float(q[..., 0].std()))
        out["wc_quiet_E_std_before_kick"] = base
        out["wc_E_std_after_kick_at_50_200_400_799"] = [sd[i] for i in (50, 200, 400, 799)]
    except Exception as e:  # noqa
        out["wc_error"] = repr(e)
    json.dump(out, open(os.path.join(OUT, "distinct.json"), "w"), indent=1)
    for k, x in out.items():
        print(k, x)


def plot_montage():
    """Contact sheets of the saved fields (u) for a quick look: scratch/experiments/excitable_spike/*.png"""
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    import glob
    for pat, name, cols in [("motion_*.npy", "motion.png", 4), ("alive_*.npy", "alive.png", 4), ("kin_*.npy", "kin.png", 5)]:
        files = sorted(glob.glob(os.path.join(OUT, pat)))
        if not files:
            continue
        rows = (len(files) + cols - 1) // cols
        fig, axs = plt.subplots(rows, cols, figsize=(3.2 * cols, 2.6 * rows))
        for ax in np.ravel(axs):
            ax.axis("off")
        for ax, f in zip(np.ravel(axs), files):
            ax.imshow(np.load(f), cmap="magma", interpolation="nearest")
            ax.set_title(os.path.basename(f)[:-4], fontsize=6)
        fig.tight_layout()
        fig.savefig(os.path.join(OUT, name), dpi=90)
        plt.close(fig)


if __name__ == "__main__":
    which = sys.argv[1] if len(sys.argv) > 1 else "all"
    passes = {"plot": plot_montage, "long": pass_long, "kin": pass_kin, "sweep": pass_sweep, "alive": pass_alive, "motion": pass_motion, "distinct": pass_distinct}
    for name, fn in passes.items():
        if which in (name, "all"):
            print("==", name)
            fn()
