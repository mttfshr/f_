---
theme: simulation
status: concept
checked: 2026-12-15
summary: Spitballed module ideas aimed at empty cells of the axis space, each graded by whether a chain of existing modules could do it. A holding note to expand and split later.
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

### New: not reachable by a chain (inferred)

| Idea | Gap cell | Mechanism | Why a chain does not do it |
|---|---|---|---|
| **Propagate** | light stage from a plain texture; spectral | The image is an aperture; angular-spectrum propagation by a distance dial, Fresnel (Talbot self-images for periodic input) to Fraunhofer (diffraction spikes). Modes: far field, near field. | `f_phasemag` swaps phase between two images and `f_convolve` convolves with a real impulse response; neither multiplies the spectrum by a propagation phase, and nothing takes the squared magnitude to a display. Reuses the 256² DFT machinery (`tests/lib/dft_mirror.py`). `ideas/f_caustic.md` has a short flare and diffraction note; no module. |
| **Speckle** (a mode of Propagate) | light stage | A random phase screen through the aperture with a drifting phase, so the grain boils like coherent speckle (`optics_map.md` names it). | Same reason as Propagate. |
| **Spectral freeze** | frame memory in the spectral domain | Hold a moment's magnitude spectrum while the phase advances or smears; the image freezes into its own texture and drifts. | State lives in the DFT domain, which no module has. `f_dynamics` holds per-pixel state in the spatial domain only. Related drafts under `G-cross-synth` (`f_freqshift`, `f_vocoder`). |
| **Sandpile** | emergent, bursts (axis 11) | Abelian sandpile: grains drop, cells over a threshold topple to neighbors, avalanche sizes follow a power law. An image or map sets where grains fall. | Conservation and toppling is an iterated nonlinear redistribution; `conway` is Life only (`jit_fx_vs_ideas.md`, `f_ca` row). |
| **Rain on glass** | emergent objects at the camera stage, with state | Drops nucleate, grow, coalesce and run down; each drop refracts the scene as a small lens. | Needs object state with coalescence. `f_particles` moves a fixed crowd under a field and has no merging; `f_lens` is static. |
| **Excitable media, motion-driven** (revives `f_excitable`) | motion as a driver; emergent | `f_excitable`'s FitzHugh-Nagumo or Barkley kinetics with motion energy (from `f_vf_lk` or a frame difference) as the stimulus: moving things trigger waves that annihilate and leave refractory tails. | The kinetics are new; `f_wave_field` takes a force texture but has no threshold and no refractory period. Existing note: `ideas/f_excitable.md`, which this gives a distinct reason to exist. |
| **Developer** (latent image) | emergent at the medium stage, derived and self-sustaining | The picture sets an initial concentration that develops with its own kinetics (solarization, the Eberhard effect); a diffusion versus precipitation dial gives Liesegang banding (`phenomena_survey.md`, chemical banding). Needs the Gray-Scott stepper. | `f_gs` has a map inlet (feed and kill) but no image-as-initial-condition mode and no precipitation term. |
| **Frost** | emergent at the medium stage | Dendritic growth on glass, seen through; a luminance-derived temperature map steers nucleation. | Growth fronts need their own state. `ideas/f_ca.md` has a river and growth rule in its menu: nearest note. |
| **Ising halftone** | regime dial in a processor | The image is the external field of a spin model; a temperature dial runs from noise through critical domains at every scale to a frozen binary. | No module runs a spin model against an image. `ideas/f_ca.md` lists Ising as a rule, not as an image-driven processor; `jit.fx.conway` is binary Life only. |
| **Pendulum LFO** (1x1, CPU) | a control source with deterministic chaos | A double pendulum integrated each frame on the CPU (fixed step, a few substeps, as `f_lfo` does with `js`); the 0 to 1 value comes from a wrapped angle (sin or cos of an angle) or the angular velocity. Outlets as `f_lfo`: a 1x1 float32 texture and a float. RGBA could carry several correlated channels (both angles, both velocities) as separate modulation sources. Two instances started a hair apart track each other, then diverge (the Twin run idea as a stereo pair). Matt, 2026-12-15, after a video on double-pendulum chaos. | `f_lfo`'s random shapes (Wobble, Drunk) are seeded from the clock and never repeat; a pendulum is reproducible from its start angles and `reset`. `f_lfo` has one value on three equal channels, not several correlated sources. Open: a `waveform` choice in `f_lfo`, or its own module (the multi-channel output argues for its own). |
| **Pendulum field** (per pixel) | self-sustaining by pointwise; a spatially varying modulation source | Each pixel holds a double pendulum (θ1, θ2, ω1, ω2 in one RGBA float32 ping-pong, the pattern `f_particles` uses for position and velocity). Initial angles vary across the image, so neighbors start in phase and drift apart; the distance over which they stay coherent shrinks with time (the Lyapunov exponent made visible). Display options: angle to hue, time to first flip (the known flip-time map of regular islands and chaotic regions, from memory), a trail layer. A **coupling** dial (springs between neighbors) makes a lattice of coupled chaotic oscillators: independent at 0, synchronized when strong, with room for chimera-like states between; `phenomena_survey.md` says no module covers coupled map lattices. The field could also feed a mod inlet, so every pixel is a different chaotic LFO. Matt, 2026-12-15. | A pointwise ODE with state; no module holds per-pixel chaotic state. Cost per substep is expected to be low (no neighbor reads) but is not measured (inferred). Cautions: chaos amplifies float32 rounding, so a GPU run will not match a CPU run exactly (fine artistically, awkward for tests), and the integrator must conserve energy well enough that drift does not change the look. |
| **Rivalry** | percept, emergent; regime dial in a processor; events | A mixer of two textures with adaptation and mutual inhibition: dominance flips in patches and waves of dominance travel; a noise versus adaptation dial runs from blend through alternation to stuck. | Local coupling plus per-pixel adaptation plus a threshold in one feedback loop; a chain would have to be wired by hand from many pieces (partial at best). |

