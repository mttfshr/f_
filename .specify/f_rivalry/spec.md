# Spec: f_rivalry (working name; two pictures in competition)

_Created: 2026-12-17 (Claude, offline). **Status: recommendations accepted by Matt 2026-12-17; built, benched and looked at by Matt 2026-12-17 (`tasks.md` T001 to T012); text review and whole-chain cost open.**_
_Idea note: `ideas/rivalry.md` (gap-cell hub: `ideas/gap_area_module_ideas.md`). Every choice here is Claude's proposal unless it says otherwise. The mechanism is from model memory, not checked against a source (see Sources)._

Two pictures compete for each point of the frame. Where one wins, it shows and the other is hidden. The
winner tires (adapts), so after a while it loses to the other, which is now rested. The result is a
frame of patches that flip between the two pictures, with waves of dominance that spread across the
frame. One dial runs from a plain blend, through alternation, to one picture stuck on top.

## What was asked for

Matt, chat 2026-12-17: Rivalry is the next generator, picked from the candidates in the session that
read `ideas/` (a survey of three; the others were motion-driven excitable media and Developer). It
should run with nothing patched.

## Overlap check (2026-12-17, offline)

- f_: nothing does this (`docs/f-reference/module-inventory.md`, text search for rivalry, bistable,
  winner, inhibit: no hits). Nearest, and how each differs:
  - `f_dynamics`: per-pixel memory with attack and release, so one picture fades with itself. No
    second picture, no competition, no neighbor coupling.
  - `f_wc`: an excitatory-inhibitory field with neighbor coupling and a pulse inlet, but a fixed
    solver shown through a retinal map; it does not choose between two input pictures.
  - `f_ca`, Ising mode: spins that agree with their neighbors, with a field texture that pushes one
    way. No adaptation, so no flipping back. Domains do not travel.
  - `f_timemap`: holds frames; no competition.
- jit.fx and Vsynth: not searched beyond `docs/max-reference/jit_fx_vs_ideas.md`, where no row covers
  it. A chain would have to wire per-pixel adaptation, mutual inhibition, neighbor coupling and a
  threshold in one feedback loop; the idea note grades it "new (inferred)". Not tried in Max.
- `ideas/f_adapt.md` (concept) is the single-picture adaptation family; this spec does not build it.

## Decided

- **D1 (Matt, 2026-12-17)** Rivalry is the next generator.
- **D2 (Matt, 2026-12-17)** It runs with nothing patched.
- **D3 (Matt, 2026-12-17)** Every recommendation under Open questions is accepted ("Accept all"): four state
  values per cell (Q1); orthogonal gratings with a slow drift as the built-in pictures (Q2); smooth
  patch edges with a Softness dial (Q3); a two-population rate model, equation fixed in the plan after
  the mirror (Q4); 256 cells across, wrapped, bilinear draw (Q5); Patterns menu family (Q6); up to 4
  steps per frame (Q7); input luma scales its drive (Q8); dominance map on outlet 1 only (Q9);
  `f_rivalry` for now (Q10).

## User stories

### 1. It runs on its own (P1)

The player drops the module in with nothing connected and sees two built-in pictures in competition:
patches of one show over the other, flipping and spreading.

**Why**: every generator in the library draws on its own (Black, A = 1 only when bypassed or not yet
running). A first look must not need a patch.

**Verify**: manual: Matt loads it bare; test: module bench, output is not constant after N frames

- **Given** nothing connected, **when** the module loads, **then** both built-in pictures can be told
  apart and neither fills the frame.
- **Given** several seconds of running at default settings, **then** at least one patch has flipped.
- **Given** reset, **then** the competition restarts from a new random state.

### 2. A regime dial: blend, alternate, stuck (P1)

One dial (`rivalry`, working name) sets how strongly the pictures inhibit each other.

**Why**: this is the point of the module, a processor-like module with a bifurcation-style dial
(axes: regime dial; `ideas/axis_placements.md`).

**Verify**: test: the NumPy mirror shows three behaviors by the share of pixels flipping per second
(near zero at both ends, highest between); manual: Matt sweeps it

- **Given** the dial at 0, **then** the frame is a steady blend of both pictures, no flipping.
- **Given** a middle setting, **then** patches alternate and dominance spreads in waves.
- **Given** the dial at its top, **then** one picture holds the frame and flips only rarely (stuck).

### 3. Your own two pictures (P1)

Two texture inlets replace the built-in pictures. Each one's brightness also says how strongly it
competes at that point.

