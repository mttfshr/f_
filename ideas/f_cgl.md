# f_cgl — complex Ginzburg–Landau generator (working name)

_Status: ⚪ concept only. Captured 2026-11-27 (Claude offline, docs only) after Matt
named `f_ks` as a favorite for demo patches and asked what else is like it. Not specced,
not prototyped, not tried in Max. Everything below about solver behavior is inferred
from the equation and from the `f_ks` spike, not observed._

## Why this one

`f_ks` works for demos because it is self-sustaining (no forcing), never settles, and has
one intuitive scale dial. The complex Ginzburg–Landau equation (CGLE) is its parent:
Kuramoto derived KS as the phase-only limit of CGLE-type dynamics. So it is the nearest
relative that looks different, not a rerun of KS.

    dA/dt = A + (1 + i c1) lap(A) - (1 + i c3) |A|^2 A      (A complex)

**Checked 2026-11-27 against the Wikipedia page "Ginzburg–Landau equation" (Claude
offline, via a fetch subagent; not Matt live, not run).** The equation above matches the
page with `c1` = its alpha and `c3` = its beta. The page also gives the Benjamin–Feir
threshold for a traveling plane wave, k^2 > (1 + alpha beta) / (2 beta^2 + alpha beta + 3),
which agrees with the 1 + c1 c3 < 0 line below at k = 0. **The page does not mention**
spirals, defect or phase turbulence, Nozaki–Bekki holes, or any Kuramoto–Sivashinsky
phase limit. Those, and the "parent of KS" claim, are from memory and still unverified;
the regime list below is likewise unverified. Page content is listed in "From the page".

Regimes (from memory, not on that page), set mostly by `c1` and `c3`:

- **Frozen or slowly rotating spirals** (small |c1 c3|, stable side).
- **Defect turbulence**: spiral cores nucleate and annihilate forever. The most
  "alive" regime, and the one never-settles demos want.
- **Phase turbulence** (past the Benjamin–Feir line, 1 + c1 c3 < 0): smooth amplitude,
  chaotic phase. The most KS-like look.

## From the page (2026-11-27)

- **Real GL**, `A_t = lap(A) + A - A|A|^2`: one dial-free case for a stationary
  bifurcation. Steady solutions: plane waves `sqrt(1 - k^2) e^{ikx}` for |k| < 1
  (Eckhaus-unstable for k^2 > 1/3) and a tanh front, `tanh(x / sqrt2)`, against an
  absorbing wall.
- **Complex GL** (oscillatory bifurcation): the equation above. Traveling waves
  `sqrt(1 - k^2) e^{i(kx - w t)}` with `w = beta + (alpha - beta) k^2`, group velocity
  `2 (alpha - beta) k`.
- **Hocking–Stewartson pulse:** a localized 1D `sech`-shaped pulse with a phase chirp
  (exact solution, constants fixed by alpha and beta).
- **Amplitude and phase form:** with A = R e^{i Theta} the page writes separate R and
  Theta equations. That is the same split a hue-and-luma output would use.
- **Limits and relatives:** homogeneous (no space) reduces to the Stuart–Landau
  oscillator; Swift–Hohenberg is said to yield GL (so SH is the parent near onset, GL
  the slow envelope); Davey–Stewartson and Gross–Pitaevskii are only in "See also".
- No numerics, no figures. The page is theory only, so it says nothing about what the
  equation looks like on screen.

## What it adds over what f_ has

- **A different look from `f_ks`.** Spiral waves and point defects, not worm-like cells.
- **A natural color output.** Phase to hue, amplitude to luma. `f_ks` is luma only.
- **Two coupled outputs for free** (phase, amplitude), the way `f_chladni` and `f_quasi`
  offer extra outlets.

Overlap check (`docs/f-reference/module-inventory.md`): nothing in f_ is a
complex-field oscillator medium. `f_wc` is a neural-field labyrinth (real, driven by a
pulse); `f_wave_field` is linear and driven; `f_ks` is real-valued. Vsynth: **Vsynth overlap checked 2026-11-27** (Claude, offline: `docs/vsynth-reference/module-inventory.md`, plus `vs_chemical_osc.maxpat` and its help in the installed package; nothing run in Max). No Vsynth module is a PDE solver, a complex-field generator or a tensor source. Closest: `vs_chemical_osc` (named for the Belousov-Zhabotinsky reaction, but by its object list a feedback video loop: slide, hue+sat, blur x2, rota, luma_key, fixed_sine; the pix code was not read), `vs_feedback` / `vs_filter_temp` / `vs_frame_delay` (frame memory, no spatial dynamics), the WFG and `sources_*` family (authored, stateless), and the vector subsystem (audio-rate XY, not textures). Verdict: no overlap found; `vs_chemical_osc` is the one to look at next to any reaction-type generator, as a feedback-loop look rather than a solver. **jit.fx checked 2026-11-27** (`jit_fx.md` and
`jit_fx_vs_ideas.md`, an offline read, not a run in Max): no jit.fx object is a PDE solver
or a complex-field generator. `conway` (Life only), `wake` and `slide` are one-slab
feedback loops, and `cf.kuwahara` contains a structure-tensor pass; none is relevant to CGL.

