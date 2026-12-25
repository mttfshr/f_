# Spec: f_sandpile (working name; an Abelian sandpile generator)

_Created: 2026-12-17 (Claude, offline). **Status: recommendations accepted by Matt 2026-12-17; planned (`plan.md`, `tasks.md`); codeboxes benched (T004, T005); module built (T006, T007) and works in Max (Matt, live, 2026-12-17).**_
_Idea note: `ideas/sandpile.md`. Every choice here is Claude's proposal unless it says otherwise._

A grid of cells, each holding a number of grains. Grains are dropped on it. A cell with four or more
topples, giving one grain to each of its four side neighbors, which may topple in turn. Grains that
cross the edge are lost. A chain of topplings is an avalanche.

## What was asked for

Matt, chat 2026-12-17: the grid automaton `f_ca` first, then the sandpile. The idea note adds: an
image or map sets where grains fall.

## Overlap check (2026-12-17, offline)

- f_: nothing does this (`docs/f-reference/module-inventory.md`, text search). `f_ca` is the nearest:
  a fixed-grid automaton with a clock and reset, but its cells hold a state, not an amount that is
  passed on and conserved. `f_vf_ch` conserves a quantity but is a continuous flow that coarsens,
  without thresholds or avalanches. `f_rulerow` is one row.
- jit.fx: `conway` is Life only; `wake` and `slide` are per-pixel feedback (`docs/max-reference/jit_fx.md`,
  `jit_fx_vs_ideas.md`, `phenomena_survey` row: "nothing covers ... sandpiles").
- Vsynth: no hit for sandpile, sand pile, avalanche or topple in the installed package's 256 patchers
  (text search, not opened in Max).
- A chain of existing modules: none found. Inferred, not tried in Max.

## Offline numbers

A throwaway NumPy sandpile (not in the repo), 256 x 256, open edges. "Generation" means every
over-full cell topples once, all at the same time. "Rate" is grains dropped per generation over the
whole grid, at random places.

| Start: random 1 to 3, after 6000 generations | Rate 1 | 4 | 16 | 64 |
|---|---|---|---|---|
| Share of cells toppling | 0.05% | 10% | 33% | 76% |
| Mean grains per cell | 2.08 | 2.10 | 2.13 | 2.77 |

- Rate 1 is sparse events, 4 to 16 is busy, 64 is saturated (most of the grid firing all the time).
- From that start at rate 4 the grid was almost quiet at 1500 generations (0.15% toppling).
- A single pile on an empty grid: 20,000 grains took 17,000 generations to settle, 100,000 took
  99,000. Letting a cell topple as many times at once as it can (give `floor(z/4)` to each neighbor)
  took 3,800 and 20,500, and ended in the identical picture.

## User stories

### 1. Sand that keeps avalanching (P1)

The player drops the module in and sees a textured field of grain heights, with avalanches breaking
out and running across it.

**Why**: this is the module; the other stories shape it.

**Verify**: test: module bench against an integer reference; manual: Matt plays it

- **Given** nothing connected, **when** the module loads, **then** avalanches are visible within a few
  seconds.
- **Given** rain 0, **when** the running avalanches finish, **then** the picture holds still.
- **Given** speed 0, **then** the picture holds; raised, it continues from the same state.
- **Given** reset, **then** a new start replaces the grid and the trail.

### 2. The avalanches alone (P1)

A second outlet shows only what is toppling, with a fading trail.

**Why**: the events are the playable part, and a separate picture can drive color, warp or blend
modules.

**Verify**: test: module bench; manual: Matt patches it into another module

- **Given** a quiet grid, **then** the outlet is black.
- **Given** an avalanche, **then** its cells light and then fade at the trail's rate.

### 3. An image says where the sand falls (P2)

A patched texture weights the drops: bright areas get grains, black areas get none. Live video works.

**Why**: the idea's reason to exist in a Vsynth chain.

**Verify**: test: bench, drop counts per region follow brightness; manual: Matt with video

