---
theme: simulation
status: concept
checked: 2026-12-31
summary: Dots from readers, the tracer and others, and what they can drive downstream. Marks per dot shipped; dots as forces passed Matt's live look 2026-12-31; of the lines between dots, Matt kept the two bond rules.
axes: derived, signal-analyze, object
---

# Dots downstream: what a point reader or dot maker can feed

_History: 2026-12-05, Claude with Matt: a conversation that began with "can the singularities from `f_singularities` drive vortices whose curl we control?" (offline, docs only). 2026-12-22, Claude: offline NumPy tiers for the force field and for defect tracking. 2026-12-31: Matt reopened the question for dots in general (singularities, tracer, convolve); three test patches looked at live by Matt (the third, dots as forces, ran the chain in section 3 for the first time in Max); the tracer's center map outlet built and shipped; the list assessed. The same day `defect_events.md` was merged into this note (Matt) and removed; its content is section 5. Items worked out rather than observed are marked *(inferred)*; physics claims from memory are marked *(external)*._

## Question

We can make dots several ways. What can they do downstream?

## Answer, 2026-12-31

- **Settled:** dots are interesting both to look at and as causes (Matt, live: "it's both"). A mark per dot was worth building and is shipped (`f_tf_tracer` outlet 2, the center map).
- **Settled:** dots can visibly *cause* motion, through a force field (use 5; Matt, live: "yes defineitely"). Not yet shown for solvers as stimulus (use 2).
- **Settled:** the force chain's blur is its own module, `f_blur`, built 2026-12-31 (Charge On for `f_singularities`' two kinds).
- **Settled:** for lines between dots (use 11), keep the bonds and drop the webs (Matt, 2026-12-31: "Keep both bonds"). In the module since 2026-12-31 (Bonds, Link, Snap); passed Matt's look.

## What already overlaps

- **`field_object_bridge.md`** is the parent. Its section A (field to objects) became `f_singularities`; its stubs B (objects to field) and C (both ways) are what this note develops.
- **`cores_next_steps.md`** items 4 (sibling reader, parked as `P-cores-sibling-reader`) and 5 (particle layer, built as `f_particles`). Nothing there covers objects driving a force field.
- **`f_vf_vortex_multi`** (three authored sites) is the smallest "objects to force field" case.
- **`f_vf_stamp`** already takes `f_singularities` out0 and injects ink and an impulse (route 0 below).
- **`f_vf_fieldmap`** (scalar texture to vecfield, with a `rotate` dial) makes the force field from blurred dots; only the blur is missing as a module.
- **Boids / flocking:** on 2026-12-05 a search of `ideas/` for boid, flock and swarm found no note on flocking itself. `f_particles` is the only agent layer and has no particle-particle interaction.
- **jit.fx:** `jit_fx.md` grepped 2026-12-31 for centroid, blob and point cloud, no hits. Not read in full.

## 1. Where dots come from, and what form they take

| Source | Dots are | Also sends |
|---|---|---|
| `f_singularities` | defects of a signed field, with a charge (plus or minus) | count, went up, went down, rate |
| `f_tf_tracer` | moving points on a tensor field's lines (Drift or Beads) | center map (outlet 2, **Mark**) |
| `f_jam` | packed circles | center map (outlet 1) |
| `f_vf_seeds` | placed and oriented marks (a consumer that also makes them) | mask, seed coordinates |

`f_particles` also keeps points (262,144), but sends a composite and a density, not marks.

A source is one instance of a pattern, **a stage that knows where the interesting things are**. What leaves it is one of a few forms, and the form is what downstream cares about.

| Form | What it is | Who has it | Downstream can |
|---|---|---|---|
| **Marks** | sparse texture, one mark per object, optionally a kind channel | `f_singularities` out0, out1; tracer outlet 0 (no kind) | draw, stamp, mask, seed, smooth into a field |
| **Spread marks** | discs of a radius | `f_singularities` `size` | the same, as a soft shape |
| **Center map** | each pixel knows its dot's center and radius | `f_tf_tracer`, `f_jam` | give each dot its own shape and angle (`f_vf_seeds` inlet 4) |
| **Field from marks** | marks blurred wide, then differentiated | a test chain only (section 3): `f_vf_fieldmap` after a scratch blur | push other things |
| **Scalar** | count, density, rate | `f_singularities` outlets 2 to 5 | modulate a parameter |
| **Event** | bang when the set changes | `f_singularities` outlets 3, 4 | trigger envelopes, stamps, sounds |
| **List** | positions as numbers | inside the tracer's script only | drive lines, a CPU object, audio, OSC |
| **Tracks** | a list plus identity across frames | inside the tracer's script only *(inferred)* | give an object a name, age, trail, velocity |

