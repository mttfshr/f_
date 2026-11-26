# Implementation Plan: f_crossover

**Date**: 2026-11-25
**Spec**: .specify/stable/f_crossover/spec.md

Written offline by Claude from the spec only. **Since 2026-11-25 the open gates have recommendations in `tasks.md` ("Decisions"), CONFIRMED by Matt on 2026-11-25; where the wording below says "proposed" and that table differs, the table wins.** Originally: **open gates stay open**: G3b, G9 to G19 are Matt's or Phase 0's to decide; this plan says "proposed" where it leans on a spec proposal. Nothing was run in Max. The Vsynth facts below (`vs_2xblur` and friends) are the spec's offline reads of installed patcher JSON, not re-read here.

---

## Summary

A processor that splits an image by spatial frequency with a blur ladder: `low = blur(in, s_low)`, `mid = blur(in, s_high) - low`, `high = in - blur(in, s_high)`, so high + mid + low telescopes back to the input whatever the blur's shape. Crossovers are dials in cycles per frame width, mapped to Gaussian sigmas in render pixels. A `mode` menu adds a three-gain EQ that recombines the bands onto out0. The method is plain; **the risk is the tap budget for large sigmas**, so Phase 0 is a NumPy spike on the blur kernel and its cost before any codebox is written.

**The central risk (inferred arithmetic, from the spec's G11 mapping `s ≈ 0.187 / f`, `f = cycles / width_px`):** at 1920 px wide, a crossover of 4 cycles per frame is sigma about 90 px, and 2 cycles is about 180 px. A Gaussian needs roughly plus or minus 3 sigma, so about 540 px each side at 2 cycles. One blur pass with a small fixed tap count must spread its taps (the spec's G9 concern: skipped content), and a cascade (G10) shrinks each pass's extra sigma but not the total. Either the dial range is bounded by what the tap budget supports, or the coarse levels are computed some other way (see ADR-2). This is not decided here.

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix` (GenExpr), `@type float32` on every stage that reaches out1 to out3 (NF-003), `@adapt 0` with the module's `render_dim` driving size, as `f_tf_aniso_blur` (FR-012).
- **Gen limits** (`skills/jit-gen-codebox/SKILL.md`, cited in the spec and `f_engrave/plan.md`; not re-run): statements about 250 per function and 450 per program; a `Param`-bounded loop compiles and runs and its iteration count is not charged against the budget; reads per stage are limited by cost, not compile (benches 2026-09-22, 2026-10-06). `sample()` reads nearest at data-dependent coordinates and its interpolation weights are 8-bit (spec G13/`sampling.md` per the spec's cited rules); boundary handling is `boundmode`, with clamp verified and mirror unverified (`G-edge-wrap`, `tests/records/bench_boundmode_probes.py` B1).
- **Tooling**: NumPy mirror in `tests/modules/crossover/`; `tests/run.sh -q tests/modules/crossover`.
- **No frame delay**: a forward chain of pix stages, no feedback (FR-010); `docs/max-reference/intraframe_multipass_architecture.md` is the reference.
- **References in the repo**: `f_tf_aniso_blur` (49 fixed taps along an axis; `@adapt 0` with `render_dim`; read in T006), `f_vf_glow` and `f_vf_prism` (multi-outlet float32 consumers).

---

## Constitution Check

`.specify/constitution.md` was not re-read; the spec cites "Verification Tiers" (tiers 1 and 2).

✅ Numbers before eyes: the mirror and a tap-budget spike precede any codebox (mechanical: mirror test).
✅ Float32 on every path to out1 to out3 (NF-003) (mechanical: the bench reads back a negative band value).
✅ Bypass via the codebox `bypass_gate` Param, source on every outlet (G14) (mechanical: contract bench).
⚠️ **Tap budget at large radii** (above): handled by a Phase 0 spike and a decision gate, not by lowering the accuracy requirement of FR-004.
⚠️ **Mirror boundary** has no record (`G-edge-wrap`): if native mirror fails, the codebox reflects coordinates itself (spec edge cases); a probe task comes first.
⚠️ Band outlets are signed; downstream `char` modules clip them (G13): documented in doc and helpfile (NF-004).

---

## Project Structure

```
tests/modules/crossover/spike/
  kernel_spike.py              # tap budget: error of candidate blur schemes vs an exact Gaussian, per sigma
  spike_report.md              # numbers, feasibility of each scheme, and the decision input for ADR-2
