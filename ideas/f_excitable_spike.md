---
theme: simulation
status: built
checked: 2026-12-22
summary: Spike: excitable media (FitzHugh-Nagumo, Barkley) in the f_gs explicit stepper. Answered; led to the stimulus-driven module f_fn, which is built.
axes: emergent, matter, field
---

# f_excitable_spike — kinetics, keep-alive, motion driver, distinctness and cost for `f_excitable`

_**Built as `f_fn`** (named `f_excitable` until 2026-12-18): `docs/f-reference/f_fn.md`, seen live by Matt 2026-12-18, `.specify/stable/f_fn/`. "Not built" below is out of date (corrected 2026-12-22, Claude)._

_History: 2026-12-17, Claude offline (NumPy only; no Max, no GPU, no bench). Matt asked for a spike before any module (session brief from the generator survey). Script `ideas/f_excitable_spike.py`; pictures and JSON in `scratch/experiments/excitable_spike/` (gitignored, regenerate with the script). Everything below is **observed in NumPy** unless it says **inferred**. Nothing was seen live by Matt._

Notes this answers: `ideas/f_excitable.md` (open questions 1, 2, 4), `ideas/excitable_motion.md` (motion as the stimulus). Stepper precedent: `ideas/f_rd_stepper_spike.md`.

## Recommendation (up front)

