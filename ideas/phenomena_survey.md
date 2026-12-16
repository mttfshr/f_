---
theme: simulation
status: research
checked: 2026-12-13
summary: Survey from memory of phenomena f_ could emulate beyond f_ks: waves, fluids, growth, defects, criticality, morphogenesis, chaotic circuits. Nothing looked up.
axes: n/a
---

# Phenomena survey: what else could f_ emulate or model?

_History: ⚪ concept only. Captured 2026-11-27 (Claude offline, docs only) from a
conversation with Matt that began with `f_ks` being a favorite for demo patches. Every
item is **from memory**: nothing here was looked up, prototyped or tried in Max, and
overlap with f_ was checked only against `docs/f-reference/module-inventory.md` as read
that day (not `docs/vsynth-reference/`; jit.fx was checked 2026-11-27, see "jit.fx check" below). Names are placeholders. Matt has
not decided on any of it; he plans follow-up questions._

Companion notes: [f_cgl.md](f_cgl.md) (the first candidate, with follow-up threads) and
`docs/f-reference/pattern_formation_orientation.md` (the field and its vocabulary).

## Per-idea notes

_Added 2026-12-15._ Each candidate below now links to its own note, so it shows on the idea map. This note stays the survey: the framing, the practical filter, the jit.fx and Vsynth checks, and the comparison across families. The per-idea notes hold only the survey's entry for that phenomenon plus a place to grow.

## What Matt asked for

Generators that make non-repeating shapes, textures or patterns that are not a
`jit.gl.bfg`-style noise generator. The reference point is `f_ks`: self-sustaining, no
fuss, one intuitive scale dial.

## The framing that came out of it

Interpretive, not sourced. Analog video synthesis on one end (signal flow: a few
generators patched together, structure comes from the patch, mostly pointwise in space);
nonlinear dynamical systems on the other (state evolution: a field with local coupling
that evolves under its own law, structure emerges). In between sits **feedback with a
spatial operator** (video feedback, `f_vf_advect`, `f_grain`'s feedback layer,
`f_vf_fluid`). Axes that separate the ends: composed vs. emergent, pointwise vs.
spatially coupled, a dial that changes an attribute vs. a dial that changes the regime,
a specific image vs. a statistical class of image, external clock vs. intrinsic time.
I recall Crutchfield's 1984 paper on video feedback making the link (not looked up).
A useful pairing: the dynamical field supplies the life, the synth-style modules (warp,
glow, streak, routing) decide how it is shaped.

## Practical filter for any candidate

- **Fits the GPU-pix chain:** a local stencil or a spectral step (the PDEs, coupled map
  lattices, sandpiles, the liquid-crystal and thin-film ideas).
- **Awkward:** anything needing scatter or agents (Physarum, boids, diffusion-limited
  aggregation). `f_caustic` accumulates splats; whether that generalizes is unchecked.

## Candidates

### Pattern-forming PDEs (the `f_ks` family)

- **Complex Ginzburg–Landau.** Captured in full in [f_cgl.md](f_cgl.md).
- **Excitable media (Barkley, FitzHugh–Nagumo).** Rotating, breaking, re-forming spirals;
  local stencil; dies out unless kicked. See [f_excitable.md](f_excitable.md) and [excitable_motion.md](excitable_motion.md).
- **Gray–Scott reaction–diffusion.** Spots, worms, mitosis; many regimes settle, so dials
  need curating; the most familiar look. Built as `f_gs`: [f_gs.md](f_gs.md).
- **Swift–Hohenberg.** Labyrinths, stripes, hexagons; mostly settles; the page-checked
  relation is that it yields Ginzburg–Landau near onset. See [f_swift.md](f_swift.md).
- **Cyclic cellular automata (rock-paper-scissors).** Spirals that never freeze; belongs
  as a rule in [f_ca.md](f_ca.md).
- **Nonlinear wave modes (sine-Gordon solitons, Gross–Pitaevskii vortices).** Modes of
  `f_wave_field`, not modules ([f_wave_field.md](f_wave_field.md)). The Wikipedia GL page lists Gross–Pitaevskii only as "See
  also", so no relation to GL is established here.

