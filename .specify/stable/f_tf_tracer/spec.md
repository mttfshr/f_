# Spec: f_tf_tracer (dots on tensor lines)

_Created: 2026-12-30 (Claude, on Matt's "Start the spec"). **Rewritten the same day** for two modes, after Matt described the use he pictures: dots along the outlines of people on camera. **Status: draft.** Nothing is built as a module._
_Idea note: `ideas/f_tf_tracer.md`. `plan.md` and `tasks.md` still describe the first version of this spec, Beads only._

Dots move along the lines of a tensor field, in one of two modes:

- **Drift** (default): dots are born on strong edges and travel along them. With a camera through `f_tf_tensormap`, people and objects read as moving outlines.
- **Beads**: dots travel out and back on the lines that leave the field's singularities, and on others spread through the gaps. For fields that hold still.

It reads any f_tensor source.

## Why

- **The family only draws still marks.** `f_tf_hatch` and `f_tf_glyph` show where the lines lie; nothing moves along them.
- **A line field has no direction.** Drift sends dots both ways; Beads goes out and back.
- **Both looks are tried in scratch patches.** Drift on a webcam: people read as moving outlines (Matt, live, 2026-12-30). Beads over `f_tf_author`: motion "looks good" (Matt, live, 2026-12-30).

## What is not proven

- **Seeing movement from the field alone (Drift's Motion): passed its probes** (T005 offline; T006 live by Matt, 2026-12-30). The field is compared with itself over time (D9). Not tested: a lighting change.
- **Cost.** The scratch Drift script took 1.0 to 1.4 ms a frame at 3,000 dots and a 1280 x 720 render (Claude, in Max, movie clip), not counting drawing or the field readback's GPU side. The budget is 2 ms at 1080p.
- **Cluttered scenes.** On a movie clip, foliage and fences filled with dots and the skater did not stand out.
- **Beads from a read-back field.** Offline probes pass on set fields (`probe_offline_20261230.txt`); no module or dots in Max from a read-back field yet.

## Overlap check

- `f_tf_hatch`: draws the same lines as texture or unbroken lines; nothing travels.
- `f_particles`, `f_vf_advect`: move things by a vecfield. Through `f_tf_axisflow` the direction comes from a reference, so there are no two-way streams; particles are not born on edges (from the docs; the chain was not tried).
- `f_vf_streak`: smears a picture along lines; no separate dots.
- `f_singularities`: finds the same points in a signed 2-vector field and draws marks and a count, not positions or lines.
- jit.fx: `ge.flowfield` draws lines from an input image (from the notes, not tried); none takes a tensor.

## User stories

### 1. Outlines on camera (P1, Drift)
**Why**: the use Matt pictures.
**Independent test**: camera into `f_tf_tensormap`, its outlet 0 into inlet 0, nothing else.
**Verify**: test: dots stay on the edges of a saved moving field; manual: Matt on the webcam
- **Given** a person in front of the camera, **then** dots travel along their outline, both ways, and they read as a moving shape.
- **Given** a flat area, **then** no dots are born there.
- **Given** an edge weakens or leaves, **then** its dots fade out.
- **Given** Threshold is raised, **then** only stronger edges carry dots.

### 2. From every edge to moving edges only (P1, Drift)
**Why**: so people can stand out from a still room.
**Verify**: test: births on a saved field with one moving and one still edge; manual: Matt walks in and stands still
- **Given** Motion at 0, **then** every edge over Threshold carries dots.
- **Given** Motion at 1, **then** only changing edges show dots, and someone who stops fades out.
- **Given** Motion between, **then** still edges show about `1 - Motion` of their dots; moving ones show all of theirs.

### 3. Beads on a set field (P2, Beads)
**Why**: shows a field's structure: where the singularities are and how lines join them.
**Independent test**: `f_tf_author` outlet 0 into it, one Loop and one Delta.
**Verify**: test: traced paths against `f_tf_author`'s formula; manual: Matt compares with the scratch patch
- **Given** the default author field, **then** dots travel out and back on the Loop's one line and the Delta's three.
- **Given** a point is dragged on the author pad, **then** the dots follow the new lines.
- **Given** Extra above 0, **then** that many lines through no singularity carry dots too, in the widest gaps.

### 4. Lay the dots over anything (P1, both modes)
**Why**: the dots are a layer, and sometimes one patch cord is all that is wanted.
**Verify**: test: outlet values; manual: Matt patches the camera into inlet 1
- **Given** nothing on inlet 1, **then** outlet 0 shows the dots alone and outlet 1 shows the dots on black.
- **Given** a picture on inlet 1, **then** outlet 1 is the picture with the dots on it, and outlet 0 does not change.
- **Given** any picture on inlet 1, **then** the dots' movement and births do not depend on it.

## Requirements

- **FR-001** Inlets: 0 a raw tensor (`docs/f-reference/f_tensor_type.md` outlet 0) and messages; 1 a picture (optional, drawn under the dots only).
- **FR-002** Outlets, at the render size: 0 the dots alone; 1 the dots over inlet 1.
- **FR-003** A Mode menu: Drift (default), Beads. Controls of the other mode have no effect.
- **FR-004** Shared controls: Count, Speed, Size, Tail, Bypass.
- **FR-005** Drift controls: Threshold (edge strength needed), Motion (0 to 1), Life.
- **FR-006** Beads controls: Extra (lines through no singularity), Fade (reach around a singularity).
- **FR-007** Drift: each dot keeps its own position and heading and follows the line under it. It never jumps.
- **FR-008** Drift: dots are born only where the field is over Threshold and has one clear direction, spread along edges and not piled in one spot; half set off each way. A dot ends when its edge falls under Threshold or its Life runs out, fading either way.
- **FR-009** Drift: Motion thins the dots drawn where the field has not changed recently (Matt, 2026-12-30). No picture is needed.
- **FR-010** Beads: singularities are found from the field, with their turn. Lines are traced along the marks and end at a singularity, past the frame edge, or where they close. Dots go out and back and fade as they reach a singularity. Count is spread over the lines.
- **FR-011** Nothing on inlet 0 gives no dots. An all-zero texture is not read as a field (`f_tensor_type.md`, consumer rules).
- **FR-012** Bypass gives black on outlet 0 and passes inlet 1 on outlet 1.
- **NF-001** At most 2 ms a frame at 1080p, default settings, script and drawing together (constitution, Constraint 7, typical). **Accepted over, Matt 2026-12-30:** Drift at 3,000 dots measures about 2.0 to 2.1 ms (T007).

## Success criteria

1. Drift: on the webcam, Matt reads people as moving outlines, through the module as he did through the scratch patch.
2. Drift: at Motion 1, a still edge shows no dots once the field has settled, and a moving one does.
3. Drift: with a still camera and nobody in view, Motion 1 leaves the frame nearly empty despite camera noise. "Nearly" is Matt's call.
4. Beads: on `f_tf_author`'s default field, every traced path stays within 2 degrees of the formula away from singularities, and the Loop and Delta are found within 1% of the frame height.
5. 60 fps with `f_tf_tensormap` in the same patch.

## Edge cases

- **An edge sliding along itself** does not change the field, so at Motion 1 it gets no dots. An arm moving sideways can lose its top and bottom outlines.
- **Camera noise** changes the field in flat and textured areas and may read as movement.
- **A light or exposure change** changes edge strength everywhere and may read as movement.
- **Threshold depends on the source**: the field's strength follows `f_tf_tensormap`'s Strength and the lighting.
- **Motion with a set field**: nothing changes, so at Motion 1 there are no dots. That is correct.
- **Beads on a moving or noisy field**: dots jump. Not supported (probes T002 and T003a).
- **Beads, a Whorl or Cross** may read as two half turns close together; they are merged.
- **Beads, a noisy field** can hold hundreds of singularities. There is a cap, and which ones are kept must not flicker.

## Decided

Decided by Matt, 2026-12-30:

- **D1 Field.** Any raw tensor on inlet 0.
- **D2 Outputs.** Both: dots alone, and dots over a picture.
- **D3 to D4** (Claude's proposals, accepted): name `f_tf_tracer`, panel name Tracer; white dots, colored downstream.
- **D6 and D7** (Claude's proposals, accepted): no pad or points of its own; no speed or direction from the field's strength in v1. (Strength does decide births in Drift.)
- **D8 Two modes, Drift built first.** Replaces D5 (fixed fields first).
- **D9 One cord.** Motion is read from changes in the field, not from the picture on inlet 1, and is marked untested. (Probes passed 2026-12-30: T005, T006.)
- **Drift's births:** mostly outlines, born on strong edges; one control from all edges to moving edges only.

Claude's proposals in this rewrite, accepted by Matt, 2026-12-30 ("Accept both and commit"):

- **D10** Count means the total number of dots in both modes (the first version had dots per line).
- **D11** Tail applies to both modes (the Beads scratch patch had no tails).

## To probe first

1. **Motion from the field.** On the webcam and a clip with a still background: does comparing the field over time separate a moving person from a still room, and from camera noise? If not, the choice is the picture on inlet 1 (two cords), reopening D9.
2. **Drift's cost** with drawing, at 1080p. If it misses 2 ms, the dots move to the GPU.
3. **Grid size** for outlines. The scratch patch used 192 on the long side.

## Gates touched

None cleared. A script keeping dots or lines as a list and drawing them is the fourth kind of work the constitution lets out of the codebox (`.specify/constitution.md`, "Codebox first").

## Sources

- `ideas/f_tf_tracer.md`. Ours. Took: idea.
- `scratch/tensor_dots/tensor_dots.js` and `scratch/tracer/drift.js` (ours, gitignored): the tracing, motion and birth rules. Ours. Took: structure.
- `docs/f-reference/f_tf_author.md`, `f_tensor_type.md`, `f_singularities.md`, `f_nematic.md`, `f_particles.md`, `f_tf_axisflow.md`; `docs/max-reference/mesh_capture.md`, `jit_gl_asyncread_architecture.md`, read 2026-12-30. Ours. Took: conventions, overlap.
- Drifting particles along a line field, with lifetimes and birth weighted by edge strength and frame difference. From model memory, not checked. Took: idea.
- A Model for Interpreting Fingerprint Topology (Sherlock and Monro, 1993), https://doi.org/10.1016/0031-3203(93)90006-I, not opened; its formula as `f_tf_author`'s doc records it. License: not checked. Took: formula.
- Wedge and trisector singularities of line fields, midpoint integration, winding numbers: from model memory, not checked.
