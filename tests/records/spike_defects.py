#!/usr/bin/env python3
"""NumPy tier of ideas/f_defects_spike.md: does a winding readout beat thresholding |A| on f_cgl?

    uv run --no-project --with numpy python3 tests/records/spike_defects.py

Offline, CPU. Reuses the spike integrator (ideas/f_cgl_spike.py make_stepper, float64) and the module
mirror's float32 encode and upsample (tests/modules/cgl/cgl_mirror.py: from_complex, vec_encode,
upsample_periodic). Module defaults: N = 256, L = 200, dt = 0.1, T = 300 (3000 steps).

Regimes (c1, c3, start), two seeds each. Points are the T006 points plus one frozen-spiral candidate;
labels are NOT asserted, only what the defect counts do is reported.
  PT   near1, c1 = 2, c3 = -0.7      (phase turbulence: expect no defects)
  DT   white, c1 = 2, c3 = -1        (defect turbulence)
  STAB white, c1 = 1, c3 = -0.5
  FRZ  white, c1 = 4, c3 = -0.3      (frozen-spiral candidate; regime not verified)

Measured (question numbers are those of the spike note):
  Q1/Q3/Q4  per-plaquette agreement with the float64 wrapped-sum winding, for (a) float32 raw state,
            (b) the D10 encoded outlet (0.5 + 0.5 clamp(exp(dt/2) A)), both with the atan2-free
            crossing-count detector;
  Q2        |A| threshold sweep: best F1 against winding != 0, and blobs with no charge at that threshold;
  Q5        detector at render size (1024^2 and 1080x1920, native 2x2 loop) and stride 4 at 1024^2;
  Q6        share of plaquettes whose largest edge phase step exceeds pi/2;
  Q7        defect count per step over the last 150 steps (events per frame).
Outputs: scratch/experiments/defects_spike/summary.json and states_<regime>.npy (gitignored).
"""
import importlib.util, json, os, sys, time
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("VECLIB_MAXIMUM_THREADS", "1")
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
for base in ("tests/lib", "tests/modules/cgl"):
    sys.path.insert(0, os.path.join(ROOT, base))
import cgl_mirror as M  # noqa: E402
F32 = np.float32

spec = importlib.util.spec_from_file_location("cglspike", os.path.join(ROOT, "ideas", "f_cgl_spike.py"))
sp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sp)

N, L, DT, T = 256, 200.0, 0.1, 300.0
SAMPLE_T = (100.0, 150.0, 200.0, 250.0, 300.0)
STEPWISE_FROM = T - 15.0                     # every-step defect counts for the last 150 steps
REGIMES = {"PT": (2.0, -0.7, "near1"), "DT": (2.0, -1.0, "white"),
           "STAB": (1.0, -0.5, "white"), "FRZ": (4.0, -0.3, "white")}
SEEDS = (1, 2)
TAUS = [round(x, 2) for x in np.arange(0.05, 1.0, 0.05)]
RENDERS = ((1024, 1024), (1080, 1920))


def start(seed, n, ic, pert=0.05):
    r = np.random.default_rng(seed)
    z = r.standard_normal((n, n)) + 1j * r.standard_normal((n, n))
    return 0.5 * z if ic == "white" else 1.0 + pert * z


def wrap(d):
    return (d + np.pi) % (2 * np.pi) - np.pi


def corners(a, s=1, first=0):
    """Loop corners (00, first-axis step, both steps, second-axis step). first=0 is the loop order of
    cgl_mirror.defects(); first=1 is the order of nematic_mirror.winding() (the opposite sense)."""
    p10 = np.roll(a, -s, first)
    return a, p10, np.roll(p10, -s, 1 - first), np.roll(a, -s, 1 - first)


def w_ref(A, s=1):
    """Winding per plaquette from wrapped phase steps (float64 reference; same loop as the mirror's
    defects()). Also returns the largest edge step per plaquette."""
    t = corners(np.angle(A), s)
    ds = [wrap(t[(k + 1) % 4] - t[k]) for k in range(4)]
    w = np.rint(sum(ds) / (2 * np.pi)).astype(int)
    return w, np.max(np.abs(np.stack(ds)), axis=0)


def edge(ar, ai, br, bi):
    """+1 for a counterclockwise crossing of the positive real axis along a -> b, -1 for clockwise.
    No atan2 (spec D12). Half-open on Im, so an exact zero is a convention, not an error."""
    cr = ar * bi - ai * br
    up = (ai <= 0) & (bi > 0) & (cr > 0)
    dn = (bi <= 0) & (ai > 0) & (cr < 0)
    return up.astype(np.int8) - dn.astype(np.int8)