For a GPU reader, cost and capability climb down the table: the list and tracks need a CPU readback. **A script that already holds its points, as the tracer does, starts at the bottom of the table** *(inferred)*.

## 2. Uses, and where each stands (2026-12-31)

Uses 1 to 10 keep their numbers because `reader_force_field.md`, `reader_anchor.md`, `reader_measure.md` and `reader_closed_loop.md` cite them.

| # | Use | How | Where it stands |
|---|---|---|---|
| 1 | **Mark**: draw each dot | center map into `f_vf_seeds`; rings, glyphs | **Shipped** (tracer **Mark**). Added cost 0.65 to 2.2 ms at 1080p (`probe_map_cost_20261231.txt`). Overlapping marks cut each other, which bothers Matt a little |
| 2 | **Inject**: dots as stimulus or ink | `f_fn`, `f_wave_field`, `f_branch`, `f_meander`; `f_vf_stamp` into `f_vf_advect` or `f_vf_fluid` | `f_fn` and `f_wave_field` looked at live: interesting, but cause was hard to see. Matt saw the singularity ink version (`demo_singularities`). The rest untried |
| 3 | **Count and gate** | `f_singularities` outlets 2 to 5 | exists |
| 4 | **Seed**: particles born at dots | `f_particles` seed texture | whether Respawn can take marks is not checked |
| 5 | **Force**: each dot pushes the field | blur, then `f_vf_fieldmap` `rotate` | **passed Matt's live look 2026-12-31** (below; section 3) |
| 6 | **Select and mask** | marks as a `mix` mask | no new module; untried |
| 7 | **Anchor** a lens, droste center or vortex | positions as numbers | `reader_anchor.md`; not built |
| 8 | **Constrain**: dots as obstacles | `f_vf_lbm` obstacle mask | no new module; untried |
| 9 | **Measure** the set | scope-style module | `reader_measure.md`; not built |
| 10 | **Close the loop** | consumer writes into the field the reader reads | `reader_closed_loop.md`; offline loop only, the one that can run away |
| 11 | **Link**: lines between dots | built for the tracer's dots; singularities would need readback first | **two bond rules kept** (Matt, 2026-12-31): a link holds until stretched to Link times Snap, formed with any near dot or only one sideways to the dot's line. Dropped: a web of whatever is in reach, and the sideways web without memory. Built into `f_tf_tracer` 2026-12-31 (`.specify/stable/f_tf_tracer/tasks_links.md`) |
| 12 | **Copy**: each dot becomes a picture | `f_convolve` with the dots as source | looked at live, stars on tracer dots. Clips to white where dots crowd |

**Since the list was first made:** the center map means dots can be individual shapes turned by a field, so stars, waves or ink could start from shaped dots rather than round ones *(untried)*. Most of what has been seen is tracer dots; singularity dots were checked on screen in the force patch (`look5.maxpat`).

### Looks, live (Matt, 2026-12-31)

