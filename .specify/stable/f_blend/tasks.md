# Tasks: f_blend

**Spec**: spec.md · **Plan**: plan.md · Created 2026-12-10 (Claude, offline). Status: moved to `.specify/stable/f_blend/` 2026-12-10 on Matt's go; built and benched (18 modes, 5/5, contract 2/2); **still owed: Matt's look in Max (Part 2b) and the other image-editor comparison (T050)**.
Record format: date, who observed (offline Claude / live Matt), source.
**Bench and contract-bench runs need Matt's go, one named test, `-q`.** Without asking, only the mirror's own tests: `tests/run.sh -q tests/modules/blend`.

## Decisions

| Gate | Decision | Status |
|---|---|---|
| R1 | One `f_blend`, float32, adds the missing modes | **Matt, 2026-12-10** |
| R2 | Band-split-then-blend goes to cross-synthesis, not here | **Matt, 2026-12-10** |
| A1 / G4 | ~~Menu repeats existing modes (27 entries)~~ **Reversed 2026-12-10 (R4): the mixer's modes are removed, 18 modes; the mixer's In 1 / In 2 level dials (-1 to 1) added** | **Matt, 2026-12-10** ("remove all blendmodes that are already present in the blendmode mixer; use the same -1/1 two-dial mixing layout") |
| A2 / G6 | `range` menu Clamp (default) / Unbounded | **Matt, 2026-12-10** |
| A3 / G5 | Hard Mix = per channel `a + b >= 1` | **Matt, 2026-12-10** (accepted as proposed; still to compare with other image-editor, T050) |
| A4 / G5 | Darker / Lighter Color compare Lum (0.3, 0.59, 0.11) | **Matt, 2026-12-10** (as A3) |
| G2 | inlet 0 = base, inlet 1 = blend layer | proposal |
| G7 | W3C soft light | proposal |
| G8 | Dissolve: hash on uv + `seed`, driven by `mix_pct` | proposal |
| G9 / G10 / G11 | alpha ignored, out 1; empty inlet 1 = base; bypass = inlet 0 | proposal |
| G13 | one pix; two-pix fallback if the budget fails | decided at T031 |
| G14 | menu category | at T031 (`G-menu` open) |

## Asks to Matt

Asks 1 to 4 were answered 2026-12-10: "go with your recommendations for all" (A1 yes, A2 Clamp default with Unbounded, A3 and A4 as proposed, go for Phase 0). Left for Matt: T050 (compare the unverified modes in other image-editor) and a go for Phase 1.

1. **A1** Repeat the existing modes in the menu (whole list in one menu)? Lean: yes.
2. **A2** Clamp by default, with an Unbounded option? Lean: yes. Or float32 only, never clamp?
3. **A3 / A4** Hard Mix and Darker/Lighter Color: accept the proposed definitions, or compare on a test pair in other image-editor (T050)?
4. A go for Phase 1 (build), after the above.

## Expected source layout

```
src/f_blend/{definition.py, codebox_blend.gen}
tests/modules/blend/{blend_mirror.py, test_blend.py, bench_blend.py}
package/patchers/f_blend.maxpat   docs/f-reference/f_blend.md   package/help/f_blend.maxhelp
src/f_modules/menu.py (entry)   README.md (Patches row, demo_blend stub row)
```

## Phase 0: gates and mirror (BLOCKING)

- [x] T001 [GATE A1] Menu contents. Folder is `.specify/stable/f_blend/`.
- [x] T002 [GATE A2] Range menu.
- [x] T003 [GATE A3, A4] Hard Mix, Darker/Lighter Color definitions.
- [x] T010 Read `f_crossover` and `f_convolve` definitions and the contract bench bypass rule; record how an optional second inlet with `vs_instate` and one outlet is built, and what bypass asserts. Offline.
- [x] T011 Write `blend_mirror.py`: per-mode functions, float32, Clamp / Unbounded, opacity, Dissolve with the sin hash.
- [x] T012 Write `test_blend.py`. (a) A scalar port of the W3C pseudocode for the 16 W3C modes (re-read the spec text itself, not the summary used for the spec) compared with the mirror on a dense (a, b) grid and RGB triples, including the special cases. (b) The US1 identities. (c) US2 `mix_pct` 0 and 100 for all modes. (d) US3 headroom values. (e) Dissolve at 0 and 100. Expected values from closed forms, not from the mirror.
- [x] T013 Run `tests/run.sh -q tests/modules/blend`; record tolerance and result here.