### Partial: a chain gets part of it (inferred)

| Idea | Gap cell | Mechanism | What a chain covers, what is missing |
|---|---|---|---|
| **Thin film** | emergent at the medium stage | A draining soap film: thickness is advected, drains and evaporates; color comes from interference thickness. | `f_vf_fluid` and `f_vf_advect` move a field. Missing: the thickness-to-spectrum color map (`spectral_rainbow_colormap.md`; no jit.fx object does it) and the drain and burst dynamics. |
| **Sensor** | stateful camera stage | Full-well capacity with overflow bleed along the sensor (blooming) and lag. | `jit.fx.wake` (feedback with a convolution) and `blur` approximate persistence and bloom. Missing: a capacity limit with conservation, so overexposed charge spills to neighbors. |
| **E-paper** | stateful display stage | Bistable pigment particles with partial updates, so ghosts of earlier frames remain; a drive-time dial is the regime control. | `f_dynamics` (Slew, Gate, per-pixel temporal) plus a threshold gives a ghosting look. Missing: partial-update physics (bistable states, drive-time dependent switching). Least covered by any note. |
| **Defect events** | field to events (axis 11) | Compare frames of an `f_cgl` or `f_nematic` field and send a message on each defect birth and death, to drive audio or control. | `f_singularities` draws the defects as marks. Missing: matching defects between frames and a CPU readback path (precedent: `f_util_profile`). Notes: `point_readers_downstream.md`, `P-cores-sibling-reader`. |
| **Twin run** | determinism | Run two copies of a chaotic solver (`f_ks`) from a tiny perturbation and show where they diverge. | Two instances plus a difference blend. Missing: a "perturb" message on the solver. |
| **Afterimage** | percept, derived and stateful | Opponent-channel adaptation: Troxler fading of static content and complementary afterimages after a cut. | `jit.fx.slide` and `wake` are per-pixel temporal filters, and `f_dynamics` covers plain habituation (per `ideas/f_adapt.md`). Missing: the opponent-color part. Overlaps `f_adapt` and `glow_profile_and_afterimage.md`. |
| **Relight** | authored light on a plain texture | Treat luma as a height map and add a movable authored light. | `f_vf_fieldmap` (gradient) plus a shading blend, or `f_lens`'s emboss. Risk: reads as an emboss filter unless the light motion carries it (Matt's sensibility, `media_artifacts_map.md`). |
| **Heightfield view** | dimensionality (outside the axes) | Render a solver's scalar as a lit 3D landscape. | Max can do this natively (`jit.gl` objects); the f_ value would be a wrapper that follows the texture type. Feasibility in the pix chain is unknown. |

