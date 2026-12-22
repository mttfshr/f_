# f_meander spike

Copied from `scratch/lines/` (gitignored) on 2026-12-22. Results: `ideas/growing_line.md` and `ideas/beyond_pix.md`. Not module code.

| File | What |
|---|---|
| `grow.js` | the growing line: `make`, `step`, `crossings`; `node grow.js even` or `node grow.js even time` |
| `breathe.js` | grow-and-shrink against five pictures; `bars` and `cut` fail until the drift (spec D2) exists |
| `lz_lines.js`, `codebox_line.gen` | line drawing (`build`) and the zigzag self-check |
| `gl_max_side.js`, `codebox_growline.gen`, `codebox_pic.gen` | the Max side of the growing-line patch |
| `build_zigzag.py`, `build_growing.py` | write `zigzag.maxpat`, and `growing_line.maxpat` with `gl_growing.js`, next to themselves |
| `sim.js`, `sim_growing.js` | run the scripts against a stand-in Max (build first) |
| `time_growing.js` | times the step the way Max runs it: `node time_growing.js gl_growing.js`. Timing `grow.js` as a module reads about 12 times too fast if script globals creep back into the loops |
| `joints.py`, `joints2.py` | the offline joint tests |
| `sheet.py`, `clip_data.js`, `clip.py` | stills and clips |
| `*_result*.txt` | logs from Matt's runs in Max; `growing_result_1` is before the speed fix, `_2` after |
| `offline_d2_d3/` | drift and inside-mask tests, copied from `scratch/meander_tests/`; start at `RESULT.md`. `grow_d.js` is `grow.js` with the drift added |

Build in a copy under `scratch/`, so the patches and logs stay out of git.
