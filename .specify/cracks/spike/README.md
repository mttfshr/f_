# Cracks spike

Copied from `scratch/cracks_max/` and `scratch/cracks/` (gitignored) on 2026-12-22. Results: `ideas/cracks_craquelure.md`. Not module code; no spec or module name yet.

| File | What |
|---|---|
| `gl_cracks.js` | the whole script: net, cracking, line drawing, Max side |
| `codebox_cracks.gen`, `codebox_pic.gen` | the line with varying width; the picture readback |
| `build_cracks.py` | writes `cracks.maxpat` next to itself |
| `sim.js`, `draw.py` | runs the script in Node (`node sim.js band`), then draws stills |
| `cracks_result_1.txt` | timings from Matt's run in Max |
| `core.py`, `main.py`, `long.py`, `offline_RESULT.md` | the first NumPy test |

Build in a copy under `scratch/`, so the patch and logs stay out of git.
