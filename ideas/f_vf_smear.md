---
theme: vector-field
status: concept
checked: 2026-12-13
summary: Continuous streamline blur to remove the sample banding of f_vf_streak; LIC is the cheaper first prototype.
axes: derived, signal-filter, field
---

# f_vf_smear

_History: Idea — single-pass version limited; full realization requires multipass. Last updated: 2026-06-09._

**Addendum 2026-12-13 (Claude, offline; from module docs and `.specify/unlock_pilot.md`; nothing run).**
The multipass question below has an answer since: a plain forward chain of `jit.gl.pix` has no frame delay
(`docs/max-reference/intraframe_multipass_architecture.md`). `f_tf_hatch` is also a working LIC, but it follows a tensor
axis, not a vecfield.

## Concept

True spatially-continuous directional blur along field streamlines — the effect f_vf_streak approximates but doesn't fully achieve at longer lengths. At 8 steps, f_vf_streak's discrete sampling becomes visible as overlapping exposures. f_vf_smear addresses this.

## Two approaches

**LIC single-pass variant:** Convolve a procedural noise texture along the streamline rather than sampling source color at each step. Gives continuous-looking streaks at any length because noise provides sub-pixel variation. Source image colors the LIC streaks (multiply or overlay). Visually distinct from averaging source samples — shows field geometry as fiber texture rather than smearing image content. Worth prototyping first as a scratch patch.

**Multipass iterative:** Each pass adds one more step of integration along the streamline. N passes = N effective steps without fixed unroll budget. Step count becomes a runtime parameter. Still single-frame (no temporal memory), just computed incrementally. Requires ping-pong texture setup.

## Relationship to other consumers

- `f_vf_streak` — the single-pass approximation; works well at low-to-mid length
- `f_vf_glow` — single-pass, accumulates color along a straight line; different visual register
- `f_vf_smear` — this; true continuous smear
- `f_vf_advect` — temporal transport with feedback; different architecture and visual character

## Notes

- LIC prototype is the right first step — may be sufficient without multipass complexity
- Multipass architecture needs a dedicated design session on Max feedback mechanisms before speccing
- Study Vsynth's own feedback patterns before designing architecture

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

True continuous streamline blur (fixes the visible discrete-sample banding in `f_vf_streak` at long lengths). LIC single-pass or multipass-iterative; LIC flagged as the cheaper first prototype.
