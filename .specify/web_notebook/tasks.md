# Open notebook for mattfisher.io: tasks

Gate: `P-web-shim` in `.specify/gates.md`. Decisions (Matt, 2026-11-29): Pyodide runs the NumPy mirrors in the browser; section added to the existing VitePress site (`/Users/matt/Github/mattfisher.io`, `docs/f/`); `ideas/` and `docs/f-reference/` are public by intent; `exportcode`/WebGL is not the path. Records say who observed what: all below are offline code plus a look in the built-in browser by Claude, 2026-11-29, not Matt live.

## Phase 1 (simple notebook)

- [x] T001 `build/export_notebook.py`: manifest (path, title, first-paragraph summary, status emoji and text) for all `ideas/*.md` and `docs/f-reference/*.md` (198 notes, 47 with an emoji status; 4 notes have no summary found), mirror bundle (cgl_mirror, gpu_sim, dft_mirror, paths), `cells.json` (cgl: c1, eps, rate). Output `build/notebook_out/` (gitignored). Only those two folders are read.
- [x] T002 Site copy at site build time: `scripts/sync-f-notebook.mjs` (`npm run f:sync`, run by `dev:server` and `build`). Copies the export, Pyodide core from npm `pyodide@314.0.8` into `docs/public/f-pyodide/` (self-hosted, about 15 MB, gitignored), and the numpy wheel from the jsdelivr Pyodide mirror.
- [x] T003 `/f/` index (filter by kind and text, status badge), note renderer (dynamic routes `docs/f/{ideas,reference}/[slug].md`, links between notes rewritten, others dropped to text), nav entry (AppMenu Sections, config nav).
- [x] T004 `<FCell id="cgl"/>`: Run click starts a module Worker (`docs/public/f-notebook/worker.js`), Pyodide and NumPy load, `cgl_frame` plus `look_encode` loop, canvas, sliders c1, eps, rate, Pause, Reseed. Labeled as the NumPy mirror, not the Max patch. Seen: load 1.4 s, 125 fps at 256 x 256, slider change did not error.
- [ ] T005 Matt's look and go to commit (both repos).
- [ ] T006 `vitepress build` check (not run: `npm run build` also runs `vault-to-db`, which this phase does not touch); hosting for `/f-pyodide/` wasm MIME types.
- [ ] T007 Not done: inferred-only items. The mirror drifts slightly from native NumPy (cause not checked), so the page claims no bit-exact agreement. Notes written for Max (relative links to src/, package/) lose those links on the site.

## Styling conventions (Matt, in chat, 2026-11-29; applied in `docs/.vitepress/theme/styles/components/f-notebook.css` in mattfisher.io, uncommitted)

Register: technical docs (compact, scannable, tables and code first). Body type: Inter as the site uses. Dark mode: soft gray on charcoal (tokens `--fnb-*`: bg #1f2125, body text #c4c8ce, strong #dcdfe3, muted #8f959d; links the only color in running text). Provenance: minimal (status emoji in the index and the note's own status line; no added chips; the cell keeps its "NumPy mirror, not the Max patch" label). Not yet decided: light mode, mobile, a styling pass for the cell chrome beyond tokens. Matt's feedback so far: wants it easier to read; the contrast was too high.

## Phase 2 (live-cell contract; plan `.specify/notebook/contract.md`)

- [x] T010 Item 1 built 2026-11-30 (Claude, offline code; seen in the built-in browser by Claude, not Matt live): `build/notebook/runtime/{cellrun,sources,viz}.py`, `build/notebook/cells/cgl.{py,json}`, `build/export_notebook.py` reads cell JSONs and computes bundles, generic `worker.js`, `FCell.vue` (choice params, log sliders, input select, buttons, info readout), generated page route `docs/f/cells/[id].md` in mattfisher.io. cgl ran through the generic worker at 126 to 130 fps (256 x 256), Reseed and a slider change raised no error. Differences from phase 1: output now rounds to uint8 (was truncated). Not run: `check_cell.py` (item 2), `vitepress build`, any test.
- [x] T011 `build/notebook/check_cell.py` (item 2) built 2026-11-30 (Claude, offline): schema, static scan, mirrors-untouched, determinism, run, not constant / saturated / frozen, extremes sweep, dead-slider warning, buttons, inputs, native timing at 128/192/256, contact sheet PNG, `--run-dir` overlay. Run on cgl (Claude, native): all pass, median 5.4 ms at 256. `tests/build/test_check_cell.py` 12/12 (`tests/logs/20261130-094307-offline.log`, Claude ran it, Matt's go). Known gaps: the contact sheet has no labels (rows: frames 1, 10, 30, 60; then up to four params at max; then at min); `--pyodide` is a stub; cgl's check does not cover the browser.
- [ ] T012 ks adapter and Pyodide-in-Node hookup (item 3), brief generator (item 4).
- Open: the index links `/f/cells/cgl.html`, but cgl is `proposed`, so a production build (which publishes only `seen`) would drop the page and leave a dead link. Matt marks cgl `seen`, or the index link is generated from `cells.json`.
