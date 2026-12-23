# Plan: f_epaper

Spec: `spec.md`. Created 2026-12-22 (Claude, offline). Nothing built, nothing run in Max.

**D1 to D5 in the spec are Claude's proposals. Matt has not answered them.** This plan uses them as working assumptions; the
table "If Matt answers differently" says what each would change. The decisions below are Claude's too. "Inferred" means worked
out, not run.

## Summary

One float32 pix holds the panel and draws it. A small script counts time and tells the pix, once per draw, how much push time has
passed and whether an update is due. Pushes use an exact formula, so the ghost does not depend on the frame rate.

## Chain, per draw

```
r draw -> [t b b]   right, first -> v8 f_epaper.js -> Params -> panel in0
                    left, second ------------- bang ---------> panel in0 (renders)
inlet 0 -> route -> controls          inlet 1 (picture) -> vs_inState -> panel in1 (cold); flag -> src_picture
panel out1 -> hold (pass) -> panel in2 (cold, last draw's state)
panel out0 -> outlet 0
```

## Decisions

**P-1. Archetype and stages.** Built like `f_fn` (`src/f_fn/definition.py`): archetype `source`, `render_trigger: "inlet"`, inlet 0
for control only, the picture on `mod_inlets[0]`, `bypass_mode: "param"`. It is a generator because story 3 asks for a picture with nothing patched.

| Stage | Inputs | Outputs | Texture |
|---|---|---|---|
| `panel` (`codebox_panel.gen`, primary) | in0 bang and Params; in1 picture; in2 last state | out0 panel gray, A = 1; out1 state | float32, `@adapt 0`, render size through `render_dim` |
| `hold` (`pass`) | in0 state | out0 | float32, `@adapt 1` |

One stage, as in `f_dynamics` (`src/f_dynamics/definition.py`, its ADR-5): the outlet always shows the state this draw computed.
A `pic` stage like `f_meander`'s is not needed, because the default lights are a few lines in the same codebox.

**P-2. State, four float32 values per texel.**

| Channel | Value | Range |
|---|---|---|
| R | pigment | 0 to 1 |
| G | target | 0 or 1 only |
| B | pushes left, may be a fraction | 0 to Drive |
| A | brightness it last answered | 0 to 1 |

**P-3. A push is an amount of time.** One push is 1/30 s, as in the offline test, so Drive keeps its scale and may be fractional.
The spike's step is `dx = 0.13 m (0.35 + 2.6 x (1 - x))` per push. The bracket equals `1 - 2.6 (x - 0.5)^2`, which has an exact solution:

```
b = sqrt(2.6);  u = b (x - 0.5);  T = sign * tanh(b * 0.13 * m * n);  x' = 0.5 + (u + T) / (1 + u T) / b
```

Here `n` is the pushes used in this draw and `m` the grain factor. Two short draws give the same as one long one. A full crossing
takes 10.65 pushes (calculated), so with no grain Drive at 11 or more leaves nothing of a black and white scene.
Rejected: the spike's stepping on a fixed 30 Hz tick. It would copy the old figures exactly but show 30 steps a second at 60 fps.

**P-4. The clock lives in a script, `package/javascript/f_epaper.js` (v8).** The clock is one number for the whole panel, so it does not
belong in the pix. Message boxes could do it, but five jobs share it (elapsed time, update phase, refresh count, refresh hold,
light position), and a script can be tested in Node, as `f_lfo` and `f_jam` are.
Each draw it measures elapsed time, clamps it to 250 ms (as `f_dynamics` and `f_lfo`), and sends every Param again, since a Param sent
before the first render is lost (`jit-gen-codebox`, `pix-object.md`):
`push_n` = seconds x 30, `update_due` 0 or 1, `refresh_on` 0 or 1, `light_x`, `light_y`.
In `f_dynamics` the timer and the pix hang on `r draw` separately, so its `dt_ms` can lag a draw. The `[t b b]` fixes the order here;
`f_jam` orders its script and physics the same way. That the Params land before the render in the same draw is inferred; T015 checks it.

