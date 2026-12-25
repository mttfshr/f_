# Spec: f_gs

_Created: 2026-12-14_
_Status: Draft (Claude, offline; Matt asked for it in chat, 2026-12-14). Matt accepted D1 to D10 as recommended (in chat, 2026-12-14, "Yes, accept all"). Built 2026-12-14, see `tasks.md`; the reference doc is current._
_Origin: `ideas/f_gs.md`. Evidence: `ideas/f_rd_stepper_spike.md` (NumPy tier and Max cost tier, 2026-12-14)._

A generator: the **Gray-Scott reaction-diffusion** system, two chemicals on a 256 x 256 grid, stepped
explicitly in real space. It grows gliders, worm mazes, spots and dividing spots from a few seed patches.
`f_` has no reaction-diffusion module. Vsynth's `vs_chemical_osc` is, by its object list, a feedback video
loop and not a solver (`docs/vsynth-reference/module-inventory.md`, not re-verified). A grep of
`docs/max-reference/jit_fx.md` for reaction, chemical and gray found nothing.

## Decisions (all confirmed by Matt 2026-12-14)

Tags: **[spike]** observed in the stepper spike; **[inferred]** reasoning, nothing observed.

| ID | Question | Recommendation | Why |
|---|---|---|---|
| **D1** | How does it stay moving? | Default to **Gliders**, plus a `drop` button (and message) that stamps new seed patches into the running field | [spike] maze and the default pair settle to a nearly still picture; gliders kept changing to the end of the run (10,000 time units). Longer persistence is untested |
| **D2** | Regime control | A `regime` menu: Gliders, Maze, Worms, Mitosis, Chaos (Chaos added 2026-12-14, Matt asked for chaotic regimes). No feed or kill dials in v1; the map inlet (D7) covers free exploration | [spike] all four formed. "Worms" is VisualPDE's default pair; the maze and mitosis pairs are from memory |
| **D3** | Substeps per frame | **16**, fixed. `rate` (0 to 1) scales the time step from zero to the safe maximum | [spike] 16 is at most about 3.4 ms (twice a measured chain of 8). The default pair then fills in about 3 s, mitosis in about 20 s at 30 fps |
| **D4** | Feature size | `scale`, the cell size `h`, 2 to 4, default 3; larger is finer. Safe step maximum 0.4, 0.9, 1.0 at `h` = 2, 3, 4, interpolated between | [spike] stripe wavelength about 20, 14, 10 texels. Those three pairs ran; values between are [inferred] |
| **D5** | Seed and reset | Random square patches on load and on `reset`. A texel that is exactly (0, 0) is reseeded | [spike] the spike's seeds. An all-zero state (fresh or rebuilt GL context) would otherwise drift to the dead state [inferred] |
| **D6** | Edges | Periodic wrap, no control | [spike] clamp draws stripes along the border |
| **D7** | Parameter-map inlet | In v1, optional: R sets feed (0 to 0.1), G sets kill (0.04 to 0.1), per pixel, replacing the menu | The reason to have this module in a patch; ranges are VisualPDE's slider ranges. Not tried with a texture |
| **D8** | Outlets | 0: `u` as luma with `gain`. 1: gradient of `u` as a vecfield (0.5 = zero) | [inferred] a gradient field drives the vecfield modules; `v` as a third outlet is left out |
| **D9** | Bypass | `bypass_gate` param: black, and the neutral vector. The solver keeps running | The `f_ks` and `f_cgl` generator convention |
| **D10** | Name and menu | `f_gs`, title "Gray-Scott", with the other PDE generators (`G-menu`) | The note's working name |

Added with the plan (Matt, 2026-12-14, in chat): in D7, a map texel with R and G exactly 0 uses the menu's regime; D10's menu place is Patterns, beside `f_cgl`; `drop` stamps while held; `gain` affects outlet 0 only.

Changed 2026-12-14 (Matt, in chat, after D2 and D4): `regime` is a dial from 0 to 4 instead of a menu, mixing feed and kill linearly between neighbors in the order above; `scale` goes down to 1, where `dtmax(h)` = 0.1 h^2 (0.4 at 2, as before). [NumPy, 2026-12-14] the midpoints of all ten regime pairs stayed alive at `h` 3; at `h` 1 and 1.5 every regime stayed alive on a 192 or 256 grid, evolving several times more slowly (Maze, Worms and Mitosis close to still).

Added 2026-12-14 (Matt, in chat): a `mix` control, 0 to 100% (default 100), beside `gain`: how far a connected map steers each texel from the regime dial's (a, b) toward the map's. `gain` stays brightness only.

Changed 2026-12-14 (Matt, in chat): `scale` goes up to 6, with `dtmax` held at 1.0 above 4. [NumPy, 2026-12-14] all five regimes survived at 5; at 6 Mitosis mostly died (u above 0.15 on 2% of texels); at 8 features reached single pixels, so 8 is not offered.

Changed 2026-12-14 (Matt, in chat, after D3): 32 substeps a frame; `rate` 0 to 2, with `dt` = `rate`/2 x `dtmax`, so `rate` 1 keeps its former speed. This doubles the solver cost.

Chaos is (0.018, 0.051). Gray-Scott settles or keeps moving depending on the pair. [NumPy, 2026-12-14, `tests/records/spike_gs_longrun.py`, 256 x 256, `h` 3, 500,000 time units, two seeds] mean change in u per rendered frame held steady to the end: Chaos 0.015, Gliders 0.005. Pairs (0.018, 0.047), (0.018, 0.049), (0.018, 0.053) and (0.014, 0.049) also kept moving and look similar; (0.022, 0.047) and (0.026, 0.051) kept moving but read as a gray wash. Source of the candidates: model memory of Pearson 1993, not checked.

