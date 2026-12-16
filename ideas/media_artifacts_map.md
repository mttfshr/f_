# Media artifacts map: the signal path from capture to screen

_Created 2026-11-27 (Claude offline, docs only), at Matt's request, as the parallel of
[optics_map.md](optics_map.md) for the other axis he named: leaning into the artifacts of
the history of screens and media (datamoshing, data corruption, VHS and scanning artifacts).
**Status: 🔵 map / framing note, not a spec. Nothing here is decided, built or tried in
Max.**_

**Sourcing.** The artifact lists are general knowledge recalled without a lookup, so every
"how it looks" claim is **[memory]**. The f_ column was read from
`docs/f-reference/module-inventory.md`, `ideas/optics_map.md`, `ideas/f_mosh.md` and
`ideas/f_raster.md` this session, plus a keyword grep of `ideas/*.md` and of
`docs/vsynth-reference/module-inventory.md`; **not** from the per-module docs or live
patches, so any "Have" may be loose. Not checked: what each Vsynth or jit.fx module
actually does in Vsynth (names only, from grep hits). **jit.fx was checked 2026-11-27**
against `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md` (see "jit.fx check" below);
those docs are an offline read of the installed files, not a run in Max.

## The framing: a signal path, not a bag of effects

Optics asks what light does. This axis asks **what did each stage of a signal path do to
the picture**. The stages, in order:

```
scene -> CAPTURE -> ENCODE -> COMPRESS -> STORE -> TRANSMIT -> DECODE -> DISPLAY -> (re-capture)
```

Every artifact belongs to a stage, and **order matters** the way it does in the optics map:
chroma bleed before a codec looks different from codec blocks before chroma bleed. A
believable "found tape" is the same picture pushed through several stages in physical
order. That is the organizing principle: not a list of looks, but **a chain you can enter
and leave at any stage**.

### Three kinds of artifact (a cross-cutting axis)

The stage tells you where an artifact comes from; this tells you what kind of thing it is.
[memory, interpretive]

| Kind | What it is | Examples | Character |
|---|---|---|---|
| **Inherent** | The medium working as designed | Scanlines, shadow mask, chroma subsampling, interlacing, the pixel grid, quantization | Deterministic, regular, same every frame |
| **Wear / noise** | The medium degrading, accumulating | Tape noise, generation loss, film grain, dust, phosphor burn, flicker | Statistical; builds with repetition |
| **Fault** | The medium failing | Dropouts, tracking error, sync loss, packet loss, bit flips, a lost key frame (datamosh) | Sparse events; hard edges; unpredictable |

This matters for building: inherent artifacts are stateless and parametric (a shader pass),
wear needs statistics or memory, faults need an **event source** (a trigger, a rate, a
seed) and often state. Matt's examples (datamosh, corruption, tracking error) are mostly
the third kind, which is also the kind f_ has the least of.

### Three things an artifact can act on

Another cross-cutting split: **spatial** (blocks, scanlines, subpixels), **temporal**
(persistence, tearing, judder, a stale frame), **chromatic** (bleed, crawl, subsampling).
Many artifacts touch two. Temporal ones need frame memory, the same constraint as every
**temporal** module in the inventory.

## Per-idea notes

_Added 2026-12-15._ The candidates that pass the taste filter below now have their own notes, so they show on the idea map: [generation_loss_feedback.md](generation_loss_feedback.md), [held_block_faults.md](held_block_faults.md), [interlace_tearing_rolling_shutter.md](interlace_tearing_rolling_shutter.md), [sync_loss_state.md](sync_loss_state.md), [composite_ringing.md](composite_ringing.md), [recapture_moire.md](recapture_moire.md) and [chroma_bleed.md](chroma_bleed.md); `f_mosh` already has [f_mosh.md](f_mosh.md). The stock-look items stay in the stage tables only, on purpose (they fail the taste filter). This note stays the map: the framing, the stage tables, the jit.fx check, the chain presets and the taste filter.

## The chain, stage by stage

Status: **Have** = shipped in f_; **Vsynth / jit.fx?** = a module of that name exists but
is unchecked; **Compose** = existing modules, no new code (inferred); **Build** = small
new codebox; **Research** = feasibility unknown; **Skip** = not a single-pass problem.

