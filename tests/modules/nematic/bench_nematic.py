"""
bench_nematic.py -- f_nematic tier 2: PHASE 1 render stage (T033, run 5/5) and PHASE 3 solver stages (T063): the real codebox file src/f_nematic/codebox_enc.gen run on
the GPU through the codebox bench and diffed against the NumPy mirror (nematic_mirror.kinematic_render, encode_outlets).
A bench run needs Matt's go, Max with tests/bench/bench.maxpat open and Max in the foreground.

The codebox is a stateless generator, one pass, three outlets: raw tensor, packed tensor, schlieren. Every job pins every
Param (the bench keeps a Param's last value between jobs: bench-test-authoring #2). The render size comes from the
width / height Params (render_dim drives them in the module).

Tolerances are STARTING POINTS (inferred, calibrate at the first run): the field passes angles up to about 25 rad through
cos / sin, atan2 and tanh on the GPU, so 1e-3 on the tensor channels; the packed R, G divide by |c| + 1e-7 and are compared
only where S > 0.1 (a division by a tiny |c| near a core amplifies float noise by design).

Run (with Matt's go):  tests/bench.sh -q tests/modules/nematic/bench_nematic.py
"""
GROUP = "regression"
ORDER = 175            # integers only

import paths as _paths
import numpy as np

import benchclient as bc
from harness import check, note, run

import nematic_mirror as nm
from pathlib import Path

CODE = (_paths.REPO / "src" / "f_nematic" / "codebox_enc.gen").read_text()
H, W = 144, 256
BLANK = np.zeros((H, W, 4), np.float32)
PINNED = dict(source=1.0, defects=1.0, ph=0.0, look=0.0, bypass_gate=0.0, width=float(W), height=float(H))
CASES = {
    "one pair": dict(defects=1.0, ph=0.0),
    "two pairs, phase 0.37, look 20": dict(defects=2.0, ph=0.37, look=20.0),
    "four pairs, phase 0.81, look 135": dict(defects=4.0, ph=0.81, look=135.0),
}
TOL_TENSOR = 1e-3
TOL_PACKED = 2e-3


def gpu(params):
    p = {**PINNED, **params}
    outs, r = bc.run_pass(CODE, [BLANK, BLANK], dim=(W, H), params=p, timeout_ms=30000, all_outputs=True)
    if r["status"] != "ok" or outs[0] is None:
        raise AssertionError(f"bench job failed: {r['status']} {r['errors']} ({r['job_dir']})")
    return outs


def mirror(params):
    p = {**PINNED, **params}
    q = nm.kinematic_render(H, W, p["defects"], p["ph"])
    return q, nm.encode_outlets(q, p["look"], p["bypass_gate"])


def worst(a, b):
    a = np.asarray(a, np.float64)
    if not np.isfinite(a).all():
        return float("inf")
    return float(np.abs(a - np.asarray(b, np.float64)).max())


def test_compiles_and_runs_all_three_outlets():
    outs = gpu({})
    for i, name in enumerate(("raw tensor", "packed tensor", "schlieren")):
        assert outs[i] is not None, f"outlet {i + 1} ({name}) is silent"
        check(f"{name} outlet finite", 0 if np.isfinite(outs[i]).all() else 1, 0)


def test_outlets_match_mirror():
    for label, params in CASES.items():
        outs = gpu(params)
        q, (raw, packed, sch) = mirror(params)
        S = np.minimum(np.sqrt((q * q).sum(0)), 1.0)
        m = S > 0.1
        check(f"[{label}] raw RGB vs mirror", worst(outs[0][..., :3], raw[..., :3]), TOL_TENSOR)
        check(f"[{label}] raw alpha is 1", worst(outs[0][..., 3], 1.0), 0.0)
        check(f"[{label}] packed R, G vs mirror (S > 0.1)", worst(outs[1][..., :2][m], packed[..., :2][m]), TOL_PACKED)
        check(f"[{label}] packed B is 1", worst(outs[1][..., 2], 1.0), 1e-6)
        check(f"[{label}] packed A (coherence) vs mirror", worst(outs[1][..., 3], packed[..., 3]), TOL_TENSOR)
        check(f"[{label}] schlieren RGB vs mirror", worst(outs[2][..., :3], sch[..., :3]), TOL_TENSOR)
        check(f"[{label}] schlieren alpha is 1", worst(outs[2][..., 3], 1.0), 0.0)


