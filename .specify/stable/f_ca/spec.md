# Spec: f_ca (working name; a generator of grid automata)

_Created: 2026-12-17 (Claude, offline). **Status: built. Life, Ising and forest fire built (T006 to T011) and work in Max (Matt, live, 2026-12-17); closed out (T012 to T015); helpfile look fine (Matt, live, 2026-12-17).**_
_Idea note: `ideas/f_ca.md`. Its one-row thread is built as `f_rulerow` and is not part of this spec.
Every choice here is Claude's proposal unless it says otherwise._

A grid of cells, each in one of a few states, all updated from their neighbors once per generation.
One module with a rule menu.

## What was asked for

Matt, chat 2026-12-17: go further with cellular automata; work on this module first, then the sandpile
(`ideas/sandpile.md`).

## Overlap check

- `jit.fx` `conway`: Life only, on or off from an input's luminance, merged with its own feedback
  (`docs/max-reference/jit_fx.md`, `jit_fx_vs_ideas.md` `f_ca` row: partial).
- No automaton in `docs/vsynth-reference/module-inventory.md` or `vocabulary.md` (text search,
  2026-12-17; Vsynth patchers not opened).
- f_: `f_rulerow` is the one-row automaton. `f_gs` and `f_ks` are continuous pattern generators.

## Decided

- **D1 (Matt, 2026-12-17)** The grid automaton comes before the sandpile.
- **D2 (Matt, 2026-12-17)** Every recommendation under Open questions is accepted ("Accept"): Life
  family and Ising, then forest fire, river last (Q1); white on black with the trail on outlet 1 (Q2);
  five presets (Q3); 256 cells (Q4); seed at reset only (Q5); shared dials with changing labels (Q6);
  `f_ca` for now (Q7); one generation per frame at most (Q8).

## User stories

### 1. Life that leaves a picture (P1)

The player drops the module in and sees Life running: live cells, plus a trail that fades where cells
have been.

**Why**: the trail turns an on/off automaton into a graded moving image, which is what sets it apart
from `conway`.

**Verify**: test: module bench against an integer reference; manual: Matt plays it in a Vsynth chain

- **Given** nothing connected, **when** the module loads, **then** a random start runs.
- **Given** speed 0, **then** the picture holds; raised, it continues from the same generation.
- **Given** reset, **then** a new start replaces the grid and the trail.
- **Given** a long run that has settled, **when** birth noise is above 0, **then** new activity appears.

### 2. Other Life-family rules (P2)

A preset picks which neighbor counts give birth and which keep a cell alive.

**Why**: large change in behavior for almost no extra design.

**Verify**: test: module bench, every preset against the reference

- **Given** a running grid, **when** the preset changes, **then** the grid is kept and the new rule
  applies from the next generation.

### 3. Ising: one temperature dial (P3)

Spins that form large domains when cold, flickering fractal patches near the critical temperature and
noise when hot. A field control, which a texture can set per cell, pushes toward one spin.

**Why**: continuous and playable, and a patched image can shape it.

**Verify**: test: bench statistics at low, critical and high temperature; manual: Matt sweeps it

- **Given** low temperature from a random start, **then** domains grow over time.
- **Given** temperature at the critical value (about 2.269), **then** patches of many sizes flicker.
- **Given** a half-dark, half-light field texture, **then** each half settles toward its own spin.

### 4. Forest fire (P4)

Empty, tree, burning. Trees grow at random, lightning lights them at random, fire spreads to
neighbors.

**Verify**: manual: Matt plays the growth and lightning controls

- **Given** lightning 0, **then** the forest fills and nothing burns.
- **Given** a burning cell beside a tree, **then** the fire reaches it in a later generation.

### 5. River growth (P5, can be dropped)

Channels grow from sparse sources and are shaded by distance along the channel. It only accretes, and
its trail outlet carries distance. Scenarios to be written if it is kept (Q1).

**Verify**: none yet

## Requirements

### Functional

- **FR-001** A rule menu. Switching rules restarts the grid, except between Life-family presets.
- **FR-002** A cells control (cells across the width); cells are square and hard-edged. Changing it
  restarts.
- **FR-003** A speed control in generations per second, independent of frame rate, at most one per
  frame. 0 holds. No generation is skipped or computed twice.
