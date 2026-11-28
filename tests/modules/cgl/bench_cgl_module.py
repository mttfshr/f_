"""
bench_cgl_module.py -- f_cgl as a shipped patcher in the live module bench (tasks.md T027): the real
chain, the real reset logic and the real load-time reseed, not codebox-by-codebox. Modeled on
tests/modules/ks/bench_ks_module.py. WRITTEN 2026-11-27 (Claude); thresholds are starting values.

Asserted (default dials: c1 2, eps -1, scale 200, rate 0.1, seed Noise):
  - after load the output is finite, inside [0, 1] and opaque (alpha 1)
  - the output follows the render size (the module bench renders 512 x 512 (observed), not n; the solver is a fixed 256 x 256)
  - the load reseed fired and the solver runs: from the Noise seed the field is structured at once (white
    complex noise has |A| spread by itself, unlike f_ks whose seed is near-flat after reset), and stays so
  - the output is COLOR, not luma: the channels differ (phase maps to hue)
  - the pattern evolves: the same module read at two different times differs

Needs Max with tests/bench/bench_module.maxpat open (Vsynth performance patches closed).
Run:  tests/bench.sh -q tests/modules/cgl/bench_cgl_module.py
"""
GROUP = "regression"   # tests/bench.sh runs "regression"; see tests/lib/benchdeps.py list --group
ORDER = 57

import paths as _paths
import sys

import numpy as np

import modulebench as mb
from harness import check, note, run

N = 64


def frame(warmup, outlet=1):
    r, plan, info = mb.run_module("f_cgl", n=N, warmup=warmup, settle=6)
    assert r["status"] != "stalled", r["errors"][-3:]
    arrs = (r.get("arrays") or {}).get("base", {})
    assert outlet in arrs, f"no frame on outlet {outlet} (status {r['status']}, errors {r['errors'][-3:]})"
    return arrs[outlet].astype(np.float64)


def test_live_pattern_after_load():
    for w in (30, 240, 600):
        a = frame(w)
        lum = a[..., :3].mean(axis=-1)
        check(f"frame {w}: finite", float(not np.isfinite(a).all()), 0.0)
        check(f"frame {w}: inside [0, 1]", float(a[..., :3].min() < -1e-6 or a[..., :3].max() > 1 + 1e-6), 0.0)
        check(f"frame {w}: opaque", float(abs(a[..., 3] - 1).max()), 1e-6)
        note(f"frame {w}: output shape", str(a.shape))
        # the module bench renders at its own render size (observed 512 x 512; the contract bench's own harness note says 640),
        # not at n: the solver is a fixed 256 x 256, so a square output that is NOT 256 means the encode stage follows the render size
        check(f"frame {w}: output is square and not the 256 solver size (follows the render size)",
              float(a.shape[0] != a.shape[1] or a.shape[0] == 256), 0.0)
        color = float(np.abs(a[..., 0] - a[..., 1]).mean())
        note(f"frame {w}: luma mean / std, mean |R - G|", f"{lum.mean():.4f} / {lum.std():.4f}, {color:.4f}")
    check("the load reseed fired and the solver runs: real contrast by frame 600 (luma std > 0.05)",
          float(lum.std() < 0.05), 0.0)
    check("the output is colored, not luma (mean |R - G| > 0.02)", float(color < 0.02), 0.0)


def test_vecfield_outlet_follows_the_contract():
    """Outlet 2 (Phase 3): A as a vecfield: finite, in [0, 1], B = 0.5, A = 1, structured (R and G vary), the same size
    as the look outlet, and the zero vector 0.5 is hit near defect cores only (not everywhere)."""
    v = frame(240, outlet=2)
    look = frame(240, outlet=1)
    check("outlet 2: finite", float(not np.isfinite(v).all()), 0.0)
    check("outlet 2: R, G inside [0, 1]", float(v[..., :2].min() < -1e-6 or v[..., :2].max() > 1 + 1e-6), 0.0)
    check("outlet 2: B = 0.5 and A = 1", float(max(np.abs(v[..., 2] - 0.5).max(), np.abs(v[..., 3] - 1).max())), 1e-6)
    check("outlet 2: same size as the look outlet", float(v.shape != look.shape), 0.0)
    sd = float(v[..., :2].std())
    neutral = float((np.abs(v[..., 0] - 0.5) < 0.02).mean() * (np.abs(v[..., 1] - 0.5) < 0.02).mean())
    note("outlet 2: R, G std, share of near-neutral texels", f"{sd:.3f}, {neutral:.4f}")
    check("outlet 2: structured (R, G std > 0.1)", float(sd < 0.1), 0.0)
    check("outlet 2: not neutral everywhere (near-neutral share below 0.2)", float(neutral > 0.2), 0.0)


def test_pattern_evolves():
    a = frame(30)[..., :3]
    b = frame(240)[..., :3]
    d = float(np.abs(a - b).mean())
    note("mean |difference| between frame 30 and frame 240", d)
    check("the pattern evolves (mean difference > 0.02)", float(d < 0.02), 0.0)


if __name__ == "__main__":
    sys.exit(run(globals()))
