# Spec: f_rt (a generator of Rayleigh-Taylor fingers)

_Created: 2026-12-20 (Claude, with Matt in chat). **Status: recommendations accepted by Matt 2026-12-20, with the name changed to `f_rt`. Plan written 2026-12-20 (`plan.md`); tasks `tasks.md` (T001 to T027); nothing built.**_
_Idea note: `ideas/convection_instabilities.md` (the mechanism, the NumPy movie and the Max test patches; not repeated here)._

A heavy fluid over a light one does not stay there: ripples on the boundary grow into falling fingers
with mushroom caps. The module simulates that with its own flow and dye, either as one clean release
or as a pour that never stops.

## What was asked for

Matt, chat 2026-12-20: "watching fingers grow" matters more than a still picture; after the test
patches, both looks are wanted (clean caps and marbled churn); then write the spec.

## Seen so far

Test patches in `scratch/rt/` (gitignored): `f_vf_fluid` plus throwaway dye and force codeboxes.
Observed on screen by Claude, 2026-12-20: colored mushroom caps from a rippled slab; a top source and
bottom drain still churning after 45 s, the caps giving way to large marbled plumes. Matt saw the first
patch (through `f_vf_advect`) and found it crude. Radial shape: seen only in the NumPy movie.

## Overlap check

- `f_vf_fluid` has the flow solver but no dye and no buoyancy. `f_vf_advect` carries a picture but did
  not serve here (idea note; cause inferred, not probed). `f_vf_ch` lists buoyancy as a later stage and
  is built without it.
- jit.fx: a keyword search of `docs/max-reference/jit_fx.md` found no fluid or buoyancy solver. Vsynth:
  the 2026-11-27 survey found no field-dynamics generator. Neither re-read in full for this spec.
- Gates: `P-pattern-gen` (Matt wants another generator: fired), `P-cost-over` (watch; not measured).

## Decided

- **D1 (Matt, 2026-12-20)** The name is `f_rt`.
- **D2 (Matt, 2026-12-20)** "Accept the rest": Q2 to Q6 are accepted as recommended.

## User stories

### 1. Drop: watch fingers grow (P1)
Nothing patched: a heavy slab over light, a rippled boundary, fingers with caps within seconds.
**Why**: this is the thing asked for.
**Verify**: test: mirror (a rippled boundary grows, a flat one does not); manual: Matt looks
- **Given** the module loads with defaults, **when** frames run, **then** fingers grow without any input.
- **Given** a `drop` message, **then** the old flow is gone and the starting boundary is back on the next
  frame, with no visible leftover motion.
- **Given** a metro or beat detector sending `drop`, **then** each one is a clean release.

### 2. Pour: it never stops (P1)
Heavy dye is fed on one side and drained on the other; the ripples of the feed drift so it does not repeat.
**Why**: the second look Matt asked for; a performance can leave it running.
**Verify**: test: mirror (mean density stays between 0.1 and 0.9 over 3000 frames); manual: Matt looks
- **Given** Mode = Pour, **then** structure is still moving after 10 minutes.
- **Given** Mode switched Pour to Drop while running, **then** the feed stops and what is there mixes on.

### 3. Shape the fall (P2)
Shape = Down (gravity down the frame) or Ring (a heavy ring with fingers growing inward, draining at
the center in Pour). Buoyancy sets speed, Viscosity sets how fat and calm the fingers are, Ripples how
many there are at the start.
**Verify**: test: mirror (both shapes grow; higher viscosity gives fewer fingers); manual: Matt looks
- **Given** any Viscosity on the dial, **then** fingers still grow (in the movie, `f_vf_fluid` viscosity
  0.45 nearly stopped them, so the dial must not reach there).
- **Given** Buoyancy 0, **then** nothing moves from rest.

### 4. Your picture as the boundary (P2)
With a texture on inlet 0, its luminance bends the starting boundary, so fingers grow out of the picture.
**Verify**: manual: Matt patches a picture and drops
- **Given** a connected texture and `drop`, **then** the first fingers follow its shapes.
- **Given** nothing connected, **then** the built-in ripples are used.

### 5. Looks and outlets (P2)
Outlet 0 is colored or gray; outlet 1 is the flow for other modules; outlet 2 is the density.
**Verify**: test: mirror (encodings); manual: Matt patches outlet 1 into `f_vf_warp`
- **Given** Look = Gray, **then** outlet 0 equals outlet 2.
- **Given** any settings, **then** outlet 1 is a finite, valid `f_vecfield`.

