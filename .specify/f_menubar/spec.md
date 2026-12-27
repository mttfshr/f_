# Feature Specification: `f_menubar` (horizontal module menu)

**Created**: 2026-12-26
**Status**: Reviewed by Matt 2026-12-26 ("this is great", with the Ginzburg-Landau rename and the ports on the hover line, both done). First version built 2026-12-26 (`build/generate_menubar.py`, `src/f_menubar/bar.py`, `package/javascript/f_menubar.js`); all nine checks of `scratch/f_menubar/f_menubar_test.maxpat` passed (Matt, live, 2026-12-26), after a fix to the resize step (`a2f22449`). The open questions below stand at the draft's own answers unless Matt changes them: Marks stays under Generate, Time stays, the four menu names stay, the README keeps today's 13 categories while both menus exist, `T` sections keep pipeline order.
**Agreed in chat (Matt, 2026-12-26):** a horizontal bar with dropdown menus, and several columns of sections inside each menu. **Not yet agreed:** everything below, including the names and placements.

## How to mark it up

Write in the **Move to** column of the placement tables (a section name, or anything else), rename headings in place, and answer the questions under Open questions. A blank cell means the placement is fine.

## Drawing

![The menu bar closed, then each of the four menus open with its sections as columns](menubar.svg)

A layout sketch, not a mock of exact sizes or fonts. It shows the placements in the tables below as of 2026-12-26, and is redrawn after markup.

## User stories

### 1. Add a module from a bar (P1)

Open a menu, see all its sections side by side, click a module, and it is placed in the patch.

- **Given** a closed bar, **when** a heading is clicked, **then** that menu opens with every section visible at once.
- **Given** an open menu, **when** a module is clicked, **then** it is added as `f_modules` adds it today and the menu closes.

**Verify**: manual: add one module from each menu, in locked and presentation modes.

### 2. Find a module by where it lives (P1)

- **Given** a module added to the library, **when** the menu is rebuilt, **then** no section moves to another column.
- **Given** a menu opened twice, **then** every name is in the same place.

**Verify**: manual: add a test entry, rebuild, compare.

### 3. Find a module by what it does (P2)

- **Given** the search box, **when** "reaction diffusion" is typed, **then** Gray-Scott is offered.
- **Given** a search result, **then** its menu and section are shown.

**Verify**: none yet.

### 4. Read what a module does before adding it (P3)

- **Given** an open menu, **when** the pointer rests on a name, **then** its vecfield and tensor ports and its README description show along the bottom.
- **Given** the pointer leaves the name, **then** the description clears.

**Verify**: manual: hover in Max.

## Requirements

- **FR-001**: The closed bar holds the `f_` mark, four menu headings and the search box, about 30 px tall.
- **FR-002**: Each menu shows its sections as headed columns; a section never splits across menus.
- **FR-003**: Every module in today's menu appears exactly once. No cross-listing.
- **FR-004**: Names are alphabetical within a section, except that Tensor sections may keep pipeline order.
- **FR-005**: Color appears on section headings only: cyan for vecfield, amber for tensor.
- **FR-006**: `f_menubar` is a new bpatcher. `f_modules` stays until Matt retires it.
- **FR-007**: The open menu closes on a second click of its heading, on choosing a module, and when the pointer leaves (outside-click detection is assumed not possible; not tested).
- **FR-008**: The placements come from one data file and a build check fails on a missing or doubled module.
- **FR-009**: The hover line starts with the module's vector and tensor ports, then its description: `∇ in`, `∇ out`, `∇ in/out`, `T in`, `T out`, `T in/out`, cyan for `∇` and amber for `T`. A module with neither shows the description alone. The tag is kept as data, not typed into the README's 110 characters. The footer shows the module's thumbnail beside the name and ports, with the description under them (Matt, 2026-12-27; looks good, Matt, live, 2026-12-27).

## Success criteria

1. Any module is at most two clicks away (heading, name).
2. Every menu is fully visible without scrolling on the laptop screen.
3. After a week of use, Matt can go to the right menu first for the modules he uses (his judgment).

## Edge cases

- The bar near the right or bottom edge of a window: an open menu may be cut off.
- Modules already under the bar: the open menu must draw in front of them.
- Saving while a menu is open must not leave the bar saved at its open size.
- Two copies of the bar in one patch.

## Resizing to open a menu

