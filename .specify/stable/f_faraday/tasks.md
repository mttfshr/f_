# Tasks: f_faraday

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: offline tests

**Verify**: command: the spike's limits print ok

- [x] T001 Read and credit a source for the pattern equation, its square and hexagon terms, and the pitch-to-size law (`docs/provenance.md` first). Correct the mirror if they differ. Update Sources in `spec.md`. Blocks T006. 2026-12-23 (Claude, offline): read, see Sources in `spec.md`. The equation is a generic pattern model, not derived for this liquid. Half the drive's rate, and size from pitch, are confirmed. A steady single tone does not allow the term behind Skew, so Skew is a chosen dial, not physics. No mirror change.
- [x] T002 [US1, US3] `ideas/faraday_spike.py`: one step per frame (P-3) at 60 and 30 fps, against the limits already in the file (L1 to L6 and PLAYABLE). 2026-12-23 (Claude, offline): one step passes at both rates, with times within 0.15 s of two steps. L5 is as the spec has it (20 s). L6 first failed at 30 fps (Square 1, Skew 1); with the squared slope capped at 3 it holds, largest height 5.0 of 10 over 70 settings. With the out-of-scope second tone it still runs away.
- [x] T003 [US1] Same file: 16:9 and 9:16 with P-5's scaling: wave size within 5% across and down. The highest pitch that still passes L5 sets the top of Pitch. 2026-12-23 (Claude, offline): wave size within 4.5% at 1:1, 16:9 and 9:16. Same type on all 4 starts up to 196 Hz at 16:9 and 9:16 (147 misses) and 220 Hz at 1:1. Above that patterns stand but mix types, with points to spare (15 a wave at 440 Hz), so the top goes higher (Matt, 2026-12-23, on Claude's proposals: "Use your picks"): **880 Hz**, Claude's number, about 9 points a wave; bounded up to 1,200 Hz. At 82 Hz a wide frame gives only stripes, so the default low note must be 110 Hz or more.
- [x] T004 [US4] Same file: a picture as local loudness. Limit first: pattern strength inside bright areas at least 5 times that outside. 2026-12-23 (Claude, offline): first run missed on real footage (2.8 to 4.0). With dark parts damped 8 times harder: 6.8 to 8.0 on footage, 11.6 and up on a disc.
- [x] T005 Record all of it here and in `ideas/faraday_waves.md`; settle P-3. 2026-12-23 (Claude, offline): P-3 settled, one step a frame.
- [ ] CHECKPOINT: commit.

## Phase 1: mirror

**Verify**: test: `tests/run.sh -q tests/modules/faraday/test_faraday.py` -> all pass

- [x] T006 [US1 to US5] `tests/modules/faraday/faraday_mirror.py`: the module's own stages in plan order, with the state kept in the spectrum. 2026-12-24 (Claude, offline): one step matches a float64 reference to 1e-6 at three frame shapes, with and without a picture. Two corrections to the plan (P-1, P-7).
- [x] T007 [US1, US3] `tests/modules/faraday/test_faraday.py`: pattern within 1.5 s, new pitch within 2 s, flat within 2 s; squares and hexagons on four starts at 20 s; five minutes at every corner, bounded. 2026-12-24 (Claude, offline, `tests/logs/20261224-145444-offline.log`, 12 of 12): shows in .25 s, new pitch at most 1.47 s, flat at most 1.18 s; squares and hexagons 4 of 4; largest height 4.98 of 10 over 32 settings (55 and 880 Hz, Square and Skew 0 and 1, two shapes, 30 and 60 fps, full loudness). The five-minute test runs only with `BENCH_SLOW=1` (about 4 minutes).
- [x] T008 [US4, US5] Same file: T004's limit; slope against the height's own differences; Sway leaves the solver alone; 30 and 60 fps agree in growth time within 10%. 2026-12-24 (Claude, offline, same log): bright over dark 6.3 at worst (limit 5); growth times differ by .4%. The made-up picture was coarsened after the first run, which gave 3.6 at 110 Hz: detail finer than a wave cannot be followed, and the spike gives the same (`spec.md`, Edge cases).
- [ ] CHECKPOINT: commit.

## Phase 2: codeboxes

**Verify**: command: `tests/bench.sh -q tests/modules/faraday/bench_faraday.py` -> all pass

