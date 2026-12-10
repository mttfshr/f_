"""
bench_phasemag.py -- f_phasemag Phase 1 (T034): the shipped codeboxes on the GPU through the codebox bench, diffed
against the Phase 0/T031 mirror (phasemag_mirror.module) and against closed forms. WRITTEN 2026-12-10 (Claude,
offline); NOT RUN. T040 (Matt's go, one named test, -q) is the first run, so every tolerance below is a proposal to be
calibrated from that run's measured errors and recorded in tasks.md.

The module is seven pix (src/f_phasemag/definition.py). The harness runs one codebox per job, so the chain is a Python
loop feeding each job's output to the next, exactly as the shipped patcher wires them:

    min -> fx -> fy -> swap -> iy -> ix -> out

Conventions held (bench-test-authoring): every Param is pinned in every job from one PINNED dict per stage plus the
case's deltas; stages that read `norm` run at an explicit `dim`; input 1 of a stage with an `r draw` bang inlet is a
4x4 stand-in (nothing reads it); both donors are 512 x 512 so the minify's 8 x 8 taps are exact (factor 2); a changed
input is tested by chaining single-frame jobs (no per-step swap exists).

**All donors are GRAY (R = G = B).** The out stage's dry signal is A's own color, and the mirror's is gray A; they agree
only on gray inputs (tasks.md Record, T032).

The reference is built outside the shipped stages: box minify of the gray donors to the 256 grid, the mirror's module()
(raw signed result), then the library's bilinear magnify, gain, range base, mix and clamp, in float32.

  TOL_SWAP   GPU chain vs the mirror (float32 DFT stages): 5e-5 (calibrated at T040: observed worst 4.5e-6)
  TOL_EXACT  copies and exact identities (bypass, mix 0): 1e-6

Run:  tests/bench.sh -q tests/modules/phasemag/bench_phasemag.py          (Matt's go first; Max foreground, bench.maxpat open)
"""
GROUP = "regression"
ORDER = 192

import paths as _paths  # noqa: F401  (puts the tests/lib folders on sys.path)

import numpy as np

import benchclient as bc
from harness import check, note, run
import convolve_mirror as cm
import phasemag_mirror as pm
from phasemag_mirror import F32

SRC = _paths.REPO / "src" / "f_phasemag"
CODE = {n: (SRC / f"codebox_{n}.gen").read_text()
        for n in ("min", "dft_fx", "dft_fy", "dft_iy", "dft_ix", "swap", "out")}

G = 256                 # the grid (a literal in every stage)
S = 512                 # donor size in the tests: factor 2 onto the grid, so the minify is an exact box
BANG = np.zeros((4, 4, 4), F32)     # stand-in for the `r draw` bang on inlet 1
BLACK_B = np.zeros((64, 64, 4), F32)  # what an unconnected inlet 1 holds
TOL_SWAP = 5e-5     # observed worst 4.5e-6 (T040, 2026-12-10); float32 DFT stages, 10x headroom
TOL_EXACT = 1e-6

PINNED = {
    "min": {"window": 0.0, "src_b": 1.0},
    "swap": {"hybrid_pct": 0.0, "out_range": 0.0},
    "out": {"out_range": 0.0, "gain": 1.0, "mix_pct": 100.0, "bypass_gate": 0.0},
}


def gray(g):
    t = np.ones(g.shape + (4,), F32)
    t[..., :3] = np.asarray(g, F32)[..., None]
    return t


def stage(name, inputs, params, dim):
    out, r = bc.run_pass(CODE[name], inputs, dim=dim, params=params)
    check(f"{name} status ok", 0 if r["status"] == "ok" else 1, 0)
    return out.reshape(dim[1], dim[0], 4)


def gpu_chain(a, b=None, window=0, out_range=0, gain=1.0, hybrid=0.0, mix_pct=100.0, bypass=0.0, upto=None):
    """The whole chain on the bench. a, b: (S, S, 4) gray; b None = inlet 1 unconnected (black texture, src_b 0).
    upto "swap" returns the swap stage's grid instead (for the DC bin check)."""
    h, w = a.shape[:2]
    pmn = dict(PINNED["min"], window=float(window), src_b=0.0 if b is None else 1.0)
    t = stage("min", [BANG, a, BLACK_B if b is None else b], pmn, (G, G))
    t = stage("dft_fx", [t], {}, (G, G))
    t = stage("dft_fy", [t], {}, (G, G))
    t = stage("swap", [t], dict(PINNED["swap"], hybrid_pct=float(hybrid), out_range=float(out_range)), (G, G))
    if upto == "swap":
        return t
    t = stage("dft_iy", [t], {}, (G, G))
    t = stage("dft_ix", [t], {}, (G, G))
    po = dict(PINNED["out"], out_range=float(out_range), gain=float(gain), mix_pct=float(mix_pct), bypass_gate=float(bypass))
    return stage("out", [BANG, a, t], po, (w, h))