**Why**: the module is only a generator with its own pictures; with yours it is a mixer that makes the
two sources trade places.

**Verify**: manual: Matt patches two sources

- **Given** only inlet 0 patched, **then** it competes against the built-in picture B.
- **Given** both patched, **then** neither built-in picture shows.
- **Given** one picture brighter at a point, **then** it wins there more of the time (a stronger input
  wins more often, from model memory of the phenomenon; the mirror will show whether ours does).

### 4. Patch size and speed (P2)

A coupling dial sets how far a flip spreads before it stops (small speckle to wide waves); a rate dial
sets how fast the whole thing runs.

**Verify**: manual and mirror

- **Given** coupling 0, **then** every point flips alone and the frame is speckle.
- **Given** high coupling, **then** patches are large and edges travel.

### 5. A dominance map out (P3)

A second outlet carries which picture wins where (gray: A white, B black, blend gray), so it can steer
other modules (a mask, a warp amount).

**Verify**: manual

## Requirements

### Functional

- **FR-001** Inlet 0: picture A (texture, optional) and control messages. Inlet 1: picture B (texture,
  optional). Unpatched, each is a built-in picture (Q2).
- **FR-002** Per point, state is two dominance values (A and B) and two adaptation values, in one
  float32 RGBA texture, ping-ponged.
- **FR-003** Each step: A and B are driven by their input minus the other's dominance (mutual
  inhibition) minus their own adaptation plus neighbor average (coupling) plus noise; adaptation
  follows its own dominance slowly. Exact form is recommended in Q4.
- **FR-004** Dials: Rivalry (inhibition strength, the regime dial), Adaptation (strength of tiring),
  Coupling (neighbor spread), Noise, Rate (steps per second, independent of frame rate, 0 holds),
  Balance (bias toward A or B), Cells (grid across the width; see FR-008).
- **FR-005** Outlet 0 is the picture: B and A mixed per point by dominance. Outlet 1 is the dominance
  map (FR in story 5). Mix is smooth, not hard-edged (Q3).
- **FR-006** Reset reseeds the state with random small values, so the first flips differ each time.
- **FR-007** Random draws differ per cell and per step, from a hash, with no visible repetition
  (`noise()` fails silently in `jit.gl.pix`, per `ideas/f_ca.md` and the `jit-gen-codebox` skill; the
  hash is a histogram check on the real grid, as in `f_ca`).
- **FR-008** The state grid does not depend on the render size. A render size change keeps the state.
  The grid is capped at the render width.
- **FR-009** Bypass: both inlets absent is not bypass; bypass gives black, the state keeps running
  underneath (library convention: `bypass_gate` Param, never native `@bypass`).
- **FR-010** Panel, menu, launcher, helpfile, reference doc and README rows per library convention.
  Menu family: Patterns (decision for `G-menu` already on the table; Q6).

### Non-functional

- Within Constitution Constraint 7's typical cost, 2 ms at 1080p, whole-chain, default settings (not
  measured; inferred below).

## Success criteria

1. Matt finds the bare module worth watching for a minute and the dial worth sweeping.
2. The NumPy mirror shows the three behaviors in story 2 at the default Cells and Rate.
3. Codebox bench matches the mirror after N steps from the same seed (same-hash test as `f_ca`).
4. Cost at or under 2 ms upper bound at 1080p.

## Edge cases

- **Stuck at both ends.** At Rivalry 0 (no inhibition) and very high values nothing flips, by design.
  The default sits in the alternating range, so a bare module moves.
- **Both pictures identical or both black.** Dominance still flips but the output does not change.
  The dominance outlet still shows it.
- **Equal drive and zero noise** can freeze in a symmetric state; a tiny noise floor is always added.
- **Euler step too large** can make the state oscillate in a checkerboard (as the Ising half-step
  note in `f_ca`'s spec, same family of problem); the step is limited by the Rate cap (inferred; the
  mirror decides).
- **Coupling at the grid edge:** wrap by default; edge behavior shown by the mirror (Q5).
- **Rate high:** more than one step per frame is allowed up to a cap (Q7); never skip or double a step.
- **Unpatched inlet 1 with inlet 0 patched:** B stays the built-in picture, so the output is never
  just inlet 0.
- **Nothing flips** (Rivalry or Adaptation at an end): reset or raising Noise is the way back. No
  automatic reseed.

## Precedent and feasibility

Inferred from reading; nothing built.

