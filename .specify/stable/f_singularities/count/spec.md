# Spec: f_singularities_count (working name, decision D1)

_Created: 2026-11-29 (Claude offline, with Matt)_
_Status: **MERGED into `f_singularities` 2026-11-29 (Matt: "merge it"), superseding D2** (a separate module with a pinned detector copy). Built as `f_singularities_count`, then its stages moved into `src/f_singularities/` as outlets 2 to 5; the separate module, demo, doc and helpfile were removed. Item 3 of `ideas/cores_next_steps.md`; `f_singularities` User Story 5. This folder is the decision and build record. **Later 2026-11-29 (Matt): count and rate are float outlets, went up and went down bangs (read back from the GPU through `jit.gl.asyncread` into `singularities_count.js`); D4, D6 and D7 below describe the earlier texture design and are superseded.** Where the text below says `f_singularities_count`, `src/f_singularities_count/` or outlets 0 to 3, read `f_singularities` and outlets 2 to 5._
_Origin: `ideas/field_object_bridge.md` section A ("what to do with a readout"), `ideas/f_defects_spike.md` (the per-step counts), `ideas/cores_next_steps.md` item 3, `docs/f-reference/f_singularities.md`._

## Clarifications

### Resolved with Matt (2026-11-29, chat)

- The count leaves as a **1x1 float32 texture** (not a CPU float message).
- **Events: both** a trigger pair and a smoothed rate.
- **v1 triggers mean "the count went up" and "the count went down"**, not births and deaths of individual cores. Per-mark births and deaths need the previous frame's mark texture and are a later, bigger module.
- Jitter (and so Jitter Tools) can be assumed present.

### What is already known (the evidence this spec rests on)

- The count differs by regime (`ideas/f_defects_spike.md`, per-step counts, NumPy, offline Claude): zero in phase turbulence, near constant when settled, changing on about 65% of steps by about 2 in defect turbulence (consistent with pair events). In dense fields a trigger stream is dense.
- `jit.fx.an.mean` is **not** a safe reducer: it averages texel pairs per stage and is inexact at odd stages (1080 and 1920 both hit one). Read in source 2026-11-29, not run: `docs/max-reference/jit_fx_vs_ideas.md`. Halving is exact in binary, so power-of-two sizes are exact and nothing else is guaranteed.
- A float32 sum of 0 and 1 values is exact up to 2^24 (16.7 million), far above any frame's core count.
- `f_singularities` outlet 1 (signed marks) and outlet 0 (marks) are **discs** of a user-set size, so their sum is not a core count (overlap, the 16-texel cap, Charge). The count has to come from the one-texel detector output, which `f_singularities` does not expose. This is why the module reads the **field**, not `f_singularities`' outlets (D2).
- The Vsynth convention: a control signal is a 1x1 float32 texture; an f_ control module sends the texture outlet first and may send a float second (`vsynth-bpatcher` skill, `references/signal-model.md`).

### Decided in Phase 0 (each is a gate in `tasks.md`; Claude's recommendation is stated, Matt decides)

- **D1 Name.** Recommend `f_singularities_count`: it sorts next to `f_singularities` and says what it does. Lesson of `f_singularities`: no physics words in the name. Alternatives: `f_core_tally`, `f_core_events`.
- **D2 Where it lives and what it reads.** Recommend a **separate module** that takes the same field input as `f_singularities` and runs its own copy of the detector (8 gathers per texel, no scatter), then reduces. Alternatives: (b) extra outlets on `f_singularities`, which makes every `f_singularities` user pay for the reduction, and `f_singularities` is stable; (c) reading `f_singularities`' disc outlets, rejected above (inexact).
- **D3 Reduction.** Recommend **block sums that sum, not average**, with out-of-range reads as 0: each stage sums a k by k block per output texel, so the count is an exact integer at any frame size. Fixed shape to decide: k = 2 (about 11 stages at 1080p) or k = 8 (4 stages, 64 reads per texel). Recommend k = 8 and a bench of both only if the cost row says it matters. The stage sizes depend on the render size, so they are driven from `width` and `height` Params (the `f_singularities` lesson: `dim` reads 1 in a live pix).
- **D4 Outlets.** Recommend four 1x1 float32 textures, all RGB equal to the value, alpha 1 (the `f_lfo` convention): out0 **count** (plus and minus together, scaled, D5), out1 **up** (1 on a frame where the count rose), out2 **down** (1 where it fell), out3 **rate** (smoothed activity). Plus and minus separately, and net charge, are left out of v1 and listed in Out of Scope.
- **D5 Count scaling.** The raw count is unbounded (0 to thousands). Recommend a `full_scale` Param (default 64): out0 = count / full_scale, not clamped, so a patch can drive a 0 to 1 control and a count above it still reads. A raw-count mode is the same module at `full_scale` 1.
- **D6 Events and smoothing.** Up and down are one-frame pulses (a `hold` Param in frames is a later option). `rate` is a one-pole of `abs(count change)` per frame, with the time constant in milliseconds from elapsed time, clamped like `f_lfo` (250 ms). Recommend this over counting frames, so the feel survives a drop in render rate (`signal-model.md`, "Time is counted in frames"). Trade-off: needs `dt` fed in as a Param each draw.
- **D7 State.** The previous count is one 1x1 float32 feedback loop (two `jit.gl.pix`, draw order is the frame of delay, `docs/max-reference/temporal_synthesis_architecture.md`). Consequence: the pulses lag the field by one frame. Say so in the doc. A reset (frame size change) clears it.
- **D8 Bypass.** Recommend the neutral on every outlet: all four black, alpha 1, declared as `("const", (0, 0, 0, 1), 1e-6)` in `BYPASS_EXPECT`.
- **D9 Menu category.** Held by `G-menu`; decide at Phase 3, with `f_singularities` (Adapters, provisional).

