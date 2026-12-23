# Script speed in Max's `v8`

_Created 2026-12-23 (Claude). Timings live from Matt's run that day (`.specify/max_probes/draw_result_1.txt`); causes inferred where marked._

- **The same work can turn 10 to 20 times slower and stay that way.** `f_meander`'s step went from about .5 ms to 5 to 8 ms at the same number of points, about 15 s after a restart left the line small, held for roughly 90 s, then recovered by itself. Rain at 2,000 drops ran at 14 ms for its whole 20 s (at 1,000 it took .3). `f_branch` spent its first 15 s at 3.3 ms, then fell to .35.
- **It is not the computer, the drawing or the controls.** A fixed sum timed beside it did not slow down, and the slowness carried on with the mesh switched off, one sampler kept, and Level or Stiffness still.
- **Likely cause (inferred):** Max runs the function uncompiled for a while. Node with its compilers off costs 17.3 ms (rain, 1,900 drops) and 6.1 ms (line, 1,300 points), close to Max's slow numbers; compiled it costs .9 and .3 (`.specify/max_probes/tier.js`). What sends Max there and what brings it back is not known.
- **No fix is tested in Max.** Three candidates are in one patch waiting for a run (`fix_probe`, `.specify/max_probes/`): keep one state object and refill it on restart; smaller functions (about 1.6 to 2 times slower when compiled, in Node); a fresh copy of the function when it turns slow. A fourth, WebAssembly, is only checked for being there: in Node it keeps its speed with the compilers off, but each script would have to be rewritten. **Until then, plan for the slow number:** it breaks a 3 to 4 ms limit.
- **Timing advice:** log 5 s windows, not one average; time at least five minutes with a restart in it; compare with a fixed sum. Node's normal speed says nothing about the slow state; `node --no-opt --no-maglev --no-sparkplug` does.
- `performance.now` does not exist in `v8` (Max 9.2.0); `Date.now` counts whole milliseconds, so only averages mean anything.
- **`require` works** for a file in an installed package's `javascript` folder, with or without `.js`, and for one beside the patch. The file was found without restarting Max (same process before and after, 2026-12-23).
- Reading script globals inside loops is slow too: copy them to locals (`ideas/beyond_pix.md`).
