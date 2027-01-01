# Spec: f_tf_tracer links between dots

2026-12-31 (Claude). Matt asked for this after playing `scratch/dots/look_links.maxpat` live the same day.
Tasks: `tasks_links.md`. **L1 to L4 accepted by Matt as proposed, 2026-12-31. Built the same day (T031 to T036).**

## What it is for

Lines between nearby dots that hold as the dots move apart, then break. Dots travel both ways along the field's lines,
so a link between two of them stretches, turns and snaps: threads pulled out by the field's own motion.

## Seen so far

`scratch/dots/build_links.py` (gitignored) writes a copy of the script and module with the links added.

- Four rules were built. Matt, live, 2026-12-31: "Keep rules 3 and 4; drop the near and across webs", the two with
  memory. After playing the two: "its' soo great!". Which of the two he used and his settings are not recorded.
  Later the same day, of Beads: "they look great in beads".
- In Max (Claude, on screen): bonds draw in Drift at 300 dots, 56 to 60 fps, and Link 0 removes them. Claude did not look at
  Beads or the across rule in Max.
- Offline (Claude, node, `scratch/dots/check_links.js`): both rules draw links, no bad values at 300, 3000 and 8000
  dots. At 3000 dots linking added about 0.3 to 0.4 ms to `draw`; at 8000 about 0.7 to 1 ms. Script time only, not
  timed in Max.

## Behavior

- **A link forms** between two shown dots closer than **Link** (a share of the frame height). A dot takes its nearest
  first, and holds at most 3 links.
- **Bonds: Any** forms with any such dot. **Bonds: Across** forms only if the other dot lies sideways: 60 degrees or
  more from each dot's own line. The test is at forming only; a held link may turn any way.
- **A link holds** until the two are farther apart than Link times **Snap**, or either dot dies, is reborn or is hidden
  (Motion, or a lower Count).
- **Look:** a straight stroke 0.35 of the dot's width, thinning to half that and fading to 0.15 as it nears its break
  length. It is no brighter than the fainter of its two dots.
- **Outlets 0 and 1** carry the links with the dots. **Outlet 2** (center map) is unchanged.
- **Both modes,** one set of values. In Beads a dot moved to another line, by a retrace or a Count change, drops its
  links.
- **Cleared** by a change of Mode, Bonds or frame shape, with no tensor patched, and by Link 0. Not stored in presets:
  links are state, the controls are stored as usual.
- **Link 0 is off and is the default,** so saved patches look as they did.

## Controls

| Message | Label | Widget | Range | Default | Panel rule |
|---|---|---|---|---|---|
| `bonds` | Bonds | menu: Any, Across | 0, 1 | Any | a choice between two named things is a menu; goes in the menu row |
| `link` | Link | number box | 0 to 0.3 (raised from 0.2, Matt 2026-12-31) | 0 (off) | an amount that defaults to off, beside Mark |
| `snap` | Snap | number box | 1 to 8 | 3 | secondary, set once |

Width (0.35), the 3 links a dot and the 60 degrees are fixed in the script.

## Design

- **Script:** `makeLinker` from the scratch copy, moved above the "Max side" line so that node tests it. A grid with
  cells of side Link finds neighbors. Links are kept in fixed arrays between frames; a dot's rebirth number (Drift) or
  line number (Beads) tells whether it is still the same dot.
- **Drawing:** six more corners a link in the dots' own mesh. No new mesh, capture or pix stage.
- **Cost when off:** the mesh matrices grow from 12 corners a dot to 21 only while Link is over 0 (the scratch copy
  always uses 21).
- **Panel:** Bonds beside or under Mode; Link and Snap on the bottom row with Mark, each with a glyph. The panel may
  grow taller than 211, which moves the helpfile preview again.

## Done means

- Node tests: a link forms inside Link and not outside; Across refuses a dot ahead on the line; it holds past Link and
  breaks past Link times Snap; it goes on rebirth; never more than 3 a dot; Link 0 writes no area.
- With Link 0, outlets 0 and 1 match the module as it is now (`bench_tracer_module.py`).
- Cost measured in Max at 1080p, Drift, 3000 dots, Link on and off. The module is already at about 2.0 to 2.1 ms with
  no links (`P-cost-over`), so the added figure goes to Matt and into that row.
- Matt's look in both modes. Reference doc, helpfile and reference pages updated; preflight cited.

## Decisions (Claude's proposals; accepted by Matt 2026-12-31)

| | Question | Proposal |
|---|---|---|
| L1 | Off by Link 0, or an Off entry in the menu? | Link 0, as Mark does |
| L2 | Link as a number box or a dial? | Number box. It changes the character enough to argue for a dial, but the dial row already holds three |
| L3 | A width control? | No, fixed at 0.35. Add one if the fixed width bothers |
| L4 | Starting values | Link 0 (0.05 is the value to try), Snap 3, Any |

## Out of scope

Links on a separate outlet; positions or links as a list; links in the center map; curved or sagging links; the two
webs without memory (dropped); links for `f_singularities` dots.

## Sources

- Linking particles by distance, grid neighbor search and breaking stretched bonds: standard methods from model memory,
  not checked. License: not applicable. Took: idea.
- The sideways condition, the fades and the script: worked out here (`scratch/dots/build_links.py`), no source consulted
  that we know of.
