# Spec: f_tf_hatch, Lines style (continuous lines that grow along the tensor)

_Created 2026-12-27 (Claude), first as a separate module `f_tf_stripes`. **Matt, 2026-12-27: "Put it in hatch".** The choices under "Proposals" are Claude's, not decided._
_Idea note: `ideas/f_tf_stripes.md` (mechanism, observations, overlap, sources). Not repeated here. `spec.md` still describes the Strokes style._

A **Style** menu on hatch: Strokes (today's renderer, the default) or Lines (unbroken, evenly spaced lines along the same
tensor). Lines has memory, so its lines grow, move and rejoin.

## User stories

### 1. Nothing changes unless asked (P1)
**Verify**: test: the Strokes mirror tests and bench pass unchanged; drift and contract tests
- **Given** a saved patch or the defaults, **then** hatch looks and costs as before (the idle cost is measured, T101).

### 2. Lines that follow a picture (P1)
**Verify**: test: mirror on synthetic fields (spacing, direction, no breaks); manual: Matt with a camera
- **Given** Lines and a coherent field, **then** lines run along its axis at the set spacing, through half-turn defects without a seam.
- **Given** a still picture, **then** the lines settle without flicker. Even and curved fields come to rest; around defects a little
  movement remains (T103, and the midpoint step below).
- **Given** a moving picture, **then** the lines follow it without restarting.
- **Given** a switch to Lines, **then** lines are visible within one second with no button pressed.
- **Given** nothing is patched, **then** the output is black.

### 3. Play it (P2)
**Verify**: test: every control at both ends for 200 frames, no NaN, no dead frame where it should draw; manual: Matt

| Controls | Strokes | Lines |
|---|---|---|
| Line (soft to hard), Offset, Contrast, Floor | yes | yes |
| Length, Grain, Density, Coh Floor | yes | hidden |
| Spacing, Bite (how hard it sharpens), Soften (smooths the field), Tone, restart | hidden | yes |

## Requirements

- Outlets as today: 0 styled, 1 soft field. Bypass: black on both.
- Spacing is in frame heights; the look does not change with render size, and lines are not stretched on a wide or tall frame.
- Cost: Lines at most 5 ms at 1080p (hatch's gate), at defaults. Strokes stays inside its gate with the idle stages in.

## Proposals to confirm

- **L1 Names:** menu "Style", entries Strokes and Lines.
- **L2 Working size:** the Lines loop runs on a grid of about 518,000 texels in the frame's shape (960 x 540 on 16:9).
- **L3 Second inlet:** in Lines it is the picture that Tone follows (line width); in Strokes it stays the stroke texture.
- **L4 Panel:** the controls swap with Style, as in the table.
- **L5 Soften:** acts on Lines only, so Strokes is untouched.
- **L6 Dial ranges** (from the mirror, T103): Spacing 4 to 30 texels of a 540-row grid (0.0074 to 0.056 frame heights; the low end was 6 until Matt asked for finer lines, 2026-12-27; in the mirror 4 is clean, 3 is faint at Bite 4), default
  12; Bite 4 to 10, default 4; the noise 0.005 to 0.3, default 0.02 (a message only: its "Restless" dial was removed on Matt's word, 2026-12-27). Below these, lines do not grow: Bite 4 fails at
  spacing 40, and with no noise a fresh start stays flat.

## Not in this round

Stamped or tapered brush strokes; two crossed line sets (use two copies with Offset); color.

## Strokes redrawn as shapes (2026-12-27, Matt)

Matt asked what strokes drawn as shapes would change, then for a mock, a test shader, and to build it in place of the
smear. This supersedes the streamline march of `spec.md` / `plan.md` for Strokes. Choices made by Claude in the build,
not yet confirmed: **Grain** is relabeled **Width** (message name kept); a connected texture is the brush; strokes
shorten to a fifth as coherence falls to 0; Contrast sets how different the strokes' grays are. Lines is unchanged.
