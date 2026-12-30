# Lesson curriculum

What each chapter of the launcher's Lessons tab teaches. The chart below is from 2026-12-29 (Claude's draft, written
into this file on Matt's ask). Chapters 1 to 3 are built and passed, then retitled 2026-12-29 (not yet read by Matt).
Chapter 0 was built and passed the same day. Chapter 4 was built 2026-12-29 (all five steps passed by Matt). Chapter 5 was built 2026-12-29 (all five lessons passed by Matt). Chapter 6 was built 2026-12-29 (all three lessons passed by Matt). Chapter 7 was built and passed the same day. **Chapter 8 (Sound): step 1, Image as waveform, built and passed by Matt
2026-12-29; step 2 passed; step 3 passed, so all three are done.** The launcher
(`src/f_demos/demos.py`) shows the new grouping through chapter 8 (`sand` is in chapter 8 since 2026-12-29, and `hear` under Examples).

Reader: someone who knows Vsynth. No line compares `f_` with core Vsynth.

Rules (Matt, 2026-12-29): text is in a plain technical register; a lesson teaches a technique that connects modules,
not one module's controls (that is a helpfile). There are no "side trips": every group is a numbered chapter.

## Chart

| Chapter | Goal | Lessons |
|---|---|---|
| 0. Orientation | know what `f_` adds inside Vsynth, and read its notation before patching | below |
| 1. Vecfields and displacement | read a picture as a vector at every pixel, and displace another picture with it | Displacement and vecfields · Vecfield basics · Warp displacement direction · Vecfields from luminance · Three uses of one vecfield |
| 2. Advection and fluids | make a push build up over time, so a picture is carried like a fluid | Advection by feedback · Persistent flow with Fluid · Camera motion as fluid force · Stamped dye and force · Flow past an obstacle |
| 3. Tensor fields | find which way edges run, and draw marks along them | Vectors vs. orientations · Edge orientation analysis · Hatching along edges · Authored tensor fields · Advection along orientations |
| 4. Rule-based systems | start a system from a rule, steer it with a signal or picture, and use its output | below |
| 5. Modulation | one moving source drives several things, so the patch performs on its own | below |
| 6. Coordinate transforms | change where each pixel samples, to fold, repeat and project a picture | UV coordinates and polar · Recursive and conformal maps · Lens and dome projection |
| 7. Image processing | separate, delay, mix and print a picture's color and detail | Selective color and tone · Frequency-band processing · Per-pixel time delay · Scanline displacement · Routing and compositing · Convolution and phase swap · Color separation and print |
| 8. Sound | turn pictures and circuits into audio, and show sound as a picture | Image as waveform · Chaotic circuits as audio · Chladni figures |

Chapters 6 to 8 use the existing patches (the former side trips). Chladni figures (`sand`) is in chapter 8 as a
scope (Matt, 2026-12-29). The patch changes its note on a timer and listens to nothing: `f_chladni` takes `note` /
`amp` messages, and an audio front end is not built (gate `P-chladni-audio`). Autostereograms (`hidden`), Per-pixel dynamics
(`dynamics`) and Audio test modules (`hear`) are mostly single-module demos; Claude proposes moving them to Examples.
`dynamics` moved there 2026-12-29, when chapter 7 started.

## Chapter 0: Orientation (on Matt's ask; built and passed by Matt 2026-12-29)

| Lesson | Contents | Source |
|---|---|---|
| f_ and Vsynth | `f_` runs inside Vsynth, on the same cords and render. What each is for: Vsynth's oscillators, mixers and effects work on pictures; `f_` adds modules that also pass vecfields and tensor fields, and simulations with memory. No claim of one improving on the other | new |
| Signal types and notation | The panel dots: top row is inlet types, bottom row outlet types; gray texture, cyan vecfield, orange tensor (audio modules have none). The `vf_`, `tf_` and `a_` name prefixes and the menus' type symbols. Inlets and outlets are counted from 0. One live example of each type | new |
| Mismatched inlet types | What each type does in the wrong inlet: no error, the channels are just read differently | `crossed`, moved from Examples |

## Chapter 4: Rule-based systems (built 2026-12-29)

