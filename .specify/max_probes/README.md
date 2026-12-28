# Max probes (2026-12-23, Claude; `draw_probe` run live by Matt the same day)

One patch per kind of question, made by a script, so Matt runs each once. The patches land in `scratch/probes/` (local).

| File | What |
|---|---|
| `build_draw.py` | writes `draw_probe.maxpat` and `draw_probe.js`: the silent probes, about 8 minutes, results in `draw_result.txt` |
| `geo.js` | the meshes and their exact answers |
| `max_side.js` | the run order, timing and report |
| `rain_step.js`, `check_rain.py` | the rain step in JavaScript, and its check against the Python: same to 1e-13 over 600 steps |
| `sim_draw.js` | runs the patch's script in a stand-in Max; `node sim_draw.js clamp` (or `nodepth`, `8bit`, `half`, `flip`) breaks it on purpose |
| `draw_result_1.txt` | Matt's run: 11 of 11 checks pass, script speed unstable (`docs/max-reference/v8_script_speed.md`) |
| `tier.js` | the same work at each compiler level: `node tier.js`, then with `--no-opt --no-maglev --no-sparkplug` |
| `fix_side.js` | the slowdown patch (gate `G-v8-slow`): `build_draw.py --fix` writes `fix_probe.maxpat`; about 5 minutes, results in `fix_result.txt` |
| `line_split.js`, `rain_split.js`, `check_fix.js` | the two steps in small functions, and the check that they give identical numbers |
| `fix_result_1.txt` | Matt's run: small functions stay fast in the slow stretch, the others do not |

`fix_probe` runs each step four ways on the same input every frame: as it was, one state reused, small functions, and a fresh copy swapped in when it turns slow. It also times a small WebAssembly loop beside the same machine's fixed sum. Offline with the compilers off (`node --no-opt --no-maglev --no-sparkplug sim_draw.js fix`) all four turn slow and WebAssembly does not: .19 ms, against 1.7 for the same kind of loop as a script.

`draw_probe` answers `f_crack` T004, `f_meander` T001 and T002, `f_branch` T002 and T003, `f_rain` T005 and T006.

## Sound patches (made 2026-12-23; circle passes on Matt's second run the same day; the circuit's figure on the sixth)

`python3 .specify/max_probes/build_sound.py` writes both into `scratch/probes/`. Each runs about 2.5 minutes, waits for audio to be on, starts at a low volume and stops with "ALL DONE". Each writes `<name>_result.txt` and a recording, `<name>_rec.wav`, taken before the volume slider.

- `orbit_probe` (`f_orbit` T002, T003): the same circle through Vsynth's `vector_tex2audio` and through our crossfaded waves, on `f_ks` and `f_cgl`; readback gaps, missed and repeated strips, script time for ten wave versions, a frozen picture, and frames made slow on purpose. The slow frames are a busy script, not a busy graphics card.
- `attractor_probe` (`f_attractor` T007): Chua in `gen~`, the figure at 800 to 6,400 lines, audio load off, at 1 and at 16 circuits' work, samples caught per frame.
- Parts: `sound_side.js` (shared), `orbit_side.js`, `waves.js`, `attractor_side.js`, `veil.js`, the `codebox_*.gen` files, `chua_table.json` (`tables("chua")` from `ideas/chaos_audio_spike.py`).
- `node sim_sound.js orbit|attractor FOLDER [fault]` runs a patch's code in a stand-in Max and writes the same files; `check_sound.py FOLDER` judges a recording. Offline (Claude, 2026-12-23) all limits pass, and removing the crossfade raises the frame buzz from -94 and -85 dB to -52. The stand-in cannot check Max's own compiler, `buffer~`, wiring or timing.

First run (`orbit_result_1.txt`, `attractor_result_1.txt`): the circuit's sound and audio load are good; the crossfaded circle was silent and the figure blank, both faults in the probe scripts (`docs/max-reference/v8_script_speed.md`, the two message traps). Fixed the same day, and the stand-in now follows Max on both points. A patch whose input never arrives stops after about 5 s with a FAIL line.

Second run (`orbit_result_2.txt`, `attractor_result_2.txt`): the circle passes everywhere; the figure was blank again, because its codeboxes read `.x` from a stored sample. `build_sound.py` now refuses that, and the patch measures the figure at three stages (`codebox_eye.gen`). The load rows (circuit off, 16 circuits) are measured and were taken out, so it runs about two minutes. When a run goes wrong, read `~/Library/Application Support/Cycling '74/Max 9/Logs/Max.log`: it keeps the console.

Third run (`attractor_result_3.txt`): nothing was drawn into the capture. The patch now opens with four ways of drawing the figure (full alpha, faint alpha, adding off, one large triangle), logs which show, and uses the first that does.

Fourth run (`attractor_result_4.txt`): the large triangle showed, the figure did not, at full alpha either. The self-test is now a made-up circle (bright and wide, then normal) and the circuit (faint alpha, then full), and the script checks the sound's values and picks one of four ways to read them. Stand-in faults `catch1` to `catch3` break the first one, two or three ways.

Fifth run (`attractor_result_5.txt`): the sound's values are right all four ways, and a made-up circle is blank too. `bisect_probe` (`bisect_side.js`) is the next step: it turns its own renderer on, steps from the triangle to the figure in 17 cases, writes `bisect_result.txt` and closes itself.

The cause (`bisect_result_1.txt`, `_2.txt`, run by Claude): flat shading, fixed with `@smooth_shading 1` (`docs/max-reference/mesh_capture.md`).

Sixth run (`attractor_result_6.txt`): everything passes, the figure draws, overexposed. Both sound patches are finished with.

## Soap cost (made and run by Claude 2026-12-23)

`soap_frame.py` puts `f_soap`'s eight heavy stages in one frame and times it: a scratch copy of the codebox bench with a different codebox in each slot. It first checks that every stage's picture is there, and stops on a FAIL. Silent, about 5 minutes; the command is in its header. Results, the bench's own work included: `soap_frame_result_1.txt`, 4.15 ms at 1080p with stand-ins for all but the transforms (2026-12-23); `soap_frame_result_2.txt`, 4.45 ms with the module's own codeboxes, a noisier run (2026-12-24). Since the reads were cut (T015a) it times the old and new codeboxes in turn, about 6 minutes: `soap_frame_result_3.txt`, 4.59 to 3.20 ms at 1920 x 1080, 4.56 to 3.80 at 1080 x 1080 (2026-12-24).

Why not `benchclient.measure` per stage: it shares the bench's own frame time (about 1.8 ms) out over the copies, so adding up many small stages came to 5.71 ms. The sign was a pass that read cheaper at twice the size.

`build_draw.py` also writes `package/javascript/f_probe_lib.js`, a temporary file for the loading test. Do not commit it; `python3 .specify/max_probes/build_draw.py --clean` removes it. Max found it without a restart.

"fixed work" in the log is always the same sum. If it slows down together with a step, the machine slowed, not the script.

## Sources

- `.specify/stable/f_meander/spike/` (`grow.js`, `build_growing.py`, `lz_lines.js`, `offline_d2_d3/mask.js`), `.specify/cracks/spike/gl_cracks.js`, `ideas/light_branches_speed.js`, `ideas/rain_glass_spike.py`: ours. Took: code.
- `jit.gl.node` and `jit.gl.mesh` reference pages in Max: read for attribute names. Additive settings as in `src/f_caustic/scatter_scene.py`.
