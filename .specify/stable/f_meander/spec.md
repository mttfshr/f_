# Spec: f_meander (a line that grows in the light and never crosses itself)

_Created: 2026-12-22 (Claude, with Matt in chat). **Status: all questions answered by Matt (D1 to D5); plan and tasks written the same day (`plan.md`, `tasks.md`).**_
_Idea note: `ideas/growing_line.md` (mechanism, tests, his first run). Drawing method: `ideas/beyond_pix.md`, "The shared point and line renderer". Not repeated here._

One closed line lengthens where a picture is bright and shortens where it is dark. It keeps its distance from itself, so it
folds instead of crossing. What it adds to the library is a line that is one object: it has an order, an inside and an outside.

## Seen so far

- Scratch patch in Max: "it's really great! yes it follow my image well" (Matt, live, 2026-12-22).
- No crossings in any offline run or in either of his runs (the patch counts them itself).
- Joints and crossings of the drawn line "looked clean" (Matt, live, 2026-12-22, zigzag patch).
- Speed, fixed script (his second run, read by Claude from the patch's log): 0.9 and 1.8 ms per growth step in the last two
  30 s windows, which reached 3,000 points. **Four earlier windows took 5.7 to 6.5 ms at 750 to 1,800 points, cause not
  known.** Frames averaged 16.7 to 17.8 ms throughout. The first version took 14 ms at 3,000.
- Not tried: 1080p, other frame shapes, two instances, long runs, the inside mask, a starved line's drift. (The last two were tested offline later the same day, below.)

## Offline tests of D2 and D3 (2026-12-22)

_Sonnet subagent, Node and Python; main runs repeated by Claude with the same numbers. Nothing in Max. Code and full results: `spike/offline_d2_d3/`._

- **Drift (D2) works.** After a cut the ring drifts to the light and regrows in 2 to 14 s when each light holds for 60 s (landscape, 3 seeds); before, it never did. No crossings, nothing outside. In full dark it sits still. Speed 0.1 frame heights per second, to be set by a look.
- **Method:** head for the nearest lit area with room for the ring, velocity smoothed. A well-lit line is unchanged. Drift is per growth step, so Speed scales it.
- **One limit missed as written:** "no point moves more per step than in the unmodified code" fails on three pictures (3.0 px against about 0.5), because there the old ring never grew at all. 3.0 px is the step's normal limit, reached on every picture where the line grows.
- **Bars were a weak test:** the old code met that limit too. Drift raises the time spent regrown from about 42% to 61%; the ring still gets carried into a corner and waits.
- **Mask (D3): use a triangle fan with parity**, one triangle per link from a fixed point. No wrong pixels and no flips at 500, 1,500 and 3,000 points. Taking the side of the nearest segment fails unless each pixel also knows the neighboring points.
- **Unproven in Max:** additive blending into a float32 capture with multisampling off. The mask's edge is hard, not soft.
- **Not tested:** readback delay, Speed other than 1, live pictures, mask on a shrinking line or at 1080p.

## Overlap check

- `f_gs` Maze, `f_ks`, `f_wc`: labyrinths as fields. A full frame of this line looks close to `f_gs` Maze (Claude's reading of
  stills); the growing, following and letting go do not.
- `f_engrave`, `f_tf_hatch`, `f_weave`: many strokes or a line pattern, recomputed per pixel. None keeps one line.
- `f_jam`: same family (a list on the CPU, drawn to a texture), for discs.
- jit.fx `ge.lineinterp`, `ge.randlines`: draw lines from an image; by their attributes neither keeps a line between frames.
  Vsynth: no growing line in its inventory (grep, 2026-12-22).

## User stories

### 1. A line that follows a picture (P1)
Patch a picture in; the line folds into its bright areas and lets go of the dark ones.
**Why**: this is what Matt approved.
**Verify**: test: the offline rules of the idea note (density bright to dark at least 3, no crossings, nothing outside) on moving pictures; manual: Matt looks with a live picture
- **Given** a bright shape that moves slowly, **then** the line stays at least 3 times denser inside it than outside.
- **Given** any picture and any control setting, **then** the line never crosses itself or leaves the frame.
- **Given** a picture that holds still, **then** the line keeps moving and does not freeze.

### 2. It does something with nothing patched (P1)
**Why**: a module that loads to a blank or frozen frame reads as broken.
**Verify**: manual: Matt loads it unconnected
- **Given** defaults and no inputs, **then** a line is growing within two seconds and is still moving after five minutes.
- **Given** a picture is patched in, **then** the line follows it instead, with no switch to set. Unplugging returns to the default.

### 3. It survives a cut (P1)
Today the line grows only into light it touches; when the light jumps, it shrinks to a small ring and waits.
**Why**: live pictures cut. Two of the five offline pictures failed for this reason.
**Verify**: test: the "bars" and "cut" pictures of the offline test, which fail today: the ring reaches the light if the light stays long enough, with no jump and no crossing; manual: Matt cuts between two pictures and judges the drift speed
- **Given** the bright area jumps elsewhere, **then** the line shrinks to a small ring, drifts slowly toward the light and grows
  when it arrives (D2). It never jumps, and it is visible the whole way.
- **Given** the light jumps again before the ring arrives, **then** the ring turns toward the new light, smoothly.
- **Given** a fully dark picture, **then** the line shrinks to its smallest ring and stays where it is, with no flicker.
- **Given** the light returns, **then** growth resumes.

### 4. Play it (P2)
Growth, Shrink, Spacing, Stiffness, Speed, Width and Level take it from slow coral to quick, loose loops.
**Verify**: test: every control at both ends of its range for several thousand steps, no crossing and no buzzing; manual: Matt plays it
- **Given** any control except Spacing changes, **then** the line keeps its shape and carries on.
- **Given** Speed 0, **then** the line holds still and stays visible.
- **Given** `restart`, **then** a small ring starts in the brightest part of the picture.

### 5. Use its inside (P2)
A closed line that never crosses has an inside. A second outlet shows it, so the line can cut between two pictures.
**Why**: no field labyrinth in the library guarantees one connected region (inferred), and it makes the module useful in a chain.
**Verify**: test: the mask against an exact inside test for a folded line; manual: Matt uses it to mix two pictures
- **Given** any line, **then** the mask is white inside, black outside, and its edge runs along the center of the line.
- **Given** a line folded tightly, **then** no region flips between inside and outside from frame to frame.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture (optional), read as brightness.
- **FR-002** Outlets, at the render size: 0 the line, white over black with a soft edge; 1 the inside mask (D3).
- **FR-003** Width and Spacing are shares of the frame height, so the look does not change with the render size. A change of
  frame shape starts over.
- **FR-004** The number of points is capped. At the cap the line stops lengthening, keeps moving, and the panel says so.
- **FR-005** The picture is read back from the GPU, so the line answers a frame or more late.
- **FR-006** Bypass outputs black on all outlets and stops the growth, so a bypassed module costs almost nothing.
- **FR-007** Two instances in one patch do not affect each other.
- **FR-008** Controls (first proposal; roles per the panel rules at plan time): Growth, Shrink, Spacing, Stiffness, Speed,
  Width, Level, Restart. The scratch patch's "show the picture behind" is left to a mixer downstream.
- **NF-001** Growth and drawing scripts together take at most 4 ms per frame at 2,000 points at Speed 1, and 3,000 points hold
  60 fps, in Max, in every 30 s window of a five-minute run.
- **NF-002** GPU cost at most 5 ms at 1080p (constitution, Constraint 7, heavy module).
- **NF-003** The line drawing is kept apart from the growth, so the other line ideas (3, 4 and 6 to 9 in `beyond_pix.md`) can reuse it.

## Edge cases

- High Speed runs several growth steps per frame, so its cost multiplies: cap it by measurement.
- Stiffness 1.0 buzzed offline; 0.5 was used live. A later test showed a packed line buzzes from about 0.32 up, so the control stops
  at 0.3 (Matt, 2026-12-27; tasks T006).
- Light that keeps jumping faster than the ring drifts: the ring stays small and wanders after it. This follows from D2 (Claude's reading).
- A white picture fills the frame and settles into a near-still maze: accepted, or Level can bring it back.
- A noisy picture: the readback is coarse, so grain should average out (not tested).
- Rendering stopped, then started: carries on, no burst of catch-up steps.

## Out of scope for v1

More than one line, open lines, dashes or color along the line, a vecfield push, a map of position along the line, output as
a vector file, a shared line module.

## Decided

- **D1** (Matt, 2026-12-22) The name is `f_meander`, panel name Meander. `f_grow` was too broad.
- **D2** (Matt, 2026-12-22) A line left in the dark slowly drifts; it does not restart at the brightest spot. Read here as
  drifting toward the light. The speed is set by a look; the `restart` message still starts at the brightest spot.
- **D3** (Matt, 2026-12-22) Two outlets: the line and the inside mask. The mask gets an offline test before the module is built.
- **D4** (Matt, 2026-12-22) With nothing patched, the picture is the two slowly orbiting lights of the scratch patch.
- **D5** (Matt, 2026-12-22) A fourth codebox-first exception, for a line grown by a script and drawn as a mesh (now in
  `constitution.md`), worded to cover the other line ideas.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator; this is one) and `G-menu` (needs a family). No row edited.

## Sources

- `ideas/growing_line.md` and `ideas/beyond_pix.md`, with their Sources lists. Took: mechanism, limits, measurements.
- Scratch work, local and gitignored: `scratch/lines/` (`grow.js`, `breathe.js`, `lz_lines.js`, `gl_max_side.js`, `growing_line.maxpat`, `growing_result_1.txt`, `growing_result_2.txt`). Ours.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md`, `docs/vsynth-reference/module-inventory.md` (grep), `.specify/constitution.md`, `.specify/stable/f_jam/spec.md` (form), read in part 2026-12-22. Took: conventions, overlap.
- Differential growth of a curve; nearest line by depth-tested cones and tents: from model memory, not checked.
