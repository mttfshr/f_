# Packaging f_ as a Max package

_Written 2026-10-01. Research and decisions behind `package/`, `package-info.json`, `build/release.sh` and the README install section. Facts are marked verified or unverified; "unverified" means not checked against Max or the registry._

## Why this exists

Kevin Kripper (author of Vsynth) reviewed the repo and had trouble opening some patches. The suspicion was that the installable part was not structured the normal way. This note records what the normal structure is, how `f_` differed, what changed, and what is still open. **Whether the structure was the actual cause of Kevin's trouble is unconfirmed** (see Open items).

## The standard structure

Source: Cycling '74 user guide, "Packages": https://docs.cycling74.com/userguide/packages/

A package is a folder placed in `Documents/Max 9/Packages/`. The names of its subfolders determine how Max loads them, and many are added to the search path automatically: `patchers`, `help`, `javascript`, `jsui`, `examples`, `docs`, `code`, `media`, `extras`, `clippings`, `externals` and others. Also expected at the package root: `package-info.json` (the manifest), `icon.png` (500x500, shown in the Package Manager), a `license` file and a `readme`.

Manifest keys that matter here: `name`, `displayname`, `version` (semver), `author`, `description`, `tags`, `website`, `max_version_min`, `max_version_max`, `homepatcher`, `os`, `toolbar_icon`. The docs say **not** to hand-write `filelist`, `c74install`, `installdate` or `copyright`: the Package Manager manages them. The docs suggest naming the package the same as its folder, and listing dependencies in `description` (there is no dependency field).

Reference layouts on the dev machine (verified): Vsynth, ease, Polish Your Pixels, av-toolbox and others all put these folders directly under the package root.

## How f_ differed, and what changed

| Was | Now |
|---|---|
| Manifest keys `display_name`, `max_version_required` (not recognized, so ignored) | `displayname`, `max_version_min` `9.0.0`, `max_version_max` `none` |
| No `website`; no Vsynth dependency noted | `website` set; `description` says it requires Vsynth |
| No readme inside the package | `package/readme.md` |
| `demos/` (not a recognized folder name) with generic file names on the global search path | `examples/`, every demo and preset prefixed `f_demo_` |
| `javascript/moduleSize.js`, a byte-identical copy of Vsynth's own file | Removed (2026-10-01); Max resolves Vsynth's copy |
| No `icon.png`, no license | License added 2026-10-04 (see License research); `icon.png` added and approved by Matt 2026-12-11 (packaging T013) |

`max_version_min` is `9.0.0` to match the README's long-standing claim. **Unverified:** nobody has tested `f_` on 9.0.x. Of the 222 patch files counted 2026-12-24, 183 were last saved in 9.1.4 and 39 in 9.2.0, the version now on the dev machine.

`os` is left out on purpose: the package has no binaries, and has only been run on macOS. `homepatcher` was left out at first for want of a sensible landing page; it is now `f_Launch.maxpat`, the generated launcher.

## Layout decision

The repo root is **not** the package root; the package is the `package/` subfolder. Consequence: `git clone` into `Packages/` gives Max a folder with no `package-info.json` and no `patchers/` at its top level, so nothing is on the search path. The previous install instructions (symlink or copy `package/` renamed to `f_`) worked around this.

**Option A (chosen): keep `package/` as a subfolder, ship a release zip.** `build/release.sh` builds a zip whose single top-level folder is `f_/`, containing the contents of `package/`. Least churn: the build scripts, tests, skills and `.specify` docs keep their `package/...` paths.

**Option B (not chosen, still available): make the repo root the package root.** This is the conventional layout; of the packages on the dev machine, av-toolbox and Rhythm and Time Toolkit are git checkouts with the repo root as package root (verified; the other ~25 are not git checkouts, so they say nothing about author layouts). av-toolbox keeps its dev material in a `dev/` folder. B would require: renaming `docs/` (a reserved Max folder name), rewriting every hardcoded `package/...` path across `build/`, `tests/`, `skills/` and `.specify/`, and moving the dev-machine symlink. It is the right move if the registry turns out to want a repo-root package.

## The release zip

`build/release.sh` (header comment has full usage):
- default: zips the **committed** state of `package/` using `git archive`, so untracked files (`.DS_Store`) cannot leak in;
- `--working-tree`: zips what is on disk, excluding `.DS_Store` and `*.bak`, for test builds;
- naming: `f_-<version>.zip` only when HEAD is tagged `v<version>`; `-dev` when untagged; `-wip` for `--working-tree`;
- refuses to build when HEAD's tag disagrees with the manifest version;
- verifies the zip has nothing outside `f_/`, contains `f_/package-info.json`, and no junk files.

Tested 2026-10-01: default, `--working-tree`, tag mismatch and bad flag. Not tested: installing a zip into Max. It does not create tags or GitHub releases. **No tag or release exists yet.**

**Caution:** on the dev machine `~/Documents/Max 9/Packages/f_` is a symlink to this repo's `package/`. Unzipping a release there would write into the working tree.

## Package Manager / registry

The official Package Manager is curated by Cycling '74; the documented route in is a submission form: https://cycling74.com/support/submit-packages (the form page itself has **not** been read). How submissions are ingested (repo link, zip, subfolder support) is **not documented anywhere found**. A third-party downloader (natcl/max_package_downloader, not the official Package Manager) says package structure at the repo root is the best way, accepts zips, and has a `relative_path` option for packages not at the zip root. That is weak evidence for B and for zips being workable; it is not evidence about the official registry.

