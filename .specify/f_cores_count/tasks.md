# Tasks: f_cores_count

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-29 (Claude, with Matt). No module code yet; Phase 0 decisions accepted 2026-11-29.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit). Read `CLAUDE.md` Claims before ticking anything.

## Phase 0: gates and the mirror (BLOCKING for Phase 1)

Matt chose on 2026-11-29 (chat): the outlet is a 1x1 float32 texture; events are both triggers and a smoothed rate; v1 triggers mean "count went up" and "count went down". Matt accepted Claude's recommendations on T001 to T009 on 2026-11-29 (chat: "Accept all"); D9 (menu category) stays held by `G-menu`. Next: T011, T012, then Phase 1.

- [x] T001 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE verification tiers] Which tiers apply: tier 1 mirror (yes: the reduction, the detector pin, the counter), tier 2 bench correctness (yes), tier 2 cost (record an upper bound, or resolve with the amplified method only if a number is needed), tier 3 live (yes). Recommend as stated.
- [x] T002 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D1] Name. Recommend `f_cores_count`.
- [x] T003 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D2] Separate module reading the field, with its own detector copy. Recommend yes.
- [x] T004 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D3] Reduction: block sums (not averages), out-of-range reads 0. Recommend k = 8 (4 stages at 1080p).
- [x] T005 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D4] Four outlets: count, up, down, rate. Recommend as spec.
- [x] T006 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D5] Count scaling: `full_scale` Param, default 64, not clamped. Recommend yes.
- [x] T007 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D6] Pulses one frame; `rate` a one-pole of `abs(count change)` with the time constant in ms from elapsed time, 250 ms clamp. Recommend yes.
- [x] T008 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D7] One 1x1 feedback state (previous count, rate); pulses lag one frame, documented. Recommend yes.
- [x] T009 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D8] Bypass = neutral black on every outlet. Recommend yes.
- [x] T010 [GATE D9] Menu category. Held by `G-menu`; decide at Phase 3 (not a Phase 1 blocker).
- [ ] T011 [CLAUDE] NumPy mirror and tests in `tests/modules/cores_count/` (after T001 to T009): the reduction against the plain sum on 256x256, 1080x1920, 255x129, 1001x563, 1x7; detector equal to `cores_mirror`; counter closed form; one mutation check. Record the run and log path here.
- [ ] T012 [CLAUDE] Can the builder reuse `src/f_cores/codebox_detect.gen` from another module, or must it be copied? Record the answer (read `build/spec.md`, `references/builder.md`).

## Phase 1: build (after T001 to T009 and T011)

- [ ] T020 `codebox_detect.gen`, `codebox_sum.gen`, `codebox_count.gen`.
- [ ] T021 `definition.py` (multi-stage, temporal, four outlets) and the patcher; drift check.
- [ ] T022 Bench `bench_cores_count.py`; ask Matt for a bench run, state the cost.

## Phase 2: Matt's looks, Phase 3: registration and docs

Written when Phase 1 is done. Registration follows the `f_cores` list (menu, README row and Demos stub, `BYPASS_EXPECT`, `benchdeps`, inventory, helpfile, reference doc, preflight).

## Record

(empty)
