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
					"comment": "vecfield: the field to search / control",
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
					"comment": "marks",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						960.0,
						1292.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "The cores as white soft discs on black (luma; both charges unless Charge says otherwise). Shaped to feed f_vf_stamp as its stamp texture."
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "signed marks",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1030.0,
						1292.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "R = plus marks, G = minus marks, B = 0. Plus is a counterclockwise winding (a +1/2 defect on f_nematic). Not a vecfield."
				}
			},
			{
				"box": {
					"id": "obj-202",
					"maxclass": "outlet",
					"comment": "count",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						1292.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "A float: how many cores the field has, divided by Scale. Not clamped. Read back from the GPU, so a frame late."
				}
			},
			{
				"box": {
					"id": "obj-203",
					"maxclass": "outlet",
					"comment": "went up",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1170.0,
						1292.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "A bang when the count rose since the last frame. Lags the field by a frame or two."
				}
			},
			{
				"box": {
					"id": "obj-204",
					"maxclass": "outlet",
					"comment": "went down",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1240.0,
						1292.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "A bang when the count fell since the last frame."
				}
			},
			{
				"box": {
					"id": "obj-205",
					"maxclass": "outlet",
					"comment": "rate",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1310.0,
						1292.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "A float: how much the count changed since the last frame (absolute, unsmoothed), divided by Scale. Smooth it downstream."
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
					"numoutlets": 5,
					"outlettype": [
						"",
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						557.0,
						22.0
					],
					"text": "route size debounce soft full_scale charge"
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
									"code": "// codebox_detect.gen -- f_singularities stage 1: the detector. Marks the plaquettes whose 2x2 loop winds.\n// Runs at RENDER resolution, so each core is ONE texel here; the next two stages spread it into a disc.\n// Mirror: tests/modules/singularities/singularities_mirror.py detect() (winding_xy, loop order first = 1).\n//\n// Input: inlet 1 = a signed 2-vector field, R,G = 0.5 + 0.5 * (x, y), zero = 0.5: the f_cgl vecfield outlet,\n// the f_nematic packed outlet, or any f_vecfield. It must be at the RENDER size (the f_ solvers' outlets are):\n// the loop steps one render texel, so a smaller input would be read at the wrong pitch.\n// Output: R = 1 where the loop winds +1, G = 1 where it winds -1, B = 0, A = 1.\n//\n// Loop order: this texel, the next column, the next row and column, the next row. That is counterclockwise in\n// array coordinates, the order of nematic_mirror.winding(), so a plus mark is a +1/2 defect on f_nematic (pinned\n// by tests/modules/singularities/test_singularities.py). The spike's scratch codebox walked the opposite order.\n//\n// No atan2 (f_cgl spec D12): the winding is counted as signed crossings of the positive real axis. An edge from\n// a to b counts +1 for a counterclockwise crossing (Im goes from <= 0 to > 0 with a positive cross product), -1 for\n// a clockwise one; half-open on Im, so an exact zero is a convention, not an error. A plaquette that holds an exact\n// zero VECTOR has no defined winding (see .specify/stable/f_singularities/tasks.md, Record).\n// Periodic: neighbor indices wrap. Non-finite components map to 0 (abs(x) < 1e30; NaN == NaN is TRUE on this GPU).\n//\n// Render size. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). Vsynth\n// broadcasts it and the definition's render_dim feeds these two Params; nobody sets them by hand.\n// The function comes first: GenExpr rejects a function definition after any statement, Param declarations included.\nwedge(ar, ai, br, bi) {\n    cr = ar * bi - ai * br;\n    up = (ai <= 0) * (bi > 0) * (cr > 0);\n    dn = (bi <= 0) * (ai > 0) * (cr < 0);\n    return up - dn;\n}\n\nParam width(1920.0);\nParam height(1080.0);\n\nxa = floor(norm.x * width);\nya = floor(norm.y * height);\nxb = wrap(xa + 1, 0, width);\nyb = wrap(ya + 1, 0, height);\nua = (xa + 0.5) / width;\nub = (xb + 0.5) / width;\nva = (ya + 0.5) / height;\nvb = (yb + 0.5) / height;\n\nre_a = (nearest(in1, vec(ua, va)).x - 0.5) * 2;\nim_a = (nearest(in1, vec(ua, va)).y - 0.5) * 2;\nre_b = (nearest(in1, vec(ub, va)).x - 0.5) * 2;\nim_b = (nearest(in1, vec(ub, va)).y - 0.5) * 2;\nre_c = (nearest(in1, vec(ub, vb)).x - 0.5) * 2;\nim_c = (nearest(in1, vec(ub, vb)).y - 0.5) * 2;\nre_d = (nearest(in1, vec(ua, vb)).x - 0.5) * 2;\nim_d = (nearest(in1, vec(ua, vb)).y - 0.5) * 2;\n\nre_a = switch(abs(re_a) < 1e30, re_a, 0);\nim_a = switch(abs(im_a) < 1e30, im_a, 0);\nre_b = switch(abs(re_b) < 1e30, re_b, 0);\nim_b = switch(abs(im_b) < 1e30, im_b, 0);\nre_c = switch(abs(re_c) < 1e30, re_c, 0);\nim_c = switch(abs(im_c) < 1e30, im_c, 0);\nre_d = switch(abs(re_d) < 1e30, re_d, 0);\nim_d = switch(abs(im_d) < 1e30, im_d, 0);\n\nw = wedge(re_a, im_a, re_b, im_b) + wedge(re_b, im_b, re_c, im_c) + wedge(re_c, im_c, re_d, im_d) + wedge(re_d, im_d, re_a, im_a);\n\nout1 = vec(switch(w > 0.5, 1, 0), switch(w < -0.5, 1, 0), 0, 1);\n",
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
						312.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_singularities_stage_detect @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_singularities_stage_detect"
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
									"code": "// codebox_hdist.gen -- f_singularities stage 2: per texel, the smallest horizontal distance to a mark in its own row.\n// Runs at RENDER resolution. Mirror: tests/modules/singularities/singularities_mirror.py hdist() (periodic in x).\n//\n// Input: inlet 1 = the detector's marks (R = plus, G = minus, 0 or 1).\n// Output: R = the smallest |dx| to a PLUS mark within +-radius in this row, G = the same for MINUS marks, B = 0,\n// A = 1. Where there is none the value is radius + 1 (a sentinel that cannot fall inside any disc).\n// radius = ceil(min(size / 100 * height, 16)): the spread is capped at 16 texels each side (plan ADR-2, spec D4), so\n// `size` stops growing the discs past that; the same radius is recomputed in the shade stage from the same Params.\n// Values are small integers held in float32, so every read is exact.\nParam size(1.0);\nParam width(1920.0);\nParam height(1080.0);\n\nsz = min(size / 100 * height, 16);\nrad = ceil(sz);\nn_taps = 2 * rad + 1;\n\nxa = floor(norm.x * width);\nya = floor(norm.y * height);\nva = (ya + 0.5) / height;\n\ndp = rad + 1;\ndm = rad + 1;\nfor (i = 0; i < n_taps; i += 1) {\n    dx = i - rad;\n    xs = wrap(xa + dx, 0, width);\n    us = (xs + 0.5) / width;\n    ax = abs(dx);\n    dp = switch(nearest(in1, vec(us, va)).x > 0.5, min(dp, ax), dp);\n    dm = switch(nearest(in1, vec(us, va)).y > 0.5, min(dm, ax), dm);\n}\n\nout1 = vec(dp, dm, 0, 1);\n",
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
						304.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_singularities_stage_hdist @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_singularities_stage_hdist"
				}
			},
			{
				"box": {
					"id": "obj-51",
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
									"code": "// codebox_shade.gen -- f_singularities stage 3: the exact distance to the nearest mark, the soft disc, the charge filter,\n// the two outlets and the bypass. Runs at RENDER resolution.\n// Mirror: tests/modules/singularities/singularities_mirror.py distance(), coverage() and chain().\n//\n// Input: inlet 1 = the horizontal-distance stage (R = nearest plus mark in this row, G = nearest minus mark).\n// Distance: the minimum over the rows within +-radius of sqrt(hdist^2 + dy^2), which is the exact Euclidean distance\n// to the nearest mark (a two-pass separable distance: exact inside the radius, and anything farther reads beyond it).\n// Disc: coverage 1 inside size * (1 - soft), 0 at and beyond size, a smoothstep between; soft 0 is a hard edge.\n//   size is a percent of the frame height, capped at 16 texels (spec D4).\n// charge: 0 Both, 1 Plus, 2 Minus (a menu; the value arrives as a float).\n// Output 1: the marks, white discs on black (R = G = B = the larger of the two coverages), A = 1: luma, shaped to feed\n// f_vf_stamp. Output 2: the signed marks, R = plus coverage, G = minus coverage, B = 0, A = 1.\n// bypass_gate = 1 gives the neutral on both: (0, 0, 0, 1) (spec D7), through bypass_mode \"param\", never native @bypass.\nParam size(1.0);\nParam soft(0.5);\nParam charge(0);\nParam bypass_gate(0);\nParam width(1920.0);\nParam height(1080.0);\n\nsz = min(size / 100 * height, 16);\nrad = ceil(sz);\nn_taps = 2 * rad + 1;\n\nxa = floor(norm.x * width);\nya = floor(norm.y * height);\nua = (xa + 0.5) / width;\n\nbp = 1000000;\nbm = 1000000;\nfor (i = 0; i < n_taps; i += 1) {\n    dy = i - rad;\n    ys = wrap(ya + dy, 0, height);\n    vs = (ys + 0.5) / height;\n    hp = nearest(in1, vec(ua, vs)).x;\n    hm = nearest(in1, vec(ua, vs)).y;\n    bp = min(bp, hp * hp + dy * dy);\n    bm = min(bm, hm * hm + dy * dy);\n}\ndp = sqrt(bp);\ndm = sqrt(bm);\n\ne0 = sz * (1 - soft);\nband = max(sz - e0, 0.000001);\ntp = clamp((dp - e0) / band, 0, 1);\ntm = clamp((dm - e0) / band, 0, 1);\ncp = 1 - tp * tp * (3 - 2 * tp);\ncm = 1 - tm * tm * (3 - 2 * tm);\n\nch = floor(charge + 0.5);\nuse_p = switch(ch > 1.5, 0, 1);\nuse_m = switch(ch > 0.5 && ch < 1.5, 0, 1);\ncp = cp * use_p;\ncm = cm * use_m;\nmk = max(cp, cm);\nkk = 1 - bypass_gate;\n\nout1 = vec(mk * kk, mk * kk, mk * kk, 1);\nout2 = vec(cp * kk, cm * kk, 0, 1);\n",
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
						960.0,
						780.0,
						304.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_singularities_stage_shade @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_singularities_stage_shade"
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
									"code": "// codebox_sum.gen -- f_singularities count stages s1 to s4: one block-sum reduction stage (the same code in all four).\n// Output texel (ox, oy) is the SUM of the 8 by 8 input block that starts at (8 ox, 8 oy); reads past the input edge\n// count as 0. A sum, never an average, so a count of 0 and 1 marks is an exact integer at any frame size\n// (float32 is exact up to 2^24). Four stages cover frames up to 4096 on a side: 4096 > 512 > 64 > 8 > 1.\n// Mirror: tests/modules/singularities/singularities_count_mirror.py block_sum() with k = 8.\n//\n// Input: inlet 1 = the previous stage. Stage s1 reads the detector (R = plus marks, G = minus marks); every later\n// stage reads R only, because s1 writes G = 0. Reading R + G in every stage lets one file serve all four.\n// Output: R = the block sum, G = 0, B = 0, A = 1.\n//\n// Sizes. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). The patcher turns\n// Vsynth's render-size broadcast into these four Params per stage (in = the previous stage's size, out = this\n// stage's size = ceil(in / 8)) and into the stage's own @dim; nobody sets them by hand. The defaults are the 256 x 256\n// ladder for stage s1 and are replaced on the first size message.\nParam in_w(256.0);\nParam in_h(256.0);\nParam out_w(32.0);\nParam out_h(32.0);\n\nox = floor(norm.x * out_w);\noy = floor(norm.y * out_h);\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n    yy = oy * 8 + j;\n    for (i = 0; i < 8; i += 1) {\n        xx = ox * 8 + i;\n        inside = (xx < in_w) * (yy < in_h);\n        u = (min(xx, in_w - 1) + 0.5) / in_w;\n        v = (min(yy, in_h - 1) + 0.5) / in_h;\n        acc = acc + inside * (nearest(in1, vec(u, v)).x + nearest(in1, vec(u, v)).y);\n    }\n}\nout1 = vec(acc, 0, 0, 1);\n",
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
						280.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_singularities_stage_s1 @adapt 0 @dim 32 32 @type float32",
					"varname": "#0_singularities_stage_s1"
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
									"code": "// codebox_sum.gen -- f_singularities count stages s1 to s4: one block-sum reduction stage (the same code in all four).\n// Output texel (ox, oy) is the SUM of the 8 by 8 input block that starts at (8 ox, 8 oy); reads past the input edge\n// count as 0. A sum, never an average, so a count of 0 and 1 marks is an exact integer at any frame size\n// (float32 is exact up to 2^24). Four stages cover frames up to 4096 on a side: 4096 > 512 > 64 > 8 > 1.\n// Mirror: tests/modules/singularities/singularities_count_mirror.py block_sum() with k = 8.\n//\n// Input: inlet 1 = the previous stage. Stage s1 reads the detector (R = plus marks, G = minus marks); every later\n// stage reads R only, because s1 writes G = 0. Reading R + G in every stage lets one file serve all four.\n// Output: R = the block sum, G = 0, B = 0, A = 1.\n//\n// Sizes. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). The patcher turns\n// Vsynth's render-size broadcast into these four Params per stage (in = the previous stage's size, out = this\n// stage's size = ceil(in / 8)) and into the stage's own @dim; nobody sets them by hand. The defaults are the 256 x 256\n// ladder for stage s1 and are replaced on the first size message.\nParam in_w(256.0);\nParam in_h(256.0);\nParam out_w(32.0);\nParam out_h(32.0);\n\nox = floor(norm.x * out_w);\noy = floor(norm.y * out_h);\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n    yy = oy * 8 + j;\n    for (i = 0; i < 8; i += 1) {\n        xx = ox * 8 + i;\n        inside = (xx < in_w) * (yy < in_h);\n        u = (min(xx, in_w - 1) + 0.5) / in_w;\n        v = (min(yy, in_h - 1) + 0.5) / in_h;\n        acc = acc + inside * (nearest(in1, vec(u, v)).x + nearest(in1, vec(u, v)).y);\n    }\n}\nout1 = vec(acc, 0, 0, 1);\n",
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
						280.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_singularities_stage_s2 @adapt 0 @dim 4 4 @type float32",
					"varname": "#0_singularities_stage_s2"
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
									"code": "// codebox_sum.gen -- f_singularities count stages s1 to s4: one block-sum reduction stage (the same code in all four).\n// Output texel (ox, oy) is the SUM of the 8 by 8 input block that starts at (8 ox, 8 oy); reads past the input edge\n// count as 0. A sum, never an average, so a count of 0 and 1 marks is an exact integer at any frame size\n// (float32 is exact up to 2^24). Four stages cover frames up to 4096 on a side: 4096 > 512 > 64 > 8 > 1.\n// Mirror: tests/modules/singularities/singularities_count_mirror.py block_sum() with k = 8.\n//\n// Input: inlet 1 = the previous stage. Stage s1 reads the detector (R = plus marks, G = minus marks); every later\n// stage reads R only, because s1 writes G = 0. Reading R + G in every stage lets one file serve all four.\n// Output: R = the block sum, G = 0, B = 0, A = 1.\n//\n// Sizes. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). The patcher turns\n// Vsynth's render-size broadcast into these four Params per stage (in = the previous stage's size, out = this\n// stage's size = ceil(in / 8)) and into the stage's own @dim; nobody sets them by hand. The defaults are the 256 x 256\n// ladder for stage s1 and are replaced on the first size message.\nParam in_w(256.0);\nParam in_h(256.0);\nParam out_w(32.0);\nParam out_h(32.0);\n\nox = floor(norm.x * out_w);\noy = floor(norm.y * out_h);\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n    yy = oy * 8 + j;\n    for (i = 0; i < 8; i += 1) {\n        xx = ox * 8 + i;\n        inside = (xx < in_w) * (yy < in_h);\n        u = (min(xx, in_w - 1) + 0.5) / in_w;\n        v = (min(yy, in_h - 1) + 0.5) / in_h;\n        acc = acc + inside * (nearest(in1, vec(u, v)).x + nearest(in1, vec(u, v)).y);\n    }\n}\nout1 = vec(acc, 0, 0, 1);\n",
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
						280.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_singularities_stage_s3 @adapt 0 @dim 1 1 @type float32",
					"varname": "#0_singularities_stage_s3"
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
									"code": "// codebox_sum.gen -- f_singularities count stages s1 to s4: one block-sum reduction stage (the same code in all four).\n// Output texel (ox, oy) is the SUM of the 8 by 8 input block that starts at (8 ox, 8 oy); reads past the input edge\n// count as 0. A sum, never an average, so a count of 0 and 1 marks is an exact integer at any frame size\n// (float32 is exact up to 2^24). Four stages cover frames up to 4096 on a side: 4096 > 512 > 64 > 8 > 1.\n// Mirror: tests/modules/singularities/singularities_count_mirror.py block_sum() with k = 8.\n//\n// Input: inlet 1 = the previous stage. Stage s1 reads the detector (R = plus marks, G = minus marks); every later\n// stage reads R only, because s1 writes G = 0. Reading R + G in every stage lets one file serve all four.\n// Output: R = the block sum, G = 0, B = 0, A = 1.\n//\n// Sizes. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). The patcher turns\n// Vsynth's render-size broadcast into these four Params per stage (in = the previous stage's size, out = this\n// stage's size = ceil(in / 8)) and into the stage's own @dim; nobody sets them by hand. The defaults are the 256 x 256\n// ladder for stage s1 and are replaced on the first size message.\nParam in_w(256.0);\nParam in_h(256.0);\nParam out_w(32.0);\nParam out_h(32.0);\n\nox = floor(norm.x * out_w);\noy = floor(norm.y * out_h);\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n    yy = oy * 8 + j;\n    for (i = 0; i < 8; i += 1) {\n        xx = ox * 8 + i;\n        inside = (xx < in_w) * (yy < in_h);\n        u = (min(xx, in_w - 1) + 0.5) / in_w;\n        v = (min(yy, in_h - 1) + 0.5) / in_h;\n        acc = acc + inside * (nearest(in1, vec(u, v)).x + nearest(in1, vec(u, v)).y);\n    }\n}\nout1 = vec(acc, 0, 0, 1);\n",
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
						280.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_singularities_stage_s4 @adapt 0 @dim 1 1 @type float32",
					"varname": "#0_singularities_stage_s4"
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
									"code": "// codebox_pack.gen -- f_singularities stage pack: a 1 x 1 stage that makes the core count readable as a matrix cell.\n// Input: inlet 1 = the last sum stage (1 x 1, R = the core count, an exact integer; G = B = 0, A = 1).\n// Output: R = G = B = the count, A = 1. The readback (jit.gl.asyncread) reads the cell, and a matrix is ARGB or RGBA\n// depending on who you ask, so every colour plane must carry the count: the js takes plane 1, which is a colour plane\n// in either order. The scaling, the up and down bangs and the rate happen in js (package/javascript/singularities_count.js).\n// Mirror: tests/modules/singularities/singularities_count_mirror.py count().\ncnt = nearest(in1, vec(0.5, 0.5)).x;\ncnt = switch(abs(cnt) < 1e30, cnt, 0);\nout1 = vec(cnt, cnt, cnt, 1);\n",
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
						296.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_singularities_stage_pack @adapt 0 @dim 1 1 @type float32",
					"varname": "#0_singularities_stage_pack"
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
						1753.8570617804182,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "singularities_autopattr"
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
						1533.8570617804182,
						260.0,
						190.0,
						120.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						145.0,
						143.0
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
						1753.8570617804182,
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
					"text": "Singularities"
				}
			},
			{
				"box": {
					"id": "obj-19f",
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
						1753.8570617804182,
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
						1753.8570617804182,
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
					"id": "obj-20",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Mark radius as a percent of the frame height. 0 marks single texels. The spread is capped at 16 texels each side, so on a tall frame the dial stops growing the marks (about 1.5 percent at 1080p).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_singularities_stage_hdist::size",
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
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "size",
							"parameter_mmax": 3.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "size",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "size"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "size",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						520.0,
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
					"attr": "size",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						740.0,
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
						40.0,
						50.0,
						18.0
					],
					"text": "Size",
					"textjustification": 1,
					"varname": "lbl_size"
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
					"hint": "Minimum time between went-up bangs, and between went-down bangs, in milliseconds. 0 bangs on every change. A dropped change is not queued; the count and rate outlets are not debounced.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						62.0,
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
							"parameter_longname": "debounce",
							"parameter_mmax": 1000.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "debounce",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "debounce"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "debounce",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						136.0,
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
						145.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						50.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Debounce",
					"textjustification": 1,
					"varname": "lbl_debounce"
				}
			},
			{
				"box": {
					"id": "obj-26",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Edge softness: the share of the radius used as a smooth falloff. 0 is a hard disc.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_singularities_stage_shade::soft",
					"parameter_enable": 1,
					"patching_rect": [
						258.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						120.0,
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
							"parameter_longname": "soft",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "soft",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "soft"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "soft",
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
						102.0,
						50.0,
						18.0
					],
					"text": "Soft",
					"textjustification": 1,
					"varname": "lbl_soft"
				}
			},
			{
				"box": {
					"id": "obj-29",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "The count that reads as 1 on the count and rate outlets. Not clamped: more cores read above 1.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						368.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						62.0,
						120.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								64.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "full_scale",
							"parameter_mmax": 1000.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "full_scale",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "full_scale"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "full_scale",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						356.0,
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
						365.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						50.5,
						102.0,
						50.0,
						18.0
					],
					"text": "Scale",
					"textjustification": 1,
					"varname": "lbl_full_scale"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Which cores to mark. Plus is a counterclockwise winding (a +1/2 defect on f_nematic), Minus the clockwise ones.",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_singularities_stage_shade::charge",
					"parameter_enable": 1,
					"patching_rect": [
						470.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						48.0,
						21.0,
						70.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Both",
								"Plus",
								"Minus"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "charge",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "charge",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "charge"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "charge",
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
						6.0,
						19.0,
						42.0,
						18.0
					],
					"text": "Charge",
					"textjustification": 0,
					"varname": "lbl_charge"
				}
			},
			{
				"box": {
					"id": "obj-35",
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
						1753.8570617804182,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						123.0,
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
					"id": "obj-36",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1753.8570617804182,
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
						450.0,
						1682.0,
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
						590.0,
						1682.0,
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
						590.0,
						1712.0,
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
						500.0,
						1682.0,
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
						500.0,
						1712.0,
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
						450.0,
						1742.0,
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
						580.0,
						1742.0,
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
					"id": "obj-raw-1",
					"maxclass": "newobj",
					"patching_rect": [
						390.0,
						1382.0,
						50.0,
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
					"id": "obj-raw-2",
					"maxclass": "newobj",
					"patching_rect": [
						390.0,
						1412.0,
						70.0,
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
					"id": "obj-raw-3",
					"maxclass": "newobj",
					"patching_rect": [
						390.0,
						1442.0,
						70.0,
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
					"id": "obj-raw-10",
					"maxclass": "newobj",
					"patching_rect": [
						390.0,
						1512.0,
						110.0,
						22.0
					],
					"text": "expr ($i1 + 7) / 8",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-11",
					"maxclass": "newobj",
					"patching_rect": [
						390.0,
						1542.0,
						110.0,
						22.0
					],
					"text": "expr ($i1 + 7) / 8",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"patching_rect": [
						390.0,
						1572.0,
						110.0,
						22.0
					],
					"text": "expr ($i1 + 7) / 8",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-13",
					"maxclass": "newobj",
					"patching_rect": [
						390.0,
						1602.0,
						110.0,
						22.0
					],
					"text": "expr ($i1 + 7) / 8",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-14",
					"maxclass": "newobj",
					"patching_rect": [
						480.0,
						1512.0,
						110.0,
						22.0
					],
					"text": "expr ($i1 + 7) / 8",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-15",
					"maxclass": "newobj",
					"patching_rect": [
						480.0,
						1542.0,
						110.0,
						22.0
					],
					"text": "expr ($i1 + 7) / 8",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-16",
					"maxclass": "newobj",
					"patching_rect": [
						480.0,
						1572.0,
						110.0,
						22.0
					],
					"text": "expr ($i1 + 7) / 8",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-17",
					"maxclass": "newobj",
					"patching_rect": [
						480.0,
						1602.0,
						110.0,
						22.0
					],
					"text": "expr ($i1 + 7) / 8",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-18",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						1557.0,
						120.0,
						22.0
					],
					"text": "prepend param in_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-19",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						1582.0,
						120.0,
						22.0
					],
					"text": "prepend param in_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-20",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						1607.0,
						120.0,
						22.0
					],
					"text": "prepend param out_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-21",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						1632.0,
						120.0,
						22.0
					],
					"text": "prepend param out_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-22",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						1762.0,
						60.0,
						22.0
					],
					"text": "pack i i",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-23",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						1792.0,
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
					"id": "obj-raw-24",
					"maxclass": "newobj",
					"patching_rect": [
						720.0,
						1507.0,
						120.0,
						22.0
					],
					"text": "prepend param in_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-25",
					"maxclass": "newobj",
					"patching_rect": [
						720.0,
						1532.0,
						120.0,
						22.0
					],
					"text": "prepend param in_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-26",
					"maxclass": "newobj",
					"patching_rect": [
						720.0,
						1557.0,
						120.0,
						22.0
					],
					"text": "prepend param out_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-27",
					"maxclass": "newobj",
					"patching_rect": [
						720.0,
						1582.0,
						120.0,
						22.0
					],
					"text": "prepend param out_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-28",
					"maxclass": "newobj",
					"patching_rect": [
						720.0,
						1762.0,
						60.0,
						22.0
					],
					"text": "pack i i",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-29",
					"maxclass": "newobj",
					"patching_rect": [
						720.0,
						1792.0,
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
					"id": "obj-raw-30",
					"maxclass": "newobj",
					"patching_rect": [
						1623.8570617804182,
						1067.0,
						120.0,
						22.0
					],
					"text": "prepend param in_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-31",
					"maxclass": "newobj",
					"patching_rect": [
						1623.8570617804182,
						892.0,
						120.0,
						22.0
					],
					"text": "prepend param in_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-32",
					"maxclass": "newobj",
					"patching_rect": [
						1623.8570617804182,
						917.0,
						120.0,
						22.0
					],
					"text": "prepend param out_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-33",
					"maxclass": "newobj",
					"patching_rect": [
						1623.8570617804182,
						942.0,
						120.0,
						22.0
					],
					"text": "prepend param out_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-34",
					"maxclass": "newobj",
					"patching_rect": [
						1623.8570617804182,
						1172.0,
						60.0,
						22.0
					],
					"text": "pack i i",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-35",
					"maxclass": "newobj",
					"patching_rect": [
						1623.8570617804182,
						1202.0,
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
					"id": "obj-raw-36",
					"maxclass": "newobj",
					"patching_rect": [
						1753.8570617804182,
						1017.0,
						120.0,
						22.0
					],
					"text": "prepend param in_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-37",
					"maxclass": "newobj",
					"patching_rect": [
						1753.8570617804182,
						1042.0,
						120.0,
						22.0
					],
					"text": "prepend param in_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-38",
					"maxclass": "newobj",
					"patching_rect": [
						1753.8570617804182,
						1067.0,
						120.0,
						22.0
					],
					"text": "prepend param out_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-39",
					"maxclass": "newobj",
					"patching_rect": [
						1753.8570617804182,
						892.0,
						120.0,
						22.0
					],
					"text": "prepend param out_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-40",
					"maxclass": "newobj",
					"patching_rect": [
						1753.8570617804182,
						1172.0,
						60.0,
						22.0
					],
					"text": "pack i i",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-41",
					"maxclass": "newobj",
					"patching_rect": [
						1753.8570617804182,
						1202.0,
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
					"id": "obj-raw-89",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1922.0,
						220.0,
						22.0
					],
					"text": "jit.gl.asyncread vsynth @enable 1",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-90",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1962.0,
						120.0,
						22.0
					],
					"text": "js singularities_count.js",
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"",
						"",
						"",
						""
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
						1753.8570617804182,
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
					"text": "s #0_size",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.5,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_soft",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						258.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_charge",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						470.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_width",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						450.0,
						1776.0,
						66.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_height",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						580.0,
						1776.0,
						72.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_in_w",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590.0,
						1591.0,
						60.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_in_h",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590.0,
						1616.0,
						60.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_out_w",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590.0,
						1641.0,
						66.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_out_h",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590.0,
						1666.0,
						66.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_in_w_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720.0,
						1541.0,
						72.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_in_h_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720.0,
						1566.0,
						72.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_out_w_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720.0,
						1591.0,
						78.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_out_h_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720.0,
						1616.0,
						78.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_in_w_3",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1623.8570617804182,
						1101.0,
						72.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_in_h_3",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1623.8570617804182,
						926.0,
						72.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_out_w_3",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1623.8570617804182,
						951.0,
						78.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_out_h_3",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1623.8570617804182,
						976.0,
						78.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_in_w_4",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1753.8570617804182,
						1051.0,
						72.0,
						22.0
					],
					"id": "rt-s19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_in_h_4",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1753.8570617804182,
						1076.0,
						72.0,
						22.0
					],
					"id": "rt-s20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_out_w_4",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1753.8570617804182,
						1101.0,
						78.0,
						22.0
					],
					"id": "rt-s21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_out_h_4",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1753.8570617804182,
						926.0,
						78.0,
						22.0
					],
					"id": "rt-s22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_width",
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
					"text": "r #0_height",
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
					"text": "r #0_size",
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
						190.0,
						492.0,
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
						340.0,
						492.0,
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
					"text": "r #0_in_w",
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
					"id": "rt-r6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_in_h",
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
					"id": "rt-r7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_out_w",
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
					"id": "rt-r8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_out_h",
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
					"id": "rt-r9"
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
					"id": "rt-r10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_soft",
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
					"id": "rt-r11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_charge",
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
					"id": "rt-r12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_size",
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
					"id": "rt-r13"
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
						712.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						712.0,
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
					"text": "r #0_in_w_2",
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
					"id": "rt-r16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_in_h_2",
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
					"id": "rt-r17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_out_w_2",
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
					"id": "rt-r18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_out_h_2",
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
					"id": "rt-r19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_in_w_3",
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
					"id": "rt-r20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_in_h_3",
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
					"id": "rt-r21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_out_w_3",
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
					"id": "rt-r22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_out_h_3",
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
					"id": "rt-r23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_in_w_4",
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
					"id": "rt-r24"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_in_h_4",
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
					"id": "rt-r25"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_out_w_4",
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
					"id": "rt-r26"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_out_h_4",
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
					"id": "rt-r27"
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
						969.5,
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
						"obj-51",
						0
					],
					"destination": [
						"obj-2",
						0
					],
					"midpoints": [
						969.5,
						808.0,
						1288.0,
						808.0,
						1288.0,
						1286.0,
						969.5,
						1286.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-51",
						1
					],
					"destination": [
						"obj-201",
						0
					],
					"midpoints": [
						1112.0,
						811.0,
						1300.0,
						811.0,
						1300.0,
						1283.0,
						1039.5,
						1283.0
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
						"obj-5",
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
						"obj-50",
						0
					],
					"destination": [
						"obj-51",
						0
					],
					"midpoints": [
						969.5,
						594.0,
						1312.0,
						594.0,
						1312.0,
						768.0,
						969.5,
						768.0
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
						"obj-52",
						0
					],
					"midpoints": [
						969.5,
						478.0,
						1324.0,
						478.0,
						1324.0,
						664.0,
						969.5,
						664.0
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
					],
					"midpoints": [
						969.5,
						701.0,
						1336.0,
						701.0,
						1336.0,
						881.0,
						969.5,
						881.0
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
						"obj-raw-90",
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
						"obj-raw-90",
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
						459.5,
						1710.0,
						23.0,
						1710.0,
						23.0,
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
						"obj-50",
						0
					],
					"midpoints": [
						459.5,
						1710.0,
						18.0,
						1710.0,
						18.0,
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
						"obj-51",
						0
					],
					"midpoints": [
						459.5,
						1710.0,
						13.0,
						1710.0,
						13.0,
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
						"obj-raw-1",
						0
					],
					"destination": [
						"obj-raw-2",
						0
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
						"obj-raw-10",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-10",
						0
					],
					"destination": [
						"obj-raw-11",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-11",
						0
					],
					"destination": [
						"obj-raw-12",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-12",
						0
					],
					"destination": [
						"obj-raw-13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-3",
						1
					],
					"destination": [
						"obj-raw-14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-14",
						0
					],
					"destination": [
						"obj-raw-15",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-15",
						0
					],
					"destination": [
						"obj-raw-16",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-16",
						0
					],
					"destination": [
						"obj-raw-17",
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
						"obj-raw-18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-3",
						1
					],
					"destination": [
						"obj-raw-19",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-10",
						0
					],
					"destination": [
						"obj-raw-20",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-14",
						0
					],
					"destination": [
						"obj-raw-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-10",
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
						"obj-raw-14",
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
						"obj-52",
						0
					],
					"midpoints": [
						599.5,
						1820.0,
						8.0,
						1820.0,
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
						"obj-raw-10",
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
						"obj-raw-14",
						0
					],
					"destination": [
						"obj-raw-25",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-11",
						0
					],
					"destination": [
						"obj-raw-26",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-15",
						0
					],
					"destination": [
						"obj-raw-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-11",
						0
					],
					"destination": [
						"obj-raw-28",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-15",
						0
					],
					"destination": [
						"obj-raw-28",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-28",
						0
					],
					"destination": [
						"obj-raw-29",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-29",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						729.5,
						1820.0,
						28.0,
						1820.0,
						28.0,
						884.0,
						969.5,
						884.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-11",
						0
					],
					"destination": [
						"obj-raw-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-15",
						0
					],
					"destination": [
						"obj-raw-31",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-12",
						0
					],
					"destination": [
						"obj-raw-32",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-16",
						0
					],
					"destination": [
						"obj-raw-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-12",
						0
					],
					"destination": [
						"obj-raw-34",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-16",
						0
					],
					"destination": [
						"obj-raw-34",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-34",
						0
					],
					"destination": [
						"obj-raw-35",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-35",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						1633.3570617804182,
						1230.0,
						23.0,
						1230.0,
						23.0,
						994.0,
						969.5,
						994.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-12",
						0
					],
					"destination": [
						"obj-raw-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-16",
						0
					],
					"destination": [
						"obj-raw-37",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-13",
						0
					],
					"destination": [
						"obj-raw-38",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-17",
						0
					],
					"destination": [
						"obj-raw-39",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-13",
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
						"obj-raw-17",
						0
					],
					"destination": [
						"obj-raw-40",
						1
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
						"obj-55",
						0
					],
					"midpoints": [
						1763.3570617804182,
						1230.0,
						18.0,
						1230.0,
						18.0,
						1104.0,
						969.5,
						1104.0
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
						"obj-raw-89",
						0
					],
					"midpoints": [
						969.5,
						1254.0,
						1348.0,
						1254.0,
						1348.0,
						1910.0,
						39.5,
						1910.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-89",
						0
					],
					"destination": [
						"obj-raw-90",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-90",
						0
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
						"obj-raw-90",
						1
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
						"obj-raw-90",
						2
					],
					"destination": [
						"obj-204",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-90",
						3
					],
					"destination": [
						"obj-205",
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
						"obj-raw-90",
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
						"obj-26",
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
						"obj-32",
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
						"obj-rd-3",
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
						"obj-rd-4",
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
						"obj-raw-18",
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
						"obj-raw-19",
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
						"obj-raw-20",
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
						"obj-raw-21",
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
						"obj-raw-24",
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
						"obj-raw-25",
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
						"obj-raw-26",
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
						"obj-raw-27",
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
						"obj-raw-30",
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
						"obj-raw-31",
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
						"obj-raw-32",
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
						"obj-raw-33",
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
						"obj-raw-36",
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
						"obj-raw-37",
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
						"obj-raw-38",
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
						"obj-raw-39",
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
						"obj-5",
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
						"obj-5",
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
						"obj-50",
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
						"rt-r4",
						0
					],
					"destination": [
						"obj-50",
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
						"rt-r5",
						0
					],
					"destination": [
						"obj-50",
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
						"rt-r6",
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
						"rt-r7",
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
						"rt-r8",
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
						"rt-r9",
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
						"rt-r10",
						0
					],
					"destination": [
						"obj-51",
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
						"obj-51",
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
						"rt-r12",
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
						"obj-51",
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
						"rt-r13",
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
						"obj-51",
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
						"rt-r14",
						0
					],
					"destination": [
						"obj-51",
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
						"rt-r15",
						0
					],
					"destination": [
						"obj-51",
						0
					],
					"midpoints": [
						799.5,
						773.0,
						969.5,
						773.0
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
						"obj-53",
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
						"rt-r17",
						0
					],
					"destination": [
						"obj-53",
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
						"rt-r18",
						0
					],
					"destination": [
						"obj-53",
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
						"rt-r19",
						0
					],
					"destination": [
						"obj-53",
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
						"rt-r20",
						0
					],
					"destination": [
						"obj-54",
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
						"rt-r21",
						0
					],
					"destination": [
						"obj-54",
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
						"rt-r22",
						0
					],
					"destination": [
						"obj-54",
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
						"rt-r23",
						0
					],
					"destination": [
						"obj-54",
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
						"rt-r24",
						0
					],
					"destination": [
						"obj-55",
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
						"rt-r25",
						0
					],
					"destination": [
						"obj-55",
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
						"rt-r26",
						0
					],
					"destination": [
						"obj-55",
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
						"rt-r27",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						499.5,
						1103.0,
						969.5,
						1103.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"size",
				"size",
				0
			],
			"obj-23": [
				"debounce",
				"debounce",
				0
			],
			"obj-26": [
				"soft",
				"soft",
				0
			],
			"obj-29": [
				"full_scale",
				"full_scale",
				0
			],
			"obj-32": [
				"charge",
				"charge",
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