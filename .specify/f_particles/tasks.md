# Tasks: f_particles

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-29 (Claude, with Matt). **No module code yet.** Evidence so far is in the spike `ideas/f_particles_spike.md` (tier 1 NumPy, T2.1 and T2.2 benches).

Record format: date, who observed (offline Claude / live Matt), source (log path, commit). Read `CLAUDE.md` Claims before ticking anything.

## Phase 0: gates and offline checks (BLOCKING for Phase 1)

All of T001 to T011 are Claude's recommendations, unticked until Matt decides.

- [ ] T001 [GATE verification tiers] Tiers: tier 1 NumPy mirrors (update both modes and respawn, gradient against analytic fields, splat), tier 2 bench (update stage, scatter [done, scratch], shipped module contract, whole-frame cost by the amplified method), tier 3 Matt's look. Recommend as written in plan.md.
- [ ] T002 [GATE D1] Name. Recommend `f_particles`.
- [ ] T003 [GATE D2] Two inlets (source plus control; field), one `Push` menu: Field and Descend. Recommend yes.
- [ ] T004 [GATE D3] The sand velocity: the layer-side gradient of the scalar (Descend); no `f_chladni` change in v1. Recommend yes.
- [ ] T005 [GATE D4] Fixed 512 x 512 state (262,144 particles), no live count. Recommend yes.
- [ ] T006 [GATE D5] Random source: a static noise texture made at load, respawn by a frame-dependent offset, no in-shader hash. Recommend yes, pending T012.
- [ ] T007 [GATE D6] Capture 1024 x 1024 fixed, upscaled by the composite. Recommend yes.
- [ ] T008 [GATE D7] `f_caustic`'s outlet contract and composite: out0 composite, out1 layer, `gain`, `expo`, `mix_pct`, bypass_gate. Recommend yes.
- [ ] T009 [GATE D8] An unconnected field is silent. Recommend yes.
- [ ] T010 [GATE D9] Menu category. Held by `G-menu`; decide at Phase 3 (not a Phase 1 blocker).
- [ ] T011 [GATE D10] v1 exclusions (no per-particle color, collisions, count outlets, `edge`, live count, 3-D). Recommend yes.
- [ ] T012 [CLAUDE] Read `jit.noise` (refpage and help, installed Max) and the alternatives (`jit.bfg`, a `jit.matrix` filled by js) for a uniform float32 [0, 1) at 512 x 512; check the respawn-offset scheme for visible correlation in NumPy. Record what was read; label anything inferred.
- [ ] T013 [CLAUDE] Read `src/f_caustic/codebox_sheets.gen` and `src/f_caustic/definition.py`: the composite's tone curve, upscale, bypass and `vs_inState` use, and the raw-layer wiring, so FR-007 and the builder facts are read, not inferred.
- [ ] T014 [CLAUDE] NumPy: the effect of the `out3` clamp (gain above 1) on Descend convergence; the speed taper near a node against the constant-speed step (jitter and convergence share).
- [ ] T015 [CLAUDE] NumPy: why Descend at note 60 reaches 0.88 against 1.00 at notes 40 and 80 (tier 1, `tests/records/spike_particles.py`, OUT3GRAD); either fix the gradient taps or write down the limit.
- [ ] T016 [CLAUDE] Read `build/spec.md` and the `vsynth-bpatcher` skill's `references/builder.md` for a module with a temporal loop AND a raw scene (plan.md risk 1); record whether the builder supports it as is.

## Phase 1: build (after T001 to T009, T011 and T012 to T016)

- [ ] T020 Production update codebox `src/f_particles/codebox_update.gen` (both modes, respawn, reset), extending `tests/records/codebox_particles_spike.gen`; mirror and tests in `tests/modules/particles/` (analytic ground truth, mutation check).
- [ ] T021 Bench the update stage in both modes and respawn on `tests/bench/bench.maxpat` (extend `tests/records/bench_particles_spike.py`); pin every Param in every job.
- [ ] T022 Production scene generator `src/f_particles/particles_scene.py` writing `raw_ui.json` (one mesh, lattice at load, `#0` scoping), the shader kept at `package/code/f_particles_points.jxs`.
- [ ] T023 Composite codebox `src/f_particles/codebox_composite.gen` (after T013).
- [ ] T024 `src/f_particles/definition.py` and `build/build_patcher.py`; drift 1 of 1; `build/py.sh build/preflight.py f_particles` Part 1.

## Phase 2: verification of the built module

- [ ] T030 Module contract bench: `BYPASS_EXPECT` (both outlets equal the source), `INPUT_SIZE`; ask first, announce, Max foreground.
- [ ] T031 Whole-frame cost bench by the amplified method (update plus scatter plus composite at 1080p, 262k particles, converged state); SC-004.
- [ ] T032 State loop plus scatter together: the vertex fetch from a looped state (plan.md risk 2); a bench or a live look.
- [ ] T033 Matt's live look: sand on the Chladni figure, tracers in an `f_vf_fluid` flow, respawn, reset, two instances (SC-007, SC-008).

## Phase 3: registration and docs

- [ ] T040 README Patches row (110 characters at most), `f_modules` menu entry (`src/f_modules/menu.py`, then `build/py.sh build/generate_menu.py` and `generate_launch.py`), a Demos stub row `demo_particles` (CLAUDE.md), `docs/f-reference/f_particles.md`, `docs/f-reference/module-inventory.md`, helpfile through the `f-helpfile` skill.
- [ ] T041 Demo patch `demo_particles` (Chladni sand and a flow tracer).
- [ ] T042 Preflight Part 1 and 2a (fresh-context review, Matt's go, cost stated first); Part 2b is Matt's.