| Lesson | Contents | Source |
|---|---|---|
| Automata as modulation | An oscillator seeds Rule Row; its history displaces and masks a second picture | `ca_mod`, built and passed by Matt 2026-12-29; replaces `one_rule` |
| Grid automata and fields | CA in Ising mode, a picture as its field, an LFO on temperature; the cells switch between two pictures | `ca_field`, built and passed by Matt 2026-12-29 |
| Reaction-diffusion maps | A picture sets Gray-Scott's feed and kill per point; its slope output warps another picture | `gs_map`, built and passed by Matt 2026-12-29 |
| Growth guided by light | A moving light steers Branch; its flow output advects color along the branches | `tree`, rebuilt and passed by Matt 2026-12-29 |
| Cracks as a force field | Crack's push and flow outputs move a picture; its flash output adds light where cracks open | `crack_force`, built and passed by Matt 2026-12-29; `cracks` moved to Examples |
| Nematic line marbling | Nematic drives Axis Flow and Advect to comb a picture; Hatch lines are blended over it (settings Matt's) | `brushwork`, moved from Examples and rebuilt 2026-12-29 (Matt) |

## Chapter 5: Modulation (built 2026-12-29)

| Lesson | Contents | Source |
|---|---|---|
| Shared modulation sources | One Vsynth LFO, each with its own range, moves all three stages of a feedback chain | `shared_mod`, passed by Matt 2026-12-29 (first build, one LFO into three parameters, read as an LFO demo) |
| Chaotic modulation | The pendulum's four values through `unpack` into a lattice, a warp and a hue shift. The routing matrix in the draft is left out: its messages do not reach these modules without about 40 helper objects | `chaos_mod`, passed by Matt 2026-12-29 |
| Coupled-oscillator triggers | Clocks' bangs strike a wave field and restart Gray-Scott and Branch | `osc_trig`, passed by Matt 2026-12-29 |
| Simulations as sources | A wave field's vecfield warps a picture and its height shades it | `sim_source`, passed by Matt 2026-12-29 |
| Autonomous patches | Gray-Scott, a vortex, Advect and Hatch, run by Clocks and the pendulum | `autonomous`, passed by Matt 2026-12-29 |

## Chapter 6: Coordinate transforms (built 2026-12-29)

| Lesson | Contents | Source |
|---|---|---|
| UV coordinates and polar | The sample point shown as color: unchanged, polar, log-polar; then `f_droste` going the other way | `uv_what`, passed by Matt 2026-12-29 |
| Recursive and conformal maps | `f_droste` and `f_mobius` in both orders, and a `f_poincare` tiling | `zoom`, passed by Matt 2026-12-29 |
| Lens and dome projection | Color, mirrors, lens, then unroll to polar and flip so the center faces front on `f_stereo` | `lens`, passed by Matt 2026-12-29 |

Autostereograms (`hidden`) moved to Examples.

## Examples (patches to open, not lessons; proposed titles)

- Already there: Rain refraction · Pattern and texture modules · Jammed particle marks · Streamline dot styles ·
  Tensor field basics · Custom brush strokes · Strain visualization · Tensor-guided filtering · Soap film simulation · Phase separation in flow · Rayleigh-Taylor fingers · Ink diffusion
- From chapter 5 (in the launcher since 2026-12-29): Faraday waves (`dish`) · Pendulum field (`pendulums`)
- **Deleted 2026-12-29** (Matt: a helpfile counts as coverage): `patterns`, `one_byte`, `avalanche`, `plumes`, `ink`,
  `dynamics`, `hidden`, `meander`, `tensor_what`, `firefly`, `waves`, `modulate`, `cracks`, `hear`. What was worth keeping
  is in the module helpfiles. Where the chapter notes above say one "moved to Examples", it has since been deleted.

## Sources

- Masking between two pictures by multiplying one by the mask, then keying the result over the other (`ca_mod`): from model memory, not checked.

---

# Build records, chapters 1 to 3 (and the superseded chapter 4 table)

Titles below are the ones in use when each was built.

## Earlier goals table (2026-12-28, superseded from chapter 4 on)

| Chapter | By the end, you can... | Needs |
|---|---|---|
| 1. Pushing with vecfields | read a picture as an arrow at every pixel, and use it to push another picture | Vsynth |
| 2. Flow that keeps going | make a push build up over time, so a picture is carried and stirred like a fluid | 1 |
| 3. Lines without heads | find which way the edges in a picture run, and draw marks along them | 1 |
| 4. Pictures that make themselves | start a system from a simple rule, and steer it while it runs | Vsynth |
| 5. Letting it play | have one moving thing drive several controls, so a patch performs without you | any of 1 to 4 |

Side trips: **Bend space** (a warp is a rule for where each pixel looks) and **Sound** (a picture or a simulated circuit as a
sound source). **Examples**: no goal; patches to open and explore. A lesson that teaches no step moves there; none is lost.

## Chapter 1 (drafted by Claude; all five passed by Matt, 2026-12-28)

Read from the patch files and `docs/f-reference/`; not looked at in Max for this draft.

| Step | The idea | Lesson | Verdict |
|---|---|---|---|
| 1 | A push has two directions, and one picture can hold both | Two ways to push a picture (`two_cords`) | keep |
| 2 | Reading a field: red is right, green is down, mid gray is no arrow | What is a vecfield? (`vec_what`) | keep |
| 3 | Which way the picture goes: Warp looks along the arrow, so the picture shifts against it; Gain sets how far | Which way does it go? (`which_way`) | built 2026-12-28; Matt: passed |
| 4 | Making a field: draw one, or get one from a picture's bright and dark | Fields from pictures (`fields`) | reworked 2026-12-28; Matt: tone is good, keep the slider |
| 5 | One field, several uses: bend, smear, focus | What a vecfield can do (`one_field`) | keep, last; its smear leads into chapter 2 |

To Examples: Rain on glass (`rain`), Laid and woven (`woven`), Crowded marks (`crowd`). Each uses a field; none teaches a step.

Step 3 is its own lesson (Matt, 2026-12-28). Its claim was checked in Max the same day (Claude): arrows right move the picture
left, down moves it up, left moves it right, up moves it down. The arrow color is made in view by an RGB mixer (Matt asked
where the color change comes from). Builder: `scratch/demos/which_way.py` (local).
Closing exercise, proposed: swap your own picture into step 4 and push something with it.

`f_vf_split` and `f_vf_prism` have no lesson now that step 4 dropped them; Examples is the likely home.
Done in the launcher, 2026-12-28 (Matt): an Examples group at the end holds those three, and chapter 1 runs in the order above.

## Chapter 2 (drafted by Claude, agreed by Matt 2026-12-28; all five steps built the same day; step 6 added 2026-12-29)

Read from the seven patch files, `docs/f-reference/` and the Advect and Warp codeboxes; not looked at in Max for this draft.

| Step | The idea | Lesson | Verdict |
|---|---|---|---|
| 1 | A small push, repeated on its own result, carries a picture. Advect moves it with the arrows; Warp shifts it against them. Injection feeds the picture in, Decay fades it | **Gap.** A push that builds up (`carry`) | built 2026-12-28; Matt: yes, clear |
| 2 | The push can last too: Fluid keeps a field moving after what stirred it stops | **Gap.** A push that lasts (`lasts`) | built 2026-12-28; Matt: yes, clear |
| 3 | Movement in a picture can be the push | Stir with your hands (`stir`) | reworked 2026-12-28; Matt: yes, clear |
| 4 | One shape can put in color and push together: ink to Advect, impulse to Fluid | Stamp and swirl (`stamp`) | reworked 2026-12-28; Matt: yes, clear |
| 5 | A flow can go around a shape | Around an obstacle (`wake`) | reworked 2026-12-28; Matt: passed |
| 6 | Two fluids can share a frame without blurring together: Cahn-Hilliard picks which flow shows at each pixel | Phase separation in flow (`two_fluids`) | moved from Examples 2026-12-29 (Matt), relaid out; Matt: passed |

To Examples: Soap film (`soap`), Fingers and plumes (`plumes`), Wet ink (`ink`). Each runs
its own solver and is worth opening; none teaches a step the chapter needs.

The launcher follows this from 2026-12-28: steps 1 and 2 are in and the four are under Examples
(`two_fluids` became step 6 on 2026-12-29).

Core Vsynth modules, per lesson (the rule is in [list.md](list.md), "Core Vsynth modules"; render and preview are in all of them):

| Step | Core Vsynth modules | Doing what |
|---|---|---|
| 1 `carry` | `vs_rgb_mixer` | makes the field, as in `which_way`. The picture is that lesson's disc: a puff of it shows which way it travels, which bars do not |
| 2 `lasts` | `vs_lfo`, `vs_wfg_3` | the LFO's texture switches the swirl on and off at Vortex's curl inlet; the bars being carried |
| 3 `stir` | `vs_camera_s`, `vs_wfg_3` | the movement; the bars it stirs (both already there) |
| 4 `stamp` | `vs_lfo` | moves the dot; the dot is hand-written and carries its own color |
| 5 `wake` | `vs_wfg_3` | the stripes, brought into view; the disc stays hand-written, moved by a slider |

The four that move keep the oscillators they have. `ink`'s pens and sheet are hand-written; not looked at for replacement.
**Tested in Max (Claude, 2026-12-28):** `vs_wfg_shapes` gave no single small disc at low Freq; its patcher repeats the
wave outward from the center, so a higher Freq adds rings (read, not tried)
(Square, Rounded square and Circle, with Triangle and Pulse, Freq 1 and 3).

Why, per lesson:

- **Step 1.** `one_field` shows a smear but not how it builds. The direction change is in the code: Advect reads at
  `uv - field * dt`, Warp at `uv + offset`. After `which_way`, a reader expects the opposite. Same picture and same field into Warp and
  Advect, side by side.
- **Step 2.** `stir` is the only place this is said now, and it brings in three new modules at once (`f_vf_lk`, `f_vf_fluid`,
  `f_vf_advect`) and needs a camera. Proposed: one swirl switched on and off on screen, sent to Advect directly and through Fluid.
- **Step 3.** With steps 1 and 2 before it, only `f_vf_lk` is new. The camera loads switched off. Claude has not seen it run with a camera.
- **Step 4.** Now six modules and four ideas. The ink goes only to a preview, not to Advect, so nothing carries it; the fluid is
  only shown as a field. Three Whirls, Streak and Resonate are a separate chain. Cut to dots, Stamp, Fluid, Advect.
- **Step 5.** The bars' oscillator sits outside the opening window. The wake takes about half a minute to start (per the patch's own
  text). Warp and Advect repeat step 1's contrast; Advect alone may be enough.
