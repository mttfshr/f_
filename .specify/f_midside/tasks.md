# Tasks: f_midside

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention:** a ticked `[GATE]` was decided by Matt on the date shown. Every gate here is open: the spec's Clarifications are Claude's proposals. **Bench and contract-bench runs need Matt's go, one named test, `-q`** (CLAUDE.md). Without asking, only the mirror's own tests may run: `tests/run.sh -q tests/modules/midside`.

## Decisions (Claude's recommendations, NOT YET CONFIRMED by Matt)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G1 | name `f_midside` (overview N1) | Matt prefers another |
| G2 | one module, `mode` Encode / Decode | Matt wants two modules |
| G3 | pair only, no internal memory | Matt wants a previous-frame mode (then it overlaps `f_adapt`) |
| G4 | `s_encoding` Mid-gray (default) / Signed | Matt wants signed only, as `f_crossover` |
| G5 | decode `A' = M + (S'-0.5)` | the mirror test disagrees |
| G6 | clamp decode outputs 0 to 1; encode unclamped | n/a |
| G7 | R, G, B each; alpha 1 | Matt wants luma-only S |
| G8 | bypass: inlet 0 on out0, inlet 1 on out1 | Matt wants inlet 0 on both |
| G9 | empty inlet 1: B = A (encode), S' = 0.5 (decode) | n/a |
| G10 | zero-preserving rule in doc and helpfile only | n/a |
| G11 | menu category chosen at T031 by reading `menu.py` (`G-menu` closed 2026-12-16; chosen at build time) | n/a |

## Expected source layout

```
src/f_midside/{definition.py, codebox_midside.gen}
tests/modules/midside/{midside_mirror.py, test_midside.py, bench_midside.py}
package/patchers/f_midside.maxpat    docs/f-reference/f_midside.md    package/help/f_midside.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_midside stub row)
```

## Phase 0: gates and mirror (BLOCKING)

- [ ] T001 [GATE N1, G1] Name. Folder is already `.specify/f_midside/`.
- [ ] T002 [GATE G2, G3] One module with a mode menu; pair only.
- [ ] T003 [GATE G4] S encoding menu and its default.
- [ ] T004 [GATE G8, G9] Per-inlet bypass; empty-inlet behavior.
- [ ] T005 [GATE G7, G11] Channels; menu category.
- [x] T010 Read `f_crossover` and `f_dynamics` definitions and the contract bench's bypass rule; record how two outlets and an optional second inlet are built, and what the bypass check asserts. Offline.
- [x] T011 Write `midside_mirror.py`: encode, decode, both encodings, decode clamp, float32.
- [x] T012 Write `test_midside.py`. Expected values from the spec's closed forms, not from the mirror: round trip (US1-1), A=B (US1-2), A=1 B=0 (US1-3), S scaled by 0, 1, 2 (US2), still pair (US3-1), empty-inlet cases (G9). Record the tolerance in the header.
- [x] T013 Run `tests/run.sh -q tests/modules/midside`. This also settles the corrected decode in `ideas/cross_synthesis.md`: write the result there.

