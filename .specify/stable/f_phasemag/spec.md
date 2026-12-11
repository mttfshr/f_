# Spec: f_phasemag (phase and magnitude swap between two textures)

_Created: 2026-11-25. Revised 2026-12-10 (Claude, offline; Matt's decisions of that date recorded below). Nothing in this spec was built for the module, run in Max, or run today; the mirror and its tests (11/11, 2026-12-09) exist._
_Status: **Phase 1 specified 2026-12-10 and built the same day (T030 to T041: bench 9/9, contract 2/2; not looked at in Max).** Decisions by Matt are in "Resolved with Matt"; everything else is Claude's proposal and says so. Shares the DFT stages with `f_convolve` (built, parked as not stable, gate `P-convolve`) and `f_freqshift` (overview S3, Q6)._
_Origin: `ideas/cross_synthesis.md` section 4a. Overview and shared decisions: `.specify/cross_synthesis/overview.md` (S1 results, S1 addendum, "Decisions and S1b")._

In audio, the magnitude of A with the phase of B is spectral cross-synthesis. On images the known result (Oppenheim and Lim, 1981, external, per the idea note, not re-read) is that a swap reads as the **phase donor**, because phase carries edges and positions. So `|A| * phase(B)` reads as B's layout with A's grain. S1 showed this on one real pair (below).

---

## Clarifications

### Resolved with Matt

- **2026-12-10, on seeing the labeled S1 pictures** (`overview.md` "Decisions and S1b"):
  - **D1** The module offers **both a global and a Hann-window variant**. The 32x32 tile variant is **dropped** (closes G7). Global is the sharper and is the default lean (Matt's lean, not yet a set default).
  - **D2** It is **mixer-shaped**: two texture inlets (inlet 0 = A, the magnitude donor; inlet 1 = B, the phase donor), one outlet, `mix_pct` and `bypass_gate` as usual.
- **2026-12-10, "go with your recommendations for all":** A1 one `hybrid_pct` dial, default 0 (G13); A2 `window` Off and `out_range` Mid-gray as defaults (his to change after the live look); A3 copy the DFT template; A4 gray only in v1; A5 one mirror run (done, T031). Still open: color after the gray look.

### S1 evidence: what it covers and what it does not (2026-12-09, Claude, offline NumPy)

Script `tests/modules/cross_synthesis/spike/s1_cross_synthesis.py`; numbers from `overview.md`, not re-run today.

- **Covers:** magnitude of a gravel photo with the phase of a NASA portrait (both public domain, gray, square crop, 256²): the portrait is recognizable with gravel-like grain. Correlation with the **phase source** 0.62 (global), 0.32 (Hann), 0.09 (32x32 tiles); with the magnitude source about 0. By eye global is the sharpest, Hann smoother and darker toward the edges with less seam ringing.
- **Does not cover:**
  1. **The Hann number is not comparable with the global one.** The correlation is taken against the unwindowed phase source, and the window itself lowers it (mirror finding 2, 2026-12-09: a window lifts or lowers correlation by its own shape). 0.32 does not say Hann is "half as good"; the eye comparison is the evidence, and it is Matt's now (D1).
  2. **Window shape.** S1 used `np.hanning` (zero at both ends); the mirror and this spec use `sin^2(pi (i + 0.5) / n)` (never exactly zero, periodic-style). Not compared.
  3. **Brightness.** S1 removed each image's mean before the transform and percentile-stretched its montages, so it says nothing about the output level. Both are what the module cannot do for free (see Output range and DC).
  4. The mixes, `eps` values, opposite phases, DC and Nyquist: covered by the mirror tests (2026-12-09), not by S1.
  5. **Color, A and B swapped (reverse swap), other pairs.** One pair, gray only. Noise or stripes as the phase donor did not transfer (0.01 to 0.14): the idea note's "Bad" case.
  6. The GPU: nothing has run on it.

### Proposed by Claude, not decided (Phase 1 design; each reversible)

- **G1 Name.** `f_phasemag` (gate N1).
- **G2 Inlets.** In0 A (magnitude donor, plus control); in1 B (phase donor, optional). Unconnected B = A (identity, FR-007), signaled by `vs_inState` as in f_convolve's `src_ir`. Which donor is which is Matt's D2.
- **G3 The per-bin operation, no `atan2`.** `out_hat = M * P`, `M = mix(|A_hat|, |B_hat|, mag_mix)`, `P = normalize(mix(A_hat/(|A_hat|+eps), B_hat/(|B_hat|+eps), phase_mix))`; pure swap is `mag_mix` 0, `phase_mix` 1. Both `eps` 1e-6 in the mirror (identity error 7e-7 to 1.8e-6; `eps` 0.1 is caught by the tests).
- **G4 Opposite-phase cancellation.** Where the mixed phasors cancel, the bin falls to zero (mirror: opposite phases at `phase_mix` 0.5 give exactly `(A + roll(A)) / 2`, no NaN).
- **G5 Channels: luma only in v1, packing `u = A`, `v = B`.** Both images are real, so one forward pair transforms both: field u (R, G) = A luma + 0i, field v (B, A channels) = B luma + 0i. **f_convolve's R+iG / B color packing does not carry over** (overview S5b: the per-bin operation is nonlinear, and R+iG needs a conjugate-symmetry separation). It is not needed for luma. The swap stage reads both fields at the same bin and writes the result field u' to R, G (Re, Im), B and A zero. Luma is Rec.709 as in the mirror. **Color is a later gate** (Matt decides after seeing gray): per-channel swap needs 3 fields per donor (two forward runs and two inverse runs, about double the DFT cost, inferred) or Chroma-from-B (the new luma re-colored with B's chroma at render size, no extra DFT). Neither is in Phase 1. Output is gray: R = G = B, alpha 1.
- **G6 Window: Param `window`, menu Off / Hann, default Off** (global is the sharper, per D1's lean; Matt sets the default). Applied **in the minify stage**, on the 256 grid, to both donors: `w(i) = sin^2(pi (i + 0.5) / 256)` per axis (the mirror's form), multiplied into the minified luma before the transform. The inverse does not undo it; the result keeps the window's fall-off (mirror: seam energy drops from 1.3e-1 to 1.3e-5 with the window).
- **G8 Output range and DC (replaces the old Clamp / Mid-gray / Abs menu).** The result is signed. The module cannot percentile-stretch like the S1 montages (that needs a reduction pass chain; not proposed). Two parts:
  - Param `out_range`, menu **Mid-gray / Keep mean**. **Keep mean:** the DC bin is kept, so the mean follows A (G12), `out = gain * x`. **Mid-gray:** the swap stage zeroes bin (0, 0), `out = 0.5 + gain * x`. Mid-gray reproduces what the S1 montages showed (mean removed) and makes a Hann fall-off go to gray instead of black. Proposed default **Mid-gray**; Matt decides after the look.
  - Param `gain`, default **1** (T031, 2026-12-10: on the real pair 97.5% of pixels stay inside 0 to 1 at gain 1 in Mid-gray, window Off, 77.8% at gain 2; Hann is lower contrast, 99% and 91%; offline, one pair). Result clamped 0 to 1 at the outlet. Abs is dropped from v1 (unseen in S1; add if Matt asks).
- **G9 Grid and passes.** 256², minify in, magnify out (overview S4, as `f_convolve`). Pix: `min` (both donors, window, luma packing), `fx`, `fy`, `swap`, `iy`, `ix`, `out`: seven, against f_convolve's ten (no IR pair). Cost: inferred, unmeasured; f_convolve's cost bench could not read below the 16.7 ms cap (`tasks.md` of f_convolve, T034), so the same limit applies unless the chain is amplified. The library target is 2 ms typical, 5 ms heavy (plan.md, Constitution Constraint 7); a number above 2 ms needs a `gates.md` row.
- **G10 Bypass.** `bypass_gate` on `out`: inlet 0 on the outlet; the transform stages keep running (as f_convolve).
- **G11 Menu category** under `G-menu` (open), proposal Space & Optics beside f_convolve; helpfile via the `f-helpfile` skill.
- **G12 DC bin.** Keep-mean mode: the DC bin of a non-negative image is real and positive, so `|A_hat| * unit(B_hat)` at DC is A's mean with a positive sign, and the output level follows A with no special case (mirror: mean kept to 5e-7 on positive images). Nyquist bins fall out of the same arithmetic with the `eps` guard (mirror: finite on flat, all-zero and impulse pairs).
- **G13 Hybrid amount (open, ask A1).** The mixes `mag_mix` and `phase_mix` already exist in the mirror. The question is the panel: nothing (pure swap), or one dial `hybrid_pct`. Claude's reading of Matt's words: magnitude moves A toward B while phase moves B toward A, as one amount: `mag_mix = h`, `phase_mix = 1 - h`. At 0 it is the pure swap (|A| with B's phase); at 100 the reverse swap (|B| with A's phase); at 50 the mean magnitude with the half-way phase. Claude's lean: include it, default 0, so the pure swap is the default and nothing changes if it is never touched. Two separate dials are the alternative and are left out of the panel (more controls for a corner nobody asked for).
- **G14 Minify at 256-wide inputs.** The inherited `nearest()` finding: a 256-wide source gets a [1 6 1]/8 blur per axis; render sizes of 512 and up are exact. Both donors are minified the same way, so the swap itself is unaffected (inferred); documented in the helpfile.

---

## User Stories

### User Story 1 - Phase wins: B's layout with A's grain (Priority: P1)

**Independent Test**: swapping the phases of two structured images gives an output correlating more with the phase donor than the magnitude donor, window off.

**Verify**: test `tests/modules/phasemag/test_phasemag.py` (exists, 11/11 on 2026-12-09: gaps 0.28 and 0.33 on synthetic pairs, window off); bench `bench_phasemag.py` GPU against the mirror (T040); manual: Matt, live, on his own pair.

**Acceptance Scenarios**:
1. **Given** two structured images, **When** pure swap, **Then** the output correlates more with B than A (window off; windowed outputs are not compared by correlation, S1 gap 3).
2. **Given** A = B, **Then** the output equals the input (Keep mean, Off). 3. **Given** `phase_mix` 0, **Then** the output equals A.

### User Story 2 - Both variants and the hybrid (Priority: P1)

**Independent Test**: `window` Off and Hann each match the mirror; Hann has about four orders less seam energy on a gradient; `hybrid_pct` 0 equals the pure swap, 100 the reverse swap; no NaN at opposite phases.

**Verify**: mirror tests (exist); bench T040 on the GPU.

### User Story 3 - Range, bypass, empty inlet, no frame delay (Priority: P2)

**Verify**: Keep mean against Mid-gray on a signed result; contract bench; inlet 1 empty: B = A (identity); a changed frame appears in the same frame.

---

## Requirements

- **FR-001** Per-bin `M * P` as G3, no `atan2`.
- **FR-002** Params `window` (Off / Hann), `out_range` (Mid-gray / Keep mean), `gain`, `mix_pct`, `bypass_gate`; `hybrid_pct` only if Matt says yes (A1). The mirror's `mag_mix` and `phase_mix` stay in the mirror.
- **FR-003** The window is applied once, before the transform, on the 256 grid (G6); the inverse does not undo it.
- **FR-004** One real gray image at render size (G5).
- **FR-005** DFT stages float32, `nearest()` at texel centers, from the `f_convolve` copy of `gen_dft.py` (ADR-1: copy first, factor under its own gate).
- **FR-006** Forward chain, no frame delay.
- **FR-007** Unconnected inlet 1: B = A.
- **FR-008** Built from `src/f_phasemag/definition.py` by `build/build_patcher.py`; ports indexed from 0.
- **NF-001** Cost measured on the cost bench; the f_convolve limitation noted in G9.
- **NF-002** Codebox matches the mirror (tiers 1 and 2); contract bench passes.

## Success Criteria

1. The mirror shows the swap reading as the phase donor (done on two synthetic pairs, 2026-12-09; S1 on the real pair, offline, 2026-12-09).
2. Endpoint cases (0, 0) and (1, 1) return A and B; no NaN or inf at opposite phases, DC or Nyquist (mirror, 2026-12-09).
3. GPU against the mirror within the tolerances set at T040.
4. Matt, live, on his own pair: B's layout with A's grain in both variants, or a recorded "does not", dated.
5. Cost from the bench with the log path.

## Edge Cases

- Similar images: no visible swap. Noise or stripes as B: no transfer (S1).
- A hard-edged solid shape as B: ringing. Hann reduces the frame-edge seam only.
- `eps` too low: speckle; too high: washed out (mirror at 1e-6).
- Hann with Keep mean: darker (the window mean is 0.5 per axis, inferred about 0.25 of the level) and black at the edges; Mid-gray avoids it.
- Minify aliasing of fine inputs (overview S4). NaN input spreads over the frame (inferred).

## Out of Scope

- 32x32 tiles (dropped by Matt, D1), color (G5), a spectrum texture type, `f_freqshift`, the percentile stretch.
- `f_blend` and band-split blending: separate tasks (overview "Decisions and S1b", `ideas/blend_modes.md`).

## Provenance and verification state

- Design: Claude, offline; D1 and D2 are Matt's (2026-12-10). The Oppenheim and Lim result is the idea note's external citation, not read here.
- Observed: S1 and mirror results were run offline by Claude on 2026-12-09 and are cited from `overview.md` and this module's `tasks.md` Record; **nothing was re-run for this spec.** The five-pass cost and the pixel counts are inferred.