- **The four that move** open with some causes out of view: `soap`'s LFO, `two_fluids`' two oscillators, `ink`'s pens. Worth fixing
  later, not needed for the move.

Left without a lesson if `stamp` is cut: `f_vf_streak`, `f_vf_resonate`, `f_vf_vorticity` (this demo is their only one). Every module should be in at
least one demo, so the cut half is its own Examples patch, Streaks and echoes (`whirls`, built 2026-12-28).

## Chapter 3 (drafted by Claude, agreed by Matt 2026-12-28; all five steps passed)

Read from the eight patch files, `demos.py`, `f_tensor_type.md` and the top of each `f_tf_` note (and `f_brush`); not
looked at in Max for this draft. The chapter's words for a tensor field: a line with no head at each pixel, and how sure it is.

| Step | The idea | Lesson | Verdict |
|---|---|---|---|
| 1 | Along an edge there is a line but no way round it. The two sides of a bar give opposite arrows and the same line | Arrows disagree, lines agree (`compare`) | built 2026-12-28; Matt: passed |
| 2 | A picture's own edges give the lines (Tensormap), and Glyph draws them: angle is the direction, length is how sure. Radius sets how wide an area decides | Reading the grain (`grain_read`) | built 2026-12-28; Matt: passed |
| 3 | Marks can run along the lines: Hatch draws brush strokes. Angle 0 and 180 are the same line | What a tensor field can do (`strokes`) | built 2026-12-28; Matt: passed |
| 4 | Lines can also be set by hand, and laid over a picture's | **Gap**, from the cut parts of `tensor_what` and `strokes` (`draw_lines`) | built 2026-12-28; Matt: passed |
| 5 | To move a picture along the lines, give them a way to go: Axisflow makes a vecfield, Advect carries it | **Gap**, from the right half of `stretch` (`along`) | built 2026-12-28; Matt: passed |
| 6 | The mark can be any picture | Custom brush strokes (`brush`), listed after step 3 | moved from Examples 2026-12-29 (Matt); his look owed |