### Waves and interference

- **Faraday waves.** A vibrating surface forms squares, hexagons and sometimes
  quasi-crystalline standing patterns, driven at audio rate. Ties `f_chladni` to the audio
  side. (Overlap: `f_chladni` is a fixed modal figure; `f_wave_field` is linear and
  force-driven.) See [faraday_waves.md](faraday_waves.md).
- **Speckle.** Coherent-light interference; a non-repeating texture with its own
  statistics, a more physical alternative to noise. A mode of [propagate.md](propagate.md).
- **Moiré and Talbot carpets.** Emergent patterns from overlapping gratings or diffraction. See [moire_gratings.md](moire_gratings.md).
- **Quantum wavepackets and quantum-billiard scars.** Would reuse the spectral solver
  machinery. See [quantum_wavepackets.md](quantum_wavepackets.md).

### Fluids and thin layers

- **Thin-film interference (soap-bubble iridescence).** Thickness drains and flows; color
  follows. A flow field driving an optical effect. See [thin_film.md](thin_film.md).
- **Convection and interfacial instabilities.** Rayleigh–Bénard cells, Rayleigh–Taylor,
  Kelvin–Helmholtz; marbling and ink in water (mostly advection). See [convection_instabilities.md](convection_instabilities.md).
- **Ferrofluid spikes** (Rosensweig instability). See [ferrofluid_spikes.md](ferrofluid_spikes.md).

### Growth and aggregation

- **Dendrites and fractal growth.** Snowflakes (the Reiter model is a cellular
  automaton), diffusion-limited aggregation, viscous fingering, dielectric breakdown
  (lightning), frost. See [dendrites_fractal_growth.md](dendrites_fractal_growth.md) and [frost.md](frost.md).
- **Cracks and craquelure, mineral dendrites.** Network shapes that `f_ca`'s river rule
  only partly covers. See [cracks_craquelure.md](cracks_craquelure.md).

### Order, defects and coarsening

- **Nematic liquid crystals and active nematics.** Defects with winding ±1/2 self-propel
  and drift chaotically. The tensor format (`f_tensor_type.md`) stores angle-doubled
  orientation (cos 2θ, sin 2θ) per the inventory, which is how a nematic order parameter
  is represented, so an existing type could carry the state. **Inferred from the
  inventory description; not checked against the code or the type doc.** The most
  f_-specific idea here. Built as `f_nematic`: [f_nematic.md](f_nematic.md).
- **Soap-foam and grain-boundary coarsening (Potts model), spinodal decomposition.**
  `f_vf_ch` covers part of the latter. See [foam_coarsening.md](foam_coarsening.md).

### Criticality and discrete systems

- **Sandpiles and self-organized criticality.** Event-like, scale-free avalanches rather
  than flow. See [sandpile.md](sandpile.md).
- **Coupled map lattices.** Chaotic maps (such as the logistic map) coupled across a grid;
  defect chaos and spatiotemporal intermittency. One cheap pass per frame, a different feel
  from PDEs. See [coupled_map_lattices.md](coupled_map_lattices.md); related: [pendulum_field.md](pendulum_field.md).
- **Escape-time fractals animated (Julia, Newton).** `ideas/f_apollonian.md` already exists
  nearby. See [escape_time_animated.md](escape_time_animated.md).
- **Strange-attractor density plots (Clifford, de Jong).** Nonrepeating shapes by
  accumulation, not a field. See [strange_attractor_density.md](strange_attractor_density.md).

### Biology and morphogenesis

- **Turing patterns on growing domains, phyllotaxis, venation networks, animal coat
  patterns.** Phyllotaxis (Fibonacci spirals) is deterministic and nonrepeating. See [morphogenesis_growth.md](morphogenesis_growth.md) and [f_turing.md](f_turing.md).
