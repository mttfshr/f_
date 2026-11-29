#!/usr/bin/env python3
"""NumPy tier, second source: the f_defects_spike detector on f_nematic's director field.

    uv run --no-project --with numpy python3 tests/records/spike_defects_nematic.py

Offline, CPU. Reuses the f_nematic mirror (tests/modules/nematic/nematic_mirror.py: Nematic, seed_noise,
contain, dt_eff, winding, encode_outlets) and the detector and blob helpers of tests/records/spike_defects.py.
The nematic state q = (q1, q2) is the angle-doubled director (arg(q1 + i q2) = 2 phi), so a +1/2 or -1/2
defect is a winding of +1 or -1 of that doubled phase, and the packed outlet (R, G) is already that field
(direction of -q), so the SAME crossing-count detector applies with no half-angle step.

Module-like settings: solver n = 128, dx = scale / 128, uniform quench noise (std 0.1), gradient scheme "fd"
(plan ADR-3), step dt = dt_eff(rate 0.2, zeta, lam), containment each step, gamma 0.1.

Regimes (zeta, scale), two seeds each, labels NOT asserted:
  ACT      zeta 2,   scale 64     (the module's defaults)
  ACT192   zeta 2,   scale 192    (dx 1.5, many defects, the under-sampling stress case)
  LOWACT   zeta 0.5, scale 64
  COARSEN  zeta 0,   scale 64     (relaxational: defects pair up and annihilate)

Measured, as in spike_defects.py: agreement with the float64 winding on (a) the packed outlet and (b) the raw
tensor outlet, both through float32; blob-level threshold on |q| (the coherence) as the D11 analogue; render-size
loops; the per-step count; the share of plaquettes with a doubled-phase step above pi/2.
Outputs: scratch/experiments/defects_spike/nematic_summary.json (gitignored).
"""
import json, os, sys, time
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
for base in ("tests/lib", "tests/modules/cgl", "tests/modules/nematic", "tests/records"):
    sys.path.insert(0, os.path.join(ROOT, base))
import nematic_mirror as nm  # noqa: E402
import cgl_mirror as cm      # noqa: E402
import spike_defects as sd   # noqa: E402

F32 = np.float32
NS = 128
RATE, LAM, GAM = 0.2, 0.0, 0.1
REGIMES = {"ACT": (2.0, 64.0, 200.0), "ACT192": (2.0, 192.0, 200.0),
           "LOWACT": (0.5, 64.0, 200.0), "COARSEN": (0.0, 64.0, 300.0)}     # (zeta, scale, T)
SEEDS = (1, 2)
LAST_STEPS = 100
RENDERS = ((1024, 1024), (1080, 1920))
BLOB_TAUS = (0.05, 0.1, 0.15, 0.2, 0.3, 0.4, 0.5)


def packed_from(q):
    return nm.encode_outlets(q)[1].astype(F32)


def raw_from(q):
    return nm.encode_outlets(q)[0].astype(F32)


def detect_packed(p, s=1):
    re, im = (p[..., 0] - F32(0.5)) * F32(2.0), (p[..., 1] - F32(0.5)) * F32(2.0)
    return sd.w_cross(re, im, s, first=1).astype(int)


def detect_raw(r):
    c1 = r[..., 2] - r[..., 0]
    c2 = (F32(0.5) - r[..., 1]) * F32(4.0)
    return sd.w_cross(c1, c2, 1, first=1).astype(int)


def under_pi2(q):
    a = np.arctan2(q[1], q[0])
    s = [nm.wrap(np.roll(a, -1, 1) - a), nm.wrap(np.roll(np.roll(a, -1, 1), -1, 0) - np.roll(a, -1, 1)),
         nm.wrap(np.roll(a, -1, 0) - np.roll(np.roll(a, -1, 1), -1, 0)), nm.wrap(a - np.roll(a, -1, 0))]
    return float((np.max(np.abs(np.stack(s)), axis=0) > np.pi / 2).mean())


def run(regime, seed):
    zeta, scale, T = REGIMES[regime]
    sim = nm.Nematic(NS, dx=scale / NS, gam=GAM)
    dt = nm.dt_eff(RATE, zeta, LAM)
    q = nm.seed_noise(NS, seed, shape="uniform")
    steps = int(round(T / dt))
    sample_at = {int(round(steps * f)) for f in (0.6, 0.7, 0.8, 0.9, 1.0)}
    states, counts = [], []
    for s in range(1, steps + 1):
        q, _ = sim.step_C(q, dt, zeta, LAM, "fd")
        q = nm.contain(q)
        if not np.isfinite(q).all():
            raise SystemExit(f"{regime} seed {seed}: non-finite at step {s}")
        if s in sample_at:
            states.append(q.copy())
        if s > steps - LAST_STEPS:
            counts.append(sum(nm.defect_counts(q)))
    return states, counts, dt, steps


