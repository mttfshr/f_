"""
bench_gradmix.py -- tier-2: f_rivalry's Seamless mode (spec .specify/stable/f_gradmix/, D4; tasks T004, T005). The shipped codeboxes
src/f_rivalry/codebox_gm_*.gen on the GPU, diffed against the stage mirrors in gradmix_mirror.py and rivalry_mirror.py.
WRITTEN 2026-12-18 (Claude, offline); NOT RUN. The first run (Matt's go, one named test, -q) calibrates every tolerance below;
each is a PROPOSAL from the mechanism named beside it, to be replaced with the measured value and recorded in tasks.md.

The Seamless stages are separate codeboxes, so the chain is a Python loop feeding each job's output to the next, as the shipped
patcher wires them (bench-test-authoring 1):

    gmw (state) -> gmr (cold)       gmd (A, B) -> gmr -> gfx -> gfy -> gsv -> giy -> gix -> seam (with the view's picture and dominance)

Conventions held: every Param is pinned in every job from one base dict per stage plus the case's deltas (2); the stand-in for
the `r draw` bang inlet is 4x4 where nothing reads dim (8); pictures are 512 x 512 so the 8 x 8 box taps are exact (factor 2).
Not covered here: the shipped primary `seam` is @type char (8-bit); the bench runs float32, so the quantization is not measured.
Edge Mirror is not written. The view's own arithmetic is bench_rivalry's.

  TOL_SIN   a stage that calls sin(): 2e-4 (as bench_rivalry's view; gmd not yet measured, its first check hit a test bug)
  TOL_ARITH single reads and float32 sums: 1e-6 (first run 2026-12-18 measured 2.4e-7 at most)
  TOL_DFT   the transform chain on smooth data: 2e-5 (first run measured 3.8e-6)
  TOL_WHITE the transform chain on a WHITE-NOISE right-hand side: 1e-3 (first run measured 4.4e-4 against numpy float32's 8.5e-7;
            INFERRED cause: the solve divides by the Laplacian symbol, as small as 6e-4 at the lowest bins, so the direct-sum DFT's
            float32 error in those bins is amplified about 1600 times; a smooth right-hand side has little energy there)

Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/gradmix/bench_gradmix.py          (Matt's go first; Max foreground)
"""
GROUP = "regression"
ORDER = 201

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

import gradmix_mirror as gm
from gradmix_mirror import F32 as F
from rivalry_mirror import view as rv_view

SRC = REPO / "src" / "f_rivalry"
NAMES = ("gm_w", "gm_mind", "gm_rhs", "gm_dft_fx", "gm_dft_fy", "gm_solve", "gm_dft_iy", "gm_dft_ix", "gm_seam")
CODE = {n: (SRC / f"codebox_{n}.gen").read_text() for n in NAMES}

G = 256                  # the solve grid (a literal in every stage)
S = 512                  # picture size in the tests: factor 2 onto the grid, the box taps are exact
BANG = np.zeros((4, 4, 4), F)
TOL_SIN = 1e-5          # gmd measured 1.7e-6 at most on 2026-12-18 (rerun); bench_rivalry's view needs 2e-4, gmd averages 64 taps
TOL_WHITE = 1e-3
TOL_ARITH = 1e-6        # measured first run 2026-12-18: gmw 2.4e-7, gmr 2.4e-7, seam 6e-8
TOL_DFT = 2e-5          # the whole chain on a smooth right-hand side measured 3.8e-6

PINNED = {
    "gm_w": dict(cells=256, p_soft=0.3, width=256, height=256),
    "gm_mind": dict(src_a=1, src_b=1, phase=0.0, grat_freq=12.0, width=256, height=256),
    "gm_seam": dict(seam_on=1, seam_color=0, mix_pct=100.0, bypass_gate=0),
}


def rgba(rgb):
    t = np.ones(rgb.shape[:2] + (4,), F)
    t[..., :3] = rgb
    return t


def stage(name, inputs, params, dim, all_outputs=False):
    out, r = bc.run_pass(CODE[name], inputs, dim=dim, params=params, timeout_ms=60000, all_outputs=all_outputs)
    for e in r["errors"]:
        print(f"      error text: {e}")
    check(f"{name} status ok", 0 if r["status"] == "ok" else 1, 0)
    return out


