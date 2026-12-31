---
theme: simulation
status: concept
checked: 2026-12-22
summary: What a point reader like f_singularities can emit and ten downstream uses. Offline 2026-12-22: cores to a smooth force field works and a closed loop stays bounded; flocking through blurred fields does not flock.
axes: derived, signal-analyze, object
---

# Point readers and what to do with them downstream (from `f_singularities`: a general pattern, and cores-to-vortices as the first case)

_History: ⚪ concept only. Written 2026-12-05 (Claude, offline, docs only) from a conversation with Matt that began with "can the singularities from `f_singularities` drive vortices whose curl we control?" and widened to "what is the general use of a module that finds interesting points, a boids module for instance?" Nothing here was built, run or tried in Max or NumPy. Matt has decided nothing. Items worked out rather than observed are marked *(inferred)*; physics claims from memory are marked *(external)*._

**Sourcing.** Read this session: `docs/f-reference/f_singularities.md` (in full), `f_vf_vortex_multi.md`, `f_vf_fieldmap.md` (params and rotate section), `f_vf_stamp.md`, `f_particles.md` (head to Notes), `ideas/field_object_bridge.md`, `ideas/cores_next_steps.md`, `ideas/f_particles_spike.md` (head), `docs/f-reference/module-inventory.md` (grep rows only), `.specify/plan.md`, and the `G-cores-next`, `P-cores-sibling-reader` and `P-cores-particles` rows of `.specify/gates.md`. Not read: `docs/max-reference/jit_fx.md` in full (grepped for `an.*` only; `jit_fx_vs_ideas.md` head read), `docs/vsynth-reference/` (not opened: whether a Vsynth blur or channel-subtract exists is **not verified**).

## Overlap check

- **`ideas/field_object_bridge.md`** is the parent. Its section A (field to objects) became `f_singularities`; its stubs B (objects to field) and C (both ways) are what this note develops. This note adds: a general vocabulary of what a reader can emit, a general list of downstream uses, and one concrete chain for B.
- **`ideas/cores_next_steps.md`** items 4 (sibling reader, parked as `P-cores-sibling-reader`) and 5 (particle layer, built as `f_particles`) are the two readers-and-consumers already in the repo. Nothing there covers objects driving a force field.
- **`f_vf_vortex_multi`** (three authored sites, additive) is the smallest "objects to force field" case; this note's route 1 generalizes it from three hand-placed sites to as many as the field has.
- **`f_vf_stamp`** already takes `f_singularities` out0 and injects ink and an impulse (Swirl or Radial). It is route 0 below.
- **`f_vf_fieldmap`** (scalar texture to vecfield, gradient with a `rotate` dial) is the building block that makes route 1 possibly a chain of existing modules rather than a new one. Nothing in the inventory does "point marks to a force field with spin per charge".
- **Boids / flocking:** a search of `ideas/` for boid, flock and swarm finds no note on flocking itself (hits in `f_ca`, `f_cgl`, `f_quasi` and others were not opened). `f_particles` is the only agent layer in the library and has no particle-particle interaction.

## 1. The general idea: a reader is a conversion with a few possible output forms

`f_singularities` is one instance of a pattern: **a stateless stage that looks at a field and says where the interesting things are**. The detector differs per case (winding for cores, a stencil for peaks, a structure tensor for corners); what leaves the module is one of a small set of forms. The forms are what downstream cares about.

| Form | What it is | Exists in `f_singularities` | Cost to produce | Downstream can |
|---|---|---|---|---|
| **Marks** | sparse texture, one mark per object, optionally a kind channel (R plus, G minus) | out0, out1 | one pass | draw, stamp, mask, seed, or smooth into a field |
| **Spread marks** | the marks grown to discs of a radius | out0 at `size` | two passes (capped at 16 texels) | the same, as a soft shape |
| **Field from marks** | marks blurred wide, optionally differentiated | not built (route 1) | a blur plus a gradient | push other things; the objects become a force field |
| **Scalar** | count, density, rate: a 1x1 value | outlets 2 to 5 | a sum ladder plus a readback | modulate any parameter |
| **Event** | bang when the set changes | outlets 3, 4 | the count plus a compare | trigger envelopes, stamps, sounds |
| **List** | positions (and kinds) as numbers | not built | a CPU readback of the marks, large | drive a CPU object (js, `jit.gl.mesh`, audio, OSC) |
| **Tracks** | a list plus identity across frames | not built | list plus matching; cost and latency unmeasured | give an object a name, age, trail, velocity |

