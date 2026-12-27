# Demo status

The one table of demo state (stage, last look, note), moved here from `README.md` on 2026-12-24.
A new patcher in `package/patchers/` gets an `unbuilt` stub row here in the same change, named `demo_<module>`.

Stages: `unbuilt` (stub, no patcher yet) > `untriaged` > `needs-work` > `polishing` > `done`. Edit Stage, Last look and Note by hand.
Last look = date Matt opened it live in Max. Note = what he saw. Patchers are `package/examples/f_<demo>.maxpat`.
Modules were scanned from the patcher text by Claude 2026-11-21 (offline, not opened in Max); trust them loosely.
Concepts and intent: [spec.md](spec.md). The plan for the 25 new demos is [list.md](list.md); the earlier patches
were moved to `archive/` on 2026-12-26, so their rows below describe archived files.

| Demo | Stage | Last look | Preset | Modules | Note |
|---|---|---|---|---|---|
| demo_one_field | untriaged | | no | f_vf_vortex, f_vf_warp, f_vf_advect, f_caustic, f_lfo | first of the 2026-12-26 set ([list.md](list.md)); Matt, 2026-12-26: layout good, not expressive or clear; reworked (fine bars, caustic layer alone, f_lfo sweeps curl) and seen running in Max by Claude; Matt's second look open |
| demo_soap | untriaged | | no | f_soap, f_lfo, f_vf_warp, f_vf_advect | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_rain | untriaged | | no | f_rain, f_lfo, f_vf_warp | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_cracks | untriaged | | no | f_crack, f_vf_warp, f_vf_glow | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_brushwork | untriaged | | no | f_nematic, f_tf_hatch, f_singularities | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_sand | untriaged | | no | f_chladni, f_particles | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_zoom | untriaged | | no | f_droste, f_lfo, f_poincare, f_mobius | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_stir | untriaged | | no | f_vf_lk, f_vf_fluid, f_vf_advect | built 2026-12-26; Matt's look open. Not seen with the camera: Claude ran a copy with an oscillator standing in. |
| demo_wake | untriaged | | no | f_vf_lbm, f_vf_advect, f_vf_warp | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_two_fluids | untriaged | | no | f_vf_vortex, f_vf_fluid, f_vf_ch, f_vf_advect | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_plumes | untriaged | | no | f_rt | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_dish | untriaged | | no | f_faraday, f_caustic, f_vf_warp | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_ink | untriaged | | no | f_vf_erode, f_vf_vortex | built 2026-12-26, reworked the same day (painted strokes on a shaped and a flat sheet) and seen running in Max by Claude; Matt's look open. |
| demo_strokes | untriaged | | no | f_tf_tensormap, f_tf_author, f_tf_blend, f_tf_hatch | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_press | untriaged | | no | f_separate, f_halftone, f_engrave | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_crowd | untriaged | | no | f_vf_vortex, f_jam, f_vf_seeds | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_echoes | untriaged | | no | f_fn, f_timemap | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_dynamics | untriaged | | no | f_dynamics | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_bands | untriaged | | no | f_crossover, f_halftone | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_selective | untriaged | | no | f_hue_processor, f_luma_processor, f_tone_curve | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_tree | untriaged | | no | f_branch, f_vf_glow, f_vf_warp | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_one_byte | untriaged | | no | f_rulerow, f_substitution, f_bitfield | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_avalanche | untriaged | | no | f_vf_vortex, f_sandpile, f_ca | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_pendulums | untriaged | | no | f_pendulum_field, f_timemap | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_modulate | untriaged | | no | f_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_advect | untriaged | | yes | f_grain, f_lens, f_stipple, f_vf_advect, f_vf_fieldmap, f_vf_prism | |
| demo_aniso_blur | untriaged | | yes | f_tf_aniso_blur, f_tf_tensormap | |
| demo_axisflow | untriaged | | yes | f_tf_axisflow, f_tf_tensormap, f_vf_advect, f_vf_vortex | |
| demo_caustic | untriaged | | yes | f_caustic, f_grain, f_lens, f_vf_advect, f_vf_fieldmap | |
| demo_caustic2 | untriaged | | yes | f_caustic, f_ngon, f_vf_fieldmap, f_vf_fluid, f_vf_prism | |
| demo_ch | untriaged | | yes | f_ks, f_stipple, f_vf_advect, f_vf_ch, f_vf_fieldmap, f_vf_fluid | |
| demo_chladni | untriaged | | yes | f_chladni, f_lens, f_vf_advect, f_vf_fieldmap, f_vf_glow | |
| demo_engrave | unbuilt | | | f_engrave | |
| demo_singularities_count | polishing | 2026-11-29 | no | f_singularities, f_nematic | Matt, live: count and bangs move, debounce works; stale `rate_ms` entry in its parameters block (re-save from Max); no presets |
| demo_singularities | untriaged | 2026-11-29 | no | f_singularities, f_nematic, f_vf_advect, f_vf_fluid, f_vf_stamp | built offline 2026-11-29 (Claude); Matt, live: "the patch works great"; no presets |
| demo_erode | untriaged | | yes | f_grain, f_ks, f_lens, f_separate, f_stipple, f_vf_advect, f_vf_erode, f_vf_lbm | |
| demo_fluid | untriaged | | yes | f_droste, f_vf_fieldmap, f_vf_fluid, f_wave_field | |
| demo_general | untriaged | |  | f_lens, f_vf_advect, f_vf_fieldmap, f_vf_glow | |
| demo_glow | untriaged | | yes | f_channel_grader, f_lens, f_vf_advect, f_vf_fieldmap, f_vf_glow, f_weave | |
| demo_halftone | untriaged | |  | f_halftone, f_ks, f_lens, f_separate, f_vf_erode, f_vf_stamp, f_wave_field | |
| demo_hatch | untriaged | |  | f_ngon, f_tf_hatch, f_tf_sharpen, f_tf_smooth, f_tf_tensormap, f_vf_advect, f_vf_fieldmap | |
| demo_ks | untriaged | | yes | f_ks, f_vf_fieldmap, f_vf_fluid, f_vf_lbm, f_vf_split, f_weave | |
| demo_lb | untriaged | |  | f_ink, f_ks, f_lens, f_stipple, f_vf_advect, f_vf_lbm | `f_ink` has no patcher in `package/patchers/` (found 2026-11-30, Claude, from the patcher text: it references `f_ink.maxpat`); the demo needs repointing or retiring |
| demo_lbm | untriaged | 2026-12-24 | yes | f_ks, f_lens, f_separate, f_stipple, f_vf_advect, f_vf_lbm | First preset at 1280 x 720: no speckle, sideways drift strong enough |
| demo_lens | untriaged | | yes | f_caustic, f_lens, f_vf_prism, f_vf_repulse | |
| demo_ngon | untriaged | |  | f_ngon, f_vf_advect, f_vf_flow, f_vf_prism | |
| demo_poincare | untriaged | | yes | f_poincare, f_quasi, f_separate, f_vf_advect, f_wave_field | |
| demo_prism-masonry | untriaged | | yes | f_masonry, f_vf_lk, f_vf_prism | |
| demo_quasi | untriaged | | yes | f_quasi, f_vf_advect, f_vf_warp | |
| demo_repulse | untriaged | | yes | f_masonry, f_vf_advect, f_vf_repulse | |
| demo_sampleplatter | untriaged | |  | f_caustic, f_channel_grader, f_chladni, f_droste, f_grain, f_halftone, f_hue_processor, f_ks, f_lens, f_luma_processor, f_masonry, f_mobius, f_ngon, f_poincare, f_quasi, f_separate, f_sirds, f_stereo, f_stipple, f_texrouter, f_tf_aniso_blur, f_tf_axisflow, f_tf_glyph, f_tf_hatch, f_tf_sharpen, f_tf_smooth, f_tf_tensormap, f_tone_curve, f_util_profile, f_util_vary, f_vf_advect, f_vf_ch, f_vf_chroma, f_vf_erode, f_vf_fieldmap, f_vf_flow, f_vf_fluid, f_vf_glow, f_vf_lbm, f_vf_lk, f_vf_prism, f_vf_repulse, f_vf_seeds, f_vf_stamp, f_vf_streak, f_vf_vortex, f_vf_vortex_multi, f_vf_vorticity, f_vf_warp, f_wave_field, f_wc, f_weave | |
| demo_seeds | untriaged | | yes | f_vf_fieldmap, f_vf_seeds | |
| demo_seeds2 | untriaged | | yes | f_stereo, f_vf_repulse, f_vf_seeds, f_weave | |
| demo_sirds | untriaged | |  | f_grain, f_sirds, f_stereo | |
| demo_stipple | untriaged | | yes | f_lens, f_stipple | |
| demo_streak | untriaged | |  | f_caustic, f_vf_fieldmap, f_vf_streak | |
| demo_vorticity | untriaged | | yes | f_caustic, f_ngon, f_vf_fieldmap, f_vf_fluid, f_vf_prism, f_vf_vorticity | |
| demo_warp | untriaged | | yes | f_grain, f_lens, f_vf_fieldmap, f_vf_warp | |
| demo_wave_field | untriaged | | yes | f_caustic, f_chladni, f_vf_advect, f_wave_field | |
| demo_wc | untriaged | | yes | f_caustic, f_chladni, f_wave_field | |
| demo_weave-advect | untriaged | | yes | f_weave | |
| example_axisflow_combed_weave | untriaged | |  | f_tf_axisflow, f_tf_tensormap, f_vf_warp, f_weave | |
| example_camera_pulsed_web | untriaged | |  | f_hue_processor, f_tone_curve, f_wc | |
| example_optical_flow_memory | untriaged | |  | f_vf_advect, f_vf_fluid, f_vf_lk, f_wc | |
| demo_a_decorrelate | unbuilt | | | f_a_decorrelate | stub 2026-11-21: no demo uses this patcher |
| demo_a_purr | unbuilt | | | f_a_purr | stub 2026-11-21: no demo uses this patcher |
| demo_a_ripple | unbuilt | | | f_a_ripple | stub 2026-11-21: no demo uses this patcher |
| demo_chladni_audio | unbuilt | | | f_chladni_audio | stub 2026-11-21: no demo uses this patcher |
| demo_potential | unbuilt | | | f_vf_potential | stub 2026-11-21: no demo uses this patcher |
| demo_util_matrix_2 | unbuilt | | | f_util_matrix_2 | stub 2026-11-21: no demo uses this patcher |
| demo_blend | unbuilt | | | f_blend | stub 2026-12-10: no demo uses this patcher |
| demo_splitscreen | unbuilt | | | f_splitscreen | stub 2026-12-18: no demo uses this patcher |
| demo_crossover | untriaged | | no | f_crossover, f_halftone, f_ks | patcher saved from Max, committed 2026-11-27 (`c85344e0`); modules scanned from its text 2026-12-24 (Claude, offline); no look recorded |
| demo_vf_resonate | unbuilt | | | f_vf_resonate | stub 2026-11-25: no demo uses this patcher |
| demo_cgl | untriaged | | | f_cgl | patcher committed by Matt 2026-11-28 (`919a59a`); no look recorded |
| demo_nematic | unbuilt | | | f_nematic | stub 2026-11-27: no demo uses this patcher |
| demo_gs | unbuilt | | | f_gs | stub 2026-12-14: no demo uses this patcher |
| demo_fn | unbuilt | | | f_fn | stub 2026-12-18: no demo uses this patcher |
| demo_pendulum_field | unbuilt | | | f_pendulum_field | stub 2026-12-15: no demo uses this patcher |
| demo_particles | untriaged | | no | f_particles, f_chladni, f_nematic, f_singularities, f_vf_stamp, f_vf_fluid | Matt, live: "Demo is fine" (`.specify/stable/f_particles/tasks.md`, Part 2b): Chladni sand (Descend) and a flow tracer (Field), two f_particles instances; no presets |
| demo_bitfield | unbuilt | | | f_bitfield | stub 2026-12-13: no demo uses this patcher |
| demo_substitution | unbuilt | | | f_substitution | stub 2026-12-16: no demo uses this patcher |
| demo_ca | unbuilt | | | f_ca | stub 2026-12-17: no demo uses this patcher |
| demo_rulerow | unbuilt | | | f_rulerow | stub 2026-12-16: no demo uses this patcher |
| demo_jam | unbuilt | | | f_jam | stub 2026-12-21: no demo uses this patcher |
| demo_sandpile | unbuilt | | | f_sandpile | stub 2026-12-17: no demo uses this patcher |
| demo_rivalry | unbuilt | | | f_rivalry | stub 2026-12-17: no demo uses this patcher; Seamless and Frequency modes added 2026-12-18, still no demo |
| demo_faraday | unbuilt | | | f_faraday | stub 2026-12-24: no demo uses this patcher |
| demo_rt | unbuilt | | | f_rt | stub 2026-12-20: no demo uses this patcher; the module passed a live look (Matt, 2026-12-20) |
| demo_slip | unbuilt | | | f_slip | stub 2026-12-23: no demo uses this patcher |
| demo_crack | unbuilt | | | f_crack | stub 2026-12-23: no demo uses this patcher |
| demo_branch | unbuilt | | | f_branch | stub 2026-12-23: no demo uses this patcher |
| demo_wavetable | untriaged | | no | f_wavetable | patcher saved from Max, committed 2026-11-27 (`c85344e0`); modules scanned from its text 2026-12-24 (Claude, offline); no look recorded |
| demo_luma_processor | unbuilt | | | f_luma_processor | stub 2026-11-21: only demo_sampleplatter uses this patcher, which doesn't count |
| demo_mobius | unbuilt | | | f_mobius | stub 2026-11-21: only demo_sampleplatter uses this patcher, which doesn't count |
| demo_timemap | unbuilt | | | f_timemap | stub 2026-12-06: no demo uses this patcher |
| demo_convolve | untriaged | | | f_convolve | package/examples/f_demo_convolve.maxpat written offline 2026-12-09 (Claude), never opened in Max; two sources_movie loaders need the test images dropped |
| demo_phasemag | untriaged | | | f_phasemag | package/examples/f_demo_phasemag.maxpat written offline 2026-12-10 (Claude) from f_demo_convolve's layout, never opened in Max; two sources_movie loaders need a grainy A and a structured B dropped |
| demo_texrouter | unbuilt | | | f_texrouter | stub 2026-11-21: only demo_sampleplatter uses this patcher, which doesn't count |
| demo_tf_glyph | unbuilt | | | f_tf_glyph | stub 2026-11-21: only demo_sampleplatter uses this patcher, which doesn't count |
| demo_util_profile | unbuilt | | | f_util_profile | stub 2026-11-21: only demo_sampleplatter uses this patcher, which doesn't count |
| demo_f_lfo | unbuilt | | | f_lfo | stub 2026-11-23: no demo uses this patcher |
| demo_f_pendulum_lfo | unbuilt | | | f_pendulum_lfo | stub 2026-12-15: no demo uses this patcher |
| demo_util_vary | unbuilt | | | f_util_vary | stub 2026-11-21: only demo_sampleplatter uses this patcher, which doesn't count |
| demo_vf_vortex_multi | unbuilt | | | f_vf_vortex_multi | stub 2026-11-21: only demo_sampleplatter uses this patcher, which doesn't count |
| demo_hue_processor | unbuilt | | | f_hue_processor | stub 2026-11-21: only examples use this patcher, which don't count |
| demo_tone_curve | unbuilt | | | f_tone_curve | stub 2026-11-21: only examples use this patcher, which don't count |
| demo_f_wc | unbuilt | | | f_wc | stub 2026-11-21: only examples use this patcher; named demo_f_wc because demo_wc exists and lists no f_wc |
| demo_tf_strain | untriaged | 2026-12-24 | no | f_tf_glyph, f_tf_hatch, f_tf_strain, f_vf_fieldmap, f_vf_fluid | built offline 2026-12-24 (Claude) for the live look (`f_tf_strain` T012); noise turned 90 degrees stirs the fluid; Matt, live: the look passes |
| demo_tf_author | untriaged | 2026-12-24 | no | f_tf_author, f_tf_glyph, f_tf_hatch | built offline and tried in Max 2026-12-24 (Claude) for the live look (`f_tf_author` T014); a gradient on the mask and a slow Angle turn on switches; Matt, live: it passes |
| demo_tf_blend | untriaged | 2026-12-24 | no | f_tf_blend, f_tf_tensormap, f_tf_author, f_tf_hatch | built offline and tried in Max 2026-12-24 (Claude, one movie) for the live look (`f_tf_blend` T011); a fade on inlet 2 and a slow Angle turn on switches; Matt keeps all four modes |

Stub scan 2026-11-21 (offline): a patcher counts as covered if some demo or example other than `demo_sampleplatter` (a catch-all) and the `f_example_*` patchers (neither counts) lists it in Modules. Skipped: `f_a_decorrelate_inner` (internal), `f_modules` (menu), `f_cmap` and `f_vf_chroma` (paused).