- **FR-004** Seed: random at a set density, or a texture thresholded per cell. Reset clears and seeds.
- **FR-005** Edge: wrap (default) or off beyond the edges.
- **FR-006** Outlet 0 is the cell picture. Outlet 1 is the trail: full where a cell is on, fading
  after it goes off at a rate set by the Trail control. A separate Decay control (added 2026-12-17,
  Matt) fades cells that stay as they are on outlet 0.
- **FR-007** Random draws differ per cell and per generation, with no visible repetition or
  structure.
- **FR-008** The grid does not depend on the render size; a render size change keeps the state.
- **FR-009** Bypass gives black; the automaton keeps running underneath.
- **FR-010** Panel shows only the controls the selected rule uses, or marks the unused ones (Q6).
- **FR-011** Panel, menu, launcher, helpfile, reference doc and README rows per the library's
  conventions.

### Non-functional

- Within Constitution Constraint 7's typical cost, 2 ms at 1080p (not measured).

## Success criteria

1. Matt finds it worth playing after a session with the finished panel.
2. Deterministic rules match an integer reference cell for cell after 1000 generations.
3. Ising domain behavior at three temperatures matches the reference's statistics.
4. The cost budget passes.

## Edge cases

- **Everything dies** (Life, Seeds-like presets, forest fire with no growth): reset or birth noise is
  the way back. No automatic reseed.
- **Ising updated all at once is wrong.** Neighbors that flip together oscillate in checkerboards. The
  two checkerboard halves have to update in turn, so one generation is two half steps (from model
  memory; inferred, to be shown by the reference). The idea note does not say this.
- **Random draws** are per cell from a hash; `noise()` fails silently in `jit.gl.pix`
  (`ideas/f_ca.md`, `jit-gen-codebox`). The hash needs a histogram check on the real grid.
- **More cells than pixels**: cap at the render width.
- **Unpatched seed texture** reads black: fall back to random.
- **Very fast flicker**: full-frame alternation is possible with some rules and settings.

## Precedent and feasibility

Inferred from reading; nothing built.

- The hold and step loop, square cells, seed and spark handling are built in `f_rulerow`
  (`docs/f-reference/f_rulerow.md`), here over a grid instead of one row and its history.
- State fits one float32 texture: cell state, trail and a counter in separate channels.

## Open questions

- **Q1 Which rules in the first version?** Recommend Life family and Ising (stories 1 to 3). Forest
  fire second; river last and possibly its own module, since its rules share little with the others.
- **Q2 Default look.** Recommend white cells on black with the trail available on outlet 1. The
  alternative is outlet 0 showing cells over their trail in gray.
- **Q3 Life-family presets.** Recommend a short menu: Life, HighLife, Day & Night, Seeds, Maze (rule
  sets from model memory, not checked). Typed birth/survive rules are out of scope.
- **Q4 Default grid.** Recommend 256 cells across.
- **Q5 Texture while running.** Recommend seeding only at reset. Injecting live cells from video every
  generation is a stronger, different effect; recommend adding it as an `inject` amount if wanted.
- **Q6 Per-rule controls.** Recommend two shared "rule A / rule B" dials with labels that change with
  the rule, if the panel machinery allows it (not checked); otherwise fixed dials.
- **Q7 Name.** `f_ca` is a working name.
- **Q8 More than one generation per frame?** Recommend no for the first version.

## Out of scope

The sandpile, the one-row automata, typed rules, neighborhoods wider than one cell, audio.

## Sources

- Idea note: `ideas/f_ca.md`. Took: idea.
- webgpgpu, at 5997061, through the idea note's summary (`games/lesson_11_game_of_life`, `lesson_13`,
  `lesson_17b`, `lesson_17c`, `lesson_23_ising`); 11, 17b and 23 opened in part, the rest not. License: GPLv3 per
  `docs/provenance.md`. Took: idea (the rule list, the trail beside the cells). No code or constants;
  to be compared with our code before the first commit.
  Compared 2026-12-17 (Claude, offline; Life, Life-trail and Ising pages): their Ising updates every cell
  at once with a fixed temperature and counts the cell itself; their trail is a decayed neighbor
  average. Ours updates in two halves, has a temperature and field, and keeps a per-cell trail. Shared
  only the standard rules. No code or constants taken.
- Life and its family rules, checkerboard updating for Ising, the critical temperature: from model
  memory, not checked.
- `docs/max-reference/jit_fx.md`, `jit_fx_vs_ideas.md` (this repo), read in part 2026-12-17. Took:
  nothing.
