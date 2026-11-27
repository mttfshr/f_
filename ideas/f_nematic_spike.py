"""
f_nematic_spike.py -- NumPy spike for ideas/f_nematic.md (diagnostic, not a regression gate).

Answers, with numbers, the open questions in the note (everything there was [memory]):

  Level B  relaxational 2D Q-tensor, q = S (cos 2phi, sin 2phi), Landau-de Gennes bulk term
           (in 2D the cubic term vanishes, so it is a real-coefficient complex Ginzburg-
           Landau / XY form) plus an elastic Laplacian:
               q_t = K lap q + A q (1 - |q|^2)
           Stepped two ways: explicit 5-point FD, and semi-implicit spectral (Laplacian
           implicit per Fourier bin, bulk term explicit).
  Level C  Level B plus an overdamped Stokes flow driven by an active force f = zeta div(Q):
               (gam - eta lap) u + grad p = zeta div(Q),  div u = 0
               q_t + u.grad q - 2 Om (-q2, q1) - lam (Exx, Exy) = K lap q + A q (1 - |q|^2)
           Om = (dx uy - dy ux)/2, E = symmetric strain. Conventions are mine, not checked
           against a source (see the note). No elastic back-stress, no dealiasing.

Units: core size sqrt(K/A) = 1, relaxation time 1/(Gamma A) = 1, dx = 0.5, so N=128 is a
64 x 64 box and N=256 a 128 x 128 box (same physics, bigger box). float64 unless stated.

Run count (plan as executed; pass 1 took ~30 s, pass 2 ~65 s, extra ~60 s, far under the
10-minute budget; see the note's Spike result section for results):
  PASS 1 (coarse), `python3 ideas/f_nematic_spike.py pass1`  [6 workers]
    a  B semi-implicit dt scan:   2 grids x 6 dt x 1 seed (soak T=300)           = 12 runs
    b  B explicit-FD dt_max:      2 grids x ~10 bisection trials x 400 steps     = 20 trials
    c  B coarsening T=2000 dt=0.5: 128^2 x seeds 0,1,2 ; 256^2 x seeds 0,1       =  5 runs
    d  C scan at 128^2, dt=0.05, T=300: zeta {0.5,1,2,4,8} x sign {+,-} x lam {0,1}
       plus zeta=0 x lam {0,1}, seed 0                                           = 22 runs
  PASS 2 (refinement), `python3 ideas/f_nematic_spike.py pass2 --zeta Z --sign S --lam L`
    e  C developed-state snapshots (T=200, dt=0.05): 128^2 and 256^2             =  2 runs
    f  C dt_max bisection from the snapshot, 128^2 and 256^2 (<=800 steps/trial) = ~24 trials
    g  C long runs with defect tracking: 128^2 x seeds 0,1,2 (T=600)             =  3 runs
    h  Lyapunov twin runs (1e-6 perturbation) active + passive control, 128^2    =  2 pairs
    i  float32 vs float64 from the same snapshot, 128^2                          =  2 runs
    j  tensor emission test + PNGs on the 256^2 snapshot                         =  1 test
    k  per-step cost, serial, N=128 and 256, B-semi, B-FD, C (median of 30)
  EXTRA (third stage, added after pass 1 ran 4x faster than planned): `... extra`
    l  activity threshold, N=128, T=600: zeta {0.05,0.1,0.2,0.3} x seeds 0,1 (lam 0),
       zeta {+-0.1,+-0.3} lam 1 seed 0                                           = 12 runs
    m  C dt_max from a developed state at 128^2 for 7 (zeta, lam) pairs          = ~60 trials
    n  grid spacing dx in {0.5,0.75,1,1.5,2}, N=128, zeta=2, T=300               =  5 runs
  Everything is saved to scratch/experiments/nematic_spike/ (gitignored).

Run: uv run --no-project --with numpy python3 ideas/f_nematic_spike.py pass1
     uv run --no-project --with numpy --with matplotlib python3 ideas/f_nematic_spike.py pass2 ...
"""
import argparse
import json
import os
import sys
import time
from multiprocessing import Pool

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "scratch", "experiments", "nematic_spike")
DX = 0.5
TWO_PI = 2.0 * np.pi
TRK = 0.5            # time between tracking frames (core displacement per frame ~0.7)
QBAD = 5.0           # |q| above this (or non-finite) counts as a blow-up (steady state is 1)


