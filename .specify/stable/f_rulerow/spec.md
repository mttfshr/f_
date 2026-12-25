# Spec: f_rulerow (working name; a generator that draws one-row automata)

_Created: 2026-12-16 (Claude, offline). **Status: built 2026-12-16 and seen in Max by Matt (`tasks.md`).**_
_Idea note: `ideas/f_ca.md`, section "Rule-number automata". The Life / Ising / forest fire / river
rule menu in the rest of that note is not part of this spec. Every choice here is Claude's proposal
unless it says otherwise._

A row of on / off cells makes the next row: each new cell depends on the three above it (left, self,
right). There are eight such neighborhoods, so the whole program is one number, 0 to 255. The screen
scrolls through the history, so a change of rule stays visible as a section.

## What was asked for

From the conversation with Matt, as relayed when this spec was requested:

- A rule number 0-255 is the whole program; each row is made from the one above.
- The screen scrolls its history, so changes of rule stay visible as sections.
- Likely controls (not settled): rule, cells, rows per second, seed (single cell, random, or a row of a
  patched texture), reset, edge wrap. Possibly a texture picking the rule per column.
- Matt's point for bytebeat, applied here: one line should build a whole screen, and that screen over
  time (`ideas/bytebeat_video.md`, "Slow time and a hierarchical counter").

## Overlap check

Per the idea note (text searches, not re-run here): no rule-number automaton in the module inventory,
`jit_fx.md`, `jit_fx_vs_ideas.md` or Vsynth patcher names; `jit.fx` `conway` is Life only. Nearest in
f_, from `module-inventory.md`:

- `f_bitfield`: exact small-integer patterns, stateless. It cannot do this: a row here depends on the
  rows before it.
- `f_wavetable`: a stripe generator reading a drawn table.
- `f_weave`: a grid of marks, not an automaton.

## Decided

- **D1 (Matt, 2026-12-16)** A spec is to be written for this. Nothing else is decided, including
  whether it is its own module (open question Q1; since settled, D2).
- **D2 (Matt, 2026-12-16)** Every recommendation under Open questions is accepted as the starting
  point ("Yes, plan both"), to be revisited once it is running: own module (Q1); newest row at the
  bottom (Q2); rows scroll in after a reset (Q3); one row per frame at most (Q4); a spark control, no
  automatic reseed (Q5); changing cells restarts (Q6); rule 30 at 256 cells (Q7); texture seed reads
  the middle row at reset and spark (Q8); story 6 stays last and droppable (Q9); white on black (Q10).
- **D3 (Matt, 2026-12-16)** Spark **flips** the middle cell of the newest row instead of switching it on.
  With wrap, a solid row (all off or all on) stays solid under every rule, so sweeping the rule dial leaves a
  black, white or striped screen (seen by Matt in Max); switching a cell on cannot restart a white row.
- **D4 (Claude, 2026-12-16, following D3; Matt to confirm)** With the texture seed, spark flips the cells where
  the sampled row is light (the spec had said OR them in, which cannot restart a solid white row).

## User stories

### 1. Dial a rule (P1)

The player drops the module in, sees a history scrolling with nothing patched, and dials the rule
number, the cell size and the speed.

**Why**: this is the instrument; everything else adds to it.

**Verify**: test: module bench against an integer reference; manual: Matt plays it in a Vsynth chain

- **Given** nothing is connected, **when** the module loads, **then** rows appear and scroll.
- **Given** rule 90 and a single starting cell, **then** the rows drawn before the figure reaches the
  side edges form nested triangles.
- **Given** speed 0, **then** the picture holds; **when** speed is raised, **then** it continues from
  the same row.

### 2. Rule changes leave sections (P1)

The player changes the rule while it runs. Rows already drawn stay as they are; new rows follow the
new rule, starting from the last row drawn.

**Why**: it is what makes the frame show the form of a piece, not one pattern.

**Verify**: test: temporal bench, rule changed mid-run; manual: Matt switches rules live

- **Given** a running history, **when** the rule changes, **then** no earlier row changes and the
  screen is not cleared.
- **Given** slow modulation of the rule, **then** the screen shows one band per value, and each band's
  height is the number of rows drawn while that value held.

### 3. Choose how it starts, and start again (P2)

Seed (single cell or random), reset, and edge behavior (wrap or off beyond the edges).

**Why**: many rules look quite different from one cell and from a random row, and a history can die
out (see Edge cases), so the player needs a way back.

**Verify**: test: module bench, both seeds and both edge settings

- **Given** a running history, **when** reset is pressed, **then** the screen clears and one new seed
  row starts it.
- **Given** random seed, **when** reset is pressed twice, **then** the two starting rows differ.
- **Given** wrap off, **then** cells beyond the left and right edges count as off.

