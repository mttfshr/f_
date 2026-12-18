---
theme: simulation
status: concept
checked: 2026-12-18
summary: What f_rivalry could do beyond a self-switching mask: hybrid percepts, adaptation that changes the picture, and a wave-direction vecfield. Nothing built; sketches only.
axes: derived, emergent, percept, field
---

# Rivalry beyond the mask

_History: 2026-12-18, Claude with Matt in chat, after Matt looked at the `rivalry` notebook cell and said `f_rivalry` reads as a masking composite, not as showing one pixel or the other. Matt asked for adjacent terrain, picked direction 1 (hybrids) as most interesting, and asked about a vecfield and a tensor outlet. Written offline from the mirror (`tests/modules/rivalry/rivalry_mirror.py`), `docs/f-reference/f_rivalry.md` and `module-inventory.md`. Nothing here was built, run or seen in Max. Every design below is inferred, not tried._

## Question

`f_rivalry` mixes picture B and A per point by who is dominant (`mix`, a smoothstep of A - B, widened by Soft). On a screen that is a masked composite, and its mask is a running system (mutual inhibition, slow adaptation, neighbor coupling, noise). Is there nearby ground where the two pictures interact in more than the mask, and what would an extra outlet add?

## Answer / Gist

Matt's reading is right: as a picture, rivalry here is a mask by construction. A display cannot do the real thing (a different image per eye, mixing in perception), so a per-point selection is the only form it can take. The module's own content is the mask's dynamics, and its dominance outlet (out1) is the cleanest view of it. How sure: high for the mask reading (it follows from `view()` in the mirror, which blends by one weight per point); the designs below are sketches.

### Direction 1: the pictures interact (Matt's pick)

1. **Adaptation that changes the picture (cheapest).** The state is already `[A, B, hA, hB]` (activity and adaptation per picture), and the view stage reads only A - B (inferred from `view()` in the mirror). The tired winner could lose contrast or saturation in proportion to its adaptation, so the picture shows the fatigue and the loser returns from rest, closer to an afterimage than to a switch. Change is in the view codebox only; no new state, no stepper change.
2. **Hybrid percept in the mixed zone.** Where neither picture dominates (|A - B| small) the output uses a hybrid operator instead of the linear mix: A's luminance with B's chroma, or A's low spatial frequencies with B's high. Plain rivalry papers describe fused and piecemeal percepts; this is the picture-side version. View codebox only; the split can reuse the `f_crossover` blur-ladder idea. Overlaps `f_phasemag` (magnitude of one picture, phase of the other) in spirit, not in code.
3. **Competition per channel or band (heavier).** Run separate dominance states for luminance and chroma, or per spatial-frequency band, so A's edges can beat B's color at one point. Needs more state (an extra texture per channel or band) and more steps, so a stepper change and a new bench. Cost is inferred to scale with the number of states.
4. **Orientation-selective competition (heavier).** Competition between oriented features, tied to the gratings. Parked as a thought, not a design.

### Direction 2: dominance as a signal for other modules

- **Gradient of dominance as a vecfield:** available today by patching out1 into `f_vf_fieldmap` (any scalar texture to a vecfield by central difference). An outlet that only did this would duplicate a chain.
- **Wave-direction vecfield: also available by a chain, correcting what I said in chat earlier.** I first said nothing downstream could recover the direction of travel from the picture. That was wrong for a temporal consumer: `f_vf_lk` (Lucas-Kanade motion between frames, module-inventory row) takes a moving texture and returns a per-pixel motion field and confidence, and the dominance map is a moving texture. So out1 into `f_vf_lk` should give the direction the patch edges travel. Inferred, not tried in Max: patch edges are smooth, which suits Lucas-Kanade, but the aperture problem and the speed of flips may limit it (the module handles the aperture problem and reports confidence).
- **Where a built-in wave vecfield would still earn an outlet:** only if the chain proves too noisy, or if the step knows which neighbor caused a flip (exact, free of estimation error). That is a stepper change (an extra state channel) and needs a spec and a bench. Not recommended until the chain has been tried.
- **Tensor outlet: little added.** A structure tensor of the dominance map is what `f_tf_tensormap` computes from any scalar texture (raw and packed outlets, with `f_tf_glyph` as the debug view). A built-in outlet would only save a patch cord. It would matter only if the model kept its own anisotropy (neighbor coupling stronger along one axis, so patches stretch into stripes); that is a model change, and a tensor would be how to steer it.