# --------------------------------------------------------------------------- simulator
class Sim:
    def __init__(self, n, dtype=np.float64, K=1.0, A=1.0, gam=0.1, eta=1.0):
        self.n, self.dtype = n, dtype
        self.K, self.A, self.gam, self.eta = K, A, gam, eta
        ky = TWO_PI * np.fft.fftfreq(n, d=DX)
        kx = TWO_PI * np.fft.rfftfreq(n, d=DX)
        self.kx = kx[None, :].astype(dtype)
        self.ky = ky[:, None].astype(dtype)
        k2 = (self.kx ** 2 + self.ky ** 2).astype(dtype)
        self.k2 = k2
        k2s = k2.copy()
        k2s[0, 0] = 1.0
        ik2 = (1.0 / k2s).astype(dtype)
        ik2[0, 0] = 0.0
        self.ik2 = ik2
        self.invd = (1.0 / (gam + eta * k2)).astype(dtype)
        self.invd[0, 0] = 0.0
        self.dtype = dtype

    def rf(self, a):
        return np.fft.rfft2(a, axes=(-2, -1))

    def irf(self, a):
        return np.fft.irfft2(a, s=(self.n, self.n), axes=(-2, -1))

    def noise(self, seed, amp=0.1):
        rng = np.random.default_rng(seed)
        return rng.normal(0.0, amp, (2, self.n, self.n)).astype(self.dtype)

    # level B, semi-implicit spectral: elastic Laplacian implicit, bulk explicit
    def step_B(self, q, dt):
        r = self.A * q * (1.0 - (q * q).sum(0))
        return self.irf((self.rf(q) + dt * self.rf(r)) / (1.0 + dt * self.K * self.k2))

    # level B, explicit 5-point FD (hard bound ~ dx^2/(4K))
    def step_Bfd(self, q, dt):
        lap = (np.roll(q, 1, 1) + np.roll(q, -1, 1) + np.roll(q, 1, 2)
               + np.roll(q, -1, 2) - 4.0 * q) / DX ** 2
        return q + dt * (self.K * lap + self.A * q * (1.0 - (q * q).sum(0)))

    # level C: Stokes flow from active force, then semi-implicit q update
    def step_C(self, q, dt, zeta, lam):
        kx, ky = self.kx, self.ky
        qh = self.rf(q)
        fx = zeta * 1j * (kx * qh[0] + ky * qh[1])
        fy = zeta * 1j * (kx * qh[1] - ky * qh[0])
        kf = (kx * fx + ky * fy) * self.ik2
        fx = fx - kx * kf
        fy = fy - ky * kf
        uxh, uyh = fx * self.invd, fy * self.invd
        g = self.irf(np.stack([uxh, uyh, 1j * kx * uyh, 1j * ky * uxh, 1j * kx * uxh]))
        ux, uy = g[0], g[1]
        om = 0.5 * (g[2] - g[3])
        exx, exy = g[4], 0.5 * (g[2] + g[3])
        dqx = (np.roll(q, -1, 2) - np.roll(q, 1, 2)) / (2 * DX)
        dqy = (np.roll(q, -1, 1) - np.roll(q, 1, 1)) / (2 * DX)
        rhs = -(ux * dqx + uy * dqy) + self.A * q * (1.0 - (q * q).sum(0))
        rhs[0] += -2.0 * om * q[1] + lam * exx
        rhs[1] += 2.0 * om * q[0] + lam * exy
        qn = self.irf((qh + dt * self.rf(rhs)) / (1.0 + dt * self.K * self.k2))
        urms = float(np.sqrt((ux * ux + uy * uy).mean()))
        return qn.astype(self.dtype), urms

    def flow_field(self, q, zeta):
        kx, ky = self.kx, self.ky
        qh = self.rf(q)
        fx = zeta * 1j * (kx * qh[0] + ky * qh[1])
        fy = zeta * 1j * (kx * qh[1] - ky * qh[0])
        kf = (kx * fx + ky * fy) * self.ik2
        g = self.irf(np.stack([(fx - kx * kf) * self.invd, (fy - ky * kf) * self.invd]))
        return g[0], g[1]

    def energy(self, q):
        dqx = (np.roll(q, -1, 2) - np.roll(q, 1, 2)) / (2 * DX)
        dqy = (np.roll(q, -1, 1) - np.roll(q, 1, 1)) / (2 * DX)
        s2 = (q * q).sum(0)
        return float((0.5 * self.K * ((dqx ** 2).sum(0) + (dqy ** 2).sum(0))
                      + 0.25 * self.A * (1.0 - s2) ** 2).mean())


def wrap(x):
    return x - TWO_PI * np.rint(x / TWO_PI)


def winding(q):
    """Plaquette winding of arg(q1 + i q2) = 2 phi, in units of 2 pi: +1 is a +1/2 defect."""
    a = np.arctan2(q[1], q[0]).astype(np.float64)
    a01 = np.roll(a, -1, 1)
    a11 = np.roll(a01, -1, 0)
    a10 = np.roll(a, -1, 0)
    return np.rint((wrap(a01 - a) + wrap(a11 - a01) + wrap(a10 - a11) + wrap(a - a10)) / TWO_PI)


def defect_counts(q):
    w = winding(q)
    return int((w > 0.5).sum()), int((w < -0.5).sum())


def bad(q):
    return (not np.isfinite(q).all()) or float(np.abs(q).max()) > QBAD


# --------------------------------------------------------------------------- run helpers
def run(cfg):
    """cfg: n, level ('B','Bfd','C'), dt, T, seed, rec (time between records), zeta, lam,
    q0 (optional state), dtype, track (bool). Returns series + final state info."""
    n, level, dt, T = cfg["n"], cfg["level"], cfg["dt"], cfg["T"]
    dtype = np.float32 if cfg.get("dtype") == "float32" else np.float64
    sim = Sim(n, dtype=dtype, gam=cfg.get("gam", 0.1))
    q = cfg["q0"].astype(dtype) if cfg.get("q0") is not None else sim.noise(cfg["seed"])
    zeta, lam = cfg.get("zeta", 0.0), cfg.get("lam", 0.0)
    steps = int(round(T / dt))
    rec_every = max(1, int(round(cfg.get("rec", 10.0) / dt)))
    trk_every = max(1, int(round(cfg.get("trk", 5.0) / dt)))
    ser = {"t": [], "np": [], "nm": [], "S": [], "qmax": [], "E": [], "u": []}
    frames = []
    urms = 0.0
    blew = False
    t0 = time.time()
    emax_prev, nonmono = None, 0
    for i in range(steps + 1):
        if i % rec_every == 0:
            npl, nmi = defect_counts(q)
            E = sim.energy(q)
            ser["t"].append(i * dt)
            ser["np"].append(npl)
            ser["nm"].append(nmi)
            ser["S"].append(float(np.sqrt((q * q).sum(0)).mean()))
            ser["qmax"].append(float(np.abs(q).max()))
            ser["E"].append(E)
            ser["u"].append(urms)
            if level != "C" and emax_prev is not None and E > emax_prev * (1 + 1e-3) + 1e-6:
                nonmono += 1
            emax_prev = E
        if cfg.get("track") and i % trk_every == 0:
            frames.append(core_frame(q))
        if i == steps:
            break
        if level == "B":
            q = sim.step_B(q, dt)
        elif level == "Bfd":
            q = sim.step_Bfd(q, dt)
        else:
            q, urms = sim.step_C(q, dt, zeta, lam)
        if bad(q):
            blew = True
            break
    res = {"cfg": {k: v for k, v in cfg.items() if k not in ("q0",)}, "series": ser,
           "blew": blew, "steps_done": i, "nonmono": nonmono, "wall_s": time.time() - t0}
    if cfg.get("track"):
        res["frames"] = frames
    if cfg.get("keep"):
        res["q_final"] = q
    return res


