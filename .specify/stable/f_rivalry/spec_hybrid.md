# Spec: f_rivalry Hybrid look (an addition to the built module; view stage only)

> **PARKED, not building (Matt, 2026-12-18: "Park it").** The operator is `f_blend` Color (modes 14 to 17): patch `f_rivalry`'s picture and a second source into `f_blend` for the same look. The mixed-zone mask outlet question is dropped with it. Reopen only if a live look finds the blend route insufficient. The text below is kept as written.

_Created: 2026-12-18 (Claude, offline). **Status: draft, and the recommendation changed the same day: leave the Hybrid control out (see "Overlap found after the first draft"). Matt chose the option ("Spec 2a") and then observed "this reads like a blend mode"; every choice under Open questions is Claude's recommendation and awaits his answer. Nothing built, run in Max or benched.**_
_Idea note: `ideas/rivalry_beyond_the_mask.md` (option 2a, with the NumPy spike `ideas/rivalry_hybrid_spike.py`). Module spec: `spec.md` (this folder). Reference doc: `docs/f-reference/f_rivalry.md`._

Today the picture out of `f_rivalry` is a mask by construction: at every point it is a straight mix of picture A and
picture B, by one dominance weight. This addition makes the mixed zone, where neither picture clearly leads, show a
hybrid instead: the leading picture's brightness with the other picture's color. Dominance, the step, the dominance
outlet and the pure regions are unchanged. One control, Hybrid, runs from today's mix (0) to the full hybrid (1).

## What was asked for

Matt, chat 2026-12-18: `f_rivalry` "looks basically like a masking composite tool. you don't really see it as showing one
pixel or the other, and more like a masked image over another image." He asked for adjacent terrain, picked the direction
where the two pictures interact (hybrid percepts), had it run in NumPy first, then asked for a spec of option 2a.

## Overlap check (2026-12-18, offline)

- f_: `docs/f-reference/module-inventory.md`, read the same day for the idea note. `f_phasemag` takes magnitude from one
  picture and phase from the other in a Fourier transform (a one-shot hybrid of two pictures, gray output); `f_blend`
  has 18 modes **including Color and Luminosity, which are this operator** (corrected later the same day, see below);
  `f_crossover` splits by spatial frequency. None follows a running dominance state or changes `f_rivalry`'s own output, but the operator itself exists in `f_blend`.
- jit.fx: `jit_fx.md` has fixed mixes only (`alphablend`, `tr.xfade`). No row in `jit_fx_vs_ideas.md` changes.
- Paused modules left out of the analysis.

## Overlap found after the first draft (2026-12-18, Matt: "this reads like a blend mode")

