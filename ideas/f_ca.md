---
theme: simulation
status: built
checked: 2026-12-17
summary: Discrete cellular automata generator with a rule menu (Life, Ising, forest fire, river network), plus one-row automata as a second thread. The one-row thread is built as f_rulerow; the grid module is built as f_ca (no river rule).
axes: emergent, matter, field
---

# f_ca — discrete cellular automata generator (working name)

_History: ⚪ concept only. Drafted 2026-10-23 from the webgpgpu mining run
(`webgpgpu-ideas-1`). Not specced, not tried in Max._

## Concept

`f_` has continuous pattern generators (`f_ks`, and `f_wc` once built) but no
discrete-state automaton. One generator with a rule menu, rather than one module
per rule (the library's general-tool taste):

- **Life** (`games/lesson_11_game_of_life`): 8-neighbour count, birth/survival.
  The web version also writes cell change (mature, newborn, died) into a tile id
  so the same texture drives a palette, and keeps a diffusing trail channel
  (0.95-decayed five-cell average maxed with the live bit) that leaves a fading
  wake around dead regions (`lesson_17b`). A rare spontaneous birth keeps it
  from dying out.
- **Ising / Metropolis** (`lesson_23_ising`): spins in {-1,1}, von Neumann
  neighbour sum, acceptance `r = 1/(1+exp(q))` compared against a per-texel
  random. One temperature dial sweeps from large aligned domains, through
  flickering fractal boundaries at the critical point, to salt noise.
- **Forest fire** (`lesson_13_forest_fire`): trees grow on a rare random event,
  fire is a countdown, spread probability proportional to burning neighbours;
  gives a slow self-organising front rather than chaos.
- **River / growth network** (`games/lesson_17c_marching_boxes_hello_world`, omp draft
  50, folded in 2026-10-27): fronts spread from sparse source cells. A cell becomes
  river when exactly one cardinal neighbour is river and fewer than two diagonals are;
  overcrowded river cells are culled. A distance counter rides the channel (grows 1/256
  per cell along it, capped by neighbouring rivers) and alpha tags sinks versus sources,
  so age along the channel is legible as shading. The output is dendritic channel
  structure, a self-organising line network that no vecfield solver produces (fluid
  advects, it does not accrete). Eight texture taps per cell per step, no readback;
  plain codebox arithmetic. Rule dials: seed count, cull threshold, 1-neighbour versus
  diagonal gate mix, growth rate. Unlike the other rules it only accretes (nothing
  dies except by the cull) and needs no per-frame randomness, only the source seeds;
  the distance channel is the scalar outlet. The web render maps distance to per-cell
  water-shade glyphs, which is the same technique as the marching-glyph idea in
  `webgpgpu_small_maybes.md` item 2; a glyph look would reuse that atlas.
- Other dendrite-growth variants exist in `lesson_12_*` (four files); not examined by
  the run, so treat as unknown. Check whether any of them is a different growth rule
  (for example diffusion-limited) before adding a second growth entry.

## What f_ has today

No cellular-automaton, Ising or percolation module anywhere in the inventory or the
ideas index. Closest: `f_ks` (continuous chaos), `f_vf_lbm` (a grid solver with a
fixed internal resolution, a useful architectural precedent).

## Proposed shape

- Signature: optional seed texture -> texture (cell render) + scalar (trail or age),
  temporal.
- Rule menu: Life, Ising, Forest fire, River (growth network). Dials common to all:
  steps per frame, seed density, reset; per rule: birth/survive preset, temperature
  and field bias, growth/ignition/spread probabilities, trail diffusion.
- Internal low-resolution grid with nearest upsampling (the `f_vf_lbm` 192x108
  pattern); one-bit state at render resolution is brittle.
- State as float32 on the usual feedback pattern; the web's 8-bit packing
  (tile id in red, state in green, trail in blue) is not needed.
- **Per-frame randomness** is what the stochastic rules need. The web library keeps
  a persistent noise texture that a small chaotic map advances every frame. In
  GenExpr the safe route is the sin-hash seeded by a per-frame time uniform;
  `noise()` is a known silent failure. A shared noise helper also serves `f_wc`
  (see `f_wc_from_webgpgpu.md`).

## Tier-1 checks (exact)

- Life: a glider translates (1,1) every 4 steps; a block and a beehive are fixed
  points; NumPy mirror matches state bit for bit from a fixed seed.
- Ising: the sweep should show the Onsager transition at T_c = 2/ln(1+sqrt 2)
  ~ 2.269 (J = k_B = 1). **The omp draft wrote this as `1/ln(2+sqrt 2)`, which is
  0.81, not 2.269; the verifier missed it.** Use the corrected form.
- Forest fire: front speed and the critical ignition probability against the known
  percolation regime.
- Trail channel equals the 0.95 recurrence exactly.
- River: NumPy BFS from the source set; the distance counter must equal graph distance
  after N steps, capped by neighbour maxes. Cull rule and growth gate checked against a
  scalar reference on a fixed seed.

## Risks and open questions

- Life is a known quantity and may read as retro; the distinctive part of the web
  source is the companion channels (age, diffusing trail), which turn a binary CA
  into a graded temporal image.
- A fresh random stream every frame is an architecture risk shared by all stochastic
  rules; acceptance randomness needs a well-behaved hash or the dynamics freeze
  wrongly. Histogram-check the hash on the actual sample grid.
- Multi-state rules multiply the testing surface per rule variant.
- River: the neighbour-count gates sit at exact thresholds and may flicker between
  frames; the 1/256 distance step is fine in float32. The draft's priority within its
  unit was 4, and nothing about whether it looks good has been checked.
- Compare with `f_vf_lbm` before deciding the internal grid and the steps-per-frame
  budget.

**Built (2026-12-17).** The grid module is `f_ca` (`docs/f-reference/f_ca.md`): the five Life-family
rules, Ising and forest fire, with a trail outlet; Matt saw each work. The River rule is not built.

## Fluid coupling for the River rule (parked 2026-10-27)

Discussed with Matt as a possible partner for the fluid modules; **parked**, not
planned. The live fluid work is `f_vf_ch.md` and `f_vf_stamp.md`. What was
worked out, for when it is picked up:

- **Flow-direction vecfield outlet (my inference, not in the draft).** Each new
  river cell has one cardinal river neighbour, its parent, so a flow direction
  along the channel comes for free. As a second outlet in the `f_vecfield`
  contract it would drive `f_vf_fluid`'s force inlet with existing modules.
  Holds only if the distance counter is strictly monotone along a channel; the
  junction capping may break that. The mirror will say.
- **Gravity-driven alternative using existing modules:** `f_tf_tensormap` on the
  river texture into `f_tf_axisflow` with its angle set to gravity gives flow
  along each channel by the component of gravity along it, fading where a
  channel runs across gravity.
- **River as dye:** distance texture as `f_vf_advect`'s source with Fluid's
  vecfield; works today, no feedback into the flow.
- **River as `f_vf_lbm` mask (inverted):** `f_vf_lbm` box-averages the mask into
  its fixed 192 x 108 grid, so a river grid of that size maps one cell to one
  cell. One-cell channels are too thin for bounce-back walls; needs a width
  control. A mask that **grows during a run is untested** in the LBM.
- **Closing the loop (fluid biases growth)** needs a one-frame feedback cycle
  across modules; untested.
- Edge handling: wrap, to avoid a seam against Fluid's periodic domain.

## Rule-number automata (2026-12-16, a second thread; not specced or built)

_Claude, from a chat with Matt about what else is like `f_bitfield`; Matt asked for it written up.
Offline; nothing built or rendered._

**Gist.** One row of on / off cells makes the next: each new cell depends on the three above it. There
are eight such neighborhoods, so the whole program is one byte, a number from 0 to 255. The screen
scrolls through the history, newest row at one edge. It is the most bitfield-like of the automata
here: the instrument is dialing through rules. Unlike the rule menu above, the picture is time laid
out down the frame.

**What to expect (from model memory, not checked).** Many rules die out or repeat simply. Some, such
as 90, draw nested triangles; 30 looks random; 110 has moving structures that collide.

**Possible controls.** Rule number, cells, rows per second, seed (single cell, random, or one row of a
patched texture, so live video starts the history), reset, and edge wrap. A texture could also pick
the rule per column (inferred).

**Composition.** Changing the rule on slow time leaves each section on screen as it scrolls past, so
the frame shows the form of the piece (inferred). This is the bytebeat point in `bytebeat_video.md`.

**Differences from bitfield.** It needs feedback (the usual pix loop: shift the history one row,
compute the new one), so a moment cannot be computed directly from a counter. Rules built from XOR
alone, such as 90, are the exception and could be drawn statelessly.

**Module question.** One generator beside the rule-menu one, or a `rule number` entry in it? Claude's
lean is separate: the state is one row plus history, not a whole grid stepped each frame.

**Overlap.** `jit.fx` `conway` is Life only. No rule-number automaton found in the module inventory,
`jit_fx.md`, `jit_fx_vs_ideas.md` or Vsynth patcher names (text searches). No grade changes. Gate:
`P-pattern-gen`.

**Built (2026-12-16).** As `f_rulerow`, its own module (`docs/f-reference/f_rulerow.md`). The rule
per column from a texture was not built.

**From the spec (2026-12-16).** `.specify/stable/f_rulerow/spec.md` (draft). A subagent's offline script
(256 cells, wrap) adds to the above:

- Rule 90 from a single cell goes empty after 128 rows at 256 cells, less than a 16:9 screen (144).
  Odd widths 255 and 257 stayed alive.
- A blank screen can be permanent: every even rule keeps an empty row empty.
- "XOR rules could be drawn statelessly" is too broad (inferred): only one fixed rule from a simple
  seed on an unbounded row.

## Related

`f_ks`, `f_vf_lbm`, `f_wc` (noise source), `f_vf_seeds` (placement, not cells),
`webgpgpu_small_maybes.md` (marching-glyph render for the River look).

## Provenance

webgpgpu at 5997061, omp run `webgpgpu-ideas-1`, 2026-10-23. Source drafts in
`f_omp_runs/webgpgpu-ideas-1/ideas_draft/`: 45, 46, 49, 13 (Life, Ising,
Life with age trail, stochastic multi-state family), 50 (river growth network, folded
in 2026-10-27; the draft had recorded no overlap) and the persistent-noise
utility in `SUGGESTIONS.md`. Verified by subagents against the lesson files and
the f_ inventory; the Ising critical-temperature expression was wrong in the
draft and is corrected above.

- Rule-number (elementary) automata, Wolfram's numbering and the behavior of rules 30, 90 and 110:
  from model memory, not checked (2026-12-16). Took: idea.

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

Discrete cellular automata generator with a rule menu (Life,
Ising, forest fire, river growth network). No automaton exists in f_ today; needs a
per-frame random source (the river rule does not).
