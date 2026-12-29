# Spec: f_blend (other image-editor blend modes for two textures, float32)

_Created: 2026-12-10 (Claude, offline). Status: built and benched 2026-12-10 (18 modes, bench 5/5, contract 2/2, cost under one frame, unresolved); **not looked at in Max**; other image-editor comparison open; moved to `.specify/stable/` on Matt's go with those two still owed._
_Origin: `ideas/blend_modes.md`. Matt's decisions of 2026-12-10 are in "Resolved with Matt"; everything else is Claude's proposal._

A mixer for two textures: base (inlet 0) and blend layer (inlet 1), a mode menu, `mix_pct` as the layer's opacity, and a bypass. It exists because Vsynth's `vs_blendmode_mixer` is 8-bit (`@type char`, per `ideas/cross_synthesis.md`) and has 12 modes, and jit.fx's `co.*` composites cover only some of the image editors list (`docs/max-reference/jit_fx.md`, an offline read). One float32 module gives the image-editor vocabulary, with values outside 0 to 1 surviving when asked.

---

## Overlap check (CLAUDE.md "read first"; docs read offline 2026-12-10)

- `docs/f-reference/module-inventory.md`: no f_ blend module. `f_vf_mix` blends vecfields only; `mix_pct` elsewhere is dry/wet, not a mode.
- `docs/vsynth-reference/module-inventory.md`: `vs_blendmode_mixer`, 12 files (the inventory's "13" is a miscount, see the idea note): absdiff add alpha avg exclude max min mod mult negate screen sub; 8-bit.
- `docs/max-reference/jit_fx.md`: `co.*` slabs: overlay, softlight, hardlight, dodge, burn, multiply, screen, darken, lighten, difference, exclude and others; `tr.dissolve` is a transition (`amt`, `fade`, `freq`), not a per-pixel opacity dissolve. Not checked in Max.
- Not covered by either: linear burn, linear light, vivid light, pin light, hard mix, divide, darker color, lighter color, hue, saturation, color, luminosity, dissolve.

---

## Clarifications

### Resolved with Matt

- **R1 (2026-12-10)** One module `f_blend`, float32, adding the missing modes. (`ideas/blend_modes.md`, Decisions 1.)
- **R2 (2026-12-10)** Band-split-then-blend is NOT here; it goes with the cross-synthesis specs (`.specify/cross_synthesis/overview.md`).

- **R3 (2026-12-10)** A1 to A4 accepted as proposed ("go with your recommendations for all"): the menu repeats existing modes; Clamp default with Unbounded; Hard Mix per channel `a + b >= 1`; Darker / Lighter Color by Lum; go for Phase 0. The unverified modes still await Matt's comparison (T050).
- **R5 (2026-12-29, Matt)** "The ins and master should work the same way as Vsynth's blend mode mixer": `mix_pct` (layer opacity, 0 to 100) is replaced by `master` (0 to 1, on the result); Dissolve's share is `dissolve_share`. Earlier text here that speaks of Mix or opacity is superseded.
- **R6 (2026-12-29, Matt)** The nine modes R4 removed are back ("it feels strange to not have them in this mixer"): 27 modes, in the R1 order and numbering. R4's removal is superseded.
- **R7 (2026-12-29, Matt)** "remove Normal -- or rather change it to Additive": index 0 is Additive (the former Linear Dodge, no longer listed twice); 26 modes. Supersedes R6's count and numbering.

- **R4 (2026-12-10, Matt, "refine")** **Reverses A1.** Remove every mode `vs_blendmode_mixer` already has (add, sub, absdiff, mult, avg, exclude, screen, alpha, max, min, negate, mod): out of the G4 table go **Normal, Darken, Multiply, Lighten, Screen, Linear Dodge, Difference, Exclusion, Subtract**, leaving **18 modes** (Dissolve, Color Burn, Linear Burn, Darker Color, Color Dodge, Lighter Color, Overlay, Soft Light, Hard Light, Vivid Light, Linear Light, Pin Light, Hard Mix, Divide, Hue, Saturation, Color, Luminosity). Overlay, Soft / Hard Light, Color Dodge and Color Burn stay (jit.fx `co.*` has them, the mixer does not). **Use the mixer's layout: two level dials In 1 and In 2, -1 to 1, then Mix as its Master, over the mode menu.** Mixer facts (read from `~/Documents/Max 9/Packages/Vsynth/patchers/vs_blendmode_mixer.maxpat` and `code/vs_bm_*.genjit`, offline, 2026-12-10): live.dials `bm_ch1` "In 1" and `bm_ch2` "In 2" range -1 to 1, `bm_master` "Master" 0 to 1, a mode `live.menu`, and each gen multiplies `in * lvlin` then `* master`. In f_blend: `lvl_a` (message `in1`, base) and `lvl_b` (message `in2`, blend layer), -1 to 1, default 1, multiply their input before the mode; Mix (0 to 100) stays the opacity (the Master analog); Mode index is now 0 to 17 and the default is Overlay. Empty inlet 1 gives the base times In 1; bypass gives the unscaled base. The G4 table below is the original 27-row table: read it with R4 applied (the mode numbers there are the old ones; the mirror's `MODES` list is the current order). Spec tests that used removed modes (Multiply, Screen, Normal, Subtract, Linear Dodge, Difference) were rewritten on Linear Light / Linear Burn / Overlay.