### 4. Same picture at any render size (P2)

**Verify**: test: module bench at two sizes, one not square

- **Given** fixed controls and the same seed, **then** the same cells hold the same values at any
  render size; only their size on screen and the number of rows shown change.
- **Given** a render that is not square, **then** cells stay square.
- **Given** a render size change while running, **then** the history is kept.

### 5. A texture starts the history (P3)

A row of a patched texture, thresholded per cell, is a third seed choice, so live video starts the
history.

**Why**: it connects the module to a chain. It adds nothing without story 3.

**Verify**: manual: patch a moving image and a ramp in

- **Given** texture seed and a patched image, **when** reset is pressed, **then** the starting row is
  light-on / dark-off along the sampled row of the image.
- **Given** nothing patched with texture seed chosen, **then** the module falls back to the single
  cell (an unpatched inlet reads black, which would otherwise start an empty row).

### 6. A texture picks the rule per column (P4, can be dropped)

Matt's word on this was "possibly". The idea note marks it as inferred.

**Verify**: manual: patch a two-tone image and a ramp in

- **Given** nothing connected, **then** the output is identical to having no inlet.
- **Given** a texture split into two flat halves, **then** each half of the screen follows its own
  rule, with the two sides able to affect each other across the boundary.

## Requirements

### Functional

- **FR-001** A new cell is the bit of the rule number indexed by `4 * left + 2 * self + right` from the
  row before (Wolfram's numbering; from model memory, not checked against a source). Every cell is
  exact: off or on, with no drift over any run length.
- **FR-002** A rule control, integers 0 to 255, settable by message and modulation. A change applies
  from the next row and clears nothing.
- **FR-003** A cells control: cells across the width, 1 to 512, proposed default 256.
- **FR-004** A speed control in rows per second, independent of the render's frame rate. 0 holds. No
  row is skipped or drawn twice at any speed. The fastest speed in the first version is the render
  rate, one row per frame (see Q4).
- **FR-005** The screen shows the history with square, hard-edged cells, the newest row at the bottom
  and older rows above (the edge is Q2). Rows not yet drawn are dark.
- **FR-006** The history does not depend on the render size and fills the frame for any render at
  least as wide as it is tall.
- **FR-007** Seed: single cell (middle of the row), random, or texture row (story 5). Reset clears and
  seeds. A seed change takes effect at the next reset.
- **FR-008** Edge: wrap (proposed default) or off beyond the edges.
- **FR-009** Changing the cells control restarts the history (Q6).
- **FR-010** Output is on = white, off = black.
- **FR-011** Bypass gives black, as other generators do; the history keeps running underneath, as the
  solver generators do.
- **FR-012** Loading the module seeds it, so it draws with nothing patched.
- **FR-013** Panel, menu, launcher, helpfile, reference doc and README rows (Patches and Demos) per the
  library's conventions.

### Non-functional

- Within Constitution Constraint 7's typical cost, 2 ms at 1080p (not measured).

## Success criteria

1. Matt finds it worth playing after a session with the finished panel, including slow rule changes.
2. Every one of the 256 rules matches an integer reference on the bench from a fixed random row, with
   wrap on and off.
3. After a long run (proposed: 10 minutes at the fastest speed) the history still matches the reference.
4. Story 4 and the cost budget pass.

## Edge cases

Figures marked "script" are from a NumPy script of Claude's (2026-12-16; 256 cells, wrap, 1000 rows,
one random seed row for the random case). It is not the module.

- **A dead screen stays dead.** For every even rule, three off cells make an off cell, so once a row is
  empty it stays empty: 128 rules. From a single cell, 27 rules end all off, 24 all on and 42 on an
  unchanging row; from the random row the counts are 16, 15 and 43 (script). Switching to another
  even rule does not revive a blank screen. See Q5.
- **Rule 90 dies with a power-of-two width.** With wrap, from a single cell, the row is empty after 128
  rows at 256 cells, 64 at 128 and 32 at 64; widths 255 and 257 were still alive after 2000 rows
  (script). The proposed default of 256 cells would show rule 90 going blank. See Q5 and Q7.
- **Blinking rules.** For odd rules below 128, an empty row becomes full and a full row empty: 64
  rules that alternate solid rows from a blank start (arithmetic).
- **Sweeping the rule dial** writes a row for each value passed. Neighboring numbers are not related
  looks, so a sweep leaves thin unrelated slices. Allowed.
- **Filling takes time.** 256 cells on 16:9 shows 144 rows: 2.4 s at 60 rows per second, 18 s at 8
  (arithmetic). See Q3.
