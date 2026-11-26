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
					"comment": "texture",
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
					"comment": "processed",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						1852.0,
						30.0,
						30.0
					],
					"hint": "Split: high + mid + low, which equals the input. EQ: the three bands scaled by their gains and added, clamped to 0 to 1. Bypass: the source"
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "high",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						100.0,
						1852.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.6196078431372549,
						0.9529411764705882,
						0.6588235294117647,
						1.0
					],
					"hint": "The finest detail: source minus the first blur. Signed float32, unclamped (negative where the pixel is darker than its surroundings); downstream char modules clip the negative half. Bypass: the source"
				}
			},
			{
				"box": {
					"id": "obj-202",
					"maxclass": "outlet",
					"comment": "mid",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						170.0,
						1852.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.6196078431372549,
						0.9529411764705882,
						0.6588235294117647,
						1.0
					],
					"hint": "Between the two crossovers: first blur minus second blur. Signed float32, unclamped. Bypass: the source"
				}
			},
			{
				"box": {
					"id": "obj-203",
					"maxclass": "outlet",
					"comment": "low",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						240.0,
						1852.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.6196078431372549,
						0.9529411764705882,
						0.6588235294117647,
						1.0
					],
					"hint": "The broad shapes: the second (coarsest) blur itself, the residual. Float32. Bypass: the source"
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
					"numoutlets": 6,
					"outlettype": [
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
						439.0,
						22.0
					],
					"text": "route mode crossover_low crossover_high gain_low gain_mid gain_high"
				}
			},
			{
				"box": {
					"id": "obj-50",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 0.0, 0.0, 4.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a0h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a0h"
				}
			},
			{
				"box": {
					"id": "obj-51",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 0.0, 0.0, 4.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a0v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a0v"
				}
			},
			{
				"box": {
					"id": "obj-52",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 4.0, 0.0, 16.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a1h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a1h"
				}
			},
			{
				"box": {
					"id": "obj-53",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 4.0, 0.0, 16.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						530.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a1v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a1v"
				}
			},
			{
				"box": {
					"id": "obj-54",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 20.0, 0.0, 64.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						580.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a2h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a2h"
				}
			},
			{
				"box": {
					"id": "obj-55",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 20.0, 0.0, 64.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						630.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a2v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a2v"
				}
			},
			{
				"box": {
					"id": "obj-56",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 84.0, 0.0, 256.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						680.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a3h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a3h"
				}
			},
			{
				"box": {
					"id": "obj-57",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 84.0, 0.0, 256.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						730.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a3v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a3v"
				}
			},
			{
				"box": {
					"id": "obj-58",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 340.0, 0.0, 1024.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						780.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a4h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a4h"
				}
			},
			{
				"box": {
					"id": "obj-59",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 340.0, 0.0, 1024.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						830.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a4v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a4v"
				}
			},
			{
				"box": {
					"id": "obj-60",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 1364.0, 0.0, 4096.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						880.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a5h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a5h"
				}
			},
			{
				"box": {
					"id": "obj-61",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 1364.0, 0.0, 4096.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						930.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a5v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a5v"
				}
			},
			{
				"box": {
					"id": "obj-62",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 5460.0, 0.0, 16384.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						980.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a6h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a6h"
				}
			},
			{
				"box": {
					"id": "obj-63",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npv = clamp(var_level - 5460.0, 0.0, 16384.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1030.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a6v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a6v"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 0.0, 0.0, 4.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1080.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b0h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b0h"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 0.0, 0.0, 4.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1130.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b0v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b0v"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 4.0, 0.0, 16.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1180.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b1h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b1h"
				}
			},
			{
				"box": {
					"id": "obj-67",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 4.0, 0.0, 16.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1230.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b1v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b1v"
				}
			},
			{
				"box": {
					"id": "obj-68",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 20.0, 0.0, 64.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1280.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b2h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b2h"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 20.0, 0.0, 64.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1330.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b2v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b2v"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 84.0, 0.0, 256.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1380.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b3h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b3h"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 84.0, 0.0, 256.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1430.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b3v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b3v"
				}
			},
			{
				"box": {
					"id": "obj-72",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 340.0, 0.0, 1024.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1480.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b4h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b4h"
				}
			},
			{
				"box": {
					"id": "obj-73",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 340.0, 0.0, 1024.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1530.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b4v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b4v"
				}
			},
			{
				"box": {
					"id": "obj-74",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 1364.0, 0.0, 4096.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1580.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b5h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b5h"
				}
			},
			{
				"box": {
					"id": "obj-75",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 1364.0, 0.0, 4096.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1630.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b5v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b5v"
				}
			},
			{
				"box": {
					"id": "obj-76",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 5460.0, 0.0, 16384.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1680.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b6h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b6h"
				}
			},
			{
				"box": {
					"id": "obj-77",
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. Stage K computes\n// its own pass variance in closed form: pv = clamp(V - cum, 0, cap), cum = 4 * (4^K - 1) / 3, cap = 4^(K+1). A stage\n// with no variance left copies its input. A pass of sigma <= 2 uses taps 1 px apart, radius ceil(4 sigma); a wider\n// pass uses 15 taps spaced sigma / 2 apart. Capacity of the seven stages per level: sigma up to about 147 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npv = clamp(var_level - 5460.0, 0.0, 16384.0);\npv = switch(bypass_gate >= 0.5, 0.0, pv);\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\nnarrow = switch(ps <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, ps * 0.5);\nnrad = switch(narrow >= 0.5, ceil(4.0 * ps), 7.0);\nif (pv > 0.000001) {\n    for (tap_i = -8; tap_i <= 8; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						1730.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b6v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b6v"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 3,
					"numoutlets": 5,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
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
									"code": "// f_crossover split stage (T031, T050): the three signed bands and the processed outlet.\n// Reads the source, level 1 (blur at sigma_hm) and level 2 (blur at sigma_ml, the low band) on the three inlets.\n// high = source - level 1, mid = level 1 - level 2, low = level 2: signed, unclamped float32 (G6, G8), alpha 1 (FR-009).\n// Processed outlet: Split mode (mode 0) the sum high + mid + low, which telescopes to the source (FR-002);\n// EQ mode (mode 1) gain_high * high + gain_mid * mid + gain_low * low clamped to 0..1 (FR-006, G8).\n// Bypass: the source (all four channels) on every outlet (G14).\nParam mode(0.0);\nParam gain_low(1.0);\nParam gain_mid(1.0);\nParam gain_high(1.0);\nParam bypass_gate(0.0);\n\nhx = sample(in1, norm).x - sample(in2, norm).x;\nhy = sample(in1, norm).y - sample(in2, norm).y;\nhz = sample(in1, norm).z - sample(in2, norm).z;\nmx = sample(in2, norm).x - sample(in3, norm).x;\nmy = sample(in2, norm).y - sample(in3, norm).y;\nmz = sample(in2, norm).z - sample(in3, norm).z;\nlx = sample(in3, norm).x;\nly = sample(in3, norm).y;\nlz = sample(in3, norm).z;\n\nsumx = hx + mx + lx;\nsumy = hy + my + ly;\nsumz = hz + mz + lz;\neqx = clamp(gain_high * hx + gain_mid * mx + gain_low * lx, 0.0, 1.0);\neqy = clamp(gain_high * hy + gain_mid * my + gain_low * ly, 0.0, 1.0);\neqz = clamp(gain_high * hz + gain_mid * mz + gain_low * lz, 0.0, 1.0);\niseq = switch(mode >= 0.5, 1.0, 0.0);\nbyp = switch(bypass_gate >= 0.5, 1.0, 0.0);\n\nsr = sample(in1, norm).x;\nsg = sample(in1, norm).y;\nsb = sample(in1, norm).z;\nsa = sample(in1, norm).w;\n\nout1 = vec(switch(byp >= 0.5, sr, switch(iseq >= 0.5, eqx, sumx)), switch(byp >= 0.5, sg, switch(iseq >= 0.5, eqy, sumy)), switch(byp >= 0.5, sb, switch(iseq >= 0.5, eqz, sumz)), switch(byp >= 0.5, sa, 1.0));\nout2 = vec(switch(byp >= 0.5, sr, hx), switch(byp >= 0.5, sg, hy), switch(byp >= 0.5, sb, hz), switch(byp >= 0.5, sa, 1.0));\nout3 = vec(switch(byp >= 0.5, sr, mx), switch(byp >= 0.5, sg, my), switch(byp >= 0.5, sb, mz), switch(byp >= 0.5, sa, 1.0));\nout4 = vec(switch(byp >= 0.5, sr, lx), switch(byp >= 0.5, sg, ly), switch(byp >= 0.5, sb, lz), switch(byp >= 0.5, sa, 1.0));\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 3,
									"numoutlets": 4,
									"outlettype": [
										"",
										"",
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
							},
							{
								"box": {
									"id": "gen-obj-5",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										142.0,
										490.0,
										35.0,
										22.0
									],
									"text": "out 3"
								}
							},
							{
								"box": {
									"id": "gen-obj-6",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										202.0,
										490.0,
										35.0,
										22.0
									],
									"text": "out 4"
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
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-5",
										0
									],
									"source": [
										"gen-obj-2",
										2
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-6",
										0
									],
									"source": [
										"gen-obj-2",
										3
									]
								}
							}
						]
					},
					"patching_rect": [
						30.0,
						1780.0,
						224.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_split @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_split"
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
						980.0,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "crossover_autopattr"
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
						760.0,
						260.0,
						190.0,
						150.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						150.0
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
						980.0,
						200.0,
						80.0,
						21.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.5,
						0.0,
						92.0,
						21.0
					],
					"text": "Crossover"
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
						980.0,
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
						980.0,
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
						760.0,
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
						760.0,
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
						760.0,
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
						760.0,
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
						760.0,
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
						760.0,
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
					"id": "obj-17",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						30.0,
						120.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Split: the processed outlet is high + mid + low, which equals the input. EQ: the processed outlet is the bands scaled by the three gains (clamped to 0 to 1). The band outlets are the same in both",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_crossover_split::mode",
					"parameter_enable": 1,
					"patching_rect": [
						30.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						52.0,
						45.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Split",
								"EQ"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "mode",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "mode"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "mode",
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
						-7.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Mode",
					"textjustification": 1,
					"varname": "lbl_mode"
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
					"hint": "Crossover between the low and mid bands, in cycles per frame width (a pattern with this many stripes across the frame is split half and half). The same value looks the same at any render size. The two crossovers are ordered if you cross them",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crossover_a0h::crossover_low",
					"parameter_enable": 1,
					"patching_rect": [
						118.5,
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
								8.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "crossover_low",
							"parameter_mmax": 128.0,
							"parameter_mmin": 4.0,
							"parameter_modmode": 3,
							"parameter_exponent": 2.0,
							"parameter_shortname": "crossover_low",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "crossover_low"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "crossover_low",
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
						29.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Low X",
					"textjustification": 1,
					"varname": "lbl_crossover_low"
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
					"hint": "Crossover between the mid and high bands, in cycles per frame width. Higher = finer detail counts as high band. Equal crossovers leave the mid band empty",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crossover_a0h::crossover_high",
					"parameter_enable": 1,
					"patching_rect": [
						190.5,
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
								32.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "crossover_high",
							"parameter_mmax": 128.0,
							"parameter_mmin": 4.0,
							"parameter_modmode": 3,
							"parameter_exponent": 2.0,
							"parameter_shortname": "crossover_high",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "crossover_high"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "crossover_high",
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
						66.5,
						20.0,
						50.0,
						18.0
					],
					"text": "High X",
					"textjustification": 1,
					"varname": "lbl_crossover_high"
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
					"hint": "EQ mode: gain on the low band, a linear multiplier (1 = unchanged, 0 = removed, 2 = doubled)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crossover_split::gain_low",
					"parameter_enable": 1,
					"patching_rect": [
						262.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						100.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "gain_low",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "gain_low",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "gain_low"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "gain_low",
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
						-7.5,
						82.0,
						50.0,
						18.0
					],
					"text": "Low",
					"textjustification": 1,
					"varname": "lbl_gain_low"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "EQ mode: gain on the mid band, a linear multiplier (1 = unchanged, 0 = removed, 2 = doubled)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crossover_split::gain_mid",
					"parameter_enable": 1,
					"patching_rect": [
						334.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						100.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "gain_mid",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "gain_mid",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "gain_mid"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "gain_mid",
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
						29.5,
						82.0,
						50.0,
						18.0
					],
					"text": "Mid",
					"textjustification": 1,
					"varname": "lbl_gain_mid"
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
					"hint": "EQ mode: gain on the high band, a linear multiplier (1 = unchanged, 0 = removed, 2 = doubled). Above 1 sharpens",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crossover_split::gain_high",
					"parameter_enable": 1,
					"patching_rect": [
						406.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						100.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "gain_high",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "gain_high",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "gain_high"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "gain_high",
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
						66.5,
						82.0,
						50.0,
						18.0
					],
					"text": "High",
					"textjustification": 1,
					"varname": "lbl_gain_high"
				}
			},
			{
				"box": {
					"id": "obj-38",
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
						980.0,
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
					"id": "obj-39",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						980.0,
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
						30.0,
						1942.0,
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
						170.0,
						1942.0,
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
						170.0,
						1972.0,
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
						80.0,
						1942.0,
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
						80.0,
						1972.0,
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
						30.0,
						2002.0,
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
						160.0,
						2002.0,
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
						"obj-17",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-17",
						0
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
						"obj-17",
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
						"obj-5",
						2
					],
					"destination": [
						"obj-202",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-5",
						3
					],
					"destination": [
						"obj-203",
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
						"obj-50",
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
						"obj-51",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-56",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-61",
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
						"obj-62",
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
						"obj-63",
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
						"obj-64",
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
						"obj-65",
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
						"obj-66",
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
						"obj-67",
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
						"obj-68",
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
						"obj-69",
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
						"obj-70",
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
						"obj-71",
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
						"obj-72",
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
						"obj-73",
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
						"obj-74",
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
						"obj-75",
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
						"obj-76",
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
						"obj-77",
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
						"obj-52",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-52",
						0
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
						"obj-55",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-55",
						0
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
						"obj-58",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-58",
						0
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
						"obj-61",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-61",
						0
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
						"obj-69",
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
						"obj-73",
						0
					],
					"destination": [
						"obj-74",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-74",
						0
					],
					"destination": [
						"obj-75",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-75",
						0
					],
					"destination": [
						"obj-76",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-76",
						0
					],
					"destination": [
						"obj-77",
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
						"obj-64",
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
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-77",
						0
					],
					"destination": [
						"obj-5",
						2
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
						"obj-5",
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
						"obj-50",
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
						"obj-51",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-56",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-61",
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
						"obj-62",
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
						"obj-63",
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
						"obj-64",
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
						"obj-65",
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
						"obj-66",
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
						"obj-67",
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
						"obj-68",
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
						"obj-69",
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
						"obj-70",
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
						"obj-71",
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
						"obj-24",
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
						"obj-24",
						0
					],
					"destination": [
						"obj-74",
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
						"obj-75",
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
						"obj-76",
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
						"obj-77",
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
						"obj-50",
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
						"obj-51",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-56",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-61",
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
						"obj-62",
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
						"obj-63",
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
						"obj-64",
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
						"obj-65",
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
						"obj-66",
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
						"obj-67",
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
						"obj-68",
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
						"obj-69",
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
						"obj-70",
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
						"obj-71",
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
						"obj-27",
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
						"obj-27",
						0
					],
					"destination": [
						"obj-74",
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
						"obj-75",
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
						"obj-76",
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
						"obj-77",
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
						"obj-5",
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
						"obj-5",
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
						"obj-5",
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
						"obj-50",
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
						"obj-51",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-56",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-61",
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
						"obj-62",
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
						"obj-63",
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
						"obj-64",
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
						"obj-65",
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
						"obj-66",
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
						"obj-67",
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
						"obj-68",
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
						"obj-69",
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
						"obj-70",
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
						"obj-71",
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
						"obj-74",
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
						"obj-75",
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
						"obj-76",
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
						"obj-77",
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
						"obj-50",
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
						"obj-51",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-56",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-61",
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
						"obj-62",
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
						"obj-63",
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
						"obj-64",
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
						"obj-65",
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
						"obj-66",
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
						"obj-67",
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
						"obj-68",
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
						"obj-69",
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
						"obj-70",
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
						"obj-71",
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
						"obj-rd-3",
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
						"obj-rd-3",
						0
					],
					"destination": [
						"obj-74",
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
						"obj-75",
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
						"obj-76",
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
						"obj-77",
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
						"obj-50",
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
						"obj-51",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-56",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-61",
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
						"obj-62",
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
						"obj-63",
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
						"obj-64",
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
						"obj-65",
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
						"obj-66",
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
						"obj-67",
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
						"obj-68",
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
						"obj-69",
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
						"obj-70",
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
						"obj-71",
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
						"obj-rd-4",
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
						"obj-rd-4",
						0
					],
					"destination": [
						"obj-74",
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
						"obj-75",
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
						"obj-76",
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
						"obj-77",
						0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"mode",
				"mode",
				0
			],
			"obj-23": [
				"crossover_low",
				"crossover_low",
				0
			],
			"obj-26": [
				"crossover_high",
				"crossover_high",
				0
			],
			"obj-29": [
				"gain_low",
				"gain_low",
				0
			],
			"obj-32": [
				"gain_mid",
				"gain_mid",
				0
			],
			"obj-35": [
				"gain_high",
				"gain_high",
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