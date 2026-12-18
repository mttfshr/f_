# Spec: f_excitable (working name; a stimulus-driven excitable medium)

_Created: 2026-12-17 (Claude, offline). **Status: recommendations accepted by Matt 2026-12-17 (D1, D2); plan and tasks written; nothing built.**_
_Idea notes: `ideas/f_excitable.md`, `ideas/excitable_motion.md`. Evidence: `ideas/f_excitable_spike.md` (NumPy only, 2026-12-17; every number below is from it unless it says otherwise). Kinetics are from model memory, not checked against a source (see Sources)._

A medium that rests until it is kicked. A texture, or the motion in a video, kicks it; each kick launches a
sharp wave that travels, collides with other waves and annihilates, and leaves a refractory tail behind it.
Slow movers shed rings; fast movers drag a V-shaped wake. With nothing moving, the frame goes still.

## What was asked for

Matt, chat 2026-12-17: build the stimulus-driven version recommended by the spike, not an autonomous spiral
generator.

## Overlap check (2026-12-17, offline, from the spike)

- `f_cgl`, `f_wc`: unforced, they make spirals of the same kind. What differs: a true rest state (an `f_cgl`
  field has no rest; two colliding rings here return the field to rest) and a threshold response to a kick
  (the `f_wc` mirror gave a small smooth bump, no travelling front; one setting, one kick size).
- `f_gs`: same explicit stepper and grid, different reaction, no stimulus inlet. A sibling reusing its
  pipeline, not a regime of it.
- `f_ca` forest fire: the discrete cousin; not compared.
- `f_wave_field`: takes a force texture but has no threshold or refractory period.

## Decided

- **D1 (Matt, 2026-12-17)** Build the stimulus-driven module.
- **D2 (Matt, 2026-12-17)** "Accept all": every recommendation Q1 to Q8 below is accepted.

## User stories

### 1. Move something, get waves (P1)
A video or animated texture on the stimulus inlet launches waves where it changes.
**Verify**: manual (Matt, synthetic and real clip); mirror (disc at 0.5, 2 and 6 texels per frame gives rings, a wedge and a V wake)
- **Given** a moving shape slower than the front, **then** rings radiate from it.
- **Given** a shape faster than the front, **then** a V-shaped wake with a dark tail follows it.
- **Given** a still picture, **then** nothing is launched after the first frame (the difference is zero).

### 2. It rests, or stays alive by choice (P1)
A `life` menu: Reactive (rests when nothing moves), Seeded (a spiral pair from reset), Noise (slow random kicks).
**Verify**: mirror (Seeded persisted in 16 of 16 spike runs; Noise sustained in the spike runs listed there)
- **Given** Reactive and no stimulus, **then** the field goes to rest and stays there.
- **Given** Seeded, **then** a spiral pair runs until reset.

### 3. Excitability and recovery (P2)
`excitability` (FHN `a`, about 0.45 to 0.7) from "spirals die" to "spirals live"; `recovery` (`eps`, 0.01 to 0.1) sets the tail length and rotation period.
**Verify**: mirror sweep; manual

### 4. Bare module (P1)
With nothing patched it shows the Seeded spiral pair, not black (library convention).

### 5. Outlets (P3)
Outlet 0 the wave picture (`u`); outlet 1 the recovery variable `v` (gray), for masks and warps.

## Requirements

### Functional
- **FR-001** Inlet 0: control messages and the draw bang. Inlet 1: stimulus texture (optional).
- **FR-002** State `u`, `v` in one float32 RG texture, ping-ponged, periodic edges, clamped to the model's range every step.
- **FR-003** Step: forward Euler, 5-point Laplacian on `u` only, FitzHugh-Nagumo kinetics, `h` 1, `dt = rate x 0.2` (0.8 of the diffusion limit), fixed 8 substeps per frame, state grid at the frame's aspect, about 230,400 texels (the `f_gs` grid), upsampled to the render size.
- **FR-004** Stimulus: once per frame, `u += gain x stim`, `stim` the absolute difference of the luma of this frame and the previous (held) frame, below a floor; `u` capped at its excited level. A `mode` menu: Difference (motion) or Level (the texture's luma is the kick, for a still picture).
- **FR-005** Dials: `excitability`, `recovery`, `rate` (0 holds), `gain` (also the motion threshold: low gain ignores small changes), `floor`, `life` (menu), `noise` (kick rate, Noise only). `reset` and `bypass` (library convention; outlet 0 black, outlet 1 neutral, solver keeps running).
- **FR-006** Hash-based kicks per cell (no `noise()`; histogram check on the real grid, as in `f_ca`).
- **FR-007** Panel, menu (PDE or Patterns family, Q6), launcher, helpfile, reference doc, README row, demo stub row, credits.

### Non-functional
- Cost: Constraint 7 (2 ms typical, 5 ms heavy), whole chain, 1080p. Not measured. Inferred from `f_gs` (at most 0.316 ms per substep at 640 x 360): the 8 substeps at most 2.5 ms, plus a stimulus pass and the encode (`f_gs` at most 2.5 ms to 1080p), so about 5 ms by upper bounds, a ceiling not an estimate. Never simulate at 1080p (inferred about 6 ms for 8 substeps).

## Success criteria
1. Mirror reproduces the spike's three disc behaviors and the keep-alive table at the shipped constants.
2. Codebox bench equals the mirror from the same seed.
3. Matt watches it with a real clip and finds the response readable.
4. Cost with its upper bounds stated; target at or under 5 ms whole chain.

## Edge cases
- **Front speed is a stepper limit** (about 0.2 texels per substep, 1.7 per frame at 8 substeps): a fast subject always lands in the V-wake regime. A `substeps` choice of 4, 8, 16 is Q4.
- **Textured moving background:** Difference exceeds the floor on 39% of cells in the spike (drifting smooth texture), so low `gain` or a higher `floor` is needed; real camera noise needs the floor too (not tested).
- **`excitability` below about 0.45** makes the rest state unstable and the whole medium oscillates: clamp the dial's range.
- **`recovery` below about 0.01:** no sustained spiral in the spike; clamp.
- **State clamp** needed: kicks on excited cells could otherwise blow the step.
- **First frame:** no previous frame, so no kick.
- **Stimulus size** differs from the grid: sample bilinearly at the grid.

## Open questions (recommendations, all accepted by Matt 2026-12-17, D2)
- **Q1 Kinetics.** FitzHugh-Nagumo (`eps` 0.08, `a` 0.5, `b` 0.8 defaults); Barkley later as a sharper regime, if wanted.
- **Q2 Stimulus.** Plain frame difference now; `f_vf_lk` magnitude not used (no gain in the spike on synthetic input). Real-clip check is Matt's; an optional vecfield-magnitude inlet is later.
- **Q3 Keep-alive.** `life` menu as above; default Seeded when nothing is patched, Reactive when the stimulus inlet is connected.
- **Q4 Substeps.** Fixed 8, `rate` scales `dt`; a 4/8/16 `speed` menu later if the V-wake regime is too dominant.
- **Q5 Edges.** Periodic only (as `f_gs`); reflecting walls (busier, extra spirals) a later option.
- **Q6 Menu home.** PDE (`G-menu`) beside `f_gs`.
- **Q7 Outlet 1.** The recovery variable `v`, gray; a wavefront mask later.
- **Q8 Grid.** The `f_gs` grid (about 230,400 texels, frame aspect).

## Sources
- Idea notes and spike above. FitzHugh-Nagumo kinetics and the stimulus idea: model memory, not checked. VisualPDE preset constants: not used (the spike found the Spirals preset oscillatory).
