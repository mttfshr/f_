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
					"comment": "picture A (optional) / control",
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
					"comment": "picture",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						846.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "dominance map (A white, B black)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						100.0,
						846.0,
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
					"numoutlets": 9,
					"outlettype": [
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
						655.0,
						22.0
					],
					"text": "route rivalry adapt coupling noise balance rate soft cells reset"
				}
			},
			{
				"box": {
					"id": "obj-50",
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
									"code": "// f_rivalry hold: keeps the state of the last stage that ran this frame for the next frame's seed stage (a copy).\n// in1 = the `r draw` bang (not read), in2 = the state (cold): the latest texture sent by the seed or a step stage.\nout1 = nearest(in2, norm);\n",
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
						474.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_hold @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_hold"
				}
			},
			{
				"box": {
					"id": "obj-51",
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
									"code": "// f_rivalry seed: the reset. Replaces the state with small random dominance and no adaptation when the tag texture is\n// behind the reset count, else passes the state through. in1 = the `r draw` bang (not read), in2 = the state (cold),\n// in3 = the tag texture (cold). out1 = the state, out2 = the tag: R = the last reset count applied, plus 2 (a fresh\n// texture reads 0 or 1, so it can never match). Mirror: rivalry_mirror.py `seed`.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\nParam cells(256);\nParam reset_num(1);        // 1 at load, so a fresh state seeds itself\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nxi = floor(norm.x * n);\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nreset_tag = num + 2;\ntag_now = nearest(in3, norm).x;\nfresh = tag_now != reset_tag;\n\nout1 = vec(switch(fresh, 0.2 * rv_rand(xi, yi, 0, num, 11), nearest(in2, norm).x),\n           switch(fresh, 0.2 * rv_rand(xi, yi, 0, num, 12), nearest(in2, norm).y),\n           switch(fresh, 0, nearest(in2, norm).z), switch(fresh, 0, nearest(in2, norm).w));\nout2 = vec(reset_tag, 0, 0, 1);\n",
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
						30.0,
						524.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_seed @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_seed"
				}
			},
			{
				"box": {
					"id": "obj-52",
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
									"code": "// f_rivalry step: one competition step on the grid, float32, one texel per cell (.specify/f_rivalry/plan.md).\n// Up to four of these are chained per frame (stage_k 0 .. 3); stage k runs only when stage_k < n_steps.\n// in1 = the `r draw` bang (not read), in2 = the state so far (cold), in3 = picture A, in4 = picture B (read only\n// when src_a / src_b say a texture is patched). The reset is the seed stage's job (codebox_seed.gen).\n//   out1: R = dominance A, G = dominance B, B = adaptation A, A = adaptation B   (each 0 .. 1)\n// Mirror: tests/modules/rivalry/rivalry_mirror.py (step, step_stage). The model is from memory; constants chosen there.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// dominance A / B of cell (cx, cy) of the n x rows grid, wrapping at the edges\nrv_dom_a(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x;\n}\n\nrv_dom_b(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam p_rivalry(0.3333);   // 0 .. 1, x 6: inhibition\nParam p_adapt(0.5);        // x 2: tiring\nParam p_coupling(0.3333);  // x 0.9: neighbor spread\nParam p_noise(0.2);        // plus a floor of 0.02\nParam p_balance(0);        // -1 .. 1, x 0.1\nParam cells(256);\nParam stage_k(0);          // 0 .. 3, which of the chained steps this is\nParam n_steps(1);          // 0 .. 4, steps this frame, from the patcher's clock\nParam tick_base(0);        // whole steps before this frame, 0 .. 1048575\nParam reset_num(1);        // the reset count: part of the noise hash, so a reset gives a new run\nParam src_a(0);            // set by vs_inState: 1 = picture A is patched\nParam src_b(0);\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nk_now = floor(stage_k + 0.5);\nruns = k_now < floor(n_steps + 0.5);\nt_now = floor(tick_base + 0.5) + k_now;\n\na_now = nearest(in2, norm).x;\nb_now = nearest(in2, norm).y;\nha_now = nearest(in2, norm).z;\nhb_now = nearest(in2, norm).w;\n\n// input strength: a patched picture's luma moves the drive by 0.25 per unit; a built-in picture is uniform\nlum_u = (xi + 0.5) / n + 0.00001;\nlum_v = (yi + 0.5) / rows + 0.00001;\nluma_a = 0.299 * sample(in3, vec(lum_u, lum_v)).x + 0.587 * sample(in3, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in3, vec(lum_u, lum_v)).z;\nluma_b = 0.299 * sample(in4, vec(lum_u, lum_v)).x + 0.587 * sample(in4, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in4, vec(lum_u, lum_v)).z;\ndrive_a = switch(src_a > 0.5, 1 + 0.25 * (luma_a - 1), 1);\ndrive_b = switch(src_b > 0.5, 1 + 0.25 * (luma_b - 1), 1);\n\nriv = p_rivalry * 6;\nad = p_adapt * 2;\nco = p_coupling * 0.9;\namp = p_noise + 0.02;\nbal = p_balance * 0.1;\nnm_a = 0.25 * (rv_dom_a(xi - 1, yi, n, rows) + rv_dom_a(xi + 1, yi, n, rows) + rv_dom_a(xi, yi - 1, n, rows)\n    + rv_dom_a(xi, yi + 1, n, rows));\nnm_b = 0.25 * (rv_dom_b(xi - 1, yi, n, rows) + rv_dom_b(xi + 1, yi, n, rows) + rv_dom_b(xi, yi - 1, n, rows)\n    + rv_dom_b(xi, yi + 1, n, rows));\nnoise_a = amp * (rv_rand(xi, yi, t_now, num, 21) - 0.5);\nnoise_b = amp * (rv_rand(xi, yi, t_now, num, 22) - 0.5);\n\n// a sigmoid of slope 8 about 0.5: 1 / (1 + exp(-8 (e - 0.5))) = 1 / (1 + exp(4 - 8 e))\ne_a = drive_a + bal - riv * b_now - ad * ha_now + co * nm_a + noise_a - 0.5;\ne_b = drive_b - bal - riv * a_now - ad * hb_now + co * nm_b + noise_b - 0.5;\nf_a = 1 / (1 + exp(clamp(4 - 8 * e_a, -60, 60)));\nf_b = 1 / (1 + exp(clamp(4 - 8 * e_b, -60, 60)));\na_step = a_now + 0.1 * (f_a - a_now);\nb_step = b_now + 0.1 * (f_b - b_now);\nha_step = ha_now + 0.1 * (a_step - ha_now) / 20;\nhb_step = hb_now + 0.1 * (b_step - hb_now) / 20;\n\na_next = switch(runs, a_step, a_now);\nb_next = switch(runs, b_step, b_now);\nha_next = switch(runs, ha_step, ha_now);\nhb_next = switch(runs, hb_step, hb_now);\n\nout1 = vec(a_next, b_next, ha_next, hb_next);\n",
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
						30.0,
						574.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_s0 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_s0"
				}
			},
			{
				"box": {
					"id": "obj-53",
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
									"code": "// f_rivalry step: one competition step on the grid, float32, one texel per cell (.specify/f_rivalry/plan.md).\n// Up to four of these are chained per frame (stage_k 0 .. 3); stage k runs only when stage_k < n_steps.\n// in1 = the `r draw` bang (not read), in2 = the state so far (cold), in3 = picture A, in4 = picture B (read only\n// when src_a / src_b say a texture is patched). The reset is the seed stage's job (codebox_seed.gen).\n//   out1: R = dominance A, G = dominance B, B = adaptation A, A = adaptation B   (each 0 .. 1)\n// Mirror: tests/modules/rivalry/rivalry_mirror.py (step, step_stage). The model is from memory; constants chosen there.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// dominance A / B of cell (cx, cy) of the n x rows grid, wrapping at the edges\nrv_dom_a(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x;\n}\n\nrv_dom_b(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam p_rivalry(0.3333);   // 0 .. 1, x 6: inhibition\nParam p_adapt(0.5);        // x 2: tiring\nParam p_coupling(0.3333);  // x 0.9: neighbor spread\nParam p_noise(0.2);        // plus a floor of 0.02\nParam p_balance(0);        // -1 .. 1, x 0.1\nParam cells(256);\nParam stage_k(0);          // 0 .. 3, which of the chained steps this is\nParam n_steps(1);          // 0 .. 4, steps this frame, from the patcher's clock\nParam tick_base(0);        // whole steps before this frame, 0 .. 1048575\nParam reset_num(1);        // the reset count: part of the noise hash, so a reset gives a new run\nParam src_a(0);            // set by vs_inState: 1 = picture A is patched\nParam src_b(0);\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nk_now = floor(stage_k + 0.5);\nruns = k_now < floor(n_steps + 0.5);\nt_now = floor(tick_base + 0.5) + k_now;\n\na_now = nearest(in2, norm).x;\nb_now = nearest(in2, norm).y;\nha_now = nearest(in2, norm).z;\nhb_now = nearest(in2, norm).w;\n\n// input strength: a patched picture's luma moves the drive by 0.25 per unit; a built-in picture is uniform\nlum_u = (xi + 0.5) / n + 0.00001;\nlum_v = (yi + 0.5) / rows + 0.00001;\nluma_a = 0.299 * sample(in3, vec(lum_u, lum_v)).x + 0.587 * sample(in3, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in3, vec(lum_u, lum_v)).z;\nluma_b = 0.299 * sample(in4, vec(lum_u, lum_v)).x + 0.587 * sample(in4, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in4, vec(lum_u, lum_v)).z;\ndrive_a = switch(src_a > 0.5, 1 + 0.25 * (luma_a - 1), 1);\ndrive_b = switch(src_b > 0.5, 1 + 0.25 * (luma_b - 1), 1);\n\nriv = p_rivalry * 6;\nad = p_adapt * 2;\nco = p_coupling * 0.9;\namp = p_noise + 0.02;\nbal = p_balance * 0.1;\nnm_a = 0.25 * (rv_dom_a(xi - 1, yi, n, rows) + rv_dom_a(xi + 1, yi, n, rows) + rv_dom_a(xi, yi - 1, n, rows)\n    + rv_dom_a(xi, yi + 1, n, rows));\nnm_b = 0.25 * (rv_dom_b(xi - 1, yi, n, rows) + rv_dom_b(xi + 1, yi, n, rows) + rv_dom_b(xi, yi - 1, n, rows)\n    + rv_dom_b(xi, yi + 1, n, rows));\nnoise_a = amp * (rv_rand(xi, yi, t_now, num, 21) - 0.5);\nnoise_b = amp * (rv_rand(xi, yi, t_now, num, 22) - 0.5);\n\n// a sigmoid of slope 8 about 0.5: 1 / (1 + exp(-8 (e - 0.5))) = 1 / (1 + exp(4 - 8 e))\ne_a = drive_a + bal - riv * b_now - ad * ha_now + co * nm_a + noise_a - 0.5;\ne_b = drive_b - bal - riv * a_now - ad * hb_now + co * nm_b + noise_b - 0.5;\nf_a = 1 / (1 + exp(clamp(4 - 8 * e_a, -60, 60)));\nf_b = 1 / (1 + exp(clamp(4 - 8 * e_b, -60, 60)));\na_step = a_now + 0.1 * (f_a - a_now);\nb_step = b_now + 0.1 * (f_b - b_now);\nha_step = ha_now + 0.1 * (a_step - ha_now) / 20;\nhb_step = hb_now + 0.1 * (b_step - hb_now) / 20;\n\na_next = switch(runs, a_step, a_now);\nb_next = switch(runs, b_step, b_now);\nha_next = switch(runs, ha_step, ha_now);\nhb_next = switch(runs, hb_step, hb_now);\n\nout1 = vec(a_next, b_next, ha_next, hb_next);\n",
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
						30.0,
						624.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_s1 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_s1"
				}
			},
			{
				"box": {
					"id": "obj-54",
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
									"code": "// f_rivalry step: one competition step on the grid, float32, one texel per cell (.specify/f_rivalry/plan.md).\n// Up to four of these are chained per frame (stage_k 0 .. 3); stage k runs only when stage_k < n_steps.\n// in1 = the `r draw` bang (not read), in2 = the state so far (cold), in3 = picture A, in4 = picture B (read only\n// when src_a / src_b say a texture is patched). The reset is the seed stage's job (codebox_seed.gen).\n//   out1: R = dominance A, G = dominance B, B = adaptation A, A = adaptation B   (each 0 .. 1)\n// Mirror: tests/modules/rivalry/rivalry_mirror.py (step, step_stage). The model is from memory; constants chosen there.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// dominance A / B of cell (cx, cy) of the n x rows grid, wrapping at the edges\nrv_dom_a(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x;\n}\n\nrv_dom_b(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam p_rivalry(0.3333);   // 0 .. 1, x 6: inhibition\nParam p_adapt(0.5);        // x 2: tiring\nParam p_coupling(0.3333);  // x 0.9: neighbor spread\nParam p_noise(0.2);        // plus a floor of 0.02\nParam p_balance(0);        // -1 .. 1, x 0.1\nParam cells(256);\nParam stage_k(0);          // 0 .. 3, which of the chained steps this is\nParam n_steps(1);          // 0 .. 4, steps this frame, from the patcher's clock\nParam tick_base(0);        // whole steps before this frame, 0 .. 1048575\nParam reset_num(1);        // the reset count: part of the noise hash, so a reset gives a new run\nParam src_a(0);            // set by vs_inState: 1 = picture A is patched\nParam src_b(0);\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nk_now = floor(stage_k + 0.5);\nruns = k_now < floor(n_steps + 0.5);\nt_now = floor(tick_base + 0.5) + k_now;\n\na_now = nearest(in2, norm).x;\nb_now = nearest(in2, norm).y;\nha_now = nearest(in2, norm).z;\nhb_now = nearest(in2, norm).w;\n\n// input strength: a patched picture's luma moves the drive by 0.25 per unit; a built-in picture is uniform\nlum_u = (xi + 0.5) / n + 0.00001;\nlum_v = (yi + 0.5) / rows + 0.00001;\nluma_a = 0.299 * sample(in3, vec(lum_u, lum_v)).x + 0.587 * sample(in3, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in3, vec(lum_u, lum_v)).z;\nluma_b = 0.299 * sample(in4, vec(lum_u, lum_v)).x + 0.587 * sample(in4, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in4, vec(lum_u, lum_v)).z;\ndrive_a = switch(src_a > 0.5, 1 + 0.25 * (luma_a - 1), 1);\ndrive_b = switch(src_b > 0.5, 1 + 0.25 * (luma_b - 1), 1);\n\nriv = p_rivalry * 6;\nad = p_adapt * 2;\nco = p_coupling * 0.9;\namp = p_noise + 0.02;\nbal = p_balance * 0.1;\nnm_a = 0.25 * (rv_dom_a(xi - 1, yi, n, rows) + rv_dom_a(xi + 1, yi, n, rows) + rv_dom_a(xi, yi - 1, n, rows)\n    + rv_dom_a(xi, yi + 1, n, rows));\nnm_b = 0.25 * (rv_dom_b(xi - 1, yi, n, rows) + rv_dom_b(xi + 1, yi, n, rows) + rv_dom_b(xi, yi - 1, n, rows)\n    + rv_dom_b(xi, yi + 1, n, rows));\nnoise_a = amp * (rv_rand(xi, yi, t_now, num, 21) - 0.5);\nnoise_b = amp * (rv_rand(xi, yi, t_now, num, 22) - 0.5);\n\n// a sigmoid of slope 8 about 0.5: 1 / (1 + exp(-8 (e - 0.5))) = 1 / (1 + exp(4 - 8 e))\ne_a = drive_a + bal - riv * b_now - ad * ha_now + co * nm_a + noise_a - 0.5;\ne_b = drive_b - bal - riv * a_now - ad * hb_now + co * nm_b + noise_b - 0.5;\nf_a = 1 / (1 + exp(clamp(4 - 8 * e_a, -60, 60)));\nf_b = 1 / (1 + exp(clamp(4 - 8 * e_b, -60, 60)));\na_step = a_now + 0.1 * (f_a - a_now);\nb_step = b_now + 0.1 * (f_b - b_now);\nha_step = ha_now + 0.1 * (a_step - ha_now) / 20;\nhb_step = hb_now + 0.1 * (b_step - hb_now) / 20;\n\na_next = switch(runs, a_step, a_now);\nb_next = switch(runs, b_step, b_now);\nha_next = switch(runs, ha_step, ha_now);\nhb_next = switch(runs, hb_step, hb_now);\n\nout1 = vec(a_next, b_next, ha_next, hb_next);\n",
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
						30.0,
						674.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_s2 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_s2"
				}
			},
			{
				"box": {
					"id": "obj-55",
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
									"code": "// f_rivalry step: one competition step on the grid, float32, one texel per cell (.specify/f_rivalry/plan.md).\n// Up to four of these are chained per frame (stage_k 0 .. 3); stage k runs only when stage_k < n_steps.\n// in1 = the `r draw` bang (not read), in2 = the state so far (cold), in3 = picture A, in4 = picture B (read only\n// when src_a / src_b say a texture is patched). The reset is the seed stage's job (codebox_seed.gen).\n//   out1: R = dominance A, G = dominance B, B = adaptation A, A = adaptation B   (each 0 .. 1)\n// Mirror: tests/modules/rivalry/rivalry_mirror.py (step, step_stage). The model is from memory; constants chosen there.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// dominance A / B of cell (cx, cy) of the n x rows grid, wrapping at the edges\nrv_dom_a(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x;\n}\n\nrv_dom_b(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam p_rivalry(0.3333);   // 0 .. 1, x 6: inhibition\nParam p_adapt(0.5);        // x 2: tiring\nParam p_coupling(0.3333);  // x 0.9: neighbor spread\nParam p_noise(0.2);        // plus a floor of 0.02\nParam p_balance(0);        // -1 .. 1, x 0.1\nParam cells(256);\nParam stage_k(0);          // 0 .. 3, which of the chained steps this is\nParam n_steps(1);          // 0 .. 4, steps this frame, from the patcher's clock\nParam tick_base(0);        // whole steps before this frame, 0 .. 1048575\nParam reset_num(1);        // the reset count: part of the noise hash, so a reset gives a new run\nParam src_a(0);            // set by vs_inState: 1 = picture A is patched\nParam src_b(0);\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nk_now = floor(stage_k + 0.5);\nruns = k_now < floor(n_steps + 0.5);\nt_now = floor(tick_base + 0.5) + k_now;\n\na_now = nearest(in2, norm).x;\nb_now = nearest(in2, norm).y;\nha_now = nearest(in2, norm).z;\nhb_now = nearest(in2, norm).w;\n\n// input strength: a patched picture's luma moves the drive by 0.25 per unit; a built-in picture is uniform\nlum_u = (xi + 0.5) / n + 0.00001;\nlum_v = (yi + 0.5) / rows + 0.00001;\nluma_a = 0.299 * sample(in3, vec(lum_u, lum_v)).x + 0.587 * sample(in3, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in3, vec(lum_u, lum_v)).z;\nluma_b = 0.299 * sample(in4, vec(lum_u, lum_v)).x + 0.587 * sample(in4, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in4, vec(lum_u, lum_v)).z;\ndrive_a = switch(src_a > 0.5, 1 + 0.25 * (luma_a - 1), 1);\ndrive_b = switch(src_b > 0.5, 1 + 0.25 * (luma_b - 1), 1);\n\nriv = p_rivalry * 6;\nad = p_adapt * 2;\nco = p_coupling * 0.9;\namp = p_noise + 0.02;\nbal = p_balance * 0.1;\nnm_a = 0.25 * (rv_dom_a(xi - 1, yi, n, rows) + rv_dom_a(xi + 1, yi, n, rows) + rv_dom_a(xi, yi - 1, n, rows)\n    + rv_dom_a(xi, yi + 1, n, rows));\nnm_b = 0.25 * (rv_dom_b(xi - 1, yi, n, rows) + rv_dom_b(xi + 1, yi, n, rows) + rv_dom_b(xi, yi - 1, n, rows)\n    + rv_dom_b(xi, yi + 1, n, rows));\nnoise_a = amp * (rv_rand(xi, yi, t_now, num, 21) - 0.5);\nnoise_b = amp * (rv_rand(xi, yi, t_now, num, 22) - 0.5);\n\n// a sigmoid of slope 8 about 0.5: 1 / (1 + exp(-8 (e - 0.5))) = 1 / (1 + exp(4 - 8 e))\ne_a = drive_a + bal - riv * b_now - ad * ha_now + co * nm_a + noise_a - 0.5;\ne_b = drive_b - bal - riv * a_now - ad * hb_now + co * nm_b + noise_b - 0.5;\nf_a = 1 / (1 + exp(clamp(4 - 8 * e_a, -60, 60)));\nf_b = 1 / (1 + exp(clamp(4 - 8 * e_b, -60, 60)));\na_step = a_now + 0.1 * (f_a - a_now);\nb_step = b_now + 0.1 * (f_b - b_now);\nha_step = ha_now + 0.1 * (a_step - ha_now) / 20;\nhb_step = hb_now + 0.1 * (b_step - hb_now) / 20;\n\na_next = switch(runs, a_step, a_now);\nb_next = switch(runs, b_step, b_now);\nha_next = switch(runs, ha_step, ha_now);\nhb_next = switch(runs, hb_step, hb_now);\n\nout1 = vec(a_next, b_next, ha_next, hb_next);\n",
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
						30.0,
						724.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_s3 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_s3"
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
						250.0,
						574.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_htag @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_htag"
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
									"code": "// f_rivalry view: the picture at the render size. in1 = the `r draw` bang (not read), in2 = the state, in3 = picture A,\n// in4 = picture B. out1 = B and A mixed by dominance, out2 = the dominance map (A white, B black, a tie gray).\n// A patched picture replaces its built-in one only; the built-ins are two orthogonal gratings (colors, frequency\n// and drift are placeholders, fixed at the bench). Bypass blacks both outlets of this stage only.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// dominance A minus B of cell (cx, cy), wrapping at the edges\nrv_diff(cx, cy, n, rows) {\n    wx = rv_mod(cx, n);\n    wy = rv_mod(cy, rows);\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x - nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam cells(256);\nParam p_soft(0.3);         // width of the patch edge\nParam src_a(0);\nParam src_b(0);\nParam phase(0);            // built-in gratings: drift, in cycles, from the patcher\nParam grat_freq(12);       // built-in gratings: cycles per frame height\nParam width(256);\nParam height(256);\nParam bypass_gate(0);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nshown = bypass_gate < 0.5;\n\n// bilinear read of A - B between cell centers, by hand: four nearest taps\ngx = norm.x * n - 0.5;\ngy = norm.y * rows - 0.5;\nx0 = floor(gx);\ny0 = floor(gy);\nfx = gx - x0;\nfy = gy - y0;\nd_top = rv_diff(x0, y0, n, rows) * (1 - fx) + rv_diff(x0 + 1, y0, n, rows) * fx;\nd_bot = rv_diff(x0, y0 + 1, n, rows) * (1 - fx) + rv_diff(x0 + 1, y0 + 1, n, rows) * fx;\nd = d_top * (1 - fy) + d_bot * fy;\nwd = 0.02 + p_soft * 0.5;\nt_edge = clamp(d / (2 * wd) + 0.5, 0, 1);\nwt = t_edge * t_edge * (3 - 2 * t_edge);\n\n// built-in gratings at plus and minus 45 degrees, in picture-height units\nap = norm.x * w / h;\nbp = norm.y;\nga = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap + bp) * 0.70710678 + phase));\ngb = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap - bp) * 0.70710678 - phase));\nar = switch(src_a > 0.5, sample(in3, norm).x, ga);\nag = switch(src_a > 0.5, sample(in3, norm).y, 0.55 * ga);\nab = switch(src_a > 0.5, sample(in3, norm).z, 0.2 * ga);\nbr = switch(src_b > 0.5, sample(in4, norm).x, 0.15 * gb);\nbg = switch(src_b > 0.5, sample(in4, norm).y, 0.55 * gb);\nbb = switch(src_b > 0.5, sample(in4, norm).z, gb);\n\nout1 = vec(switch(shown, mix(br, ar, wt), 0), switch(shown, mix(bg, ag, wt), 0), switch(shown, mix(bb, ab, wt), 0), 1);\nout2 = vec(switch(shown, wt, 0), switch(shown, wt, 0), switch(shown, wt, 0), 1);\n",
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
						30.0,
						774.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_view @adapt 0 @dim 256 256 @type char",
					"varname": "#0_rv_view"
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
						991.5,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "rv_autopattr"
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
						771.5,
						260.0,
						190.0,
						214.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						214.0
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
						991.5,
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
					"text": "Rivalry"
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
						991.5,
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
						991.5,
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
						771.5,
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
						771.5,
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
						771.5,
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
						771.5,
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
						771.5,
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
						771.5,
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
						125.39999999999999,
						22.0
					],
					"text": "prepend param src_a"
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "picture B (optional)",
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
					"text": "prepend param src_b"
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
					"hint": "How hard each picture pushes the other down. 0 a steady blend, in the middle patches alternate, high one picture holds the frame",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_s0::p_rivalry",
					"parameter_enable": 1,
					"patching_rect": [
						46.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						12.0,
						42.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.3333
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "p_rivalry",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "p_rivalry",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "p_rivalry"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "p_rivalry",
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
					"attr": "p_rivalry",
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
					"id": "obj-701",
					"maxclass": "attrui",
					"attr": "p_rivalry",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						26.0,
						368.0,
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
					"attr": "p_rivalry",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						26.0,
						392.0,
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
						3.0,
						24.0,
						46.0,
						18.0
					],
					"text": "Rivalry",
					"textjustification": 1,
					"varname": "lbl_p_rivalry"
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
					"hint": "How fast the winner tires. 0 never alternates; higher flips sooner",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_s0::p_adapt",
					"parameter_enable": 1,
					"patching_rect": [
						118.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						58.0,
						42.0,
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
							"parameter_longname": "p_adapt",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "p_adapt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "p_adapt"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "p_adapt",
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
					"id": "obj-703",
					"maxclass": "attrui",
					"attr": "p_adapt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						98.0,
						344.0,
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
					"attr": "p_adapt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						98.0,
						368.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-705",
					"maxclass": "attrui",
					"attr": "p_adapt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						98.0,
						392.0,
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
						49.0,
						24.0,
						46.0,
						18.0
					],
					"text": "Adapt",
					"textjustification": 1,
					"varname": "lbl_p_adapt"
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
					"hint": "How far a flip spreads. 0 is speckle, high gives wide patches with travelling edges",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_s0::p_coupling",
					"parameter_enable": 1,
					"patching_rect": [
						190.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						104.0,
						42.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.3333
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "p_coupling",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "p_coupling",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "p_coupling"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "p_coupling",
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
					"id": "obj-706",
					"maxclass": "attrui",
					"attr": "p_coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						170.0,
						344.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-707",
					"maxclass": "attrui",
					"attr": "p_coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						170.0,
						368.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-708",
					"maxclass": "attrui",
					"attr": "p_coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						170.0,
						392.0,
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
						95.0,
						24.0,
						46.0,
						18.0
					],
					"text": "Coupling",
					"textjustification": 1,
					"varname": "lbl_p_coupling"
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
					"hint": "Random push per cell and step that starts the flips. A small floor stays at 0",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_s0::p_noise",
					"parameter_enable": 1,
					"patching_rect": [
						262.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						12.0,
						118.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.2
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "p_noise",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "p_noise",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "p_noise"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "p_noise",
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
					"id": "obj-709",
					"maxclass": "attrui",
					"attr": "p_noise",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						242.0,
						344.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-710",
					"maxclass": "attrui",
					"attr": "p_noise",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						242.0,
						368.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-711",
					"maxclass": "attrui",
					"attr": "p_noise",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						242.0,
						392.0,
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
						3.0,
						100.0,
						46.0,
						18.0
					],
					"text": "Noise",
					"textjustification": 1,
					"varname": "lbl_p_noise"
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
					"hint": "Bias toward picture A (below 0 toward B). Past about half the other picture rarely shows",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_s0::p_balance",
					"parameter_enable": 1,
					"patching_rect": [
						334.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						58.0,
						118.0,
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
							"parameter_longname": "p_balance",
							"parameter_mmax": 1.0,
							"parameter_mmin": -1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "p_balance",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "p_balance"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "p_balance",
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
					"id": "obj-712",
					"maxclass": "attrui",
					"attr": "p_balance",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						314.0,
						344.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-713",
					"maxclass": "attrui",
					"attr": "p_balance",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						314.0,
						368.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-714",
					"maxclass": "attrui",
					"attr": "p_balance",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						314.0,
						392.0,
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
						49.0,
						100.0,
						46.0,
						18.0
					],
					"text": "Balance",
					"textjustification": 1,
					"varname": "lbl_p_balance"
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
					"hint": "Steps per second, at most four per frame. 0 holds",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_view::rate",
					"parameter_enable": 1,
					"patching_rect": [
						406.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						104.0,
						118.0,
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
							"parameter_longname": "rate",
							"parameter_mmax": 60.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "rate",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "rate"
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
						95.0,
						100.0,
						46.0,
						18.0
					],
					"text": "Rate",
					"textjustification": 1,
					"varname": "lbl_rate"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Width of the patch edge in the picture. 0 is hard-edged",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_view::p_soft",
					"parameter_enable": 1,
					"patching_rect": [
						470.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						194.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.3
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "p_soft",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "p_soft",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "p_soft"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "p_soft",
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
						3.0,
						176.0,
						46.0,
						18.0
					],
					"text": "Soft",
					"textjustification": 1,
					"varname": "lbl_p_soft"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Cells across the width (capped at the render width). A change restarts",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_seed::cells",
					"parameter_enable": 1,
					"patching_rect": [
						542.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						52.0,
						194.0,
						40.0,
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
							"parameter_mmax": 512.0,
							"parameter_mmin": 16.0,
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
					"id": "obj-715",
					"maxclass": "attrui",
					"attr": "cells",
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
					"id": "obj-716",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						368.0,
						68.0,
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
						530.0,
						392.0,
						68.0,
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
						530.0,
						416.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-719",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						440.0,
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
						49.0,
						176.0,
						46.0,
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
						991.5,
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
					"id": "obj-45",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						991.5,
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
						1016.0,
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
						1016.0,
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
						1046.0,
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
						1016.0,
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
						1046.0,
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
						1076.0,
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
						1076.0,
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
						130.0,
						936.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-1",
					"maxclass": "newobj",
					"text": "t b b b b b b b b",
					"numinlets": 1,
					"numoutlets": 8,
					"outlettype": [
						"bang",
						"bang",
						"bang",
						"bang",
						"bang",
						"bang",
						"bang",
						"bang"
					],
					"patching_rect": [
						130.0,
						976.0,
						130.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-80",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						1006.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-81",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1006.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-82",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						250.0,
						1006.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-83",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						310.0,
						1006.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-84",
					"maxclass": "newobj",
					"text": "> 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						530.0,
						1356.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-85",
					"maxclass": "newobj",
					"text": "> 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						580.0,
						1356.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-86",
					"maxclass": "newobj",
					"text": "> 2",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						630.0,
						1356.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-87",
					"maxclass": "newobj",
					"text": "> 3",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						680.0,
						1356.0,
						40.0,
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
						130.0,
						1036.0,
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
						130.0,
						1066.0,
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
						220.0,
						1066.0,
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
						130.0,
						1096.0,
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
						130.0,
						1126.0,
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
						130.0,
						1156.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-30",
					"maxclass": "newobj",
					"text": "t b b",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						"bang"
					],
					"patching_rect": [
						330.0,
						936.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-31",
					"maxclass": "newobj",
					"text": "i",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						330.0,
						1156.0,
						30.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-32",
					"maxclass": "newobj",
					"text": "i",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						430.0,
						976.0,
						30.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-33",
					"maxclass": "newobj",
					"text": "t i i",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"int",
						"int"
					],
					"patching_rect": [
						330.0,
						1196.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-34",
					"maxclass": "newobj",
					"text": "expr ($i1 - $i2 + 1048576) % 1048576",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						330.0,
						1236.0,
						210.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-35",
					"maxclass": "newobj",
					"text": "prepend param tick_base",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						1016.0,
						140.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-36",
					"maxclass": "newobj",
					"text": "minimum 4",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						330.0,
						1276.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-37",
					"maxclass": "newobj",
					"text": "prepend param n_steps",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						1316.0,
						130.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-38",
					"maxclass": "newobj",
					"text": "expr $i1 / 1024.",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"float"
					],
					"patching_rect": [
						530.0,
						1236.0,
						100.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-39",
					"maxclass": "newobj",
					"text": "prepend param phase",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						1276.0,
						120.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-70",
					"maxclass": "message",
					"text": "param stage_k 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						730.0,
						936.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-71",
					"maxclass": "message",
					"text": "param stage_k 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						730.0,
						966.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-72",
					"maxclass": "message",
					"text": "param stage_k 2",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						730.0,
						996.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-73",
					"maxclass": "message",
					"text": "param stage_k 3",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						730.0,
						1026.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-74",
					"maxclass": "message",
					"text": "param grat_freq 12",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						730.0,
						1076.0,
						110.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-20",
					"maxclass": "button",
					"patching_rect": [
						930.0,
						1016.0,
						24.0,
						24.0
					],
					"presentation": 1,
					"presentation_rect": [
						156.0,
						24.0,
						24.0,
						24.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"varname": "reset_button",
					"hint": "Start again from a new random state",
					"annotation": "Start again from a new random state"
				}
			},
			{
				"box": {
					"id": "obj-raw-21",
					"maxclass": "comment",
					"patching_rect": [
						960.0,
						1016.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						151.0,
						49.0,
						34.0,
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
						930.0,
						1076.0,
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
						970.0,
						1106.0,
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
						930.0,
						1136.0,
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
						690.0,
						1016.0,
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
						690.0,
						1046.0,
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
						690.0,
						1076.0,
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
						1390.0,
						1016.0,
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
						1390.0,
						1046.0,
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
						1390.0,
						1076.0,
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
						1390.0,
						1106.0,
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
						1390.0,
						1146.0,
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
						1570.0,
						1146.0,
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
						1390.0,
						1186.0,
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
						1390.0,
						1216.0,
						80.0,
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
						"p_rivalry",
						"hard_lines",
						0,
						1,
						11.5,
						0.0,
						"p_adapt",
						"fade_tail",
						0,
						1,
						57.5,
						0.0,
						"p_coupling",
						"agreement",
						0,
						1,
						103.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						1396.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						85.0,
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
						"p_noise",
						"grain_count",
						0,
						1,
						11.5,
						0.0,
						"p_balance",
						"a_to_b",
						-1,
						1,
						57.5,
						0.0,
						"rate",
						"speed_arrow",
						0,
						60,
						103.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						30.0,
						1416.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						161.0,
						190.0,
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
						2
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
						"obj-53",
						2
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
						"obj-54",
						2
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
						"obj-55",
						2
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
						2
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
						"obj-18",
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
						"obj-18",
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
						"obj-18",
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
						"obj-18",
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
						"obj-18",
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
						3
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
						"obj-53",
						3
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
						"obj-54",
						3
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
						"obj-55",
						3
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
						3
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-5",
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
						1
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
						1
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
						1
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
						1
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
						"obj-50",
						1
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
						"obj-50",
						1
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
						"obj-50",
						1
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
						"obj-50",
						1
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
						"obj-50",
						1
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
						1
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
						"obj-5",
						1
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
						1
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
						1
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
						"obj-51",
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
						"obj-52",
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
						"obj-52",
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
						"obj-52",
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
						"obj-52",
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
						"obj-52",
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
						"obj-51",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-53",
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
						"obj-54",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-5",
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
						7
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
						"obj-raw-1",
						6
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
						5
					],
					"destination": [
						"obj-raw-80",
						0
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
						"obj-raw-81",
						0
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
						"obj-raw-82",
						0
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
						"obj-raw-83",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-80",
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
						"obj-raw-81",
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
						"obj-raw-82",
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
						"obj-raw-83",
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
						"obj-raw-84",
						0
					],
					"destination": [
						"obj-raw-80",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-85",
						0
					],
					"destination": [
						"obj-raw-81",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-86",
						0
					],
					"destination": [
						"obj-raw-82",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-87",
						0
					],
					"destination": [
						"obj-raw-83",
						1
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
						"obj-50",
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
						"obj-5",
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
						"obj-35",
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
						"obj-raw-31",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-30",
						1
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
						"obj-raw-34",
						1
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
						"obj-52",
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
						"obj-53",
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
						"obj-raw-35",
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
						"obj-raw-30",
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
						"obj-raw-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-33",
						1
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
						"obj-raw-34",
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
						"obj-raw-37",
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
						"obj-raw-84",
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
						"obj-raw-85",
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
						"obj-raw-86",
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
						"obj-raw-87",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-raw-33",
						0
					],
					"destination": [
						"obj-raw-32",
						1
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
						"obj-5",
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
						"obj-raw-70",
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
						"obj-raw-71",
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
						"obj-raw-72",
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
						"obj-raw-73",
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
						"obj-raw-74",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-70",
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
						"obj-raw-71",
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
						"obj-raw-72",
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
						"obj-raw-73",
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
						"obj-raw-74",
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
						"obj-raw-24",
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
						"obj-raw-24",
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
						"obj-raw-24",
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
						"obj-raw-24",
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
						"obj-50",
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
						"obj-51",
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
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"p_rivalry",
				"p_rivalry",
				0
			],
			"obj-23": [
				"p_adapt",
				"p_adapt",
				0
			],
			"obj-26": [
				"p_coupling",
				"p_coupling",
				0
			],
			"obj-29": [
				"p_noise",
				"p_noise",
				0
			],
			"obj-32": [
				"p_balance",
				"p_balance",
				0
			],
			"obj-35": [
				"rate",
				"rate",
				0
			],
			"obj-38": [
				"p_soft",
				"p_soft",
				0
			],
			"obj-41": [
				"cells",
				"cells",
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