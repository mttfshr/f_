# Licensing

Copyright (c) 2026 Matt Fisher.

## The intent

Protect the product, and encourage broad reuse of the scaffold and process around it: the build system, the tests, the AI-aided workflow, the documentation and the ideas.

This license, including the additional permission, covers only the rights the author holds. Third-party material stays under its authors' own terms, noted below and in [credits.md](package/credits.md). Sources are recorded as well as we know them, and the record may be incomplete.

## The rule

**Everything in this repository is under the MIT License, except the product, which is under the product license.** The product is `package/` (patchers, examples, helpfiles), `src/` (the module definitions and codeboxes the patchers are built from) and `.specify/` (the specs and plans that are the source of truth for the software).

| Covered by | What |
|---|---|
| **Product license**, below | `package/`, `src/`, `.specify/` |
| **MIT License**, below | Everything else, including `build/`, `tests/`, `tools/`, `scratch/`, `ideas/`, `docs/`, `README.md` and `HANDOFF.md` |

## Exception: `f_wc` is GPLv3

`f_wc` (the Wilson-Cowan generator) is a port of code from Michael Rule's webgpgpu repository (https://github.com/michaelerule/webgpgpu), whose README says its source code is licensed under the GNU General Public License version 3. The port and its translations are offered under the GNU GPL v3, **not** under either license above:

- `src/f_wc/`
- `package/patchers/f_wc.maxpat`, `package/help/f_wc.maxhelp`, `package/examples/f_demo_wc.maxpat` and `f_demo_wc.json`
- `tests/modules/wc/` (the NumPy mirrors and their tests)
- `build/notebook/cells/wc.py` and `wc.json` (the browser version)
- any other file here that reproduces that code

The GPL text is in [package/licenses/GPL-3.0.txt](package/licenses/GPL-3.0.txt). This is a provisional arrangement while the author decides how to handle the port; [package/license.md](package/license.md) says the same for the installed package.

`f_` requires Vsynth, a separate work by Kevin Kripper that is distributed under its own license terms. Nothing in this repository changes Vsynth's terms. The notes in `docs/vsynth-reference/` describe Vsynth; they are notes about it, not part of it.

## Exception: `bypass_toggle.js` is MIT

`package/javascript/bypass_toggle.js`, the bypass switch that generated modules load, is under the MIT License below, **not** the product license, so that libraries built with this build system can ship it. The notice is also in the file.

## Third-party code: Hash without Sine (MIT)

Dave Hoskins' "Hash without Sine" (https://www.shadertoy.com/view/4djSRW) is used in some codeboxes, patchers, tests and mirrors, under the MIT License. His notice is in [package/licenses/hash-without-sine-MIT.txt](package/licenses/hash-without-sine-MIT.txt) and applies to that code.

## Third-party code: lattice Boltzmann script (MIT)

`f_vf_lbm`, its patchers and its NumPy mirror follow Felix Köhler's `lattice_boltzmann_method_python_jax.py` (https://github.com/Ceyron/machine-learning-and-simulation), under the MIT License. His notice is in [package/licenses/lattice-boltzmann-MIT.txt](package/licenses/lattice-boltzmann-MIT.txt) and applies to that code.

## Third-party code: permutation hash (MIT)

`f_engrave`'s noise hash is the mod-289 permutation hash from webgl-noise (https://github.com/stegu/webgl-noise), by Ashima Arts and Stefan Gustavson, used under the MIT License. Their notice is in [package/licenses/permutation-hash-MIT.txt](package/licenses/permutation-hash-MIT.txt) and applies to that code.

## Third-party material: W3C blend formulas

`f_blend`'s separable and non-separable blend modes are derived from W3C's "Compositing and Blending Level 1" (https://www.w3.org/TR/compositing-1/), Copyright (c) 2024 World Wide Web Consortium, used under the W3C Software and Document License. The notice is in [package/licenses/w3c-software-document.txt](package/licenses/w3c-software-document.txt).

## Product license

The product is licensed under the Creative Commons Attribution-NonCommercial 4.0 International License (CC BY-NC 4.0), with the additional permission below. To view a copy of the CC license, visit https://creativecommons.org/licenses/by-nc/4.0/

In short: you may share and adapt it for non-commercial purposes, as long as you give appropriate credit, link to the license, and indicate if you made changes. This summary is not the license; the full text at the link above is what applies.

### Additional permission

In addition to the rights granted by CC BY-NC 4.0, the copyright holder gives you permission to use the product, and what you make with it, in paid professional work. That includes paid performances, commissioned or client projects, selling images, video or other output you render with it, and paid teaching or workshops that use it. Such use is not treated as commercial use for the purposes of this license.

This permission does not cover selling, licensing or otherwise charging for the product itself or any modified or derived version of it, or including it in a product, preset pack, plugin or service that is sold. Those uses remain non-commercial only; contact the author to ask for permission.

This permission applies to the product only. It does not extend to Vsynth, which is governed by its own license; check its terms for your own use.

## MIT License

Copyright (c) 2026 Matt Fisher

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