**P-5. Updates.** `phase += seconds x Rate`; at 1 or more an update is due and the whole part is dropped.
- None due: only pushes happen.
- Several due in one draw: one update, since there is only one new picture. The fraction is kept, so the average rate holds.
- Rate faster than the frame rate: one update per draw. Rate 0: no updates; pushes under way finish and the panel then stays as it is.

**P-6. Order inside a draw: push first, then answer.** Time that has passed belongs to the old target. New pushes start on the next draw.
A texel still being pushed does not answer (FR-004). So past Drive = 30 / Rate (6 at Rate 5) it answers every second update, past
12 every third. The change in rhythm is a step, and the helpfile should say so.
At exactly 6 or 12, uneven frames could tip it either way. So on an update draw, a texel with no more than two draws' worth of push
left finishes at once and may answer. It still gets exactly its Drive. Tested with uneven frames at Drive 6: 4.9 answers a second with this rule, 4.0 without.

**P-7. Sensitivity points up.** The spec contradicts itself: FR-004 makes a high number ignore more, story 4 says a *low* Sensitivity ignores.
This plan follows story 4: `ignore = 0.48 (1 - Sensitivity)^2`. The default 0.5 gives the tested 0.12.

**P-8. Read the picture as the mean of 3 x 3 render texels.** This breaks the spec's "no neighbor reads" for the picture only; the state
still reads one texel. The noise test below is why. Brightness is Rec.709. The texel step needs the render size, so `render_dim`
also sends `out_w` and `out_h` (`dim` reads 1 in a live pix: `build/spec.md`, `render_dim`). The tap spacing `tap_px` is a route-only
control (`"ui": False`, default 1), as `taps` is in `f_vf_fluid`, in case video grain is coarser than a texel.

