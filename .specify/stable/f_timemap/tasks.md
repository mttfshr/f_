# Tasks: f_timemap

**Spec**: spec.md · **Plan**: plan.md · Created 2026-12-06 (Claude). Built, benched and looked at the same day; MOVED to `stable/` 2026-12-06 on Matt's go ("Yes, move it", answering whether the edited helpfile was still clean and whether to move; console lines were not mentioned separately). Open: menu category (`G-menu`).

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

## Phase 0: gates (blocking)

- [x] T001 [MATT] Build or drop, given `jit.fx.tp.warp`: **build** (Matt, chat, 2026-12-06: "Yes, build it"). Whether Matt tried `tp.warp` live was not said.
- [x] T002 [MATT] plan.md Decisions 1 to 6 accepted (same message, answering "with those controls?"; the chat listed Decisions 1 and 2, 3 to 6 are in plan.md).
- [x] T003 [CLAUDE] (2026-12-06, offline) Record the tiers: tier 1 mirrors the read math, tier 2 is a module bench, no codebox bench for the shader (reason in plan.md).

## Phase 1: risks (scratch, before the build)

- [x] T010 [CLAUDE] (2026-12-06, offline, never opened in Max: `timemap_probe2.maxpat`) Extend `scratch/timemap_probe/`: `char` ring, two instances, a size switch, a float32 source, 1920 x 1080.
- [x] T011 [MATT] Run it: instances independent, no stale frames after a size change, float32 source looks right, map the right way up, console lines.
  - 2026-12-06 (Matt, live): A and B stay independent; a float32 source looks the same as char; console showed a 1920 x 1080 ring stored as char. Corner map lags the top-left corner after the map is copied to a non-rectangle texture (so orientation is right). Size changes are clean. Cost, corrected by Matt the same day: frame time at 1080p is 10 to 11.5 ms with the chain on and about 1 to 2 ms with it off, so the probe chain costs about 8 to 10 ms (includes its preview window). Over NF-001 (2 ms) and the 5 ms limit. T013 first. In fps (Matt, same day): chains off about 500 (2 ms), A on about 125 (8 ms), A and B on about 83 (12 ms): A adds about 6 ms, B (320 x 180 source) about 4 ms more. Console errors: none reported, not explicitly confirmed.
- [x] T012 [CLAUDE] (2026-12-06, offline; answer in plan.md) Read `tests/lib/modulebench.py` and `benchclient.py`: can a module bench step frames and time this chain? Write the answer in plan.md. Skill: `bench-test-authoring`.

- [x] T013 (closed INCONCLUSIVE) [MATT] Split the cost: at 1080p with the chain on, read ms with Freeze on (read and display only, no slice write).
  - 2026-12-06 (Matt, live; 1080p, A only): about 125 fps normal, 95 frozen with preview, 120 frozen without preview (baseline about 500). So with no per-frame copy and no preview it is still about 6 ms above baseline. Frozen being slower than normal is unexplained. Then 120 at a 640 x 360 output; later 125 with every chain off, C (plain pix) and D (`jit.fx.delay`) included, and no reading above 125 at any source size.
  - **All cost figures above are withdrawn** (2026-12-06): the frame rate was capped near 125 in the later readings and the 500 baseline did not reproduce, so the probe cannot measure cost. NF-001 is unmeasured. T031 needs a method that works under a cap (several instances in a chain, divided).

## Phase 2: mirror and build (US1, US2, US3)

- [x] T020 [CLAUDE] (2026-12-06, offline: 6/6, `tests/logs/20261206-195625-offline.log`) `tests/modules/timemap/timemap_mirror.py` and `test_timemap.py`: head and written, delay clamp, rounding, two-slice mix, no wrap, `written` 0 and 1, restart, frozen. Run that one file with Matt's go.
- [x] T021 [CLAUDE] (2026-12-06, offline, not run in Max) `package/javascript/f_timemap_ring.js` (write, freeze, reset, restart on size change).
- [x] T022 [CLAUDE] (2026-12-06, offline, not run in Max) `package/code/f_timemap_read.jxs` (plan Decision 3; ramps; `map_on`).
- [x] T023 [CLAUDE] (2026-12-06, offline: builds, drift 1 of 1, no contract flags beyond the documented `freeze`, `reset`; not opened in Max. Freeze is an Off/On menu, not a header toggle) `src/f_timemap/` `definition.py`, `codebox_out.gen`, `timemap_scene.py`; build, drift, offline contract test. Skills: `vsynth-bpatcher`, `jit-gen-codebox`.
- [x] T024 [CLAUDE] (2026-12-06; menu: Space & Optics, provisional) README: Patches row (marked unverified), `demo_timemap` stub row; menu entry in `src/f_modules/menu.py` (category provisional, `G-menu`); run both generators.