- **More cells than pixels**: aliasing. Proposed: cap cells at the render width.
- **Render taller than wide**: may show more rows than are kept; the extra stays dark.
- **Very few cells** (1 or 2) with wrap: a cell is its own neighbor. Allowed.

## Precedent and feasibility

Inferred from reading code and docs; nothing built.

- This is frame-to-frame memory, so it is the usual pix loop (Pattern 1,
  `docs/max-reference/temporal_synthesis_architecture.md`). No intra-frame multi-pass is needed at one
  row per frame.
- Implementation precedent: `f_wave_field` (our own code): a hold and pass loop over a fixed float32
  state grid, a reset held for two draw bangs, and a separate last stage at the render size. Here the
  state would be cells by history rows.
- `f_bitfield` is the precedent for square cells at any render size and for a per-second clock that
  runs outside the codebox. Unlike there, each row must be advanced exactly once, so the clock has to
  tell the loop "one row now", not only the current time.
- The rule lookup is one float bit extraction, as in `f_bitfield`.
- `jit-gen-codebox` points that apply: float32 state read with `nearest()` at texel centers, edge
  handling written explicitly (out-of-range reads wrap by default), and control names that are not
  `jit.gl.pix` attributes (`mode`, `depth`, `output`, `texture`).
- `vsynth-bpatcher` points that apply: dual-mode generator (`r draw`, fixed state size, `vs_inState`
  on each optional texture), bypass through `bypass_gate`, pix names with `#0_`. By its widget-role
  rules, rule is the primary (a dial) and seed and edge are menus.

## Open questions

Each recommendation is Claude's; all accepted (D2).

- **Q1 Own module, or a `rule number` entry in the rule-menu module?** Recommend its own: the state is
  one row plus history, the controls differ, and the rule menu is not specced. The name is also open.
- **Q2 Which edge gets the newest row, and is a horizontal scroll wanted?** Recommend bottom, rows
  moving up, so time reads top to bottom. A direction control can wait; a downstream processor may
  cover it.
- **Q3 Should a reset fill the screen at once?** Recommend no for the first version: rows scroll in,
  which shows how the pattern is made. But Matt's "one rule, a whole screen" may mean yes; a cheap
  middle way is to run at the fastest speed until the screen is full, then drop to the set speed.
  A truly instant fill needs much more work per frame.
- **Q4 Is one row per frame (about 60 per second) fast enough?** Recommend yes for the first version.
  Several rows per frame is probably possible but is extra design.
- **Q5 What happens when a history dies or freezes?** Options: nothing (reset is the way back); a
  "spark" control or message that switches on one cell in the newest row; an automatic reseed.
  Recommend the spark: it is playable and keeps the sections above. No automatic reseed by default.
- **Q6 Should changing cells keep the history?** Recommend restarting, since old rows were computed at
  another width. Keeping them would need each row's width or a rescale.
- **Q7 Default cells and rule.** Recommend rule 30 (does not die from a single cell at these widths,
  script) and 256 cells; or an odd width such as 255 if rule 90 should survive wrap.
- **Q8 Texture seed: which row, and only at reset?** Recommend the middle row, threshold 0.5 on luma,
  at reset and at spark. Feeding the image into every new row would be a different, stronger effect
  (live video driving the automaton); say if that is the one wanted.
- **Q9 Story 6: wanted, and how does brightness map to a rule?** Recommend leaving it last and droppable.
  A smooth ramp over 0-255 gives stripes of unrelated rules; a black / white choice between the dial's
  rule and a second rule number may play better.
- **Q10 Color or shading** (by neighborhood, by age, two chosen colors)? Recommend none: white on black,
  colored downstream.

## Out of scope

The rule-menu automata (Life, Ising, forest fire, river), neighborhoods wider than three or more than
two states, audio input or output, and typed rules.

## Sources

- Idea note: `ideas/f_ca.md`, "Rule-number automata". Took: idea.
- The bytebeat idea note (repo): slow time and composition (Matt's point). Took: idea. Took nothing from
  its outside sources.
- Rule-number (elementary) automata, Wolfram's numbering, and the looks of rules 30, 90 and 110: from
  model memory, not checked. Took: idea, formula (the neighborhood indexing).
- `docs/max-reference/temporal_synthesis_architecture.md` and
  `intraframe_multipass_architecture.md` (this repo), read 2026-12-16. Took: structure (the feedback
  loop).
- `src/f_wave_field/`, `docs/f-reference/f_wave_field.md`, `src/f_bitfield/` (this repo), read in part
  2026-12-16. Took: nothing yet; cited as precedent.
- Claude's NumPy script for the die-out and fate counts (scratch, not kept in the repo), 2026-12-16.
  Took: nothing from outside.
