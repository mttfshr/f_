# Spec: f_gradmix (working name; gradient-domain composite of two pictures)

_Created: 2026-12-18 (Claude, offline). **Status: draft. Matt chose this direction ("Spec gradient-domain", 2026-12-18) and accepted the soft 256 solve (Q2) and then every other recommendation ("Accept all", same day; Q8 as corrected below). Nothing built, benched or seen in Max.**_
_Idea note: `ideas/rivalry_beyond_the_mask.md` (spike 2, `ideas/rivalry_nonmask_spike.py`, and the check `ideas/rivalry_gradmix_check.py`). Related module: `f_rivalry` (its dominance outlet is the featured mask). The mechanism is from model memory, not checked against a source (see Sources)._

Two pictures and a weight map in; one picture out. Where the weight is 1 the picture takes picture A's structure, where it is
0 picture B's, and in between a mixture of the two **structures** (their gradients). The output is then rebuilt from that
mixed structure, so it has no seam where the weight changes: the colors and brightness flow smoothly across what would be a
mask edge, instead of cutting. With a constant weight it is exactly the ordinary mix; it differs only where the weight varies.
Fed by `f_rivalry`'s dominance outlet it is a rivalry whose patches are not cut-outs. It works with any weight map.

## What was asked for

Matt, chat 2026-12-18: `f_rivalry` looks like a masking composite, not like showing one pixel or the other; of the ideas that
do not involve masking, the gradient-domain winner was the cleanest in a NumPy spike; "Spec gradient-domain".

## Overlap check (2026-12-18, offline)

- f_: `docs/f-reference/module-inventory.md`, searched for poisson, gradient-domain, seamless, helmholtz, projection: no module
  composites by gradient. `f_blend` (18 per-pixel modes, `f_blend` Color is the luma and chroma hybrid) and `vs_blendmode_mixer` are per
  pixel and local; this is global (one point of the weight changes the whole picture a little). `f_vf_fluid` solves a Fourier
  Helmholtz projection on a 256 x 256 grid and `f_convolve` and `f_phasemag` carry the same direct-sum transform stages: the
  infrastructure is in the library (ADR-1, "to be shared": a bug in the transform is fixed in all three until factored).
  `f_phasemag` is the nearest in kind (a global Fourier operation on two pictures, gray output).
- jit.fx: `jit_fx.md` has per-pixel blends only; no gradient-domain row. No grade in `jit_fx_vs_ideas.md` changes.
- Paused modules left out of the analysis.

## Decided

- **D1 (Matt, 2026-12-18)** Gradient-domain is the direction to spec (after the per-frequency version was tamed in NumPy; per-frequency stays an idea, `ideas/rivalry_beyond_the_mask.md`).

