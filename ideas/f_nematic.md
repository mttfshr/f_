# f_nematic: an oriented-texture generator that outputs a tensor (working name)

_Status: ⚪ concept only. Captured 2026-11-27 (Claude offline, docs only), from a
conversation with Matt about a new generator near `f_ks` that makes good demo input for
other modules. Not specced, not prototyped, not tried in Max. Physics is **[memory]**
(not looked up); how it would fit f_ is **[inferred]** from the docs read this session:
`docs/f-reference/f_tensor_type.md`, `ideas/f_tf_backlog.md` ("Producers from non-image
sources"), `ideas/optics_map.md` and the module inventory. Names are placeholders. Matt has
not decided on this; it is one candidate among several._

## Why this is worth a note

Every module in the `f_tf_` family reads structure out of an **image**: the only producer is
`f_tf_tensormap`, a structure tensor of a scalar texture. `ideas/f_tf_backlog.md` lists
producers from non-image sources (`f_tf_jacobian`, `f_tf_motion`, `f_tf_hessian`,
`f_tf_authored`), but none of them is **emergent**: they are derived from a flow, a motion
field, a scalar, or set by hand. A generator whose *state is itself an oriented field*, one
that evolves on its own and never needs an image, would be a different kind of source. It
would also be the first tensor source that could be the input for a demo with nothing
patched in.

In the axes language ([axes_of_investigation.md](axes_of_investigation.md)): emergent
source, matter-and-dynamics stage (or optics, if rendered between polarizers), tensor output.
Nothing of that combination exists in the inventory.

## The phenomenon [memory]

A nematic liquid crystal is a fluid of rodlike molecules that align along a local axis, the
**director**, which is unoriented (n and −n are the same). The state is naturally a
**tensor** (the Q-tensor, a traceless symmetric 2x2 in 2D), with the order parameter S going
to zero where alignment fails.

- **Defects.** The director field cannot be smooth everywhere; it has point defects of
  winding ±1/2 ("comet" +1/2, "trefoil" −1/2 in the common description). They are where S
  vanishes.
- **Schlieren texture.** Seen between crossed polarizers, intensity goes as sin²(2(θ − φ))
  (θ the director angle, φ a polarizer angle), producing dark brushes around each defect
  (two for ±1/2, four for ±1). This is the classic look of a liquid crystal under a
  microscope. With birefringent color it becomes the Michel-Lévy interference palette
  (relates to `spectral_rainbow_colormap.md`).
- **Active nematics.** If the molecules push the fluid (an "activity" term), +1/2 defects
  become self-propelled, defects nucleate and annihilate, and the flow turns chaotic
  ("active turbulence"). The same never-settling character as `f_ks`, with a different look:
  oriented streaks with drifting comet defects.

## Why the fit with f_ is unusually direct [inferred]

- **The data type exists.** `f_tensor_type.md` already defines a raw tensor (outlet 0: Jxx,
  Jxy, Jyy) and a packed form (outlet 1: cos 2θ, sin 2θ, trace, coherence). Packed is
  angle-doubled for exactly the reason a director needs it (θ and θ+180° are the same). The
  order parameter S maps to coherence, and S going to zero at a core matches what coherence
  does at an isotropic point.
- **Raw from packed (inferred math, not checked):** with trace t, coherence c, angle θ,
  `J = (t/2) [[1 + c cos2θ, c sin2θ], [c sin2θ, 1 − c cos2θ]]`.
- **Consumers are waiting for a source.** `f_tf_hatch`, `f_tf_aniso_blur`, `f_tf_glyph`,
  `f_tf_sharpen`, `f_tf_smooth` and `f_tf_axisflow` (to reach vecfield consumers) all take
  a tensor. `f_tf_backlog.md` says each non-image producer "waits for the chain that needs
  it"; a demo source is such a need. (How this touches `G-tensor-t3` in `.specify/gates.md`
  was not checked: only a truncated row was read.)
- **Optics.** `optics_map.md` lists photoelastic stress-fringe interference as "Research"
  with no producer; a tensor generator and a crossed-polarizer render step would be one.