## moduleSize.js

`package/javascript/moduleSize.js` was a byte-identical copy of Vsynth's own `javascript/moduleSize.js` (verified). 37 `.maxpat` files under `package/` reference it via the box `js moduleSize.js`, which is generated by `build/build_patcher.py`; the name resolves through the search path, not by location. With both copies installed, Max printed a duplicate-file warning and used the `f_` copy (verified, console screenshot).

**Removed 2026-10-01.** A first deletion attempt gave `js: can't find file moduleSize.js` even though Vsynth's copy is on the search path (cause not confirmed; most likely a stale file cache). After a restart test, Matt reports the deletion is safe. That result is as reported by Matt; it was not observed by Claude, and the exact test conditions were not recorded. The patchers and `build_patcher.py` are unchanged, so every module now depends on Vsynth providing this file, which it already must. If a Vsynth version ever lacks `moduleSize.js`, restore the file from git history (it was last present in commit `5b863d5`).

**Chain removed 2026-12-29.** Each f_ module sent `getattr presentation_rect` to `thispatcher`, which printed `patcher: doesn't understand "getattr"` once per module per load (observed live by Claude), so nothing reached `js moduleSize.js`. `f_addmod.js` places modules from its own generated size table. The chain is gone from the builder and the patchers, and `f_` no longer references `moduleSize.js`; the paragraphs above are history.

## Demo presets (autorestore)

Each demo's `pattrstorage` box names its preset in a box-level `autorestore` key. Three demos named files that were not shipped (`chladni-scratch.json`, `repulse-scratch.json`, `glow-scratch.json`), while `chladni.json` and `repulse.json` shipped unreferenced, and `weave-advect` loaded `seeds2.json` (which holds `f_vf_seeds` data) instead of its own `weave-advect.json` (which holds `f_weave`/`f_vf_advect` data). Repointed during the `examples/` rename; `general` has no preset yet so its `autorestore` was removed. **Unverified:** how Max reacts to a missing `autorestore` file, and that the renamed demos open cleanly. `prism-masonry` (preset exists, no `autorestore`) and `streak` (no `pattrstorage`) were left unchanged on purpose; `help/streak-demo.json` was left in `help/`.

## License research and provisional decision

Licenses of the 17 installed packages that ship a license file (dev machine only, not a survey): MIT (CidLink, ISF, Polish Your Pixels source, ease, vb.mi-objects), GPL v3 (Rhythm and Time Toolkit, av-toolbox), CC BY-NC-SA (ml.star, zsa.descriptors), BSD 3-Clause (FluidCorpusManipulation), CC BY-NC 4.0 (**Vsynth**), others custom or BSD-style. Ten installed packages have no license file.

Vsynth is CC BY-NC 4.0 (attribution, non-commercial). Open questions, not legal advice: whether `f_` counts as an adaptation of Vsynth (it uses `vs_` abstractions and conventions, and until 2026-10-01 shipped a copy of one Vsynth file, `moduleSize.js`), and therefore whether NonCommercial carries over. Matt's view is that `f_` is not an adaptation of Vsynth, so any license is open to him. **Decided (Matt, 2026-10-04; files committed, `1b1abc7`):** protect the product, encourage broad reuse of the scaffold and process. Everything is MIT except `package/`, `src/` and `.specify/`, which get CC BY-NC 4.0 plus an additional permission for paid professional work (performances, client work, selling rendered output, paid teaching; still no selling or bundling `f_` or modified copies). The permission exists because CC's NonCommercial definition looks at the purpose of the use, so a paid gig could otherwise count as commercial. Full texts and the rule are in the root `LICENSE.md`. `docs/vsynth-reference/` was audited 2026-10-04 (a verbatim check only): original prose, four small wiring sketches, no quoted Vsynth text, so it is MIT with a header note naming Vsynth's license. `ideas/`, the rest of `docs/`, `.specify/` and `src/` were not audited for third-party text. Exceptions to the rule get handled as they turn up. Not legal advice; as far as I know Creative Commons advises against its licenses for software, though Vsynth uses one.

## Reference pages

`build/generate_refpages.py` writes one `package/docs/<module>.maxref.xml` per README Patches row. Seen live by Matt, 2026-12-20, on a hand-written `f_droste` page: after a restart Max lists it under the `f_` package, titles it "f_droste Reference" and adds an "Open Help" button; a message's description is shown and its digest is not. Right-clicking an `f_droste` bpatcher offers "Open f_droste Reference" (Matt, live, 2026-12-20), so the generator's output is reachable that way. **Not verified:** how inlets and outlets display, and how the other generated pages look in Max.

Sources: av-toolbox's `docs/av.pix.delay.maxref.xml` (installed package), read for the XML element names; no text taken.

## Open items

Tracked as tasks in `.specify/packaging/tasks.md`.

- License: decided 2026-10-04, committed, and the wording confirmed by Matt 2026-12-11. What is left of the third-party-text check is in packaging/T012 and T012a.
- Confirm how it was installed, the Max and Vsynth versions, and the first console error line when a patch fails.
- First tag and GitHub release; read the submission form before building the release process around the registry.
- The console error `patcher: doesn't understand "getattr"` came from the `getattr presentation_rect` box each module sent to `thispatcher`; the chain was removed 2026-12-29 (see below).