To Examples: What is a tensor field? (`tensor_what`),
Living brushwork (`brushwork`), Crossed wires (`crossed`). (`brush` became step 6 on 2026-12-29. `settle` and `stretch` were deleted the same day (Matt): neither made
an effect worth chasing. Smooth, Sharpen, Aniso Blur and Strain are covered by their helpfiles.)

Core Vsynth modules, per lesson (inferred from the inventory; none tried):

| Step | Core Vsynth modules | Doing what |
|---|---|---|
| 1 | `vs_wfg_3` | the bar, if a soft bar can be had from it; else the hand-written one stays |
| 2 | `vs_wfg_3`, `vs_wfg_rad` | straight and round edges to read, in place of the hand-written picture |
| 3 | `vs_wfg_3`, `vs_lfo` | the moving picture |
| 4 | `vs_lfo` | turns Angle |
| 5 | `vs_wfg_3` | the picture being carried |

Why, per lesson:

- **Step 1.** `compare` is the one patch that says why a tensor is not a vecfield, and it comes third now. It follows
  chapter 1 directly: same arrows, new thing. Its Seeds and Glyph panels sit far outside the window.
- **Step 2.** Four chains and five tensor modules now; only reading and drawing are needed. The window is 1460 wide.
- **Step 3.** Six modules and two ideas now. The first hatch chain alone is the step. The 180 claim is `tensor_what`'s.
- **Step 4.** Author and Blend. It could be dropped: the goal (find the edges, draw along them) is met by step 3.
- **Step 5.** Links back to chapters 1 and 2. It is past the goal's wording too, and could stay an Examples patch.
- **The five that move.** `brush` changes the mark, not the idea. `stretch` reads stretch in a flow, not edges.
  `brushwork` is a solver that grows its own lines (nearer chapter 4). `crossed` is reference: four mix-ups at once.

