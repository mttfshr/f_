# f_

A collection of bpatchers for [Vsynth](https://www.kevinkripper.com/vsynth) in [Max](https://cycling74.com/products/max). Generators, processors, and utilities that follow Vsynth conventions and are designed to work in Vsynth signal chains.

This repo is more than the patchers themselves — it also documents the process used to design and build them, in case that's useful to other Vsynth module authors. See "Repo Structure" below.

## Installation

You need:

- **Max 9.** Developed on 9.1.4 and 9.2.0; 9.0.x and anything earlier are untested.
- **Vsynth**, from Max's Package Manager. Developed against 1.7.0.
- **A Mac.** `f_` has only been run on macOS.

There's no release yet, because it's not stable enough for one. I plan to make this installable through Max's Package Manager. For now, clone the repository and link its `package/` folder into your Max Packages folder under the name `f_`:

```bash
git clone https://github.com/mttfshr/f_.git ~/f_
ln -s ~/f_/package "$HOME/Documents/Max 9/Packages/f_"
```

Restart Max afterwards (a Max that was already running cannot see files added to a package), then open **f_Launch** from the Extras menu: it lists every module by category and opens its help patch, if it has one. The [install guide](docs/guides/install.md) covers installing without Git, updating and what to do when something is wrong.

Modules may change in ways that break your patches, and there is no changelog yet.

## Guides

- [What f_ is](docs/guides/overview.md): how it started and where it's going
- [New to Max?](docs/guides/newcomers.md): a tour of the repository and how modules get made
- [Install Vsynth and f_](docs/guides/install.md)
- [How I build with AI and specs](docs/guides/method.md): from idea to finished module
- [How f_ modules are developed](docs/guides/concepts.md): definitions, mirrors and the bench, for Max users
- [Set up a development environment](docs/guides/dev-environment.md)
- [Build a module, from idea to finished](docs/guides/development-flow.md)
- [Where to find a module's documentation](docs/guides/documentation-trail.md), from idea note to help patch

## Patches

Every module is listed here by category. **⚠ means unfinished, unverified or undocumented: don't rely on it.**

Some modules pass each other more than pictures:

- **∇ modules** take or produce a *vecfield*, a texture that holds a direction and strength at every pixel. Any module that puts one out can drive any module that takes one ([format](docs/f-reference/f_vecfield_type.md)).
- **Tensor modules** (`f_tf_`) take or produce a *tensor field*, which describes the edges and grain of a picture. `f_tf_axisflow` turns one into a vecfield ([format](docs/f-reference/f_tensor_type.md)).

The categories are the ones in the `f_modules` menu, plus Audio for the audio modules (`gen~`, `pfft~`, and the `f_chladni` companion). A few modules are not in the menu and are filed under the category they belong to. Two patchers in `package/patchers/` are internal parts and have no row: `f_a_decorrelate_inner` and `f_util_vary_row`.

This table is also the source of the descriptions in the launcher, `package/extras/f_Launch.maxpat`; the launcher is grouped like the menu bar.

### Solvers

| Patch | Description |
|---|---|
| `f_branch` | A tree that grows toward light and lets go; drag or cut it; tips, flow and flash drive other modules |
| `f_cgl` | Complex Ginzburg-Landau generator: self-sustaining color spirals and defects, vecfield outlet |
| `f_crack` | A drying film that cracks and heals; two fields and a flash from its cracks drive other modules |
| `f_fn` | FitzHugh-Nagumo excitable medium: motion or brightness in a picture launches waves that collide and curl |
| `f_gs` | Gray-Scott reaction-diffusion: gliders, mazes, worms, dividing spots and chaos, blendable |
| `f_ks` | Kuramoto-Sivashinsky generator: a self-sustaining chaotic pattern, solved on the GPU |
| `f_meander` | A line that grows in a picture's light and never crosses itself; its inside is a mask |
| `f_nematic` | Active-nematic demo source, no input: raw, packed and schlieren tensor-field outlets |
| `f_pendulum_field` | A double pendulum in every pixel: smooth angles break into chaos; coupling and sync dials |
| `f_rivalry` | Two pictures compete in patches and waves; modes: Seamless (no hard edges), Frequency (bin by bin) |
| `f_rt` | Rayleigh-Taylor and Saffman-Taylor fingers: a fluid or your picture curls and falls, or branches outward |
| `f_soap` | Draining soap film to pop, push, tilt and mask; color from thickness; thickness and flow vecfield out |
| `f_vf_ch` | Blends two velocity vecfields (two Fluids) via a Cahn-Hilliard phase field; blended vecfield and phase out |
| `f_vf_fluid` | Incompressible-flow solver -- force vecfield in, evolving velocity field out; feed it to advect / warp / glow |
| `f_vf_lbm` | Lattice Boltzmann channel flow around a mask-shaped obstacle; velocity vecfield out |
| `f_wave_field` | Spectral wave field: held outline strike, LFO inlet, tunable dispersion; luma and gradient out |
| `f_wc` | Wilson-Cowan form-constant generator: fixed 1024² solver, retinal map; a texture pulses it |

### Cells

| Patch | Description |
|---|---|
| `f_bitfield` | Integer formulas per cell (bytebeat idea), from a menu or typed; a texture can shift time |
| `f_ca` | Grid automata: Life family, Ising spins and forest fire, with a fading trail on a second outlet |
| `f_rulerow` | One-row automata: a rule number draws a scrolling history, rule changes stay as bands |
| `f_sandpile` | Sandpile avalanches; textures shape where grains fall and pile, a vecfield pushes them |
| `f_substitution` | Substitution tiles: one byte is the rule, expanding at every level and drifting |

### Patterns

| Patch | Description |
|---|---|
| `f_chladni` | Chladni plate figures (Bessel-style modes) played by note and amp, with a vecfield outlet |
| `f_cmap` | ⚠ Paused. Complex-map feedback pull (z^n + w) for live input; built and benched, look not confirmed |
| `f_quasi` | Shepard-zoom quasicrystal generator: endless zoom, banded pattern; gradient vecfield and potential outlets |
| `f_wavetable` | Texture-table waveform generator: scan, blend, additive, FM/PM/PWM; Accumulate: per-pixel phase |

### Discrete Items

| Patch | Description |
|---|---|
| `f_grain` | Stochastic grain field with per-grain displacement and luma gating |
| `f_jam` | Discs that collide, jam and slip, pushed by a vecfield; outputs their centers for other modules |
| `f_masonry` | Parametric masonry texture -- courses, bond, mortar, drift, color |
| `f_particles` | Particles pushed by a vecfield or a scalar's slope, drawn as density; seen live 2026-11-29 |
| `f_stipple` | Stipple grain, alone or from a picture; it can follow the lines of a tensor |
| `f_vf_seeds` | Discrete mark placement and orientation from a vecfield and shape tex -- Voronoi-style seeds with overlap |
| `f_weave` | Parametric distance-field line texture with per-line phase variation; optional across and along inlets |

### ∇ Fields

| Patch | Description |
|---|---|
| `f_faraday` | Standing waves on a shaken liquid, played by pitch and loudness: stripes, squares, dots; slope vecfield out |
| `f_vf_fieldmap` | Scalar texture to vecfield via central difference gradient -- primary source: jit.gl.bfg |
| `f_vf_flow` | Texture-driven direction field -- the red channel sets the flow angle; feeds any vecfield consumer |
| `f_vf_lk` | Lucas-Kanade optical flow from source motion -- confidence-gated, with aperture-problem fill; two outlets |
| `f_vf_repulse` | Texture-driven repulsion vecfield -- 16-sample ring accumulation, luma threshold, four accumulation modes |
| `f_vf_vortex` | Single fixed-point vortex field -- convergence, curl, position, 4 mod inlets |
| `f_vf_vortex_multi` | Three-site additive vortex field -- per-site position/conv/curl, 4 global mod inlets |
| `f_vf_vorticity` | Vorticity confinement ("curl amp"): adds back the fine swirl a vecfield's curl implies; shows via f_vf_advect |

### ∇ Effects

| Patch | Description |
|---|---|
| `f_caustic` | Optical caustic -- GPU forward scatter forming folded sheets; composited / isolated outlets |
| `f_vf_advect` | Temporal fluid advection via f_vecfield -- accumulates flow across frames; decay >1.0 is excitable |
| `f_vf_chroma` | ⚠ Paused. Vecfield-driven chromatic aberration -- rainbow streak along the field; composite / isolated outlets |
| `f_vf_glow` | Bloom along a vecfield's local direction -- halos, trails, feathered edges; composite / glow-layer outlets |
| `f_vf_potential` | Scalar potential-field integrator -- accumulates vecfield magnitude over time; feeds f_weave's scalar inlets |
| `f_vf_prism` | Vecfield-driven prism separation -- brightness-gated RGB displacement; composite, isolated, vecfield outlets |
| `f_vf_resonate` | Resonant filter along a vecfield: edges shed fading ripples; composite / signed-layer outlets |
| `f_vf_streak` | Directional blur via f_vecfield -- accumulates along streamlines; composite / isolated streak outlets |
| `f_vf_warp` | Bends a source texture by a vecfield, one offset read per pixel -- the plainest field distortion |

### Tensor

| Patch | Description |
|---|---|
| `f_tf_tensormap` | Structure tensor: raw tensor (outlet 0), packed direction/trace/coherence (outlet 1) |
| `f_tf_tracer` | Moving dots on a tensor field's lines: camera outlines, or beads on a set field's structure |
| `f_tf_strain` | Vecfield to tensor: draw where a flow stretches or squeezes; spreading and spin outlets |
| `f_tf_author` | Line field set by hand, for Hatch and Glyph: an angle plus up to four draggable points that bend it |
| `f_tf_blend` | Blends two line fields: fill gaps, add, borrow direction, or turn one's lines by the other's |
| `f_tf_smooth` | ⚠ Unverified. One-pole temporal tensor smoother (inertia) — stabilizes structure-tensor fields across frames |
| `f_tf_sharpen` | ⚠ Unverified. Eigengap exaggerator/relaxer: contrast dial on anisotropy; axis untouched, trace fixed |
| `f_tf_axisflow` | Tensor map axis to a seam-free vecfield: flow along or across image edges |
| `f_tf_aniso_blur` | ⚠ Unverified. Structure-aligned smoother: blurs along the tensor axis, isotropic fallback where no direction |
| `f_tf_glyph` | ⚠ Unverified. Tensor glyph view: one oriented ellipse per cell from the raw tensor (also the debug tool) |
| `f_tf_hatch` | Draws a tensor field: hatch strokes, or unbroken lines that grow along its axis |

### Space & Optics

| Patch | Description |
|---|---|
| `f_blur` | Wide blur that keeps color; with Charge on, dots become hills that Fieldmap turns into a field |
| `f_convolve` | Convolve a texture with an IR texture: each bright feature becomes a copy of it (soft, 256 grid) |
| `f_droste` | Log-polar spiral transform -- Droste / Escher-style recursive zoom |
| `f_lens` | Filmic lens -- aberration, distortion, transmission, ghost images, halation, spatial modulation |
| `f_mobius` | Mobius transformation UV-space processor |
| `f_ngon` | Kaleidoscope fold of the input into a regular polygon, with live mirror count, rotation and scale |
| `f_phasemag` | Magnitude of A with phase of B: B's layout, A's grain (gray, soft 256 grid) |
| `f_poincare` | Poincare disk tiling: folds a texture into a hyperbolic {p,q} tiling, Whole or Sliver, with a camera |
| `f_rain` | Rain on glass over your picture: drops join, run and bend it; landings and two fields drive others |
| `f_sirds` | Single Image Random Dot Stereogram -- real-time strips; a depth texture displaces a repeating pattern |
| `f_slip` | A picture whose rows lose their lock and catch it again: hit it, detune it, or let it bend itself |
| `f_stereo` | Stereographic projection display layer |
| `f_timemap` | Per-pixel frame delay: slit scan and time displacement up to 120 frames back |

### Color / Tone

| Patch | Description |
|---|---|
| `f_blend` | ⚠ Unverified. 26 blend modes in float32 (multiply to vivid light and HSL); not benched since change |
| `f_splitscreen` | Splits the frame into up to four regions, one texture each; rect, angled, ring, spiral or stripes; mask out |
| `f_channel_grader` | Per-channel color grading |
| `f_crossover` | Splits an image by spatial frequency into low, mid and high bands; band gains, Split sum or EQ mix, Norm |
| `f_dynamics` | Per-pixel dynamics in ms: slew, gate, peak hold, compressor with sidechain inlet; temporal |
| `f_hue_processor` | Hue-selective processing |
| `f_luma_processor` | Luminance-selective processing |
| `f_tone_curve` | Lifts or lowers shadows, mids and highlights separately, with movable crossovers; not a curve editor |

### Print

| Patch | Description |
|---|---|
| `f_engrave` | Engraving of a picture: lines, dashes and dots that define its tone areas |
| `f_halftone` | Tone to dots, lines or dithers at a fixed angle per plate; plates also out one by one, gray or color |
| `f_separate` | Splits an image into up to three spot-color plates of additive HSL inks, plus their composite |
| `f_vf_erode` | Ink that pools like a wash: a terrain and a vecfield steer water that lifts and drops a picture's pigment |

### Adapters

| Patch | Description |
|---|---|
| `f_singularities` | Marks swirl centers of a vecfield with dots and counts them as control signals; count seen live once only |
| `f_vf_split` | Splits an f_vecfield's X/Y channels to two separate grayscale outlets, unipolar or bipolar |
| `f_vf_stamp` | Gated stamp: a texture and a held press give ink and an impulse vecfield (radial, swirl or masked inlet) |

### Utility

| Patch | Description |
|---|---|
| `f_brush` | Source of brush pictures for Hatch: built-in shapes, your own file or folder, Invert |
| `f_firefly` | 8 to 16 clocks that nudge each other into shifting groups: bangs, clock numbers, a count and a texture |
| `f_lfo` | CPU LFO: a float and a 1x1 texture out; 5 shapes, skew, steps, window, curve, Hz rate; display |
| `f_menubar` | Module menu as a bar with search: open a heading, pick a module; hover for ports and description |
| `f_modules` | Module menu -- pick a module to add it as a bpatcher; ∇ marks vecfield categories, Tensor ones |
| `f_pendulum_lfo` | Double-pendulum control source: color and gray 1x1 textures, a list; energy, speed, display |
| `f_search` | ⚠ Unverified. Module search: type a name, click a match (or press Return) to add it; not yet seen in Max |
| `f_texrouter` | 4x4 texture routing matrix with preset system |
| `f_util_matrix_2` | ⚠ Draft. Modulation routing matrix (2 sources): textures in, scalar per-param routing messages out |
| `f_util_profile` | CPU-side dual-axis luminance profiler -- outputs row/column profile textures for modulation |
| `f_util_vary` | Control utility -- varies named control values per destination (amount, chance, groups, wobble) |

### Audio

| Patch | Description |
|---|---|
| `f_attractor` | Chaotic circuits you hear and see at once: two audio outlets and a glowing figure; pictures push it |
| `f_a_decorrelate` | ⚠ De-correlating modulation processor (audio in → out, pfft~); rebuilt 2026-11-16, not yet heard |
| `f_a_purr` | ⚠ Cat-purr generator with a breath phase out (audio, gen~); built 2026-11-16, not yet heard |
| `f_a_ripple` | ⚠ De-correlating ripple stimulus generator (audio, gen~); rebuilt 2026-11-16, not yet heard in Max |
| `f_stylus` | A circle through a moving picture, played as a note: hear the picture and see what is played |
| `f_chladni_audio` | ⚠ Unverified. Eight-band audio analyzer sending m0amp-m7amp; `f_chladni` now takes note/amp instead |

## Notes

These patches are developed alongside personal Vsynth performance work and released as-is. They follow Vsynth conventions and are designed for Vsynth signal chains. If you know Max and Vsynth, you should be able to understand and modify the patches as needed.

There is no release schedule. Patches may change significantly as development continues.

`package/examples/` has complete Vsynth patches that use the modules. Most have not been reviewed since they were made; [the demo status table](.specify/demos/status.md) says which.

## Repo Structure

This repo has six parts. The map first, details below.

| Folder | What it holds |
|---|---|
| `package/` | The installable Max package. The only folder Max needs. |
| `build/` | The build system that generates patchers from definition files. |
| `src/` | Build inputs, per module. |
| `tests/` | Verification: math mirrors and a Max test bench. |
| `ideas/`, `.specify/`, `docs/` | Planning and reference material. Start at `docs/INDEX.md`, `ideas/INDEX.md` and `.specify/plan.md`. |
| `.claude/local/` | f_-only notes that extend the shared skills (the skills themselves live in agent-skills). |

### `package/`

The installable Max package, and the only folder Max needs (see Installation above). It holds:

- `patchers/`, `help/`, `examples/`: the modules, their help patches, and complete Vsynth patches that use them.
- `extras/`: the `f_Launch` patcher.
- `docs/`: the generated reference pages for Max's documentation window.
- `javascript/`, `code/`, `media/`: scripts, shaders and textures the modules load.
- `package-info.json`, `readme.md`, `license.md`, `licenses/`, and `credits.md`, which records where ideas, formulas and code came from.

### `build/`

The build system that generates patchers from definition files, plus supporting tools. Meant to be forked or read if you want to build your own `f_`-style bpatcher library. See `build/spec.md`.

- `build_patcher.py` — builds a patcher from a module's definition.
- `generate_helpfiles.py` — builds the prompt a help patch is written from; it does not write the patch.
- `drift.py` — checks that each shipped patcher still equals what its definition builds.
- `capture.py` — writes hand-tuned presentation state from a shipped patcher back into its definition.
- `capture_raw.py` — writes the boxes and cords the builder cannot produce into a `raw_ui.json` beside the definition.
- `release.sh` — the release zip script.
- `generate_launch.py` — builds the `f_Launch` homepatcher from the Patches table above.
- `generate_menu.py` — builds the `f_modules` menu from `src/f_modules/menu.py`.
- `generate_refpages.py` — builds the Max reference pages (`package/docs/*.maxref.xml`) from the Patches table, `docs/f-reference/`, the definitions and the built patchers.
- `preflight.py`, `helpfile_fit.py` — the per-module readiness checks and the helpfile-cropping check.
- `layout.py` — the panel layout rules the builder applies.
- `export_notebook.py` and `notebook/` — the export behind the open notebook on mattfisher.io: a manifest of the public notes, the NumPy mirrors, and per-cell adapters (`notebook/cells/`) that run a mirror live in the browser through Pyodide, with `notebook/check_cell.py` as their checker. Records: `.specify/web_notebook/`, `.specify/notebook/`.
- `generate_dashboard.py` — builds `DASHBOARD.html` at the repo root (gitignored), a read-only view over `plan.md`, `gates.md`, the task files and the idea notes.
- `generate_ideas_index.py`, `generate_idea_map.py`, `generate_unblock_map.py` — build the index and maps of the idea notes and open decisions.
- `generate_bluenoise.py`, `generate_particle_seed.py`, `extract_params.py`, `clear_max_cache.sh` — small supporting scripts.

### `src/`

Build inputs, per module:

- `definition.py` — the patcher definition.
- `codebox_*.gen` — confirmed codebox content.
- Per-module build scripts, for modules whose build needs diverge from the general `build_patcher.py` path.

### `tests/`

Verification that doesn't need a hand-built patch, in two layers:

- **Math** — NumPy mirrors of codebox algorithms, checked against independent references (`test_*.py`, `tests/run.sh`, no Max needed). The same offline layer statically checks every shipped patcher's wiring: every control reaches the Param it claims to, and every Param is driven and read.
- **Execution** — a Max test bench. One generated patch stays open in Max and is driven from Python over OSC, so a module's real `src/` codebox runs on the GPU and its output is diffed numerically, with compile errors caught and cost measured (`bench_*.py`, `tests/bench.sh`). A second bench loads *shipped* bpatchers inside Vsynth's own render context to check their contracts: every parameter reaches the attribute it claims to, bypass passes through, and every outlet renders.

How-to in `tests/README.md`; design in `.specify/test_bench/`.

### `ideas/`, `.specify/`, `docs/`

Planning and reference material. Kept public as a reference and conversation starter, not as polished documentation: expect dead ends, superseded approaches, and in-progress modules alongside finished ones.

- **`ideas/`** — half-formed module ideas.
- **`.specify/`** — specs, plans and ADRs for modules, plus the records that run the project: `plan.md` (one-page focus), `gates.md` (everything blocked or parked, with who decides), `constitution.md` (what the project is, the verification tiers and the constraints). Session state is in `HANDOFF.md` at the repo root. The root holds modules under active development. Two subdirectories hold the rest, a reorganization rather than a rename of the module's own directory:
  - `.specify/stable/f_name/` — shipped and verified with nothing outstanding. Its content there is archival reference (the ADR and decision history); the active source of truth passes to `docs/f-reference/f_name.md`, which should already have distilled anything worth keeping from `spec.md`, `plan.md` and `tasks.md` before the move.
  - `.specify/paused/f_name/` — shelved on a real open question, not to be resumed by default.
- **`docs/`** — as-built reference docs, plus research notes on Vsynth/Max internals; `docs/INDEX.md` has a "read when" line for each and says how far to trust it. `docs/f-reference/module-inventory.md` and `docs/vsynth-reference/module-inventory.md` are flat one-line-per-module capability maps (the `f_` layer and the core Vsynth layer, respectively): the fast way to answer "does something here already do X" without reading full per-module docs.

### Skills

The Claude skills used on this codebase no longer live here. They are in
[agent-skills](https://github.com/mttfshr/agent-skills), the one place they are edited:
`packages/max-msp` (`gen-tilde-codebox`, `jit-gen-codebox`, `pfft-spectral-processing`,
`max-advanced-object-methodology`, `maxpat-json-authoring`, `max-patch-notation`) and
`packages/f-library` (`f-idea-note`, `vsynth-bpatcher`, `f-helpfile`, `bench-test-authoring`,
`module-preflight`).

To use them, clone agent-skills and run `scripts/link-skills.sh` (symlinks into
`~/.claude/skills`), or install the packages with APM
(`mttfshr/agent-skills/packages/f-library#v1.0.0`, `mttfshr/agent-skills/packages/max-msp#v1.0.0`).
Notes that only make sense for this repo live in `.claude/local/<skill>.md`, one file for each of the
four skills that has some.

## Development

Modules are built from definition files (`src/` → `build/build_patcher.py` → `package/patchers/`) rather than patched by hand, so the structure stays consistent and reviewable as diffs.

Verification happens in three tiers, cheapest and most attributable first — the full rationale is in `.specify/constitution.md`:

1. **Math** — a NumPy mirror of the codebox, checked against independent ground truth. No Max.
2. **Execution** — the real codebox file run on the GPU through the test bench and diffed numerically; shipped bpatchers additionally contract-tested for parameter wiring and bypass.
3. **Judgment** — a live look at the built module for what numbers can't judge: expressive tuning, parameter ranges, visual character, Vsynth integration. The module is built straight from its definition once tiers 1 and 2 pass; there is no separate scratch-patch stage.

The reason for the split: judging a patch by eye tests two things at once — whether the math is right and whether Max and the GPU run it — so a failure can't be attributed to either. Separating them turned "this doesn't look right" into specific answers, and the contract tests found real bugs in shipped modules that no amount of looking would have surfaced.

## License

The repo has two licenses. The product (the package, its source and the specs) is CC BY-NC 4.0 with an extra permission for paid professional work: use it, remix it and get paid for what you make with it, but don't sell the software. Everything else (the build system, tests, AI-aided workflow, documentation and ideas) is MIT, as is the one script generated modules need, `bypass_toggle.js`. See [LICENSE.md](LICENSE.md). One module, `f_wc`, is a port of GPLv3 code and is offered under the GPLv3 instead (see `package/license.md`). `f_` requires Vsynth, which has its own license.
