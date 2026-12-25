# Pattern formation and spatiotemporal chaos: orientation for f_ generators

**Status:** Written 2026-11-27 (Claude offline, from general knowledge, for Matt). **Not verified.**
The only claims checked against a source are tagged **[page]**: the Wikipedia article
"Ginzburg–Landau equation", fetched 2026-11-27, which covers the GL equations, a few
exact solutions and the Benjamin–Feir threshold and little else. Everything else is
**[memory]**: standard textbook material recalled without a lookup, including the
reading list (titles and authors are reliable, years and journal details less so). Treat
equations as a guide to what to look up, not a spec. Vsynth overlap: see item 3 under Open verification items.

**Purpose:** say what field `f_ks`, `f_wc` and their neighbors belong to, so a new generator
idea can be placed on the map and the right literature found. Read this before scoping a
generator in this family; read `module-inventory.md` for what f_ already has.

## The field

**Pattern formation and spatiotemporal chaos in nonlinear dynamical systems**: nonlinear
dynamics, PDE theory and non-equilibrium physics. A spatially extended system (a field
on a grid) is pushed off a uniform state by an instability, a nonlinearity caps the
growth, and structure organizes itself. The generators here are concrete instances. Their
shared appeal for demos: no external forcing needed, a feature-size dial that comes
straight from the instability, and a "how wild" dial. [memory]

## Concepts to know

| Concept | One line | Where it shows up in f_ |
|---|---|---|
| Linear stability | Perturb the flat state with a Fourier mode; which wavelengths grow? | `f_ks`: growth below the band, decay above (rate k²(k²−1) per bin, from `f_ks` spec notes). Feature size = the fastest-growing mode |
| Bifurcation | What changes when a parameter crosses a threshold. Stationary → stripes. Oscillatory → waves | Complex vs real Ginzburg–Landau [page] |
| Amplitude (envelope) equation | Near onset the full system reduces to an equation for a slow envelope; Ginzburg–Landau is the universal one [page for the definition] | Built as `f_cgl` (2026-11-28) |
| Spatiotemporal chaos | Disorder in space as well as time; typically defects (spiral cores, dislocations) that nucleate and annihilate | `f_ks` |
| Reaction–diffusion | Local chemistry plus diffusion: Turing patterns, spots, worms, spirals | Not yet in f_ |
| Excitable media | A rest state, a threshold, a recovery period: waves that annihilate on collision and form spirals | `f_fn` (FitzHugh-Nagumo, built 2026-12-18) |
| Coupled oscillators | Many phase or amplitude oscillators with coupling (Kuramoto model; Stuart–Landau [page]); synchrony, chimera states | `ideas/entrainment.md`; see `f_cgl` thread 3 |
| Conserved dynamics | A quantity that only moves, never appears (Cahn–Hilliard): coarsening, not self-sustaining | `f_vf_ch` |
| Spectral / split-step methods | Linear part exact per Fourier bin, nonlinear part pointwise | `f_ks`, `f_vf_fluid`, `f_wave_field` |
| Stiffness | A high-order term forces a tiny explicit timestep | Why real-space KS was ruled out (`ideas/ceyron_simulation_scripts_notes.md`, finding 3) |

## How the family connects

- **Real GL** is the amplitude equation of a stationary bifurcation; **complex GL** of an
  oscillatory one. [page]
- **Swift–Hohenberg → GL:** the page says SH yields GL, so GL is the slow envelope of an
  SH-type stripe pattern near onset. [page]
- **Homogeneous GL = Stuart–Landau**, a single oscillator. [page]
- **KS as the phase-only limit of CGLE-type dynamics** (Kuramoto's derivation). [memory;
  the page does not mention it]
- **Cahn–Hilliard:** the conserved cousin; a separate branch from the instability family. [memory]

## Equations (for lookup; conventions vary, check a source before coding)

- Real GL [page]: `A_t = lap(A) + A − A|A|²`.
- Complex GL [page]: `A_t = (1 + iα) lap(A) + A − (1 + iβ) A|A|²`, α and β real.
- Kuramoto–Sivashinsky, the 2D form `f_ks` uses [memory, consistent with the f_ks spike
  notes]: `u_t = −lap(u) − lap²(u) − ½|grad u|²` (signs and scaling vary by source).