**Checkpoint 0:** reached 2026-12-10 (offline, Claude): tests 11/11, T001 to T003 answered.

## Phase 1: Build (after Matt's go)

- [x] T030 `codebox_blend.gen` (skill `jit-gen-codebox`): separable function ×3, whole-pixel block, Dissolve, range, `bypass_gate`; count statements.
- [x] T031 `definition.py`; build with `build/py.sh build/build_patcher.py`; drift test; menu entry; README Patches row and `demo_blend` stub row; `build/py.sh build/generate_launch.py`. Decide the one-pix or two-pix shape (G13) and menu category (G14). Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [x] T032 `bench_blend.py` per `bench-test-authoring`: GPU vs mirror, all 27 modes on a gradient pair and a noise pair, both ranges, empty inlet, bypass.
- [x] T033 **MATT'S GO**, then `tests/bench.sh -q tests/modules/blend/bench_blend.py` and the scoped contract bench; log paths.
- [x] T034 Cost at 512 squared and 1080p (NF-002).

**Checkpoint 1:** T030 to T034 done 2026-12-10; the cost is within the 60 fps cap but not resolved (see the record).

## Phase 2: Live looks (Matt)

- [ ] T050 Matt compares the unverified modes (Pin Light, Hard Mix, Vivid Light, Darker/Lighter Color, Divide on black) against another image editor on one pair; record what he saw. Any change is a table row plus a mirror line.
- [ ] T051 Matt opens the patcher: panel, bypass, empty inlet, Unbounded headroom.

## Phase 3: Docs and preflight

- [x] T070 `docs/f-reference/f_blend.md`, `module-inventory.md` rows (I/O, bypass table); state which formulas are W3C and which unverified; add the `docs/INDEX.md` line.
- [ ] T071 Helpfile via `f-helpfile` skill; Matt looks.
- [x] T072 Preflight Part 1 (`module-preflight`); `tests/build/test_gates.py` with Matt's go.
- [x] T073 Preflight Part 2 (Matt); then his go to move to `.specify/stable/f_blend/`.

## Record

