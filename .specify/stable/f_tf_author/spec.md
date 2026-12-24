# Spec: f_tf_author (a tensor field you set by hand)

_Created: 2026-12-24 (Claude, offline, on Matt's "let's do all 4 suggestions"). **Status: D1 to D6 accepted by Matt, 2026-12-24 ("Accept all four"). Codebox benched and module built, benched, passed by Matt live and closed the same day. State: `tasks.md`.**_
_Backlog entry: `f_tf_authored` in `ideas/f_tf_backlog.md`. Hub: `ideas/f_tensorfield.md`._

Fingerprints are made of three things: a lean, loops, and places where three sets of ridges meet. This module makes that
kind of field from a few controls: one overall angle, plus up to four points that bend the lines around them. It needs no
picture, and every tensor renderer can draw it.

## Why

- **Nothing to plug in.** The renderers can be played with no camera or picture.
- **Two of the four point types exist only in line fields.** A vecfield can't have a half turn: its arrows would clash along a seam. No vortex module can make these.
- **A known answer.** Every value has a formula, so it can test the other tensor modules.
- **Something to blend with.** `f_tf_mix` needs a second source.

## Point types

| Name | Turn | Looks like |
|---|---|---|
| Loop | +1/2 | lines bend around the end of a line, as in a fingerprint loop |
| Delta | -1/2 | three sets of lines meet |
| Whorl | +1 | rings, a star or a spiral, depending on Angle |
| Cross | -1 | four sets of lines meet, like a saddle |

## Checked so far (offline NumPy, Claude, 2026-12-24, `.specify/stable/f_tf_strain/spike/spec_math_check.py`)

- Walking a circle around each type turns the lines by exactly the turn listed, with no jump, so there is no seam.
- A Loop and a Delta cancel: far from the pair, the lines have no net turn.

**Not tested:** how it looks, how the points feel to move, Max.

## Overlap check

- **`f_nematic`, Kinem source:** closest. It draws 1 to 4 Loop and Delta pairs on fixed moving paths. You can't place a point, pick its type or use one alone, and its solver runs underneath (`docs/f-reference/f_nematic.md`).
- `f_vf_vortex`, `f_vf_vortex_multi`: whole turns only, and they put out vecfields.
- `f_tf_tensormap` on a drawn picture: gives edges of shapes, not a chosen field.
- `ideas/singularity_index_control.md`: the same idea for vecfields. This covers the line-field half; that note stays open.
- jit.fx: none puts out a tensor texture (`docs/max-reference/jit_fx_vs_ideas.md`).

## User stories

### 1. An even grain, by hand (P1)
**Why**: the smallest useful version, and the known answer for tests.
**Independent test**: into `f_tf_glyph` with no points on.
**Verify**: test: exact values; manual: Matt turns Angle with an LFO
- **Given** no points, **then** every mark in the frame lies at Angle.
- **Given** Angle goes from 0 to 180, **then** it ends where it began, with no jump.
- **Given** Stretch goes from 1 to 0, **then** glyphs go from needles to circles.

### 2. Place and move points (P1)
**Why**: the expressive part, and the part no vecfield can do.
**Independent test**: one Loop, dragged, into `f_tf_hatch`.
**Verify**: test: turn measured around each point; manual: Matt drags points and swaps types
- **Given** a point set to Loop, **then** the lines bend around it with no seam anywhere in the frame.
- **Given** the point moves, **then** the whole field follows smoothly.
- **Given** a Loop and a Delta brought together, **then** they cancel and the grain closes over.
- **Given** all four points Off, **then** it is story 1 again.

### 3. Shape where it applies (P2)
**Why**: a field over part of the frame can sit over a live one in `f_tf_mix`.
**Verify**: test: strength follows the mask, direction unchanged; manual: Matt patches a gradient
- **Given** a picture on inlet 1, **then** the tensor is as strong as the picture is bright, and zero in black.

## Requirements

- **FR-001** Inlets: 0 messages; 1 a mask picture (optional).
- **FR-002** Outlets, float32 at the render size: 0 raw tensor, 1 packed tensor (`docs/f-reference/f_tensor_type.md`), at strength 1 and trace 1 where the mask is full, as `f_nematic` puts out.
- **FR-003** Controls: Angle; Stretch (0 to 1, directionality); Core (size of the soft spot at each point); per point, Type (Off, Loop, Delta, Whorl, Cross) and position; Bypass.
- **FR-004** Angle is the direction the marks **lie**, not the direction across them.
- **FR-005** Messages set each point's type and position, 0 to 1 from the top left.
- **FR-006** Directionality falls smoothly to 0 at each point, so nothing flickers there.
- **FR-007** A Whorl is round at any frame shape.
- **FR-008** It draws with nothing patched in. An unconnected mask means full strength, not zero.
- **FR-009** Bypass gives the neutral tensor on both outlets.
- **NF-001** At most 2 ms at 1080p (constitution, Constraint 7, typical).

## Success criteria

1. Every pixel matches the formula within the bench tolerance.
2. It draws in `f_tf_glyph`, `f_tf_hatch` and `f_tf_aniso_blur` with only `strength` set to 1 on the blur.
3. Matt makes something he would use with two points or fewer.

## Edge cases

- **Two points in the same place:** their turns add. Two Loops make a Whorl.
- **A point outside the frame:** allowed; its bend still shows.
- **A Whorl's look depends on Angle:** rings become a star after 90 degrees, with spirals between. A feature; the helpfile should say so.
- **Moving one point turns distant lines.** That is how these fields work, not a bug. If it feels wrong, a reach limit is a v2 idea; it would break the no-seam promise unless points are paired.

## Out of scope for v1

More than four points, drawing lines by hand, points that move by themselves (`f_nematic` does that), a field made from a picture, a per-pixel angle inlet.

## Decided

Matt, 2026-12-24, on Claude's proposals: "Accept all four".

- **D1 Name.** `f_tf_author`, panel name Author. Alternatives: `f_tf_grain` (close to `f_grain`), `f_tf_whorl`.
- **D2 Four points.** Two would make a simpler panel.
- **D3 Type names:** Loop, Delta, Whorl, Cross, after fingerprints. The physics names are plus and minus a half, and one.
- **D4 It opens with one Loop and one Delta**, so the first look shows what only this module does.
- **D5 Panel:** the four Type menus on top; Angle, Stretch and Core as dials; positions by dragging on a small pad. If the pad is costly, positions are number boxes in v1.
- **D6 The mask inlet is in v1.** It could wait.

The backlog held this module behind the panel-density question. That gate closed 2026-12-16; its leftovers are in `P-ui-controls`.

## Gates touched

`P-ui-controls` lists the tensor family's performance controls, and this is one of them. Nothing cleared.

## Sources

- Idea notes: `ideas/f_tf_backlog.md`, `ideas/f_tensorfield.md`, `ideas/singularity_index_control.md`. Ours. Took: idea.
- `docs/f-reference/f_nematic.md`, `f_tensor_type.md`, `f_vf_vortex_multi.md`, read 2026-12-24. Ours. Took: conventions, overlap.
- A Model for Interpreting Fingerprint Topology (Sherlock and Monro), Pattern Recognition 26(7), 1993, https://doi.org/10.1016/0031-3203(93)90006-I, not read (paper not opened). Its form as later papers quote it, from a web search summary, 2026-12-24: a constant, plus half the bearing to each core, minus half the bearing to each delta. License: not checked. Took: formula.
- The search summary's source for that formula: A Robust Approach (Qi), CVPR Workshops 2014, https://openaccess.thecvf.com/content_cvpr_workshops_2014/W01/papers/Qi_A_Robust_Approach_2014_CVPR_paper.pdf, not opened. License: not checked. Took: formula.
- Whole turns (Whorl, Cross), the complex-number form and the terms loop, delta and whorl: from model memory, not checked.
