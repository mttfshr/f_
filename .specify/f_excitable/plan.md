# Plan: f_excitable

Spec: `spec.md`. Evidence: `ideas/f_excitable_spike.md`, `ideas/f_excitable_spike.py` (NumPy). Created 2026-12-17 (Claude, offline). Pattern: `f_gs` (`docs/f-reference/f_gs.md`, `src/f_gs/`), whose pass / step x S / enc stages this reuses.

## Approach

1. **Mirror first** (`tests/modules/excitable/excitable_mirror.py`), lifted from the spike script: FHN step (eps 0.08, a 0.5, b 0.8, h 1, dt = rate x 0.2), stimulus kick (abs luma difference above a floor, u capped 1.8), hash kicks for Noise, spiral-pair seed. Tests reproduce the spike's disc behaviors and the keep-alive table.
2. **Codeboxes** (`src/f_excitable/`): `pass` (hold, reseed, state clamp, stimulus kick, noise kick), `step` x 8 (one Euler substep each, stage-gated by rate), `enc` (upsample to render size, u mapped to gray) and `encv` (v as gray). The stimulus luma difference needs a held previous frame: a `stim` stage that feeds its own output back (R luma, G kick, B valid).
3. **Module** from `definition.py` via `build/build_patcher.py`: inlet 0 ctrl, inlet 1 stimulus; outlets as the spec. Panel by the `vsynth-bpatcher` rules.
4. **Bench** (Matt's go, Max foreground): GPU against mirror, two render sizes, cost per stage with upper bounds stated. Then close-out: reference doc, helpfile, README and demo rows, credits, menu (PDE), preflight.

## State

One RG float32 texture (u, v) at the `f_gs` grid size (about 230,400 texels, frame aspect), ping-ponged through the 8 steps; the previous stimulus luma in a second small texture; reset tag as `f_rivalry` / `f_gs` do.

## Risks

- Cost: inferred about 5 ms by upper bounds at 8 substeps plus stimulus and encode; the bench settles it. Fall back to fewer substeps or a smaller grid.
- Real-camera noise through the floor: untested; Matt's clip.
- Hash histogram on the real grid (as `f_ca`).