A custom-drawn box cannot draw outside its own edges, so the script enlarges its own bpatcher while a menu is open. The library already does this: the collapsible drawing under module panels (`package/javascript/f_panel_graph.js`, `panel_graph` in `build/spec.md`) sets the bpatcher's height, in patching and presentation views (Matt, 2026-12-26: "we are already enlarging some bpatchers"). The bar keeps one width, so only its height changes. No separate resize test is needed.

What the drawing does not cover, to check in the first build:

- **In front:** the open menu must draw over modules below it (`bringtofront`, as `f_addmod.js` does for a new module; the drawing script does not call it).
- **Closing:** when the pointer leaves, or after a module is chosen.
- **Saved closed:** the drawing keeps its open state with the parent patch on purpose; the bar must load closed.

## Placement (94 modules, 20 sections)

Rule used: **menus answer "what am I doing?", sections answer "what will I get?"** Generate 29, Fields 31, Image 24, Utility 10.

"Ports" lists vecfield (∇) and tensor (T) inlets and outlets, optional ones included; blank means neither. It was entered by hand from the module inventory and is not checked against the patchers or in Max. Ginzburg-Landau is the new name for Complex Ginzburg-Landau (Matt, 2026-12-26). "Today" is the current `f_modules` category. Descriptions are the README's; ⚠ means unfinished, unverified or undocumented there.


### Generate (29)

Makes a picture with nothing patched in (inputs, where it has them, are optional).


#### Growth (9)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Branch | ∇ out | A tree that grows toward light and lets go; drag or cut it; tips, flow and flash drive other modules | Solvers |  | |
| Crack | ∇ out | A drying film that cracks and heals; two fields and a flash from its cracks drive other modules | Solvers |  | |
| FitzHugh-Nagumo |  | FitzHugh-Nagumo excitable medium: motion or brightness in a picture launches waves that collide and curl | Solvers |  | |
| Ginzburg-Landau | ∇ out | Complex Ginzburg-Landau generator: self-sustaining color spirals and defects, vecfield outlet | Solvers |  | |
| Gray-Scott | ∇ out | Gray-Scott reaction-diffusion: gliders, mazes, worms, dividing spots and chaos, blendable | Solvers |  | |
| Kuramoto-Sivashinsky |  | Kuramoto-Sivashinsky generator: a self-sustaining chaotic pattern, solved on the GPU | Solvers |  | |
| Rayleigh-Taylor | ∇ out | Rayleigh-Taylor and Saffman-Taylor fingers: a fluid or your picture curls and falls, or branches outward | Solvers |  | |
| Rivalry |  | Two pictures compete in patches and waves; modes: Seamless (no hard edges), Frequency (bin by bin) | Solvers | Takes two pictures (optional). Or Image › Combine? | |
| Wilson-Cowan |  | Wilson-Cowan form-constant generator: fixed 1024² solver, retinal map; a texture pulses it | Solvers |  | |


#### Waves & flows (4)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Faraday | ∇ out | Standing waves on a shaken liquid, played by pitch and loudness: stripes, squares, dots; slope vecfield out | ∇ Fields | Also puts out a slope field. | |
| Pendulum Field |  | A double pendulum in every pixel: smooth angles break into chaos; coupling and sync dials | Solvers |  | |
| Soap | ∇ in/out | Draining soap film to pop, push, tilt and mask; color from thickness; thickness and flow vecfield out | Solvers |  | |
| Wave Field | ∇ out | Spectral wave field: held outline strike, LFO inlet, tunable dispersion; luma and gradient out | Solvers |  | |


#### Cells (5)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Bitfield |  | Integer formulas per cell (bytebeat idea), from a menu or typed; a texture can shift time | Cells |  | |
| Cell Grid |  | Grid automata: Life family, Ising spins and forest fire, with a fading trail on a second outlet | Cells |  | |
| Rule Row |  | One-row automata: a rule number draws a scrolling history, rule changes stay as bands | Cells |  | |
| Sandpile | ∇ in | Sandpile avalanches; textures shape where grains fall and pile, a vecfield pushes them | Cells |  | |
| Substitution |  | Substitution tiles: one byte is the rule, expanding at every level and drifting | Cells |  | |