- **Given** a half-white, half-black texture, **then** drops land only in the white half, and
  avalanches can still run into the black half.
- **Given** nothing patched, **then** drops fall evenly.

### 4. One pile in the middle (P3)

All grains drop at the center of an empty grid, growing the symmetric fractal figure.

**Why**: the best-known sandpile picture, for one extra menu entry.

**Verify**: test: bench against the reference's stable pile; manual: Matt watches it grow

- **Given** Center and reset, **then** a figure with four-fold symmetry grows from the middle.
- **Given** the pile reaches the edges, **then** it keeps running and grains are lost there.

## Additions after the first live use (2026-12-17)

Matt, after trying the built module: "it feels incomplete", with textures driving things and control over
the automaton's behavior wanted; then "spec all three", and the area "confine[d] and mask[ed]" by a
texture. **Status: Q12 to Q16 accepted by Matt 2026-12-17; Q17 (lumps) chosen by Matt the same day; built the same day.** Stories 1 to 4 stand.

Offline mock-ups (throwaway NumPy, 256 x 144, not in the repo, not seen in Max): weighting the rain with an
image left no visible trace of it; a per-cell threshold image showed clearly in the heights; a one-way
wind turned avalanches into streaks; a 10% leak broke large avalanches into small sparks.

### User Story 5 - An image sets how much each cell holds (Priority: P1)

A patched texture raises the toppling threshold where it is bright, so the image appears in the sand
itself. A Depth control sets how much.

**Why**: the first image drive that stays visible.

**Verify**: test: bench against the reference; manual: Matt with a still and with video

- **Given** a running grid, **when** an image arrives or changes, **then** it shows in the heights at once.
- **Given** depth 0 or nothing patched, **then** the module behaves as before.
- **Given** avalanches running, **then** they cross both bright and dark areas.

**Changed before building (D17; Claude, 2026-12-17).** The design first written here (a cell topples at 4 plus up to 8, still
gives one grain per side, and its sand shifts with the threshold) does not do what this story says. The
sand above the threshold offset then behaves exactly like a plain sandpile, so avalanches ignore the image
and outlet 0 is the image added to the sand, which a blend module already does. Checked offline: the
time-averaged toppling rate showed no trace of the image. The earlier mock-up was this case.

Instead: a bright cell holds `k` times as much and topples in lumps: it waits for `4k`
grains, then gives `k` to each side (`k` from 1 to 3 by brightness times Depth). Offline, the image showed
in both the heights and the avalanches: bright areas fire about half as often as dark ones. When a cell's
`k` changes, its sand is scaled by the same ratio so a new image appears at once (inferred, to be shown by
the mirror).

### User Story 6 - A mask confines the pile (Priority: P1)

A patched texture marks where sand exists: bright areas are sandpile, dark areas are not.

**Why**: shapes the piece, and lets another source cut the pile out of the frame.

**Verify**: test: bench against the reference; manual: Matt with a shape and with a moving mask

- **Given** a mask, **then** dark areas are black on both outlets and receive no grains.
- **Given** an avalanche at the mask's edge, **then** grains sent into the dark are lost, as at the frame.
- **Given** a cell that is uncovered again, **then** it resumes with the sand it had.
- **Given** nothing patched, **then** the whole grid is sandpile.

### User Story 7 - Wind (Priority: P2)

Toppling sends more grains one way than the other. (Changed 2026-12-17, Matt: the Angle control is dropped; the direction comes only from the vecfield and Wind is
its strength. The lines below this one predate that.) A Strength and an Angle control set it for the whole
grid; a vecfield texture can set it per cell.

**Why**: changes the shape of avalanches from round to directed, and takes any ∇ module as a driver.

**Verify**: test: bench; grains conserved; manual: Matt sweeps angle and patches a vortex field

- **Given** strength 0 and nothing patched, **then** the module behaves as before.
- **Given** strength raised, **then** avalanches stretch toward the angle.
- **Given** a vecfield, **then** streaks follow it locally.

