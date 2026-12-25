"""measure_phase0.py -- offline NumPy measurements for .specify/stable/f_nematic/tasks.md T023, T025, T026, T027
(and the gamma sweep of N5). A measurement script, NOT a test: its name does not start with test_, so
tests/run.sh does not pick it up. Results are printed and saved to scratch/experiments/nematic_phase0/
(gitignored); the numbers that matter are copied into tasks.md by hand.

Run (one stage at a time):
  uv run --no-project --with numpy python3 tests/modules/nematic/measure_phase0.py r1|seed|cap|dx|gamma
Everything is the mirror in nematic_mirror.py (float64 FFT arithmetic; float32 where stated).
The "usable dt" definition is the spike's (ideas/f_nematic_spike.py task_c_dtmax): from a developed state,
the mean of ~10 defect counts over min(800, max(150, 60/dt)) steps within 30 percent of the dt 0.02 run.
"""
import json
import os
import sys
from multiprocessing import Pool

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from nematic_mirror import (F32, Nematic, contain, defect_counts, dt_eff, run_C,  # noqa: E402
                            seed_noise)

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(HERE))), "scratch", "experiments",
                   "nematic_phase0")
N = 128
DX = 0.5


def total(q):
    return sum(defect_counts(q))


def band(ser, t_from=100.0):
    t = np.array(ser["t"])
    c = np.array(ser["np"]) + np.array(ser["nm"])
    m = t >= t_from
    return {"min": int(c[m].min()), "max": int(c[m].max()), "mean": round(float(c[m].mean()), 1),
            "S_late": round(float(np.array(ser["S"])[m].mean()), 3),
            "qmax": round(float(max(ser["qmax"])), 3), "blew": ser["blew"],
            "eq_counts": bool(all(a == b for a, b in zip(ser["np"], ser["nm"])))}


def developed(sim, seed, zeta, lam, grad="spectral", dt=0.03, T=100.0, dtype=np.float64):
    q, ser = run_C(sim, seed_noise(sim.n, seed, dtype=dtype), dt, T, zeta, lam, grad)
    return q, ser["blew"]


# ------------------------------------------------------------------ T023 (R1)
def r1_job(a):
    seed, dt, dtype = a
    sim = Nematic(N, DX, dtype=dtype)
    q0, blew = developed(sim, seed, 2.0, 0.0, dt=0.05, dtype=dtype)
    q, ser = run_C(sim, q0, dt, 600.0, 2.0, 0.0, rec=10.0, clamp=True)
    b = band(ser)
    b.update({"seed": seed, "dt": dt, "dtype": np.dtype(dtype).name, "dev_blew": blew})
    return b


def r1():
    jobs = [(s, dt, F32) for s in (0, 1, 2) for dt in (0.35, 0.2, 0.05)]
    with Pool(9) as p:
        return p.map(r1_job, jobs)


# ------------------------------------------------------------------ T025 seed shape
def seed_job(a):
    seed, shape = a
    sim = Nematic(N, DX)
    q, ser = run_C(sim, seed_noise(N, seed, shape=shape), 0.2, 300.0, 2.0, 0.0, rec=10.0, clamp=True)
    b = band(ser)
    b.update({"seed": seed, "shape": shape})
    # first time the population exceeds half its late mean (how fast a pattern exists)
    t = np.array(ser["t"])
    c = np.array(ser["np"]) + np.array(ser["nm"])
    b["t_half"] = float(t[np.argmax(c >= 0.5 * b["mean"])])
    return b


def seed():
    jobs = [(s, sh) for s in (0, 1, 2) for sh in ("gauss", "uniform")]
    with Pool(6) as p:
        return p.map(seed_job, jobs)


# ------------------------------------------------------------------ T026 cap rule
LADDER = (2.0, 1.0, 0.5, 0.35, 0.25, 0.18, 0.12, 0.08, 0.05, 0.03)


