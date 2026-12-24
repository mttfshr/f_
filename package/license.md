# License

Copyright (c) 2026 Matt Fisher

`f_` is licensed under the Creative Commons Attribution-NonCommercial 4.0 International License (CC BY-NC 4.0), with the additional permission below.

To view a copy of the CC license, visit https://creativecommons.org/licenses/by-nc/4.0/

In short: you may share and adapt `f_` for non-commercial purposes, as long as you give appropriate credit, link to the license, and indicate if you made changes. This summary is not the license; the full text at the link above is what applies.

This license, including the additional permission, covers only the rights the author holds. Third-party material stays under its authors' own terms, noted below and in [credits.md](credits.md). Sources are recorded as well as we know them, and the record may be incomplete.

## Additional permission

In addition to the rights granted by CC BY-NC 4.0, the copyright holder gives you permission to use `f_`, and what you make with it, in paid professional work. That includes paid performances, commissioned or client projects, selling images, video or other output you render with it, and paid teaching or workshops that use it. Such use is not treated as commercial use for the purposes of this license.

This permission does not cover selling, licensing or otherwise charging for `f_` itself or any modified or derived version of it, or including it in a product, preset pack, plugin or service that is sold. Those uses remain non-commercial only; contact the author to ask for permission.

## Exception: `f_wc` is GPLv3

`f_wc` (the Wilson-Cowan generator: `patchers/f_wc.maxpat`, `help/f_wc.maxhelp`, `examples/f_demo_wc.maxpat`, `examples/f_demo_wc.json`, and its source under `src/f_wc/`) is a port of Michael Rule's `WC_Example_10_fullscreen.html` page and its `gpgpu.js` and `gpugaussian.js` helpers, from the webgpgpu repository (https://github.com/michaelerule/webgpgpu). That repository's README says its source code is licensed under the GNU General Public License version 3. Those files are used in `f_wc` in translated form, so `f_wc` is offered under the GNU GPL v3 (https://www.gnu.org/licenses/gpl-3.0.html), **not** under CC BY-NC 4.0 and not with the additional permission above. Under the GPL you may use, share and modify `f_wc`, including commercially, provided what you distribute stays under the GPL with its source. The rest of `f_` is unchanged. The full GPL text is in [licenses/GPL-3.0.txt](licenses/GPL-3.0.txt), copied unchanged from https://www.gnu.org/licenses/gpl-3.0.txt on 2026-12-11.

This is a provisional arrangement while the author decides how to handle the port. Other modules that drew on webgpgpu are described in [credits.md](credits.md).

## Exception: `bypass_toggle.js` is MIT

`javascript/bypass_toggle.js`, the bypass switch that the modules load, is offered under the MIT License, **not** under CC BY-NC 4.0, so that other libraries can ship it. The full notice is at the top of the file.

## Third-party code: Hash without Sine (MIT)

The arithmetic noise hash in `f_cgl`, `f_gs`, `f_ks`, `f_nematic`, `f_tf_hatch`, `f_vf_ch` and `f_wc` is Dave Hoskins' "Hash without Sine" (https://www.shadertoy.com/view/4djSRW), used under the MIT License. His copyright and permission notice is in [licenses/hash-without-sine-MIT.txt](licenses/hash-without-sine-MIT.txt) and applies to that code.

## Third-party code: lattice Boltzmann script (MIT)

`f_vf_lbm` follows Felix Köhler's `lattice_boltzmann_method_python_jax.py` (https://github.com/Ceyron/machine-learning-and-simulation), used under the MIT License. His copyright and permission notice is in [licenses/lattice-boltzmann-MIT.txt](licenses/lattice-boltzmann-MIT.txt) and applies to that code.

## Third-party code: permutation hash (MIT)

`f_engrave`'s noise hash is the mod-289 permutation hash from webgl-noise (https://github.com/stegu/webgl-noise), by Ashima Arts and Stefan Gustavson, used under the MIT License. Their notice is in [licenses/permutation-hash-MIT.txt](licenses/permutation-hash-MIT.txt) and applies to that code.

## Third-party material: W3C blend formulas

`f_blend`'s separable and non-separable blend modes are derived from W3C's "Compositing and Blending Level 1" (https://www.w3.org/TR/compositing-1/), Copyright (c) 2024 World Wide Web Consortium, used under the W3C Software and Document License. The notice is in [licenses/w3c-software-document.txt](licenses/w3c-software-document.txt).

## Vsynth

`f_` requires Vsynth, a separate work by Kevin Kripper that is distributed under its own license terms. This license and the additional permission apply to `f_` only and do not change Vsynth's terms. Check Vsynth's license for your own use.