**Build, narrowly, and only as the stimulus-driven module** (`excitable_motion.md`'s framing): a texture or frame-to-frame motion launches waves in a medium that otherwise rests. **Do not build it as an autonomous spiral generator**: seeded alone it looks like another spiral generator next to `f_cgl` and `f_wc` (section 4). Do not fold it into `f_wc` (different mechanism, no fronts). Folding into `f_gs` is possible at the codebox level (same stepper, same pass / step / encode layout) but not as a regime: it needs a stimulus inlet, a previous-frame hold and a different panel, so it would be a sibling module reusing `f_gs`'s pipeline. If Matt wants spirals only, **drop it**. This is a recommendation; no spec is written.

First-build lean, if Matt says go: FitzHugh-Nagumo form at `h` 1, `a` as the excitability dial, `eps` 0.01 to 0.1, fixed 8 substeps, simulated at the `f_gs` grid (640 x 360) and upsampled, stimulus by plain frame difference. Barkley stays an option for a sharper, noisier second regime (section 1).

## 1. Kinetics and a stable explicit step

Forward Euler, 5-point Laplacian on `u` only (`v` does not diffuse), float32, periodic unless noted, as in the `f_gs` stepper. `h` is model length per texel. Seed: a broken wave (wave segment with a refractory tail behind it, rest elsewhere) that curls into a counter-rotating spiral pair. Period = mean time between upward crossings of `u` through the threshold at 16 probe rows; "stable" = finite and the same period and tip count as a finer `dt`. N = 160, T = 240 (`pass kin`).

| Form | Constants | `h` | Largest stable `dt` (finer ones agree) | Blew up at | Period P | Substeps per rotation (P / `dt`) | Front speed, texels per substep | Wavelength (c P) |
|---|---|---|---|---|---|---|---|---|
| FHN `du = u - u^3/3 - v + lap(u)/h^2`, `dv = eps (u + a - b v)` | eps 0.08, a 0.5, b 0.8 | 1 | 0.2 (0.8 of the diffusion limit `h^2/4`) | 0.24 | 38.8 | 194 | 0.21 | 41 texels |
| FHN | eps 0.04 | 1 | 0.2 | not tried | 53 | 267 | 0.22 | about 59 |
| FHN | eps 0.02 | 1 | 0.2 | not tried | 80 | 400 | not measured | not measured |
| FHN | eps 0.01 | 1 | 0.2 | not tried | 133 | 667 | not measured | not measured |
| FHN | eps 0.005 | 1 | 0.2 | not tried | no sustained spiral by T = 600 | | | |
| FHN | eps 0.08 | 1.5 | 0.2 (0.45 ran but gave 66 tips of grid-scale noise, **inferred** front under-resolved) | 0.5 | 38 | 191 | 0.14 | |
| Barkley `du = u(1-u)(u - (v+b)/a)/eps + lap(u)/h^2`, `dv = u - v` | eps 0.02, a 0.75, b 0.06 | 0.4 | 0.03 (0.75 of `h^2/4`) | 0.04 | 4.1 | 137 at 0.03, 205 at 0.02 | 0.28 at 0.03 | 38 texels |
| Barkley | eps 0.02 | 0.6 | 0.04 | 0.06 | 4.3 | 108 | 0.23 | 25 texels |
| Barkley | eps 0.005 | 0.4 | 0.01 | 0.02 | 3.5 | 350 | 0.17 | |
| Barkley | eps 0.001 | 0.4 | 0.0025 | 0.005 | 4.2 | 1,680 | 0.07 | |

What this settles:

- **Both forms work; the step count is the same order.** About 200 substeps per spiral rotation for the good settings of either (FHN eps 0.08; Barkley eps 0.02). At 8 substeps per frame that is 24 to 26 frames per rotation (0.8 s at 30 fps); at 4 substeps, 1.6 s.
- **The note's timescale spread of 1000 (`eps` 0.001) is not usable in FHN form and costly in Barkley form.** In FHN, `eps` multiplies the slow variable: it costs no stiffness, but the period grows (about `eps^-0.6`: 39, 53, 80, 133 for eps 0.08 to 0.01) and by eps 0.005 the spiral did not establish in T = 600. Usable FHN range is `eps` 0.01 to 0.1, a spread of about 10 to 100, not 1000. In Barkley form `eps` is in the fast variable, so a small `eps` is stiff: the stable `dt` falls to about 2.5 `eps` and eps 0.001 needs 1,680 substeps per rotation, 8 times the eps 0.02 setting, with fronts crawling at 0.07 texels per substep. The 1000 spread belongs to the Allee-type `FNWaves` preset (an `eps` 0.001 slow species), which this spike did not run.
- **Front speed is bounded by the stepper: about 0.2 texels per substep** (0.07 to 0.28 across all settings). At 8 substeps a front moves about 1.7 texels per frame (FHN), so it takes about 380 frames (12.7 s) to cross 640 texels; at 16 substeps, half that. The `rate` dial cannot beat this: `dt` is at its limit at `rate` 1.
- **Rate dial:** as in `f_gs`, `dt = rate x dtmax`, with `dtmax` = 0.2 at `h` 1 (FHN) and a fixed substep count. `rate` 0 holds the picture. **Substeps:** 8 is the working default; 4 and 16 are the sensible alternatives.
- **Which kinetics:** FHN for a first build. Its excitability dial `a` was swept (below), its recovery dial costs no stability, and its fronts (several texels wide at `h` 1) upsample cleanly. Barkley's fronts are about 1 texel at `h` 0.4, sharper, and it turned out livelier under noise (section 2), but its dials `a` and `b` were not swept, and its `eps` ties cost to the dial.
- **Excitability dial (FHN, b 0.8, eps 0.08, N = 128, T = 500, `dt` 0.1; `pass sweep`):** `a` 0.3 and 0.4 are **not excitable**: the rest state is unstable (Jacobian trace +0.29, +0.07) and the whole medium oscillates, which is the `f_cgl`-like regime. `a` 0.5 and 0.6 sustain the spiral pair; `a` 0.7 is excitable but the spiral dies (waves remain, no cores). So `a` of about 0.45 to 0.7 is the useful range, and the low end is the edge of oscillation.
- **Correction to `f_excitable.md` (inferred from its own constants):** the `FitzHugh-Nagumo-Spirals` preset (eps 0.02, a 0.5, b 0.6) has an unstable rest state (trace +0.19 by my calculation) and in NumPy it blinks as a bulk oscillator from a flat start (excited fraction cycling 0 to 1 and back). It is an oscillatory medium, not an excitable one, so it is the wrong reference for this module. The preset file itself was not reopened for this spike; the constants are as the note lists them.
- **Float32:** all runs float32; no float64 comparison was made. **Edges:** see section 2.
- **Grid size:** stability is local (`dt` against `h^2`), so the 128 to 256 texel runs should carry to 640 x 360; **not run at that size**.

## 2. Keeping it alive (open question 1)

192 x 192 (`pass alive`, FHN eps 0.08 a 0.5 T = 600, about 15 rotations; Barkley T = 300, about 73 rotations) and 128 x 128 long runs (`pass long`, 4 random seeds per row: FHN T = 8,000, about 206 rotations; Barkley T = 1,600, about 390 rotations). A "kick" is a 3-texel-radius blob set to excited. Noise rate is kicks per rotation per 10,000 texels.

| Driver | Result |
|---|---|
| None (one kick in a quiet medium) | **Dies.** The wave runs round the torus and is gone by t = 150 (FHN) or t = 37 (Barkley). Excitable media do not self-sustain from rest. |
| **Spiral-pair seed, periodic** | **Persists in 8 of 8 long runs** (4 seeds x 2 kinetics, N = 128): exactly 2 tips throughout, never extinguished. The picture is a regular pair of big spirals: alive but orderly and repetitive. |
| Spiral-pair seed, reflecting walls | 8 of 8 persist; walls nucleate extra spirals (2 to 16 tips). Livelier than periodic. |
| Pacemaker patch (FHN: radius-4 patch with `a` 0) | Target rings, then spirals; sustained to T = 600 (28% excited). Barkley: the same trick with `b` negative did not work (blow-up; unresolved, not pursued). |
| Slow noise driver | FHN: 0.3 per rotation gives bursts that fade to nothing; 1 gives intermittent rings; **4 sustains** (22% excited, about 3 tips) as rings plus a few spirals. **Barkley: 0.3 sustains** (24% excited, 3 tips) and **1 and 4 develop spiral turbulence** (46 and 97 tips) with no seed and no pulse. At 640 x 360 and 8 substeps, 4 kicks per rotation per 10,000 texels is of order 4 kicks per frame (**inferred**). |
| Refractory floor | **Not tested.** The nearest thing, pushing the rest state toward threshold, is the `a` dial above, and past its edge the medium becomes a bulk oscillator (not wanted). |

Pick: **a spiral-pair seed on `reset`, plus an optional weak noise re-seed** so a field whose spirals ever annihilate does not go dark; none of the 16 long runs did, so the noise is insurance, not a need. With a stimulus inlet connected, no keep-alive is wanted: the quiet medium *should* go still when nothing moves. So the keep-alive is a menu, not a mechanism: Reactive (rests), Seeded, Noise. **Boundary (open question 4):** periodic makes a clean spiral pair; walls make a busier field and match a real frame edge. Both run; `f_gs` is periodic, so periodic is the cheap default and walls (a clamped sample at the edge) a later option. Walls change the look (extra tips), unlike `f_gs` where they only draw stripes at the border.

## 3. Motion driver

Synthetic input (`pass motion`): a bright disc (radius 12) moving across a 256 x 144 field at a constant speed; FHN eps 0.08 a 0.5, 8 substeps per frame so the front moves 1.7 texels per frame; walls; each frame `u += gain x stimulus`, clamped at 1.8, below a 0.02 noise floor, gain 3.

| Disc speed (texels per frame) | What it does |
|---|---|
| 0.5 (slower than the front) | Concentric rings radiate from the disc and outrun it; 22% of the field excited. |
| 2 (about the front speed) | A single wedge hugging the leading edge; about 7% excited. The wave cannot leave the object. |
| 6 (3.5 times the front) | A **V-shaped wake** (a Mach cone) with a long dark refractory tail behind the object. |

So the look is set by the ratio of object speed to front speed, and the front speed is a stepper limit (section 1): a fast mover in a camera shot always lands in the V-wake regime unless substeps are raised.

**Frame difference against `f_vf_lk` as the stimulus.** Absolute difference, positive-only difference and the magnitude of a Lucas-Kanade flow (my own single-scale stand-in: 7 x 7 box window, determinant mask; **not** `f_vf_lk`) gave the same shapes for the clean disc. Positive-only difference fires only the leading edge, so there is no tail kick; absolute difference fires both edges. LK spread the stimulus over about 1.2 to 1.5% of cells against about 0.05 to 0.8% for the difference, with no visible gain. On a drifting smooth texture, absolute difference exceeds the noise floor on 39% of cells: at gain 3 the field floods with blobs, at gain 0.8 nothing launches (the gain acts as a motion threshold). LK on the same texture excited far fewer cells, which I read as my determinant mask rejecting low-gradient texture (**inferred**), so I draw no conclusion about `f_vf_lk` on texture.

**Verdict: plain frame difference is enough for the first build.** It is one pass and one held previous frame, no neighbors read; the scalar kick uses no direction, so LK's vector adds nothing yet. A real argument for `f_vf_lk` is noise robustness and confidence gating on camera video; that was **not tested** (synthetic input only; a real clip is needed, which is Matt's to supply). Also open: a stimulus that adds a vecfield's magnitude could be an optional inlet later.

