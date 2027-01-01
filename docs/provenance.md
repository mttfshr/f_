# Provenance: is what we are doing fair?

_Written 2026-12-12 (Claude), from the source audit of that week. A working guide for
development, not legal advice. License questions that matter go to a lawyer._

Read this before building from anything we researched: a repository, a shader, a paper, a
web page, an installed package, or a snippet an assistant produced.

## The barometer

Ask three questions of each borrowing:

1. **What came across:** an idea or method, particular choices (constants, structure), or the
   code itself?
2. **What do the author's terms allow?**
3. **Would the author think our credit is honest** if they read it beside our code?

| Level | Meaning | What to do |
|---|---|---|
| **Green** | Published method or textbook math, our own code | Cite it |
| **Yellow** | Followed one particular work closely, or took code whose license we meet | Credit it by name and say what we followed |
| **Orange** | Took its arbitrary choices or structure, or its terms are unclear | Settle the terms, or re-derive |
| **Red** | Took code against its license, or without the notice it requires | Fix before shipping |

Learning a technique from someone's example and crediting them is ordinary. The concern is
their particular expression, and their terms.

## Common knowledge, or someone's work?

Many people reach a method on their own. Far fewer reach the same arbitrary constants. These
four get lumped together but behave differently (mostly US law):

| | What it covers | Does arriving independently help? |
|---|---|---|
| **Copyright** | The code and other expression, not an idea, algorithm or method [1] | Yes: similarity by chance is not copying [2] |
| **Patents** | Specific claimed inventions, for 20 years from filing [3] | Generally no [4], and non-commercial or research use is no general exemption [5] |
| **Academic norms** | Credit for ideas | You still cite the origin if you know it |
| **Community norms** | Shader and creative-coding courtesy | A nod is expected for a distinctive trick |

- **A paper's method** can be implemented and cited. Code released with a paper has its own
  license. Patents are the exception to watch.
- **Code with no license** is under exclusive copyright by default: it is not free to copy [6].
- **Shadertoy:** authors own their shaders and choose the license. A shader with no license
  stated is under CC BY-NC-SA 4.0 [7]. Read the top of the code first. The share-alike term
  matters here: an adaptation would have to carry that license, and `f_`'s CC BY-NC 4.0 with
  its paid-work permission is not the same. Treat an unlicensed shader as orange at best.
- **Expired examples:** the patents on simplex noise [8] and marching cubes [9].

There is no bright line between common and special. These signs help (judgment, not law):

- **Common:** in textbooks without attribution, written by many unrelated projects, has a
  generic name. Central-difference gradients, Rec. 601 luma weights.
- **Named method:** known by its author or paper. Stam's FFT fluid solver, phasor noise. Use
  it and cite it.
- **Someone's piece of work:** one recognizable origin with its own tuned numbers or look.
  Hoskins' hash, `f_quasi`'s first constants. Check the terms.

A quick test is to search. Many unrelated write-ups with nobody credited suggests common
knowledge; everything leading back to one person suggests theirs.

Sources, read 2026-12-12 by Claude offline, passages only:

1. https://www.law.cornell.edu/uscode/text/17/102 (subsection b)
2. https://www.law.cornell.edu/supremecourt/text/499/340 (Feist v. Rural)
3. https://www.law.cornell.edu/uscode/text/35/154
4. https://www.law.cornell.edu/uscode/text/35/271 (liability is "without authority"; no
   general independent-invention defense appears there, an inference from the text).
   https://www.law.cornell.edu/uscode/text/35/273 is a narrow one for prior commercial use.
5. https://biotech.law.lsu.edu/cases/ip/patent/madey_v_duke_ca.htm (experimental use is
   "very narrow and strictly limited")
6. https://choosealicense.com/no-permission/
7. https://www.shadertoy.com/terms (text pasted by Matt, 2026-12-12)
8. https://patents.google.com/patent/US6867776B2/en
9. https://patents.google.com/patent/US4710876A/en

## Hot spots in how we work

- **Mine, then build.** The biggest one. An agent reads source code, the idea note carries
  its details forward, and the spec adopts them as "source values".
- **Recall without reading.** An assistant can produce a well-known snippet from training
  with nothing in any log. Only comparing against known code catches this. Hash functions are
  the likely example.
- **Confident records.** "No outside source" and "no code was taken" were written where
  nobody had checked that far.
- **Neighbors' code.** Reading installed Vsynth and Jitter Tools files is how we learn the
  platform, and also how code or structure comes across.

## Habits

1. Record the source and its license in the note the first time it is read ("Recording sources").
2. Specs describe behavior and math, not a source's constants or structure.
3. Decide about GPL, unlicensed or unclear sources before building, not after.
4. Write "no source recorded" or "no source consulted that we know of", never "original".
5. When a module was built from a source we read, compare the two before the first commit.
6. When a match turns up and nobody knows how, say "matches X". Do not claim independent
   arrival.