def test_raw_decodes_to_the_director_on_the_gpu():
    """The documented decode of the GPU's raw outlet gives trace 1, coherence = S and the structure axis = the mirror's
    director (US1-1), independent of the mirror's own emission code."""
    params = CASES["two pairs, phase 0.37, look 20"]
    outs = gpu(params)
    q, _ = mirror(params)
    jxx, jxy, jyy = nm.decode_raw(outs[0].astype(np.float64))
    tr, coh, th = nm.eigen_axis(jxx, jxy, jyy)
    S = np.minimum(np.sqrt((q * q).sum(0)), 1.0)
    m = S > 0.3
    check("GPU raw: trace 1", worst(tr, 1.0), 1e-3)
    check("GPU raw: coherence = S", worst(coh[m], S[m]), 2e-3)
    check("GPU raw: structure axis = director (S > 0.3)", float(nm.axis_error(th, nm.director(q))[m].max()), 5e-3)


def test_bypass_states_are_exact():
    """bypass_gate = 1: raw the neutral tensor (0, 0.5, 0, 1), packed (0.5, 0.5, 0, 0), schlieren black, A = 1 (N17)."""
    outs = gpu(dict(bypass_gate=1.0))
    check("bypass: raw is (0, 0.5, 0, 1)", worst(outs[0], np.array([0, 0.5, 0, 1.0])), 1e-6)
    check("bypass: packed is (0.5, 0.5, 0, 0)", worst(outs[1], np.array([0.5, 0.5, 0, 0])), 1e-6)
    check("bypass: schlieren is black, A = 1", worst(outs[2], np.array([0, 0, 0, 1.0])), 1e-6)


def test_phase_wraps_on_the_gpu():
    """ph 0.25 and ph 1.25 are the same frame (closed paths; binary fractions, exact in float32), to trig rounding."""
    a, b = gpu(dict(defects=3.0, ph=0.25)), gpu(dict(defects=3.0, ph=1.25))
    check("ph 0.25 vs 1.25: all three outlets", max(worst(a[i], b[i]) for i in range(3)), 2e-3)


# ------------------------------------------------------------------ Phase 3: the solver stages (src/f_nematic/codebox_*.gen)
SRC = _paths.REPO / "src" / "f_nematic"
NS = 128
Lbox = 64.0
SOLVER = {k: (SRC / f"codebox_{k}.gen").read_text() for k in ("seed", "pass", "flow", "rhs", "upd", "nl", "dft_fx", "dft_fy", "dft_iy", "dft_ix")}
TOL_REL = 2e-4          # relative to the field's max, float32 DFT with a 128-term loop (starting point, inferred)


def stage(name, inputs, params=None):
    outs, r = bc.run_pass(SOLVER[name], inputs, dim=(NS, NS), params=params or {}, timeout_ms=30000)
    if r["status"] != "ok" or outs is None or (hasattr(outs, "__len__") and len(outs) and outs[0] is None):
        raise AssertionError(f"bench job failed for {name}: {r['status']} {r['errors']} ({r['job_dir']})")
    return np.asarray(outs[0] if isinstance(outs, (list, tuple)) else outs, np.float32)


def rel(a, b):
    a = np.asarray(a, np.float64)
    if not np.isfinite(a).all():
        return float("inf")
    b = np.asarray(b, np.float64)
    return float(np.abs(a - b).max() / max(float(np.abs(b).max()), 1e-12))


def state0(seed=0):
    rng = np.random.default_rng(seed)
    q = rng.normal(0.0, 0.5, (NS, NS, 2)).astype(np.float32)
    return nm.pack(q[..., 0], q[..., 1]).astype(np.float32)