## 4. Distinctness from `f_wc` and `f_cgl`, plainly

- **As an unforced spiral generator it is another spiral generator.** The FHN and Barkley spiral pictures (pair of spirals, arms of constant width, cores) are the same kind of image as an `f_cgl` spiral field or an `f_wc` web with a spiral. Someone shown only a still would not tell them apart reliably (my view from the contact sheets; no side-by-side test).
- **What differs, measured:**
  - **A true rest state.** Two kicked rings collide and annihilate; the field returns to a uniform rest (excited fraction 0 by t = 120, `u` range 1e-6 wide). `f_cgl` has no rest: 83% of its field has |A| above 0.5 at T = 600 (N = 128, c1 2, eps -1).
  - **A threshold response.** A kick in a quiet FHN medium launches a ring that travels the whole frame. In the `f_wc` NumPy mirror (N = 128, 8-bit; one kick size, 0.6 for 20 frames) a kick gives a small smooth bump (E spread 0.017) that dies to 0.001 in about 400 frames: no front, no travel. A caveat: one kick size and one setting; `f_wc` is tuned for form constants, not tested as excitable media.
  - **Wave shape:** a sharp leading edge and a long refractory tail; waves annihilate rather than pass through or form shocks.
- **So the distinct thing is the reaction to input**, which is the motion idea, not the spirals. `f_ca` forest fire is the discrete cousin; not compared.

