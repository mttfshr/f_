---
theme: standalone
status: research
checked: 2026-12-21
summary: Hub for 22 ideas that do not center on jit.gl.pix: what a pix cannot do, which Max objects can, and the drawing part most of them share. Nothing run.
axes: n/a
---

# Beyond pix: ideas built on other Max objects

_History: 2026-12-21, Claude with Matt in chat. Matt asked what f_ is overlooking outside shaders, then narrowed it to "ways to incorporate other max/jitter/gen objects that aren't jit.gl.pix". Written offline from the repo, the installed Vsynth 1.7.0 and the Max 9.2.0 refpages; nothing was run in Max._

## Gist

78 of the 84 patchers in `package/patchers/` use `jit.gl.pix` (counted 2026-12-21). `f_caustic` and `f_particles` draw through a mesh, and `f_timemap` reads through a slab. A pix computes each pixel separately from the textures it reads, so other objects earn a place where that fails:

| Limit of a pix | Objects that get past it |
|---|---|
| Things that touch: no bodies or contacts | `jit.phys.*`, `jit.gl.multiple` |
| Growth, where each step depends on the last | `v8`, `jit.gl.mesh`, `jit.linden` |
| Order along a line: no access to a neighbor's new result | `jit.scanslide`; `gen~` with `jit.peek~` and `jit.poke~` |
| Events, decisions and memory of what happened | `v8`, `gen`, `mtr` |
| Compute that writes anywhere | `jit.web` with WebGPU (untested) |

## The 22 ideas

| # | Idea | Note | |
|---|---|---|---|
| 1 | Jammed grains | `jammed_grains` | new |
| 2 | Merging drops | `rain_on_glass` | added |
| 3 | Breakable sheet | `cracks_craquelure` | added |
| 4 | Foam as a graph | `foam_coarsening` | added |
| 5 | Growing line | `growing_line` | new |
| 6 | Branches seeking light | `dendrites_fractal_growth` | added |
| 7 | Grammar growth | `grammar_growth` | new |
| 8 | Field lines | `streamline_pathline_streakline` | added |
| 9 | One-line picture | `one_line_picture` | new |
| 10 | Relaxed points | `seed_distribution_beyond_grid` | added |
| 11 | Point morph | `point_morph` | new |
| 12 | Hands as anchors | `reader_anchor` | added |
| 13 | Sync loss with a real lock | `sync_loss_state` | added |
| 14 | Slow scan | `slow_scan` | new |
| 15 | Solver as sound | `solver_sound` | new |
| 16 | Chaotic circuits at audio rate | `chaotic_circuits` and `strange_attractor_density` | added |
| 17 | Firefly clocks | `firefly_clocks` | new |
| 18 | Defect tracker | `defect_events` | added |
| 19 | Gesture loops | `gesture_loops` | new |
| 20 | Homeostat | `homeostat` | new |
| 21 | Slow solves | `f_conformal_fill` | added |
| 22 | Browser solver | `browser_solver` | new |

"New" means a note written for it; "added" means a dated section in an existing note.

## The shared point and line renderer

Ideas 1 to 11 mostly need the same part: take a changing list of points or lines and draw it into a texture. Likely shape (inferred): a matrix from `v8` or the physics objects, into a `jit.gl.mesh` or `jit.gl.multiple`, inside a `jit.gl.node @capture 1`. `f_caustic`, `f_particles`, `vs_xyz_disp` and `vs_title_generator` are precedents for the capture. The first spike (`jammed_grains.md`) should build it for reuse.

**Main unknown:** how many points `v8` or the physics engine can handle at 60 fps.

## Suggested order (Claude's, not a decision)

1. `jammed_grains.md`: tests contact and builds the renderer.
2. `seed_distribution_beyond_grid.md` (relaxed points): answers an old wish of Matt's.
3. `sync_loss_state.md`: a small `gen~` job.
4. `homeostat.md`: tested offline and closed 2026-12-21, not built (Matt).

## Decided

- Matt, 2026-12-21: point data and instancing are back in scope for flat 2D work, to allow the physics spike. This revises his 2026-12-06 decision; full 3D stays out (`touchdesigner_gap_survey.md`).
- Matt, 2026-12-21: capture all 22.

## Set aside, and why

- **Vsynth's vector family:** Matt has no oscilloscope and calls it interesting but not high priority. `vector_audio2tex` would show a path as a texture without one.
- **`jit.gen`, `jit.pix`, `jit.expr`:** the same per-cell model as a pix, on the CPU.
- **`jit.gl.tf`:** GPU particles, which `f_particles` does another way.
- **`jit.geom.*`, `jit.gl.isosurf`, `jit.gl.volume`:** lead into full 3D, which is out of scope.
- **Raised earlier in the chat, not among the 22:** `f_util_scalar` (has a draft spec), `f_util_envelope`, a cue list (`f_util_row_engine.md`) and trigger generators (`dspless_control_modules.md`) all have homes already.

## Gates touched

- The constitution's codebox-first rule: a physics or growth module may need a new exception (Matt's call when one is built).
- `P-cores-sibling-reader` holds ideas 12 and 18 in part; `P-pattern-gen` holds the notes for 3, 4 and 6. Nothing cleared or reopened.

## Sources

- Matt, chat 2026-12-21.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/`, plus the bundled Jitter Tools, Jitter Geometry and jit.mo packages, digests read 2026-12-21. License: not checked. Took: idea.
- Vsynth 1.7.0 (Kevin Kripper), installed package, patcher object lists read 2026-12-21. License: CC BY-NC 4.0 per `docs/vsynth-reference/module-inventory.md`. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md`, `jit_fx_vs_ideas.md`, `jit_vision.md` and `cv_jit.md`, `.specify/gates.md`, `ideas/INDEX.md`, read in whole or part 2026-12-21. Took: nothing.
