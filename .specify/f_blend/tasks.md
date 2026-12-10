# Tasks: f_blend

**Spec**: spec.md · **Plan**: plan.md · Created 2026-12-10 (Claude, offline). No module code yet.
Record format: date, who observed (offline Claude / live Matt), source.
**Bench and contract-bench runs need Matt's go, one named test, `-q`.** Without asking, only the mirror's own tests: `tests/run.sh -q tests/modules/blend`.

## Decisions

| Gate | Decision | Status |
|---|---|---|
| R1 | One `f_blend`, float32, adds the missing modes | **Matt, 2026-12-10** |
| R2 | Band-split-then-blend goes to cross-synthesis, not here | **Matt, 2026-12-10** |
| A1 / G4 | Menu repeats existing modes (full Photoshop list, 27 entries) | Claude's lean, **open** |
| A2 / G6 | `range` menu Clamp (default) / Unbounded | Claude's proposal, **open** |
| A3 / G5 | Hard Mix = per channel `a + b >= 1` | Claude's proposal, **open** (verify vs Photoshop / Affinity) |
| A4 / G5 | Darker / Lighter Color compare Lum (0.3, 0.59, 0.11) | Claude's proposal, **open** |
| G2 | inlet 0 = base, inlet 1 = blend layer | proposal |
| G7 | W3C soft light | proposal |
| G8 | Dissolve: hash on uv + `seed`, driven by `mix_pct` | proposal |
| G9 / G10 / G11 | alpha ignored, out 1; empty inlet 1 = base; bypass = inlet 0 | proposal |
| G13 | one pix; two-pix fallback if the budget fails | decided at T031 |
| G14 | menu category | at T031 (`G-menu` open) |

## Asks to Matt

1. **A1** Repeat the existing modes in the menu (whole list in one menu)? Lean: yes.
2. **A2** Clamp by default, with an Unbounded option? Lean: yes. Or float32 only, never clamp?
3. **A3 / A4** Hard Mix and Darker/Lighter Color: accept the proposed definitions, or compare on a test pair in Photoshop / Affinity (T050)?
4. A go for Phase 1 (build), after the above.

## Expected source layout

```
src/f_blend/{definition.py, codebox_blend.gen}
tests/modules/blend/{blend_mirror.py, test_blend.py, bench_blend.py}
package/patchers/f_blend.maxpat   docs/f-reference/f_blend.md   package/help/f_blend.maxhelp
src/f_modules/menu.py (entry)   README.md (Patches row, demo_blend stub row)
```

## Phase 0: gates and mirror (BLOCKING)

- [ ] T001 [GATE A1] Menu contents. Folder is `.specify/f_blend/`.
- [ ] T002 [GATE A2] Range menu.
- [ ] T003 [GATE A3, A4] Hard Mix, Darker/Lighter Color definitions.
- [ ] T010 Read `f_crossover` and `f_convolve` definitions and the contract bench bypass rule; record how an optional second inlet with `vs_instate` and one outlet is built, and what bypass asserts. Offline.
- [ ] T011 Write `blend_mirror.py`: per-mode functions, float32, Clamp / Unbounded, opacity, Dissolve with the sin hash.
- [ ] T012 Write `test_blend.py`. (a) A scalar port of the W3C pseudocode for the 16 W3C modes (re-read the spec text itself, not the summary used for the spec) compared with the mirror on a dense (a, b) grid and RGB triples, including the special cases. (b) The US1 identities. (c) US2 `mix_pct` 0 and 100 for all modes. (d) US3 headroom values. (e) Dissolve at 0 and 100. Expected values from closed forms, not from the mirror.
- [ ] T013 Run `tests/run.sh -q tests/modules/blend`; record tolerance and result here.

**Checkpoint 0:** tests pass; T001 to T003 answered or recorded open.

## Phase 1: Build (after Matt's go)

- [ ] T030 `codebox_blend.gen` (skill `jit-gen-codebox`): separable function ×3, whole-pixel block, Dissolve, range, `bypass_gate`; count statements.
- [ ] T031 `definition.py`; build with `build/py.sh build/build_patcher.py`; drift test; menu entry; README Patches row and `demo_blend` stub row; `build/py.sh build/generate_launch.py`. Decide the one-pix or two-pix shape (G13) and menu category (G14). Skills: `vsynth-bpatcher`, `maxpat-json-authoring`.
- [ ] T032 `bench_blend.py` per `bench-test-authoring`: GPU vs mirror, all 27 modes on a gradient pair and a noise pair, both ranges, empty inlet, bypass.
- [ ] T033 **MATT'S GO**, then `tests/bench.sh -q tests/modules/blend/bench_blend.py` and the scoped contract bench; log paths.
- [ ] T034 Cost at 512 squared and 1080p (NF-002).

**Checkpoint 1:** bench green, cost recorded.

## Phase 2: Live looks (Matt)

- [ ] T050 Matt compares the unverified modes (Pin Light, Hard Mix, Vivid Light, Darker/Lighter Color, Divide on black) against Photoshop or Affinity on one pair; record what he saw. Any change is a table row plus a mirror line.
- [ ] T051 Matt opens the patcher: panel, bypass, empty inlet, Unbounded headroom.

## Phase 3: Docs and preflight

- [ ] T070 `docs/f-reference/f_blend.md`, `module-inventory.md` rows (I/O, bypass table); state which formulas are W3C and which unverified; add the `docs/INDEX.md` line.
- [ ] T071 Helpfile via `f-helpfile` skill; Matt looks.
- [ ] T072 Preflight Part 1 (`module-preflight`); `tests/build/test_gates.py` with Matt's go.
- [ ] T073 Preflight Part 2 (Matt); then his go to move to `.specify/stable/f_blend/`.

## Record

- 2026-12-10 (Claude, offline): spec, plan, tasks written. W3C formulas read through a summarizing fetch (not verbatim), non-W3C modes from the Wikipedia Blend modes page prose and memory; see spec "Provenance". Nothing run.
