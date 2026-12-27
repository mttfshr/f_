# Live-cell contract for the f_ notebook: PLAN

Written 2026-11-30 (Claude, offline). **Status: plan only, nothing implemented, nothing run, nothing committed.** Gate touched: `P-web-shim` (its tripwire, "the notebook's first phase is built", has fired; the row wants a rewrite when this lands). Phase 1 record: `.specify/web_notebook/tasks.md`.

**What was read.** Read in full: `CLAUDE.md`, `HANDOFF.md` START HERE, `.specify/plan.md`, `build/export_notebook.py`, `docs/public/f-notebook/worker.js`, `FCell.vue`, `docs/f/cells/cgl.md` (the site files are in `~/Github/mattfisher.io`). `.specify/gates.md`: the `P-web-shim` row and the file size only (62 lines); the other rows were not read. Mirrors: every `tests/modules/*/*_mirror.py` was listed with an AST dump of its top-level function signatures and first docstring line (50 mirror files in 48 of the 54 directories); beyond that I read the head or key functions of `cgl`, `ks` (`Params`, `ks_frame`), `particles`, `fluid`/`vf_ch`/`wave_field`/`wc_steadyweb` (`Params`), `nematic` (class head), `chladni` (signature), `cmap` (`run_temporal`). **All other mirror bodies were not read**, so state shapes and costs below are inferred from signatures and labeled so. Nothing was timed: the only measured numbers are the 2026-11-29 cgl spike figures (gates row `P-web-shim`, not re-run).

## 1. Decisions in one screen

1. **One adapter file per cell, `build/notebook/cells/<id>.py`, importing the mirror unmodified.** Mirrors are the tested math and stay untouched; the adapter is the only new code, and a worker may never edit a mirror (a mirror bug goes in its notes line, Matt decides).
2. **One small JSON per cell, `build/notebook/cells/<id>.json`**; `export_notebook.py` merges them into `cells.json` (replacing the hand-written `CELLS` dict). Parallel workers then never touch a shared file.
3. **One runtime, run by both the worker and `check_cell.py`**: `build/notebook/runtime/cellrun.py` (+ `sources.py`, `viz.py`). The worker becomes a thin Pyodide loader around `cellrun.Runner`; the check script drives the same `Runner` natively. What the script verifies is therefore the code the browser runs, not a copy of it.
4. **Bundle is derived, not written by hand**: the export computes the import closure of the adapter plus runtime by AST over `tests/modules/*/` and `tests/lib/`, copies those files flat, and records the list as `bundle` in the generated `cells.json`. A worker cannot forget a file.
5. **Pages are generated from JSON text fields** by a dynamic route (`docs/f/cells/[id].md` + `.paths.js`, the same pattern as `ideas/[slug].md`), not hand-written per cell. Text, layout and the "NumPy mirror, not the Max patch" label stay uniform and script-checkable. (Question 2.)
6. **Status ladder, shown on the page**: `proposed` (worker wrote it) → `checked` (`check_cell.py` green, Claude) → `seen` (Matt looked, live or on a contact sheet) → `parked` (reason in the JSON). Only `seen` publishes. Review attention is the bottleneck, so the check script also writes a contact sheet (section 5) and Matt reviews one image per wave, not 45 live cells. (Question 3.)

## 2. Adapter shape

```python
# build/notebook/cells/<id>.py  -- imports the mirror(s) unmodified; no file, network or os access
import numpy as np
import ks_mirror as m                      # flat bundle: plain module names, never package paths

def init(ctx):            # -> state (any Python object; None for stateless cells)
def step(state, ctx):     # -> state   (optional; omit for stateless cells)
def render(state, ctx):   # -> np.uint8 array (ctx.n, ctx.n, 3), C-contiguous
def info(state, ctx):     # -> str, optional one-line readout (a count, an energy)
```

`ctx` is one object the runtime owns (fixed names, so a worker cannot drift on signatures):