## User Stories

### User Story 1 (P1): defect density as a control signal

A performer patches `f_cgl` or `f_nematic` into `f_singularities_count` and out0 into a texture control input (a `vs_op2`, a dial's modulation inlet). The value follows how many cores the field has; it is constant in phase turbulence and busy in defect turbulence.

1. **Given** a field with N cores, **then** out0 = N / `full_scale` exactly (float32), at any frame size including odd ones.
2. **Given** a uniform field, **then** out0 = 0.

### User Story 2 (P1): the count went up, the count went down

1. **Given** the count rises from one frame to the next, **then** out1 = 1 for that frame and out2 = 0.
2. **Given** it falls, **then** out2 = 1 and out1 = 0. **Given** it is unchanged, both 0.
3. **Given** a birth and a death in the same frame, **then** both pulses stay 0 (known limit of the net-change reading, see Edge Cases).

### User Story 3 (P2): a smoothed rate

out3 follows how much the count is changing, smoothed, so it can drive a slow control from a busy field.

### User Story 4 (P3): the same count of any vecfield

The module reads any f_vecfield as `f_singularities` does (D2 of that spec).

## Functional Requirements

- **FR-001** One texture inlet, R and G read as a signed 2-vector with 0.5 = zero, as `f_singularities` (same encoding, same contract).
- **FR-002** The detector is the `f_singularities` detector (loop order, half-open crossing count, no `atan2`); the counts must equal `f_singularities`' marks, texel for texel, on the same input.
- **FR-003** Four outlets as D4, each a 1x1 float32 texture, RGB equal, alpha 1.
- **FR-004** The count is an exact integer sum at any frame size (D3).
- **FR-005** Up and down pulses come from the net change of the count against the previous frame (D7); the first frame after a reset or load pulses nothing.
- **FR-006** `rate` is smoothed with a time constant in ms (D6).
- **FR-007** Follows the render size; the input must be at the render size (as `f_singularities`).
- **FR-008** Bypass per D8.

## Success Criteria

- **SC-001** Tier 1: the summing reduction equals the plain sum for random 0 and 1 images at 256x256, 1080x1920 and several odd sizes (255x129, 1001x563, 1x7); the count equals `singularities_mirror.detect` counts on the saved spike states; the pulse logic matches a closed form over a scripted count sequence.
- **SC-002** Tier 2 (Max bench, Matt's go): GPU count equals the mirror exactly at those sizes (mismatch 0), pulses and rate match the mirror over a scripted input sequence, bypass is the neutral, and the cost is recorded (an upper bound at the bench floor, or resolved with the amplified method if the number matters).
- **SC-003** Tier 3 (Matt, live): out0 into something visible follows a changing field; the pulses and the rate behave sensibly in defect turbulence; the helpfile reads plainly.

## Edge Cases

- No cores: count 0, pulses 0, rate decays to 0.
- A frame with a birth and a death together: the net change is 0, so no pulse. Documented, not fixed (per-mark events are a later module).
- Exact zero vectors: undefined winding, same as `f_singularities`.
- Frame size change: the state resets; the first frame pulses nothing.
- A count above `full_scale`: out0 exceeds 1 (D5); nothing clamps it.
- Dense render-size input over-counts by up to 3% against the solver grid (nematic, scale 192): the count inherits that, as `f_singularities` does.

## Out of Scope (v1)

- Per-mark births and deaths, identity, tracking.
- Separate plus and minus counts, net charge (a second texture channel is the natural v1.1).
- A CPU float outlet (Matt chose the texture).
- A count of anything other than topological cores (the sibling reader, `P-cores-sibling-reader`).

## Provenance and verification state

Nothing built or run. The evidence above is the spike's NumPy per-step counts (offline Claude) and a read of Jitter Tools source (offline, inferred until run). Verification tiers: `.specify/f_singularities_count/tasks.md` T001.