### 6. Your picture as the fluid (P2)
Shape = Image: the picture's brightness is the density and its colors are carried with the flow (Matt, 2026-12-20).
It falls like Down. In Pour the whole picture is fed in as it is now, a little each frame, where it is at least as bright as the
Thresh number box; there is no source band or drain (Matt, 2026-12-20: the band alone read as only the top pouring).
**Verify**: test: mirror; manual: Matt patches a picture
- **Given** a connected picture and `drop`, **then** the picture appears and breaks into fingers, in its colors.
- **Given** Pour, **then** the picture keeps being fed in over the whole frame.
- **Given** Thresh above 0, **then** darker parts are not fed and are left to the flow.
- **Given** nothing connected, **then** the frame is empty.

## Requirements

### Functional

- **FR-001** Inlet 0: control messages, the draw bang, and an optional texture (story 4).
- **FR-002** Outlets: 0 look, 1 velocity (`f_vecfield`: R, G = velocity x 0.5 + 0.5, B = 0.5, A = 1),
  2 density (gray). All float32 with A = 1.
- **FR-003** Flow: incompressible, periodic in both directions, with viscosity and drag, and no
  frame-wide drift.
- **FR-004** Buoyancy: a body force proportional to density, along the Shape's gravity (down, or toward
  the center, fading to zero at the middle). Density affects nothing else, so only the symmetric look is
  possible (no thin-spike, round-bubble asymmetry).
- **FR-005** Density is carried by the flow with smooth interpolation: a slow flow still moves it, and no
  whole-pixel stepping is visible.
- **FR-006** `drop` clears the flow and reloads the starting boundary on the next frame, and holds it for three.
- **FR-007** Pour adds density in a rippled source band (top, or the outer ring) and removes it in a
  drain (bottom, or the center). The source's ripples change over time.
- **FR-008** Panel (menus, then dials, then number boxes): menus Mode (Drop, Pour), Shape (Down, Ring, Image),
  Look (Color, Gray); dials Buoyancy, Viscosity, Ripples; number boxes as the plan finds needed; a drop
  button. `drop` is also a message.
- **FR-009** Bypass as for a generator: outlet 0 black, outlet 1 neutral, outlet 2 black.
- **FR-010** Deliverables when built: panel, menu entry under Patterns, launcher row, helpfile,
  reference doc, README row, demo stub row, credits.

### Non-functional

