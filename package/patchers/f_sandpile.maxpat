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
					"comment": "rain map texture (brighter gets more grains) / control",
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
					"comment": "grain heights",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1560.0,
						1360.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "topplings",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1630.0,
						1360.0,
						30.0,
						30.0
					]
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
					"numoutlets": 11,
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
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						1217.0,
						22.0
					],
					"text": "route start spread rain speed depth wind leak cells trail decay reset"
				}
			},
			{
				"box": {
					"id": "obj-52",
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
									"code": "// f_sandpile maps_a: what each cell reads from the textures, one texel per cell, once a frame.\n// in1 = the `r draw` bang (not read), in2 = the rain map, in3 = the threshold image.\n// out: R = rain weight, G = lump size k (1 to 3)\nParam depth_amt(0.5);\nParam src_map(0);       // set by vs_inState: 1 = a rain map is patched\nParam src_thr(0);       // 1 = a threshold image is patched\nParam cells(256);\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nu = (floor(norm.x * n) + 0.5) / n + 0.00001;\nv = (floor(norm.y * rows) + 0.5) / rows + 0.00001;\n\nrain_r = nearest(in2, vec(u, v)).x;\nrain_g = nearest(in2, vec(u, v)).y;\nrain_b = nearest(in2, vec(u, v)).z;\nrain_luma = 0.299 * rain_r + 0.587 * rain_g + 0.114 * rain_b;\nthr_r = nearest(in3, vec(u, v)).x;\nthr_g = nearest(in3, vec(u, v)).y;\nthr_b = nearest(in3, vec(u, v)).z;\nthr_luma = 0.299 * thr_r + 0.587 * thr_g + 0.114 * thr_b;\n\nweight = switch(src_map > 0.5, rain_luma, 1);\nlump = switch(src_thr > 0.5, 1 + floor(2 * depth_amt * thr_luma + 0.5), 1);\nout1 = vec(weight, lump, 0, 1);\n",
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
						1560.0,
						568.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_sp_maps_a @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_sp_maps_a"
				}
			},
			{
				"box": {
					"id": "obj-53",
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
									"code": "// f_sandpile maps_b: adds the mask and the wind to the maps.\n// in1 = maps_a's output (this arriving renders the stage), in2 = the mask, in3 = the wind vecfield.\n// out: R = rain weight, G = lump size k + 8 inside the mask, B A = wind x y (+y is down), -1 to 1 in steps of 1/1024\nParam wind_amt(1);      // strength of the patched vecfield; no vecfield means no wind\nParam src_mask(0);      // set by vs_inState: 1 = a mask is patched\nParam src_wind(0);      // 1 = a vecfield is patched\nParam cells(256);\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nu = (floor(norm.x * n) + 0.5) / n + 0.00001;\nv = (floor(norm.y * rows) + 0.5) / rows + 0.00001;\n\nweight = nearest(in1, norm).x;\nlump = nearest(in1, norm).y;\nmask_r = nearest(in2, vec(u, v)).x;\nmask_g = nearest(in2, vec(u, v)).y;\nmask_b = nearest(in2, vec(u, v)).z;\nmask_luma = 0.299 * mask_r + 0.587 * mask_g + 0.114 * mask_b;\ninside = switch(src_mask > 0.5, switch(mask_luma >= 0.5, 1, 0), 1);\n\nfield_x = nearest(in3, vec(u, v)).x;\nfield_y = nearest(in3, vec(u, v)).y;\nfield_b = nearest(in3, vec(u, v)).z;\nreal = src_wind > 0.5 && abs(field_b - 0.5) < 0.25;    // vs_black has B = 0 and would read as full -1\n// a vecfield's x is a fraction of the frame width: times the aspect it is on screen, where the cells are square\nwind_x = switch(real, wind_amt * (field_x - 0.5) * 2 * (w / h), 0);\nwind_y = switch(real, wind_amt * (field_y - 0.5) * 2, 0);\n// a wind past 1 is shortened, not turned: the larger part is cut to 1 and the other scaled with it\nkk = 1 / max(max(abs(wind_x), abs(wind_y)), 1);\nwind_x = floor(clamp(wind_x * kk, -1, 1) * 1024 + 0.5) / 1024;\nwind_y = floor(clamp(wind_y * kk, -1, 1) * 1024 + 0.5) / 1024;\nout1 = vec(weight, lump + 8 * inside, wind_x, wind_y);\n",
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
						1560.0,
						678.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_sp_maps_b @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_sp_maps_b"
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
						1560.0,
						1228.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_sp_hold @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_sp_hold"
				}
			},
			{
				"box": {
					"id": "obj-55",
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
									"code": "// f_sandpile step: the sand, float32, one texel per cell (.specify/stable/f_sandpile/plan.md). The patcher runs four of\n// these in a row each frame; each applies one generation if one is still owed, and copies otherwise.\n// in1 = the `r draw` bang (not read), in2 = the state before this pass (cold), in3 = the maps (cold).\n//   state R = grains in the cell, a whole number\n//   state G = generations since the cell last toppled (1 just now, 0 never) + 4096 x (lump size - 1)\n//   state B = 8 x the clock count, plus the generations still owed\n//   state A = the last reset count applied, plus 2 (a fresh texture reads 0 or 1, so it can never match)\n//   maps  R = rain weight, G = lump size k + 8 inside the mask, B A = wind x y, -1 to 1\n// One generation: a cell holding 4k grains or more gives k to each side per 4k. Wind moves some of them from the\n// upwind side to the downwind side. Beyond the edges and outside the mask is nothing.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nsp_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nsp_cube(h) {\n    return sp_mod(sp_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nsp_chain(p, q, t, salt, num) {\n    h = sp_cube(sp_mod(p + salt, 4091));\n    h = sp_cube(sp_mod(h + q + 1709, 4091));\n    h = sp_cube(sp_mod(h + sp_mod(t, 4091) + num, 4091));\n    h = sp_cube(sp_mod(h + floor(t / 4091) + 2939, 4091));\n    return sp_cube(sp_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, generation, reset count and stream (0 start, 1 drop). The high digit is the sum of\n// both chains: one chain alone visits each value once per 4091 generations, which spaces rare drops evenly\nsp_rand(x, y, t, num, stream) {\n    salt = sp_mod(stream * 1367 + 577, 4091);\n    num_mod = sp_mod(sp_mod(num, 4091) * 911, 4091);\n    h1 = sp_chain(x, y, t, salt, num_mod);\n    h2 = sp_chain(y, x, t, sp_mod(salt + 2053, 4091), num_mod);\n    return (sp_mod(h1 + h2, 4091) * 4091 + h2) / 16736281;\n}\n\n// a fixed share per cell and generation that a neighbor can work out from the indices alone\nsp_dither(x, y, gen_mod, a, b, c) {\n    return sp_mod(sp_mod(x * a, 4091) + sp_mod(y * b, 4091) + sp_mod(gen_mod * c, 4091), 4091) / 4091;\n}\n\n// floor(count x share / unit + d) for whole count and share. Split so every product stays exact: the GPU rounds a\n// fused multiply-add differently once count x share passes 2^24\nsp_part(count, share, unit, d) {\n    high = floor(count / unit);\n    low = count - high * unit;\n    return high * share + floor(low * share / unit + d);\n}\n\n// the part of a circle of radius r beyond a straight edge d from its center\nsp_seg(d, r) {\n    return switch(r > d, r * r * acos(min(d / r, 1)) - d * sqrt(max(r * r - d * d, 0)), 0);\n}\n\n// cells the drop circle covers, to share the rain among them: counted row by row while it is small, then from the\n// area of the circle cut off by the grid\nsp_area(r, r2, n, rows, mx, my) {\n    cells_in = 0;\n    row_reach = 0;\n    for (dy = -12; dy <= 12; dy += 1) {\n        row_reach = floor(sqrt(max(r2 - dy * dy, 0)));\n        cells_in = cells_in + switch(dy * dy <= r2 && my + dy >= 0 && my + dy < rows, min(n - 1, mx + row_reach) - max(0, mx - row_reach) + 1, 0);\n    }\n    smooth_area = 3.14159265359 * r * r - 2 * sp_seg(n * 0.5, r) - 2 * sp_seg(rows * 0.5, r);\n    return switch(r <= 12, cells_in, smooth_area);\n}\n\n// the sand a cell starts with, from its random number and the Start choice: random heights of 1 to 3 lumps averaging\n// 2.3 (the level a running pile settles near), nothing, or level at 2 or 3\nsp_start(r, sel) {\n    heights = switch(r < 0.2, 1, switch(r < 0.5, 2, 3));\n    return switch(sel > 1.5, floor(sel + 0.5), switch(sel > 0.5, 0, heights));\n}\n\n// grains cell (cx, cy) sends toward its neighbor in direction (sx, sy), one of them 0 and the other -1 or 1\nsp_give(cx, cy, n, rows, gen_mod, sx, sy) {\n    out_x = cx < 0 || cx >= n;\n    out_y = cy < 0 || cy >= rows;\n    uv = vec((cx + 0.5) / n, (cy + 0.5) / rows);\n    z = nearest(in2, uv).x;\n    packed = nearest(in2, uv).y;\n    k = floor(packed * 0.000244140625) + 1;\n    inside = nearest(in3, uv).y > 7.5;\n    tp = switch(inside && !(out_x || out_y), floor((z + 0.5) / (4 * k)) * k, 0);\n    across = sx * sx;\n    w = switch(across > 0.5, nearest(in3, uv).z, nearest(in3, uv).w);\n    d = switch(across > 0.5, sp_dither(cx, cy, gen_mod, 1619, 3011, 2531), sp_dither(cx, cy, gen_mod, 2087, 1213, 1747));\n    m = min(sp_part(tp, floor(abs(w) * 1024 + 0.5), 1024, d), tp);\n    m = switch(w < 0, 0 - m, m);\n    return tp + (sx + sy) * m;\n}\n\nParam rain_knob(0.4);   // grains per generation over the whole grid = 64 x knob^3\nParam spread_amt(1);    // where grains land: 0 = the middle cell, 1 = the whole grid, between = a circle\nParam decay_amt(0);     // above 0, a cell the view has faded out starts over\nParam start_sel(0);     // at a reset or start over: 0 = random heights, 1 = empty, 2 and 3 = level at that height\nParam leak_amt(0);      // each moving grain is lost with chance 0.1 x leak^2\nParam cells(256);\nParam tick(0);          // whole generations so far, 0 .. 1048575, from the patcher's clock\nParam reset_num(1);     // 1 at load, so a fresh state seeds itself\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nclock_now = floor(tick + 0.5);\nnum = floor(reset_num + 0.5);\nreset_tag = num + 2;\n\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\ngrains = nearest(in2, norm).x;\npacked = nearest(in2, norm).y;\nstamp = nearest(in2, norm).z;\nfresh = nearest(in2, norm).w != reset_tag;\nk_old = floor(packed * 0.000244140625) + 1;\nsince = packed - 4096 * (k_old - 1);\n\nweight = nearest(in3, norm).x;\ng_map = nearest(in3, norm).y;\ninside = g_map > 7.5;\nk_map = switch(inside, g_map - 8, g_map);\n\n// the first pass to see a new clock count owes the difference, at most four\nold_clock = floor(stamp * 0.125);\nowed_old = stamp - 8 * old_clock;\nowed = switch(old_clock != clock_now, min(sp_mod(clock_now - old_clock, 1048576), 4), owed_old);\nrun = owed > 0.5 && !fresh;\ngen_now = sp_mod(clock_now - owed + 1, 1048576);\ngen_mod = sp_mod(gen_now, 4091);\n\n// drops\nrain = 64 * rain_knob * rain_knob * rain_knob;\nr_drop = sp_rand(xi, yi, gen_now, num, 1);\nmx = floor(n * 0.5);\nmy = floor(rows * 0.5);\nreach = spread_amt * sqrt(n * n + rows * rows) * 0.5;\nreach2 = reach * reach + 0.25;\neverywhere = spread_amt > 0.999;\narea = switch(everywhere, n * rows, max(sp_area(reach, reach2, n, rows, mx, my), 1));\nlanding = everywhere || (xi - mx) * (xi - mx) + (yi - my) * (yi - my) <= reach2;\nshare = rain / area * weight;\nwhole = floor(share);\ndrop = switch(landing, whole + switch(r_drop < share - whole, 1, 0), 0);\n\n// topple\ngiven = switch(inside, floor((grains + 0.5) / (4 * k_old)) * k_old, 0);\ngot = sp_give(xi - 1, yi, n, rows, gen_mod, 1, 0) + sp_give(xi + 1, yi, n, rows, gen_mod, -1, 0)\n    + sp_give(xi, yi - 1, n, rows, gen_mod, 0, 1) + sp_give(xi, yi + 1, n, rows, gen_mod, 0, -1);\nchance = floor(0.1 * leak_amt * leak_amt * 4096 + 0.5);    // in 4096ths\nlost = sp_part(got, chance, 4096, sp_dither(xi, yi, gen_mod, 911, 2713, 3329));\nlive = run && inside;\ngrains_next = switch(live, grains - 4 * given + got - lost + drop, grains);\naged = switch(given > 0.5, 1, switch(since > 0.5, min(since + 1, 4095), 0));\nsince_next = switch(live, aged, since);\n\n// a new lump size scales the sand, running or not; a masked cell waits until it is uncovered\nk_next = switch(inside, k_map, k_old);\nwhole_k = floor((grains_next + 0.5) / k_old);    // split so nothing passes 2^24 on a large pile\nrest_k = grains_next - whole_k * k_old;\nscaled = whole_k * k_next + floor((2 * rest_k * k_next + k_old + 0.5) / (2 * k_old));\ngrains_next = switch(k_next != k_old, scaled, grains_next);\n\n// a cell that toppled and has since faded below one gray step (the view's 1 - 0.1 x decay^2 per generation) starts\n// over, once: it then counts as never toppled\nlife = floor(55.4 / max(decay_amt * decay_amt, 0.000001));\nspent = live && decay_amt > 0 && since_next > 0.5 && since_next - 1 >= life;\ngrains_next = switch(spent, sp_start(sp_rand(xi, yi, gen_now, num, 0), start_sel) * k_next, grains_next);\nsince_next = switch(spent, 0, since_next);\n\n// reset\nstart = sp_start(sp_rand(xi, yi, 0, num, 0), start_sel) * k_map;\ngrains_next = switch(fresh, start, grains_next);\npacked_next = since_next + 4096 * (k_next - 1);\npacked_next = switch(fresh, 4096 * (k_map - 1), packed_next);\nowed_next = switch(run, owed - 1, 0);\n\nout1 = vec(grains_next, packed_next, 8 * clock_now + owed_next, reset_tag);\n",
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
						1560.0,
						788.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_sp_s1 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_sp_s1"
				}
			},
			{
				"box": {
					"id": "obj-56",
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
									"code": "// f_sandpile step: the sand, float32, one texel per cell (.specify/stable/f_sandpile/plan.md). The patcher runs four of\n// these in a row each frame; each applies one generation if one is still owed, and copies otherwise.\n// in1 = the `r draw` bang (not read), in2 = the state before this pass (cold), in3 = the maps (cold).\n//   state R = grains in the cell, a whole number\n//   state G = generations since the cell last toppled (1 just now, 0 never) + 4096 x (lump size - 1)\n//   state B = 8 x the clock count, plus the generations still owed\n//   state A = the last reset count applied, plus 2 (a fresh texture reads 0 or 1, so it can never match)\n//   maps  R = rain weight, G = lump size k + 8 inside the mask, B A = wind x y, -1 to 1\n// One generation: a cell holding 4k grains or more gives k to each side per 4k. Wind moves some of them from the\n// upwind side to the downwind side. Beyond the edges and outside the mask is nothing.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nsp_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nsp_cube(h) {\n    return sp_mod(sp_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nsp_chain(p, q, t, salt, num) {\n    h = sp_cube(sp_mod(p + salt, 4091));\n    h = sp_cube(sp_mod(h + q + 1709, 4091));\n    h = sp_cube(sp_mod(h + sp_mod(t, 4091) + num, 4091));\n    h = sp_cube(sp_mod(h + floor(t / 4091) + 2939, 4091));\n    return sp_cube(sp_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, generation, reset count and stream (0 start, 1 drop). The high digit is the sum of\n// both chains: one chain alone visits each value once per 4091 generations, which spaces rare drops evenly\nsp_rand(x, y, t, num, stream) {\n    salt = sp_mod(stream * 1367 + 577, 4091);\n    num_mod = sp_mod(sp_mod(num, 4091) * 911, 4091);\n    h1 = sp_chain(x, y, t, salt, num_mod);\n    h2 = sp_chain(y, x, t, sp_mod(salt + 2053, 4091), num_mod);\n    return (sp_mod(h1 + h2, 4091) * 4091 + h2) / 16736281;\n}\n\n// a fixed share per cell and generation that a neighbor can work out from the indices alone\nsp_dither(x, y, gen_mod, a, b, c) {\n    return sp_mod(sp_mod(x * a, 4091) + sp_mod(y * b, 4091) + sp_mod(gen_mod * c, 4091), 4091) / 4091;\n}\n\n// floor(count x share / unit + d) for whole count and share. Split so every product stays exact: the GPU rounds a\n// fused multiply-add differently once count x share passes 2^24\nsp_part(count, share, unit, d) {\n    high = floor(count / unit);\n    low = count - high * unit;\n    return high * share + floor(low * share / unit + d);\n}\n\n// the part of a circle of radius r beyond a straight edge d from its center\nsp_seg(d, r) {\n    return switch(r > d, r * r * acos(min(d / r, 1)) - d * sqrt(max(r * r - d * d, 0)), 0);\n}\n\n// cells the drop circle covers, to share the rain among them: counted row by row while it is small, then from the\n// area of the circle cut off by the grid\nsp_area(r, r2, n, rows, mx, my) {\n    cells_in = 0;\n    row_reach = 0;\n    for (dy = -12; dy <= 12; dy += 1) {\n        row_reach = floor(sqrt(max(r2 - dy * dy, 0)));\n        cells_in = cells_in + switch(dy * dy <= r2 && my + dy >= 0 && my + dy < rows, min(n - 1, mx + row_reach) - max(0, mx - row_reach) + 1, 0);\n    }\n    smooth_area = 3.14159265359 * r * r - 2 * sp_seg(n * 0.5, r) - 2 * sp_seg(rows * 0.5, r);\n    return switch(r <= 12, cells_in, smooth_area);\n}\n\n// the sand a cell starts with, from its random number and the Start choice: random heights of 1 to 3 lumps averaging\n// 2.3 (the level a running pile settles near), nothing, or level at 2 or 3\nsp_start(r, sel) {\n    heights = switch(r < 0.2, 1, switch(r < 0.5, 2, 3));\n    return switch(sel > 1.5, floor(sel + 0.5), switch(sel > 0.5, 0, heights));\n}\n\n// grains cell (cx, cy) sends toward its neighbor in direction (sx, sy), one of them 0 and the other -1 or 1\nsp_give(cx, cy, n, rows, gen_mod, sx, sy) {\n    out_x = cx < 0 || cx >= n;\n    out_y = cy < 0 || cy >= rows;\n    uv = vec((cx + 0.5) / n, (cy + 0.5) / rows);\n    z = nearest(in2, uv).x;\n    packed = nearest(in2, uv).y;\n    k = floor(packed * 0.000244140625) + 1;\n    inside = nearest(in3, uv).y > 7.5;\n    tp = switch(inside && !(out_x || out_y), floor((z + 0.5) / (4 * k)) * k, 0);\n    across = sx * sx;\n    w = switch(across > 0.5, nearest(in3, uv).z, nearest(in3, uv).w);\n    d = switch(across > 0.5, sp_dither(cx, cy, gen_mod, 1619, 3011, 2531), sp_dither(cx, cy, gen_mod, 2087, 1213, 1747));\n    m = min(sp_part(tp, floor(abs(w) * 1024 + 0.5), 1024, d), tp);\n    m = switch(w < 0, 0 - m, m);\n    return tp + (sx + sy) * m;\n}\n\nParam rain_knob(0.4);   // grains per generation over the whole grid = 64 x knob^3\nParam spread_amt(1);    // where grains land: 0 = the middle cell, 1 = the whole grid, between = a circle\nParam decay_amt(0);     // above 0, a cell the view has faded out starts over\nParam start_sel(0);     // at a reset or start over: 0 = random heights, 1 = empty, 2 and 3 = level at that height\nParam leak_amt(0);      // each moving grain is lost with chance 0.1 x leak^2\nParam cells(256);\nParam tick(0);          // whole generations so far, 0 .. 1048575, from the patcher's clock\nParam reset_num(1);     // 1 at load, so a fresh state seeds itself\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nclock_now = floor(tick + 0.5);\nnum = floor(reset_num + 0.5);\nreset_tag = num + 2;\n\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\ngrains = nearest(in2, norm).x;\npacked = nearest(in2, norm).y;\nstamp = nearest(in2, norm).z;\nfresh = nearest(in2, norm).w != reset_tag;\nk_old = floor(packed * 0.000244140625) + 1;\nsince = packed - 4096 * (k_old - 1);\n\nweight = nearest(in3, norm).x;\ng_map = nearest(in3, norm).y;\ninside = g_map > 7.5;\nk_map = switch(inside, g_map - 8, g_map);\n\n// the first pass to see a new clock count owes the difference, at most four\nold_clock = floor(stamp * 0.125);\nowed_old = stamp - 8 * old_clock;\nowed = switch(old_clock != clock_now, min(sp_mod(clock_now - old_clock, 1048576), 4), owed_old);\nrun = owed > 0.5 && !fresh;\ngen_now = sp_mod(clock_now - owed + 1, 1048576);\ngen_mod = sp_mod(gen_now, 4091);\n\n// drops\nrain = 64 * rain_knob * rain_knob * rain_knob;\nr_drop = sp_rand(xi, yi, gen_now, num, 1);\nmx = floor(n * 0.5);\nmy = floor(rows * 0.5);\nreach = spread_amt * sqrt(n * n + rows * rows) * 0.5;\nreach2 = reach * reach + 0.25;\neverywhere = spread_amt > 0.999;\narea = switch(everywhere, n * rows, max(sp_area(reach, reach2, n, rows, mx, my), 1));\nlanding = everywhere || (xi - mx) * (xi - mx) + (yi - my) * (yi - my) <= reach2;\nshare = rain / area * weight;\nwhole = floor(share);\ndrop = switch(landing, whole + switch(r_drop < share - whole, 1, 0), 0);\n\n// topple\ngiven = switch(inside, floor((grains + 0.5) / (4 * k_old)) * k_old, 0);\ngot = sp_give(xi - 1, yi, n, rows, gen_mod, 1, 0) + sp_give(xi + 1, yi, n, rows, gen_mod, -1, 0)\n    + sp_give(xi, yi - 1, n, rows, gen_mod, 0, 1) + sp_give(xi, yi + 1, n, rows, gen_mod, 0, -1);\nchance = floor(0.1 * leak_amt * leak_amt * 4096 + 0.5);    // in 4096ths\nlost = sp_part(got, chance, 4096, sp_dither(xi, yi, gen_mod, 911, 2713, 3329));\nlive = run && inside;\ngrains_next = switch(live, grains - 4 * given + got - lost + drop, grains);\naged = switch(given > 0.5, 1, switch(since > 0.5, min(since + 1, 4095), 0));\nsince_next = switch(live, aged, since);\n\n// a new lump size scales the sand, running or not; a masked cell waits until it is uncovered\nk_next = switch(inside, k_map, k_old);\nwhole_k = floor((grains_next + 0.5) / k_old);    // split so nothing passes 2^24 on a large pile\nrest_k = grains_next - whole_k * k_old;\nscaled = whole_k * k_next + floor((2 * rest_k * k_next + k_old + 0.5) / (2 * k_old));\ngrains_next = switch(k_next != k_old, scaled, grains_next);\n\n// a cell that toppled and has since faded below one gray step (the view's 1 - 0.1 x decay^2 per generation) starts\n// over, once: it then counts as never toppled\nlife = floor(55.4 / max(decay_amt * decay_amt, 0.000001));\nspent = live && decay_amt > 0 && since_next > 0.5 && since_next - 1 >= life;\ngrains_next = switch(spent, sp_start(sp_rand(xi, yi, gen_now, num, 0), start_sel) * k_next, grains_next);\nsince_next = switch(spent, 0, since_next);\n\n// reset\nstart = sp_start(sp_rand(xi, yi, 0, num, 0), start_sel) * k_map;\ngrains_next = switch(fresh, start, grains_next);\npacked_next = since_next + 4096 * (k_next - 1);\npacked_next = switch(fresh, 4096 * (k_map - 1), packed_next);\nowed_next = switch(run, owed - 1, 0);\n\nout1 = vec(grains_next, packed_next, 8 * clock_now + owed_next, reset_tag);\n",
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
						1560.0,
						898.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_sp_s2 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_sp_s2"
				}
			},
			{
				"box": {
					"id": "obj-57",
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
									"code": "// f_sandpile step: the sand, float32, one texel per cell (.specify/stable/f_sandpile/plan.md). The patcher runs four of\n// these in a row each frame; each applies one generation if one is still owed, and copies otherwise.\n// in1 = the `r draw` bang (not read), in2 = the state before this pass (cold), in3 = the maps (cold).\n//   state R = grains in the cell, a whole number\n//   state G = generations since the cell last toppled (1 just now, 0 never) + 4096 x (lump size - 1)\n//   state B = 8 x the clock count, plus the generations still owed\n//   state A = the last reset count applied, plus 2 (a fresh texture reads 0 or 1, so it can never match)\n//   maps  R = rain weight, G = lump size k + 8 inside the mask, B A = wind x y, -1 to 1\n// One generation: a cell holding 4k grains or more gives k to each side per 4k. Wind moves some of them from the\n// upwind side to the downwind side. Beyond the edges and outside the mask is nothing.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nsp_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nsp_cube(h) {\n    return sp_mod(sp_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nsp_chain(p, q, t, salt, num) {\n    h = sp_cube(sp_mod(p + salt, 4091));\n    h = sp_cube(sp_mod(h + q + 1709, 4091));\n    h = sp_cube(sp_mod(h + sp_mod(t, 4091) + num, 4091));\n    h = sp_cube(sp_mod(h + floor(t / 4091) + 2939, 4091));\n    return sp_cube(sp_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, generation, reset count and stream (0 start, 1 drop). The high digit is the sum of\n// both chains: one chain alone visits each value once per 4091 generations, which spaces rare drops evenly\nsp_rand(x, y, t, num, stream) {\n    salt = sp_mod(stream * 1367 + 577, 4091);\n    num_mod = sp_mod(sp_mod(num, 4091) * 911, 4091);\n    h1 = sp_chain(x, y, t, salt, num_mod);\n    h2 = sp_chain(y, x, t, sp_mod(salt + 2053, 4091), num_mod);\n    return (sp_mod(h1 + h2, 4091) * 4091 + h2) / 16736281;\n}\n\n// a fixed share per cell and generation that a neighbor can work out from the indices alone\nsp_dither(x, y, gen_mod, a, b, c) {\n    return sp_mod(sp_mod(x * a, 4091) + sp_mod(y * b, 4091) + sp_mod(gen_mod * c, 4091), 4091) / 4091;\n}\n\n// floor(count x share / unit + d) for whole count and share. Split so every product stays exact: the GPU rounds a\n// fused multiply-add differently once count x share passes 2^24\nsp_part(count, share, unit, d) {\n    high = floor(count / unit);\n    low = count - high * unit;\n    return high * share + floor(low * share / unit + d);\n}\n\n// the part of a circle of radius r beyond a straight edge d from its center\nsp_seg(d, r) {\n    return switch(r > d, r * r * acos(min(d / r, 1)) - d * sqrt(max(r * r - d * d, 0)), 0);\n}\n\n// cells the drop circle covers, to share the rain among them: counted row by row while it is small, then from the\n// area of the circle cut off by the grid\nsp_area(r, r2, n, rows, mx, my) {\n    cells_in = 0;\n    row_reach = 0;\n    for (dy = -12; dy <= 12; dy += 1) {\n        row_reach = floor(sqrt(max(r2 - dy * dy, 0)));\n        cells_in = cells_in + switch(dy * dy <= r2 && my + dy >= 0 && my + dy < rows, min(n - 1, mx + row_reach) - max(0, mx - row_reach) + 1, 0);\n    }\n    smooth_area = 3.14159265359 * r * r - 2 * sp_seg(n * 0.5, r) - 2 * sp_seg(rows * 0.5, r);\n    return switch(r <= 12, cells_in, smooth_area);\n}\n\n// the sand a cell starts with, from its random number and the Start choice: random heights of 1 to 3 lumps averaging\n// 2.3 (the level a running pile settles near), nothing, or level at 2 or 3\nsp_start(r, sel) {\n    heights = switch(r < 0.2, 1, switch(r < 0.5, 2, 3));\n    return switch(sel > 1.5, floor(sel + 0.5), switch(sel > 0.5, 0, heights));\n}\n\n// grains cell (cx, cy) sends toward its neighbor in direction (sx, sy), one of them 0 and the other -1 or 1\nsp_give(cx, cy, n, rows, gen_mod, sx, sy) {\n    out_x = cx < 0 || cx >= n;\n    out_y = cy < 0 || cy >= rows;\n    uv = vec((cx + 0.5) / n, (cy + 0.5) / rows);\n    z = nearest(in2, uv).x;\n    packed = nearest(in2, uv).y;\n    k = floor(packed * 0.000244140625) + 1;\n    inside = nearest(in3, uv).y > 7.5;\n    tp = switch(inside && !(out_x || out_y), floor((z + 0.5) / (4 * k)) * k, 0);\n    across = sx * sx;\n    w = switch(across > 0.5, nearest(in3, uv).z, nearest(in3, uv).w);\n    d = switch(across > 0.5, sp_dither(cx, cy, gen_mod, 1619, 3011, 2531), sp_dither(cx, cy, gen_mod, 2087, 1213, 1747));\n    m = min(sp_part(tp, floor(abs(w) * 1024 + 0.5), 1024, d), tp);\n    m = switch(w < 0, 0 - m, m);\n    return tp + (sx + sy) * m;\n}\n\nParam rain_knob(0.4);   // grains per generation over the whole grid = 64 x knob^3\nParam spread_amt(1);    // where grains land: 0 = the middle cell, 1 = the whole grid, between = a circle\nParam decay_amt(0);     // above 0, a cell the view has faded out starts over\nParam start_sel(0);     // at a reset or start over: 0 = random heights, 1 = empty, 2 and 3 = level at that height\nParam leak_amt(0);      // each moving grain is lost with chance 0.1 x leak^2\nParam cells(256);\nParam tick(0);          // whole generations so far, 0 .. 1048575, from the patcher's clock\nParam reset_num(1);     // 1 at load, so a fresh state seeds itself\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nclock_now = floor(tick + 0.5);\nnum = floor(reset_num + 0.5);\nreset_tag = num + 2;\n\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\ngrains = nearest(in2, norm).x;\npacked = nearest(in2, norm).y;\nstamp = nearest(in2, norm).z;\nfresh = nearest(in2, norm).w != reset_tag;\nk_old = floor(packed * 0.000244140625) + 1;\nsince = packed - 4096 * (k_old - 1);\n\nweight = nearest(in3, norm).x;\ng_map = nearest(in3, norm).y;\ninside = g_map > 7.5;\nk_map = switch(inside, g_map - 8, g_map);\n\n// the first pass to see a new clock count owes the difference, at most four\nold_clock = floor(stamp * 0.125);\nowed_old = stamp - 8 * old_clock;\nowed = switch(old_clock != clock_now, min(sp_mod(clock_now - old_clock, 1048576), 4), owed_old);\nrun = owed > 0.5 && !fresh;\ngen_now = sp_mod(clock_now - owed + 1, 1048576);\ngen_mod = sp_mod(gen_now, 4091);\n\n// drops\nrain = 64 * rain_knob * rain_knob * rain_knob;\nr_drop = sp_rand(xi, yi, gen_now, num, 1);\nmx = floor(n * 0.5);\nmy = floor(rows * 0.5);\nreach = spread_amt * sqrt(n * n + rows * rows) * 0.5;\nreach2 = reach * reach + 0.25;\neverywhere = spread_amt > 0.999;\narea = switch(everywhere, n * rows, max(sp_area(reach, reach2, n, rows, mx, my), 1));\nlanding = everywhere || (xi - mx) * (xi - mx) + (yi - my) * (yi - my) <= reach2;\nshare = rain / area * weight;\nwhole = floor(share);\ndrop = switch(landing, whole + switch(r_drop < share - whole, 1, 0), 0);\n\n// topple\ngiven = switch(inside, floor((grains + 0.5) / (4 * k_old)) * k_old, 0);\ngot = sp_give(xi - 1, yi, n, rows, gen_mod, 1, 0) + sp_give(xi + 1, yi, n, rows, gen_mod, -1, 0)\n    + sp_give(xi, yi - 1, n, rows, gen_mod, 0, 1) + sp_give(xi, yi + 1, n, rows, gen_mod, 0, -1);\nchance = floor(0.1 * leak_amt * leak_amt * 4096 + 0.5);    // in 4096ths\nlost = sp_part(got, chance, 4096, sp_dither(xi, yi, gen_mod, 911, 2713, 3329));\nlive = run && inside;\ngrains_next = switch(live, grains - 4 * given + got - lost + drop, grains);\naged = switch(given > 0.5, 1, switch(since > 0.5, min(since + 1, 4095), 0));\nsince_next = switch(live, aged, since);\n\n// a new lump size scales the sand, running or not; a masked cell waits until it is uncovered\nk_next = switch(inside, k_map, k_old);\nwhole_k = floor((grains_next + 0.5) / k_old);    // split so nothing passes 2^24 on a large pile\nrest_k = grains_next - whole_k * k_old;\nscaled = whole_k * k_next + floor((2 * rest_k * k_next + k_old + 0.5) / (2 * k_old));\ngrains_next = switch(k_next != k_old, scaled, grains_next);\n\n// a cell that toppled and has since faded below one gray step (the view's 1 - 0.1 x decay^2 per generation) starts\n// over, once: it then counts as never toppled\nlife = floor(55.4 / max(decay_amt * decay_amt, 0.000001));\nspent = live && decay_amt > 0 && since_next > 0.5 && since_next - 1 >= life;\ngrains_next = switch(spent, sp_start(sp_rand(xi, yi, gen_now, num, 0), start_sel) * k_next, grains_next);\nsince_next = switch(spent, 0, since_next);\n\n// reset\nstart = sp_start(sp_rand(xi, yi, 0, num, 0), start_sel) * k_map;\ngrains_next = switch(fresh, start, grains_next);\npacked_next = since_next + 4096 * (k_next - 1);\npacked_next = switch(fresh, 4096 * (k_map - 1), packed_next);\nowed_next = switch(run, owed - 1, 0);\n\nout1 = vec(grains_next, packed_next, 8 * clock_now + owed_next, reset_tag);\n",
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
						1560.0,
						1008.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_sp_s3 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_sp_s3"
				}
			},
			{
				"box": {
					"id": "obj-58",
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
									"code": "// f_sandpile step: the sand, float32, one texel per cell (.specify/stable/f_sandpile/plan.md). The patcher runs four of\n// these in a row each frame; each applies one generation if one is still owed, and copies otherwise.\n// in1 = the `r draw` bang (not read), in2 = the state before this pass (cold), in3 = the maps (cold).\n//   state R = grains in the cell, a whole number\n//   state G = generations since the cell last toppled (1 just now, 0 never) + 4096 x (lump size - 1)\n//   state B = 8 x the clock count, plus the generations still owed\n//   state A = the last reset count applied, plus 2 (a fresh texture reads 0 or 1, so it can never match)\n//   maps  R = rain weight, G = lump size k + 8 inside the mask, B A = wind x y, -1 to 1\n// One generation: a cell holding 4k grains or more gives k to each side per 4k. Wind moves some of them from the\n// upwind side to the downwind side. Beyond the edges and outside the mask is nothing.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nsp_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nsp_cube(h) {\n    return sp_mod(sp_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nsp_chain(p, q, t, salt, num) {\n    h = sp_cube(sp_mod(p + salt, 4091));\n    h = sp_cube(sp_mod(h + q + 1709, 4091));\n    h = sp_cube(sp_mod(h + sp_mod(t, 4091) + num, 4091));\n    h = sp_cube(sp_mod(h + floor(t / 4091) + 2939, 4091));\n    return sp_cube(sp_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, generation, reset count and stream (0 start, 1 drop). The high digit is the sum of\n// both chains: one chain alone visits each value once per 4091 generations, which spaces rare drops evenly\nsp_rand(x, y, t, num, stream) {\n    salt = sp_mod(stream * 1367 + 577, 4091);\n    num_mod = sp_mod(sp_mod(num, 4091) * 911, 4091);\n    h1 = sp_chain(x, y, t, salt, num_mod);\n    h2 = sp_chain(y, x, t, sp_mod(salt + 2053, 4091), num_mod);\n    return (sp_mod(h1 + h2, 4091) * 4091 + h2) / 16736281;\n}\n\n// a fixed share per cell and generation that a neighbor can work out from the indices alone\nsp_dither(x, y, gen_mod, a, b, c) {\n    return sp_mod(sp_mod(x * a, 4091) + sp_mod(y * b, 4091) + sp_mod(gen_mod * c, 4091), 4091) / 4091;\n}\n\n// floor(count x share / unit + d) for whole count and share. Split so every product stays exact: the GPU rounds a\n// fused multiply-add differently once count x share passes 2^24\nsp_part(count, share, unit, d) {\n    high = floor(count / unit);\n    low = count - high * unit;\n    return high * share + floor(low * share / unit + d);\n}\n\n// the part of a circle of radius r beyond a straight edge d from its center\nsp_seg(d, r) {\n    return switch(r > d, r * r * acos(min(d / r, 1)) - d * sqrt(max(r * r - d * d, 0)), 0);\n}\n\n// cells the drop circle covers, to share the rain among them: counted row by row while it is small, then from the\n// area of the circle cut off by the grid\nsp_area(r, r2, n, rows, mx, my) {\n    cells_in = 0;\n    row_reach = 0;\n    for (dy = -12; dy <= 12; dy += 1) {\n        row_reach = floor(sqrt(max(r2 - dy * dy, 0)));\n        cells_in = cells_in + switch(dy * dy <= r2 && my + dy >= 0 && my + dy < rows, min(n - 1, mx + row_reach) - max(0, mx - row_reach) + 1, 0);\n    }\n    smooth_area = 3.14159265359 * r * r - 2 * sp_seg(n * 0.5, r) - 2 * sp_seg(rows * 0.5, r);\n    return switch(r <= 12, cells_in, smooth_area);\n}\n\n// the sand a cell starts with, from its random number and the Start choice: random heights of 1 to 3 lumps averaging\n// 2.3 (the level a running pile settles near), nothing, or level at 2 or 3\nsp_start(r, sel) {\n    heights = switch(r < 0.2, 1, switch(r < 0.5, 2, 3));\n    return switch(sel > 1.5, floor(sel + 0.5), switch(sel > 0.5, 0, heights));\n}\n\n// grains cell (cx, cy) sends toward its neighbor in direction (sx, sy), one of them 0 and the other -1 or 1\nsp_give(cx, cy, n, rows, gen_mod, sx, sy) {\n    out_x = cx < 0 || cx >= n;\n    out_y = cy < 0 || cy >= rows;\n    uv = vec((cx + 0.5) / n, (cy + 0.5) / rows);\n    z = nearest(in2, uv).x;\n    packed = nearest(in2, uv).y;\n    k = floor(packed * 0.000244140625) + 1;\n    inside = nearest(in3, uv).y > 7.5;\n    tp = switch(inside && !(out_x || out_y), floor((z + 0.5) / (4 * k)) * k, 0);\n    across = sx * sx;\n    w = switch(across > 0.5, nearest(in3, uv).z, nearest(in3, uv).w);\n    d = switch(across > 0.5, sp_dither(cx, cy, gen_mod, 1619, 3011, 2531), sp_dither(cx, cy, gen_mod, 2087, 1213, 1747));\n    m = min(sp_part(tp, floor(abs(w) * 1024 + 0.5), 1024, d), tp);\n    m = switch(w < 0, 0 - m, m);\n    return tp + (sx + sy) * m;\n}\n\nParam rain_knob(0.4);   // grains per generation over the whole grid = 64 x knob^3\nParam spread_amt(1);    // where grains land: 0 = the middle cell, 1 = the whole grid, between = a circle\nParam decay_amt(0);     // above 0, a cell the view has faded out starts over\nParam start_sel(0);     // at a reset or start over: 0 = random heights, 1 = empty, 2 and 3 = level at that height\nParam leak_amt(0);      // each moving grain is lost with chance 0.1 x leak^2\nParam cells(256);\nParam tick(0);          // whole generations so far, 0 .. 1048575, from the patcher's clock\nParam reset_num(1);     // 1 at load, so a fresh state seeds itself\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nclock_now = floor(tick + 0.5);\nnum = floor(reset_num + 0.5);\nreset_tag = num + 2;\n\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\ngrains = nearest(in2, norm).x;\npacked = nearest(in2, norm).y;\nstamp = nearest(in2, norm).z;\nfresh = nearest(in2, norm).w != reset_tag;\nk_old = floor(packed * 0.000244140625) + 1;\nsince = packed - 4096 * (k_old - 1);\n\nweight = nearest(in3, norm).x;\ng_map = nearest(in3, norm).y;\ninside = g_map > 7.5;\nk_map = switch(inside, g_map - 8, g_map);\n\n// the first pass to see a new clock count owes the difference, at most four\nold_clock = floor(stamp * 0.125);\nowed_old = stamp - 8 * old_clock;\nowed = switch(old_clock != clock_now, min(sp_mod(clock_now - old_clock, 1048576), 4), owed_old);\nrun = owed > 0.5 && !fresh;\ngen_now = sp_mod(clock_now - owed + 1, 1048576);\ngen_mod = sp_mod(gen_now, 4091);\n\n// drops\nrain = 64 * rain_knob * rain_knob * rain_knob;\nr_drop = sp_rand(xi, yi, gen_now, num, 1);\nmx = floor(n * 0.5);\nmy = floor(rows * 0.5);\nreach = spread_amt * sqrt(n * n + rows * rows) * 0.5;\nreach2 = reach * reach + 0.25;\neverywhere = spread_amt > 0.999;\narea = switch(everywhere, n * rows, max(sp_area(reach, reach2, n, rows, mx, my), 1));\nlanding = everywhere || (xi - mx) * (xi - mx) + (yi - my) * (yi - my) <= reach2;\nshare = rain / area * weight;\nwhole = floor(share);\ndrop = switch(landing, whole + switch(r_drop < share - whole, 1, 0), 0);\n\n// topple\ngiven = switch(inside, floor((grains + 0.5) / (4 * k_old)) * k_old, 0);\ngot = sp_give(xi - 1, yi, n, rows, gen_mod, 1, 0) + sp_give(xi + 1, yi, n, rows, gen_mod, -1, 0)\n    + sp_give(xi, yi - 1, n, rows, gen_mod, 0, 1) + sp_give(xi, yi + 1, n, rows, gen_mod, 0, -1);\nchance = floor(0.1 * leak_amt * leak_amt * 4096 + 0.5);    // in 4096ths\nlost = sp_part(got, chance, 4096, sp_dither(xi, yi, gen_mod, 911, 2713, 3329));\nlive = run && inside;\ngrains_next = switch(live, grains - 4 * given + got - lost + drop, grains);\naged = switch(given > 0.5, 1, switch(since > 0.5, min(since + 1, 4095), 0));\nsince_next = switch(live, aged, since);\n\n// a new lump size scales the sand, running or not; a masked cell waits until it is uncovered\nk_next = switch(inside, k_map, k_old);\nwhole_k = floor((grains_next + 0.5) / k_old);    // split so nothing passes 2^24 on a large pile\nrest_k = grains_next - whole_k * k_old;\nscaled = whole_k * k_next + floor((2 * rest_k * k_next + k_old + 0.5) / (2 * k_old));\ngrains_next = switch(k_next != k_old, scaled, grains_next);\n\n// a cell that toppled and has since faded below one gray step (the view's 1 - 0.1 x decay^2 per generation) starts\n// over, once: it then counts as never toppled\nlife = floor(55.4 / max(decay_amt * decay_amt, 0.000001));\nspent = live && decay_amt > 0 && since_next > 0.5 && since_next - 1 >= life;\ngrains_next = switch(spent, sp_start(sp_rand(xi, yi, gen_now, num, 0), start_sel) * k_next, grains_next);\nsince_next = switch(spent, 0, since_next);\n\n// reset\nstart = sp_start(sp_rand(xi, yi, 0, num, 0), start_sel) * k_map;\ngrains_next = switch(fresh, start, grains_next);\npacked_next = since_next + 4096 * (k_next - 1);\npacked_next = switch(fresh, 4096 * (k_map - 1), packed_next);\nowed_next = switch(run, owed - 1, 0);\n\nout1 = vec(grains_next, packed_next, 8 * clock_now + owed_next, reset_tag);\n",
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
						1560.0,
						1118.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_sp_s4 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_sp_s4"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 3,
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
									"code": "// f_sandpile view: square cells at the render size, the grid's first row at the top. in1 = the `r draw` bang (not\n// read), in2 = the last step pass's state, in3 = the maps. out1 = grain heights, out2 = topplings. Cells outside the\n// mask are black. Bypass blacks this stage only.\nParam cells(256);\nParam trail_keep(0.9);    // out2: share of the trail left per generation since the cell toppled\nParam decay_amt(0);       // out1: quiet cells fade; each generation takes 0.1 x decay^2 of what is left\nParam width(256);\nParam height(256);\nParam bypass_gate(0);\nParam depth_amt(0.5);\nParam src_thr(0);         // 1 = a threshold image is patched\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\n\n// square cells, in integer arithmetic so a pixel center on a cell edge cannot round either way\npx = floor(norm.x * w);\npy = floor(norm.y * h);\nxi = floor(((2 * px + 1) * n + 0.5) / (2 * w));\nyi = floor(((2 * py + 1) * n + 0.5) / (2 * w));\nshown = bypass_gate < 0.5 && nearest(in3, vec((xi + 0.5) / n, (yi + 0.5) / rows)).y > 7.5;\n\ngrains = nearest(in2, vec((xi + 0.5) / n, (yi + 0.5) / rows)).x;\npacked = nearest(in2, vec((xi + 0.5) / n, (yi + 0.5) / rows)).y;\nsince = packed - 4096 * floor(packed * 0.000244140625);\n// the grays run up to the fullest stable cell in force: 3 grains, or 4k - 1 with a threshold image\ntop = 4 * switch(src_thr > 0.5, 1 + floor(2 * depth_amt + 0.5), 1) - 1;\nv = switch(shown, min(grains, top) / top, 0);\n// a cell that has never toppled counts as quiet the longest\nquiet = switch(since > 0.5, since - 1, 4095);\nv = v * pow(1 - 0.1 * decay_amt * decay_amt, quiet);\n// pow(0, 0) is undefined on the GPU\ntr = switch(since > 0.5, pow(max(trail_keep, 0.000000001), since - 1), 0);\ntr = switch(shown, tr, 0);\nout1 = vec(v, v, v, 1);\nout2 = vec(tr, tr, tr, 1);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 3,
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
						1560.0,
						1288.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_sp_view @adapt 0 @dim 256 256 @type char",
					"varname": "#0_sp_view"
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
						2276.0999687695157,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "sp_autopattr"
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
						2056.0999687695157,
						260.0,
						190.0,
						212.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						149.0,
						251.0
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
						2276.0999687695157,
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
					"text": "Sandpile"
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
						2276.0999687695157,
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
						2288.0999687695157,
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
						2276.0999687695157,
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
						138.6,
						22.0
					],
					"text": "prepend param src_map"
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "threshold image (brighter topples in larger lumps)",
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
					"comment": "mask texture (dark is outside the pile)",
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
					"comment": "vecfield: the wind",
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
					"text": "prepend param src_thr"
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
					"text": "prepend param src_mask"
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
					"text": "prepend param src_wind"
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "What a reset starts from: random, empty, or level sand (branching until rain roughens it). Applies at reset",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_sp_s1::start_sel",
					"parameter_enable": 1,
					"patching_rect": [
						30.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						42.0,
						21.0,
						98.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Random",
								"Empty",
								"Level 2",
								"Level 3"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "start_sel",
							"parameter_mmax": 3.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "start_sel",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "start_sel"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "start_sel",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						748.0,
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
					"attr": "start_sel",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						858.0,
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
					"attr": "start_sel",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						968.0,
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
					"attr": "start_sel",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						1078.0,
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
						6.0,
						19.0,
						36.0,
						18.0
					],
					"text": "Start",
					"textjustification": 0,
					"varname": "lbl_start_sel"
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
					"hint": "Where grains land: 0 the middle cell, 1 the whole grid, between a circle. Rain sets the total",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_sp_s1::spread_amt",
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						120.0,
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
							"parameter_longname": "spread_amt",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "spread_amt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "spread_amt"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "spread_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						748.0,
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
					"attr": "spread_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						858.0,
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
					"attr": "spread_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						968.0,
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
					"attr": "spread_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1078.0,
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
						-5.5,
						102.0,
						50.0,
						18.0
					],
					"text": "Spread",
					"textjustification": 1,
					"varname": "lbl_spread_amt"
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
					"hint": "Grains dropped per generation over the whole grid: 64 x the value cubed. 0.4 is about 4",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_sp_s1::rain_knob",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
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
								0.4
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rain_knob",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "rain_knob",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "rain_knob"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "rain_knob",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						748.0,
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
					"attr": "rain_knob",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						858.0,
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
					"attr": "rain_knob",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						968.0,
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
					"attr": "rain_knob",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1078.0,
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
						-5.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Rain",
					"textjustification": 1,
					"varname": "lbl_rain_knob"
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
					"hint": "Generations per second, at most four per frame. 0 holds",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						376.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						54.0,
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
								60.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "speed",
							"parameter_mmax": 240.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "speed",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "speed"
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
						42.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Speed",
					"textjustification": 1,
					"varname": "lbl_speed"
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
					"hint": "How far the threshold image (inlet 1) raises the lumps: cells hold up to three times as much",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_sp_maps_a::depth_amt",
					"parameter_enable": 1,
					"patching_rect": [
						486.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						102.0,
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
							"parameter_longname": "depth_amt",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "depth_amt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "depth_amt"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "depth_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						528.0,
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
					"attr": "depth_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1248.0,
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
						90.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Depth",
					"textjustification": 1,
					"varname": "lbl_depth_amt"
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
					"hint": "Strength of the patched vecfield: topplings send more grains the way it points. No vecfield, no wind",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_sp_maps_b::wind_amt",
					"parameter_enable": 1,
					"patching_rect": [
						596.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						54.0,
						120.0,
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
							"parameter_longname": "wind_amt",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "wind_amt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "wind_amt"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "wind_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						638.0,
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
						42.5,
						102.0,
						50.0,
						18.0
					],
					"text": "Wind",
					"textjustification": 1,
					"varname": "lbl_wind_amt"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Some moving grains vanish, so avalanches get smaller. 1 loses one in ten",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_sp_s1::leak_amt",
					"parameter_enable": 1,
					"patching_rect": [
						706.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						102.0,
						120.0,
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
							"parameter_longname": "leak_amt",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "leak_amt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "leak_amt"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "leak_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						748.0,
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
					"attr": "leak_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						858.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-711",
					"maxclass": "attrui",
					"attr": "leak_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						968.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-712",
					"maxclass": "attrui",
					"attr": "leak_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1078.0,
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
						90.5,
						102.0,
						50.0,
						18.0
					],
					"text": "Leak",
					"textjustification": 1,
					"varname": "lbl_leak_amt"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Square cells across the width, up to one per render pixel. A change restarts the grid",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_sp_maps_a::cells",
					"parameter_enable": 1,
					"patching_rect": [
						808.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						182.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								256.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "cells",
							"parameter_mmax": 3840.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "cells",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "cells"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						528.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-713",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						638.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-714",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						748.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-715",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						858.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-716",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						968.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-717",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1078.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-718",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1248.0,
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
						-5.5,
						164.0,
						50.0,
						18.0
					],
					"text": "Cells",
					"textjustification": 1,
					"varname": "lbl_cells"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How much of the trail (outlet 1) is left after each generation. 1 never fades",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_sp_view::trail_keep",
					"parameter_enable": 1,
					"patching_rect": [
						918.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						54.0,
						182.0,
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
							"parameter_longname": "trail_keep",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "trail_keep",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "trail_keep"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "trail_keep",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1248.0,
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
						42.5,
						164.0,
						50.0,
						18.0
					],
					"text": "Trail",
					"textjustification": 1,
					"varname": "lbl_trail_keep"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Cells that stop toppling fade out of outlet 0, then start over from the Start choice. 0 is off",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_sp_s1::decay_amt",
					"parameter_enable": 1,
					"patching_rect": [
						1028.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						102.0,
						182.0,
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
							"parameter_longname": "decay_amt",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "decay_amt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "decay_amt"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "decay_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						748.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-719",
					"maxclass": "attrui",
					"attr": "decay_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						858.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-720",
					"maxclass": "attrui",
					"attr": "decay_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						968.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-721",
					"maxclass": "attrui",
					"attr": "decay_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						1078.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-722",
					"maxclass": "attrui",
					"attr": "decay_amt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						1248.0,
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
						90.5,
						164.0,
						50.0,
						18.0
					],
					"text": "Decay",
					"textjustification": 1,
					"varname": "lbl_decay_amt"
				}
			},
			{
				"box": {
					"id": "obj-50",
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
						2276.0999687695157,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						127.0,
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
					"id": "obj-51",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2276.0999687695157,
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
						1510.0,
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
						1510.0,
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
						1540.0,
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
						1510.0,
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
						1540.0,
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
						1570.0,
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
						1570.0,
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
					"id": "obj-raw-9",
					"maxclass": "newobj",
					"text": "r draw",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						50.0,
						1450.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-1",
					"maxclass": "newobj",
					"text": "t b b b b b b",
					"numinlets": 1,
					"numoutlets": 6,
					"outlettype": [
						"bang",
						"bang",
						"bang",
						"bang",
						"bang",
						"bang"
					],
					"patching_rect": [
						50.0,
						1490.0,
						100.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-2",
					"maxclass": "newobj",
					"text": "loadbang",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						50.0,
						1550.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-3",
					"maxclass": "newobj",
					"text": "1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						50.0,
						1590.0,
						30.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-4",
					"maxclass": "newobj",
					"text": "/ 1048576.",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					],
					"patching_rect": [
						140.0,
						1590.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-5",
					"maxclass": "newobj",
					"text": "vs_newTime",
					"numinlets": 3,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						50.0,
						1630.0,
						80.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-6",
					"maxclass": "newobj",
					"text": "zl slice 1",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						50.0,
						1670.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-7",
					"maxclass": "newobj",
					"text": "expr int($f1 * 1048576)",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						50.0,
						1710.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-8",
					"maxclass": "newobj",
					"text": "prepend param tick",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						50.0,
						1750.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-20",
					"maxclass": "button",
					"patching_rect": [
						250.0,
						1510.0,
						24.0,
						24.0
					],
					"presentation": 1,
					"presentation_rect": [
						11.0,
						219.0,
						24.0,
						24.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"varname": "reset_button",
					"hint": "Clear the grid and its trail and start again from the seed",
					"annotation": "Clear the grid and its trail and start again from the seed",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"outlinecolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"blinkcolor": [
						0.95,
						0.65,
						0.3,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-21",
					"maxclass": "comment",
					"patching_rect": [
						280.0,
						1510.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-2.0,
						201.0,
						50.0,
						18.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"text": "Reset",
					"textjustification": 1,
					"varname": "lbl_reset"
				}
			},
			{
				"box": {
					"id": "obj-raw-22",
					"maxclass": "newobj",
					"text": "i 2",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						250.0,
						1570.0,
						30.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-23",
					"maxclass": "newobj",
					"text": "+ 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						290.0,
						1600.0,
						30.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-24",
					"maxclass": "newobj",
					"text": "prepend param reset_num",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						250.0,
						1630.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-40",
					"maxclass": "newobj",
					"text": "expr int($f1 + 0.5)",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						610.0,
						1510.0,
						110.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-41",
					"maxclass": "newobj",
					"text": "change",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"int",
						"int"
					],
					"patching_rect": [
						610.0,
						1540.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-42",
					"maxclass": "newobj",
					"text": "t b",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						610.0,
						1570.0,
						30.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-60",
					"maxclass": "newobj",
					"text": "r dim",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1310.0,
						1510.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-61",
					"maxclass": "newobj",
					"text": "route dim",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1310.0,
						1540.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-62",
					"maxclass": "newobj",
					"text": "unpack 0 0",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"int",
						"int"
					],
					"patching_rect": [
						1310.0,
						1570.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-63",
					"maxclass": "newobj",
					"text": "pak 256 256 256",
					"numinlets": 3,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1310.0,
						1600.0,
						100.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-64",
					"maxclass": "newobj",
					"text": "expr min(max($i1\\, 1)\\, $i2)",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						1310.0,
						1640.0,
						170.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-65",
					"maxclass": "newobj",
					"text": "expr (min(max($i1\\, 1)\\, $i2) * $i3 + $i2 - 1) / $i2",
					"numinlets": 3,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						2212.5999687695157,
						1150.0,
						260.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-66",
					"maxclass": "newobj",
					"text": "pak 256 256",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1310.0,
						1680.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-67",
					"maxclass": "newobj",
					"text": "prepend dim",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1310.0,
						1710.0,
						80.0,
						22.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_map",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						184.0,
						78.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_thr",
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
					"text": "s #0_src_mask",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						430.0,
						154.0,
						84.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_wind",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						154.0,
						84.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2276.0999687695157,
						194.0,
						102.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_start_sel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_spread_amt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_rain_knob",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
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
					"text": "s #0_depth_amt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						486.5,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_wind_amt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						596.5,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_leak_amt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						706.5,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_cells",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_trail_keep",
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
					"text": "s #0_decay_amt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1028.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_width",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						1604.0,
						66.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_height",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						160.0,
						1604.0,
						72.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_tick",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						50.0,
						1784.0,
						60.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reset_num",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						250.0,
						1664.0,
						90.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_map",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						500.0,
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
					"text": "r #0_src_thr",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						500.0,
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
					"text": "r #0_depth_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						500.0,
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
					"text": "r #0_cells",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						500.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						500.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						500.0,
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
					"text": "r #0_src_mask",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						610.0,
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
					"text": "r #0_src_wind",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						610.0,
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
					"text": "r #0_wind_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						610.0,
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
					"text": "r #0_cells",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						610.0,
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
						640.0,
						610.0,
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
						790.0,
						610.0,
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
					"text": "r #0_start_sel",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						720.0,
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
					"text": "r #0_spread_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						720.0,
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
					"text": "r #0_rain_knob",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						720.0,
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
					"text": "r #0_leak_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						720.0,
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
					"text": "r #0_decay_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						720.0,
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
					"text": "r #0_cells",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						720.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						720.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						720.0,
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
					"text": "r #0_tick",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						720.0,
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
					"text": "r #0_reset_num",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						720.0,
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
					"text": "r #0_start_sel",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						830.0,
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
					"text": "r #0_spread_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						830.0,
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
					"text": "r #0_rain_knob",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						830.0,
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
					"text": "r #0_leak_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						830.0,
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
					"text": "r #0_cells",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						830.0,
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
					"text": "r #0_decay_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						830.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						830.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						830.0,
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
					"text": "r #0_tick",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						830.0,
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
					"text": "r #0_reset_num",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						830.0,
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
					"text": "r #0_start_sel",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						940.0,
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
					"text": "r #0_spread_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						940.0,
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
					"text": "r #0_rain_knob",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						940.0,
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
					"text": "r #0_leak_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						940.0,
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
					"text": "r #0_cells",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						940.0,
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
					"text": "r #0_decay_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						940.0,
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
						940.0,
						940.0,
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
						1090.0,
						940.0,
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
					"text": "r #0_tick",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						940.0,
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
					"text": "r #0_reset_num",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						940.0,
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
					"text": "r #0_start_sel",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1050.0,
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
					"text": "r #0_spread_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1050.0,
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
					"text": "r #0_rain_knob",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1050.0,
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
					"text": "r #0_leak_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1050.0,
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
					"text": "r #0_cells",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1050.0,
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
					"text": "r #0_decay_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1050.0,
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
					"maxclass": "newobj",
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1050.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r49"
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
						1050.0,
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
					"maxclass": "newobj",
					"text": "r #0_tick",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						1050.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r51"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_reset_num",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						1050.0,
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
					"text": "r #0_src_thr",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1220.0,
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
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1220.0,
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
					"text": "r #0_trail_keep",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1220.0,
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
					"maxclass": "newobj",
					"text": "r #0_depth_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1220.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r56"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cells",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1220.0,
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
					"maxclass": "newobj",
					"text": "r #0_decay_amt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1220.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r58"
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
						1220.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						1220.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r60"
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
						"obj-52",
						1
					],
					"midpoints": [
						39.5,
						148.0,
						28.0,
						148.0,
						28.0,
						562.0,
						1660.0,
						562.0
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
						"obj-52",
						2
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						562.0,
						1750.5,
						562.0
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
						"obj-53",
						1
					],
					"midpoints": [
						439.5,
						98.0,
						18.0,
						98.0,
						18.0,
						672.0,
						1660.0,
						672.0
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
						"obj-53",
						2
					],
					"midpoints": [
						609.5,
						98.0,
						13.0,
						98.0,
						13.0,
						672.0,
						1750.5,
						672.0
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
						"obj-55",
						2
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
						"obj-56",
						2
					],
					"midpoints": [
						1569.5,
						706.0,
						1776.0,
						706.0,
						1776.0,
						892.0,
						1750.5,
						892.0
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
						"obj-57",
						2
					],
					"midpoints": [
						1569.5,
						709.0,
						1788.0,
						709.0,
						1788.0,
						999.0,
						1750.5,
						999.0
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
						"obj-58",
						2
					],
					"midpoints": [
						1569.5,
						712.0,
						1800.0,
						712.0,
						1800.0,
						1106.0,
						1750.5,
						1106.0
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
						"obj-5",
						2
					],
					"midpoints": [
						1569.5,
						706.0,
						1812.0,
						706.0,
						1812.0,
						1282.0,
						1750.5,
						1282.0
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
						1
					],
					"midpoints": [
						1569.5,
						1259.0,
						1824.0,
						1259.0,
						1824.0,
						779.0,
						1660.0,
						779.0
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
						1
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
						1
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
						1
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
						"obj-54",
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
						"obj-5",
						1
					],
					"midpoints": [
						1569.5,
						1152.0,
						1836.0,
						1152.0,
						1836.0,
						1276.0,
						1660.0,
						1276.0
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
						39.5,
						1538.0,
						8.0,
						1538.0,
						8.0,
						1282.0,
						1569.5,
						1282.0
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
						"obj-raw-9",
						0
					],
					"destination": [
						"obj-raw-1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-1",
						5
					],
					"destination": [
						"obj-52",
						0
					],
					"midpoints": [
						140.5,
						1518.0,
						28.0,
						1518.0,
						28.0,
						562.0,
						1569.5,
						562.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-1",
						4
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						124.3,
						1518.0,
						23.0,
						1518.0,
						23.0,
						782.0,
						1569.5,
						782.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-1",
						3
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						108.1,
						1518.0,
						18.0,
						1518.0,
						18.0,
						892.0,
						1569.5,
						892.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-1",
						2
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						91.9,
						1518.0,
						13.0,
						1518.0,
						13.0,
						1002.0,
						1569.5,
						1002.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-1",
						1
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						75.7,
						1518.0,
						8.0,
						1518.0,
						8.0,
						1112.0,
						1569.5,
						1112.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-1",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						59.5,
						1518.0,
						28.0,
						1518.0,
						28.0,
						1282.0,
						1569.5,
						1282.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						0
					],
					"destination": [
						"obj-raw-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-3",
						0
					],
					"destination": [
						"obj-raw-5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-3",
						0
					],
					"destination": [
						"obj-raw-5",
						1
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
						"obj-raw-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-4",
						0
					],
					"destination": [
						"obj-raw-5",
						2
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-5",
						0
					],
					"destination": [
						"obj-raw-6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-6",
						1
					],
					"destination": [
						"obj-raw-7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-7",
						0
					],
					"destination": [
						"obj-raw-8",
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
						"obj-raw-22",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-20",
						0
					],
					"destination": [
						"obj-raw-22",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-22",
						0
					],
					"destination": [
						"obj-raw-23",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-23",
						0
					],
					"destination": [
						"obj-raw-22",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-22",
						0
					],
					"destination": [
						"obj-raw-24",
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
						"obj-raw-40",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-40",
						0
					],
					"destination": [
						"obj-raw-41",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-41",
						0
					],
					"destination": [
						"obj-raw-42",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-42",
						0
					],
					"destination": [
						"obj-raw-22",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-60",
						0
					],
					"destination": [
						"obj-raw-61",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-61",
						0
					],
					"destination": [
						"obj-raw-62",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-62",
						0
					],
					"destination": [
						"obj-raw-63",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-62",
						1
					],
					"destination": [
						"obj-raw-63",
						2
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-40",
						0
					],
					"destination": [
						"obj-raw-63",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-63",
						0
					],
					"destination": [
						"obj-raw-64",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-63",
						0
					],
					"destination": [
						"obj-raw-65",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-64",
						0
					],
					"destination": [
						"obj-raw-66",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-65",
						0
					],
					"destination": [
						"obj-raw-66",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-66",
						0
					],
					"destination": [
						"obj-raw-67",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-67",
						0
					],
					"destination": [
						"obj-52",
						0
					],
					"midpoints": [
						1319.5,
						1738.0,
						23.0,
						1738.0,
						23.0,
						562.0,
						1569.5,
						562.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-67",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						1319.5,
						1738.0,
						18.0,
						1738.0,
						18.0,
						672.0,
						1569.5,
						672.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-67",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						1319.5,
						1738.0,
						13.0,
						1738.0,
						13.0,
						1222.0,
						1569.5,
						1222.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-67",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						1319.5,
						1738.0,
						8.0,
						1738.0,
						8.0,
						782.0,
						1569.5,
						782.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-67",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						1319.5,
						1738.0,
						28.0,
						1738.0,
						28.0,
						892.0,
						1569.5,
						892.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-67",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						1319.5,
						1738.0,
						23.0,
						1738.0,
						23.0,
						1002.0,
						1569.5,
						1002.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-67",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						1319.5,
						1738.0,
						18.0,
						1738.0,
						18.0,
						1112.0,
						1569.5,
						1112.0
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
						"obj-105",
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
						"obj-108",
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
						"obj-51",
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
						"obj-20",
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
						"obj-23",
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
						"obj-26",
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
						"obj-rd-3",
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
						"obj-rd-4",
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
						"obj-raw-8",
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
						"obj-raw-24",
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
						"rt-r1",
						0
					],
					"destination": [
						"obj-52",
						0
					],
					"midpoints": [
						49.5,
						561.0,
						1569.5,
						561.0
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
						"obj-52",
						0
					],
					"midpoints": [
						199.5,
						561.0,
						1569.5,
						561.0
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
						"obj-52",
						0
					],
					"midpoints": [
						349.5,
						561.0,
						1569.5,
						561.0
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
						"obj-52",
						0
					],
					"midpoints": [
						499.5,
						561.0,
						1569.5,
						561.0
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
						"obj-52",
						0
					],
					"midpoints": [
						649.5,
						561.0,
						1569.5,
						561.0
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
						"obj-52",
						0
					],
					"midpoints": [
						799.5,
						561.0,
						1569.5,
						561.0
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
						"obj-53",
						0
					],
					"midpoints": [
						49.5,
						671.0,
						1569.5,
						671.0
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
						"obj-53",
						0
					],
					"midpoints": [
						199.5,
						671.0,
						1569.5,
						671.0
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
						"obj-53",
						0
					],
					"midpoints": [
						349.5,
						671.0,
						1569.5,
						671.0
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
						"obj-713",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-713",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						499.5,
						671.0,
						1569.5,
						671.0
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
						"obj-53",
						0
					],
					"midpoints": [
						649.5,
						671.0,
						1569.5,
						671.0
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
						"obj-53",
						0
					],
					"midpoints": [
						799.5,
						671.0,
						1569.5,
						671.0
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
						"obj-55",
						0
					],
					"midpoints": [
						49.5,
						781.0,
						1569.5,
						781.0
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
						"obj-55",
						0
					],
					"midpoints": [
						199.5,
						781.0,
						1569.5,
						781.0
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
						"obj-55",
						0
					],
					"midpoints": [
						349.5,
						781.0,
						1569.5,
						781.0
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
						"obj-55",
						0
					],
					"midpoints": [
						499.5,
						781.0,
						1569.5,
						781.0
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
						"obj-55",
						0
					],
					"midpoints": [
						649.5,
						781.0,
						1569.5,
						781.0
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
						"obj-714",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-714",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						799.5,
						781.0,
						1569.5,
						781.0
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
						"obj-55",
						0
					],
					"midpoints": [
						949.5,
						781.0,
						1569.5,
						781.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1099.5,
						781.0,
						1569.5,
						781.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1249.5,
						781.0,
						1569.5,
						781.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1399.5,
						781.0,
						1569.5,
						781.0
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
						"obj-56",
						0
					],
					"midpoints": [
						49.5,
						891.0,
						1569.5,
						891.0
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
						"obj-56",
						0
					],
					"midpoints": [
						199.5,
						891.0,
						1569.5,
						891.0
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
						"obj-56",
						0
					],
					"midpoints": [
						349.5,
						891.0,
						1569.5,
						891.0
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
						"obj-56",
						0
					],
					"midpoints": [
						499.5,
						891.0,
						1569.5,
						891.0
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
						"obj-715",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-715",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						649.5,
						891.0,
						1569.5,
						891.0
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
						"obj-719",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-719",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						799.5,
						891.0,
						1569.5,
						891.0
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
						"obj-56",
						0
					],
					"midpoints": [
						949.5,
						891.0,
						1569.5,
						891.0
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
						"obj-56",
						0
					],
					"midpoints": [
						1099.5,
						891.0,
						1569.5,
						891.0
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
						"obj-56",
						0
					],
					"midpoints": [
						1249.5,
						891.0,
						1569.5,
						891.0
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
						"obj-56",
						0
					],
					"midpoints": [
						1399.5,
						891.0,
						1569.5,
						891.0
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
						"obj-57",
						0
					],
					"midpoints": [
						49.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-57",
						0
					],
					"midpoints": [
						199.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-57",
						0
					],
					"midpoints": [
						349.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-711",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-711",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						499.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-716",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-716",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						649.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-720",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-720",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						799.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-57",
						0
					],
					"midpoints": [
						949.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-57",
						0
					],
					"midpoints": [
						1099.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-57",
						0
					],
					"midpoints": [
						1249.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-57",
						0
					],
					"midpoints": [
						1399.5,
						1001.0,
						1569.5,
						1001.0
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
						"obj-58",
						0
					],
					"midpoints": [
						49.5,
						1111.0,
						1569.5,
						1111.0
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
						"obj-58",
						0
					],
					"midpoints": [
						199.5,
						1111.0,
						1569.5,
						1111.0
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
						"obj-58",
						0
					],
					"midpoints": [
						349.5,
						1111.0,
						1569.5,
						1111.0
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
						"obj-712",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-712",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						499.5,
						1111.0,
						1569.5,
						1111.0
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
						"obj-717",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-717",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						649.5,
						1111.0,
						1569.5,
						1111.0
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
						"obj-721",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-721",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						799.5,
						1111.0,
						1569.5,
						1111.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r49",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						949.5,
						1111.0,
						1569.5,
						1111.0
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
						"obj-58",
						0
					],
					"midpoints": [
						1099.5,
						1111.0,
						1569.5,
						1111.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r51",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						1249.5,
						1111.0,
						1569.5,
						1111.0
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
						"obj-58",
						0
					],
					"midpoints": [
						1399.5,
						1111.0,
						1569.5,
						1111.0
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
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						1281.0,
						1569.5,
						1281.0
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
						"obj-5",
						0
					],
					"midpoints": [
						199.5,
						1281.0,
						1569.5,
						1281.0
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
						349.5,
						1281.0,
						1569.5,
						1281.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r56",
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
						"obj-5",
						0
					],
					"midpoints": [
						499.5,
						1281.0,
						1569.5,
						1281.0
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
						"obj-718",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-718",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						649.5,
						1281.0,
						1569.5,
						1281.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r58",
						0
					],
					"destination": [
						"obj-722",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-722",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						799.5,
						1281.0,
						1569.5,
						1281.0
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
						"obj-5",
						0
					],
					"midpoints": [
						949.5,
						1281.0,
						1569.5,
						1281.0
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
						"obj-5",
						0
					],
					"midpoints": [
						1099.5,
						1281.0,
						1569.5,
						1281.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"start_sel",
				"start_sel",
				0
			],
			"obj-23": [
				"spread_amt",
				"spread_amt",
				0
			],
			"obj-26": [
				"rain_knob",
				"rain_knob",
				0
			],
			"obj-29": [
				"speed",
				"speed",
				0
			],
			"obj-32": [
				"depth_amt",
				"depth_amt",
				0
			],
			"obj-35": [
				"wind_amt",
				"wind_amt",
				0
			],
			"obj-38": [
				"leak_amt",
				"leak_amt",
				0
			],
			"obj-41": [
				"cells",
				"cells",
				0
			],
			"obj-44": [
				"trail_keep",
				"trail_keep",
				0
			],
			"obj-47": [
				"decay_amt",
				"decay_amt",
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