## Recording sources

Notes are taken while working; preflight only confirms they arrived. Start the `## Sources`
list in the idea note and carry it into the spec. One line per source:

```
- <title or name> (<author>), <URL or path>, read <YYYY-MM-DD>. License: <as the page states it | none stated | not checked>. Took: <idea | formula | constants | structure | code | nothing>.
```

- A spec written from an idea note names the note: `- Idea note: ideas/<file>.md`. Preflight
  follows that line, then checks that each linked source (other than `Took: nothing`) appears in
  the reference doc. With no spec, name the note in the doc's Provenance section.
- A technique supplied from training with nothing opened: `- <technique>: from model memory, not checked.`
- Something read and not used still gets a line, with `Took: nothing`.
- Vsynth, Jitter Tools and other installed code count as sources.

### In the reference doc

`docs/f-reference/<module>.md` is the record for a module; the helpfile, `package/credits.md`
and the level table below summarize it. Condense the source lists into:

```
## Provenance

- **Used:** each source that shaped the shipped module, with its link and what came across.
- **License and notices:** terms that apply, with the file in `package/licenses/`, or "none needed".
- **Ours:** what was designed or derived here.
- **How known:** recorded at the time, traced later (date), or unknown.
```

With no source on record, write "no source recorded", never "original".

### In the helpfile

A short credit line in the References block and the link to the doc. `docs/` is not in the
installed package, so the link is the web address:
`https://github.com/mttfshr/f_/blob/main/docs/f-reference/<module>.md`. Borrowed code also names
its author and license. With nothing to credit, the link alone.

## Re-deriving

Asking an assistant to rewrite code it has already read does not make it independent. A
re-derivation needs a description of behavior only, a fresh session with the source off
limits, and a comparison afterward. Recall from training is still possible, so keep the
credit.

## Tracing where something came from

Date the matching line in git, then search for the source's name, file name and distinctive
strings in what was open before that date. How far the records reach, checked 2026-12-12:
git from 2026-05-23, Claude Code session logs (`~/.claude/projects/`) from 2026-09-15, omp
logs (`~/.omp/agent/sessions/`) from 2026-10-17. Verdicts: **read before the code**, **no
record of access**, **unknown** (the code is older than the logs). An empty search is not
proof of independent arrival.

## Levels by module, 2026-12-12

A snapshot, not a live list; `package/credits.md` and `package/license.md` are the record.
These are Claude's judgments from the source audit of 2026-12-11 and 12 and the fixes made
since. **Green means nothing of concern was found**, not proven original: the audit searched a
set of likely sources. **Unknown** means our own docs record no source, so there is little to
compare against. `f_a_decorrelate_inner`, `f_chladni_audio`, `f_search`, `f_texrouter` and
`f_util_vary_row` were examined by a smaller model, which is weaker evidence.

Red 0, orange 4, yellow 23, green 40, unknown 14 (`f_pendulum_field` added 2026-12-15 as Green, `f_pendulum_lfo` the same day). `f_ca` added 2026-12-17 as Yellow and `f_sandpile` as Green, `f_rivalry` as Green, `f_fn` as Green (2026-12-18; not in the counts). `f_stipple` went from Green to Yellow 2026-12-24 (counts updated). `f_sirds` went from Orange to Yellow 2026-12-25 (Matt).

