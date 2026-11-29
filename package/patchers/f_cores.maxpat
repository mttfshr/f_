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
					"comment": "marks",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						752.0,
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
						100.0,
						752.0,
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
						170.0,
						752.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "How many cores the field has, divided by Scale: a 1x1 float32 texture (RGB equal), not clamped."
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
						240.0,
						752.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "1 for one frame when the count rose since the last frame, else 0. A 1x1 texture. Lags the field by a frame."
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
						310.0,
						752.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "1 for one frame when the count fell since the last frame, else 0. A 1x1 texture."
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
						380.0,
						752.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "How fast the count is changing, smoothed (Smooth, in ms), divided by Scale: a 1x1 texture."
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
						367.0,
						22.0
					],
					"text": "route size soft charge rate_ms full_scale"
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
									"code": "// codebox_detect.gen -- f_cores stage 1: the detector. Marks the plaquettes whose 2x2 loop winds.\n// Runs at RENDER resolution, so each core is ONE texel here; the next two stages spread it into a disc.\n// Mirror: tests/modules/cores/cores_mirror.py detect() (winding_xy, loop order first = 1).\n//\n// Input: inlet 1 = a signed 2-vector field, R,G = 0.5 + 0.5 * (x, y), zero = 0.5: the f_cgl vecfield outlet,\n// the f_nematic packed outlet, or any f_vecfield. It must be at the RENDER size (the f_ solvers' outlets are):\n// the loop steps one render texel, so a smaller input would be read at the wrong pitch.\n// Output: R = 1 where the loop winds +1, G = 1 where it winds -1, B = 0, A = 1.\n//\n// Loop order: this texel, the next column, the next row and column, the next row. That is counterclockwise in\n// array coordinates, the order of nematic_mirror.winding(), so a plus mark is a +1/2 defect on f_nematic (pinned\n// by tests/modules/cores/test_cores.py). The spike's scratch codebox walked the opposite order.\n//\n// No atan2 (f_cgl spec D12): the winding is counted as signed crossings of the positive real axis. An edge from\n// a to b counts +1 for a counterclockwise crossing (Im goes from <= 0 to > 0 with a positive cross product), -1 for\n// a clockwise one; half-open on Im, so an exact zero is a convention, not an error. A plaquette that holds an exact\n// zero VECTOR has no defined winding (see .specify/stable/f_cores/tasks.md, Record).\n// Periodic: neighbor indices wrap. Non-finite components map to 0 (abs(x) < 1e30; NaN == NaN is TRUE on this GPU).\n//\n// Render size. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). Vsynth\n// broadcasts it and the definition's render_dim feeds these two Params; nobody sets them by hand.\n// The function comes first: GenExpr rejects a function definition after any statement, Param declarations included.\nwedge(ar, ai, br, bi) {\n    cr = ar * bi - ai * br;\n    up = (ai <= 0) * (bi > 0) * (cr > 0);\n    dn = (bi <= 0) * (ai > 0) * (cr < 0);\n    return up - dn;\n}\n\nParam width(1920.0);\nParam height(1080.0);\n\nxa = floor(norm.x * width);\nya = floor(norm.y * height);\nxb = wrap(xa + 1, 0, width);\nyb = wrap(ya + 1, 0, height);\nua = (xa + 0.5) / width;\nub = (xb + 0.5) / width;\nva = (ya + 0.5) / height;\nvb = (yb + 0.5) / height;\n\nre_a = (nearest(in1, vec(ua, va)).x - 0.5) * 2;\nim_a = (nearest(in1, vec(ua, va)).y - 0.5) * 2;\nre_b = (nearest(in1, vec(ub, va)).x - 0.5) * 2;\nim_b = (nearest(in1, vec(ub, va)).y - 0.5) * 2;\nre_c = (nearest(in1, vec(ub, vb)).x - 0.5) * 2;\nim_c = (nearest(in1, vec(ub, vb)).y - 0.5) * 2;\nre_d = (nearest(in1, vec(ua, vb)).x - 0.5) * 2;\nim_d = (nearest(in1, vec(ua, vb)).y - 0.5) * 2;\n\nre_a = switch(abs(re_a) < 1e30, re_a, 0);\nim_a = switch(abs(im_a) < 1e30, im_a, 0);\nre_b = switch(abs(re_b) < 1e30, re_b, 0);\nim_b = switch(abs(im_b) < 1e30, im_b, 0);\nre_c = switch(abs(re_c) < 1e30, re_c, 0);\nim_c = switch(abs(im_c) < 1e30, im_c, 0);\nre_d = switch(abs(re_d) < 1e30, re_d, 0);\nim_d = switch(abs(im_d) < 1e30, im_d, 0);\n\nw = wedge(re_a, im_a, re_b, im_b) + wedge(re_b, im_b, re_c, im_c) + wedge(re_c, im_c, re_d, im_d) + wedge(re_d, im_d, re_a, im_a);\n\nout1 = vec(switch(w > 0.5, 1, 0), switch(w < -0.5, 1, 0), 0, 1);\n",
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
					"text": "jit.gl.pix vsynth @name #0_cores_stage_detect @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_cores_stage_detect"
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
									"code": "// codebox_hdist.gen -- f_cores stage 2: per texel, the smallest horizontal distance to a mark in its own row.\n// Runs at RENDER resolution. Mirror: tests/modules/cores/cores_mirror.py hdist() (periodic in x).\n//\n// Input: inlet 1 = the detector's marks (R = plus, G = minus, 0 or 1).\n// Output: R = the smallest |dx| to a PLUS mark within +-radius in this row, G = the same for MINUS marks, B = 0,\n// A = 1. Where there is none the value is radius + 1 (a sentinel that cannot fall inside any disc).\n// radius = ceil(min(size / 100 * height, 16)): the spread is capped at 16 texels each side (plan ADR-2, spec D4), so\n// `size` stops growing the discs past that; the same radius is recomputed in the shade stage from the same Params.\n// Values are small integers held in float32, so every read is exact.\nParam size(1.0);\nParam width(1920.0);\nParam height(1080.0);\n\nsz = min(size / 100 * height, 16);\nrad = ceil(sz);\nn_taps = 2 * rad + 1;\n\nxa = floor(norm.x * width);\nya = floor(norm.y * height);\nva = (ya + 0.5) / height;\n\ndp = rad + 1;\ndm = rad + 1;\nfor (i = 0; i < n_taps; i += 1) {\n    dx = i - rad;\n    xs = wrap(xa + dx, 0, width);\n    us = (xs + 0.5) / width;\n    ax = abs(dx);\n    dp = switch(nearest(in1, vec(us, va)).x > 0.5, min(dp, ax), dp);\n    dm = switch(nearest(in1, vec(us, va)).y > 0.5, min(dm, ax), dm);\n}\n\nout1 = vec(dp, dm, 0, 1);\n",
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
						240.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_cores_stage_hdist @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_cores_stage_hdist"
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
									"code": "// codebox_shade.gen -- f_cores stage 3: the exact distance to the nearest mark, the soft disc, the charge filter,\n// the two outlets and the bypass. Runs at RENDER resolution.\n// Mirror: tests/modules/cores/cores_mirror.py distance(), coverage() and chain().\n//\n// Input: inlet 1 = the horizontal-distance stage (R = nearest plus mark in this row, G = nearest minus mark).\n// Distance: the minimum over the rows within +-radius of sqrt(hdist^2 + dy^2), which is the exact Euclidean distance\n// to the nearest mark (a two-pass separable distance: exact inside the radius, and anything farther reads beyond it).\n// Disc: coverage 1 inside size * (1 - soft), 0 at and beyond size, a smoothstep between; soft 0 is a hard edge.\n//   size is a percent of the frame height, capped at 16 texels (spec D4).\n// charge: 0 Both, 1 Plus, 2 Minus (a menu; the value arrives as a float).\n// Output 1: the marks, white discs on black (R = G = B = the larger of the two coverages), A = 1: luma, shaped to feed\n// f_vf_stamp. Output 2: the signed marks, R = plus coverage, G = minus coverage, B = 0, A = 1.\n// bypass_gate = 1 gives the neutral on both: (0, 0, 0, 1) (spec D7), through bypass_mode \"param\", never native @bypass.\nParam size(1.0);\nParam soft(0.5);\nParam charge(0);\nParam bypass_gate(0);\nParam width(1920.0);\nParam height(1080.0);\n\nsz = min(size / 100 * height, 16);\nrad = ceil(sz);\nn_taps = 2 * rad + 1;\n\nxa = floor(norm.x * width);\nya = floor(norm.y * height);\nua = (xa + 0.5) / width;\n\nbp = 1000000;\nbm = 1000000;\nfor (i = 0; i < n_taps; i += 1) {\n    dy = i - rad;\n    ys = wrap(ya + dy, 0, height);\n    vs = (ys + 0.5) / height;\n    hp = nearest(in1, vec(ua, vs)).x;\n    hm = nearest(in1, vec(ua, vs)).y;\n    bp = min(bp, hp * hp + dy * dy);\n    bm = min(bm, hm * hm + dy * dy);\n}\ndp = sqrt(bp);\ndm = sqrt(bm);\n\ne0 = sz * (1 - soft);\nband = max(sz - e0, 0.000001);\ntp = clamp((dp - e0) / band, 0, 1);\ntm = clamp((dm - e0) / band, 0, 1);\ncp = 1 - tp * tp * (3 - 2 * tp);\ncm = 1 - tm * tm * (3 - 2 * tm);\n\nch = floor(charge + 0.5);\nuse_p = switch(ch > 1.5, 0, 1);\nuse_m = switch(ch > 0.5 && ch < 1.5, 0, 1);\ncp = cp * use_p;\ncm = cm * use_m;\nmk = max(cp, cm);\nkk = 1 - bypass_gate;\n\nout1 = vec(mk * kk, mk * kk, mk * kk, 1);\nout2 = vec(cp * kk, cm * kk, 0, 1);\n",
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
						30.0,
						480.0,
						240.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_cores_stage_shade @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_cores_stage_shade"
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
									"code": "// codebox_sum.gen -- f_cores count stages s1 to s4: one block-sum reduction stage (the same code in all four).\n// Output texel (ox, oy) is the SUM of the 8 by 8 input block that starts at (8 ox, 8 oy); reads past the input edge\n// count as 0. A sum, never an average, so a count of 0 and 1 marks is an exact integer at any frame size\n// (float32 is exact up to 2^24). Four stages cover frames up to 4096 on a side: 4096 > 512 > 64 > 8 > 1.\n// Mirror: tests/modules/cores_count/cores_count_mirror.py block_sum() with k = 8.\n//\n// Input: inlet 1 = the previous stage. Stage s1 reads the detector (R = plus marks, G = minus marks); every later\n// stage reads R only, because s1 writes G = 0. Reading R + G in every stage lets one file serve all four.\n// Output: R = the block sum, G = 0, B = 0, A = 1.\n//\n// Sizes. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). The patcher turns\n// Vsynth's render-size broadcast into these four Params per stage (in = the previous stage's size, out = this\n// stage's size = ceil(in / 8)) and into the stage's own @dim; nobody sets them by hand. The defaults are the 256 x 256\n// ladder for stage s1 and are replaced on the first size message.\nParam in_w(256.0);\nParam in_h(256.0);\nParam out_w(32.0);\nParam out_h(32.0);\n\nox = floor(norm.x * out_w);\noy = floor(norm.y * out_h);\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n    yy = oy * 8 + j;\n    for (i = 0; i < 8; i += 1) {\n        xx = ox * 8 + i;\n        inside = (xx < in_w) * (yy < in_h);\n        u = (min(xx, in_w - 1) + 0.5) / in_w;\n        v = (min(yy, in_h - 1) + 0.5) / in_h;\n        acc = acc + inside * (nearest(in1, vec(u, v)).x + nearest(in1, vec(u, v)).y);\n    }\n}\nout1 = vec(acc, 0, 0, 1);\n",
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
						290.0,
						430.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_cores_stage_s1 @adapt 0 @dim 32 32 @type float32",
					"varname": "#0_cores_stage_s1"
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
									"code": "// codebox_sum.gen -- f_cores count stages s1 to s4: one block-sum reduction stage (the same code in all four).\n// Output texel (ox, oy) is the SUM of the 8 by 8 input block that starts at (8 ox, 8 oy); reads past the input edge\n// count as 0. A sum, never an average, so a count of 0 and 1 marks is an exact integer at any frame size\n// (float32 is exact up to 2^24). Four stages cover frames up to 4096 on a side: 4096 > 512 > 64 > 8 > 1.\n// Mirror: tests/modules/cores_count/cores_count_mirror.py block_sum() with k = 8.\n//\n// Input: inlet 1 = the previous stage. Stage s1 reads the detector (R = plus marks, G = minus marks); every later\n// stage reads R only, because s1 writes G = 0. Reading R + G in every stage lets one file serve all four.\n// Output: R = the block sum, G = 0, B = 0, A = 1.\n//\n// Sizes. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). The patcher turns\n// Vsynth's render-size broadcast into these four Params per stage (in = the previous stage's size, out = this\n// stage's size = ceil(in / 8)) and into the stage's own @dim; nobody sets them by hand. The defaults are the 256 x 256\n// ladder for stage s1 and are replaced on the first size message.\nParam in_w(256.0);\nParam in_h(256.0);\nParam out_w(32.0);\nParam out_h(32.0);\n\nox = floor(norm.x * out_w);\noy = floor(norm.y * out_h);\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n    yy = oy * 8 + j;\n    for (i = 0; i < 8; i += 1) {\n        xx = ox * 8 + i;\n        inside = (xx < in_w) * (yy < in_h);\n        u = (min(xx, in_w - 1) + 0.5) / in_w;\n        v = (min(yy, in_h - 1) + 0.5) / in_h;\n        acc = acc + inside * (nearest(in1, vec(u, v)).x + nearest(in1, vec(u, v)).y);\n    }\n}\nout1 = vec(acc, 0, 0, 1);\n",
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
						290.0,
						480.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_cores_stage_s2 @adapt 0 @dim 4 4 @type float32",
					"varname": "#0_cores_stage_s2"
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
									"code": "// codebox_sum.gen -- f_cores count stages s1 to s4: one block-sum reduction stage (the same code in all four).\n// Output texel (ox, oy) is the SUM of the 8 by 8 input block that starts at (8 ox, 8 oy); reads past the input edge\n// count as 0. A sum, never an average, so a count of 0 and 1 marks is an exact integer at any frame size\n// (float32 is exact up to 2^24). Four stages cover frames up to 4096 on a side: 4096 > 512 > 64 > 8 > 1.\n// Mirror: tests/modules/cores_count/cores_count_mirror.py block_sum() with k = 8.\n//\n// Input: inlet 1 = the previous stage. Stage s1 reads the detector (R = plus marks, G = minus marks); every later\n// stage reads R only, because s1 writes G = 0. Reading R + G in every stage lets one file serve all four.\n// Output: R = the block sum, G = 0, B = 0, A = 1.\n//\n// Sizes. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). The patcher turns\n// Vsynth's render-size broadcast into these four Params per stage (in = the previous stage's size, out = this\n// stage's size = ceil(in / 8)) and into the stage's own @dim; nobody sets them by hand. The defaults are the 256 x 256\n// ladder for stage s1 and are replaced on the first size message.\nParam in_w(256.0);\nParam in_h(256.0);\nParam out_w(32.0);\nParam out_h(32.0);\n\nox = floor(norm.x * out_w);\noy = floor(norm.y * out_h);\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n    yy = oy * 8 + j;\n    for (i = 0; i < 8; i += 1) {\n        xx = ox * 8 + i;\n        inside = (xx < in_w) * (yy < in_h);\n        u = (min(xx, in_w - 1) + 0.5) / in_w;\n        v = (min(yy, in_h - 1) + 0.5) / in_h;\n        acc = acc + inside * (nearest(in1, vec(u, v)).x + nearest(in1, vec(u, v)).y);\n    }\n}\nout1 = vec(acc, 0, 0, 1);\n",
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
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_cores_stage_s3 @adapt 0 @dim 1 1 @type float32",
					"varname": "#0_cores_stage_s3"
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
									"code": "// codebox_sum.gen -- f_cores count stages s1 to s4: one block-sum reduction stage (the same code in all four).\n// Output texel (ox, oy) is the SUM of the 8 by 8 input block that starts at (8 ox, 8 oy); reads past the input edge\n// count as 0. A sum, never an average, so a count of 0 and 1 marks is an exact integer at any frame size\n// (float32 is exact up to 2^24). Four stages cover frames up to 4096 on a side: 4096 > 512 > 64 > 8 > 1.\n// Mirror: tests/modules/cores_count/cores_count_mirror.py block_sum() with k = 8.\n//\n// Input: inlet 1 = the previous stage. Stage s1 reads the detector (R = plus marks, G = minus marks); every later\n// stage reads R only, because s1 writes G = 0. Reading R + G in every stage lets one file serve all four.\n// Output: R = the block sum, G = 0, B = 0, A = 1.\n//\n// Sizes. NOT `dim`: a live jit.gl.pix cannot read its own size (dim reads 1 in a Vsynth chain). The patcher turns\n// Vsynth's render-size broadcast into these four Params per stage (in = the previous stage's size, out = this\n// stage's size = ceil(in / 8)) and into the stage's own @dim; nobody sets them by hand. The defaults are the 256 x 256\n// ladder for stage s1 and are replaced on the first size message.\nParam in_w(256.0);\nParam in_h(256.0);\nParam out_w(32.0);\nParam out_h(32.0);\n\nox = floor(norm.x * out_w);\noy = floor(norm.y * out_h);\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n    yy = oy * 8 + j;\n    for (i = 0; i < 8; i += 1) {\n        xx = ox * 8 + i;\n        inside = (xx < in_w) * (yy < in_h);\n        u = (min(xx, in_w - 1) + 0.5) / in_w;\n        v = (min(yy, in_h - 1) + 0.5) / in_h;\n        acc = acc + inside * (nearest(in1, vec(u, v)).x + nearest(in1, vec(u, v)).y);\n    }\n}\nout1 = vec(acc, 0, 0, 1);\n",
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
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_cores_stage_s4 @adapt 0 @dim 1 1 @type float32",
					"varname": "#0_cores_stage_s4"
				}
			},
			{
				"box": {
					"id": "obj-56",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 6,
					"outlettype": [
						"jit_gl_texture",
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
									"code": "// codebox_count.gen -- f_cores stage count: a 1 x 1 stage, the counter. Four outputs and the feedback state.\n// Mirror: tests/modules/cores_count/cores_count_mirror.py counter_step().\n//\n// Inputs: inlet 1 = the last sum stage (1 x 1, R = the core count, an exact integer); inlet 2 = the state this stage\n// wrote last frame, held by the `hold` stage and arriving on a cold inlet (R = count, G = rate, B = 1 once a frame\n// has been seen, A = 1).\n// Outputs (each 1 x 1 float32, RGB equal, alpha 1, the f_lfo convention; bypass_gate = 1 gives black):\n//   out1 count / full_scale (not clamped)     out2 up: 1 on a frame where the count rose\n//   out3 down: 1 where it fell                out4 rate / full_scale, rate = a one-pole of abs(count change)\n//   out5 the state, R = count, G = rate (counts per frame, unscaled), B = 1, A = 1 (feeds `hold`)\n// Up and down are the NET change against the previous frame (a birth and a death in one frame cancel), and the first\n// frame after load pulses nothing (B = 0). The pulses lag the field by one frame (the feedback delay is the state).\n// dt is the elapsed time in seconds since the last draw, fed by the patcher's timer and clamped to 250 ms like f_lfo;\n// rate_ms is the smoothing time constant, 0 = no smoothing.\nParam full_scale(64.0);\nParam rate_ms(250.0);\nParam dt(0.016);\nParam bypass_gate(0.0);\n\ncnt = nearest(in1, vec(0.5, 0.5)).x;\ncnt = switch(abs(cnt) < 1e30, cnt, 0);\npn = nearest(in2, vec(0.5, 0.5)).x;\npr = nearest(in2, vec(0.5, 0.5)).y;\npv = nearest(in2, vec(0.5, 0.5)).z;\npn = switch(abs(pn) < 1e30, pn, 0);\npr = switch(abs(pr) < 1e30, pr, 0);\nseen = switch(pv > 0.5, 1, 0);\nd = cnt - pn;\nup = seen * switch(d > 0.5, 1, 0);\ndown = seen * switch(d < -0.5, 1, 0);\ndts = min(max(dt, 0), 0.25);\na = switch(rate_ms <= 0, 1, 1 - exp(0 - dts / (rate_ms * 0.001)));\nrate = switch(seen > 0.5, pr + a * (abs(d) - pr), pr);\nsc = cnt / max(full_scale, 0.000001);\nrs = rate / max(full_scale, 0.000001);\nk = 1 - bypass_gate;\nout1 = vec(sc * k, sc * k, sc * k, 1);\nout2 = vec(up * k, up * k, up * k, 1);\nout3 = vec(down * k, down * k, down * k, 1);\nout4 = vec(rs * k, rs * k, rs * k, 1);\nout5 = vec(cnt, rate, 1, 1);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 2,
									"numoutlets": 5,
									"outlettype": [
										"",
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
							},
							{
								"box": {
									"id": "gen-obj-7",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										262.0,
										490.0,
										35.0,
										22.0
									],
									"text": "out 5"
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
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-7",
										0
									],
									"source": [
										"gen-obj-2",
										4
									]
								}
							}
						]
					},
					"patching_rect": [
						30.0,
						630.0,
						240.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_cores_stage_count @adapt 0 @dim 1 1 @type float32",
					"varname": "#0_cores_stage_count"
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
						680.0,
						232.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_cores_stage_hold @adapt 0 @dim 1 1 @type float32",
					"varname": "#0_cores_stage_hold"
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
					"varname": "cores_autopattr"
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
						100.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						100.0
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
					"text": "Cores"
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
					"param_connect": "#0_cores_stage_hdist::size",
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
					"attr": "size",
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
					"text": "Size",
					"textjustification": 1,
					"varname": "lbl_size"
				}
			},
			{
				"box": {
					"id": "obj-23",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Edge softness: the share of the radius used as a smooth falloff. 0 is a hard disc.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_cores_stage_shade::soft",
					"parameter_enable": 1,
					"patching_rect": [
						110.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
						38.0,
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
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "soft",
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
					"text": "Soft",
					"textjustification": 1,
					"varname": "lbl_soft"
				}
			},
			{
				"box": {
					"id": "obj-26",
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
					"param_connect": "#0_cores_stage_shade::charge",
					"parameter_enable": 1,
					"patching_rect": [
						174.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						74.0,
						52.0,
						45.0,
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
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "charge",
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
					"text": "Charge",
					"textjustification": 1,
					"varname": "lbl_charge"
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
					"hint": "Smoothing time for the rate outlet, in milliseconds. 0 follows every change at once.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_cores_stage_count::rate_ms",
					"parameter_enable": 1,
					"patching_rect": [
						262.5,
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
								250.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rate_ms",
							"parameter_mmax": 2000.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "rate_ms",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "rate_ms"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "rate_ms",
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
						103.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Smooth",
					"textjustification": 1,
					"varname": "lbl_rate_ms"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "The count that reads as 1 on the count and rate outlets. Not clamped: more cores read above 1.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_cores_stage_count::full_scale",
					"parameter_enable": 1,
					"patching_rect": [
						326.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						152.0,
						38.0,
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
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "full_scale",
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
						140.5,
						20.0,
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
					"id": "obj-36",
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
						450.0,
						1142.0,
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
						1142.0,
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
						1172.0,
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
						1142.0,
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
						1172.0,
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
						1202.0,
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
						1202.0,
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
						842.0,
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
						872.0,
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
						902.0,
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
						972.0,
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
						1002.0,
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
						1032.0,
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
						1062.0,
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
						972.0,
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
						1002.0,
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
						1032.0,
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
						1062.0,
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
					"id": "obj-raw-19",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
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
					"id": "obj-raw-20",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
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
					"id": "obj-raw-21",
					"maxclass": "newobj",
					"patching_rect": [
						590.0,
						1092.0,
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
						1222.0,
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
						1252.0,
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
						967.0,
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
						992.0,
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
						1017.0,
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
						1042.0,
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
						1222.0,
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
						1252.0,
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
						850.0,
						1117.0,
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
						850.0,
						942.0,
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
						850.0,
						967.0,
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
						850.0,
						992.0,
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
						850.0,
						1222.0,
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
						850.0,
						1252.0,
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
						980.0,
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
					"id": "obj-raw-37",
					"maxclass": "newobj",
					"patching_rect": [
						980.0,
						1092.0,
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
						980.0,
						1117.0,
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
						980.0,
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
					"id": "obj-raw-40",
					"maxclass": "newobj",
					"patching_rect": [
						980.0,
						1222.0,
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
						980.0,
						1252.0,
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
					"id": "obj-raw-42",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1382.0,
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
					"id": "obj-raw-43",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1412.0,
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
					"id": "obj-raw-44",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1442.0,
						50.0,
						22.0
					],
					"text": "timer",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-45",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1472.0,
						60.0,
						22.0
					],
					"text": "/ 1000.",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-46",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1502.0,
						110.0,
						22.0
					],
					"text": "prepend param dt",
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
						"obj-51",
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
						"obj-51",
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
						"obj-56",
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
						"obj-56",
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
						"obj-56",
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
						"obj-56",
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
						"obj-51",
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
						"obj-56",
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
						4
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
						"obj-56",
						1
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
						"obj-50",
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
						"obj-51",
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
						"obj-51",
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
						"obj-56",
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
						"obj-56",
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
						"obj-51",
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
						"obj-5",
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
						"obj-rd-4",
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
						"obj-raw-18",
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
						"obj-raw-19",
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
						"obj-raw-20",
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
						"obj-raw-21",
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
						"obj-raw-24",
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
						"obj-raw-25",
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
						"obj-raw-26",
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
						"obj-raw-27",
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
						"obj-raw-30",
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
						"obj-raw-31",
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
						"obj-raw-32",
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
						"obj-raw-33",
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
						"obj-raw-36",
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
						"obj-raw-37",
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
						"obj-raw-38",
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
						"obj-raw-39",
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
						"obj-raw-43",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-43",
						1
					],
					"destination": [
						"obj-raw-44",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-43",
						0
					],
					"destination": [
						"obj-raw-44",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-44",
						0
					],
					"destination": [
						"obj-raw-45",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-45",
						0
					],
					"destination": [
						"obj-raw-46",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-46",
						0
					],
					"destination": [
						"obj-56",
						0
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
				"soft",
				"soft",
				0
			],
			"obj-26": [
				"charge",
				"charge",
				0
			],
			"obj-29": [
				"rate_ms",
				"rate_ms",
				0
			],
			"obj-32": [
				"full_scale",
				"full_scale",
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