### Directions 3 and 4 (set aside for now, with reasons)

- **N-way competition (3 or more pictures):** the same math extends to a winner-take-all among N; it reads less like a composite because there is no single "other" picture. Set aside: Matt chose direction 1.
- **Competition inside one picture (a picture against its own rotated or displaced copy):** lands in the interference and moire family. Set aside.
- **Stereo pair of outputs (one picture per eye):** the only way to give a viewer real rivalry, for a two-projector or headset setup; an output mode, not a new module. Set aside.

**Order if any of it is built:** 1 (adaptation shows in the picture) and 2 (hybrid in the mixed zone) first, both in the view stage; then try `f_vf_lk` on out1 before considering any wave outlet.

## What already overlaps

Checked in `docs/f-reference/module-inventory.md` on 2026-12-18; `jit_fx.md` was searched for rivalry, hybrid and blend words and has nothing that does this (its blends are fixed mixes: `alphablend`, `tr.xfade`). `jit_fx_vs_ideas.md` was not changed: no grade moves.

- `f_rivalry`: the mask and dominance outlet this builds on.
- `f_phasemag`: magnitude of A with phase of B (a Fourier hybrid); the closest "hybrid of two pictures", but a one-shot transform, not a dynamic one.
- `f_crossover`: splits a picture by spatial frequency (the band split in directions 1.2 and 1.3).
- `f_blend`: 18 fixed blend modes; no dynamic dominance.
- `f_vf_fieldmap`, `f_vf_lk`, `f_tf_tensormap`, `f_tf_glyph`: the chain that already turns out1 into a gradient field, a motion field and a tensor.
- `f_gs`, `f_fn`, `f_cgl`: other self-running media on a grid; dominance here is a near-binary choice with a slow variable, theirs is a continuous state.
- `f_vf_advect`, `f_vf_warp`, `f_vf_prism`: consumers of a vecfield (content flowing with dominance waves).
- Earlier note: `rivalry.md` (the built module); `f_adapt.md` (temporal adaptation, the sibling idea).

## Gates touched

None. A change to the step (direction 1.3, a built-in wave outlet) would reopen `f_rivalry`, which is built and closed; a view-only change (1.1, 1.2) would need a rebuild and the module's benches re-run. `P-pattern-gen` (further generators) is the nearest row; its tripwire (Matt wants another generator) has not fired for this.

## Open questions

- Does `f_vf_lk` give a usable wave direction from out1 in Max? (Inferred only.) A one-minute patch tests it before any outlet is designed.
- For 1.2, which hybrid reads best: luminance and chroma, or low and high spatial frequency? Needs a NumPy look, as the `f_rivalry` constants were chosen in its mirror.
- Does 1.1 (the tired winner fading) fight the existing balance dial, or make Rivalry's "stuck" end look broken?
- The rivalry model itself is from memory (mutual inhibition, adaptation, noise, coupling) and was not checked against a source; whether anyone has built the same combination was not checked.

## Sources

- Matt, chat 2026-12-18: the mask observation, the direction pick (1), the vecfield and tensor questions.
- `tests/modules/rivalry/rivalry_mirror.py` and `docs/f-reference/f_rivalry.md`, read 2026-12-18 (our own code and doc). Took: the state layout and how the view mixes.
- `docs/f-reference/module-inventory.md`, read 2026-12-18 (our own doc). Took: the overlap list above.
- Model memory, not checked: that rivalry papers describe fused and piecemeal percepts and travelling dominance waves; the Lucas-Kanade aperture-problem behavior as it bears on patch edges; that a different image per eye is what makes rivalry perceptual. No outside source was opened.
