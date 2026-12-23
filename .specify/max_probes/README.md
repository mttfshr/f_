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
Not made yet: the sound patches (`f_orbit` T002 and T003, `f_attractor` T007) and the `f_soap` cost bench (T007, T008).

`build_draw.py` also writes `package/javascript/f_probe_lib.js`, a temporary file for the loading test. Do not commit it; `python3 .specify/max_probes/build_draw.py --clean` removes it. Max found it without a restart.

"fixed work" in the log is always the same sum. If it slows down together with a step, the machine slowed, not the script.

## Sources

- `.specify/f_meander/spike/` (`grow.js`, `build_growing.py`, `lz_lines.js`, `offline_d2_d3/mask.js`), `.specify/cracks/spike/gl_cracks.js`, `ideas/light_branches_speed.js`, `ideas/rain_glass_spike.py`: ours. Took: code.
- `jit.gl.node` and `jit.gl.mesh` reference pages in Max: read for attribute names. Additive settings as in `src/f_caustic/scatter_scene.py`.
