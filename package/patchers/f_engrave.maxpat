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
					"comment": "picture / control",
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
					"comment": "print",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2760.0,
						1348.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "Picture: dark ink on warm paper. Plate: the plate's own color on black, ready to add to other plates. float32, 0 to 1."
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "ink mask",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2830.0,
						1348.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "The ink alone: 1 where there is ink. For coloring or compositing the engraving yourself."
				}
			},
			{
				"box": {
					"id": "obj-202",
					"maxclass": "outlet",
					"comment": "across",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2900.0,
						1348.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "Position across the lines as a sawtooth, 0 to 1 per line, 0.5 on a line's center. Periodic, so it is not a continuous coordinate."
				}
			},
			{
				"box": {
					"id": "obj-203",
					"maxclass": "outlet",
					"comment": "along",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2970.0,
						1348.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "Position along the lines as a sawtooth, 0 to 1 per mark period. Periodic."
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
					"numoutlets": 21,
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
						2317.0,
						22.0
					],
					"text": "route pitch stroke_len line_angle order lattice areas soften angle_spread bend outline marks swell hairline spacing cross_hatch tone_lo tone_hi tone_falloff field_amt drift plate_mode"
				}
			},
			{
				"box": {
					"id": "obj-85",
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
									"code": "// f_engrave -- blurred luminance, horizontal pass (17 taps, every soften / 3). Mirror: tests/modules/engrave/engrave_mirror.py\n// Plate mode: x is 1 minus the brightest channel (full ink reads as black) and y, z, w carry the plate's color.\nfinite(x) { return switch(abs(x) < 1e30, x, 0.0); }\nluma(r, gr, b) { return finite(r) * 0.299 + finite(gr) * 0.587 + finite(b) * 0.114; }\n\n\nParam plate_mode(0.0);   // 0 = Picture, 1 = Plate (a colored ink on black)\nParam soften(0.005);\nParam width(640.0);\nParam height(480.0);\naspect = width / max(height, 1.0);\nis_plate = plate_mode >= 0.5;\ntotal = 0.0;\nsum_r = 0.0;\nsum_g = 0.0;\nsum_b = 0.0;\nnorm_sum = 0.0;\nfor (i = -8; i <= 8; i += 1) {\n    wt = exp(-0.5 * (i / 3.0) * (i / 3.0));\n    off = i * soften / 3.0;\n    uv = vec(clamp(norm.x + off / aspect, 0.0008, 0.9992), clamp(norm.y, 0.0014, 0.9986));\n    val = luma(sample(in1, uv).x, sample(in1, uv).y, sample(in1, uv).z);\n    ink_r = clamp(finite(sample(in1, uv).x), 0.0, 1.0);\n    ink_g = clamp(finite(sample(in1, uv).y), 0.0, 1.0);\n    ink_b = clamp(finite(sample(in1, uv).z), 0.0, 1.0);\n    total += wt * switch(is_plate, 1.0 - max(max(ink_r, ink_g), ink_b), val);\n    sum_r += wt * ink_r;\n    sum_g += wt * ink_g;\n    sum_b += wt * ink_b;\n    norm_sum += wt;\n}\nlum = total / norm_sum;\nout1 = switch(is_plate, vec(lum, sum_r / norm_sum, sum_g / norm_sum, sum_b / norm_sum), vec(lum, lum, lum, 1.0));\n",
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
						2760.0,
						496.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_pre_h @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_engrave_pre_h"
				}
			},
			{
				"box": {
					"id": "obj-86",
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
									"code": "// f_engrave -- blurred luminance, vertical pass (17 taps, every soften / 3). Mirror: tests/modules/engrave/engrave_mirror.py\n// All four channels are blurred: in Plate mode y, z, w are the plate's color. Everything downstream reads the tone from x.\n\nParam soften(0.005);\ntotal = vec(0.0, 0.0, 0.0, 0.0);\nnorm_sum = 0.0;\nfor (i = -8; i <= 8; i += 1) {\n    wt = exp(-0.5 * (i / 3.0) * (i / 3.0));\n    off = i * soften / 3.0;\n    uv = vec(norm.x, clamp(norm.y + off, 0.0014, 0.9986));\n    total += sample(in1, uv) * wt;\n    norm_sum += wt;\n}\nout1 = total / norm_sum;\n",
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
						2760.0,
						606.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_pre_v @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_engrave_pre_v"
				}
			},
			{
				"box": {
					"id": "obj-87",
					"maxclass": "newobj",
					"numinlets": 1,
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
									"code": "// f_engrave -- the eight level masks (levels 0-3 on out1, 4-7 on out2), blurred, horizontal pass (19 taps). Mirror: tests/modules/engrave/engrave_mirror.py\n// tone level 0..n-1 (the area a pixel belongs to); cut i of n, i = 1..7, 9 when unused\ncut(i, n) {\n    wide_c = 0.16 + 0.6 * (i - 1.0) / max(n - 2.0, 1.0);\n    four = switch(i < 1.5, 0.22, switch(i < 2.5, 0.45, 0.66));\n    three = switch(i < 1.5, 0.30, 0.55);\n    c = switch(n > 4.5, wide_c, switch(n > 3.5, four, switch(n > 2.5, three, 0.45)));\n    return switch(i < n - 0.5, c, 9.0);\n}\nlevel_of(lum, n) {\n    return (lum > cut(1.0, n)) + (lum > cut(2.0, n)) + (lum > cut(3.0, n)) + (lum > cut(4.0, n))\n        + (lum > cut(5.0, n)) + (lum > cut(6.0, n)) + (lum > cut(7.0, n));\n}\n\nParam areas(4.0);\nParam width(640.0);\nParam height(480.0);\naspect = width / max(height, 1.0);\nn = clamp(floor(areas + 0.5), 2.0, 8.0);\nlow = vec(0.0, 0.0, 0.0, 0.0);\nhigh = vec(0.0, 0.0, 0.0, 0.0);\nnorm_sum = 0.0;\nfor (i = -9; i <= 9; i += 1) {\n    wt = exp(-0.5 * (i / 3.6) * (i / 3.6));\n    off = i * 0.02 / 3.6;\n    uv = vec(clamp(norm.x + off / aspect, 0.0016, 0.9984), clamp(norm.y, 0.0028, 0.9972));\n    lv = level_of(sample(in1, uv).x, n);\n    low += vec(lv == 0.0, lv == 1.0, lv == 2.0, lv == 3.0) * wt;\n    high += vec(lv == 4.0, lv == 5.0, lv == 6.0, lv == 7.0) * wt;\n    norm_sum += wt;\n}\nout1 = low / norm_sum;\nout2 = high / norm_sum;\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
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
						2760.0,
						716.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_mask_h @adapt 0 @dim 320 180 @type float32",
					"varname": "#0_engrave_mask_h"
				}
			},
			{
				"box": {
					"id": "obj-88",
					"maxclass": "newobj",
					"numinlets": 2,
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
									"code": "// f_engrave -- the eight level masks (levels 0-3 on out1, 4-7 on out2), blurred, vertical pass (19 taps). Mirror: tests/modules/engrave/engrave_mirror.py\nlow = vec(0.0, 0.0, 0.0, 0.0);\nhigh = vec(0.0, 0.0, 0.0, 0.0);\nnorm_sum = 0.0;\nfor (i = -9; i <= 9; i += 1) {\n    wt = exp(-0.5 * (i / 3.6) * (i / 3.6));\n    off = i * 0.02 / 3.6;\n    uv = vec(norm.x, clamp(norm.y + off, 0.0028, 0.9972));\n    low += sample(in1, uv) * wt;\n    high += sample(in2, uv) * wt;\n    norm_sum += wt;\n}\nout1 = low / norm_sum;\nout2 = high / norm_sum;\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 2,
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
						2760.0,
						826.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_mask_v @adapt 0 @dim 320 180 @type float32",
					"varname": "#0_engrave_mask_v"
				}
			},
			{
				"box": {
					"id": "obj-89",
					"maxclass": "newobj",
					"numinlets": 4,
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
									"code": "// f_engrave -- line axis and level per texel. Mirror: tests/modules/engrave/engrave_mirror.py\n// in1: blurred masks, levels 0-3.  in2: levels 4-7.  in3: blurred luminance.  in4: vecfield.\n// tone level 0..n-1 (the area a pixel belongs to); cut i of n, i = 1..7, 9 when unused\ncut(i, n) {\n    wide_c = 0.16 + 0.6 * (i - 1.0) / max(n - 2.0, 1.0);\n    four = switch(i < 1.5, 0.22, switch(i < 2.5, 0.45, 0.66));\n    three = switch(i < 1.5, 0.30, 0.55);\n    c = switch(n > 4.5, wide_c, switch(n > 3.5, four, switch(n > 2.5, three, 0.45)));\n    return switch(i < n - 0.5, c, 9.0);\n}\nlevel_of(lum, n) {\n    return (lum > cut(1.0, n)) + (lum > cut(2.0, n)) + (lum > cut(3.0, n)) + (lum > cut(4.0, n))\n        + (lum > cut(5.0, n)) + (lum > cut(6.0, n)) + (lum > cut(7.0, n));\n}\n\n// one channel of a mask texture, picked by a one-hot selector\npick(r, gr, b, a, k0, k1, k2, k3) { return r * k0 + gr * k1 + b * k2 + a * k3; }\n// the mask of this pixel's own level\nown_mask(u, v, lv) {\n    uv = vec(clamp(u, 0.0016, 0.9984), clamp(v, 0.0028, 0.9972));\n    low = pick(sample(in1, uv).x, sample(in1, uv).y, sample(in1, uv).z, sample(in1, uv).w,\n               lv == 0.0, lv == 1.0, lv == 2.0, lv == 3.0);\n    high = pick(sample(in2, uv).x, sample(in2, uv).y, sample(in2, uv).z, sample(in2, uv).w,\n                lv == 4.0, lv == 5.0, lv == 6.0, lv == 7.0);\n    return low + high;\n}\nfinite(x) { return switch(abs(x) < 1e30, x, 0.0); }\ntone_at(u, v) { return sample(in3, vec(clamp(u, 0.0008, 0.9992), clamp(v, 0.0014, 0.9986))).x; }\n\nParam areas(4.0);\nParam line_angle(0.0);\nParam angle_spread(1.0);\nParam bend(0.8);\nParam spacing(1.0);\nParam field_amt(1.0);\nParam src_vec(0.0);\nParam width(640.0);\nParam height(480.0);\naspect = width / max(height, 1.0);\nn = clamp(floor(areas + 0.5), 2.0, 8.0);\nlv = level_of(sample(in3, norm).x, n);\nd = 1.0 / 180.0;\ngx = (own_mask(norm.x + d / aspect, norm.y, lv) - own_mask(norm.x - d / aspect, norm.y, lv)) / (2.0 * d);\ngy = (own_mask(norm.x, norm.y + d, lv) - own_mask(norm.x, norm.y - d, lv)) / (2.0 * d);\n\n// line direction per level, darkest first; the lightest used level is horizontal\nidx4 = clamp(lv + 4.0 - n, 0.0, 3.0);\nbase4 = switch(idx4 < 0.5, 62.0, switch(idx4 < 1.5, 18.0, switch(idx4 < 2.5, 128.0, 0.0)));\nidx8 = clamp(lv + 8.0 - n, 0.0, 7.0);\ndark_half = switch(idx8 < 0.5, 62.0, switch(idx8 < 1.5, 150.0, switch(idx8 < 2.5, 18.0, 105.0)));\nlight_half = switch(idx8 < 4.5, 45.0, switch(idx8 < 5.5, 128.0, switch(idx8 < 6.5, 80.0, 0.0)));\nbase = switch(n < 4.5, base4, switch(idx8 < 3.5, dark_half, light_half));\n// angle_spread 1 = each area its own direction; 0 = every area the same (horizontal, then turned by line_angle)\na = (base * angle_spread + line_angle) * DEGTORAD + halfpi;\namount = bend * 0.02 * 2.5;\nnx = cos(a) + amount * gx;\nny = sin(a) + amount * gy;\ntheta = atan2(ny, nx + 0.0000001) - halfpi;\nc2 = cos(2.0 * theta);\ns2 = sin(2.0 * theta);\n\n// vecfield: lines run along the vectors, as strongly as the vector is long (nothing when unconnected);\n// x is a fraction of the frame width, so times the aspect it is on screen, in frame heights\nuv = vec(clamp(norm.x, 0.0016, 0.9984), clamp(norm.y, 0.0028, 0.9972));\nvx = (finite(sample(in4, uv).x) - 0.5) * 2.0 * aspect;\nvy = (finite(sample(in4, uv).y) - 0.5) * 2.0;\nwt = field_amt * step(0.5, src_vec) * clamp(sqrt(vx * vx + vy * vy) * 4.0, 0.0, 1.0);\nvdir = atan2(vy, vx + 0.0000001) + line_angle * DEGTORAD;\nc2 = c2 + (cos(2.0 * vdir) - c2) * wt;\ns2 = s2 + (sin(2.0 * vdir) - s2) * wt;\naxis = 0.5 * atan2(s2, c2 + 0.0000001);\n\n// spacing: the across period in line pitches, tighter in the darks (a 3 x 3 blur of the luminance, sigma about 0.017)\ntone = 0.0625 * (tone_at(norm.x - 0.0236 / aspect, norm.y - 0.0236) + tone_at(norm.x + 0.0236 / aspect, norm.y - 0.0236)\n                 + tone_at(norm.x - 0.0236 / aspect, norm.y + 0.0236) + tone_at(norm.x + 0.0236 / aspect, norm.y + 0.0236))\n     + 0.125 * (tone_at(norm.x, norm.y - 0.0236) + tone_at(norm.x, norm.y + 0.0236)\n                + tone_at(norm.x - 0.0236 / aspect, norm.y) + tone_at(norm.x + 0.0236 / aspect, norm.y))\n     + 0.25 * tone_at(norm.x, norm.y);\nloose = 0.6 + 1.2 * clamp((tone - 0.1) / 0.8, 0.0, 1.0);\nperiod = 1.0 + spacing * (loose - 1.0);\nout1 = vec(axis, lv, period, 1.0);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 4,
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
							}
						]
					},
					"patching_rect": [
						2760.0,
						886.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_field @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_engrave_field"
				}
			},
			{
				"box": {
					"id": "obj-5",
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
									"code": "// f_engrave -- one alignment sweep per frame. Mirror: tests/modules/engrave/engrave_mirror.py\n// Permutation hash from webgl-noise, Copyright (C) 2011 Ashima Arts, (C) 2011-2016 Stefan Gustavson, MIT; see package/licenses/permutation-hash-MIT.txt\n// in1: field (axis, level).  in2: previous state (R, G, B = phase across, along, cross; A = level * 8 + axis + 4).\n// float32-exact permutation hash (the +0.5 keeps floor() off the integer boundaries)\nperm(x) {\n    v = (34.0 * x + 1.0) * x;\n    return v - floor((v + 0.5) / 289.0) * 289.0;\n}\nwrap289(x) { return x - floor((x + 0.5) / 289.0) * 289.0; }\nhash01(ix, iy, k) {\n    return (perm(perm(perm(wrap289(ix)) + wrap289(iy)) + k) + 0.5) / 289.0;\n}\nfinite(x) { return switch(abs(x) < 1e30, x, 0.0); }\n\n// one neighbor's wave read at this kernel's center\nwave_near(jx, jy, x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect) {\n    inside = step(0.0, jx) * step(0.0, jy) * step(jx, cols - 1.0) * step(jy, rows - 1.0);\n    ex = x - (jx + 0.35 + 0.3 * hash01(jx, jy, 0.0)) * p;\n    ey = y - (jy + 0.35 + 0.3 * hash01(jx, jy, 1.0)) * p;\n    uv = vec((jx + 0.5) / 320.0, (jy + 0.5) / 180.0);\n    mj = nearest(in1, vec(clamp((x - ex) / aspect, 0.0008, 0.9992), clamp(y - ey, 0.0014, 0.9986))).z;\n    code = nearest(in2, uv).w;\n    lv = floor(code / 8.0);\n    ax = code - lv * 8.0 - 4.0;\n    wt = inside * exp(0.0 - (ex * ex + ey * ey) / (0.49 * p * p)) * switch(lv == level, 1.0, 0.02);\n\n    q = ax + halfpi + 0.0 * DEGTORAD;\n    mx = cos(q);\n    my = sin(q);\n    s = switch(a0x * mx + a0y * my < 0.0, -1.0, 1.0);\n    ph = twopi / (p * mj) * (mx * ex + my * ey) + nearest(in2, uv).x;\n    re0 = wt * cos(ph);\n    im0 = wt * s * sin(ph);\n\n    q = ax + halfpi + 90.0 * DEGTORAD;\n    mx = cos(q);\n    my = sin(q);\n    s = switch(a1x * mx + a1y * my < 0.0, -1.0, 1.0);\n    ph = twopi / (p * (9.0 * stretch)) * (mx * ex + my * ey) + nearest(in2, uv).y;\n    re1 = wt * cos(ph);\n    im1 = wt * s * sin(ph);\n\n    q = ax + halfpi + 62.0 * DEGTORAD;\n    mx = cos(q);\n    my = sin(q);\n    s = switch(a2x * mx + a2y * my < 0.0, -1.0, 1.0);\n    ph = twopi / (p * 1.5) * (mx * ex + my * ey) + nearest(in2, uv).z;\n    re2 = wt * cos(ph);\n    im2 = wt * s * sin(ph);\n    return re0, im0, re1, im1, re2, im2;\n}\n\nParam pitch(0.0095);\nParam stroke_len(1.0);\nParam lattice(0.0);\nParam order(1.0);\nParam width(640.0);\nParam height(480.0);\n\n// The state texture is a fixed 320 x 180 texels, one per kernel; the grid uses its top-left cols x rows.\naspect = width / max(height, 1.0);\np = max(max(pitch, 1.0 / 180.0), aspect / 320.0);\ncols = ceil(aspect / p - 0.0001);\nrows = ceil(1.0 / p - 0.0001);\n// the along period is 9 pitches times Length, brought down to one pitch by Lattice (dots)\nstretch = pow(9.0 * max(stroke_len, 1.0), 1.0 - lattice) / 9.0;\n\nix = floor(norm.x * 320.0);\niy = floor(norm.y * 180.0);\ncx = (ix + 0.35 + 0.3 * hash01(ix, iy, 0.0)) * p;\ncy = (iy + 0.35 + 0.3 * hash01(ix, iy, 1.0)) * p;\ntu = vec(clamp(cx / aspect, 0.0008, 0.9992), clamp(cy, 0.0014, 0.9986));\naxis = nearest(in1, tu).x;\nlevel = nearest(in1, tu).y;\na0x = cos(axis + halfpi);\na0y = sin(axis + halfpi);\na1x = cos(axis + pi);\na1y = sin(axis + pi);\na2x = cos(axis + halfpi + 62.0 * DEGTORAD);\na2y = sin(axis + halfpi + 62.0 * DEGTORAD);\n\n// own phase; the axis is modulo pi, so a normal that now points the other way conjugates the stored phase\nold = finite(nearest(in2, norm).w);\nold_axis = old - floor(old / 8.0) * 8.0 - 4.0;\nflip = switch(cos(axis - old_axis) < 0.0, -1.0, 1.0);\nr0 = 0.3 * cos(flip * finite(nearest(in2, norm).x));\ni0 = 0.3 * sin(flip * finite(nearest(in2, norm).x));\nr1 = 0.3 * cos(flip * finite(nearest(in2, norm).y));\ni1 = 0.3 * sin(flip * finite(nearest(in2, norm).y));\nr2 = 0.3 * cos(flip * finite(nearest(in2, norm).z));\ni2 = 0.3 * sin(flip * finite(nearest(in2, norm).z));\n\n// order below 1 pulls the kernel toward its own random phase: Gabor noise instead of stripes\nloose = 3.0 * (1.0 - order);\nr0 += loose * cos(twopi * hash01(ix, iy, 2.0));\ni0 += loose * sin(twopi * hash01(ix, iy, 2.0));\nr1 += loose * cos(twopi * hash01(ix, iy, 3.0));\ni1 += loose * sin(twopi * hash01(ix, iy, 3.0));\nr2 += loose * cos(twopi * hash01(ix, iy, 4.0));\ni2 += loose * sin(twopi * hash01(ix, iy, 4.0));\n\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (-1.0), iy + (-1.0), cx, cy, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += order * c0; i0 += order * d0; r1 += order * c1; i1 += order * d1; r2 += order * c2; i2 += order * d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (0.0), iy + (-1.0), cx, cy, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += order * c0; i0 += order * d0; r1 += order * c1; i1 += order * d1; r2 += order * c2; i2 += order * d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (1.0), iy + (-1.0), cx, cy, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += order * c0; i0 += order * d0; r1 += order * c1; i1 += order * d1; r2 += order * c2; i2 += order * d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (-1.0), iy + (0.0), cx, cy, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += order * c0; i0 += order * d0; r1 += order * c1; i1 += order * d1; r2 += order * c2; i2 += order * d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (1.0), iy + (0.0), cx, cy, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += order * c0; i0 += order * d0; r1 += order * c1; i1 += order * d1; r2 += order * c2; i2 += order * d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (-1.0), iy + (1.0), cx, cy, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += order * c0; i0 += order * d0; r1 += order * c1; i1 += order * d1; r2 += order * c2; i2 += order * d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (0.0), iy + (1.0), cx, cy, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += order * c0; i0 += order * d0; r1 += order * c1; i1 += order * d1; r2 += order * c2; i2 += order * d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (1.0), iy + (1.0), cx, cy, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += order * c0; i0 += order * d0; r1 += order * c1; i1 += order * d1; r2 += order * c2; i2 += order * d2;\n\nout1 = vec(atan2(i0, r0 + 0.0000001), atan2(i1, r1 + 0.0000001), atan2(i2, r2 + 0.0000001), level * 8.0 + axis + 4.0);\n",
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
						2760.0,
						996.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_align @adapt 0 @dim 320 180 @type float32",
					"varname": "#0_engrave_align"
				}
			},
			{
				"box": {
					"id": "obj-90",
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
									"code": "// f_engrave -- state hold: passes the aligned state on; its outlet feeds the draw stage and loops back to align.\nout1 = nearest(in1, norm);\n",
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
						2760.0,
						1106.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_hold @adapt 0 @dim 320 180 @type float32",
					"varname": "#0_engrave_hold"
				}
			},
			{
				"box": {
					"id": "obj-91",
					"maxclass": "newobj",
					"numinlets": 3,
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
									"code": "// f_engrave -- sum the 3x3 kernels at each output pixel. Mirror: tests/modules/engrave/engrave_mirror.py\n// Permutation hash from webgl-noise, Copyright (C) 2011 Ashima Arts, (C) 2011-2016 Stefan Gustavson, MIT; see package/licenses/permutation-hash-MIT.txt\n// in1: kernel state.  in2: field.  in3: blurred luminance.  out1: position across, along, cross (cycles).\n// float32-exact permutation hash (the +0.5 keeps floor() off the integer boundaries)\nperm(x) {\n    v = (34.0 * x + 1.0) * x;\n    return v - floor((v + 0.5) / 289.0) * 289.0;\n}\nwrap289(x) { return x - floor((x + 0.5) / 289.0) * 289.0; }\nhash01(ix, iy, k) {\n    return (perm(perm(perm(wrap289(ix)) + wrap289(iy)) + k) + 0.5) / 289.0;\n}\n// tone level 0..n-1 (the area a pixel belongs to); cut i of n, i = 1..7, 9 when unused\ncut(i, n) {\n    wide_c = 0.16 + 0.6 * (i - 1.0) / max(n - 2.0, 1.0);\n    four = switch(i < 1.5, 0.22, switch(i < 2.5, 0.45, 0.66));\n    three = switch(i < 1.5, 0.30, 0.55);\n    c = switch(n > 4.5, wide_c, switch(n > 3.5, four, switch(n > 2.5, three, 0.45)));\n    return switch(i < n - 0.5, c, 9.0);\n}\nlevel_of(lum, n) {\n    return (lum > cut(1.0, n)) + (lum > cut(2.0, n)) + (lum > cut(3.0, n)) + (lum > cut(4.0, n))\n        + (lum > cut(5.0, n)) + (lum > cut(6.0, n)) + (lum > cut(7.0, n));\n}\n\n// one kernel's weighted wave at this pixel\nwave_at(jx, jy, x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect) {\n    inside = step(0.0, jx) * step(0.0, jy) * step(jx, cols - 1.0) * step(jy, rows - 1.0);\n    ex = x - (jx + 0.35 + 0.3 * hash01(jx, jy, 0.0)) * p;\n    ey = y - (jy + 0.35 + 0.3 * hash01(jx, jy, 1.0)) * p;\n    uv = vec((jx + 0.5) / 320.0, (jy + 0.5) / 180.0);\n    mj = nearest(in2, vec(clamp((x - ex) / aspect, 0.0008, 0.9992), clamp(y - ey, 0.0014, 0.9986))).z;\n    code = nearest(in1, uv).w;\n    lv = floor(code / 8.0);\n    ax = code - lv * 8.0 - 4.0;\n    wt = inside * exp(0.0 - (ex * ex + ey * ey) / (1.0 * p * p)) * switch(lv == level, 1.0, 0.02);\n\n    q = ax + halfpi + 0.0 * DEGTORAD;\n    mx = cos(q);\n    my = sin(q);\n    s = switch(a0x * mx + a0y * my < 0.0, -1.0, 1.0);\n    ph = twopi / (p * mj) * (mx * ex + my * ey) + nearest(in1, uv).x;\n    re0 = wt * cos(ph);\n    im0 = wt * s * sin(ph);\n\n    q = ax + halfpi + 90.0 * DEGTORAD;\n    mx = cos(q);\n    my = sin(q);\n    s = switch(a1x * mx + a1y * my < 0.0, -1.0, 1.0);\n    ph = twopi / (p * (9.0 * stretch)) * (mx * ex + my * ey) + nearest(in1, uv).y;\n    re1 = wt * cos(ph);\n    im1 = wt * s * sin(ph);\n\n    q = ax + halfpi + 62.0 * DEGTORAD;\n    mx = cos(q);\n    my = sin(q);\n    s = switch(a2x * mx + a2y * my < 0.0, -1.0, 1.0);\n    ph = twopi / (p * 1.5) * (mx * ex + my * ey) + nearest(in1, uv).z;\n    re2 = wt * cos(ph);\n    im2 = wt * s * sin(ph);\n    return re0, im0, re1, im1, re2, im2;\n}\n\nParam pitch(0.0095);\nParam stroke_len(1.0);\nParam lattice(0.0);\nParam areas(4.0);\nParam width(640.0);\nParam height(480.0);\n\n// The state texture is a fixed 320 x 180 texels, one per kernel; the grid uses its top-left cols x rows.\naspect = width / max(height, 1.0);\np = max(max(pitch, 1.0 / 180.0), aspect / 320.0);\ncols = ceil(aspect / p - 0.0001);\nrows = ceil(1.0 / p - 0.0001);\nstretch = pow(9.0 * max(stroke_len, 1.0), 1.0 - lattice) / 9.0;\nn = clamp(floor(areas + 0.5), 2.0, 8.0);\nx = norm.x * aspect;\ny = norm.y;\ncol = floor(x / p);\nrow = floor(y / p);\nlevel = level_of(sample(in3, vec(clamp(norm.x, 0.0008, 0.9992), clamp(norm.y, 0.0014, 0.9986))).x, n);\naxis = nearest(in2, norm).x;\na0x = cos(axis + halfpi);\na0y = sin(axis + halfpi);\na1x = cos(axis + pi);\na1y = sin(axis + pi);\na2x = cos(axis + halfpi + 62.0 * DEGTORAD);\na2y = sin(axis + halfpi + 62.0 * DEGTORAD);\nr0 = 0.0; i0 = 0.0; r1 = 0.0; i1 = 0.0; r2 = 0.0; i2 = 0.0;\n\nc0, d0, c1, d1, c2, d2 = wave_at(col + (-1.0), row + (-1.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_at(col + (0.0), row + (-1.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_at(col + (1.0), row + (-1.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_at(col + (-1.0), row + (0.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_at(col + (0.0), row + (0.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_at(col + (1.0), row + (0.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_at(col + (-1.0), row + (1.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_at(col + (0.0), row + (1.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_at(col + (1.0), row + (1.0), x, y, cols, rows, p, level, a0x, a0y, a1x, a1y, a2x, a2y, stretch, aspect);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\n\nout1 = vec(atan2(i0, r0 + 0.0000001) / twopi, atan2(i1, r1 + 0.0000001) / twopi, atan2(i2, r2 + 0.0000001) / twopi, 1.0);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 3,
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
							}
						]
					},
					"patching_rect": [
						2760.0,
						1166.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_phase @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_engrave_phase"
				}
			},
			{
				"box": {
					"id": "obj-92",
					"maxclass": "newobj",
					"numinlets": 4,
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
									"code": "// f_engrave -- draw the marks. Mirror: tests/modules/engrave/engrave_mirror.py\n// Permutation hash from webgl-noise, Copyright (C) 2011 Ashima Arts, (C) 2011-2016 Stefan Gustavson, MIT; see package/licenses/permutation-hash-MIT.txt\n// Plate mode (a colored ink on black): the marks take the plate's own color on black, and dots start at 3 percent coverage.\n// in1: line positions (across, along, cross).  in2: field.  in3: blurred luminance.  in4: the picture.\n// out1: the print.  out2: the ink mask.  out3, out4: line position across and along, as sawtooth 0 to 1.\n// float32-exact permutation hash (the +0.5 keeps floor() off the integer boundaries)\nperm(x) {\n    v = (34.0 * x + 1.0) * x;\n    return v - floor((v + 0.5) / 289.0) * 289.0;\n}\nwrap289(x) { return x - floor((x + 0.5) / 289.0) * 289.0; }\nhash01(ix, iy, k) {\n    return (perm(perm(perm(wrap289(ix)) + wrap289(iy)) + k) + 0.5) / 289.0;\n}\nfinite(x) { return switch(abs(x) < 1e30, x, 0.0); }\n// tone level 0..n-1 (the area a pixel belongs to); cut i of n, i = 1..7, 9 when unused\ncut(i, n) {\n    wide_c = 0.16 + 0.6 * (i - 1.0) / max(n - 2.0, 1.0);\n    four = switch(i < 1.5, 0.22, switch(i < 2.5, 0.45, 0.66));\n    three = switch(i < 1.5, 0.30, 0.55);\n    c = switch(n > 4.5, wide_c, switch(n > 3.5, four, switch(n > 2.5, three, 0.45)));\n    return switch(i < n - 0.5, c, 9.0);\n}\nlevel_of(lum, n) {\n    return (lum > cut(1.0, n)) + (lum > cut(2.0, n)) + (lum > cut(3.0, n)) + (lum > cut(4.0, n))\n        + (lum > cut(5.0, n)) + (lum > cut(6.0, n)) + (lum > cut(7.0, n));\n}\n\nvnoise(x, y, k) {\n    ix = floor(x);\n    iy = floor(y);\n    fx = x - ix;\n    fy = y - iy;\n    fx = fx * fx * (3.0 - 2.0 * fx);\n    fy = fy * fy * (3.0 - 2.0 * fy);\n    a = hash01(ix, iy, k);\n    b = hash01(ix + 1.0, iy, k);\n    c = hash01(ix, iy + 1.0, k);\n    d = hash01(ix + 1.0, iy + 1.0, k);\n    return (a + (b - a) * fx) * (1.0 - fy) + (c + (d - c) * fx) * fy;\n}\n// 1 inside the tone window, open at 0 and 1; a hard step at falloff 0 (smoothstep with equal edges is undefined)\ntone_window(x, lo_in, hi_in, falloff) {\n    lo = min(lo_in, hi_in);\n    hi = max(lo_in, hi_in);\n    soft = falloff >= 0.001;\n    safe = max(falloff, 0.001);\n    above = switch(soft, smoothstep(lo - safe, lo + safe, x), step(lo, x));\n    below = switch(soft, 1.0 - smoothstep(hi - safe, hi + safe, x), 1.0 - step(hi, x));\n    return switch(lo > 0.0, above, 1.0) * switch(hi < 1.0, below, 1.0);\n}\nlum_at(u, v) {\n    return sample(in3, vec(clamp(u, 0.0008, 0.9992), clamp(v, 0.0014, 0.9986))).x;\n}\n// coverage of a line of width wd (pitches) at distance away from its center\nstroke(wd, away, aa) {\n    return clamp((wd * 0.5 - away) / aa + 0.5, 0.0, 1.0) * (wd > 0.02);\n}\n// n segments per along-period, tapered ends\nseg(count, duty, along, stagger) {\n    s = count * along + stagger;\n    q = abs(s - floor(s + 0.5)) / max(duty * 0.5, 0.0001);\n    return sqrt(clamp(1.0 - q * q, 0.0, 1.0));\n}\n\n\nParam pitch(0.0095);\nParam plate_mode(0.0);   // 0 = Picture, 1 = Plate\nParam areas(4.0);\nParam stroke_len(1.0);\nParam marks(1.0);\nParam swell(1.6);\nParam hairline(0.08);\nParam cross_hatch(1.0);\nParam lattice(0.0);\nParam outline(0.9);\nParam drift(0.0);\nParam tone_lo(0.0);\nParam tone_hi(1.0);\nParam tone_falloff(0.0);\nParam width(640.0);    // render size; `dim` reads 1 live (render_dim drives these)\nParam height(480.0);\nParam src_picture(0.0);\nParam bypass_gate(0.0);\n\naspect = width / max(height, 1.0);\np = max(max(pitch, 1.0 / 180.0), aspect / 320.0);\nn = clamp(floor(areas + 0.5), 2.0, 8.0);\nx = norm.x * aspect;\ny = norm.y;\nlum = lum_at(norm.x, norm.y);\naxis = nearest(in2, norm).x;\na0x = cos(axis + halfpi);\na0y = sin(axis + halfpi);\n\nacross = nearest(in1, norm).x;\nalong = nearest(in1, norm).y;\ncrossing = nearest(in1, norm).z;\n// slide the lines across by drift line periods (wraps)\nacross = across + drift;\nacross = across - floor(across + 0.5);\nperiod = nearest(in2, norm).z;\naa = 1.0 / (p * height * period);\ntone = lum_at(norm.x - across * p * period * a0x / aspect, norm.y - across * p * period * a0y);\ngrain = vnoise(x * height / 5.0, y * height / 5.0, 3.0) - 0.5;\ndark = clamp((1.0 - tone - 0.12) * 1.15 + 0.12 * grain, 0.0, 1.0);\n// Paper leaves its lightest tones blank; a plate would lose faint ink that way. In Plate mode dots start at 0.03 coverage and\n// reach the ordinary light dot at 0.22; faint is a dot's side, so its square is the dot's area (1 in Picture mode).\nis_plate = plate_mode >= 0.5;\nfaint = switch(is_plate, sqrt(clamp((1.0 - tone - 0.03) / 0.19, 0.0, 1.0)), 1.0);\nblank_below = switch(is_plate, -1.0, 0.10);\naway = abs(across + 0.08 * (vnoise(x * height / 7.0, y * height / 7.0, 4.0) - 0.5));\nstagger = 1.1 * (vnoise(x / (1.4 * p), y / (1.4 * p), 2.0) - 0.5);\nswelled = hairline + (0.9 - hairline) * pow(max(dark, 0.000001), swell);\nwide = switch(is_plate, swelled * faint, switch(dark > 0.07, swelled, 0.0));\n\n// below 1: a whole number of pieces per period; above 1 the period itself is longer; 3 is unbroken\npieces = switch(stroke_len < 1.0, floor(1.0 / max(stroke_len, 0.2) + 0.5), 1.0);\nwhole = stroke_len >= 2.99;\nsolid = stroke(wide, away, aa);\nsingle = switch(whole, solid, stroke(wide * seg(pieces, 0.8 + 0.16 * min(stroke_len, 1.0), along, stagger), away, aa));\nlong_line = switch(whole, solid, stroke(wide * seg(pieces, 0.96, along, stagger), away, aa));\ndots = stroke(0.42 * faint * seg(6.0 * pieces, 0.55 * faint, along, stagger), away, aa);\ndashes = stroke((0.2 + 0.5 * dark) * seg(3.0 * pieces, 0.8, along, stagger), away, aa);\nmixed = switch(dark < blank_below, 0.0, switch(dark < 0.28, dots, switch(dark < 0.48, dashes, long_line)));\nink = mix(single, mixed, marks);\n\ncaa = 1.0 / (p * 1.5 * height);\ncrossed = clamp((max(dark - 0.74, 0.0) * 0.8 - abs(crossing)) / caa + 0.5, 0.0, 1.0) * (dark > 0.755);\nink = max(ink, crossed * cross_hatch * (1.0 - lattice));\n\n// lattice: a dot at each cell center, its area a share of the cell (the across period times the along period)\nalong_len = pow(9.0 * max(stroke_len, 1.0), 1.0 - lattice);\ncell_area = period * along_len;\nshare = switch(is_plate, max(dark, 0.22 * faint * faint), dark);\nradius = sqrt(share * cell_area / pi) * 1.05;\nreach = sqrt(across * period * across * period + along * along_len * along * along_len);\nlat_dots = clamp((radius - reach) * p * height + 0.5, 0.0, 1.0) * (share > switch(is_plate, 0.0, 0.06));\nink = ink + (lat_dots - ink) * lattice;\n\n// outline: within about a pixel of a level cut, where the luminance actually changes\ndu = 1.0 / width;\ndv = 1.0 / height;\ngx = (lum_at(norm.x + du, norm.y) - lum_at(norm.x - du, norm.y)) * 0.5;\ngy = (lum_at(norm.x, norm.y + dv) - lum_at(norm.x, norm.y - dv)) * 0.5;\nslope = sqrt(gx * gx + gy * gy);\ngap = min(min(min(abs(lum - cut(1.0, n)), abs(lum - cut(2.0, n))), min(abs(lum - cut(3.0, n)), abs(lum - cut(4.0, n)))),\n          min(min(abs(lum - cut(5.0, n)), abs(lum - cut(6.0, n))), abs(lum - cut(7.0, n))));\nedge = clamp(1.5 - gap / max(slope, 0.000001), 0.0, 1.0) * clamp(slope * height / 8.0 - 0.5, 0.0, 1.0);\nink = max(ink, edge * outline);\n\nlive = step(0.5, src_picture);\n// draw only the tones from tone_lo to tone_hi, as f_tone_curve sets its bands (handles sorted, falloff = half-width)\ninside = tone_window(lum, tone_lo, tone_hi, tone_falloff);\nink = clamp(ink, 0.0, 1.0) * live * inside;\nspeck = 0.05 * (vnoise(x * height / 9.0, y * height / 9.0, 5.0) - 0.5);\npr = (0.94 + speck + (0.10 - 0.94 - speck) * ink) * live;\npg = (0.91 + speck + (0.08 - 0.91 - speck) * ink) * live;\npb = (0.83 + speck + (0.09 - 0.83 - speck) * ink) * live;\n// a plate's marks: its blurred color at full brightness, on black\nhere = vec(clamp(norm.x, 0.0008, 0.9992), clamp(norm.y, 0.0014, 0.9986));\nink_r = sample(in3, here).y;\nink_g = sample(in3, here).z;\nink_b = sample(in3, here).w;\nink_scale = ink / max(max(max(ink_r, ink_g), ink_b), 0.0001);\nprint_out = switch(is_plate, vec(ink_r * ink_scale, ink_g * ink_scale, ink_b * ink_scale, 1.0), vec(pr, pg, pb, 1.0));\ndry = nearest(in4, norm);\ndry_r = nearest(in4, norm).x;\nout1 = switch(bypass_gate >= 0.5, dry, print_out);\nout2 = switch(bypass_gate >= 0.5, vec(dry_r, dry_r, dry_r, 1.0), vec(ink, ink, ink, 1.0));\n// line position as a sawtooth: 0.5 on a line's center, wrapping each period\nsaw_across = (across + 0.5) * live;\nsaw_along = (along + 0.5) * live;\nout3 = switch(bypass_gate >= 0.5, vec(dry_r, dry_r, dry_r, 1.0), vec(saw_across, saw_across, saw_across, 1.0));\nout4 = switch(bypass_gate >= 0.5, vec(dry_r, dry_r, dry_r, 1.0), vec(saw_along, saw_along, saw_along, 1.0));\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 4,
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
						2760.0,
						1276.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_draw @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_engrave_draw"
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
						3472.4563989286353,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "engrave_autopattr"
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
						3252.4563989286353,
						260.0,
						190.0,
						309.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						309.0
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
						3472.4563989286353,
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
					"text": "Engrave"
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
						3472.4563989286353,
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
						3484.4563989286353,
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
						3472.4563989286353,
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
					"id": "obj-18",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						30.0,
						150.0,
						165.0,
						22.0
					],
					"text": "prepend param src_picture"
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "vecfield: lines run along it",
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
					"text": "prepend param src_vec"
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
					"hint": "Line spacing in frame heights. The lines take a few seconds to settle after a change.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::pitch",
					"parameter_enable": 1,
					"patching_rect": [
						46.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						72.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.0095
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "pitch",
							"parameter_mmax": 0.05,
							"parameter_mmin": 0.006,
							"parameter_modmode": 3,
							"parameter_shortname": "pitch",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "pitch"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "pitch",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						956.0,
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
					"attr": "pitch",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						1126.0,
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
					"attr": "pitch",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1690.0,
						1236.0,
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
						-7.5,
						54.0,
						50.0,
						18.0
					],
					"text": "Pitch",
					"textjustification": 1,
					"varname": "lbl_pitch"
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
					"hint": "Length of all marks: 0 = short flicks, 1 = medium, 3 = long, unbroken lines.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::stroke_len",
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						72.0,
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
							"parameter_longname": "stroke_len",
							"parameter_mmax": 3.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "stroke_len",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "stroke_len"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "stroke_len",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						956.0,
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
					"attr": "stroke_len",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1126.0,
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
					"attr": "stroke_len",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1840.0,
						1236.0,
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
						29.5,
						54.0,
						50.0,
						18.0
					],
					"text": "Length",
					"textjustification": 1,
					"varname": "lbl_stroke_len"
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
					"hint": "Turns the line directions of all areas, in degrees.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_field::line_angle",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						72.0,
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
							"parameter_longname": "line_angle",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 3,
							"parameter_shortname": "line_angle",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "line_angle"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "line_angle",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						846.0,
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
						66.5,
						54.0,
						50.0,
						18.0
					],
					"text": "Angle",
					"textjustification": 1,
					"varname": "lbl_line_angle"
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
					"hint": "How strongly neighboring lines agree. 1 = clean stripes, lower = broken, grainy strokes, 0 = Gabor-style noise that still follows the areas.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::order",
					"parameter_enable": 1,
					"patching_rect": [
						376.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						72.0,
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
							"parameter_longname": "order",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "order",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "order"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "order",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						956.0,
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
						103.5,
						54.0,
						50.0,
						18.0
					],
					"text": "Order",
					"textjustification": 1,
					"varname": "lbl_order"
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
					"hint": "Lines to dots: 0 = lines, 1 = a dot lattice that follows the areas and the vecfield, dot size from tone. Lattice defects appear where a field has a singularity.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::lattice",
					"parameter_enable": 1,
					"patching_rect": [
						486.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						152.0,
						72.0,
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
							"parameter_longname": "lattice",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "lattice",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "lattice"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "lattice",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						956.0,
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
					"attr": "lattice",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1126.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-705",
					"maxclass": "attrui",
					"attr": "lattice",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1990.0,
						1236.0,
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
						140.5,
						54.0,
						50.0,
						18.0
					],
					"text": "Lattice",
					"textjustification": 1,
					"varname": "lbl_lattice"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Number of tone levels the picture is cut into (2 to 8). Each has its own line direction.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_mask_h::areas",
					"parameter_enable": 1,
					"patching_rect": [
						588.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						170.0,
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
							"parameter_longname": "areas",
							"parameter_mmax": 8.0,
							"parameter_mmin": 2.0,
							"parameter_modmode": 3,
							"parameter_shortname": "areas",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "areas"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "areas",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						676.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-706",
					"maxclass": "attrui",
					"attr": "areas",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						940.0,
						846.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-707",
					"maxclass": "attrui",
					"attr": "areas",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1126.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-708",
					"maxclass": "attrui",
					"attr": "areas",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2140.0,
						1236.0,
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
						-7.5,
						141.0,
						50.0,
						18.0
					],
					"text": "Areas",
					"textjustification": 1,
					"varname": "lbl_areas"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Blur before the areas are cut, in frame heights. Higher = larger, simpler areas.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_pre_h::soften",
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
						170.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.005
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "soften",
							"parameter_mmax": 0.03,
							"parameter_mmin": 0.002,
							"parameter_modmode": 3,
							"parameter_shortname": "soften",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "soften"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "soften",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						456.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-709",
					"maxclass": "attrui",
					"attr": "soften",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						566.0,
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
						141.0,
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
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How different the areas' line directions are. 1 = each area its own direction, 0 = every area the same (then turned by Angle).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_field::angle_spread",
					"parameter_enable": 1,
					"patching_rect": [
						808.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						170.0,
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
							"parameter_longname": "angle_spread",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "angle_spread",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "angle_spread"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "angle_spread",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						846.0,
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
						66.5,
						141.0,
						50.0,
						18.0
					],
					"text": "Spread",
					"textjustification": 1,
					"varname": "lbl_angle_spread"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How much the lines bend to follow the shape of their area.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_field::bend",
					"parameter_enable": 1,
					"patching_rect": [
						918.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						170.0,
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
							"parameter_longname": "bend",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "bend",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "bend"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "bend",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						846.0,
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
						103.5,
						141.0,
						50.0,
						18.0
					],
					"text": "Bend",
					"textjustification": 1,
					"varname": "lbl_bend"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Thin line around each area. 0 removes it.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::outline",
					"parameter_enable": 1,
					"patching_rect": [
						1028.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						152.0,
						170.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.9
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "outline",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "outline",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "outline"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "outline",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1236.0,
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
						140.5,
						141.0,
						50.0,
						18.0
					],
					"text": "Outline",
					"textjustification": 1,
					"varname": "lbl_outline"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Mix of marks by tone: dots in the lights, dashes in the middle, lines in the darks. 0 = one kind.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::marks",
					"parameter_enable": 1,
					"patching_rect": [
						1138.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						229.0,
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
							"parameter_longname": "marks",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "marks",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "marks"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "marks",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1236.0,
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
						-7.5,
						200.0,
						50.0,
						18.0
					],
					"text": "Marks",
					"textjustification": 1,
					"varname": "lbl_marks"
				}
			},
			{
				"box": {
					"id": "obj-53",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How line width grows with darkness. Higher = thinner until the deep darks.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::swell",
					"parameter_enable": 1,
					"patching_rect": [
						1248.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						229.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.6
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "swell",
							"parameter_mmax": 3.0,
							"parameter_mmin": 0.5,
							"parameter_modmode": 3,
							"parameter_shortname": "swell",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "swell"
				}
			},
			{
				"box": {
					"id": "obj-54",
					"maxclass": "attrui",
					"attr": "swell",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1236.0,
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
						29.5,
						200.0,
						50.0,
						18.0
					],
					"text": "Swell",
					"textjustification": 1,
					"varname": "lbl_swell"
				}
			},
			{
				"box": {
					"id": "obj-56",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Thinnest line width, as a fraction of the pitch.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::hairline",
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
						229.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.08
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "hairline",
							"parameter_mmax": 0.3,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "hairline",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "hairline"
				}
			},
			{
				"box": {
					"id": "obj-57",
					"maxclass": "attrui",
					"attr": "hairline",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						1236.0,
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
						200.0,
						50.0,
						18.0
					],
					"text": "Hairline",
					"textjustification": 1,
					"varname": "lbl_hairline"
				}
			},
			{
				"box": {
					"id": "obj-59",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Line spacing follows tone: tighter in the darks, wider in the lights. 0 = even spacing.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_field::spacing",
					"parameter_enable": 1,
					"patching_rect": [
						1468.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						229.0,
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
							"parameter_longname": "spacing",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "spacing",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "spacing"
				}
			},
			{
				"box": {
					"id": "obj-60",
					"maxclass": "attrui",
					"attr": "spacing",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						846.0,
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
						103.5,
						200.0,
						50.0,
						18.0
					],
					"text": "Spacing",
					"textjustification": 1,
					"varname": "lbl_spacing"
				}
			},
			{
				"box": {
					"id": "obj-62",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Second set of lines across the darkest tones.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::cross_hatch",
					"parameter_enable": 1,
					"patching_rect": [
						1578.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						152.0,
						229.0,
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
							"parameter_longname": "cross_hatch",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "cross_hatch",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "cross_hatch"
				}
			},
			{
				"box": {
					"id": "obj-63",
					"maxclass": "attrui",
					"attr": "cross_hatch",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						940.0,
						1236.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-64",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1575.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						140.5,
						200.0,
						50.0,
						18.0
					],
					"text": "Cross",
					"textjustification": 1,
					"varname": "lbl_cross_hatch"
				}
			},
			{
				"box": {
					"id": "obj-65",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Lowest tone drawn, as in f_tone_curve's breakpoints (swapped handles are sorted). Stack modules with different ranges so each tone band has its own look.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::tone_lo",
					"parameter_enable": 1,
					"patching_rect": [
						1688.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						288.0,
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
							"parameter_longname": "tone_lo",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "tone_lo",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "tone_lo"
				}
			},
			{
				"box": {
					"id": "obj-66",
					"maxclass": "attrui",
					"attr": "tone_lo",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1090.0,
						1236.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-67",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1685.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-7.5,
						259.0,
						50.0,
						18.0
					],
					"text": "Tone Lo",
					"textjustification": 1,
					"varname": "lbl_tone_lo"
				}
			},
			{
				"box": {
					"id": "obj-68",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Highest tone drawn. 0 to 1 draws everything.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::tone_hi",
					"parameter_enable": 1,
					"patching_rect": [
						1798.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						288.0,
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
							"parameter_longname": "tone_hi",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "tone_hi",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "tone_hi"
				}
			},
			{
				"box": {
					"id": "obj-69",
					"maxclass": "attrui",
					"attr": "tone_hi",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1240.0,
						1236.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-70",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1795.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						29.5,
						259.0,
						50.0,
						18.0
					],
					"text": "Tone Hi",
					"textjustification": 1,
					"varname": "lbl_tone_hi"
				}
			},
			{
				"box": {
					"id": "obj-71",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Softness of the range's edges, as Edge Falloff in f_tone_curve. 0 = a hard step.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::tone_falloff",
					"parameter_enable": 1,
					"patching_rect": [
						1908.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						288.0,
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
							"parameter_longname": "tone_falloff",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "tone_falloff",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "tone_falloff"
				}
			},
			{
				"box": {
					"id": "obj-72",
					"maxclass": "attrui",
					"attr": "tone_falloff",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1390.0,
						1236.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-73",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1905.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						66.5,
						259.0,
						50.0,
						18.0
					],
					"text": "Falloff",
					"textjustification": 1,
					"varname": "lbl_tone_falloff"
				}
			},
			{
				"box": {
					"id": "obj-74",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How strongly the vecfield on inlet 1 steers the lines. No effect when nothing is connected.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_field::field_amt",
					"parameter_enable": 1,
					"patching_rect": [
						2018.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						288.0,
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
							"parameter_longname": "field_amt",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "field_amt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "field_amt"
				}
			},
			{
				"box": {
					"id": "obj-75",
					"maxclass": "attrui",
					"attr": "field_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						846.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-76",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2015.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						103.5,
						259.0,
						50.0,
						18.0
					],
					"text": "Field",
					"textjustification": 1,
					"varname": "lbl_field_amt"
				}
			},
			{
				"box": {
					"id": "obj-77",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Slides the lines across by this many line spacings, wrapping at 1. Drive it with a ramp to make the lines flow.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_draw::drift",
					"parameter_enable": 1,
					"patching_rect": [
						2128.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						152.0,
						288.0,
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
							"parameter_longname": "drift",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "drift",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "drift"
				}
			},
			{
				"box": {
					"id": "obj-78",
					"maxclass": "attrui",
					"attr": "drift",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1540.0,
						1236.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-79",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2125.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						140.5,
						259.0,
						50.0,
						18.0
					],
					"text": "Drift",
					"textjustification": 1,
					"varname": "lbl_drift"
				}
			},
			{
				"box": {
					"id": "obj-80",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "What inlet 0 carries. Picture = engrave its darks on paper. Plate = one colored ink on black (an f_separate plate): marks where the ink is, in its own color on black.",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_engrave_pre_h::plate_mode",
					"parameter_enable": 1,
					"patching_rect": [
						2230.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						23.0,
						64.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Picture",
								"Plate"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "plate_mode",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "plate_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "plate_mode"
				}
			},
			{
				"box": {
					"id": "obj-81",
					"maxclass": "attrui",
					"attr": "plate_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						456.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-710",
					"maxclass": "attrui",
					"attr": "plate_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2290.0,
						1236.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-82",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2235.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						21.0,
						40.0,
						18.0
					],
					"text": "Input",
					"textjustification": 1,
					"varname": "lbl_plate_mode"
				}
			},
			{
				"box": {
					"id": "obj-83",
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
						3472.4563989286353,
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
					"id": "obj-84",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						3472.4563989286353,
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
						490.0,
						1438.0,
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
						630.0,
						1438.0,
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
						630.0,
						1468.0,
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
						540.0,
						1438.0,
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
						540.0,
						1468.0,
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
						490.0,
						1498.0,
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
						620.0,
						1498.0,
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
					"id": "obj-cap-0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"fontname": "Ableton Sans Light",
					"fontsize": 8.5,
					"text": "LINE",
					"textcolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"patching_rect": [
						30.0,
						1818.0,
						60.0,
						14.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						41.0,
						60.0,
						13.0
					],
					"varname": "cap_0"
				}
			},
			{
				"box": {
					"id": "obj-cap-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"fontname": "Ableton Sans Light",
					"fontsize": 8.5,
					"text": "AREAS",
					"textcolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"patching_rect": [
						100.0,
						1818.0,
						60.0,
						14.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						130.0,
						60.0,
						13.0
					],
					"varname": "cap_1"
				}
			},
			{
				"box": {
					"id": "obj-cap-2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"fontname": "Ableton Sans Light",
					"fontsize": 8.5,
					"text": "INK",
					"textcolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"patching_rect": [
						170.0,
						1818.0,
						60.0,
						14.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						189.0,
						60.0,
						13.0
					],
					"varname": "cap_2"
				}
			},
			{
				"box": {
					"id": "obj-cap-3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"fontname": "Ableton Sans Light",
					"fontsize": 8.5,
					"text": "TONE RANGE",
					"textcolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"patching_rect": [
						240.0,
						1818.0,
						80.0,
						14.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						248.0,
						80.0,
						13.0
					],
					"varname": "cap_3"
				}
			},
			{
				"box": {
					"id": "obj-cap-4",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"fontname": "Ableton Sans Light",
					"fontsize": 8.5,
					"text": "FLOW",
					"textcolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"patching_rect": [
						310.0,
						1818.0,
						60.0,
						14.0
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						248.0,
						60.0,
						13.0
					],
					"varname": "cap_4"
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"pitch",
						"line_pitch",
						0.006,
						0.05,
						3.5,
						0.0,
						"stroke_len",
						"dash_length",
						0.0,
						3.0,
						40.5,
						0.0,
						"line_angle",
						"hatch_angle",
						-180.0,
						180.0,
						77.5,
						0.0,
						"order",
						"agreement",
						0.0,
						1.0,
						114.5,
						0.0,
						"lattice",
						"lines_to_dots",
						0.0,
						1.0,
						151.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						410.0,
						1818.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						115.0,
						190.0,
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
						"areas",
						"steps",
						2.0,
						8.0,
						7.0,
						0.0,
						"soften",
						"soft_edge",
						0.002,
						0.03,
						44.0,
						0.0,
						"angle_spread",
						"spread",
						0.0,
						1.0,
						81.0,
						0.0,
						"bend",
						"bend",
						0.0,
						2.0,
						118.0,
						0.0,
						"outline",
						"outline",
						0.0,
						1.0,
						155.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						410.0,
						1838.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						157.0,
						190.0,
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
						"marks",
						"mark_mix",
						0.0,
						1.0,
						7.0,
						0.0,
						"swell",
						"swell",
						0.5,
						3.0,
						44.0,
						0.0,
						"hairline",
						"thickness",
						0.0,
						0.3,
						81.0,
						0.0,
						"spacing",
						"spacing_follow",
						0.0,
						1.0,
						118.0,
						0.0,
						"cross_hatch",
						"cross",
						0.0,
						1.0,
						155.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_2",
					"patching_rect": [
						410.0,
						1858.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						216.0,
						190.0,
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
						"tone_lo",
						"range_lo",
						0.0,
						1.0,
						7.0,
						0.0,
						"tone_hi",
						"range_hi",
						0.0,
						1.0,
						44.0,
						0.0,
						"tone_falloff",
						"soft_range",
						0.0,
						1.0,
						81.0,
						0.0,
						"field_amt",
						"push_arrows",
						0.0,
						1.0,
						118.0,
						0.0,
						"drift",
						"shift",
						0.0,
						1.0,
						155.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_3",
					"patching_rect": [
						410.0,
						1878.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						275.0,
						190.0,
						12.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_picture",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						184.0,
						102.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_vec",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						154.0,
						78.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3472.4563989286353,
						194.0,
						102.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_pitch",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.5,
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
					"text": "s #0_stroke_len",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_line_angle",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_order",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						376.5,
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
					"text": "s #0_lattice",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						486.5,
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
					"text": "s #0_areas",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						588.0,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_soften",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_angle_spread",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
						310.0,
						108.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bend",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_outline",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1028.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_marks",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1138.0,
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
					"text": "s #0_swell",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1248.0,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_hairline",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1358.0,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_spacing",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1468.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_cross_hatch",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1578.0,
						310.0,
						102.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_tone_lo",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1688.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_tone_hi",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1798.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_tone_falloff",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1908.0,
						310.0,
						108.0,
						22.0
					],
					"id": "rt-s21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_field_amt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2018.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_drift",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2128.0,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_plate_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2230.0,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s24"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_width",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						490.0,
						1532.0,
						66.0,
						22.0
					],
					"id": "rt-s25"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_height",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						620.0,
						1532.0,
						72.0,
						22.0
					],
					"id": "rt-s26"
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
						428.0,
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
					"text": "r #0_plate_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						428.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						428.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						428.0,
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
						538.0,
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
					"text": "r #0_areas",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						648.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						648.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						648.0,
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
					"text": "r #0_src_vec",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						818.0,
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
					"text": "r #0_line_angle",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						818.0,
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
					"text": "r #0_angle_spread",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						818.0,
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
					"text": "r #0_bend",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						818.0,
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
					"text": "r #0_spacing",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						818.0,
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
					"text": "r #0_field_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						818.0,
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
					"text": "r #0_areas",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						818.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						818.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						818.0,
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
					"text": "r #0_pitch",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						928.0,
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
					"text": "r #0_stroke_len",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						928.0,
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
					"text": "r #0_order",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						928.0,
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
					"text": "r #0_lattice",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						928.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						928.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						928.0,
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
					"text": "r #0_pitch",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1098.0,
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
					"text": "r #0_stroke_len",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1098.0,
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
					"text": "r #0_lattice",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1098.0,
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
					"text": "r #0_areas",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1098.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1098.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r28"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1098.0,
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
					"maxclass": "newobj",
					"text": "r #0_src_picture",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1208.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r30"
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
						1208.0,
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
					"text": "r #0_outline",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1208.0,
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
					"text": "r #0_marks",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1208.0,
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
					"text": "r #0_swell",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1208.0,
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
					"maxclass": "newobj",
					"text": "r #0_hairline",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1208.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r35"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cross_hatch",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1208.0,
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
					"maxclass": "newobj",
					"text": "r #0_tone_lo",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						1208.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r37"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_tone_hi",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						1208.0,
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
					"text": "r #0_tone_falloff",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						1208.0,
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
					"text": "r #0_drift",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1540.0,
						1208.0,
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
					"text": "r #0_pitch",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1690.0,
						1208.0,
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
					"maxclass": "newobj",
					"text": "r #0_stroke_len",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1840.0,
						1208.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r42"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_lattice",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1990.0,
						1208.0,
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
					"maxclass": "newobj",
					"text": "r #0_areas",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2140.0,
						1208.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r44"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_plate_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2290.0,
						1208.0,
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
						2440.0,
						1208.0,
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
						2590.0,
						1208.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r47"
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
						"obj-85",
						0
					],
					"midpoints": [
						39.5,
						148.0,
						28.0,
						148.0,
						28.0,
						490.0,
						2769.5,
						490.0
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
						"obj-92",
						3
					],
					"midpoints": [
						39.5,
						148.0,
						23.0,
						148.0,
						23.0,
						1270.0,
						2950.5,
						1270.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-17",
						1
					],
					"destination": [
						"obj-18",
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
						"obj-92",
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
						"obj-92",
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
						"obj-92",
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
						"obj-92",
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
						"obj-89",
						3
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						880.0,
						2958.5,
						880.0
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
						"obj-83",
						0
					],
					"destination": [
						"obj-84",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-85",
						0
					],
					"destination": [
						"obj-86",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-86",
						0
					],
					"destination": [
						"obj-87",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-86",
						0
					],
					"destination": [
						"obj-89",
						2
					],
					"midpoints": [
						2769.5,
						634.0,
						2992.0,
						634.0,
						2992.0,
						880.0,
						2895.5,
						880.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-86",
						0
					],
					"destination": [
						"obj-91",
						2
					],
					"midpoints": [
						2769.5,
						637.0,
						3004.0,
						637.0,
						3004.0,
						1157.0,
						2958.5,
						1157.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-86",
						0
					],
					"destination": [
						"obj-92",
						2
					],
					"midpoints": [
						2769.5,
						640.0,
						3016.0,
						640.0,
						3016.0,
						1264.0,
						2890.1666666666665,
						1264.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-87",
						0
					],
					"destination": [
						"obj-88",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-87",
						1
					],
					"destination": [
						"obj-88",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-88",
						1
					],
					"destination": [
						"obj-89",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-88",
						0
					],
					"destination": [
						"obj-89",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-89",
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
						"obj-89",
						0
					],
					"destination": [
						"obj-91",
						1
					],
					"midpoints": [
						2769.5,
						914.0,
						3028.0,
						914.0,
						3028.0,
						1160.0,
						2864.0,
						1160.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-89",
						0
					],
					"destination": [
						"obj-92",
						1
					],
					"midpoints": [
						2769.5,
						917.0,
						3040.0,
						917.0,
						3040.0,
						1267.0,
						2829.8333333333335,
						1267.0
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
						"obj-90",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-90",
						0
					],
					"destination": [
						"obj-5",
						1
					],
					"midpoints": [
						2769.5,
						1140.0,
						3052.0,
						1140.0,
						3052.0,
						984.0,
						2958.5,
						984.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-90",
						0
					],
					"destination": [
						"obj-91",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-91",
						0
					],
					"destination": [
						"obj-92",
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
						"obj-4",
						16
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
						17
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
						18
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
						"obj-4",
						19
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
						20
					],
					"destination": [
						"obj-80",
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
						"obj-91",
						0
					],
					"midpoints": [
						499.5,
						1466.0,
						13.0,
						1466.0,
						13.0,
						1160.0,
						2769.5,
						1160.0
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
						"obj-92",
						0
					],
					"midpoints": [
						499.5,
						1466.0,
						8.0,
						1466.0,
						8.0,
						1270.0,
						2769.5,
						1270.0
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
						"obj-18",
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
						"obj-102",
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
						"obj-84",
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
						"obj-20",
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
						"obj-23",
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
						"obj-26",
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
						"obj-29",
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
						"obj-32",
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
						"obj-35",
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
						"obj-38",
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
						"obj-41",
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
						"obj-44",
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
						"obj-47",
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
						"obj-50",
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
						"obj-53",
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
						"obj-56",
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
						"obj-59",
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
						"obj-62",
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
						"obj-65",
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
						"obj-68",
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
						"obj-71",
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
						"obj-74",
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
						"obj-77",
						0
					],
					"destination": [
						"rt-s23",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-80",
						0
					],
					"destination": [
						"rt-s24",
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
						"rt-s25",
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
						"rt-s26",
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
						"obj-85",
						0
					],
					"midpoints": [
						49.5,
						489.0,
						2769.5,
						489.0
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
						"obj-81",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-81",
						0
					],
					"destination": [
						"obj-85",
						0
					],
					"midpoints": [
						199.5,
						489.0,
						2769.5,
						489.0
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
						"obj-85",
						0
					],
					"midpoints": [
						349.5,
						489.0,
						2769.5,
						489.0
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
						"obj-85",
						0
					],
					"midpoints": [
						499.5,
						489.0,
						2769.5,
						489.0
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
						"obj-709",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-709",
						0
					],
					"destination": [
						"obj-86",
						0
					],
					"midpoints": [
						49.5,
						599.0,
						2769.5,
						599.0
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
						"obj-87",
						0
					],
					"midpoints": [
						49.5,
						709.0,
						2769.5,
						709.0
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
						"obj-87",
						0
					],
					"midpoints": [
						199.5,
						709.0,
						2769.5,
						709.0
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
						"obj-87",
						0
					],
					"midpoints": [
						349.5,
						709.0,
						2769.5,
						709.0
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
						"obj-89",
						0
					],
					"midpoints": [
						49.5,
						879.0,
						2769.5,
						879.0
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
						"obj-89",
						0
					],
					"midpoints": [
						199.5,
						879.0,
						2769.5,
						879.0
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
						"obj-89",
						0
					],
					"midpoints": [
						349.5,
						879.0,
						2769.5,
						879.0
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
						"obj-89",
						0
					],
					"midpoints": [
						499.5,
						879.0,
						2769.5,
						879.0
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
						"obj-89",
						0
					],
					"midpoints": [
						649.5,
						879.0,
						2769.5,
						879.0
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
						"obj-89",
						0
					],
					"midpoints": [
						799.5,
						879.0,
						2769.5,
						879.0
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
						"obj-706",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-706",
						0
					],
					"destination": [
						"obj-89",
						0
					],
					"midpoints": [
						949.5,
						879.0,
						2769.5,
						879.0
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
						"obj-89",
						0
					],
					"midpoints": [
						1099.5,
						879.0,
						2769.5,
						879.0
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
						"obj-89",
						0
					],
					"midpoints": [
						1249.5,
						879.0,
						2769.5,
						879.0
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
						49.5,
						989.0,
						2769.5,
						989.0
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
						199.5,
						989.0,
						2769.5,
						989.0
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
						349.5,
						989.0,
						2769.5,
						989.0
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
						499.5,
						989.0,
						2769.5,
						989.0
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
						"obj-5",
						0
					],
					"midpoints": [
						649.5,
						989.0,
						2769.5,
						989.0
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
						"obj-5",
						0
					],
					"midpoints": [
						799.5,
						989.0,
						2769.5,
						989.0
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
						"obj-91",
						0
					],
					"midpoints": [
						49.5,
						1159.0,
						2769.5,
						1159.0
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
						"obj-91",
						0
					],
					"midpoints": [
						199.5,
						1159.0,
						2769.5,
						1159.0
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
						"obj-91",
						0
					],
					"midpoints": [
						349.5,
						1159.0,
						2769.5,
						1159.0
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
						"obj-707",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-707",
						0
					],
					"destination": [
						"obj-91",
						0
					],
					"midpoints": [
						499.5,
						1159.0,
						2769.5,
						1159.0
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
						"obj-91",
						0
					],
					"midpoints": [
						649.5,
						1159.0,
						2769.5,
						1159.0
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
						"obj-91",
						0
					],
					"midpoints": [
						799.5,
						1159.0,
						2769.5,
						1159.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r30",
						0
					],
					"destination": [
						"obj-92",
						0
					],
					"midpoints": [
						49.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						199.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						349.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						499.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						649.5,
						1269.0,
						2769.5,
						1269.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r35",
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
						"obj-92",
						0
					],
					"midpoints": [
						799.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						949.5,
						1269.0,
						2769.5,
						1269.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r37",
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
						"obj-92",
						0
					],
					"midpoints": [
						1099.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						1249.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						1399.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-78",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-78",
						0
					],
					"destination": [
						"obj-92",
						0
					],
					"midpoints": [
						1549.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						1699.5,
						1269.0,
						2769.5,
						1269.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r42",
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
						"obj-92",
						0
					],
					"midpoints": [
						1849.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-705",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-705",
						0
					],
					"destination": [
						"obj-92",
						0
					],
					"midpoints": [
						1999.5,
						1269.0,
						2769.5,
						1269.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r44",
						0
					],
					"destination": [
						"obj-708",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-708",
						0
					],
					"destination": [
						"obj-92",
						0
					],
					"midpoints": [
						2149.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-710",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-710",
						0
					],
					"destination": [
						"obj-92",
						0
					],
					"midpoints": [
						2299.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						2449.5,
						1269.0,
						2769.5,
						1269.0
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
						"obj-92",
						0
					],
					"midpoints": [
						2599.5,
						1269.0,
						2769.5,
						1269.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"pitch",
				"pitch",
				0
			],
			"obj-23": [
				"stroke_len",
				"stroke_len",
				0
			],
			"obj-26": [
				"line_angle",
				"line_angle",
				0
			],
			"obj-29": [
				"order",
				"order",
				0
			],
			"obj-32": [
				"lattice",
				"lattice",
				0
			],
			"obj-35": [
				"areas",
				"areas",
				0
			],
			"obj-38": [
				"soften",
				"soften",
				0
			],
			"obj-41": [
				"angle_spread",
				"angle_spread",
				0
			],
			"obj-44": [
				"bend",
				"bend",
				0
			],
			"obj-47": [
				"outline",
				"outline",
				0
			],
			"obj-50": [
				"marks",
				"marks",
				0
			],
			"obj-53": [
				"swell",
				"swell",
				0
			],
			"obj-56": [
				"hairline",
				"hairline",
				0
			],
			"obj-59": [
				"spacing",
				"spacing",
				0
			],
			"obj-62": [
				"cross_hatch",
				"cross_hatch",
				0
			],
			"obj-65": [
				"tone_lo",
				"tone_lo",
				0
			],
			"obj-68": [
				"tone_hi",
				"tone_hi",
				0
			],
			"obj-71": [
				"tone_falloff",
				"tone_falloff",
				0
			],
			"obj-74": [
				"field_amt",
				"field_amt",
				0
			],
			"obj-77": [
				"drift",
				"drift",
				0
			],
			"obj-80": [
				"plate_mode",
				"plate_mode",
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