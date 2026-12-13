# Unlock review, pilot

Claude, 2026-12-13, offline: reading only, nothing run. Matt asked whether older items have been
unlocked by later work, and allowed paused modules into this review only. No note, gate or module
was changed. "Overtaken" and "testable" are Claude's judgments.

## Hits

| Item | It stalled on | What has changed | Verdict |
|---|---|---|---|
| `f_stereogram` (`.specify/paused/`, `P-stereogram`: "Vsynth render-to-texture limit") | strips need same-frame passes (spec, 2026-06-30) | `f_sirds` (first commit of `src/f_sirds` 2026-07-17) is that module, 13 chained pix. `docs/max-reference/intraframe_multipass_architecture.md` says a plain pix chain has no frame delay | **Overtaken.** The gate row and the paused folder look stale |
| `f_loop_to_cycle` (captured 2026-07-26; `P-feasibility`) | can each pixel read its own frame of a loop on the GPU? | `f_timemap` (built 2026-12-06): per-pixel delay over 121 frames from a 3D-texture ring, with Freeze (`docs/f-reference/f_timemap.md`) | **Mostly unlocked** for a loop recorded live. Gaps: it loads no clip, does not wrap, is 8-bit |
| `f_texture_sampler` (same row) | can one shader read an arbitrary stored frame? (option A probe) | the same: a `.jxs` slab reads the ring; one attempt from a pix codebox failed | **Unlocked** for reading. Triggers, pads and clip capture are still unbuilt |
| `variable_framerate` (same row) | GPU-resident frames or CPU seek | the same | **Partly.** Its WFG route never needed this |

None of the three notes mentions `f_timemap`.

## Already overtaken, filed as paused

| Folder | State |
|---|---|
| `f_dither_grain` | folded into `f_vf_seeds` on 2026-07-21 (its own banner) |
| `f_caustic_scatter` | built and shipped in `f_caustic` 2026-10-07 (spec status line); two tasks unticked (T037 partial, E06) |

## No change found

| Item | Why |
|---|---|
| `f_vf_chroma` | the first-hit retool in `continuity.md` was never tried. It was not blocked by a missing capability; `f_vf_prism` does a neighboring effect but not the rainbow |
| `f_apollonian` | parity bug; the `f_poincare` arithmetic route is already on `P-moebius-tiling` |
| `f_focus` | the `jit.fx` finding is already on `P-focus` |
| `f_vf_temporal_smooth` | the `jit.fx.slide` route is already on `P-tensor-vecfield-ops` (untested) |
| `f_cmap` | paused because the look did not land, not for a capability |
| `f_raster` | shelved as covered by `vs_pixelator`; no supersampling route found in `jit_fx.md` (searched, not read through) |
| `f_vf_glass` | waits on a use, not on work |

## Suggested actions (all applied 2026-12-13 at Matt's go)

1. Remove `P-stereogram` and retire `.specify/paused/f_stereogram/`, naming `f_sirds`.
2. Add `f_timemap` to `f_loop_to_cycle`, `f_texture_sampler`, `variable_framerate` and `P-feasibility`,
   and reconsider `needs: f_texture_sampler` on `f_loop_to_cycle`.
3. Move `f_dither_grain` and `f_caustic_scatter` out of `paused/` (check the two unticked tasks first).

## What this did not cover

The other concept, research and parked notes; `cv.jit` and Vsynth as sources of new capability.