- **D5 (Matt, 2026-12-18)** NF-001's 5 ms line applies to the Seamless extra alone; measured 4.45 ms (upper-bound sum, T005), so `P-cost-over` is not touched.
- **D4 (Matt, 2026-12-18) reopens Q1: a mode inside `f_rivalry`, not a separate module.** After the codeboxes were written (T003), Matt said he had understood this as a rivalry mode ("a mode inside rivalry"). Q1's recommendation of a separate `f_gradmix` is withdrawn; D3's acceptance of Q1 is superseded. Consequences, to be settled in the plan: the weight is rivalry's own (A-versus-B dominance, its `w`), so the weight inlet and FR-001's inlet 2 disappear; the module name, Q7 and Q8 (menu entry) no longer apply; no new patcher, README Patches or Demos rows (rivalry's rows get a note); controls become rivalry's `Show` options plus Color and Edge; the solve stages must live inside `f_rivalry`'s chain, fed by its state and its two pictures. The operator stays general in the mirror and codeboxes, so a later standalone module is possible but is not planned.
- **D3 (Matt, 2026-12-18)** "Accept all": Q1 and Q3 to Q9 as recommended below. Q8 was written with a family, Compositing, that the menu does not have (checked `src/f_modules/menu.py` after the answer: `Blend` is in Color / Tone, `Phase Mag` and `Convolve` in Space & Optics); the recommendation stands as **Color / Tone, next to Blend**, which Matt's "accept all" covers as the intent (beside `f_blend`). Q9 stays for his live look.
- **D2 (Matt, 2026-12-18)** Q2 accepted: solve at 256 x 256 (a direct-sum DFT as `f_phasemag`), output = the plain mix at full resolution plus the magnified correction. The correction is soft, as measured (the spike's numbers below); a solve at the render size is a later option if the look asks for it.

## What the spike found (offline, Claude, 2026-12-18; one run, synthetic pictures, never seen in Max)

- Rebuilt from the mixed gradient (periodic, one Fourier divide per color channel), the output had no patches or seams;
  colors shifted smoothly (the bars' hues took tints of the other picture). Distance from the straight A to B line 0.11 to 0.20,
  against 0 for a mix. Range -0.28 to 1.54 (needs a limit). Soft 0.3 against 0.0 edges gave nearly the same picture (0.111 against 0.124 mean distance).
- **The output is the plain mix plus a correction.** With mix = B + (A - B) w, the rebuilt picture equals the mix plus a field
  c that solves laplacian(c) = - div((A - B) grad w) (checked: the two agree to 0.0000 mean at full size, `rivalry_gradmix_check.py`).
  c is not smooth enough to solve cheaply: at half size it is off by 0.02 and 0.09 (mean abs), at a quarter by 0.06 and 0.24, against the
  effect itself of 0.12 and 0.16. **Solve at the render size**, or accept a visibly different picture.

## User stories

### 1. Seamless composite of two pictures and a weight map (P1)

With pictures on inlets 0 and 1 and a weight map on inlet 2, the output follows A's structure where the weight is high and B's
where it is low, and has no cut where the weight changes.

**Why this priority**: it is the module.

**Independent Test**: step the mirror with a weight map that is a half-frame step; the plain mix has an edge there, the module's output has the same structure on each side and no step in brightness or color across it that the pictures do not have themselves.

**Verify**: test: `tests/modules/gradmix/test_gradmix.py` (new) -> the step case: brightness jump across the weight edge is smaller than the plain mix's, structure on each side matches its picture

**Acceptance scenarios**:
1. **Given** weight 1 everywhere, **When** the module draws, **Then** the output is picture A (within 1e-4).
2. **Given** weight 0 everywhere, **When** it draws, **Then** the output is picture B (within 1e-4).
3. **Given** a constant weight between 0 and 1, **When** it draws, **Then** the output equals the plain mix (within 1e-4).
4. **Given** a weight map that varies, **When** it draws, **Then** the output differs from the plain mix, and the difference is smooth (it has no edge where the pictures do not).

### 2. A rivalry whose patches are not cut-outs (P1)

`f_rivalry`'s dominance outlet used as the weight map, with the same two pictures, gives the competition's patches and waves as flowing regions.

**Verify**: manual: patch two pictures to `f_rivalry` and to `f_gradmix`, `f_rivalry` out1 to inlet 2; step: dominance patches show without hard edges -> look in Max

**Acceptance scenarios**:
1. **Given** the patch above, **When** it runs, **Then** the output changes with the dominance patches and follows the same flips and waves.
2. **Given** `f_rivalry` stuck on one picture, **When** it runs, **Then** the output is that picture.

### 3. Dry/wet to the plain mix (P1)

A Mix control moves the output from the plain mix (0) to the full gradient-domain result (100), so the effect can be dialed in.

**Verify**: test: the mirror, Mix 0 equals the plain mix within 1e-6, Mix 100 equals the full result

### 4. Color handling and frame edges (P2)

The module offers how color is treated and how the picture's edges are treated.

**Verify**: test: the mirror, per-channel against luminance-only; wrap against mirror-padded edge, the second shows no frame-edge cross

**Acceptance scenarios**:
1. **Given** Color per channel, **When** it draws, **Then** each color channel is rebuilt on its own.
2. **Given** Color luminance only, **When** it draws, **Then** only the brightness is rebuilt and the chroma follows the plain mix (a cheaper form, one transform pair instead of two; see Q3).
3. **Given** Edge mirror, **When** it draws, **Then** no cross artifacts appear along the frame center lines from the picture edges.

### 5. Bypass and ports (P1)

**Verify**: test: `tests/contracts/bench_modules.py` (a `BYPASS_EXPECT` entry) -> bypass leaves picture A on the outlet, alpha 1

## Requirements

### Functional

- **FR-001** Inlets: 0 picture A (and control messages), 1 picture B, 2 weight map (R channel, 0 to 1). Outlet 0: the picture, float32, alpha 1, at the render size.
- **FR-002** Nothing on inlet 1: B is black; nothing on inlet 2: a constant weight of 0.5 (so the output is the plain mix, which is the average). Nothing on inlet 0: A is black.
- **FR-003** The output O satisfies: its discrete gradient is the least-squares closest to w grad A + (1 - w) grad B, with forward differences on a periodic grid (or the mirrored one for Edge mirror), and its mean per channel equals the mean of the plain mix B + (A - B) w. This is the behavior the NumPy mirror checks.
- **FR-004** Constant w: O equals the plain mix (see story 1, scenarios 1 to 3) within 1e-4.
- **FR-005** A control **Mix** (0 to 100, default 100) between the plain mix and O, message `mix`.
- **FR-006** A control **Color** (Per channel, Luminance), message `color`, and a control **Edge** (Wrap, Mirror), message `edge`.
- **FR-007** The output is limited to 0 to 1 per channel (see Q4).
- **FR-008** No state: frame in, frame out; no feedback and no delay.
- **FR-009** Bypass: picture A on the outlet, alpha 1.
- **FR-010** A NumPy mirror (`tests/modules/gradmix/gradmix_mirror.py`) models the module float32, and a test covers FR-003 to FR-007.
- **FR-011** Reference doc, helpfile, README Patches and Demos rows, menu entry and notebook cell as the library requires of a new patcher (`CLAUDE.md`, Demos and Helpfiles); the demo shows `f_rivalry` out1 on inlet 2.

### Non-functional

- **NF-001** The transform stages follow `f_convolve` and `f_phasemag` (the direct-sum DFT, ADR-1), unless the plan finds a better shared form. Cost is not known: `f_phasemag` at 256 x 256 is within a 60 fps frame at 1080p and its cost is unresolved. This module needs a forward transform of the divergence and an inverse after the divide, per packed pair of channels, at the grid in Q2. The measured cost of the chain MUST be reported at 1080p; over 5 ms gets a `P-cost-over` row.
- **NF-002** The panel follows the widget roles (`vsynth-bpatcher`): Mix a numbox, Color and Edge menus.

## Success criteria

1. Weight 1, 0 and constant: the mirror matches A, B and the plain mix within 1e-4 (the transform's own rounding on the GPU: the bench tolerance is set from the first bench).
2. On the spike's two picture pairs with a `f_rivalry` dominance map, the mean distance of the output from the straight A to B line is at least 0.05 (the spike measured 0.11 and 0.17 with the same weights; the plain mix gives 0).
3. The GPU output matches the mirror within the bench tolerance, and the module contract bench stays green.
4. Matt, live (his call): the rivalry patches look like regions of one picture, not like a cut-out.

## Edge cases

- Weight map with hard edges (a binary mask): the output has no seam at the mask edge, with colors flowing across it; an effect of the whole frame, from the solve (one patch changing moves every pixel slightly). Real, not a bug; to be seen live (Q9).
- A weight map that flips every frame (`f_rivalry` at high Rate): the whole picture shifts slightly each time, a flicker the plain mix does not have (inferred; to look at).
- Pictures of different sizes: the smaller is sampled to the render size, bilinear (as `f_blend`).
- Pictures that are not periodic (most): the Wrap setting leaves cross artifacts along the frame center lines (inferred from the transform's periodicity; the spike used wrapped differences on unpadded pictures and showed none visible at its scale). Edge mirror removes them at four times the grid area.
- Overshoot (the spike saw -0.28 to 1.54): the limit in Q4 decides.
- Mix 0: the plain mix; the transform stages keep running (as `f_phasemag`).

## Open questions

Recommendations, awaiting Matt.

- **Q1 Module shape.** Recommend a new processor with a weight inlet (this spec), not a view option inside `f_rivalry`: the operator is general (any mask: `f_chladni`, `f_gs`, a luma key) and `f_rivalry` stays unchanged. Alternatives: a mode of `f_blend` (rejected: `f_blend` is per pixel and stateless in the local sense; this is global) or building the stepper in (rejected: duplicates `f_rivalry`).
- **Q2 Solve grid. DECIDED (D2): soft 256 first.** The spike's finding is to solve at the render size. Recommend a direct-sum DFT at 256 x 256 first, as `f_phasemag` does, with the output rebuilt as the plain mix at full resolution plus a magnified correction (detail kept; the correction is soft, as measured: a quarter size loses up to the effect itself, 256 on 1080p is a quarter). That makes the 256 route visibly different on sharp pictures. Alternative: a grid that follows the render size at higher cost. (Decision wanted, answered: accept the soft correction at 256 for the first build.)
- **Q3 Color.** Recommend Per channel as the default (the spike's look) and Luminance only as the cheap form; per channel needs two packed transform pairs (R with G, B alone), luminance one.
- **Q4 Range.** Recommend a hard clamp of each channel (matches the outlet contract); an alternative is the spike's normalization (set each channel's spread to the mean of the two pictures) as a Range control. Start with the clamp.
- **Q5 No weight map.** Recommend a constant 0.5 (the average), not an error; a dial for the constant weight is a later addition if wanted.
- **Q6 Edge default.** Recommend Mirror (no cross artifacts) if cost allows; Wrap otherwise.
- **Q7 Name.** `f_gradmix` is a working name; alternatives `f_poisson`, `f_seamless`, `f_flowmix`.
- **Q8 Menu family.** Recommend Color / Tone, next to `Blend` (a mixer of two pictures). There is no Compositing family (`src/f_modules/menu.py`, checked 2026-12-18); `G-menu` applies to any built module.
- **Q9 Global effect.** Whether a patch changing the whole frame a little is wanted is for Matt's live look; if not, a Locality control (a spatial window on the correction) is a later addition.

## Out of scope

The per-frequency version, the bistable palette, the Hybrid look in `f_rivalry` (`.specify/stable/f_rivalry/spec_hybrid.md`), temporal behavior or feedback, and a built-in dominance stepper.

## Gates

- `P-cost-over`: touched if the measured cost passes 5 ms (NF-001; likely at the render-size grid).
- `G-menu`: any built module needs a family (Q8).
- `P-pattern-gen`: not touched (a processor, not a generator).

## Sources

- Idea note and spikes: `ideas/rivalry_beyond_the_mask.md`, `ideas/rivalry_nonmask_spike.py`, `ideas/rivalry_gradmix_check.py`, `ideas/rivalry_hybrid_spike.py` (this repo, run 2026-12-18). Took: the mechanism and the numbers above. License: n/a (own work).
- `docs/f-reference/f_phasemag.md`, `f_vf_fluid.md`, `module-inventory.md`, `docs/max-reference/jit_fx.md` (this repo, read 2026-12-18): the overlap check and the transform precedent.
- **Model memory, not checked:** gradient-domain compositing as a Poisson solve of a mixed gradient field (the idea of Perez, Gangnet and Blake, "Poisson image editing", 2003, recalled, not opened); the periodic Fourier solve as a standard technique. No source code or constants taken.
