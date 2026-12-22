# Plan: f_rt

Spec: `spec.md` (accepted by Matt 2026-12-20, D1, D2). Created 2026-12-20 (Claude, offline). The decisions below are Claude's and have not been reviewed.

## Summary

One self-contained generator: its own spectral flow solver on a 256² float32 grid, its own density field on a
512² grid, and one encode pass at render size with three outlets. Two feedback loops (velocity, density).
Patterns: `f_ks` (generator, solver stages, reset by counted draw bangs, render-size encode), `f_vf_fluid`
(self-advection, projection, spectral viscosity), `f_talbot` (generator with an optional texture on inlet 0).

## Stage chain

```
seed (512²)      starting density: slab or ring, rippled; an inlet texture bends the boundary
dye  (512²)      density carried by last frame's velocity (periodic, four nearest() taps), pour and drain;
                 takes the seed on a drop
dhold            density feedback
vhold -> adv (256²)   self-advect, add buoyancy from the density (2x2 average), zero on a drop
      -> fx -> fy -> spec -> iy -> ix -> vhold
enc  (render)    outlet 0 look, outlet 1 velocity vecfield, outlet 2 density; bypass gate
```

## Project structure

```
src/f_rt/
  definition.py          generator, multi-stage chain, drop logic (raw boxes, as f_ks), panel
  codebox_{seed,dye,adv,spec,enc,pass}.gen
  codebox_dft_{fx,fy,iy,ix}.gen      copied from f_ks (as f_ks holds its own)
tests/modules/rt/
  rt_mirror.py           stage-by-stage float32 mirror (starts from scratch/rt/rt_movie.py)
  test_rt.py             tier 1
  bench_rt.py            tier 2, registered in tests/lib/benchdeps.py
package/patchers/f_rt.maxpat      (built, not edited by hand)
package/help/f_rt.maxhelp
docs/f-reference/f_rt.md          plus module-inventory.md rows
```

## Decisions

### D-1. A drop is one reseed, not a sequence
The test patches cleared the flow by damping it for most of a second. Here `drop` raises a `load` Param on `dye`
(take the seed) and `adv` (velocity zero), held for a few counted draw bangs as `f_ks` holds `reseed`. It also
fires once on load.

### D-2. The domain has the frame's shape
A square domain stretched to a wide frame would draw fat, squashed fingers and an oval ring. Instead the
domain is `aspect` wide and 1 high: `spec` uses `kx = 2 pi mx / aspect`, advection divides x displacement by
`aspect`, and seed, drain and gravity measure distance in the same units. `aspect` comes from the render
size. The grids stay 256² and 512², so horizontal detail is coarser on wide frames.
**Alternatives:** stretch (simple, wrong look); crop a square (loses the top and bottom walls of the pour).
The mirror confirms it (offline, 2026-12-20): divergence-free on 16:9, starting ring round on 16:9 and 9:16.
Ring radii scale by `min(aspect, 1)` so a tall frame holds the ring; wave numbers are per frame height.

### D-3. Buoyancy goes straight into `adv`
No vecfield encode in between, so no second force filter and no range limit on the force.

### D-4. Fixed, not on the panel
`dt` 0.01, projection 1, drag 0.5, mean flow zeroed, pour and drain rates and band positions. Starting
values are the test patches' (Claude's guesses); the mirror and Matt's looks may move them.

### D-5. Dial mappings
- Viscosity 0 to 1 maps to the solver's 0.03 to 0.20 (default 0.08). The top of the range must still grow
  fingers (spec story 3).
- Buoyancy 0 to 1 maps to 0 to 0.0048 velocity per frame at full density (default dial 0.5 = 0.0024).
- Ripples is a whole number, 5 to 24 (default 9), setting the middle of the starting wave numbers.
- Viscosity is linear, dial default 0.3 (= 0.081). All fixed values: the table under T008 in `tasks.md`.

### D-6. Each drop differs
The seed takes a `salt` that advances on every drop (as `f_ks`), so repeated drops on a beat are not copies.