src/f_crossover/
  definition.py                # stages, render_dim, Params, bypass_gate, 4 outlets
  codebox_blur_h.gen  codebox_blur_v.gen     # separable pass, mirror edge, step rule from ADR-2
  codebox_split.gen            # high, mid, low bands (signed) from the two blur levels
  codebox_eq.gen               # out0: split sum or EQ recombine, clamped 0..1
tests/modules/crossover/
  crossover_mirror.py          # float32 mirror: ladder, bands, EQ, mirror boundary
  test_crossover.py            # sum identity, gratings, EQ cases, edge cases
  bench_crossover.py  bench_crossover_module.py
package/patchers/f_crossover.maxpat   docs/f-reference/f_crossover.md   package/help/f_crossover.maxhelp
src/f_modules/menu.py   README.md (Patches row; `demo_crossover` Demos stub)
```

Stage names and the number of blur stages are **proposed**, not decided: two blur levels (high/mid and mid/low) each as a horizontal then a vertical pass is four pix, plus split and EQ stages. How four outlets are built (one multi-output stage or several) is checked in T008 (precedent: `f_vf_prism`, 3 outlets).

---

## Architecture Decisions

### ADR-1: Ladder, differences, telescoping sum (spec G2, FR-002) — decided
Bands are differences of a chain of blurs; the low band is the last blur. high + mid + low equals the input exactly in exact arithmetic, whatever the blur; in float32 it holds to rounding, and the tolerance is recorded at the first mirror run. **Consequence**: the sum test (US1) is shape-independent; the accuracy test (US2) is where the kernel matters.

### ADR-2: Blur scheme and tap budget (spec G9, G10, FR-004) — open; Phase 0 spike decides
**Context**: the spec requires each level to approximate a Gaussian closely enough for US2's gratings and forbids a tap step so wide that content is skipped. **Candidates for the spike (all inferred, none tested)**:
- **A. Cascade of small separable passes (G10)**: each level blurs the previous by `sqrt(s_k² - s_{k-1}²)`; a pass uses a small tap step. Cost grows with the largest sigma; whether an acceptable total pass count exists at 1080p is the spike's question.
- **B. A looped wide kernel in one pass** (`Param`-bounded tap count, step near one pixel): exact but the tap count scales with sigma.
- **C. Multiple repeats of a short kernel** (a few passes of the same stage, sigma growing as the square root of the count): cheap per pass, many passes.
- **D. A reduced-resolution working level for the coarsest blur**: cheap at large radii, but it is a resampling and the spec rules out a Laplacian pyramid (G2); it would need Matt's decision on whether resampling inside one level counts.
**Spike outcome (2026-11-25, analysis only): scheme A2, a doubling Gaussian cascade, qualifies over the full range; see `tests/modules/crossover/spike/spike_report.md`. CONFIRMED by Matt, 2026-11-25 (T007).**
**Decision rule**: the spike reports, per scheme and per sigma from 1 px to the dial maximum at 512² and 1080p, the Gaussian error and the cost estimate. The outcome is one of: a scheme meets FR-004 over the full range; or the dial range is bounded (floor and ceiling at G11); or D is proposed to Matt. **Matt decides** (T016).

### ADR-3: Crossover to sigma mapping (spec G11) — proposed
`s = sqrt(ln 2 / 2) / (pi * f)` px with `f = cycles / width_px`, half-amplitude (-6 dB) definition, derived by Claude, not checked in Max. The module orders the two dials if they cross; equal dials give an empty mid band. Dial range, default and clamps are open (Nyquist ceiling, one-cycle floor).

### ADR-4: Mirror boundary (spec G7 decided; mechanism open)
Mirror at the frame edge in every blur. **Decided by the probe (T017, bench 2026-11-25): reflect the coordinate in the codebox on both axes** with `r = 1 - abs(1 - mod(abs(c), 2))` and read with `boundmode="clamp"`; native `boundmode="mirror"` mirrors on x only and wraps on y, so it is not used. Sigma is in pixels in both axes so the blur is round on non-square renders (FR-008, US4).

### ADR-5: Channels and alpha (spec G12) — proposed
R, G and B filtered separately; alpha 1 on all outlets; alternative luma-only bands. Open.

### ADR-6: Outlets, EQ and encodings (G3b open; G4, G6, G8 decided)
**Decision (proposed order, pending G3b)**: out0 processed (Split: the sum; EQ: `g_low*low + g_mid*mid + g_high*high`, clamped 0..1), out1 high, out2 mid, out3 low, all float32 and signed on the bands, unclamped (G6, G8). If Matt wants four bands (G3b) there are three crossovers and an out4: the ladder gains one level; nothing else in this plan changes.

### ADR-7: Bypass and empty input (spec G14, FR-011)
Source on every outlet, `bypass_gate` Param, never native `@bypass`. Empty in0 follows the library fallback (the `vs_black` behavior, per the spec's US5).

### ADR-8: Dials only in v1 (spec G15, G19, FR-013)
Scalar dials: `crossover_low`, `crossover_high`, `gain_low`, `gain_mid`, `gain_high`, `mode`, `bypass`. No modulation inlets, so a later analysis module or `f_lfo` can drive the dials from outside.

---

## Verification Strategy

| Story | Verify (from spec) | Mechanism | Runs |
|-------|--------------------|-----------|------|
| US1 | test: sum identity on noise, gradient, impulse; bench: GPU vs mirror | `tests/run.sh -q tests/modules/crossover`; bench with Matt's go | each task / checkpoint |
| US2 | test: gratings at, below, above each crossover vs the G11 closed form; same at 512² and 1080p | mirror, then bench | checkpoint |
| US3 | test: EQ cases (all 1 = input, mid 0 = high + low, clamp); bench | mirror, bench | checkpoint |
| US4 | test: uniform frame, edge impulse, wide-aspect impulse; bench at a non-square size | mirror, bench | checkpoint |
| US5 | test: contract bench (bypass on four outlets); bench: no one-frame lag; manual: camera or `f_lfo` pattern, look at out0 and each band | contract bench, Matt looks | checkpoint |

Tolerances are set at the first mirror run and recorded. Bench and contract runs need Matt's go, `-q`.

---

## Dependency Blocks

### Block 1: Kernel spike and mirror (offline)
**Dependencies**: none. **Builds**: `kernel_spike.py`, `spike_report.md`, the decision at T016, then `crossover_mirror.py` and tests for US1, US2, US4. **Why**: the tap budget decides whether the module is buildable over the full dial range. **Verification checkpoint**: report with numbers; sum identity and grating tests pass in the mirror.

### Block 2: Split module end to end (MVP)
**Dependencies**: Block 1. **Builds**: definition, blur stages, split stage, Split mode only, four outlets, bypass, menu entry. **Verification checkpoint**: sum identity and grating bench on the GPU (US1, US2).

### Block 3: Edges and aspect
**Dependencies**: Block 2. **Builds**: mirror boundary in the codebox, round blur at any aspect (US4). **Verification checkpoint**: uniform-frame, edge-impulse and 1920x1080 impulse benches.

### Block 4: EQ
**Dependencies**: Block 2. **Builds**: `mode`, gains, `codebox_eq.gen` (US3). **Verification checkpoint**: EQ mirror cases on the GPU.

### Block 5: Chain behavior and docs
**Dependencies**: Blocks 2 to 4. **Builds**: US5 checks, reference doc, helpfile, README rows, preflight, cost report (G16). **Verification checkpoint**: contract bench; `module-preflight`.

---

## Implementation Phases

- **Phase 0 (Block 1)**: reads, spike, decision gate, mirror.
- **Phase 1 (Block 2)**: US1 and US2, the MVP.
- **Phase 2 (Block 3)**: US4.
- **Phase 3 (Block 4)**: US3.
- **Phase 4 (Block 5)**: US5 and polish.

Blocks 3 and 4 are independent after Block 2 and touch different stages; they can be done in either order.

---

## Complexity Notes

- The blur accuracy requirement is the whole module's difficulty; the spike exists so the answer to "can this be built at all, over what range" is a measured one.
- Four outlets of float32 at 1080p is memory-bandwidth heavy (spec edge cases, no number measured); cost is recorded at G16 and no target is set before the first bench.
- If G3b changes the band count, the ladder, outlet count and this plan's stage list change together; settle it first (T015).
