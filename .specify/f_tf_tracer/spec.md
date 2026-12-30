# Spec: f_tf_tracer (dots on tensor lines)

_Created: 2026-12-30 (Claude, on Matt's "Start the spec"). **Status: draft.** Matt decided D1 and D2 the same day and accepted D3 to D7, Claude's proposals. Nothing is built as a module._
_Idea note: `ideas/f_tf_tracer.md`._

Dots travel down and back along the lines of a tensor field: the lines that leave its singularities, and others spread
through the gaps between them. It takes any f_tensor source and finds the singularities itself.

## Why

- **The family only draws still marks.** `f_tf_hatch` and `f_tf_glyph` show where the lines lie; nothing moves along them.
- **A line field has no direction.** Down and back suits that: no end of a line has to be the start.
- **The look is tried.** A scratch patch over `f_tf_author` works; Matt: motion "looks good", extra lines "look good" (live, 2026-12-30).

## What the scratch patch does not settle

The scratch script computes `f_tf_author`'s field from its points. This module reads a tensor texture instead (D1), so
these are all new and untried:

- reading the field back and tracing on the copy
- finding singularities in it, including real ones from `f_tf_tensormap` and `f_nematic`
- a field that changes every frame: paths change, and dots must not jump about

## Overlap check

- `f_tf_hatch`: draws the same lines as texture or unbroken lines; no path anything travels.
- `f_particles`, `f_vf_advect`: move things by a vecfield. Through `f_tf_axisflow` the direction comes from a reference, so a dot can't keep its own heading around a half turn (inferred).
- `f_singularities`: finds the same points in a signed 2-vector field and draws marks and a count, not positions or lines.
- jit.fx: `ge.flowfield` draws lines from an input image (from the notes, not tried); none takes a tensor.

## User stories

### 1. Dots on a set field (P1)
**Why**: the look that was tried, now through a cord.
**Independent test**: `f_tf_author` outlet 0 into it, one Loop and one Delta.
**Verify**: test: traced paths against `f_tf_author`'s formula; manual: Matt compares with the scratch patch
- **Given** the default author field, **then** dots travel out and back on the Loop's one line and the Delta's three.
- **Given** a point is dragged on the author pad, **then** the dots follow the new lines.
- **Given** `extra` above 0, **then** that many lines through no singularity carry dots too, in the widest gaps.
- **Given** `extra` is 0, **then** only the singularity lines carry dots.

### 2. Lay the dots over anything (P1)
**Why**: the dots are a layer, and sometimes one patch cord is all that is wanted.
**Verify**: test: outlet values; manual: Matt patches Hatch and Glyph into inlet 1
- **Given** nothing on inlet 1, **then** outlet 0 shows the dots alone and outlet 1 shows the dots on black.
- **Given** a picture on inlet 1, **then** outlet 1 is the picture with the dots on it, and outlet 0 does not change.

### 3. Fields from a picture or a solver (P2)
**Why**: the reason for reading the texture.
**Verify**: test: singularities found on saved fields; manual: Matt patches `f_tf_tensormap` and `f_nematic`
- **Given** a moving `f_nematic`, **then** dots follow its lines as it changes, without the whole set jumping each update.
- **Given** a picture through `f_tf_tensormap`, **then** dots run along its structure, and flat areas carry none.

## Requirements

- **FR-001** Inlets: 0 a raw tensor (`docs/f-reference/f_tensor_type.md` outlet 0) and messages; 1 a picture (optional).
- **FR-002** Outlets, at the render size: 0 the dots alone; 1 the dots over inlet 1.
- **FR-003** Controls: Speed, Dots (per line), Size, Extra (lines), Fade (reach around a singularity), Bypass.
- **FR-004** Singularities are found from the field itself, with their turn (Loop or Delta at least).
- **FR-005** A line is traced along the field's marks, keeping its heading, and ends at a singularity, past the frame edge, or where it closes on itself.
- **FR-006** Dots go down and back, evenly spread, and fade as they reach a singularity.
- **FR-007** When the field changes slowly, dot positions change slowly.
- **FR-008** Nothing on inlet 0 gives no dots. An all-zero texture is not read as a field (`f_tensor_type.md`, consumer rules).
- **FR-009** Bypass gives black on outlet 0 and passes inlet 1 on outlet 1.
- **NF-001** At most 2 ms a frame at 1080p, default settings, script and drawing together (constitution, Constraint 7, typical). The field may be re-read and re-traced less often than every frame to hold it.

## Success criteria

1. On `f_tf_author`'s default field, every traced path stays within 2 degrees of the formula, away from singularities.
2. The Loop and Delta are found within 1% of the frame height of where they were set.
3. 60 fps with `f_tf_hatch` in the same patch.
4. Matt would use it over a moving field.

## Edge cases

- **A Whorl or Cross** may read as two half turns close together. Either is acceptable if the lines look right.
- **A noisy field** can hold hundreds of singularities. There is a cap, and which ones are kept must not flicker.
- **No singularities** (an even grain): only the extra lines.
- **A singularity appears or vanishes** (`f_nematic`): its lines start or stop; the other dots carry on.
- **All lines in step** gives mirrored motion on a symmetrical field. Not judged.

## Decided

Decided by Matt, 2026-12-30:

- **D1 Field.** Any raw tensor on inlet 0, not `f_tf_author`'s points alone.
- **D2 Outputs.** Both: dots alone, and dots over a picture.

Claude's proposals, accepted by Matt, 2026-12-30 ("Accept D3 to D7"):

- **D3 Name.** `f_tf_tracer` is Matt's; panel name Tracer.
- **D4 Dot color.** White, colored downstream. The scratch patch used orange for contrast.
- **D5 Stories 1 and 2 first,** with a fixed or slow field. A fast-changing field is the risk, so probe it before the module is built.
- **D6 No pad and no points of its own.** It only reads fields.
- **D7 No speed or direction from the field's strength** in v1.

## To probe first

Plan and tasks written 2026-12-30 (`plan.md`, `tasks.md`); these are its Phase 0, before any module work.

1. Trace and find singularities on a small read-back copy of a saved `f_tf_author` field: how small can the copy be?
2. The same on `f_nematic` and `f_tf_tensormap` fields: how many singularities, and do they hold still between frames?
3. Script time in Max for a retrace (17 ms in Node for the scratch patch's formula; a grid read may differ).

## Gates touched

None cleared. A script keeping lines as a list and drawing them is the fourth kind of work the constitution lets out of the codebox (`.specify/constitution.md`, "Codebox first").

## Sources

- `ideas/f_tf_tracer.md`. Ours. Took: idea.
- `scratch/tensor_dots/tensor_dots.js` (ours, gitignored): the tracing and motion rules. Ours. Took: structure.
- `docs/f-reference/f_tf_author.md`, `f_tensor_type.md`, `f_singularities.md`, `f_nematic.md`; `docs/max-reference/mesh_capture.md`, `jit_gl_asyncread_architecture.md`, read 2026-12-30. Ours. Took: conventions, overlap.
- A Model for Interpreting Fingerprint Topology (Sherlock and Monro, 1993), https://doi.org/10.1016/0031-3203(93)90006-I, not opened; its formula as `f_tf_author`'s doc records it. License: not checked. Took: formula.
- Wedge and trisector singularities of line fields, midpoint integration, winding numbers: from model memory, not checked.
