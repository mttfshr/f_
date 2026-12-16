# f_timemap

**Type:** Processor. Inlet 0: picture and control messages. Inlet 1: time map (optional). Outlet 0: texture.
**Status:** Built 2026-12-06. Module bench and contract bench pass (`tests/logs/20261206-201826-bench.log`), cost measured (`tests/logs/20261206-202847-bench.log`). Matt saw it live the same day: the ramp from a texture behaves as wanted and Depth 120 runs smoothly. Later the same day Matt also passed the helpfile, bypass, two copies, a render size change, Freeze, Reset and other maps. Menu category accepted when `G-menu` closed (Matt, 2026-12-16).

## What it does

It keeps the last 121 frames of the picture and lets every pixel choose how old a frame to show. A second texture, the time map, makes the choice: black shows now, white shows Depth frames ago. A left-to-right ramp gives a slit scan (time spread across the picture); noise, shapes or another video give time displacement, where parts of the picture lag behind others.

With nothing in inlet 1 the map is 0 everywhere, so Offset alone delays the whole picture.

## Signal flow

```
inlet 0 -> vs_inState -> v8 f_timemap_ring.js (3D texture, one slice per incoming frame)
inlet 1 -> vs_inState -> the same script (copied to a non-rectangle texture)
ring + map -> jit.gl.slab f_timemap_read.jxs -> out pix (black with no source; bypass) -> outlet 0
```

delay = Offset + map x Depth, in frames, never beyond the oldest frame stored. The map is the red channel, clamped to 0 to 1.

## Parameters

| Name | Type | Range | Default | Description |
|---|---|---|---|---|
| `depth` (Depth) | float dial | 0 to 120 | 60 | Frames back where the map is white. |
| `offset` (Offset) | float dial | 0 to 120 | 0 | Frames back added everywhere. |
| `interp` (Interp) | menu | Step / Blend | Blend | Step reads whole frames; Blend mixes the two neighbors. |
| `freeze` (Freeze) | menu | Off / On | Off | On: no new frames are stored. |
| `reset` (Reset) | button and message | | | Forgets the stored frames. |
| `bypass` | toggle | 0/1 | 0 | Passes inlet 0 through. Frames keep being stored underneath. |

## Notes

- **Time is counted in frames, not seconds.** One frame is stored per incoming frame, so the delay in seconds follows the source's frame rate: 120 frames is 4 seconds at 30 fps.
- **Blend is subtle at large Depth.** The difference shows with a small Depth (about 4) and fast motion, where Step leaves hard bands.
- **Memory:** about 1 GB of GPU memory per instance with a 1920 x 1080 source (arithmetic, not measured). The store is 8-bit at the source's size, so float32 sources (vecfields included) lose precision; vecfield use is not supported.
- **Cost:** at most about 0.8 ms per instance at 1080p (an upper bound from 12 chained instances).
- A change of source size empties the store. While frozen the change is ignored, so the held frames survive. Unplugging the source while not frozen also empties it.
- Reset while frozen shows black until Freeze is off.
- The read is a `.jxs` shader, not a `jit.gl.pix` codebox: a per-pixel read from a 3D texture did not work from pix (one attempt; constitution, second codebox-first exception).
- **Against stock `jit.fx.tp.warp`** (source read, not run): it also reads a 3D ring through a map. This module adds Depth, Offset, Freeze and Reset, does not wrap from the oldest frame to the newest, and does not show frames that were never written.

## References

Slit-scan photography and "time displacement" video effects: established techniques, no single source.
The 3D-texture ring follows Cycling '74's `jit.fx.tp.delay` (Jitter Tools), adapted; the map copy follows `jit.fx.tp.warp`. The read shader was written for this module.

## Provenance

- **Used:**
  - Cycling '74, `jit.fx.tp.delay` (Jitter Tools): the 3D-texture frame ring, adapted.
  - Cycling '74, `jit.fx.tp.warp`: the map copy.
  - Slit-scan and time-displacement effects: established techniques, no single source.
- **License and notices:** Cycling '74's terms for reusing Jitter Tools code have not been checked.
- **Ours:** The read shader.
- **How known:** recorded at the time; checked in the source audit of 2026-12-11 and 12 (Claude, offline; a search of likely sources, not proof).
