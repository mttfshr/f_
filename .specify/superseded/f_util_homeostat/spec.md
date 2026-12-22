# Feature Specification: f_util_homeostat (holds or pulses a solver by steering one of its dials)

**Created**: 2026-12-21
**Status**: Closed, not built (Matt, 2026-12-21). Reasons and the recipes it left: `ideas/homeostat.md`.
**Before closing (2026-12-21):** Matt doubts `f_cgl` as the first pairing, because its states do not differ enough to the eye. `f_gs` was then tried offline: the loop only holds a fixed Regime, and a plain LFO gives the better result (`ideas/homeostat.md`). With video pushing the field (Matt's sailboat autopilot), it held better by number but looked much the same, and saved the pattern in 1 clip of 6. A per-area version on `f_gs`, `f_fn` and `f_wc` showed no look that needs it.
**Idea note**: `ideas/homeostat.md` (the spike result is there; script `ideas/homeostat_spike.py`)

**What it is.** A control module that listens to one number coming out of a running solver, compares it with a target, and slowly turns one of the solver's dials to close the gap. First pairing: the defect count of `f_singularities` steering Calm (`eps`) on `f_cgl`.

**What it is for.** Two behaviors from the same few controls, both observed in the NumPy spike only:

- **Hold:** at a busy target the pattern stays near it and comes back after a disturbance.
- **Pulse:** at a sparse target and a fast speed, the field drains and refills in bursts, over and over. No fixed `eps` tried in the spike does this. The field's memory is the likely cause (inferred).

**Out of scope for v1** (each a later decision, not a rejection):

- Measuring a picture itself, for example mean change between frames. It needs a GPU readback of its own and belongs with the readers (`f_util_scalar`, `ideas/f_util_analysis.md`).
- Smoothing, hold or curves on the measure (`ideas/f_util_envelope.md`).
- Steering more than one dial, or switching to another dial when the first runs out.
- A texture outlet. `eps` has no texture inlet, so the first pairing cannot use one.
- Audio. Nothing here needs DSP.

---

## The rule

The spike's rule, restated without `f_cgl`'s units:

```
value += direction * speed / 60 * (measure - target) * (hi - lo)      once per rendered frame
value  = clamp(value, lo, hi)
```

- `direction` is +1 when raising the dial lowers the measure (`eps` against the count), -1 when raising the dial raises it.
- `speed` is the share of the dial's range crossed per 60 frames when the measure is off by 1.
- It counts frames, not seconds, because the solvers also step once per frame. At 30 fps the solver and the loop slow down together.

**Checked** (Claude, offline, 2026-12-21): with the count divided by 64, `f_singularities`' default Scale, this rule gives the same `eps` as the spike's on all 38 recorded runs (worst difference 1.5e-15). The spike's settings become:

| Spike, 256 x 256, `f_cgl` defaults | Target | Speed | What it did |
|---|---|---|---|
| count 60, speed 2 | 0.94 | 0.64 | Pulse, a burst about every 12 to 15 s at 60 fps, all 5 minutes, 3 of 3 seeds |
| count 60, speed 0.3 | 0.94 | 0.096 | Large swings at first, then an irregular wobble |
| count 150, speed 0.3 | 2.34 | 0.096 | Holds |
| count 190, speed 0.3 | 2.97 | 0.096 | Holds |

---

## User Stories

### User Story 1 - Steer a dial from a measure (Priority: P1)

A user patches a number into the module and its outlet into a solver, names the dial, and the dial starts moving to bring the number to the target.

**Why this priority**: This is the whole module.

**Independent Test**: Feed recorded counts and compare the outgoing values with the rule above.

**Verify**: test: `tests/modules/util_homeostat/` (to be written) -> the engine matches the NumPy rule on recorded and synthetic measures

**Acceptance Scenarios**:
1. **Given** the dial name `eps`, **When** a frame is rendered, **Then** outlet 0 sends `eps <value>`, a message `f_cgl` takes on inlet 0 as it is.
2. **Given** a measure above the target and direction +1, **When** frames pass, **Then** the value rises until the measure falls or the value reaches `hi`.
3. **Given** the same case with direction -1, **When** frames pass, **Then** the value falls toward `lo`.
4. **Given** the measure equals the target, **When** frames pass, **Then** the value does not move.

---

### User Story 2 - Pulse or hold with two controls (Priority: P1)

A user moves between a steady field and a pulsing one with Target and Speed alone.

**Why this priority**: It is the reason to build this. The spike showed both behaviors come from these two numbers.

**Independent Test**: Run the first pairing at the Pulse and Hold rows of the table.

**Verify**: test: the closed loop in NumPy at both rows, 3 seeds each -> Pulse gives at least 10 bursts in 5 minutes, Hold keeps the last minute's mean within 5 percent of the target; manual: Matt looks at both on the built module

**Acceptance Scenarios**:
1. **Given** the module's defaults and the first pairing, **When** it runs for 5 minutes at 60 fps, **Then** the field drains and refills repeatedly.
2. **Given** a pulsing field, **When** Target goes to 2.34 and Speed to 0.096, **Then** the count settles near 150.
3. **Given** Speed 0, **When** frames pass, **Then** the value stays where it is.

---

### User Story 3 - Take over and hand back (Priority: P1)

A user turns the loop off, moves the solver's dial by hand, and turns the loop on again without a jump.

**Why this priority**: While the loop runs it overwrites the dial on every frame, so without this the dial cannot be played.

**Independent Test**: Turn it off, check that nothing is sent, set a value, turn it on, and check the first value sent.

**Verify**: test: engine -> nothing is sent while off, and the first value after `value <x>` and On is within one step of x; manual: Matt tries it on `f_cgl`

**Acceptance Scenarios**:
1. **Given** the loop is off, **When** frames pass, **Then** outlet 0 sends nothing and the solver's dial can be moved.
2. **Given** the loop is off, **When** the user sets Value on this module, **Then** that value is sent once and the loop continues from it when turned on.
3. **Given** the dial was moved on the solver's own panel, **When** the loop is turned on, **Then** it continues from this module's own Value, because the module cannot see the solver's dial. The helpfile says so.

---

### User Story 4 - See what the loop is doing (Priority: P2)

The panel shows the measure against the target, and where the dial sits in its range, over the last minute or so.

**Why this priority**: The picture alone does not tell a slow recovery from a loop that is stuck. In the spike, `c1` at 3 pinned `eps` at its limit and the target was missed.

**Independent Test**: Play a recorded run and compare the display with the plot of it.

**Verify**: manual: Matt watches a pulse and a stuck run (`c1` at 3) and can tell them apart from the panel

**Acceptance Scenarios**:
1. **Given** a running loop, **When** the measure crosses the target, **Then** the crossing is visible against a target line.
2. **Given** the value has sat at `lo` or `hi` for more than 5 seconds, **When** the user looks at the panel, **Then** it is marked as at its limit.

---

### User Story 5 - Use it on another solver (Priority: P2)

A user sets the dial name, range and direction for a different solver.

**Why this priority**: The idea was a behavior for every solver, but only `f_cgl` has been tried. This story keeps the claim honest.

**Independent Test**: Repeat the spike's loop runs on a second solver's mirror before the panel is built.

**Verify**: test: a NumPy loop on `f_nematic`, with its defect count and Active dial -> recorded as holds, pulses or neither. Any of the three is a valid result; it decides what the helpfile may claim

**Acceptance Scenarios**:
1. **Given** a new dial name, range and direction, **When** the loop runs, **Then** only that message is sent, inside that range.
2. **Given** the second solver neither holds nor pulses, **When** the docs are written, **Then** they say the module is known to work with `f_cgl` only.

---

## Controls

| Name | Kind | Range | Default | What it does |
|---|---|---|---|---|
| Target | dial | 0 to 4 | 0.94 | The measure to aim for |
| Speed | dial | 0 to 2 | 0.64 | How hard it steers; low is calm, high swings |
| On | toggle | 0 / 1 | 1 | Runs or pauses the loop |
| Value | number box | Lo to Hi | -0.5 | The current value; can be set by hand |
| Dial | text | a control name | `eps` | The control message to send |
| Lo, Hi | number boxes | any | -1.5, 0.5 | Limits for the value |
| Direction | menu | Raising it lowers / raises the measure | lowers | The sign of the loop |

Ranges are Claude's proposals from the spike, to be tuned live. The defaults open on the pulse with `f_cgl`.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST take the measure as a plain float on inlet 0, and its own settings as named messages on the same inlet.
- **FR-002**: It MUST send `<dial> <value>` on outlet 0, and the bare value as a float on outlet 1.
- **FR-003**: It MUST follow the rule above, one step per rendered frame, on the latest measure received.
- **FR-004**: It MUST keep the value inside Lo and Hi. If Lo is above Hi, it MUST swap them.
- **FR-005**: It MUST stop moving the value when no measure has arrived for 30 frames, and go on when one does. A disconnected solver must not drive the dial to its limit.
- **FR-006**: It MUST ignore a measure that is not a finite number.
- **FR-007**: It MUST send nothing while off, except when Value is set by hand.
- **FR-008**: It MUST send nothing when Dial is empty.
- **FR-009**: It MUST save its settings with the patch and presets. The running value is not saved; a reload starts from the saved Value setting.
- **FR-010**: It MUST show the measure, the target and the value over time (User Story 4).
- **FR-011**: Two copies in one patch MUST NOT share state or names.
- **FR-012**: It MUST be registered the way every new patcher is: the `f_modules` menu (Utility), the README Patches row, an `unbuilt` demo stub row, a reference doc and a helpfile.

### Non-Functional Requirements

- **NF-001**: It MUST NOT need DSP, and MUST NOT read anything back from the GPU itself.
- **NF-002**: Its frame time with and without the module is recorded before it is called done. No figure is guessed here.
- **NF-003**: The engine can be tested without Max.
- **NF-004**: The panel follows the widget-role rules and row order in `ideas/ui_design_concepts.md` and the `vsynth-bpatcher` skill.

---

## Success Criteria

1. The engine matches the NumPy rule within 1e-6 over at least 10,000 frames.
2. In NumPy, the default settings pulse on 3 of 3 seeds and the Hold settings hold on 3 of 3.
3. In Max, Matt sees the first pairing pulse at the defaults and hold at the Hold settings, and says whether it is worth keeping.
4. The second-solver result is recorded, and the helpfile claims no more than it shows.
5. Preflight has no RED line.

---

## Edge Cases

- **The dial is not enough:** `c1` at 3 kept `eps` at its limit about 90 percent of the time and the target was missed. The panel marks it; the module does not try another dial.
- **All defects gone:** in the spike, `eps` was driven down and defects returned 5 to 10 s after a wipe. Lo must reach the burst region (about -1.25 to -1.5 at `c1` 2), or the field may stay empty.
- **Very sparse targets:** a count of 20 was not reached within 2 minutes; `eps` sat at 0.5.
- **Scale changed on `f_singularities`:** the measure changes with it, so Target no longer means the same count. The helpfile says to leave it at 64.
- **The measure arrives late:** the readback is about a frame behind. The spike used 2 frames, a guess at the live figure.
- **Wrong Direction:** the value runs to a limit and stays there; the panel marks it.
- **Solver bypassed or paused:** `f_singularities` in bypass sends 0, which reads as an empty field and pushes the dial. Turn the loop off first; the helpfile says so.
- **A preset recall while running:** Target, Speed and limits change at once and the value goes on from where it was.

---

## What already overlaps

- `f_singularities` supplies the measure; this module does not count.
- `f_util_vary` changes control messages at random and does not listen to the result.
- `f_lfo` can swing `eps` on a fixed clock. **That is the comparison to beat:** if a slow LFO on `eps` looks the same as the pulse, the module is not needed. In NumPy, none of the LFO settings tried matched the loop (`ideas/homeostat.md`, "Against an LFO"), but the full-range sine pulses with a larger swing. Both sides are in the scratch patch for Matt's look.

---

## Open questions (Matt)

1. **Name:** `f_util_homeostat` (proposed, beside `f_util_vary`) or `f_homeostat`. Menu text "Homeostat" either way.
2. **Pulse against an LFO:** does the loop's uneven pulse look better than `f_lfo` moving `eps`? Your look decides whether to build.
3. **Defaults:** open on the pulse (proposed, since that is the new behavior) or on the hold.

---

## Sources

- `ideas/homeostat.md`, its spike and its Sources list, 2026-12-21. Took: the rule, the settings and the observed behavior.
- `docs/f-reference/f_singularities.md`, `f_cgl.md`, `f_util_vary.md` and `.specify/stable/f_lfo/spec.md`, read in whole or part 2026-12-21. Took: ports, ranges, conventions.
- `vsynth-bpatcher` skill, `references/signal-model.md`, read 2026-12-21. Took: frame-counted time, no DSP. This spec departs from its texture-first outlet rule, for the reason under Out of scope.
- feedback control toward a set point: from model memory, not checked.
