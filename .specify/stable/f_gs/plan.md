# Implementation Plan: f_gs

**Date**: 2026-12-14
**Spec**: `.specify/stable/f_gs/spec.md` (D1 to D10 accepted by Matt) · **Tasks**: `.specify/stable/f_gs/tasks.md` · **Idea note**: `ideas/f_gs.md` · **Spike**: `ideas/f_rd_stepper_spike.md`

Written offline by Claude. Nothing was built or run. Builder facts come from reading `build/build_patcher.py` (`build_pix_chain`, `build`, `mod_inlet_lines`, `gate_button_parts`), `build/spec.md` and `src/f_cgl/definition.py`, not from building `f_gs`. Claude's choices in the four questions at the end were confirmed by Matt the same day.

## Summary

A generator: Gray-Scott at 256 x 256 float32, 16 forward Euler substeps per frame as 16 chained `jit.gl.pix` stages sharing one codebox, fed back once per frame through a hold stage as in `f_cgl`. A seed stage in front handles load, `reset`, `drop` and self-heal. Two render-size stages make the look and gradient outlets. The builder can express all of it with existing keys.

## Change 2026-12-14: the grid follows the frame

Matt asked for arbitrary aspect ratios, and for more than 341 x 192. Where this plan says 256 x 256 or a literal 256, read: a grid of about `TEXELS` texels with the frame's aspect (`render_dim` key `area`; 640 x 360 at 16:9 with `TEXELS` = 230400, kept after `bench_gs_cost.py` (T018): the cost bench gives only upper bounds, so 5 ms is not confirmed). `hold`, `pass` and the 16 steps are resized by `prepend dim`; `pass`, the steps and `enc` get `grid_w`, `grid_h`. Seeding is one patch per cell of about 57 x 57 texels, the spike's density, at one hash pair per texel. More texels means more pattern on screen, not a sharper copy of the same one. Whether a size change mid-run keeps the state is not known (inferred: the seed stage resamples it). `encg` (T025) takes the same Params.

## Stage chain

```
hold -> pass -> s01 -> s02 -> ... -> s16 -> hold          (feedback, once per frame)
                                     s16 -> enc   (outlet 0, render size, primary)
                                     s16 -> encg  (outlet 1, render size)
map inlet -> vs_inState -> in 2 of s01..s16 ; connected flag -> param src_map -> s01..s16
```

| Stage | Codebox | Size | Inlets | Params |
|---|---|---|---|---|
| `hold` | `pass` (identity) | 256, float32 | 1 | none |
| `pass` | `codebox_pass.gen` | 256, float32 | draw bang; state (cold) | `reseed`, `salt`, `drop_gate`, `drop_salt` |
| `s01`..`s16` | `codebox_step.gen` | 256, float32 | state; map (cold) | `regime`, `cell_h`, `step_rate`, `src_map` |
| `enc` | `codebox_enc.gen` | render | draw bang; state (cold) | `gain`, `bypass_gate` |
| `encg` | `codebox_encg.gen` | render | draw bang; state (cold) | `bypass_gate` |

## Builder: how each need is met

**Sixteen stages.** `definition.py` is Python, so the 16 `pix_chain` nodes and their wires are a list comprehension over one `gen` file. There is no repeat key and none is needed. Names are `#0_gs_s01` to `#0_gs_s16`. Object ids follow chain order: with four widgets the support base is `obj-50`, so `hold` 50, `pass` 51, `s01`..`s16` 52 to 67, `encg` 68 (the primary `enc` has the primary id). 19 support nodes is inside the limit of 50.

**Feedback once per frame.** The `f_cgl` shape. `draw_triggers` = `pass`, `enc`, `encg`. The bang renders `pass`, each stage's output drives the next on its hot inlet, `s16` drives `hold`, and `hold` hands the state to the cold inlet of `pass`. The order in which `r draw` reaches `pass` and the encodes can only cost one frame of display lag.