- **Agent systems (Physarum, boids, ant trails).** The scatter problem above. See [physarum.md](physarum.md) and [agent_systems.md](agent_systems.md).
- **Lenia.** Probably not: creatures tend to die out or stay isolated (unverified). See [lenia.md](lenia.md).

### Nearer the analog end

- **Chaotic circuits (Chua's double scroll, Lorenz, Duffing) as modulation sources.**
  Analog circuits that are chaotic: a bridge between the two ends. The ceyron notes called
  Lorenz a stretch because it is not a field. See [chaotic_circuits.md](chaotic_circuits.md); related: [pendulum_lfo.md](pendulum_lfo.md).
- **Beats, heterodyne and aliasing** as phenomena in their own right. See [beat_heterodyne.md](beat_heterodyne.md).
- **Chemical banding.** Liesegang rings (diffusion plus precipitation), cyanotype and
  solarization-style development processes. See [developer_latent_image.md](developer_latent_image.md).

## Candidates Matt may want first (my read, not a decision)

1. Nematic or active-nematic textures, because the tensor-type infrastructure exists.
2. Faraday-style waves, because they tie to audio.
3. Coupled map lattices, as the cheapest very different dynamics.

After the complex Ginzburg–Landau note, which is the nearest relative of `f_ks`.

## jit.fx check (2026-11-27)

Source: `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, an offline read of the
installed Jitter Tools files, not a run in Max. By that read:

- **No jit.fx object is a pattern-forming solver.** `conway` is Life only: binary state from
  the input's luminance, merged with its own feedback (per `jit_fx_vs_ideas.md`). It does
  not cover cyclic CA, Ising, forest fire or the other items in this note.
- **One-slab feedback loops exist** (`slide`, `wake`, `conway`, all v8 wrappers around a
  `jit.gl.slab`). They are a precedent for a local-stencil feedback loop, the shape that
  excitable media or Gray–Scott would take. Whether any is a usable base is unchecked, and
  f_ builds its chains from `jit.gl.pix`, not v8 wrappers.
- **`ge.pattern` (Voronoi and Delaunay from the input image), `ge.flowfield`, `ge.randlines`**
  are derived generators. They touch the growth and network items (cracks, venation) only
  loosely; those objects were not read in detail.
- **Nothing covers** waves and interference (speckle, Faraday), thin-film iridescence,
  nematic or defect textures, sandpiles or coupled map lattices.
- The "nearer the analog end" items (beats, aliasing) are not in jit.fx either; jit.fx's
  analog-flavored objects are the stock looks (`crt`, `vhs`), covered in
  [media_artifacts_map.md](media_artifacts_map.md).

## Open items

- Overlap checks: jit.fx done 2026-11-27 (see above). **Vsynth overlap checked 2026-11-27** (Claude, offline: `docs/vsynth-reference/module-inventory.md`, plus `vs_chemical_osc.maxpat` and its help in the installed package; nothing run in Max). No Vsynth module is a PDE solver, a complex-field generator or a tensor source. Closest: `vs_chemical_osc` (named for the Belousov-Zhabotinsky reaction, but by its object list a feedback video loop: slide, hue+sat, blur x2, rota, luma_key, fixed_sine; the pix code was not read), `vs_feedback` / `vs_filter_temp` / `vs_frame_delay` (frame memory, no spatial dynamics), the WFG and `sources_*` family (authored, stateless), and the vector subsystem (audio-rate XY, not textures). Verdict: no overlap found; `vs_chemical_osc` is the one to look at next to any reaction-type generator, as a feedback-loop look rather than a solver. Per-candidate checks are still needed for each idea in this survey.
- Everything above is from memory; look up the equations or phenomena before specifying.
- No gates row was touched (grepped `.specify/gates.md` earlier in the session for `f_ks`,
  ceyron and `f_ca`; nothing for these ideas).

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

Survey of other phenomena f_ could emulate or
model beyond `f_ks` (waves and interference, fluids, growth, defects and coarsening, criticality,
morphogenesis, chaotic circuits), with the analog-video-to-dynamical-systems framing. All from
memory, 2026-11-27.
