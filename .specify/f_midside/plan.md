# Implementation Plan: f_midside

**Date**: 2026-11-25
**Spec**: .specify/f_midside/spec.md

Written offline by Claude from the spec and `docs/f-reference/f_crossover.md` (as the multi-outlet precedent). No gate is decided by Matt; where this plan says "proposed" it leans on a spec proposal and `tasks.md` Decisions is the place to confirm. Nothing was run in Max.

---

## Summary

A processor with two texture inlets and two outlets. Encode: `M = (A+B)/2`, `S' = 0.5 + (A-B)/2` (or signed `S`). Decode: `A' = M + (S'-0.5)`, `B' = M - (S'-0.5)`. Stateless, one forward pass, float32 throughout. It is the cheapest of the five cross-synthesis modules, so it goes first and doubles as the first test of the shared conventions (signed encoding menu, two-inlet processor, per-inlet bypass).

**The risk is not the math**; it is (a) the per-inlet bypass rule (G8) against the library's "source on every outlet" convention, and (b) the 8-bit `char` hop in any neighbor that makes the round trip lossy in a real chain, which the module cannot fix and the doc must say.

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix` (GenExpr), `@type float32`, `@adapt 0` with `render_dim` driving size (as `f_crossover`), codebox `bypass_gate` Param.
- **Shape**: one pix with `mode` and `s_encoding` Params, inputs `in1`, `in2`, two outputs. How two outlets are built from one codebox, or two pix, is read from `f_vf_prism` / `f_crossover` / `f_dynamics` in the first task; not decided here.
- **Tooling**: NumPy mirror `tests/modules/midside/midside_mirror.py`; `tests/run.sh -q tests/modules/midside`.
- **No frame delay**: a forward pass; the previous-frame case is a `vs_frame_delay` tap on inlet 1 (spec G3), outside the module.
- **References**: `docs/f-reference/f_crossover.md` (signed float32 outlets, bypass on every outlet), `docs/f-reference/f_dynamics.md` (second optional inlet), `vsynth-bpatcher` skill (optional inlets, `vs_inState`).

## Constitution Check

`.specify/constitution.md` was not re-read; tiers 1 and 2 are cited from the spec.

✅ Numbers before eyes: the mirror and the round-trip test precede the codebox (mechanical: `test_midside.py`).
✅ Float32 on every path (NF-001) (mechanical: bench reads back a value outside 0 to 1 from the encode).
✅ Bypass via `bypass_gate`, never native `@bypass` (mechanical: contract bench).
⚠️ Per-inlet bypass (G8) departs from "source on every outlet"; Matt confirms in Phase 0.
⚠️ Zero-preserving rule (G10) cannot be enforced; doc and helpfile only.

## Project Structure

```
src/f_midside/
  definition.py              # stage, render_dim, Params (mode, s_encoding, bypass), two outlets
  codebox_midside.gen        # encode and decode, both encodings, decode clamp
tests/modules/midside/
  midside_mirror.py          # float32 mirror: encode, decode, both encodings
  test_midside.py            # round trip, A=B, A=1/B=0 case, S scaling, empty-inlet cases
  bench_midside.py           # GPU vs mirror, encode into a second instance as decode
package/patchers/f_midside.maxpat   docs/f-reference/f_midside.md   package/help/f_midside.maxhelp
src/f_modules/menu.py (entry)   README.md (Patches row; demo_midside Demos stub)
```

## Phases

0. **Gates and mirror (offline).** Confirm G2 to G9; mirror and tests; the round trip also settles the corrected decode formula in `ideas/cross_synthesis.md`.
1. **Build.** Codebox, definition, patcher, menu and README rows, one bench after the codebox exists.
2. **Looks.** Matt: S-only glow on a moving subject over a still background.
3. **Docs and preflight.** Reference doc, helpfile, `module-preflight` skill, inventory rows.

## Risks

| Risk | Handling |
|---|---|
| Per-inlet bypass confuses the contract bench's "source on every outlet" check | read how the bench defines it at T020; add a `BYPASS_EXPECT` row if the convention differs |
| `char` neighbors clip signed S | mid-gray default (G4); doc and helpfile say it |
| Different render sizes on the two inlets | first bench reads it; recorded, not guessed |
