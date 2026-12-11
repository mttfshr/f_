# Axes of investigation: a lens for finding new things to explore

_Captured 2026-11-27 (Claude offline, docs only), from a conversation with Matt that began
with `f_ks` and moved through pattern-forming PDEs, optics and media artifacts.
**Status: 🔵 framing note. Nothing is decided, built or tried in Max.**_

## How to read this note

**This is a lens, not a rule.** The axes below are one way of describing the space f_
already occupies and might occupy, offered because describing a space can suggest places
nobody has looked. They are **never** a test an idea must pass, a taxonomy a module must
fit, or a reason to rule anything out. An idea that sits on none of these axes, or that
makes the axes look wrong, is as welcome as one that lands neatly. If an axis stops being
useful, drop it; if a better one turns up, add it.

**Sourcing.** The axes are Claude's synthesis, interpretive, written from the module
inventory (`docs/f-reference/module-inventory.md`, read this session), the three sibling
notes, and the conversation. Placements are judgments from module descriptions, **not**
from the per-module docs, and several are arguable. Nothing here is verified.

**What the repo already has.** The library is organized by *engineering* axes: a module's
role (producer or consumer) and its type contract (texture, vecfield, tensor, scalar), per
`docs/f-reference/library-characteristics.md` and the `f_*_type.md` docs. Those axes answer
"can A feed B?". The axes below answer a different question: **"what kind of phenomenon is
this, and what else is nearby?"** They sit alongside the engineering axes, not in place of
them.

## The axes

### 1. Where the structure comes from

- **Authored:** composed by a patch or set by parameters (analog video synthesis,
  `f_masonry`, `f_weave`).
- **Derived:** read out of an input image or motion (`f_tf_*`, `f_vf_fieldmap`, `f_halftone`,
  `f_vf_lk`).
- **Emergent:** produced by a system's own dynamics (`f_ks`, `f_wc`, `f_vf_fluid`).

Three poles, not two: a derived structure is neither written by hand nor self-made.

### 2. Where in the world-to-percept chain it sits

One long chain connects most of what has come up:

```
matter and dynamics -> light -> camera -> medium -> display -> eye and brain
```

- The pattern-forming PDEs (`ideas/f_cgl.md`, `pattern_formation_orientation.md`) sit at the
  matter-and-dynamics end.
- Optics ([optics_map.md](optics_map.md)) covers light and camera.
- Media artifacts ([media_artifacts_map.md](media_artifacts_map.md)) covers camera through
  display.
- `f_wc` (form constants) sits near the percept end; the print family (`f_separate`,
  `f_halftone`, `f_vf_erode`) at the medium stage.
- **Analog video synthesis sits beside the chain, not in it:** it makes a signal that goes
  to a screen rather than modeling something upstream. That may be why it composes so freely
  with everything else.

This is the axis on which the optics and media-artifacts maps fit together in a literal order.

### 3. State and time

Stateless and pointwise, then frame memory (feedback), then self-sustaining dynamics. The
inventory already flags the **temporal** modules.

### 4. Coupling and locality

Pointwise, then a local neighborhood, then global or spectral. Separates the FFT-based
solvers (`f_ks`, `f_wave_field`, `f_vf_fluid`) from the stencil solver (`f_vf_lbm`) and from
per-pixel grading.

### 5. What a dial does

A dial can change an **attribute** (size, color, amount) or the **regime** (a bifurcation
parameter: spirals freeze into stripes, order breaks into chaos). Related: a patch makes a
*specific image*; a dynamical system makes a *statistical class* of image, and `reset` gives
another instance of it.

### 6. How faithful the emulation is

Faithful mechanism (the `f_wc` port of a reference page), phenomenological, or stylized.
`f_mosh` chose "emulate the consequence, not the mechanism". The right setting probably
differs per phenomenon, and a deliberately unfaithful version can be the better module.

### 7. What drives it

Nothing (self-sustaining), a texture, video or motion, audio, or a control signal. The
`f_a_*` modules and `f_chladni_audio` are the audio cases.

