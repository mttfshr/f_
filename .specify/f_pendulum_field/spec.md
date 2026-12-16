# Spec: f_pendulum_field (a generator with a chaotic oscillator in every pixel)

_Created: 2026-12-15 (Claude, offline). **Status: draft, nothing built, run or seen in Max.**_
_Idea note: `ideas/pendulum_field.md` (split from `ideas/gap_area_module_ideas.md`). Matt chose it as the
first module to develop from the gap list on 2026-12-15 ("pendulum field"), and said new module
development outranks patching work. Every choice below is Claude's proposal unless it says Matt decided it._

A pattern generator in which each pixel holds a double pendulum. The pendulums start with slightly
different angles across the frame, so neighbors move together at first and then drift apart; the
distance over which they stay alike shrinks with time. A coupling dial links each pendulum to its
neighbors, so the image can run from independent chaotic cells to one synchronized sheet.

## Gate

`P-pattern-gen` (`.specify/gates.md`): its tripwire is "Matt wants another generator", which fired on
2026-12-15. The row is updated with a pointer here. Paused modules are not used as examples
(`CLAUDE.md`).

## Overlap check

Checked against `docs/f-reference/module-inventory.md` (per the docs; not re-read in full) and the gap
hub: no module holds per-pixel chaotic oscillator state. `f_ks`, `f_cgl`, `f_gs`, `f_nematic` are
self-sustaining generators whose state couples through neighbors; here the state is pointwise at zero
coupling, which is the gap cell the idea note names (self-sustaining by pointwise, `ideas/axis_placements.md`).
`f_particles` keeps per-element state but of moving points, not a fixed lattice. The sibling idea
`ideas/pendulum_lfo.md` (a 1x1 control source) is not part of this spec.

## Open for Matt (proposals, none decided)

- **Q1 Name.** `f_pendulum_field` (as the note) or something shorter.
- **Q2 First-version scope.** Proposed: stories 1 to 3. Story 4 (map inlet) and story 5 (extra
  outlet) are later phases that can be dropped, as in `f_bitfield`.
- **Q3 Time.** Real-time speed in steps per second (as `f_bitfield` D3), not per frame. Proposed.
- **Q4 What the pendulum parameters are.** Proposed: a fixed, equal-mass, equal-length double pendulum;
  no mass or length controls in the first version (they change the look little compared with the
  starting angles, inferred from model memory, not tried).

## User stories

### 1. See the divergence (P1)

The player drops the module in with nothing patched and sees a pattern that starts smooth, then breaks
into fine detail wherever neighboring pendulums separate. A `reset` restarts it from the starting angles.

**Verify**: manual: Matt watches it from load through a reset; it starts coherent and loses coherence over
seconds, and a reset reproduces the same opening.

**Acceptance Scenarios**:
1. **Given** the module with nothing connected, **When** it loads, **Then** a pattern is drawn at the render size.
2. **Given** the pattern has fully broken up, **When** `reset` is sent, **Then** the smooth opening returns.
3. **Given** two resets in a row with no parameter change, **Then** the openings match.

### 2. Choose how it is shown (P1)

The player picks a display: angle as hue, angular speed as luma, or the time each pendulum took to first
flip over (a known map of regular islands and chaotic regions, from model memory, not checked), plus a speed
and a spread for the starting angles.

**Verify**: manual: each view shows a different readout of the same run; `test:` a NumPy mirror of the
integrator and the flip-time rule (tier 1, per the verification tiers).

**Acceptance Scenarios**:
1. **Given** a running pattern, **When** the view changes, **Then** the state is not reset.
2. **Given** a larger spread, **When** reset, **Then** neighboring pixels start further apart.
3. **Given** a higher speed, **Then** the pattern evolves faster without changing its character.

### 3. Couple the neighbors (P1)

A coupling dial links each pendulum to its four neighbors. At 0 the pixels are independent; as it
rises the cells pull into step, forming domains; high values synchronize the frame.

**Verify**: manual: Matt sweeps the dial on a running pattern and sees the three regimes; `test:` mirror
check that coupling 0 gives independent runs.

