# Plan: f_particles

_Draft 2026-11-29 (Claude offline). Decisions D1 to D10 are in `spec.md` and are Matt's until ticked in `tasks.md`._

## Architecture (proposed; the pieces marked "measured" were benched as scratch stages, none as a module)

Archetype: processor with a field inlet, **temporal** (one state loop) with a GL scene, like `f_caustic` plus a feedback loop.

```
inlet 1 (field)  -> field prep (Field: decode vecfield | Descend: 3-tap gradient of R) -+
                                                                                       v
state (N x N float32, previous frame) -> UPDATE pix (gather velocity by 4 nearest taps; wrap; respawn from the noise texture) -> state (feedback, one frame)
                                          |                                                                   [measured: T2.1, Field mode]
                                          +-> jit.gl.slab (float32 sampler) -> points mesh (n x n lattice, shader reads the state at the index)
                                                -> jit.gl.node capture 1024^2 float32, additive blend         [measured: T2.2]
capture -> COMPOSITE pix (gain, exposure curve, mix_pct, upscale to the source size, bypass_gate) -> out0 composite, out1 layer   [not measured]
inlet 0 (source + control) -> vs_inState -> composite
```

- **Update stage**: `tests/records/codebox_particles_spike.gen` is the scratch version (Field mode, state on inlet 2 for `run_temporal`). Production adds Descend, respawn and reset, and takes the state from the feedback wiring of the builder's temporal pattern. Parity mirror: `tests/records/particles_mirror.py` (extend to both modes and respawn).
- **Scatter**: `package/code/f_particles_points.jxs` and `tests/records/particles_scene.py` are the scratch scene (K meshes for cost-by-copies). Production is ONE mesh, generated into `src/f_particles/raw_ui.json` by a script the way `src/f_caustic/scatter_scene.py` writes `src/f_caustic/raw_ui.json`. The lattice is built once at load.
- **Composite**: modeled on `src/f_caustic/codebox_sheets.gen` (not read for this plan; its contract is from `docs/f-reference/f_caustic.md`): two outlets, `gain`, `expo`, `mix_pct`, `bypass_gate`.
- **Seed and respawn texture**: a shipped asset `package/media/f_particles_seed512.jxf` (shuffled jittered grid, two float32 planes) loaded as a static mod-inlet like `f_halftone`'s blue-noise file (T012, T017).
- **Builder facts to confirm (T020)**: whether the builder's `pix_chain` and raw-box layer support a temporal loop plus a raw scene in one module (`f_caustic` has the raw scene; `f_vf_advect` and `f_cgl` have temporal loops; no module has both). `build/spec.md` and `references/builder.md` are the places to read.

## Verification tiers (T001 records the choice)

1. NumPy mirrors in `tests/modules/particles/`: the update step in both modes and respawn (extend `tests/records/particles_mirror.py`), the gradient against analytic fields, the splat mirror (`particles_splat_mirror.py`), and the tier 1 behavior (convergence, tracers) kept as a record. Analytic ground truth first; mutation-check each.
2. Bench: the update stage on `tests/bench/bench.maxpat` (extend `bench_particles_spike.py` with Descend and respawn), the scatter on the module bench (`bench_particles_scatter.py`, already passing), then the SHIPPED module on the module contract bench (`tests/contracts/bench_modules.py`: `BYPASS_EXPECT`, `INPUT_SIZE`) and a whole-frame cost bench (amplified; the module bench pacing hides anything under 16.7 ms).
3. Matt's live look and the helpfile.

## Risks (known unknowns)

- **State loop plus raw scene in one module:** each ingredient has a precedent (feedback in `f_vf_advect`, a raw scene in `f_caustic`, a pix output wired into raw boxes in `f_singularities`); the combination is untried (T016).
- **The scatter reads a state texture that is itself a feedback product**: vertex texture fetch through a `jit.gl.slab` was proven for a static texture only (T2.2 fed matrices, not a loop).
- **The composite and the whole-frame cost are unmeasured**; the budget could be missed at 1080p by the sum.
- **Descend depends on an unclamped scalar** (T015: the note-60 shortfall is `f_chladni`'s out3 clamp at gain 1; fine at gain 0.5 or lower).
- **Random source**: `jit.noise` documents a `seed` but not its float32 range; a shipped seed asset (T017) avoids it.
- **Frame lag** up to two frames, inferred.
- **Two instances** and `vs_render` context sharing: `f_caustic` did not check two instances live either.
