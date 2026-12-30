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
						1260.0,
						1572.0,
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
						1330.0,
						1572.0,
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
						1657.0,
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
						1260.0,
						450.0,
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
						1260.0,
						780.0,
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
						1260.0,
						1000.0,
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
						1260.0,
						1220.0,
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
						1260.0,
						1330.0,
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
						1260.0,
						1440.0,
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
						1260.0,
						560.0,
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
						1260.0,
						890.0,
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
						1260.0,
						670.0,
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
									"code": "// Stage E2 (f_tf_hatch): Strokes, drawn as shapes. in1 = E1's aux (ca, sa, coh, pres), render-sized; in2 = the\n// optional stroke texture (the brush), already box-filtered by the pre-stage.\n// Mirrors tests/modules/tf_hatch/tf_hatch_mirror.py stage_e2.\n//\n// One stroke seed sits in each cell of a jittered grid. Each pixel follows the axis both ways and measures its\n// distance to the seeds near its path: t = along the path, u = to the side. A seed closer than the stroke's half\n// width at that t covers the pixel. Strokes combine by max, never a sum, so Density and Length do not brighten them.\n//   - each step looks half a step ahead (long straight steps jump across forks) and only 2 x 2 cells are checked,\n//     so a step plus the stroke width must fit in one cell; the step count follows from that.\n//   - where the direction is unclear (low coherence) strokes shorten to a fifth.\n//   - Coh Floor ends a stroke where the coherence along the path drops below it.\n//   - brush: the texture's x runs along the stroke and y across it, facing the way the axis points at the SEED, so\n//     every pixel of one stroke agrees.\n//\n// out1 = (ink, presence, coverage, 1): ink = coverage x the stroke's own shade, coverage without it. E3 mixes the\n// two by Contrast. All geometry is in pixels. Width / Height Params = the render size (live `dim` reads 1).\n//\n// Params: reach (Length) 0..1 = total stroke length, from the width (dots) to half the frame height; grain (Width) = stroke width,\n// 0.002 x 2^(4.6 grain) frame heights; density 0..1 = share of the frame the strokes cover, 0.05 to 0.8.\n\nseed_hash(ha, hb) {\n    qa = fract(ha * 0.1031);\n    qb = fract(hb * 0.1030);\n    qc = fract(ha * 0.0973);\n    qd = qa * (qb + 33.33) + qb * (qa + 33.33) + qc * (qc + 33.33);\n    qa = qa + qd;\n    qb = qb + qd;\n    qc = qc + qd;\n    return fract((qa + qb) * qc), fract((qa + qc) * qb), fract((qb + qc) * qa);\n}\n\n// One seed against one step (from (px, py), direction (dx, dy), length hs, t0 from the pixel, sgn = the side).\n// Returns (ink, coverage). wpx/hpx in and brush for the texture mode.\nseed_cov(ci, cj, csz, px, py, dx, dy, t0, hs, half_l, sw, sgn, brush, wpx, hpx) {\n    r1, r2, r3 = seed_hash(ci + 900.0, cj + 900.0);\n    sx = (ci + r1) * csz;\n    sy = (cj + r2) * csz;\n    rx = sx - px;\n    ry = sy - py;\n    s = clamp(rx * dx + ry * dy, 0.0, hs);\n    ux = rx - s * dx;\n    uy = ry - s * dy;\n    dist = sqrt(ux * ux + uy * uy);\n    q = (t0 + s) / half_l;\n    hw = 0.5 * sw * clamp(1.0 - q * q, 0.0, 1.0);\n    cov = clamp(hw - dist + 0.5, 0.0, 1.0) * clamp(hw * 2.0, 0.0, 1.0);\n    if (brush > 0.5) {\n        hw = 0.5 * sw;\n        // the brush needs the TRUE offsets: only seeds abreast of this step, never the clamped end (which would\n        // smear the picture's middle column into both ends of the stamp)\n        s = rx * dx + ry * dy;\n        cov = clamp(hw - abs(dy * rx - dx * ry) + 0.5, 0.0, 1.0) * step(t0 + s, half_l)\n              * step(-0.5, s) * step(s, hs + 0.5);\n        if (cov > 0.0) {\n            au = clamp(sx, 0.5, wpx - 0.5) / wpx;\n            av = clamp(sy, 0.5, hpx - 0.5) / hpx;\n            face = 2.0 * step(0.0, nearest(in1, vec(au, av)).x * dx + nearest(in1, vec(au, av)).y * dy) - 1.0;\n            // the seed seen from the pixel is sgn (t0 + s) ahead along the path\n            bu = 0.5 - face * (t0 + s) / (2.0 * half_l);\n            bv = 0.5 + face * (dy * rx - dx * ry) / sw;\n            // nearest: sample() reads the nearest texel at these coordinates anyway\n            bu = clamp(bu, 0.0001, 0.9999);\n            bv = clamp(bv, 0.0001, 0.9999);\n            cov = cov * (0.2126 * nearest(in2, vec(bu, bv)).x\n                         + 0.7152 * nearest(in2, vec(bu, bv)).y\n                         + 0.0722 * nearest(in2, vec(bu, bv)).z);\n        }\n    }\n    return cov * (0.1 + 0.9 * r3), cov;\n}\n\nParam reach(0.5);\nParam grain(0.5);\nParam density(0.7);\nParam src_stroke(0.0);    // 1 when the stroke-texture inlet is connected (vs_inState)\nParam coh_floor(0.0);\nParam lines_on(0.0);\nParam width(1920.0);\nParam height(1080.0);\n\n// In Lines style (lines_on 1) nothing reads this stage, so it returns at once.\nink = 0.0;\ncover = 0.0;\npres = 0.0;\nif (lines_on < 0.5) {\n    wpx = width;\n    hpx = height;\n    x0 = norm.x * wpx;\n    y0 = norm.y * hpx;\n    sw = max(0.002 * pow(2.0, 4.6 * grain) * hpx, 1.0);\n    len_px = max(reach * 0.5 * hpx, sw);     // never shorter than wide: Length 0 draws dots\n    half_l = 0.5 * len_px;\n    share = 0.05 + 0.75 * density;\n    csz = max(sqrt(len_px * sw * 0.67 / share), sw + 2.0);\n    nst = clamp(ceil(half_l / max(csz - sw, 1.0)), 8.0, 48.0);\n    hs = half_l / nst;\n    brush = step(0.5, src_stroke);\n\n    ca0 = nearest(in1, norm).x;\n    sa0 = nearest(in1, norm).y;\n    coh0 = nearest(in1, norm).z;\n    pres0 = nearest(in1, norm).w;\n    m0 = sqrt(ca0 * ca0 + sa0 * sa0);\n    ok0 = step(0.000001, m0);\n    ca0 = mix(1.0, ca0 / max(m0, 0.000001), ok0);\n    sa0 = mix(0.0, sa0 / max(m0, 0.000001), ok0);\n\n    px = x0;\n    py = y0;\n    dx = 0.0;\n    dy = 0.0;\n    alive = 1.0;\n    sgn = 1.0;\n    for (side = 0; side < 2; side += 1) {\n        px = x0;\n        py = y0;\n        alive = 1.0;\n        sgn = 1.0 - 2.0 * side;\n        dx = sgn * ca0;\n        dy = sgn * sa0;\n        for (k = 0; k < nst; k += 1) {\n            au = clamp(px, 0.5, wpx - 0.5) / wpx;\n            av = clamp(py, 0.5, hpx - 0.5) / hpx;\n            ax = nearest(in1, vec(au, av)).x;\n            ay = nearest(in1, vec(au, av)).y;\n            coh = nearest(in1, vec(au, av)).z;\n            fl = 2.0 * step(0.0, ax * dx + ay * dy) - 1.0;\n            ax = ax * fl;\n            ay = ay * fl;\n            au = clamp(px + 0.5 * hs * ax, 0.5, wpx - 0.5) / wpx;\n            av = clamp(py + 0.5 * hs * ay, 0.5, hpx - 0.5) / hpx;\n            bx = nearest(in1, vec(au, av)).x;\n            by = nearest(in1, vec(au, av)).y;\n            fl = 2.0 * step(0.0, bx * ax + by * ay) - 1.0;\n            bm = sqrt(bx * bx + by * by);\n            okb = step(0.000001, bm);\n            dx = mix(ax, bx * fl / max(bm, 0.000001), okb);\n            dy = mix(ay, by * fl / max(bm, 0.000001), okb);\n            alive = alive * smoothstep(coh_floor - 0.2, coh_floor, coh);   // 1 exactly at coh_floor 0\n            hl = max(half_l * (0.2 + 0.8 * sqrt(clamp(coh, 0.0, 1.0))), 0.5 * sw);\n            ci = floor((px + 0.5 * hs * dx) / csz - 0.5);\n            cj = floor((py + 0.5 * hs * dy) / csz - 0.5);\n            t0 = k * hs;\n            i1, c1 = seed_cov(ci, cj, csz, px, py, dx, dy, t0, hs, hl, sw, sgn, brush, wpx, hpx);\n            i2, c2 = seed_cov(ci + 1.0, cj, csz, px, py, dx, dy, t0, hs, hl, sw, sgn, brush, wpx, hpx);\n            i3, c3 = seed_cov(ci, cj + 1.0, csz, px, py, dx, dy, t0, hs, hl, sw, sgn, brush, wpx, hpx);\n            i4, c4 = seed_cov(ci + 1.0, cj + 1.0, csz, px, py, dx, dy, t0, hs, hl, sw, sgn, brush, wpx, hpx);\n            ink = max(ink, alive * max(max(i1, i2), max(i3, i4)));\n            cover = max(cover, alive * max(max(c1, c2), max(c3, c4)));\n            px = px + hs * dx;\n            py = py + hs * dy;\n        }\n    }\n    pres = pres0 * smoothstep(coh_floor - 0.2, coh_floor, coh0);\n}\nout1 = vec(ink, pres, cover, 1.0);\n",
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
						1260.0,
						1110.0,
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
									"code": "// Stage E3: style and encode. lines_on 0 (Strokes): E2's strokes. lines_on 1 (Lines): the loop state.\n// Mirrors: tf_hatch_mirror.py stage_e3 and tf_hatch_lines_mirror.py `draw`.\n// Inlets, left to right: E2's (raw, presence); the Lines state; the Lines axis stage (presence in alpha);\n// the picture for Tone.\nParam contrast(0.5);\nParam line_hard(0.0);\nParam bypass_gate(0.0);\nParam lines_on(0.0);    // 0 Strokes, 1 Lines\nParam tone(0.0);\nParam src_stroke(0.0);  // 1 when the second module inlet is connected\n\nraw = nearest(in1, norm).x;\npres = nearest(in1, norm).y;\n// Strokes: Contrast 0 = every stroke white, 1 = each its own gray.\nv = clamp(mix(nearest(in1, norm).z, raw, contrast), 0.0, 1.0);\nif (lines_on > 0.5) {\n    state = sample(in2, norm, boundmode=\"clamp\").x;\n    pres = nearest(in3, norm).w;\n    v = clamp((state - 0.5) * (0.6 + contrast * 1.4) + 0.5, 0.0, 1.0);\n    lum = 0.2126 * sample(in4, norm).x + 0.7152 * sample(in4, norm).y + 0.0722 * sample(in4, norm).z;\n    thr = mix(0.5, clamp(1.0 - lum, 0.08, 0.92), tone * step(0.5, src_stroke));\n    v = clamp(v + 0.5 - thr, 0.0, 1.0);\n}\n\nw = 0.5 + (0.03 - 0.5) * line_hard;\nhard = smoothstep(0.5 - w, 0.5 + w, v);\nstyled = v + (hard - v) * line_hard;\n\no0 = mix(styled * pres, 0.0, bypass_gate);\no1 = mix(v * pres, 0.0, bypass_gate);\nout1 = vec(o0, o0, o0, 1.0);\nout2 = vec(o1, o1, o1, 1.0);\n",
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
						1260.0,
						1500.0,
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
						2004.9680814936487,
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
						1784.9680814936487,
						260.0,
						190.0,
						148.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						168.0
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
						2004.9680814936487,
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
						2004.9680814936487,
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
						2016.9680814936487,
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
						2004.9680814936487,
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
						1784.9680814936487,
						110.0,
						80.0,
						22.0
					],
					"text": "thispatcher"
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "Strokes: brush texture (optional), its width along the stroke and its height across it; Lines: the picture Tone follows. Unconnected = plain tapered strokes. It is first box-filtered down to 1/4 of the render size on each axis",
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
						4.0,
						21.0,
						70.0,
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
						340.0,
						1460.0,
						140.0,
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
						790.0,
						1070.0,
						140.0,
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
					"hint": "Stroke length, from dots to half the frame height. Strokes shorten where the direction is unclear.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e2::reach",
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						58.0,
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
						190.0,
						1070.0,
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
						-7.5,
						40.0,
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
					"hint": "Stroke width: fine hairlines to broad marks.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e2::grain",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						58.0,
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
						340.0,
						1070.0,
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
						29.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Width",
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
					"hint": "How much of the frame the strokes cover. It adds strokes without brightening them.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e2::density",
					"parameter_enable": 1,
					"patching_rect": [
						376.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						58.0,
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
						490.0,
						1070.0,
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
						66.5,
						40.0,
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
					"hint": "Strokes: how different the grays of the strokes are (0 = all white). Lines: edge gain.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_hatch_stage_e3::contrast",
					"parameter_enable": 1,
					"patching_rect": [
						478.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						146.0,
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
						490.0,
						1460.0,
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
						-7.5,
						115.0,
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
						596.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						58.0,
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
						640.0,
						1460.0,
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
						103.5,
						40.0,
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
						698.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						146.0,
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
						40.0,
						630.0,
						140.0,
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
						40.0,
						960.0,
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
						29.5,
						115.0,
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
						816.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						152.0,
						58.0,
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
						190.0,
						630.0,
						140.0,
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
						190.0,
						960.0,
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
						140.5,
						40.0,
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
						918.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						146.0,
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
						640.0,
						1070.0,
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
						66.5,
						115.0,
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
						1036.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						58.0,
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
						40.0,
						1180.0,
						140.0,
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
						190.0,
						1290.0,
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
						-7.5,
						40.0,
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
						1146.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						58.0,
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
						40.0,
						1290.0,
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
						29.5,
						40.0,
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
						1256.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						58.0,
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
						40.0,
						410.0,
						140.0,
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
						40.0,
						740.0,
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
						66.5,
						40.0,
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
						1358.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						146.0,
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
						790.0,
						1460.0,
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
						66.5,
						115.0,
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
					"id": "obj-60",
					"maxclass": "attrui",
					"attr": "inject",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1180.0,
						140.0,
						22.0
					],
					"style": "",
					"varname": "inject"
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
						2004.9680814936487,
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
						2004.9680814936487,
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
						1662.0,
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
						1662.0,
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
						1692.0,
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
						1662.0,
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
						1692.0,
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
						1722.0,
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
						1722.0,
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
						1722.0,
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
						1722.0,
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
						1752.0,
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
						1752.0,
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
						1782.0,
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
						1812.0,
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
						1782.0,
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
						1812.0,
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
						1662.0,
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
					"rounded": 24,
					"presentation": 1,
					"presentation_rect": [
						154.0,
						141.0,
						24.0,
						24.0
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
						1662.0,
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
						0.95,
						0.65,
						0.3,
						0.6
					],
					"presentation": 1,
					"presentation_rect": [
						154.0,
						141.0,
						24.0,
						24.0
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
						1662.0,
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
					"rounded": 24,
					"presentation": 1,
					"presentation_rect": [
						154.0,
						141.0,
						24.0,
						24.0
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
						1688.0,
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
						115.0,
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
						1892.0,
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
						1927.0,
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
						1962.0,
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
						1997.0,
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
						1997.0,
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
						1997.0,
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
						1892.0,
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
						1922.0,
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
						1952.0,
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
						1982.0,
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
						1862.0,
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
						1967.0,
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
						1842.0,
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
						1872.0,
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
						1912.0,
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
						1842.0,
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
						2042.0,
						111.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						101.0,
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
						2062.0,
						111.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						101.0,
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
						2082.0,
						78.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						112.0,
						101.0,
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
						2102.0,
						37.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						76.0,
						133.0,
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
					"varname": "glyphs_4",
					"patching_rect": [
						30.0,
						2122.0,
						74.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						133.0,
						74.0,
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
					"varname": "glyphs_5",
					"patching_rect": [
						30.0,
						2142.0,
						37.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						76.0,
						133.0,
						37.0,
						12.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_stroke",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						154.0,
						96.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2004.9680814936487,
						194.0,
						102.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_lines_on",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reach",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_grain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_density",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						376.5,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_contrast",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						478.0,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_line_hard",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						596.5,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_structure_floor",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
						310.0,
						126.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_angle_offset",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						816.5,
						310.0,
						108.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_coh_floor",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_line_gap",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1036.5,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bite",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1146.5,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_soften",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1256.5,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_tone",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1358.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_inject",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1577.5,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_width",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						110.0,
						1756.0,
						66.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_height",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						240.0,
						1756.0,
						72.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_ow",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						460.0,
						1786.0,
						50.0,
						22.0
					],
					"id": "rt-s19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_oh",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590.0,
						1786.0,
						50.0,
						22.0
					],
					"id": "rt-s20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_restart",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590.0,
						2031.0,
						78.0,
						22.0
					],
					"id": "rt-s21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_restart_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						800.0,
						2016.0,
						90.0,
						22.0
					],
					"id": "rt-s22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_soften",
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
					"text": "r #0_ow",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						492.0,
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
					"text": "r #0_structure_floor",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						602.0,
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
					"text": "r #0_angle_offset",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						602.0,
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
					"text": "r #0_soften",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						712.0,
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
					"text": "r #0_oh",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						822.0,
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
					"text": "r #0_structure_floor",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						932.0,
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
					"text": "r #0_angle_offset",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						932.0,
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
					"text": "r #0_src_stroke",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1042.0,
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
					"text": "r #0_reach",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1042.0,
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
					"text": "r #0_grain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1042.0,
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
					"text": "r #0_density",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1042.0,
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
					"text": "r #0_coh_floor",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1042.0,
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
					"text": "r #0_lines_on",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1042.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1042.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						1042.0,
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
					"text": "r #0_line_gap",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1152.0,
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
					"text": "r #0_inject",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1152.0,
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
					"text": "r #0_restart",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1152.0,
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
					"text": "r #0_restart_2",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1152.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bite",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1262.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_line_gap",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1262.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_stroke",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1432.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1432.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r24"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_lines_on",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1432.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r25"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_contrast",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1432.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r26"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_line_hard",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1432.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r27"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_tone",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1432.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r28"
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
						664.0,
						1269.5,
						664.0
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
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						554.0,
						1269.5,
						554.0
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
						"obj-5",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						1269.5,
						698.0,
						1524.0,
						698.0,
						1524.0,
						1104.0,
						1269.5,
						1104.0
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
					],
					"midpoints": [
						1269.5,
						1141.0,
						1536.0,
						1141.0,
						1536.0,
						1491.0,
						1269.5,
						1491.0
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
					],
					"midpoints": [
						1269.5,
						594.0,
						1548.0,
						594.0,
						1548.0,
						878.0,
						1269.5,
						878.0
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
					],
					"midpoints": [
						1269.5,
						918.0,
						1560.0,
						918.0,
						1560.0,
						1104.0,
						1466.5,
						1104.0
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
					],
					"midpoints": [
						1269.5,
						481.0,
						1572.0,
						481.0,
						1572.0,
						771.0,
						1269.5,
						771.0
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
					],
					"midpoints": [
						1269.5,
						814.0,
						1584.0,
						814.0,
						1584.0,
						988.0,
						1269.5,
						988.0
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
					],
					"midpoints": [
						1269.5,
						1028.0,
						1596.0,
						1028.0,
						1596.0,
						1214.0,
						1269.5,
						1214.0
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
					],
					"midpoints": [
						1269.5,
						1471.0,
						1608.0,
						1471.0,
						1608.0,
						1211.0,
						1490.5,
						1211.0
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
					],
					"midpoints": [
						1269.5,
						1034.0,
						1620.0,
						1034.0,
						1620.0,
						1318.0,
						1498.5,
						1318.0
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
					],
					"midpoints": [
						1269.5,
						1358.0,
						1632.0,
						1358.0,
						1632.0,
						1494.0,
						1335.1666666666667,
						1494.0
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
					],
					"midpoints": [
						1269.5,
						1031.0,
						1644.0,
						1031.0,
						1644.0,
						1491.0,
						1400.8333333333333,
						1491.0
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
					],
					"midpoints": [
						1269.5,
						924.0,
						1656.0,
						924.0,
						1656.0,
						1488.0,
						1466.5,
						1488.0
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
						119.5,
						1690.0,
						18.0,
						1690.0,
						18.0,
						664.0,
						1269.5,
						664.0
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
					],
					"midpoints": [
						119.5,
						1690.0,
						13.0,
						1690.0,
						13.0,
						1104.0,
						1269.5,
						1104.0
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
					],
					"midpoints": [
						119.5,
						1690.0,
						8.0,
						1690.0,
						8.0,
						1494.0,
						1269.5,
						1494.0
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
					],
					"midpoints": [
						469.5,
						1840.0,
						28.0,
						1840.0,
						28.0,
						554.0,
						1269.5,
						554.0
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
					],
					"midpoints": [
						599.5,
						1840.0,
						23.0,
						1840.0,
						23.0,
						884.0,
						1269.5,
						884.0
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
					],
					"midpoints": [
						39.5,
						98.0,
						18.0,
						98.0,
						18.0,
						444.0,
						1269.5,
						444.0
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
					],
					"midpoints": [
						395.0,
						1940.0,
						13.0,
						1940.0,
						13.0,
						444.0,
						1269.5,
						444.0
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
					],
					"midpoints": [
						395.0,
						1940.0,
						8.0,
						1940.0,
						8.0,
						1214.0,
						1269.5,
						1214.0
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
					],
					"midpoints": [
						395.0,
						1940.0,
						28.0,
						1940.0,
						28.0,
						1324.0,
						1269.5,
						1324.0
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
					],
					"midpoints": [
						450.5,
						1940.0,
						23.0,
						1940.0,
						23.0,
						444.0,
						1269.5,
						444.0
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
					],
					"midpoints": [
						450.5,
						1940.0,
						18.0,
						1940.0,
						18.0,
						774.0,
						1269.5,
						774.0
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
					],
					"midpoints": [
						450.5,
						1940.0,
						13.0,
						1940.0,
						13.0,
						994.0,
						1269.5,
						994.0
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
					],
					"midpoints": [
						450.5,
						1940.0,
						8.0,
						1940.0,
						8.0,
						1214.0,
						1269.5,
						1214.0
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
					],
					"midpoints": [
						450.5,
						1940.0,
						28.0,
						1940.0,
						28.0,
						1324.0,
						1269.5,
						1324.0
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
					],
					"midpoints": [
						450.5,
						1940.0,
						23.0,
						1940.0,
						23.0,
						1434.0,
						1269.5,
						1434.0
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
						"obj-63",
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
						"obj-20",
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
						"obj-23",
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
						"obj-26",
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
						"obj-29",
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
						"obj-32",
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
						"obj-35",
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
						"obj-38",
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
						"obj-41",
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
						"obj-44",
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
						"obj-47",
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
						"obj-50",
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
						"obj-53",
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
						"obj-56",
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
						"obj-4",
						13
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
						"obj-rd-3",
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
						"obj-rd-4",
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
						"obj-rd-12",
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
						"obj-rd-13",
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
						"obj-gate-regrow-on",
						0
					],
					"destination": [
						"rt-s21",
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
						"rt-s22",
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
					],
					"midpoints": [
						49.5,
						443.0,
						1269.5,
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
						"obj-70",
						0
					],
					"midpoints": [
						49.5,
						553.0,
						1269.5,
						553.0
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
						49.5,
						663.0,
						1269.5,
						663.0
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
						199.5,
						663.0,
						1269.5,
						663.0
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
					],
					"midpoints": [
						49.5,
						773.0,
						1269.5,
						773.0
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
						"obj-71",
						0
					],
					"midpoints": [
						49.5,
						883.0,
						1269.5,
						883.0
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
					],
					"midpoints": [
						49.5,
						993.0,
						1269.5,
						993.0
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
					],
					"midpoints": [
						199.5,
						993.0,
						1269.5,
						993.0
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
						"obj-72",
						0
					],
					"midpoints": [
						49.5,
						1103.0,
						1269.5,
						1103.0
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
					],
					"midpoints": [
						199.5,
						1103.0,
						1269.5,
						1103.0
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
					],
					"midpoints": [
						349.5,
						1103.0,
						1269.5,
						1103.0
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
					],
					"midpoints": [
						499.5,
						1103.0,
						1269.5,
						1103.0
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
						"obj-72",
						0
					],
					"midpoints": [
						649.5,
						1103.0,
						1269.5,
						1103.0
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
					],
					"midpoints": [
						799.5,
						1103.0,
						1269.5,
						1103.0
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
						"obj-72",
						0
					],
					"midpoints": [
						949.5,
						1103.0,
						1269.5,
						1103.0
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
						"obj-72",
						0
					],
					"midpoints": [
						1099.5,
						1103.0,
						1269.5,
						1103.0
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
					],
					"midpoints": [
						49.5,
						1213.0,
						1269.5,
						1213.0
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
						"obj-67",
						0
					],
					"midpoints": [
						199.5,
						1213.0,
						1269.5,
						1213.0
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
						"obj-67",
						0
					],
					"midpoints": [
						349.5,
						1213.0,
						1269.5,
						1213.0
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
						"obj-67",
						0
					],
					"midpoints": [
						499.5,
						1213.0,
						1269.5,
						1213.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r21",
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
					],
					"midpoints": [
						49.5,
						1323.0,
						1269.5,
						1323.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r22",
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
					],
					"midpoints": [
						199.5,
						1323.0,
						1269.5,
						1323.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r23",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						49.5,
						1493.0,
						1269.5,
						1493.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r24",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						199.5,
						1493.0,
						1269.5,
						1493.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r25",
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
					],
					"midpoints": [
						349.5,
						1493.0,
						1269.5,
						1493.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r26",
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
					],
					"midpoints": [
						499.5,
						1493.0,
						1269.5,
						1493.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r27",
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
					],
					"midpoints": [
						649.5,
						1493.0,
						1269.5,
						1493.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r28",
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
					],
					"midpoints": [
						799.5,
						1493.0,
						1269.5,
						1493.0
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