### User Story 8 - Leak (Priority: P2)

A control makes some grains vanish as they move.

**Why**: sets how far avalanches travel, from sheets across the grid to small sparks.

**Verify**: test: bench; loss rate against the control; manual: Matt sweeps it at low and high rain

- **Given** leak 0, **then** grains are lost only at edges and the mask.
- **Given** leak raised, **then** avalanches get smaller.

## Requirements

### Functional

- **FR-001** Cells hold whole grain counts. Toppling creates and destroys no grains inside the grid.
- **FR-002** Edges are open: grains that leave are gone. No wrap (see Edge cases).
- **FR-003** A cells control (cells across the width), square hard-edged cells; changing it restarts.
- **FR-004** A speed control in generations per second, 0 to 240, default 60, at most 4 per rendered
  frame. 0 holds. No generation is computed twice; a frame rate too low for the speed runs slower.
- **FR-005** A rain control, in grains per generation over the whole grid with an all-white map.
- **FR-018** A Decay control fades cells that have stopped toppling out of outlet 0; 0 (default) leaves them.
  A cell that has faded out starts over once with the Start choice's sand (below about 0.12, none lasts long
  enough). (Added 2026-12-17, Matt.)
- **FR-006** A Spread control: 0 drops every grain on the center cell, 1 anywhere, between inside a circle. Rain
  sets the total; a patched rain map weights drops at every setting. (Replaced the spread/center choice 2026-12-17,
  Matt; stories that say "Center" mean Spread 0.)
- **FR-007** A start choice: random near the busy state, empty, or level sand at 2 or 3 grains (times the lump
  size). Reset applies it. (Level starts added 2026-12-17, Matt: they give the straight branching.)
- **FR-008** Drops differ per cell and generation, with no visible repetition or structure, and must
  stay accurate at very small chances per cell (about 0.00006 at rate 4 on 256 x 256).
- **FR-009** Outlet 0 shows the grain count per cell as four grays (0 to 3 or more, 3 being
  white). Outlet 1 shows toppling cells with a fading trail set by a trail control.
- **FR-010** The grid does not depend on the render size; a render size change keeps the state.
- **FR-011** Bypass gives black; the sand keeps running underneath.
- **FR-012** Panel, menu, launcher, helpfile, reference doc and README rows per the library's
  conventions.
- **FR-013** A threshold texture and a Depth control. A cell has a lump size `k` of 1, 2 or 3, set by the
  texture's brightness times Depth. It topples when it holds `4k` grains, giving `k` to each side per `4k`.
  A change of `k` scales the cell's sand by the same ratio. Outlet 0 scales its grays to the largest lump
  in force.
- **FR-014** A mask texture: a cell below half brightness is outside the pile. It takes no drops, grains
  sent to it are lost, it keeps its sand unchanged, and it is black on both outlets.
- **FR-015** A vecfield inlet sets the wind's direction per cell; the Wind control (default 1) scales it. With no
  vecfield there is no wind. A toppling still
  sends out as many grains as the cell loses.
- **FR-016** A leak control: the chance that a moving grain is lost, curved so low values are fine.
- **FR-017** Every new input unpatched and every new control at zero gives the behavior of FR-001 to
  FR-012. FR-001 and FR-002 are relaxed only for leak, the mask and a threshold change.

### Non-functional

- Within Constitution Constraint 7's typical cost, 2 ms at 1080p, at the highest speed (benched: upper bound 2.2 ms at 256 cells, 5.3 ms at one
  cell per pixel).

## Success criteria

1. Matt finds it worth playing after a session with the finished panel.
2. With drops off, the grid matches an integer reference cell for cell, both during toppling and once
   stable.
3. Center mode's stable figure matches the reference for the same number of grains.
4. The cost budget passes.

No claim of a clean power law in avalanche sizes: that holds when each avalanche finishes before the
next grain drops, and this module keeps dropping (from model memory). Nothing measures avalanche sizes.

## Edge cases

