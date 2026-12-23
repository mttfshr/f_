# Script speed in Max's `v8`, and two message traps

_Created 2026-12-23 (Claude). Timings live from Matt's run that day (`.specify/max_probes/draw_result_1.txt`); causes inferred where marked._

- **The same work can turn 10 to 20 times slower and stay that way.** `f_meander`'s step went from about .5 ms to 5 to 8 ms at the same number of points, about 15 s after a restart left the line small, held for roughly 90 s, then recovered by itself. Rain at 2,000 drops ran at 14 ms for its whole 20 s (at 1,000 it took .3). `f_branch` spent its first 15 s at 3.3 ms, then fell to .35.
- **It is not the computer, the drawing or the controls.** A fixed sum timed beside it did not slow down, and the slowness carried on with the mesh switched off, one sampler kept, and Level or Stiffness still.
- **Likely cause (inferred):** Max runs the function uncompiled for a while. Node with its compilers off costs 17.3 ms (rain, 1,900 drops) and 6.1 ms (line, 1,300 points), close to Max's slow numbers; compiled it costs .9 and .3 (`.specify/max_probes/tier.js`). What sends Max there and what brings it back is not known.
- **Write per-frame scripts as many small functions, one point or drop per call** (`.specify/max_probes/line_split.js` and `rain_split.js` show how). In Matt's second run (`fix_result_1.txt`, 2026-12-23) the four ways ran side by side on the same input. In the 25 s after the first restart the original cost 4.3 ms per 1,000 points and small functions .65; elsewhere .37 and .5 to .6. Why it helps is inferred: small functions get compiled sooner.
- **The price is about 1.5 times the normal cost:** rain at 1,850 drops 1.5 ms instead of 1.0, the line at 1,100 points .65 instead of .45.
- **What did not help:** reusing one state object (just as slow, 4.2). **What made it worse:** swapping in a fresh copy of the function; new copies start slow, and after 15 swaps that version was the slowest.
- **How sure:** one slow stretch, on a line of 40 to 225 points. Rain never turned slow in that run, so small functions are not shown to help there. Log 5 s windows in each module's first long run.
- WebAssembly exists in `v8` and ran a small loop at .2 ms. Kept as a fallback; it means rewriting the script.
- **Timing advice:** log 5 s windows, not one average; time at least five minutes with a restart in it; compare with a fixed sum. Node's normal speed says nothing about the slow state; `node --no-opt --no-maglev --no-sparkplug` does.
- `performance.now` does not exist in `v8` (Max 9.2.0); `Date.now` counts whole milliseconds, so only averages mean anything.
- **`require` works** for a file in an installed package's `javascript` folder, with or without `.js`, and for one beside the patch. The file was found without restarting Max (same process before and after, 2026-12-23).
- **A message goes to the function of its name before `anything`.** A helper called `strip` caught the message `strip jit_matrix <name>` and got `"jit_matrix"` as its argument. Do not name a helper after a message the script receives. Seen in Matt's first sound run (2026-12-23): Max's log shows the helper failing on `undefined`, and renaming it fixed it.
- **A one-dimensional `JitterMatrix` gives `dim` as a plain number, not a list** (what `jit.catch~` sends), so `m.dim[0]` is `undefined` and the only sign is "Array size of 0" in the Max console. Use `typeof m.dim === "number" ? m.dim : m.dim[0]`. Seen the same day: the size was logged as `undefined`, and the fix brought in 100% of the sound.
- Reading script globals inside loops is slow too: copy them to locals (`ideas/beyond_pix.md`).