#### Geometry (5)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Chladni | ∇ out | Chladni plate figures (Bessel-style modes) played by note and amp, with a vecfield outlet | Patterns |  | |
| Masonry |  | Parametric masonry texture -- courses, bond, mortar, drift, color | Discrete Items |  | |
| Quasi | ∇ out | Shepard-zoom quasicrystal generator: endless zoom, banded pattern; gradient vecfield and potential outlets | Patterns |  | |
| Wavetable |  | Texture-table waveform generator: scan, blend, additive, FM/PM/PWM; Accumulate: per-pixel phase | Patterns | Scans a table texture. Geometry is a loose fit. | |
| Weave |  | Parametric distance-field line texture with per-line phase variation; optional across and along inlets | Discrete Items |  | |


#### Marks (6)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Grain |  | Stochastic grain field with per-grain displacement and luma gating | Discrete Items |  | |
| Jam | ∇ in | Discs that collide, jam and slip, pushed by a vecfield; outputs their centers for other modules | Discrete Items |  | |
| Particles | ∇ in | Particles pushed by a vecfield or a scalar's slope, drawn as density; seen live 2026-11-29 | Discrete Items | Source picture optional; needs a field to move. | |
| Seeds | ∇ in | Discrete mark placement and orientation from a vecfield and shape tex -- Voronoi-style seeds with overlap | Discrete Items | Needs a vecfield and a shape, so it breaks the Generate rule. | |
| Stamp | ∇ in/out | Gated stamp: a texture and a held press give ink and an impulse vecfield (radial, swirl or masked inlet) | Adapters | Needs a stamp texture; same problem as Seeds. | |
| Stipple | T in | Stipple grain, alone or from a picture; it can follow the lines of a tensor | Discrete Items |  | |


### Fields (31)

Anything whose point is a vecfield or a tensor.


#### ∇ Make (7)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Fieldmap | ∇ out | Scalar texture to vecfield via central difference gradient -- primary source: jit.gl.bfg | ∇ Fields |  | |
| Flow | ∇ out | Texture-driven direction field -- the red channel sets the flow angle; feeds any vecfield consumer | ∇ Fields |  | |
| Lattice Boltzmann | ∇ out | Lattice Boltzmann channel flow around a mask-shaped obstacle; velocity vecfield out | Solvers | Takes a mask, makes a flow. | |
| Lucas Kanade | ∇ out | Lucas-Kanade optical flow from source motion -- confidence-gated, with aperture-problem fill; two outlets | ∇ Fields |  | |
| Repulse | ∇ out | Texture-driven repulsion vecfield -- 16-sample ring accumulation, luma threshold, four accumulation modes | ∇ Fields |  | |
| Vortex | ∇ out | Single fixed-point vortex field -- convergence, curl, position, 4 mod inlets | ∇ Fields |  | |
| Vortex Multi | ∇ out | Three-site additive vortex field -- per-site position/conv/curl, 4 global mod inlets | ∇ Fields |  | |


#### ∇ Change (5)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Cahn-Hilliard | ∇ in/out | Blends two velocity vecfields (two Fluids) via a Cahn-Hilliard phase field; blended vecfield and phase out | Solvers | Blends two velocity fields. Was in Solvers. | |
| Fluid | ∇ in/out | Incompressible-flow solver -- force vecfield in, evolving velocity field out; feed it to advect / warp / glow | Solvers | Takes a force field. Could read as ∇ Make. | |
| Potential | ∇ in | Scalar potential-field integrator -- accumulates vecfield magnitude over time; feeds f_weave's scalar inlets | ∇ Effects | Field in, number per pixel out. Change is a loose fit. | |
| Split | ∇ in | Splits an f_vecfield's X/Y channels to two separate grayscale outlets, unipolar or bipolar | Adapters | Field in, two gray textures out. Same. | |
| Vorticity | ∇ in/out | Vorticity confinement ("curl amp"): adds back the fine swirl a vecfield's curl implies; shows via f_vf_advect | ∇ Fields |  | |


#### ∇ Draw (8)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Advect | ∇ in/out | Temporal fluid advection via f_vecfield -- accumulates flow across frames; decay >1.0 is excitable | ∇ Effects |  | |
| Caustic | ∇ in | Optical caustic -- GPU forward scatter forming folded sheets; composited / isolated outlets | ∇ Effects |  | |
| Chroma | ∇ in | ⚠ Paused. Vecfield-driven chromatic aberration -- rainbow streak along the field; composite / isolated outlets | ∇ Effects |  | |
| Glow | ∇ in | Bloom along a vecfield's local direction -- halos, trails, feathered edges; composite / glow-layer outlets | ∇ Effects |  | |
| Prism | ∇ in/out | Vecfield-driven prism separation -- brightness-gated RGB displacement; composite, isolated, vecfield outlets | ∇ Effects |  | |
| Resonate | ∇ in | Resonant filter along a vecfield: edges shed fading ripples; composite / signed-layer outlets | ∇ Effects |  | |
| Streak | ∇ in | Directional blur via f_vecfield -- accumulates along streamlines; composite / isolated streak outlets | ∇ Effects |  | |
| Warp | ∇ in | Bends a source texture by a vecfield, one offset read per pixel -- the plainest field distortion | ∇ Effects |  | |