**Acceptance Scenarios**:
1. **Given** coupling 0, **Then** every pixel runs the same rule independent of its neighbors.
2. **Given** a moderate coupling, **Then** patches of similar color form and persist.
3. **Given** a large coupling, **Then** the frame converges toward one state.

### 4. Set the starting angles from a picture (P2, can be dropped)

An optional texture inlet sets each pixel's starting angles, so a picture's structure is what goes
chaotic. Unconnected, the module uses its own gradient.

**Verify**: manual: connect video; the opening follows the picture.

**Acceptance Scenarios**:
1. **Given** a texture on the inlet, **When** reset, **Then** the opening follows it.
2. **Given** the inlet is unconnected, **Then** the module runs as in story 1.

### 5. Use it as a modulation source (P3, can be dropped)

A second outlet carries the state as a texture (angles and speeds), so a spatially varying, never
repeating modulation can drive other modules, which is the use the idea note names.

**Verify**: manual: patch outlet 1 into a modulation inlet (for example `f_lens` aberration mod) and see
it move.

**Acceptance Scenarios**:
1. **Given** outlet 1 is patched to a modulation inlet, **Then** the modulation varies across the frame and over time.

## Requirements

### Functional Requirements

- **FR-001**: The module MUST generate with nothing connected (dual-mode generator rules, `vsynth-bpatcher`).
- **FR-002**: Each pixel's state MUST persist from frame to frame and evolve by the double-pendulum equations.
- **FR-003**: `reset` MUST restore the opening reproducibly for a given spread and (if connected) input.
- **FR-004**: A coupling control MUST exist and at 0 MUST make pixels independent.
- **FR-005**: The view MUST change without resetting state.
- **FR-006**: Speed MUST be in steps per second, not per frame (Q3, proposal).
- **FR-007**: Bypass MUST pass the right thing on every outlet.
- **FR-008**: Outlets and inlets count from 0.

### Non-Functional Requirements

- **NF-001**: Holds 60 fps at the 1920 x 1080 render size with the first-version stories; measured by the bench (tier 2). Not yet estimated; the pointwise update reads no neighbors at coupling 0 (inferred).
- **NF-002**: Chaos amplifies float32 rounding, so a GPU run will not match a CPU mirror for long runs; the mirror test compares the first few steps and statistics (Lyapunov-like growth), not frames (inferred risk from the note).
- **NF-003**: The integrator MUST conserve energy well enough that numerical drift does not change the look over a minute (the criterion and its measurement are to be set in the plan).

## Success Criteria

1. Matt, live: story 1 starts coherent and breaks up over seconds, a reset reproduces the opening.
2. Matt, live: the coupling dial shows independent, domain and synchronized regimes.
3. Mirror and bench tests pass per the verification tiers (`.specify/constitution.md`).
4. It reads as a chaotic lattice, not as a stock noise or turbulence filter (judged live; the same risk the nematic into halftone run showed).

## Edge Cases

- Reset with spread 0: every pixel starts identical and stays identical at coupling 0 (a flat frame); allowed, and the minimum spread is not zero in the UI if that reads as broken (decide in the plan).
- Very high speed: the integration step MUST NOT blow up (clamp or substep; plan).
- Render size changes: state is at the render size or a fixed grid, resampled without a crash (plan; compare `f_gs`, `f_cgl`).
- Coupling with wraparound edges versus clamped edges: proposed periodic, as `f_gs`.
- Texture inlet unconnected, then connected: the opening follows only at the next reset.

## Sources

- Matt, chat 2026-12-15: the spitball rounds, the chain-test bias, the pick of this idea, and the priority call. Origin of the idea: `ideas/gap_area_module_ideas.md`, `ideas/pendulum_field.md`.
- Model memory, not checked: the double pendulum's chaotic behavior and the flip-time map; no source, constants or code were consulted. The equations of motion will be derived and checked against an independent integration in the mirror test, and recorded here when they are.
- `docs/f-reference/f_gs.md`, `f_particles.md` (read 2026-12-15, heads only), for the state and generator conventions. Took: structure of a state-holding generator, nothing else.
