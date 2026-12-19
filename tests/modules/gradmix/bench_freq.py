"""
bench_freq.py -- tier-2: f_rivalry's Frequency mode (spec .specify/stable/f_rivalry/spec_freq.md, D1, D2; tasks_freq.md T004, T005).
The shipped codeboxes src/f_rivalry/codebox_fq_*.gen (and the freq_mode Param of codebox_step.gen / codebox_seed.gen, and the
Seamless transform stages codebox_gm_dft_*.gen, used as separate instances) on the GPU, diffed against freq_mirror.py.
WRITTEN 2026-12-18 (Claude, offline); NOT RUN. The first run (Matt's go, one named test, -q) calibrates every tolerance; each is a
PROPOSAL from the mechanism named beside it, to be replaced with the measured value and recorded in tasks_freq.md.

Chain, as the shipped patcher will wire it (a Python loop feeds each job's output to the next, bench-test-authoring 1):
    pica(A,B) -> fx -> fy ---+
    picb(A,B) -> fx -> fy ---+-> bin (+ weight from wth -> wtv of the state) -> iy -> ix        (result: R, G, B in the real channels)
Conventions held: every Param pinned in every job (2); the bang stand-in is 4x4 where nothing reads dim (8); pictures 512 x 512 so
the 8 x 8 taps are exact (each source pixel is read four times, the average is the box average).

  TOL_ARITH single reads and float32 sums: 1e-6
  TOL_BIN   the per-bin stage: sqrt, divisions by (|F| + 1e-6) on spectra of size up to ~100: 1e-4 (proposed)
  TOL_DFT   the chain on smooth data: 2e-4 (proposed; Seamless measured 3.8e-6 after a divide that is absent here)

Not covered: the final `seam` stage with Frequency's input (Seamless's bench covers the stage; the Frequency correction grid is
the chain's result minus the 50/50 mix at 128 across, formed in T006 wiring); the built-in gratings in pica/picb (patched pictures
only here; compile only). Needs Max with tests/bench/bench.maxpat open.
Run:  tests/bench.sh -q tests/modules/gradmix/bench_freq.py          (Matt's go first; Max foreground)
"""
GROUP = "regression"
ORDER = 202

import sys

import numpy as np

import benchclient as bc
from harness import check, note, run
from paths import REPO

import freq_mirror as fm
import gradmix_mirror as gm
from rivalry_mirror import DEFAULT, new_state, step_stage

F = np.float32
SRC = REPO / "src" / "f_rivalry"
NAMES = ("fq_pica", "fq_picb", "fq_wth", "fq_wtv", "fq_bin", "gm_dft_fx", "gm_dft_fy", "gm_dft_iy", "gm_dft_ix", "step", "seed")
CODE = {n: (SRC / f"codebox_{n}.gen").read_text() for n in NAMES}

G = 256
S = 512
BANG = np.zeros((4, 4, 4), F)
TOL_ARITH = 1e-6
TOL_BIN = 1e-4
TOL_DFT = 2e-4

PIC = dict(src_a=1, src_b=1, phase=0.0, grat_freq=12.0, width=256, height=256)
STEP = dict(p_rivalry=DEFAULT["rivalry"], p_adapt=DEFAULT["adapt"], p_coupling=DEFAULT["coupling"], p_noise=DEFAULT["noise"],
            p_balance=0.0, cells=256, stage_k=0, n_steps=1, tick_base=0, reset_num=1, src_a=0, src_b=0, width=256, height=256,
            freq_mode=1)
SEED = dict(cells=256, reset_num=1, width=256, height=256, freq_mode=1)


def rgba(rgb):
    t = np.ones(rgb.shape[:2] + (4,), F)
    t[..., :3] = rgb
    return t


def stage(name, inputs, params, dim=(G, G), all_outputs=False):
    out, r = bc.run_pass(CODE[name], inputs, dim=dim, params=params, timeout_ms=60000, all_outputs=all_outputs)
    for e in r["errors"]:
        print(f"      error text: {e}")
    check(f"{name} status ok", 0 if r["status"] == "ok" else 1, 0)
    return out


def pictures(seed=1):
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


def pack_rg_ba(c0, c1):
    """Two complex64 fields -> an RGBA float texture: c0 in (R,G), c1 in (B,A)."""
    return np.stack([c0.real, c0.imag, c1.real, c1.imag], -1).astype(F)


def forward(inp):
    return stage("gm_dft_fy", [stage("gm_dft_fx", [inp], {})], {})