def reference(a, b=None, window=0, out_range=0, gain=1.0, hybrid=0.0, mix_pct=100.0):
    """The mirror's signed result on the grid, then the out stage's arithmetic at render size, float32."""
    ga = cm.box_minify(a[..., 0], G)
    gb = None if b is None else cm.box_minify(b[..., 0], G)
    x = pm.module(ga, gb, window=bool(window), out_range=("midgray" if out_range == 0 else "keepmean"),
                  hybrid_pct=hybrid, raw=True)
    xr = cm.magnify(x, a.shape[0], a.shape[1])
    wet = xr * F32(gain) + (F32(0.5) if out_range == 0 else F32(0.0))
    dry = a[..., 0]
    mx = F32(mix_pct) / F32(100.0)
    return np.clip(dry + (wet - dry) * mx, 0.0, 1.0).astype(F32)


def err(got, want):
    """Max abs error of every rgb channel of the GPU frame against a gray (H, W) reference."""
    return float(np.abs(got[..., :3].astype(np.float64) - want[..., None].astype(np.float64)).max())


# ---- fixtures (gray, structured: the swap needs a donor with phase structure, S1) ----
def shapes(seed):
    r = np.random.default_rng(seed)
    t = np.zeros((S, S), F32)
    yy, xx = np.mgrid[0:S, 0:S]
    for _ in range(14):
        cy, cx, rad = r.integers(40, S - 40), r.integers(40, S - 40), r.integers(14, 60)
        t[(yy - cy) ** 2 + (xx - cx) ** 2 < rad ** 2] += r.uniform(0.2, 0.6)
    t[r.integers(60, S - 60):][:6, 40:S - 40] += 0.4
    return np.clip(t, 0, 1).astype(F32)


def grain(seed):
    r = np.random.default_rng(seed)
    return np.clip(0.5 + 0.25 * r.standard_normal((S, S)), 0, 1).astype(F32)


def pair():
    return gray(grain(1) * 0.5 + shapes(7) * 0.5), gray(shapes(2))


# ---- tests ----
def test_compiles_and_runs():
    """Every stage compiles and the chain returns a finite frame in range, alpha 1 (status is checked in stage())."""
    a, b = pair()
    o = gpu_chain(a, b)
    check("output finite", 0 if np.isfinite(o).all() else 1, 0)
    check("output in 0..1", max(0.0, float(o.max()) - 1.0, -float(o.min())), 1e-6)
    check("alpha is 1", float(np.abs(o[..., 3] - 1.0).max()), 0.0)
    check("output is gray (R = G = B)", float(np.abs(o[..., 0] - o[..., 1]).max() + np.abs(o[..., 1] - o[..., 2]).max()), 1e-6)


def test_swap_matches_mirror_both_variants_and_ranges():
    """US1, US2, NF-002: pure swap, window Off and Hann, Mid-gray and Keep mean, vs the mirror."""
    a, b = pair()
    for window in (0, 1):
        for rng in (0, 1):
            got = gpu_chain(a, b, window=window, out_range=rng, gain=1.0)
            want = reference(a, b, window=window, out_range=rng, gain=1.0)
            e = err(got, want)
            tag = f"window {'Hann' if window else 'Off'}, {'Keep mean' if rng else 'Mid-gray'}"
            note(f"{tag}: GPU vs mirror max error", e)
            check(f"{tag} vs mirror", e, TOL_SWAP)


def test_swap_reads_as_the_phase_donor():
    """US1-1 on the GPU: window Off, the output correlates more with B than with A (luma, Keep mean, unclamped sense
    by the pre-clamp range of this fixture; the margin 0.1 is a proposal, the mirror's own was 0.2)."""
    a, b = pair()
    o = gpu_chain(a, b, window=0, out_range=1, gain=1.0)[..., 0]
    c = lambda p, q: float(np.corrcoef(p.ravel(), q.ravel())[0, 1])
    ca, cb = c(o, a[..., 0]), c(o, b[..., 0])
    note("correlation of the output with A and with B", (ca, cb))
    check("the phase donor leads by the margin", 0 if cb - ca > 0.1 else 1, 0)


def test_hybrid_matches_mirror_and_reverse_swap():
    """G13: hybrid 0 is the pure swap, 100 the reverse swap (|B| with A's phase), 40 a mixed case; all vs the mirror."""
    a, b = pair()
    for h in (0.0, 40.0, 100.0):
        e = err(gpu_chain(a, b, out_range=1, hybrid=h), reference(a, b, out_range=1, hybrid=h))
        note(f"hybrid {h}: GPU vs mirror max error", e)
        check(f"hybrid {h} vs mirror", e, TOL_SWAP)
    rev = gpu_chain(a, b, out_range=1, hybrid=100.0)
    rev_swapped = gpu_chain(b, a, out_range=1, hybrid=0.0)   # |B| with A's phase, the donors exchanged: the same picture
    check("hybrid 100 equals the pure swap with the donors exchanged", float(np.abs(rev - rev_swapped)[..., :3].max()), TOL_SWAP)


