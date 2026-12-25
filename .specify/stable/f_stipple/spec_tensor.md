# Spec: f_stipple tensor inlet (grain that follows a picture's lines; an addition to the built module)

_Created: 2026-12-24 (Claude, offline, on Matt's "let's do all 4 suggestions"). **Status: D1 to D5 accepted by Matt, 2026-12-24 ("Accept all four"). Nothing built or run in Max. Phase 0 stills and numbers done offline the same day (`tasks_tensor.md`); Matt the same day: "Build it" (T004). Built and benched in Max; Matt's look passes; his look at the helpfile and closing remain (T011).**_
_Hub: `ideas/f_tensorfield.md`, Q13. Module spec: `spec.md` (this folder). Reference: `docs/f-reference/f_stipple.md`._

Today Stipple's grain leans one way across the whole frame, set by Angle, and Aniso. sets how line-like it is. With a tensor
patched in, each part of the grain leans with the picture there, and gets more line-like where the picture has a clear
direction.

## Harder than it looked

Claude told Matt on 2026-12-24 that these two dials "already mean what a tensor stores". That is true of the meaning and
not of the code. Feeding a per-pixel angle into today's formula does not work:

- **Wrong direction.** The formula turns one ruler for the whole frame. Turn it differently at each pixel and the lines no longer follow the angle asked for. With the angle turning 90 degrees across the frame, they are off by 23 degrees on average and up to 61 (offline NumPy, `.specify/stable/f_tf_strain/spike/spec_math_check.py`).
- **A seam.** A line at 0 and at 180 degrees is the same line, but today's formula gives two different patterns (read from the codebox).
- **Averaging patterns changes the density.** Mixing two grain patterns half and half leaves 8% of points below 0.2, where one pattern has 20%. The dots would thin out wherever directions blend. Picking one of the two patterns at each point keeps it at 20%.

One way that avoids all three: a fixed set of directions, with each point picking one of the two nearest at random. **This is
a lead, not a decision, and it has not been drawn yet.** Phase 0 draws it.

## Overlap check

- **`f_tf_hatch`: closest.** It draws strokes along a tensor. Stipple stays a field of dots, set by tone through Thresh., at one pass. **If Phase 0 looks like hatch, don't build this.**
- `f_halftone` Line and `f_engrave`: lines at a set angle per plate or area, not per point.
- `f_grain`: grain shaped by a picture, with no direction from a tensor.
- jit.fx `grain`: film grain with no direction (`docs/max-reference/jit_fx_vs_ideas.md`).

## User stories

### 1. Grain that follows the picture (P1)
**Why**: the whole point of the addition.
**Independent test**: a portrait on inlet 0, its tensor on inlet 1.
**Verify**: test: measured line direction against the tensor's on straight and curved test fields; manual: Matt looks at a face and at live video
- **Given** a tensor on inlet 1 and Follow at 1, **then** the grain runs along the picture's lines, with no seam.
- **Given** a flat area, **then** the grain there has no direction.
- **Given** the picture's tone, **then** dark and light areas keep the same density of dots as with Follow at 0.

### 2. Nothing changes for existing patches (P1)
**Why**: Stipple is a stable module.
**Verify**: test: old and new codebox give the same output with inlet 1 empty
- **Given** nothing on inlet 1, **then** every outlet is exactly what it is today, at any Follow.
- **Given** a tensor connected and Follow at 0, **then** the same.

### 3. Lean it by hand (P2)
**Why**: keeps the two dials playable.
**Verify**: test: Angle adds to the tensor's; manual: Matt turns Angle with a tensor connected
- **Given** Follow at 1, **when** Angle turns, **then** all the grain turns with it, away from the picture's lines.
- **Given** Follow at 1, **then** Aniso. sets the most line-like the grain can get.

## Requirements

- **FR-001** New inlet 1: a raw tensor (`docs/f-reference/f_tensor_type.md`), optional. Inlet 0 and the three outlets don't change.
- **FR-002** One new control, Follow (0 to 1, default 1). It does nothing with no tensor.
- **FR-003** Grain runs along the picture's lines, within 10 degrees on average on the test fields.
- **FR-004** Line-likeness is Aniso. times the tensor's directionality.
- **FR-005** The share of white stays within 2 points of Follow 0 at the same Thresh.
- **FR-006** The `strength` set on the tensor's source makes no difference to the direction.
- **FR-007** An empty inlet is never read as a tensor. Bypass doesn't change.
- **FR-008** Source mode (nothing on inlet 0) also follows a tensor.
- **NF-001** At most 2 ms at 1080p (constitution, Constraint 7, typical).

## Success criteria

1. **Phase 0, before any change to the module:** offline stills of a face and a curved test field, next to `f_tf_hatch` and today's Stipple. Matt says whether it is its own look.
2. Story 2 passes exactly.
3. Existing demos and helpfile open unchanged.

## Edge cases

- **Visible steps between directions** if the set of directions is too small. Phase 0 finds the smallest set that hides them.
- **Aniso. above 1:** today a deliberate harsh look. It stays, multiplied like the rest.
- **Moving pictures:** grain will shimmer as directions change. `f_tf_smooth` before inlet 1 helps; how much is not known.
- **Freq. only acts on the line-like part of the grain** (`docs/f-reference/f_stipple.md`), so it will act more in some areas than others.

## Out of scope

Tensor control of dot size or density, `f_grain` (hub Q14), a packed tensor inlet, changing today's grain formula with no tensor connected.

## Decided

Matt, 2026-12-24, on Claude's proposals: "Accept all four".

- **D1 Add to `f_stipple`**, not a new module. If Phase 0 needs a very different formula, a new module is safer.
- **D2 One control, Follow**, not separate depths for angle and line-likeness.
- **D3 Follow starts at 1**, so patching a tensor shows at once.
- **D4 Angle adds to the tensor's direction** when following.
- **D5 Panel:** Follow is a depth, so a number box, in the open slot on the bottom row.

## Gates touched

`P-ui-controls`: hub Q13 waited on mod-depth panel rules. D2 and D5 follow the current rule that depths are number boxes. Nothing cleared.

## Sources

- Idea note: `ideas/f_tensorfield.md` (Q13, Q15). Ours. Took: idea.
- `docs/f-reference/f_stipple.md`, `src/f_stipple/definition.py`, `docs/f-reference/f_tensor_type.md`, read 2026-12-24. Ours. Took: conventions, current formula.
- Picking one of two patterns at random instead of averaging: from model memory, not checked.