Coverage if this is agreed: every module in the eight patches is still in a lesson or an Examples patch.

## Chapter 4, earlier table (agreed by Matt 2026-12-28; superseded 2026-12-29)

Read from the six patch files and the What it does and Controls parts of the module notes; not looked at in Max for
this draft. The chapter's words: a rule is applied again and again to its own result; you steer it while it runs.

| Step | The idea | Lesson | Verdict |
|---|---|---|---|
| 1 | A rule, repeated, builds a pattern. Here the whole rule is one number, and changing it leaves a band in the history | **Gap**, from the left of `one_byte` (`one_rule`: Rulerow) | new |
| 2 | Every cell of a grid follows its neighbors, from noise. One dial moves it between order and noise | **Gap**, from the right of `avalanche` (`neighbors`: CA, Ising) | new |
| 3 | A rule over continuous amounts grows shapes. Regime picks the kind; Drop seeds more while it runs | **Gap**, from `patterns` (`chemicals`: Gray-Scott) | new |
| 4 | A picture can steer it from place to place: a tree grows into the light and pulls back when it leaves | A tree seeks light (`tree`) | rework |
| 5 | What it makes can drive other modules: cracks give a field that pushes a picture | Cracking paint (`cracks`) | rework |

To Examples: `patterns`, `one_byte`, `avalanche` (each unchanged, so CGL, KS, Wilson-Cowan, Substitution, Bitfield and
Sandpile keep a demo) and `meander`.

Core Vsynth modules, per lesson (proposed; none tried):

| Step | Core Vsynth modules | Doing what |
|---|---|---|
| 1 | none | the Rule number is changed by hand or by message boxes, so each change is seen |
| 2 | `vs_lfo` | sweeps Temp |
| 3 | none | Regime and Drop are played by hand |
| 4 | `vs_lfo` | moves the light, which stays hand-written (Branch wants small bright shapes on dark) |
| 5 | `vs_wfg_3` | the bars being pushed (already there) |

Why, per lesson:

- **Steps 1 to 3.** Each of the three current patches shows three or four modules side by side, so none teaches one idea.
  The order goes from a rule you can say in a sentence, to a grid, to shapes.
- **Step 4.** Steering by dial is in steps 1 to 3; steering by picture is new here. The glow and the warp can go.
- **Step 5.** Past the goal's wording, and it uses chapter 1's Warp, though the chapter needs only Vsynth. The easiest
  step to drop.
- **Meander.** A second picture-steered grower, the same idea as step 4.