**P-9. Refresh, seeding and bad values are one path.** On `refresh_on`, or where any state value is not finite
(`abs(x) < 1e30` through `switch`, never `mix`): pigment = target = the picture against Threshold, pushes left 0, last = the brightness now.
A bad picture texel reads 0. The script holds `refresh_on` for three draws after:
- load plus 200 ms (`vs_inState`'s flag lags about 180 ms),
- the `refresh` message or button,
- Auto Refresh reaching N updates (it counts updates that happened, not clock ticks),
- a render size that really changed. The script compares sizes, because Vsynth sends `dim` again whenever a module asks.

Refresh starts the update phase and the count again. Patching or unpatching a picture does **not** refresh: it is a cut and should leave a ghost.

**P-10. Grain.** `m = 1 - g/2 + g h`, with `h` the arithmetic hash used in `src/f_ks/codebox_seed.gen` (MIT, its header line comes along). No `noise()`, no `sin()`.
Cells are 1/540 of the frame height, so grain looks the same at every render size. Default 0.

**P-11. Nothing patched.** `src_picture` from `vs_inState` picks the picture or the two orbiting lights, drawn in 720ths of the frame height.
**D3 taken literally fails story 3.** `f_meander`'s lights have soft edges (100/720) and a 30 s lap; offline they leave only 3% of the
panel gray and almost no rings. An edge of 30/720 with a 15 s lap is assumed instead: 26% offline, and 25% with the 3 x 3 mean of P-8.

**P-12. Bypass.** `bypass_gate` selects, never mixes. Outlet 0 is the picture as it came, color and alpha; black with nothing patched.
The state is written back unchanged, except on refresh. The script also gets the flag and stops its update count. When bypass ends, the old
panel is still there and changes from then on.

**P-13. Panel.** Dials: Drive (0 to 16, default 5), Rate (0 to 15, default 5), Threshold (0 to 1, default 0.45), Sensitivity (0 to 1, default 0.5).
Number boxes: Grain (0 to 1, default 0), Auto Refresh (0 to 200, default 0). A Refresh button. No menus.

**P-14. Names.** Codebox Params: `drive_amt`, `threshold`, `sens_amt`, `grain_amt`, `tap_px`, and those above. None is an operator or a pix
attribute as far as we know; `floor`, `step`, `mix`, `t` and `norm` are avoided. No comment may contain an outlet token such as "outN"
(`.claude/local/jit-gen-codebox.md`). About 60 statements expected, against a limit of about 250.

## Checked offline (Claude, 2026-12-22, NumPy, 320 x 180)

`spike/time_and_noise.py`. No real video.

**Ghost.** Contrast left 2 s after a cut to black:

| Drive | 1 | 2 | 3 | 5 | 8 | 10 | 12 |
|---|---|---|---|---|---|---|---|
| Spike, grain 0.5 (the spec's figures) | 0.334 | 0.354 | 0.341 | 0.286 | 0.142 | 0.067 | 0.021 |
| Spike, grain 0 | 0.337 | 0.355 | 0.339 | 0.290 | 0.113 | 0.020 | 0.000 |
| Timed, grain 0.5 | 0.299 | 0.330 | 0.321 | 0.258 | 0.121 | 0.057 | 0.017 |
| Timed, grain 0 | 0.301 | 0.330 | 0.319 | 0.257 | 0.091 | 0.016 | 0.000 |

- The timed version agrees within 0.002 at 24, 30, 60, 120 and uneven frame rates.
- It leaves up to 0.035 less contrast than the spike. The spike's big steps do not undo themselves going back, and that kept a little more (inferred).
- **The spec's figures were made with grain 0.5, but the default is grain 0.** Success criterion 1 should use the two "Timed" rows.

**Noise.** Added per texel, still picture, ignore 0.12, Drive 5:

| Noise (standard deviation) | Texels answering per update, raw | with 3 x 3 mean | Ghost 10 s after a cut to dark gray, raw | with mean |
|---|---|---|---|---|
| 0 | 0% | 0% | 0.259 | 0.255 |
| 0.02 | 0.06% | 0.02% | 0.257 | 0.254 |
| 0.04 | 3.6% | 0.04% | 0.217 | 0.254 |
| 0.06 | 15% | 0.07% | 0.063 | 0.253 |
| 0.10 | 38% | 1.3% | 0.036 | 0.243 |

Raw noise does more than speckle: every false answer pushes the texel toward the right tone, so **it erases the ghost**. The mean fixes
that for noise that differs from texel to texel. Enlarged or compressed video has coarser noise; tested next.

**Coarse and compressed noise** (2026-12-22, Claude, offline, 1080p, `spike/video_noise.py`; limits written first). Ghost kept 10 s after a cut to dark gray, against a clean cut / texels answering per update. Limits: at least 80%, under 0.5%.

| Noise | 3 x 3 mean (P-8) | nine taps 4 px apart | nine taps 6 px apart | 4 px apart, and wait for two updates |
|---|---|---|---|---|
| 0.06, per texel | 100% / 0.06% | 100% / 0.06% | 100% / 0.06% | 100% / 0.04% |
| 0.06, blurred 2 px | **36% / 12.6%** | 98% / **0.71%** | 100% / 0.11% | 100% / 0.08% |
| 0.06, blurred 4 px | **27% / 14.9%** | **68% / 6.5%** | 91% / **2.4%** | 97% / **0.52%** |
| 0.10, blurred 2 px | **10% / 36%** | **53% / 9.2%** | 88% / **2.9%** | 94% / **0.80%** |
| 0.06 at 640 x 360, H.264, enlarged | 87% / **3.2%** | 100% / 0.04% | 100% / 0.04% | 100% / 0.03% |
| 0.12 at 640 x 360, H.264, enlarged | **7% / 28%** | 98% / **0.73%** | 98% / **0.80%** | 100% / 0.08% |
| 0.10 at 1080p, H.264 at 4 Mbit/s | 99% / 0.21% | 99% / 0.07% | 99% / 0.05% | 100% / 0.06% |

Bold misses a limit. **The 3 x 3 mean is not enough for coarse noise.** Nine taps 6 px apart cost the same reads and keep at least 88% of the ghost in every case, though three of the seven still answer too often. Waiting for two updates holds ghosts best but fails the third limit: gray marks from real motion on the clean birds drop from 4.4% to 2.4%. Spread taps lose fine detail and leave a faint woven texture (stills). **Proposed:** P-8's `tap_px` becomes a visible control, default 6; not adopted until Matt has looked.
The mean also changes the look: in the stills, moving hard edges leave thicker, brighter rings. For Matt to judge (T004).

**Rings need fairly sharp edges.** With soft edges a texel passes Threshold in several small answers and lands clean.

## Cost (inferred)

About 0.5 to 1 ms at 1080p for `panel`, and less for `hold`, so under the 2 ms target.
- `f_dynamics`, a heavier codebox with one stage at the same size and type: at most about 2 to 2.6 ms, not resolved, because that is the bench's own floor (`tasks.md` T073 there).
- `f_engrave` at 1080p: 0.75 and 1.17 ms per pass, upper bounds (`docs/f-reference/f_engrave.md`).
- A 35-wave shader: under 0.21 ms at 1080p (`jit-gen-codebox`, `numerics-and-limits.md`).

A plain measurement may again only say "at most about 2". T013 therefore repeats the work inside the pass and takes the slope.
Memory: three render-size float32 textures, about 100 MB at 1080p (calculated).

## Constitution check

- Codebox before patcher, numbers before eyes: mirror, codebox bench, then the module. All three tiers apply.
- Codebox-first: every per-pixel step is in the pix; the script only keeps time, so no new exception is needed (judged).
- Cost (Constraint 7): 2 ms, measured in T013.

## Verification

| Story | How | When |
|---|---|---|
| 1 ghosts | mirror against the "Timed" rows at five frame rates; Matt with a live picture | T006, T016 |
| 2 refresh | mirror and bench: contrast 0 on black; script test for the counting; Matt | T006, T007, T012, T017 |
| 3 nothing patched | mirror: at least 15% of the panel left gray; Matt loads it | T006, T016 |
| 4 play it | both ends of every control, output 0 to 1; Matt | T006, T012, T017 |

## Files

```
src/f_epaper/definition.py, codebox_panel.gen
package/javascript/f_epaper.js
tests/modules/epaper/: epaper_mirror.py, test_epaper.py, test_epaper_clock.py, bench_epaper.py, bench_epaper_cost.py
package/patchers/f_epaper.maxpat (built)   package/help/f_epaper.maxhelp   docs/f-reference/f_epaper.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Look first | mirror on a real clip at 1080p | Matt: worth building? |
| 1 Offline core | mirror tests, clock script | tests pass |
| 2 Codebox | `panel` | bench matches the mirror; cost |
| 3 Module | definition, panel layout | Matt: loads, ghosts, plays |
| 4 Close-out | docs, helpfile, menu, README | preflight report |

## If Matt answers differently

| | Assumed | Otherwise |
|---|---|---|
| D1 name | `f_epaper`, E-Paper | Every file name and the script. Cheap before T008, a rename after |
| D2 grain | default 0 | One default. On by default, criterion 1 uses the grain row |
| D3 lights | two lights, sharper and faster than `f_meander`'s | Another picture is a few lines in the codebox and script |
| D4 refresh | straight to the picture | A flash adds a short black, white, picture sequence in the script and one Param; the state layout stays |
| D5 Threshold only | no dithering | An ordered pattern added to Threshold in the codebox. Scenes would turn to dots, a different look, so repeat T004 |

## Risks

- **It reads as a retro display filter, or as speckle, on real video.** The largest unknown; no real clip has been tried. T004 asks before any Max work.
- Video noise coarser than a texel still erases ghosts. Then raise `tap_px`, or smooth the picture before it arrives.
- Params may land a draw late (P-4). The total push is still right, but the first update after a refresh may slip.

## Sources

- `spec.md` and its Sources; `ideas/e_paper.md`; class EPaper in `ideas/picture_materials_spike.py` and EP in `ideas/picture_materials_followup.py`, read 2026-12-22. Took: the push curve, constants, clip.
- `src/f_dynamics/`, `src/f_fn/definition.py`, `src/f_jam/definition.py`, `src/f_ks/codebox_seed.gen`, `scratch/lines/codebox_pic.gen`, read 2026-12-22. Took: structure, the draw order, the hash, the lights.
- Hash without Sine (David Hoskins), through `src/f_ks/codebox_seed.gen`. License: MIT, `package/licenses/hash-without-sine-MIT.txt`. Took: code.
- Exact solution of the push curve: our own calculation, checked only against the spike's figures above.
