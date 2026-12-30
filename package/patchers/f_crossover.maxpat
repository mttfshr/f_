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
						960.0,
						1842.0,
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
					"comment": "low",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1030.0,
						1842.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.6196078431372549,
						0.9529411764705882,
						0.6588235294117647,
						1.0
					],
					"hint": "The broad shapes: the second (coarsest) blur itself, the residual, times the Low gain in Split mode. Float32. Bypass: the source"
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
						1100.0,
						1842.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.6196078431372549,
						0.9529411764705882,
						0.6588235294117647,
						1.0
					],
					"hint": "Between the two crossovers: first blur minus second blur. Times the Mid gain. Signed float32, unclamped; with Norm on, offset by +0.5. Bypass: the source"
				}
			},
			{
				"box": {
					"id": "obj-203",
					"maxclass": "outlet",
					"comment": "high",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1170.0,
						1842.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.6196078431372549,
						0.9529411764705882,
						0.6588235294117647,
						1.0
					],
					"hint": "The finest detail: source minus the first blur. Times the High gain. Signed float32, unclamped, +0.5 with Norm on (negative where the pixel is darker than its surroundings); downstream char modules clip the negative half. Bypass: the source"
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
					"numoutlets": 7,
					"outlettype": [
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
						777.0,
						22.0
					],
					"text": "route gain_low gain_mid gain_high mode crossover_low crossover_high norm_on"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npva = clamp(var_level - 0.0, 0.0, 4.0);\npvb = clamp(var_level - 0.0 - pva, 0.0, 16.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						450.0,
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npva = clamp(var_level - 20.0, 0.0, 64.0);\npvb = clamp(var_level - 20.0 - pva, 0.0, 256.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						560.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a1h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a1h"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npva = clamp(var_level - 340.0, 0.0, 1024.0);\npvb = clamp(var_level - 340.0 - pva, 0.0, 4096.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						670.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a2h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a2h"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npva = clamp(var_level - 0.0, 0.0, 4.0);\npvb = clamp(var_level - 0.0 - pva, 0.0, 16.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						780.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a0v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a0v"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npva = clamp(var_level - 20.0, 0.0, 64.0);\npvb = clamp(var_level - 20.0 - pva, 0.0, 256.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						890.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_a1v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_a1v"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_hm * sig_hm;\npva = clamp(var_level - 340.0, 0.0, 1024.0);\npvb = clamp(var_level - 340.0 - pva, 0.0, 4096.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						1000.0,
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npva = clamp(var_level - 0.0, 0.0, 4.0);\npvb = clamp(var_level - 0.0 - pva, 0.0, 16.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						1110.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b0h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b0h"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npva = clamp(var_level - 20.0, 0.0, 64.0);\npvb = clamp(var_level - 20.0 - pva, 0.0, 256.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						1220.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b1h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b1h"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npva = clamp(var_level - 340.0, 0.0, 1024.0);\npvb = clamp(var_level - 340.0 - pva, 0.0, 4096.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(refl_edge(norm.x + dpx / width), norm.y + 0.0 * height), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						1330.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b2h @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b2h"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npva = clamp(var_level - 0.0, 0.0, 4.0);\npvb = clamp(var_level - 0.0 - pva, 0.0, 16.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						1440.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b0v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b0v"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npva = clamp(var_level - 20.0, 0.0, 64.0);\npvb = clamp(var_level - 20.0 - pva, 0.0, 256.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						1550.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b1v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b1v"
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
									"code": "// f_crossover blur pass: ONE Gaussian cascade pass along one axis. This file is a TEMPLATE: stages.py renders it\n// once per stage, replacing the @@ tokens (axis, pass index, ladder level), so each of the stages is the same code.\n//\n// The ladder (plan ADR-2, scheme A2, spike 2026-11-25): level 1 blurs the source by sigma_hm, level 2 blurs level 1 by\n// the extra sigma sqrt(sigma_ml^2 - sigma_hm^2) (Gaussians add in quadrature). A level of total variance V is built\n// from passes of sigma 2, 4, 8, ... (variance 4, 16, 64, ...) and one last pass for what is left. THIS STAGE DOES TWO\n// CASCADE PASSES AT ONCE (2 per pix, the module's frame cost is per pix): stage J covers passes 2J and 2J + 1. Its\n// variances in closed form: pv_a = clamp(V - cum, 0, 4^(2J+1)), pv_b = clamp(V - cum - pv_a, 0, 4^(2J+2)),\n// cum = 4 * (4^(2J) - 1) / 3. The two same-axis passes compose into ONE sampled Gaussian of variance pv_a + pv_b, read on\n// the lattice of the first pass (spacing sigma_a / 2, or 1 px when sigma_a <= 2), radius ceil(4 sigma_c / spacing),\n// at most 18 steps (37 taps); the second pass's lattice (twice as coarse) lies on it. A stage with no variance left copies\n// its input. Capacity of the four stages per level: sigma up to about 295 px.\n//\n// sigma_hm = max(K_HALF * width / cycles_high, 1), sigma_ml = max(K_HALF * width / cycles_low, sigma_hm), K_HALF =\n// sqrt(ln 2 / 2) / pi (the half-amplitude mapping, G11); the two dials are ordered here. Edge: the coordinate is\n// reflected by hand (r = 1 - abs(1 - mod(abs(c), 2))) and read with boundmode clamp (native mirror wraps on y,\n// bench 2026-11-25). R, G, B and A are all blurred; the split stage sets alpha. Bypass: no work, the input is copied.\nrefl_edge(c) {\n    return 1.0 - abs(1.0 - mod(abs(c), 2.0));\n}\n\nParam crossover_low(8.0);\nParam crossover_high(32.0);\nParam width(256.0);\nParam height(256.0);\nParam bypass_gate(0.0);\n\ncyc_lo = max(min(crossover_low, crossover_high), 0.5);\ncyc_hi = max(max(crossover_low, crossover_high), 0.5);\nsig_hm = max(0.187390625 * width / cyc_hi, 1.0);\nsig_ml = max(0.187390625 * width / cyc_lo, sig_hm);\nvar_level = sig_ml * sig_ml - sig_hm * sig_hm;\npva = clamp(var_level - 340.0, 0.0, 1024.0);\npvb = clamp(var_level - 340.0 - pva, 0.0, 4096.0);\npva = switch(bypass_gate >= 0.5, 0.0, pva);\npvb = switch(bypass_gate >= 0.5, 0.0, pvb);\npv = pva + pvb;\n\nres = in1;\nacc = vec(0.0, 0.0, 0.0, 0.0);\nwsum = 0.0;\nps = sqrt(max(pv, 0.0));\npsa = sqrt(max(pva, 0.0));\nnarrow = switch(psa <= 2.0, 1.0, 0.0);\nstp = switch(narrow >= 0.5, 1.0, psa * 0.5);\nnrad = ceil(4.0 * ps / stp);\nif (pv > 0.000001) {\n    for (tap_i = -18; tap_i <= 18; tap_i += 1) {\n        if (abs(tap_i) <= nrad) {\n            dpx = tap_i * stp;\n            wt = exp(0.0 - 0.5 * (dpx / ps) * (dpx / ps));\n            acc = acc + wt * sample(in1, vec(norm.x, refl_edge(norm.y + dpx / height)), boundmode=\"clamp\");\n            wsum = wsum + wt;\n        }\n    }\n    res = acc * (1.0 / wsum);\n}\nout1 = res;\n",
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
						960.0,
						1660.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crossover_b2v @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_crossover_b2v"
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
									"code": "// f_crossover split stage (T031, T050): the three signed bands and the processed outlet.\n// Reads the source, level 1 (blur at sigma_hm) and level 2 (blur at sigma_ml, the low band) on the three inlets.\n// high = source - level 1, mid = level 1 - level 2, low = level 2: signed, unclamped float32 (G6, G8), alpha 1 (FR-009).\n// Processed outlet: Split mode (mode 0) the sum high + mid + low, which telescopes to the source (FR-002);\n// EQ mode (mode 1) gain_high * high + gain_mid * mid + gain_low * low clamped to 0..1 (FR-006, G8).\n// Outlet order follows the dials: out1 processed, out2 low, out3 mid, out4 high (changed 2026-11-26, Matt).\n// Norm (menu Param norm_on, 0 Off / 1 On; never name a Param `norm`, it is the sample() coordinate): adds 0.5 to the two signed band outlets (mid, high) so their negative half survives char\n// downstream; low is never negative and stays as it is. With Norm on the bands no longer sum to the input.\n// The three gains scale the band outlets (out2 low, out3 mid, out4 high) in BOTH modes. Mode only decides the processed\n// outlet: Split = the plain unscaled sum (the input), EQ = the scaled bands summed, clamped to 0..1 (Matt, 2026-11-26).\n// Bypass: the source (all four channels) on every outlet (G14).\nParam mode(0.0);\nParam gain_low(1.0);\nParam gain_mid(1.0);\nParam gain_high(1.0);\nParam norm_on(0.0);\nParam bypass_gate(0.0);\n\nhx = sample(in1, norm).x - sample(in2, norm).x;\nhy = sample(in1, norm).y - sample(in2, norm).y;\nhz = sample(in1, norm).z - sample(in2, norm).z;\nmx = sample(in2, norm).x - sample(in3, norm).x;\nmy = sample(in2, norm).y - sample(in3, norm).y;\nmz = sample(in2, norm).z - sample(in3, norm).z;\nlx = sample(in3, norm).x;\nly = sample(in3, norm).y;\nlz = sample(in3, norm).z;\n\nsumx = hx + mx + lx;\nsumy = hy + my + ly;\nsumz = hz + mz + lz;\neqx = clamp(gain_high * hx + gain_mid * mx + gain_low * lx, 0.0, 1.0);\neqy = clamp(gain_high * hy + gain_mid * my + gain_low * ly, 0.0, 1.0);\neqz = clamp(gain_high * hz + gain_mid * mz + gain_low * lz, 0.0, 1.0);\niseq = switch(mode >= 0.5, 1.0, 0.0);\nnofs = switch(norm_on >= 0.5, 0.5, 0.0);\nbyp = switch(bypass_gate >= 0.5, 1.0, 0.0);\n\nsr = sample(in1, norm).x;\nsg = sample(in1, norm).y;\nsb = sample(in1, norm).z;\nsa = sample(in1, norm).w;\n\nout1 = vec(switch(byp >= 0.5, sr, switch(iseq >= 0.5, eqx, sumx)), switch(byp >= 0.5, sg, switch(iseq >= 0.5, eqy, sumy)), switch(byp >= 0.5, sb, switch(iseq >= 0.5, eqz, sumz)), switch(byp >= 0.5, sa, 1.0));\nout2 = vec(switch(byp >= 0.5, sr, gain_low * lx), switch(byp >= 0.5, sg, gain_low * ly), switch(byp >= 0.5, sb, gain_low * lz), switch(byp >= 0.5, sa, 1.0));\nout3 = vec(switch(byp >= 0.5, sr, gain_mid * mx + nofs), switch(byp >= 0.5, sg, gain_mid * my + nofs), switch(byp >= 0.5, sb, gain_mid * mz + nofs), switch(byp >= 0.5, sa, 1.0));\nout4 = vec(switch(byp >= 0.5, sr, gain_high * hx + nofs), switch(byp >= 0.5, sg, gain_high * hy + nofs), switch(byp >= 0.5, sb, gain_high * hz + nofs), switch(byp >= 0.5, sa, 1.0));\n",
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
						960.0,
						1770.0,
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
						1672.0,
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
						1452.0,
						260.0,
						190.0,
						162.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						164.0,
						247.0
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
						1672.0,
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
						1672.0,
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
						1672.0,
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
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Gain on the low band, a linear multiplier; scales its band outlet in both modes, and the band in the EQ composite (1 = unchanged, 0 = removed, 4 = four times)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crossover_split::gain_low",
					"parameter_enable": 1,
					"patching_rect": [
						46.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						17.833333333333332,
						162.0,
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
							"parameter_mmax": 4.0,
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
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "gain_low",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1730.0,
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
						6.333333333333332,
						144.0,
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
					"id": "obj-23",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Gain on the mid band, a linear multiplier; scales its band outlet in both modes, and the band in the EQ composite (1 = unchanged, 0 = removed, 4 = four times)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crossover_split::gain_mid",
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						68.5,
						162.0,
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
							"parameter_mmax": 4.0,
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
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "gain_mid",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1730.0,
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
						57.0,
						144.0,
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
					"id": "obj-26",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Gain on the high band, a linear multiplier; scales its band outlet in both modes, and the band in the EQ composite (1 = unchanged, 0 = removed, 4 = four times). Above 1 sharpens",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crossover_split::gain_high",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						119.16666666666669,
						162.0,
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
							"parameter_mmax": 4.0,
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
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "gain_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1730.0,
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
						107.66666666666669,
						144.0,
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
					"id": "obj-29",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Only the processed outlet differs. Split: the plain sum of the bands, which equals the input. EQ: the bands scaled by their gains and added, clamped to 0 to 1. The band outlets are scaled by their gains in both modes",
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
						360.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						36.0,
						21.0,
						70.0,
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
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1730.0,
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
						6.0,
						19.0,
						30.0,
						18.0
					],
					"text": "Mode",
					"textjustification": 0,
					"varname": "lbl_mode"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.numbox",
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
						478.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						224.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								8.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "crossover_low",
							"parameter_mmax": 128.0,
							"parameter_mmin": 5.0,
							"parameter_modmode": 3,
							"parameter_shortname": "crossover_low",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "crossover_low"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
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
						-5.5,
						206.0,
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
					"id": "obj-35",
					"maxclass": "live.numbox",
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
						588.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						224.0,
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
							"parameter_longname": "crossover_high",
							"parameter_mmax": 128.0,
							"parameter_mmin": 5.0,
							"parameter_modmode": 3,
							"parameter_shortname": "crossover_high",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "crossover_high"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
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
						206.0,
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
					"id": "obj-19a",
					"maxclass": "live.text",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"hint": "On: adds 0.5 to the two signed band outlets (mid and high) so their negative half survives a char module downstream: 0.5 is zero detail. The low band is never negative and is left alone. With Norm on the bands no longer sum to the input",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"param_connect": "#0_crossover_split::norm_on",
					"parameter_enable": 1,
					"patching_rect": [
						703.0,
						250.0,
						34.0,
						16.0
					],
					"presentation": 1,
					"presentation_rect": [
						104.0,
						3.0,
						34.0,
						16.0
					],
					"text": "Norm",
					"texton": "Norm",
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"off",
								"on"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "norm_on",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "norm_on",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "norm_on",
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
						0.95,
						0.65,
						0.3,
						1.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "obj-19c",
					"maxclass": "attrui",
					"attr": "norm_on",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						1730.0,
						140.0,
						22.0
					],
					"style": ""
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
						1672.0,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						142.0,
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
						1672.0,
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
						1932.0,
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
						1932.0,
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
						1962.0,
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
						1932.0,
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
						1962.0,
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
						1992.0,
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
						1992.0,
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
					"id": "obj-graph",
					"maxclass": "jsui",
					"filename": "f_panel_graph.js",
					"jsarguments": [
						"crossover",
						0.0,
						100.0,
						152.0,
						"inline"
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "graph",
					"patching_rect": [
						30.0,
						2372.0,
						190.0,
						112.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						40.0,
						152.0,
						100.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1672.0,
						194.0,
						102.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gain_low",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.5,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gain_mid",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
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
					"text": "s #0_gain_high",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						360.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_crossover_low",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						478.0,
						310.0,
						114.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_crossover_high",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						588.0,
						310.0,
						120.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_norm_on",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						703.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s8"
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
						2026.0,
						66.0,
						22.0
					],
					"id": "rt-s9"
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
						2026.0,
						72.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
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
					"text": "r #0_crossover_low",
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
					"text": "r #0_crossover_high",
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
					"text": "r #0_width",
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
					"text": "r #0_height",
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
					"text": "r #0_bypass_gate",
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
					"id": "rt-r6"
				}
			},
			{
				"box": {
					"id": "rt-a7-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						520.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						492.0,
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
					"id": "rt-a9-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						520.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						492.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						492.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						492.0,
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
					"text": "r #0_bypass_gate",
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
					"id": "rt-r13"
				}
			},
			{
				"box": {
					"id": "rt-a14-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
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
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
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
					"id": "rt-r15"
				}
			},
			{
				"box": {
					"id": "rt-a16-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						630.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						602.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						602.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						602.0,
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
					"text": "r #0_bypass_gate",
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
					"id": "rt-r20"
				}
			},
			{
				"box": {
					"id": "rt-a21-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						740.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						712.0,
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
					"id": "rt-a23-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						740.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						712.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						712.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						712.0,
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
					"text": "r #0_bypass_gate",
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
					"id": "rt-r27"
				}
			},
			{
				"box": {
					"id": "rt-a28-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						850.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						822.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r29"
				}
			},
			{
				"box": {
					"id": "rt-a30-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						850.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						822.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r31"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						822.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r32"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						822.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r33"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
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
					"id": "rt-r34"
				}
			},
			{
				"box": {
					"id": "rt-a35-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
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
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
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
					"id": "rt-r36"
				}
			},
			{
				"box": {
					"id": "rt-a37-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						960.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						932.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r38"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						932.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r39"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						932.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r40"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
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
					"id": "rt-r41"
				}
			},
			{
				"box": {
					"id": "rt-a42-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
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
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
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
					"id": "rt-r43"
				}
			},
			{
				"box": {
					"id": "rt-a44-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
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
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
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
					"id": "rt-r45"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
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
					"id": "rt-r46"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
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
					"id": "rt-r47"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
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
					"id": "rt-r48"
				}
			},
			{
				"box": {
					"id": "rt-a49-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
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
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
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
					"id": "rt-r50"
				}
			},
			{
				"box": {
					"id": "rt-a51-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1180.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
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
					"id": "rt-r52"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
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
					"id": "rt-r53"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1152.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r54"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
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
					"id": "rt-r55"
				}
			},
			{
				"box": {
					"id": "rt-a56-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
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
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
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
					"id": "rt-r57"
				}
			},
			{
				"box": {
					"id": "rt-a58-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1290.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1262.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r59"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1262.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r60"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1262.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r61"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1372.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r62"
				}
			},
			{
				"box": {
					"id": "rt-a63-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1400.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1372.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r64"
				}
			},
			{
				"box": {
					"id": "rt-a65-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1400.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1372.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r66"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1372.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r67"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1372.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r68"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1482.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r69"
				}
			},
			{
				"box": {
					"id": "rt-a70-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1510.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1482.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r71"
				}
			},
			{
				"box": {
					"id": "rt-a72-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1510.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1482.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r73"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1482.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r74"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1482.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r75"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1592.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r76"
				}
			},
			{
				"box": {
					"id": "rt-a77-obj-33",
					"maxclass": "attrui",
					"attr": "crossover_low",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1620.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_low",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1592.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r78"
				}
			},
			{
				"box": {
					"id": "rt-a79-obj-36",
					"maxclass": "attrui",
					"attr": "crossover_high",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1620.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_crossover_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1592.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r80"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1592.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r81"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1592.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r82"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1702.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r83"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gain_low",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1702.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r84"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gain_mid",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1702.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r85"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gain_high",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1702.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r86"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1702.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r87"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_norm_on",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1702.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r88"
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
					],
					"midpoints": [
						39.5,
						148.0,
						28.0,
						148.0,
						28.0,
						444.0,
						969.5,
						444.0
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
					],
					"midpoints": [
						39.5,
						148.0,
						23.0,
						148.0,
						23.0,
						1764.0,
						969.5,
						1764.0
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
						"obj-55",
						0
					],
					"destination": [
						"obj-5",
						1
					],
					"midpoints": [
						969.5,
						1028.0,
						1200.0,
						1028.0,
						1200.0,
						1764.0,
						1072.0,
						1764.0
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
						"obj-5",
						2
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
						"obj-19a",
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
					],
					"midpoints": [
						119.5,
						1960.0,
						18.0,
						1960.0,
						18.0,
						444.0,
						969.5,
						444.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						13.0,
						1960.0,
						13.0,
						554.0,
						969.5,
						554.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						8.0,
						1960.0,
						8.0,
						664.0,
						969.5,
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
						"obj-53",
						0
					],
					"midpoints": [
						119.5,
						1960.0,
						28.0,
						1960.0,
						28.0,
						774.0,
						969.5,
						774.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						23.0,
						1960.0,
						23.0,
						884.0,
						969.5,
						884.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						18.0,
						1960.0,
						18.0,
						994.0,
						969.5,
						994.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						13.0,
						1960.0,
						13.0,
						1104.0,
						969.5,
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
						"obj-57",
						0
					],
					"midpoints": [
						119.5,
						1960.0,
						8.0,
						1960.0,
						8.0,
						1214.0,
						969.5,
						1214.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						28.0,
						1960.0,
						28.0,
						1324.0,
						969.5,
						1324.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						23.0,
						1960.0,
						23.0,
						1434.0,
						969.5,
						1434.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						18.0,
						1960.0,
						18.0,
						1544.0,
						969.5,
						1544.0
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
					],
					"midpoints": [
						119.5,
						1960.0,
						13.0,
						1960.0,
						13.0,
						1654.0,
						969.5,
						1654.0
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
						1960.0,
						8.0,
						1960.0,
						8.0,
						1764.0,
						969.5,
						1764.0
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
						"obj-39",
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
						"obj-20",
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
						"obj-23",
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
						"obj-26",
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
						"obj-29",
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
						"obj-32",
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
						"obj-35",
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
						"obj-19a",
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
						"obj-rd-3",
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
						"obj-rd-4",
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
						"rt-r1",
						0
					],
					"destination": [
						"obj-50",
						0
					],
					"midpoints": [
						49.5,
						443.0,
						969.5,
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
						"obj-50",
						0
					],
					"midpoints": [
						199.5,
						443.0,
						969.5,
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
						"obj-50",
						0
					],
					"midpoints": [
						349.5,
						443.0,
						969.5,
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
						"obj-50",
						0
					],
					"midpoints": [
						499.5,
						443.0,
						969.5,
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
						"obj-50",
						0
					],
					"midpoints": [
						649.5,
						443.0,
						969.5,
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
						"obj-51",
						0
					],
					"midpoints": [
						49.5,
						553.0,
						969.5,
						553.0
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
						"rt-a7-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a7-obj-33",
						0
					],
					"destination": [
						"obj-51",
						0
					],
					"midpoints": [
						199.5,
						553.0,
						969.5,
						553.0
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
						"rt-a9-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a9-obj-36",
						0
					],
					"destination": [
						"obj-51",
						0
					],
					"midpoints": [
						349.5,
						553.0,
						969.5,
						553.0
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
						"obj-51",
						0
					],
					"midpoints": [
						499.5,
						553.0,
						969.5,
						553.0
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
						"obj-51",
						0
					],
					"midpoints": [
						649.5,
						553.0,
						969.5,
						553.0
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
						"obj-52",
						0
					],
					"midpoints": [
						49.5,
						663.0,
						969.5,
						663.0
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
						"rt-a14-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a14-obj-33",
						0
					],
					"destination": [
						"obj-52",
						0
					],
					"midpoints": [
						199.5,
						663.0,
						969.5,
						663.0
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
						"rt-a16-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a16-obj-36",
						0
					],
					"destination": [
						"obj-52",
						0
					],
					"midpoints": [
						349.5,
						663.0,
						969.5,
						663.0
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
						"obj-52",
						0
					],
					"midpoints": [
						499.5,
						663.0,
						969.5,
						663.0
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
						"obj-52",
						0
					],
					"midpoints": [
						649.5,
						663.0,
						969.5,
						663.0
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
						"obj-53",
						0
					],
					"midpoints": [
						49.5,
						773.0,
						969.5,
						773.0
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
						"rt-a21-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a21-obj-33",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						199.5,
						773.0,
						969.5,
						773.0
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
						"rt-a23-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a23-obj-36",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						349.5,
						773.0,
						969.5,
						773.0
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
						"obj-53",
						0
					],
					"midpoints": [
						499.5,
						773.0,
						969.5,
						773.0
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
						"obj-53",
						0
					],
					"midpoints": [
						649.5,
						773.0,
						969.5,
						773.0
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
						"obj-54",
						0
					],
					"midpoints": [
						49.5,
						883.0,
						969.5,
						883.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r29",
						0
					],
					"destination": [
						"rt-a28-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a28-obj-33",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						199.5,
						883.0,
						969.5,
						883.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r31",
						0
					],
					"destination": [
						"rt-a30-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a30-obj-36",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						349.5,
						883.0,
						969.5,
						883.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r32",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						499.5,
						883.0,
						969.5,
						883.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r33",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						649.5,
						883.0,
						969.5,
						883.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r34",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						49.5,
						993.0,
						969.5,
						993.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r36",
						0
					],
					"destination": [
						"rt-a35-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a35-obj-33",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						199.5,
						993.0,
						969.5,
						993.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r38",
						0
					],
					"destination": [
						"rt-a37-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a37-obj-36",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						349.5,
						993.0,
						969.5,
						993.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r39",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						499.5,
						993.0,
						969.5,
						993.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r40",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						649.5,
						993.0,
						969.5,
						993.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r41",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						49.5,
						1103.0,
						969.5,
						1103.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r43",
						0
					],
					"destination": [
						"rt-a42-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a42-obj-33",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						199.5,
						1103.0,
						969.5,
						1103.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r45",
						0
					],
					"destination": [
						"rt-a44-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a44-obj-36",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						349.5,
						1103.0,
						969.5,
						1103.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r46",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						499.5,
						1103.0,
						969.5,
						1103.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r47",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						649.5,
						1103.0,
						969.5,
						1103.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r48",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						49.5,
						1213.0,
						969.5,
						1213.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r50",
						0
					],
					"destination": [
						"rt-a49-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a49-obj-33",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						199.5,
						1213.0,
						969.5,
						1213.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r52",
						0
					],
					"destination": [
						"rt-a51-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a51-obj-36",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						349.5,
						1213.0,
						969.5,
						1213.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r53",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						499.5,
						1213.0,
						969.5,
						1213.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r54",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						649.5,
						1213.0,
						969.5,
						1213.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r55",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						49.5,
						1323.0,
						969.5,
						1323.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r57",
						0
					],
					"destination": [
						"rt-a56-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a56-obj-33",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						199.5,
						1323.0,
						969.5,
						1323.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r59",
						0
					],
					"destination": [
						"rt-a58-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a58-obj-36",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						349.5,
						1323.0,
						969.5,
						1323.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r60",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						499.5,
						1323.0,
						969.5,
						1323.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r61",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						649.5,
						1323.0,
						969.5,
						1323.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r62",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						49.5,
						1433.0,
						969.5,
						1433.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r64",
						0
					],
					"destination": [
						"rt-a63-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a63-obj-33",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						199.5,
						1433.0,
						969.5,
						1433.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r66",
						0
					],
					"destination": [
						"rt-a65-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a65-obj-36",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						349.5,
						1433.0,
						969.5,
						1433.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r67",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						499.5,
						1433.0,
						969.5,
						1433.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r68",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						649.5,
						1433.0,
						969.5,
						1433.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r69",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						49.5,
						1543.0,
						969.5,
						1543.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r71",
						0
					],
					"destination": [
						"rt-a70-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a70-obj-33",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						199.5,
						1543.0,
						969.5,
						1543.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r73",
						0
					],
					"destination": [
						"rt-a72-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a72-obj-36",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						349.5,
						1543.0,
						969.5,
						1543.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r74",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						499.5,
						1543.0,
						969.5,
						1543.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r75",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						649.5,
						1543.0,
						969.5,
						1543.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r76",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						49.5,
						1653.0,
						969.5,
						1653.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r78",
						0
					],
					"destination": [
						"rt-a77-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a77-obj-33",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						199.5,
						1653.0,
						969.5,
						1653.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r80",
						0
					],
					"destination": [
						"rt-a79-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a79-obj-36",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						349.5,
						1653.0,
						969.5,
						1653.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r81",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						499.5,
						1653.0,
						969.5,
						1653.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r82",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						649.5,
						1653.0,
						969.5,
						1653.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r83",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						1763.0,
						969.5,
						1763.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r84",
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
						199.5,
						1763.0,
						969.5,
						1763.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r85",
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
						349.5,
						1763.0,
						969.5,
						1763.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r86",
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
						499.5,
						1763.0,
						969.5,
						1763.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r87",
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
						649.5,
						1763.0,
						969.5,
						1763.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r88",
						0
					],
					"destination": [
						"obj-19c",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-19c",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						799.5,
						1763.0,
						969.5,
						1763.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"gain_low",
				"gain_low",
				0
			],
			"obj-23": [
				"gain_mid",
				"gain_mid",
				0
			],
			"obj-26": [
				"gain_high",
				"gain_high",
				0
			],
			"obj-29": [
				"mode",
				"mode",
				0
			],
			"obj-32": [
				"crossover_low",
				"crossover_low",
				0
			],
			"obj-35": [
				"crossover_high",
				"crossover_high",
				0
			],
			"obj-19a": [
				"norm_on",
				"norm_on",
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