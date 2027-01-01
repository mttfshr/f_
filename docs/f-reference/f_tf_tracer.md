# f_tf_tracer

**Type:** Processor (f_tensor consumer, draws)
**Status:** Built 2026-12-30. Center map outlet and links between dots added 2026-12-31. Script tests 33/33 (offline). Codebox bench 4/4 (before links; no codebox changed), module bench 14/14 and contract bench 2/2 (Claude, in Max, before Link's top went from 0.2 to 0.3). Drift, Beads, the marks from outlet 2 and the links pass Matt's live look (2026-12-30, 2026-12-31). Not tested: saving and restoring a preset.

---

## What it does

Puts **moving dots on the lines of a tensor field**. It has two modes:

- **Drift:** dots are born on strong edges and travel along them, both ways. With a camera through `f_tf_tensormap`, people and objects read as moving outlines.
- **Beads:** dots travel out and back on the lines that leave the field's singularities (the Loop, Delta, Whorl and Cross points), and on others spread through the gaps. For fields that hold still, such as `f_tf_author`'s.

**Links** (off by default) draw a line between two dots that come near each other. The line holds while they move apart, thinning and fading, and breaks when stretched too far. Because dots travel both ways along the lines, the links stretch, turn and snap: threads pulled out by the field's own motion.

The other tensor renderers draw still marks; here the marks move. A line has no head or tail, so the dots go both ways.

---

## Signal Flow

```
in0 tensor -> field (average onto a small grid) -> readback -> script (moves the dots) -> mesh -> capture -> dots -> out0
in1 picture (optional) ------------------------------------------------------------------------------> over -> out1
                                                 script -> second mesh (squares) -> capture -> map -> out2
```

The dots are a `v8` script and one mesh (`package/javascript/f_tf_tracer.js`); the rest is four small pix stages. It draws at the render size.

---

## Parameters

| Param | Label | Modes | Range | Default | Description |
|---|---|---|---|---|---|
| `mode` | Mode | - | Drift, Beads (0-1) | Drift | Which behavior. A change clears the dots. |
| `count` | Count | both | 10-8000 | 3000 (Drift), 100 (Beads) | Most dots at once. In Drift, few edges mean fewer dots. |
| `speed` | Speed | both | 0-2 | 0.15, 0.25 | Frame heights a second. |
| `threshold` | Thresh | Drift | 0.01-2 | 0.5 | How strong an edge must be to carry dots. It depends on the source. |
| `motion` | Motion | Drift | 0-1 | 0.5 | 0: dots on every strong edge. 1: only on edges that are changing. Between: a still edge shows about 1 - Motion of its dots. |
| `life` | Life | Drift | 0.1-8 | 1.5 | Seconds a dot lasts, give or take. |
| `extra` | Extra | Beads | 0-32 | 8 | Lines through no singularity, in the widest gaps. |
| `tail` | Tail | both | 0-0.5 | 0.35 | Length of each dot's tail, in seconds. |
| `size` | Size | both | 0.001-0.06 | 0.006, 0.016 | Width of a dot, as a share of the frame height. |
| `fade` | Fade | Beads | 0-0.3 | 0.12 | How far from a singularity the dots start to fade. |
| `mark` | Mark | both | 0-0.2 | 0 | Width of each dot's square in the center map (out2), as a share of the frame height. 0 is off. One value for both modes. |
| `bonds` | Bonds | both | Any, Across (0-1) | Any | Which dots link. Any: any near dot. Across: only if each lies 60 degrees or more to the side of the other's line. Tested when the link forms; a held link may turn any way. A change drops the links. |
| `link` | Link | both | 0-0.3 | 0 | Dots nearer than this link, as a share of the frame height. A dot takes its nearest first. 0 is off. |
| `snap` | Snap | both | 1-8 | 3 | A link breaks when its dots are farther apart than Link times this. |
| `bypass` | (toggle) | both | 0/1 | 0 | Black on out0, the picture alone on out1, an empty map on out2; the script stops. |

The names above are the messages inlet 0 takes, except `bypass`, which is the panel switch only. `timing 1` (no control) prints script time and the number of links to the Max window every 5 s.

**Only the current mode's controls show**, and each mode keeps its own Count, Speed and Size.

---

## Inlets

| Inlet | Content | Unconnected |
|---|---|---|
| 0 | Raw tensor (`f_tensor_type.md`, outlet 0 of a producer), and messages | No dots |
| 1 | Picture the dots go over (optional). It does not steer the dots | Black |

---

## Outlets

| Outlet | Content |
|---|---|
| 0 | The dots alone, white on black, with their links |
| 1 | The same over the picture at inlet 1 |
| 2 | Center map, float32, for `f_vf_seeds` inlet 4: in a square around each dot, R, G = the dot's center (0 to 1, y down), B = half the square's width in frame heights, A = 1. Elsewhere, and everywhere at Mark 0 or on bypass, (-1, -1, 0.0001, 1) |

The squares shrink and grow as dots fade in and out. Where two overlap, the later dot covers the earlier one. In Beads a center can lie up to 0.05 frame heights outside the frame, as the lines are traced that far.

---

## Typical use

```
camera -> f_tf_tensormap (outlet 0) -> f_tf_tracer inlet 0        outlines of whoever is there
camera ------------------------------> f_tf_tracer inlet 1        the same, drawn over the picture
f_tf_author (outlet 0) -------------> f_tf_tracer (Mode Beads)    a set field's structure
```

**A mark on every dot** (`f_vf_seeds`; see its "Center map"):

```
f_tf_tracer out2 (Mark 0.07) -------------------------> f_vf_seeds inlet 4
a shape texture (an arrow) ---------------------------> f_vf_seeds inlet 0
tensor producer out1 -> f_tf_axisflow (Along) --------> f_vf_seeds inlet 1     turns the marks along the lines
picture (optional) -----------------------------------> f_vf_seeds inlet 3     colors them (Color Mode 1)
```

On `f_vf_seeds`: Size 0.2 (a mark as wide as its square), Stretch 0, Strength 1, Bomb 0. Values that read well (Matt, live, 2026-12-31): an arrow; Count 120 in Drift, 150 in Beads; Mark 0.07. At Mark 0.15 the marks cut into each other, which bothers a little.

---

## Notes and limits

- **A dot holds at most 3 links.** A link goes when either dot dies, is reborn or is hidden (Motion, or a lower Count). In Beads a dot moved to another line, by a Count change or a retrace, loses its links.
- **Links are no brighter than the fainter of their two dots,** and 0.35 of the dot's width, thinning to half that and fading to 0.15 near the break length. Both are fixed.
- **Links change in character around 2,000 dots** (Matt, live, 2026-12-31).
- **Across makes few links in Beads at a low Count,** as dots on the same line are refused. Raise Count or Link.
- **Links are not saved in presets;** the three controls are. The center map does not include them.
- **Links cost more:** at 1080p, Drift, 3,000 dots and Link 0.05 they added 1.0 ms a frame with Any, 1.5 with Across, and 1.3 with Any at Motion 0, about 4,200 links (`.specify/stable/f_tf_tracer/probe_cost_links_20261231.txt`). The tracer is then about 2.6 to 3.1 ms. Links longer than 0.05 were timed only offline.
- **Marks cut each other where dots crowd,** as on a small ringed shape in Drift. Lower Mark or Count.
- **The center map costs more:** with 3,000 dots at 1080p and Mark 0.04 it added 0.65 to 2.2 ms a frame (`.specify/stable/f_tf_tracer/probe_map_cost_20261231.txt`).
- **Motion reads changes in the field, not in the picture.** An edge sliding along itself does not change it, so at Motion 1 an arm moving sideways can lose its top and bottom outlines. Camera noise or a change of light can read as movement.
- **With a set field nothing changes**, so Drift at Motion 1 shows no dots.
- **Busy scenes are hard to read.** On a movie clip, foliage and fences filled with dots and the moving figure did not stand out (scratch patch, before the module).
- **Beads is for fields that hold still.** On a moving or noisy field the singularities jump and the dots jump with them (offline probes, `tests/modules/tf_tracer/`).
- **At most 32 singularities and 64 lines** are kept in Beads. Two half turns close together read as one Whorl or Cross.
- **Cost, Drift at 3,000 dots and 1080p:** script about 1.7 ms a frame and mesh draw 0.3 to 0.4 (scratch patch, Matt's run, 2026-12-30), about 2.1 in all, accepted over the 2 ms budget. The three picture stages add at most 1.8 ms (upper bounds, not resolved). The module was not timed at 1080p; Beads retracing was not timed in the module.

---

## References

- The formula for the angle of the lines that Beads' tests check against, and the names loop, delta and whorl, are `f_tf_author`'s (`f_tf_author.md`): Sherlock and Monro (1993), https://doi.org/10.1016/0031-3203(93)90006-I, not opened.
- Drifting particles with lifetimes, born by edge strength; finding singularities by how much the line turns around them; midpoint steps along a line field: standard methods, from model memory, not checked against a source.
- Linking particles by distance, grid neighbor search and breaking stretched bonds: standard methods, from model memory, not checked against a source.
- The motion measure, the thinning, the duplicate rule, the dots' out-and-back motion, the sideways condition of Bonds Across, the link fades and the script were worked out here; no source consulted that we know of.

---

## Source Files

`src/f_tf_tracer/{definition.py,codebox_field.gen,codebox_dots.gen,codebox_over.gen,codebox_map.gen}`, `package/javascript/f_tf_tracer.js`, `package/patchers/f_tf_tracer.maxpat`. Spec, plan, tasks: `.specify/stable/f_tf_tracer/`. Tests: `tests/modules/tf_tracer/`.

## Provenance

- **Used:** wedge and trisector singularities and winding numbers, midpoint integration, and particles born by edge strength and change, and linking near particles with a grid search and bonds that break when stretched: from model memory, not checked. The fingerprint formula of Sherlock and Monro (1993, https://doi.org/10.1016/0031-3203(93)90006-I), through `f_tf_author`, as the field Beads is tested on. Idea note: `ideas/f_tf_tracer.md`. This library's `f_tf_author`, `f_tensor_type.md` and capture method for formats and drawing.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the tracing rules, motion measure, thinning, the sideways bond rule, link fades, shaders and script; no source consulted that we know of.
- **How known:** recorded at the time (2026-12-30), in `ideas/f_tf_tracer.md` and `.specify/stable/f_tf_tracer/spec.md`.