def test_pic_stages():
    """pica / picb: the reduced, mirrored, packed pictures against fpic_rgb."""
    A, B = pictures(1), pictures(2)
    pa = stage("fq_pica", [BANG, rgba(A), rgba(B)], PIC)
    pb = stage("fq_picb", [BANG, rgba(A), rgba(B)], PIC)
    want = fm.fpic_rgb(A, B)                                   # (256, 256, 3) complex: A_c + i B_c
    check("pica: (A_R, B_R, A_G, B_G) vs the mirror", float(np.abs(pa - pack_rg_ba(want[..., 0], want[..., 1])).max()), TOL_ARITH)
    check("picb: (A_B, B_B) vs the mirror", float(np.abs(pb[..., :2] - pack_rg_ba(want[..., 2], want[..., 2])[..., :2]).max()), TOL_ARITH)
    check("picb: zero in B, A", float(np.abs(pb[..., 2:]).max()), 0.0)
    # built-in gratings: compile, finite, mirror symmetric about the 128 line
    g = stage("fq_pica", [BANG, rgba(A), rgba(B)], {**PIC, "src_a": 0, "src_b": 0})
    check("pica built-in gratings finite", 0 if np.isfinite(g).all() else 1, 0)
    check("pica is mirrored (left half equals the flipped right half)", float(np.abs(g[:, :128] - g[:, :127:-1]).max()), 1e-6)


def test_weight_stages():
    for seed in (3, 4):
        st = np.random.default_rng(seed).random((G, G, 4)).astype(F)
        st[..., :2] *= F(0.4)
        h = stage("fq_wth", [BANG, st], {})
        w = stage("fq_wtv", [h], {})[..., 0]
        check(f"wth then wtv seed {seed}: GPU vs freq_mirror.fwt", float(np.abs(w - fm.fwt(st)).max()), 1e-5)
        n = 256
        idx = (n - np.arange(n)) % n
        check(f"weight symmetric about DC, seed {seed}", float(np.abs(w - w[np.ix_(idx, idx)]).max()), 1e-6)


def test_bin_stage():
    """bin, fed the exact spectra of the mirrored pictures (numpy) and a weight: GPU vs freq_mirror.fbin per channel."""
    A, B = pictures(5), pictures(6)
    u = np.fft.fft2(fm.fpic_rgb(A, B), axes=(0, 1))
    st = np.random.default_rng(7).random((G, G, 4)).astype(F)
    st[..., :2] *= F(0.4)
    w = fm.fwt(st)
    in2 = pack_rg_ba(u[..., 0], u[..., 1])
    in3 = pack_rg_ba(u[..., 2], u[..., 2] * 0)
    got = stage("fq_bin", [in2, in3, np.stack([w, w * 0, w * 0, w * 0], -1)], {})
    x = np.stack([fm.fbin(u[..., k], w) for k in range(3)], -1)
    want = pack_rg_ba(x[..., 0] + 1j * x[..., 1], x[..., 2])
    scale = float(np.abs(want).max())
    note("bin: largest output value", round(scale, 2))
    check("bin: GPU vs the mirror, relative to the largest output", float(np.abs(got - want).max() / scale), TOL_BIN)


def test_chain():
    """The whole chain, tested by segments, because the crossed phase is ill-conditioned by design: it normalizes a sum of two
    unit phases, so float32 noise in a spectrum bin is amplified wherever one picture's bin is below the noise (the mirror-padded
    grid has exact zeros on the Nyquist lines) or the two phases nearly cancel. The first run (2026-12-18, Matt's go) measured
    0.245 max difference for the whole chain against numpy; an offline probe (noise of 1e-7, 1e-6 of the largest bin added to the
    numpy spectra) reproduced it: rms 4% and 14% of the result's spread. So: forward spectra against numpy (relative to the
    largest bin, as the Seamless bench), the inverse against numpy's ifft2 of the GPU's own bin output (well conditioned), and the
    whole chain only as a statistical bound on the rms difference."""
    A, B = pictures(8), pictures(9)
    st = np.random.default_rng(10).random((G, G, 4)).astype(F)
    st[..., :2] *= F(0.4)
    w = stage("fq_wtv", [stage("fq_wth", [BANG, st], {})], {})[..., 0]
    sa = forward(stage("fq_pica", [BANG, rgba(A), rgba(B)], PIC))
    sb = forward(stage("fq_picb", [BANG, rgba(A), rgba(B)], PIC))
    u = np.fft.fft2(fm.fpic_rgb(A, B), axes=(0, 1))
    for label, got, ref in (("pica fields (R, G)", sa, (u[..., 0], u[..., 1])), ("picb field (B)", sb[..., :2], (u[..., 2], None))):
        c0 = got[..., 0] + 1j * got[..., 1]
        check(f"forward spectrum {label}: GPU vs numpy, relative to the largest bin", float(np.abs(c0 - ref[0]).max() / np.abs(ref[0]).max()), 1e-5)
        if ref[1] is not None:
            c1 = got[..., 2] + 1j * got[..., 3]
            check(f"forward spectrum {label}, second field", float(np.abs(c1 - ref[1]).max() / np.abs(ref[1]).max()), 1e-5)
    b = stage("fq_bin", [sa, sb, np.stack([w, w * 0, w * 0, w * 0], -1)], {})
    t = stage("gm_dft_ix", [stage("gm_dft_iy", [b], {})], {})
    f0 = b[..., 0] + 1j * b[..., 1]
    f1 = b[..., 2] + 1j * b[..., 3]
    i0, i1 = np.fft.ifft2(f0), np.fft.ifft2(f1)
    inv = np.stack([i0.real, i0.imag, i1.real, i1.imag], -1)
    check("inverse chain on the GPU's own bin output: GPU vs numpy ifft2", float(np.abs(t - inv).max()), 1e-3)
    got = t[..., :3]
    want = fm.rgb_result(A, B, st)
    rms = float(np.sqrt(((got - want) ** 2).mean()) / want.std())
    note("whole chain, rms difference against the float64-spectrum mirror, relative to the result's spread", round(rms, 4))
    # Bound 0.6: the first revised run (2026-12-18, Matt's go) measured 0.3585, and a numpy probe (noise of 1e-7 or 1e-6 of the largest bin
    # added to the spectra of THESE pictures, which are bandlimited with exact-zero bins) gives 0.375 and 0.384: the amplification
    # saturates near 0.38 for them. The bound catches a gross error (a wrong chain gives about 1 or more), not a small one; the
    # segment checks above are the precise ones. (The first bound, 0.3, was a guess from a probe on noisier pictures.)
    check("whole chain: rms difference below 0.6 of the spread (noise amplification, see the docstring)", max(0.0, rms - 0.6), 0.0)
    note("result range (min, max)", (round(float(got.min()), 3), round(float(got.max()), 3)))
    check("channel A of the inverse is ~0 (B field real)", float(np.abs(t[..., 3]).max()), 1e-3)


