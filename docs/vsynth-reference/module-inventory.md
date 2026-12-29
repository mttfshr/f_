# Vsynth Module Inventory

> Vsynth is by Kevin Kripper and is distributed under CC BY-NC 4.0 (https://creativecommons.org/licenses/by-nc/4.0/). These are notes about Vsynth, not part of it.

**Status:** Analysis complete — all priority modules read, 2026-05-31.

**Purpose:** Flat reference of every Vsynth module with type, tier, inlet/outlet count, and one-line description. The capability map for f_ design: answers "does Vsynth already do X?"

**See also:** [`docs/f-reference/module-inventory.md`](../f-reference/module-inventory.md) — the equivalent flat capability map for the f_ extension layer built on top of this (color grading, vecfield-driven effects, discrete-item generators, etc). Most "should this be a new module" questions belong there first; come here when the answer might already exist in core Vsynth instead.

**Tier definitions:**
- **Tier 1** — single-pass, stateless. No frame memory. Pure shader.
- **Tier 2** — multi-pass within one frame, no frame-to-frame state. (Not yet observed in Vsynth.)
- **Tier 3** — frame-to-frame state. Reads previous frame output as input to current frame. Implemented via multiple `jit.gl.pix vsynth` instances whose draw order creates the temporal relationship — no CPU readback required.

**Note on vector subsystem:** Vsynth includes a parallel vector output subsystem (`patchers/vector/`) for XY oscilloscope-style output. f_ operates entirely in the raster domain. Analyzed offline 2026-11-24: see "Vector Subsystem" near the end. It is an audio-rate (DSP) signal family with texture bridges in both directions.

---

## Sources

| Module | Tier | Notes |
|--------|------|-------|
| `vs_sources/sources_cam` | 1 | Camera input |
| `vs_sources/sources_color` | 1 | Solid color generator |
| `vs_sources/sources_movie` | 1 | Movie file playback |
| `vs_sources/sources_noise` | 1 | Noise generator |
| `vs_sources/sources_oscillator` | 1 | Oscillator source |

---

## WFG Family

| Module | Tier | Notes |
|--------|------|-------|
| `vs_wfg_3` | 1 | **3 inlets:** FM In/Control In, PM In, PWM In. **2 outlets:** Texture Out, Inverted Texture Out. `@type float32`. Gen swappable: `vs_wfg3.genjit` / `vs_wfg3_pow.genjit`. `vs_bline` on freq, fm, pm, speed, bias. `vs_range` on freq (0–1020 / 0–10000), fm, pm. `vs_newTime` for animation. `vs_inState` on FM, PM, PWM inlets. `vs_canvas` for global enable. |
| `vs_wfg_2` | 1 | Earlier WFG variant |
| `vs_wfg_av` | 1 | Audio-video WFG — audio signal drives waveform. Same `jit.catch~` / `jit.scanwrap` / `jit.gl.node @capture` / `dspstate~` machinery as `vs_audio2video`; whether it also starts DSP was not checked (no `dac~` seen in the first objects read). |
| `vs_wfg_bipolar` | 1 | Bipolar output variant |
| `vs_wfg_polarizer` | 1 | |
| `vs_wfg_rad` | 1 | Radial WFG — output radiates from center |
| `vs_wfg_s` | 1 | |
| `vs_wfg_shapes` | 1 | Shape-masked WFG |
| `vs_wfg_tri_core` | 1 | |

*Gen implementations in `code/`: 6 waveforms (sine, pulse, saw, ramp, trig, empty) × base + wfg3 + wfg3_pow. Radial variants: `vs_radial_<waveform>_<circle|sp1|sp2>` (15 files). Shape variants: `vs_shapes_<waveform>_<shape>` (36 files).*

---

## LFO

| Module | Tier | Notes |
|--------|------|-------|
| `vs_lfo` | 1 | CPU-side LFO; 6 waveforms via gen. |

---

## Processors — Geometry / UV

| Module | Tier | Notes |
|--------|------|-------|
| `vs_displacement` | 1 | **5 inlets:** primary texture + fmx, fmy, angle_m, zoom_m (each via `vs_inState`). Displacement field in polar space (`poltocar`). Texture modulation remapped [0,1]→[-1,1]. Params: zoom, angle, x/y offset, bound mode (Clear/Clamp/Wrap/Mirror), polar/bipolar mode. `vs_bline` on x, y, zoom. |
| `vs_offset` | 1 | A constant value as a texture (one `offset` slider, 0 to 1; a second outlet sends the number). It has no texture inlet and does not shift a picture; this row said "XY pixel offset" until 2026-12-28 (patcher read, offline, Claude) |
| `vs_offset+rot` | 1 | Offset + rotation |
| `vs_cartopol` | 1 | Cartesian → polar UV transform |
| `vs_poltocar` | 1 | Polar → cartesian UV transform |
| `vs_fish_eye` | 1 | Fisheye distortion; aperture param |
| `vs_flip&swap` | 1 | Flip x/y axes, channel swap |
| `vs_pixelator` | 1 | Pixelation / blocky downscale |
| `vs_pixelator_2` | 1 | |
| `vs_pixelator_nonSquare` | 1 | Non-square pixel variant |

---

## Processors — Color

| Module | Tier | Notes |
|--------|------|-------|
| `vs_colorizer` | 1 | Color tint; hue + rgba |
| `vs_colorizer_2` | 1 | Extended: hue, sat, light, pedestal, modulation |
| `vs_cos_palettes` | 1 | Cosine palette colorizer; 4 preset palettes, animatable |
| `vs_hsl_modulator` | 1 | HSL with modulation inputs |
| `vs_hue_rot` | 1 | Hue rotation |
| `vs_huemod_2` | 1 | Hue + saturation modulation |
| `vs_inverter` | 1 | Invert (parametric: -1 to 1) |
| `vs_rgb_mixer` | 1 | Per-channel RGB level mix |
| `vs_rgb_offstr` | 1 | RGB offset and stretch |
| `vs_rgb_swiz` | 1 | RGB channel swizzle/remap |
| `vs_rgb2luma` | 1 | RGB to luminance |
| `vs_rgb2sepia` | 1 | RGB to sepia |
| `vs_rgb2yuv` | 1 | RGB to YUV color space |
| `vs_transfer_curves` | 1 | Transfer curve adjustment |
| `vs_duotoner` | 1 | Two-color toner; threshold + smooth |
| `vs_wavefolder` | 1 | Wavefolding on luma |

---

## Processors — Keying / Compositing

| Module | Tier | Notes |
|--------|------|-------|
| `vs_alpha_blend` | 1 | **3 inlets:** Blacks In, Whites In, Alpha Texture In. Alpha channel of 3rd texture drives blend. |
| `vs_alpha_blend_2` | 1 | Mode toggle + threshold/smooth variant |
| `vs_chroma_key` | 1 | Color-based keying; threshold, smooth, color picker |
| `vs_clr_xtrct` | 1 | Color extract/isolate |
| `vs_comparator` | 1 | Threshold comparison op |
| `vs_crssfade` | 1 | 2-inlet crossfade: `mix(in1, in2, fd)`, no `@type` set, so it follows its input: a float32 tensor comes through looking the same as with `jit.fx.tr.xfade @type float32` (Claude, in Max, screenshots, 2026-12-24). |
| `vs_fader` | 1 | Level control |
| `vs_luma_key` | 1 | **2 inlets.** Luma-based keying with threshold and smooth |
| `vs_quad_crossfader` | 1 | XY joystick-controlled 4-source crossfade |
| `vs_vca` | 1 | VCA-style amplitude control: `out = in1 * (bias + am * in2)` (the pix is `* am`, `+ bias`, `*`), `vs_inState` on the modulator, `vs_bline` on both dials. With an inverted modulator it is a ducker. |

---

## Processors — Mixing

| Module | Tier | Notes |
|--------|------|-------|
| `vs_mixer_3` | 1 | 3-input weighted mix. Per-channel level + master. `@adapt 0 @type char`. |
| `vs_mixer_3_avg` | 1 | 3-channel average mix |
| `vs_mixer_6` | 1 | 6-input weighted mix |
| `vs_mixer_fdbk` | 3 | Feedback mixer — mixes current input with fed-back output |
| `vs_mixer_spat` | 1 | Spatial mixer — position-modulated mix |
| `vs_mixer_spat2` | 1 | Spatial mixer variant |
| `vs_blendmode_mixer` | 1 | 2-input with 12 selectable blend modes. Gen file swapped at runtime via `@gen filename`. |

*12 blend modes via `code/vs_bm_*.genjit`: absdiff, add, alpha, avg, exclude, max, min, mod, mult, negate, screen, sub. Selected by swapping `@gen` filename at runtime.*

---

## Processors — Filtering / Temporal

| Module | Tier | Notes |
|--------|------|-------|
| `vs_filter_hp4x` | 1 | High-pass spatial filter, 4× |
| `vs_filter_lp2x` | 1 | Low-pass spatial filter, 2× |
| `vs_filter_lp4x` | 1 | Low-pass spatial filter, 4× |
| `vs_filter_spat` | 1 | Spatial filter with response modes |
| `vs_filter_temp` | 3 | Temporal filter, per-pixel one-pole with **one** `attack` coefficient (default 0.1; 1 = no memory), so rise and fall are the same: not asymmetric attack/release despite the earlier label. Two slide pix (a `char` one and a `float32` one) plus passthrough pix; draw-order frame memory; two outlets, the second a highpass-style form (inferred). Its comment cites a Max forum `jit.slide` thread. Read from the patcher, offline, 2026-11-24. |
| `vs_frame_delay` | 3 | Frame delay buffer. Uses `jit.gl.textureset.js` — JS-managed explicit texture set. Different from two-pix draw-order; supports longer delays. xfade param. |
| `vs_convolve` | 1 | 3x3 convolution: nine `live.numbox` kernel cells (`r00`-`r22`), a kernel-preset menu (top / right / left / bottom Sobel, emboss, box blur, Gaussian 3x3 and more), `vs_scrub` on the menu, `vs_bline` on the width. The only convolution in Vsynth, and 3x3 only (patcher read, offline, 2026-11-24). |
| `vs_degrader` | 1 | Resolution degradation |
| `vs_dither` | 1 | Dithering |
| `vs_edges` | 1 | Edge detection; freq, threshold, smooth |
| `vs_differentiator` | 3 | Frame differencing: a passthrough pix and a `char` pix that outputs `absdiff(in1, in2)` on two outlets. Two-pix shape is the draw-order frame-memory pattern, so `in2` is probably the previous frame (inferred; the wiring was not traced). Read offline, 2026-11-24. |

---

## Processors — Math / Signal

| Module | Tier | Notes |
|--------|------|-------|
| `vs_op1` | 1 | 1-input math op (add, mult, div, inv, comp1, comp2, pass, subs) |
| `vs_op2` | 1 | **2 inlets.** 2-input math op (same set + max, min) |
| `vs_3bandsplit` | 1 | 3-band split **by luma value, not spatial frequency**: a Rec.601-weight `dot` of luma, then three triangular windows on it (`abs`, `clamp`), one per outlet. Tonal bands only. |
| `vs_band_splitter` | 1 | Luma band split with a swept window: `lowth` / `highth` thresholds plus `range`, `offset`, `speed`, `smooth` and a `bin` (B&W) mode, driven by `vs_oldTime` / `p new_time` from `r vs_ntime`. Also tonal, not spatial. |
| `vs_s&h` | 1 | Texture sample and hold: `jit.gl.asyncread`, a `button`, and `routepass enable jit_gl_texture jit_matrix bang`, so a `bang` message is accepted; an inner `p bang` is the `vs_b2b` idiom (`jit.3m` mean, `/ 255.`, `> 0.5`, `onebang`), so a texture going bright can also fire it (the trigger wiring is inferred). Held frame is kept by drawing a `@thru 0` slab every `r draw`. Read offline, 2026-11-24. |
| `vs_s&h_spat` | 1 | Spatial sample and hold: a `char` pix that `sample`s at a held coordinate and `mix`es by a third inlet; no readback. A coordinate hold, not a time hold (inferred from the pix objects). |

*Math op gen implementations in `code/`: `vs_op<type>` (1-input) and `vs_op2<type>` (2-input): add, comp1, comp2, div, inv, max, min, mult, pass, subs.*

---

## Feedback / State

| Module | Tier | Notes |
|--------|------|-------|
| `vs_feedback` | 3 | Two `jit.gl.pix vsynth` instances; draw order creates frame memory. `@type char` on feedback path. Feedback codebox: `mix(in1, max(in1, in2), amt)`. `vs_bline` on amt. |
| `vs_envelope` | — | **One-shot A-R envelope generator, not a follower.** A `button` (or a `bang` message, or the `vs_b2b`-style `p bang` brightness trigger) sends `1. <attack> 0. <decay>` to a `bline`; the value goes to `param amp` of a `jit.gl.pix @type float32` that outputs a 1x1 texture. Attack and decay sliders are scaled `* 60.` (frames at an assumed 60 fps) via `vs_range`. Gated by `p canvas_lfo`, so it counts as an LFO-family source for the global LFO toggle. Read offline, 2026-11-24. |
| `vs_envelope_follower` | — | **Audio** follower. Inlet goes through `typeroute~` to `peakamp~`, which `r draw` polls (a bang per frame); the level is written into a 1x1 `char` matrix, smoothed with `jit.slide` using `slide_up` and `slide_down` (a `function` curve, `vs_envf_slide_control`, maps one control to both), and drawn to a texture and a multislider. `loadbang` sends `1` to `dac~`, so loading it starts DSP. Read offline, 2026-11-24. |
| `vs_chemical_osc` | 3 | Named for the Belousov-Zhabotinsky reaction (its help: "Experimental oscillator based on the Belousov–Zhabotinsky reaction"), but **by its object list a feedback video loop, not a PDE solver** (checked offline 2026-11-27, Claude, from `patchers/vs_chemical_osc.maxpat` and its help: pix passes titled slide, hue+sat, blur x2, rota, luma_key, fixed_sine; no reaction terms read). **Pix contents read 2026-12-18 (Claude, offline, from the nested gen patchers):** slide = `out = in1 + (in2 - in1) * attack` (temporal smoothing against the last frame); hue+sat = rgb2hsl, add hue, scale saturation, back; blur = 5-tap separable, twice; rota = polar rotate, zoom, offset; luma_key = threshold on luma, which switches between the fed-back picture and the source; fixed_sine = `fract(sin(luma * 2pi) * 0.5 + 0.5)` banding into a fixed color. So: a threshold-and-blur feedback loop with a rotating, zooming, color-cycling banding. No two-variable state, no refractory variable, no diffusion step: BZ-like spiral and ring looks come from the color-cycle and the rotate/zoom, not from a reaction. With a camera patched it reacts to the picture. Its help describes a prepatched source when nothing is connected. **8 `jit.gl.pix vsynth` instances** — Vsynth's most complex Tier 3 module. Named passes: slide (attack/release), hue+sat, two blur passes, rota (rotation/zoom/offset), additional signal processing. Full multi-pass pipeline in a single named GL context. |

---

## Audio

| Module | Tier | Notes |
|--------|------|-------|
| `vs_audio2video` | 1 | Audio signal → texture: `jit.catch~ @mode 1` collects the waveform (frame size from `dspstate~`, `(1./60.)` of the sample rate), `jit.scanwrap` and a float32 matrix fill a texture through `jit.gl.node @capture 1`; an `Intrp.` interpolation switch and a mode menu; `s trig_res` is sent. `loadbang` sends `1` to `dac~`, so loading it starts DSP. Read offline, 2026-11-24. |

---

## Analysis / Metering

| Module | Tier | Notes |
|--------|------|-------|
| `vs_scope` | — | Texture scope display: a `jit.pwindow` fed by a `vs_texCopy` slab, `s trig_res`, `r vs_render_interp`, zoom and flip controls (patcher read, offline, 2026-11-24). `vsc_data_scope` is a separate bare multislider for plotting a scalar. |

---

## System / Infrastructure

| Module | Tier | Notes |
|--------|------|-------|
| `vs_render` | — | Render context owner; qmetro, GL context, fps |
| `vs_modules` | — | Module layout and sizing system |
| `vs_sync` | — | Sync controls: `sync_lock` (a `live.tab`, 4 positions), `sync_time` dial, `sync_invert`; outputs `sync_lock` / `time` / `sync_invert` messages. A selector of how a module follows global time, not a clock. |
| `vs_sync_time` | — | **Time-ratio selector, not a tempo clock.** A `live.dial` (`sync_divtime`) picks an entry from `timediv.txt` (`0`, then -0.0625, -0.2, -0.25, -0.333, -0.5, -1, -2, -3, -4, -10) through a `coll`; `p time_div` reads `r time` and emits `time $1`. There is no BPM, beat or bang source anywhere in the Vsynth patchers read so far (offline, 2026-11-24). |
| `vs_output` | — | Output / cornerpins routing to display |
| `vs_preview` | — | Preview window |
| `vs_preview_floating` | — | Floating preview |
| `vs_snapshot` | — | Still-image export, not a state snapshot (corrected 2026-12-21): `jit.gl.asyncread` into a matrix, `exportimage` to a dated `.png` on the Desktop; accepts `bang` and `dpi`. Patcher read, offline, 2026-12-21. |
| `vs_snapshot_2` | — | Still-image export to a chosen folder with a file name and a running number; accepts `bang` and `dpi`. Patcher read, offline, 2026-12-21. |
| `vsc_presets` | — | Preset panel over the host's `pattrstorage`: store, name, delete, read, write; one tab morphs between two presets (`vs_preset_ease`), another morphs among four by `recallmulti` weights from a `nodes` pad. No timeline, cue order or timed sequence. Patcher read, offline, 2026-12-21. |
| `vs_video_monitors` | — | Video measuring display: `jit.gl.asyncread` into `jit.scope` with a mode menu and Freeze. Display only, no data outlet seen. Patcher read, offline, 2026-12-21. |
| `vs_title_generator` | — | Text source: `jit.gl.text` captured by a `jit.gl.node`; font, size, align, tracking, scroll, a typewriter mode. Patcher read, offline, 2026-12-21. |
| `vs_xyz_disp` | — | The raster family's 3D module: a 100x100 `jit.gl.gridshape` plane into a `jit.gl.mesh`, displaced in x, y and z by a texture in a vertex shader (`vtfk.jxs`), captured by a `jit.gl.node`; draw mode, line width, rotation and position. Patcher read, offline, 2026-12-21. |
| `vs_capture` | — | Video capture |
| `vs_syphon_client` | — | Syphon texture input |
| `vs_syphon_server` | — | Syphon texture output |
| `vs_spout_client` | — | Spout texture input (Windows) |
| `vs_spout_server` | — | Spout texture output (Windows) |

---

## Vector Subsystem (analyzed 2026-11-24)

Read from the installed package (`~/Documents/Max 9/Packages/Vsynth/patchers/vector/`, 32 patchers, plus `help/`, `vector_launcher/` and `vector_io_config.json`), offline, by Claude, 2026-11-24. Nothing was run in Max, and no oscilloscope or audio interface was involved. `vector_launcher/vs_Vector Launcher_help.maxpat` and the `.maxhelp` files are the source for the usage notes. About 22 patchers were dumped object by object; the rest (`vector_3d_displacement`, `vector_fisheye`, `vector_flip&swap`, `vector_modules`) were read by name and help text only.

**What it is.** A parallel module family, in the f_ sense a different signal type: an **audio-rate XY (and optional B, brightness) signal** that drives an oscilloscope in XY mode or a vector display. Modules pass `multichannelsignal` (`mc.*` objects, `mcs.gen~`, `gen~`) on audio cables, not `jit_gl_texture`. A drawing is a path the beam follows, not a frame. **DSP is the medium here**, and the launcher says to set the audio interface to 192 kHz.

**Bridges to the raster world.**
- `vector_tex2audio`: `jit.gl.asyncread` into a `jit.matrix` and `jit.peek~` writes a texture into a polar or bipolar mono audio signal (a scan of the image). Has a sync inlet.
- `vector_audio2tex`: `jit.catch~` (3 channels, `@framesize 4096`) feeds a `jit.gl.mesh @draw_mode line_strip` captured by a `jit.gl.node`, so the XY-B path becomes a texture to mix with raster modules (its help: "mix with Vsynth's videosynthesis modules"). `s trig_res` is sent.
- `vector_xyb_compose`: `mc.combine~` joins XY and B.
- Generators that take a texture: `vector_raster_generator` (a `routepass jit_gl_texture jit_matrix phase`; scan lines modulated by it), `vector_grid_generator`, `vector_poly_raster_generator` (a `poltocar` pix), `vector_outline_generator` (`jit.gl.slab` plus a `jit.gen` that reads `nearestpix` neighbors: an image's outline as XY).

**Output.**
- `vector_3ch_out`: the hardware output (X, Y, B channels 1-8, brightness on/off and level, brightness delay 0-40 ms, a preview, settings saved to `vector_io_config.json`: `x` 1, `y` 2, `b` 3, `bdelay` 18). Help: use only one, like Vsynth's Render. Contains a `vector_audio2tex` bpatcher and a `vs_output` bpatcher.
- `vector_sosci`: loads the Sosci VST (`vst~ 3 2`, phosphor presets, `focus`, `smoothing`, `mode`) as a software oscilloscope.
- `vector_preview`: a preview window (`sig~`, `mc.sig~ @chans 2`, `dspstate~` for frame size, `js bpatRect.js`).
- `vector_launcher/`: snippets (rutt_etra, infinity_cube, radial_raster, infinite_terrain, spiky_blob, calibration, and others) and an OsciRender VST snippet usable as generator, processor or visualizer.

**Generators:** `vector_raster_generator` (inspired by Ivan Marusic Klif's REWereHere patch, per its comment; speed, lines, dir, refresh, xm / ym / bm modulation, `binv`), `vector_grid_generator` (`speedH`, `speedV`, lines), `vector_poly_raster_generator`, `vector_cube_generator` (rotation and scale per axis), `vector_text_generator` (three text slots; adapted from Jerobeam Fenderson's "text 0.1" Max for Live device), `vector_noise_generator` (`jit.gen` noise into `mc.pack~`, points, threshold, smooth, animation, rotation), `vector_wobbulator_generator` (built at a 2024 Signal Culture residency, per its comment; brightness wobble in `p SignalCultureWobbuBrightness`), `vector_outline_generator`, `vector_sketcher` (draws from the mouse into a `jit.matrix`).

**Processors:** `vector_translation_scale` (`mcs.gen~ @title 2DTransform`: x, y, scale), `vector_stretcher`, `vector_displacement` (x, y, scale, angle, each with a modulation amount), `vector_twirl` (`amt`, `speed`: a rotation by an angle that grows), `vector_ripples`, `vector_scale_bias` (mono signal), `vector_degrader` (`mix`, `stepx`, `stepy`: quantize), `vector_cropper` (l, r, t, b), `vector_edge_fade`, `vector_crossfader` (`mc.combine~` / `mc.separate~`), `vector_brightness_merger` (`min` of two brightness signals in a `gen~`), `vector_fisheye`, `vector_flip&swap`, `vector_3d_displacement`. Parameters are smoothed by a `p bline` subpatcher (`r draw` into `pak f 6` into `bline`), the same frame-counted smoothing as `vs_bline`, here feeding audio-rate `gen~` params.

**Conventions seen.** A `p detectAudio` or `p detect_connection` subpatcher decides whether a signal cable is connected, with `sig~ 1.` into `selector~`, `average~ 1000`, `rampsmooth~ 1000` and `edge~` (inferred to be the signal equivalent of `vs_inState`). The module menu is a custom `vtr_menu.maxpat` ("the only officially supported way of adding modules", per the help).

---

---

## Control signals in Vsynth (added 2026-11-24)

Read from the installed package source (`~/Documents/Max 9/Packages/Vsynth/patchers/`), offline, by Claude, 2026-11-24. Nothing here was run in Max. The copies of `vs_*.maxpat` scattered through the `vsynth` project folders are per-project snapshots and not all complete (`vs_sync_time`, `vs_audio2video`, `vs_s&h` and others are absent from them): read the installed package.

**A control signal is a texture.** `vs_lfo`, `f_lfo`, `vs_envelope` and the WFG family all put their value on a texture outlet (1x1 for a scalar, full frame for a field), and any module with a texture inlet can take it. So the texture modules double as a control-signal toolkit, and a full-frame control signal is a field of independent control voices.

| Audio / modular tool | Vsynth module that already does it | Gap |
|---|---|---|
| Attenuverter, VCA | `vs_vca` (`in1 * (bias + am * in2)`) | none |
| Mixer, min, max, math | `vs_op1`, `vs_op2`, `vs_mixer_*` | none |
| Comparator | `vs_comparator` | no hysteresis, no hold |
| Response curve, wavefolder, invert | `vs_transfer_curves`, `vs_wavefolder`, `vs_inverter` | none |
| Delay line | `vs_frame_delay`: 60-texture set, delay / counter / random playback, reverse mode (readme v1.7), feedback, `xfade` | one tap only |
| Slew, lowpass | `vs_filter_temp`: one coefficient, symmetric | no separate rise and fall |
| Peak hold | `vs_feedback`: `mix(in, max(in, prev), amt)` | no timed decay or hold |
| Derivative | `vs_differentiator`: `absdiff(in1, in2)` | unsigned |
| Sample and hold | `vs_s&h` (frame hold on `bang`); `vs_s&h_spat` (coordinate hold) | no clock to drive it |
| One-shot A-R envelope | `vs_envelope` (to a 1x1 texture) | no sustain, no gate input |
| Audio level follower | `vs_envelope_follower` (`peakamp~` polled by `r draw`, `jit.slide` up and down) | needs DSP |
| Preset morph with easing | `vs_preset_ease` (the `ease` package, a function menu, `plot~`), `vsc_presets` | none |
| Convolution | `vs_convolve` | 3x3 only |
| Band split | `vs_3bandsplit`, `vs_band_splitter` | tonal (luma) only, not spatial frequency |

**Missing in the patchers read:** a clock or tempo source (`vs_sync_time` is a ratio selector over global time), trigger generators (probability, Euclidean, Poisson, divider), hysteresis and hold, asymmetric per-pixel slew, quantize, median, a spatial-frequency band split, and multi-tap frame reads.

**Triggers.** `vs_s&h` and `vs_envelope` list `bang` in their `routepass`, so a `bang` message is accepted; `trig_res` is a global reset (sent by `vs_scope` and `vs_audio2video`, received by `vs_newTime`). `vs_b2b` is the texture-to-bang idiom both modules use internally.

**DSP.** `vs_render` contains no `dac~`, `ezdac~`, `startwindow` or DSP message and runs on a `qmetro` (the scheduler), so a video-only patch runs with DSP off. The audio entry modules `vs_envelope_follower` and `vs_audio2video` each wire `loadbang` to a `[1]` message into `dac~`, which starts DSP when they load. `vs_wfg_av` has the same capture machinery; its DSP start was not checked.

**Time units.** Temporal controls are counted in frames at an assumed 60 fps: `vs_envelope` multiplies its times by 60, `vs_bline` interpolates over 6 frames, `vs_filter_temp` uses a per-frame coefficient. `r vs_ntime` is global normalized time, and `vs_sync_time`'s ratio table scales it. See `ideas/variable_framerate.md`.

*Populated: 2026-05-31 (analysis complete — all priority modules read)*
*Last updated: 2026-11-24 (control-signal section and rows for the modules the first pass left as "—")*