## 5. Cost (inferred; no Max run)

From `docs/f-reference/f_gs.md` Cost and the tier 2 results in `ideas/f_rd_stepper_spike.md`: the `f_gs` substep is at most 0.316 ms at 640 x 360 (0.38 ms at 1024^2), all **upper bounds**. An excitable substep reads the same 5 texels of a 2-channel state and does about the same arithmetic (a cubic for FHN, a divide for Barkley), so **inferred**: the same, at most about 0.32 ms.

| Setting | Substeps only, 640 x 360 | Against targets (2 ms typical, 5 ms heavy) |
|---|---|---|
| 4 substeps | at most 1.3 ms | inside typical |
| **8 substeps (default)** | **at most 2.5 ms** | at the typical line by the bound; the bound is loose |
| 16 substeps | at most 5.1 ms | at the heavy line |
| 8 substeps simulated at 1080p | 0.38 ms per substep at 1024^2 doubled is about 0.75 ms, so about 6 ms | **over 5 ms** |

On top: the stimulus pass and a held previous frame (one pass, new, unmeasured), and the encode (`f_gs`: at most 2.5 ms to 1080p, an upper bound). Added naively the default is about 5 ms by upper bounds, which is a ceiling, not an estimate (`f_gs` at 32 substeps, bound 10.1 ms, ran fine live per Matt). **So: simulate at the `f_gs` grid or smaller and upsample; do not simulate at 1080p.** `P-cost-over` is not touched: nothing is built.

**Is a Max cost tier warranted?** Not before Matt decides to build. The step cost is covered by the `f_gs` bench; only the stimulus pass is new, and the build's own bench would measure it. If Matt wants the cost pinned first, one scratch bench of the FHN step and the stimulus pass at 640 x 360 would do it; that needs Matt's go (Max in the foreground).

## What was not done

- Barkley `a` and `b` dials not swept; FHN `b` not swept.
- Pacemaker for Barkley not working; the `FNWaves` (Allee) preset not run.
- No run at 640 x 360; no float64 comparison; spiral death was not mapped (no long run at `a` 0.7).
- `f_vf_lk` itself not used; real video not used; the `f_wc` comparison is one setting.
- No tier 2 (Max) and no look by Matt.

## Gate

`P-pattern-gen` (excitable stays held until Matt picks it). `P-cost-over` not touched.

## Sources

- FitzHugh-Nagumo and Barkley kinetics, the spiral-seed technique (broken wave, phase defect) and the Jacobian-trace excitability test: **from model memory, not checked** (names FitzHugh 1961, Nagumo et al. 1962, Barkley 1991 are the usual attributions; details, and the Barkley constants a 0.75, b 0.06, eps 0.02, are recalled). The FHN constants (eps 0.08, b 0.8) are the usual ones; `a` 0.5 was chosen from our own sweep.
- VisualPDE `FitzHugh-Nagumo-Spirals` constants: as listed in `ideas/f_excitable.md` (observed there 2026-11-28); not reopened. The oscillatory classification is our calculation.
- `ideas/f_rd_stepper_spike.py` and `docs/f-reference/f_gs.md`: our own stepper layout and cost bounds. Took: structure.
- `tests/modules/wc/wc_parity_mirror.py` (GPLv3 translation of Michael Rule's webgpgpu, in this repo): imported and run for the one comparison in section 4; no code copied. Took: nothing.
- `ideas/f_cgl_spike.py` split-step scheme: our own, reused for the `f_cgl` comparison.