def test_dft_stages_match_numpy():
    """The generated 128 DFT codeboxes: fx then fy against the 2-D forward DFT, iy then ix against the inverse (real parts)."""
    s = state0(1)
    fx = stage("dft_fx", [s])
    fy = stage("dft_fy", [fx])
    check("fx, fy vs fft2", rel(fy, nm.stage_fwd(s)), TOL_REL)
    sp = nm.stage_fwd(s).astype(np.float32)
    iy = stage("dft_iy", [sp])
    ix = stage("dft_ix", [iy])
    check("iy, ix vs ifft2 (real)", rel(ix, nm.stage_inv_real(sp)), TOL_REL)
    check("ix leaves G and A at 0", float(np.abs(ix[..., [1, 3]]).max()), 0.0)


def test_flow_stage_matches_mirror():
    q = developed_q()
    qh = nm.stage_fwd(q).astype(np.float32)
    for zeta, gam in ((2.0, 0.1), (0.7, 0.5)):
        out = stage("flow", [qh], dict(zeta=zeta, gam=gam, L=Lbox))
        check(f"flow zeta {zeta} gam {gam} vs mirror", rel(out, nm.stage_flow(qh.astype(np.float64), zeta, gam, Lbox)), TOL_REL)
    out = stage("flow", [qh], dict(zeta=2.0, gam=0.1, L=Lbox))
    check("flow: k = 0 bin is 0", float(np.abs(out[0, 0]).max()), 0.0)


def developed_q():
    if "q" not in developed_q.__dict__:
        sim = nm.Nematic(NS)
        q, _ = nm.run_C(sim, nm.seed_noise(NS, 0), 0.05, 100.0, 2.0, 0.0)
        developed_q.q = nm.pack(q[0], q[1]).astype(np.float32)
    return developed_q.q


def test_rhs_stage_matches_mirror_and_resolves_state():
    q = developed_q()
    uh = nm.stage_flow(nm.stage_fwd(q).astype(np.float64), 2.0, 0.1, Lbox)
    u = nm.stage_inv_real(uh).astype(np.float32)
    rng = np.random.default_rng(3)
    noise = np.zeros((NS, NS, 4), np.float32)
    noise[..., 0], noise[..., 1], noise[..., 3] = rng.random((NS, NS)), rng.random((NS, NS)), 1.0
    for zeta, lam, rate in ((2.0, 0.0, 0.2), (1.0, 1.0, 0.1), (4.0, -1.0, 0.2)):
        dt = nm.dt_frame(rate, zeta, lam)
        out = stage("rhs", [u, q, noise], dict(zeta=zeta, lam=lam, rate=rate, L=Lbox, reseed=0.0))
        check(f"rhs zeta {zeta} lam {lam} rate {rate} (dt {dt:.3f}) vs mirror",
              rel(out[..., [0, 2]], nm.stage_rhs(u.astype(np.float64), q.astype(np.float64), dt, lam, Lbox)[..., [0, 2]]), TOL_REL)
    # reseed = 1: the state is the noise, uniform of std 0.1
    qn = nm.pack((noise[..., 0] * 2 - 1) * 0.17320508, (noise[..., 1] * 2 - 1) * 0.17320508).astype(np.float32)
    out = stage("rhs", [u, q, noise], dict(zeta=2.0, lam=0.0, rate=0.2, L=Lbox, reseed=1.0))
    check("rhs reseed=1 vs mirror on the noise state", rel(out[..., [0, 2]], nm.stage_rhs(u.astype(np.float64), qn.astype(np.float64), 0.2, 0.0, Lbox)[..., [0, 2]]), TOL_REL)
    # zero self-heal: exact-zero texels take the noise
    qz = q.copy()
    qz[10:20, 10:20, 0] = 0
    qz[10:20, 10:20, 2] = 0
    qres = np.where((np.abs(qz[..., 0]) + np.abs(qz[..., 2]) == 0)[..., None], qn, qz)
    out = stage("rhs", [u, qz, noise], dict(zeta=2.0, lam=0.0, rate=0.2, L=Lbox, reseed=0.0))
    check("rhs zero self-heal vs mirror", rel(out[..., [0, 2]], nm.stage_rhs(u.astype(np.float64), qres.astype(np.float64), 0.2, 0.0, Lbox)[..., [0, 2]]), TOL_REL)


