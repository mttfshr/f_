# VisualPDE survey: what it holds, what overlaps f_, and a PDE menu section

_Status: 🔵 research note, not a spec. Written 2026-11-27 (Claude offline, docs only) from a read of
a local clone at `/Users/matt/Github/visual-pde` (the repo behind visualpde.com/explore) plus
`src/f_modules/menu.py`, `docs/f-reference/module-inventory.md`, `.specify/plan.md` and
`.specify/gates.md`. Nothing built, run or tried in Max. Items tagged **[inferred]** were worked
out, not observed. The clone was read in part: `README.md`, `llm-context/what-can-visualpde-solve.md`,
`llm-context/solver.md`, `species_config.js`, the top of `simulation_shaders.js`, the preset list in
`presets.js` and four presets (Gray-Scott, complex Ginzburg-Landau and the headers of two more).
`main.js` (14k lines) was not read._

## What VisualPDE is

- A Jekyll site. The engine is `sim/scripts/RD/`: `main.js` (UI and orchestration),
  `simulation_shaders.js` (GLSL assembled from the user's equation strings), `presets.js`
  (234 presets), `species_config.js` (channel packing).
- It solves `M du/dt = div(D grad u) + f` with up to 8 unknowns, in 1D or 2D. Species are packed four per
  RGBA texture (two textures at eight). Diffusion can be a full matrix (cross-diffusion), and `D` and
  `f` may depend on space, time and the unknowns.
- Numerics: finite differences, forward Euler by default, also Adams-Bashforth 2, midpoint and RK4. The
  doc says explicit stability needs `D dt / dx^2` small enough (it states the ratio the wrong way round
  in one sentence; the intent is clear). Boundaries: periodic, Dirichlet, Neumann, Robin, mixed, and
  implicit (level-set or image) domains.
- A preset is **data**: equation strings plus parameters. Gray-Scott is `reactionStr_1: u^2*v - (a+b)*u`,
  `reactionStr_2: -u^2*v + a*(1-v)`, diffusion 1 and 2, `a=0.037`, `b=0.06`, spatial step 3. Complex
  Ginzburg-Landau is two real species `u, v` (real and imaginary parts) with a rotation-matrix diffusion
  `[[D_r, -D_i],[D_i, D_r]]` and cubic reaction terms, `dt=0.001`. So a curated module needs only the
  reaction kernel, the diffusion constants and a parameter table taken from the presets.
- License: MIT for the software, CC-BY 4.0 for HTML and content (`LICENSE.md`). Using the equations and
  parameter regimes is fine; keep the credit in the doc and helpfile of any module that borrows a regime.

## Catalog (preset names, from `presets.js`; grouped by me)

| Family | Presets worth noting | f_ today |
|---|---|---|
| Turing / morphogenesis | GrayScott (+ Pearson classification, gliders, advecting, webcam, stochastic), Brusselator, GiererMeinhardt, Schnakenberg, chemicalBasisOfMorphogenesis, TuringNotEnough* | none |
| Excitable media | FitzHugh-Nagumo (Hopf, 3-species, spirals, heart, noisy), TuringWave*, bistable travelling waves | none |
| Amplitude / instability | swiftHohenberg (+ localised, heterogeneous, advected), complexGinzburgLandau, CoupledCGL, Sofya CGLE (chaos, fireflies, duck pinning), KuramotoSivashinsky (2D and 3D), lambdaOmega | `f_ks` (spectral); `f_cgl` specified, not built |
| Conserved / coarsening | CahnHilliard, CahnHilliardNonreciprocal, PeronaMalik | `f_vf_ch` |
| Waves | waveEquation (ICs, damped, 3D, 1D), plateEquation, stabilizedSchrodinger, KdV, ZKSoliton, nonlinear beams | `f_wave_field` (spectral) |
| Fluids and transport | NavierStokes, vorticity, shallow water, Burgers, advection | `f_vf_fluid`, `f_vf_lbm`, `f_vf_vorticity`, `f_vf_advect` |
| Ecology and epidemics | cyclic competition (RPSLS), Keller-Segel, Klausmeier, forest fires, mask and covid models | none; probably out of scope for a texture library [inferred] |
| Dynamical systems | Lorenz, Duffing, Van der Pol, synchroRotors | none (`ideas/entrainment.md` is nearby) |

## Where a PDE menu section lands

Matt's answers, 2026-11-27: a `PDE` section **means moving existing modules** into it, and the new
modules are **curated and named**, not one generic solver.

- **Candidates to move** (the move itself is a `G-menu` decision recorded here, not yet done):
  `f_ks` and `f_wc` from Patterns; `f_vf_ch` from ∇ Fields; `f_wave_field` from ∇ Fields. The last two
  carry vecfield outlets, so see the rule below before moving them.
- **Menu rule that bites:** in `menu.py`, a category whose label starts with a mark (a nabla, "Tensor")
  is colored by it and holds only that kind. A plain `PDE` label has no mark, so `V` modules may sit in
  it, and the tie-bar dots keep showing the kind (`menu.py` docstring, per the docs, not re-verified).
- **README Patches table:** category labels and membership must match it in the same order
  (`generate_menu.py --check`, `generate_launch.py`). A move is therefore menu.py plus README plus a
  regenerated `f_Launch`.
- **Not yet decided:** the label (`PDE`, `Pattern PDEs`, `Dynamics`), whether `f_wave_field` and
  `f_vf_ch` really belong there rather than staying with ∇ Fields, and whether Patterns keeps the
  non-PDE generators (Chladni, Grain, Masonry, Ngon, Quasi, Seeds, Stipple, Wavetable, Weave, LFO).

## Candidate named modules (all concept, none specified)

Order is my lean, by gap size and how well the state drives f_'s other families.

| Candidate | Source preset | State | Why it earns a place | Notes |
|---|---|---|---|---|
| `f_gs` (Gray-Scott) | GrayScott, Pearson regimes | 2 scalars | Spots, worms, gliders, mitosis: the most recognizable RD look; a regime menu (Pearson letters) replaces tuning `a`, `b` | Explicit stencil, many substeps per frame **[inferred]**; the hardest case for float32 stability is small `dt` at large `D` |
| `f_fhn` or `f_excitable` | FitzHugh-Nagumo, spirals | 2 scalars | Waves that annihilate and form spirals; reacts to an input texture as a stimulus (the Wilson-Cowan pulse inlet is the precedent) | Overlaps `f_wc` in character; decide whether `f_wc` stays a distinct form-constant module |
| `f_turing` | Brusselator, Gierer-Meinhardt, Schnakenberg | 2 scalars | One module with a kinetics menu for the classic activator-inhibitor family, since they share a stepper | A menu inside one named module is still "curated" |
| `f_sh` (Swift-Hohenberg) | swiftHohenberg, localised | 1 scalar | Stripes, hexagons, localized patterns; slow envelope under KS and CGL | Fourth-order: spectral like `f_ks`, so it could share `f_ks`'s stepper **[inferred]** |
| `f_cgl` | complexGinzburgLandau, Sofya presets | complex (2 scalars) | Already specified (`f_cgl.md`, spike merged); VisualPDE gives a verified rotation-matrix form and a regime table to cross-check the NumPy spike | The Sofya chaos preset is a ready regime to compare against |

Overlaps with `f_ks`, `f_wave_field` and `f_vf_ch` are by solver method: those three are spectral;
VisualPDE is real-space finite difference. Neither is better for every case: spectral handles the
stiff fourth-order terms (KS, SH, CH), explicit real-space handles reaction kinetics with
nonlinear, spatially varying terms. A real-space stepper for `f_gs` and `f_fhn` is a new solver
class in the library **[inferred]**; check `docs/max-reference/temporal_synthesis_architecture.md`
before scoping it.

## Outlets

`ideas/f_solver_outlets.md` applies. For RD modules: a look, one scalar per species (u and v are
useful as separate masks), a gradient vecfield only where exactness matters, and a hue-from-phase
look for CGL. A tensor outlet from an RD state is not obviously available; `f_nematic` is the
emergent tensor source.

## What VisualPDE does that f_ would not copy

- A typed-equation front end. It compiles user strings to GLSL at runtime; whether a `jit.gl.pix`
  codebox can be rebuilt from text in Max was not checked, and curated modules avoid the question.
- Arbitrary domains and boundary condition mixes, 1D plots, probes and kymographs. A texture library
  has a periodic or clamped grid; implicit domains might arrive as a mask inlet but are not scoped.
- Eight species and the ecology and epidemiology models.

## Open questions

1. Is a real-space explicit stepper at 256² (or the render size) affordable at the substep count
   Gray-Scott wants? Needs a bench, not an argument.
2. Float32 state, wrap versus clamp at edges (`G-edge-wrap` is the known hazard).
3. Do `f_wc` and `f_ks` keep their names and ids when moved, or do their menu labels change?
4. Which regime parameters are borrowed (credit needed) and which come from the NumPy spikes.
5. Does `f_vf_ch` belong in PDE or stay with the vecfield family?

## Gates touched

- `G-menu` (Matt's menu redesign): a PDE section means moving four existing modules; not done.
- `P-pattern-gen` (generators near `f_ks`): this note adds RD, excitable and Swift-Hohenberg
  candidates to the shortlist `f_cgl.md` parked. Exact tripwire text was truncated when read; not
  reconciled beyond that.