### Answered (kept for the record; see tasks.md)

- **A1 (reversed by R4)** Does the menu also repeat the modes that already exist (multiply, screen, overlay, soft/hard light, dodge, burn, darken, lighten, difference, exclusion, subtract)? Claude's lean: yes, the whole image editors list in one menu. **Superseded: R4 answered no and removed them.** The G4 table below has been rewritten to the 18 modes as built.
- **A2** Output range: Clamp (default) or Unbounded. See G6.
- **A3** Hard Mix definition. See G5.
- **A4** Darker / Lighter Color weights. See G5.

### Proposed by Claude, not decided

- **G1 Name** `f_blend`.
- **G2 Roles and convention.** Inlet 0 = base (backdrop, W3C `Cb`, the signal already in the chain). Inlet 1 = blend layer (W3C `Cs`, the usual "top"). Formulas below use `a` = base, `b` = blend layer, per color channel unless marked whole-pixel. Outlet 0 = result.
- **G3 Controls** (Param names; none called `mix`, which breaks a gen Param):
  `mode` (menu, G4), `mix_pct` (0 to 100, default 100; the layer's opacity: result = `mix(a, B(a,b), mix_pct/100)`), `range_mode` (menu Clamp / Unbounded, A2; panel label Range), `lvl_a` / `lvl_b` (-1 to 1, default 1, messages `in1` / `in2`, R4), `dissolve_seed` (Dissolve only; panel label Seed), `bypass` (+ `bypass_gate` internal), `width` / `height` internal, as `f_crossover`.
- **G4 Mode menu** (18 entries, menu order and mode numbers as built, 2026-12-10 after R4; the 27-row table this replaced is in git history, commit before the 'fix second 2a review' one; separators are panel grouping only):

| # | Mode | B(a, b), per channel | Source |
|---|---|---|---|
| 0 | Dissolve | whole pixel: b where `hash(uv, seed) < m`, else a, with m = `mix_pct`/100; the usual mix is NOT applied | common editor behavior (wiki prose), no formula published |
| 1 | Color Burn | a = 1 → 1; b = 0 → 0; else 1 − min(1, (1−a)/b) | W3C |
| 2 | Linear Burn | a + b − 1 | wiki prose (a and b summed, minus 1) |
| 3 | Darker Color | whole pixel: the one with lower Lum (A4); tie → a | common editor behavior; not on wiki, not W3C |
| 4 | Color Dodge | a = 0 → 0; b = 1 → 1; else min(1, a/(1−b)) | W3C |
| 5 | Lighter Color | whole pixel: the one with higher Lum; tie → a | as 3 |
| 6 | Overlay | HardLight(b, a): a ≤ 0.5 → 2ab, else 1 − 2(1−a)(1−b) | W3C (overlay = hard-light with args swapped), wiki agrees |
| 7 | Soft Light | b ≤ 0.5: a − (1−2b)·a·(1−a); else a + (2b−1)(D(a) − a); D(a) = ((16a−12)a+4)a for a ≤ 0.25, else sqrt(a) | W3C (differs slightly from an editor's own, G7) |
| 8 | Hard Light | b ≤ 0.5 → 2ab; else 1 − 2(1−a)(1−b) (= Multiply(a, 2b) / Screen(a, 2b−1)) | W3C |
| 9 | Vivid Light | b ≤ 0.5: 1 − (1−a)/(2b) (burn with 2b); b > 0.5: a/(2(1−b)) (dodge with 2b−1 on the inverted divisor); divisors floored at `eps` (G5) | wiki prose only (dodge/burn split on b); the formula is derived |
| 10 | Linear Light | a + 2b − 1 | wiki prose |
| 11 | Pin Light | b ≤ 0.5: min(a, 2b); else max(a, 2b − 1) | not on wiki or W3C; from memory (image editors definition), **unverified** |
| 12 | Hard Mix | G5 / A3 | **unverified** |
| 13 | Divide | a / max(b, eps); b = 0 reads as white in Clamp (G5) | wiki prose (a divided by b; black yields white) |
| 14 | Hue | whole pixel: SetLum(SetSat(b, Sat(a)), Lum(a)) | W3C |
| 15 | Saturation | SetLum(SetSat(a, Sat(b)), Lum(a)) | W3C |
| 16 | Color | SetLum(b, Lum(a)) | W3C |
| 17 | Luminosity | SetLum(a, Lum(b)) | W3C |

  Not in the menu (R4): everything `vs_blendmode_mixer` has: add, sub, absdiff, mult, avg, exclude, screen, alpha, max, min, negate, mod.
- **G5 Edge rules (all proposals).**
  - `eps = 1e-6` floors every divisor (Color Dodge/Burn use W3C's explicit cases instead; Vivid Light, Divide use the floor).
  - Divide, Clamp: b ≤ eps gives 1 (white), the usual "black yields white", inferred; 0/0 also 1. Unbounded: a / max(b, eps), which can reach 1e6; that is what Unbounded means.
  - **Hard Mix (A3)**: proposal per channel, `a + b ≥ 1 → 1 else 0` (the older image editors definition; the newer one thresholds Vivid Light at 0.5). Claude is not sure which other image editors use now; Matt compares on a test pair or picks.
  - **Darker / Lighter Color (A4)**: Lum with the W3C weights (0.3, 0.59, 0.11); image editors may compare channel sums instead (unverified).
  - **Subtract**: `a − b` (base minus blend); the wiki page's own prose contradicts itself here.
  - Non-separable modes use W3C `ClipColor`, so they output in range even in Unbounded; Unbounded affects only the separable modes and Divide.
- **G6 Range (A2).** Clamp (proposed default): result clamped to 0..1 after the opacity mix, matching image editors and what a downstream `char` module does anyway. Unbounded: no clamp, negatives and values above 1 survive (Linear Dodge sums, Linear Light, Subtract, Divide), for later modules to use. The Matt-stated reason for float32 is this headroom (idea note, open Q2: not answered separately).
- **G7 Soft Light variant.** W3C's, as the spec text. an editor's own differs in the b > 0.5, a ≤ 0.25 branch and has a discontinuity at b = 0.5 (wiki prose). The panel hint says "W3C soft light".
- **G8 Dissolve.** `hash(x, y) = fract(sin(x·127.1 + y·311.7 + seed·17.0)·43758.5453)` on the pixel's normalized coordinates (jit-gen-codebox skill's sin hash); stable per pixel across frames, no anti-aliasing (as image editors). `seed` re-rolls the pattern. Result depends on render size (inferred; a sin hash on normalized coordinates is resolution-dependent, so the pattern differs between sizes).
- **G9 Alpha.** RGB only; both inputs' alpha ignored; output alpha 1. (A later `use_alpha` option, not now.)
- **G10 Empty inlet 1.** With nothing connected the module outputs the base times In 1 (the level dial still applies; R4; clamped in Clamp range). `vs_inState` on inlet 1 gates this (skill: every optional texture inlet gets its own).
- **G11 Bypass.** `bypass_gate` Param; outlet 0 = inlet 0 (base). Convention as `f_crossover`.
- **G12 Size.** Output follows `render_dim`; the other texture is sampled bilinearly if its size differs (inferred).
- **G13 Codebox shape.** The compiler's statement budget is about 250 per body and 450 per program, and call sites of big functions count (`jit-gen-codebox` references/numerics-and-limits.md; bench 2026-10-06, 2026-11-14). Plan: one function for the separable family called three times (R, G, B) with the mode selected by `switch` rungs, one block for whole-pixel modes (Lum, SetSat, SetLum), selection by `switch` on `mode`. Fallback if the first compile or a bench fails with "stack overflow (too many captures)": two pix in a chain (separable, then whole-pixel + mix + bypass). Decided at T030/T031, not now.
- **G14 Menu category** (`G-menu` open): provisional Color / Tone or a Mix group, chosen at T031 from `menu.py`.

---

## User Stories

### US1 - Every mode matches its published formula (P1)

**Why**: the module is a vocabulary; a wrong formula is silent.
**Independent Test**: for each mode, the NumPy mirror equals a scalar re-implementation written straight from the W3C pseudocode (W3C modes), and the closed-form identities hold (image editors-only modes).
**Verify**: test: `tests/modules/blend/test_blend.py` (offline); bench: `bench_blend.py` runs the shipped codebox on the GPU against the mirror for every mode on a gradient pair and a noise pair (Matt's go).
**Acceptance**: 1. Each of the 9 W3C modes still in the menu (Color Burn, Color Dodge, Overlay, Soft Light, Hard Light, Hue, Saturation, Color, Luminosity) matches the spec pseudocode on a dense grid of (a, b) pairs, plus the special cases (a = 0, 1; b = 0, 0.5, 1). 2. Identity cases (as built in `test_blend.py` after R4): Overlay(a, b) = HardLight(b, a); Color(a, a) = a; Hue / Saturation(a, a) = a; Luminosity(a, a) = a; Divide(a*b, b) = a for b > eps; Linear Light(a, 0.5) = a; Pin Light(a, 0.5) = a (b = 0.5 gives min(a, 1) = a); Linear Burn(a, 1) = a; Color Burn(a, 1) = a; Color Dodge(a, 0) = a.

### US2 - Opacity, bypass, empty inlet (P1)

**Verify**: test: mirror at `mix_pct` 0 returns a for every mode (Dissolve: all pixels a), at 100 returns B; bench: contract bench for bypass; empty inlet 1 gives a.
**Acceptance**: 1. `mix_pct` 0 is the base for all 18 modes. 2. Bypass puts inlet 0 on the outlet. 3. No error with inlet 1 empty.

### US3 - Float32 headroom (P2)

**Verify**: test: in Unbounded, Linear Light(0.9, 0.9) = 1.7 and Linear Burn(0.2, 0.3) = −0.5 reach the outlet (bench readback); in Clamp they read 1.0 and 0.0.
**Acceptance**: both values exact within float32.

### US4 - It looks like other image-editor (P2, Matt, live)

**Verify**: manual: Matt lays the same pair into another image editor and `f_blend` and compares the modes he cares about (Hard Mix, Pin Light, Vivid Light, Darker/Lighter Color first, the unverified ones). The record says what he saw, with the date.

---

## Requirements

### Functional

- **FR-001** Each mode in G4 computes per channel (or whole pixel where marked) as tabled; W3C modes exactly as the spec.
- **FR-002** `mix_pct` is the opacity (G3), except Dissolve (G8).
- **FR-003** `range_mode` menu (G6).
- **FR-004** Empty inlet 1 and bypass per G10 and G11.
- **FR-005** Stateless, one forward pass, no frame delay.
- **FR-006** Built from `src/f_blend/definition.py` by `build/build_patcher.py`; panel per the `vsynth-bpatcher` skill's widget roles.

### Non-Functional

- **NF-001** float32 end to end (`@type float32`, `@adapt 0`); no `char` on the path.
- **NF-002** Cost at 512 squared and 1080p measured on the bench; the library target is at or under 2 ms for a typical module (plan.md Conventions, Matt 2026-12-06); expected well under, inferred (one pass, branch ladder).
- **NF-003** Codebox compiles within the statement budget (G13) and matches the mirror (tiers 1 and 2); the contract bench passes.

## Success Criteria

1. The 9 W3C modes in the menu equal the spec pseudocode port in the mirror test; the other 9 pass their hand values and identities; the unverified ones (Pin Light, Hard Mix, Darker/Lighter Color from memory; Vivid Light from Wikipedia prose only; Dissolve with no published formula) are labeled unverified in the doc until Matt compares with another image editor.
2. GPU matches mirror for all modes (bench log path recorded).
3. Clamp vs Unbounded behave per US3.
4. Cost reported with log path.

## Edge Cases

- NaN or inf inputs propagate per pixel; no state.
- Inputs outside 0..1: separable formulas follow the math (Color Dodge etc. per W3C special cases); non-separable ClipColor pulls the result into gamut.
- Equal-Lum pixels in Darker/Lighter Color pick the base (tie rule).
- Different input sizes: G12.
- Dissolve at `mix_pct` 0 and 100: all base, all blend layer (hash in [0,1); `< 1` always true within float rounding, to be confirmed in the mirror test).

## Out of Scope

- Matte / mask blending: the layer's own luma or alpha as a matte, or a mask inlet (Matt, 2026-12-10: not here; maybe a separate module later, `ideas/blend_modes.md`).
- Band-split-then-blend (R2); a band count or per-band mode.
- Alpha-aware compositing, masks (a mask inlet is a later option), per-channel modes.
- an editor's own Soft Light variant, Pegtop and other soft-light variants.
- Layer groups, knock-out, "blend if" ranges.

## Provenance and verification state

- Design: Claude, offline, 2026-12-10.
- Formula check, done 2026-12-10 by Claude through a fetch of the W3C Compositing and Blending Level 1 CR draft (21 March 2024). **That fetch was a model-extracted summary of the formula sections, not the page text verbatim**; the W3C modes (9 of them remain in the menu after R4) and the helpers were read that way and agree with the idea note's remembered ones and with Claude's own memory of the spec. Re-check wording against the spec when writing the T012 pseudocode port. The spec has no section 11; non-separable modes are 10.2.
- The Wikipedia Blend modes page (revision 1366113967, also a summary-style extraction) gives prose for Linear Burn, Linear Light, Vivid Light, Divide and Linear Dodge, and nothing for Pin Light, Hard Mix, Darker Color, Lighter Color or Dissolve's formula. Those four are from Claude's memory of common editors' definitions and are **unverified**. No editor's own documentation was read. The idea note's formulas matched where they overlap.
- Nothing was tried in Max.