- **Stepper and codebox pattern: `f_ca`.** Same needs: a hold and step clock independent of frame
  rate (FR-003 there), a hash for random draws, one float32 state texture ping-ponged, a cells
  control with a render-size-independent grid, and a draw stage that resizes to the output. This
  module is that pattern with a continuous update instead of a rule table (`docs/f-reference/f_ca.md`,
  not re-read for this draft).
- **Two texture inlets and two outlets:** `f_sandpile` has four inlets and two outlets with
  Black-A=1 fallbacks; the inlet table in `module-inventory.md` is the convention.
- **Cost (inferred, not measured).** The state step is one local pass (four neighbors) over a small
  grid. `f_ca` benched at 2.2 ms upper bound for one cell per pixel at 1080p
  (`HANDOFF.md`, `tests/logs/20261217-093529-bench.log`); the default grid here is far smaller
  (Q4: 256 across), so one step is expected well under that. The draw stage is two texture reads and a
  mix at 1080p. If Rate allows several steps per frame, cost is steps times one step. A sum of upper
  bounds counts if labeled inferred (Constraint 7).
- **Waves need coupling and enough steps per second.** Whether the default Rate and Coupling make
  visible traveling edges, not just speckle, is the main risk and what the mirror settles first.

## Open questions

Recommendations, all accepted by Matt 2026-12-17 (D3).

- **Q1 What is "dominance" per point?** Recommend four state values per cell: dominance A, dominance
  B, adaptation A, adaptation B (one RGBA float32 texture). A single winner-take-all variable is
  simpler but cannot show the blend end of the dial.
- **Q2 The built-in pictures.** Recommend two orthogonal gratings (A one color, B another) with a
  slow drift, since that is the classic stimulus and gives a clear visual read of who is winning. The
  alternative is two noise fields, which hides the patch edges. Colors and drift speed to be chosen
  at the bench, not here.
- **Q3 Edge of a patch.** Recommend a smooth mix (dominance difference through a smoothstep with a
  Softness dial), because hard edges would read as a second automaton next to `f_ca`. A hard-edge
  switch is a cheap later addition.
- **Q4 Update form.** Recommend a standard two-population rate model with one Euler step (activity
  eases toward a sigmoid of drive; adaptation eases toward activity), from model memory (Wilson-style
  rivalry models), checked by the mirror before any codebox is written. The exact equation goes in the
  plan, not here.
- **Q5 Default grid.** Recommend 256 cells across, aspect following the frame, wrapped edges. Smooth
  blending hides the cell size, so a coarser grid is acceptable. Bilinear read on the draw stage.
- **Q6 Menu family.** Recommend Patterns, as the placement note puts it with the solvers. The
  alternative, a family of two-input modules, does not exist (`G-menu`).
- **Q7 Steps per frame.** Recommend up to 4 per frame, set by Rate, with no skipped or doubled step.
- **Q8 Brightness as strength (story 3).** Recommend the input's luma scales its drive, linear,
  which is how the idea note and model memory describe stimulus strength. A switch to treat both
  pictures as equal strength regardless of brightness is cheap and can be added after a live look.
- **Q9 Second outlet.** Recommend dominance map on outlet 1 and nothing else in the first version;
  an adaptation outlet is possible later.
- **Q10 Name.** `f_rivalry` is a working name.

## Out of scope

Three or more pictures competing, per-picture adaptation rates, eye-specific stimulus modes,
motion-driven stimulus, audio, and any single-picture adaptation family (`ideas/f_adapt.md`).

## Gates

- `P-pattern-gen`: the tripwire (Matt wants another generator) fired 2026-12-17; row updated the same
  day.
- `G-menu`: any built module needs a family (Q6).
- `P-cost-over`: touched only if the measured cost passes 5 ms; not expected.

## Sources

- Idea note: `ideas/rivalry.md`, `ideas/gap_area_module_ideas.md`, `ideas/axis_placements.md`,
  `ideas/f_adapt.md` (read 2026-12-17). Took: idea. License: n/a (own notes).
- `.specify/f_ca/spec.md` and `.specify/f_sandpile/spec.md` (this repo): structure, the clock, hash
  and inlet conventions. Took: pattern.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx_vs_ideas.md`: overlap check.
- **Model memory, not checked:** binocular rivalry and dominance waves, Levelt's propositions (stronger
  stimulus dominates more often), two-population mutual-inhibition models with slow adaptation and
  noise. Described in this note's own words from recollection; none looked up. No source code or
  constants taken.
