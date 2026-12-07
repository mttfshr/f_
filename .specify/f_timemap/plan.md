# Implementation Plan: f_timemap

**Date**: 2026-12-06 (Claude, offline). **Spec**: spec.md. Nothing built.

## Summary

A script keeps the last 60 input frames in one 3D texture; a `.jxs` shader on `jit.gl.slab` reads a
different frame at each pixel; one pix stage does bypass and output. The write side follows the probe
(`scratch/timemap_probe/`, Matt live, 2026-12-06), which follows Jitter's `jit.fx.tp.delay`.

## Overlap with stock Jitter (read 2026-12-06, source only, not run)

`jit.fx.tp.warp` does the core of US1 and US2: a 3D ring (`num_slices`, default 80) read at
`fract(slice + map.r)`. By its source it has no Depth, Offset, Freeze, Reset or built-in ramps, it
wraps from oldest to newest (against FR-003), and it does not hold back unwritten slices. The case
for f_timemap is those differences. Matt confirms that before the build (T001).

## Signal chain

```
inlet 0 (picture + control) -> vs_inState -> v8 f_timemap_ring.js -> ring (3D, char) + head, written
inlet 1 (map)               -> vs_inState -> script (copy to a rectangle=0 texture) -> slab input 1; state flag -> shader map_on
ring -> jit.gl.slab f_timemap_read.jxs (render size) -> out pix (bypass_gate, black with no input) -> out0
```

## Files

```
src/f_timemap/definition.py          controls, out pix, inlets, bypass
src/f_timemap/codebox_out.gen        bypass and the no-input case
src/f_timemap/timemap_scene.py       generates raw_ui.json (script, slab, wiring), as f_particles
package/javascript/f_timemap_ring.js ring writer, freeze, reset
package/code/f_timemap_read.jxs      per-pixel read
tests/modules/timemap/               timemap_mirror.py, test_timemap.py, bench_timemap.py, bench_timemap_cost.py
```

## State (in the script)

`count` (frames written since the last restart), `head = (count - 1) mod 60`, `written = min(count, 60)`,
`frozen`. A restart (load, Reset, input size change) sets `count = 0`. While frozen nothing is written
and a size change is ignored until unfreeze, so a frozen clip is not lost (the probe resized first).

## Decisions (Claude's proposals; T002 is Matt's yes)

1. **Controls.** Depth 0 to 59 (default 59), Offset 0 to 59 (default 0), Map: Ramp X / Ramp Y / Radial
   (default X), Interp (default on), Freeze (off), Reset, Bypass.
2. **Map selection.** The menu picks the built-in ramp; a patched inlet 1 overrides it. This reads
   FR-004 and US2 acceptance 2 together: there is no "inlet 1" menu entry.
3. **Read.** `d = clamp(offset + map * depth, 0, written - 1)`. Interp off rounds `d`. Interp on fetches
   the two neighboring slices at their centers and mixes them in the shader, so nothing depends on the
   3D texture's wrap mode and oldest never blends with newest. `written = 0` gives black.
4. **Storage type.** The ring is forced to `char` (NF-002). The probe used the input's type, which would
   make a float32 source four times the memory.
5. **Sizes.** The ring is at the input size; the slab and out pix follow the render size (FR-009).
6. **Bypass.** `bypass_gate` on the out pix; the ring keeps recording underneath.

**Changed 2026-12-06 (Matt, live):** the Map menu and built-in ramps are removed (Decisions 1 and 2); the map is
inlet 1 only and reads 0 unpatched. That also drops "works with one cord" as a difference from `jit.fx.tp.warp`.

**Changed again 2026-12-06 (Matt):** 121 frames, Depth and Offset 0 to 120, Depth default 60. Numbers elsewhere in this
plan that say 60 or 59 are the earlier version; memory at 1080p is about 1 GB (arithmetic).

## Constitution check

- Codebox-first: second exception, shader on `jit.gl.slab` with a script managing the texture (judged).
- Bypass by `bypass_gate`, never native (mechanical: preflight).
- `definition.py` is the source of truth (mechanical: drift).
- Numbers before eyes: mirror, then module bench, then looks (judged).
- Cost at or under 2 ms at 1080p (mechanical: cost bench). **At risk**: not measured, and the per-frame
  3D slice upload is outside what a pix cost bench times.

## Verification

| Story | Mechanism | When |
|---|---|---|
| US1 | mirror; module bench (ramp X and Y, Depth 0); Matt looks | Phase 3, 4 |
| US2 | `bench_timemap.py`: constant and ramp maps against numbered frames; Matt looks with noise | Phase 3, 4 |
| US3 | module bench (freeze, offset); Matt sweeps Offset | Phase 3, 4 |
| NF-001 | cost bench | Phase 1 (probe), 3 |
| NF-003 | two instances, live | Phase 1, 4 |

The codebox bench cannot run a slab or a script, so tier 2 is a module-level bench on the built
patcher. Read for T012 (2026-12-06, source only): `bench_module.js` has a `segments` timeline (params,
wait N frames, snapshot), so frames can be stepped. Its input textures are loaded once per job, so
numbered frames need a small addition (a segment that loads a new input). It has no timing, and
`benchclient.measure()` runs one codebox only, so cost is a frame-rate difference read in a patch
(the probe now; the built module at T031).

## Open risks (Phase 1 answers them before the build)

Phase 1 run (Matt, live, 2026-12-06): risks 1, 2 and 4 pass. **Risk 3, cost, is unmeasured:** the probe's
readings were capped near 125 fps and its baseline did not reproduce (T013). T031 measures it on the
built module with several instances, so the load rises above any cap.

1. Two instances sharing a texture, or a size change leaving stale frames.
2. A `char` ring fed a float32 source: converted correctly or not.
3. Cost at 1080p, and the 0.5 GB allocation (NF-002 figure is arithmetic).
4. Answered (Matt, live, 2026-12-06): the map is the right way up, once the script copies it to a
   `rectangle = 0` texture as `jit.fx.tp.warp` does. Without the copy the corner map did not work
   (cause inferred: a rectangle texture read with 0 to 1 coordinates). T021 and T022 carry this.
