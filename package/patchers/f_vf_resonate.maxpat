{
	"patcher": {
		"fileversion": 1,
		"appversion": {
			"major": 9,
			"minor": 1,
			"revision": 4,
			"architecture": "x64",
			"modernui": 1
		},
		"classnamespace": "box",
		"rect": [
			100.0,
			100.0,
			800.0,
			600.0
		],
		"openinpresentation": 1,
		"boxes": [
			{
				"box": {
					"id": "obj-1",
					"maxclass": "inlet",
					"comment": "texture / control",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						30.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-2",
					"maxclass": "outlet",
					"comment": "composite",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3060.0,
						522.0,
						30.0,
						30.0
					],
					"hint": "Source plus the resonant layer times gain, clamped 0 to 1, blended by mix. Bypass: the source."
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "layer",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3130.0,
						522.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.6196078431372549,
						0.9529411764705882,
						0.6588235294117647,
						1.0
					],
					"hint": "The isolated signed layer: unclamped, so negative lobes next to an edge survive (float32). Bypass: the source."
				}
			},
			{
				"box": {
					"id": "obj-3",
					"maxclass": "newobj",
					"numinlets": 3,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						30.0,
						70.0,
						215.0,
						22.0
					],
					"text": "routepass jit_gl_texture jit_matrix"
				}
			},
			{
				"box": {
					"id": "obj-4",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 16,
					"outlettype": [
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						1767.0,
						22.0
					],
					"text": "route radius freq decay phase taps direction spacing echoes echo_decay angle jitter color_mix gain mix_pct kernel walk"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 4,
					"numoutlets": 3,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
						""
					],
					"patcher": {
						"fileversion": 1,
						"appversion": {
							"major": 9,
							"minor": 1,
							"revision": 4,
							"architecture": "x64",
							"modernui": 1
						},
						"classnamespace": "jit.gen",
						"rect": [
							100.0,
							100.0,
							700.0,
							600.0
						],
						"boxes": [
							{
								"box": {
									"id": "gen-obj-1",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "gen-obj-10",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										80.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 2"
								}
							},
							{
								"box": {
									"id": "gen-obj-11",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										138.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 3"
								}
							},
							{
								"box": {
									"id": "gen-obj-12",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										196.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 4"
								}
							},
							{
								"box": {
									"code": "// f_vf_resonate codebox, Phase 4: Straight and Streamline walks, Resonant and Comb kernels, radius and frequency mods (2026-11-25)\n// in1 = source texture, in2 = vecfield (float32 RG, 0.5 = zero; vs_black when unconnected),\n// in3 = radius mod, in4 = frequency mod (red channel; vs_black = 0 when unconnected, no modulation)\n// Mirror: tests/modules/vf_resonate/vf_resonate_mirror.py (stage for stage); Formulas block in\n// .specify/f_vf_resonate/tasks.md.\n//\n// Stages: (1) field decode and the `angle` fallback, (2) step vector, (3) center tap,\n// (4) tap loop i = 1..N-1 with the resonant weights, (5) normalize by the envelope sum,\n// (6) color_mix, composite, bypass.\n// Kernel (Param `kernel`, 0 Resonant, 1 Comb) only changes three things in the one tap loop: how many\n// taps (N = taps, or M = echoes), where they sit (every step, or every `spacing` steps) and the weight\n// (h_i, or g^m with g = echo_decay) with its envelope term (e_i, or |g|^m). The comb is feedforward only\n// (G5, G11). Both are selected with mix(), branchless.\n// Walk (Param `walk`, 0 Straight, 1 Streamline): Straight reads the field once per pixel (loop A);\n// Streamline re-reads it at every step (loop B), nearest, clamped, and the path is the tap positions\n// (FR-005). Only one of the two loops runs: the other's bound is 1. Direction 0 on a Streamline\n// reflects the one path through the pixel (2 uv - p), as the mirror does; it is not a second walk.\n// Mods (stage 2): radius_eff = radius * (1 + rmod), clamped to 0..0.3 (additive, scaled by radius, as glow);\n// freq_eff = freq * (1 + fmod), clamped to taps / 2 (multiplicative, G21). Each mod is read once at the pixel,\n// and only while its own vs_inState flag says connected. The frequency mod has no effect on the Comb.\n//\n// Walk sign: forward is +field, as f_vf_glow (G14). Taps use boundmode=\"clamp\" (G15), not clamp().\n// Param names: `phase` is in cycles (0..1), the mirror's radians are twopi * phase; `gain` and\n// `mix_pct` follow the library names (mix is an operator).\nParam radius(0.1);\nParam taps(32.0);\nParam freq(4.0);\nParam decay(2.0);\nParam phase(0.0);\nParam kernel(0.0);\nParam walk(0.0);\nParam direction(0.0);\nParam angle(0.0);\nParam spacing(3.0);\nParam echoes(4.0);\nParam echo_decay(0.5);\nParam jitter(1.0);\nParam color_mix(0.0);\nParam gain(0.8);\nParam mix_pct(100.0);\nParam src_vecfield(0.0);\nParam src_radius_mod(0.0);\nParam src_freq_mod(0.0);\nParam bypass_gate(0.0);\n\n// source at the pixel\nsrc_r = sample(in1, norm).x;\nsrc_g = sample(in1, norm).y;\nsrc_b = sample(in1, norm).z;\nsrc_a = sample(in1, norm).w;\n\n// (1) field decode. A texel with raw_x + raw_y below 0.02 (vs_black), or an unconnected inlet\n// (src_vecfield 0), takes the uniform direction `angle` (G4, G16); no other special case.\nraw_x = sample(in2, norm).x;\nraw_y = sample(in2, norm).y;\nfield_ok = step(0.02, raw_x + raw_y) * step(0.5, src_vecfield);\nang = angle * 0.017453292519943295;\nfx = mix(cos(ang), (raw_x - 0.5) * 2.0, field_ok);\nfy = mix(sin(ang), (raw_y - 0.5) * 2.0, field_ok);\n\n// (2) mods, then the step vector s = v * radius_eff / N, in UV units. N = taps, freq clamped to the Nyquist\n// limit N / 2 (G9); radius clamped to glow's range.\ntaps_n = clamp(floor(taps + 0.5), 1.0, 64.0);\nrmod = sample(in3, norm).x * step(0.5, src_radius_mod);\nfmod = sample(in4, norm).x * step(0.5, src_freq_mod);\nradius_eff = clamp(radius * (1.0 + rmod), 0.0, 0.3);\nfreq_eff = min(freq * (1.0 + fmod), taps_n * 0.5);\n// comb: M echoes every `spacing` steps (G11, G12); loop_n is the number of taps this kernel walks\nechoes_n = clamp(floor(echoes + 0.5), 1.0, 16.0);\nspacing_n = clamp(floor(spacing + 0.5), 1.0, 16.0);\nis_comb = step(0.5, kernel);\nloop_n = mix(taps_n, echoes_n, is_comb);\nis_stream = step(0.5, walk);\n// Streamline advances one step per tap (Resonant) or per step between echoes (Comb)\nstream_steps = mix(taps_n - 1.0, (echoes_n - 1.0) * spacing_n, is_comb);\nloop_a_end = mix(loop_n, 1.0, is_stream);\nloop_b_end = mix(1.0, stream_steps + 1.0, is_stream);\nstride = mix(1.0, spacing_n, is_comb);\n// echo weight g^m = sign * |g|^m; |g|^m as exp(m log|g|) so g = 0 and negative g never reach pow()\ng_abs = max(abs(echo_decay), 0.00000000001);\ng_neg = 1.0 - step(0.0, echo_decay);\ndx = fx * radius_eff / taps_n;\ndy = fy * radius_eff / taps_n;\nphase_rad = phase * twopi;\n\n// direction weights, branchless (as f_vf_glow): 0 both sides, 1 forward (+field), 2 backward\nfwd_weight = 1.0 - step(1.5, direction);\nbwd_weight = 1.0 - step(0.5, direction) + step(1.5, direction);\n\n// (3) center tap, i = 0: e_0 = 1, h_0 = cos(phase) (Comb: 1), counted once in every direction\nh0 = mix(cos(phase_rad), 1.0, is_comb);\naccum_r = h0 * src_r;\naccum_g = h0 * src_g;\naccum_b = h0 * src_b;\nenv_sum = 0.0;\n\n// (4) taps i = 1 .. loop_n-1. Resonant: e_i = exp(-decay i / N), h_i = e_i cos(2 pi freq_eff i / N + phase),\n// at i steps. Comb: |g|^m and g^m, at m * spacing steps.\n// Loop A, the Straight walk (loop bound 1 under Streamline: no iterations)\nfor (i = 1.0; i < loop_a_end; i += 1.0) {\n  e_res = exp(0.0 - decay * i / taps_n);\n  h_res = e_res * cos(twopi * freq_eff * i / taps_n + phase_rad);\n  e_comb = exp(i * log(g_abs));\n  h_comb = e_comb * (1.0 - 2.0 * g_neg * mod(i, 2.0));\n  e_i = mix(e_res, e_comb, is_comb);\n  h_i = mix(h_res, h_comb, is_comb);\n  // jitter dithers the tap position by up to +-0.05 step (glow's hash); 0 is the exact FIR\n  jit = (fract(sin(norm.x * 127.1 + norm.y * 311.7 + i * 43.7) * 43758.5453) - 0.5) * 0.1 * jitter;\n  pos = i * stride + jit;\n  fwd_uv = vec(norm.x + dx * pos, norm.y + dy * pos);\n  bwd_uv = vec(norm.x - dx * pos, norm.y - dy * pos);\n  wf = h_i * fwd_weight;\n  wb = h_i * bwd_weight;\n  accum_r = accum_r + sample(in1, fwd_uv, boundmode=\"clamp\").x * wf + sample(in1, bwd_uv, boundmode=\"clamp\").x * wb;\n  accum_g = accum_g + sample(in1, fwd_uv, boundmode=\"clamp\").y * wf + sample(in1, bwd_uv, boundmode=\"clamp\").y * wb;\n  accum_b = accum_b + sample(in1, fwd_uv, boundmode=\"clamp\").z * wf + sample(in1, bwd_uv, boundmode=\"clamp\").z * wb;\n  env_sum = env_sum + e_i;\n}\n\n// (4b) Loop B, the Streamline walk: pos_0 = uv, pos_k = pos_{k-1} + v(pos_{k-1}) * radius_eff / N with the\n// field re-read at each new position (nearest, clamped; the same decode and `angle` fallback as stage 1).\n// A tap sits at every step (Resonant) or every `spacing`-th step (Comb): tap_flag; its index is k / stride.\npx = norm.x;\npy = norm.y;\ncur_fx = fx;\ncur_fy = fy;\nfor (k = 1.0; k < loop_b_end; k += 1.0) {\n  px = px + cur_fx * radius_eff / taps_n;\n  py = py + cur_fy * radius_eff / taps_n;\n  rx = nearest(in2, vec(px, py), boundmode=\"clamp\").x;\n  ry = nearest(in2, vec(px, py), boundmode=\"clamp\").y;\n  ok_k = step(0.02, rx + ry) * step(0.5, src_vecfield);\n  cur_fx = mix(cos(ang), (rx - 0.5) * 2.0, ok_k);\n  cur_fy = mix(sin(ang), (ry - 0.5) * 2.0, ok_k);\n  tap_flag = 1.0 - min(mod(k, stride), 1.0);\n  m_idx = k / stride;\n  e_res = exp(0.0 - decay * m_idx / taps_n);\n  h_res = e_res * cos(twopi * freq_eff * m_idx / taps_n + phase_rad);\n  e_comb = exp(m_idx * log(g_abs));\n  h_comb = e_comb * (1.0 - 2.0 * g_neg * mod(m_idx, 2.0));\n  e_i = mix(e_res, e_comb, is_comb);\n  h_i = mix(h_res, h_comb, is_comb);\n  // jitter: a dither along the local step, in steps (0 is the exact path)\n  jit = (fract(sin(norm.x * 127.1 + norm.y * 311.7 + k * 43.7) * 43758.5453) - 0.5) * 0.1 * jitter;\n  sx = px + cur_fx * radius_eff / taps_n * jit;\n  sy = py + cur_fy * radius_eff / taps_n * jit;\n  fwd_uv = vec(sx, sy);\n  bwd_uv = vec(2.0 * norm.x - sx, 2.0 * norm.y - sy);\n  wf = h_i * fwd_weight * tap_flag;\n  wb = h_i * bwd_weight * tap_flag;\n  accum_r = accum_r + sample(in1, fwd_uv, boundmode=\"clamp\").x * wf + sample(in1, bwd_uv, boundmode=\"clamp\").x * wb;\n  accum_g = accum_g + sample(in1, fwd_uv, boundmode=\"clamp\").y * wf + sample(in1, bwd_uv, boundmode=\"clamp\").y * wb;\n  accum_b = accum_b + sample(in1, fwd_uv, boundmode=\"clamp\").z * wf + sample(in1, bwd_uv, boundmode=\"clamp\").z * wb;\n  env_sum = env_sum + e_i * tap_flag;\n}\n\n// (5) normalize by the envelope sum, never the signed sum (G10): >= 1, so no divide by zero and\n// |y| <= max|src|. Both sides: 1 + 2 sum e_i; one side: 1 + sum e_i.\nden = 1.0 + (fwd_weight + bwd_weight) * env_sum;\ny_r = accum_r / den;\ny_g = accum_g / den;\ny_b = accum_b / den;\n\n// (6) color_mix: 0 = full color, 1 = Rec. 709 luma only (FR-010); the layer stays signed\nluma = y_r * 0.2126 + y_g * 0.7152 + y_b * 0.0722;\nlayer_r = mix(y_r, luma, color_mix);\nlayer_g = mix(y_g, luma, color_mix);\nlayer_b = mix(y_b, luma, color_mix);\n\n// composite: driven = clamp(src + layer * gain), comp = mix(src, driven, mix_pct / 100)\ndriven_r = clamp(src_r + layer_r * gain, 0.0, 1.0);\ndriven_g = clamp(src_g + layer_g * gain, 0.0, 1.0);\ndriven_b = clamp(src_b + layer_b * gain, 0.0, 1.0);\ncomp_r = mix(src_r, driven_r, mix_pct / 100.0);\ncomp_g = mix(src_g, driven_g, mix_pct / 100.0);\ncomp_b = mix(src_b, driven_b, mix_pct / 100.0);\n\n// bypass: the source on both outlets (bypass_gate Param, G20); composite alpha is the source's,\n// layer alpha 1\nsrc_px = vec(src_r, src_g, src_b, src_a);\nout1 = mix(vec(comp_r, comp_g, comp_b, src_a), src_px, bypass_gate);\nout2 = mix(vec(layer_r, layer_g, layer_b, 1.0), src_px, bypass_gate);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 4,
									"numoutlets": 2,
									"outlettype": [
										"",
										""
									],
									"patching_rect": [
										22.0,
										80.0,
										550.0,
										380.0
									]
								}
							},
							{
								"box": {
									"id": "gen-obj-3",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22.0,
										490.0,
										35.0,
										22.0
									],
									"text": "out 1"
								}
							},
							{
								"box": {
									"id": "gen-obj-4",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										82.0,
										490.0,
										35.0,
										22.0
									],
									"text": "out 2"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										0
									],
									"source": [
										"gen-obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										1
									],
									"source": [
										"gen-obj-10",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										2
									],
									"source": [
										"gen-obj-11",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										3
									],
									"source": [
										"gen-obj-12",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-4",
										0
									],
									"source": [
										"gen-obj-2",
										1
									]
								}
							}
						]
					},
					"patching_rect": [
						3060.0,
						450.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_vfresonate_pix @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_vfresonate_pix"
				}
			},
			{
				"box": {
					"id": "obj-6",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						3731.6794863550167,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "vfresonate_autopattr"
				}
			},
			{
				"box": {
					"id": "obj-9",
					"maxclass": "panel",
					"angle": 270.0,
					"background": 1,
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						1.0
					],
					"border": 1,
					"bordercolor": [
						0.0,
						0.03529411765,
						0.2274509804,
						1.0
					],
					"mode": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3511.6794863550167,
						260.0,
						190.0,
						196.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						294.0
					],
					"proportion": 0.5
				}
			},
			{
				"box": {
					"id": "obj-10",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3731.6794863550167,
						200.0,
						80.0,
						21.0
					],
					"presentation": 1,
					"presentation_rect": [
						17.0,
						0.0,
						92.0,
						21.0
					],
					"text": "Resonate"
				}
			},
			{
				"box": {
					"id": "obj-19f",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Takes texture",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3731.6794863550167,
						232.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						5.0,
						5.0,
						5.0
					],
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "obj-19h",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.35,
						0.75,
						0.95,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Takes vecfield",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3743.6794863550167,
						232.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.5,
						5.0,
						5.0,
						5.0
					],
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "obj-19g",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Outputs texture",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3731.6794863550167,
						244.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						12.0,
						5.0,
						5.0
					],
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "vecfield: the direction the filter runs",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						260.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-101",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						260.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-103",
					"maxclass": "inlet",
					"comment": "radius mod",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-104",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						430.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-106",
					"maxclass": "inlet",
					"comment": "freq mod",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-107",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						600.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-102",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						260.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_vecfield"
				}
			},
			{
				"box": {
					"id": "obj-105",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_radius_mod"
				}
			},
			{
				"box": {
					"id": "obj-108",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_freq_mod"
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Reach of the walk in UV at field magnitude 1; the N taps spread over it",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::radius",
					"parameter_enable": 1,
					"patching_rect": [
						46.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						172.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.1
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "radius",
							"parameter_mmax": 0.3,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "radius",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "radius"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "radius",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-22",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						35.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-5.5,
						154.0,
						50.0,
						18.0
					],
					"text": "Radius",
					"textjustification": 1,
					"varname": "lbl_radius"
				}
			},
			{
				"box": {
					"id": "obj-23",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Ripples per reach (cycles per reach). Clamped to taps / 2 (Nyquist)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::freq",
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						172.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								4.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "freq",
							"parameter_mmax": 16.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "freq",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "freq"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "freq",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-25",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						145.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						31.5,
						154.0,
						50.0,
						18.0
					],
					"text": "Freq",
					"textjustification": 1,
					"varname": "lbl_freq"
				}
			},
			{
				"box": {
					"id": "obj-26",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Damping in e-folds per reach. 0 = undamped ripple; Q = pi * freq / decay",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::decay",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						172.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								2.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "decay",
							"parameter_mmax": 10.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "decay",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "decay"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "decay",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						940.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-28",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						255.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						68.5,
						154.0,
						50.0,
						18.0
					],
					"text": "Decay",
					"textjustification": 1,
					"varname": "lbl_decay"
				}
			},
			{
				"box": {
					"id": "obj-29",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Phase of the cosine, in cycles",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::phase",
					"parameter_enable": 1,
					"patching_rect": [
						368.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						234.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "phase",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "phase",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "phase"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "phase",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1090.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-31",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						365.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-5.5,
						216.0,
						50.0,
						18.0
					],
					"text": "Phase",
					"textjustification": 1,
					"varname": "lbl_phase"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Taps along the walk (the loop bound). More taps = finer ripple, more cost",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::taps",
					"parameter_enable": 1,
					"patching_rect": [
						478.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						154.0,
						234.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								32.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "taps",
							"parameter_mmax": 64.0,
							"parameter_mmin": 4.0,
							"parameter_modmode": 3,
							"parameter_shortname": "taps",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "taps"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "taps",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1240.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-34",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						475.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						142.5,
						216.0,
						50.0,
						18.0
					],
					"text": "Taps",
					"textjustification": 1,
					"varname": "lbl_taps"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "0 = both sides, 1 = forward (+field, a trail), 2 = backward",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::direction",
					"parameter_enable": 1,
					"patching_rect": [
						588.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						234.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "direction",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "direction",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "direction"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "direction",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1390.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-37",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						585.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						31.5,
						216.0,
						50.0,
						18.0
					],
					"text": "Dir",
					"textjustification": 1,
					"varname": "lbl_direction"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Comb: steps between echoes (a step is radius / taps); echo m sits at m * spacing steps",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::spacing",
					"parameter_enable": 1,
					"patching_rect": [
						698.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						234.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								3.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "spacing",
							"parameter_mmax": 16.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "spacing",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "spacing"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "spacing",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1540.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-40",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						695.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						68.5,
						216.0,
						50.0,
						18.0
					],
					"text": "Space",
					"textjustification": 1,
					"varname": "lbl_spacing"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Comb: number of copies, the original included",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::echoes",
					"parameter_enable": 1,
					"patching_rect": [
						808.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						234.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								4.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "echoes",
							"parameter_mmax": 16.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "echoes",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "echoes"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "echoes",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1690.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-43",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						805.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						105.5,
						216.0,
						50.0,
						18.0
					],
					"text": "Echoes",
					"textjustification": 1,
					"varname": "lbl_echoes"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Comb: weight of echo m is echo_decay^m; negative alternates sign (odd teeth). Normalized by the sum of |weights|, so it stays bounded",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::echo_decay",
					"parameter_enable": 1,
					"patching_rect": [
						918.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						271.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "echo_decay",
							"parameter_mmax": 1.0,
							"parameter_mmin": -1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "echo_decay",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "echo_decay"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "echo_decay",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1840.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-46",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						915.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-5.5,
						253.0,
						50.0,
						18.0
					],
					"text": "E.Decay",
					"textjustification": 1,
					"varname": "lbl_echo_decay"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Direction in degrees where there is no field (nothing on inlet 1, or a black texel)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::angle",
					"parameter_enable": 1,
					"patching_rect": [
						1036.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						172.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "angle",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 3,
							"parameter_shortname": "angle",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "angle"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "angle",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1990.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-49",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1025.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						105.5,
						154.0,
						50.0,
						18.0
					],
					"text": "Angle",
					"textjustification": 1,
					"varname": "lbl_angle"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Per-pixel dither of the tap positions (hides banding at long reach, smears fast ripples). 0 = exact",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::jitter",
					"parameter_enable": 1,
					"patching_rect": [
						1138.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						271.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "jitter",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "jitter",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "jitter"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "jitter",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2140.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-52",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1135.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						31.5,
						253.0,
						50.0,
						18.0
					],
					"text": "Jitter",
					"textjustification": 1,
					"varname": "lbl_jitter"
				}
			},
			{
				"box": {
					"id": "obj-53",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "0 = full-color layer, 1 = luma only (Rec. 709)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::color_mix",
					"parameter_enable": 1,
					"patching_rect": [
						1248.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						271.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "color_mix",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "color_mix",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "color_mix"
				}
			},
			{
				"box": {
					"id": "obj-54",
					"maxclass": "attrui",
					"attr": "color_mix",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2290.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-55",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1245.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						68.5,
						253.0,
						50.0,
						18.0
					],
					"text": "Color",
					"textjustification": 1,
					"varname": "lbl_color_mix"
				}
			},
			{
				"box": {
					"id": "obj-56",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Layer intensity added to the source",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::gain",
					"parameter_enable": 1,
					"patching_rect": [
						1358.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						271.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.8
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "gain",
							"parameter_mmax": 1.5,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "gain",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "gain"
				}
			},
			{
				"box": {
					"id": "obj-57",
					"maxclass": "attrui",
					"attr": "gain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2440.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-58",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1355.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						105.5,
						253.0,
						50.0,
						18.0
					],
					"text": "Gain",
					"textjustification": 1,
					"varname": "lbl_gain"
				}
			},
			{
				"box": {
					"id": "obj-59",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Blend toward the driven (source + layer) state. Internal Param named mix_pct (mix is a codebox operator)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_vfresonate_pix::mix_pct",
					"parameter_enable": 1,
					"patching_rect": [
						1468.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						154.0,
						271.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								100.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "mix_pct",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "mix_pct",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "mix_pct"
				}
			},
			{
				"box": {
					"id": "obj-60",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2590.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-61",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1465.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						142.5,
						253.0,
						50.0,
						18.0
					],
					"text": "Mix",
					"textjustification": 1,
					"varname": "lbl_mix_pct"
				}
			},
			{
				"box": {
					"id": "obj-62",
					"maxclass": "live.text",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"hint": "Resonant: a decaying cosine, edges shed fading ripples. Comb: evenly spaced fading copies of an edge (feedforward echoes)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"param_connect": "#0_vfresonate_pix::kernel",
					"parameter_enable": 1,
					"patching_rect": [
						1580.0,
						250.0,
						40.5,
						17.0
					],
					"presentation": 1,
					"presentation_rect": [
						48.0,
						21.0,
						70.0,
						16.0
					],
					"text": "Reson",
					"texton": "Comb",
					"saved_attribute_attributes": {
						"bgoncolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_enum": [
								"Reson",
								"Comb"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "kernel",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "kernel",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "kernel",
					"activebgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"activebgoncolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextoncolor": [
						0.8,
						0.8,
						0.8,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "obj-63",
					"maxclass": "attrui",
					"attr": "kernel",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2740.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-65",
					"maxclass": "live.text",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"hint": "Straight: one field read per pixel, a line along it. Stream: the field is re-read at every step, so the taps follow the field's curves (the tap positions are the streamline; both sides are its reflection through the pixel)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"param_connect": "#0_vfresonate_pix::walk",
					"parameter_enable": 1,
					"patching_rect": [
						1680.0,
						250.0,
						60.0,
						17.0
					],
					"presentation": 1,
					"presentation_rect": [
						36.0,
						41.0,
						76.0,
						16.0
					],
					"text": "Straight",
					"texton": "Stream",
					"saved_attribute_attributes": {
						"bgoncolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_enum": [
								"Straight",
								"Stream"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "walk",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "walk",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "walk",
					"activebgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"activebgoncolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextoncolor": [
						0.8,
						0.8,
						0.8,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "obj-66",
					"maxclass": "attrui",
					"attr": "walk",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2890.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-68",
					"maxclass": "jsui",
					"filename": "bypass_toggle.js",
					"hint": "Bypass",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"presentation": 1,
					"patching_rect": [
						3731.6794863550167,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						168.0,
						5.0,
						18.0,
						12.0
					],
					"valuepopuplabel": 1,
					"varname": "bypass"
				}
			},
			{
				"box": {
					"id": "obj-69",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						3731.6794863550167,
						160.0,
						131.0,
						22.0
					],
					"text": "prepend param bypass_gate"
				}
			},
			{
				"box": {
					"id": "obj-rd-0",
					"maxclass": "newobj",
					"patching_rect": [
						460.0,
						802.0,
						40.0,
						22.0
					],
					"text": "r dim",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-5",
					"maxclass": "newobj",
					"patching_rect": [
						600.0,
						802.0,
						60.0,
						22.0
					],
					"text": "loadbang",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-6",
					"maxclass": "newobj",
					"patching_rect": [
						600.0,
						832.0,
						70.0,
						22.0
					],
					"text": "s trig_res",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": []
				}
			},
			{
				"box": {
					"id": "obj-graph",
					"maxclass": "jsui",
					"filename": "f_panel_graph.js",
					"jsarguments": [
						"resonate",
						0.0,
						90.0,
						178.0,
						"inline"
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "graph",
					"patching_rect": [
						380.0,
						1242.0,
						190.0,
						102.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						60.0,
						178.0,
						90.0
					]
				}
			},
			{
				"box": {
					"id": "obj-menulabel-kernel",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						612.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						19.0,
						42.0,
						18.0
					],
					"text": "Kernel",
					"textjustification": 0,
					"varname": "lbl_kernel"
				}
			},
			{
				"box": {
					"id": "obj-menulabel-walk",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						612.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						39.0,
						30.0,
						18.0
					],
					"text": "Walk",
					"textjustification": 0,
					"varname": "lbl_walk"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_vecfield",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						154.0,
						108.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_radius_mod",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						430.0,
						154.0,
						120.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_freq_mod",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						154.0,
						108.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3731.6794863550167,
						194.0,
						102.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_radius",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.5,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_freq",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_decay",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_phase",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						368.0,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_taps",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						478.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_direction",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						588.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_spacing",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_echoes",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_echo_decay",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_angle",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1036.5,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_jitter",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1138.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_color_mix",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1248.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1358.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_mix_pct",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1468.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_kernel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1580.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_walk",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1680.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_vecfield",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_radius_mod",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_freq_mod",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_radius",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_freq",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_decay",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_phase",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_taps",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_direction",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_spacing",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1540.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_echoes",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1690.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_echo_decay",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1840.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_angle",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1990.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_jitter",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2140.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_color_mix",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2290.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2440.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2590.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_kernel",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2740.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_walk",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2890.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r20"
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"obj-1",
						0
					],
					"destination": [
						"obj-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-3",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						39.5,
						98.0,
						28.0,
						98.0,
						28.0,
						444.0,
						3069.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-3",
						2
					],
					"destination": [
						"obj-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-5",
						0
					],
					"destination": [
						"obj-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-5",
						1
					],
					"destination": [
						"obj-201",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-100",
						0
					],
					"destination": [
						"obj-101",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-101",
						0
					],
					"destination": [
						"obj-5",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						444.0,
						3135.1666666666665,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-101",
						1
					],
					"destination": [
						"obj-102",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-103",
						0
					],
					"destination": [
						"obj-104",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-104",
						0
					],
					"destination": [
						"obj-5",
						2
					],
					"midpoints": [
						439.5,
						98.0,
						18.0,
						98.0,
						18.0,
						444.0,
						3200.8333333333335,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-104",
						1
					],
					"destination": [
						"obj-105",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-106",
						0
					],
					"destination": [
						"obj-107",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-107",
						0
					],
					"destination": [
						"obj-5",
						3
					],
					"midpoints": [
						609.5,
						98.0,
						13.0,
						98.0,
						13.0,
						444.0,
						3266.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-107",
						1
					],
					"destination": [
						"obj-108",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-68",
						0
					],
					"destination": [
						"obj-69",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						0
					],
					"destination": [
						"obj-20",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						1
					],
					"destination": [
						"obj-23",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						2
					],
					"destination": [
						"obj-26",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						3
					],
					"destination": [
						"obj-29",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						4
					],
					"destination": [
						"obj-32",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						5
					],
					"destination": [
						"obj-35",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						6
					],
					"destination": [
						"obj-38",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						7
					],
					"destination": [
						"obj-41",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						8
					],
					"destination": [
						"obj-44",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						9
					],
					"destination": [
						"obj-47",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						10
					],
					"destination": [
						"obj-50",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						11
					],
					"destination": [
						"obj-53",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						12
					],
					"destination": [
						"obj-56",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						13
					],
					"destination": [
						"obj-59",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						14
					],
					"destination": [
						"obj-62",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						15
					],
					"destination": [
						"obj-65",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-5",
						0
					],
					"destination": [
						"obj-rd-6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-0",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						469.5,
						830.0,
						8.0,
						830.0,
						8.0,
						444.0,
						3069.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-102",
						0
					],
					"destination": [
						"rt-s1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-105",
						0
					],
					"destination": [
						"rt-s2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-108",
						0
					],
					"destination": [
						"rt-s3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-69",
						0
					],
					"destination": [
						"rt-s4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-20",
						0
					],
					"destination": [
						"rt-s5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-23",
						0
					],
					"destination": [
						"rt-s6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-26",
						0
					],
					"destination": [
						"rt-s7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-29",
						0
					],
					"destination": [
						"rt-s8",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-32",
						0
					],
					"destination": [
						"rt-s9",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-35",
						0
					],
					"destination": [
						"rt-s10",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-38",
						0
					],
					"destination": [
						"rt-s11",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-41",
						0
					],
					"destination": [
						"rt-s12",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-44",
						0
					],
					"destination": [
						"rt-s13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-47",
						0
					],
					"destination": [
						"rt-s14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-50",
						0
					],
					"destination": [
						"rt-s15",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-53",
						0
					],
					"destination": [
						"rt-s16",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-56",
						0
					],
					"destination": [
						"rt-s17",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-59",
						0
					],
					"destination": [
						"rt-s18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-62",
						0
					],
					"destination": [
						"rt-s19",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-65",
						0
					],
					"destination": [
						"rt-s20",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r1",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r2",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						199.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r3",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						349.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r4",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						499.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r5",
						0
					],
					"destination": [
						"obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-21",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						649.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r6",
						0
					],
					"destination": [
						"obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-24",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						799.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r7",
						0
					],
					"destination": [
						"obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-27",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						949.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r8",
						0
					],
					"destination": [
						"obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-30",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						1099.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r9",
						0
					],
					"destination": [
						"obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-33",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						1249.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r10",
						0
					],
					"destination": [
						"obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-36",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						1399.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r11",
						0
					],
					"destination": [
						"obj-39",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-39",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						1549.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r12",
						0
					],
					"destination": [
						"obj-42",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-42",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						1699.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r13",
						0
					],
					"destination": [
						"obj-45",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-45",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						1849.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r14",
						0
					],
					"destination": [
						"obj-48",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-48",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						1999.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r15",
						0
					],
					"destination": [
						"obj-51",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-51",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						2149.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r16",
						0
					],
					"destination": [
						"obj-54",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-54",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						2299.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r17",
						0
					],
					"destination": [
						"obj-57",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-57",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						2449.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r18",
						0
					],
					"destination": [
						"obj-60",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-60",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						2599.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r19",
						0
					],
					"destination": [
						"obj-63",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-63",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						2749.5,
						443.0,
						3069.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r20",
						0
					],
					"destination": [
						"obj-66",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-66",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						2899.5,
						443.0,
						3069.5,
						443.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"radius",
				"radius",
				0
			],
			"obj-23": [
				"freq",
				"freq",
				0
			],
			"obj-26": [
				"decay",
				"decay",
				0
			],
			"obj-29": [
				"phase",
				"phase",
				0
			],
			"obj-32": [
				"taps",
				"taps",
				0
			],
			"obj-35": [
				"direction",
				"direction",
				0
			],
			"obj-38": [
				"spacing",
				"spacing",
				0
			],
			"obj-41": [
				"echoes",
				"echoes",
				0
			],
			"obj-44": [
				"echo_decay",
				"echo_decay",
				0
			],
			"obj-47": [
				"angle",
				"angle",
				0
			],
			"obj-50": [
				"jitter",
				"jitter",
				0
			],
			"obj-53": [
				"color_mix",
				"color_mix",
				0
			],
			"obj-56": [
				"gain",
				"gain",
				0
			],
			"obj-59": [
				"mix_pct",
				"mix_pct",
				0
			],
			"obj-62": [
				"kernel",
				"kernel",
				0
			],
			"obj-65": [
				"walk",
				"walk",
				0
			],
			"parameterbanks": {
				"0": {
					"index": 0,
					"name": "",
					"parameters": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					],
					"buttons": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					]
				}
			},
			"inherited_shortname": 1
		},
		"autosave": 0
	}
}