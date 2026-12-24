# jit.gl.asyncread — Architecture Reference

_Created 2026-07-01; status and fit rewritten 2026-12-24 (Claude, offline)._
_Status: **in use.** Seven f_ modules read a texture back this way (see "Where
f_ uses it"). The mechanism notes come from Cycling '74's documentation (the Max
8 refpage, since the Max 9 one has unfilled placeholders), the "GL Texture
Output" vignette, the "Best Practices in Jitter Part 1" tutorial and forum
threads, including a Rob Ramirez reply. What has been seen in Max is marked as
such; the rest has not been tested here._

## What it is

`jit.gl.asyncread` reads a GPU framebuffer or texture **back into a Jitter
matrix** (CPU-side) using Pixel Buffer Objects (PBOs), so the read doesn't
block the render pipeline the way a naive readback would. It is the
opposite direction of the rest of the f_ library's signal chain, which
stays in the GPU texture domain (`jit.gl.pix`/`jit.gl.slab`, texture in,
texture out). `jit.gl.asyncread`
exists specifically for the case where you need **CPU-side matrix data**
extracted from something that's currently a GPU texture — because some
Jitter operations (color tracking via `jit.findbounds`, color analysis via
`jit.3m`, and other matrix-only CPU objects) have no GPU/texture-domain
equivalent and can only run on a Jitter matrix.

Per C74's "GL Texture Output" docs: **matrix readback is a relatively
costly operation**, full stop — async vs. sync readback is a choice about
*how* costly, not whether it's free. Async (via `jit.gl.asyncread`) is
described as the preferred, more performant route when a readback is
required at all; sync readback (texture output wired directly into a plain
`jit.matrix` object) is simpler but blocks the pipeline. Downsampling on
the GPU (a `jit.gl.texture` with `@adapt 0` and small explicit dims) before
either kind of readback is the standard mitigation when only coarse data
is actually needed (e.g. blob/color tracking doesn't need full-res input).

## Mechanism

- **Two PBOs in tandem**, alternating every frame, so the GPU can keep
  rendering while the previous frame's buffer is being transferred to
  system memory — this is what "asynchronous" refers to.
- **`mode` attribute — `interleaved` (default) vs. `split`:**
  `interleaved` reads a full frame into each internal buffer, switching
  which buffer is active every other frame — **this mode has a one-frame
  readback delay**, explicitly documented ("asyncread stands for
  asynchronous readback because the output matrix is delayed by a single
  frame from the input texture" — C74 tutorial). `split` reads a single
  frame across two passes with concurrent output — implies no added frame
  delay, though the doc doesn't spell out the trade-off it costs for that
  (presumably some throughput or completeness trade against interleaved).
  **Not tested — which mode is right for a given use case is a real
  open question, not just a default-vs-alternative footnote.**
- **`texture` attribute:** target a specific named texture for readback.
  If unset, it reads back the whole `drawto` context instead.
- **Object argument / `drawto`:** required — the name of a drawing context
  (`jit.window`, `jit.pwindow`, or a `jit.gl.node` sub-context). Confirms
  this can read back a `jit.gl.node`'s captured sub-context specifically,
  not just a whole top-level window — relevant if this were ever combined
  with the intra-frame multipass/node work already in this repo's other
  reference docs.
- **`@layer` should be set high (e.g. 1000)** per a Rob Ramirez forum
  reply — this ensures the asyncread object renders *after* everything
  else in its context, so it's reading a complete frame rather than a
  partially-drawn one. This is a load-bearing practical detail, not
  optional tuning — get it wrong and you're reading back an incomplete
  frame.
- **`matrixoutput` attribute:** must be on for the object to actually emit
  the readback matrix out the left outlet.

## Practical gotchas

- **The matrix is alpha first (seen live, 2026-12-21, `f_jam` T010):** planes 0 to 3 are A, R, G, B, as in every
  4-plane Jitter matrix, so red is plane 1. Float32 values came through a `jit.gl.pix` and this object bit-exact.
  A script reading plane 0 as red fails without any error.
- **A texture one pixel wide reads back whole** (bench, 2026-12-23, `f_slip` T010): 1 x 540 float32, within 2e-7.
- **Matrix readback is fundamentally a performance cost, not a free
  convenience.** Every source consulted treats this as something to avoid
  unless a CPU-only matrix operation genuinely requires it — not a casual
  bridge between GPU and CPU domains. For a real-time performance system
  built around staying GPU-resident (which is exactly what f_'s existing
  design principles already do), any use of this object is an intentional
  exception, not a routine pattern.
- **Unverified, worth knowing if a readback goes silent:** a 2026 C74 forum
  thread ("jit.gl.asyncread not working in Max 9.1.4") reports the object
  silently produces no output under Max's newer **Global Context**
  feature — even its own help patch breaks, because `jit.world` can't
  `drawto` a named `jit.gl.asyncread` under that feature. The fix
  reported in the thread is either disabling Global Context in Max's
  preferences, or using `@output_texture` on the upstream object (the
  thread doesn't fully spell out whether that's `@output_texture` on
  `jit.gl.asyncread` itself or on whatever feeds it — worth confirming
  directly before relying on this). Readback works on the
  dev machine in the modules below, and whether Global Context is on there was
  not recorded. If a readback produces nothing on another machine, check that
  preference first.

## Where f_ uses it

| Module | Reads back | For |
|---|---|---|
| `f_util_profile` | the picture | row and column brightness means (`profile_compute.js`) |
| `f_singularities` | a packed block sum | the defect count and its bangs |
| `f_jam` | the vecfield | pushing the physics bodies |
| `f_slip` | a 1 x 540 strip | the brightness at the right of each row, for the lock loop (Pull) |
| `f_rain`, `f_branch`, `f_crack` | the picture on their optional inlet | steering a script |

Vsynth uses the same idiom in `vs_envelope` and `vs_s&h` (`asyncread`,
`jit.3m` mean, `> 0.5`, `onebang`) and in `vs_b2b` (offline read, 2026-11-24).

**When to reach for it:** a script or a CPU-only object needs numbers from a
texture. Shrink the texture on the GPU first, read the small one, and expect
the numbers a frame late. If a pix can do the job, stay on the GPU.

## Open questions

- **Global Context:** whether it breaks readback in this Max, as the forum
  thread reports for 9.1.4. Not checked.
- **`interleaved` vs `split` mode trade-off** — the one-frame-delay-vs-not
  distinction is documented, but what `split` costs in exchange isn't
  spelled out anywhere found. Untested.
- **What `@output_texture` actually refers to in the Max 9.1.4 workaround**
  — attached to `jit.gl.asyncread` itself, or to whatever feeds it (e.g.
  `jit.movie`/`jit.grab`, which do have their own `@output_texture`
  attribute for a different purpose)? Ambiguous in the source thread.