### 1. Capture

| Artifact | Kind | Status | Notes |
|---|---|---|---|
| Lens distortion, vignette, CA, halation, ghosts | inherent | Have | `f_lens` (this is the optics map's Camera stage; do not duplicate) |
| Sensor noise, low-light grain | wear/noise | Have, loosely | `f_grain` has a persistence layer; film vs sensor noise is a different look (unchecked) |
| Rolling shutter skew and wobble | inherent | Build / Research | Per-row time offset in a sampled source; needs a source with motion (live or `f_vf_lk` field) |
| Motion blur from shutter angle | inherent | Compose, inferred | `f_vf_streak` along a motion field |
| Auto-exposure pumping, white balance hunt | wear | Build | A slow gain follower; `f_dynamics` is a per-pixel temporal relative, not a global one |

### 2. Encode (color and format)

| Artifact | Kind | Status | Notes |
|---|---|---|---|
| Chroma subsampling, chroma bleed (color smeared wider than luma) | inherent | Build, cheap; **jit.fx `vhs`** has `smear` (what it smears is unread) | Blur only the chroma planes; needs a luma/chroma split first (`f_crossover` splits spatial frequency, not chroma: unchecked fit) |
| Composite dot crawl, cross-color rainbowing | inherent | Research | Encode to a carrier and decode again; the ringing at sharp edges is the signature |
| Interlacing, combing on motion, field order | inherent | Build / Research | Alternate rows from two frames; needs two-frame memory |
| Low bit depth, posterization, palette limits | inherent | **jit.fx `bitcrush`** (`color_levels`, `dithering`); Vsynth `vs_dither` | `vs_dither`; `f_halftone` has Bayer; quantize-then-dither is the classic pair |
| Resolution loss (chunky, soft, anisotropic) | inherent | Have / idea | `f_raster.md` (idea); `vs_pixelator`, `vs_pixelator_nonSquare` (Vsynth, unchecked) |
| Aspect and pixel-shape mismatch (non-square pixels) | inherent | Vsynth / jit.fx? | `vs_pixelator_nonSquare` by name |

### 3. Compress

| Artifact | Kind | Status | Notes |
|---|---|---|---|
| Block boundaries, ringing, mosquito noise (8x8 transform blocks, JPEG or MPEG) | inherent | Research | A per-block transform and coarse quantization; 64 taps per pixel is plausible but unmeasured |
| Macroblock motion-vector smear, key-frame loss, repeated delta (datamosh) | fault | Idea | **`f_mosh.md`**: a fake codec on the GPU, block motion vectors plus a held reference plus a key trigger |
| Banding in gradients | inherent | Compose | Falls out of low bit depth |
| Frozen block or stale region after a bad decode | fault | Compose / Build | The held-reference half of `f_mosh`, with a patchy refresh mask |

**Principle borrowed from `f_mosh`: emulate the consequence, not the mechanism.** No codec,
no file; the same look from a motion field and a held frame. Most entries in this map could
follow the same rule.

### 4. Store

| Artifact | Kind | Status | Notes |
|---|---|---|---|
| Tape dropouts (short horizontal white or black dashes) | fault | Build, cheap | Sparse event source plus a short horizontal streak; hash-based, stateless is enough |
| Tracking error (a noisy band, wavy distortion near a screen edge) | fault | Build | Row-dependent horizontal offset plus noise in a band that drifts; needs a clock |
| Head-switching noise (a distorted strip at the bottom) | inherent | Build, cheap | A fixed strip, row-offset and noisy |
| Chroma noise, color smear on tape | wear | Build | Same chroma-plane machinery as stage 2 |
| Wow and flutter (horizontal jitter, time-base error) | wear | **jit.fx `vhs`** has `wiggle` and `wiggle_speed` (inferred from the names) | Otherwise build: per-row slow noise offset; `f_lfo` Wobble or Drunk shapes a modulation source |
| Generation loss | wear | Compose | Iterating the chain; `f_vf_advect` or `vs_feedback`-style feedback with a degrade step in the loop |
| Film gate weave, scratches, dust, flicker | wear | Build for weave, scratches and dust; jit.fx `grain` for grain | `f_deflicker.md` is the opposite (removes flicker); film grain may also be `f_grain` |
| Bit flips, raw corruption (databending) | fault | Build | A hash-driven bit operation on the signal; needs a rule for which bits (float vs 8-bit in the chain unchecked) |

### 5. Transmit

| Artifact | Kind | Status | Notes |
|---|---|---|---|
| Analog snow, static | wear/noise | Vsynth; jit.fx `crt` (`noise_amount`) and `grain` | `sources_noise` exists; snow vs noise is a spectrum and scale question |
| Ghosting from multipath (a faint displaced copy) | inherent | Compose | A shifted, dimmed copy mixed back; `f_vf_warp` plus a mixer |
| Hum bars (a slow horizontal band rolling up the picture) | wear | **jit.fx `crt`** has `roll_line_amount` and `roll_speed` (a rolling bar, inferred from the names) | Otherwise build: a moving low-frequency luma band; a slow LFO on a row coordinate |
| Sync loss: vertical roll, horizontal tearing | fault | Build (`crt`'s roll is a band overlay, by its attribute names) | Row-offset ramp with a wrap; **needs a frame clock**; `vs_sync` is a different thing (global time) |
| Dropped packets, partial frame, wrong-size block | fault | Compose / Build | Hash-selected blocks hold the previous frame (`f_mosh`'s held reference plus a mask) |
| Digital "sparkles" on a bad link | fault | Build | Isolated saturated pixels; hash-driven |

### 6. Display

| Artifact | Kind | Status | Notes |
|---|---|---|---|
| CRT scanlines, shadow mask, curvature, convergence error | inherent | **jit.fx `crt`** (see the jit.fx check) | Shipped: curvature, scanlines, grille, aberration and vignette in one stateless slab; look unchecked in Max. `f_lens` distortion may also cover curvature (unchecked) |
| CRT bloom, halation of bright areas | inherent | Have | `f_vf_glow`, noted as "CRT bloom" in `audio_inspired_visual.md` |
| Phosphor persistence, afterglow, burn-in | wear | Have | `f_vf_advect`, or `glow_profile_and_afterimage.md` (specced) |
| LCD pixel grid, subpixel layout, screen-door effect | inherent | Build | A repeating RGB mask; interacts with `f_raster` |
| Response lag, ghosting trails | inherent | Have / Compose | A temporal smoother; `f_dynamics` Slew is a per-pixel relative |
| Refresh judder, tearing, vsync loss | fault | Build / Research | Tearing is a row-split between two frames; needs two-frame memory and a clock |
| PWM flicker, LED scan, projector rainbow | inherent | Research | Sequential color or row-phase effects; needs a high-rate clock |

### 7. Re-capture (second-order artifacts)

Photograph a screen with a camera and **new artifacts appear that neither device has alone**:
moiré between the pixel grid and the sensor, rolling-shutter banding against the refresh,
an exposure that locks onto a bright scene. These are the "found footage" look.
Mechanism-free version: apply the display stage, then a capture stage, so two grids
interfere. [memory] Check whether `f_weave` or two-grating moiré (`optics_map.md`, "Interference
/ moire") already gives the interference half.

## jit.fx check (2026-11-27)

Source: `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read this session. Both are
an offline read of Max's Jitter Tools 1.3.0 files (Max 9+), not a run. What each object does
is judged from its attribute names, and the `filter` description of both `crt` and `vhs`
is a placeholder in the shipped reference page.

**Correction.** The first pass of this map listed jit.fx overlap as only `pixelsorting`,
`bsort`, `conway` and `wake`. That missed the objects below, so the stage tables have been
updated in place; where a row and this section disagree, this section wins.

| Artifact area | jit.fx object | What its attributes suggest | Not there (by attribute names) |
|---|---|---|---|
| CRT look | `crt` (slab, one pass) | `warp_amount`, `scan_line_strength`, `grille_amount`, `grille_scale`, `aberation_amount` (sic), `interference_amount`, `noise_amount`, `roll_line_amount`, `roll_speed`, `vignette_*` | Phosphor persistence (a separate temporal loop); real sync-loss state |
| VHS look | `vhs` (slab) | `smear`, `wiggle`, `wiggle_speed` | Dropouts, a tracking band, a head-switching strip |
| Low bit depth | `bitcrush` | `color_levels`, `dithering` | |
| Grain | `grain` | `amt`, `size`, `colored`, `color_tint` | |
| Glitch sorting | `pixelsorting`, `bsort` (v8) | threshold, direction, iterations | |
| Held and time-offset frames | `tp.delay`, `tp.warp` | `tp.delay` is a GPU ring with fractional read; `tp.warp` lets a second input's luminance pick the time slice | Block-wise holds; key-frame refresh |
| Displacement by a vector texture | `repos` | A possible "predict" step for `f_mosh` (mode semantics unread) | Block-constant vectors, held-reference feedback |
| One-slab feedback loops | `slide`, `wake`, `conway` | Precedents for generation loss (`wake` is feedback with a convolution stage) | A degrade step inside the loop; not a substitute |

What follows for this map:

- **The stock looks already ship.** `crt`, `vhs`, `grain`, `bitcrush` and `pixelsorting` are
  in Jitter Tools. That is one more reason, alongside the taste filter below, not to build
  them; they are also all single-pass overlays in the axis-8 sense
  ([axes_of_investigation.md](axes_of_investigation.md)).
- **The revised priorities sit outside jit.fx.** `f_mosh` is covered only in one step
  (`repos`, unverified). Generation loss as real feedback has precedents but no equivalent.
  Motion-dependent artifacts have `tp.delay` and `tp.warp` as possible building blocks, not
  tested. Re-capture moiré is not in jit.fx.
- **Open (live, in Max):** what `crt` and `vhs` look like, whether `vhs` `smear` acts on
  chroma, and whether `tp.warp` is a usable base for rolling-shutter-style artifacts.
  The grades in `jit_fx_vs_ideas.md` for `f_mosh` were not changed by this check.

## Compounding principle: chains, not effects

A believable artifact comes from stages in order, so the useful unit is a **chain preset**,
not a single module. Untested compositions:

- **VHS dub:** capture (soft lens) -> chroma bleed -> wow and flutter -> tracking band ->
  dropouts -> generation loss (feedback) -> CRT scanlines and bloom.
- **Bad digital stream:** compress (blocks) -> dropped-block hold -> key-frame loss
  (`f_mosh`) -> sparkles.
- **Camera pointed at a screen:** CRT display stage -> capture stage (rolling shutter,
  exposure) -> moiré.
- **Corrupted file:** bit flips -> block hold -> palette quantization.

The same event source (a rate, a seed, a trigger) driving several fault stages together
would make faults correlate, as real failures do. How this would be exposed (a single
"artifact" module with a stage menu, versus separate modules chained by the user) is an
open design question, the same one `f_modules` menu grouping raises for the optics group.

## Where this sits relative to the other axes

- **Optics map:** `f_lens` (capture) and `f_vf_glow` / `f_vf_advect` (display bloom and
  persistence) are shared. The optics map is *scene* and *camera* optics; this is the
  *signal* after the camera.
- **Phenomena survey:** `phenomena_survey.md` ("Nearer the analog end") named beats,
  heterodyne and aliasing, chaotic circuits and chemical banding. Heterodyne, aliasing and
  beats are the same family as stage 5 interference here.
- **Analog video synthesis (the Vsynth end):** artifacts are what the analog chain did
  *to* a picture; synthesis makes a picture *from* the chain. Same hardware ancestry,
  different direction. Video feedback sits on the border. [interpretive]

## Constraints that shape what is reachable (inferred)

- **A frame clock and a global time:** sync roll, tracking, hum bars, tearing and flutter
  all need a continuous time source. `f_lfo` is the control-side candidate; whether a
  pix-side clock is cheaper is unchecked.
- **Two-frame memory:** interlacing, tearing and held-block faults need the previous frame.
  The inventory's temporal modules (`f_vf_advect`, `f_dynamics`) show ping-pong works; the
  cost caveat in `optics_map.md` (bypassed temporal shaders keep running) applies.
- **Block-structured operations:** block holds and transform blocks need integer block
  coordinates; sample-edge wrapping is an open gate (`G-edge-wrap` in `.specify/gates.md`).
- **8-bit vs float32:** bit-flip style corruption has a different meaning on a float32
  chain. Check what the chain carries before specifying.
- **Event sources:** faults want probability-driven triggers; `docs/vsynth-reference/` notes
  these as missing ("a clock or tempo source ... trigger generators (probability, Euclidean,
  Poisson ...)"), so a fault module may need to bring its own.

## Taste filter (Matt, 2026-11-27)

Matt has deliberately stayed away from effects like tape hiss because they are so popular:
he avoids things that look like a ready-made Instagram filter. So popularity is a negative
here, and the first shortlist drafted for this note (a tape-fault group, a scanline
display module) fails it: those are the stock "retro filter" looks.

**Working criterion (my inference from that remark, not stated by Matt; he should correct
it):** prefer artifacts that behave like a *system* over artifacts that sit on the picture
like an overlay. Concretely, an artifact passes when it is content-dependent or
state-dependent (it responds to motion, to what came before, or to its own dynamics) and
fails when it is a fixed texture or a constant offset that looks the same on any image.
This is the same preference that drew Matt to `f_ks`: the interest is in the mechanism
producing the look, not the look as a preset.

Rough sort against that criterion (interpretive):

- **Likely fail (stock filter looks):** tape hiss, snow, VHS tracking bar and dropout
  overlays, scanline or shadow-mask passes, film grain and dust, vignette, plain RGB split,
  scripted "glitch pack" shifts.
- **Likely pass (mechanism-driven):** datamosh (`f_mosh`: the smear follows the live
  motion), reference-frame drift and held-block faults, generation loss as real feedback
  (it builds and the image evolves), interlacing and tearing driven by real motion between
  frames, rolling shutter skew that depends on the motion in the shot, sync loss as a
  signal with state, composite encode/decode ringing that depends on edges, and re-capture
  moiré between two grids.

Many of the "fail" items also appear in the stage tables above, since the map is meant to
describe the whole axis. They are there for completeness, not as a recommendation.

## Candidate priorities (my read, not a decision)

Revised 2026-11-27 after the taste filter above; the earlier list led with the tape-fault
group and a scanline module.

1. **`f_mosh`** (already captured): the flagship fault, motion-driven by construction.
2. **Generation loss as real feedback:** iterate a degrade step (quantize, blur chroma,
   re-encode) inside a loop so the image evolves rather than carrying a fixed filter.
   Relates to `f_vf_advect` and Vsynth `vs_feedback`; overlap unchecked.
3. **Motion-dependent stage artifacts:** interlace combing, tearing and rolling-shutter
   skew, which need two-frame memory or a moving source.
4. **Re-capture moiré:** two interfering grids (a display stage, then a capture stage),
   shared with `optics_map.md`'s moire row.
5. **Chroma separation and bleed:** still the one stage-2 step that other looks lean on, but
   only worth building if one of the above needs it.

## Open questions

1. One "artifact chain" module with a stage menu, or separate small modules plus chain presets?
2. Is the **inherent / wear / fault** split useful as a taxonomy for the menu, or only for
   thinking?
3. Overlap with Vsynth (`vs_pixelator`, `vs_dither`, `vs_feedback`, the vector raster
   generators) and jit.fx (checked offline, see "jit.fx check"; `crt` and `vhs` still need a look in Max): read those modules
   before any spec.
4. Where does a **fault event source** live: per module, a shared utility, or a sidecar like
   `f_util_vary`?
5. Fidelity versus feel: faithful emulation of a specific format (NTSC, a particular tape)
   or a family of looks? `f_mosh` chose the look.

## Related

[optics_map.md](optics_map.md), [f_mosh.md](f_mosh.md), [f_raster.md](f_raster.md),
[f_deflicker.md](f_deflicker.md), [variable_framerate.md](variable_framerate.md),
[phenomena_survey.md](phenomena_survey.md), `glow_profile_and_afterimage.md`,
`audio_inspired_visual.md`.
