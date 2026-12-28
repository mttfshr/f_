# Plan: f_lc_panel

Spec: `spec.md`. Created 2026-12-22 (Claude, offline). Nothing here has run in Max. **Inferred** marks what was worked out and not run.
"Checks" means `spike/plan_checks.py` and its output `spike/plan_checks.log` (NumPy, same day).

## Working assumptions

Matt has not answered D1 to D6. This plan takes Claude's proposals as they stand. If he answers differently:

| | Assumed | What changes otherwise |
|---|---|---|
| D1 | `f_lc_panel`, "LC Panel" | Names only. Settle before T008, the first file under `src/` |
| D2 | A new module | An inlet on `f_nematic` means a 128 x 128 grid and its flow solver; this plan is dropped and that module gets its own |
| D3 | Two orbiting lights when unpatched | The `pic` stage only |
| D4 | Gray | Color adds one control and a few lines in `enc`; the layer is unchanged |
| D5 | Default rest pull 0.02 | One default. See "Ghost": 0.02 is about 19 s on the panel |
| D6 | Panel and tensor outlets | Without the tensor, `enc` loses its second output. Almost no cost saved |

## Summary

A processor with its own default picture, built on the `f_gs` and `f_fn` layout. One float32 grid of about 230,400 texels holds the layer.
Each frame the picture becomes a pull on every texel, eight small steps move the layer, and one stage at render size draws the panel and the tensor.

## What the checks changed in the spec's numbers

1. **The two offline tests used different edge forces.** The version that passed the four limits (`LC2`) reaches full pull at an edge of 0.08;
   the one that measured ghost time (`lcstep`) reaches it at 0.04, twice as strong on soft edges. With the second, the planned layer **fails** the memory
   limit (0.06, limit 0.10). With the first it passes all four: filter 8.3%, alive 0.62, memory 0.14, follows 0.86. The plan ships the first.
2. **Ghost times were measured on an unclipped brightness.** On the panel, which clips at white, ghosts last longer. With the shipped force: 0.6 s at rest pull 0.3,
   19 s at 0.02, 38 s at 0.01. The spec first said 0.3 s to 24 s; corrected 2026-12-22.

## Archetype

`"archetype": "source"` with one optional picture inlet, as `f_fn` (`src/f_fn/definition.py`). FR-001 puts control on inlet 0 and the picture on inlet 1,
so the dual archetype, whose picture is on inlet 0, does not fit. Header `"signal_type": "T_ out"`.

## Stages

All textures are float32. "Grid" is 640 x 360 at 16:9.

| Stage | Inputs | Output | Size |
|---|---|---|---|
| `pic` | draw bang; picture | R brightness | grid |
| `gx` | `pic` | R blurred across; G blurred slope across | grid |
| `fld` | `gx` | B, A: the pull on the axis, rest pull included | grid |
| `pass` | `fld`; `hold` | R, G: last frame's axis, or the seed; B, A: the pull | grid |
| `s01` to `s08` | the stage before | R, G stepped; B, A carried along | grid |
| `hold` | `s08` | copy, read by `pass` next frame | grid |
| `enc` | draw bang; `s08`; picture | outlet 0 panel, outlet 1 raw tensor | render |

- **State:** R, G = degree of order times (cos 2a, sin 2a), where a is the axis angle. This is `f_nematic`'s q1, q2 in different channels (it uses R and B, for its DFT).
- **Why the pull rides in B and A:** each step then needs one texture and one cord. A second cord to every step would leave the order of arrival to chance.
  Alpha as data in a float32 state has a precedent: `f_pendulum_field` (`tests/contracts/bench_modules.py`). The bench checks it here (T011).
- **Order in a frame:** `r draw` goes to a `[t b b b]`, right to left: clock, then `pic` (which sets off the whole chain through hot inlets), then `enc`. `f_fn` does the same
  with `"render_trigger": "inlet"`. The feedback and the picture arrive on cold inlets, so the loop advances once per draw.
- **No held picture frame.** `f_fn` keeps one because it reacts to change. This layer reacts to the picture as it is now.

## Decisions

**P-1. Fixed-area grid, not render size.** Use `render_dim` "area" with 230,400 texels. At 1080p the same brush size needs elasticity 36 texels squared, so about
18 steps a frame at 60 fps to stay stable; `f_fn` measured a comparable step at up to 0.75 ms there (its T004), so up to 13 ms (inferred). The fixed grid also
makes the look independent of render size, because every length is a fixed number of texels. `enc` interpolates the axis values, not the picture, so brushes stay
smooth when enlarged.

**P-2. Sizes are shares of the frame's area, not its height.** This departs from FR-008. At 16:9 they are the same. On a 9:16 frame, shares of height would need
elasticity 12.6 and a wider blur, so more steps, and brushes would look large against the width. Spec amendment owed (T007).

