#!/usr/bin/env python3
"""NumPy spike for ideas/f_cgl.md: complex Ginzburg-Landau over the (c1, c3) plane.

    dA/dt = A + (1 + i c1) lap A - (1 + i c3) |A|^2 A

Run (from the repo root):
    uv run --no-project --with numpy --with matplotlib python3 ideas/f_cgl_spike.py PASS
PASS = check | coarse | refine | ks | plot | all      (see PLAN below)
Outputs go to scratch/experiments/cgle_spike/ (gitignored): runs_<pass>.json, runs_<pass>.csv,
fields_<pass>.npz (final |A| and phase per run), regime_map.png, gallery.png, ks_compare.json.

Written 2026-11-27 (Claude offline; no Max, no GPU). Nothing here is measured on the GPU.

INTEGRATOR
  Strang split-step on a periodic N x N grid, N = 128 (the brief's start value), L = 100
  (dx = 0.78125), dt = 0.1.
    linear half step: exact per Fourier bin, A_hat *= exp((1 - (1 + i c1) k^2) dt/2)
    nonlinear full step: exact solution of dA/dt = -(1 + i c3)|A|^2 A at each point,
        A <- A / sqrt(1 + 2|A|^2 dt) * exp(-i (c3/2) ln(1 + 2|A|^2 dt))
  Second order in dt. `check` compares the numerical linear growth rate of a plane
  perturbation with the closed-form eigenvalue to validate it.

PLAN (run counts, written before the sweep; wall time estimated from a timing run, see the
`timing` pass output and ideas/f_cgl.md "Spike result" for the observed totals)
  check   : 8 short linear-growth runs (T = 60, 600 steps).
  coarse  : c1 in {0, 0.5, 1, 2, 3, 4} x c3 in {-3,-2,-1.5,-1,-0.7,-0.5,-0.3,0,1,2}
            = 60 points x 2 seeds (1, 2) x 6000 steps (T = 600) = 120 runs; timing run gave
            0.8 ms/step, so about 5 s per run, 120 runs / 8 workers = about 80 s.
  refine  : points chosen from the coarse map (command-line c1:c3 pairs) x 2 seeds x 6000 steps.
  ks      : 2 CGLE runs near the Benjamin-Feir line (long, dt = 0.2) + 2 KS runs.
  Whole spike target: under about 10 minutes wall, 8 worker processes.
Symmetry used: (c1, c3) -> (-c1, -c3) is complex conjugation, so c1 >= 0 covers the plane.

INITIAL CONDITION: white complex Gaussian noise, A0 = 0.5 (n1 + i n2), n ~ N(0,1) per
texel (many initial defects; the regimes that keep defects show it, the ones that do not
anneal them). Noise seeded by np.random.default_rng(seed).
"""
import json, os, sys, time, csv
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")
import numpy as np

N = 128
L = 100.0
DT = 0.1
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "scratch", "experiments", "cgle_spike")
OUT = os.path.normpath(OUT)


def kgrid(n=N, l=L):
    k1 = 2 * np.pi * np.fft.fftfreq(n, d=l / n)
    kx, ky = np.meshgrid(k1, k1, indexing="ij")
    return kx ** 2 + ky ** 2


def make_stepper(c1, c3, dt=DT, n=N, l=L):
    k2 = kgrid(n, l)
    half = np.exp((1.0 - (1.0 + 1j * c1) * k2) * dt / 2)

    def step(A):
        A = np.fft.ifft2(np.fft.fft2(A) * half)
        s = 1.0 + 2.0 * (A.real ** 2 + A.imag ** 2) * dt
        A = A / np.sqrt(s) * np.exp(-0.5j * c3 * np.log(s))
        return np.fft.ifft2(np.fft.fft2(A) * half)
    return step


def init(seed, n=N, amp=0.5, ic="white"):
    """white: A0 = 0.5 (n1 + i n2), many initial defects. near1: A0 = 1 + 0.05 (n1 + i n2), no defects."""
    r = np.random.default_rng(seed)
    z = r.standard_normal((n, n)) + 1j * r.standard_normal((n, n))
    return amp * z if ic == "white" else 1.0 + 0.05 * z


def wrap(d):
    return (d + np.pi) % (2 * np.pi) - np.pi