def core_frame(q, rad=3):
    """+1/2 and -1/2 core positions (grid units, plaquette centers) and the +1/2 orientation
    vector p = window-average of div Q = (dx q1 + dy q2, dx q2 - dy q1)."""
    n = q.shape[-1]
    w = winding(q)
    dqx = (np.roll(q, -1, 2) - np.roll(q, 1, 2)) / (2 * DX)
    dqy = (np.roll(q, -1, 1) - np.roll(q, 1, 1)) / (2 * DX)
    fx = dqx[0] + dqy[1]
    fy = dqx[1] - dqy[0]
    pos_p = np.argwhere(w > 0.5)
    pos_m = np.argwhere(w < -0.5)
    s2 = (q * q).sum(0)

    def refine(i, j):
        ii = np.arange(i - 1, i + 3) % n
        jj = np.arange(j - 1, j + 3) % n
        wgt = 1.0 / (s2[np.ix_(ii, jj)] + 0.05)
        yy = (np.arange(i - 1, i + 3))[:, None] + 0.0 * wgt
        xx = (np.arange(j - 1, j + 3))[None, :] + 0.0 * wgt
        return [(wgt * yy).sum() / wgt.sum() + 0.0, (wgt * xx).sum() / wgt.sum() + 0.0]
    pos_p = np.array([refine(i, j) for i, j in pos_p]).reshape(-1, 2) - 0.5 + 0.5
    pos_m = np.array([refine(i, j) for i, j in pos_m]).reshape(-1, 2) - 0.5 + 0.5
    pv = []
    for (i, j) in np.argwhere(w > 0.5):
        ii = np.arange(i - rad + 1, i + rad + 1) % n
        jj = np.arange(j - rad + 1, j + rad + 1) % n
        pv.append([fx[np.ix_(ii, jj)].mean(), fy[np.ix_(ii, jj)].mean()])
    f = lambda p: ((p[:, ::-1] + 0.5) * DX).tolist()   # (row, col) -> (x, y) in length units
    # refined centroids are in cell-index units (cell centers at integers); +0.5 matches the
    # plaquette-center convention used before refinement
    return {"plus": f(pos_p) if len(pos_p) else [], "minus": f(pos_m) if len(pos_m) else [],
            "p": pv}


def core_flow_stats(q, zeta, rad=3):
    """Flow at defect cores, no tracking needed: mean and mean-magnitude of u.p_hat at +1/2
    cores (p = orientation vector, window mean of div Q), |u| at -1/2 cores and everywhere,
    and the vector mean of u over -1/2 cores (zero if there is no preferred direction)."""
    n = q.shape[-1]
    sim = Sim(n)
    ux, uy = sim.flow_field(q, zeta)
    w = winding(q)
    dqx = (np.roll(q, -1, 2) - np.roll(q, 1, 2)) / (2 * DX)
    dqy = (np.roll(q, -1, 1) - np.roll(q, 1, 1)) / (2 * DX)
    fx, fy = dqx[0] + dqy[1], dqx[1] - dqy[0]
    proj, umag_p, uvec_m, umag_m = [], [], [], []
    for (i, j) in np.argwhere(w > 0.5):
        ii = np.arange(i - rad + 1, i + rad + 1) % n
        jj = np.arange(j - rad + 1, j + rad + 1) % n
        p = np.array([fx[np.ix_(ii, jj)].mean(), fy[np.ix_(ii, jj)].mean()])
        pn = np.hypot(*p)
        if pn < 1e-9:
            continue
        u = np.array([ux[np.ix_(ii, jj)].mean(), uy[np.ix_(ii, jj)].mean()])
        proj.append(float(u @ p / pn))
        umag_p.append(float(np.hypot(*u)))
    for (i, j) in np.argwhere(w < -0.5):
        ii = np.arange(i - rad + 1, i + rad + 1) % n
        jj = np.arange(j - rad + 1, j + rad + 1) % n
        u = np.array([ux[np.ix_(ii, jj)].mean(), uy[np.ix_(ii, jj)].mean()])
        uvec_m.append(u.tolist())
        umag_m.append(float(np.hypot(*u)))
    um = np.array(uvec_m)
    return {"n_plus": len(proj), "n_minus": len(umag_m),
            "u_dot_p_mean": float(np.mean(proj)), "u_dot_p_std": float(np.std(proj)),
            "u_dot_p_abs_mean": float(np.mean(np.abs(proj))),
            "frac_u_along_p": float(np.mean(np.array(proj) > 0)),
            "u_mag_at_plus": float(np.mean(umag_p)), "u_mag_at_minus": float(np.mean(umag_m)),
            "u_vec_mean_at_minus": um.mean(0).tolist(),
            "u_rms_everywhere": float(np.sqrt((ux ** 2 + uy ** 2).mean()))}


