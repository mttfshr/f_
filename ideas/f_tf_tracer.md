---
theme: vector-field
status: building
checked: 2026-12-30
summary: Two modes: Drift (dots along camera outlines; scratch patch reads well on webcam) and Beads (round trips on set fields). Spec rewritten; Motion from field changes passed its probes.
axes: authored, signal-marks, field, object
---

# f_tf_tracer: dots on tensor lines

_History: 2026-12-30, Claude with Matt in chat. Matt asked whether things could be animated along tensor lines, for one singularities traveling down and back. Matt chose to leave the singularities put and send dots. A scratch patch was built, run in Max and adjusted the same day. Matt: motion "looks good", and the scratch patch stays as it is. The same day Matt named it `f_tf_tracer`; the note was `tensor_line_dots.md` before that, and the scratch files keep their names._

## Design for camera input (2026-12-30, not built)

_History: later on 2026-12-30, Claude with Matt in chat. After the moving-field probes failed, Matt asked to talk the technique through before deciding anything, then asked for this to be written down before anything is built. Nothing here has been run on a camera. The sections below this one describe the earlier design (dots on lines from singularities)._

### What Matt decided (2026-12-30)

- The picture in mind is **camera input**, with dots traveling along the tensor lines of people and objects in motion. `f_nematic` is "far too chaotic".
- **Mostly outlines.** Dots are born only on strong edges, so people read as moving contours.
- **One control** runs from all strong edges to moving edges only.
- **One module with two modes, Beads and Drift. Drift is built first.** (Claude proposed; Matt: "Yes, record it".)

### The two modes

| | Beads | Drift |
|---|---|---|
| Movement | Out and back on traced lines from singularities (the sections below "Gist") | Each dot follows the line under it (this section) |
| For | Set fields; still pictures without noise | Camera input; should also work on set fields (not tried) |
| Not for | Moving or noisy fields, where dots jump | Showing where the singularities are |
| Own controls | none yet | Threshold, Motion, Life |
| State | Scratch patch works, spec written, probes pass on set fields | Design only, never run |

Both read the field and draw dots; Count, Speed, size and color can be shared. The cost is two movement systems to build and test, and a panel where some controls do nothing in one mode. Fallback if that gets awkward: two modules.

### The technique (proposed by Claude)

Each dot keeps its own position and heading. No lines are traced and no singularities are found.

1. Get the field from the camera by the method of `f_tf_tensormap`. Its lines run along edges.
2. Compare each frame with the one before to see where the picture changed.
3. Birth: on edges stronger than **Threshold**, weighted by **Motion**. At 0 every strong edge; at 1 only strong edges that are changing, so someone who stops fades out; between, still edges get a few dots.
4. Each frame a dot takes one step along the line under it, keeping the sign that continues its last step. Half set off each way, so an outline does not look like it rotates.
5. Death: when its edge falls under Threshold, or after about a second (**Life**).

Controls: Threshold, Motion, Count, Speed, Life, tail length.

**Changed in the spec (Matt, 2026-12-30):** step 2 compares the field with itself over time, not camera frames, so one cord is enough. Untested.

### Why not whole lines

The earlier design places a dot at a distance along a traced line, so a small change in the field moves every dot downstream. Offline probes (Claude, 2026-12-30, `.specify/f_tf_tracer/probe_offline_20261230.txt` and `probe_smooth_20261230.txt`): on moving fields 1 dot in 20 jumped 20% of the frame height or more, and a limit set in advance was met in 1 of 24 cases. A dot with its own position cannot jump. Set aside: gliding toward the new place on a traced line (during a big jump the dot cuts across the field).

### Movement

The field gives the direction of an edge, not where the edge is going, so dots on a swinging arm are left behind. In the order Claude would try them: short lives; a small nudge sideways toward the strongest part of the edge; carrying dots by measured motion (`f_vf_lk` gives such a field).

### Not known

- Which settings Matt's webcam view used, and how far Motion was tried.
- How much camera noise disturbs it.
- How many dots a script can move. A few thousand is the guess; drawing has not been measured, and the dots may need to live on the GPU.
- Grid size. 96 on the long side was chosen for placing singularities and is probably too coarse for outlines (a cell is 20 px at 1080p).

### First try (2026-12-30)

- **Built:** `scratch/tracer/drift.maxpat` with `drift.js` (gitignored, this machine). Grid 192 on the long side, 3,000 dots with two-segment tails, birth and travel as above; no nudge toward edges, no carrying by motion.
- **In Max (Claude, movie clip):** 60 fps, script 1.0 to 1.4 ms. The first settings (threshold 0.2, speed 0.08, tail 0.15) read as static; threshold 0.5, speed 0.15 and tail 0.35 gave streaks along edges. Textured areas (foliage, fences) still fill and the person does not stand out much.
- **In Max (Matt, live, webcam):** people read as moving outlines ("Yes, they read").
- **Offline (Claude):** at Motion 1, edges sliding along their own direction get no dots.

### What overlaps the new design

- **A near version can be patched today, not tried:** camera → `f_tf_tensormap` (outlet 1) → `f_tf_axisflow` → `f_particles`. It moves particles along image edges. From the docs, it differs in ways that matter here (inferred): every particle on an edge takes its sign from one reference direction, so there are no two-way streams; flow fades to nothing on edges across that direction; particles are born on a fixed grid or at random, not on edges; nothing gates them by movement; there are no tails.
- `f_vf_lk` measures motion. `f_vf_streak` and `f_tf_hatch` draw along these lines as texture, with nothing that travels.
- `ideas/moving_dots_spike.py` looked at dots following a picture's brightness, not traveling along its edges.
- Gates: none touched. `G-menu` would apply to a module.

### Options left open

- Build a rough scratch patch on a webcam first, then rewrite the spec and plan.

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

- `docs/f-reference/f_particles.md` and `f_tf_axisflow.md` (this library), read in part 2026-12-30. License: our own. Took: nothing; compared.
- Drifting particles along a line field, with lifetimes and birth weighted by edge strength and frame difference. From model memory (painterly and flow-field rendering practice), not checked against any source. Took: idea.

- `f_tf_author` (this library, `docs/f-reference/f_tf_author.md` and its codebox), read 2026-12-30. License: our own; its provenance section credits the Sherlock and Monro (1993) fingerprint formula. Took: formula.
- Line fields have wedge and trisector singularities; midpoint integration along an axis with the sign kept continuous. From model memory, not checked against a source. Took: idea.
- The exit bearings, the duplicate rule, the motion and the script: worked out here; no source consulted that we know of.