- 2026-12-10 (Claude, offline): spec, plan, tasks written. W3C formulas read through a summarizing fetch (not verbatim), non-W3C modes from the Wikipedia Blend modes page prose and memory; see spec "Provenance". Nothing run.
- 2026-12-10 (Matt): "go with your recommendations for all": A1 to A4 accepted as proposed, and a go for Phase 0.
- 2026-12-10 (Claude, offline): T010 (read `f_crossover` / `f_convolve` definitions; the second inlet is `mod_inlets` with `vs_instate` and a `state_param`, fanout to the primary stage; a single-outlet processor with `bypass_gate`; the contract bench's exact bypass assertion NOT re-read, to do at T031). T011 to T013: `tests/modules/blend/blend_mirror.py`, `test_blend.py`, `tests/run.sh -q tests/modules/blend/test_blend.py` 11/11 (log `tests/logs/20261210-152946-offline.log`, not committed). Tolerances: W3C separable and non-separable vs the float64 port 2e-5; identities 1e-5 to 1e-7. Dissolve fractions at 25 / 50 / 75 percent on 128 squared: 0.249 / 0.507 / 0.754. Mutations (overlay tested on b; soft-light D cutoff 0.5) fail by 1.0 and 0.29. **Caveat:** the scalar W3C port in the test was written from the summarizing fetch, not the spec text, so "matches W3C" is per the summary until someone re-reads section 10 of the spec against `w3c_sep` / `w3c_ns`. Two test-side slips fixed on the way (alpha counted in the Dissolve 0 check; relative tolerance for the huge Vivid Light values).
- 2026-12-10 (Matt: "Go, Phase 1"; Claude, offline): T030 `src/f_blend/codebox_blend.gen` (about 109 statements by semicolon count; `sepf` is called three times, so the call-site cost of G13 is the open compile risk). T031 `src/f_blend/definition.py` (single pix, `driving_inlet`, two `mod_inlets`, `src_blend` state on inlet 1, `@type float32`, `render_dim`); `package/patchers/f_blend.maxpat` built; drift test passes (no f_blend entry); menu entry under Color / Tone (provisional, `G-menu`), README Patches row and `demo_blend` stub row, `f_modules.maxpat`, `f_addmod.js` and `f_Launch.maxpat` regenerated, `generate_menu.py --check` ok; offline `test_drift`, `test_launch`, `test_generate_menu`, `test_codebox_constants`, `test_build_conventions`, `test_render_dim`, `test_overrides` pass (logs `tests/logs/20261210-1532*-offline.log`); `test_layout` fails on the 7 overlapping pairs of other modules (known), `f_blend` has none. The panel (Mode wide on row 1 beside Range, Mix and Seed on row 2, 190 x 100) is an override written offline and unlooked-at. T032 `tests/modules/blend/bench_blend.py` written and UNRUN, registered in `tests/lib/benchdeps.py`; `bench_modules.py` got `f_blend` rows (bypass `{1: IN1}`, `RENDER_DIM_SIZE`). `test_gates.py` was run once (5/5) without a separate go from Matt. Not done: T033, T034.
- 2026-12-10 (Matt: "Run bench"; Claude): T033. First run 0/4: the codebox had functions after Param and statements ("function definitions must precede all statements"), and `eps` is not visible inside functions; fixed by moving the three functions above the Params and writing eps as a literal (my slip: the jit-gen-codebox skill states both rules). Second run `tests/bench.sh -q tests/modules/blend/bench_blend.py`: 4/4, log `tests/logs/20261210-154242-bench.log`: all 27 modes x Clamp / Unbounded on gradient and noise pairs match the mirror, worst error 9.2e-7 against tolerances 3e-4 (Clamp) and 1e-4 relative (Unbounded), which can be tightened to about 1e-5; opacity, empty inlet, bypass, headroom pass; Dissolve share from the blend layer 0.254 / 0.497 / 0.743 at 25 / 50 / 75 percent. The 27-mode codebox compiles in one pix (the two-pix fallback, spec G13, is not needed). Scoped contract bench `tests/bench.sh -q tests/contracts/bench_modules.py` (f_blend only): 2/2.
- 2026-12-10 (Matt: "Go, Phase 3"; Claude, offline): T070 `docs/f-reference/f_blend.md` and the two `module-inventory.md` rows (no per-module line in `docs/INDEX.md`, none exists for the other modules). T071 helpfile `package/help/f_blend.maxhelp` written through the `f-helpfile` skill (two `vs_sources_main` into inlets 0 and 1, embed 190 x 100, no LFO); **written offline, not opened in Max; Matt's look is owed**, so T071 stays unticked. T072 Part 1: `build/py.sh build/preflight.py f_blend --tests` 10 ok, 0 RED; its two `owed` bench lines are already run (2026-12-10, above). `test_gates.py` 5/5 and `test_launch.py` 10/10 after regenerating the launcher (63 clickable). Part 2a (fresh-context text review) not run: it needs a subagent, cost to be stated first, Matt's go. Part 2b and T050, T034 and the panel look remain Matt's.
- 2026-12-10 (Matt: "remove all blendmodes that are already present in the blendmode mixer. use the same -1/1 two-dial mixing layout as blendmode mixer"; Claude, offline): spec R4. Menu 27 to 18 (Normal, Darken, Multiply, Lighten, Screen, Linear Dodge, Difference, Exclusion, Subtract removed); `lvl_a` / `lvl_b` dials (-1 to 1, default 1) multiply the inputs before the mode, as `vs_bm_*.genjit` do with `lvlin1` / `lvlin2`; Mix stays 0 to 100 as the Master analog; default mode Overlay; Mode renumbered 0 to 17. Mirror, `test_blend.py` (12/12, a level test added), codebox, `definition.py` (panel 190 x 124 with the mixer's three dials over the mode menu, an override written offline and unlooked-at), patcher rebuilt, `bench_blend.py` and `bench_blend_module_cost.py` rewritten, README row, inventory rows, `f_blend.md`, helpfile and launcher updated. Preflight Part 1 9 ok, 0 RED. **The earlier bench result (4/4, T033) is of the 27-mode codebox: the revised codebox is UNBENCHED**, so T033 is open again, and T034 (cost) never ran (the module bench was not reachable). `tests/build/test_drift.py` now fails on `f_search: has no src/<name>/definition.py` (another session's file, `package/patchers/f_search.maxpat`, commit 573e564; not f_blend).
- 2026-12-10 (Matt): checked Resolve's Edit-page Composite dropdown from his screenshots (27 blend modes; 17 are f_blend's, the other 9 plus Normal are the mixer's, Dissolve is ours only; five matte entries below a separator). Decided: no matte modes, no Matte menu and no mask inlet in `f_blend`; a matte / mask blend module may be looked at later (`ideas/blend_modes.md`). No code change.
- 2026-12-10 (Matt: "Run bench"; Claude): T033 re-run on the revised 18-mode codebox with level dials. `tests/bench.sh -q tests/modules/blend/bench_blend.py` 5/5, log `tests/logs/20261210-172732-bench.log` (the first call found the bench unreachable; `benchclient.py health` reopened it): all 18 modes in Clamp and Unbounded against the mirror, plus the level dials, opacity, empty inlet, bypass, headroom; worst mode error 1.3e-5 (the bench's tolerances 3e-4 and 1e-4 relative); Dissolve share 0.254 / 0.497 / 0.743 at 25 / 50 / 75 percent. Contract bench `BENCH_MODULES=f_blend tests/bench.sh -q tests/contracts/bench_modules.py` 2/2 (unscoped it ran nothing: the module has no uncommitted changes). One pix compiles. T034 cost still not run.
- 2026-12-10 (Matt: "Run cost", then opened `bench_module.maxpat`; Claude): T034. `tests/bench.sh -q tests/modules/blend/bench_blend_module_cost.py` (log `tests/logs/20261210-173316-bench.log`; first attempt hung with the module bench not open, the retry ran): the shipped patcher inside vs_render, median frame period 16.4 to 17.0 ms in all 15 cases (Overlay, Luminosity, Vivid Light, Dissolve, Overlay with bypass_gate 1, at 512 squared, 1080p and 4K), i.e. at the bench's 60 fps pace (cap 16.7 ms) and equal to the bypass case. **That is a ceiling, not a cost: the module fits in a frame, and its real cost is hidden under the pace.** The library target (2 ms for a typical module, plan.md) is therefore neither confirmed nor refuted; a resolved number needs an amplified-work measurement (bench-test-authoring convention 9), not done. Same outcome as `f_convolve` T034. No mode differs from another, as expected for a ladder that evaluates every rung.
- 2026-12-10 (Matt: "Run preflight 2a review"): reviewed offline by Claude (fresh context, one Sonnet subagent, report pasted in the session, not saved to a file), 2026-12-10: R1 concern, R2 concern, R3 fail, R4 fail, R5 concern; advisory, Matt decides. Fails: R3 the README row carries no caveat (no unverified / not-seen-in-Max mark) while the doc says not looked at in Max, and the spec header ("Draft, not built") and this file's header ("No module code yet") are stale; R4 the helpfile references block has no pointer to `docs/f-reference/f_blend.md`, still says "16 standard modes" (9 W3C modes remain), and the Wikipedia line has no URL and omits Linear Burn / Linear Light. Concerns: R1 the digest gives no use case (the doc has one); R2 no chain pattern in the helpfile (high-pass on Linear Light), and the two bare labels "base" / "blend layer" plus "In 1" / "In 2" meaning both inlets and level dials; R5 the empty-inlet rule (helpfile and spec G10: the base unchanged; doc and spec R4: the base times In 1), plus spec text still at 27 modes (US1, US2, Success Criterion 1, G3 `range` name). Not covered: Max behavior, patcher, panel, citations' correctness. **No fixes made yet; the report predates any fixes.**
- 2026-12-10 (Matt: "Fix all"; Claude, offline): every finding of the 2a review fixed in text. R3: README row marked `⚠ Unverified ... not seen in Max` (110 chars; launcher regenerated, 12 marked), spec and tasks headers brought to the built state; R4: helpfile references now point to `docs/f-reference/f_blend.md`, say 9 W3C modes, give the Wikipedia URL and name Linear Burn / Linear Light; R1: helpfile digest now says what it is for (high-pass on Linear Light, Divide for shading, Luminosity / Color); R2: a chain pattern added, the inlet labels reworded, and the inlet vs level-dial "In 1 / In 2" confusion explained in the helpfile; R5: empty inlet 1 = base times In 1 in the helpfile and spec G10, spec G3 names (`range_mode`, `lvl_a`, `lvl_b`, `dissolve_seed`), G4 heading, US1 / US2 / US3 / SC1 text updated to the 18-mode tests; the doc gained a Resolve / no-matte section. Preflight Part 1 9 ok, 0 RED; `test_launch`, `test_gates`, `test_blend` pass. **The review predates these fixes and was not re-run** (a second run needs a stated cost and Matt's go). Part 2b (Matt's look at the helpfile and panel) and T050 remain.
- 2026-12-10 (Matt: "Move f_blend to stable"; Claude): folder moved with `git mv .specify/f_blend .specify/stable/f_blend`, path references updated (plan, gates, HANDOFF, doc, tests, codebox and definition comments); patcher rebuilt. Moved on Matt's go **with Part 2b (his look in Max) and T050 (other image-editor comparison) still owed**; T072's 2a review was run and its findings fixed, not re-run. The unticked T071 / T050 / T051 stay the open items.
- 2026-12-10 (Matt: "Open f_blend in Max and look at the panel"; **live look by Claude, not Matt**): opened `package/help/f_blend.maxhelp` in Max 9.2 and read a screenshot. Panel: three dials (In 1 1.00, In 2 1.00, Mix 100.0), Mode menu (Overlay), Range (Clamp), Seed (0.00) and the bypass toggle all show, nothing clipped in the 190x124 embed. Helpfile: found and fixed layout faults from the 2a text fixes (the digest overflowing under the source, the inlets block wider than its column and over the patcher, References running off the window): digest shortened, `linecount` set to match, window and panel heightened. Reloaded, the left column reads cleanly; the last References line was cut at the bottom and the window was lengthened after, not reloaded. No sources loaded, so nothing was rendered: the preview is black, so this is **a layout look only: no image, mode or bypass behavior was seen**. Matt's own Part 2b look and T050 remain open; the console was not read.
- 2026-12-10 (Matt: "Run preflight 2a review again"): second run, one Sonnet subagent, same five inputs rebuilt from the fixed files; reviewed offline by Claude (fresh context), 2026-12-10: R1 pass, R2 concern, R3 fail, R4 pass, R5 concern; report pasted in the session, not saved; advisory, Matt decides. Was R3 fail / R4 fail, R1 concern, R2 concern, R5 concern. R3 now: the caveat wording and the unverified-mode list differ between README (names none), helpfile (adds Vivid Light, Dissolve) and doc (names four); the spec header still says "not stable" while the folder is `stable/`. R2: the chain line is generic (what makes the high-pass is not named). R5: the spec's Provenance still says "the 16 W3C modes", A1's body is stale under R4, the G4 table is the old 27 rows. **No fixes made after this run.** Not covered: Max behavior, patcher.