**Checkpoint 0:** mirror tests pass; gates T001 to T005 answered or recorded as open. **Reached 2026-12-09 for the mirror; T001 to T005 stay open (Matt has not answered; the Decisions table is still Claude's proposals).**

## Phase 1: Build

- [ ] T030 Write `codebox_midside.gen` (encode, decode, `s_encoding`, clamp on decode, `bypass_gate`). Skill: `jit-gen-codebox`.
- [ ] T031 Write `definition.py` (two inlets, two outlets, Params, `render_dim`); build the patcher with `build/py.sh build/build_patcher.py`; drift test; menu entry and README Patches row; `demo_midside` Demos stub row; regenerate the launcher (`build/py.sh build/generate_launch.py`). Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [ ] T032 Write `bench_midside.py` per `bench-test-authoring`: GPU vs mirror on noise, gradient and the A=1 B=0 case; encode then decode through two instances; a changed frame appears in the same frame. Add a `BYPASS_EXPECT` row if T010 says the convention differs.
- [ ] T033 **MATT'S GO**, then run `tests/bench.sh -q tests/modules/midside/bench_midside.py` and the scoped contract bench; record the log paths.

**Checkpoint 1:** bench green; record cost at 512 squared and 1080p (NF-002, no target before the first run).

## Phase 2: Live looks (Matt)

- [ ] T050 Matt opens the patcher: panel, encodings, bypass, empty inlets.
- [ ] T051 Matt: a moving subject over a still background through encode, `f_vf_glow` on S, decode (US2); the record says what he saw.
- [ ] T052 Matt: a `vs_frame_delay` tap into inlet 1, S' at the second outlet (US3).

## Phase 3: Docs and preflight

- [ ] T070 `docs/f-reference/f_midside.md` and the `module-inventory.md` rows (inputs and outputs, bypass table); state the zero-preserving rule and the `char` clipping caveat.
- [ ] T071 Helpfile through the `f-helpfile` skill; Matt looks at it.
- [ ] T072 Preflight Part 1 (`module-preflight` skill); `tests/build/test_gates.py` with Matt's go.
- [ ] T073 Preflight Part 2 (Matt's live looks); then Matt's go to move the folder to `.specify/stable/f_midside/`, with path references updated.

## Record

- 2026-11-25 (Claude, offline): spec, plan and tasks written; nothing run.
- 2026-12-09 (Claude, offline; Matt: "midside" go): T010 to T013 done. `tests/modules/midside/midside_mirror.py` and `test_midside.py`, `tests/run.sh -q tests/modules/midside/test_midside.py` 11/11 (log `tests/logs/20261209-202006-offline.log`, not committed). Recorded float32 tolerance `ROUNDTRIP_TOL = 1e-6`; worst observed round-trip error 5.96e-8 (one ulp near 1). Mutations (note's factor-2 decode, sign flip, dropped 0.5) fail by 0.5, 1.0, 0.5. The corrected decode is settled and written into `ideas/cross_synthesis.md`. Real-pair S1 (NASA portrait and gravel, `overview.md` addendum) also round-trips within 0.5/255 at 8 bits. Not tested: anything on the GPU; G8 bypass is a routing rule only.
- **T010 findings (read, not run):** (1) Two-outlet modules built from one `codebox` stage: `f_crossover` is one split stage with 4 outlets (`n_outlets: 4`), the `bypass_target` is the stage list, `bypass_mode: "param"`, output size by `render_dim` (`size_stages`); an optional second texture inlet is a `mod_inlets` entry with `vs_inState` (as `f_dynamics`' sidechain: a flag Param, here `src_b`, set by `prepend param`), which is how G9's empty-inlet test would be done. (2) Contract bench (`tests/contracts/bench_modules.py`): a processor's first outlet is checked as the first inlet implicitly (its `("in", 1)` is 1-based: the bench counts inlets from 1), every other outlet needs a `BYPASS_EXPECT` row, and the bench feeds the other inlets neutral gray (128/255), not empty, so G9's empty case is not exercised by it. Under G8, out1 = inlet 1 would need `"f_midside": {1: ("in", 2)}`-style row in the bench's 1-based numbering (outlet numbering in that table follows the file's own convention, check at T032). (3) Mode switching: the one-module-two-modes design (G2) changes what the inlets mean, so under bypass in Decode mode, G8 passes M and S as the sources; the table row is the same. Not tried: `mod_inlets` for an optional inlet that is also a primary operand (here inlet 1 is a second operand, not a modulator); T031 must check that `f_dynamics`' pattern fits it.
- 2026-12-09 (Claude, offline; read the installed Vsynth files in `~/Documents/Max 9/Packages/Vsynth`, nothing run in Max; Matt asked whether this is a new blend-mode mixer): `vs_op2` (`vs_op2*.genjit`), `vs_inverter` and `vs_blendmode_mixer` (`vs_bm_*.genjit`) are all `jit.gl.pix ... @type char` (8-bit). `vs_bm_avg` is `(in1*lvl1 + in2*lvl2) / 2 * master`, so M = the avg blend. **Inferred (algebra, not built):** S' = avg(A, inverter(B)) equals 0.5 + (A-B)/2 exactly and never clips; decode A' = 2*(avg(M, S') - 0.25) stays in range when S is unedited, but costs avg + subtract + multiply (about 6 pix for both outputs, B' needs an inverter) and 8-bit rounding of roughly 1 to 2 /255 per round trip (inferred). So the module is a precision (float32, signed S) and convenience (2 pix against about 8) module, not a new kind of blend; the encode, edit S, decode workflow is what Matt's live look (T051) has to justify. Whether `vs_op1` takes a constant for the 0.25 and the 2: not checked.
