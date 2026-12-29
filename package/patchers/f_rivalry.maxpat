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
						1220.0,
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
						1220.0,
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
					"numoutlets": 12,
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
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						871.0,
						22.0
					],
					"text": "route rivalry adapt coupling noise balance rate soft cells mode color mix reset"
				}
			},
			{
				"box": {
					"id": "obj-55",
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
						498.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_hold @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_hold"
				}
			},
			{
				"box": {
					"id": "obj-56",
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
									"code": "// f_rivalry seed: the reset. Replaces the state with small random dominance and no adaptation when the tag texture is\n// behind the reset count, else passes the state through. in1 = the `r draw` bang (not read), in2 = the state (cold),\n// in3 = the tag texture (cold). out1 = the state, out2 = the tag: R = the last reset count applied, plus 2 (a fresh\n// texture reads 0 or 1, so it can never match). Mirror: rivalry_mirror.py `seed`.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\nParam cells(256);\nParam reset_num(1);        // 1 at load, so a fresh state seeds itself\nParam width(256);\nParam height(256);\nParam freq_mode(0);        // 1 = Frequency mode: a 256 x 256 grid\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nn = switch(freq_mode >= 0.5, 256, n);\nrows = switch(freq_mode >= 0.5, 256, rows);\nxi = floor(norm.x * n);\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nreset_tag = num + 2;\ntag_now = nearest(in3, norm).x;\nfresh = tag_now != reset_tag;\n\nout1 = vec(switch(fresh, 0.2 * rv_rand(xi, yi, 0, num, 11), nearest(in2, norm).x),\n           switch(fresh, 0.2 * rv_rand(xi, yi, 0, num, 12), nearest(in2, norm).y),\n           switch(fresh, 0, nearest(in2, norm).z), switch(fresh, 0, nearest(in2, norm).w));\nout2 = vec(reset_tag, 0, 0, 1);\n",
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
						548.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_seed @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_seed"
				}
			},
			{
				"box": {
					"id": "obj-57",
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
									"code": "// f_rivalry step: one competition step on the grid, float32, one texel per cell (.specify/stable/f_rivalry/plan.md).\n// Up to four of these are chained per frame (stage_k 0 .. 3); stage k runs only when stage_k < n_steps.\n// in1 = the `r draw` bang (not read), in2 = the state so far (cold), in3 = picture A, in4 = picture B (read only\n// when src_a / src_b say a texture is patched). The reset is the seed stage's job (codebox_seed.gen).\n//   out1: R = dominance A, G = dominance B, B = adaptation A, A = adaptation B   (each 0 .. 1)\n// Mirror: tests/modules/rivalry/rivalry_mirror.py (step, step_stage). The model is from memory; constants chosen there.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// dominance A / B of cell (cx, cy) of the n x rows grid, wrapping at the edges\nrv_dom_a(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x;\n}\n\nrv_dom_b(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam p_rivalry(0.3333);   // 0 .. 1, x 6: inhibition\nParam p_adapt(0.5);        // x 2: tiring\nParam p_coupling(0.3333);  // x 0.9: neighbor spread\nParam p_noise(0.2);        // plus a floor of 0.02\nParam p_balance(0);        // -1 .. 1, x 0.1\nParam cells(256);\nParam stage_k(0);          // 0 .. 3, which of the chained steps this is\nParam n_steps(1);          // 0 .. 4, steps this frame, from the patcher's clock\nParam tick_base(0);        // whole steps before this frame, 0 .. 1048575\nParam reset_num(1);        // the reset count: part of the noise hash, so a reset gives a new run\nParam src_a(0);            // set by vs_inState: 1 = picture A is patched\nParam src_b(0);\nParam width(256);\nParam height(256);\nParam freq_mode(0);        // 1 = Frequency mode: the state is a 256 x 256 spectrum and the drive is equal (spec_freq.md FR-002, FR-003)\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nn = switch(freq_mode >= 0.5, 256, n);\nrows = switch(freq_mode >= 0.5, 256, rows);\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nk_now = floor(stage_k + 0.5);\nruns = k_now < floor(n_steps + 0.5);\nt_now = floor(tick_base + 0.5) + k_now;\n\na_now = nearest(in2, norm).x;\nb_now = nearest(in2, norm).y;\nha_now = nearest(in2, norm).z;\nhb_now = nearest(in2, norm).w;\n\n// input strength: a patched picture's luma moves the drive by 0.25 per unit; a built-in picture is uniform\nlum_u = (xi + 0.5) / n + 0.00001;\nlum_v = (yi + 0.5) / rows + 0.00001;\nluma_a = 0.299 * sample(in3, vec(lum_u, lum_v)).x + 0.587 * sample(in3, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in3, vec(lum_u, lum_v)).z;\nluma_b = 0.299 * sample(in4, vec(lum_u, lum_v)).x + 0.587 * sample(in4, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in4, vec(lum_u, lum_v)).z;\ndrive_a = switch(src_a > 0.5 && freq_mode < 0.5, 1 + 0.25 * (luma_a - 1), 1);\ndrive_b = switch(src_b > 0.5 && freq_mode < 0.5, 1 + 0.25 * (luma_b - 1), 1);\n\nriv = p_rivalry * 6;\nad = p_adapt * 2;\nco = p_coupling * 0.9;\namp = p_noise + 0.02;\nbal = p_balance * 0.1;\nnm_a = 0.25 * (rv_dom_a(xi - 1, yi, n, rows) + rv_dom_a(xi + 1, yi, n, rows) + rv_dom_a(xi, yi - 1, n, rows)\n    + rv_dom_a(xi, yi + 1, n, rows));\nnm_b = 0.25 * (rv_dom_b(xi - 1, yi, n, rows) + rv_dom_b(xi + 1, yi, n, rows) + rv_dom_b(xi, yi - 1, n, rows)\n    + rv_dom_b(xi, yi + 1, n, rows));\nnoise_a = amp * (rv_rand(xi, yi, t_now, num, 21) - 0.5);\nnoise_b = amp * (rv_rand(xi, yi, t_now, num, 22) - 0.5);\n\n// a sigmoid of slope 8 about 0.5: 1 / (1 + exp(-8 (e - 0.5))) = 1 / (1 + exp(4 - 8 e))\ne_a = drive_a + bal - riv * b_now - ad * ha_now + co * nm_a + noise_a - 0.5;\ne_b = drive_b - bal - riv * a_now - ad * hb_now + co * nm_b + noise_b - 0.5;\nf_a = 1 / (1 + exp(clamp(4 - 8 * e_a, -60, 60)));\nf_b = 1 / (1 + exp(clamp(4 - 8 * e_b, -60, 60)));\na_step = a_now + 0.1 * (f_a - a_now);\nb_step = b_now + 0.1 * (f_b - b_now);\nha_step = ha_now + 0.1 * (a_step - ha_now) / 20;\nhb_step = hb_now + 0.1 * (b_step - hb_now) / 20;\n\na_next = switch(runs, a_step, a_now);\nb_next = switch(runs, b_step, b_now);\nha_next = switch(runs, ha_step, ha_now);\nhb_next = switch(runs, hb_step, hb_now);\n\nout1 = vec(a_next, b_next, ha_next, hb_next);\n",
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
						598.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_s0 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_s0"
				}
			},
			{
				"box": {
					"id": "obj-58",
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
									"code": "// f_rivalry step: one competition step on the grid, float32, one texel per cell (.specify/stable/f_rivalry/plan.md).\n// Up to four of these are chained per frame (stage_k 0 .. 3); stage k runs only when stage_k < n_steps.\n// in1 = the `r draw` bang (not read), in2 = the state so far (cold), in3 = picture A, in4 = picture B (read only\n// when src_a / src_b say a texture is patched). The reset is the seed stage's job (codebox_seed.gen).\n//   out1: R = dominance A, G = dominance B, B = adaptation A, A = adaptation B   (each 0 .. 1)\n// Mirror: tests/modules/rivalry/rivalry_mirror.py (step, step_stage). The model is from memory; constants chosen there.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// dominance A / B of cell (cx, cy) of the n x rows grid, wrapping at the edges\nrv_dom_a(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x;\n}\n\nrv_dom_b(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam p_rivalry(0.3333);   // 0 .. 1, x 6: inhibition\nParam p_adapt(0.5);        // x 2: tiring\nParam p_coupling(0.3333);  // x 0.9: neighbor spread\nParam p_noise(0.2);        // plus a floor of 0.02\nParam p_balance(0);        // -1 .. 1, x 0.1\nParam cells(256);\nParam stage_k(0);          // 0 .. 3, which of the chained steps this is\nParam n_steps(1);          // 0 .. 4, steps this frame, from the patcher's clock\nParam tick_base(0);        // whole steps before this frame, 0 .. 1048575\nParam reset_num(1);        // the reset count: part of the noise hash, so a reset gives a new run\nParam src_a(0);            // set by vs_inState: 1 = picture A is patched\nParam src_b(0);\nParam width(256);\nParam height(256);\nParam freq_mode(0);        // 1 = Frequency mode: the state is a 256 x 256 spectrum and the drive is equal (spec_freq.md FR-002, FR-003)\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nn = switch(freq_mode >= 0.5, 256, n);\nrows = switch(freq_mode >= 0.5, 256, rows);\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nk_now = floor(stage_k + 0.5);\nruns = k_now < floor(n_steps + 0.5);\nt_now = floor(tick_base + 0.5) + k_now;\n\na_now = nearest(in2, norm).x;\nb_now = nearest(in2, norm).y;\nha_now = nearest(in2, norm).z;\nhb_now = nearest(in2, norm).w;\n\n// input strength: a patched picture's luma moves the drive by 0.25 per unit; a built-in picture is uniform\nlum_u = (xi + 0.5) / n + 0.00001;\nlum_v = (yi + 0.5) / rows + 0.00001;\nluma_a = 0.299 * sample(in3, vec(lum_u, lum_v)).x + 0.587 * sample(in3, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in3, vec(lum_u, lum_v)).z;\nluma_b = 0.299 * sample(in4, vec(lum_u, lum_v)).x + 0.587 * sample(in4, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in4, vec(lum_u, lum_v)).z;\ndrive_a = switch(src_a > 0.5 && freq_mode < 0.5, 1 + 0.25 * (luma_a - 1), 1);\ndrive_b = switch(src_b > 0.5 && freq_mode < 0.5, 1 + 0.25 * (luma_b - 1), 1);\n\nriv = p_rivalry * 6;\nad = p_adapt * 2;\nco = p_coupling * 0.9;\namp = p_noise + 0.02;\nbal = p_balance * 0.1;\nnm_a = 0.25 * (rv_dom_a(xi - 1, yi, n, rows) + rv_dom_a(xi + 1, yi, n, rows) + rv_dom_a(xi, yi - 1, n, rows)\n    + rv_dom_a(xi, yi + 1, n, rows));\nnm_b = 0.25 * (rv_dom_b(xi - 1, yi, n, rows) + rv_dom_b(xi + 1, yi, n, rows) + rv_dom_b(xi, yi - 1, n, rows)\n    + rv_dom_b(xi, yi + 1, n, rows));\nnoise_a = amp * (rv_rand(xi, yi, t_now, num, 21) - 0.5);\nnoise_b = amp * (rv_rand(xi, yi, t_now, num, 22) - 0.5);\n\n// a sigmoid of slope 8 about 0.5: 1 / (1 + exp(-8 (e - 0.5))) = 1 / (1 + exp(4 - 8 e))\ne_a = drive_a + bal - riv * b_now - ad * ha_now + co * nm_a + noise_a - 0.5;\ne_b = drive_b - bal - riv * a_now - ad * hb_now + co * nm_b + noise_b - 0.5;\nf_a = 1 / (1 + exp(clamp(4 - 8 * e_a, -60, 60)));\nf_b = 1 / (1 + exp(clamp(4 - 8 * e_b, -60, 60)));\na_step = a_now + 0.1 * (f_a - a_now);\nb_step = b_now + 0.1 * (f_b - b_now);\nha_step = ha_now + 0.1 * (a_step - ha_now) / 20;\nhb_step = hb_now + 0.1 * (b_step - hb_now) / 20;\n\na_next = switch(runs, a_step, a_now);\nb_next = switch(runs, b_step, b_now);\nha_next = switch(runs, ha_step, ha_now);\nhb_next = switch(runs, hb_step, hb_now);\n\nout1 = vec(a_next, b_next, ha_next, hb_next);\n",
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
						648.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_s1 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_s1"
				}
			},
			{
				"box": {
					"id": "obj-59",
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
									"code": "// f_rivalry step: one competition step on the grid, float32, one texel per cell (.specify/stable/f_rivalry/plan.md).\n// Up to four of these are chained per frame (stage_k 0 .. 3); stage k runs only when stage_k < n_steps.\n// in1 = the `r draw` bang (not read), in2 = the state so far (cold), in3 = picture A, in4 = picture B (read only\n// when src_a / src_b say a texture is patched). The reset is the seed stage's job (codebox_seed.gen).\n//   out1: R = dominance A, G = dominance B, B = adaptation A, A = adaptation B   (each 0 .. 1)\n// Mirror: tests/modules/rivalry/rivalry_mirror.py (step, step_stage). The model is from memory; constants chosen there.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// dominance A / B of cell (cx, cy) of the n x rows grid, wrapping at the edges\nrv_dom_a(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x;\n}\n\nrv_dom_b(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam p_rivalry(0.3333);   // 0 .. 1, x 6: inhibition\nParam p_adapt(0.5);        // x 2: tiring\nParam p_coupling(0.3333);  // x 0.9: neighbor spread\nParam p_noise(0.2);        // plus a floor of 0.02\nParam p_balance(0);        // -1 .. 1, x 0.1\nParam cells(256);\nParam stage_k(0);          // 0 .. 3, which of the chained steps this is\nParam n_steps(1);          // 0 .. 4, steps this frame, from the patcher's clock\nParam tick_base(0);        // whole steps before this frame, 0 .. 1048575\nParam reset_num(1);        // the reset count: part of the noise hash, so a reset gives a new run\nParam src_a(0);            // set by vs_inState: 1 = picture A is patched\nParam src_b(0);\nParam width(256);\nParam height(256);\nParam freq_mode(0);        // 1 = Frequency mode: the state is a 256 x 256 spectrum and the drive is equal (spec_freq.md FR-002, FR-003)\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nn = switch(freq_mode >= 0.5, 256, n);\nrows = switch(freq_mode >= 0.5, 256, rows);\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nk_now = floor(stage_k + 0.5);\nruns = k_now < floor(n_steps + 0.5);\nt_now = floor(tick_base + 0.5) + k_now;\n\na_now = nearest(in2, norm).x;\nb_now = nearest(in2, norm).y;\nha_now = nearest(in2, norm).z;\nhb_now = nearest(in2, norm).w;\n\n// input strength: a patched picture's luma moves the drive by 0.25 per unit; a built-in picture is uniform\nlum_u = (xi + 0.5) / n + 0.00001;\nlum_v = (yi + 0.5) / rows + 0.00001;\nluma_a = 0.299 * sample(in3, vec(lum_u, lum_v)).x + 0.587 * sample(in3, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in3, vec(lum_u, lum_v)).z;\nluma_b = 0.299 * sample(in4, vec(lum_u, lum_v)).x + 0.587 * sample(in4, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in4, vec(lum_u, lum_v)).z;\ndrive_a = switch(src_a > 0.5 && freq_mode < 0.5, 1 + 0.25 * (luma_a - 1), 1);\ndrive_b = switch(src_b > 0.5 && freq_mode < 0.5, 1 + 0.25 * (luma_b - 1), 1);\n\nriv = p_rivalry * 6;\nad = p_adapt * 2;\nco = p_coupling * 0.9;\namp = p_noise + 0.02;\nbal = p_balance * 0.1;\nnm_a = 0.25 * (rv_dom_a(xi - 1, yi, n, rows) + rv_dom_a(xi + 1, yi, n, rows) + rv_dom_a(xi, yi - 1, n, rows)\n    + rv_dom_a(xi, yi + 1, n, rows));\nnm_b = 0.25 * (rv_dom_b(xi - 1, yi, n, rows) + rv_dom_b(xi + 1, yi, n, rows) + rv_dom_b(xi, yi - 1, n, rows)\n    + rv_dom_b(xi, yi + 1, n, rows));\nnoise_a = amp * (rv_rand(xi, yi, t_now, num, 21) - 0.5);\nnoise_b = amp * (rv_rand(xi, yi, t_now, num, 22) - 0.5);\n\n// a sigmoid of slope 8 about 0.5: 1 / (1 + exp(-8 (e - 0.5))) = 1 / (1 + exp(4 - 8 e))\ne_a = drive_a + bal - riv * b_now - ad * ha_now + co * nm_a + noise_a - 0.5;\ne_b = drive_b - bal - riv * a_now - ad * hb_now + co * nm_b + noise_b - 0.5;\nf_a = 1 / (1 + exp(clamp(4 - 8 * e_a, -60, 60)));\nf_b = 1 / (1 + exp(clamp(4 - 8 * e_b, -60, 60)));\na_step = a_now + 0.1 * (f_a - a_now);\nb_step = b_now + 0.1 * (f_b - b_now);\nha_step = ha_now + 0.1 * (a_step - ha_now) / 20;\nhb_step = hb_now + 0.1 * (b_step - hb_now) / 20;\n\na_next = switch(runs, a_step, a_now);\nb_next = switch(runs, b_step, b_now);\nha_next = switch(runs, ha_step, ha_now);\nhb_next = switch(runs, hb_step, hb_now);\n\nout1 = vec(a_next, b_next, ha_next, hb_next);\n",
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
						698.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_s2 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_s2"
				}
			},
			{
				"box": {
					"id": "obj-60",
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
									"code": "// f_rivalry step: one competition step on the grid, float32, one texel per cell (.specify/stable/f_rivalry/plan.md).\n// Up to four of these are chained per frame (stage_k 0 .. 3); stage k runs only when stage_k < n_steps.\n// in1 = the `r draw` bang (not read), in2 = the state so far (cold), in3 = picture A, in4 = picture B (read only\n// when src_a / src_b say a texture is patched). The reset is the seed stage's job (codebox_seed.gen).\n//   out1: R = dominance A, G = dominance B, B = adaptation A, A = adaptation B   (each 0 .. 1)\n// Mirror: tests/modules/rivalry/rivalry_mirror.py (step, step_stage). The model is from memory; constants chosen there.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// cube mod 4091: a one-to-one shuffle of 0 .. 4090; every intermediate stays below 2^24\nrv_cube(h) {\n    return rv_mod(rv_mod(h * h, 4091) * h, 4091);\n}\n\n// one chain over three whole numbers and two salts\nrv_chain(p, q, t, salt, num) {\n    h = rv_cube(rv_mod(p + salt, 4091));\n    h = rv_cube(rv_mod(h + q + 1709, 4091));\n    h = rv_cube(rv_mod(h + rv_mod(t, 4091) + num, 4091));\n    h = rv_cube(rv_mod(h + floor(t / 4091) + 2939, 4091));\n    return rv_cube(rv_mod(h + p * 7 + q * 13, 4091));\n}\n\n// a number in [0, 1) per cell, step, reset count and stream (11, 12 seed A and B; 21, 22 noise on A and B)\nrv_rand(x, y, t, num, stream) {\n    salt = rv_mod(stream * 1367 + 577, 4091);\n    num_mod = rv_mod(rv_mod(num, 4091) * 911, 4091);   // num * 911 alone can pass 2^24\n    h1 = rv_chain(x, y, t, salt, num_mod);\n    h2 = rv_chain(y, x, t, rv_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// dominance A / B of cell (cx, cy) of the n x rows grid, wrapping at the edges\nrv_dom_a(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x;\n}\n\nrv_dom_b(cx, cy, n, rows) {\n    wx = switch(cx < 0, n - 1, switch(cx >= n, 0, cx));\n    wy = switch(cy < 0, rows - 1, switch(cy >= rows, 0, cy));\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam p_rivalry(0.3333);   // 0 .. 1, x 6: inhibition\nParam p_adapt(0.5);        // x 2: tiring\nParam p_coupling(0.3333);  // x 0.9: neighbor spread\nParam p_noise(0.2);        // plus a floor of 0.02\nParam p_balance(0);        // -1 .. 1, x 0.1\nParam cells(256);\nParam stage_k(0);          // 0 .. 3, which of the chained steps this is\nParam n_steps(1);          // 0 .. 4, steps this frame, from the patcher's clock\nParam tick_base(0);        // whole steps before this frame, 0 .. 1048575\nParam reset_num(1);        // the reset count: part of the noise hash, so a reset gives a new run\nParam src_a(0);            // set by vs_inState: 1 = picture A is patched\nParam src_b(0);\nParam width(256);\nParam height(256);\nParam freq_mode(0);        // 1 = Frequency mode: the state is a 256 x 256 spectrum and the drive is equal (spec_freq.md FR-002, FR-003)\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nn = switch(freq_mode >= 0.5, 256, n);\nrows = switch(freq_mode >= 0.5, 256, rows);\nxi = floor(norm.x * n);    // one texel per cell: the patcher sizes this texture n x rows\nyi = floor(norm.y * rows);\nnum = floor(reset_num + 0.5);\nk_now = floor(stage_k + 0.5);\nruns = k_now < floor(n_steps + 0.5);\nt_now = floor(tick_base + 0.5) + k_now;\n\na_now = nearest(in2, norm).x;\nb_now = nearest(in2, norm).y;\nha_now = nearest(in2, norm).z;\nhb_now = nearest(in2, norm).w;\n\n// input strength: a patched picture's luma moves the drive by 0.25 per unit; a built-in picture is uniform\nlum_u = (xi + 0.5) / n + 0.00001;\nlum_v = (yi + 0.5) / rows + 0.00001;\nluma_a = 0.299 * sample(in3, vec(lum_u, lum_v)).x + 0.587 * sample(in3, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in3, vec(lum_u, lum_v)).z;\nluma_b = 0.299 * sample(in4, vec(lum_u, lum_v)).x + 0.587 * sample(in4, vec(lum_u, lum_v)).y\n    + 0.114 * sample(in4, vec(lum_u, lum_v)).z;\ndrive_a = switch(src_a > 0.5 && freq_mode < 0.5, 1 + 0.25 * (luma_a - 1), 1);\ndrive_b = switch(src_b > 0.5 && freq_mode < 0.5, 1 + 0.25 * (luma_b - 1), 1);\n\nriv = p_rivalry * 6;\nad = p_adapt * 2;\nco = p_coupling * 0.9;\namp = p_noise + 0.02;\nbal = p_balance * 0.1;\nnm_a = 0.25 * (rv_dom_a(xi - 1, yi, n, rows) + rv_dom_a(xi + 1, yi, n, rows) + rv_dom_a(xi, yi - 1, n, rows)\n    + rv_dom_a(xi, yi + 1, n, rows));\nnm_b = 0.25 * (rv_dom_b(xi - 1, yi, n, rows) + rv_dom_b(xi + 1, yi, n, rows) + rv_dom_b(xi, yi - 1, n, rows)\n    + rv_dom_b(xi, yi + 1, n, rows));\nnoise_a = amp * (rv_rand(xi, yi, t_now, num, 21) - 0.5);\nnoise_b = amp * (rv_rand(xi, yi, t_now, num, 22) - 0.5);\n\n// a sigmoid of slope 8 about 0.5: 1 / (1 + exp(-8 (e - 0.5))) = 1 / (1 + exp(4 - 8 e))\ne_a = drive_a + bal - riv * b_now - ad * ha_now + co * nm_a + noise_a - 0.5;\ne_b = drive_b - bal - riv * a_now - ad * hb_now + co * nm_b + noise_b - 0.5;\nf_a = 1 / (1 + exp(clamp(4 - 8 * e_a, -60, 60)));\nf_b = 1 / (1 + exp(clamp(4 - 8 * e_b, -60, 60)));\na_step = a_now + 0.1 * (f_a - a_now);\nb_step = b_now + 0.1 * (f_b - b_now);\nha_step = ha_now + 0.1 * (a_step - ha_now) / 20;\nhb_step = hb_now + 0.1 * (b_step - hb_now) / 20;\n\na_next = switch(runs, a_step, a_now);\nb_next = switch(runs, b_step, b_now);\nha_next = switch(runs, ha_step, ha_now);\nhb_next = switch(runs, hb_step, hb_now);\n\nout1 = vec(a_next, b_next, ha_next, hb_next);\n",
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
						748.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_s3 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_s3"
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
						598.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_htag @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_htag"
				}
			},
			{
				"box": {
					"id": "obj-62",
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
									"code": "// codebox_gm_w.gen -- f_rivalry Seamless mode, stage w: rivalry's own weight (the smoothstep of the dominance difference A - B,\n// widened by Soft) evaluated at the centers of the 256 x 256 grid texels. The same arithmetic as codebox_view.gen at norm = the\n// grid texel center, so at the grid texels the grid weight equals the view's weight; it is NOT a box average of the full-size\n// weight (the mirror takes it as `wgrid`).\n// Mirror: gradmix_mirror.gradmix(..., wgrid=...) / rivalry_mirror.mix's weight at the grid centers. Spec D4, T006.\n//\n// Inputs: in1 = `r draw` bang (unused; sizes this pix), in2 = the state (R = dominance A, G = dominance B; cold, from the\n// last stage that ran this frame). Output: vec(w, 0, 0, 0).\n// rv_mod and rv_diff are the view's functions (a mod m exact where the GPU's division is one bit off; dominance A - B of a\n// cell, wrapping at the edges).\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\nrv_diff(cx, cy, n, rows) {\n    wx = rv_mod(cx, n);\n    wy = rv_mod(cy, rows);\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x - nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam cells(256);\nParam p_soft(0.3);\nParam width(256);\nParam height(256);\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\n\ngx = norm.x * n - 0.5;\ngy = norm.y * rows - 0.5;\nx0 = floor(gx);\ny0 = floor(gy);\nfx = gx - x0;\nfy = gy - y0;\nd_top = rv_diff(x0, y0, n, rows) * (1 - fx) + rv_diff(x0 + 1, y0, n, rows) * fx;\nd_bot = rv_diff(x0, y0 + 1, n, rows) * (1 - fx) + rv_diff(x0 + 1, y0 + 1, n, rows) * fx;\nd = d_top * (1 - fy) + d_bot * fy;\nwd = 0.02 + p_soft * 0.5;\nt_edge = clamp(d / (2 * wd) + 0.5, 0, 1);\nout1 = vec(t_edge * t_edge * (3 - 2 * t_edge), 0, 0, 0);\n",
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
						798.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_gmw @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_gmw"
				}
			},
			{
				"box": {
					"id": "obj-63",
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
									"code": "// codebox_gm_mind.gen -- f_rivalry Seamless mode, stage mind: the DIFFERENCE A - B of the two pictures on the 256 x 256 grid (box\n// average), per channel plus luma. A picture that is not patched is rivalry's built-in grating (the same formula as codebox_view.gen).\n// Mirror: gradmix_mirror.stage_mind (minify of a - b; the box average is linear). Spec .specify/stable/f_gradmix/ (D4), plan, T006.\n//\n// Inputs: in1 = `r draw` bang (unused; sizes this pix), in2 = picture A, in3 = picture B (both via vs_inState).\n// Output: vec(dR, dG, dB, dL), dL = Rec.709 luma of the difference (the weights sum to 1; linear).\n//   - each grid texel is the mean of 8 x 8 nearest() taps (exact at integer factors of the grid up to 8)\n//   - gratings at plus and minus 45 degrees, in picture-height units (width / height from the patcher), as the view\n//   - the integer texel index is floor(norm * N), never `cell`\nParam src_a(0);\nParam src_b(0);\nParam phase(0);\nParam grat_freq(12);\nParam width(256);\nParam height(256);\n\nN = 256;\nix = floor(norm.x * N);\niy = floor(norm.y * N);\nasp = floor(width + 0.5) / floor(height + 0.5);\n\ndr = 0;\ndg = 0;\ndb = 0;\nfor (q = 0; q < 64; q += 1) {\n\tux = (ix + (mod(q, 8) + 0.5) / 8) / N;\n\tuy = (iy + (floor(q / 8) + 0.5) / 8) / N;\n\tuv = vec(ux, uy);\n\tap = ux * asp;\n\tga = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap + uy) * 0.70710678 + phase));\n\tgb = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap - uy) * 0.70710678 - phase));\n\tdr += switch(src_a > 0.5, nearest(in2, uv).x, ga) - switch(src_b > 0.5, nearest(in3, uv).x, 0.15 * gb);\n\tdg += switch(src_a > 0.5, nearest(in2, uv).y, 0.55 * ga) - switch(src_b > 0.5, nearest(in3, uv).y, 0.55 * gb);\n\tdb += switch(src_a > 0.5, nearest(in2, uv).z, 0.2 * ga) - switch(src_b > 0.5, nearest(in3, uv).z, gb);\n}\ndr = dr / 64;\ndg = dg / 64;\ndb = db / 64;\nout1 = vec(dr, dg, db, 0.2126 * dr + 0.7152 * dg + 0.0722 * db);\n",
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
						250.0,
						498.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_gmd @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_gmd"
				}
			},
			{
				"box": {
					"id": "obj-64",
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
									"code": "// codebox_gm_rhs.gen -- f_rivalry Seamless mode, stage rhs: the right-hand side of the Poisson solve, - div(D grad w), per channel and luma, on the grid.\n// Mirror: gradmix_mirror.rhs_of (shifted form) with periodic reads (Wrap). D(i + 1) is the difference read one cell AHEAD:\n// the discrete product rule for forward differences (without the shift the rebuild is wrong by 0.17, test_gradmix mutation).\n//\n// Inputs: in1 = D grid (vec(dR, dG, dB, dL), from mind), in2 = w grid (R, from w; cold: the w stage must run before mind in the draw order).\n//   wx(i) = w(i + 1) - w(i);  dxp = D(i + 1) wx(i);  dxm = D(i) wx(i - 1) = D(i) (w(i) - w(i - 1));  likewise in y\n//   rhs = 0 - (dxp - dxm + dyp - dym)       (div by backward differences; never a bare unary minus)\n// Output: vec(rR, rG, rB, rL): u = R + iG, v = B + iL for the forward pair.\n//   - neighbors wrap with mod(); the integer index is floor(norm * N), never `cell`\nN = 256;\nix = floor(norm.x * N);\niy = floor(norm.y * N);\nxp = mod(ix + 1, N);\nxm = mod(ix + N - 1, N);\nyp = mod(iy + 1, N);\nym = mod(iy + N - 1, N);\n\nc0 = vec((ix + 0.5) / N, (iy + 0.5) / N);\ncxp = vec((xp + 0.5) / N, (iy + 0.5) / N);\ncxm = vec((xm + 0.5) / N, (iy + 0.5) / N);\ncyp = vec((ix + 0.5) / N, (yp + 0.5) / N);\ncym = vec((ix + 0.5) / N, (ym + 0.5) / N);\n\nw0 = nearest(in2, c0).x;\nwxp = nearest(in2, cxp).x - w0;\nwxm = w0 - nearest(in2, cxm).x;\nwyp = nearest(in2, cyp).x - w0;\nwym = w0 - nearest(in2, cym).x;\n\nr0 = 0 - ((nearest(in1, cxp).x * wxp - nearest(in1, c0).x * wxm) + (nearest(in1, cyp).x * wyp - nearest(in1, c0).x * wym));\nr1 = 0 - ((nearest(in1, cxp).y * wxp - nearest(in1, c0).y * wxm) + (nearest(in1, cyp).y * wyp - nearest(in1, c0).y * wym));\nr2 = 0 - ((nearest(in1, cxp).z * wxp - nearest(in1, c0).z * wxm) + (nearest(in1, cyp).z * wyp - nearest(in1, c0).z * wym));\nr3 = 0 - ((nearest(in1, cxp).w * wxp - nearest(in1, c0).w * wxm) + (nearest(in1, cyp).w * wyp - nearest(in1, c0).w * wym));\nout1 = vec(r0, r1, r2, r3);\n",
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
						848.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_gmr @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_gmr"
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
									"code": "// codebox_gm_dft_fx.gen -- f_rivalry stage 1: forward DFT along x.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis x (gradmix_mirror.py; inverse=0).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.x * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec((n + 0.5) / N, norm.y);\n\tang = 0 - twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3);\n",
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
						898.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_gfx @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_gfx"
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
									"code": "// codebox_gm_dft_fy.gen -- f_rivalry stage 2: forward DFT along y.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis y (gradmix_mirror.py; inverse=0).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.y * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec(norm.x, (n + 0.5) / N);\n\tang = 0 - twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3);\n",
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
						948.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_gfy @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_gfy"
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
									"code": "// codebox_gm_solve.gen -- f_rivalry Seamless mode, stage solve: the per-bin Poisson solve. Divide by the discrete Laplacian's symbol, the (0, 0) bin zeroed.\n// Mirror: gradmix_mirror.poisson (lam = (2 cos(2 pi kx / N) - 2) + (2 cos(2 pi ky / N) - 2); the correction has mean 0).\n//\n// Input: in1 = the spectrum after fx, fy (R,G = u, B,A = v). Output: the same packing, each component divided by lam; the\n// symbol is real, so u and v divide as two complex numbers by one real. lam is zero only at (0, 0); that bin is zeroed.\n//   - bin index floor(norm * N), never `cell`; twiddle angle reduced with mod() before the cosine\nN = 256;\nkx = floor(norm.x * N);\nky = floor(norm.y * N);\nlam = (2 * cos(twopi * kx / N) - 2) + (2 * cos(twopi * ky / N) - 2);\ndc = switch(kx + ky < 0.5, 1, 0);\nkeep = 1 - dc;\nilam = keep / switch(dc > 0.5, 1, lam);\nout1 = vec(nearest(in1, norm).x * ilam, nearest(in1, norm).y * ilam, nearest(in1, norm).z * ilam, nearest(in1, norm).w * ilam);\n",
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
						998.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_gsv @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_gsv"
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
									"code": "// codebox_gm_dft_iy.gen -- f_rivalry stage 4: inverse DFT along y.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis y (gradmix_mirror.py; inverse=1).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.y * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec(norm.x, (n + 0.5) / N);\n\tang = twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3) / N;\n",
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
						1048.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_giy @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_giy"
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
									"code": "// codebox_gm_dft_ix.gen -- f_rivalry stage 5: inverse DFT along x, four real channels + NaN/Inf guard.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis x (gradmix_mirror.py; inverse=1).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.x * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec((n + 0.5) / N, norm.y);\n\tang = twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\n// inverse along x is the last transform: all four real channels are kept. Non-finite values are zapped so a NaN cannot spread.\nr0 = acc0 / N;\nr1 = acc1 / N;\nr2 = acc2 / N;\nr3 = acc3 / N;\nr0 = switch(abs(r0) < 1e30, r0, 0);\nr1 = switch(abs(r1) < 1e30, r1, 0);\nr2 = switch(abs(r2) < 1e30, r2, 0);\nr3 = switch(abs(r3) < 1e30, r3, 0);\nout1 = vec(r0, r1, r2, r3);\n",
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
						1098.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_gix @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_gix"
				}
			},
			{
				"box": {
					"id": "obj-70",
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
									"code": "// codebox_fq_wth.gen -- f_rivalry Frequency mode, stage wth: the weight over frequency, first half. The widened dominance difference,\n// made symmetric about DC and blurred along x (Gaussian, sigma 3 bins, radius 9, wrapped).\n// Mirror: freq_mirror.widen, hermitian, blur. herm(blur(x)) = blur(herm(x)) because the kernel is symmetric and the grid periodic\n// (tested in test_freq.py), so the symmetrizing is done here, once, before the blur.\n//\n// Inputs: in1 = `r draw` bang (unused; sizes this pix), in2 = the state (spectrum, 256 x 256, centred; R = dominance A, G = B).\n// Output: vec(blurred along x, 0, 0, 0). The widening is the smoothstep of codebox_view.gen with Soft fixed at 0.8 (width 0.42).\n//   - texel j has bin -k at texel (256 - j) mod 256, in both axes\n//   - the integer texel index is floor(norm * N), never `cell`\nwiden(d) {\n    t = clamp(d / 0.84 + 0.5, 0, 1);\n    return t * t * (3 - 2 * t);\n}\n\nN = 256;\njx = floor(norm.x * N);\njy = floor(norm.y * N);\nmy = mod(N - jy, N);\n\nacc = 0;\nfor (i = 0; i < 19; i += 1) {\n\td = i - 9;\n\tk = exp(0 - 0.5 * d * d / 9);\n\tcx = mod(jx + d + N, N);\n\tmx = mod(N - cx, N);\n\td1 = nearest(in2, vec((cx + 0.5) / N, (jy + 0.5) / N)).x - nearest(in2, vec((cx + 0.5) / N, (jy + 0.5) / N)).y;\n\td2 = nearest(in2, vec((mx + 0.5) / N, (my + 0.5) / N)).x - nearest(in2, vec((mx + 0.5) / N, (my + 0.5) / N)).y;\n\tacc += k * 0.5 * (widen(d1) + widen(d2));\n}\nout1 = vec(acc / 7.5088607, 0, 0, 0);\n",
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
						250.0,
						798.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_fwh @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_fwh"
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
									"code": "// codebox_fq_wtv.gen -- f_rivalry Frequency mode, stage wtv: the weight over frequency, second half. The Gaussian (sigma 3 bins,\n// radius 9, wrapped) along y of the stage wth output. Together wth and wtv are freq_mirror.fwt: hermitian(blur(widen(A - B))).\n// The symmetrizing was done in wth before the x blur; blur and symmetrizing commute (kernel symmetric, grid periodic; test_freq.py).\n//\n// Inputs: in1 = the wth output (R = weight blurred along x; the hot inlet).\n// Output: vec(w, 0, 0, 0): the weight over frequency, centred grid (texel j is bin j - 128), A leads where high.\n//   - the integer texel index is floor(norm * N), never `cell`\nN = 256;\njx = floor(norm.x * N);\njy = floor(norm.y * N);\n\nacc = 0;\nfor (i = 0; i < 19; i += 1) {\n\td = i - 9;\n\tk = exp(0 - 0.5 * d * d / 9);\n\tcy = mod(jy + d + N, N);\n\tacc += k * nearest(in1, vec((jx + 0.5) / N, (cy + 0.5) / N)).x;\n}\nout1 = vec(acc / 7.5088607, 0, 0, 0);\n",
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
						250.0,
						848.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_fwv @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_fwv"
				}
			},
			{
				"box": {
					"id": "obj-72",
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
									"code": "// codebox_fq_pica.gen -- f_rivalry Frequency mode, stage pica: the two pictures reduced to 128 x 128 (box average), mirrored to the\n// 256 x 256 grid and packed for the forward transform, channels R and G. Spec .specify/stable/f_rivalry/spec_freq.md (D1, D2), plan_freq.md.\n// Mirror: freq_mirror.fpic_rgb (the reduction is gradmix_mirror.minify to 128, the mirror is gradmix_mirror.mirror_pad).\n//\n// Inputs: in1 = `r draw` bang (unused; sizes this pix), in2 = picture A, in3 = picture B (both via vs_inState). An unpatched picture\n// is rivalry's built-in grating (the formula of codebox_view.gen).\n// Output: vec(A_R, B_R, A_G, B_G): field u = A_R + i B_R in (R,G), field v = A_G + i B_G in (B,A).\n//   - grid texel (ix, iy) of 256 reads reduced texel (rx, ry), rx = ix for ix < 128, else 255 - ix (the mirror)\n//   - each reduced texel is the mean of 8 x 8 nearest() taps over its 1/128 of the frame\n//   - the integer texel index is floor(norm * N), never `cell`\nParam src_a(0);\nParam src_b(0);\nParam phase(0);\nParam grat_freq(12);\nParam width(256);\nParam height(256);\n\nN = 256;\nix = floor(norm.x * N);\niy = floor(norm.y * N);\nrx = switch(ix < 128, ix, 255 - ix);\nry = switch(iy < 128, iy, 255 - iy);\nasp = floor(width + 0.5) / floor(height + 0.5);\n\nar = 0;\nbr = 0;\nag = 0;\nbg = 0;\nfor (q = 0; q < 64; q += 1) {\n\tux = (rx + (mod(q, 8) + 0.5) / 8) / 128;\n\tuy = (ry + (floor(q / 8) + 0.5) / 8) / 128;\n\tuv = vec(ux, uy);\n\tap = ux * asp;\n\tga = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap + uy) * 0.70710678 + phase));\n\tgb = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap - uy) * 0.70710678 - phase));\n\tar += switch(src_a > 0.5, nearest(in2, uv).x, ga);\n\tag += switch(src_a > 0.5, nearest(in2, uv).y, 0.55 * ga);\n\tbr += switch(src_b > 0.5, nearest(in3, uv).x, 0.15 * gb);\n\tbg += switch(src_b > 0.5, nearest(in3, uv).y, 0.55 * gb);\n}\nout1 = vec(ar / 64, br / 64, ag / 64, bg / 64);\n",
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
						470.0,
						498.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_fpa @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_fpa"
				}
			},
			{
				"box": {
					"id": "obj-73",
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
									"code": "// codebox_fq_picb.gen -- f_rivalry Frequency mode, stage picb: as codebox_fq_pica.gen for the blue channel.\n// Mirror: freq_mirror.fpic_rgb, channel 2. Output: vec(A_B, B_B, 0, 0): field u = A_B + i B_B in (R,G).\n// Inputs: in1 = `r draw` bang (unused; sizes this pix), in2 = picture A, in3 = picture B (both via vs_inState).\nParam src_a(0);\nParam src_b(0);\nParam phase(0);\nParam grat_freq(12);\nParam width(256);\nParam height(256);\n\nN = 256;\nix = floor(norm.x * N);\niy = floor(norm.y * N);\nrx = switch(ix < 128, ix, 255 - ix);\nry = switch(iy < 128, iy, 255 - iy);\nasp = floor(width + 0.5) / floor(height + 0.5);\n\nab = 0;\nbb = 0;\nfor (q = 0; q < 64; q += 1) {\n\tux = (rx + (mod(q, 8) + 0.5) / 8) / 128;\n\tuy = (ry + (floor(q / 8) + 0.5) / 8) / 128;\n\tuv = vec(ux, uy);\n\tap = ux * asp;\n\tga = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap + uy) * 0.70710678 + phase));\n\tgb = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap - uy) * 0.70710678 - phase));\n\tab += switch(src_a > 0.5, nearest(in2, uv).z, 0.2 * ga);\n\tbb += switch(src_b > 0.5, nearest(in3, uv).z, gb);\n}\nout1 = vec(ab / 64, bb / 64, 0, 0);\n",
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
						690.0,
						498.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_fpb @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_fpb"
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
									"code": "// codebox_gm_dft_fx.gen -- f_rivalry stage 1: forward DFT along x.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis x (gradmix_mirror.py; inverse=0).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.x * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec((n + 0.5) / N, norm.y);\n\tang = 0 - twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3);\n",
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
						250.0,
						548.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_ffx1 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_ffx1"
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
									"code": "// codebox_gm_dft_fy.gen -- f_rivalry stage 2: forward DFT along y.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis y (gradmix_mirror.py; inverse=0).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.y * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec(norm.x, (n + 0.5) / N);\n\tang = 0 - twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3);\n",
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
						470.0,
						598.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_ffy1 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_ffy1"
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
									"code": "// codebox_gm_dft_fx.gen -- f_rivalry stage 1: forward DFT along x.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis x (gradmix_mirror.py; inverse=0).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.x * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec((n + 0.5) / N, norm.y);\n\tang = 0 - twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3);\n",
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
						470.0,
						548.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_ffx2 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_ffx2"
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
									"code": "// codebox_gm_dft_fy.gen -- f_rivalry stage 2: forward DFT along y.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis y (gradmix_mirror.py; inverse=0).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.y * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec(norm.x, (n + 0.5) / N);\n\tang = 0 - twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3);\n",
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
						690.0,
						598.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_ffy2 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_ffy2"
				}
			},
			{
				"box": {
					"id": "obj-78",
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
									"code": "// codebox_fq_bin.gen -- f_rivalry Frequency mode, stage bin: the per-bin crossed magnitude and phase, for all three color channels.\n// Mirror: freq_mirror.fbin (split, crossed mix) and rgb_result (packing). Spec spec_freq.md FR-005; D2 (Per channel).\n//\n// Inputs: in1 = spectrum of pica (fields u = A_R + iB_R in R,G; v = A_G + iB_G in B,A; the HOT inlet: the stage renders when it arrives, after\n// in2 and in3 are in), in2 = spectrum of picb (field A_B + iB_B in R,G), in3 = the weight over frequency (centred grid, R). The spectra are in\n// natural bin order (bin 0 at texel 0); the weight is centred, so its texel for bin k is (k + 128) mod 256.\n// Output: ONE texture, two complex fields for ONE inverse chain: out1 = (Re, Im) of X_R + i X_G in (R,G), (Re, Im) of X_B in (B,A).\n//   X_c is Hermitian (weight symmetric about DC), so x_R + i x_G inverts to R real, G imaginary; X_B inverts to B real.\n//   (Re, Im) of X_R + i X_G = (Re X_R - Im X_G, Im X_R + Re X_G); the inverse (gm_dft_iy, gm_dft_ix) returns R, G in (R,G), B in B\n// Per channel c, per bin k (bin -k is texel (256 - k) mod 256, same on both axes):\n//   F_A = (U(k) + conj U(-k)) / 2,  F_B = (U(k) - conj U(-k)) / (2i)\n//   |F| = w |F_A| + (1 - w) |F_B|;  phase = normalize((1 - w) F_A / (|F_A| + eps) + w F_B / (|F_B| + eps)) (eps 1e-6, as f_phasemag)\n//   X = |F| phase\n//   - the integer texel index is floor(norm * N), never `cell`\n//   - a complex number is two scalars; no component read from a stored variable\nN = 256;\nEPS = 1e-6;\njx = floor(norm.x * N);\njy = floor(norm.y * N);\nmx = mod(N - jx, N);\nmy = mod(N - jy, N);\nuv = vec((jx + 0.5) / N, (jy + 0.5) / N);\num = vec((mx + 0.5) / N, (my + 0.5) / N);\nwc = nearest(in3, vec((mod(jx + 128, N) + 0.5) / N, (mod(jy + 128, N) + 0.5) / N)).x;\n\n// channel R: u1 = in2.xy ; channel G: in2.zw ; channel B: in3.xy\n// F_A = (U + conj Um) / 2 : re = (ur + umr) / 2, im = (ui - umi) / 2\n// F_B = (U - conj Um) / (2i) : (a + bi) / (2i) = (b - a i) / 2 with a = ur - umr, b = ui + umi\n//   so re = (ui + umi) / 2, im = (umr - ur) / 2\nur = nearest(in1, uv).x;\nui = nearest(in1, uv).y;\numr = nearest(in1, um).x;\numi = nearest(in1, um).y;\nfar = (ur + umr) / 2;\nfai = (ui - umi) / 2;\nfbr = (ui + umi) / 2;\nfbi = (umr - ur) / 2;\nma = sqrt(far * far + fai * fai);\nmb = sqrt(fbr * fbr + fbi * fbi);\npr = (1 - wc) * far / (ma + EPS) + wc * fbr / (mb + EPS);\npi_ = (1 - wc) * fai / (ma + EPS) + wc * fbi / (mb + EPS);\npm = sqrt(pr * pr + pi_ * pi_) + EPS;\nmg = wc * ma + (1 - wc) * mb;\nxr_r = mg * pr / pm;\nxr_i = mg * pi_ / pm;\n\nur = nearest(in1, uv).z;\nui = nearest(in1, uv).w;\numr = nearest(in1, um).z;\numi = nearest(in1, um).w;\nfar = (ur + umr) / 2;\nfai = (ui - umi) / 2;\nfbr = (ui + umi) / 2;\nfbi = (umr - ur) / 2;\nma = sqrt(far * far + fai * fai);\nmb = sqrt(fbr * fbr + fbi * fbi);\npr = (1 - wc) * far / (ma + EPS) + wc * fbr / (mb + EPS);\npi_ = (1 - wc) * fai / (ma + EPS) + wc * fbi / (mb + EPS);\npm = sqrt(pr * pr + pi_ * pi_) + EPS;\nmg = wc * ma + (1 - wc) * mb;\nxg_r = mg * pr / pm;\nxg_i = mg * pi_ / pm;\n\nur = nearest(in2, uv).x;\nui = nearest(in2, uv).y;\numr = nearest(in2, um).x;\numi = nearest(in2, um).y;\nfar = (ur + umr) / 2;\nfai = (ui - umi) / 2;\nfbr = (ui + umi) / 2;\nfbi = (umr - ur) / 2;\nma = sqrt(far * far + fai * fai);\nmb = sqrt(fbr * fbr + fbi * fbi);\npr = (1 - wc) * far / (ma + EPS) + wc * fbr / (mb + EPS);\npi_ = (1 - wc) * fai / (ma + EPS) + wc * fbi / (mb + EPS);\npm = sqrt(pr * pr + pi_ * pi_) + EPS;\nmg = wc * ma + (1 - wc) * mb;\nxb_r = mg * pr / pm;\nxb_i = mg * pi_ / pm;\n\n// X_R + i X_G: re = xr_r - xg_i, im = xr_i + xg_r\nout1 = vec(xr_r - xg_i, xr_i + xg_r, xb_r, xb_i);\n",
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
						250.0,
						898.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_fbn @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_fbn"
				}
			},
			{
				"box": {
					"id": "obj-79",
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
									"code": "// codebox_gm_dft_iy.gen -- f_rivalry stage 4: inverse DFT along y.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis y (gradmix_mirror.py; inverse=1).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.y * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec(norm.x, (n + 0.5) / N);\n\tang = twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3) / N;\n",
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
						250.0,
						948.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_fiy @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_fiy"
				}
			},
			{
				"box": {
					"id": "obj-80",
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
									"code": "// codebox_gm_dft_ix.gen -- f_rivalry stage 5: inverse DFT along x, four real channels + NaN/Inf guard.\n// GENERATED by gen_dft.py from one template -- edit the template, not this file.\n// Mirror: np.fft along axis x (gradmix_mirror.py; inverse=1).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.x * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec((n + 0.5) / N, norm.y);\n\tang = twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\n// inverse along x is the last transform: all four real channels are kept. Non-finite values are zapped so a NaN cannot spread.\nr0 = acc0 / N;\nr1 = acc1 / N;\nr2 = acc2 / N;\nr3 = acc3 / N;\nr0 = switch(abs(r0) < 1e30, r0, 0);\nr1 = switch(abs(r1) < 1e30, r1, 0);\nr2 = switch(abs(r2) < 1e30, r2, 0);\nr3 = switch(abs(r3) < 1e30, r3, 0);\nout1 = vec(r0, r1, r2, r3);\n",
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
						250.0,
						998.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_fix @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rv_fix"
				}
			},
			{
				"box": {
					"id": "obj-81",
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
									"code": "// f_rivalry view: the picture at the render size. in1 = the `r draw` bang (not read), in2 = the state, in3 = picture A,\n// in4 = picture B. out1 = B and A mixed by dominance, out2 = the dominance map (A white, B black, a tie gray).\n// A patched picture replaces its built-in one only; the built-ins are two orthogonal gratings (colors, frequency\n// and drift are placeholders, fixed at the bench). Bypass blacks both outlets of this stage only.\n// a mod m for whole numbers, exact where the GPU's division is one bit off\nrv_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\n// dominance A minus B of cell (cx, cy), wrapping at the edges\nrv_diff(cx, cy, n, rows) {\n    wx = rv_mod(cx, n);\n    wy = rv_mod(cy, rows);\n    return nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).x - nearest(in2, vec((wx + 0.5) / n, (wy + 0.5) / rows)).y;\n}\n\nParam cells(256);\nParam p_soft(0.3);         // width of the patch edge\nParam src_a(0);\nParam src_b(0);\nParam phase(0);            // built-in gratings: drift, in cycles, from the patcher\nParam grat_freq(12);       // built-in gratings: cycles per frame height\nParam width(256);\nParam height(256);\nParam bypass_gate(0);\nParam freq_mode(0);        // 1 = Frequency mode: the state is a 256 x 256 spectrum; out1 is the plain 50/50 mix, out2 the weight map\n\nw = floor(width + 0.5);\nh = floor(height + 0.5);\nn = clamp(floor(cells + 0.5), 1, w);\nrows = clamp(floor((n * h + w - 1) / w), 1, h);\nn = switch(freq_mode >= 0.5, 256, n);\nrows = switch(freq_mode >= 0.5, 256, rows);\nshown = bypass_gate < 0.5;\n\n// bilinear read of A - B between cell centers, by hand: four nearest taps\ngx = norm.x * n - 0.5;\ngy = norm.y * rows - 0.5;\nx0 = floor(gx);\ny0 = floor(gy);\nfx = gx - x0;\nfy = gy - y0;\nd_top = rv_diff(x0, y0, n, rows) * (1 - fx) + rv_diff(x0 + 1, y0, n, rows) * fx;\nd_bot = rv_diff(x0, y0 + 1, n, rows) * (1 - fx) + rv_diff(x0 + 1, y0 + 1, n, rows) * fx;\nd = d_top * (1 - fy) + d_bot * fy;\nwd = 0.02 + p_soft * 0.5;\nt_edge = clamp(d / (2 * wd) + 0.5, 0, 1);\nwt = t_edge * t_edge * (3 - 2 * t_edge);\n\n// built-in gratings at plus and minus 45 degrees, in picture-height units\nap = norm.x * w / h;\nbp = norm.y;\nga = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap + bp) * 0.70710678 + phase));\ngb = 0.5 + 0.5 * sin(twopi * (grat_freq * (ap - bp) * 0.70710678 - phase));\nar = switch(src_a > 0.5, sample(in3, norm).x, ga);\nag = switch(src_a > 0.5, sample(in3, norm).y, 0.55 * ga);\nab = switch(src_a > 0.5, sample(in3, norm).z, 0.2 * ga);\nbr = switch(src_b > 0.5, sample(in4, norm).x, 0.15 * gb);\nbg = switch(src_b > 0.5, sample(in4, norm).y, 0.55 * gb);\nbb = switch(src_b > 0.5, sample(in4, norm).z, gb);\n\nwp = switch(freq_mode >= 0.5, 0.5, wt);     // Frequency mode: the picture is the plain 50/50 mix\nout1 = vec(switch(shown, mix(br, ar, wp), 0), switch(shown, mix(bg, ag, wp), 0), switch(shown, mix(bb, ab, wp), 0), 1);\nout2 = vec(switch(shown, wt, 0), switch(shown, wt, 0), switch(shown, wt, 0), 1);\n",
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
						470.0,
						798.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_view @adapt 0 @dim 256 256 @type char",
					"varname": "#0_rv_view"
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
									"code": "// codebox_gm_seam.gen -- f_rivalry Seamless mode, the last stage (the primary, at render size): the view's picture plus the\n// magnified correction, Color, Mix, clamp, and bypass. Passes the dominance map on out2.\n// Mirror: gradmix_mirror.stage_out with the plain mix taken from the view (wrapped bilinear magnify, + mix/100 * c, clamp, alpha 1).\n//\n// Inputs: in1 = the view's picture (out1 of codebox_view.gen: B and A mixed by rivalry's weight), in2 = the correction grid\n// vec(cR, cG, cB, cL) from the inverse transforms, in3 = the view's dominance map (out2). Spec D4, plan, T006.\n//   - seam_on is the MODE: 0 Pixels: out1 is the view's picture unchanged (the solve stages are not run); 1 Seamless: the correction is\n//     added; 2 Frequency: in2 is the inverse-transform result of the Frequency chain (R, G, B real, 256 x 256, the picture in its\n//     top-left 128 x 128 quarter), read bilinear with the edge clamped, and out1 = view picture + mix/100 * (that - view picture),\n//     the view's picture being the plain 50/50 mix in this mode (no normalization of the spread: see tasks_freq.md T006)\n//   - seam_color 0 (Per channel): add cR, cG, cB;  1 (Luminance): add cL to all three channels\n//   - magnify: manual bilinear at texel centers, WRAPPED (Edge wrap), as the mirror's magnify\n//   - bypass_gate 1 blacks both outlets, as the view did; alpha is 1 otherwise\n//   - Param names: bypass_gate (never `bypass`), mix_pct (never `mix`)\nParam seam_on(0);\nParam seam_color(0);\nParam mix_pct(100);\nParam bypass_gate(0);\n\nN = 256;\nfx = norm.x * N - 0.5;\nfy = norm.y * N - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxa = mod(x0 + N, N);\nxb = mod(x0 + 1 + N, N);\nya = mod(y0 + N, N);\nyb = mod(y0 + 1 + N, N);\npa = vec((xa + 0.5) / N, (ya + 0.5) / N);\npb = vec((xb + 0.5) / N, (ya + 0.5) / N);\npc = vec((xa + 0.5) / N, (yb + 0.5) / N);\npd = vec((xb + 0.5) / N, (yb + 0.5) / N);\ncr = mix(mix(nearest(in2, pa).x, nearest(in2, pb).x, tx), mix(nearest(in2, pc).x, nearest(in2, pd).x, tx), ty);\ncg = mix(mix(nearest(in2, pa).y, nearest(in2, pb).y, tx), mix(nearest(in2, pc).y, nearest(in2, pd).y, tx), ty);\ncb = mix(mix(nearest(in2, pa).z, nearest(in2, pb).z, tx), mix(nearest(in2, pc).z, nearest(in2, pd).z, tx), ty);\ncl = mix(mix(nearest(in2, pa).w, nearest(in2, pb).w, tx), mix(nearest(in2, pc).w, nearest(in2, pd).w, tx), ty);\nul = switch(seam_color >= 0.5, 1, 0);\ncr = mix(cr, cl, ul);\ncg = mix(cg, cl, ul);\ncb = mix(cb, cl, ul);\n\nk = switch(seam_on > 0.5 && seam_on < 1.5, mix_pct / 100, 0);\nshown = switch(bypass_gate < 0.5, 1, 0);\n// Frequency: the 128 x 128 quarter of in2, bilinear at its texel centers, edge clamped\nhx = norm.x * 128 - 0.5;\nhy = norm.y * 128 - 0.5;\nh0 = floor(hx);\ng0 = floor(hy);\nux = hx - h0;\nuy = hy - g0;\nha = clamp(h0, 0, 127);\nhb = clamp(h0 + 1, 0, 127);\nga = clamp(g0, 0, 127);\ngb = clamp(g0 + 1, 0, 127);\nqa = vec((ha + 0.5) / N, (ga + 0.5) / N);\nqb = vec((hb + 0.5) / N, (ga + 0.5) / N);\nqc = vec((ha + 0.5) / N, (gb + 0.5) / N);\nqd = vec((hb + 0.5) / N, (gb + 0.5) / N);\nfr = mix(mix(nearest(in2, qa).x, nearest(in2, qb).x, ux), mix(nearest(in2, qc).x, nearest(in2, qd).x, ux), uy);\nfg = mix(mix(nearest(in2, qa).y, nearest(in2, qb).y, ux), mix(nearest(in2, qc).y, nearest(in2, qd).y, ux), uy);\nfb = mix(mix(nearest(in2, qa).z, nearest(in2, qb).z, ux), mix(nearest(in2, qc).z, nearest(in2, qd).z, ux), uy);\nkf = switch(seam_on > 1.5, mix_pct / 100, 0);\nrr = clamp(mix(nearest(in1, norm).x + cr * k, fr, kf), 0, 1);\nrg = clamp(mix(nearest(in1, norm).y + cg * k, fg, kf), 0, 1);\nrb = clamp(mix(nearest(in1, norm).z + cb * k, fb, kf), 0, 1);\nout1 = vec(rr * shown, rg * shown, rb * shown, 1);\nout2 = vec(nearest(in3, norm).x * shown, nearest(in3, norm).y * shown, nearest(in3, norm).z * shown, 1);\n",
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
						1148.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rv_seam @adapt 0 @dim 256 256 @type char",
					"varname": "#0_rv_seam"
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
						1207.5,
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
						987.5,
						260.0,
						190.0,
						252.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						153.0,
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
						1207.5,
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
						1207.5,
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
						1207.5,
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
						987.5,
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
						987.5,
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
						987.5,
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
						987.5,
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
						987.5,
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
						987.5,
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
						16.666666666666668,
						78.0,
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
						5.166666666666668,
						60.0,
						50.0,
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
						65.0,
						78.0,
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
						53.5,
						60.0,
						50.0,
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
						113.33333333333333,
						78.0,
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
						101.83333333333333,
						60.0,
						50.0,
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
						16.666666666666668,
						153.0,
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
						5.166666666666668,
						135.0,
						50.0,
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
						65.0,
						153.0,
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
						53.5,
						135.0,
						50.0,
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
					"param_connect": "#0_rv_seam::rate",
					"parameter_enable": 1,
					"patching_rect": [
						406.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						113.33333333333333,
						153.0,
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
						101.83333333333333,
						135.0,
						50.0,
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
						43.0,
						228.0,
						34.0,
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
					"id": "obj-715",
					"maxclass": "attrui",
					"attr": "p_soft",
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
						31.5,
						210.0,
						50.0,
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
						80.0,
						228.0,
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
						344.0,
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
						368.0,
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
						392.0,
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
						416.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-720",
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
					"id": "obj-721",
					"maxclass": "attrui",
					"attr": "cells",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						464.0,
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
						68.5,
						210.0,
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
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Pixels: each point shows one picture or the other. Seamless: the picture is rebuilt from the mixed gradients, so patch edges carry no hard step. Frequency: the pictures compete bin by bin in frequency, so structure from one carries detail from the other; the dominance map shows the competition over frequency, and Cells is ignored",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_rv_seam::seam_on",
					"parameter_enable": 1,
					"patching_rect": [
						606.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						36.0,
						21.0,
						82.5,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Pixels",
								"Seamless",
								"Frequency"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "seam_on",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "seam_on",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "seam_on"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "seam_on",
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
						6.0,
						19.0,
						30.0,
						18.0
					],
					"text": "Mode",
					"textjustification": 0,
					"varname": "lbl_seam_on"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Seamless only (Frequency is always per channel). Per channel: each color channel is rebuilt on its own. Luminance: only the brightness is rebuilt, the hue stays the plain mix's",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_rv_seam::seam_color",
					"parameter_enable": 1,
					"patching_rect": [
						678.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						42.0,
						41.0,
						95.5,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Per channel",
								"Luminance"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "seam_color",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "seam_color",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "seam_color"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "seam_color",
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
						6.0,
						39.0,
						36.0,
						18.0
					],
					"text": "Color",
					"textjustification": 0,
					"varname": "lbl_seam_color"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Seamless and Frequency. 0 is the plain picture (the 50/50 mix in Frequency), 100 the full effect",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rv_seam::mix_pct",
					"parameter_enable": 1,
					"patching_rect": [
						758.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						228.0,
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
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "mix_pct",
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
						105.5,
						210.0,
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
					"id": "obj-53",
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
						1207.5,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						131.0,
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
					"id": "obj-54",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1207.5,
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
						1390.0,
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
						1390.0,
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
						1420.0,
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
						1390.0,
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
						1420.0,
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
						1450.0,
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
						1450.0,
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
						1310.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-1",
					"maxclass": "newobj",
					"text": "t b b b b b b b b b b b b b",
					"numinlets": 1,
					"numoutlets": 13,
					"outlettype": [
						"bang",
						"bang",
						"bang",
						"bang",
						"bang",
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
						1350.0,
						190.0,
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
						1380.0,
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
						1380.0,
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
						1380.0,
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
						1380.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-90",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						390.0,
						1380.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-91",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						450.0,
						1380.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-92",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						510.0,
						1380.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-93",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						570.0,
						1380.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-94",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						630.0,
						1380.0,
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
						1730.0,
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
						1730.0,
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
						1730.0,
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
						1730.0,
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
						1410.0,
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
						1440.0,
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
						1440.0,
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
						1470.0,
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
						1500.0,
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
						1530.0,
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
						1310.0,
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
						1530.0,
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
						1350.0,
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
						1570.0,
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
						1610.0,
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
						1390.0,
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
						1650.0,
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
						1690.0,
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
						1610.0,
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
						1650.0,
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
						1310.0,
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
						1340.0,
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
						1370.0,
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
						1400.0,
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
						1450.0,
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
						1390.0,
						24.0,
						24.0
					],
					"presentation": 1,
					"presentation_rect": [
						11.0,
						221.0,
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
					"annotation": "Start again from a new random state",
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
						960.0,
						1390.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-2.0,
						210.0,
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
						930.0,
						1450.0,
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
						1480.0,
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
						1510.0,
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
						1390.0,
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
						1420.0,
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
						1450.0,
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
						1390.0,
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
						1420.0,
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
						1450.0,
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
						1480.0,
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
						1520.0,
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
						1520.0,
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
						1560.0,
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
						1590.0,
						80.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-95",
					"maxclass": "newobj",
					"text": "== 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						1050.0,
						1310.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-96",
					"maxclass": "newobj",
					"text": "== 2",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						1110.0,
						1310.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-97",
					"maxclass": "newobj",
					"text": "prepend param freq_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1110.0,
						1410.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-99",
					"maxclass": "newobj",
					"text": "spigot",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1390.0,
						1630.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-100",
					"maxclass": "newobj",
					"text": "== 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						1270.0,
						1410.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-101",
					"maxclass": "message",
					"text": "dim 256 256",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1110.0,
						1510.0,
						80.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-102",
					"maxclass": "newobj",
					"text": "sel 1 0",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"bang",
						"bang",
						""
					],
					"patching_rect": [
						1110.0,
						1470.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-103",
					"maxclass": "newobj",
					"text": "t b i i",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"bang",
						"int",
						"int"
					],
					"patching_rect": [
						1110.0,
						1350.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-104",
					"maxclass": "newobj",
					"text": "1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1330.0,
						1590.0,
						30.0,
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
						16.166666666666668,
						0.0,
						"p_adapt",
						"fade_tail",
						0,
						1,
						64.5,
						0.0,
						"p_coupling",
						"agreement",
						0,
						1,
						112.83333333333333,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						1770.0,
						153.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						121.0,
						153.0,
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
						16.166666666666668,
						0.0,
						"p_balance",
						"a_to_b",
						-1,
						1,
						64.5,
						0.0,
						"rate",
						"speed_arrow",
						0,
						60,
						112.83333333333333,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						30.0,
						1790.0,
						153.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						196.0,
						153.0,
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-81",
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
						"obj-63",
						1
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
						"obj-72",
						1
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
						"obj-73",
						1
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-81",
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
						"obj-63",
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
						"obj-72",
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
						"obj-73",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-81",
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
						"obj-63",
						2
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
						"obj-72",
						2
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
						"obj-73",
						2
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-81",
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
						"obj-63",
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
						"obj-81",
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
						"obj-59",
						1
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
						"obj-55",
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
						"obj-55",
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
						"obj-55",
						1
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
						"obj-55",
						1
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
						"obj-55",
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
						"obj-81",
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
						"obj-81",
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
						"obj-81",
						1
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
						"obj-81",
						1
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
						"obj-81",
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
						"obj-62",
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
						"obj-62",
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
						"obj-62",
						1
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
						"obj-62",
						1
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
						"obj-62",
						1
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
						"obj-64",
						1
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
						"obj-81",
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
						"obj-69",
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
						"obj-56",
						0
					],
					"destination": [
						"obj-70",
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
						"obj-70",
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
						"obj-70",
						1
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
						"obj-70",
						1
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
						"obj-70",
						1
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
						"obj-78",
						2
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
						"obj-77",
						0
					],
					"destination": [
						"obj-78",
						1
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
						"obj-79",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-79",
						0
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
						"obj-80",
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
						"obj-81",
						1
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
						"obj-56",
						1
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
						"obj-56",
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
						"obj-57",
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
						"obj-57",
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
						"obj-57",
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
						"obj-57",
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
						"obj-57",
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
						"obj-81",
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
						"obj-56",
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
						"obj-5",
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
						"obj-5",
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
						"obj-5",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-62",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-81",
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
						"obj-62",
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
						"obj-81",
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
						"obj-81",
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
						"obj-81",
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
						12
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
						11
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
						"obj-raw-1",
						10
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
						9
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
						8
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
						7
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						6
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
						"obj-raw-1",
						5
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
						"obj-62",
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
						"obj-raw-91",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-91",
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
						"obj-raw-1",
						3
					],
					"destination": [
						"obj-raw-92",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-92",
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
						"obj-raw-1",
						2
					],
					"destination": [
						"obj-raw-93",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-93",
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
						"obj-raw-1",
						1
					],
					"destination": [
						"obj-raw-94",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-94",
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
						"obj-raw-1",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-81",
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
						"obj-63",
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
						"obj-72",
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
						"obj-73",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-81",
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
						"obj-63",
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
						"obj-72",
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
						"obj-73",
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
						"obj-56",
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
						"obj-57",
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
						"obj-58",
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
						"obj-59",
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
						"obj-60",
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
						"obj-raw-99",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-99",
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
						"obj-raw-99",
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
						"obj-raw-99",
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
						"obj-raw-99",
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
						"obj-raw-99",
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
						"obj-raw-99",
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
						"obj-raw-99",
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
						"obj-44",
						0
					],
					"destination": [
						"obj-raw-95",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-95",
						0
					],
					"destination": [
						"obj-raw-90",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-95",
						0
					],
					"destination": [
						"obj-raw-91",
						1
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
						"obj-raw-96",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-96",
						0
					],
					"destination": [
						"obj-raw-103",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-103",
						2
					],
					"destination": [
						"obj-raw-97",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-97",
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
						"obj-raw-97",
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
						"obj-raw-97",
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
						"obj-raw-97",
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
						"obj-raw-97",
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
						"obj-raw-97",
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
						"obj-raw-103",
						2
					],
					"destination": [
						"obj-raw-92",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-103",
						2
					],
					"destination": [
						"obj-raw-93",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-103",
						2
					],
					"destination": [
						"obj-raw-94",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-103",
						2
					],
					"destination": [
						"obj-raw-100",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-100",
						0
					],
					"destination": [
						"obj-raw-99",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-103",
						1
					],
					"destination": [
						"obj-raw-102",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-102",
						0
					],
					"destination": [
						"obj-raw-101",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-101",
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
						"obj-raw-101",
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
						"obj-raw-101",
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
						"obj-raw-101",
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
						"obj-raw-101",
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
						"obj-raw-101",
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
						"obj-raw-101",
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
						"obj-raw-102",
						1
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
						"obj-raw-103",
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
						"obj-raw-2",
						0
					],
					"destination": [
						"obj-raw-104",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-104",
						0
					],
					"destination": [
						"obj-raw-99",
						1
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
			"obj-44": [
				"seam_on",
				"seam_on",
				0
			],
			"obj-47": [
				"seam_color",
				"seam_color",
				0
			],
			"obj-50": [
				"mix_pct",
				"mix_pct",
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