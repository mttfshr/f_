#!/usr/bin/env python3
"""NumPy spike for ideas/f_rd_stepper_spike.md, tier 1: explicit real-space reaction-diffusion.

Run (from the repo root):
    uv run --no-project --with numpy --with scipy --with matplotlib python3 ideas/f_rd_stepper_spike.py PASS
PASS = stab | gs | edge | gm | all
Outputs go to scratch/experiments/rd_stepper_spike/ (gitignored).

Written 2026-12-14 (Claude offline; no Max, no GPU). Nothing here is measured on the GPU.

STEPPER: forward Euler, 5-point Laplacian, N = 256, float32, one step = one substep.
h is VisualPDE's spatialStep (model length per texel): larger h gives smaller features in
texels and a larger stable dt. Linear diffusion limit: dt <= h^2 / (4 D_max).

Equations and the (a, b) pairs "default" and "gliders" are from VisualPDE
sim/scripts/RD/presets.js (GrayScott, GrayScottGliders, GiererMeinhardt). The pairs "maze"
and "mitosis" are from memory, not checked against a source. Seeds are this script's own.
"""
import json, os, sys, time
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")
from multiprocessing import Pool
import numpy as np

N = 256
OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                    "..", "scratch", "experiments", "rd_stepper_spike"))
REGIMES = {"default": (0.037, 0.06), "gliders": (0.014, 0.054),
           "maze": (0.029, 0.057), "mitosis": (0.0367, 0.0649)}


def lap(f, wrap):
    if wrap:
        return (np.roll(f, 1, 0) + np.roll(f, -1, 0) + np.roll(f, 1, 1) + np.roll(f, -1, 1)) - 4 * f
    p = np.pad(f, 1, mode="edge")
    return (p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]) - 4 * f


def gs_init(seed, dtype):
    rng = np.random.default_rng(seed)
    u = np.zeros((N, N), dtype)
    v = np.ones((N, N), dtype)
    for x, y in rng.integers(0, N - 10, (20, 2)):
        u[x:x + 10, y:y + 10] = 0.5
        v[x:x + 10, y:y + 10] = 0.25
    u += (0.01 * rng.random((N, N))).astype(dtype) * (u > 0)
    return u, v


def gs_step(u, v, a, b, h, dt, wrap):
    r = u * u * v
    du = lap(u, wrap) / (h * h) + r - (a + b) * u
    dv = 2 * lap(v, wrap) / (h * h) - r + a * (1 - v)
    return u + dt * du, v + dt * dv