**P-3. Scale and stability.** Elasticity K = 4 x Scale squared, in texels squared; Scale runs 0.5 to 2, default 1. K 4 here is K 1 on the 320 x 180 test grid.
Each step is `min(wanted, 1.7 / (8 K + 9))`. The 8 K is the five-point stencil's stiffest pattern, the 9 allows for a pull of up to 4 (inferred from the equation).
It keeps step x K at or below 0.2 over the dial, and at or below the 0.1 step known to work. Checks: K 1, 4 and 16 with Field 4 and a 100 ms frame all stayed finite and did not flip.
Earlier runs: stable at step 0.1 with K 2 and 0.05 with K 4; blew up at 0.2 with K 1 and at 0.1 with K 2.4.
When the cap bites, **the layer slows down; its look does not change**. That happens at Scale 2 below about 60 fps: half speed at 30.

**P-4. Eight fixed steps.** Four would do at Scale 1. Eight carries Scale 2 at 60 fps. A variable count adds patch logic, and what an idle stage costs is not known
(`docs/f-reference/f_pendulum_field.md` lists it as inferred). Fallback if cost fails: four steps, Scale top 1.4.

**P-5. Time is real time.** The tests ran 6 units a second (30 fps, two steps of 0.1). The module measures each frame with the `[timer]` boxes of `src/f_dynamics/definition.py`,
clamps it to 100 ms, and uses 6 x seconds / 8 per step. Two steps of 0.1 at 60 fps would halve every ghost time. Checks: half-fade times at 30 and 60 fps agree within 2%.

**P-6. Blur and edge.** `pic` averages 3 x 3 taps per texel, since a 1080p picture shrinks three times and a single tap aliases (`f_fn` T003 notes the same). `gx` and `fld` apply a Gaussian
of 3 texels, radius 9, which is the tests' 1.5 on the half-size grid. `gx` also takes the difference along x and `fld` along y, so two passes give both slopes.
Slope is in brightness per 1/180 of the height at 16:9, so texel slope times 2. Pull = Field x min(12.5 m, 1) along the slope when m is over Edge, else 0; the default Field of 2 is `LC2` exactly.
Checks: grain of 0.1 at 1080p put no texel over the default Edge of 0.01. Real video grain is often blotchier than this test noise.

**P-7. Clamped frame edges.** `boundmode="clamp"` on every neighbor and blur tap. The default wraps, which would turn the join between left and right into a false edge
and leak brushes across. Checks: memory is the same either way (0.156 and 0.160).

**P-8. Ghost.** One dial, 0 to 1, longer to the right: rest pull = 0.45 x (0.01 / 0.45) ^ Ghost. Default 0.82, a rest pull of 0.02.
The top pull is 0.45, not the tested 0.3, because 0.3 gives 0.6 s on the panel and story 3 asks for under half a second.

| Rest pull | 0.45 | 0.3 | 0.12 | 0.05 | 0.03 | 0.02 | 0.01 |
|---|---|---|---|---|---|---|---|
| Ghost dial | 0 | 0.11 | 0.35 | 0.58 | 0.71 | 0.82 | 1 |
| Half gone on the panel, seconds | 0.3 | 0.6 | 2.3 | 6.9 | 12.6 | 19 | 38 |

Measured with one scene (gravel, then flat). Other scenes will differ.

**P-9. Nothing patched.** `pic` draws the two orbiting lights of `.specify/stable/f_meander/spike/codebox_pic.gen` unless `vs_inState` says a picture is connected.
One orbit takes 30 s of real time, driven by the same clock. Checks: contrast never fell under 0.35 and half the frame stayed bright.
The connected flag lags about 180 ms (`vsynth-bpatcher` skill), so a patch or unpatch shows a brief black picture. That has no edges, so it does no harm (inferred).

**P-10. Reset and size changes.** `f_gs`'s reset boxes: `reseed` stays 1 for three draws, and `salt` counts up so each start differs. The seed is noise of 0.3 per component in
2 x 2 texel blocks, as in the checks, from the Hoskins hash `f_nematic` uses (MIT notice already in `package/licenses/`). `pass` also reseeds any texel that is not finite or exactly 0, 0,
which is what a resized or lost texture is expected to hold (inferred). The grid depends only on the frame's shape, so going from 1080p to 720p may keep the layer. The spec says it restarts; T018 looks.

**P-11. Panel and tensor.** Panel = (q2 cos 2p - q1 sin 2p) squared, clipped to 1. The layer overshoots to 1.5 to 1.8 where the pull is strong; clipping matches the tests and leaves flat white there.
The tensor copies `f_nematic`'s first outlet (`src/f_nematic/codebox_enc.gen`): scale the axis to length 1 at most, then R = (1 - c1) / 2, G = 0.5 - c2 / 4, B = (1 + c1) / 2, A = 1.
Strokes in tensor modules follow the molecules, which stand **across** the picture's edges. A consumer's strength belongs at 1.