def pictures(seed=1):
    """Structured float pictures (S, S, 3): smooth modes plus bars and a checker, so the box taps have something to average."""
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:S, 0:S] / S
    out = np.zeros((S, S, 3), np.float64)
    for ch in range(3):
        for _ in range(5):
            kx, ky = rng.integers(0, 9, 2)
            out[..., ch] += rng.normal() * np.cos(2 * np.pi * (kx * x + ky * y) + rng.uniform(0, 6.28))
        out[..., ch] = (out[..., ch] - out[..., ch].min()) / max(np.ptp(out[..., ch]), 1e-9)
    bars = (((np.arange(S)[None, :] // 8) + (np.arange(S)[:, None] // 8)) % 2)[..., None]
    return np.clip(0.7 * out + 0.3 * bars, 0, 1).astype(F)


def state(seed, n=G, rows=G):
    rng = np.random.default_rng(seed)
    st = rng.random((rows, n, 4)).astype(F)
    st[..., :2] *= F(0.4)               # dominance within the soft range, so the weight is not saturated
    return st


def grating_difference(width, height, phase, freq, src_a, src_b, A=None, B=None):
    """codebox_gm_mind's box-averaged A - B with the built-in gratings, taps as the codebox, float64 then float32."""
    q = np.arange(64)
    sub = lambda k: (k + 0.5) / 8
    iy, ix = np.mgrid[0:G, 0:G]                     # mgrid gives (row, column): the first is y
    d = np.zeros((G, G, 3))
    for qq in q:
        ux = (ix + sub(qq % 8)) / G
        uy = (iy + sub(qq // 8)) / G
        ap = ux * (width / height)
        ga = 0.5 + 0.5 * np.sin(2 * np.pi * (freq * (ap + uy) * 0.70710678 + phase))
        gb = 0.5 + 0.5 * np.sin(2 * np.pi * (freq * (ap - uy) * 0.70710678 - phase))
        a = np.stack([ga, 0.55 * ga, 0.2 * ga], -1)
        b = np.stack([0.15 * gb, 0.55 * gb, gb], -1)
        if src_a:
            px = np.floor(ux * S).astype(int); py = np.floor(uy * S).astype(int)
            a = A[py, px]
        if src_b:
            px = np.floor(ux * S).astype(int); py = np.floor(uy * S).astype(int)
            b = B[py, px]
        d += a - b
    return (d / 64).astype(F)


def test_chain_compiles_and_runs():
    """Every Seamless stage compiles and the chain returns a finite grid and a finite frame."""
    A, B = pictures(1), pictures(2)
    st = state(3)
    wgrid = stage("gm_w", [BANG, st], PINNED["gm_w"], (G, G))[..., 0]
    d = stage("gm_mind", [BANG, rgba(A), rgba(B)], PINNED["gm_mind"], (G, G))
    t = stage("gm_rhs", [d, np.stack([wgrid] * 4, -1)], {}, (G, G))
    for n in ("gm_dft_fx", "gm_dft_fy", "gm_solve", "gm_dft_iy", "gm_dft_ix"):
        t = stage(n, [t], {}, (G, G))
    check("correction grid finite", 0 if np.isfinite(t).all() else 1, 0)
    view = np.concatenate([B + (A - B) * 0.5, np.ones((S, S, 1), F)], -1).astype(F)
    o = stage("gm_seam", [view, t, view], PINNED["gm_seam"], (S, S), all_outputs=True)[0]
    check("seam output finite", 0 if np.isfinite(o).all() else 1, 0)
    check("seam output in 0..1", max(0.0, float(o.max()) - 1.0, -float(o.min())), 1e-6)
    check("alpha is 1", float(np.abs(o[..., 3] - 1.0).max()), 0.0)


def test_weight_stage_matches_rivalry_weight():
    """gmw is the view's weight at the grid centers: the rivalry mirror's dominance output at 256 x 256 (same cells, Soft)."""
    for kw in (dict(), dict(cells=64), dict(cells=100), dict(cells=512), dict(p_soft=0.0), dict(p_soft=1.0), dict(cells=16)):
        p = {**PINNED["gm_w"], **kw}
        n, rows = min(max(p["cells"], 1), 256), min(max((min(p["cells"], 256) * 256 + 255) // 256, 1), 256)
        st = state(4, n, rows)
        got = stage("gm_w", [BANG, st], p, (G, G))[..., 0]
        want = rv_view(st, 256, 256, soft=p["p_soft"])[1][..., 0]
        check(f"gmw {kw}: GPU vs the rivalry mirror's weight", float(np.abs(got - want).max()), TOL_ARITH)


def test_difference_stage():
    """gmd: the box-averaged A - B, patched pictures, built-in gratings, and one of each."""
    A, B = pictures(5), pictures(6)
    for sa, sb in ((1, 1), (1, 0), (0, 1), (0, 0)):
        p = {**PINNED["gm_mind"], "src_a": sa, "src_b": sb, "phase": 0.37, "grat_freq": 17.0}
        got = stage("gm_mind", [BANG, rgba(A), rgba(B)], p, (G, G))
        want = grating_difference(256, 256, 0.37, 17.0, sa, sb, A, B)
        ref = np.concatenate([want, gm.luma(want)[..., None]], -1)
        check(f"gmd src_a {sa} src_b {sb}: GPU vs the formula (rgb and luma)", float(np.abs(got - ref).max()), TOL_SIN)
    # patched pictures only: the stage mirror itself
    p = {**PINNED["gm_mind"]}
    got = stage("gm_mind", [BANG, rgba(A), rgba(B)], p, (G, G))
    check("gmd patched: GPU vs gradmix_mirror.stage_mind", float(np.abs(got - gm.stage_mind(A, B, G)).max()), TOL_ARITH)
    wide = {**p, "width": 640, "height": 360, "src_a": 0, "src_b": 0}
    got = stage("gm_mind", [BANG, rgba(A), rgba(B)], wide, (G, G))
    want = grating_difference(640, 360, 0.0, 12.0, 0, 0)
    check("gmd built-in gratings at 640 x 360 (aspect): GPU vs the formula",
          float(np.abs(got[..., :3] - want).max()), TOL_SIN)


def test_rhs_stage():
    rng = np.random.default_rng(7)
    d = rng.normal(0, 0.3, (G, G, 4)).astype(F)
    w = rng.random((G, G)).astype(F)
    got = stage("gm_rhs", [d, np.stack([w, w * 0, w * 0, w * 0], -1)], {}, (G, G))
    check("gmr: GPU vs gradmix_mirror.stage_rhs", float(np.abs(got - gm.stage_rhs(d, w)).max()), TOL_ARITH)


def test_solve_chain():
    """gfx, gfy, gsv, giy, gix against the mirror's packed solve (R + iG, B + iL), and the DC bin."""
    rng = np.random.default_rng(8)
    rhs = rng.normal(0, 0.05, (G, G, 4)).astype(F)
    t = rhs
    mids = {}
    for n in ("gm_dft_fx", "gm_dft_fy", "gm_solve", "gm_dft_iy", "gm_dft_ix"):
        t = stage(n, [t], {}, (G, G))
        mids[n] = t
    want = gm.stage_solve_chain(rhs)
    # the cause of the white-noise error: compare the spectrum (before the divide) with numpy's, relative to its size
    spec = np.fft.fft2(rhs[..., 0].astype(np.complex128) + 1j * rhs[..., 1])
    got_spec = mids["gm_dft_fy"][..., 0] + 1j * mids["gm_dft_fy"][..., 1]
    note("spectrum after fx, fy: max error relative to the largest bin", float(np.abs(got_spec - spec).max() / np.abs(spec).max()))
    check("spectrum after fx, fy: GPU vs numpy, relative to the largest bin",
          float(np.abs(got_spec - spec).max() / np.abs(spec).max()), 1e-5)
    check("transform and solve chain on white noise: GPU vs gradmix_mirror.stage_solve_chain", float(np.abs(t - want).max()), TOL_WHITE)
    check("the solution has mean 0 (DC bin zeroed)", float(np.abs(t.mean((0, 1))).max()), 1e-5)
    # a known solution through the Laplacian: solve(laplacian(c)) = c
    c = (rng.random((G, G)).astype(F) - 0.5)
    c = c - c.mean()
    lap = gm.laplacian(c)
    r4 = np.stack([lap, lap * 0, lap * 0, lap * 0], -1).astype(F)
    tt = r4
    for n in ("gm_dft_fx", "gm_dft_fy", "gm_solve", "gm_dft_iy", "gm_dft_ix"):
        tt = stage(n, [tt], {}, (G, G))
    check("solve(laplacian(c)) returns the zero-mean c on the GPU (white noise c)", float(np.abs(tt[..., 0] - c).max()), 5e-5)    # measured 6.6e-6; the white-noise rhs below is the badly conditioned case


def test_seam_stage():
    """gms: view picture + wrapped bilinear correction, Color, Mix, Seamless off, bypass, the dominance pass-through."""
    rng = np.random.default_rng(9)
    pic = rgba(pictures(10))
    dom = rgba(np.repeat(rng.random((S, S, 1)).astype(F), 3, -1))
    cgrid = rng.normal(0, 0.1, (G, G, 4)).astype(F)
    for kw in (dict(), dict(seam_color=1), dict(mix_pct=40.0), dict(mix_pct=0.0), dict(seam_on=0), dict(bypass_gate=1)):
        p = {**PINNED["gm_seam"], **kw}
        o1, o2 = stage("gm_seam", [pic, cgrid, dom], p, (S, S), all_outputs=True)[:2]
        want = gm.stage_seam(pic, cgrid, "luma" if p["seam_color"] else "channel", p["mix_pct"], bool(p["seam_on"]),
                             bool(p["bypass_gate"]))
        check(f"seam {kw}: out1 GPU vs gradmix_mirror.stage_seam", float(np.abs(o1 - want).max()), TOL_ARITH)
        wd = np.zeros_like(dom) if p["bypass_gate"] else dom
        wd = wd.copy()
        wd[..., 3] = 1
        check(f"seam {kw}: out2 is the dominance map (black when bypassed)", float(np.abs(o2 - wd).max()), 1e-6)


def test_full_chain_against_the_module_mirror():
    """The whole Seamless route against gradmix(...): picture = the plain mix with the weight the stages used."""
    A, B = pictures(11), pictures(12)
    st = state(13)
    wgrid = stage("gm_w", [BANG, st], PINNED["gm_w"], (G, G))[..., 0]
    w_full = np.kron(wgrid, np.ones((2, 2), F)).astype(F)             # a full-size weight: any map; the mirror takes both
    view = rgba((B + (A - B) * w_full[..., None]).astype(F))
    d = stage("gm_mind", [BANG, rgba(A), rgba(B)], PINNED["gm_mind"], (G, G))
    t = stage("gm_rhs", [d, np.stack([wgrid] * 4, -1)], {}, (G, G))
    for n in ("gm_dft_fx", "gm_dft_fy", "gm_solve", "gm_dft_iy", "gm_dft_ix"):
        t = stage(n, [t], {}, (G, G))
    for color in (0, 1):
        o = stage("gm_seam", [view, t, view], {**PINNED["gm_seam"], "seam_color": color}, (S, S), all_outputs=True)[0]
        want = gm.gradmix(A, B, w_full, color="luma" if color else "channel", n=G, wgrid=wgrid)
        check(f"whole chain, color {color}: GPU vs gradmix(wgrid)", float(np.abs(o - want).max()), TOL_DFT)


def test_cost():
    """T005: each stage at the target size, an upper bound unless GPU bound (constitution: 5 ms over is a P-cost-over row).
    The grid stages run at 256 x 256; the stages that read pictures read them at 1920 x 1080; the seam runs at 1080p."""
    big = np.zeros((1080, 1920, 4), F)
    grid = np.zeros((G, G, 4), F)
    jobs = [
        ("gmw", "gm_w", [BANG, grid], PINNED["gm_w"], (G, G)),
        ("gmd (1080p pictures)", "gm_mind", [BANG, big, big], PINNED["gm_mind"], (G, G)),
        ("gmr", "gm_rhs", [grid, grid], {}, (G, G)),
        ("gfx", "gm_dft_fx", [grid], {}, (G, G)),
        ("gfy", "gm_dft_fy", [grid], {}, (G, G)),
        ("gsv", "gm_solve", [grid], {}, (G, G)),
        ("giy", "gm_dft_iy", [grid], {}, (G, G)),
        ("gix", "gm_dft_ix", [grid], {}, (G, G)),
        ("seam (1080p)", "gm_seam", [big, grid, big], PINNED["gm_seam"], (1920, 1080)),
    ]
    total = 0.0
    for label, name, inputs, params, dim in jobs:
        r = bc.measure(CODE[name], inputs, dim=dim, chain=8, params=params)
        check(f"{label}: status ok", 0 if r["status"] == "ok" else 1, 0)
        key = "ms_per_pass" if r["gpu_bound"] else "ms_per_pass_upper_bound"
        note(f"{label} {dim[0]}x{dim[1]} {key}", r[key])
        total += r[key]
    note("Seamless extra, sum of the stages above (ms, upper bound where not GPU bound)", round(total, 3))


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