def test_step_freq_mode():
    """The step and seed with freq_mode = 1 against the rivalry mirror at 256 x 256 equal drive; and the pixel path unchanged."""
    st = new_state(256, 256, 1)
    # seed: a state whose tag is behind -> reseed at 256 x 256 even when cells says 64
    for cells in (256, 64):
        p = {**STEP, "cells": cells, "tick_base": 11, "n_steps": 2}
        got = stage("step", [BANG, st, rgba(pictures(1)), rgba(pictures(2))], {**p, "src_a": 1, "src_b": 1}, dim=(256, 256))
        want = step_stage(st, 0, 2, 11)                      # stage_k 0: one step per pass
        check(f"step freq_mode=1, cells {cells}, patched pictures: equal drive, 256 x 256, GPU vs mirror",
              float(np.abs(got - want).max()), 1e-5)
    p0 = {**STEP, "freq_mode": 0, "tick_base": 11, "n_steps": 1}
    got0 = stage("step", [BANG, st, rgba(pictures(1)), rgba(pictures(2))], {**p0, "src_a": 0, "src_b": 0}, dim=(256, 256))
    check("step freq_mode=0 unchanged (still the pixel step)", float(np.abs(got0 - step_stage(st, 0, 1, 11)).max()), 1e-5)
    d0 = {**SEED, "freq_mode": 1, "cells": 64}
    tag = np.zeros((4, 4, 4), F)
    s = stage("seed", [BANG, st, tag], d0, dim=(256, 256))
    check("seed freq_mode=1 cells 64: finite and a 256 x 256 grid", 0 if (np.isfinite(s).all() and s.shape[:2] == (256, 256)) else 1, 0)


def test_cost():
    """T005: each stage at the target size, upper bound unless GPU bound. The extra is read against the 5 ms line (D5)."""
    big = np.zeros((1080, 1920, 4), F)
    grid = np.zeros((G, G, 4), F)
    jobs = [
        ("pica (1080p pictures)", "fq_pica", [BANG, big, big], PIC),
        ("picb (1080p pictures)", "fq_picb", [BANG, big, big], PIC),
        ("wth", "fq_wth", [BANG, grid], {}),
        ("wtv", "fq_wtv", [grid], {}),
        ("fx", "gm_dft_fx", [grid], {}),
        ("fy", "gm_dft_fy", [grid], {}),
        ("bin", "fq_bin", [grid, grid, grid], {}),
        ("iy", "gm_dft_iy", [grid], {}),
        ("ix", "gm_dft_ix", [grid], {}),
        ("step (freq_mode 1)", "step", [BANG, grid, BANG, BANG], STEP),
    ]
    total = 0.0
    for label, name, inputs, params in jobs:
        dim = (G, G)
        r = bc.measure(CODE[name], inputs, dim=dim, chain=8, params=params)
        check(f"{label}: status ok", 0 if r["status"] == "ok" else 1, 0)
        key = "ms_per_pass" if r["gpu_bound"] else "ms_per_pass_upper_bound"
        note(f"{label} {key}", r[key])
        mult = 2 if label in ("fx", "fy") else (4 if label == "step (freq_mode 1)" else 1)
        total += r[key] * mult
    note("Frequency extra: fx, fy counted twice (two forward chains), step x 4 (one frame at the top rate), sum (ms)", round(total, 3))


if __name__ == "__main__":
    bc.require_bench()
    sys.exit(run(globals()))