### 8. Overlay or system (a taste axis)

A fixed look that sits on the image, versus behavior that depends on content, history or its
own dynamics. This one is about what Matt currently wants to build, not about the world:
as of 2026-11-27 he steers away from effects that read as ready-made filters (see
`media_artifacts_map.md`, "Taste filter"). It is a preference, not a standard, and it can
change. Matt, 2026-12-11: it is a sensibility about looks he has seen a lot, not a gate. Overlays can be good; some look like overlays and are not.

### 9. Field or object (added 2026-12-11, Matt: yes)

How the structure is represented: a continuous field (a PDE solver, a vecfield) versus a set of
discrete objects (a defect gas, particles, halftone dots, stipple marks). It is a representation
axis that crosses the chain rather than a stage in it, and it separates rows the other axes
group together. Argument and bridge directions are in `field_object_bridge.md`.

### 10. Scale (added 2026-12-11, Matt: yes)

A single mark, a texture, or a whole composition. Placements are in the second table below.

### 11. Rhythm and event structure (added 2026-12-11, Matt: yes)

Steady flow versus bursts and discrete events. `f_singularities` and the field-to-events bridge
are the nearest existing cases. Placements are in the second table below.

### 12. Legibility to a performer (added 2026-12-11, Matt: yes)

How clearly a dial's effect can be read and played. Placements are in the second table below.

The first placement table below covers axes 1 to 4 only; axes 9 to 12 are placed in a second table after it (Claude, offline, 2026-12-11).

## Rough placement (judgment from inventory descriptions; arguable)

| Module or idea | 1 Source | 2 Chain stage | 3 State | 4 Coupling |
|---|---|---|---|---|
| Analog video synthesis (Vsynth) | authored | signal (beside the chain) | stateless, some feedback | pointwise |
| `f_lens`, `f_caustic` | derived | light, camera | stateless; caustic accumulates | local |
| `f_ks` | emergent | matter and dynamics | self-sustaining | spectral |
| `f_wc` | emergent | percept | self-sustaining | local |
| `f_vf_fluid` | derived or emergent | matter and dynamics | self-sustaining | spectral |
| `f_halftone`, `f_vf_erode` | derived | medium | stateless; erode temporal | local |
| `f_mosh` (idea) | derived | compress and transmit | held frame | block-local |
| `f_cgl` (idea) | emergent | matter and dynamics | self-sustaining | spectral |

### Placement on axes 9 to 12 (Claude, offline, 2026-12-11; judgment from docs, nothing seen in Max)

One or two examples per module family (`territory_map.md` section 4). Axis 12 is the least supported: it is inferred from dial descriptions, and only Matt playing a module can say how legible it is, so treat that column as a prompt for his look.

| Module (family) | 9 Field or object | 10 Scale | 11 Rhythm | 12 Legibility (inferred) |
|---|---|---|---|---|
| `f_ks`, `f_wc` (Patterns) | field | texture | steady; `f_wc` can be pulsed per its doc | regime dials with delayed effect |
| `f_cgl`, `f_nematic` (Patterns) | field, with defects (spiral cores, half-integer defects) as objects inside | texture | steady, with defects appearing and annihilating | regime dials with delayed effect |
| `f_particles` (Patterns) | objects | marks | steady, flow-driven | likely direct (inferred) |
| `f_vf_vortex`, `f_vf_flow` (∇ Fields) | field | texture to composition | steady, follows its driver | direct |
| `f_vf_fluid`, `f_vf_lbm` (∇ Fields) | field | composition | follows its force input; can burst | indirect: forcing in, flow out |
| `f_vf_warp`, `f_caustic` (∇ Effects) | field | texture to composition | steady | direct for warp, indirect for caustic |
| `f_tf_tensormap`, `f_tf_axisflow` (Tensor) | field (tensor) | texture | steady | indirect: structure scale and coherence |
| `f_tf_glyph`, `f_tf_hatch` (Tensor) | objects drawn from a field | marks | steady | direct |
| `f_stipple`, `f_vf_seeds`, `f_grain` (Discrete Items) | objects | marks | steady | direct |
| `f_droste`, `f_mobius` (Space & Optics) | field (a warp) | whole composition | steady | direct |
| `f_tone_curve`, `f_crossover` (Color / Tone) | field | whole frame | steady | direct |
| `f_halftone`, `f_engrave` (Print) | field turned into objects (dots, lines) | marks | steady | direct (inferred) |
| `f_singularities` (Adapters) | field to objects (bridge direction A) | marks | events: the nearest existing case | n/a: reads a field, writes marks |
| `f_lfo` (Utility) | neither (control) | n/a | its shapes, steps and rate are the rhythm | direct |
| `f_a_ripple`, `f_a_purr` (Audio) | neither | n/a | follows the audio | not assessed |