def test_upd_nl_pass_seed_stages():
    s = state0(2)
    sp = nm.stage_fwd(s).astype(np.float32)
    for zeta, lam, rate in ((2.0, 0.0, 0.2), (4.0, 1.0, 0.2)):
        dt = nm.dt_frame(rate, zeta, lam)
        out = stage("upd", [sp], dict(zeta=zeta, lam=lam, rate=rate, L=Lbox))
        check(f"upd zeta {zeta} lam {lam} vs mirror", rel(out, nm.stage_upd(sp.astype(np.float64), dt, Lbox)), 1e-6)
    t = state0(3) * 8.0
    out = stage("nl", [t])
    check("nl clamps +/-1.5", rel(out, nm.stage_nl(t.astype(np.float64))), 1e-6)
    noise = np.zeros((NS, NS, 4), np.float32)
    rng = np.random.default_rng(4)
    noise[..., 0], noise[..., 1] = rng.random((NS, NS)), rng.random((NS, NS))
    st = state0(5)
    st[5:9, 5:9, 0] = 0
    st[5:9, 5:9, 2] = 0
    out = stage("pass", [BLANK[:NS, :NS], st, noise], dict(reseed=0.0))
    heal = (np.abs(st[..., 0]) + np.abs(st[..., 2]) == 0)
    n1, n2 = (noise[..., 0] * 2 - 1) * 0.17320508, (noise[..., 1] * 2 - 1) * 0.17320508
    check("pass keeps the held state and heals zeros", max(worst(out[..., 0], np.where(heal, n1, st[..., 0])), worst(out[..., 2], np.where(heal, n2, st[..., 2]))), 1e-6)
    out = stage("pass", [BLANK[:NS, :NS], st, noise], dict(reseed=1.0))
    check("pass reseed=1 is the noise", max(worst(out[..., 0], n1), worst(out[..., 2], n2)), 1e-6)
    sd = stage("seed", [BLANK[:NS, :NS]], dict(salt=0.0))
    for c, nmn in ((0, "A"), (1, "B")):
        check(f"seed {nmn}: mean 0.5", abs(float(sd[..., c].mean()) - 0.5), 0.02)
        check(f"seed {nmn}: std of a uniform", abs(float(sd[..., c].std()) - 0.2887), 0.02)
    check("seed A and B uncorrelated", abs(float(np.corrcoef(sd[..., 0].ravel(), sd[..., 1].ravel())[0, 1])), 0.05)
    s2 = stage("seed", [BLANK[:NS, :NS]], dict(salt=1.0))
    check("salt changes the pattern", float(worst(sd[..., 0], s2[..., 0]) < 0.1), 0.0)


def test_chain_frames_match_mirror():
    """Host-sequenced frames through every stage, 12 frames at zeta 2 from a developed state, against step_chain in float32:
    the whole chain, the fixed 1-frame latency excluded (stages are run in order within one frame)."""
    q = developed_q()
    gs = q.copy()
    ms = q.copy()
    noise = np.zeros((NS, NS, 4), np.float32)
    P = dict(zeta=2.0, lam=0.0, rate=0.2, L=Lbox)
    for _ in range(12):
        fy = stage("dft_fy", [stage("dft_fx", [gs])])
        uh = stage("flow", [fy], dict(zeta=2.0, gam=0.1, L=Lbox))
        u = stage("dft_ix", [stage("dft_iy", [uh])])
        r = stage("rhs", [u, gs, noise], {**P, "reseed": 0.0})
        rh = stage("dft_fy", [stage("dft_fx", [r])])
        up = stage("upd", [rh], P)
        gs = stage("nl", [stage("dft_ix", [stage("dft_iy", [up])])])
        ms = nm.step_chain(ms.astype(np.float64), 0.2, 2.0, 0.0, 0.1, Lbox).astype(np.float32)
    check("12 chain frames, GPU vs mirror (relative to |q|max)", rel(gs[..., [0, 2]], ms[..., [0, 2]]), 5e-3)
    check("GPU state finite", 0 if np.isfinite(gs).all() else 1, 0)


if __name__ == "__main__":
    import sys
    sys.exit(run(globals()))
