# Implementation Plan: f_blend

**Date**: 2026-12-10 · **Spec**: .specify/stable/f_blend/spec.md · Written offline by Claude; nothing run.

## Summary

A stateless two-inlet, one-outlet float32 mixer: 27 modes in one codebox, opacity via `mix_pct`, Clamp / Unbounded range, bypass. Archetype: processor with one optional extra texture inlet, as `f_convolve` (inlet 1 through `mod_inlets` with `vs_instate`), single-pix, `driving_inlet` per the `vsynth-bpatcher` skill. Shape of the panel and definition follows `src/f_crossover/definition.py` (menus, `bypass` param, `render_dim`).

**The risks are (a) correctness of the modes that no spec publishes (Pin Light, Hard Mix, Darker/Lighter Color), settled by Matt comparing with another image editor, and (b) the compiler's statement budget for 27 modes in one pix (spec G13).** The math is easy.

## Technical Context

- Runtime: Max 9, `jit.gl.pix`, `@type float32 @adapt 0`, `render_dim`, codebox Param `bypass_gate`.
- Tooling: `tests/modules/blend/blend_mirror.py` (NumPy, float32), `test_blend.py`; `tests/run.sh -q tests/modules/blend`. Bench `bench_blend.py` per `bench-test-authoring`.
- References: `docs/f-reference/f_crossover.md`, `f_convolve.md` (second inlet), skills `jit-gen-codebox` (switch, hash, budget), `vsynth-bpatcher`.

## Phases

0. Gates and mirror: independent W3C port plus vectorized mirror plus identities; offline.
1. Build: codebox, definition, patcher, drift, menu, README; bench (Matt's go).
2. Live looks: Matt, comparison with other image-editor.
3. Docs, helpfile, preflight.

## Risk and fallbacks

- Budget overflow: split into two pix (separable | whole-pixel + mix + bypass), spec G13.
- A mode wrong against another editor: change one table row and the mirror line; the menu order does not move.
- Resolution-dependent Dissolve: accepted, documented.