- `scratch/dots/look.maxpat` (local, gitignored; `scratch/dots/build.py`): tracer or singularity dots into `f_convolve` (drawn impulse shapes), `f_fn` and `f_wave_field`. Asked whether dots are more interesting to look at or as causes: "it's both - all these effects are really interestng". Not recorded: which dot source or impulse shape Matt tried.
- `scratch/dots/look2.maxpat`: waves under stars, and one `f_vf_seeds` mark per tracer dot through a center map. Matt chose the marks; the layers were left as they are.
- `scratch/dots/look5.maxpat` (`build5.py`): tracer or singularity dots, a two-pass blur written for the patch (`sigma` 0.05 of height, height gain 20), `f_vf_fieldmap` (gain 4, scale 0.004, thresh -1), then `f_vf_seeds` as arrows, `f_vf_warp` and `f_vf_advect`. Matt: the arrows gather round each dot and follow it ("yes"); which `rotate` setting is worth using, "all of them" (pull, spiral, swirl, push); can you see the dots cause the motion, "yes defineitely". Width (the blur's `sigma`, as a fraction of frame height): usable up to about 1, "but really up to .1 is probably most useful". Above roughly 0.1 the test blur's 49 taps are spaced wider than a dot, so what shows there may be partly artifact *(inferred, not looked into)*. Height (the blur's gain, `boost`): "about 20 maybe?". Opposite spin on the two singularity kinds: "it;s just different -- usefule also", so neither is preferred and both are worth having.
- Claude, building it: the singularity source gave no defects at `f_cgl` Scale 30 and did at Scale 100 with a reset (cause not traced). `f_vf_seeds` draws a horizontal arrow where the field is zero.
- Claude's observations on the earlier two patches: `f_fn` ran its own spirals over the dots' effect (Life was on Auto in that screenshot); the wave field at Damp 0 washed the individual dots out.

## 3. Use 5: dots to a force field you can control (cores first)

**Goal.** Every core `f_singularities` finds becomes a vortex or a source whose curl and convergence are dials, and each follows its core with no tracking, because the marks are redrawn every frame.

### Route 0 (works today, no new module)

`f_singularities` out0 into `f_vf_stamp` (Impulse = Swirl, `stamp 1` held), the impulse into `f_vf_fluid`, then `f_vf_advect`. Limits: one handedness for all marks, and the vortex radius is the mark radius (capped at about 1.5% of height at 1080p). Whether `demo_singularities` uses Swirl or the default Radial is **not checked**; at fluid's `project` 1 a Radial push is mostly projected out (per `f_vf_stamp.md`).

### Route 1: blur, then `f_vf_fieldmap` (run in Max 2026-12-31)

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
- **Next, as written then:** tier 2, a scratch patch from existing modules (run 2026-12-31, below).

### Tier 2 result: it works live (2026-12-31)

`scratch/dots/look5.maxpat` (local; `build5.py`). Matt's answers are under "Looks, live" in section 2. What the build showed (Claude, on screen):

- **The blur is the one missing piece.** Two passes written for the patch (49 taps each, `float32`), with a height gain; `f_vf_fieldmap` took the result unchanged.
- **Signed charges pass through.** The blur outputs 0.5 plus the signed sum, and `f_vf_fieldmap` needs `thresh` below 0: at its default 0 a negative hill would be cut off *(read from its doc, not tried)*.
- **Too much height or mark size flattens the hill tops** to solid black or white, where the force is zero *(the zero force is inferred)*.
- **Both sources drove it:** tracer outlet 0 with no change, and `f_singularities` outlet 1. Tracer dots have no charge, so all spin the same way, and fieldmap reads their luma, so a dim or dark-colored dot pushes less *(inferred)*.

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

## 5. Events: births and deaths as messages (merged from `defect_events.md`)

**Gist:** compare frames of an `f_cgl` or `f_nematic` field and send a message on each defect birth and death, to drive audio or control. **Gap cell:** field to events (axis 11), see `axis_placements.md`. **Chain test: partial** *(inferred)*: `f_singularities` draws the defects as marks and sends count up and down bangs; matching defects between frames and a CPU readback are missing (readback precedent: `f_util_profile`).

**Route** *(2026-12-21, Claude with Matt, offline, inferred)*: matching is a list problem, which suits `v8`. Take this frame's positions, pair each with the nearest from the last frame with the same sign; what is left over is a birth or a death. Outputs: a bang with position and sign per event, and an ID that follows each defect while it lives.

**Missing for `f_singularities`:** positions. Either its marks are read back and located on the CPU (`cv.jit.label` with `cv.jit.blobs.centroids` is one route; its 8-bit coordinates may be too coarse, see `docs/max-reference/cv_jit.md`), or it gains a list outlet.

**Offline test (2026-12-22, Claude, NumPy):** `moving_dots_spike.py`, limits written first; method from model memory. `f_nematic`'s mirror on its 128 grid, 1,200 steps, activity 1, 2 and 4.

- **Tracking works with a wide enough search.** Births and deaths must come in opposite pairs, so unpaired ones are errors. Looking every step with a radius of 10 cells, 88, 97 and 99% paired (limit 90%, just missed at the lowest activity). A radius of 3 was too small: defects sometimes jump.
- **Matches are safe:** at most 0.1% could be confused at that setting, 2.6% when looking every 6 steps.
- **Too many events to play as they are:** 37, 102 and 162 a second. A minimum lifetime, or a chosen region, would thin them; not tried.

**Tracer events** *(inferred, not checked in the script)*: the tracer's script decides when a dot is born and fades, so sending those out would need no readback or matching. It would likely be many events too.

`field_object_bridge.md` question 3 records that identity has not been needed so far, so births and deaths only is the cheap first test.

## Gates and tripwires touched

- **`P-convolve`** (parked 2026-12-09, unclear what it is best for): use 12 is a use for it. The row already names halos and starbursts on `f_singularities` centers as its niche. Reopening is Matt's call.
- **`P-cores-sibling-reader`** (parked): the "common mark currency" and "shared spread step" points in section 4 are evidence for whichever way it is reopened. It does not block the force field (see its row). The old defect events note listed it as `needs:`; what events need is positions out of `f_singularities`, so this note carries no `needs:`.
- **`G-cores-next`** and **`f_particles`**: the boids paragraph depends on `f_particles` accepting a velocity splat and a force input; nothing changes there unless Matt asks.
- No gate row edited.

## Open questions

0. **Where the blur comes from** for use 5: a small dots-to-field module, or an existing blur (Vsynth's `vs_2xblur` or `jit.fx.cf.gaussian`). Either needs to cover a width of up to about 0.1 of frame height cleanly (Matt's range). Both tried 2026-12-31 (Claude, on screen, `scratch/dots/look6.maxpat`, `build6.py`, Width 0.05, not yet Matt's look): `vs_2xblur` gives blocky squares and jagged arrows (7 taps spread too far apart); `jit.fx.cf.gaussian` is soft but grainy, and the grain shows in the warp and the arrows (its shader offsets each pixel in a random direction). The test blur is smooth there. Lean: neither replaces it. Matt, same day: the test blur is better "by a large margin", and wants a standalone module, made a general blur: spec in `.specify/stable/f_blur/spec.md`. **Built the same day: `f_blur`** (`docs/f-reference/f_blur.md`); the chain with both dot sources passed Matt's look.
1. **Same spin or opposite spin** for plus and minus cores. Matt looked at opposite spin 2026-12-31: different, and useful too. A module would offer both; the default is not decided (Claude's lean: opposite, which falls out of P minus M).
2. **Can a solver make the cause visible?** Untried: `f_fn` with Life on Reactive and Reset, or `f_branch` and `f_meander` led by dots.
3. Whether the vocabulary in sections 1 and 2 should become a doc under `docs/f-reference/` (Claude's lean: stay a note until a second reader exists).
4. Whether boids gets its own note or stays a part of section 4.

## Sources

- Matt and Claude, chat, 2026-12-05, 2026-12-15, 2026-12-21 and 2026-12-31. License: not applicable. Took: idea.
- Repo, read for the 2026-12-05 draft: `docs/f-reference/f_singularities.md`, `f_vf_vortex_multi.md`, `f_vf_fieldmap.md`, `f_vf_stamp.md`, `f_particles.md`, `ideas/field_object_bridge.md`, `cores_next_steps.md`, `f_particles_spike.md` (head). Read 2026-12-31: `defect_events.md`, `module-inventory.md` (grep rows), `.specify/gates.md` (the rows above).
- Model memory, not checked: the point vortex and Gaussian-potential profile (section 3), pairing of defects in opposite charges and nearest-neighbor matching (section 5), flocking rules (section 4). Took: idea, formula.
- Linking particles by distance, grid neighbor search and breaking stretched bonds (use 11): standard methods from model memory, not checked. License: not applicable. Took: idea. The sideways condition was worked out here.
- Object names for the section 5 readback from the installed Max 9.2.0 refpages via `beyond_pix.md`, digests only. License: not checked. Took: idea.

## Related

[field_object_bridge.md](field_object_bridge.md), [reader_force_field.md](reader_force_field.md), [reader_anchor.md](reader_anchor.md), [reader_measure.md](reader_measure.md), [reader_closed_loop.md](reader_closed_loop.md), [cores_next_steps.md](cores_next_steps.md), [f_particles_spike.md](f_particles_spike.md), [f_peaks_spike.md](f_peaks_spike.md), [f_defects_spike.md](f_defects_spike.md), `docs/f-reference/f_singularities.md`, `f_tf_tracer.md`, `f_convolve.md`, `f_vf_fieldmap.md`, `f_vf_stamp.md`, `f_vf_seeds.md`.