def track_stats(frames, dt_samp, L, rmax=2.5):
    """Mutual-nearest matching of same-sign cores between consecutive frames. Returns speeds
    per sign and, for +1/2, the cosine between displacement and the orientation vector."""
    out = {"plus_speed": [], "minus_speed": [], "plus_cos": []}
    for a, b in zip(frames[:-1], frames[1:]):
        for sign, key in (("plus", "plus_speed"), ("minus", "minus_speed")):
            P0, P1 = np.array(a[sign]), np.array(b[sign])
            if len(P0) == 0 or len(P1) == 0:
                continue
            d = P1[None] - P0[:, None]
            d -= L * np.rint(d / L)
            r = np.hypot(d[..., 0], d[..., 1])
            i0, i1 = r.argmin(1), r.argmin(0)
            for k in range(len(P0)):
                m = i0[k]
                if i1[m] == k and r[k, m] < rmax:
                    out[key].append(float(r[k, m] / dt_samp))
                    if sign == "plus" and len(a["p"]) > k and r[k, m] > 1e-9:
                        pv = np.array(a["p"][k])
                        pn = np.hypot(*pv)
                        if pn > 1e-9:
                            out["plus_cos"].append(float(d[k, m] @ pv / (r[k, m] * pn)))
    return out


def summarize(res, win=(0.5, 1.0)):
    s = res["series"]
    t = np.array(s["t"])
    tot = np.array(s["np"]) + np.array(s["nm"])
    T = t[-1] if len(t) else 0
    m1 = (t >= win[0] * T) & (t <= 0.75 * T)
    m2 = t > 0.75 * T
    return {"T": float(T), "blew": res["blew"], "N_final": int(tot[-1]) if len(tot) else -1,
            "N_mid": float(tot[m1].mean()) if m1.any() else None,
            "N_late": float(tot[m2].mean()) if m2.any() else None,
            "S_late": float(np.array(s["S"])[m2].mean()) if m2.any() else None,
            "u_late": float(np.array(s["u"])[m2].mean()) if m2.any() else None,
            "qmax": float(max(s["qmax"])), "nonmono": res["nonmono"],
            "wall_s": round(res["wall_s"], 1)}


# --------------------------------------------------------------------------- bisection
def bisect(fn, lo, hi, iters):
    """Largest dt for which fn(dt) is True (stable), assuming fn(lo) True, fn(hi) False."""
    if fn(hi):
        return hi, "hi never failed"
    if not fn(lo):
        return None, "lo failed"
    for _ in range(iters):
        mid = float(np.sqrt(lo * hi))
        if fn(mid):
            lo = mid
        else:
            hi = mid
    return lo, "ok"


def task_bfd_dtmax(a):
    n = a["n"]
    sim = Sim(n)
    q0 = sim.noise(0)

    def ok(dt):
        q = q0.copy()
        for _ in range(400):
            q = sim.step_Bfd(q, dt)
            if bad(q):
                return False
        return True
    dtm, note = bisect(ok, 1e-3, 1.0, 10)
    return {"kind": "bfd", "n": n, "dt_max": dtm, "note": note,
            "theory_dx2_over_4K": DX ** 2 / 4.0}