def w_cross(re, im, s=1, first=0):
    R, I = corners(re, s, first), corners(im, s, first)
    return sum(edge(R[k], I[k], R[(k + 1) % 4], I[(k + 1) % 4]) for k in range(4)).astype(int)


def decode(enc):
    return (enc[..., 0] - F32(0.5)) * F32(2.0), (enc[..., 1] - F32(0.5)) * F32(2.0)


def compare(wx, wr):
    r, x = wr != 0, wx != 0
    return {"n_ref": int(r.sum()), "missed": int((r & ~x).sum()), "invented": int((~r & x).sum()),
            "flipped": int((r & x & (wx != wr)).sum()), "net_x": int(wx.sum()), "net_ref": int(wr.sum())}


def count_pm(w):
    return int((w > 0).sum()), int((w < 0).sum())


def run(regime, seed):
    c1, c3, ic = REGIMES[regime]
    step = sp.make_stepper(c1, c3, DT, N, L)
    A = start(seed, N, ic)
    steps = int(round(T / DT))
    sample_at = {int(round(t / DT)) for t in SAMPLE_T}
    first_step = int(round(STEPWISE_FROM / DT))
    states, counts = [], []
    for s in range(1, steps + 1):
        A = step(A)
        if s in sample_at:
            if not np.isfinite(A).all():
                raise SystemExit(f"{regime} seed {seed}: non-finite at step {s}")
            states.append(A.copy())
        if s > first_step:
            counts.append(sum(count_pm(w_ref(A)[0])))
    return states, counts


def analyse(states, counts):
    out = {"samples": [], "tau": {t: [0, 0, 0] for t in TAUS}}
    for A in states:
        wr, mx = w_ref(A)
        t32 = M.from_complex(A)
        raw = compare(w_cross(A.real.astype(F32), A.imag.astype(F32)), wr)
        enc = M.vec_encode(t32, dt=DT)
        re, im = decode(enc)
        encd = compare(w_cross(re, im), wr)
        amp = np.abs(A)
        minp = np.minimum.reduce(corners(amp))
        for tau in TAUS:
            fl = minp < tau
            r = wr != 0
            out["tau"][tau][0] += int((fl & r).sum())
            out["tau"][tau][1] += int((fl & ~r).sum())
            out["tau"][tau][2] += int((~fl & r).sum())
        out["samples"].append({"n_plus_minus": count_pm(wr), "raw_f32": raw, "encoded": encd,
                               "under_pi2": float((mx > np.pi / 2).mean()), "min_amp": float(amp.min())})
    A = states[-1]
    wr = w_ref(A)[0]
    t32 = M.from_complex(A)
    rend = {"ref_pm": count_pm(wr)}
    for oh, ow in RENDERS:
        enc = M.vec_encode(M.upsample_periodic(t32, oh, ow), dt=DT)
        re, im = decode(enc)
        rend[f"{oh}x{ow}_native"] = count_pm(w_cross(re, im, 1))
        if (oh, ow) == (1024, 1024):
            rend["1024x1024_stride4"] = count_pm(w_cross(re, im, 4))
    out["render"] = rend
    c = np.array(counts)
    out["stepwise"] = {"mean": float(c.mean()), "std": float(c.std()),
                       "steps_changed": int((np.diff(c) != 0).sum()), "of": int(len(c) - 1),
                       "mean_abs_change": float(np.abs(np.diff(c)).mean())}
    return out


def blobs(A, tau, wr):
    """Periodic 4-connected blobs of |A| < tau. Returns (n_blobs, n_charged, n_cores, n_cores_covered,
    n_blobs_with_2plus_cores). A core is a plaquette with winding != 0; it touches the blobs that hold
    any of its four corner texels."""
    mask = np.abs(A) < tau
    n = A.shape[0]
    parent = {}

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    ys, xs = np.nonzero(mask)
    for y, x in zip(ys, xs):
        parent[(y, x)] = (y, x)
    for y, x in zip(ys, xs):
        for ny, nx in (((y + 1) % n, x), (y, (x + 1) % n)):
            if mask[ny, nx]:
                a, b = find((y, x)), find((ny, nx))
                if a != b:
                    parent[a] = b
    roots = {find(p) for p in parent}
    per_blob, cores, covered = {}, 0, 0
    for y, x in zip(*np.nonzero(wr)):
        cores += 1
        touched = {find(p) for p in ((y, x), ((y + 1) % n, x), ((y + 1) % n, (x + 1) % n), (y, (x + 1) % n))
                   if p in parent}
        covered += bool(touched)
        for r in touched:
            per_blob[r] = per_blob.get(r, 0) + 1
    return len(roots), len(per_blob), cores, covered, sum(1 for v in per_blob.values() if v >= 2)