## Solver shape (inferred)

- Split-step spectral, same stage shape as `f_ks` (`ideas/ceyron_simulation_scripts_notes.md`
  finding 3 and its 2026-10-12 spike): the linear part, `A + (1 + i c1) lap(A)`, is
  exactly integrable per Fourier bin; the cubic term is explicit or pointwise in real
  space. One step per frame, no substeps. CGLE's linear part is not stiff the way
  KS's biharmonic is, so a real-space stencil may also work (unmeasured).
- **Open: does the existing DFT chain take a complex field?** `f_ks` transforms one real
  channel; `f_vf_fluid` transforms two (a vecfield). Treating A as RG may map onto the
  fluid chain, but it needs a complex-in, complex-out transform, not two independent
  real ones. Check `docs/f-reference/f_vf_fluid.md` first.
- Mean mode: `f_ks` needed k=0 zeroed. CGLE does not obviously need it (the cubic term
  bounds |A|); unverified.

## Candidate controls

`c1` (diffusive dispersion), `c3` (nonlinear dispersion), `scale` (domain size, as in
`f_ks`), `rate`, `reset`, and an output menu (Hue+Luma, Phase, Amplitude, Gradient).
Names are placeholders.

## Open questions

1. Hue from phase needs `atan2`; see the `jit-gen-codebox` skill (atan2 NaN symptom)
   before writing it.
2. Phase is undefined at a defect core (|A| near 0); luma from amplitude hides it, but
   a phase-gradient vecfield would be singular there. Instability is the point, so
   decide whether the core is a feature.
3. Do `c1`/`c3` map to dials that stay in the interesting regimes, or does most of the
   plane settle to a frozen state? Needs a NumPy spike over the (c1, c3) plane, in the
   style of `tests/records/spike_ks_stability.py`.
4. Seeding: noise on load and `reset`, as `f_ks` does.

## Follow-up threads

Added 2026-11-27 (Claude offline). All speculative; none checked or tried.

1. **Verify the regimes.** Either a NumPy spike over the (c1, c3) plane (does it show
   spirals, defect turbulence, phase turbulence, and where does it freeze?) or read a
   review that covers them (Aranson & Kramer, Rev. Mod. Phys. 2002; Cross & Hohenberg
   1993, which the Wikipedia page cites). Settles open question 3 and the "parent of KS"
   claim.
2. **Real GL as a second mode.** `A_t = lap(A) + A - A|A|^2` has no free coefficients
   and an exact tanh front. It would be the tamer sibling (probably coarsening to
   settled domains rather than staying alive; unverified). Worth a Mode only if the
   spike shows it is visually useful.
3. **Stuart–Landau lattice, a coupled-oscillator module.** One oscillator per pixel with
   no spatial coupling, then add coupling back in a controllable way (local, or
   nonlocal for chimera-style states). The CGLE is the local-coupling limit, so this
   may be a continuum between "independent oscillators" and CGLE. Check against
   `ideas/entrainment.md` and `ideas/cross_synthesis.md` first for overlap.
4. **Pin the field with a texture.** `f_wave_field` already takes a force or outline
   texture. A texture on an inlet could hold A at a fixed value (a wall) or inject a
   phase (a seed), so you could plant spirals where a shape is. The real-GL front
   suggests walls behave sensibly. Untested.
5. **Seed with a traveling wave.** Start from the page's plane-wave solution (or
   several with different k) instead of noise, so the pattern begins ordered and
   breaks down, or starts orderly and stays that way inside its stability limit.