## Phase 3: GPU (ask once, one bench session)

- [x] T030 [CLAUDE] (2026-12-06, run by Claude on Matt's ask: all checks pass, `tests/logs/20261206-201826-bench.log`; size change not covered) `tests/modules/timemap/bench_timemap.py`: numbered frames; constant and ramp maps, Depth 0, offset, interp, freeze, reset; register in `benchdeps.py`. Skill: `bench-test-authoring`.
- [x] T031 [CLAUDE] (2026-12-06, `tests/logs/20261206-202847-bench.log`: 0, 4, 8, 12 instances at 1080p read 8.37, 8.67, 8.61, 9.43 ms a frame, floor near 8.4; **at most about 0.8 ms an instance, inferred from 9.43 / 12**, within NF-001) Cost (not `measure()`, which times one codebox: plan.md): whole chain at 1080p against 2 ms (Constraint 7); over 5 ms needs a gates row.
- [x] T032 [CLAUDE] (2026-12-06: contract bench 2/2) Contract bench, `BENCH_MODULES=f_timemap`.

## Phase 4: looks (Matt, live)

- [x] T040 [MATT] (Matt, live, 2026-12-06: the ramp texture behaves as wanted; Depth 0 = input is from the bench) US1: a ramp texture on inlet 1 spreads time across the picture; Depth 0 matches the input.
- [x] T041 [MATT] (Matt, live, 2026-12-06: works) US2: noise or a shape on inlet 1; unplugging leaves only the Offset delay.
- [x] T042 [MATT] (Matt, live, 2026-12-06: works) US3: freeze, sweep Offset; Reset.
- [x] T043 [MATT] (Matt, live, 2026-12-06: bypass, two copies and a render size change good; panel and console lines not mentioned) Two instances, a render size change, bypass, panel, console lines. Edits go back to `definition.py`.

- 2026-12-06 (Matt, live, first look): with camera input the lag shows and the Map modes differed; earlier "all live" with another source not explained. Matt: the ramp should come from a texture, so the Map menu was removed. Step against Blend not yet judged.

- 2026-12-06 (Matt, live): a ramp from a texture behaves as wanted. Then Depth raised to 120 at Matt's request (not yet seen live). Seen live the same day: Depth 120 runs smoothly (Matt; an observation, not a cost measurement).

## Phase 5: docs and close

- [x] T050 [CLAUDE] (2026-12-06, offline) `docs/f-reference/f_timemap.md` (include the `jit.fx.tp.warp` difference) and `module-inventory.md` rows.
- [x] T051 [CLAUDE] (2026-12-06, offline, not opened in Max) Helpfile. Skill: `f-helpfile`.
- [x] T052 [MATT] Helpfile look: good (Matt, live, 2026-12-06).
- [x] T053 [CLAUDE] Preflight; update gate `P-wavetable-clip`. Skill: `module-preflight`.
  - reviewed offline by Claude (fresh context, sonnet), 2026-12-06: R1 pass, R2 concern, R3 fail, R4 concern, R5 pass; report in chat, not saved; advisory, Matt decides. Not covered: Max behavior, patcher contents. Findings fixed the same day (Matt's go); the review predates the fixes.
  - 2026-12-06 (Claude): Part 1 `build/preflight.py f_timemap --tests`: 9 ok, 0 RED, 1 exempt; benches not re-run since the 3 px Reset move. Part 2a (fresh-context review) NOT done. Part 2b: helpfile passed (Matt); console lines not explicitly confirmed.