- **Wrap would break it.** With no edge to lose grains, the total only grows and the grid ends up
  firing everywhere (inferred from conservation).
- **Too much rain** saturates the grid into flicker. The dial's top should reach it, not live there.
- **Black texture**: no drops, so the grid comes to rest. That is correct, not a fault.
- **Unpatched texture** reads black: drops fall evenly instead.
- **Dark images rain less.** Holding the total constant would need the image's average, which is not
  in scope.
- **One drop per cell per generation at most**, so Center needs its own amount at the one cell: all
  of the rain goes there as a whole number of grains.
- **Center pile height**: counts stay exact up to about 16 million grains in a float32 cell.
- **Fast flicker**: heavy rain alternates cells frame to frame.

## Precedent and feasibility

Inferred from reading; nothing built.

- The clock, counted reset, square cells and grid-sized float32 state are built in `f_ca`
  (`docs/f-reference/f_ca.md`). One channel holds the count, another the trail.
- A step reads five cells, fewer than `f_ca`'s Life step (nine). `f_ca`'s whole chain benched about
  1.2 ms at 256 cells, 1080p (upper bound, per its reference doc), so several steps per frame may fit
  the budget. Not measured.

## Decided

Matt, chat 2026-12-17: "Accept all", of the recommendations for Q1 to Q11.

- **D1 (Q1)** Its own module, not a rule in `f_ca`.
- **D2 (Q2)** Up to 4 generations per frame (speed 0 to 240), default 60.
- **D3 (Q3)** A cell topples as many times at once as it can (`floor(z/4)` to each neighbor).
- **D4 (Q4)** Drops continue while avalanches run.
- **D5 (Q5)** The texture weights where grains fall, live. Setting heights from an image is not in this
  version.
- **D6 (Q6)** Start: random heights averaging about 2.1 grains (default), or empty.
  _Changed by Claude at T002, for Matt to confirm: the average is 2.3. At 2.1 the grid took about 10 s to
  wake, against story 1's "within a few seconds"; 2.3 is active within a second and settles to the same
  level (about 2.25 at rain 4)._
- **D7 (Q7)** Rain 0 to 64 on a curved dial, default 4.
- **D8 (Q8)** Outlet 0 grays, outlet 1 topplings with a trail.
- **D9 (Q9)** The center pile is in the first version.
- **D10 (Q10)** 256 cells across by default, up to one per render pixel.
- **D11 (Q11)** The name is `f_sandpile`.

## Decided on the additions

Matt, chat 2026-12-17: "Accept all", of the recommendations for Q12 to Q16.

- **D12 (Q12)** Four optional inlets: rain, threshold, mask, wind (vecfield).
- **D13 (Q13)** A masked cell keeps its sand, frozen and hidden.
- **D14 (Q14)** Grains sent into the mask are lost.
- **D15 (Q15)** Wind strength is smooth, fractions of a grain decided at random.
- **D16 (Q16)** Build, measure, then decide if over 2 ms.

- **D17 (Q17)** The threshold image acts through lump toppling (story 5). Matt: "Use lumps".

## Out of scope

Avalanche size or count outlets and bangs (need readback), audio, other neighborhoods or thresholds,
wrap edges, color mapping, random (Manna) sandpiles.

## Sources

- Idea note: `ideas/sandpile.md`. Took: idea.
- The Abelian sandpile (Bak, Tang and Wiesenfeld; Dhar), self-organized criticality, order
  independence of toppling, the average height near 2.125 on a square grid: from model memory, not
  checked. The offline run above agrees on the height (2.10 to 2.13) and on one order-independence
  case.
- `f_ca` and `f_rulerow` (this repo): the clock, reset and grid pattern. Our own code.
- Installed Vsynth package, `~/Documents/Max 9/Packages/Vsynth`, text search 2026-12-17. Took: nothing.
- `docs/max-reference/jit_fx.md`, `jit_fx_vs_ideas.md`, `docs/f-reference/module-inventory.md` (this
  repo), searched 2026-12-17. Took: nothing.