def task_c_dtmax(a):
    """Largest bounded dt for level C from a developed snapshot; also the 'usable' dt, where
    the defect density over a fixed physical window stays within 30% of the small-dt one."""
    n = a["n"]
    q0 = np.load(a["snap"])
    zeta, lam = a["zeta"], a["lam"]
    sim = Sim(n)
    Tw = 60.0

    def go(dt):
        q = q0.copy()
        steps = int(min(800, max(150, Tw / dt)))
        cnt = []
        for i in range(steps):
            q, _ = sim.step_C(q, dt, zeta, lam)
            if bad(q):
                return False, None
            if i % max(1, steps // 10) == 0:
                cnt.append(sum(defect_counts(q)))
        return True, float(np.mean(cnt))
    ok = lambda dt: go(dt)[0]
    dtm, note = bisect(ok, 0.01, 2.0, 8)
    ref_ok, ref_n = go(0.02)
    usable = None
    for dt in (2.0, 1.0, 0.5, 0.35, 0.25, 0.18, 0.12, 0.08, 0.05, 0.03):
        good, cn = go(dt)
        if good and ref_n and abs(cn - ref_n) <= 0.3 * ref_n:
            usable = dt
            break
    return {"kind": "cdt", "n": n, "zeta": zeta, "lam": lam, "dt_max_bounded": dtm,
            "note": note, "ref_count_dt0.02": ref_n, "dt_usable_30pct": usable}


# --------------------------------------------------------------------------- pass 1
def p1_a(a):
    n, dt = a
    r = run({"n": n, "level": "B", "dt": dt, "T": 300.0, "seed": 0, "rec": 25.0})
    s = summarize(r)
    s.update({"n": n, "dt": dt})
    return {"kind": "a", **s}


def p1_c(a):
    n, seed = a
    r = run({"n": n, "level": "B", "dt": 0.5, "T": 2000.0, "seed": seed, "rec": 10.0})
    return {"kind": "c", "n": n, "seed": seed, "series": r["series"],
            "blew": r["blew"], "wall_s": r["wall_s"]}


def p1_d(a):
    zeta, lam = a
    r = run({"n": 128, "level": "C", "dt": 0.05, "T": 300.0, "seed": 0, "rec": 5.0,
             "zeta": zeta, "lam": lam})
    s = summarize(r)
    return {"kind": "d", "zeta": zeta, "lam": lam, "series": r["series"], **s}


def pass1():
    os.makedirs(OUT, exist_ok=True)
    t0 = time.time()
    res = {}
    with Pool(6) as pool:
        jobs = {}
        jobs["bfd"] = pool.map_async(task_bfd_dtmax, [{"n": 128}, {"n": 256}])
        jobs["c"] = pool.map_async(p1_c, [(128, 0), (128, 1), (128, 2), (256, 0), (256, 1)])
        jobs["a"] = pool.map_async(p1_a, [(n, dt) for n in (128, 256)
                                          for dt in (0.25, 0.5, 1.0, 2.0, 4.0, 8.0)])
        d_args = [(0.0, 0.0), (0.0, 1.0)] + [(z, l) for z in (0.5, 1, 2, 4, 8)
                                            for l in (0.0, 1.0)] \
            + [(-z, l) for z in (0.5, 1, 2, 4, 8) for l in (0.0, 1.0)]
        jobs["d"] = pool.map_async(p1_d, d_args)
        for k, j in jobs.items():
            res[k] = j.get()
            print(f"[pass1] {k} done at {time.time() - t0:.0f}s", flush=True)
    json.dump(res, open(os.path.join(OUT, "pass1.json"), "w"))
    print("\n== a: B semi-implicit dt scan (T=300, seed 0) ==")
    for r in res["a"]:
        print(f"  N={r['n']} dt={r['dt']:<5} blew={r['blew']} N_def_final={r['N_final']} "
              f"S_late={r['S_late']} qmax={r['qmax']:.2f} E-nonmono={r['nonmono']}")
    print("\n== b: B explicit FD dt_max ==")
    for r in res["bfd"]:
        print("  ", r)
    print("\n== c: B coarsening (T=2000, dt=0.5) ==")
    for r in res["c"]:
        t = np.array(r["series"]["t"])
        N = np.array(r["series"]["np"]) + np.array(r["series"]["nm"])
        m = (t >= 100) & (N > 0)
        slope = np.polyfit(np.log(t[m]), np.log(N[m]), 1)[0] if m.sum() > 3 else float("nan")
        pick = [int(N[np.argmin(abs(t - x))]) for x in (10, 50, 100, 300, 1000, 2000)]
        print(f"  N={r['n']} seed={r['seed']} blew={r['blew']} counts@t=10,50,100,300,1000,2000: "
              f"{pick} slope(t>=100)={slope:.2f} S_end={r['series']['S'][-1]:.3f} "
              f"E_end={r['series']['E'][-1]:.4f} wall={r['wall_s']:.0f}s")
    print("\n== d: C scan (N=128, dt=0.05, T=300, seed 0) ==")
    for r in res["d"]:
        print(f"  zeta={r['zeta']:+.1f} lam={r['lam']:.0f} blew={r['blew']} N_final={r['N_final']} "
              f"N_mid={r['N_mid']} N_late={r['N_late']} S_late={r['S_late']} "
              f"u_late={r['u_late']} qmax={r['qmax']:.2f} wall={r['wall_s']}s")
    print(f"\n[pass1] total wall {time.time() - t0:.0f}s")


# --------------------------------------------------------------------------- pass 2
def p2_snapshot(a):
    n = a["n"]
    r = run({"n": n, "level": "C", "dt": 0.05, "T": 200.0, "seed": 0, "rec": 10.0,
             "zeta": a["zeta"], "lam": a["lam"], "keep": True})
    np.save(os.path.join(OUT, f"snap_{n}.npy"), r["q_final"])
    return {"kind": "snap", "n": n, "blew": r["blew"], "wall_s": r["wall_s"],
            "N_final": r["series"]["np"][-1] + r["series"]["nm"][-1]}


def p2_long(a):
    n = a.get("n", 128)
    r = run({"n": n, "level": "C", "dt": a["dt"], "T": 600.0, "seed": a["seed"], "rec": 10.0,
             "trk": TRK, "zeta": a["zeta"], "lam": a["lam"], "track": True})
    ts = track_stats(r["frames"][int(100 / TRK):], TRK, n * DX)   # skip the first 100 time units
    pc = np.array(ts["plus_cos"])
    out = {"kind": "long", "n": n, "seed": a["seed"], "blew": r["blew"], "series": r["series"],
           "plus_speed_mean": float(np.mean(ts["plus_speed"])) if ts["plus_speed"] else None,
           "minus_speed_mean": float(np.mean(ts["minus_speed"])) if ts["minus_speed"] else None,
           "n_plus_matches": len(ts["plus_speed"]), "n_minus_matches": len(ts["minus_speed"]),
           "plus_cos_mean": float(pc.mean()) if len(pc) else None,
           "plus_abscos_mean": float(np.abs(pc).mean()) if len(pc) else None,
           "plus_frac_axial": float((np.abs(pc) > 0.7).mean()) if len(pc) else None,
           "wall_s": r["wall_s"]}
    return out


def p2_passive_track(a):
    """Same tracking at zeta=0 from a developed active snapshot -> speed floor of pure
    mutual attraction plus grid snapping."""
    q0 = np.load(os.path.join(OUT, "snap_128.npy"))
    r = run({"n": 128, "level": "C", "dt": a["dt"], "T": 200.0, "seed": 0, "rec": 10.0,
             "trk": TRK, "zeta": 0.0, "lam": a["lam"], "track": True, "q0": q0})
    ts = track_stats(r["frames"], TRK, 128 * DX)
    return {"kind": "passive", "plus_speed_mean": float(np.mean(ts["plus_speed"])) if ts["plus_speed"] else None,
            "minus_speed_mean": float(np.mean(ts["minus_speed"])) if ts["minus_speed"] else None,
            "n_plus_matches": len(ts["plus_speed"]), "n_minus_matches": len(ts["minus_speed"]),
            "N_series": [a + b for a, b in zip(r["series"]["np"], r["series"]["nm"])][::4]}


def p2_lyap(a):
    n = 128
    q0 = np.load(os.path.join(OUT, "snap_128.npy"))
    sim = Sim(n)
    rng = np.random.default_rng(99)
    q1 = q0.copy()
    q2 = q0 + 1e-6 * rng.normal(size=q0.shape)
    dt, T = a["dt"], 300.0
    ts, ds = [], []
    for i in range(int(T / dt) + 1):
        if i % 20 == 0:
            ts.append(i * dt)
            ds.append(float(np.sqrt(((q1 - q2) ** 2).mean())))
        q1, _ = sim.step_C(q1, dt, a["zeta"], a["lam"])
        q2, _ = sim.step_C(q2, dt, a["zeta"], a["lam"])
        if bad(q1) or bad(q2):
            break
    t, d = np.array(ts), np.array(ds)
    m = (d > 3e-6) & (d < 3e-2)
    lam_fit = float(np.polyfit(t[m], np.log(d[m]), 1)[0]) if m.sum() > 4 else None
    return {"kind": "lyap", "zeta": a["zeta"], "t": ts, "d": ds, "lambda_fit": lam_fit,
            "d_final": float(d[-1]), "n_fit_points": int(m.sum())}


def p2_f32(a):
    q0 = np.load(os.path.join(OUT, "snap_128.npy"))
    r = run({"n": 128, "level": "C", "dt": a["dt"], "T": 300.0, "seed": 0,
             "rec": 10.0, "zeta": a["zeta"], "lam": a["lam"], "q0": q0, "dtype": a["dtype"]})
    s = summarize(r)
    s["dtype"] = a["dtype"]
    return {"kind": "dtype", **s}


def tensor_test(q):
    """Emit the f_ tensor type from q and decode it again. Convention under test: the dominant
    eigenvector (the 'gradient direction' of f_tensor_type.md) is perpendicular to the
    director, as for an image whose edges run along the director."""
    S = np.sqrt((q * q).sum(0))
    over = float((S > 1).mean())
    c = q / np.maximum(1.0, S)
    q1, q2 = c
    Jxx, Jxy, Jyy = 0.5 * (1 - q1), -0.5 * q2, 0.5 * (1 + q1)     # trace 1, strength 1
    R, G, B = Jxx, Jxy * 0.5 + 0.5, Jyy                            # raw outlet 0
    dxx, dxy, dyy = R, (G - 0.5) * 2.0, B                          # decode
    mean = 0.5 * (dxx + dyy)
    root = np.sqrt((0.5 * (dxx - dyy)) ** 2 + dxy ** 2)
    coh = root / np.maximum(mean, 1e-12)
    th_g = 0.5 * np.arctan2(2 * dxy, dxx - dyy)                    # dominant (gradient) axis
    phi = 0.5 * np.arctan2(q2, q1)                                 # director
    err = np.abs(wrap(2 * (th_g + np.pi / 2 - phi))) / 2.0         # axis error, radians
    Sc = np.sqrt(q1 ** 2 + q2 ** 2)
    m = Sc > 0.3
    # packed outlet 1
    pr = np.cos(2 * th_g) * 0.5 + 0.5
    pg = np.sin(2 * th_g) * 0.5 + 0.5
    th_dec = 0.5 * np.arctan2((pg - 0.5) * 2 + 1e-7, (pr - 0.5) * 2)
    perr = np.abs(wrap(2 * (th_dec + np.pi / 2 - phi))) / 2.0
    return {"frac_S_over_1": over, "S_max": float(S.max()),
            "coh_err_max": float(np.abs(coh - np.minimum(S, 1)).max()),
            "axis_err_rad_max_S>0.3": float(err[m].max()),
            "axis_err_rad_mean_S>0.3": float(err[m].mean()),
            "packed_axis_err_rad_max_S>0.3": float(perr[m].max()),
            "raw_range": [float(min(R.min(), B.min(), G.min())), float(max(R.max(), B.max(), G.max()))],
            "frac_S_below_1e-3": float((S < 1e-3).mean()),
            "frac_S_below_0.1": float((S < 0.1).mean()),
            "n_defects": defect_counts(q)}


def bench_cost():
    out = {}
    for n in (128, 256):
        sim = Sim(n)
        q = np.load(os.path.join(OUT, f"snap_{n}.npy")) if os.path.exists(
            os.path.join(OUT, f"snap_{n}.npy")) else sim.noise(0)
        for name, fn in (("B_semi", lambda q: sim.step_B(q, 0.5)),
                         ("B_fd", lambda q: sim.step_Bfd(q, 0.05)),
                         ("C", lambda q: sim.step_C(q, 0.05, 2.0, 0.0)[0])):
            for _ in range(5):
                q = fn(q)
            ts = []
            for _ in range(30):
                t0 = time.perf_counter()
                q = fn(q)
                ts.append((time.perf_counter() - t0) * 1e3)
            out[f"{name}_{n}"] = round(float(np.median(ts)), 2)
    return out


def p3_thresh(a):
    r = run({"n": 128, "level": "C", "dt": 0.05, "T": 600.0, "seed": a["seed"], "rec": 10.0,
             "zeta": a["zeta"], "lam": a["lam"]})
    return {"kind": "thresh", "zeta": a["zeta"], "lam": a["lam"], "seed": a["seed"],
            "series_N": [x + y for x, y in zip(r["series"]["np"], r["series"]["nm"])],
            **summarize(r)}


def p3_dtsweep(a):
    z, l = a["zeta"], a["lam"]
    r = run({"n": 128, "level": "C", "dt": 0.02, "T": 100.0, "seed": 0, "rec": 10.0,
             "zeta": z, "lam": l, "keep": True})
    if r["blew"]:
        return {"kind": "cdt", "zeta": z, "lam": l, "snapshot_blew_at_dt0.02": True}
    path = os.path.join(OUT, f"snap_ext_{z}_{l}.npy")
    np.save(path, r["q_final"])
    return task_c_dtmax({"n": 128, "snap": path, "zeta": z, "lam": l})


def extra():
    """Third stage: activity threshold, dt_max across activity, and grid-spacing (dx) test."""
    global DX
    os.makedirs(OUT, exist_ok=True)
    t0 = time.time()
    res = {}
    with Pool(6) as pool:
        th = [{"zeta": z, "lam": 0.0, "seed": s} for z in (0.05, 0.1, 0.2, 0.3) for s in (0, 1)]
        th += [{"zeta": z, "lam": 1.0, "seed": 0} for z in (0.1, 0.3, -0.1, -0.3)]
        j1 = pool.map_async(p3_thresh, th)
        j2 = pool.map_async(p3_dtsweep, [{"zeta": z, "lam": l} for z in (0.5, 2.0, 8.0)
                                         for l in (0.0, 1.0)] + [{"zeta": -4.0, "lam": 1.0}])
        res["thresh"], res["cdt_sweep"] = j1.get(), j2.get()
    print(f"[extra] pool done {time.time() - t0:.0f}s", flush=True)
    res["dx"] = []
    for dx in (0.5, 0.75, 1.0, 1.5, 2.0):
        DX = dx
        r = run({"n": 128, "level": "C", "dt": 0.05, "T": 300.0, "seed": 0, "rec": 10.0,
                 "zeta": 2.0, "lam": 0.0})
        s = summarize(r)
        s["dx"], s["box_L"] = dx, 128 * dx
        s["N_per_core_area_x100"] = round(100 * (s["N_late"] or 0) * 1.0 / (128 * dx) ** 2, 3)
        res["dx"].append(s)
    DX = 0.5
    json.dump(res, open(os.path.join(OUT, "extra.json"), "w"))
    print("\n== thresh (N=128, dt=0.05, T=600) ==")
    for r in res["thresh"]:
        N = r["series_N"]
        print(f"  zeta={r['zeta']:+.2f} lam={r['lam']:.0f} seed={r['seed']} blew={r['blew']} "
              f"N@100,300,500,end={[N[10], N[30], N[50], N[-1]]} N_late={r['N_late']:.1f} "
              f"min_after_t100={min(N[10:])} S_late={r['S_late']:.3f} u_late={r['u_late']:.3f}")
    print("\n== dt_max sweep (N=128) ==")
    for r in res["cdt_sweep"]:
        print("  ", r)
    print("\n== dx test (N=128, zeta=2, lam=0, dt=0.05, T=300) ==")
    for r in res["dx"]:
        print("  ", r)
    print(f"[extra] total wall {time.time() - t0:.0f}s")


def pngs(zeta, lam):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    p1 = json.load(open(os.path.join(OUT, "pass1.json")))
    # fig 1: B coarsening counts
    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    for r in p1["c"]:
        t = np.array(r["series"]["t"][1:])
        N = np.array(r["series"]["np"][1:]) + np.array(r["series"]["nm"][1:])
        ax[0].loglog(t, N, label=f"N={r['n']} s{r['seed']}")
    ax[0].set_xlabel("t"); ax[0].set_ylabel("defects (box)"); ax[0].legend(); ax[0].set_title("B: defect count")
    for r in p1["c"]:
        ax[1].semilogx(r["series"]["t"][1:], r["series"]["E"][1:])
    ax[1].set_title("B: free energy density"); ax[1].set_xlabel("t")
    fig.tight_layout(); fig.savefig(os.path.join(OUT, "fig1_B_coarsening.png"), dpi=110); plt.close(fig)
    # fig 2: C scan defect counts
    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    for r in p1["d"]:
        if r["lam"] != lam:
            continue
        N = np.array(r["series"]["np"]) + np.array(r["series"]["nm"])
        ax[0 if r["zeta"] >= 0 else 1].plot(r["series"]["t"], N, label=f"zeta={r['zeta']}")
    for a_ in ax:
        a_.legend(); a_.set_xlabel("t"); a_.set_ylabel("defects (64x64 box)")
    ax[0].set_title(f"C scan zeta>=0, lam={lam}"); ax[1].set_title(f"C scan zeta<0, lam={lam}")
    fig.tight_layout(); fig.savefig(os.path.join(OUT, "fig2_C_scan.png"), dpi=110); plt.close(fig)
    # fig 3: schlieren + defects, B final and C snapshot (256)
    def schlieren(q, ph=0.0):
        return (q[1] * np.cos(2 * ph) - q[0] * np.sin(2 * ph)) ** 2
    fig, ax = plt.subplots(1, 3, figsize=(15, 5))
    sim = Sim(256)
    q = sim.noise(0)
    for i in range(int(100 / 0.5)):
        q = sim.step_B(q, 0.5)
    snaps = [("B t=100", q), ("C snapshot t=200", np.load(os.path.join(OUT, "snap_256.npy")))]
    q2 = snaps[1][1].copy()
    for i in range(int(100 / 0.05)):
        q2, _ = sim.step_C(q2, 0.05, zeta, lam)
    snaps.append(("C t=300", q2))
    w_all = []
    for a_, (name, qq) in zip(ax, snaps):
        a_.imshow(schlieren(qq), cmap="gray", origin="lower", extent=[0, 128, 0, 128])
        w = winding(qq)
        for sgn, col in ((1, "r"), (-1, "c")):
            pts = np.argwhere(w * sgn > 0.5)
            a_.plot((pts[:, 1] + .5) * DX, (pts[:, 0] + .5) * DX, col + "o", ms=4, mfc="none")
        a_.set_title(f"{name}: schlieren q2^2 (+1/2 red, -1/2 cyan)")
    fig.tight_layout(); fig.savefig(os.path.join(OUT, "fig3_schlieren.png"), dpi=100); plt.close(fig)
    # fig 4: long run + lyapunov
    jl = json.load(open(os.path.join(OUT, "pass2.json")))
    fig, ax = plt.subplots(1, 2, figsize=(11, 4))
    for r in jl["long"]:
        ax[0].plot(r["series"]["t"], np.array(r["series"]["np"]) + np.array(r["series"]["nm"]),
                   label=f"seed {r['seed']}")
    ax[0].set_title("C long runs: defect count"); ax[0].set_xlabel("t"); ax[0].legend()
    for r in jl["lyap"]:
        ax[1].semilogy(r["t"], np.maximum(r["d"], 1e-16), label=f"zeta={r['zeta']}")
    ax[1].set_title("twin-run separation (1e-6 start)"); ax[1].set_xlabel("t"); ax[1].legend()
    fig.tight_layout(); fig.savefig(os.path.join(OUT, "fig4_long_lyap.png"), dpi=110); plt.close(fig)


def pass2(args):
    os.makedirs(OUT, exist_ok=True)
    t0 = time.time()
    zeta, lam, dt = args.zeta * args.sign, args.lam, args.dt
    res = {"params": {"zeta": zeta, "lam": lam, "dt": dt}}
    with Pool(6) as pool:
        res["snap"] = pool.map(p2_snapshot, [{"n": 128, "zeta": zeta, "lam": lam},
                                             {"n": 256, "zeta": zeta, "lam": lam}])
        print(f"[pass2] snapshots at {time.time() - t0:.0f}s {res['snap']}", flush=True)
        jobs = {
            "cdt": pool.map_async(task_c_dtmax, [{"n": 128, "snap": os.path.join(OUT, "snap_128.npy"), "zeta": zeta, "lam": lam},
                                                {"n": 256, "snap": os.path.join(OUT, "snap_256.npy"), "zeta": zeta, "lam": lam}]),
            "long": pool.map_async(p2_long, [{"seed": s, "zeta": zeta, "lam": lam, "dt": dt} for s in (0, 1, 2)]
                                           + [{"n": 256, "seed": 0, "zeta": zeta, "lam": lam, "dt": dt}]),
            "passive": pool.map_async(p2_passive_track, [{"dt": dt, "lam": lam}]),
            "lyap": pool.map_async(p2_lyap, [{"zeta": zeta, "lam": lam, "dt": dt},
                                             {"zeta": 0.0, "lam": lam, "dt": dt}]),
            "dtype": pool.map_async(p2_f32, [{"dtype": "float32", "dt": dt, "zeta": zeta, "lam": lam},
                                             {"dtype": "float64", "dt": dt, "zeta": zeta, "lam": lam}]),
        }
        for k, j in jobs.items():
            res[k] = j.get()
            print(f"[pass2] {k} done at {time.time() - t0:.0f}s", flush=True)
    res["core_flow"] = [core_flow_stats(np.load(os.path.join(OUT, f"snap_{n}.npy")), zeta)
                        for n in (128, 256)]
    res["tensor"] = tensor_test(np.load(os.path.join(OUT, "snap_256.npy")))
    res["cost_ms_per_step"] = bench_cost()
    json.dump(res, open(os.path.join(OUT, "pass2.json"), "w"))
    try:
        pngs(zeta, lam)
    except ImportError:
        print("matplotlib missing: no PNGs")
    for k in ("snap", "cdt", "dtype", "core_flow", "tensor", "cost_ms_per_step"):
        print(f"\n== {k} ==\n{json.dumps(res[k], indent=1)}")
    print("\n== passive ==")
    print({k: v for k, v in res["passive"][0].items() if k != "N_series"}, res["passive"][0]["N_series"])
    print("\n== long ==")
    for r in res["long"]:
        t = np.array(r["series"]["t"])
        N = np.array(r["series"]["np"]) + np.array(r["series"]["nm"])
        print({k: v for k, v in r.items() if k not in ("series",)},
              f"N@100,200,300,400,500,600={[int(N[np.argmin(abs(t - x))]) for x in (100, 200, 300, 400, 500, 600)]}",
              f"N_min_after100={int(N[t >= 100].min())}")
    print("\n== lyap ==")
    for r in res["lyap"]:
        print({k: v for k, v in r.items() if k not in ("t", "d")})
    print(f"\n[pass2] total wall {time.time() - t0:.0f}s")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("stage", choices=["pass1", "pass2", "extra"])
    ap.add_argument("--zeta", type=float, default=2.0)
    ap.add_argument("--sign", type=float, default=1.0)
    ap.add_argument("--lam", type=float, default=0.0)
    ap.add_argument("--dt", type=float, default=0.05)
    a = ap.parse_args()
    {"pass1": pass1, "extra": extra}.get(a.stage, lambda: pass2(a))()