def test_unconnected_b_is_a():
    """FR-007: inlet 1 unconnected (black texture, src_b 0) gives B = A: the output is A's luma through the grid."""
    a, _ = pair()
    got = gpu_chain(a, None, out_range=1, gain=1.0)
    e = err(got, reference(a, None, out_range=1, gain=1.0))
    note("unconnected B: GPU vs mirror max error", e)
    check("B = A vs mirror", e, TOL_SWAP)
    same = gpu_chain(a, a, out_range=1, gain=1.0)
    check("unconnected B equals B wired to A", float(np.abs(got - same)[..., :3].max()), TOL_SWAP)


def test_dc_bin_and_mean():
    """G8, G12: Mid-gray zeroes bin (0, 0) of the swap stage's spectrum, Keep mean leaves A's mean there."""
    a, b = pair()
    mid = gpu_chain(a, b, out_range=0, upto="swap")
    keep = gpu_chain(a, b, out_range=1, upto="swap")
    check("Mid-gray: DC bin is zero", float(np.abs(mid[0, 0, :2]).max()), TOL_EXACT)
    mean_a = float(cm.box_minify(a[..., 0], G).mean())
    dc = float(keep[0, 0, 0])
    note("Keep mean: DC bin real part vs N*N*mean(A grid)", (dc, mean_a * G * G))
    check("Keep mean: DC bin is A's mean times N^2 (relative)", abs(dc - mean_a * G * G) / (mean_a * G * G), 1e-4)
    check("Keep mean: DC imaginary part is zero", abs(float(keep[0, 0, 1])) / (mean_a * G * G), 1e-4)


def test_opposite_phases_are_finite():
    """G4: B = A rolled by half the frame has B_hat = A_hat * (-1)^(kx + ky); at hybrid 50 the odd-parity bins ought to
    cancel. No NaN or inf; the even bins (which survive) match the mirror. The odd bins are NOT asserted: probe_cancel.py
    (2026-12-10) found the GPU leaves up to 0.997 of |A_hat| there (median 0.18) where the mirror leaves exactly 0,
    because float32 DFT rounding makes the two phasors only approximately opposite for weak bins; see tasks.md."""
    a, _ = pair()
    b = np.roll(a, (S // 2, S // 2), (0, 1))
    got = gpu_chain(a, b, out_range=1, hybrid=50.0)
    check("opposite phases: finite", 0 if np.isfinite(got).all() else 1, 0)
    spec = gpu_chain(a, b, out_range=1, hybrid=50.0, upto="swap")
    ga = cm.box_minify(a[..., 0], G)
    gb = cm.box_minify(b[..., 0], G)
    want = pm.swap_bins(np.fft.fft2(ga).astype(np.complex64), np.fft.fft2(gb).astype(np.complex64), 0.5, 0.5)
    gc = spec[..., 0].astype(np.float64) + 1j * spec[..., 1].astype(np.float64)
    even = (np.add.outer(np.arange(G), np.arange(G)) % 2) == 0
    scale = float(np.abs(want).max())
    e = float(np.abs(gc - want)[even].max()) / scale
    note("opposite phases: even bins, max |GPU - mirror| relative to the largest bin", e)
    check("opposite phases: surviving (even) bins match the mirror", e, 1e-5)


def test_gain_mix_bypass():
    """G8, G10: gain, mix_pct and bypass_gate on the out stage (gray donors, so the dry A equals the mirror's)."""
    a, b = pair()
    g2 = gpu_chain(a, b, out_range=0, gain=2.0)
    check("gain 2 vs mirror", err(g2, reference(a, b, out_range=0, gain=2.0)), TOL_SWAP)
    half = gpu_chain(a, b, out_range=0, mix_pct=50.0)
    check("mix 50 vs mirror", err(half, reference(a, b, out_range=0, mix_pct=50.0)), TOL_SWAP)
    dry = gpu_chain(a, b, gain=4.0, mix_pct=0.0)
    check("mix 0 is the dry A", float(np.abs(dry - a)[..., :3].max()), TOL_EXACT)
    byp = gpu_chain(a, b, gain=4.0, bypass=1.0)
    check("bypass_gate 1 is A, rgb", float(np.abs(byp - a)[..., :3].max()), TOL_EXACT)
    check("bypass_gate 1 alpha is A's", float(np.abs(byp[..., 3] - a[..., 3]).max()), TOL_EXACT)


def test_changed_input_appears_in_the_same_frame():
    """FR-006: a forward chain with no frame delay. Chained single-frame jobs: after (A1, B1) a job (A2, B1) equals a fresh
    mirror result, and (A2, B2) likewise; the B change moves the picture."""
    a1, b1 = pair()
    a2 = gray(shapes(9))
    b2 = gray(grain(5))
    gpu_chain(a1, b1)
    o1 = gpu_chain(a2, b1, out_range=1)
    check("new A, old B, vs mirror", err(o1, reference(a2, b1, out_range=1)), TOL_SWAP)
    o2 = gpu_chain(a2, b2, out_range=1)
    check("new B, same A, vs mirror", err(o2, reference(a2, b2, out_range=1)), TOL_SWAP)
    d = float(np.abs(o1 - o2)[..., :3].max())
    check("the B change moves the picture by more than the tolerance", 0 if d > 10 * TOL_SWAP else 1, 0)


if __name__ == "__main__":
    bc.require_bench()
    import sys
    sys.exit(run(globals()))
