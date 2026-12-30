---
theme: vector-field
status: building
checked: 2026-12-30
summary: Dots travel down and back along the lines leaving a tensor field's singularities. A scratch patch over f_tf_author works; Matt liked the motion. Draft spec, no module yet.
axes: authored, signal-marks, field, object
---

# f_tf_tracer: dots on tensor lines

_History: 2026-12-30, Claude with Matt in chat. Matt asked whether things could be animated along tensor lines, for one singularities traveling down and back. Matt chose to leave the singularities put and send dots. A scratch patch was built, run in Max and adjusted the same day. Matt: motion "looks good", and the scratch patch stays as it is. The same day Matt named it `f_tf_tracer`; the note was `tensor_line_dots.md` before that, and the scratch files keep their names._

## Gist

It works for a hand-authored field. A `v8` script traces the lines that leave each singularity, moves dots out and back along them, and draws them over `f_tf_hatch` or `f_tf_glyph`. The singularities do not move.

The scratch patch is `scratch/tensor_dots/` (`tensor_dots.maxpat`, `tensor_dots.js`). `scratch/` is gitignored, so it is on one machine only; this note has to be enough to rebuild it.

## How it works

- **The field is known exactly.** `f_tf_author`'s line angle is `angle` plus half the sum, over the points, of a weight times the bearing from the point to the pixel: Loop +1, Delta -1, Whorl +2, Cross -2 (`docs/f-reference/f_tf_author.md`). The script evaluates that; nothing is read back from the GPU.
- **Where lines leave a point.** Solve for the bearings at which the line angle equals the bearing, with the other points' part held at its value on the point. A Loop has one, a Delta three, a Cross four. A Whorl has no special ones, so it gets four evenly spaced.
- **Tracing.** Short midpoint steps along the line, keeping the sign that continues the last step, since a line has no direction of its own. A path ends at another point, just past the frame edge, or at a maximum length.
- **Duplicates.** A path that mostly runs beside one already kept is dropped. Whorl paths are traced last, so the others win.
- **Extra lines (added later on 2026-12-30, Matt's ask).** `extra` (default 8, 0 to 32) lines through no singularity, each seeded at the spot farthest from every line and point so far and traced both ways. A closed line stops where it meets its start. A retrace took about 17 ms in Node; a still frame in Max showed dots on them.
- **Motion.** Each dot goes out and back along its path, spread evenly over the round trip. Dots shrink and dim near a singularity.
- **Points are read from the module**, by scripting name inside the bpatcher, so its pad, menus and messages all count.
- **Drawing.** Small discs through `jit.gl.mesh` into a capture node (`docs/max-reference/mesh_capture.md`), laid over the module's picture.

Paths are retraced only when a point, type or `angle` changes.

## What was checked

- **Offline (Claude, Node, 2026-12-30):** traced paths stay within 0.01 of the field (sine of the angle between them, away from points). Under 1 ms a frame and about 2.5 ms a retrace; speed in Max was not measured.
- **In Max (Claude, still frames, 2026-12-30):** gray lines with orange dots; dragging a point on the pad moved the dot paths. The first overlay showed green and yellow: `vec(a_vec3, 1)` in the codebox did not pack the channels as meant (inferred from the fix).
- **In Max (Matt, live, 2026-12-30):** motion "looks good".
- **In Max (Matt, live, 2026-12-30):** the extra lines "look good".
- **Offline only:** the fade, the four Whorl paths and the duplicate rule have not been looked at closely in Max.

## Against Hatch and Glyph

From stills (Claude, 2026-12-30): dot paths follow long Hatch strokes well. Over Glyph they are easier to pick out, and read more as dotted lines of their own.

## What already overlaps

Nothing found that traces a tensor's lines and keeps them as paths. Looked in `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md` (searched for lines, tensor and particles, not read in full), `docs/f-reference/module-inventory.md` and `ideas/`.

- `f_tf_hatch` draws these lines as texture, with no path an object could follow.
- `f_particles` and `f_vf_advect` move things by a vecfield. Through `f_tf_axisflow` the travel direction comes from a reference, so a dot cannot keep its own heading around a half turn (inferred, not tried).
- `streamline_pathline_streakline.md` has the same route (trace in `v8`, draw as strokes) for vecfields.
- jit.fx `ge.flowfield` draws lines from an input image (from the notes; not tried).

Gates: none touched. `G-menu` would apply to a module.

## Open questions

- **Size.** At the default .012 the dots look small and sparse in a preview; .02 has not been judged.
- **Passing pairs.** An outgoing and a returning dot share a line, which likely reads as dots in twos (inferred). A return lane slightly to one side would separate them; not tried.
- **Other fields.** The script knows only `f_tf_author`'s formula. Any other tensor (`f_tf_tensormap`, `f_nematic`) would need a readback of the field, and a way to find its singularities as a list: `f_singularities` draws marks and counts them, but gives no positions.
- **Moving the singularities (not built).** A moving point bends the lines it rides, so "its line" has to be chosen: a line traced once before moving; the lines made by all the other points (exact return if only one moves); or the line now leaving it (record the path to return). Claude suggested the second; Matt chose dots instead.
- **Spec.** Draft in `.specify/f_tf_tracer/spec.md` (2026-12-30): any raw tensor in, dots alone and over a picture out.
- **Module shape.** The name is `f_tf_tracer` (Matt, 2026-12-30). It is its own module (Matt, 2026-12-30: see the spec).

## Sources

- `f_tf_author` (this library, `docs/f-reference/f_tf_author.md` and its codebox), read 2026-12-30. License: our own; its provenance section credits the Sherlock and Monro (1993) fingerprint formula. Took: formula.
- Line fields have wedge and trisector singularities; midpoint integration along an axis with the sign kept continuous. From model memory, not checked against a source. Took: idea.
- The exit bearings, the duplicate rule, the motion and the script: worked out here; no source consulted that we know of.