## User Stories

### User Story 1 - A pattern that grows and keeps moving (Priority: P1)

A performer drops `f_gs` into a patch with nothing connected, and blobs appear, drift and divide.

**Why this priority**: the module's reason to exist.

**Independent Test**: load it with nothing connected and watch.

**Verify**: test: `tests/modules/gs/test_gs.py` (NumPy mirror); bench: GPU against the mirror; manual: Matt's live look. None exists yet.

**Acceptance Scenarios**:
1. **Given** a fresh load, **When** 10 s pass, **Then** the look outlet is not flat and is still changing.
2. **Given** a running field, **When** `reset` is sent, **Then** it restarts from new seed positions.
3. **Given** a field that has gone still or empty, **When** `drop` is sent, **Then** new growth appears.

### User Story 2 - Choose a behavior and a size (Priority: P1)

The performer picks a regime, and sets feature size and speed.

**Why this priority**: the five regimes are the range of the instrument.

**Independent Test**: step through the menu from a reset each time.

**Verify**: test: mirror, one row per regime; manual: Matt's live look.

**Acceptance Scenarios**:
1. **Given** any regime, **When** run from a reset, **Then** the field stays finite and does not die out.
2. **Given** `rate` at 0, **Then** the picture holds still; **Given** `rate` at 1 and any `scale`, **Then** nothing blows up.
3. **Given** a regime change mid-run, **Then** the field evolves from its current state, without a reset.

### User Story 3 - Steer it with a texture (Priority: P2)

A texture on the map inlet makes different patterns grow in different parts of the frame.

**Why this priority**: the part no dial can do.

**Independent Test**: patch a ramp into the inlet.

**Verify**: bench: a two-value map against the mirror; manual: Matt's live look.

**Acceptance Scenarios**:
1. **Given** a horizontal ramp on the map inlet, **Then** the pattern type differs from left to right.
2. **Given** the cable removed, **Then** the menu's regime applies again.

### User Story 4 - Use its slope downstream (Priority: P3)

Outlet 1 drives a vecfield consumer.

**Why this priority**: useful, not needed to play the module.

**Independent Test**: patch outlet 1 into `f_vf_warp`.

**Verify**: bench: outlet 1 against the mirror's gradient; manual: the patch above.

**Acceptance Scenarios**:
1. **Given** a flat area of the field, **Then** outlet 1 reads the neutral vector there.
2. **Given** bypass on, **Then** outlet 1 is neutral everywhere.

## Requirements

### Functional

- **FR-001**: The module MUST generate from load with nothing connected.
- **FR-002**: The system MUST follow `du/dt = lap(u)/h² + u²v − (a + b)u`, `dv/dt = 2 lap(v)/h² − u²v + a(1 − v)`, with `a` feed and `b` kill.
- **FR-003**: Controls: `regime`, `scale`, `rate`, `gain`, `mix`, `reset`, `drop`, bypass. Each also as a message, except bypass (Matt, 2026-12-14, in chat: left out, as on other generated modules).
- **FR-004**: The solver MUST run float32 on a grid with the frame's aspect ratio and a fixed texel budget, so texels are square at any aspect ratio; the outlets MUST follow the render size. (Matt, 2026-12-14, in chat: arbitrary aspect ratios needed; was a fixed 256 x 256.)
- **FR-005**: The state MUST stay finite for every combination of control values and map texture.

### Non-functional

- **NF-001**: At most 5 ms per frame for the whole module at 1080p (constitution Constraint 7, heavy solver).

## Success Criteria

1. The GPU matches the NumPy mirror after 20 substeps to within 1e-4.
2. Every regime is still non-empty after 10,000 time units from a reset.
3. Whole-module cost at 1080p is measured and within NF-001. (2026-12-14: the bench gives only upper bounds; Matt's live check, "the frame rate is fine", stands in for the measurement.)
4. Matt's live look: Gliders reads as moving, and the five regimes read as different.

## Edge Cases

- A map texture with values outside the pattern-forming region: the field dies out; `drop` or a new map brings it back.
- Mitosis is slow to fill: expected, noted in the reference doc.
- A change of `scale` mid-run keeps the state; features re-form at the new size.
- A map texture of a different size is sampled by normalized position.

## Out of scope

Feed and kill dials, a seed texture, color palettes, kinetics other than Gray-Scott (`ideas/f_turing.md`,
`ideas/f_excitable.md`), a user control for the grid budget.

## Sources

- Idea note: `ideas/f_gs.md`, and the spike `ideas/f_rd_stepper_spike.md`.
- VisualPDE, `sim/scripts/RD/presets.js` (local clone `/Users/matt/Github/visual-pde`), read 2026-12-14. License: MIT (repository LICENSE, read 2026-12-14). Took: formula (the Gray-Scott equations), constants (the default and gliders feed/kill pairs, the slider ranges), idea (a parameter map).
- Maze (0.029, 0.057) and mitosis (0.0367, 0.0649) pairs: from model memory, not checked.
- John E. Pearson, "Complex Patterns in a Simple System" (Science, 1993): recalled from training, not opened. Idea only: which part of the feed/kill plane to search for the Chaos regime.