A placement that is arguable is a sign the axis has more than one reading, not that the
module is misplaced. `f_vf_fluid` is derived or emergent depending on whether the force
input counts.

## Using the axes to suggest things (prompts, not recommendations)

These are questions the axes raise. Each is open-ended and none implies the answer is yes.

- **Empty cells.** Almost everything emergent sits at the matter-and-dynamics or percept
  end. What would an emergent system at the *medium* stage look like (chemical banding,
  ink-and-paper dynamics, the Liesegang and thin-film ideas in `phenomena_survey.md`)? Or at
  the *display* stage?
- **Moving along one axis.** Take a module and slide one axis: what does `f_ks` become if it
  is *derived* (driven by an input image) rather than emergent? If `f_halftone` were
  self-sustaining rather than stateless?
- **Crossing the chain.** Chain stages in physical order on top of an emergent source: a
  pattern-forming field pushed through a "camera" and a "medium". Does that read as a
  simulation of something, or as a new image?
- **Spectral modules that are not spectral.** The spectral solvers share a machinery; which
  chain-stage phenomena (diffraction, speckle in `optics_map.md`) could reuse it?
- **Dial type.** Which existing modules have attribute dials where a regime dial would be
  more interesting, and the reverse?
- **Fidelity.** Where would an unfaithful version of a physical thing be better than the
  faithful one?
- **Axes that are missing.** What does this list not describe at all? Examples that come
  to mind and are not in it: scale (a single mark versus a texture versus a whole composition),
  rhythm and event structure (steady flow versus bursts), and how legible cause and effect is
  to a performer. Added as axes 10 to 12 on 2026-12-11 at Matt's go.

## Where jit.fx sits (checked 2026-11-27, offline docs, not Max)

As a reference family for the placements, from `docs/max-reference/jit_fx.md`: jit.fx is
mostly **derived or authored**, **stateless or a one-slab feedback loop**, and **pointwise or
local**. Its look objects (`crt`, `vhs`, `grain`, `bitcrush`) populate the medium and display
stages of axis 2 as single-pass overlays (axis 8). The **emergent** pole is nearly empty in
jit.fx: `conway` (Life only, seeded from the input) and the `slide` and `wake` feedback
loops are the closest. That is an observation about where the shipped objects cluster, not
a reason to favor or avoid a region.

## Caveats

- The axes are **not independent**. Emergent, self-sustaining, spectral and regime-style
  dials tend to travel together; a point on one axis constrains nothing about another.
- **Axis 2** is the least obvious and the most useful so far. It is also the most
  interpretive: the chain is a convenient order, not a physical law.
- A few phenomena may not have a position on any axis. Treat that as information, not as a
  defect.

## Related

[phenomena_survey.md](phenomena_survey.md), [media_artifacts_map.md](media_artifacts_map.md),
[optics_map.md](optics_map.md), [f_cgl.md](f_cgl.md),
`docs/f-reference/library-characteristics.md`, `docs/f-reference/pattern_formation_orientation.md`,
[module_taxonomy_standardization.md](module_taxonomy_standardization.md) (an unrelated
engineering question about generator, processor and source; named here only to avoid
confusion).
