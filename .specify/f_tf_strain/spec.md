# Spec: f_tf_strain (a tensor from any flow: where it stretches and squeezes)

_Created: 2026-12-24 (Claude, offline, on Matt's "let's do all 4 suggestions"). **Status: D1 to D8 decided. Matt saw the Phase 0 stills on 2026-12-24 and said "Build it with Average". Build record: `tasks.md`.**_
_Backlog entries: `f_tf_jacobian` and `f_tf_motion` in `ideas/f_tf_backlog.md`. This spec covers both. Hub: `ideas/f_tensorfield.md`._

Dye dropped in a moving fluid is drawn out into threads. The direction it is drawn out, and how strongly, is the strain of
the flow. This module reads that from any vecfield and puts it out as a tensor, so the hatching, glyph and blur modules can
draw marks that follow a flow's stretch instead of a picture's edges. It shows the stretch at this instant, so it doesn't trace the
dye's threads, which are stretch added up over time (Phase 0 stills).

## Why

- Apart from `f_nematic`, every tensor in the library starts as picture edges (`f_tf_tensormap`).
- Many modules now put out a vecfield: `f_vf_fluid`, `f_vf_lbm`, `f_vf_lk`, `f_rt`, `f_gs`, `f_cgl`, `f_crack`, `f_branch`, `f_rain`, the vortex modules (`docs/f-reference/module-inventory.md`). One module opens the tensor family to all of them.
- **It needs a tensor.** Stretch along a line has no sign, and pure turning has none at all. Neither can be written as a vector.

## Checked so far (offline NumPy, Claude, 2026-12-24, `spike/spec_math_check.py`)

The backlog left one question open: strain can be negative (squeezing), and the raw tensor format can't hold that. The
"Outlet format" below answers it. On 200,000 random gradients:

- the result is always a valid tensor (smaller eigenvalue never below 0) and directionality stays within 0 to 1;
- marks line up with the direction of greatest stretch, to rounding error;
- turning the whole flow turns the tensor with it and changes nothing else;
- pure turning gives zero; pure spreading or gathering gives strength with no direction; a shear gives 45 degrees.

**Not tested:** any real flow, any picture, Max. Whether the result looks new is the Phase 0 question.

## Phase 0 stills (offline, Claude, 2026-12-24; **accepted by Matt the same day: "Build it with Average"**)

`spike/strain_stills.py` ran the `f_vf_fluid` and `f_rt` mirrors and drew their strain with the hatch and glyph mirrors, next to
two controls: hatching along the picture's edges, and hatching along the flow itself. Sheets are local, in
`scratch/experiments/tf_strain/` (`fluid_sheet.png`, `rt_sheet.png`). Stills only, one moment of each flow, not camera motion.

- **Different from both controls (Claude's eye):** lines fan out from points and meet in three-way junctions, and the swirls' rings are gone.
- **It doesn't show the flow.** Neither the dye's shape nor the direction of movement can be read from it.
- **Directionality is stuck at 1 for these solvers.** A flow that neither spreads nor gathers always gives 1: the 5th percentile was 1.00 on fluid and 0.95 on `f_rt`. Every glyph would be a needle.
- **Averaging nearby readings frees it** (2% of the frame height each way): the 5th percentile falls to 0.89 on fluid and 0.29 on `f_rt`, and strokes break into grain where directions disagree. **Proposed:** an Average control, as `f_tf_tensormap` has `radius`. Accepted (D7).
- **Strain fills the frame on fluid:** 96% of it drew, against 59% to 65% for the controls. Floor matters more than expected.
- **Settled in D8:** producers don't agree on units. `f_rt` and `f_vf_fieldmap` use the same length both ways; `f_vf_fluid` works in a square stretched to the frame. FR-005 can't hold for both on a wide frame without a choice. The fluid still used a square frame to avoid this.

## Overlap check

- `f_tf_tensormap` on a flow shown as a picture: finds edges in the flow's speed, not stretch. **This is the control in Phase 0.**
- `f_vf_vorticity`: uses spin to push a field; no tensor, no stretch.
- `f_vf_streak`, `f_vf_glow`: follow the flow's own direction. Strain points across or along it, and is zero where the flow is even.
- `f_caustic`: uses spreading and gathering only (`ideas/f_tensorfield.md`, "Beyond the vecfield consumers").
- jit.fx: none puts out a tensor texture (`docs/max-reference/jit_fx_vs_ideas.md`, `f_nematic` row).

## User stories

### 1. Draw the stretch of a flow (P1)
**Why**: a look nothing in the library makes now, from sources already built.
**Independent test**: `f_vf_fluid` into this module into `f_tf_hatch`.
**Verify**: test: known flows (shear, stretch, turning, spreading) against exact answers; manual: Matt looks at fluid and `f_rt` through hatch and glyph
- **Given** a flow that slides past itself, **then** strokes lie along the direction it stretches.
- **Given** a flow that only turns, or moves evenly, **then** the tensor is zero and nothing is drawn.
- **Given** Axis set to Squeeze, **then** the marks turn 90 degrees.

### 2. Play it by moving (P1)
**Why**: a performer's movement becomes the structure every renderer draws.
**Independent test**: a camera into `f_vf_lk` into this module into `f_tf_smooth` into `f_tf_hatch`.
**Verify**: manual: Matt moves in front of the camera
- **Given** a moving arm, **then** marks appear where the motion changes and fade when it stops.
- **Given** a still scene, **then** no marks from noise at the default Floor.

### 3. Spreading and spin as pictures (P2)
**Why**: worked out from the same readings, and useful as mattes.
**Verify**: test: signed values on known flows; manual: Matt feeds one to a color map
- **Given** a flow that spreads, **then** outlet 2 is above mid gray; gathering is below.
- **Given** a flow that turns, **then** outlet 3 leaves mid gray, opposite ways for opposite turns.

## Outlet format

`p` is half the spreading (the average of the two stretches) and `d` is half their difference.

- **Strength** (the tensor's trace) is `|p| + d`. **Directionality** (coherence) is `d / (|p| + d)`.
- The strongest eigenvector is the direction of greatest **squeeze**, so consumers, which draw at 90 degrees to it, draw along the **stretch**. `f_nematic` uses the same convention.
- **Lost on purpose:** the tensor can't say whether an area spreads or gathers. Outlet 2 does.

## Requirements

- **FR-001** Inlet 0: a vecfield (required) and messages.
- **FR-002** Outlets, float32 at the render size: 0 raw tensor and 1 packed tensor (`docs/f-reference/f_tensor_type.md`); 2 spreading and 3 spin, each gray with 0.5 as zero.
- **FR-003** Spreading and spin are never packed as R and G of one texture: that would read as a vecfield.
- **FR-004** Controls: Gain; Size (how far apart the readings are taken, as a fraction of frame height); Average (how far neighboring readings are averaged, as a fraction of frame height; 0 is off); Floor (hides weak strain); Axis (Stretch or Squeeze); Bypass.
- **FR-005** A round flow gives a round result at any frame shape, for a source that follows `f_vecfield_type.md` (D8). `f_vf_fieldmap` had this wrong until 2026-12-22.
- **FR-006** Gain and Floor change strength only, never direction or directionality.
- **FR-007** Outlets 0 and 1 agree with each other. Outlet 0 is not clipped at 1.
- **FR-008** Unconnected gives neutral on every outlet, with no phantom tensor (`f_tensor_type.md`, rule 5).
- **FR-009** Bypass gives neutral on every outlet.
- **NF-001** At most 2 ms at 1080p (constitution, Constraint 7, typical). Not measured; accepted without timing (Matt, 2026-12-24; `tasks.md` T006).

## Success criteria

1. **Phase 0, before any build:** offline stills of `f_vf_fluid` and `f_rt` flows, drawn by the hatch and glyph mirrors, next to the control. Matt says whether they look different enough. If not, stop here.
2. Known flows match their exact answers within the bench tolerance.
3. Strain from a 256-square solver shows no grid at 1080p at the default Size.
4. Matt keeps it in a live patch with at least one renderer.

## Edge cases

- **Coarse solvers:** fluid runs at 256 square and is scaled up, so readings one pixel apart would show its grid. Size exists for this.
- **Frame edges:** readings must not wrap to the other side (`G-edge-wrap`).
- **Clipped vecfields:** producers limit long vectors, which leaves false strain at the edge of the limited area. Documented: turn the producer's Gain down.
- **Vectors that flip:** `f_crack` outlet 1 flips across a crack, which reads as strong strain there. May be a feature.
- **Still areas in `f_tf_aniso_blur`:** a zero tensor gets its plain round blur, not a sharp picture (`docs/f-reference/f_tf_aniso_blur.md`).

## Out of scope for v1

Strain added up over time; motion confidence from `f_vf_lk` outlet 1 as a second inlet; strain of a picture warp (`f_tf_metric` in the backlog); ridges of a picture (`f_tf_hessian`).

## Decided

Matt, 2026-12-24, on Claude's proposals: "Accept all four".

- **D1 Name.** `f_tf_strain`, panel name Strain. The backlog's `f_tf_jacobian` names the math, not the result.
- **D2 One module for flows and camera motion**, not a separate `f_tf_motion`.
- **D3 Four outlets.** Drop 2 and 3 if you want it lean.
- **D4 Marks follow the stretch** by default.
- **D5 Panel:** Axis menu on top; Gain and Size as dials; Floor as a number box.
- **D6 Phase 0 can stop it.** If the stills don't look new, it isn't built. Passed 2026-12-24.
- **D7 Average**, a third dial (Matt, 2026-12-24, "Build it with Average").
- **D8 Units** (Matt, 2026-12-24): follow the contract, no setting. `plan.md`, ADR-3.

## Gates touched

None cleared. `P-cost-over` only if NF-001 fails. A README row and menu entry come with the build.

## Sources

- Idea notes: `ideas/f_tf_backlog.md`, `ideas/f_tensorfield.md`, `ideas/f_tf_research.md`. Ours. Took: idea, conventions.
- `docs/f-reference/f_tensor_type.md`, `f_vecfield_type.md`, `f_nematic.md`, `f_vf_lk.md`, `f_vf_fieldmap.md`, `f_tf_aniso_blur.md`; the glyph, hatch and aniso_blur codeboxes, read 2026-12-24. Ours. Took: conventions, frame-shape fix, how consumers gate.
- Strain rate as the symmetric part of a velocity gradient: from model memory, not checked. The strength and directionality encoding was worked out here; no source consulted that we know of.