Cost climbs left to right in the table's order, and so does what downstream can do. `f_singularities` shipped the cheap half of the table (marks, counts and events) because those stay on the GPU or need only a 1x1 readback. The expensive half (list, tracks) is where one-off CPU work enters.

## 2. Ten ways to use a reader's output *(inferred; the first four exist today)*

Each is a verb. The module that does it today is named where one exists.

1. **Mark.** Draw the objects (rings, glyphs, hue by kind). `f_singularities` out0 into a look; `f_vf_seeds` and `f_tf_glyph` are renderers.
2. **Inject.** Each object emits ink or momentum into a persistent field. `f_vf_stamp` into `f_vf_advect` or `f_vf_fluid` (Matt saw this work, `demo_singularities`).
3. **Count and gate.** The number of objects, or a change in it, drives a parameter or fires a trigger. `f_singularities` outlets 2 to 5.
4. **Seed.** New particles or marks are born at the objects. `f_particles` takes a seed texture, a loader the module already has; whether its Respawn can take a mark texture instead is not checked.
5. **Force.** Each object pushes the rest of the field: a vortex, a source, an attractor. **Not built** (section 3).
6. **Select and mask.** An effect applies only near objects (blur away from cores, grain at cores). The marks as a mask on any `mix`; no new module, only a spread large enough.
7. **Anchor.** Attach another thing to the objects: a lens, a displacement, a droste center, a `f_vf_vortex` site. Needs positions as numbers (a list) unless the effect can read a mark texture.
8. **Constrain.** Objects are obstacles or targets for something else. `f_vf_lbm` takes an obstacle mask: marks as the mask.
9. **Measure.** Statistics of the set: nearest-neighbor distance, charge balance, clustering. A scope-style module; none built.
10. **Close the loop.** The consumer writes into the very field the reader reads, so objects shape the field that makes them. That is bridge direction C (active matter, flocking). Powerful, and the one that can run away (section 4).