#### T Make (4)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Tensormap | T out | Structure tensor: raw tensor (outlet 0), packed direction/trace/coherence (outlet 1) | Tensor |  | |
| Strain | ∇ in · T out | Vecfield to tensor: draw where a flow stretches or squeezes; spreading and spin outlets | Tensor |  | |
| Author | T out | Line field set by hand, for Hatch and Glyph: an angle plus up to four draggable points that bend it | Tensor |  | |
| Nematic | T out | Active-nematic demo source, no input: raw, packed and schlieren tensor-field outlets | Solvers | A simulation, placed by what it puts out. | |


#### T Change (4)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Tensor Blend | T in/out | Blends two line fields: fill gaps, add, borrow direction, or turn one's lines by the other's | Tensor |  | |
| Smooth | T in/out | ⚠ Unverified. One-pole temporal tensor smoother (inertia) — stabilizes structure-tensor fields across frames | Tensor |  | |
| Sharpen | T in/out | ⚠ Unverified. Eigengap exaggerator/relaxer: contrast dial on anisotropy; axis untouched, trace fixed | Tensor |  | |
| Axis Flow | T in · ∇ out | Tensor map axis to a seam-free vecfield: flow along or across image edges | Tensor |  | |


#### T Draw (3)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Aniso Blur | T in | ⚠ Unverified. Structure-aligned smoother: blurs along the tensor axis, isotropic fallback where no direction | Tensor |  | |
| Glyph | T in | ⚠ Unverified. Tensor glyph view: one oriented ellipse per cell from the raw tensor (also the debug tool) | Tensor |  | |
| Hatch | T in | Streamline (LIC) renderer: strokes follow the tensor axis; optional texture inlet for the marks | Tensor |  | |


### Image (24)

Takes a picture and changes it.


#### Warp (8)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Droste |  | Log-polar spiral transform -- Droste / Escher-style recursive zoom | Space & Optics |  | |
| Lens |  | Filmic lens -- aberration, distortion, transmission, ghost images, halation, spatial modulation | Space & Optics |  | |
| Mobius |  | Mobius transformation UV-space processor | Space & Optics |  | |
| Ngon |  | Kaleidoscope fold of the input into a regular polygon, with live mirror count, rotation and scale | Space & Optics |  | |
| Poincare |  | Poincare disk tiling: folds a texture into a hyperbolic {p,q} tiling, Whole or Sliver, with a camera | Space & Optics |  | |
| Rain | ∇ out | Rain on glass over your picture: drops join, run and bend it; landings and two fields drive others | Space & Optics | A simulation over your picture; Warp is a loose fit. | |
| SIRDS |  | Single Image Random Dot Stereogram -- real-time strips; a depth texture displaces a repeating pattern | Space & Optics | Stereogram, not really a warp. | |
| Stereo |  | Stereographic projection display layer | Space & Optics |  | |


#### Filter (4)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Convolve |  | Convolve a texture with an IR texture: each bright feature becomes a copy of it (soft, 256 grid) | Space & Optics |  | |
| Crossover |  | Splits an image by spatial frequency into low, mid and high bands; band gains, Split sum or EQ mix, Norm | Color / Tone |  | |
| Dynamics |  | Per-pixel dynamics in ms: slew, gate, peak hold, compressor with sidechain inlet; temporal | Color / Tone |  | |
| Phase Mag |  | Magnitude of A with phase of B: B's layout, A's grain (gray, soft 256 grid) | Space & Optics |  | |


#### Time (2)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Slip |  | A picture whose rows lose their lock and catch it again: hit it, detune it, or let it bend itself | Space & Optics |  | |
| Timemap |  | Per-pixel frame delay: slit scan and time displacement up to 120 frames back | Space & Optics |  | |


#### Color (4)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Channel Grader |  | Per-channel color grading | Color / Tone |  | |
| Hue Processor |  | Hue-selective processing | Color / Tone |  | |
| Luma Processor |  | Luminance-selective processing | Color / Tone |  | |
| Tone Curve |  | Lifts or lowers shadows, mids and highlights separately, with movable crossovers; not a curve editor | Color / Tone |  | |