- Swift–Hohenberg [memory]: `u_t = r u − (1 + lap)² u − u³` (one common form).
- Gray–Scott [memory]: `u_t = Du lap(u) − u v² + F (1 − u)`, `v_t = Dv lap(v) + u v² − (F + k) v`.
- Cahn–Hilliard [memory]: `c_t = lap(c³ − c − ε² lap(c))`.
- Kuramoto model [memory]: `dθ_i/dt = ω_i + (K/N) Σ_j sin(θ_j − θ_i)`.

## Where the shipped f_ modules sit

| Module | Underlying equation or idea | Self-sustaining? |
|---|---|---|
| `f_ks` | Kuramoto–Sivashinsky | Yes, chaotic, no forcing |
| `f_faraday` | Swift–Hohenberg type, pitch-scaled (Faraday waves) | No, stands only while driven (Loudness above 0.2) |
| `f_soap` | Flow driven by the film's own thickness, with draining and feed | Yes, while Weight and Feed are above 0 |
| `f_wc` | Wilson–Cowan neural field (excitatory/inhibitory populations) | Yes, kept alive by a pulse |
| `f_wave_field` | Linear wave / plate equation with dispersion | No, needs a strike or force |
| `f_vf_ch` | Cahn–Hilliard phase field | Coarsens; no, unless fed |
| `f_vf_fluid` | Incompressible flow (spectral) | Coasts down at the drag rate |
| `f_vf_lbm` | Lattice Boltzmann channel flow (a Navier–Stokes solver) | Yes, a steady wind sheds a wake |
| `f_chladni` | Plate eigenmodes (Bessel) | No, a fixed figure |
| `f_quasi` | Sum of plane waves, not a PDE | Never repeats, not chaotic |

(Equations per `docs/f-reference/module-inventory.md`, not rechecked against the code.)

## Candidates, by closeness to `f_ks`

_Update 2026-12-15 (Claude, offline, from `module-inventory.md`): this list predates the builds. `f_cgl`, `f_nematic` and `f_gs` (Gray-Scott) are built; `f_excitable` and `f_turing` are served by the same stepper but not built. Entries below are history, not open candidates, unless a gate says otherwise._

See `ideas/f_cgl.md` (complex GL, with eight follow-up threads) and its parked list
(excitable media, Gray–Scott, Swift–Hohenberg, cyclic CA, nonlinear wave modes,
attractor plots).

## Where to read

All [memory]; verify titles and years before citing.

- **Cross & Hohenberg, "Pattern formation outside of equilibrium" (Rev. Mod. Phys., 1993).**
  The standard survey; the Wikipedia page cites it. Best single orientation, dense.
- **Cross & Greenside, *Pattern Formation and Dynamics in Nonequilibrium Systems* (2009).**
  Textbook version; also cited on the page.
- **Aranson & Kramer, "The world of the complex Ginzburg–Landau equation" (Rev. Mod. Phys.,
  about 2002).** The review that should settle the regime questions in `f_cgl.md`.
- **Strogatz, *Nonlinear Dynamics and Chaos*.** Gentler. Bifurcations and oscillators, not the PDE part.
- **Kuramoto, *Chemical Oscillations, Waves, and Turbulence* (1984).** The source for the KS derivation.

## Open verification items

1. Compare the regime list and the "KS is the phase limit of CGLE" claim with Aranson &
   Kramer, or with a NumPy run over (c1, c3). Both are tracked in `ideas/f_cgl.md`. Partly DONE 2026-11-27 (Claude offline, NumPy, not Matt live): the spike in `ideas/f_cgl_spike.py` confirmed the regimes and the KS link to 10 to 20 percent at five points; see "Spike result" in `ideas/f_cgl.md`. The Aranson and Kramer comparison is still open.
2. Check the equation forms above against a source before any spec cites them.
3. DONE 2026-11-27. **Vsynth overlap checked 2026-11-27** (Claude, offline: `docs/vsynth-reference/module-inventory.md`, plus `vs_chemical_osc.maxpat` and its help in the installed package; nothing run in Max). No Vsynth module is a PDE solver, a complex-field generator or a tensor source. Closest: `vs_chemical_osc` (named for the Belousov-Zhabotinsky reaction, but by its object list a feedback video loop: slide, hue+sat, blur x2, rota, luma_key, fixed_sine; the pix code was not read), `vs_feedback` / `vs_filter_temp` / `vs_frame_delay` (frame memory, no spatial dynamics), the WFG and `sources_*` family (authored, stateless), and the vector subsystem (audio-rate XY, not textures). Verdict: no overlap found; `vs_chemical_osc` is the one to look at next to any reaction-type generator, as a feedback-loop look rather than a solver.