def analyse(states, counts):
    out = {"samples": [], "tau": {t: 0 for t in BLOB_TAUS}}
    for q in states:
        wr = nm.winding(q).astype(int)
        pk, rw = packed_from(q), raw_from(q)
        out["samples"].append({"n_plus_minus": nm.defect_counts(q), "packed": sd.compare(detect_packed(pk), wr),
                               "raw": sd.compare(detect_raw(rw), wr), "under_pi2": under_pi2(q),
                               "min_S": float(np.sqrt((q * q).sum(0)).min())})
    q = states[-1]
    t32 = np.zeros((NS, NS, 4), F32)
    t32[..., 0], t32[..., 1] = q[0], q[1]
    rend = {"ref_pm": nm.defect_counts(q)}
    for oh, ow in RENDERS:
        up = cm.upsample_periodic(t32, oh, ow)
        qu = np.stack([up[..., 0], up[..., 1]]).astype(np.float64)
        w = detect_packed(packed_from(qu))
        rend[f"{oh}x{ow}_native"] = (int((w > 0).sum()), int((w < 0).sum()))
    out["render"] = rend
    c = np.array(counts)
    out["stepwise"] = {"mean": float(c.mean()), "std": float(c.std()), "steps_changed": int((np.diff(c) != 0).sum()),
                       "of": int(len(c) - 1), "mean_abs_change": float(np.abs(np.diff(c)).mean())}
    return out


def main():
    t0 = time.time()
    result = {}
    for regime in REGIMES:
        agg = {"runs": [], "blob_sweep": {}}
        pooled = []
        for seed in SEEDS:
            ts = time.time()
            states, counts, dt, steps = run(regime, seed)
            a = analyse(states, counts)
            agg["runs"].append({"seed": seed, "dt": dt, "steps": steps, **{k: v for k, v in a.items() if k != "tau"}})
            pooled += states
            print(f"{regime} seed {seed}: dt {dt}, {steps} steps, {time.time() - ts:.0f} s", flush=True)
        if any(nm.defect_counts(q)[0] for q in pooled):
            for tau in BLOB_TAUS:
                tot = [0, 0, 0, 0, 0]
                for q in pooled:
                    S = np.sqrt((q * q).sum(0))
                    r = sd.blobs(S.astype(np.complex128), tau, nm.winding(q).astype(int))
                    tot = [x + y for x, y in zip(tot, r)]
                agg["blob_sweep"][tau] = tot
        result[regime] = agg
    os.makedirs(os.path.join(ROOT, "scratch", "experiments", "defects_spike"), exist_ok=True)
    with open(os.path.join(ROOT, "scratch", "experiments", "defects_spike", "nematic_summary.json"), "w") as f:
        json.dump(result, f, indent=1, default=str)
    report(result)
    print(f"total {time.time() - t0:.0f} s")


def report(result):
    for regime, agg in result.items():
        print(f"\n=== {regime} (zeta {REGIMES[regime][0]}, scale {REGIMES[regime][1]}) ===")
        for r in agg["runs"]:
            sm = r["samples"]
            tot = lambda k, f: sum(s[k][f] for s in sm)
            print(f" seed {r['seed']}: defects (+1/2, -1/2) per sample {[s['n_plus_minus'] for s in sm]}; "
                  f"min |q| {min(s['min_S'] for s in sm):.3f}")
            for k, label in (("packed", "packed outlet"), ("raw", "raw outlet   ")):
                print(f"   {label}: ref {tot(k, 'n_ref')}, missed {tot(k, 'missed')}, invented {tot(k, 'invented')}, "
                      f"flipped {tot(k, 'flipped')}, net charge {[s[k]['net_x'] for s in sm]}")
            print(f"   doubled-phase step > pi/2: {np.mean([s['under_pi2'] for s in sm]) * 100:.3f}% of plaquettes")
            print(f"   render {r['render']}")
            print(f"   per-step count (last {LAST_STEPS} steps): {r['stepwise']}")
        if agg["blob_sweep"]:
            print(" blob-level |q| < tau (pooled over 10 samples): blobs, with a core, cores, covered, 2+ cores")
            for tau, (nb, nc, cores, cov, mer) in agg["blob_sweep"].items():
                print(f"   tau {tau:<5} blobs {nb:5d}  charged {nc:5d} ({100 * nc / max(nb, 1):5.1f}%)  "
                      f"cores {cores:5d}  covered {cov:5d} ({100 * cov / max(cores, 1):5.1f}%)  merged {mer:4d}")
        else:
            print(" no reference defects in any sample (nothing to score)")


if __name__ == "__main__":
    sys.exit(main())