#### Combine (2)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Blend |  | ⚠ Unverified. Blend modes the Vsynth mixer lacks (overlay, vivid / linear light, HSL, divide); not seen in Max | Color / Tone |  | |
| Splitscreen |  | Splits the frame into up to four regions, one texture each; rect, angled, ring, spiral or stripes; mask out | Color / Tone |  | |


#### Print (4)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Engrave | ∇ in | Engraving of a picture: lines, dashes and dots that define its tone areas | Print |  | |
| Erode | ∇ in | Ink that pools like a wash: a terrain and a vecfield steer water that lifts and drops a picture's pigment | Print |  | |
| Halftone |  | Tone to dots, lines or dithers at a fixed angle per plate; plates also out one by one, gray or color | Print |  | |
| Separate |  | Splits an image into up to three spot-color plates of additive HSL inks, plus their composite | Print |  | |


### Utility (10)

Control, routing, measurement and audio.


#### Control (3)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| LFO |  | CPU LFO: a float and a 1x1 texture out; 5 shapes, skew, steps, window, curve, Hz rate; display | Utility |  | |
| Pendulum LFO |  | Double-pendulum control source: color and gray 1x1 textures, a list; energy, speed, display | Utility |  | |
| Vary |  | Control utility -- varies named control values per destination (amount, chance, groups, wobble) | Utility |  | |


#### Routing & measure (4)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Matrix 2 |  | ⚠ Draft. Modulation routing matrix (2 sources): textures in, scalar per-param routing messages out | Utility |  | |
| Profile |  | CPU-side dual-axis luminance profiler -- outputs row/column profile textures for modulation | Utility |  | |
| Singularities | ∇ in | Marks swirl centers of a vecfield with dots and counts them as control signals; count seen live once only | Adapters | Also draws marks. | |
| Tex Router |  | 4x4 texture routing matrix with preset system | Utility |  | |


#### Audio (3)

| Module | Ports | What it does | Today | Question | Move to |
|---|---|---|---|---|---|
| Decorrelate |  | ⚠ De-correlating modulation processor (audio in → out, pfft~); rebuilt 2026-11-16, not yet heard | Audio |  | |
| Purr |  | ⚠ Cat-purr generator with a breath phase out (audio, gen~); built 2026-11-16, not yet heard | Audio |  | |
| Ripple |  | ⚠ De-correlating ripple stimulus generator (audio, gen~); rebuilt 2026-11-16, not yet heard in Max | Audio |  | |


## Not placed

Not in today's menu, and left out here: `f_search` (would become the bar's search box), `f_cmap` (paused), `f_chladni_audio` (unverified audio companion, no bpatcher), `f_modules` (the old menu).

## Open questions

1. **Marks.** Under Generate, its own menu, or split between Generate and Image? Seeds and Stamp need inputs.
2. **Time** has only two modules. Keep it, or fold into Warp or Filter?
3. **Menu names.** Generate, Fields, Image, Utility: right words?
4. **README and launcher.** The menu build requires the README groups to match the menu categories. With 20 sections that would mean 20 launcher tabs. Options: the README follows the four menus with sections as subheadings (needs a change to the README reader), follows the 20 sections as they are, or keeps today's 13 while both menus exist (Claude's pick until `f_modules` is retired).
5. **`T` sections.** Keep pipeline order, or alphabetical like the rest?

**Added 2026-12-26 (Matt):** `f_Launch` is grouped like the bar (four tabs, the sections as headings), so question 4 is settled for the launcher. The README keeps its 13 categories for `f_modules`.

## Out of scope

Recipes, favorites or recent modules, patching modules together, changing `f_modules`.

## Sources

- `.specify/f_modules_menu/spec.md` (the 2026-10-22 redesign: custom sheet dropped for size and dot noise; no cross-listing). Took: ideas.
- `docs/f-reference/module-inventory.md` and the README Patches table, read 2026-12-26. Not checked in Max. Took: module descriptions and ports.
- v8ui reference (Cycling '74), https://docs.cycling74.com/reference/v8ui, search result only, 2026-12-26. Took: nothing beyond that it draws custom UI.
- umenu reference (Cycling '74), https://docs.cycling74.com/reference/umenu/, search result only, 2026-12-26. Took: nothing.
- Menu bar with multi-column dropdowns: a common UI pattern, from model memory, not checked.