6. **Phase and amplitude as separate modulation outlets.** Two scalar outlets for phase
   and amplitude (like `f_quasi`'s extra outlets) would let each drive a different
   consumer, e.g. phase to `f_vf_warp` or hue and amplitude to `f_weave`'s across
   scalar. Phase wraps, so a consumer needs cos/sin of phase, not raw phase.
7. **Swift–Hohenberg as GL's parent.** The page says SH yields GL. An SH mode on a
   spectral module would give the stripe pattern whose envelope GL describes. Worth
   a look as a pair: same solver shape, different `lap` operator per bin.
8. **Audio tie-in.** A CGLE field is a medium of coupled oscillators, so the phase
   field or a row profile (`f_util_profile`) could drive control signals. Entirely
   speculative.

## As a demo source (added 2026-11-27)

Context: Matt asked what a new module near `f_ks` could be if its job is to give other
modules something good to show off. `f_ks` is a good demo input because it is
self-sustaining, needs no input and has a scale dial, but it only outputs luma. What other
modules need, **inferred from `docs/f-reference/module-inventory.md` descriptions, not from
the module docs**:

| Downstream modules | What they need | `f_ks` gap | Does CGL fill it? |
|---|---|---|---|
| `f_hue_processor`, `f_channel_grader`, `f_separate`, `f_vf_prism` | color variation | luma only | Yes in principle: phase to hue |
| `f_vf_lk`, `f_dynamics`, `f_vf_advect`, `f_mosh` (idea) | coherent motion | evolves in place, does not drift | Possibly: traveling waves and rotating spirals (regime-dependent, unverified) |
| `f_tf_*` (hatch, aniso_blur, glyph) | strongly oriented structure, high coherence | closer to cells and worms | Weakly; see [f_nematic.md](f_nematic.md) |
| `f_crossover` | several spatial scales at once | one dominant band | No (single scale); a turbulence-like field would |
| `f_vf_seeds`, `f_stipple`, `f_vf_lbm`, `f_vf_erode` | discrete shapes, masks, terrain | continuous tone | Partly: spirals and defect cores; a threshold mask would help |
| `f_ngon`, `f_droste`, `f_poincare` | structured, symmetric input | statistically uniform | Spirals suit droste and mobius |

CGL fills three of these (color, motion, spirals), which is why it leads the list. The
others are covered by the parked ideas below and by [f_nematic.md](f_nematic.md).

Design ideas that cut across any candidate (all untried):

- **One solver, several outlets:** see [f_solver_outlets.md](f_solver_outlets.md).
- **Dials that set properties modules care about:** `f_ks` already does this for scale.
  Others: orientation coherence, spectral slope, drift speed, color richness. A demoer turns
  one dial and a downstream module gets something new to show.
- **Slide the "source" axis:** let an input texture seed or modulate the system so the
  pattern grows from an image (emergent toward derived).
  See [axes_of_investigation.md](axes_of_investigation.md).
- **No dead zones:** a demo source should look alive across its whole dial range, and a
  warm start would remove `f_ks`'s near-flat first second after `reset` (per the inventory
  entry). Gray–Scott in particular would need curated dials.

## Related pattern-forming ideas (parked, same family)

Captured so the shortlist is not lost. None is specced; Matt has not decided on any
(2026-11-27, "don't know yet").

- **Excitable media (Barkley or FitzHugh–Nagumo).** Rotating, breaking, re-forming
  spirals. Local stencil rather than FFT, so a different cost shape. Dies out unless
  kicked; would need a faint noise or periodic pulse.
- **Gray–Scott reaction–diffusion.** Spots, worms, mitosis. Some parameter regimes stay
  lively, many settle, so the dials would need curating. The most familiar look.
- **Swift–Hohenberg.** Labyrinths, stripes, hexagons. Mostly settles; best as a mode of
  a spectral module, weak alone.
- **Cyclic cellular automata (rock-paper-scissors spirals).** Belongs as a rule in
  [f_ca.md](f_ca.md), not a module.
- **Nonlinear wave modes** (sine-Gordon solitons, Gross–Pitaevskii vortices): modes of
  `f_wave_field`, not new modules.
- **Strange-attractor density plots** (Clifford, de Jong): nonrepeating shapes by
  accumulation, not a field. `f_caustic` already splats additively; whether that is a
  usable precedent is not checked.
- Not worth pursuing: Lenia (creatures die out or stay isolated), forced turbulence
  (`f_vf_fluid` covers it).

## Related

[ideas/ceyron_simulation_scripts_notes.md](ceyron_simulation_scripts_notes.md) (the `f_ks`
spike), [f_ca.md](f_ca.md), [f_wc.md](f_wc.md), `docs/f-reference/f_ks.md`.