| field | meaning |
|---|---|
| `ctx.n` | square render size in texels (the cell's `size`) |
| `ctx.params` | dict of floats / strings, already clamped to the JSON's min/max (choices validated) |
| `ctx.fixed` | the JSON's `fixed` dict (constants the user does not see) |
| `ctx.seed` | int; `init` must be deterministic in it |
| `ctx.t` | frame counter since reset (0, 1, 2, ...); time in seconds is `ctx.t / 60` |
| `ctx.src` | float32 `(n, n, 4)` texture `[y, x]` from the selected input source, for this frame (None if the cell has no `inputs`). A second `ctx.src2` exists only when the JSON asks for two inputs |
| `ctx.event` | None, or a button id from the JSON (`"strike"`) for this one frame |
| `ctx.viz` | the `viz.py` helpers (below) |

Frame contract: the runtime calls `step` (if defined) then `render` once per displayed frame and times the pair; `reset` calls `init` with a new seed and sets `t = 0`. Parameter changes are just new values in `ctx.params` on the next call (no callback). Stateless processors do their work in `render`. Time-stepping cells that advance several mirror steps per displayed frame do so inside `step`.

**Rules a script can enforce** (AST scan in `check_cell.py`): imports only `numpy`, the Python standard library's `math`/`dataclasses`/`functools`, files in the cell's own closure, `viz`, `sources`; no `open`, `os`, `sys`, `subprocess`, `urllib`, `socket`, `eval`, `exec`, `print` in `step`/`render`; no module-level work heavier than a constant table; no mutation of mirror module globals.

**`viz.py` (shared, written once, so 45 workers do not invent 45 vector and tensor displays):** `tex_to_rgb(t)` (clip RGB to uint8), `scalar_to_rgb(a, lo, hi)` (one fixed gray-to-hue ramp), `vec_to_rgb(t)` (an `f_vecfield_type.md` texture: hue is direction, value is magnitude), `tensor_to_rgb(t)` (an `f_tensor_type.md` outlet-0 texture: hue is dominant axis, value is coherence), `signed_to_rgb(a)`. Each takes a float32 `(h, w, 4)` texture or a 2-D array and returns uint8 `(h, w, 3)`.

**`sources.py` (built-in synthetic inputs, section 3)** returns `(n, n, 4)` float32 textures in f_ conventions and is the only place that knows how to make them.

**Why one `ctx` and not `init(params, seed)` / `step(state, params, t)` positional signatures:** every added input (a field, a second image, an event) would otherwise change three signatures across 45 files. A single object keeps the worker brief to four function names.

**Mirror imports.** `gpu_sim`, `dft_mirror`, `paths` come from `tests/lib/`; a few mirrors import a sibling mirror (`vf_ch_mirror` imports `fluid_mirror`; `singularities_count_mirror` imports `singularities_mirror`), which the closure walk handles. Name collisions in the flat bundle: none seen among the file names listed; the export fails loudly if two files of one name appear.

## 3. cells.json schema (one JSON file per cell, merged by the export)

```json
{
  "id": "ks",                         // = file stem = URL slug = <FCell id>
  "title": "f_ks: Kuramoto-Sivashinsky",
  "module": "f_ks",                   // the Max module the mirror stands for
  "class": "S",                       // S sim | F feedback processor | P stateless processor | G stateless generator
  "adapter": "ks.py",
  "size": 256,                        // square; 128, 192 or 256 (non-square: later)
  "fps": 60,                          // optional: the most frames a second, for a cell whose step is a fixed time (without it frames run back to back)
  "params": {                         // at most 8 (the panel's primary controls; pick the most expressive, say why in notes)
    "rate": {"label": "rate", "default": 0.5, "min": 0.0, "max": 1.0, "step": 0.01, "scale": "linear"},
    "view": {"label": "view", "type": "choice", "options": ["luma", "vec", "mag"], "default": "luma"}
  },
  "fixed": {"L": 50.0},
  "inputs": null,                     // or: {"sources": ["bars", "moving"], "default": "moving", "kind": "image"}
  "buttons": [{"id": "strike", "label": "Strike"}],   // optional, delivered once as ctx.event
  "reseed": true,                     // shows a Reseed button (sims with a seed)
  "note": "f_cgl",                    // ideas/ slug, optional (some modules have none)
  "reference": "f_ks",                // docs/f-reference/ slug, optional; at least one of note/reference required
  "blurb": "One or two plain sentences: what the module does.",
  "controls": ["`rate`: ...", "Reseed: ..."],          // one bullet per param, button or source
  "status": "proposed",               // proposed | checked | seen | parked
  "parked_reason": null,
  "slow_ok": false                    // true only with Matt's go for a cell above the budget
}
```

Generated by the export, never written by a worker: `bundle` (flat list of files to mount), `bundle_bytes`, `ms_native` (last check result, labeled native), `checked_at`. The existing `kind` field is dropped (it was unused; `class` replaces it). Numbers: `default` within `[min, max]`, `step > 0`; `scale: "log"` allowed for ranges spanning more than two decades.

**Input sources** (`inputs.kind` says which texture type the mirror consumes; the sources are synthetic so the page has no image licensing question):

| kind | sources offered (first is the usual default) |
|---|---|
| `image` (RGBA, sRGB-ish 0..1) | `bars` (color bars, gray ramp, checker; static, good for processors), `rings` (concentric rings and radial ramp; shows warps), `noise` (smooth value noise, color), `moving` (a bright disc and a bar crossing a dark field, deterministic in `ctx.t`; the default for any feedback or temporal cell), `gradient`, then the drawn scenes of `runtime/scenes.py` (`sunset`, `fruit`, `city` ...), which `export_notebook.py` adds to every image and tensor cell's menu |
| `vecfield` (`f_vecfield_type.md`) | `swirl` (one vortex), `shear`, `uniform`, `curlnoise` (smooth divergence-free noise), `moving` (swirl whose center orbits) |
| `tensor` (`f_tensor_type.md` outlet 0 and 1) | derived from an image source by the `tf_tensormap` mirror (`rings`, `noise`); `sources.py` imports it, so it joins the closure of any cell that asks for `tensor` |
| `scalar` (R channel) | `blobs`, `ramp`, `noise` (for `f_particles` Descend, `f_vf_potential`) |

User image upload (local only, never leaves the browser) is a cheap later addition to the `image` kind (Question 5).

## 4. Inventory of all 54 directories in `tests/modules`

Classes: **S** time-stepping simulation or generator with state; **F** feedback processor (needs an input and keeps the previous output); **P** stateless per-frame processor (needs an input); **G** stateless generator (params only; `ctx.t` animates a parameter); **X** no cell. "Read" = signature plus first docstring line only unless noted. **Cost column: nothing measured except cgl; "risk" is inferred from loop structure or tap counts in the signature, not from a run.** Default size 256, 128 where marked.

**Finding that changes the brief:** there is no audio or signal mirror. `dynamics`, `crossover`, `stereo`, `wavetable` are image modules (`dynamics` follows pixel luma, `crossover` splits an image into frequency bands, `stereo` is a stereographic projection, `wavetable` is a visual oscillator). The only signal modules, `f_lfo` and `f_util_vary`, have JS engine checks (`lfo_engine_check.js`, `vary_engine_check.js`) and no Python mirror. So class (c) of the brief is empty; those two are X and need a different cell type (JS, not Pyodide) only if Matt wants them.

| id | cls | entry functions (as read) | state / inputs | size | blockers, risks, notes |
|---|---|---|---|---|---|
| `cgl` | S | `pass_stage`, `cgl_frame(state, p)`, `look_encode` | state `(n,n,4)`; none | 256 | DONE phase 1, 125 fps at 256 (spike, not re-run). Migrate first. `c1` near 0 divides (clamp at 1e-3, as the worker does now) |
| `ks` | S | `seed_state(h,w,seed)`, `ks_frame(state, p) -> (state, display)`, `encode(u, sharp)` | state `(n,n,4)` R = u; none | 256 | `Params.fast_fft=True` is required (the default pass-DFT chain is the GPU-order one and is "long runs only" otherwise; docstring says the np path is tested equal at N=32). Second proof |
| `fluid` | S | `zero_state(n)`, `step(state, force, p, fft='np')`, `enc(force, velocity, gain, bypass, src_vecfield, size)` | state per `zero_state`; optional `vecfield` force | 256 | Needs a force or it stays at rest: default `moving` vecfield source. `fft='np'` mandatory |
| `nematic` | S | `Nematic` class, `seed_noise`, `step_chain(state, dt, zeta, lam, gam, L)`, `encode_outlets(q)` (raw, packed, schlieren) | q `(2,h,w)` vs texture `(q1,0,q2,0)`: conversion needed; none | 256 | Read `run_C` and `step_chain` before choosing; show schlieren (`dt_frame` gives the capped step) |
| `vf_ch` | S | `seed(n, p)`, `step(state, A, B, src, p, fft='np')`, `outputs(state, A, B, p, size)` | phi state; A, B vecfield, src image (all optional per `src_a/b/phi` flags) | 256 | Imports `fluid_mirror`. Default A, B neutral; `moving` image into `src` to show deposit |
| `vf_lbm` | S | `equilibrium`, `pack`, `lbm_step(planes, mask, omega, U0, gain)`, `encode` | 3 RGBA planes; mask | 128 | No init function seen: adapter builds it from `equilibrium` + `pack`; mask = a disc obstacle. Blow-up risk at high `U0` (inferred) |
| `wave_field` | S | `new_state`, `struck_state`, `wave_frame(state, p, force_tex, strike, lfo_tex) -> (state, luma, vec)` | state; optional force; `strike` | 256 | Button `strike`. Natural first cell with a button |
| `particles` | S | `step(state, field, seed, *, fw, fh, nstate, push_mode, speed_pct, ...)` | state `(n,n,4)` R,G = position, B,A = velocity; `vecfield` or `scalar` field | 128 (nstate = 128² = 16k points) | **The mirror has no render**: the composite is a GPU stage, so the adapter must splat points itself (`np.add.at`). That splat is not tested math; label it on the page |
| `cores` | S | `chain(tex, size_pct, soft, charge)`, `detect`, + `singularities_count_mirror.count` | needs a complex field texture (R, G = re, im) | 256 | Cell runs the `cgl` mirror inside the adapter as its source (closure adds cgl). `singularities_count` becomes the `info()` readout (marks plus/minus). No separate `singularities_count` cell |
| `vf_erode` | S | `new_state`, `load(st, img)`, `feed`, `step(st, terrain, field, **kw)`, `run`, `enc(st, picture)` | dict-like state; picture + optional terrain/field | 128 | `load` on reset from the `image` source; several steps per frame. Cost unknown |
| `wc` | S | `wc_parity_mirror`: `seed_state`, `module_frame(state, frameno, rate, ...)`, `encode_mode`; `wc_steadyweb_mirror`: `fc_frame(state, P)`, `encode` | state `(n,n,4)` | 128 | **Two mirrors, one module name.** Which one is "the module" is a decision (Question 6). `blur_pass` radius kernels: cost risk. Worker reads `docs/f-reference/f_wc.md` first |
| `cmap` | F | `frame(prev, src, n, w, decay, inject, bounds, sampler)`, `offset(f, ...)`, `run_temporal` | prev `(n,n,4)`; `image` (`moving`) | 256 | `w` path from `offset(f, rate, angle, radius, sweep)` driven by `ctx.t`. Mirror default dtype float64: pass float32 |
| `dynamics` | F | `frame(src, side, state, dt_ms, mode, detector, ...)` | state `(H,W,4)`; src `moving`, side = second source | 256 | Needs `ctx.src2` (side input). Modes as a `choice`. Temporal, so only meaningful with `moving` |
| `tf_smooth` | F | `smooth_step(prev_state, new_in, release)`, `run_sequence` | prev tensor; `tensor` from `moving` | 256 | Output is a tensor: `tensor_to_rgb` |
| `vf_advect` | F | `advect_stage(src, vec, prev, ...) -> (out1,out2,out3)`, `run_frames` | prev; `image` + `vecfield` (two inputs) | 256 | Feedback is in the adapter (`prev` = last out1) |
| `vf_lk` | F | `stage_c(in1, in2, gain, mask_lo, mask_hi)` | keeps the previous frame as in1; `moving` | 256 | Output is a vecfield (optical flow): `vec_to_rgb` |
| `vf_potential` | F | `potential_stage(vf, color, prev, ...)`, `feedback_frame` | prev; `vecfield` + color image | 256 | Two inputs |
| `chladni` | G | `chladni(h, w, note, amp, dishradius, ..., mode, view_mode, gain) -> (luma, vec, mag)` | none | 256 | No time; `note` is a slider. No state |
| `quasi` | G | `render(h, w, *, bands, gain, fade, **params) -> (texture, vecfield, scalar)` | none | 256 | `drift` param animates with `ctx.t`. `field(x, y, zoom, drift, density, envelope, angle)` carries the real params (read names from the docstring) |
| `poincare` | G | `render(nx, ny, mode, p, q, tile_scale, iters, rim_fade, aspect, cam_x, cam_y, rot)`, `norm_grid`, `render_a` | none (ramp test texture built in) | 128 | Fold loop `iters=32` over n² float64 pixels: slow risk. `p`, `q` need `1/p + 1/q < 1/2` (`clamp_pq` guards). Animate `rot` or camera |
| `wavetable` | G | `wavetable(out_h, out_w, tableA, tableB, in_pos, in_fm, in_pm, in_pwm, freq, ...)`, `builtin_table(width)` | built-in table; position animates | 256 | Accumulate mode (`wavetable_accum`) is a stateful variant: leave for a second pass |
| `vf_vortex` | G | `vortex(h, w, cx, cy, convergence, curl, falloff, ...)` | none (mods None) | 256 | Output vecfield: `vec_to_rgb` |
| `vf_vortex_multi` | G | `vortex_multi(in2..in5, h, w, s1_cx, ...)` | none | 256 | Many params: pick 8 |
| `caustic` | P | `scatter_mirror.ref_scatter(src, field, d, n, w, ...)`, `tone`, `edge_remap`, `gradient_src`, `uniform_field` | `image` + `vecfield` | 128 | Reference scatter of `n` points per pixel: cost risk. Mirror name is `scatter_mirror`, not `caustic_mirror` |
| `channel_grader` | P | `channel_grader(src, r_lift, r_gamma, r_gain, g_..., b_..., m_...)` | `image` (`bars`) | 256 | 12+ params: choose a subset |
| `crossover` | P | `crossover(src, crossovers, gains, mode)`, `crossover_a2(...)` (the shipped one) | `image` | 128 | Use `crossover_a2` (shipped chain); blur ladder: cost risk |
| `droste` | P | `droste_pass(src, zoom, n_arms, time_s, twist, rotation)` | `image` (`rings`) | 256 | `time_s` from `ctx.t` |
| `halftone` | P | `halftone_stage(src, *, screen, pitch, angles, ...)`, `halftone_outlets` | `image` | 256 | Many keyword params: subset. Per-plate loops: cost risk |
| `hue_processor` | P | `hue_processor(src, hue_center, ...)` | `image` | 256 | Simple |
| `lens` | P | `lens_chain(src, halation, ..., **kw)` | `image` | 256 | Simple |
| `luma_processor` | P | `luma_processor(src, low_mid, mid_high, ...)` | `image` | 256 | Simple |
| `mobius` | P | `mobius(src, cx, cy, rotate, zoom, invert)` | `image` (`rings`) | 256 | Simple |
| `ngon` | P | `ngon(src, n_mirrors, rotation, scale)` | `image` | 256 | Simple |
| `separate` | P | `separate_stage(src, inks, n_inks, mode, gains)` (four outputs) | `image` | 256 | Outputs and modes as `choice` params |
| `sirds` | P | `sirds_chain(pattern, depth, depth_factor)` | pattern (generated) + `scalar` depth | 256 | 13 stages: cost risk. Pattern made by the adapter from noise |
| `stereo` | P | `stereo(src, lon, lat, spin, proj, circ)` | `image` | 256 | Simple |
| `tf_tensormap` | P | `stage_a`, `stage_b(tex, radius, axis)`, `stage_c(...) -> (out0, out1)` | `image` | 256 | Output a tensor: `tensor_to_rgb`. Doubles as the tensor source for other cells |
| `tf_axisflow` | P | `axisflow(t, angle, mode, gain, ...)` | `tensor` (packed outlet 1) | 256 | Output a vecfield |
| `tf_glyph` | P | `glyph(tensor, source, grid, scale, ...)` | `tensor` + `image` | 256 | Two inputs, both derived from one `image` source |
| `tf_aniso_blur` | P | `aniso_pass(tensor, source, ...)`, `iso_reference` | `tensor` + `image` | 128 | Cost risk (per-pixel taps along an axis; not read) |
| `tf_hatch` | P | `chain(tex, angle_offset, floor, ..., n_steps, ...)`, stages `stage_e1..e3` | `tensor` | 128 | Streamline march per pixel: the likeliest slow cell (inferred) |
| `tf_sharpen` | P | `sharpen(t, sharpen, ...)` | `tensor` | 256 | Tensor in and out |
| `vf_glow` | P | `glow_stage(src, vec, mod, radius, ...)` | `image` + `vecfield` | 256 | |
| `vf_repulse` | P | `repulse(src, gain, reach, threshold, mode)` | `image` | 256 | Output vecfield |
| `vf_resonate` | P | `resonate(src, vec, kernel, walk, direction, radius, taps, ...)` | `image` + `vecfield` | 128 | `taps=32` times echoes: cost risk; open item T061 in the module's record (radius ramp on sharp sources, unexplained) |
| `vf_stamp` | P | `stamp_stage(in0, in1, threshold, ...) -> (out0, out1)`, `disc` | `image` | 256 | |
| `vf_streak` | P | `streak_stage(src, vec, gain, length, ...)` | `image` + `vecfield` | 256 | |
| `vf_seeds` | X | `merge_stage`, `composite_stage`, `seeds_chain` | coordinate textures | n/a | Docstring says the render stages are **not mirrored**, so the mirror alone has no picture. Park, needs a decision |
| `f_lfo` | X | none (JS engine check) | n/a | n/a | No Python mirror; signal module |
| `f_util_vary` | X | none (JS engine check) | n/a | n/a | No Python mirror |
| `stipple` | X | none (`test_stipple_static.py`) | n/a | n/a | No mirror |
| `weave` | X | none (`test_weave_static.py`) | n/a | n/a | No mirror |
| `vf_encode_limit` | X | none (bench only) | n/a | n/a | No mirror |
| `singularities_count` | X | folded into `cores` | n/a | n/a | Mirror lives in `tests/modules/singularities/`; the count is `cores`' `info()` |

Totals (by my read of the table): **S 11, F 6, G 6, P 24 = 47 cells** (cgl and ks are the two proofs, so 45 for the fanout), 7 directories X. Counted from the AST dump, not from the tests.

## 5. `build/notebook/check_cell.py` (spec only)

Headless, no browser. `check_cell.py <id> [--n N] [--budget-ms 60] [--pyodide] [--json] [--sheet] [--run-dir DIR]`; `--all` for every cell. Native mode uses the venv NumPy (`uv run --no-project --with numpy python3`; system `python3` and `build/py.sh` have no numpy). `--run-dir DIR` checks a worker's proposal where it sits, by overlaying `DIR/<id>/` on the repo for that process only; nothing is applied.

Checks, each a named pass/fail line (exit 1 if any fail; warnings do not fail):

1. **Files and schema.** `<id>.py` and `<id>.json` exist; JSON validates (required fields, defaults within range, at most 8 params, `class` in the set, `size` in {128, 192, 256}, at least one of `note` / `reference`, and the named slug exists in `ideas/` or `docs/f-reference/`); `blurb` 20 to 300 characters and `controls` has one bullet per param, button and source; banned phrases in text ("bit-exact", "identical to", "matches the patch", British spellings from a short list: colour, behaviour, centre...).
2. **Static rules.** AST scan per section 2: allowed imports, no I/O, only the four function names plus helpers, `init` and `render` present, `render` has no write to mirror globals.
3. **Bundle closure.** Compute the closure; every module resolves inside `tests/modules/` or `tests/lib/`; no mirror file differs from `git HEAD` (a worker that edited a mirror fails here).
4. **Determinism.** `init` twice with one seed gives equal state (hash of arrays); a different seed differs when `reseed` is true.
5. **Run.** N frames (default 60) at the cell's size at default params, then each param at its min and max for 5 frames (one at a time; choices: every option), and each button once. Per frame: `render` returns `uint8`, shape `(n, n, 3)`, C-contiguous, no exception; every array reachable from the state is finite. Over the run: output not constant (std above 2 gray levels), not saturated (more than 2 percent of pixels strictly between 1 and 254), not frozen for a time-stepping class (mean absolute difference between frame 5 and frame 60 above a small threshold; G and P cells with static input are exempt, F cells with `moving` input are not).
6. **Dead sliders.** After a reset and 10 frames at default versus at max, a param whose render difference is under 1 gray level is flagged "no visible effect" (warn; a worker either explains it in notes or drops the param).
7. **Time.** Median and p95 ms of `step + render` over the N frames, **native**, at the cell's size. Flags: over `--budget-ms` (default 60, about 16 fps) is a fail unless `slow_ok`; over 30 is a warning; the check also times the same cell at 128 and 256 and prints which sizes meet the budget so a worker (or the apply step) can set `size`. The number is labeled native; browser speed was 0.75 to 1.3 times native on the spike (cgl, Node, 2026-11-29; not re-run), so 60 ms native leaves headroom, not a promise.
8. **Pyodide pass (optional, `--pyodide`).** Same `Runner`, same frames, through the Node harness from the spike (`/private/tmp/claude-501/-Users-matt--claude-spares-spare-MTPabW/4844bbdd-c04b-4efb-8e3e-58dc81c6dcf9/scratchpad/spike/`, present on 2026-11-30, with `venv/` and `run.mjs`; scratch, so the first implementation task copies what it needs into `build/notebook/` or `tests/`): checks the bundle really loads in Pyodide, shape and dtype match, no exception, ms recorded. First three frames must agree with native within 8 gray levels (warn only, never bit-exact: results drift slightly between NumPy builds, cause not checked).
9. **Contact sheet (`--sheet`).** One PNG per cell (written with a small `zlib` writer, no new dependency): frames 0, 10, 30, 60 at defaults, then param extremes, labeled with the check result and ms. `--sheet --all` also writes a single wave index. Matt's look at a wave is this image plus the failures list; that is the "seen" step (Question 3).

Output: `build/notebook_out/check/<id>.json` (results, ms, flags) and a one-line summary per cell. `export_notebook.py` reads those to fill `ms_native` and refuses to include a cell with `status: seen` whose last check is red or older than its adapter's mtime.

## 6. How a worker proposes a cell

Run folder (outside the repo, per the omp-fanout skill: report-only, workers propose files as text): `<run>/<id>/`

| file | content |
|---|---|
| `<id>.py` | the adapter |
| `<id>.json` | the cell definition, `status: "proposed"` |
| `notes.md` | at most 15 lines, fixed headings: **Mirror functions used**, **Defaults chosen and why**, **Unsure** (each doubt, with the line of the mirror read), **Unread** (anything inferred, not read), **Cost guess** |

The worker brief (generated per mirror by a small script, not hand-written 45 times) contains: this contract's sections 2, 3, 6, the page template, the two worked adapters (cgl, ks), `cellrun.py`/`viz.py` signatures, and a mirror card for that one mirror (its AST listing from section 4, the matching `docs/f-reference/<module>.md` path, and the row of the table above). Workers read the mirror, the reference doc, and the shared `docs/f-reference/f_vecfield_type.md` / `f_tensor_type.md` when the row says vecfield or tensor. They never run Pyodide; they cannot run anything if the run is report-only, so `check_cell.py` is the first reader of their output.

**Apply session** (Claude, a session, not a worker): for each accepted proposal run `check_cell.py --run-dir`, copy the two files into `build/notebook/cells/`, regenerate, rerun the check, build the wave's contact sheet, stop for Matt. Never edits a proposal beyond mechanical fixes (a size, a typo), and records each such fix.

**Page template** (generated; the dynamic route renders it from the JSON, the same layout for every cell):

```
# {module}, live
{blurb}
The cell below steps the NumPy mirror that {module}'s tests are written against, in your browser. It is the NumPy mirror, not the Max patch, and it is not claimed to match the patch bit for bit.
<FCell id="{id}" />
{controls as a bullet list}
Idea note: /f/ideas/{note}.html     Reference: /f/reference/{reference}.html
```

The label is also in `FCell.vue`'s caption (already: "NumPy mirror (Pyodide), not the Max patch"). A worker supplies only `blurb` and `controls`.

## 7. Runtime and site changes (what phase 1 of the work does)

- `cellrun.py` `Runner(cell, adapter)`: `reset(seed)`, `set_params(dict)`, `set_source(name)`, `event(id)`, `frame() -> bytes` (`render(...).tobytes()`, as the spike found), `info()`; clamps params; builds `ctx`.
- `worker.js` generic: loads Pyodide and NumPy, fetches `cell.bundle` + the runtime files from `/f-notebook/mirror/`, mounts them flat, imports `cellrun` and the adapter named in `cells.json`, runs one loop. New messages in: `source`, `event`; out: `info` text next to the fps readout. No mirror name appears in it.
- `FCell.vue`: `choice` params as a select, `log` sliders, an input-source select when `inputs` exists, `buttons`, `info` readout, Reseed only when `reseed`.
- `export_notebook.py`: read `build/notebook/cells/*.json`, compute bundles, drop the hand `CELLS` dict and the fixed four-file `MIRROR_FILES` (a flat bundle of all closures, deduplicated), carry `status`, and gate publishing on `status == "seen"` (Question 3).
- Site: `docs/f/cells/[id].md` with `[id].paths.js`; the hand-written `cgl.md` is deleted (its text becomes `cgl.json`'s `blurb` and `controls`).

## 8. Migration proofs

**cgl** (replaces the Python string in `worker.js`): `init` = `pass_stage(texture(n,n), seed_noise(n,n,seed), 1.0, 0)`; `step` = `cgl_frame(state, p)` with `p` from params (c1 clamped away from 0 as now, `L = fixed.L`); `render` = `look_encode(state, p.L, dt=p.rate)` then `np.clip(t[..., :3], 0, 1) * 255`. Pass condition: same 125-fps-class speed and the same picture as the phase 1 cell at seed 1 (compare the first frame's bytes against the old path; state hashes already known to drift from native, so compare Pyodide to Pyodide).

**ks** (differs: its frame function returns `(state, display)` and its default DFT path is the slow GPU-order chain): `init` = `m.seed_state(n, n, ctx.seed)`; `step` = `m.ks_frame(state, m.Params(rate=..., L=fixed.L, fast_fft=True))[0]`; `render` = `ctx.viz.tex_to_rgb(m.encode(state, sharp=...))`. **Unverified:** whether `encode(u)` takes the stored texture or the raw field (read by signature only); the implementing session reads it first. Params: `rate` 0..1 (default 0.5), `sharp` 0..1. Pass condition: finite and not frozen at 256 for 600 frames (the mirror's own stability claim is 10^4 frames in its docstring and tests; not re-run), ms measured.

Both proofs run through `check_cell.py` native and `--pyodide` before any fanout brief is written; if the contract needs a change, it changes here first.

## 9. Work list

| # | work | effort (my estimate, not measured) | needs |
|---|---|---|---|
| 1 | `cellrun.py`, `sources.py`, `viz.py`; generic `worker.js`; `FCell.vue` changes; dynamic page route; export reads cell JSONs | one session, 25 to 30 tool calls | go |
| 2 | `check_cell.py` (native, static scan, schema, sheet) + test file `tests/build/test_check_cell.py` on the two proofs | one session | go; running its test needs Matt's ask |
| 3 | cgl and ks adapters + JSON; `--pyodide` hookup of the spike harness; Matt looks at both live | half a session | Matt's look |
| 4 | brief generator (mirror card per worker) and the fanout prompt via the `omp-fanout` skill | half a session | Matt's go on the run, with the run count, model and token estimate stated first (his rule) |
| 5 | fanout wave 1: the easy 14 (simple P cells: hue_processor, luma_processor, ngon, mobius, stereo, lens, droste, channel_grader, vf_vortex, vf_vortex_multi, chladni, quasi, wavetable, vf_stamp); check, sheet, Matt looks | one apply session + his look | Matt's look |
| 6 | wave 2: remaining P and the S/F cells (about 31), the risky ones last | two apply sessions | Matt's looks |
| 7 | parked decisions: X rows, cost-over-budget cells | per Matt | questions below |

## 10. Questions for Matt (asks, numbered)

1. **Location.** Put the code in `build/notebook/{runtime,cells}/` (next to `export_notebook.py`)? Alternative: a new top-level `notebook/`. I recommend `build/notebook/`.
2. **Generated pages.** Is a JSON-driven page per cell (`blurb` + `controls`, one shared layout) acceptable instead of a hand-written `.md` per cell? Cost: no per-cell prose beyond two fields; benefit: uniform, checkable. The brief asked for a page draft; I recommend the generated page and keeping a hand page only when a cell earns more text.
3. **Publish gate.** Publish only cells you marked `seen` (after the contact sheet, or live), with `checked` visible only in dev? Recommended. The alternative publishes everything `checked`, which makes the site depend on the script's judgment alone.
4. **Budget.** Is 60 ms/frame native at the cell's size a fine hard flag (30 ms a warning), with 128 as the fallback size for the cost-risk rows? Or should slow cells instead get a "frames per display" skip?
5. **Inputs.** Synthetic sources only for now (bars, rings, noise, moving, gradient and the field and tensor sets), with local image upload as a later add? Or do you want upload in the first version?
6. **`wc`.** Which mirror is the module for the cell: `wc_parity_mirror` (page-parity, has Rate/Freeze and `module_frame`) or `wc_steadyweb_mirror` (the FFT/steady-web variant, `fc_frame`)? I did not read `f_wc.md` to decide.
7. **Parked rows.** OK to leave `vf_seeds` (render stages not mirrored) and the five no-mirror directories without cells, and to treat `f_lfo` / `f_util_vary` as a later JS-cell type, not Pyodide?
8. **The `particles` splat.** The mirror has no rendering, so its cell would show a splat I write in the adapter (untested math, labeled on the page). Accept that, or park `particles`?
9. **Fanout run.** When we reach item 4: which hosted model, and is "one worker per mirror, 45 workers, report-only" the shape you want? I will state run count, model and a token estimate (inferred) before anything starts.
10. **Gate row.** At commit, may I rewrite the `P-web-shim` row (phase 1 built, contract planned) and add this document to `.specify/web_notebook/tasks.md` as Phase 2?

## 11. Answers (Matt, 2026-11-30, in chat) and what follows

| Q | Answer | Consequence |
|---|---|---|
| 1 | `build/notebook_out` | Read as: that is where the export lands and the site reads (confirmed in `~/Github/mattfisher.io/scripts/sync-f-notebook.mjs`, which copies `build/notebook_out/`; the folder is gitignored). Generated cells, bundle and `check/` results go there. **Source** (runtime, adapters, JSON) cannot live in a gitignored folder, so it stays in `build/notebook/` unless Matt says otherwise. Not fully certain this is what was meant. |
| 2 | check what the site can use | Checked 2026-11-30 (Claude, offline, files read, not built): VitePress 1.6.4 with the `[slug].md` + `.paths.js` dynamic-route pattern already serving `/f/ideas/` and `/f/reference/` through `.vitepress/loaders/f-notebook-paths.js` (`pathsFor(kind)`). A `docs/f/cells/[id].md` + `.paths.js` reading `cells.json` is the same mechanism; the generated page holds `<FCell>` as the existing `cgl.md` does. Not yet built or run with a cell route. |
| 3 | yes | Only `seen` cells publish. |
| 4 | yes, not a hard limit | 60 ms native is a flag, not a fail: over-budget cells get a warning and a `slow` label (no `slow_ok` gate). |
| 5 | synthetic | No upload in version 1. |
| 6 | don't know | Default: the worker reads `docs/f-reference/f_wc.md` and picks the mirror that matches the shipped module, saying why in `notes.md`; Matt sees it on the sheet. |
| 7 | yes | `vf_seeds`, `f_lfo`, `f_util_vary`, `stipple`, `weave`, `vf_encode_limit` get no cell; `singularities_count` folds into `cores`. |
| 8 | accept | `particles` splat in the adapter, labeled untested. |
| 9 | don't know | Recommendation: one worker per mirror (45), report-only, the model Matt's omp already defaults to; Claude states run count, model and token estimate (inferred) when item 4 starts. |
| 10 | yes | The `P-web-shim` rewrite and the `web_notebook/tasks.md` Phase 2 entry are authorized for the commit. |

Still waiting for: a go on work item 1 (and a go to commit this plan).
