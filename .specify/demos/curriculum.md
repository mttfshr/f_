# Lesson curriculum

What each chapter of the launcher's Lessons tab teaches. Goals agreed by Matt, 2026-12-28 (Claude's draft); chapters
1 and 2 below are built and passed by Matt. Order of work: what a lesson teaches, then its wording, then its cords. The tab itself
(`src/f_demos/demos.py`) follows chapters 1 to 3 below; chapters 4 and 5 still show the earlier arrangement.

Reader: someone who knows Vsynth. No line compares `f_` with core Vsynth.

## Goals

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

## Chapter 2 (drafted by Claude, agreed by Matt 2026-12-28; all five steps built the same day)

Read from the seven patch files, `docs/f-reference/` and the Advect and Warp codeboxes; not looked at in Max for this draft.

| Step | The idea | Lesson | Verdict |
|---|---|---|---|
| 1 | A small push, repeated on its own result, carries a picture. Advect moves it with the arrows; Warp shifts it against them. Injection feeds the picture in, Decay fades it | **Gap.** A push that builds up (`carry`) | built 2026-12-28; Matt: yes, clear |
| 2 | The push can last too: Fluid keeps a field moving after what stirred it stops | **Gap.** A push that lasts (`lasts`) | built 2026-12-28; Matt: yes, clear |
| 3 | Movement in a picture can be the push | Stir with your hands (`stir`) | reworked 2026-12-28; Matt: yes, clear |
| 4 | One shape can put in color and push together: ink to Advect, impulse to Fluid | Stamp and swirl (`stamp`) | reworked 2026-12-28; Matt: yes, clear |
| 5 | A flow can go around a shape | Around an obstacle (`wake`) | reworked 2026-12-28; Matt: passed |

To Examples: Soap film (`soap`), Fluids that won't mix (`two_fluids`), Fingers and plumes (`plumes`), Wet ink (`ink`). Each runs
its own solver and is worth opening; none teaches a step the chapter needs.

The launcher follows this from 2026-12-28: steps 1 and 2 are in and the four are under Examples.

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

To Examples: What is a tensor field? (`tensor_what`), Strokes with any brush (`brush`), Where flow stretches (`stretch`),
Living brushwork (`brushwork`), Crossed wires (`crossed`). Smooth, Sharpen and Aniso Blur, cut from `grain_read`, go to a
new Examples patch, Settling the grain (`settle`), so each keeps a demo.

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

## Chapter 4 (drafted by Claude, agreed by Matt 2026-12-28; nothing built)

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