**Controls to 16 stages.** `pix_target` = the 16 step ids with `pix_shared_attrui: True`: one attrui per control with 16 cords. `regime` is a `menu`; `scale` (`pix_attr: cell_h`) and `rate` (`pix_attr: step_rate`) are dials; `gain` is a `numbox` on `enc` (widget-roles rule: a companion amount). `scale` is renamed because `@scale` is a Jitter GL object attribute. The dial's `param_connect` names `s01` only.

**Time step.** Computed in the step codebox, so a `scale` change can never leave a step that is too large: `dt = step_rate * dtmax(cell_h)`, `dtmax` = `0.4 + 0.5 (h - 2)` up to 3, then `0.9 + 0.1 (h - 3)`.

**Regime table** in the step codebox, by menu index: Gliders (0.014, 0.054), Maze (0.029, 0.057), Worms (0.037, 0.06), Mitosis (0.0367, 0.0649), as feed `a`, kill `b`. Layout R = `u`, G = `v`; background (0, 1).

**Reset.** A `raw_ui` button and the `f_cgl` raw block: load (delayed), button or `reset` message sets `reseed 1`, steps `salt`, and clears `reseed` on the third draw bang. `raw_lines` name `pass` as `obj-51` and the route outlet by index (`regime`, `scale`, `rate`, `gain`, `reset` = outlet 4).

**Drop.** A `gate_button` with `gate_param: "drop_gate"` (internal, `pix_target: "pass"`). The type supplies the button, the `drop` message and a release counted in draw bangs. While held it stamps every frame at the same places. A `raw_lines` cord from `obj-gate-drop-press` steps a counter into `drop_salt`, so each press lands somewhere new.

**Seed stage.** Per texel, in this order of priority: `reseed` or state exactly (0, 0) gives the seed field; else `drop_gate` and inside a drop patch gives (0.5, 0.25); else the state. Seed field: background (0, 1), 20 square patches of 10 texels at (0.5, 0.25) plus 0.01 noise on `u`, positions from an arithmetic hash of patch index and salt, wrapped. Drop uses 4 patches (Q2, confirmed). Self-heal must give the seed field, not the background: background everywhere would stay dead.

**Map inlet.** One `mod_inlets` entry with `state_param: "src_map"`, `fanout` = `[[s, 1] for s in steps]`, `state_nodes` = the 16 steps (the `f_wc` shape). Connected: feed = `0.1 R`, kill = `0.04 + 0.06 G`, sampled at `norm`. Problem: the connected flag lags about 180 ms at load and disconnect (`vsynth-bpatcher`), and `vs_black` decodes to feed 0, kill 0.04, held for 16 substeps a frame by a solver that keeps state. The load reset is delayed 200 ms, a thin margin, and a disconnect has no reset. A map texel with R and G both exactly 0 uses the menu's pair (Q1, confirmed).

**Containment.** The step stage clamps `u`, `v` to [0, 4]; the seed stage maps a non-finite value to 0, once per frame (FR-005). A non-finite map value needs a guard in T020. Stability tests run without the clamp, so it cannot hide a blow-up.

