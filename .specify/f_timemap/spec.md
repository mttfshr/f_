# Feature Specification: f_timemap

**Created**: 2026-12-06
**Status**: Draft. Nothing built. Name, frame count, outlets and clock decided (Matt, 2026-12-06); other defaults are not.
**Origin**: gate `P-wavetable-clip`; `ideas/touchdesigner_gap_survey.md` item 1.

A processor that keeps the last N frames of its input and lets each pixel choose how far back
to read: slit scan and time displacement.

**Overlap.** `jit.fx.tp.delay` and `vs_frame_delay` delay the whole picture by one amount
(per the docs and, for `tp.delay`, its source). No f_ module does a per-pixel read.
Stock `jit.fx.tp.warp` does one from a map input, with no depth, offset, freeze or reset, and it
wraps oldest to newest (source read 2026-12-06, not run; plan.md, task T001).
`ideas/f_texture_sampler.md` and `ideas/f_loop_to_cycle.md` share the stored frames.

**Probe** (Matt, live, 2026-12-06; `scratch/timemap_probe/`, gitignored): a 3D-texture ring
read per pixel works from a `.jxs` shader; a `jit.gl.pix` read did not (one attempt, cause not
looked at).

---

## User Stories

### User Story 1 - Slit scan from a ramp texture (P1)

_Changed 2026-12-06 (Matt): the ramp is patched into inlet 1; the "no cords" wording and acceptance 1 and 3 below are superseded by FR-004._

Patch a moving source in and see time spread across the picture.

**Why**: the smallest useful module.
**Independent test**: one source, no other cords.
**Verify**: manual: moving footage, X and Y ramps
**Acceptance**:
1. **Given** no map is patched and the ramp is X, **When** the source moves, **Then** the left edge is current and the right edge is Depth frames old.
2. **Given** Depth is 0, **Then** the output matches the input.
3. **Given** the ramp is switched to Y, **Then** the spread runs top to bottom.

### User Story 2 - Time map from a texture (P1)

A second inlet sets the delay per pixel.

**Why**: the reason to build it rather than a fixed slit scan.
**Independent test**: patch a gradient, then noise or a shape.
**Verify**: test: tests/modules/timemap/bench_timemap.py (constant and ramp maps against known frames) | manual: noise map
**Acceptance**:
1. **Given** a map of 0, **Then** the current frame is shown; **Given** 1, **Then** the frame Depth back is shown.
2. **Given** the map is unpatched, **Then** it reads 0 everywhere.

### User Story 3 - Freeze and Offset (P2)

Hold the stored frames and move through them.

**Why**: turns the ring into a clip that can be scanned.
**Independent test**: freeze, then move Offset.
**Verify**: manual: freeze, sweep Offset
**Acceptance**:
1. **Given** Freeze is on, **When** the source changes, **Then** the output does not.
2. **Given** Freeze is on, **When** Offset moves, **Then** the picture moves through stored time.

---

## Requirements

### Functional

- **FR-001**: Inlet 0 takes a picture; inlet 1 takes an optional time map (0 to 1, red channel).
- **FR-002**: The module MUST hold the 121 most recent input frames (delay 0 to 120), one per incoming frame.
- **FR-003**: Delay per pixel is Offset + map x Depth, in frames, clamped to the stored range. It never wraps from oldest to newest.
- **FR-004**: The time map comes from inlet 1 only; unpatched it reads 0 (Offset alone delays). No built-in ramps (Matt, 2026-12-06, live; replaces the Map menu).
- **FR-005**: Interp on blends neighboring frames; off reads whole frames.
- **FR-006**: Freeze stops writing. Reset clears the stored frames.
- **FR-007**: Bypass passes inlet 0 through (constitution and plan.md convention).
- **FR-008**: Frames not yet written (after load, Reset or a size change) MUST NOT show garbage; the delay is limited to the frames written.
- **FR-009**: Output follows the render size.

### Non-functional

- **NF-001**: At or under 2 ms at 1080p, default settings (Constraint 7).
- **NF-002**: Stored frames are 8-bit. At 1080p, 121 frames is about 1 GB (arithmetic, not measured).
- **NF-003**: Two instances in one patch do not share or disturb each other's frames.

## Success Criteria

1. US1 works within a minute of loading, with one source cord.
2. The bench shows the read matching known frames for constant and ramp maps.
3. NF-001 is met on a cost bench.

## Edge Cases

- Input size changes: the stored frames restart (FR-008).
- No input: black, no console errors.
- Map outside 0 to 1: clamped.
- float32 input (including vecfields): stored as 8-bit; vecfield use is not supported.

## Out of scope

Triggered record, slots, loop points, rate and direction (`f_texture_sampler`); multiple
fixed taps; feedback into the ring; audio.

## Decisions (Matt, 2026-12-06)

1. **Name:** `f_timemap`.
2. **Frames:** fixed at 60; no Frames control in the first version.
3. **Outlets:** one.
4. **Clock:** one stored frame per incoming frame, so delay time follows the source's frame rate.

_2026-12-06, later (Matt): Depth to 120, so 121 frames, replacing decision 2. Offset also 0 to 120, Depth default 60._

## For the plan

- Verify first: that two instances and a size change behave, and the cost at 1080p.
- The read is a `.jxs` shader under the constitution's second codebox-first exception.