def features(u):
    """blob count, covered fraction, dominant wavelength in texels"""
    from scipy import ndimage
    mask = u > 0.15
    count = int(ndimage.label(mask)[1])
    p = np.abs(np.fft.fft2(u - u.mean())) ** 2
    k = np.hypot(*np.meshgrid(np.fft.fftfreq(N), np.fft.fftfreq(N)))
    bins = np.bincount((k * N).astype(int).ravel(), p.ravel())
    peak = int(np.argmax(bins[1:N // 2])) + 1
    return count, float(mask.mean()), float(N / (peak + 0.5))


def run_gs(cfg):
    regime, h, dt, T, wrap, dtype, seed = cfg
    a, b = REGIMES[regime]
    dtype = np.dtype(dtype)
    u, v = gs_init(seed, dtype)
    a, b, hh, d = (dtype.type(x) for x in (a, b, h, dt))
    steps = int(round(T / dt))
    every = max(1, int(round(100 / dt)))  # sample each 100 model-time units
    prev, trace = u.copy(), []
    for i in range(1, steps + 1):
        u, v = gs_step(u, v, a, b, hh, d, wrap)
        if i % every == 0:
            if not (np.isfinite(u).all() and np.abs(u).max() < 10):
                return dict(regime=regime, h=h, dt=dt, wrap=wrap, dtype=dtype.name, stable=False,
                            blew_at=i * dt), None
            trace.append((i * dt, float(u.mean()), float(np.abs(u - prev).mean()),
                          float((u > 0.15).mean())))
            prev = u.copy()
    count, cover, wave = features(u)
    final = trace[-1][3]
    grown = next((t for t, _, _, c in trace if c >= 0.8 * final), None) if final > 0.01 else None
    return dict(regime=regime, h=h, dt=dt, wrap=wrap, dtype=dtype.name, stable=True,
                blobs=count, cover=round(cover, 3), wavelength=round(wave, 1), t80=grown,
                change_per_100=float(np.mean([c for _, _, c, _ in trace[-5:]])),
                u_min=float(u.min()), u_max=float(u.max())), u


def run_gm(cfg):
    """Gierer-Meinhardt preset: a=0.5 b=1 c=6.1, D = 1 and 100."""
    h, frac, T = cfg
    f = np.float32
    a, b, c, hh = f(0.5), f(1), f(6.1), f(h)
    dt = f(frac * h * h / 400)
    rng = np.random.default_rng(1)
    u0 = (0.5 + 6.1) / 1.0
    u = (u0 * (1 + 0.01 * rng.standard_normal((N, N)))).astype(f)
    v = np.full((N, N), u0 * u0 / 6.1, f)
    steps = int(round(T / float(dt)))
    every = max(1, steps // 100)
    trace = []
    for i in range(1, steps + 1):
        du = lap(u, True) / (hh * hh) + a + u * u / v - b * u
        dv = 100 * lap(v, True) / (hh * hh) + u * u - c * v
        u, v = u + dt * du, v + dt * dv
        if i % every == 0:
            if not (np.isfinite(u).all() and v.min() > 0):
                return dict(h=h, dt=float(dt), stable=False, blew_at=i * float(dt)), None
            trace.append((i, float(u.std())))
    t80 = next(i for i, s in trace if s >= 0.8 * trace[-1][1])
    _, _, wave = features(u)
    return dict(h=h, dt=float(dt), frac=frac, stable=True, steps=steps, std=float(u.std()), t80_steps=t80,
                wavelength=round(wave, 1), u_max=float(u.max())), u


def gallery(results, name, key):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    got = [(r, u) for r, u in results if u is not None]
    cols = 4
    rows = (len(got) + cols - 1) // cols
    fig, ax = plt.subplots(rows, cols, figsize=(3 * cols, 3.2 * rows), squeeze=False)
    for x in ax.ravel():
        x.axis("off")
    for x, (r, u) in zip(ax.ravel(), got):
        x.imshow(u, cmap="viridis", interpolation="nearest")
        x.set_title(key(r), fontsize=9)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, name), dpi=110)


def sweep(name, fn, cfgs, key=None):
    t = time.time()
    with Pool(8) as pool:
        results = pool.map(fn, cfgs, chunksize=1)
    with open(os.path.join(OUT, name + ".json"), "w") as fh:
        json.dump([r for r, _ in results], fh, indent=1)
    for r, _ in results:
        print(r)
    if key:
        gallery(results, name + ".png", key)
    print(f"{name}: {len(cfgs)} runs, {time.time() - t:.0f} s")


def main():
    os.makedirs(OUT, exist_ok=True)
    which = sys.argv[1] if len(sys.argv) > 1 else "all"
    if which in ("stab", "all"):
        # dt as a fraction of the diffusion limit h^2/8, default and gliders
        sweep("stab", run_gs, [(r, h, round(f * h * h / 8, 4), 2000, True, "float32", 1)
                               for r in ("default", "gliders") for h in (2, 3, 4, 5)
                               for f in (0.5, 0.8, 0.95, 1.1)])
    if which in ("gs", "all"):
        sweep("gs", run_gs, [(r, h, dt, 10000, True, "float32", 1)
                             for r in REGIMES for h, dt in ((2, 0.4), (3, 0.9), (4, 1.0))],
              lambda r: f"{r['regime']} h={r['h']} dt={r['dt']}")
    if which in ("edge", "all"):
        sweep("edge", run_gs, [(r, 3, 0.9, 10000, wrap, t, 1) for r in ("default", "maze")
                               for wrap in (True, False) for t in ("float32", "float64")],
              lambda r: f"{r['regime']} wrap={r['wrap']} {r['dtype']}")
    if which in ("gm", "all"):
        sweep("gm", run_gm, [(h, f, 20.0) for h in (0.5, 1, 2) for f in (0.5, 0.9)],
              lambda r: f"GM h={r['h']} dt={r['dt']:.2g}")


if __name__ == "__main__":
    main()