| Module | Level | Why |
|---|---|---|
| `f_a_ripple` | Orange | Reproduces choices in a MATLAB deposit that states two different licenses; the MATLAB was not compared. |
| `f_cmap` | Orange | Keeps the webgpgpu example's constants; GPLv3 source, effect undecided. Paused, but its patcher ships. |
| `f_quasi` | Orange | Source read before the spec; keeps its wave and octave counts and loop structure; GPLv3 source, effect undecided. |
| `f_timemap` | Orange | Follows `jit.fx.tp.delay` and `tp.warp`; Cycling '74's reuse terms not checked. |
| `f_sirds` | Yellow | Follows a GPU Gems chapter, credited; two formulas match, no copied code found (2026-12-25). Matt: NVIDIA's terms don't matter here, we are fine (2026-12-25). |
| `f_a_decorrelate` | Yellow | Follows the published equations and the deposit's behavior where they differ; same deposit as `f_a_ripple`. |
| `f_a_purr` | Yellow | Clustered tempo runs follow Purrli, credited; no code taken, run length our own. |
| `f_attractor` | Yellow | Chua's circuit follows Rizzuti 2025 (CC BY 4.0), credited; Duffing and Lorenz are textbook equations; our own codeboxes, script and tables. Added 2026-12-27. |
| `f_blend` | Yellow | Ports W3C formulas, with the W3C notice included. |
| `f_bitfield` | Green | The bytebeat idea, credited; our own codebox and formulas, no code or constants taken. |
| `f_firefly` | Green | Curve and pull rule from Mirollo and Strogatz 1990, credited; near pull with far push, guard and code ours. |
| `f_caustic` | Yellow | Scene follows Vsynth's `vs_xyz_disp` object chain, credited. |
| `f_cgl` | Yellow | Hoskins' hash, MIT notice included. |
| `f_engrave` | Yellow | Permutation hash (MIT notice); follows phasor noise, cited. |
| `f_gs` | Yellow | Gray-Scott equations and two feed/kill pairs from VisualPDE (MIT), credited; Hoskins' hash, MIT notice included. |
| `f_ks` | Yellow | Hoskins' hash, MIT notice included. |
| `f_brush` | Green | Layout idea from Vsynth's movie source. |
| `f_lfo` | Yellow | Reproduces `vs_lfo`'s interface and behavior, credited. |
| `f_modules` | Yellow | Menu script takes Vsynth's `addmod.js` routine, credited. The "New patch" script follows `vs_newpatch.js`, credited. |
| `f_nematic` | Yellow | Hoskins' hash, MIT notice included. |
| `f_rt` | Green | Stam's published method through `f_vf_fluid`, two textbook instabilities; our own codeboxes and constants, no code taken. |
| `f_pendulum_field` | Green | Own equations, hand-derived and checked in a NumPy mirror; no outside code or constants (the Hoskins hash used by the removed kick control is gone). |
| `f_pendulum_lfo` | Green | Own engine on `f_pendulum_field`'s hand-derived equations; no outside code or constants. |
| `f_particles` | Yellow | Built on `f_caustic`'s scene. |
| `f_substitution` | Green | Classical substitution figures and Gray code from memory; our own codebox. |
| `f_ca` | Yellow | Rule list and trail idea from webgpgpu; code written here, compared (forest page not). |
| `f_faraday` | Yellow | Hoskins' hash, MIT notice included. The equation is textbook (Swift-Hohenberg); two papers and two pages read for ideas and formulas, no code taken; our own codeboxes and constants. Added 2026-12-24. |
| `f_soap` | Yellow | Equation 2 and its fitted numbers from Wyman, Sloan and Shirley 2013 (paper CC BY-ND 3.0; formula only, no text or code), credited. Draining and hole laws from papers, flow after Stam through `f_vf_fluid`; no code taken. Added 2026-12-25. |
| `f_branch` | Green | Space colonization (Runions, Lane, Prusinkiewicz 2007) from memory, checked against the paper afterward; our own script, codeboxes and constants. Added 2026-12-23. |
| `f_crack` | Green | A net of breakable springs from memory, compared with two papers afterward; our own script, codeboxes and constants. Added 2026-12-23. |
| `f_meander` | Green | Differential growth of a curve from memory, not checked against a source; our own script, codeboxes and constants. Added 2026-12-27. |
| `f_jam` | Green | Contact is Max's own `jit.phys`; jump flooding from model memory; our own script and codeboxes. |
| `f_rain` | Green | Drops that hold, slip and join, summed bumps and bending by slope from memory; three rain shaders and one paper read before the script, nothing taken; our own script, codeboxes and constants. Added 2026-12-24. |
| `f_sandpile` | Green | The Abelian sandpile from memory; our own codeboxes. |
| `f_slip` | Green | Standard lock-loop equations from memory, checked against papers afterward; our own script, codeboxes and constants. Added 2026-12-23. |
| `f_splitscreen` | Green | Partition math from our own idea note; the polar ramp is a common technique from memory. Added 2026-12-19. |
| `f_rivalry` | Green | Rivalry mechanism from memory; constants chosen in our own mirror; our own codeboxes. |
| `f_fn` | Green | FitzHugh-Nagumo equations and spiral seeds from memory; constants chosen in our own mirror and spike; our own codeboxes. VisualPDE preset looked at, not used. |
| `f_rulerow` | Green | Elementary automata and a modular hash from memory; our own codeboxes. |
| `f_stylus` | Green | Band-limited wave tables, four-point reading and an FFT from memory, compared afterward with one article; our own script, codeboxes and constants. Added 2026-12-27. |
| `f_tf_hatch` | Yellow | Hoskins' hash (MIT notice); line integral convolution, cited. |
| `f_vf_ch` | Yellow | Hoskins' hash, MIT notice included. |
| `f_vf_fluid` | Yellow | Follows Stam's FFT solver, cited. |
| `f_vf_lbm` | Yellow | Follows Köhler's script step for step (MIT notice). |
| `f_vf_seeds` | Yellow | Follows GPU Gems chapter 20 (adapted), cited; common sine hash. |
| `f_vf_vorticity` | Yellow | Follows GPU Gems chapter 38, credited. Possible signed-curl bug, unconfirmed. |
| `f_wave_field` | Yellow | Idea mined from webgpgpu; code written here. |
| `f_wavetable` | Yellow | Structure follows Vsynth's `vs_wfg_3`, credited (same license as `f_`). |
| `f_wc` | Yellow | Port of a webgpgpu page, labeled GPLv3; also Hoskins' hash (MIT notice). |
| `f_weave` | Yellow | Param-times-depth idea from Vsynth, credited in notes; Now listed in `credits.md`. |
| `f_channel_grader` | Green | Nothing found. |
| `f_chladni` | Green | Nothing found. |
| `f_chladni_audio` | Green | Nothing found. |
| `f_blur` | Green | Standard methods from model memory, not checked; our code. |
| `f_convolve` | Green | Nothing found. |
| `f_crossover` | Green | Nothing found. |
| `f_droste` | Green | Published method, cited. |
| `f_dynamics` | Green | Nothing found. |
| `f_grain` | Green | Nothing found. |
| `f_halftone` | Green | Sine hash constants: a common idiom (Matt, 2026-12-11). |
| `f_hue_processor` | Green | Shader and strip script carry the same common hue lines as `f_luma_processor`, credited. |
| `f_lens` | Green | Nothing found. |
| `f_luma_processor` | Green | Hue lines match a widely used form, credited; age of our copy predates the logs. |
| `f_masonry` | Green | Nothing found. |
| `f_mobius` | Green | Nothing found. |
| `f_ngon` | Green | Nothing found. |
| `f_phasemag` | Green | Published method, cited. |
| `f_poincare` | Green | Published method, cited. |
| `f_singularities` | Green | Winding-number test, credited; no record the source was consulted. |
| `f_stereo` | Green | Nothing found. |
| `f_stipple` | Yellow | Hoskins' hash since 2026-12-24 (tensor inlet), MIT notice included; nothing found for the rest. |
| `f_texrouter` | Green | Nothing found. |
| `f_tf_aniso_blur` | Green | Standard method or precedent, cited. |
| `f_tf_axisflow` | Green | Nothing found. |
| `f_tf_glyph` | Green | Standard method or precedent, cited. |
| `f_tf_sharpen` | Green | Standard method or precedent, cited. |
| `f_tf_smooth` | Green | Standard method or precedent, cited. |
| `f_tf_strain` | Green | Standard strain rate, from memory; encoding is ours. Nothing consulted. |
| `f_tf_author` | Green | Published formula, cited; paper not opened. Encoding and pad script are ours. |
| `f_tf_blend` | Green | Tensor averaging and doubled angles from memory, not checked; the three dials follow Vsynth's `vs_blendmode_mixer`; modes and shader are ours. |
| `f_tf_tensormap` | Green | Published method, cited. |
| `f_tf_tracer` | Green | Standard methods from memory, not checked; published formula through `f_tf_author`; script and shaders are ours. |
| `f_tone_curve` | Green | Nothing found. |
| `f_util_vary` | Green | Idea borrowed from Ableton Live's Random, credited in notes, not in `credits.md`. |
| `f_vf_erode` | Green | Nothing found. |
| `f_vf_fieldmap` | Green | Standard method or precedent, cited. |
| `f_vf_glow` | Green | Nothing found. |
| `f_vf_lk` | Green | Published method, cited. |
| `f_vf_prism` | Green | Nothing found. |
| `f_vf_resonate` | Green | Nothing found. |
| `f_vf_stamp` | Green | Nothing found. |
| `f_vf_streak` | Green | Nothing found. |
| `f_vf_warp` | Green | Standard method or precedent, cited. |
| `f_a_decorrelate_inner` | Unknown | No source recorded; nothing found. |
| `f_search` | Unknown | No source recorded; nothing found. |
| `f_separate` | Unknown | Modeled on a prepress app whose name is not recorded, so never compared. |
| `f_util_matrix_2` | Unknown | No source recorded; nothing found. |
| `f_util_profile` | Unknown | No source recorded; nothing found. |
| `f_util_vary_row` | Unknown | No source recorded; nothing found. |
| `f_vf_advect` | Unknown | No source recorded; nothing found. |
| `f_vf_chroma` | Unknown | No source recorded; nothing found. |
| `f_vf_flow` | Unknown | No source recorded; nothing found. |
| `f_vf_potential` | Unknown | No source recorded; nothing found. |
| `f_vf_repulse` | Green | Nothing found; notes of 2026-06-18 record the design worked out here. |
| `f_vf_split` | Unknown | No source recorded; nothing found. |
| `f_vf_vortex` | Unknown | No source recorded; nothing found. |
| `f_vf_vortex_multi` | Unknown | No source recorded; nothing found. |

The audit reports are outside the repo, in `~/Github/f_omp_runs/source-audit-1/` and
`source-audit-2/`.