**P-12. Bypass.** `"bypass_mode": "param"` on `enc`. Outlet 0 passes the picture, color and alpha, or black with alpha 1 when unpatched. Outlet 1 is the zero tensor (0, 0.5, 0, 1).
Black would decode as a false tensor (`docs/f-reference/f_tensor_type.md`, rule 5). The layer keeps running underneath.

## Controls

| Control | Codebox Param, stage | Range, default | Widget and rule |
|---|---|---|---|
| Ghost | `ghost_amt`, `fld` | 0 to 1, 0.82 | dial, primary |
| Field | `pull_amt`, `fld` | 0 to 4, 2 | dial, primary |
| Scale | `brush_len`, steps | 0.5 to 2, 1 | dial, primary |
| Polarizer | `pol_deg`, `enc` | 0 to 180, 0 | dial, circular; the look repeats every 90 |
| Edge | `edge_min`, `fld` | 0 to 0.1, 0.01 | number box, secondary |
| Reset | raw boxes | | button |

Dials first, number box and button on the second row, a glyph under each dial. Existing glyphs fit: `fade_tail`, `push_arrows`, `grain_size`, `hatch_angle` (`package/javascript/f_dial_glyphs.js`).

## Cost at 1080p (inferred)

A sum of upper bounds from the closest measured stages. Not a measurement of this module.

| Stages | ms, at most | From |
|---|---|---|
| 8 steps | 2.24 | `f_fn` step 0.28, same grid, same five reads (`.specify/stable/f_fn/tasks.md` T004) |
| `pass`, `hold` | 0.45 | `f_fn` pass 0.26; `f_rivalry` hold 0.19 |
| `pic`, `gx`, `fld` | 0.9 | guess, 0.3 each; 9 to 20 reads, no close precedent |
| `enc` | 0.77 | `f_nematic` encode to 1080p |
| **Sum** | **about 4.4** | target 5 (constitution, Constraint 7, heavy) |

Four steps would make it about 3.3.

## Max traps that apply

- `dim` reads 1 in a live pix: use `grid_w` and `grid_h` (`build/spec.md`, `render_dim`). `enc` needs `@adapt 0`.
- Param names that never take a value (`t`, `shape`, `mix`) or bind to a pix attribute (`scale` may be one, not checked). The table's names avoid them; T011 proves each one arrives.
- An outlet or inlet token in a codebox comment breaks the compile (`.claude/local/jit-gen-codebox.md`).
- "Too many captures" starts near 250 statements. Write the 19-tap blurs as loops with the weight computed inside.
- No component reads on stored vectors, no minus sign before a parenthesis, `switch` instead of `mix` to drop a bad value.
- `enc` interpolates by hand from four `nearest()` reads.
- Pix names start with `#0_`; bypass uses `bypass_gate`, never the native attribute.

## Files

```
src/f_lc_panel/definition.py, codebox_{pic,gx,fld,pass,step,enc}.gen
tests/modules/lc_panel/{lc_panel_mirror,test_lc_panel,bench_lc_panel,bench_lc_panel_module}.py
package/patchers/f_lc_panel.maxpat (built)   package/help/f_lc_panel.maxhelp   docs/f-reference/f_lc_panel.md
```

## Verification

| Story | How | When |
|---|---|---|
| 1 Picture turns the layer | mirror tests; bench against the mirror; Matt with a live picture | T006, T012, T018 |
| 2 Nothing patched | mirror of the lights; Matt loads it bare | T006, T017 |
| 3 Play it | ghost times and both ends of every control for 3,000 frames; Matt plays it | T005, T006, T013, T019 |
| 4 Layer downstream | tensor decode test; Matt with `f_tf_glyph` | T006, T020 |

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Look | clips from the planned layer, one from real video | Matt: worth building? |
| 1 Mirror | NumPy stages, tests | tests pass |
| 2 Codeboxes | six files, bench, cost | bench matches; sum at or under 5 ms |
| 3 Module | definition, patcher | contract bench; Matt's looks |
| 4 Close-out | docs, helpfile, registration | preflight |

## Risks

- **The look.** Matt has not judged it and no real video has gone through it. Busy footage may put edges everywhere and drown the ghosts. First in the task list for that reason.
- The three picture stages have no close cost precedent.
- The `[timer]` reading may jitter; the layer's speed would follow it. `f_dynamics` already uses it.
- Flat white patches where the pull is strong may look hard. Scaling the axis to length 1 in the panel would not remove them; a lower Field or a softer ramp might (inferred).

## Sources

- `spec.md`; `ideas/f_lc_panel.md`; `ideas/picture_materials_spike.py`, `ideas/picture_materials_followup.py`: mechanism, limits, constants. Our own.
- `src/f_gs/`, `src/f_fn/`, `src/f_nematic/`, `src/f_dynamics/definition.py`, read 2026-12-22: layout, reset, clock, tensor encoding. Our own.
- The hash: "Hash without Sine", David Hoskins, MIT, as credited in `src/f_nematic/codebox_seed.gen`.
- The stability bound and separable blur: model memory, tried in the checks, no source opened.