def defects(A):
    """Winding number per 2x2 plaquette from wrapped phase differences. Returns (n_plus, n_minus)."""
    th = np.angle(A)
    d1 = wrap(np.roll(th, -1, 0) - th)                           # (i,j)->(i+1,j)
    d2 = wrap(np.roll(np.roll(th, -1, 0), -1, 1) - np.roll(th, -1, 0))  # (i+1,j)->(i+1,j+1)
    d3 = wrap(np.roll(th, -1, 1) - np.roll(np.roll(th, -1, 0), -1, 1))  # (i+1,j+1)->(i,j+1)
    d4 = wrap(th - np.roll(th, -1, 1))                           # (i,j+1)->(i,j)
    w = np.rint((d1 + d2 + d3 + d4) / (2 * np.pi)).astype(int)
    return int((w > 0).sum()), int((w < 0).sum())


def phase_grad_rms(A, l=L):
    th = np.angle(A)
    dx = l / A.shape[0]
    gx = wrap(np.roll(th, -1, 0) - th) / dx
    gy = wrap(np.roll(th, -1, 1) - th) / dx
    return float(np.sqrt(np.mean(gx ** 2 + gy ** 2))), float(np.median(np.sqrt(gx ** 2 + gy ** 2)))


def run(args):
    """One CGLE run. args = (c1, c3, seed, steps, dt, sample_every, keep_field, ic)."""
    c1, c3, seed, steps, dt, every, keep, ic = args
    t0 = time.time()
    step = make_stepper(c1, c3, dt)
    A = init(seed, ic=ic)
    nd_series, t_series, amp_series = [], [], []
    ref_amp, ref_step = None, None
    win_start = int(steps * 0.75)          # measurement window: last 25 percent
    act_lag = int(50.0 / dt)               # activity compares |A| now with |A| 50 time units ago
    win = []
    nan_flag = False
    for s in range(1, steps + 1):
        A = step(A)
        if s % every == 0:
            if not np.isfinite(A).all():
                nan_flag = True
                break
            npl, nmi = defects(A)
            nd_series.append((npl, nmi))
            t_series.append(round(s * dt, 3))
            m = np.abs(A)
            amp_series.append(float(m.mean()))
            if s >= win_start:
                gr, gm = phase_grad_rms(A)
                win.append((npl, nmi, float(m.mean()), float(m.std()), float(m.min()), gr, gm))
        if s == steps - act_lag:
            ref_amp = np.abs(A).copy()
    m = np.abs(A)
    act = float(np.sqrt(np.mean((m - ref_amp) ** 2)) / m.mean()) if ref_amp is not None else float("nan")
    w = np.array(win) if win else np.zeros((1, 7))
    nd_tot = [a + b for a, b in nd_series]
    wi_nd = [a + b for a, b in nd_series[-len(win):]] if win else [0]
    events = int(np.sum(np.abs(np.diff(wi_nd)) > 0))
    # last time (time units) at which the total defect count changed, over the whole run
    last_change = 0.0
    for i in range(1, len(nd_tot)):
        if nd_tot[i] != nd_tot[i - 1]:
            last_change = t_series[i]
    final_plus, final_minus = nd_series[-1] if nd_series else (0, 0)
    res = dict(c1=c1, c3=c3, eps=1.0 + c1 * c3, seed=seed, ic=ic, steps=steps, dt=dt, T=steps * dt,
               nan=nan_flag,
               nd_mean=float(w[:, 0].mean() + w[:, 1].mean()), nd_min=float((w[:, 0] + w[:, 1]).min()),
               nd_max=float((w[:, 0] + w[:, 1]).max()),
               plus_minus_balanced=bool(all(a == b for a, b in nd_series)),
               amp_mean=float(w[:, 2].mean()), amp_std=float(w[:, 3].mean()), amp_min=float(w[:, 4].min()),
               pg_rms=float(w[:, 5].mean()), pg_median=float(w[:, 6].mean()),
               act=act, events=events, last_change=float(last_change),
               nd_trace=nd_tot[::max(1, len(nd_tot) // 80)],
               wall_s=round(time.time() - t0, 2))
    res["regime"] = classify(res)
    field = (np.abs(A).astype(np.float32), np.angle(A).astype(np.float32)) if keep else None
    return res, field


# Thresholds were set AFTER looking at the coarse-pass distribution (see Spike result), so
# the labels are a post-hoc summary, not a pre-registered test.
ACT_TH = 2e-3
def classify(r):
    if r["nan"]:
        return "diverged"
    active = r["act"] > ACT_TH
    if r["nd_mean"] < 0.5:
        if active:
            return "phase turbulence" if r["nd_max"] == 0 else "phase turbulence, intermittent defects"
        return "uniform / plane wave" if r["pg_rms"] < 0.05 else "ordered waves"
    if r["events"] >= 3 or (r["act"] > 0.1 and r["nd_mean"] >= 5):
        return "defect turbulence (sustained)"
    if active or r["events"] > 0 or r["last_change"] > r["T"] - 100:
        return "defects, still evolving"
    return "frozen defects (spirals)"


def sweep(points, seeds, steps, tag, workers=8, dt=DT, every=50, ic="white"):
    from multiprocessing import Pool
    jobs = [(c1, c3, s, steps, dt, every, True, ic) for (c1, c3) in points for s in seeds]
    t0 = time.time()
    with Pool(workers) as p:
        out = p.map(run, jobs, chunksize=1)
    wall = time.time() - t0
    os.makedirs(OUT, exist_ok=True)
    rows = [o[0] for o in out]
    with open(os.path.join(OUT, f"runs_{tag}.json"), "w") as f:
        json.dump(dict(N=N, L=L, dt=dt, steps=steps, seeds=list(seeds), ic=ic, wall_s=wall, runs=rows), f, indent=1)
    with open(os.path.join(OUT, f"runs_{tag}.csv"), "w", newline="") as f:
        keys = [k for k in rows[0] if k != "nd_trace"]
        w = csv.DictWriter(f, fieldnames=keys, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)
    np.savez_compressed(os.path.join(OUT, f"fields_{tag}.npz"),
                        **{f"{r['c1']}_{r['c3']}_{r['seed']}_{r['ic']}_amp": o[1][0] for r, o in zip(rows, out)},
                        **{f"{r['c1']}_{r['c3']}_{r['seed']}_{r['ic']}_ph": o[1][1] for r, o in zip(rows, out)})
    print(f"[{tag}] {len(jobs)} runs, {steps} steps each, {wall:.1f} s wall")
    return rows


# ---------------------------------------------------------------- linear check
def linear_check():
    """Plane perturbation of the uniform state: numerical growth rate vs closed-form eigenvalue."""
    cases = [(1.0, -1.4, 2), (1.0, -1.4, 4), (2.0, -1.0, 2), (2.0, -1.0, 3), (1.0, 0.5, 2), (0.5, 1.0, 3),
             (3.0, -0.2, 2), (3.0, -0.5, 4)]
    res = []
    for c1, c3, m in cases:
        step = make_stepper(c1, c3, DT)
        k = 2 * np.pi * m / L
        x = np.arange(N) * (L / N)
        X = x[:, None] * np.ones(N)[None, :]
        # start on the steady uniform state in the frame rotating at -c3 (|A| = 1)
        A = np.ones((N, N), complex) * (1 + 1e-6 * np.cos(k * X)) * np.exp(1j * 1e-6 * np.cos(k * X))
        ts, amps = [], []
        for s in range(1, 601):
            A = step(A)
            if s % 10 == 0:
                lg = np.fft.fft2(np.log(A))[m, 0] if False else np.fft.fft2(np.log(A / np.exp(-1j * c3 * s * DT)))[m, 0]
                ts.append(s * DT); amps.append(abs(lg))
        ts, amps = np.array(ts), np.array(amps)
        sel = (ts > 20) & (ts < 50)
        rate = np.polyfit(ts[sel], np.log(amps[sel]), 1)[0]
        M = np.array([[-(2 + k * k), c1 * k * k], [-(c1 * k * k + 2 * c3), -k * k]])
        ev = np.linalg.eigvals(M).real.max()
        res.append(dict(c1=c1, c3=c3, m=m, k=k, rate_numeric=float(rate), rate_exact=float(ev),
                        abs_err=float(abs(rate - ev))))
        print(res[-1])
    os.makedirs(OUT, exist_ok=True)
    json.dump(res, open(os.path.join(OUT, "linear_check.json"), "w"), indent=1)
    return res


# ---------------------------------------------------------------- KS comparison
def ks_run(Lks, seed, steps, dt=0.05, n=N):
    """2D KS in the f_ks form: u_t = -lap u - lap^2 u - 0.5 |grad u|^2, exact linear / explicit nonlinear."""
    k2 = kgrid(n, Lks)
    lin = np.exp((k2 - k2 ** 2) * dt)
    r = np.random.default_rng(seed)
    u = 0.1 * r.standard_normal((n, n))
    dx = Lks / n
    for s in range(steps):
        uh = np.fft.fft2(u) * lin
        uh[0, 0] = 0
        u = np.fft.ifft2(uh).real
        gx = (np.roll(u, -1, 0) - np.roll(u, 1, 0)) / (2 * dx)
        gy = (np.roll(u, -1, 1) - np.roll(u, 1, 1)) / (2 * dx)
        u = u - dt * 0.5 * (gx ** 2 + gy ** 2)
    return u


def grad_stats(f, l, wrapped):
    """Returns (<|grad f|^2>, k_rms of the gradient spectrum) with nearest-neighbor differences."""
    n = f.shape[0]
    dx = l / n
    d = (lambda a, b: wrap(a - b)) if wrapped else (lambda a, b: a - b)
    gx = d(np.roll(f, -1, 0), f) / dx
    gy = d(np.roll(f, -1, 1), f) / dx
    ms = float(np.mean(gx ** 2 + gy ** 2))
    S = np.abs(np.fft.fft2(gx)) ** 2 + np.abs(np.fft.fft2(gy)) ** 2
    k1 = 2 * np.pi * np.fft.fftfreq(n, d=dx)
    k2 = k1[:, None] ** 2 + k1[None, :] ** 2
    S[0, 0] = 0
    # rms wavenumber of the gradient spectrum (a binned peak was too coarse: bin width 0.1 vs peak ~0.2)
    return ms, float(np.sqrt((S * k2).sum() / S.sum()))


def cgle_long(args):
    c1, c3, seed, steps, dt = args
    step = make_stepper(c1, c3, dt)
    A = init(seed, ic="near1")      # defect-free start: phase turbulence is only reached from here
    ms, kp, nd = [], [], []
    for s in range(1, steps + 1):
        A = step(A)
        if s > steps * 0.5 and s % 100 == 0:
            a, b = grad_stats(np.angle(A), L, True)
            ms.append(a); kp.append(b); nd.append(sum(defects(A)))
    return dict(c1=c1, c3=c3, seed=seed, eps=1 + c1 * c3, steps=steps, dt=dt, T=steps * dt,
                grad2=float(np.mean(ms)), kpeak=float(np.mean(kp)), nd_mean=float(np.mean(nd)), nd_max=int(max(nd)),
                nsamples=len(ms))


def ks_stats(args):
    Lks, seed, steps = args
    ms, kp = [], []
    u = ks_run(Lks, seed, steps // 2)           # spin-up then sample
    k2 = kgrid(N, Lks); dt = 0.05
    lin = np.exp((k2 - k2 ** 2) * dt); dx = Lks / N
    for s in range(steps // 2):
        uh = np.fft.fft2(u) * lin; uh[0, 0] = 0; u = np.fft.ifft2(uh).real
        gx = (np.roll(u, -1, 0) - np.roll(u, 1, 0)) / (2 * dx); gy = (np.roll(u, -1, 1) - np.roll(u, 1, 1)) / (2 * dx)
        u = u - dt * 0.5 * (gx ** 2 + gy ** 2)
        if s % 40 == 0:
            a, b = grad_stats(u, Lks, False); ms.append(a); kp.append(b)
    return dict(Lks=Lks, seed=seed, grad2=float(np.mean(ms)), kpeak=float(np.mean(kp)))


def lam_max(c1, c3, n=N, l=L):
    """Largest real part of the linear eigenvalue of the uniform state over the resolved modes
    (k = 2 pi m / L, m = 1..n/2). Positive means Benjamin-Feir unstable inside this box."""
    best = -9.0
    for m in range(1, n // 2):
        k = 2 * np.pi * m / l
        M = np.array([[-(2 + k * k), c1 * k * k], [-(c1 * k * k + 2 * c3), -k * k]])
        best = max(best, np.linalg.eigvals(M).real.max())
    return float(best)


def ks_compare(cases=((2.0, -0.6, 6000), (2.0, -0.65, 3000), (2.0, -0.75, 2000), (1.0, -1.2, 3000), (4.0, -0.5, 2000)), workers=8):
    """Map the CGLE phase equation to KS: phi_t = -|eps| lap phi - a lap^2 phi + g |grad phi|^2,
    a = (1 + c1^2)/2, g = c3 - c1 (derived by hand in the f_cgl.md Spike result, small-eps only).
    x = ell x', t = tau t', ell^2 = a/|eps|, tau = a/eps^2, phi = alpha u, alpha = ell^2/(2|g| tau)."""
    from multiprocessing import Pool
    out = []
    jobs_c, jobs_k, meta = [], [], []
    for c1, c3, T in cases:
        eps = 1 + c1 * c3
        a = 0.5 * (1 + c1 ** 2); g = c3 - c1
        ell2 = a / abs(eps); ell = ell2 ** 0.5; tau = a / eps ** 2
        alpha = ell2 / (2 * abs(g) * tau)
        Lks = L / ell
        ks_steps = int(2 * (T / tau) / 0.05)
        jobs_c.append((c1, c3, 1, int(T / 0.2), 0.2)); jobs_k.append((Lks, 1, ks_steps))
        meta.append(dict(c1=c1, c3=c3, eps=eps, a=a, g=g, ell=ell, tau=tau, alpha=alpha, Lks=Lks,
                         ks_time=T / tau, ks_steps=ks_steps))
    t0 = time.time()
    with Pool(workers) as p:
        rc = p.map_async(cgle_long, jobs_c); rk = p.map_async(ks_stats, jobs_k)
        rc, rk = rc.get(), rk.get()
    for m, c, k in zip(meta, rc, rk):
        m["cgle"] = c; m["ks"] = k
        m["kpeak_cgle_times_ell"] = c["kpeak"] * m["ell"]
        m["kpeak_ks"] = k["kpeak"]                      # already in KS units
        m["grad2_cgle_scaled"] = c["grad2"] * m["ell"] ** 2 / m["alpha"] ** 2
        m["grad2_ks"] = k["grad2"]
    json.dump(meta, open(os.path.join(OUT, "ks_compare.json"), "w"), indent=1)
    print(f"[ks] {time.time() - t0:.1f} s wall")
    for m in meta:
        print(json.dumps({k: v for k, v in m.items() if k not in ("cgle", "ks")}), "\n  cgle", m["cgle"], "\n  ks", m["ks"])
    return meta


# ---------------------------------------------------------------- plots
COL = {"phase turbulence": "#d95f02", "phase turbulence, intermittent defects": "#fdae61",
       "defect turbulence (sustained)": "#7570b3", "defects, still evolving": "#a6a1d6",
       "frozen defects (spirals)": "#1b9e77", "uniform / plane wave": "#bdbdbd", "ordered waves": "#66a61e",
       "diverged": "#000000"}


def plot():
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    rows = []
    import glob
    tags = ["coarse"] + sorted(os.path.basename(p)[5:-5] for p in glob.glob(os.path.join(OUT, "runs_*.json"))
                               if "coarse" not in p and "long" not in p)
    for tag in tags:
        p = os.path.join(OUT, f"runs_{tag}.json")
        if os.path.exists(p):
            for r in json.load(open(p))["runs"]:
                r["pass"] = tag; r["ic"] = r.get("ic", "white"); r["regime"] = classify(r); rows.append(r)
    fig, axs2 = plt.subplots(1, 2, figsize=(15, 6.5))
    c1s = np.linspace(0.01, 4.3, 200)
    seen = set()
    for pi, ax in enumerate(axs2):
        if pi == 0:
            ax.plot(c1s, -1 / c1s, "k--", lw=1, label="1 + c1 c3 = 0 (Benjamin-Feir)")
        else:
            ax.axhline(0, color="k", ls="--", lw=1, label="eps = 1 + c1 c3 = 0 (Benjamin-Feir)")
        for r in rows:
            white = r["ic"] == "white"
            x = r["c1"] + (-0.05 if white else 0.05)
            y = r["c3"] if pi == 0 else r["eps"]
            lab = r["regime"] if (r["regime"] not in seen and pi == 0) else None
            seen.add(r["regime"]) if pi == 0 else None
            ax.scatter(x, y, c=COL.get(r["regime"], "r"), s=60 if white else 34, marker="o" if white else "s",
                       edgecolors="k", linewidths=0.4, label=lab, zorder=3 if white else 4)
        ax.set_xlim(-0.3, 4.4); ax.set_xlabel("c1")
    axs2[0].set_ylim(-3.3, 2.3); axs2[0].set_ylabel("c3")
    axs2[1].set_ylim(-2.2, 1.2); axs2[1].set_ylabel("eps = 1 + c1 c3 (zoom: eps in [-2.2, 1.2])")
    axs2[0].set_title("(c1, c3) plane", fontsize=9); axs2[1].set_title("(c1, eps) zoom near the Benjamin-Feir line", fontsize=9)
    axs2[0].legend(loc="lower right", fontsize=8)
    for ax in axs2:
        ax.grid(alpha=0.3)
    fig.suptitle("CGLE regime map, N=128, L=100, T=600 (circles: white-noise start, squares: near-uniform start; seeds 1-2 overplotted; "
                 "labels from post-hoc thresholds)", fontsize=9)
    fig.tight_layout(); fig.savefig(os.path.join(OUT, "regime_map.png"), dpi=130)
    # gallery: one run per regime, phase as hue and |A| as value, plus |A| alone
    import colorsys
    fl = {}
    for tag in tags:
        p = os.path.join(OUT, f"fields_{tag}.npz")
        if os.path.exists(p):
            fl[tag] = np.load(p)
    pick = {}
    for r in rows:
        pick.setdefault(r["regime"], []).append(r)
    reg = list(pick)
    fig, axs = plt.subplots(2, len(reg), figsize=(3.2 * len(reg), 6.6), squeeze=False)
    for j, name in enumerate(reg):
        r = sorted(pick[name], key=lambda r: -abs(r["nd_mean"]))[0] if "defect" in name else pick[name][len(pick[name]) // 2]
        key = f"{r['c1']}_{r['c3']}_{r['seed']}_{r['ic']}"
        z = fl[r["pass"]]
        if key + "_amp" not in z.files:           # coarse pass was saved before the ic suffix existed
            key = f"{r['c1']}_{r['c3']}_{r['seed']}"
        amp, ph = z[key + "_amp"], z[key + "_ph"]
        hsv = np.stack([(ph + np.pi) / (2 * np.pi), np.ones_like(amp), np.clip(amp, 0, 1)], -1)
        axs[0][j].imshow(matplotlib.colors.hsv_to_rgb(hsv).transpose(1, 0, 2), origin="lower")
        axs[1][j].imshow(amp.T, origin="lower", cmap="gray", vmin=0, vmax=max(1.0, float(amp.max())))
        axs[0][j].set_title(f"{name}\nc1={r['c1']} c3={r['c3']}", fontsize=8)
        for a in (axs[0][j], axs[1][j]):
            a.set_xticks([]); a.set_yticks([])
    axs[0][0].set_ylabel("phase hue, |A| value"); axs[1][0].set_ylabel("|A|")
    fig.tight_layout(); fig.savefig(os.path.join(OUT, "gallery.png"), dpi=110)
    print("plots written")


if __name__ == "__main__":
    which = sys.argv[1] if len(sys.argv) > 1 else "check"
    os.makedirs(OUT, exist_ok=True)
    if which == "timing":
        t = time.time(); r, _ = run((1.0, -1.4, 1, 400, DT, 50, False, 'white')); print("400 steps:", time.time() - t, "s")
    if which in ("check", "all"):
        linear_check()
    if which in ("coarse", "all"):
        c1s = [0, 0.5, 1, 2, 3, 4]
        c3s = [-3, -2, -1.5, -1, -0.7, -0.5, -0.3, 0, 1, 2]
        sweep([(a, b) for a in c1s for b in c3s], [1, 2], 6000, "coarse")
    if which in ("refine", "long"):
        # usage: refine TAG IC STEPS c1:c3 c1:c3 ...   (refine pass uses 2 seeds, long uses 1)
        tag, ic, steps = sys.argv[2], sys.argv[3], int(sys.argv[4])
        pts = [tuple(float(x) for x in a.split(":")) for a in sys.argv[5:]]
        sweep(pts, [1, 2] if which == "refine" else [1], steps, tag, ic=ic)
    if which == "ks":
        ks_compare()
    if which == "lam":
        for c1, c3 in [(1, -1.1), (2, -0.55), (2, -0.6), (3, -0.3667), (3, -0.4), (3, -0.4333), (4, -0.275), (1, -1.2), (2, -0.65)]:
            print(c1, c3, "eps", round(1 + c1 * c3, 3), "lam_max", round(lam_max(c1, c3), 5), "e-folds in T=600:", round(600 * lam_max(c1, c3), 2), "T=2000:", round(2000 * lam_max(c1, c3), 2))
    if which in ("plot", "all"):
        plot()
