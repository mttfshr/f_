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
					"comment": "streaks",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						702.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "Hatch strokes, luma on black (color is downstream's job): strokes follow the tensor's structure axis and lengthen where coherence is high; grain where it is low; nothing below the structure floor. @type float32."
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "streak field",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						100.0,
						702.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "The same field without the Line style (soft strokes), for downstream styling or gating. NOT a tensor and not a vecfield."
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
					"numoutlets": 15,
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
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						1087.0,
						22.0
					],
					"text": "route lines_on reach grain density contrast line_hard structure_floor angle_offset coh_floor line_gap bite soften tone inject regrow"
				}
			},
			{
				"box": {
					"id": "obj-64",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// Lines style, Soften, horizontal pass: 9 Gaussian taps of the raw tensor.\n// Mirror: tests/modules/tf_hatch/tf_hatch_lines_mirror.py `blur`. soften is in frame heights.\nParam soften(0.0222);\nParam grid_w(960.0);\nParam grid_h(540.0);\n\nst = soften * grid_h * 0.25 / grid_w;\nacc = sample(in1, norm, boundmode=\"clamp\");\nwsum = 1.0;\nfor (k = 1; k <= 4; k += 1) {\n    wk = exp(0.0 - k * k / 8.0);\n    acc = acc + wk * sample(in1, vec(norm.x + k * st, norm.y), boundmode=\"clamp\");\n    acc = acc + wk * sample(in1, vec(norm.x - k * st, norm.y), boundmode=\"clamp\");\n    wsum = wsum + 2.0 * wk;\n}\nout1 = acc / wsum;\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						30.0,
						380.0,
						248.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_blur_h @adapt 0 @dim 16 16 @type float32",
					"varname": "#0_hatch_stage_blur_h"
				}
			},
			{
				"box": {
					"id": "obj-65",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// Lines style, Soften, vertical pass. Mirror: `blur`. soften is in frame heights.\nParam soften(0.0222);\n\nst = soften * 0.25;\nacc = sample(in1, norm, boundmode=\"clamp\");\nwsum = 1.0;\nfor (k = 1; k <= 4; k += 1) {\n    wk = exp(0.0 - k * k / 8.0);\n    acc = acc + wk * sample(in1, vec(norm.x, norm.y + k * st), boundmode=\"clamp\");\n    acc = acc + wk * sample(in1, vec(norm.x, norm.y - k * st), boundmode=\"clamp\");\n    wsum = wsum + 2.0 * wk;\n}\nout1 = acc / wsum;\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						30.0,
						430.0,
						248.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_blur_v @adapt 0 @dim 16 16 @type float32",
					"varname": "#0_hatch_stage_blur_v"
				}
			},
			{
				"box": {
					"id": "obj-66",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// Stage E1 (f_tf_hatch v2): tensor decode + presence. in1 = the TENSOR\n// (f_tf_tensormap outlet 0, raw float32; f_tensor_type.md encoding).\n// Mirrors tests/modules/tf_hatch/tf_hatch_mirror.py stage_e1 (aux_mode\n// \"unsigned_nearest\", spec OQ2 decided 2026-10-28). Intermediate texture,\n// NEVER an outlet; unbounded float32 (no clamp, no 0.5 offset).\n//\n// out1 = (ca, sa, coh, pres):\n//   (ca, sa)  cos/sin of the ALONG-structure axis + angle_offset*pi/2. The\n//             axis is an unoriented line; E2 recovers sign continuity itself\n//             (dot-product alignment), so this pair is read with `nearest`\n//             only (interpolating it would flip sign at the horizontal cut).\n//   coh       coherence (lambda1-lambda2)/(lambda1+lambda2), gain-free\n//             (tensormap plan ADR-2). Enters E2 ONLY as direction persistence.\n//   pres      PRESENCE: smooth ramp on the tensormap-encoded trace (R + B)\n//             against structure_floor^2. Brightness gate only (E3 applies it).\n//   Where trace <= eps_trace (zero / direction-undefined tensor): axis UNSET\n//   (0, 0), coh 0, pres 0 -- never an atan2(0,0) artifact.\n//\n// DECODE IDIOM: .specify/stable/f_tf_glyph/plan.md ADR-2 WITHOUT the gain divide (the Strength\n// dial was removed 2026-10-29: axis and coherence are ratios and presence reads the\n// encoded trace, so dividing the tensormap's gain back out changed nothing but the\n// zero guard). Everything below is in ENCODED units (J * the tensormap's strength):\n//   Jxx = R; Jxy = (G-0.5)*2; Jyy = B\n//   theta = 0.5*atan2(2*Jxy, Jxx-Jyy)  (GRADIENT axis; along = theta + pi/2)\n// The read is AT norm (texel centred, always in-bounds).\n\nParam angle_offset(0.0);\nParam structure_floor(0.1);\n\n// zero-tensor guard on the ENCODED trace (was 1e-6 in J units = 1e-4 at strength 100)\neps_trace = 0.0001;\n\n// (component access INLINE on sample(): on a stored variable it silently fails)\njxx = sample(in1, norm).r;\njxy = (sample(in1, norm).g - 0.5) * 2.0;\njyy = sample(in1, norm).b;\ntrace = jxx + jyy;\ndiff = jxx - jyy;\nroot = sqrt(diff*diff + 4.0*jxy*jxy);\ntheta = 0.5 * atan2(2.0*jxy, diff);\n\niso = 1.0 - step(eps_trace, trace);   // 1 = zero/undefined tensor\ncoh = clamp(root / max(trace, eps_trace), 0.0, 1.0);\n\neff = theta + halfpi + angle_offset * halfpi;\nca = cos(eff) * (1.0 - iso);\nsa = sin(eff) * (1.0 - iso);\n\n// presence: enc_trace = R + B = trace * the producing tensormap's strength.\n// thr = floor^2 (finer at the low end); ramp 0.5*thr -> 1.5*thr (+ a hair, so\n// floor 0 is a step at the iso guard).\nenc_trace = sample(in1, norm).r + sample(in1, norm).b;\nthr = structure_floor * structure_floor;\npres = smoothstep(0.5 * thr, 1.5 * thr + 0.000001, enc_trace) * (1.0 - iso);\n\nout1 = vec(ca, sa, coh * (1.0 - iso), pres);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						30.0,
						480.0,
						232.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_axis @adapt 0 @dim 16 16 @type float32",
					"varname": "#0_hatch_stage_axis"
				}
			},
			{
				"box": {
					"id": "obj-67",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// Lines style: average the previous state along the axis field, plus a little fixed noise.\n// Mirror: `along`, `uneven_steps`. Left inlet: the axis stage (stage E1's codebox). Right inlet: the previous state.\n// Step lengths are uneven on purpose: equal whole-texel steps ripple along vertical lines (T102).\n\n// Arithmetic hash: \"Hash without Sine\", Copyright (c) 2014 David Hoskins, MIT; see package/licenses/hash-without-sine-MIT.txt\nhash12(ha, hb) {\n    hx = fract(ha * 0.1031);\n    hy = fract(hb * 0.1031);\n    hz = hx;\n    hd = hx * (hy + 33.33) + hy * (hz + 33.33) + hz * (hx + 33.33);\n    hx = hx + hd;\n    hy = hy + hd;\n    hz = hz + hd;\n    return fract((hx + hy) * hz);\n}\n\n// The state at texel coordinate (qx, qy), blended by hand: sample() falls back to nearest at coordinates like these\n// (measured in T106), and the loop needs the blend.\nblend_state(qx, qy, gw, gh) {\n    tx = qx - 0.5;\n    ty = qy - 0.5;\n    ix = floor(tx);\n    iy = floor(ty);\n    fx = tx - ix;\n    fy = ty - iy;\n    u0 = (clamp(ix, 0.0, gw - 1.0) + 0.5) / gw;\n    u1 = (clamp(ix + 1.0, 0.0, gw - 1.0) + 0.5) / gw;\n    v0 = (clamp(iy, 0.0, gh - 1.0) + 0.5) / gh;\n    v1 = (clamp(iy + 1.0, 0.0, gh - 1.0) + 0.5) / gh;\n    top = mix(nearest(in2, vec(u0, v0)).x, nearest(in2, vec(u1, v0)).x, fx);\n    bot = mix(nearest(in2, vec(u0, v1)).x, nearest(in2, vec(u1, v1)).x, fx);\n    return mix(top, bot, fy);\n}\n\nParam line_gap(0.0222);\nParam inject(0.02);\nParam restart(0.0);\nParam grid_w(960.0);\nParam grid_h(540.0);\n\nbase = line_gap * grid_h / 5.0;\nx0 = norm.x * grid_w;\ny0 = norm.y * grid_h;\nacc = sample(in2, norm, boundmode=\"clamp\").x;\nca0 = nearest(in1, norm).x;\nsa0 = nearest(in1, norm).y;\nok0 = step(0.000001, sqrt(ca0 * ca0 + sa0 * sa0));\nca0 = mix(1.0, ca0, ok0);\nsa0 = mix(0.0, sa0, ok0);\npx = x0;\npy = y0;\ndx = 0.0;\ndy = 0.0;\nfor (side = 0; side < 2; side += 1) {\n    px = x0;\n    py = y0;\n    dx = ca0 * (1.0 - 2.0 * side);\n    dy = sa0 * (1.0 - 2.0 * side);\n    for (k = 1; k <= 8; k += 1) {\n        // the axis at the nearest texel centre (nearest() blends when a coordinate is off centre)\n        au = clamp(floor(px), 0.0, grid_w - 1.0) + 0.5;\n        av = clamp(floor(py), 0.0, grid_h - 1.0) + 0.5;\n        ax = nearest(in1, vec(au / grid_w, av / grid_h)).x;\n        ay = nearest(in1, vec(au / grid_w, av / grid_h)).y;\n        oka = step(0.000001, sqrt(ax * ax + ay * ay));\n        ax = mix(1.0, ax, oka);\n        ay = mix(0.0, ay, oka);\n        flipv = 2.0 * step(0.0, ax * dx + ay * dy) - 1.0;\n        dx = ax * flipv;\n        dy = ay * flipv;\n        hk = base * (0.7 + 0.6 * fract(k * 0.6180339887));\n        // Look half a step ahead and go in THAT direction: straight steps land outside a curve, and the lines then\n        // creep for as long as the loop runs.\n        au = clamp(floor(px + 0.5 * hk * dx), 0.0, grid_w - 1.0) + 0.5;\n        av = clamp(floor(py + 0.5 * hk * dy), 0.0, grid_h - 1.0) + 0.5;\n        ax = nearest(in1, vec(au / grid_w, av / grid_h)).x;\n        ay = nearest(in1, vec(au / grid_w, av / grid_h)).y;\n        oka = step(0.000001, sqrt(ax * ax + ay * ay));\n        ax = mix(1.0, ax, oka);\n        ay = mix(0.0, ay, oka);\n        flipv = 2.0 * step(0.0, ax * dx + ay * dy) - 1.0;\n        dx = ax * flipv;\n        dy = ay * flipv;\n        px = px + hk * dx;\n        py = py + hk * dy;\n        acc = acc + blend_state(px, py, grid_w, grid_h);\n    }\n}\nrnd = hash12(floor(x0), floor(y0));\nv = acc / 17.0 + inject * (rnd - 0.5);\nv = mix(v, rnd, restart);\nout1 = vec(v, v, v, 1.0);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						30.0,
						530.0,
						240.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_along @adapt 0 @dim 16 16 @type float32",
					"varname": "#0_hatch_stage_along"
				}
			},
			{
				"box": {
					"id": "obj-68",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// Lines style: difference of Gaussians across the lines, around 0.5. The result is the loop's state.\n// Mirror: `across`. Left inlet: the smeared state. Right inlet: the axis stage.\n// The state at texel coordinate (qx, qy), blended by hand: sample() falls back to nearest at coordinates like these\n// (measured in T106), and the loop needs the blend.\nblend_state(qx, qy, gw, gh) {\n    tx = qx - 0.5;\n    ty = qy - 0.5;\n    ix = floor(tx);\n    iy = floor(ty);\n    fx = tx - ix;\n    fy = ty - iy;\n    u0 = (clamp(ix, 0.0, gw - 1.0) + 0.5) / gw;\n    u1 = (clamp(ix + 1.0, 0.0, gw - 1.0) + 0.5) / gw;\n    v0 = (clamp(iy, 0.0, gh - 1.0) + 0.5) / gh;\n    v1 = (clamp(iy + 1.0, 0.0, gh - 1.0) + 0.5) / gh;\n    top = mix(nearest(in1, vec(u0, v0)).x, nearest(in1, vec(u1, v0)).x, fx);\n    bot = mix(nearest(in1, vec(u0, v1)).x, nearest(in1, vec(u1, v1)).x, fx);\n    return mix(top, bot, fy);\n}\n\nParam line_gap(0.0222);\nParam bite(4.0);\nParam grid_w(960.0);\nParam grid_h(540.0);\n\nca = nearest(in2, norm).x;\nsa = nearest(in2, norm).y;\nok = step(0.000001, sqrt(ca * ca + sa * sa));\nca = mix(1.0, ca, ok);\nsa = mix(0.0, sa, ok);\nstx = (0.0 - sa) * line_gap * grid_h * 0.09;    // one tap, in texels\nsty = ca * line_gap * grid_h * 0.09;\nx0 = norm.x * grid_w;\ny0 = norm.y * grid_h;\nc0 = sample(in1, norm, boundmode=\"clamp\").x;\na1 = c0;\na2 = c0;\ns1 = 1.0;\ns2 = 1.0;\nfor (k = 1; k <= 7; k += 1) {\n    pair = blend_state(x0 + k * stx, y0 + k * sty, grid_w, grid_h) + blend_state(x0 - k * stx, y0 - k * sty, grid_w, grid_h);\n    w1 = exp(0.0 - k * k / 5.78);\n    w2 = exp(0.0 - k * k / 23.12);\n    a1 = a1 + w1 * pair;\n    a2 = a2 + w2 * pair;\n    s1 = s1 + 2.0 * w1;\n    s2 = s2 + 2.0 * w2;\n}\nv = clamp(0.5 + bite * (a1 / s1 - a2 / s2), 0.0, 1.0);\nout1 = vec(v, v, v, 1.0);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						30.0,
						580.0,
						248.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_across @adapt 0 @dim 16 16 @type float32",
					"varname": "#0_hatch_stage_across"
				}
			},
			{
				"box": {
					"id": "obj-69",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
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
							400.0,
							300.0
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
									"id": "gen-obj-2",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22.0,
										100.0,
										35.0,
										22.0
									],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"gen-obj-1",
										0
									],
									"destination": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						30.0,
						630.0,
						232.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_hold @adapt 0 @dim 16 16 @type float32",
					"varname": "#0_hatch_stage_hold"
				}
			},
			{
				"box": {
					"id": "obj-70",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// f_tf_hatch -- stroke-texture PRE-STAGE, H pass (2026-10-30).\n// Spec: tests/modules/tf_hatch/tf_hatch_mirror.py `stage_prefilter` (this is its first loop).\n//\n// The stroke texture is box-filtered down by 4 on each axis ahead of E2: E2's cost with a texture is the\n// texture's footprint x the tiling stride (1080p float32: 13 ms; 1/4 size: 5 ms) and the streaking averages the\n// fine detail away anyway. This pass renders ow x (render height): each output texel is the mean of four\n// nearest taps spread evenly across it. The taps are offsets from `norm` in units of the OUTPUT texel (1/ow),\n// so no source size is needed (a codebox cannot read an input's size, and live `dim` reads 1).\n// `ow` = max(1, render width // 4), driven by Vsynth through render_dim `downsample`; the stage's own size\n// (ow x H) is set by the same plumbing.\n// Rule: one tap per statement (a long single sum trips the jit.gl.pix translator; the spike probe hung on it).\n//\n// in1: the stroke texture (any size).   out1: the horizontally reduced texture.\n\nParam ow(64);\n\niw = 1.0 / max(ow, 1.0);\n\nacc = nearest(in1, vec(norm.x - 0.375 * iw, norm.y));\nacc = acc + nearest(in1, vec(norm.x - 0.125 * iw, norm.y));\nacc = acc + nearest(in1, vec(norm.x + 0.125 * iw, norm.y));\nacc = acc + nearest(in1, vec(norm.x + 0.375 * iw, norm.y));\n\nout1 = acc * 0.25;\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						298.0,
						380.0,
						240.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_pre_h @adapt 0 @dim 64 64 @type float32",
					"varname": "#0_hatch_stage_pre_h"
				}
			},
			{
				"box": {
					"id": "obj-71",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// f_tf_hatch -- stroke-texture PRE-STAGE, V pass (2026-10-30).\n// Spec: tests/modules/tf_hatch/tf_hatch_mirror.py `stage_prefilter` (this is its second loop).\n//\n// Takes the H pass's output (ow x render height) down to ow x oh: each output texel is the mean of four nearest\n// taps spread evenly across it vertically, as offsets from `norm` in units of the OUTPUT texel (1/oh), so no\n// source size is needed. `oh` = max(1, render height // 4), driven by Vsynth through render_dim `downsample`.\n// The result is what E2 reads as its stroke texture (Grain tiles it, Density thresholds its luma).\n//\n// in1: the H pass's output.   out1: the reduced stroke texture.\n\nParam oh(64);\n\nih = 1.0 / max(oh, 1.0);\n\nacc = nearest(in1, vec(norm.x, norm.y - 0.375 * ih));\nacc = acc + nearest(in1, vec(norm.x, norm.y - 0.125 * ih));\nacc = acc + nearest(in1, vec(norm.x, norm.y + 0.125 * ih));\nacc = acc + nearest(in1, vec(norm.x, norm.y + 0.375 * ih));\n\nout1 = acc * 0.25;\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						298.0,
						430.0,
						240.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_pre_v @adapt 0 @dim 64 64 @type float32",
					"varname": "#0_hatch_stage_pre_v"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// Stage E1 (f_tf_hatch v2): tensor decode + presence. in1 = the TENSOR\n// (f_tf_tensormap outlet 0, raw float32; f_tensor_type.md encoding).\n// Mirrors tests/modules/tf_hatch/tf_hatch_mirror.py stage_e1 (aux_mode\n// \"unsigned_nearest\", spec OQ2 decided 2026-10-28). Intermediate texture,\n// NEVER an outlet; unbounded float32 (no clamp, no 0.5 offset).\n//\n// out1 = (ca, sa, coh, pres):\n//   (ca, sa)  cos/sin of the ALONG-structure axis + angle_offset*pi/2. The\n//             axis is an unoriented line; E2 recovers sign continuity itself\n//             (dot-product alignment), so this pair is read with `nearest`\n//             only (interpolating it would flip sign at the horizontal cut).\n//   coh       coherence (lambda1-lambda2)/(lambda1+lambda2), gain-free\n//             (tensormap plan ADR-2). Enters E2 ONLY as direction persistence.\n//   pres      PRESENCE: smooth ramp on the tensormap-encoded trace (R + B)\n//             against structure_floor^2. Brightness gate only (E3 applies it).\n//   Where trace <= eps_trace (zero / direction-undefined tensor): axis UNSET\n//   (0, 0), coh 0, pres 0 -- never an atan2(0,0) artifact.\n//\n// DECODE IDIOM: .specify/stable/f_tf_glyph/plan.md ADR-2 WITHOUT the gain divide (the Strength\n// dial was removed 2026-10-29: axis and coherence are ratios and presence reads the\n// encoded trace, so dividing the tensormap's gain back out changed nothing but the\n// zero guard). Everything below is in ENCODED units (J * the tensormap's strength):\n//   Jxx = R; Jxy = (G-0.5)*2; Jyy = B\n//   theta = 0.5*atan2(2*Jxy, Jxx-Jyy)  (GRADIENT axis; along = theta + pi/2)\n// The read is AT norm (texel centred, always in-bounds).\n\nParam angle_offset(0.0);\nParam structure_floor(0.1);\n\n// zero-tensor guard on the ENCODED trace (was 1e-6 in J units = 1e-4 at strength 100)\neps_trace = 0.0001;\n\n// (component access INLINE on sample(): on a stored variable it silently fails)\njxx = sample(in1, norm).r;\njxy = (sample(in1, norm).g - 0.5) * 2.0;\njyy = sample(in1, norm).b;\ntrace = jxx + jyy;\ndiff = jxx - jyy;\nroot = sqrt(diff*diff + 4.0*jxy*jxy);\ntheta = 0.5 * atan2(2.0*jxy, diff);\n\niso = 1.0 - step(eps_trace, trace);   // 1 = zero/undefined tensor\ncoh = clamp(root / max(trace, eps_trace), 0.0, 1.0);\n\neff = theta + halfpi + angle_offset * halfpi;\nca = cos(eff) * (1.0 - iso);\nsa = sin(eff) * (1.0 - iso);\n\n// presence: enc_trace = R + B = trace * the producing tensormap's strength.\n// thr = floor^2 (finer at the low end); ramp 0.5*thr -> 1.5*thr (+ a hair, so\n// floor 0 is a step at the iso guard).\nenc_trace = sample(in1, norm).r + sample(in1, norm).b;\nthr = structure_floor * structure_floor;\npres = smoothstep(0.5 * thr, 1.5 * thr + 0.000001, enc_trace) * (1.0 - iso);\n\nout1 = vec(ca, sa, coh * (1.0 - iso), pres);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						558.0,
						380.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_e1 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_hatch_stage_e1"
				}
			},
			{
				"box": {
					"id": "obj-72",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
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
									"code": "// Stage E2 (f_tf_hatch v2): the streamline march. in1 = E1's aux (ca, sa, coh,\n// pres), render-sized (Width / Height Params = its size). Mirrors\n// tests/modules/tf_hatch/tf_hatch_mirror.py stage_e2 (sparse mode).\n//\n// Per pixel: march N = 16 steps each way along the local axis, accumulating\n// sparse impulse noise. All geometry is in PIXEL units (steps are uniform in\n// pixels, so a non-square frame still gets round streaks).\n//   - sign continuity: the axis has no sign; each step flips it to agree with\n//     the previous direction (dot product), so there is no branch cut.\n//   - coherence enters ONLY as persistence (spec OQ1): d = normalize(w*a +\n//     (1-w)*r), w = coh^0.5, r = a per-pixel/per-step hashed unit vector.\n//     Coherent regions march ballistically (streaks), incoherent ones random-\n//     walk (grain). Never shape, never brightness.\n//   - noise lives in WORLD coordinates: round BLOB impulses from rotated value\n//     noise (blob_noise below; lattice scale from `grain`), thresholded so their\n//     coverage equals the lit probability set by `density`.\n//   - brightness = blob coverage crossed (acc * step / cell_px), so one\n//     impulse's stroke has brightness ~1 whatever reach and grain are (a low-\n//     density blob peaks below 1: same expected coverage, dimmer peak).\n//   - a path that leaves the frame stops contributing (`alive` latch).\n//   - the step must not exceed the cell size (step <= cell_px) or cells can be\n//     skipped; at N = 16 this bounds reach against grain.\n//\n// Coordinates: `norm` = (i + 0.5)/size (texel centres; tests/lib/gpu_sim.py,\n// jxf.py), so the pixel's own texel centre is norm*size = i + 0.5. (`cell`\n// would be norm*(size-1): not used.) Reads: `nearest` at (pos/size). size = the\n// Width / Height Params (never `dim`: see below).\n//\n// Params (names avoid GenExpr operators: `length` is one, hence `reach`):\n//   reach    0..1  half-length of the march = reach * 0.25 * frame height\n//   grain    0..1  noise cell size, log: cells per frame height =\n//                  2^((1-grain)*6+3)\n//   density  0..1  impulse coverage = 0.0025 * 2^(5*density), via the\n//                  closed-form blob threshold\n//   coh_floor   0..1  stroke termination (below): 0 = off\n//   src_stroke  internal: 1 when the optional stroke-texture inlet (in2) is connected\n// out1 = (raw blob-coverage-crossed, pres, 0, 1)   (texture connected: raw = the mean impulse along the path)\n//\n// COHERENCE FLOOR (2026-10-29; mirror: coh_floor; Matt's choice, \"Terminate\", from the Clouds / Dark / Terminate\n// sheet; this supersedes spec OQ1's \"coherence only as persistence\" for coh_floor > 0). Each step's contribution is\n// scaled by smoothstep(coh_floor - 0.2, coh_floor, coherence at the step's start): strokes end where direction is\n// lost, and the pixel's own presence (what E3 multiplies by) is scaled by the same ramp on its OWN coherence, so an\n// undirected region goes BLACK (Matt, 2026-10-29: keeping the pixel's own mark read as bright dots, not black). At 0\n// both factors are exactly 1, so the default is today's look bit for bit. One smoothstep and one multiply per step.\n//\n// STROKE TEXTURE (2026-10-29; mirror: texture_coord / texture_impulse): with in2 connected the impulse is\n// the texture's Rec.709 luma, soft-thresholded, instead of a blob; the marks are then the texture streaked\n// along the contours. Grain = ZOOM: the texture is tiled 2^((1-grain)*6) times across the frame (grain 1 =\n// once, 64 tiles at grain 0; same six octaves as the blob cell). Density = the soft threshold on the luma:\n// smoothstep(thr - 0.1, thr + 0.1, luma), thr = 1.1 - 1.2 * density. Sampled by `nearest` at the\n// frame-normalized march position. Brightness = acc / wsum, the plain LIC mean (not blob coverage crossed).\n// COST (bench, 1080p, E2 alone; the module adds ~1.5 ms for E1 + E3): blobs 3.0 ms. Texture mode is memory-bound, not\n// arithmetic-bound (a 4x4 texture costs 2.7): the texture's size times the tiling stride. A float32 1080p texture\n// costs 13 ms at Grain 0.5 and 12.5 at Grain 0 but 5.0 at Grain 1 (read once, sequential); 256x256 4.8, 512x512 5.1,\n// 1024x1024 6.9 at Grain 0.5. Fetch count and the if/else cost nothing (probes 1 and 2). Since 2026-10-30 in2 is\n// NOT the raw inlet texture: the pre-stage (codebox_stage_pre_h / _pre_v) box-filters it to render size / 4 on each\n// axis first, so E2 reads a 480x270 texture at 1080p: 5.0 ms (bench), module about 7.4 ms in texture mode.\n\n// Arithmetic hash: \"Hash without Sine\", Copyright (c) 2014 David Hoskins, MIT; see package/licenses/hash-without-sine-MIT.txt\n// Hashes WITHOUT sin (Hoskins' \"hash without sine\"): sin(ix*127.1+iy*311.7)*43758\n// loses all precision on the GPU once the argument reaches ~1e4-1e5 (1080p\n// lattices), which can make the lit-cell pattern clump and flip with tiny\n// `grain` changes. Every intermediate here stays below ~1e3.\nhash12(ha, hb) {\n    hx = fract(ha * 0.1031);\n    hy = fract(hb * 0.1031);\n    hz = hx;\n    hd = hx * (hy + 33.33) + hy * (hz + 33.33) + hz * (hx + 33.33);\n    hx = hx + hd;\n    hy = hy + hd;\n    hz = hz + hd;\n    return fract((hx + hy) * hz);\n}\n\nhash13(ha, hb, hc) {\n    hx = fract(ha * 0.1031);\n    hy = fract(hb * 0.1031);\n    hz = fract(hc * 0.1031);\n    hd = hx * (hz + 31.32) + hy * (hy + 31.32) + hz * (hx + 31.32);\n    hx = hx + hd;\n    hy = hy + hd;\n    hz = hz + hd;\n    return fract((hx + hy) * hz);\n}\n\n// Band-limited blob impulse (2026-10-29; mirror: blob_noise / value_noise). Quintic value\n// noise on a lattice ROTATED 22.5 deg (cos 0.9238795, sin 0.3826834: the pixel's axis and\n// diagonal directions see the same noise), thresholded with a soft ramp. Replaces the lit\n// lattice cells, whose squares painted axis-aligned rectangles. bext = (W + H)/cell keeps\n// the lattice index positive after the rotation. Four hash12 taps per sample.\nblob_noise(cx, cy, cell_sz, bthr, bwid, bext) {\n    bu = (0.9238795 * cx - 0.3826834 * cy) / cell_sz + bext;\n    bv = (0.3826834 * cx + 0.9238795 * cy) / cell_sz + bext;\n    bi = floor(bu);\n    bj = floor(bv);\n    bfu = bu - bi;\n    bfv = bv - bj;\n    bfu = bfu * bfu * bfu * (bfu * (bfu * 6.0 - 15.0) + 10.0);\n    bfv = bfv * bfv * bfv * (bfv * (bfv * 6.0 - 15.0) + 10.0);\n    bh00 = hash12(bi, bj);\n    bh10 = hash12(bi + 1.0, bj);\n    bh01 = hash12(bi, bj + 1.0);\n    bh11 = hash12(bi + 1.0, bj + 1.0);\n    bn = (bh00 * (1.0 - bfu) + bh10 * bfu) * (1.0 - bfv) + (bh01 * (1.0 - bfu) + bh11 * bfu) * bfv;\n    return smoothstep(bthr - bwid, bthr + bwid, bn);\n}\n\nParam reach(0.5);\nParam grain(0.5);\nParam density(0.7);\nParam src_stroke(0.0);    // 1 when the stroke-texture inlet is connected (vs_inState)\nParam coh_floor(0.0);     // 0..1: a stroke ends where the coherence along its path drops (0 = off)\n// Render size. NOT `dim`: live jit.gl.pix cannot read its own size (`dim` reads ~1 x 1 in a\n// Vsynth chain, found 2026-10-29: with dim ~ 1 the position clamp [0.5, dim - 0.5] pins every\n// march step to the frame centre, so nothing follows the tensor). Vsynth drives these two Params\n// (definition `render_dim`: `r dim` -> `prepend param width/height`); nobody sets them by hand.\nParam lines_on(0.0);\nParam width(1920.0);\nParam height(1080.0);\n\n// In Lines style (lines_on 1) nothing reads this stage, so it returns at once.\no_raw = 0.0;\no_pres = 0.0;\nif (lines_on < 0.5) {\n    wpx = width;\n    hpx = height;\n    x0 = norm.x * wpx;\n    y0 = norm.y * hpx;\n\n    half_len = reach * 0.25 * hpx;\n    h_step = half_len / 16.0;\n    cell_px = hpx / pow(2.0, (1.0 - grain) * 6.0 + 3.0);\n    // blob threshold: a closed-form cubic in density, fit so the soft-ramped coverage equals the\n    // lit probability 0.0025 * 2^(5 density) (mirror BLOB_THR; blob_fit.py; worst error 3.2%)\n    blob_thr = 0.999341 + density * (-0.092880 + density * (0.011592 + density * -0.084665));\n    blob_wid = 0.079065;                  // 0.35 * 0.2259 (BLOB_SOFT * BLOB_STD)\n    blob_ext = (wpx + hpx) / cell_px;\n    persist_pow = 0.5;\n    tex_on = step(0.5, src_stroke);\n    tiles = pow(2.0, (1.0 - grain) * 6.0);\n    tex_thr = 1.1 - 1.2 * density;\n\n    ca0 = nearest(in1, norm).x;\n    sa0 = nearest(in1, norm).y;\n    pres0 = nearest(in1, norm).w;\n    coh0 = nearest(in1, norm).z;     // this pixel's own coherence (the Coh Floor black-out)\n    // unset axis (0, 0) -> a fixed fallback axis (E3 multiplies by presence 0 there)\n    m0 = sqrt(ca0 * ca0 + sa0 * sa0);\n    ok0 = step(0.000001, m0);\n    ca0 = mix(1.0, ca0 / max(m0, 0.000001), ok0);\n    sa0 = mix(0.0, sa0 / max(m0, 0.000001), ok0);\n\n    imp = 0.0;\n    if (tex_on > 0.5) {\n        tu = fract(tiles * x0 / wpx);\n        tv = fract(tiles * y0 / hpx);\n        tl = 0.2126 * nearest(in2, vec(tu, tv)).x + 0.7152 * nearest(in2, vec(tu, tv)).y + 0.0722 * nearest(in2, vec(tu, tv)).z;\n        imp = smoothstep(tex_thr - 0.1, tex_thr + 0.1, tl);\n    } else {\n        imp = blob_noise(x0, y0, cell_px, blob_thr, blob_wid, blob_ext);\n    }\n    acc = imp;\n    wsum = 1.0;\n    px = x0;\n    py = y0;\n    dx = 0.0;\n    dy = 0.0;\n    alive = 1.0;\n    sgn = 1.0;\n    for (side = 0; side < 2; side += 1) {\n        px = x0;\n        py = y0;\n        alive = 1.0;\n        sgn = 1.0 - 2.0 * side;\n        dx = sgn * ca0;\n        dy = sgn * sa0;\n        for (k = 1; k <= 16; k += 1) {\n            ux = px / wpx;      // px is clamped to [0.5, W-0.5]: strictly inside (0, 1)\n            uy = py / hpx;\n            ax = nearest(in1, vec(ux, uy)).x;\n            ay = nearest(in1, vec(ux, uy)).y;\n            coh = nearest(in1, vec(ux, uy)).z;\n            am = sqrt(ax * ax + ay * ay);\n            oka = step(0.000001, am);\n            ax = mix(1.0, ax / max(am, 0.000001), oka);\n            ay = mix(0.0, ay / max(am, 0.000001), oka);\n            dp = ax * dx + ay * dy;\n            flipv = 2.0 * step(0.0, dp) - 1.0;\n            ax = ax * flipv;\n            ay = ay * flipv;\n            wgt = pow(clamp(coh, 0.0, 1.0), persist_pow);\n            ang = twopi * hash13(floor(x0), floor(y0), k + 32.0 * side);\n            mx = wgt * ax + (1.0 - wgt) * cos(ang);\n            my = wgt * ay + (1.0 - wgt) * sin(ang);\n            mm = sqrt(mx * mx + my * my);\n            okm = step(0.000001, mm);\n            ax = mix(ax, mx / max(mm, 0.000001), okm);\n            ay = mix(ay, my / max(mm, 0.000001), okm);\n            nx = px + h_step * ax;\n            ny = py + h_step * ay;\n            alive = alive * step(0.0, nx) * step(nx, wpx) * step(0.0, ny) * step(ny, hpx);\n            alive = alive * smoothstep(coh_floor - 0.2, coh_floor, coh);   // 1 exactly at coh_floor 0\n            px = clamp(nx, 0.5, wpx - 0.5);\n            py = clamp(ny, 0.5, hpx - 0.5);\n            dx = ax;\n            dy = ay;\n            if (tex_on > 0.5) {\n                tu = fract(tiles * px / wpx);\n                tv = fract(tiles * py / hpx);\n                tl = 0.2126 * nearest(in2, vec(tu, tv)).x + 0.7152 * nearest(in2, vec(tu, tv)).y + 0.0722 * nearest(in2, vec(tu, tv)).z;\n                imp = smoothstep(tex_thr - 0.1, tex_thr + 0.1, tl);\n            } else {\n                imp = blob_noise(px, py, cell_px, blob_thr, blob_wid, blob_ext);\n            }\n            acc = acc + alive * imp;\n            wsum = wsum + alive;\n        }\n    }\n    raw = mix(acc * h_step / cell_px, acc / wsum, tex_on);\n    o_raw = raw;\n    o_pres = pres0 * smoothstep(coh_floor - 0.2, coh_floor, coh0);   // 1 exactly at coh_floor 0\n}\nout1 = vec(o_raw, o_pres, 0.0, 1.0);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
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
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						282.0,
						480.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_e2 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_hatch_stage_e2"
				}
			},
			{
				"box": {
					"id": "obj-73",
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
									"code": "// Stage E3: style and encode. lines_on 0 (Strokes): E2's strokes. lines_on 1 (Lines): the loop state.\n// Mirrors: tf_hatch_mirror.py stage_e3 and tf_hatch_lines_mirror.py `draw`.\n// Inlets, left to right: E2's (raw, presence); the Lines state; the Lines axis stage (presence in alpha);\n// the picture for Tone.\nParam contrast(0.5);\nParam line_hard(0.0);\nParam bypass_gate(0.0);\nParam lines_on(0.0);    // 0 Strokes, 1 Lines\nParam tone(0.0);\nParam src_stroke(0.0);  // 1 when the second module inlet is connected\n\nraw = nearest(in1, norm).x;\npres = nearest(in1, norm).y;\nv = clamp(raw * (0.6 + contrast * 1.4), 0.0, 1.0);\nif (lines_on > 0.5) {\n    state = sample(in2, norm, boundmode=\"clamp\").x;\n    pres = nearest(in3, norm).w;\n    v = clamp((state - 0.5) * (0.6 + contrast * 1.4) + 0.5, 0.0, 1.0);\n    lum = 0.2126 * sample(in4, norm).x + 0.7152 * sample(in4, norm).y + 0.0722 * sample(in4, norm).z;\n    thr = mix(0.5, clamp(1.0 - lum, 0.08, 0.92), tone * step(0.5, src_stroke));\n    v = clamp(v + 0.5 - thr, 0.0, 1.0);\n}\n\nw = 0.5 + (0.03 - 0.5) * line_hard;\nhard = smoothstep(0.5 - w, 0.5 + w, v);\nstyled = v + (hard - v) * line_hard;\n\no0 = mix(styled * pres, 0.0, bypass_gate);\no1 = mix(v * pres, 0.0, bypass_gate);\nout1 = vec(o0, o0, o0, 1.0);\nout2 = vec(o1, o1, o1, 1.0);\n",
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
						282.0,
						630.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_hatch_stage_e3 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_hatch_stage_e3"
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
						1423.5,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "hatch_autopattr"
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
						1203.5,
						260.0,
						190.0,
						148.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						148.0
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
						1423.5,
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
					"text": "Hatch"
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
						1423.5,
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
						0.85,
						0.55,
						0.2,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Takes tensor",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1435.5,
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
						1423.5,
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
					"id": "obj-11",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1203.5,
						20.0,
						60.0,
						22.0
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "obj-12",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1203.5,
						50.0,
						180.0,
						22.0
					],
					"text": "getattr presentation_rect"
				}
			},
			{
				"box": {
					"id": "obj-13",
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
						1203.5,
						110.0,
						80.0,
						22.0
					],
					"text": "thispatcher"
				}
			},
			{
				"box": {
					"id": "obj-14",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1203.5,
						140.0,
						60.0,
						22.0
					],
					"text": "zl slice 2"
				}
			},
			{
				"box": {
					"id": "obj-15",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1203.5,
						170.0,
						80.0,
						22.0
					],
					"text": "prepend tam"
				}
			},
			{
				"box": {
					"id": "obj-16",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1203.5,
						200.0,
						100.0,
						22.0
					],
					"saved_object_attributes": {
						"filename": "moduleSize.js",
						"parameter_enable": 0
					},
					"text": "js moduleSize.js"
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "Strokes: stroke texture (optional); Lines: the picture Tone follows. In Strokes, the marks streaked along the contours; unconnected = the built-in blobs. It is first box-filtered down to 1/4 of the render size on each axis (a pre-stage, nearly free), so the cost is ~5 ms for E2 at 1080p instead of 12-13; fine per-pixel noise loses contrast in that reduction, smooth textures do not",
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
					"text": "prepend param src_stroke"
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Style. Strokes: hatch strokes. Lines: unbroken, evenly spaced lines that grow along the tensor, with memory, so they move and rejoin.",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e3::lines_on",
					"parameter_enable": 1,
					"patching_rect": [
						30.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						56.0,
						2.0,
						62.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Strokes",
								"Lines"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "lines_on",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "lines_on",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "lines_on"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "lines_on",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						26.0,
						310.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-700",
					"maxclass": "attrui",
					"attr": "lines_on",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						26.0,
						344.0,
						68.0,
						22.0
					],
					"style": ""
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
					"hint": "Stroke length: half-length of the march, 0 to a quarter of the frame height on each side. Strokes only get this long where coherence is high; 0 draws nothing. With very fine Grain at full Length the march can skip noise cells and strokes get gaps. PROVISIONAL.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e2::reach",
					"parameter_enable": 1,
					"patching_rect": [
						118.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						38.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "reach",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "reach",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "reach"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "reach",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						98.0,
						310.0,
						68.0,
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
						107.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-7.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Length",
					"textjustification": 1,
					"varname": "lbl_reach"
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
					"hint": "Feature scale of the noise the strokes are drawn from, log-mapped: low = fine, thin strokes; high = coarse, thick strokes (and fewer of them). PROVISIONAL.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e2::grain",
					"parameter_enable": 1,
					"patching_rect": [
						190.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						38.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "grain",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "grain",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "grain"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "grain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						170.0,
						310.0,
						68.0,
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
						179.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						29.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Grain",
					"textjustification": 1,
					"varname": "lbl_grain"
				}
			},
			{
				"box": {
					"id": "obj-29",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "How many strokes: how much of the frame the noise blobs the strokes are drawn from cover (0.25% at 0 to 8% at 1). PROVISIONAL.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e2::density",
					"parameter_enable": 1,
					"patching_rect": [
						262.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						38.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.7
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "density",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "density",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "density"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "density",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						242.0,
						310.0,
						68.0,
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
						251.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						66.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Density",
					"textjustification": 1,
					"varname": "lbl_density"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Stroke brightness gain (0.6x at 0 to 2x at 1). PROVISIONAL.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e3::contrast",
					"parameter_enable": 1,
					"patching_rect": [
						326.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						126.0,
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
							"parameter_longname": "contrast",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "contrast",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "contrast"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "contrast",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						314.0,
						310.0,
						68.0,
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
						323.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-7.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Contrast",
					"textjustification": 1,
					"varname": "lbl_contrast"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Stroke style: 0 = soft, 1 = hard engraved lines (thresholded with a soft edge). Outlet 1 stays soft.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e3::line_hard",
					"parameter_enable": 1,
					"patching_rect": [
						406.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						38.0,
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
							"parameter_longname": "line_hard",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "line_hard",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "line_hard"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "line_hard",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						386.0,
						310.0,
						68.0,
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
						395.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						103.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Line",
					"textjustification": 1,
					"varname": "lbl_line_hard"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Structure floor: where there is too little structure to mark, draw nothing. Reads the tensormap's trace scale (trace x its Strength; strong structure is ~1), squared for finer control at the low end. 0 = marks wherever any structure exists. Not strength-invariant: calibrate with the tensormap's Strength. PROVISIONAL default.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e1::structure_floor",
					"parameter_enable": 1,
					"patching_rect": [
						470.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						126.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.1
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "structure_floor",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "structure_floor",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "structure_floor"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "structure_floor",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						458.0,
						310.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-701",
					"maxclass": "attrui",
					"attr": "structure_floor",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						458.0,
						344.0,
						68.0,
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
						467.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						29.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Floor",
					"textjustification": 1,
					"varname": "lbl_structure_floor"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Rotates the streaks relative to the structure axis: +-1 = +-90 deg (the axis is an unoriented line, so +-90 spans the distinct layouts). Zero keeps strokes along structure.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e1::angle_offset",
					"parameter_enable": 1,
					"patching_rect": [
						550.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						152.0,
						38.0,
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
							"parameter_longname": "angle_offset",
							"parameter_mmax": 1.0,
							"parameter_mmin": -1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "angle_offset",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "angle_offset"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "angle_offset",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						310.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-702",
					"maxclass": "attrui",
					"attr": "angle_offset",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						344.0,
						68.0,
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
						539.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						140.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Offset",
					"textjustification": 1,
					"varname": "lbl_angle_offset"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Where the tensor loses its direction (low coherence) the output goes black and strokes end, instead of smearing into clouds: below this coherence a path stops contributing and the pixel fades to black (ramped over the 0.2 below it). Floor gates by structure STRENGTH; this gates by DIRECTION. 0 = off (the plain look).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e2::coh_floor",
					"parameter_enable": 1,
					"patching_rect": [
						614.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						126.0,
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
							"parameter_longname": "coh_floor",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "coh_floor",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "coh_floor"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "coh_floor",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						602.0,
						310.0,
						68.0,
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
						611.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						66.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Coh Floor",
					"textjustification": 1,
					"varname": "lbl_coh_floor"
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
					"hint": "Lines: distance from one line to the next, in frame heights.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_along::line_gap",
					"parameter_enable": 1,
					"patching_rect": [
						694.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						38.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.0222
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "line_gap",
							"parameter_mmax": 0.056,
							"parameter_mmin": 0.0074,
							"parameter_modmode": 3,
							"parameter_shortname": "line_gap",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "line_gap"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "line_gap",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						674.0,
						310.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-703",
					"maxclass": "attrui",
					"attr": "line_gap",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						674.0,
						344.0,
						68.0,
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
						683.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-7.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Spacing",
					"textjustification": 1,
					"varname": "lbl_line_gap"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Lines: how hard the pattern is sharpened each frame. Higher = harder-edged lines that settle sooner.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_across::bite",
					"parameter_enable": 1,
					"patching_rect": [
						766.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						38.0,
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
							"parameter_longname": "bite",
							"parameter_mmax": 10.0,
							"parameter_mmin": 4.0,
							"parameter_modmode": 3,
							"parameter_shortname": "bite",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "bite"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "bite",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						746.0,
						310.0,
						68.0,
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
						755.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						29.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Bite",
					"textjustification": 1,
					"varname": "lbl_bite"
				}
			},
			{
				"box": {
					"id": "obj-53",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Lines: blurs the tensor field first, in frame heights. Higher = calmer, broader sweeps.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_blur_h::soften",
					"parameter_enable": 1,
					"patching_rect": [
						838.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						38.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.0222
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "soften",
							"parameter_mmax": 0.075,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "soften",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "soften"
				}
			},
			{
				"box": {
					"id": "obj-54",
					"maxclass": "attrui",
					"attr": "soften",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						818.0,
						310.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-704",
					"maxclass": "attrui",
					"attr": "soften",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						818.0,
						344.0,
						68.0,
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
						827.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						66.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Soften",
					"textjustification": 1,
					"varname": "lbl_soften"
				}
			},
			{
				"box": {
					"id": "obj-56",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Lines: how much line width follows the picture on the second inlet (bright = thicker). No effect when nothing is connected.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e3::tone",
					"parameter_enable": 1,
					"patching_rect": [
						902.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						126.0,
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
							"parameter_longname": "tone",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "tone",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "tone"
				}
			},
			{
				"box": {
					"id": "obj-57",
					"maxclass": "attrui",
					"attr": "tone",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						890.0,
						310.0,
						68.0,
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
						899.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						66.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Tone",
					"textjustification": 1,
					"varname": "lbl_tone"
				}
			},
			{
				"box": {
					"id": "obj-59",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Lines: noise fed into the loop, the same every frame. Higher = grainier, more ragged lines.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_along::inject",
					"parameter_enable": 1,
					"patching_rect": [
						974.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						126.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.02
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "inject",
							"parameter_mmax": 0.3,
							"parameter_mmin": 0.005,
							"parameter_modmode": 3,
							"parameter_shortname": "inject",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "inject"
				}
			},
			{
				"box": {
					"id": "obj-60",
					"maxclass": "attrui",
					"attr": "inject",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						962.0,
						310.0,
						68.0,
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
						971.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						103.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Restless",
					"textjustification": 1,
					"varname": "lbl_inject"
				}
			},
			{
				"box": {
					"id": "obj-62",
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
						1423.5,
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
					"id": "obj-63",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1423.5,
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
						110.0,
						792.0,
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
						250.0,
						792.0,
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
						250.0,
						822.0,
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
					"id": "obj-rd-1",
					"maxclass": "newobj",
					"patching_rect": [
						160.0,
						792.0,
						60.0,
						22.0
					],
					"text": "route dim",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-2",
					"maxclass": "newobj",
					"patching_rect": [
						160.0,
						822.0,
						60.0,
						22.0
					],
					"text": "unpack i i",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"int",
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-3",
					"maxclass": "newobj",
					"patching_rect": [
						110.0,
						852.0,
						120.0,
						22.0
					],
					"text": "prepend param width",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-4",
					"maxclass": "newobj",
					"patching_rect": [
						240.0,
						852.0,
						120.0,
						22.0
					],
					"text": "prepend param height",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-10",
					"maxclass": "newobj",
					"patching_rect": [
						460.0,
						852.0,
						120.0,
						22.0
					],
					"text": "expr max(1\\, $i1/4)",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-11",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						852.0,
						120.0,
						22.0
					],
					"text": "expr max(1\\, $i1/4)",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-12",
					"maxclass": "newobj",
					"patching_rect": [
						460.0,
						882.0,
						120.0,
						22.0
					],
					"text": "prepend param ow",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-13",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						882.0,
						120.0,
						22.0
					],
					"text": "prepend param oh",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-14",
					"maxclass": "newobj",
					"patching_rect": [
						460.0,
						912.0,
						60.0,
						22.0
					],
					"text": "pack 0 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-15",
					"maxclass": "newobj",
					"patching_rect": [
						460.0,
						942.0,
						80.0,
						22.0
					],
					"text": "prepend dim",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-16",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						912.0,
						60.0,
						22.0
					],
					"text": "pack 0 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-17",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						942.0,
						80.0,
						22.0
					],
					"text": "prepend dim",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-face",
					"maxclass": "panel",
					"patching_rect": [
						530.0,
						792.0,
						24.0,
						24.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"background": 1,
					"ignoreclick": 1,
					"border": 2,
					"bordercolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"rounded": 14,
					"presentation": 1,
					"presentation_rect": [
						155.0,
						122.0,
						22.0,
						22.0
					],
					"varname": "regrow_face"
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-button",
					"maxclass": "ubutton",
					"patching_rect": [
						530.0,
						792.0,
						24.0,
						24.0
					],
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"bang",
						"bang",
						"",
						"int"
					],
					"hltcolor": [
						1.0,
						1.0,
						1.0,
						0.45
					],
					"presentation": 1,
					"presentation_rect": [
						155.0,
						122.0,
						22.0,
						22.0
					],
					"varname": "regrow_button",
					"hint": "Lines: hold to fill the frame with noise; let go and the lines grow again."
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-outline",
					"maxclass": "panel",
					"patching_rect": [
						530.0,
						792.0,
						24.0,
						24.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"background": 0,
					"ignoreclick": 1,
					"border": 1,
					"bordercolor": [
						0.75,
						0.75,
						0.75,
						1.0
					],
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"rounded": 14,
					"presentation": 1,
					"presentation_rect": [
						155.0,
						122.0,
						22.0,
						22.0
					],
					"varname": "regrow_outline"
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-label",
					"maxclass": "comment",
					"patching_rect": [
						530.0,
						818.0,
						50.0,
						18.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"presentation": 1,
					"presentation_rect": [
						141.0,
						95.0,
						50.0,
						18.0
					],
					"text": "Regrow",
					"textjustification": 1,
					"varname": "lbl_regrow"
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-sel",
					"maxclass": "newobj",
					"patching_rect": [
						530.0,
						1022.0,
						90.0,
						22.0
					],
					"text": "sel bang 1 0",
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"bang",
						"bang",
						"bang",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-tap",
					"maxclass": "newobj",
					"patching_rect": [
						530.0,
						1057.0,
						40.0,
						22.0
					],
					"text": "t b b",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-press",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						1092.0,
						40.0,
						22.0
					],
					"text": "t b b",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-release",
					"maxclass": "message",
					"patching_rect": [
						530.0,
						1127.0,
						30.0,
						22.0
					],
					"text": "0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-on",
					"maxclass": "message",
					"patching_rect": [
						590.0,
						1127.0,
						120.0,
						22.0
					],
					"text": "param restart 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-arm",
					"maxclass": "message",
					"patching_rect": [
						730.0,
						1127.0,
						36.0,
						22.0
					],
					"text": "100",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-count",
					"maxclass": "newobj",
					"patching_rect": [
						800.0,
						1022.0,
						30.0,
						22.0
					],
					"text": "i",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-add",
					"maxclass": "newobj",
					"patching_rect": [
						840.0,
						1052.0,
						30.0,
						22.0
					],
					"text": "+ 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-match",
					"maxclass": "newobj",
					"patching_rect": [
						800.0,
						1082.0,
						40.0,
						22.0
					],
					"text": "sel 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-off",
					"maxclass": "message",
					"patching_rect": [
						800.0,
						1112.0,
						120.0,
						22.0
					],
					"text": "param restart 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-draw",
					"maxclass": "newobj",
					"patching_rect": [
						800.0,
						992.0,
						50.0,
						22.0
					],
					"text": "r draw",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-regrow-load",
					"maxclass": "newobj",
					"patching_rect": [
						730.0,
						1097.0,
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
					"id": "obj-st-0",
					"maxclass": "newobj",
					"text": "prepend style",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						972.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-st-3",
					"maxclass": "newobj",
					"text": "prepend size",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						1002.0,
						80.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-st-4",
					"maxclass": "newobj",
					"text": "js f_hatch_style.js",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						330.0,
						1042.0,
						130.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-st-5",
					"maxclass": "newobj",
					"text": "prepend source",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						972.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"reach",
						"dash_reach",
						0.0,
						1.0,
						3.5,
						0.0,
						"grain",
						"grain_count",
						0.0,
						1.0,
						40.5,
						0.0,
						"density",
						"line_count",
						0.0,
						1.0,
						77.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						1172.0,
						111.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						81.0,
						111.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-1",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"line_gap",
						"line_pitch",
						0.0074,
						0.056,
						3.5,
						0.0,
						"bite",
						"soft_edge",
						4.0,
						10.0,
						40.5,
						0.0,
						"soften",
						"spread",
						0.0,
						0.075,
						77.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						30.0,
						1192.0,
						111.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						81.0,
						111.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-2",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"line_hard",
						"hard_lines",
						0.0,
						1.0,
						2.5,
						0.0,
						"angle_offset",
						"hatch_turn",
						-1.0,
						1.0,
						39.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_2",
					"patching_rect": [
						30.0,
						1212.0,
						78.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						112.0,
						81.0,
						78.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-3",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"coh_floor",
						"threshold",
						0.0,
						1.0,
						5.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_3",
					"patching_rect": [
						30.0,
						1232.0,
						37.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						76.0,
						113.0,
						37.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-4",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"inject",
						"grain_count",
						0.005,
						0.3,
						5.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_4",
					"patching_rect": [
						30.0,
						1252.0,
						37.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						113.0,
						113.0,
						37.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-5",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"contrast",
						"contrast",
						0.0,
						1.0,
						7.0,
						0.0,
						"structure_floor",
						"threshold",
						0.0,
						1.0,
						44.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_5",
					"patching_rect": [
						30.0,
						1272.0,
						74.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						113.0,
						74.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-6",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"tone",
						"swell",
						0.0,
						1.0,
						5.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_6",
					"patching_rect": [
						30.0,
						1292.0,
						37.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						76.0,
						113.0,
						37.0,
						12.0
					]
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
						"obj-73",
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
						"obj-73",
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
						"obj-70",
						0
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
						"obj-102",
						0
					],
					"destination": [
						"obj-72",
						0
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
						"obj-73",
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
						"obj-73",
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
						"obj-72",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-72",
						0
					],
					"destination": [
						"obj-73",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-70",
						0
					],
					"destination": [
						"obj-71",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-71",
						0
					],
					"destination": [
						"obj-72",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-64",
						0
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
						"obj-65",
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
						"obj-67",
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
						"obj-67",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-67",
						0
					],
					"destination": [
						"obj-68",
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
						"obj-68",
						1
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
						"obj-68",
						0
					],
					"destination": [
						"obj-73",
						1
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
						"obj-73",
						2
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-71",
						0
					],
					"destination": [
						"obj-73",
						3
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-11",
						0
					],
					"destination": [
						"obj-12",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-12",
						0
					],
					"destination": [
						"obj-13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-13",
						0
					],
					"destination": [
						"obj-14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-14",
						1
					],
					"destination": [
						"obj-15",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-15",
						0
					],
					"destination": [
						"obj-16",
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
						"obj-20",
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
						"obj-73",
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
						"obj-23",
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
						"obj-72",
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
						"obj-26",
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
						"obj-72",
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
						"obj-29",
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
						"obj-72",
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
						"obj-32",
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
						"obj-73",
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
						"obj-35",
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
						"obj-73",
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
						"obj-38",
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
						"obj-41",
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
						"obj-44",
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
						"obj-72",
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
						"obj-47",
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
						"obj-67",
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
						"obj-50",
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
						"obj-68",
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
						"obj-53",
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
						"obj-64",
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
						"obj-56",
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
						"obj-73",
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
						"obj-59",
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
						"obj-67",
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
						"obj-700",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-700",
						0
					],
					"destination": [
						"obj-72",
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
						"obj-701",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-701",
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
						"obj-41",
						0
					],
					"destination": [
						"obj-702",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-702",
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
						"obj-47",
						0
					],
					"destination": [
						"obj-703",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-703",
						0
					],
					"destination": [
						"obj-68",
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
						"obj-704",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-704",
						0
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
						"obj-72",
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
						"obj-73",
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
						"obj-rd-1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-1",
						0
					],
					"destination": [
						"obj-rd-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-2",
						0
					],
					"destination": [
						"obj-rd-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-2",
						1
					],
					"destination": [
						"obj-rd-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-3",
						0
					],
					"destination": [
						"obj-72",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-4",
						0
					],
					"destination": [
						"obj-72",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-2",
						0
					],
					"destination": [
						"obj-rd-10",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-2",
						1
					],
					"destination": [
						"obj-rd-11",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-2",
						1
					],
					"destination": [
						"obj-rd-14",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-10",
						0
					],
					"destination": [
						"obj-rd-12",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-10",
						0
					],
					"destination": [
						"obj-rd-14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-10",
						0
					],
					"destination": [
						"obj-rd-16",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-11",
						0
					],
					"destination": [
						"obj-rd-13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-11",
						0
					],
					"destination": [
						"obj-rd-16",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-12",
						0
					],
					"destination": [
						"obj-70",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-13",
						0
					],
					"destination": [
						"obj-71",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-14",
						0
					],
					"destination": [
						"obj-rd-15",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-15",
						0
					],
					"destination": [
						"obj-70",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-16",
						0
					],
					"destination": [
						"obj-rd-17",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-17",
						0
					],
					"destination": [
						"obj-71",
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
						"obj-gate-regrow-sel",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-button",
						1
					],
					"destination": [
						"obj-gate-regrow-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-button",
						0
					],
					"destination": [
						"obj-gate-regrow-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-sel",
						0
					],
					"destination": [
						"obj-gate-regrow-tap",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-sel",
						1
					],
					"destination": [
						"obj-gate-regrow-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-sel",
						2
					],
					"destination": [
						"obj-gate-regrow-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-tap",
						1
					],
					"destination": [
						"obj-gate-regrow-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-tap",
						0
					],
					"destination": [
						"obj-gate-regrow-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-press",
						1
					],
					"destination": [
						"obj-gate-regrow-arm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-arm",
						0
					],
					"destination": [
						"obj-gate-regrow-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-press",
						0
					],
					"destination": [
						"obj-gate-regrow-on",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-release",
						0
					],
					"destination": [
						"obj-gate-regrow-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-draw",
						0
					],
					"destination": [
						"obj-gate-regrow-count",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-count",
						0
					],
					"destination": [
						"obj-gate-regrow-add",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-add",
						0
					],
					"destination": [
						"obj-gate-regrow-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-count",
						0
					],
					"destination": [
						"obj-gate-regrow-match",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-match",
						0
					],
					"destination": [
						"obj-gate-regrow-off",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-load",
						0
					],
					"destination": [
						"obj-gate-regrow-arm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-on",
						0
					],
					"destination": [
						"obj-67",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-regrow-off",
						0
					],
					"destination": [
						"obj-67",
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
						"obj-st-0",
						0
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
						"obj-st-5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-5",
						0
					],
					"destination": [
						"obj-st-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-0",
						0
					],
					"destination": [
						"obj-st-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-1",
						0
					],
					"destination": [
						"obj-st-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-3",
						0
					],
					"destination": [
						"obj-st-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-4",
						0
					],
					"destination": [
						"obj-13",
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
						"obj-64",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-4",
						1
					],
					"destination": [
						"obj-64",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-4",
						1
					],
					"destination": [
						"obj-67",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-4",
						1
					],
					"destination": [
						"obj-68",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-4",
						2
					],
					"destination": [
						"obj-64",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-4",
						2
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
						"obj-st-4",
						2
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
						"obj-st-4",
						2
					],
					"destination": [
						"obj-67",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-4",
						2
					],
					"destination": [
						"obj-68",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-st-4",
						2
					],
					"destination": [
						"obj-69",
						0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"lines_on",
				"lines_on",
				0
			],
			"obj-23": [
				"reach",
				"reach",
				0
			],
			"obj-26": [
				"grain",
				"grain",
				0
			],
			"obj-29": [
				"density",
				"density",
				0
			],
			"obj-32": [
				"contrast",
				"contrast",
				0
			],
			"obj-35": [
				"line_hard",
				"line_hard",
				0
			],
			"obj-38": [
				"structure_floor",
				"structure_floor",
				0
			],
			"obj-41": [
				"angle_offset",
				"angle_offset",
				0
			],
			"obj-44": [
				"coh_floor",
				"coh_floor",
				0
			],
			"obj-47": [
				"line_gap",
				"line_gap",
				0
			],
			"obj-50": [
				"bite",
				"bite",
				0
			],
			"obj-53": [
				"soften",
				"soften",
				0
			],
			"obj-56": [
				"tone",
				"tone",
				0
			],
			"obj-59": [
				"inject",
				"inject",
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