Matt is right. `f_blend` already has the operator: modes 14 to 17 are Hue, Saturation, Color and Luminosity (W3C formulas, luma
split with weights 0.3, 0.59, 0.11; `docs/f-reference/f_blend.md`, "Modes", row 14 to 17). Option 2a (one picture's brightness
with the other's color) is **Color** with the leader as the base and the other picture as the layer. The first draft and
the idea note listed `f_blend` as "18 fixed blend modes; no dynamic dominance", which hid that. What `f_rivalry` would add is only
the *gate*: where in the frame the operator applies (the mixed zone, m = 4 w (1 - w)) and with what weight.

What a chain gives today (inferred, not tried in Max): patch the two pictures to `f_rivalry` and to `f_blend` (Color, base
the leading picture, layer the other); a picture at each point is then out0 (the plain mix) or the `f_blend` result by the
mixed-zone weight, which needs m made from out1 (w): m = 4 w (1 - w), two multiplies and an invert in the Vsynth mixer.
Which picture leads varies per point, so the exact form is one `f_blend` per leader, or accept A as the base everywhere
(then it is the hybrid with A's brightness only, a small difference near B-led points). A mask outlet carrying m would
remove the arithmetic; it is the one thing the chain makes awkward.

Two ways out, **recommended: the second.**
1. Build the Hybrid control anyway (this spec): a mixed-zone operator inside the module. It reimplements `f_blend`'s Color
   mode in the view stage, with different luma weights, and would want a menu (Color, Luminosity, ...) to avoid being a
   one-trick copy.
2. Leave the hybrid out of the module. Document the chain in `docs/f-reference/f_rivalry.md`, try it once in Max, and, if
   the gate is the awkward part, add a second dominance-like outlet (the mixed-zone weight m) to `f_rivalry`. Smaller, no
   duplicate operator, and every `f_blend` mode becomes usable as a rivalry look.

## Decided

- **D1 (Matt, 2026-12-18)** The hybrid look is option 2a, luminance and chroma (not the frequency hybrid 2b, not the
  tired-winner fade).
- **D2 (Matt, 2026-12-18)** NumPy first. Done: `ideas/rivalry_hybrid_spike.py` (offline).
- **D3 (Matt, 2026-12-18)** "this reads like a blend mode": prompted the overlap check above. No decision yet on build or leave out.

## User stories

### 1. A Hybrid amount (P1)

With Hybrid at 0 the picture is exactly what the module draws today. Raising it adds the luminance and chroma hybrid in the
mixed zone, up to the full hybrid at 1.

**Why this priority**: it is the whole feature, and 0 keeps every existing patch and bench unchanged.

**Independent Test**: step the mirror, draw with Hybrid 0 and 1; 0 equals today's view; 1 differs from the plain mix at points in the mixed zone and not at points where one picture clearly leads.

**Verify**: test: `tests/modules/rivalry/test_rivalry.py` (new cases) -> Hybrid 0 equals the old `view` exactly, Hybrid 1 differs only inside the mixed zone

**Acceptance scenarios**:
1. **Given** Hybrid 0, **When** the module draws, **Then** out0 equals today's output (same pictures, same state).
2. **Given** Hybrid 1 and a point where one picture leads fully (weight 0 or 1), **When** it draws, **Then** that point shows that picture unchanged.
3. **Given** Hybrid 1 and a point in the mixed zone, **When** it draws, **Then** its brightness follows the leading picture and its color follows the other picture.
4. **Given** Hybrid between 0 and 1, **When** it draws, **Then** the result is the proportional mix of the two.

### 2. Works with both kinds of picture (P1)

The hybrid applies to the built-in gratings and to patched pictures alike, and with one picture patched.

**Independent Test**: draw with nothing patched, with one patched, with two.

**Verify**: test: the mirror cases above, run with `pic_a` and `pic_b` None and given -> same behavior

**Acceptance scenarios**:
1. **Given** nothing patched, **When** Hybrid is raised, **Then** the gratings' orange and blue shift color inside the mixed zone.
2. **Given** two gray pictures (no color), **When** Hybrid is 1, **Then** the picture equals the plain mix (nothing to swap).
3. **Given** two identical pictures, **When** Hybrid is 1, **Then** the picture equals either one.

### 3. Stays in range, other outlets untouched (P1)

The hybrid never leaves the 0 to 1 range, and the dominance outlet and bypass behave as before.

**Verify**: test: mirror range check on the spike's picture pairs plus `tests/contracts/bench_modules.py` (bypass rows) -> max at most 1, min at least 0; both outlets black with alpha 1 under bypass

**Acceptance scenarios**:
1. **Given** Hybrid 1 and saturated pictures, **When** it draws, **Then** every channel lies in 0 to 1.
2. **Given** any Hybrid, **When** out1 is read, **Then** it equals today's dominance map.
3. **Given** bypass, **When** it draws, **Then** both outlets are black with alpha 1.

### 4. A control on the panel and as a message (P2)

Hybrid is set from the panel and by a named message, like the other controls.

**Verify**: manual: open the module and the helpfile; set Hybrid from the panel and with `hybrid 0.5` -> the control follows and nothing is clipped

## Requirements

### Functional

- **FR-001** A control Hybrid, range 0 to 1, with the message `hybrid <0-1>`.
- **FR-002** At Hybrid 0, out0 MUST be identical to the current output for the same state and pictures (bit-exact in the NumPy mirror; within the existing bench tolerance on the GPU).
- **FR-003** Let w be the dominance weight at a point (0 = B leads fully, 1 = A leads fully, as in `view`). The mixed-zone weight is m = 4 w (1 - w): 0 where one picture leads fully, 1 at a tie.
- **FR-004** The hybrid at a point has luminance equal to the w-mix of the two pictures' luminances (A's weighted by w), and chroma (the color minus its luminance) equal to the w-mix taken the other way round: B's chroma weighted by w, A's by 1 - w. Luminance is 0.2126 R + 0.7152 G + 0.0722 B.
- **FR-005** The output is the plain mix times (1 - Hybrid x m) plus the hybrid times (Hybrid x m).
- **FR-006** Each output channel MUST be limited to 0 to 1 (see Q2).
- **FR-007** The step, the state, out1 (the dominance map), the clock, Rate, Cells and Soft MUST be unchanged; Hybrid changes the view stage only.
- **FR-008** Bypass is unchanged: black on both outlets, alpha 1.
- **FR-009** The NumPy mirror (`view`) gains the same control, and a test covers FR-002 to FR-006.
- **FR-010** The reference doc, the helpfile (control list) and the notebook cell (`rivalry`) get the control in the same change.

### Non-functional

- **NF-001** One extra control and a few more operations per pixel in the view stage; the measured cost of the whole chain MUST stay under the 5 ms target (`P-cost-over`) at 1080p, and the view stage is measured again. Inferred small, not measured.
- **NF-002** The control follows the panel conventions (`vsynth-bpatcher`, widget roles); the panel's current layout is not otherwise changed.

## Success criteria

1. Hybrid 0 reproduces today's output exactly in the mirror (difference 0).
2. On the spike's two picture pairs at Hybrid 1, the mean color distance from the straight line between the two pictures is at least 0.04 (the spike measured 0.063 and 0.052 with the same formulas; the line distance is 0 for today's output).
3. At Hybrid 1 no channel leaves 0 to 1; the bench's GPU draw matches the mirror within the existing view-stage tolerance.
4. The module contract bench (`BENCH_MODULES=f_rivalry`) stays green.
5. Matt, live (his call, not mine to predict): the picture reads less like a composite than today. The stills cannot show it, because the spike found the patch edges still show.