### D-7. One number box for the flow's strength
Velocities here are small against the vecfield range (inferred from the test runs), so outlet 1 gets a
`Flow` gain, range 0 to 8, default 1 (the spec's encoding), with the direction kept when it clips. Mirror speeds peak near
0.23 (offline, 2026-12-20).

### D-8. Mirror before codebox
The mirror fixes the constants and proves growth, the flat-boundary null, the long pour and the aspect rule
before any GenExpr is written.

## Constitution check

- 1, 3 (Vsynth flow, one concern): one generator. judged
- 2 (codebox before patcher): codebox bench before the build. mechanical: task order
- 4, 5 (spec first, tasks anchor): `spec.md` accepted; `tasks.md` to be generated. mechanical: files
- 6 (numbers before eyes): mirror and bench before looks. judged
- 7 (cost): solver class, 5 ms at 1080p. Inferred about 3 ms (`f_vf_fluid`'s recorded figure plus the 512²
  density step and a three-output encode), not measured. If over, try a 384² density grid before anything
  else, then a `P-cost-over` row.

## Risks

- **Density smear.** The test dye step stayed crisp for the run watched; a long pour at 512² may soften. The
  mirror's 3000-frame pour showed some softening of old material, sharp fresh feed; 512 kept (`tasks.md` T008).
- **The pour turns to large swirls** (seen; accepted, Q6).
- **Three outlets from one encode pass** at render size: follow `f_talbot`; check the capture limit.
- **Copied solver code** drifts from `f_vf_fluid`. Accepted, as for `f_ks`; the mirror is what pins it.

## Verification strategy

| Story | Verify (spec) | Mechanism | Runs |
|---|---|---|---|
| 1 Drop | mirror; Matt looks | growth from ripples, none when flat; drop resets state | Phase 0, then Phase 3 |
| 2 Pour | mirror; Matt looks | 3000 frames, mean density in 0.1 to 0.9, no NaN | Phase 0, then Phase 3 |
| 3 Shape | mirror; Matt looks | both shapes grow; more viscosity, fewer fingers; Buoyancy 0 stays at rest | Phase 0, then Phase 3 |
| 4 Picture | Matt patches and drops | mirror: a bent boundary follows the input | Phase 3 |
| 5 Outlets | encodings; Matt patches outlet 1 | mirror and bench | Phases 1, 3 |

## Phases

0. **Mirror and tests** (offline). Checkpoint: tests pass, constants recorded in `tasks.md`.
1. **Codeboxes and codebox bench** (bench on Matt's go, Max foreground). Checkpoint: parity and cost.
2. **Module:** `definition.py`, build, drop logic, panel, offline build tests, contract bench (Matt's go).
3. **Matt's looks:** Drop, Pour, both shapes, a picture inlet, outlet 1 into another module.
4. **Close-out:** reference doc, helpfile, menu under Patterns, launcher, README and demo rows, ref pages,
   credits, preflight.

## Sources

- `src/f_ks/definition.py`, `src/f_vf_fluid/definition.py` and codeboxes, `.specify/paused/f_talbot/plan.md`, read
  2026-12-20 (this library). Took: structure.
- Spec and idea note sources carry over (`spec.md`, `ideas/convection_instabilities.md`).
- A spectral solver on a rectangular periodic domain (scaled wavenumbers): from model memory, not checked.

## Amendment A1: Finger mode (spec A1, 2026-12-21; Claude's decisions, not reviewed)

### Seen in the spike (`scratch/st/`, offline NumPy by Claude, 2026-12-21; 256² velocity and dye)
- Branching, tip-splitting fingers; no consistent 4-fold grid bias; round growth on 16:9.
- Bilinear advection with diffusion 0.01 looks about like cubic with 0.03. Cubic with one unrelaxed solve blew up.
- One solve per frame, bilinear: unrelaxed, stable at ratio R up to 3.5 with roughness 0.25, fails at R 4, or at
  R 3 with roughness 0.5. **Relaxed by 0.5, no blow-up up to R 5 and roughness 0.5** (3 seeds, 600 frames; peak 3.7
  texels per frame at R 5).
- Not tried: a 512² dye grid, the top of the rate range, fingers reaching the edges, anything on the GPU.

### Model
Darcy flow, viscosity exp(R (1 - c)), permeability k from static noise: `w = -grad(ln mu - ln k) x u`, `u = U + u'`,
where U is the radial source, computed where it is used, and u' is divergence-free with curl w, from the FFT.

| Stage | In Finger |
|---|---|
| seed | a small disk with a lumpy edge (c = 1 inside); Image: colors = picture, c = 0 outside |
| dye | backtrace with U + u'; diffusion; c held at 1 inside 0.8 r0; no pour or drain; no periodic re-entry |
| adv | outputs w, relaxed: `0.5 w_prev + 0.5 w_new` (roughness noise computed here) |
| fx, fy, iy | unchanged |
| spec | u'-hat from w-hat (`i ky w/k²`, `-i kx w/k²`), no viscous decay; adds `i w-hat` so w comes out with u |
| ix | keeps the imaginary part (w) in a spare channel, to be `w_prev` next frame |
| enc | outlet 1 = U + u'; Image look = picture color x (1 - c) |

### Decisions
- **D-9** One relaxed solve per frame: no added stages. Alternative: no relaxation and R capped at 3, which leaves
  `ix` alone but has little margin before a blow-up.
- **D-10** Starting mappings, all for the mirror to move: R = 2 to 4 over the Viscosity dial (default 3 at 0.5; the
  module's dial default 0.3 gives 2.6); source area rate Q = Buoyancy x 1.33e-3 per frame (frame heights²);
  r0 0.05; roughness 0.25, its grain set by Ripples; diffusion 0.02 at 512² (found in the mirror; T029 record).
- **D-11** `gen_dft.py` gains the `ix` variant; only f_rt's copy changes.

### Risks
- The 512² dye grid may need different diffusion, and a sharper boundary is what makes the solve unstable.
- Panel: a fourth menu does not fit the menu row at its present width; the layout is redone at build.

## Amendment A2 (spec A2; Claude's decisions)

- `adv` gains the picture as inlet 3 and puts the source strength s in B and the sink weight in A of its output:
  `q = Drive x 0.032 / dt x s`, sink weight `(1 - s) x clip((l - Cut) / (1 - Cut), 0, 1)^4` (l = brightness, or 1 - it
  inverted), s soft over 0.05 around Cut.
- `spec` separates the two from the one complex transform, scales the sink by the ratio of their means (bin 0, capped
  at 10) and adds `-i k Q / k^2`. The flow state then holds the source flow; `dye` and `enc` add no analytic source.
- `dye` holds c at least s. No new stages. Seen in `scratch/st/src.py` (NumPy, 256, 2026-12-21).
