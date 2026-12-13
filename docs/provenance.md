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
| **Yellow** | Followed one particular work closely, took no code | Credit it by name and say what we followed |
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

1. Record the source and its license in the note the first time it is read.
2. Specs describe behavior and math, not a source's constants or structure.
3. Decide about GPL, unlicensed or unclear sources before building, not after.
4. Write "no source recorded" or "no source consulted that we know of", never "original".
5. When a module was built from a source we read, compare the two before the first commit.
6. When a match turns up and nobody knows how, say "matches X". Do not claim independent
   arrival.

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

## Where things stood on 2026-12-12

A snapshot, not a live list; `package/credits.md` and `package/license.md` are the record.

| Module | Level | Why |
|---|---|---|
| `f_quasi` | Orange | Source read before the spec (traced); keeps its wave and octave counts; webgpgpu's license is GPLv3 for code and how it applies is undecided. `credits.md` says only the general construction was kept, which understates this. |
| `f_cmap` | Orange | Keeps webgpgpu's constants (audit; not traced). Paused, but its patcher ships. |
| `f_timemap` | Orange | Follows `jit.fx.tp.delay` and `jit.fx.tp.warp`; Cycling '74's reuse terms not checked. |
| `f_a_ripple` | Orange | Based on a data deposit that states two different licenses; its MATLAB code was not compared. |

`f_wc` is labeled GPLv3 as a port. The notices and credits the audit added are in
`package/licenses/` and `package/credits.md`. The audit reports are outside the repo, in
`~/Github/f_omp_runs/source-audit-1/` and `source-audit-2/`.