## Edge cases

- Two gray or identical pictures: nothing to swap, the hybrid equals the plain mix.
- A point exactly at a tie (w = 0.5): m = 1, the full hybrid applies; one patched picture and one built-in: the same rule.
- Rivalry set high (one picture stuck): most points have w near 0 or 1, so the hybrid is almost invisible; Hybrid matters most in the blend and alternation ranges.
- Soft low: sharp edges leave a thin mixed zone; Soft high: a wide zone, a larger effect.
- Black picture (luma 0): the other picture's color is carried at no brightness; the result stays in range.
- Cells and render size: unchanged (the hybrid is computed per output pixel from the bilinear weight).

## Open questions

Recommendations, awaiting Matt.

- **Q0 Build the control, or leave it out (new).** Recommend leave it out and use the chain, with an optional mixed-zone mask outlet (Q0a: add the outlet, or only document the chain?). If Matt chooses to build, Q1 to Q8 below apply, and a mode menu (Color, Luminosity) is recommended over a single hard-coded operator.
- **Q1 Default.** Recommend 1.0 (the full hybrid, what the spike measured). 0 is today's look, available at one click; the module has no saved patches known and is not promoted. A default of 0 would hide the feature.
- **Q2 Range.** The spike's hybrid overshot (-0.14 to 1.19). Recommend a hard clamp of each channel at the end (simple, matches the outlet contract), not a soft limit. A soft limit is a later tweak if the clamp shows banding at the edges.
- **Q3 Control form.** Recommend a numbox next to Soft (a companion amount, `vsynth-bpatcher` widget roles), named Hybrid, message `hybrid`. A dial would need a primary-control slot, and the panel's row of dials is for the model (Rivalry, Adapt, Coupling, Noise, Balance).
- **Q4 Mixed-zone window.** Recommend the fixed 4 w (1 - w) (smooth, zero at the ends, one at a tie) and not an exposed control; the strength is Hybrid's job.
- **Q5 Which picture lends the luminance.** Recommend the leader (as spiked): brightness follows the picture that is winning, color shows the other through. The opposite (chroma follows the leader) is a one-line swap; a live look decides if the choice should be a switch. Not a control in v1.
- **Q6 Luminance weights.** Recommend 0.2126, 0.7152, 0.0722 (the same weights `f_fn`'s stimulus uses), not stated as a standard beyond that.
- **Q7 Keep the door open for 2b?** Recommend no second mode now. The spike found the frequency hybrid subtle on these pictures; add it later as a Hybrid mode menu only if wanted.
- **Q8 Notebook cell.** Recommend adding Hybrid to the `rivalry` cell (a ninth param is over the 8-control budget: replace `show` or fold `rate`). Awaiting Matt.

## Out of scope

The tired-winner fade (global dulling in the spike), the frequency hybrid, per-channel or per-band competition, a wave-direction outlet (try `f_vf_lk` on out1 first), a tensor outlet, N-way competition and stereo outputs (all in `ideas/rivalry_beyond_the_mask.md`).

## Gates

- `P-pattern-gen` (generators): the tripwire fired 2026-12-17 for the module; this changes a built module and fires nothing new.
- `P-cost-over`: touched only if the measured cost passes 5 ms; not expected (NF-001).
- No gate blocks this; it needs Matt's answers to Q1 to Q8 and then a plan and tasks.

## Sources

- Idea note: `ideas/rivalry_beyond_the_mask.md` (read and written 2026-12-18), and the spike `ideas/rivalry_hybrid_spike.py` (run 2026-12-18). Took: the formulas in FR-003 to FR-005 and the numbers in the success criteria. License: n/a (own work).
- `src/f_rivalry/codebox_view.gen`, `tests/modules/rivalry/rivalry_mirror.py`, `docs/f-reference/f_rivalry.md` (this repo, read 2026-12-18). Took: the existing view stage.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` (read 2026-12-18): overlap check.
- **Model memory, not checked:** that rivalry percepts include fused and piecemeal states, which motivates a hybrid in the mixed zone. No outside source opened; no code or constants taken.