- [x] T009 `src/f_faraday/gen_dft.py`, from `src/f_ks/gen_dft.py`: the shared transform, unchanged except `ix`, which keeps its imaginary parts (plan P-1, corrected 2026-12-24).
- [x] T010 [US1, US3, US4, US5] `src/f_faraday/codebox_pass.gen`, `codebox_spec.gen`, `codebox_real.gen`, `codebox_enc.gen` (`jit-gen-codebox` skill first). 2026-12-24 (Claude): written from the mirror. `enc` enlarges the grid with a periodic cubic on 16 reads, since the finest waves have only 9 points each (Claude's choice, not looked at); `upsample` in the mirror is the same.
- [x] T011 `tests/modules/faraday/bench_faraday.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): each stage and one whole step against T006; the jolt gives a real picture (P-7); 600 frames bounded; cost of the whole chain at 1080p against 5 ms. 2026-12-24 (Claude, in Max, `tests/logs/20261224-151307-bench.log`): every stage, one whole step on a wide frame with a picture (2.4e-6), the jolt (P-7's probe: height and slope do not mix) and one second grown from nothing (height .726, the same as the mirror) pass. **Finished** the same day (`tests/logs/20261224-153925-bench.log`, 9 of 9): 600 frames at the worst corner reach 5.01 (clamp 10); a frame costs at most 3.8 ms at 1080p against 5, a sum of single stages (four transforms 1.96 measured, the other four only upper bounds, `enc` at most .62). Not yet measured as a whole module.
- [ ] CHECKPOINT: commit.

## Phase 3: module

**Verify**: command: `build/py.sh build/drift.py -v f_faraday` -> no drift; the contract bench passes

- [x] T012 [US1 to US5] `src/f_faraday/definition.py`: chain, picture inlet, two outlets, `note`, `amp`, `hz`, Restart, panel, bypass black and neutral (`vsynth-bpatcher` skill first; message names from `f_chladni`). The `demo_faraday` stub row in `.specify/demos/status.md` (the table moved there 2026-12-24) in the same change. 2026-12-24 (Claude): built; it reproduces from its definition and `test_module_contracts.py` passes 9 of 9 (`tests/logs/20261224-155038-offline.log`). Panel: five dials (Pitch, Loudness, Square, Skew, Sway), a Speed number box, a Restart button. Speed is sways per second (Matt, 2026-12-24). Claude's choices, not looked at: Pitch 82 to 880 Hz, default 165; Square 1, Skew 0, Sway .1, Speed .5; `note` 0 silences until a new pitch arrives; repeating a note without a rise in loudness gives no jolt; Restart also puts the sway back to its start.
- [x] T013 `tests/contracts/bench_modules.py` row and `tests/modules/faraday/bench_faraday_module.py`: a pattern stands within two seconds unconnected; `amp 0` goes flat; bypass is right on both outlets. 2026-12-24 (Claude, in Max): module bench 5 of 5 (`tests/logs/20261224-155203-bench.log`), contract bench 2 of 2 with bypass (`20261224-155140-bench.log`), codeboxes rerun 7 of 7 after Square's default became 1, the two slow tests skipped (`20261224-155304-bench.log`). Unconnected contrast .23 two seconds after load; `note 0` and `amp 0` go flat (.0000); Sway 1 turns the surface over; under black a picture leaves .0005 against .19 under white; a silenced copy leaves the other standing. The first run failed one row: it expected a flat sheet just after Restart, but Restart jolts it, and Max's .020 is the mirror's jolt (.018 to .029), so the row now checks that.
- [ ] CHECKPOINT: commit.
- [x] T014 **[Matt]** [US1, US2] Unconnected; then notes from a keyboard, slow and fast. 2026-12-24: Matt, live: "looks pass".
- [x] T015 **[Matt]** [US3, US4, US5] Square and Skew; a picture; the slope into `f_caustic`; Sway to the full flip; the panel. He sets defaults. 2026-12-24: Matt, live: "looks pass -- defaults are good as is". No tuning.
- [x] T016 Two copies in one patch. Tuning goes back into `src/f_faraday/` and the mirror; tests rerun. Commit. 2026-12-24 (Claude, in Max, `tests/logs/20261224-160646-bench.log`, 6 of 6): two copies do not affect each other; at 1080p one adds 1.9 ms a frame and two 5.5, and two hold 60 fps. No tuning was needed (T015).

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_faraday` -> no RED

- [x] T017 `docs/f-reference/f_faraday.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001. 2026-12-24 (Claude): written; defaults and status to be updated after T015.
- [x] T018 `package/help/f_faraday.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once. 2026-12-24 (Claude, offline): written; a keyboard plays it, both outlets have a preview. Matt, 2026-12-24, asked whether it looks right and whether to close: "Close and push".
- [x] T019 README Patches row (110 characters) and `src/f_modules/menu.py` (Solvers is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`. 2026-12-24 (Claude): done before the looks, because a patcher with no README row fails the launcher and reference-page checks. In the menu under ∇ Fields (Matt, 2026-12-24).
- [x] T020 `module-preflight` skill; counts recorded here. Reconcile `gates.md` (`P-pattern-gen`), the root `.specify/plan.md` and this file. 2026-12-24 (Claude): 10 ok, 0 RED, 0 exempt, 3 owed: 5 sources without a link (checked: ours, or named in the reference doc), the module's live look (passed, T014 and T015), and the helpfile opened in Max (T018).
- [x] T021 **[Matt]** Go for `.specify/stable/f_faraday/`. 2026-12-24: given by Matt; moved.

## Order

Phase 0 decides one step or two, so it blocks T006. T009 and T010 before T011. If T011 is over 5 ms, stop: Matt decides between a `gates.md` row and a 128 grid. T014 and T015 in one session.
