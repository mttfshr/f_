# Spec: f_tf_stripes (continuous lines that grow along a tensor field)

_Created: 2026-12-27 (Claude). **Status: Matt chose a new module after seeing the scratch patch ("Good when moving"). D1 to D6 below are Claude's proposals, not decided.**_
_Idea note: `ideas/f_tf_stripes.md` (mechanism, observations, overlap, sources). Not repeated here._

A raw tensor goes in; unbroken, evenly spaced lines that follow it come out. It has memory, so lines grow, move and rejoin.
`f_tf_hatch` is unchanged and stays the separate-stroke renderer.

## User stories

### 1. Lines that follow a picture (P1)
`picture -> f_tf_tensormap -> (f_tf_smooth) -> f_tf_stripes`.
**Verify**: test: mirror on synthetic fields (spacing, direction, no breaks); manual: Matt with a camera
- **Given** a coherent field, **then** lines run along its axis at the set spacing, through half-turn defects without a seam.
- **Given** a still picture, **then** the lines settle and hold without flicker.
- **Given** a moving picture, **then** the lines follow it without restarting.

### 2. Start and restart (P1)
**Verify**: test: mirror from a zero state; manual: Matt loads it
- **Given** a tensor is patched in, **then** lines are visible within one second with no button pressed.
- **Given** `restart`, **then** the lines grow again from noise.
- **Given** nothing is patched, **then** the output is black.

### 3. Play it (P2)
**Verify**: test: every control at both ends for 200 frames, no NaN, no dead frame where it should draw; manual: Matt
- Spacing, Bite (how hard it sharpens), Turn (0 along, 1 across), Soften (smooths the field), Tone (width follows a
  picture), Floor (hide lines where the field is weak), Restless (noise fed in).

## Requirements

- Inlets: 0 raw tensor (`f_tensor_type.md` outlet 0) and controls; 1 picture for Tone, optional.
- Outlets: 0 lines, luma on black; 1 the soft field before the line threshold, for downstream use.
- Look independent of render size: Spacing is in frame heights.
- Aspect follows the render; no stretched lines on a wide or tall frame.
- Bypass: both outlets black, as hatch (a tensor has no picture to pass through); the loop keeps running.
- Cost target: at most 2 ms at 1080p (the library's typical module), at defaults.

## Proposals to confirm

- **D1 Name and title:** `f_tf_stripes`, "Stripes".
- **D2 Working size:** the loop runs on a grid of about 518,000 texels at the frame's shape (960 x 540 on 16:9); the last
  stage draws at render size.
- **D3 Outlets:** the two above. No across or along position outlets in the first version (`f_engrave` has them).
- **D4 Tone:** in, with the picture on inlet 1. Without a picture, Tone does nothing.
- **D5 Floor:** default 0.05, as in the scratch patch; 0 fills the whole frame.
- **D6 Soften:** inside the module (two blur passes on the tensor), so lines do not break up on noisy pictures.

## Not in the first version

Stamped or tapered brush strokes; two crossed line sets (use two copies with Turn); color.