BLOB_TAUS = (0.05, 0.1, 0.15, 0.2, 0.3, 0.4, 0.5)


def main():
    t0 = time.time()
    result = {}
    for regime in REGIMES:
        agg = {"runs": [], "tau": {t: [0, 0, 0] for t in TAUS}, "blobs": None}
        pooled_states = []
        for seed in SEEDS:
            ts = time.time()
            states, counts = run(regime, seed)
            a = analyse(states, counts)
            agg["runs"].append({"seed": seed, **{k: v for k, v in a.items() if k != "tau"}})
            for t in TAUS:
                for i in range(3):
                    agg["tau"][t][i] += a["tau"][t][i]
            pooled_states += states
            print(f"{regime} seed {seed}: done in {time.time() - ts:.0f} s", flush=True)
        best = None
        for t, (tp, fp, fn) in agg["tau"].items():
            if tp + fn == 0:
                continue
            p = tp / (tp + fp) if tp + fp else 0.0
            r = tp / (tp + fn)
            f1 = 2 * p * r / (p + r) if p + r else 0.0
            if best is None or f1 > best[0]:
                best = (f1, t, p, r)
        agg["best"] = best
        agg["blob_sweep"] = {}
        if best:
            for tau in BLOB_TAUS:
                tot = [0, 0, 0, 0, 0]
                for A in pooled_states:
                    r = blobs(A, tau, w_ref(A)[0])
                    tot = [x + y for x, y in zip(tot, r)]
                agg["blob_sweep"][tau] = tot
        os.makedirs(os.path.join(ROOT, "scratch", "experiments", "defects_spike"), exist_ok=True)
        np.save(os.path.join(ROOT, "scratch", "experiments", "defects_spike", f"states_{regime}.npy"),
                np.stack(pooled_states))
        result[regime] = agg
    os.makedirs(os.path.join(ROOT, "scratch", "experiments", "defects_spike"), exist_ok=True)
    with open(os.path.join(ROOT, "scratch", "experiments", "defects_spike", "summary.json"), "w") as f:
        json.dump(result, f, indent=1, default=str)
    report(result)
    print(f"total {time.time() - t0:.0f} s")


def report(result):
    for regime, agg in result.items():
        print(f"\n=== {regime} ===")
        for r in agg["runs"]:
            sm = r["samples"]
            tot = lambda k, f: sum(s[k][f] for s in sm)
            print(f" seed {r['seed']}: defects (+/-) per sample "
                  f"{[s['n_plus_minus'] for s in sm]}; min|A| {min(s['min_amp'] for s in sm):.3f}")
            print(f"   float32 raw  : ref {tot('raw_f32', 'n_ref')}, missed {tot('raw_f32', 'missed')}, "
                  f"invented {tot('raw_f32', 'invented')}, flipped {tot('raw_f32', 'flipped')}, "
                  f"net charge {[s['raw_f32']['net_x'] for s in sm]}")
            print(f"   D10 encoded  : ref {tot('encoded', 'n_ref')}, missed {tot('encoded', 'missed')}, "
                  f"invented {tot('encoded', 'invented')}, flipped {tot('encoded', 'flipped')}, "
                  f"net charge {[s['encoded']['net_x'] for s in sm]}")
            print(f"   edge step > pi/2: {np.mean([s['under_pi2'] for s in sm]) * 100:.3f}% of plaquettes")
            print(f"   render {r['render']}")
            print(f"   per-step count (last 150 steps): {r['stepwise']}")
        if agg["blob_sweep"]:
            f1, tau, p, rc = agg["best"]
            print(f" plaquette-level |A| threshold: best F1 {f1:.3f} at tau {tau} (precision {p:.3f}, recall {rc:.3f})"
                  " [biased against wide blobs]")
            print(" blob-level |A| < tau (pooled over 10 samples): tau, blobs, with a core, cores, cores covered, "
                  "blobs holding 2+ cores")
            for tau, (nb, nc, cores, cov, mer) in agg["blob_sweep"].items():
                print(f"   tau {tau:<5} blobs {nb:5d}  charged {nc:5d} ({100 * nc / max(nb, 1):5.1f}%)  "
                      f"cores {cores:5d}  covered {cov:5d} ({100 * cov / max(cores, 1):5.1f}%)  merged {mer:4d}")
        else:
            print(" |A| threshold: no reference defects in any sample (nothing to score)")


if __name__ == "__main__":
    sys.exit(main())