def go(sim, q0, dt, zeta, lam, grad):
    q = q0.copy()
    steps = int(min(800, max(150, 60.0 / dt)))
    cnt = []
    for i in range(steps):
        q, _ = sim.step_C(q, dt, zeta, lam, grad)
        if (not np.isfinite(q).all()) or float(np.abs(q).max()) > 5.0:
            return False, None
        if i % max(1, steps // 10) == 0:
            cnt.append(total(q))
    return True, float(np.mean(cnt))


def cap_job(a):
    zeta, lam, grad = a
    sim = Nematic(N, DX)
    q0, blew = developed(sim, 0, zeta, lam, grad)
    if blew:
        return {"zeta": zeta, "lam": lam, "grad": grad, "dev_blew": True}
    ok, ref = go(sim, q0, 0.02, zeta, lam, grad)
    usable, rows = None, []
    for dt in LADDER:
        good, cn = go(sim, q0, dt, zeta, lam, grad)
        within = bool(good and ref and abs(cn - ref) <= 0.3 * ref)
        rows.append((dt, good, None if cn is None else round(cn, 1), within))
        if within and usable is None:
            usable = dt
    rule = dt_eff(1.0, zeta, lam)
    return {"zeta": zeta, "lam": lam, "grad": grad, "ref_count": ref, "usable": usable, "rule": round(rule, 4),
            "rule_ok": bool(usable is None or rule <= usable), "ladder": rows}


def cap():
    jobs = [(z, l, g) for z in (0.5, 1.0, 2.0, 4.0) for l in (-1.0, 0.0, 1.0) for g in ("spectral", "fd")]
    with Pool(12) as p:
        return p.map(cap_job, jobs)


# ------------------------------------------------------------------ T027 dx and float32
def dx_job(a):
    dx, dt = a
    sim = Nematic(N, dx)
    q, ser = run_C(sim, seed_noise(N, 0), dt, 300.0, 2.0, 0.0, rec=10.0, clamp=True)
    b = band(ser, 150.0)
    L = N * dx
    b.update({"dx": dx, "dt": dt, "L": L, "defects_per_100_core_areas": round(100.0 * b["mean"] / (L * L), 2)})
    return b


def f32_job(dtype):
    sim = Nematic(N, DX, dtype=dtype)
    q0, _ = developed(sim, 0, 2.0, 0.0, dt=0.05, dtype=dtype)
    q, ser = run_C(sim, q0, 0.2, 300.0, 2.0, 0.0, rec=10.0, clamp=True)
    b = band(ser, 100.0)
    b["dtype"] = np.dtype(dtype).name
    return b


def dx():
    with Pool(10) as p:
        a = p.map(dx_job, [(d, t) for d in (0.375, 0.5, 1.0, 1.5) for t in (0.2, 0.1)])
        b = p.map(f32_job, [np.float64, F32])
    return {"dx": a, "dtype": b}


# ------------------------------------------------------------------ gamma sweep (N5)
def gamma_job(a):
    gam, dt = a
    sim = Nematic(N, DX, gam=gam)
    q, ser = run_C(sim, seed_noise(N, 0), dt, 300.0, 2.0, 0.0, rec=10.0, clamp=True)
    b = band(ser, 150.0)
    ux, uy = sim.flow_field(q, 2.0)
    b.update({"gamma": gam, "dt": dt, "u_rms": round(float(np.sqrt((ux ** 2 + uy ** 2).mean())), 3)})
    return b


def gamma():
    with Pool(8) as p:
        return p.map(gamma_job, [(g, t) for g in (0.05, 0.1, 0.3, 1.0) for t in (0.2, 0.1)])


# ------------------------------------------------------------------ T026 follow-up: long-run statistics, scheme (a) against (b)
def scheme_job(a):
    seed, grad = a
    sim = Nematic(N, DX)
    q0, _ = developed(sim, seed, 2.0, 0.0, grad=grad, dt=0.05, T=100.0)
    q, ser = run_C(sim, q0, 0.2, 600.0, 2.0, 0.0, grad, rec=10.0, clamp=True)
    b = band(ser)
    b.update({"seed": seed, "grad": grad})
    ux, uy = sim.flow_field(q, 2.0)
    b["u_rms"] = round(float(np.sqrt((ux ** 2 + uy ** 2).mean())), 3)
    return b


def scheme():
    with Pool(6) as p:
        return p.map(scheme_job, [(s, g) for s in (0, 1, 2) for g in ("spectral", "fd")])


STAGES = {"scheme": scheme}


STAGES.update({"r1": r1, "seed": seed, "cap": cap, "dx": dx, "gamma": gamma})

if __name__ == "__main__":
    name = sys.argv[1]
    res = STAGES[name]()
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, name + ".json"), "w") as f:
        json.dump(res, f, indent=1, default=str)
    if isinstance(res, list):
        for r in res:
            print(json.dumps(r, default=str))
    else:
        print(json.dumps(res, indent=1, default=str))
