# Spec: f_jam (discs that jam, pushed by a vecfield)

_Created: 2026-12-21 (Claude, with Matt in chat). **Status: draft. Q1 to Q6 below are open; nothing is built beyond the two spike patches.** `f_jam` is a working name (Q1)._
_Idea note: `ideas/jammed_grains.md` (mechanism, refpage findings, spike results; not repeated here)._

About a thousand solid discs share the frame. A vecfield pushes them; they collide, wedge, hold and slip.
What it adds to the library is contact: pushed material that can stop itself.

## Seen so far

- Gravity patch: about 60 fps up to about 3,000 discs, then a sharp slowdown; some gravity angles are slower;
  turning drawing off changes nothing (Matt, live, 2026-12-21). So the physics is the limit (inferred).
- Field patch: asked whether the clump jams and slips in a way he would use, Matt answered "Yes, keep going"
  (2026-12-21). Frame rates with the field, and whether Flip Y was needed, were not reported.
- Not tried: collision threads, two instances, a moving or noisy field, frame shapes other than 16:9.

## Overlap check

- `f_particles`: 262,144 points ride a field, with no contact between them. For flow without jamming, use that.
- `f_sandpile`: avalanches on a grid, no bodies. `f_grain`: a stochastic film-like grain, unrelated despite the name.
- jit.fx: nothing found (idea note, 2026-12-21; not re-read for this spec).

## User stories

### 1. Push discs with a field (P1)
Patch any vecfield in; the discs move with it, crowd where it converges, jam, and slip when it changes.
**Why**: this is the behavior Matt approved in the spike.
**Verify**: test: force lookup against a known field, run offline; manual: Matt looks with `f_vf_vortex` and `f_vf_fluid`
- **Given** a vortex that pulls inward, **then** discs gather at its center as the preview shows it, not mirrored.
- **Given** a packed clump, **when** the center moves, **then** the clump breaks and follows.
- **Given** the field is unplugged, **then** its push stops and does not restart from a stale frame.

### 2. It does something with nothing patched (P1)
Gravity settles the discs into a pile, and turning gravity makes the pile avalanche.
**Why**: a module that loads to a still or empty frame reads as broken.
**Verify**: manual: Matt loads it unconnected
- **Given** defaults and no inputs, **then** discs fall and pile within a few seconds.
- **Given** Turn above 0, **then** the pile keeps slipping without input.

### 3. Set the material (P2)
Count, Fill, Size mix, Friction and Drag take it from loose balls to a stiff pack.
**Verify**: test: starting layouts have no overlaps and stay in frame, across the Count, Fill and Size mix ranges; manual: Matt looks
- **Given** a new Count, Fill or Size mix, **then** the discs restart in a fresh layout.
- **Given** Friction or Drag changed, **then** the discs keep their places.
- **Given** `restart`, **then** the discs return to a fresh layout, at rest.

### 4. Use the discs downstream (P2)
A second outlet other modules can read, not just a picture (Q3).
**Verify**: manual: Matt patches it into a module of his choice

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: vecfield (`f_vecfield_type.md`), optional.
- **FR-002** Outlet 0: discs over black, at the render size, round at any frame shape.
- **FR-003** The walls are the frame edges and follow the render shape. A shape change restarts the discs.
- **FR-004** The field is a force, so terminal speed comes from Push and Drag. It is read back from the GPU, so the
  push may arrive a frame or more late.
- **FR-005** Bypass outputs black and stops the physics, so a bypassed module costs almost nothing.
- **FR-006** Two instances in one patch do not touch or steer each other.
- **FR-007** Controls (first proposal; roles per the panel rules at plan time): Count, Fill, Size mix, Push, Drag,
  Friction, Gravity, Angle, Turn, Restart.
- **NF-001** Default Count holds 60 fps in a normal Vsynth patch. If cost is roughly linear in count, 3,000 discs fill
  a 16.7 ms frame and 1,000 take about a third of it (inferred, not measured). This is CPU time, which the GPU
  cost bench does not see.
- **NF-002** The part that turns positions, scales and colors into a texture is kept separable, for ideas 2 to 11 in
  `ideas/beyond_pix.md`.

## Edge cases

- Count raised past what the machine can hold: motion slows down; it must not lock Max up. Cap set by measurement.
- Fill too high for the starting layout: discs are made smaller, as in the spike, and the module says so.
- A very strong push: discs may squeeze through each other or a wall. Find the limit, then cap Push below it.
- Rendering stopped, then started: no burst of catch-up motion.

## Out of scope for v1

Pictures as walls (no route found for bodies to collide with a texture), shapes other than discs, density fed back
into the field, breakable links, 3D.

## Open questions (Matt)

- **Q1 Name.** Recommend `f_jam`: `f_grains` is one letter from `f_grain`.
- **Q2 Constitution.** This needs a third exception to codebox-first: contact between bodies, which a pix cannot
  compute, may use `jit.phys.*` with a script for the field lookup; compositing and bypass stay in pix codeboxes.
  Recommend yes, worded that narrowly.
- **Q3 Second outlet.** Recommend a nearest-disc map (each pixel holds its disc's center), so other modules can place
  marks on the discs. The alternatives are a density picture (also reachable by blurring outlet 0) or no second outlet.
- **Q4 Disc look.** Recommend flat gray per disc, as in the spike, with a Shade control from uniform white to mixed.
  Color from an input picture could come later.
- **Q5 Default Count.** Recommend 1,000, with 3,000 as the top of the control.
- **Q6 Unconnected behavior.** Recommend gravity on with a slow Turn when no field is patched, and gravity still
  available, at the user's setting, when one is.

## Sources

- `ideas/jammed_grains.md` and its Sources list (Max 9 refpages and the `jit.phys.multiple` help patch, Cycling '74). License: not checked. Took: attribute names and the matrix wiring pattern.
- `docs/f-reference/f_particles.md`, `f_vecfield_type.md`, `docs/max-reference/jit_gl_asyncread_architecture.md`, `.specify/constitution.md`, read in part 2026-12-21. Took: conventions.
- Terminal speed under linear drag, hexagonal ordering of equal discs: from model memory, not checked.
