#!/usr/bin/env python3
"""NumPy range sweeps for .specify/stable/f_cgl (tasks T006 and T007). Offline, CPU, float64.

    uv run --no-project --with numpy python3 tests/records/spike_cgl_ranges.py t006|t007|all

Reuses the integrator and measures of ideas/f_cgl_spike.py (imported by file path: make_stepper,
defects, phase_grad_rms, classify). Run in the lab frame, as the spike did (the co-rotating frame is
a global phase and changes none of these measures).

T006: N = 256, L in {50, 100, 200} x dt in {0.1, 0.2, 0.3, 0.4} x three points, seed 1, T = 300.
  points: PT   = near1 start, c1 = 2, eps = -0.4 (c3 = -0.7)
          DT   = white start, c1 = 2, c3 = -1 (eps = -1)
          STAB = white start, c1 = 1, c3 = -0.5 (eps = +0.5)
T007: N = 128, L = 100, dt = 0.2, T = 600, Uniform-seed perturbation amplitude {0.05, 0.1, 0.2}
  at (c1, eps) = (1, -0.2), (2, -0.3), (2, -0.4), seeds 1 and 2 (18 runs; the task text said 12).
Outputs: scratch/experiments/cgl_phase0/ (gitignored): ranges_t006.json, ranges_t007.json.
Labels use the spike's post-hoc thresholds (ACT_TH 2e-3 etc.), so they are a summary, not a test.
"""
import importlib.util, json, os, sys, time
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "scratch", "experiments", "cgl_phase0")
spec = importlib.util.spec_from_file_location("cglspike", os.path.join(ROOT, "ideas", "f_cgl_spike.py"))
sp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sp)


def start(seed, n, ic, pert=0.05):
    r = np.random.default_rng(seed)
    z = r.standard_normal((n, n)) + 1j * r.standard_normal((n, n))
    return 0.5 * z if ic == "white" else 1.0 + pert * z


def run(job):
    c1, c3, seed, n, l, dt, T, ic, pert = job
    t0 = time.time()
    step = sp.make_stepper(c1, c3, dt, n, l)
    A = start(seed, n, ic, pert)
    steps = int(round(T / dt))
    every = max(1, int(round(5.0 / dt)))
    win_start = int(steps * 0.75)
    act_lag = int(round(50.0 / dt))
    series, win = [], []
    ref = None
    nan = False
    for s in range(1, steps + 1):
        A = step(A)
        if s == steps - act_lag:
            ref = np.abs(A).copy()
        if s % every == 0:
            if not np.isfinite(A).all():
                nan = True
                break
            p, m = sp.defects(A)
            series.append((s * dt, p + m, p == m))
            if s >= win_start:
                gr, _ = sp.phase_grad_rms(A, l)
                a = np.abs(A)
                win.append((p + m, a.mean(), a.min(), gr))
    if nan or not win:
        return dict(c1=c1, c3=c3, eps=1 + c1 * c3, seed=seed, n=n, L=l, dt=dt, T=T, ic=ic, pert=pert,
                    finite=False, regime="diverged" if nan else "no window", wall_s=round(time.time() - t0, 1))
    m = np.abs(A)
    act = float(np.sqrt(np.mean((m - ref) ** 2)) / m.mean()) if ref is not None else float("nan")
    w = np.array(win)
    nd = [x[1] for x in series]
    events = int(np.sum(np.abs(np.diff(nd[-len(win):])) > 0))
    last = 0.0
    for i in range(1, len(nd)):
        if nd[i] != nd[i - 1]:
            last = series[i][0]
    r = dict(c1=c1, c3=c3, eps=1 + c1 * c3, seed=seed, n=n, L=l, dt=dt, T=T, ic=ic, pert=pert, finite=True,
             nd_mean=float(w[:, 0].mean()), nd_max=float(w[:, 0].max()), amp_mean=float(w[:, 1].mean()),
             amp_min=float(w[:, 2].min()), pg_rms=float(w[:, 3].mean()), act=act, events=events,
             last_change=float(last), balanced=all(x[2] for x in series), nan=False, wall_s=round(time.time() - t0, 1))
    r["regime"] = sp.classify(r)
    return r


def t006():
    pts = [("PT", 2.0, -0.7, "near1"), ("DT", 2.0, -1.0, "white"), ("STAB", 1.0, -0.5, "white")]
    jobs = [(c1, c3, 1, 256, float(l), dt, 300.0, ic, 0.05)
            for (_, c1, c3, ic) in pts for l in (50, 100, 200) for dt in (0.1, 0.2, 0.3, 0.4)]
    return jobs


def t007():
    pts = [(1.0, -0.2), (2.0, -0.3), (2.0, -0.4)]
    return [(c1, (e - 1) / c1, seed, 128, 100.0, 0.2, 600.0, "near1", pert)
            for (c1, e) in pts for pert in (0.05, 0.1, 0.2) for seed in (1, 2)]


if __name__ == "__main__":
    from multiprocessing import Pool
    which = sys.argv[1] if len(sys.argv) > 1 else "all"
    os.makedirs(OUT, exist_ok=True)
    for tag, fn in (("t006", t006), ("t007", t007)):
        if which not in (tag, "all"):
            continue
        jobs = fn()
        t0 = time.time()
        with Pool(8) as p:
            rows = p.map(run, jobs, chunksize=1)
        json.dump(dict(wall_s=time.time() - t0, runs=rows), open(os.path.join(OUT, f"ranges_{tag}.json"), "w"), indent=1)
        print(f"[{tag}] {len(jobs)} runs, {time.time() - t0:.0f} s wall")
        for r in rows:
            print(json.dumps({k: (round(v, 4) if isinstance(v, float) else v) for k, v in r.items()
                              if k in ("c1", "eps", "seed", "n", "L", "dt", "ic", "pert", "regime", "nd_mean", "amp_mean", "act", "events", "finite", "balanced", "wall_s")}))