**Display.** `enc`: periodic 4-tap upsample of `u` (`nearest` at texel centers, as `f_cgl`'s `encv`), times `gain`, gray, alpha 1; bypass black. `encg`: central differences of `u` on the 256 grid, then the same upsample (12 distinct reads), times a fixed factor `GRAD_K`, clamped to [-1, 1], encoded `0.5 + 0.5 g`, B 0.5, A 1; bypass (0.5, 0.5, 0.5, 1). X right, Y down, per `docs/f-reference/f_vecfield_type.md`. `GRAD_K` is 10 and the `gain` default 2.4, set from the mirror's long runs at `h` 3 (Q3, T009).

**Render size.** `render_dim: {"size_stages": ["enc", "encg"]}`, both `@adapt 0`. `outlet_source: {1: ["encg", 0]}`.

**Bypass.** `bypass_mode: "param"`, `bypass_target: ["enc", "encg"]`. The solver keeps running.

## What the builder cannot do

- **No ids by name in `raw_lines`.** The reset and drop wiring hard-codes `obj-51` and route outlet indices; adding a widget or reordering the chain moves them. A contract row checks the wiring.
- **No reseed-counter or salt type.** `reset` is hand-written raw boxes copied from `f_cgl`; `drop` needs raw cords on top of `gate_button` for its salt.
- **No repeat or loop key.** Covered by Python in the definition.
- **No substep count at run time.** 16 is a property of the patcher (D3 fixes it).
- **Edit view:** how `layout.py` places 19 stages and about 100 fan-out cords is unknown until built. Cosmetic.
- **A `codebox` cannot read the frame size:** `dim` reads 1 inside a live Vsynth pix. **The spike codebox `tests/records/codebox_rd_stepper.gen` computes `dx = 1.0 / dim.x`; the module must use the literal 256**, or every tap reads the same texel and nothing diffuses (inferred from the `dim` rule; `tests/build/test_render_dim.py` rejects a `dim` read without `render_dim`).

## Stability between the tested points

Observed (NumPy): `dt` 0.4, 0.9, 1.0 at `h` 2, 3, 4 ran; every spike run at 0.95 of `h²/8` stayed finite and every run at 1.1 blew up; a large `dt` at `h` 4 could also kill the pattern without blowing up. **Inferred:** the interpolated `dtmax` is safe at other `h`. It stays under 0.83 of `h²/8` by arithmetic, but that bound covers diffusion only, not the reaction, and not map values. So the mirror test (tasks T008) runs `h` = 2 to 4 in steps of 0.25 at `dtmax(h)`, every regime and the four map corners, with no clamp: finite, bounded, no grid-scale checkerboard, and not died out where the same regime lives at `h` 3. A control run at 1.2 `h²/8` must blow up.

## Cost

Constitution target: 5 ms at 1080p. Substeps at most about 3.4 ms (inferred, twice a measured chain of 8). `enc` and `encg` are unmeasured; `f_cgl`'s render stages were upper bounds of about 0.7 ms each at 1080p. With a `pass` of about 0.3 ms the sum is about 5.1 ms, an upper bound by addition (inferred), so **the target is not yet shown to be met**. Measure at tasks T030. If it is over: merge the two encodes' reads first, then ask Matt about 12 substeps (D3) or a gates row.

## Verification

Tiers 1 (mirror, `tests/modules/gs/`) and 2 (bench: stages, a 20-substep chain to 1e-4, module, cost) then tier 3, Matt's look. Module goes straight from codebox to built patcher.

## Questions, answered

Matt accepted all four recommendations (in chat, 2026-12-14, "Accept all four"). The alternatives are kept as the record.

- **Q1. Black areas of the map.** Recommendation: a texel with R and G exactly 0 uses the menu's regime. It removes the load and disconnect damage, and it means a map cannot use pure black to say "feed 0". The alternative keeps D7 literally and accepts a damaged field after a cable is pulled, fixed by `reset`.
- **Q2. `drop` while held.** Recommendation: keep stamping while held (what `gate_button` does), 4 patches per press. Alternative: one stamp per press.
- **Q3. Gradient strength on outlet 1.** Recommendation: one fixed factor chosen from the mirror, no control; `gain` affects outlet 0 only. Alternative: `gain` scales both.
- **Q4. Menu place.** D10 says "with the other PDE generators", but the PDE category was removed 2026-12-11. Recommendation: Patterns, beside Complex Ginzburg-Landau (`src/f_modules/menu.py`).

## Sources

- Spec and its sources: `.specify/stable/f_gs/spec.md` (VisualPDE, MIT).
- Idea note: `ideas/f_rd_stepper_spike.md`; codebox `tests/records/codebox_rd_stepper.gen`. Took: formula, constants.
- Chain, seed, reset and encode shapes: `src/f_cgl/`, this repo. Took: structure.
- Arithmetic hash "Hash without Sine" (David Hoskins), as used in `src/f_cgl/codebox_seed.gen`; license file `package/licenses/hash-without-sine-MIT.txt`. License: MIT. Took: code.
