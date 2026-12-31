---
theme: simulation
status: concept
checked: 2026-12-15
summary: Spitballed module ideas aimed at empty cells of the axis space, each graded by whether a chain of existing modules could do it. The hub for the per-idea notes split from it.
---

# Module ideas for the empty cells of the axis space

_History: 2026-12-15, Claude with Matt in chat (spitball, two rounds). Prompted by `ideas/axis_placements.md`, which lists the unpopulated coordinates. Matt: keep every idea ("when in doubt keep an idea"), plan to expand and split this into separate notes later, and bias the assessment toward modules whose effect cannot be made by combining existing modules. Written offline; nothing was built, run or seen in Max. All mechanisms are from model memory, not checked against a source._

## Gist

Twenty-four ideas, two of which already have their own notes (pointers only). Each sits on a gap from `axis_placements.md`: emergent sources outside the matter stage, stateful light, camera, medium and display stages, motion and audio as drivers, a regime dial in a processor, emergent objects, frame memory in the spectral domain, event and burst structure, and a few things outside the axes (3D, determinism). The two double-pendulum ideas (added later the same day) also fill the empty self-sustaining by pointwise cell.

**The chain test (Matt's bias, 2026-12-15).** For each idea: could a chain of existing f_ modules, Vsynth modules or jit.fx objects produce the same effect? Grades, all **inferred** from module descriptions and `docs/max-reference/jit_fx_vs_ideas.md`, none tried in Max:
- **new** (the effect needs state, math or a nonlinearity no existing module has),
- **partial** (a chain gets part of it; the named piece is missing),
- **recipe** (a chain probably does it; worth testing before building anything).

Ordering below follows the test: **new** first, then **partial**, then **recipe**.

## Ideas

Each idea now has its own note (split out 2026-12-15 so they appear on the idea map). Speckle is a mode inside `propagate.md`.

### New: not reachable by a chain (inferred)

- **[Propagate](propagate.md)**: Treat the image as an aperture and propagate it by an angular-spectrum phase: Talbot self-images near, diffraction spikes far. Includes a speckle mode. Concept, from memory.
- **[Spectral freeze](spectral_freeze.md)**: Hold a moment's magnitude spectrum while the phase advances or smears, so the image freezes into its own texture and drifts. State in the DFT domain, which no module has.
- **[Sandpile](sandpile.md)**: Abelian sandpile driven by an image or map: grains drop, over-threshold cells topple to neighbors, avalanche sizes follow a power law. Concept; no chain of existing modules does it.
- **[Rain on glass](rain_on_glass.md)**: Drops nucleate, grow, coalesce and run down a pane, each refracting the scene as a small lens. Needs object state with merging, which no module has. Concept.
- **[Excitable media, motion-driven](excitable_motion.md)**: Excitable-media kinetics (FitzHugh-Nagumo or Barkley) with motion energy as the stimulus: moving things trigger waves that annihilate and leave refractory tails. Gives f_excitable a distinct reason to exist.
- **[Developer](developer_latent_image.md)**: A picture sets an initial concentration that develops with its own kinetics: solarization, the Eberhard effect, and with a precipitation term Liesegang banding. Needs the Gray-Scott stepper. Concept.
- **[Frost](frost.md)**: Dendritic frost growth on glass, seen through, with a luminance-derived temperature map steering nucleation. Growth fronts need their own state. Concept.
- **[Ising halftone](ising_halftone.md)**: The image is the external field of a spin model; a temperature dial runs from noise through critical domains at every scale to a frozen binary. A regime dial in a processor. Concept.
- **[Pendulum LFO](pendulum_lfo.md)**: An f_lfo-style 1x1 control source whose 0 to 1 value comes from a double pendulum, so the modulation is deterministic but never repeats. Two copies started a hair apart diverge. Concept.
- **[Pendulum field](pendulum_field.md)**: A double pendulum in every pixel (angles and velocities in one RGBA ping-pong); neighbors start together and drift apart. With a coupling dial it is a lattice of chaotic oscillators. Fills the self-sustaining by pointwise cell.
- **[Rivalry](rivalry.md)**: A mixer of two textures with per-pixel adaptation and mutual inhibition: dominance flips in patches and waves of dominance travel. A noise versus adaptation dial runs from blend through alternation to stuck. Concept.

### Partial: a chain gets part of it (inferred)

- **[Thin film](thin_film.md)**: A draining soap film: thickness is advected, drains and evaporates, and color comes from interference thickness. Partly a chain (fluid advection plus a thickness-to-color map); the drain and burst dynamics are missing.
- **[Sensor](sensor_blooming.md)**: A stateful camera stage: full-well capacity with overflow bleed along the sensor (blooming) and lag. A chain approximates persistence and bloom; the conserved overflow is missing.
- **[E-paper](e_paper.md)**: A bistable-pigment display stage with partial updates, so ghosts of earlier frames remain; a drive-time dial is the regime control. A chain gives a ghosting look but not the update physics.
- **[Defect events](point_readers_downstream.md)** (section 5): Compare frames of an f_cgl or f_nematic field and send a message on each defect birth and death, to drive audio or control. Needs defect matching between frames and a CPU readback path.
- **[Twin run](twin_run.md)**: Run two copies of a chaotic solver (f_ks) from a tiny perturbation and show where they diverge. Two instances and a difference blend get most of it; a perturb message is missing.
- **[Afterimage](afterimage_opponent.md)**: Opponent-channel adaptation: Troxler fading of static content and complementary afterimages after a cut. Habituation is covered elsewhere; the opponent-color part is the missing piece.
- **[Relight](relight.md)**: Treat luma as a height map and add a movable authored light. A gradient plus a shading blend does most of it; the risk is that it reads as an emboss filter unless the light motion carries it.
- **[Heightfield view](heightfield_view.md)**: Render a solver's scalar field as a lit 3D landscape. Max can do this natively; the f_ value would be a wrapper that follows the texture type. Feasibility in the pix chain is unknown.

### Recipe: a chain probably does it; test before building (inferred)

- **[Physarum](physarum.md)**: Agents deposit and follow their own trail, forming transport networks. Probably a recipe: f_particles in Ascend mode fed its own blurred density through feedback. Tried in Max by Matt 2026-12-15: it works roughly (see `physarum.md`).
- **[Beat](beat_heterodyne.md)**: Two spatial frequencies multiplied give a visible difference pattern. Probably a recipe: two stripe generators through a multiply blend. Worth a quick test before building anything.

### Already have notes (pointers)

- **`f_lc_panel`**: a picture drives a simulated liquid crystal layer seen through polarizers (display stage, derived and emergent). `f_lc_panel.md`.
- **`f_cymascope`**: the audio front end for `f_wave_field`; the solver is built, the front end is not started. `f_cymascope.md`.

## What already overlaps

Checked in `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md` (existing grades unchanged; no row there covers the new ideas): `conway` (Life only), `wake` and `slide` (per-pixel temporal), `tp.filter`, `tp.delay`, `blur`, `repos`, `cf.kuwahara`, `crt` and `vhs` (stock looks, out of scope). Checked in `docs/f-reference/module-inventory.md`: `f_gs`, `f_particles`, `f_dynamics`, `f_wave_field`, `f_convolve`, `f_phasemag`, `f_lens`, `f_vf_lk`, `f_vf_fluid`. Nothing found for: image-aperture propagation, spin-model processors, sandpiles, merging droplets, spectral-domain state, defect event output, per-pixel chaotic oscillators. `f_lfo` (stable, CPU `js`, 1x1 float32 texture plus float outlet; `docs/f-reference/f_lfo.md`, read 2026-12-15) is the nearest control module. Modules under `.specify/paused/` (`f_cmap`, `f_focus`, `f_apollonian`, `f_vf_chroma`) were left out of the analysis.

## Gates touched

`P-pattern-gen` (Developer, Frost, Sandpile, excitable media, Pendulum field: reopens "when Matt wants another generator"), `P-cores-sibling-reader` (Defect events), `G-cross-synth` (Spectral freeze, Propagate share the DFT machinery), `G-menu` (any built module needs a family). No gate is cleared or changed by this note.

## Open questions

1. Which ideas to drop or merge? All are split into notes now (2026-12-15); Matt keeps all for now.
2. Two placement sources now exist and disagree: `ideas/axis_placements.md` (this session) and `.specify/axis_placements.toml` (2026-12-13, feeds `IDEA_MAP.html`). For example the toml puts `f_particles` as emergent and uses `signal-*` stage values; `axis_placements.md` calls it derived and uses one `signal` value. Which is the source going forward, and should one be reconciled into the other?
3. The two "recipe" ideas could be tested in Max in minutes. Matt's call whether to try them before anything is written.

## Sources

- Matt, chat 2026-12-15: the spitball rounds, the double-pendulum idea (from a video he watched; not named), the "keep everything" instruction and the chain-test bias.
- `ideas/axis_placements.md` (this session), `ideas/axes_of_investigation.md`, `ideas/phenomena_survey.md` (thin-film, chemical banding, sandpile and beat lines, read 2026-12-15). License: n/a (own notes).
- `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md` (read 2026-12-15, offline): overlap grades above. License: n/a (own notes).
- `docs/f-reference/module-inventory.md`, `docs/f-reference/f_particles.md`, `ideas/f_ca.md`, `ideas/f_excitable.md`, `ideas/f_caustic.md` headers and lines named above (read 2026-12-15).
- **Model memory, not checked:** Fresnel and Fraunhofer propagation by the angular-spectrum method, the Talbot effect, the Abelian sandpile and self-organized criticality, the Ising model, Troxler fading and opponent-process afterimages, binocular rivalry and dominance waves, Liesegang rings, the Eberhard effect, Physarum agent models, electrophoretic display ghosting, CCD blooming, the double-pendulum equations of motion, the flip-time map, Lyapunov exponents, coupled map lattices and chimera states. The mechanisms are described in this note's own words from recollection; none was looked up.