## Three levels of ambition [inferred]

| Level | What it is | Self-sustaining? | Cost shape |
|---|---|---|---|
| A. **Kinematic defect field** | Analytic director field: `θ = θ0 + Σ s_i atan2(y − y_i, x − x_i)` with s_i = ±1/2, defects moved by LFO or drift (`f_lfo`'s Drunk or Wobble) | Only as long as the defects are driven | One pass, no solver, no state. Exact tensor |
| B. **Relaxational Q-tensor** | Q relaxes toward alignment: domains coarsen and defects pair up | **No** (settles or coarsens) | A local stencil or spectral step, two state channels |
| C. **Active nematic with flow** | Q coupled to an incompressible flow and an activity term | Yes, chaotic | Biggest: a flow solver (`f_vf_fluid` has a spectral incompressible one) plus Q, coupled |

Level A is not emergent, but it is the cheapest way to get a tensor source with defects that
looks right, and it would test whether the consumers' looks hold up before paying for C.
Level C is the only one with the `f_ks` property (alive with no input), and the one I know
least how to make stable. All three would fit as modes of one module.

## Candidate outlets (see [f_solver_outlets.md](f_solver_outlets.md))

Raw tensor, packed tensor (following `f_tensor_type.md`), a schlieren look (crossed-polarizer
intensity, optionally with a birefringence palette), and S as a scalar. **No vecfield
outlet:** the type doc's rule is that an axis must not be forced into a signed vector; if a
vecfield is wanted, it goes through `f_tf_axisflow`.

## Open questions

1. **Packed-angle convention.** The type doc says packed θ is the *gradient* direction, across
   the edge, with the edge direction at θ + 90°. A director runs along the molecules. Which
   should the module emit, so `f_tf_hatch` and `f_tf_aniso_blur` strokes follow the director
   with no extra step? Decide against the consumers' docs.
2. **Is level C reachable at 256² in one step per frame?** The flow and Q equations are
   coupled and stiffness is unknown. Needs a NumPy spike in the style of
   `tests/records/spike_ks_stability.py` before any commitment.
3. **Trace.** What should the trace channel carry (constant, S, an energy)? Consumers gate
   on it (`f_tf_glyph` gates on trace).
4. **Defect cores.** Orientation is undefined where S is zero. Fine for a tensor (it decodes
   to zero), awkward for a look. Feature or flaw?
5. **Resolution.** Same internal-grid question as `f_ks` and `f_wave_field`.
6. **Overlap.** jit.fx checked 2026-11-27 (offline docs, not Max): none generates a tensor;
   `cf.kuwahara` has an internal structure-tensor pass, derived from an image (`jit_fx.md`).
   Vsynth: **Vsynth overlap checked 2026-11-27** (Claude, offline: `docs/vsynth-reference/module-inventory.md`, plus `vs_chemical_osc.maxpat` and its help in the installed package; nothing run in Max). No Vsynth module is a PDE solver, a complex-field generator or a tensor source. Closest: `vs_chemical_osc` (named for the Belousov-Zhabotinsky reaction, but by its object list a feedback video loop: slide, hue+sat, blur x2, rota, luma_key, fixed_sine; the pix code was not read), `vs_feedback` / `vs_filter_temp` / `vs_frame_delay` (frame memory, no spatial dynamics), the WFG and `sources_*` family (authored, stateless), and the vector subsystem (audio-rate XY, not textures). Verdict: no overlap found; `vs_chemical_osc` is the one to look at next to any reaction-type generator, as a feedback-loop look rather than a solver. Not checked against
   `ideas/f_tensorfield.md` beyond the passages named above.

## Related

[axes_of_investigation.md](axes_of_investigation.md), [phenomena_survey.md](phenomena_survey.md),
[f_cgl.md](f_cgl.md), [f_solver_outlets.md](f_solver_outlets.md),
[f_tf_backlog.md](f_tf_backlog.md), [f_tensorfield.md](f_tensorfield.md),
[optics_map.md](optics_map.md), `docs/f-reference/f_tensor_type.md`.