### Recipe: a chain probably does it; test before building (inferred)

| Idea | Gap cell | Mechanism | Chain to try |
|---|---|---|---|
| **Physarum** | emergent objects | Agents deposit and follow their own trail, forming networks. | `f_particles` in Ascend mode (it climbs a scalar's gradient), fed its own blurred density through a feedback loop. Untried. If it works, the idea becomes a mode or a recipe. |
| **Beat** | beats and heterodyne (`phenomena_survey.md`) | Two spatial frequencies multiplied give a visible difference pattern. | Two `f_quasi` or `f_wavetable` stripes through `f_blend` multiply. An `f_moire` concept is mentioned inside another note's entry in `ideas/INDEX.md` (no note of its own). |

### Already have notes (pointers)

- **`f_lc_panel`**: a picture drives a simulated liquid crystal layer seen through polarizers (display stage, derived and emergent). `ideas/f_lc_panel.md`.
- **`f_cymascope`**: the audio front end for `f_wave_field`; the solver is built, the front end is not started. `ideas/f_cymascope.md`.

## What already overlaps

Checked in `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md` (existing grades unchanged; no row there covers the new ideas): `conway` (Life only), `wake` and `slide` (per-pixel temporal), `tp.filter`, `tp.delay`, `blur`, `repos`, `cf.kuwahara`, `crt` and `vhs` (stock looks, out of scope). Checked in `docs/f-reference/module-inventory.md`: `f_gs`, `f_particles`, `f_dynamics`, `f_wave_field`, `f_convolve`, `f_phasemag`, `f_lens`, `f_vf_lk`, `f_vf_fluid`. Nothing found for: image-aperture propagation, spin-model processors, sandpiles, merging droplets, spectral-domain state, defect event output, per-pixel chaotic oscillators. `f_lfo` (stable, CPU `js`, 1x1 float32 texture plus float outlet; `docs/f-reference/f_lfo.md`, read 2026-12-15) is the nearest control module. Modules under `.specify/paused/` (`f_cmap`, `f_focus`, `f_apollonian`, `f_vf_chroma`) were left out of the analysis.

## Gates touched

`P-pattern-gen` (Developer, Frost, Sandpile, excitable media, Pendulum field: reopens "when Matt wants another generator"), `P-cores-sibling-reader` (Defect events), `G-cross-synth` (Spectral freeze, Propagate share the DFT machinery), `G-menu` (any built module needs a family). No gate is cleared or changed by this note.

## Open questions

1. Which ideas to split into their own notes first, and which to drop? (Matt keeps all for now.)
2. Two placement sources now exist and disagree: `ideas/axis_placements.md` (this session) and `.specify/axis_placements.toml` (2026-12-13, feeds `IDEA_MAP.html`). For example the toml puts `f_particles` as emergent and uses `signal-*` stage values; `axis_placements.md` calls it derived and uses one `signal` value. Which is the source going forward, and should one be reconciled into the other?
3. The two "recipe" ideas could be tested in Max in minutes. Matt's call whether to try them before anything is written.

## Sources

- Matt, chat 2026-12-15: the spitball rounds, the double-pendulum idea (from a video he watched; not named), the "keep everything" instruction and the chain-test bias.
- `ideas/axis_placements.md` (this session), `ideas/axes_of_investigation.md`, `ideas/phenomena_survey.md` (thin-film, chemical banding, sandpile and beat lines, read 2026-12-15). License: n/a (own notes).
- `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md` (read 2026-12-15, offline): overlap grades above. License: n/a (own notes).
- `docs/f-reference/module-inventory.md`, `docs/f-reference/f_particles.md`, `ideas/f_ca.md`, `ideas/f_excitable.md`, `ideas/f_caustic.md` headers and lines named above (read 2026-12-15).
- **Model memory, not checked:** Fresnel and Fraunhofer propagation by the angular-spectrum method, the Talbot effect, the Abelian sandpile and self-organized criticality, the Ising model, Troxler fading and opponent-process afterimages, binocular rivalry and dominance waves, Liesegang rings, the Eberhard effect, Physarum agent models, electrophoretic display ghosting, CCD blooming, the double-pendulum equations of motion, the flip-time map, Lyapunov exponents, coupled map lattices and chimera states. The mechanisms are described in this note's own words from recollection; none was looked up.