- **NF-001** Cost at 1080p, default settings: at or under 5 ms (Constraint 7's solver class). Inferred
  about 3 ms from `f_vf_fluid`'s recorded cost plus a density step; not measured.
- **NF-002** Outlets follow the render size; the solver may run on a fixed internal grid.
- **NF-003** Growth is timed in frames, so speed follows the frame rate. Documented, not compensated.

## Success criteria

1. The mirror shows growth from ripples, none from a flat boundary, and 3000 frames of Pour with no NaN.
2. The codebox bench matches the mirror.
3. In Max, caps curl in Drop and Pour is still moving after 10 minutes (Matt, live).
4. Cost measured and at or under 5 ms, or a `P-cost-over` row.

## Edge cases

- **Wrapping frame:** falling material comes back in at the top. In Drop it is left to mix; in Pour the
  drain takes it.
- **Ring on a wide frame** looks oval (see Q4).
- **Drop sent every frame** holds the starting picture.
- **Texture that is all one value** bends nothing; the built-in ripples still apply.
- **Buoyancy high** clips the velocity range; the direction must be kept (scale the whole vector).

## Out of scope for v1

Variable density (the lopsided high-contrast look), surface tension, an external force inlet, a 3D or
shell version, the painted Crab nebula (`scratch/crab/`), Rayleigh-Benard and Kelvin-Helmholtz.

## Open questions (all settled by Matt, 2026-12-20)

- **Q1 Name.** `f_rt` (Matt's choice; Claude had proposed `f_rayleigh_taylor`).
- **Q2 Own solver or wired modules.** One module carrying its own solver, reusing `f_vf_fluid`'s stages,
  for an instant drop. Alternative: ship only a force converter and a dye module around `f_vf_fluid`.
  Recommendation: one module.
- **Q3 Auto drop.** No built-in timer; a `drop` message from outside does it. Recommendation: none.
- **Q4 Ring aspect.** Correct it so the ring is round on any frame. Alternative: leave it oval (the Crab
  is oval). Recommendation: correct it; stretch downstream if wanted.
- **Q5 Color.** One built-in ramp (dark blue, red, orange, cream) plus Gray for `f_cmap` or Vsynth color
  modules. Recommendation: no ramp editor.
- **Q6 Calm pour.** The pour loses its caps to large swirls. Leave it (Matt likes the churn), or add a
  control that damps large swirls. Recommendation: leave it for v1.

## Sources

- Idea note: `ideas/convection_instabilities.md`, whose `Sources` list carries over (the Wikipedia article
  through a subagent's summary; Boussinesq from model memory, not checked).
- `docs/f-reference/f_vf_fluid.md`, `docs/f-reference/f_vf_advect.md`, `docs/f-reference/f_vecfield_type.md`,
  read 2026-12-20. Took: structure.
- Claude's own test code, `scratch/rt/` (gitignored), 2026-12-20: the NumPy movie and three test patches.
  The source and drain rates there are Claude's guesses.

## Amendment A1: Finger mode (Saffman-Taylor)

_2026-12-21, Claude. **Status: asked for by Matt ("I want it as a mode of f_rt"; "Test, then spec"); accepted with Claude's recommendations ("Accept, start mirror", 2026-12-21): Q7 the dial reads "Drive", Q8 it injects until `drop`.**_

A thin fluid pushed from the middle of the frame into a thick one, between two close plates, breaks into branching,
tip-splitting fingers. A new menu, Physics (Weight, Finger), chooses it. Weight is the module as built and must not change.

### Story 7: Finger into your picture
**Given** Physics = Finger, Shape = Image and a connected picture, **when** `drop` is sent, **then** the picture appears,
a small round hole opens in the middle and grows branching fingers that push the picture outward and drag its colors.
**Given** Shape = Down or Ring, **then** the same fingers grow in the built-in color ramp.
**Verify**: test: mirror; manual: Matt looks

### Requirements
- **FR-011** Physics menu, message `physics 0|1`, default Weight. In Weight every outlet matches the current module.
- **FR-012** Finger injects at the center in every Shape. Shape only says whether the picture is the thick fluid.
- **FR-013** Controls in Finger: Buoyancy = injection rate (0 holds still); Viscosity = viscosity ratio; Ripples = grain
  of the plate roughness that sets the branching; Flow and Thresh: Flow as before, Thresh does nothing.
- **FR-014** Mode (Drop, Pour) does nothing in Finger: injection is continuous. `drop` restarts with new roughness.
- **FR-015** Outlets: 0 the look (in Image, picture colors, black where injected), 1 the whole flow (injection
  included), 2 the injected fluid's fraction.
- **FR-016** No blow-up at any dial setting over 1200 frames, on 16:9 and square.
- **NF-004** No added stages; Finger and Weight both stay within NF-001 (5 ms at 1080p). Not measured.

### Open questions (Claude's recommendation first)
- **Q7** Relabel the Buoyancy dial "Drive" (message name stays `buoyancy`)? Or keep the label.
- **Q8** When the frame fills, keep injecting until `drop` (as Q3, no timer)? Or stop by itself.

### Out of scope
A flat front from one edge (not tried), a drain, immiscible fluids with surface tension.

### Sources (A1)
- Saffman and Taylor 1958, Proc. R. Soc. A 245 (the instability). From model memory, not reread. Took: mechanism.
- Tan and Homsy 1988, Phys. Fluids 31 (miscible fingering, vorticity form with log viscosity). From model memory, not reread. Took: method.
- Claude's spike, `scratch/st/` (gitignored), 2026-12-21.

## Amendment A2: in Finger with a picture, its dark areas are the sources

_2026-12-21. Asked for by Matt ("fingers start from dark areas and flow either outward or toward light areas"; "can we
make it inversible with a toggle"). Replaces the center injection when Physics = Finger and Shape = Image._

- **FR-017** Sources are the parts of the picture darker than the **Cut** number box (default 0.35), read from the
  picture as it is now, so video moves them. No central disk.
- **FR-018** The same amount of fluid is drawn out through the other areas, the brightest most, so the flow runs
  toward the light. Drive sets the rate.
- **FR-019** An **Invert** toggle (message `invert 0|1`): light areas are the sources and the flow runs toward the dark.
- **FR-021** In Weight with Shape Image, **Invert** makes the picture's dark parts heavy, live: gravity on the
  picture's density turns round (Thresh then keeps the darkest for Pour). Colors and the density outlet are unchanged.
  Down and Ring ignore it (Matt, 2026-12-21: "add invert to weight mode"; then that it should not need a Drop).
- **FR-022** A **Bend** number (message `bend 0..1`, default 0): how far the picture's brightness pushes the starting
  edge in Down and Ring; 1 is the former fixed strength (Matt, 2026-12-21: the picture's shapes read as bleeding
  through; "add a Bend amount").
- **FR-020** The injected fluid shows in the color it carried from its source, not black or white (Matt, live,
  2026-12-21: "it's great except the fingers are black. can we use the image color?"; replaces FR-015's black).
- A picture that is all source (all black, or nothing connected) fills the frame and does not flow.
- Outlet 1 is the whole flow. Weight, and Finger without Image, do not change.
- **Limit:** the flow's frame wraps around, so light at one edge also pulls from just past the opposite edge. The
  direction is clear when the light is nearer one way round than the other (mirror, T040).