_Per-idea notes, added 2026-12-15:_ uses 5, 7, 9 and 10 that are not built have notes so they show on the idea map: [reader_force_field.md](reader_force_field.md) (also this note's section 3), [reader_anchor.md](reader_anchor.md), [reader_measure.md](reader_measure.md), [reader_closed_loop.md](reader_closed_loop.md). Uses 6 (select and mask) and 8 (constrain) need no new module, and 1 to 4 exist. This note stays the survey of what a reader can emit.

## 3. The first concrete case: cores to a force field you can control

**Goal.** Every core `f_singularities` finds becomes a vortex or a source whose curl and convergence are dials, and each follows its core with no tracking, because the marks are redrawn every frame.

### Route 0 (works today, no new module)

`f_singularities` out0 into `f_vf_stamp` (Impulse = Swirl, `stamp 1` held), the impulse into `f_vf_fluid`, then `f_vf_advect`. Limits: one handedness for all marks, and the vortex radius is the mark radius (capped at about 1.5% of height at 1080p). Whether `demo_singularities` uses Swirl or the default Radial is **not checked**; at fluid's `project` 1 a Radial push is mostly projected out (per `f_vf_stamp.md`).

### Route 1 (a chain of existing modules, to be checked; or a small new module)

Idea: a point charge is a delta; blurring turns it into a smooth hill (plus) or valley (minus), a **potential** φ. The gradient of φ is a convergence field; the gradient rotated 90 degrees is a circulation. `f_vf_fieldmap` already computes a gradient and rotates it by `rotate` degrees, so one dial blends the two:

```
f_singularities out1 (R plus, G minus) -> [P minus M, as a scalar] -> [wide blur] -> f_vf_fieldmap (rotate = spin mix) -> vecfield
```

- `rotate` 0: pure convergence (sinks and sources); 90: pure curl; between, a spiral. This is the same blend `f_vf_vortex` makes with its `conv` and `curl`, at every core.
- **Spin follows the charge for free** *(inferred)*: a plus mark is a hill, a minus mark a valley, so a rotated gradient circulates the opposite way around each. For the same spin on both, use P plus M instead of P minus M.
- **Radius** is the blur's, not the mark's. Cost should not depend on how many cores there are *(inferred)*, and the result is smooth, so a low-resolution blur then an upsample may be enough *(inferred)*.
- **Per-charge dials** (curl for plus, a different curl for minus): blur P and M separately and combine with weights; two blurs rather than one.
- **A point vortex has a known profile** *(external)*. A delta blurred by a Gaussian of width sigma gives a potential that is a Gaussian; its rotated gradient is a Lamb-Oseen-like vortex: speed zero at the core, peak near sigma, decaying outside. That is a different shape from `f_vf_vortex`'s `exp(-r * falloff)` (which peaks at the center), and it can be checked in NumPy against the closed form.

**What may break** *(all inferred)*:

- **Signed values.** `f_vf_fieldmap` reads luma and its doc says "scalar-dominant"; whether it passes a float32 texture and a negative or offset potential cleanly is not checked. A gradient does not care about an offset, so P minus M encoded as 0.5 plus half the difference should work if the chain is float.
- **Lost marks.** A single-texel mark must be summed, not averaged or point-sampled, when the chain downsamples, or it disappears (the same trap the count's sum ladder avoids; `f_singularities.md`, "Why not `jit.fx.an.mean`"). Marks spread to a small disc first avoid this.
- **Blur availability.** Which blur is cheapest and exact enough: `jit.fx.blur` (a Jitter Tools dependency, `docs/max-reference/packaging.md` not read), the blur ladder in `f_crossover`, or a Vsynth module. Not checked.
- **Dense cores.** Close same-sign cores merge into one hill; the field then has one vortex where there were two. That may be wanted or not.
- **Fluid projection.** A convergence field is curl-free and `f_vf_fluid` at `project` 1 removes it; a curl field survives. Same note as `f_vf_fieldmap.md` line 97.

### Movement

Positions are free. **Velocity is not**: nothing here says which way a core is moving. Options, cheapest first *(all inferred, none tried)*:

1. **Do without.** Vortices that move because their cores move; fluid memory (`f_vf_fluid`, `f_vf_advect`) leaves a wake behind them.
2. **A temporal trace.** `f_vf_advect` or a feedback average of the potential, so the field lags its cores and the lag has a direction. Cheap; not a velocity you can read out.
3. **A motion estimate on the marks.** `f_vf_lk` on the mark texture: marks are small and jump, so aperture and aliasing problems are likely.
4. **Real tracking.** A CPU list, identity matching, a velocity per object. Unmeasured cost and latency; needed only if you want a per-object age, name, heading or trail.

### Spike plan (tier 1 run 2026-12-22, results below)

Tier 1, offline, no Max. Reuse `tests/modules/singularities/` mirrors and the saved `f_cgl` and `f_nematic` spike states.

- **T1.1** A single plus mark, blur with a Gaussian, rotate the gradient 90 degrees: compare against the closed-form Gaussian-potential vortex (speed profile and circulation sign).
- **T1.2** Two marks of opposite charge: superposition holds; circulation opposite; the field between them is the expected dipole jet.
- **T1.3** On real states (`f_nematic` active, `f_cgl` defect turbulence): the field built from marks, then its **curl and divergence at the core texels**; does each core read as a local extremum of curl of the right sign? A check that the chain does what it says, not that it looks good.
- **T1.4** Cost shape: does the blur radius, not the core count, set the work (it should, by construction).
- **T1.5** The per-charge variant (two blurs) against the single-blur one.
- **Stop rule 1:** if cores within about one blur radius merge in more than a quarter of frames on the dense regimes, the field has the wrong vortex count and a per-core method is needed.
- **Stop rule 2:** if the sum-versus-average choice changes the field in a way that cannot be made exact at odd render sizes, treat it as a new module, not a chain.

Tier 2, if tier 1 passes: build the chain in a scratch patch from existing modules and look (Matt). Tier 2 builds a module (`f_singularities_field` or similar) only if the chain needs more than three stages or the signed scalar cannot pass through them.

### Tier 1 result: it works (one module bug found and fixed)

_Claude, offline NumPy, 2026-12-22: `ideas/point_field_spike.py`; limits written before the first run. Nothing in Max._ Mirrors: `f_singularities`, `f_vf_fieldmap`, `f_nematic`, `f_cgl`.

| Test | Limit | Result |
|---|---|---|
| T1.1 one vortex against the exact formula | 2% | square frame 1.1 to 1.6%, pass. 16:9: 72 to 76% too strong left to right, fail; **after the fix below, 0.5 to 1.4%, pass** |
| T1.2 opposite charges, two marks | opposite spin, sum within 1% | pass |
| T1.3 cores that read as their own vortex | 75% at a radius of 1.5% of height or more | pass; largest radius that passes: about 6%, 4% and 2.5% of height for 52, 100 and 164 cores |
| T1.4 blur at quarter size, odd sizes too | 5% | discs pass (at most 2.9%). Single-texel marks fail badly with a plain resize, pass (4.7%) with an area sum |
| T1.5 same spin on both charges | both weights +1 | pass |

- **The 16:9 failure is in `f_vf_fieldmap`, not the idea.** Its `scale` is a fraction of the width across and of the height down, so on a wide frame it reads neighbors further apart sideways and the field comes out stretched. Read in the source and the mirror; fixed the same day (`docs/f-reference/f_vf_fieldmap.md`, Notes).
- **Use the discs from `f_singularities` outlet 1, not raw marks.** Then an ordinary cheap small blur is accurate enough.
- **Radius rule of thumb:** up to about 40% of the average distance between cores before neighbors merge (inferred from the three cases; the densest passed only to about a third).
- **Stop rules:** 1 not triggered at those radii. 2 not triggered for discs.
- **Next:** tier 2, a scratch patch from existing modules.

### Look: dots into three consumers (Matt, live, 2026-12-31)

`scratch/dots/look.maxpat` (local, gitignored; built by `scratch/dots/build.py`): tracer or singularity dots into `f_convolve` (drawn impulse shapes), `f_fn` (stimulus) and `f_wave_field` (force). Asked whether dots are more interesting to look at or as causes, Matt said both: "all these effects are really interesting". Not recorded: which dot source or which impulse shape he tried. This gives `f_convolve` a use (gate `P-convolve`; reopening is Matt's call).

Second look the same day (`scratch/dots/look2.maxpat`): waves under stars (A) and one `f_vf_seeds` mark per tracer dot through a center map (B). Matt chose B: plan a center map outlet on `f_tf_tracer` (`.specify/stable/f_tf_tracer/spec_map.md`), leave the layers as they are.

## 4. Commonalities across readers, and what a second reader would test

Seven candidate readers (none built except the first), and what each emits:

| Reader | Looks at | Emits | Status |
|---|---|---|---|
| **Cores** | signed 2-vector field | marks with charge, count, events | built (`f_singularities`) |
| **Peaks / droplets** | scalar field | marks, count | spike run, **parked** (`P-cores-sibling-reader`); a flat-topped droplet is not a peak, cost of a better detector high |
| **Corners / blobs of structure** | a tensor from `f_tf_tensormap` (high trace, low coherence) | marks | not looked at *(inferred idea)*; the tensor family already computes trace and coherence per texel |
| **Flow extrema** | a vecfield's vorticity or Okubo-Weiss field *(external)* | marks with sign | not looked at |
| **Motion centroids** | `f_vf_lk` magnitude | a mark or a few | not looked at |
| **Nodal / zero lines** | a scalar | a mask, not points | `f_chladni` outlet 2 gives a gradient to them already |
| **Agents** (boids) | their own state | density and mean-velocity fields | not built; see below |

**What they share** *(inferred from the table, not from a second built reader)*:

1. **Input contract.** A field at the render size, with the encoding stated (signed 2-vector `0.5 + 0.5 x`, scalar in R, packed tensor). `f_singularities`' limit that "the input must be at the render size" will recur.
2. **A mark texture with a kind channel.** Sparse points in R and G, so a downstream stage can split by sign or class. Likely the common currency; the blur-to-field step in route 1 would work on any reader's marks.
3. **A spread step.** `hdist` and `shade` in `f_singularities` grow marks into discs; that step has nothing core-specific in it and could be shared (an observation, not a plan; `ideas/f_peaks_spike.md` asks the same question).
4. **A count and an event.** A sum ladder and a diff are reader-independent too; `f_singularities` already merged them in, so a second reader would copy them or share them.
5. **Statelessness.** The reader keeps nothing; persistence is downstream (`f_vf_advect`, `f_vf_fluid`, `f_particles`). This is why identity is a separate, later problem.
6. **A fidelity ladder** (the table in section 1). A reader should say which rung it stops at; downstream picks by the rung it needs.
7. **A known failure mode per detector.** Exact zero vectors for cores; flat tops for peaks; noise for corners. The doc of each should list its own, as `f_singularities.md` does.

**What does not generalize:** the detector itself; the right spread radius; what a charge means (a sign for cores, a class or size for droplets).

**Closed loops are the dangerous use (item 10).** If a reader's objects drive the field they are read from, the system can lock, run away or go dead: more cores make more push, which makes more cores. `f_nematic` and `f_cgl` do not have this problem because the objects there are effects of the field, not causes. A loop needs a gain limit or a damping term, and a first test of "does it stay bounded over ten thousand frames" before any look.

### Boids and agents, in this vocabulary

Boids are the reverse case: the **objects come first** and the field is derived. Classic flocking needs neighbor interaction (separation, alignment, cohesion), which on a fragment shader means a neighbor search that does not exist cheaply *(inferred)*. A field-mediated version avoids it:

- **Cohesion** is the gradient of a blurred **density** of the agents (move toward where there are more).
- **Alignment** is a blurred **mean velocity** of the agents (match the local flow).
- **Separation** is minus the gradient of a *narrow* density (move away from the very close).

Every one of those is the route 1 chain (agents splatted to marks, blurred, differentiated), which is why the force-from-marks chain is probably the most reusable piece here. `f_particles` already keeps position and velocity per particle and scatters into a density (the density output is outlet 1, per its doc), so a velocity splat plus a force input would be the missing part. Whether `f_particles`' scatter can write velocity as well as count, and what the three-field loop does for stability, is **not checked**. Particle-particle interaction through a shared field is an approximation of true boids (no pairwise neighbors, no perception cone) *(inferred)*; for a visual module the approximation may be the point.

## Gates and tripwires touched

- **`f_singularities` follow-ups** (gate closed 2026-12-07): this is a possible item 6 for the `f_singularities` follow-up list (objects driving a field). Matt names the next step.
- **`P-cores-sibling-reader`** (parked): the "common mark currency" and "shared spread step" points above are evidence for whichever way that is reopened; reopening is Matt's call.
- **`f_particles`**: the boids paragraph depends on `f_particles` accepting a velocity splat and a force input; nothing changes in that module unless Matt asks.
- No gate row edited in this change.

## Asks of Matt

1. **Which to try first:** route 0 with Swirl on `demo_singularities` (a look, no code), or the route 1 NumPy tier (T1.1 to T1.5, offline)?
2. **Same spin or opposite spin** for plus and minus cores, as the default of a route 1 chain (my lean: opposite, which falls out of P minus M).
3. **Whether the general vocabulary (sections 1 to 2) should become a doc** under `docs/f-reference/` or stay an idea note; I lean idea note until a second reader exists.
4. **Whether a boids/agents idea gets its own note** or stays a section here.

## Related

[field_object_bridge.md](field_object_bridge.md), [cores_next_steps.md](cores_next_steps.md), [f_particles_spike.md](f_particles_spike.md), [f_peaks_spike.md](f_peaks_spike.md), [f_defects_spike.md](f_defects_spike.md), `docs/f-reference/f_singularities.md`, `docs/f-reference/f_vf_fieldmap.md`, `docs/f-reference/f_vf_stamp.md`, `docs/f-reference/f_particles.md`, `docs/f-reference/f_vf_vortex_multi.md`.

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

Concept (2026-12-05, Claude offline, nothing run): what a point-reader like `f_singularities` can emit (marks, field, scalar, event, list, tracks) and ten ways to use it downstream; the first concrete case is cores to a force field with controllable curl and convergence (`f_singularities` out1 to a blur to `f_vf_fieldmap` `rotate`, a chain of existing modules to check), with a NumPy spike plan T1.1 to T1.5; shared traits across readers; boids as the objects-first case via the same density-to-force chain. Touches `G-cores-next`.
