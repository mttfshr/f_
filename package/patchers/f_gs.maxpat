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
					"comment": "control",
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
					"comment": "pattern (u)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1260.0,
						4322.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "vecfield: the gradient of u, toward more u",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1330.0,
						4322.0,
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
					"text": "route regime scale rate gain mix reset drop"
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
						450.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_hold @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_hold"
				}
			},
			{
				"box": {
					"id": "obj-51",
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
									"code": "// codebox_pass.gen -- f_gs: the seed stage in front of the substeps. Holds last frame's state, reseeds it, or\n// stamps drop patches into it. float32, grid_w x grid_h. Mirror: tests/modules/gs/gs_mirror.pass_stage() (patch positions\n// come from a hash that the mirror does not reproduce).\n// Arithmetic hash: \"Hash without Sine\", Copyright (c) 2014 David Hoskins, MIT; see package/licenses/hash-without-sine-MIT.txt\n//\n// Inputs: the first inlet is the `r draw` bang (unused), the second the feedback state (R = u, G = v).\n// Priority: reseed = 1, or a texel that is exactly (0, 0) -> the seed field; else drop_gate = 1 and inside a\n// drop patch -> (0.5, 0.25); else the state.\n// Seed field: background (0, 1), one 10x10 patch at (0.5, 0.25) placed at random in each cell of about 57x57 texels\n// (20 patches per 256x256 texels, the spike's density), 0.01 noise on u. One hash pair per texel, whatever the size.\n// Drop: 4 patches, anywhere.\n// `salt` moves the seed patches, `drop_salt` the drop patches; the patcher counts them up.\nhash2(a, b) {\n    ha = fract(a * 0.1031);\n    hb = fract(b * 0.1031);\n    hc = ha;\n    hd = ha * (hb + 33.33) + hb * (hc + 33.33) + hc * (ha + 33.33);\n    ha = ha + hd;\n    hb = hb + hd;\n    hc = hc + hd;\n    return fract((ha + hb) * hc);\n}\n\nParam reseed(0);\nParam salt(0);\nParam drop_gate(0);\nParam drop_salt(0);\nParam grid_w(640);\nParam grid_h(360);\n\nix = floor(norm.x * grid_w);\niy = floor(norm.y * grid_h);\n\n// seed: cells that divide the grid exactly, so the field has no seam\nncx = max(floor(grid_w / 57.24 + 0.5), 1);\nncy = max(floor(grid_h / 57.24 + 0.5), 1);\ncw = grid_w / ncx;\nch = grid_h / ncy;\ngx = floor((ix + 0.5) / cw);\ngy = floor((iy + 0.5) / ch);\nox = ceil(gx * cw - 0.5) + floor(hash2(gx * 3 + gy * 71 + 1, salt * 7 + 11) * max(floor(cw) - 10, 1));\noy = ceil(gy * ch - 0.5) + floor(hash2(gx * 5 + gy * 89 + 2, salt * 13 + 29) * max(floor(ch) - 10, 1));\nin_seed = (ix >= ox) && (ix < ox + 10) && (iy >= oy) && (iy < oy + 10);\n\nin_drop = 0;\ncx = 0;\ncy = 0;\nfor (i = 0; i < 4; i += 1) {\n    cx = floor(hash2(i * 3 + 101, drop_salt * 7 + 41) * grid_w);\n    cy = floor(hash2(i * 5 + 103, drop_salt * 13 + 59) * grid_h);\n    in_drop = max(in_drop, (mod(ix - cx + grid_w, grid_w) < 10) * (mod(iy - cy + grid_h, grid_h) < 10));\n}\n\ngrain = 0.01 * hash2(ix + salt * 61, iy + salt * 17);\nsu = switch(in_seed > 0.5, 0.5 + grain, 0);\nsv = switch(in_seed > 0.5, 0.25, 1);\n\nfu = nearest(in2, norm).x;\nfv = nearest(in2, norm).y;\nfu = switch(abs(fu) < 1e30, fu, 0);\nfv = switch(abs(fv) < 1e30, fv, 0);\ndead = (fu == 0) && (fv == 0);\nstamp = (drop_gate >= 0.5) && (in_drop > 0.5);\nku = switch(stamp, 0.5, fu);\nkv = switch(stamp, 0.25, fv);\nheal = (reseed >= 0.5) || dead;\nout1 = vec(switch(heal, su, ku), switch(heal, sv, kv), 0, 1);\n",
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
						510.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_pass @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_pass"
				}
			},
			{
				"box": {
					"id": "obj-52",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						620.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s01 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s01"
				}
			},
			{
				"box": {
					"id": "obj-53",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						730.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s02 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s02"
				}
			},
			{
				"box": {
					"id": "obj-54",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						840.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s03 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s03"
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						950.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s04 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s04"
				}
			},
			{
				"box": {
					"id": "obj-56",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1060.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s05 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s05"
				}
			},
			{
				"box": {
					"id": "obj-57",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1170.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s06 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s06"
				}
			},
			{
				"box": {
					"id": "obj-58",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1280.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s07 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s07"
				}
			},
			{
				"box": {
					"id": "obj-59",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1390.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s08 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s08"
				}
			},
			{
				"box": {
					"id": "obj-60",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1500.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s09 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s09"
				}
			},
			{
				"box": {
					"id": "obj-61",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1610.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s10 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s10"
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1720.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s11 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s11"
				}
			},
			{
				"box": {
					"id": "obj-63",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1830.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s12 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s12"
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						1940.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s13 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s13"
				}
			},
			{
				"box": {
					"id": "obj-65",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2050.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s14 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s14"
				}
			},
			{
				"box": {
					"id": "obj-66",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2160.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s15 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s15"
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2270.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s16 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s16"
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2380.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s17 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s17"
				}
			},
			{
				"box": {
					"id": "obj-69",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2490.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s18 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s18"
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2600.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s19 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s19"
				}
			},
			{
				"box": {
					"id": "obj-71",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2710.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s20 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s20"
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2820.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s21 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s21"
				}
			},
			{
				"box": {
					"id": "obj-73",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						2930.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s22 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s22"
				}
			},
			{
				"box": {
					"id": "obj-74",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3040.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s23 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s23"
				}
			},
			{
				"box": {
					"id": "obj-75",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3150.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s24 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s24"
				}
			},
			{
				"box": {
					"id": "obj-76",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3260.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s25 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s25"
				}
			},
			{
				"box": {
					"id": "obj-77",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3370.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s26 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s26"
				}
			},
			{
				"box": {
					"id": "obj-78",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3480.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s27 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s27"
				}
			},
			{
				"box": {
					"id": "obj-79",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3590.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s28 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s28"
				}
			},
			{
				"box": {
					"id": "obj-80",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3700.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s29 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s29"
				}
			},
			{
				"box": {
					"id": "obj-81",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3810.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s30 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s30"
				}
			},
			{
				"box": {
					"id": "obj-82",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						3920.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s31 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s31"
				}
			},
			{
				"box": {
					"id": "obj-83",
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
									"code": "// codebox_step.gen -- f_gs: one forward Euler substep of Gray-Scott, float32, grid_w x grid_h. The module chains 32.\n// du/dt = lap(u)/h^2 + u^2 v - (a + b) u ;  dv/dt = 2 lap(v)/h^2 - u^2 v + a (1 - v)   (equations: VisualPDE GrayScott)\n// Mirror: tests/modules/gs/gs_mirror.step_stage(). \n//\n// Inputs: in1 the state, R = u (activator), G = v (substrate); in2 the parameter map, read only when src_map = 1.\n//   - map: feed = 0.1 R, kill = 0.04 + 0.06 G at this texel; R and G both exactly 0 (or not finite) uses `regime`\n//   - mix_pct (0..100) blends each texel from the regime's pair toward the map's\n// 5-point Laplacian, periodic (nearest wraps).\n//   - the grid size comes in as grid_w, grid_h (the patcher sends the pix's size): `dim` reads 1 inside a live Vsynth pix\n//   - regime 0..4: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; between two, feed_a and kill_b are mixed linearly\n//   - dt = step_rate / 2 * dtmax(cell_h), step_rate 0..2 (32 substeps: rate 1 is the time of 16 full steps); dtmax is 0.1 h^2 up to h 2, then 0.4, 0.9, 1.0 at h 2, 3, 4, linear between, and 1.0 above 4\n//   - u, v are clamped to [0, 4]; a non-finite state is zapped and reseeded by codebox_pass.gen\nParam regime(0);\nParam cell_h(3);\nParam step_rate(1);\nParam grid_w(640);\nParam grid_h(360);\nParam src_map(0);\nParam mix_pct(100);\n\nr1 = clamp(regime, 0, 1);\nr2 = clamp(regime - 1, 0, 1);\nr3 = clamp(regime - 2, 0, 1);\nr4 = clamp(regime - 3, 0, 1);\nfeed_a = mix(mix(mix(mix(0.014, 0.029, r1), 0.037, r2), 0.0367, r3), 0.018, r4);\nkill_b = mix(mix(mix(mix(0.054, 0.057, r1), 0.06, r2), 0.0649, r3), 0.051, r4);\nmr = sample(in2, norm).x;\nmg = sample(in2, norm).y;\nmr = switch(abs(mr) < 1e30, clamp(mr, 0, 1), 0);\nmg = switch(abs(mg) < 1e30, clamp(mg, 0, 1), 0);\nuse_map = (src_map >= 0.5) && ((mr > 0) || (mg > 0));\namount = switch(use_map, clamp(mix_pct / 100, 0, 1), 0);\nfeed_a = mix(feed_a, 0.1 * mr, amount);\nkill_b = mix(kill_b, 0.04 + 0.06 * mg, amount);\nhh = clamp(cell_h, 1, 6);\ndt_max = switch(hh < 2, 0.1 * hh * hh, switch(hh <= 3, 0.4 + 0.5 * (hh - 2), min(0.9 + 0.1 * (hh - 3), 1.0)));\nstep_dt = clamp(step_rate, 0, 2) * 0.5 * dt_max;\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nmid = nearest(in1, norm);\nring = nearest(in1, norm + vec(px, 0)) + nearest(in1, norm - vec(px, 0)) + nearest(in1, norm + vec(0, py)) + nearest(in1, norm - vec(0, py));\nspread = (ring - mid * 4) * vec(1, 2, 0, 0) / (hh * hh);\nuvv = u * u * v;\nreact = vec(uvv - (feed_a + kill_b) * u, feed_a * (1 - v) - uvv, 0, 0);\nout1 = clamp(mid + (spread + react) * step_dt, 0, 4);\n",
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
						4030.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_s32 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_gs_s32"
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
									"code": "// codebox_enc.gen -- f_gs: the look outlet. Upsamples u from the grid_w x grid_h state to the render size (periodic,\n// four nearest taps), times gain, gray. Mirror: tests/modules/gs/gs_mirror.look_encode().\n//\n// Inputs: in1 = `r draw` bang (not referenced; it triggers every frame), in2 = the state (R = u).\n// bypass_gate = 1 outputs black, alpha 1; the solver keeps running upstream.\nParam gain(2.4);\nParam bypass_gate(0);\nParam grid_w(640);\nParam grid_h(360);\n\nfx = norm.x * grid_w - 0.5;\nfy = norm.y * grid_h - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxa = (wrap(x0, 0, grid_w) + 0.5) / grid_w;\nxb = (wrap(x0 + 1, 0, grid_w) + 0.5) / grid_w;\nya = (wrap(y0, 0, grid_h) + 0.5) / grid_h;\nyb = (wrap(y0 + 1, 0, grid_h) + 0.5) / grid_h;\ntop = mix(nearest(in2, vec(xa, ya)).x, nearest(in2, vec(xb, ya)).x, tx);\nbot = mix(nearest(in2, vec(xa, yb)).x, nearest(in2, vec(xb, yb)).x, tx);\nlum = mix(top, bot, ty) * gain * (1 - bypass_gate);\n\nout1 = vec(lum, lum, lum, 1);\n",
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
						4140.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_enc @adapt 0 @type float32",
					"varname": "#0_gs_enc"
				}
			},
			{
				"box": {
					"id": "obj-84",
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
									"code": "// codebox_encg.gen -- f_gs: the gradient outlet, an f_vecfield of the slope of u. Central differences on the\n// grid_w x grid_h state (square texels), x divided by the grid's aspect (a vecfield's x is a fraction of the frame\n// width), upsampled to the render size (periodic bilinear), times GRAD_K = 10, clamped to [-1, 1],\n// encoded 0.5 + 0.5 g (X right, Y down), B = 0.5, A = 1. Mirror: tests/modules/gs/gs_mirror.grad_encode().\n//\n// Inputs: in1 = `r draw` bang (not referenced; it triggers every frame), in2 = the state (R = u).\n// bypass_gate = 1 outputs the zero vector (0.5, 0.5, 0.5, 1).\nParam bypass_gate(0);\nParam grid_w(640);\nParam grid_h(360);\n\nfx = norm.x * grid_w - 0.5;\nfy = norm.y * grid_h - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxm = (wrap(x0 - 1, 0, grid_w) + 0.5) / grid_w;\nxa = (wrap(x0, 0, grid_w) + 0.5) / grid_w;\nxb = (wrap(x0 + 1, 0, grid_w) + 0.5) / grid_w;\nxp = (wrap(x0 + 2, 0, grid_w) + 0.5) / grid_w;\nym = (wrap(y0 - 1, 0, grid_h) + 0.5) / grid_h;\nya = (wrap(y0, 0, grid_h) + 0.5) / grid_h;\nyb = (wrap(y0 + 1, 0, grid_h) + 0.5) / grid_h;\nyp = (wrap(y0 + 2, 0, grid_h) + 0.5) / grid_h;\n\nu00 = nearest(in2, vec(xa, ya)).x;\nu10 = nearest(in2, vec(xb, ya)).x;\nu01 = nearest(in2, vec(xa, yb)).x;\nu11 = nearest(in2, vec(xb, yb)).x;\n\ngx00 = (u10 - nearest(in2, vec(xm, ya)).x) * 0.5;\ngx10 = (nearest(in2, vec(xp, ya)).x - u00) * 0.5;\ngx01 = (u11 - nearest(in2, vec(xm, yb)).x) * 0.5;\ngx11 = (nearest(in2, vec(xp, yb)).x - u01) * 0.5;\ngy00 = (u01 - nearest(in2, vec(xa, ym)).x) * 0.5;\ngy10 = (u11 - nearest(in2, vec(xb, ym)).x) * 0.5;\ngy01 = (nearest(in2, vec(xa, yp)).x - u00) * 0.5;\ngy11 = (nearest(in2, vec(xb, yp)).x - u10) * 0.5;\n\ngx = mix(mix(gx00, gx10, tx), mix(gx01, gx11, tx), ty);\ngy = mix(mix(gy00, gy10, tx), mix(gy01, gy11, tx), ty);\nlive = 1 - bypass_gate;\nex = 0.5 + 0.5 * clamp(gx / (grid_w / grid_h) * 10, -1, 1) * live;\ney = 0.5 + 0.5 * clamp(gy * 10, -1, 1) * live;\n\nout1 = vec(ex, ey, 0.5, 1);\n",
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
						4250.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_gs_encg @adapt 0 @type float32",
					"varname": "#0_gs_encg"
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
						2058.9814807757994,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "gs_autopattr"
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
						1838.9814807757991,
						260.0,
						155.0,
						142.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						153.0,
						230.0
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
						2058.9814807757994,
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
					"text": "Gray-Scott"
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
						2058.9814807757994,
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
						2058.9814807757994,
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
					"id": "obj-19i",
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
					"hint": "Outputs vecfield",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2070.9814807757994,
						244.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.5,
						12.0,
						5.0,
						5.0
					],
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "obj-20a",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						30.0,
						120.0,
						50.0,
						22.0
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "parameter map (R = feed, G = kill; black or unconnected = the regime dial)",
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
					"text": "prepend param src_map"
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
					"hint": "0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos; in between blends the neighbors",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_gs_s01::regime",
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
						90.0,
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
							"parameter_longname": "regime",
							"parameter_mmax": 4.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "regime",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "regime"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						580.0,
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
						5.166666666666668,
						72.0,
						50.0,
						18.0
					],
					"text": "Regime",
					"textjustification": 1,
					"varname": "lbl_regime"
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
					"hint": "Feature size: larger is finer; below 2 the pattern also evolves much more slowly",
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
						65.0,
						90.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								3.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "scale",
							"parameter_mmax": 6.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "scale",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "scale"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						580.0,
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
						53.5,
						72.0,
						50.0,
						18.0
					],
					"text": "Scale",
					"textjustification": 1,
					"varname": "lbl_scale"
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
					"hint": "Speed: 0 holds the picture, 2 is the fastest",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						113.33333333333333,
						90.0,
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
							"parameter_longname": "rate",
							"parameter_mmax": 2.0,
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
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						580.0,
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
						101.83333333333333,
						72.0,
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
					"id": "obj-29",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Brightness of the pattern",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_gs_enc::gain",
					"parameter_enable": 1,
					"patching_rect": [
						368.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						162.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								2.4
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "gain",
							"parameter_mmax": 10.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "gain",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "gain"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "gain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						4100.0,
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
						68.5,
						134.0,
						50.0,
						18.0
					],
					"text": "Gain",
					"textjustification": 1,
					"varname": "lbl_gain"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How far a connected map steers feed and kill: 0 = regime dial only, 100 = the map",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						478.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						162.0,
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
							"parameter_longname": "mix",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "mix",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "mix"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						580.0,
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
						105.5,
						134.0,
						50.0,
						18.0
					],
					"text": "Mix",
					"textjustification": 1,
					"varname": "lbl_mix"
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
						2058.9814807757994,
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
					"id": "obj-36",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2058.9814807757994,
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
						480.0,
						4412.0,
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
						620.0,
						4412.0,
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
						620.0,
						4442.0,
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
						530.0,
						4412.0,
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
						530.0,
						4442.0,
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
					"id": "obj-rd-30",
					"maxclass": "newobj",
					"patching_rect": [
						830.0,
						4712.0,
						220.0,
						22.0
					],
					"text": "expr int(sqrt(230400. * $i1 / $i2) + 0.5)",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-31",
					"maxclass": "newobj",
					"patching_rect": [
						2005.4814807757991,
						2542.0,
						220.0,
						22.0
					],
					"text": "expr int(sqrt(230400. * $i2 / $i1) + 0.5)",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-32",
					"maxclass": "newobj",
					"patching_rect": [
						830.0,
						4742.0,
						140.0,
						22.0
					],
					"text": "prepend param grid_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-33",
					"maxclass": "newobj",
					"patching_rect": [
						2005.4814807757991,
						2572.0,
						140.0,
						22.0
					],
					"text": "prepend param grid_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-34",
					"maxclass": "newobj",
					"patching_rect": [
						830.0,
						4772.0,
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
					"id": "obj-rd-35",
					"maxclass": "newobj",
					"patching_rect": [
						830.0,
						4802.0,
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
					"id": "obj-gate-drop-face",
					"maxclass": "panel",
					"patching_rect": [
						520.0,
						4412.0,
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
						11.0,
						198.0,
						24.0,
						24.0
					],
					"varname": "drop_face"
				}
			},
			{
				"box": {
					"id": "obj-gate-drop-button",
					"maxclass": "ubutton",
					"patching_rect": [
						520.0,
						4412.0,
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
						11.0,
						198.0,
						24.0,
						24.0
					],
					"varname": "drop_button",
					"hint": "Stamp new patches into the running field (keeps stamping while held)"
				}
			},
			{
				"box": {
					"id": "obj-gate-drop-outline",
					"maxclass": "panel",
					"patching_rect": [
						520.0,
						4412.0,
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
						11.0,
						198.0,
						24.0,
						24.0
					],
					"varname": "drop_outline"
				}
			},
			{
				"box": {
					"id": "obj-gate-drop-label",
					"maxclass": "comment",
					"patching_rect": [
						520.0,
						4438.0,
						50.0,
						18.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"presentation": 1,
					"presentation_rect": [
						-2.0,
						180.0,
						50.0,
						18.0
					],
					"text": "Drop",
					"textjustification": 1,
					"varname": "lbl_drop"
				}
			},
			{
				"box": {
					"id": "obj-gate-drop-sel",
					"maxclass": "newobj",
					"patching_rect": [
						520.0,
						4642.0,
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
					"id": "obj-gate-drop-tap",
					"maxclass": "newobj",
					"patching_rect": [
						520.0,
						4677.0,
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
					"id": "obj-gate-drop-press",
					"maxclass": "newobj",
					"patching_rect": [
						580.0,
						4712.0,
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
					"id": "obj-gate-drop-release",
					"maxclass": "message",
					"patching_rect": [
						520.0,
						4747.0,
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
					"id": "obj-gate-drop-on",
					"maxclass": "message",
					"patching_rect": [
						580.0,
						4747.0,
						120.0,
						22.0
					],
					"text": "param drop_gate 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-drop-arm",
					"maxclass": "message",
					"patching_rect": [
						720.0,
						4747.0,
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
					"id": "obj-gate-drop-count",
					"maxclass": "newobj",
					"patching_rect": [
						790.0,
						4642.0,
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
					"id": "obj-gate-drop-add",
					"maxclass": "newobj",
					"patching_rect": [
						830.0,
						4672.0,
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
					"id": "obj-gate-drop-match",
					"maxclass": "newobj",
					"patching_rect": [
						790.0,
						4702.0,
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
					"id": "obj-gate-drop-off",
					"maxclass": "message",
					"patching_rect": [
						790.0,
						4732.0,
						120.0,
						22.0
					],
					"text": "param drop_gate 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-drop-draw",
					"maxclass": "newobj",
					"patching_rect": [
						790.0,
						4612.0,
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
					"id": "obj-gate-drop-load",
					"maxclass": "newobj",
					"patching_rect": [
						720.0,
						4717.0,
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
					"id": "obj-raw-1",
					"maxclass": "button",
					"patching_rect": [
						90.0,
						4412.0,
						24.0,
						24.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"presentation": 1,
					"presentation_rect": [
						48.0,
						198.0,
						24.0,
						24.0
					],
					"varname": "reset_button",
					"hint": "Restart from new seed patches",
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
					"id": "obj-raw-2",
					"maxclass": "comment",
					"patching_rect": [
						90.0,
						4438.0,
						50.0,
						18.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"presentation": 1,
					"presentation_rect": [
						35.0,
						180.0,
						50.0,
						18.0
					],
					"text": "Reset",
					"textjustification": 1,
					"varname": "lbl_reset"
				}
			},
			{
				"box": {
					"id": "obj-raw-3",
					"maxclass": "newobj",
					"patching_rect": [
						90.0,
						4472.0,
						52.0,
						22.0
					],
					"text": "t b b b",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"bang",
						"bang",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-4",
					"maxclass": "newobj",
					"patching_rect": [
						200.0,
						4422.0,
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
					"id": "obj-raw-5",
					"maxclass": "newobj",
					"patching_rect": [
						200.0,
						4447.0,
						60.0,
						22.0
					],
					"text": "delay 200",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-6",
					"maxclass": "message",
					"patching_rect": [
						150.0,
						4512.0,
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
					"id": "obj-raw-7",
					"maxclass": "message",
					"patching_rect": [
						90.0,
						4512.0,
						80.0,
						22.0
					],
					"text": "param reseed 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-8",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						4512.0,
						50.0,
						22.0
					],
					"text": "counter",
					"numinlets": 5,
					"numoutlets": 4,
					"outlettype": [
						"int",
						"",
						"",
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-9",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						4542.0,
						110.0,
						22.0
					],
					"text": "prepend param salt",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-10",
					"maxclass": "newobj",
					"patching_rect": [
						260.0,
						4512.0,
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
					"id": "obj-raw-11",
					"maxclass": "newobj",
					"patching_rect": [
						260.0,
						4542.0,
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
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"patching_rect": [
						300.0,
						4572.0,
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
					"id": "obj-raw-13",
					"maxclass": "newobj",
					"patching_rect": [
						260.0,
						4572.0,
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
					"id": "obj-raw-14",
					"maxclass": "message",
					"patching_rect": [
						260.0,
						4602.0,
						85.0,
						22.0
					],
					"text": "param reseed 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-15",
					"maxclass": "newobj",
					"patching_rect": [
						400.0,
						4752.0,
						50.0,
						22.0
					],
					"text": "counter",
					"numinlets": 5,
					"numoutlets": 4,
					"outlettype": [
						"int",
						"",
						"",
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-16",
					"maxclass": "newobj",
					"patching_rect": [
						400.0,
						4782.0,
						140.0,
						22.0
					],
					"text": "prepend param drop_salt",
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
						"gs",
						0.0,
						48.0,
						141.0,
						"inline"
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "graph",
					"patching_rect": [
						400.0,
						4852.0,
						155.0,
						60.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						20.0,
						141.0,
						48.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"gain",
						"gain_bar",
						0.0,
						10.0,
						83.0,
						0.0,
						"mix",
						"a_to_b",
						0.0,
						100.0,
						120.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						400.0,
						4792.0,
						153.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						149.0,
						153.0,
						12.0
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
						260.0,
						154.0,
						78.0,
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
						2058.9814807757994,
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
					"text": "s #0_regime",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.5,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_cell_h",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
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
					"text": "s #0_step_rate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						368.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_mix_pct",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						478.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_grid_w",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						4776.0,
						72.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_grid_h",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2005.4814807757991,
						2606.0,
						72.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_drop_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						580.0,
						4781.0,
						90.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_drop_gate_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						790.0,
						4766.0,
						102.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reseed",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						90.0,
						4546.0,
						72.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_salt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						4576.0,
						60.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reseed_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						4636.0,
						84.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_drop_salt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						4816.0,
						90.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						442.0,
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
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						442.0,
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
					"text": "r #0_drop_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						442.0,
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
					"text": "r #0_drop_gate_2",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						442.0,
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
					"text": "r #0_reseed",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						442.0,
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
					"text": "r #0_salt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						442.0,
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
					"text": "r #0_reseed_2",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						442.0,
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
					"text": "r #0_drop_salt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						442.0,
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
					"text": "r #0_src_map",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						552.0,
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
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						552.0,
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
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						552.0,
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
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						552.0,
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
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						552.0,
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
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						552.0,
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
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						552.0,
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
					"text": "r #0_src_map",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						662.0,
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
					"id": "rt-a17-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						690.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						662.0,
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
					"id": "rt-a19-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						690.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						662.0,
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
					"id": "rt-a21-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						690.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						662.0,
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
					"id": "rt-a23-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						690.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						662.0,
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
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						662.0,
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
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						662.0,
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
					"text": "r #0_src_map",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						772.0,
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
					"id": "rt-a28-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						800.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						772.0,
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
					"id": "rt-a30-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						800.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						772.0,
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
					"id": "rt-a32-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						800.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						772.0,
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
					"id": "rt-a34-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						800.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						772.0,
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
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						772.0,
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
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						772.0,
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
					"text": "r #0_src_map",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						882.0,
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
					"id": "rt-a39-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						910.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						882.0,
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
					"id": "rt-a41-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						910.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						882.0,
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
					"id": "rt-a43-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						910.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						882.0,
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
					"id": "rt-a45-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						910.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						882.0,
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
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						882.0,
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
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						882.0,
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
					"text": "r #0_src_map",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						992.0,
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
					"id": "rt-a50-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1020.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						992.0,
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
					"id": "rt-a52-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1020.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						992.0,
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
					"id": "rt-a54-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1020.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						992.0,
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
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1020.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						992.0,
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
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						992.0,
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
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						992.0,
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
					"text": "r #0_src_map",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1102.0,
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
					"id": "rt-a61-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1130.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1102.0,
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
					"id": "rt-a63-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1130.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1102.0,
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
					"id": "rt-a65-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1130.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1102.0,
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
					"id": "rt-a67-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1130.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1102.0,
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
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1102.0,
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
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1102.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r70"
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
						1212.0,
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
					"id": "rt-a72-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1240.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1212.0,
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
					"id": "rt-a74-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1240.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1212.0,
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
					"id": "rt-a76-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1240.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1212.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r77"
				}
			},
			{
				"box": {
					"id": "rt-a78-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1240.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1212.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r79"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1212.0,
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
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1212.0,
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
					"text": "r #0_src_map",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1322.0,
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
					"id": "rt-a83-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1350.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1322.0,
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
					"id": "rt-a85-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1350.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1322.0,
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
					"id": "rt-a87-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1350.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1322.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r88"
				}
			},
			{
				"box": {
					"id": "rt-a89-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1350.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1322.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r90"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1322.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r91"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1322.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r92"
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
						1432.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r93"
				}
			},
			{
				"box": {
					"id": "rt-a94-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1460.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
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
					"id": "rt-r95"
				}
			},
			{
				"box": {
					"id": "rt-a96-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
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
					"maxclass": "newobj",
					"text": "r #0_cell_h",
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
					"id": "rt-r97"
				}
			},
			{
				"box": {
					"id": "rt-a98-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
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
					"maxclass": "newobj",
					"text": "r #0_step_rate",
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
					"id": "rt-r99"
				}
			},
			{
				"box": {
					"id": "rt-a100-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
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
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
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
					"id": "rt-r101"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r102"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1432.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r103"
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
						1542.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r104"
				}
			},
			{
				"box": {
					"id": "rt-a105-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1570.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1542.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r106"
				}
			},
			{
				"box": {
					"id": "rt-a107-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1570.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1542.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r108"
				}
			},
			{
				"box": {
					"id": "rt-a109-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1570.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1542.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r110"
				}
			},
			{
				"box": {
					"id": "rt-a111-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1570.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1542.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r112"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1542.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r113"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1542.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r114"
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
						1652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r115"
				}
			},
			{
				"box": {
					"id": "rt-a116-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1680.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r117"
				}
			},
			{
				"box": {
					"id": "rt-a118-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1680.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r119"
				}
			},
			{
				"box": {
					"id": "rt-a120-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1680.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r121"
				}
			},
			{
				"box": {
					"id": "rt-a122-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1680.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r123"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r124"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r125"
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
						1762.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r126"
				}
			},
			{
				"box": {
					"id": "rt-a127-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1790.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1762.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r128"
				}
			},
			{
				"box": {
					"id": "rt-a129-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1790.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1762.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r130"
				}
			},
			{
				"box": {
					"id": "rt-a131-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1790.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1762.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r132"
				}
			},
			{
				"box": {
					"id": "rt-a133-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1790.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1762.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r134"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1762.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r135"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1762.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r136"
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
						1872.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r137"
				}
			},
			{
				"box": {
					"id": "rt-a138-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1900.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1872.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r139"
				}
			},
			{
				"box": {
					"id": "rt-a140-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1900.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1872.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r141"
				}
			},
			{
				"box": {
					"id": "rt-a142-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1900.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1872.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r143"
				}
			},
			{
				"box": {
					"id": "rt-a144-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1900.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1872.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r145"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1872.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r146"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1872.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r147"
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
						1982.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r148"
				}
			},
			{
				"box": {
					"id": "rt-a149-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2010.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1982.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r150"
				}
			},
			{
				"box": {
					"id": "rt-a151-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2010.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1982.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r152"
				}
			},
			{
				"box": {
					"id": "rt-a153-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2010.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1982.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r154"
				}
			},
			{
				"box": {
					"id": "rt-a155-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2010.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1982.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r156"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1982.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r157"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1982.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r158"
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
						2092.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r159"
				}
			},
			{
				"box": {
					"id": "rt-a160-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2120.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2092.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r161"
				}
			},
			{
				"box": {
					"id": "rt-a162-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2120.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2092.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r163"
				}
			},
			{
				"box": {
					"id": "rt-a164-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2120.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2092.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r165"
				}
			},
			{
				"box": {
					"id": "rt-a166-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2120.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2092.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r167"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2092.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r168"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2092.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r169"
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
						2202.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r170"
				}
			},
			{
				"box": {
					"id": "rt-a171-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2230.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2202.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r172"
				}
			},
			{
				"box": {
					"id": "rt-a173-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2230.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2202.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r174"
				}
			},
			{
				"box": {
					"id": "rt-a175-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2230.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2202.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r176"
				}
			},
			{
				"box": {
					"id": "rt-a177-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2230.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2202.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r178"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2202.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r179"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2202.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r180"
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
						2312.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r181"
				}
			},
			{
				"box": {
					"id": "rt-a182-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2340.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2312.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r183"
				}
			},
			{
				"box": {
					"id": "rt-a184-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2340.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2312.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r185"
				}
			},
			{
				"box": {
					"id": "rt-a186-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2340.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2312.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r187"
				}
			},
			{
				"box": {
					"id": "rt-a188-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2340.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2312.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r189"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2312.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r190"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2312.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r191"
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
						2422.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r192"
				}
			},
			{
				"box": {
					"id": "rt-a193-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2450.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2422.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r194"
				}
			},
			{
				"box": {
					"id": "rt-a195-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2450.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2422.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r196"
				}
			},
			{
				"box": {
					"id": "rt-a197-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2450.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2422.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r198"
				}
			},
			{
				"box": {
					"id": "rt-a199-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2450.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2422.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r200"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2422.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r201"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2422.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r202"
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
						2532.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r203"
				}
			},
			{
				"box": {
					"id": "rt-a204-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2560.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2532.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r205"
				}
			},
			{
				"box": {
					"id": "rt-a206-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2560.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2532.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r207"
				}
			},
			{
				"box": {
					"id": "rt-a208-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2560.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2532.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r209"
				}
			},
			{
				"box": {
					"id": "rt-a210-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2560.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2532.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r211"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2532.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r212"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2532.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r213"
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
						2642.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r214"
				}
			},
			{
				"box": {
					"id": "rt-a215-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2670.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2642.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r216"
				}
			},
			{
				"box": {
					"id": "rt-a217-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2670.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2642.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r218"
				}
			},
			{
				"box": {
					"id": "rt-a219-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2670.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2642.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r220"
				}
			},
			{
				"box": {
					"id": "rt-a221-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2670.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2642.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r222"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2642.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r223"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2642.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r224"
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
						2752.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r225"
				}
			},
			{
				"box": {
					"id": "rt-a226-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2780.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2752.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r227"
				}
			},
			{
				"box": {
					"id": "rt-a228-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2780.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2752.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r229"
				}
			},
			{
				"box": {
					"id": "rt-a230-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2780.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2752.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r231"
				}
			},
			{
				"box": {
					"id": "rt-a232-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2780.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2752.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r233"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2752.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r234"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2752.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r235"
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
						2862.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r236"
				}
			},
			{
				"box": {
					"id": "rt-a237-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2890.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2862.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r238"
				}
			},
			{
				"box": {
					"id": "rt-a239-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2890.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2862.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r240"
				}
			},
			{
				"box": {
					"id": "rt-a241-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						2890.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2862.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r242"
				}
			},
			{
				"box": {
					"id": "rt-a243-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						2890.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2862.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r244"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2862.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r245"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2862.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r246"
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
						2972.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r247"
				}
			},
			{
				"box": {
					"id": "rt-a248-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3000.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2972.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r249"
				}
			},
			{
				"box": {
					"id": "rt-a250-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3000.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2972.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r251"
				}
			},
			{
				"box": {
					"id": "rt-a252-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3000.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						2972.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r253"
				}
			},
			{
				"box": {
					"id": "rt-a254-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3000.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						2972.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r255"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						2972.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r256"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						2972.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r257"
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
						3082.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r258"
				}
			},
			{
				"box": {
					"id": "rt-a259-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3110.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3082.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r260"
				}
			},
			{
				"box": {
					"id": "rt-a261-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3110.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3082.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r262"
				}
			},
			{
				"box": {
					"id": "rt-a263-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3110.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3082.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r264"
				}
			},
			{
				"box": {
					"id": "rt-a265-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3110.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3082.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r266"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3082.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r267"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3082.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r268"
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
						3192.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r269"
				}
			},
			{
				"box": {
					"id": "rt-a270-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3220.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3192.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r271"
				}
			},
			{
				"box": {
					"id": "rt-a272-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3220.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3192.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r273"
				}
			},
			{
				"box": {
					"id": "rt-a274-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3220.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3192.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r275"
				}
			},
			{
				"box": {
					"id": "rt-a276-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3220.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3192.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r277"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3192.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r278"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3192.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r279"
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
						3302.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r280"
				}
			},
			{
				"box": {
					"id": "rt-a281-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3330.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3302.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r282"
				}
			},
			{
				"box": {
					"id": "rt-a283-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3330.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3302.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r284"
				}
			},
			{
				"box": {
					"id": "rt-a285-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3330.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3302.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r286"
				}
			},
			{
				"box": {
					"id": "rt-a287-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3330.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3302.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r288"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3302.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r289"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3302.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r290"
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
						3412.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r291"
				}
			},
			{
				"box": {
					"id": "rt-a292-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3440.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3412.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r293"
				}
			},
			{
				"box": {
					"id": "rt-a294-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3440.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3412.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r295"
				}
			},
			{
				"box": {
					"id": "rt-a296-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3440.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3412.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r297"
				}
			},
			{
				"box": {
					"id": "rt-a298-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3440.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3412.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r299"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3412.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r300"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3412.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r301"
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
						3522.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r302"
				}
			},
			{
				"box": {
					"id": "rt-a303-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3550.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3522.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r304"
				}
			},
			{
				"box": {
					"id": "rt-a305-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3550.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3522.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r306"
				}
			},
			{
				"box": {
					"id": "rt-a307-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3550.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3522.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r308"
				}
			},
			{
				"box": {
					"id": "rt-a309-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3550.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3522.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r310"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3522.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r311"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3522.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r312"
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
						3632.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r313"
				}
			},
			{
				"box": {
					"id": "rt-a314-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3660.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3632.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r315"
				}
			},
			{
				"box": {
					"id": "rt-a316-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3660.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3632.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r317"
				}
			},
			{
				"box": {
					"id": "rt-a318-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3660.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3632.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r319"
				}
			},
			{
				"box": {
					"id": "rt-a320-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3660.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3632.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r321"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3632.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r322"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3632.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r323"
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
						3742.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r324"
				}
			},
			{
				"box": {
					"id": "rt-a325-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3770.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3742.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r326"
				}
			},
			{
				"box": {
					"id": "rt-a327-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3770.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3742.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r328"
				}
			},
			{
				"box": {
					"id": "rt-a329-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3770.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3742.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r330"
				}
			},
			{
				"box": {
					"id": "rt-a331-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3770.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3742.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r332"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3742.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r333"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3742.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r334"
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
						3852.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r335"
				}
			},
			{
				"box": {
					"id": "rt-a336-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3880.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3852.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r337"
				}
			},
			{
				"box": {
					"id": "rt-a338-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3880.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3852.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r339"
				}
			},
			{
				"box": {
					"id": "rt-a340-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3880.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3852.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r341"
				}
			},
			{
				"box": {
					"id": "rt-a342-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3880.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3852.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r343"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3852.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r344"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3852.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r345"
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
						3962.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r346"
				}
			},
			{
				"box": {
					"id": "rt-a347-obj-21",
					"maxclass": "attrui",
					"attr": "regime",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						3990.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_regime",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						3962.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r348"
				}
			},
			{
				"box": {
					"id": "rt-a349-obj-24",
					"maxclass": "attrui",
					"attr": "cell_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						3990.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_cell_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						3962.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r350"
				}
			},
			{
				"box": {
					"id": "rt-a351-obj-27",
					"maxclass": "attrui",
					"attr": "step_rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						3990.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_step_rate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						3962.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r352"
				}
			},
			{
				"box": {
					"id": "rt-a353-obj-33",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						3990.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_mix_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						3962.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r354"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						3962.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r355"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						3962.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r356"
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
						4072.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r357"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						4072.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r358"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						4072.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r359"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						4072.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r360"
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
						4182.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r361"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						4182.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r362"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						4182.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r363"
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
						4134.0,
						1269.5,
						4134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-20a",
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
						4134.0,
						1269.5,
						4134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-20a",
						0
					],
					"destination": [
						"obj-51",
						0
					],
					"midpoints": [
						39.5,
						148.0,
						18.0,
						148.0,
						18.0,
						504.0,
						1269.5,
						504.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-20a",
						0
					],
					"destination": [
						"obj-84",
						0
					],
					"midpoints": [
						39.5,
						148.0,
						13.0,
						148.0,
						13.0,
						4244.0,
						1269.5,
						4244.0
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
					],
					"midpoints": [
						1269.5,
						4168.0,
						1476.0,
						4168.0,
						1476.0,
						4316.0,
						1269.5,
						4316.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						614.0,
						1450.5,
						614.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						724.0,
						1450.5,
						724.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						834.0,
						1450.5,
						834.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						944.0,
						1450.5,
						944.0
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
						"obj-56",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						13.0,
						98.0,
						13.0,
						1054.0,
						1450.5,
						1054.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						1164.0,
						1450.5,
						1164.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						1274.0,
						1450.5,
						1274.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						1384.0,
						1450.5,
						1384.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						1494.0,
						1450.5,
						1494.0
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
						"obj-61",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						13.0,
						98.0,
						13.0,
						1604.0,
						1450.5,
						1604.0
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
						"obj-62",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						1714.0,
						1450.5,
						1714.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						1824.0,
						1450.5,
						1824.0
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
						"obj-64",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						1934.0,
						1450.5,
						1934.0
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
						"obj-65",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						2044.0,
						1450.5,
						2044.0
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
						"obj-66",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						13.0,
						98.0,
						13.0,
						2154.0,
						1450.5,
						2154.0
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
						"obj-67",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						2264.0,
						1450.5,
						2264.0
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
						"obj-68",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						2374.0,
						1450.5,
						2374.0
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
						"obj-69",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						2484.0,
						1450.5,
						2484.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						2594.0,
						1450.5,
						2594.0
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
						"obj-71",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						13.0,
						98.0,
						13.0,
						2704.0,
						1450.5,
						2704.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						2814.0,
						1450.5,
						2814.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						2924.0,
						1450.5,
						2924.0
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
						"obj-74",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						3034.0,
						1450.5,
						3034.0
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
						"obj-75",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						3144.0,
						1450.5,
						3144.0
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
						"obj-76",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						13.0,
						98.0,
						13.0,
						3254.0,
						1450.5,
						3254.0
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
						"obj-77",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						3364.0,
						1450.5,
						3364.0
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
						"obj-78",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						3474.0,
						1450.5,
						3474.0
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
						"obj-79",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						3584.0,
						1450.5,
						3584.0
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
						"obj-80",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						3694.0,
						1450.5,
						3694.0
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
						1
					],
					"midpoints": [
						269.5,
						98.0,
						13.0,
						98.0,
						13.0,
						3804.0,
						1450.5,
						3804.0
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
						"obj-82",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						3914.0,
						1450.5,
						3914.0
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
						"obj-83",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						4024.0,
						1450.5,
						4024.0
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
						"obj-77",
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
						"obj-82",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-82",
						0
					],
					"destination": [
						"obj-83",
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
						"obj-50",
						0
					],
					"midpoints": [
						1269.5,
						4061.0,
						1488.0,
						4061.0,
						1488.0,
						441.0,
						1269.5,
						441.0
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
						"obj-5",
						1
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
						1
					],
					"midpoints": [
						1269.5,
						4064.0,
						1500.0,
						4064.0,
						1500.0,
						4238.0,
						1450.5,
						4238.0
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
						489.5,
						4440.0,
						23.0,
						4440.0,
						23.0,
						4134.0,
						1269.5,
						4134.0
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
						"obj-84",
						0
					],
					"midpoints": [
						489.5,
						4440.0,
						18.0,
						4440.0,
						18.0,
						4244.0,
						1269.5,
						4244.0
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
						1
					],
					"destination": [
						"obj-rd-30",
						1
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
						"obj-rd-31",
						1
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
						"obj-rd-30",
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
						"obj-rd-31",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-31",
						0
					],
					"destination": [
						"obj-rd-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-31",
						0
					],
					"destination": [
						"obj-rd-34",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-30",
						0
					],
					"destination": [
						"obj-rd-32",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-30",
						0
					],
					"destination": [
						"obj-rd-34",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-34",
						0
					],
					"destination": [
						"obj-rd-35",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-50",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						13.0,
						4830.0,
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
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-51",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						8.0,
						4830.0,
						8.0,
						504.0,
						1269.5,
						504.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-52",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						28.0,
						4830.0,
						28.0,
						614.0,
						1269.5,
						614.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						23.0,
						4830.0,
						23.0,
						724.0,
						1269.5,
						724.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						18.0,
						4830.0,
						18.0,
						834.0,
						1269.5,
						834.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						13.0,
						4830.0,
						13.0,
						944.0,
						1269.5,
						944.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						8.0,
						4830.0,
						8.0,
						1054.0,
						1269.5,
						1054.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						28.0,
						4830.0,
						28.0,
						1164.0,
						1269.5,
						1164.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						23.0,
						4830.0,
						23.0,
						1274.0,
						1269.5,
						1274.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						18.0,
						4830.0,
						18.0,
						1384.0,
						1269.5,
						1384.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						13.0,
						4830.0,
						13.0,
						1494.0,
						1269.5,
						1494.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						8.0,
						4830.0,
						8.0,
						1604.0,
						1269.5,
						1604.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						28.0,
						4830.0,
						28.0,
						1714.0,
						1269.5,
						1714.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						23.0,
						4830.0,
						23.0,
						1824.0,
						1269.5,
						1824.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						18.0,
						4830.0,
						18.0,
						1934.0,
						1269.5,
						1934.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						13.0,
						4830.0,
						13.0,
						2044.0,
						1269.5,
						2044.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						8.0,
						4830.0,
						8.0,
						2154.0,
						1269.5,
						2154.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						28.0,
						4830.0,
						28.0,
						2264.0,
						1269.5,
						2264.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-68",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						23.0,
						4830.0,
						23.0,
						2374.0,
						1269.5,
						2374.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-69",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						18.0,
						4830.0,
						18.0,
						2484.0,
						1269.5,
						2484.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						13.0,
						4830.0,
						13.0,
						2594.0,
						1269.5,
						2594.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						8.0,
						4830.0,
						8.0,
						2704.0,
						1269.5,
						2704.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						28.0,
						4830.0,
						28.0,
						2814.0,
						1269.5,
						2814.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						23.0,
						4830.0,
						23.0,
						2924.0,
						1269.5,
						2924.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-74",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						18.0,
						4830.0,
						18.0,
						3034.0,
						1269.5,
						3034.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-75",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						13.0,
						4830.0,
						13.0,
						3144.0,
						1269.5,
						3144.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-76",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						8.0,
						4830.0,
						8.0,
						3254.0,
						1269.5,
						3254.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-77",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						28.0,
						4830.0,
						28.0,
						3364.0,
						1269.5,
						3364.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-78",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						23.0,
						4830.0,
						23.0,
						3474.0,
						1269.5,
						3474.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-79",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						18.0,
						4830.0,
						18.0,
						3584.0,
						1269.5,
						3584.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-80",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						13.0,
						4830.0,
						13.0,
						3694.0,
						1269.5,
						3694.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-81",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						8.0,
						4830.0,
						8.0,
						3804.0,
						1269.5,
						3804.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-82",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						28.0,
						4830.0,
						28.0,
						3914.0,
						1269.5,
						3914.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-35",
						0
					],
					"destination": [
						"obj-83",
						0
					],
					"midpoints": [
						839.5,
						4830.0,
						23.0,
						4830.0,
						23.0,
						4024.0,
						1269.5,
						4024.0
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
						"obj-gate-drop-sel",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-button",
						1
					],
					"destination": [
						"obj-gate-drop-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-button",
						0
					],
					"destination": [
						"obj-gate-drop-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-sel",
						0
					],
					"destination": [
						"obj-gate-drop-tap",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-sel",
						1
					],
					"destination": [
						"obj-gate-drop-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-sel",
						2
					],
					"destination": [
						"obj-gate-drop-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-tap",
						1
					],
					"destination": [
						"obj-gate-drop-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-tap",
						0
					],
					"destination": [
						"obj-gate-drop-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-press",
						1
					],
					"destination": [
						"obj-gate-drop-arm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-arm",
						0
					],
					"destination": [
						"obj-gate-drop-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-press",
						0
					],
					"destination": [
						"obj-gate-drop-on",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-release",
						0
					],
					"destination": [
						"obj-gate-drop-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-draw",
						0
					],
					"destination": [
						"obj-gate-drop-count",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-count",
						0
					],
					"destination": [
						"obj-gate-drop-add",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-add",
						0
					],
					"destination": [
						"obj-gate-drop-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-count",
						0
					],
					"destination": [
						"obj-gate-drop-match",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-match",
						0
					],
					"destination": [
						"obj-gate-drop-off",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-load",
						0
					],
					"destination": [
						"obj-gate-drop-arm",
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
						"obj-raw-3",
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
						"obj-raw-3",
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
						0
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
						"obj-raw-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-3",
						2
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
						0
					],
					"destination": [
						"obj-raw-11",
						1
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
						"obj-raw-7",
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
						"obj-raw-8",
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
						"obj-raw-9",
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
						"obj-raw-11",
						1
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
						"obj-raw-13",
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
						"obj-raw-14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-drop-press",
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
						"obj-36",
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
						"obj-rd-32",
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
						"obj-rd-33",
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
						"obj-gate-drop-on",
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
						"obj-gate-drop-off",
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
						"obj-raw-7",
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
						"obj-raw-9",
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
						"obj-raw-14",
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
						"obj-raw-16",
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
						"rt-r1",
						0
					],
					"destination": [
						"obj-51",
						0
					],
					"midpoints": [
						49.5,
						503.0,
						1269.5,
						503.0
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
						"obj-51",
						0
					],
					"midpoints": [
						199.5,
						503.0,
						1269.5,
						503.0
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
						"obj-51",
						0
					],
					"midpoints": [
						349.5,
						503.0,
						1269.5,
						503.0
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
						"obj-51",
						0
					],
					"midpoints": [
						499.5,
						503.0,
						1269.5,
						503.0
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
						"obj-51",
						0
					],
					"midpoints": [
						649.5,
						503.0,
						1269.5,
						503.0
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
						799.5,
						503.0,
						1269.5,
						503.0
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
						"obj-51",
						0
					],
					"midpoints": [
						949.5,
						503.0,
						1269.5,
						503.0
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
						"obj-51",
						0
					],
					"midpoints": [
						1099.5,
						503.0,
						1269.5,
						503.0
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
						49.5,
						613.0,
						1269.5,
						613.0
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
					],
					"midpoints": [
						199.5,
						613.0,
						1269.5,
						613.0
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
					],
					"midpoints": [
						349.5,
						613.0,
						1269.5,
						613.0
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
					],
					"midpoints": [
						499.5,
						613.0,
						1269.5,
						613.0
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
						649.5,
						613.0,
						1269.5,
						613.0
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
						"obj-52",
						0
					],
					"midpoints": [
						799.5,
						613.0,
						1269.5,
						613.0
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
						"obj-52",
						0
					],
					"midpoints": [
						949.5,
						613.0,
						1269.5,
						613.0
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
						723.0,
						1269.5,
						723.0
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
						"rt-a17-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a17-obj-21",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						199.5,
						723.0,
						1269.5,
						723.0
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
						"rt-a19-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a19-obj-24",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						349.5,
						723.0,
						1269.5,
						723.0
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
						"rt-a21-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a21-obj-27",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						499.5,
						723.0,
						1269.5,
						723.0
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
						"rt-a23-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a23-obj-33",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						649.5,
						723.0,
						1269.5,
						723.0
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
						799.5,
						723.0,
						1269.5,
						723.0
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
						949.5,
						723.0,
						1269.5,
						723.0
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
						833.0,
						1269.5,
						833.0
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
						"rt-a28-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a28-obj-21",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						199.5,
						833.0,
						1269.5,
						833.0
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
						"rt-a30-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a30-obj-24",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						349.5,
						833.0,
						1269.5,
						833.0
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
						"rt-a32-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a32-obj-27",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						499.5,
						833.0,
						1269.5,
						833.0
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
						"rt-a34-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a34-obj-33",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						649.5,
						833.0,
						1269.5,
						833.0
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
						"obj-54",
						0
					],
					"midpoints": [
						799.5,
						833.0,
						1269.5,
						833.0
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
						"obj-54",
						0
					],
					"midpoints": [
						949.5,
						833.0,
						1269.5,
						833.0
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
						"obj-55",
						0
					],
					"midpoints": [
						49.5,
						943.0,
						1269.5,
						943.0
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
						"rt-a39-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a39-obj-21",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						199.5,
						943.0,
						1269.5,
						943.0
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
						"rt-a41-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a41-obj-24",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						349.5,
						943.0,
						1269.5,
						943.0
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
						"rt-a43-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a43-obj-27",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						499.5,
						943.0,
						1269.5,
						943.0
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
						"rt-a45-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a45-obj-33",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						649.5,
						943.0,
						1269.5,
						943.0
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
						"obj-55",
						0
					],
					"midpoints": [
						799.5,
						943.0,
						1269.5,
						943.0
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
						"obj-55",
						0
					],
					"midpoints": [
						949.5,
						943.0,
						1269.5,
						943.0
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
						"obj-56",
						0
					],
					"midpoints": [
						49.5,
						1053.0,
						1269.5,
						1053.0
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
						"rt-a50-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a50-obj-21",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						199.5,
						1053.0,
						1269.5,
						1053.0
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
						"rt-a52-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a52-obj-24",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						349.5,
						1053.0,
						1269.5,
						1053.0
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
						"rt-a54-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a54-obj-27",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						499.5,
						1053.0,
						1269.5,
						1053.0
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
						"obj-56",
						0
					],
					"midpoints": [
						649.5,
						1053.0,
						1269.5,
						1053.0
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
						"obj-56",
						0
					],
					"midpoints": [
						799.5,
						1053.0,
						1269.5,
						1053.0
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
						"obj-56",
						0
					],
					"midpoints": [
						949.5,
						1053.0,
						1269.5,
						1053.0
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
						"obj-57",
						0
					],
					"midpoints": [
						49.5,
						1163.0,
						1269.5,
						1163.0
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
						"rt-a61-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a61-obj-21",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						199.5,
						1163.0,
						1269.5,
						1163.0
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
						"rt-a63-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a63-obj-24",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						349.5,
						1163.0,
						1269.5,
						1163.0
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
						"rt-a65-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a65-obj-27",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						499.5,
						1163.0,
						1269.5,
						1163.0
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
						"rt-a67-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a67-obj-33",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						649.5,
						1163.0,
						1269.5,
						1163.0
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
						"obj-57",
						0
					],
					"midpoints": [
						799.5,
						1163.0,
						1269.5,
						1163.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r70",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						949.5,
						1163.0,
						1269.5,
						1163.0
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
						"obj-58",
						0
					],
					"midpoints": [
						49.5,
						1273.0,
						1269.5,
						1273.0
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
						"rt-a72-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a72-obj-21",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						199.5,
						1273.0,
						1269.5,
						1273.0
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
						"rt-a74-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a74-obj-24",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						349.5,
						1273.0,
						1269.5,
						1273.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r77",
						0
					],
					"destination": [
						"rt-a76-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a76-obj-27",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						499.5,
						1273.0,
						1269.5,
						1273.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r79",
						0
					],
					"destination": [
						"rt-a78-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a78-obj-33",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						649.5,
						1273.0,
						1269.5,
						1273.0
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
						"obj-58",
						0
					],
					"midpoints": [
						799.5,
						1273.0,
						1269.5,
						1273.0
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
						"obj-58",
						0
					],
					"midpoints": [
						949.5,
						1273.0,
						1269.5,
						1273.0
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
						"obj-59",
						0
					],
					"midpoints": [
						49.5,
						1383.0,
						1269.5,
						1383.0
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
						"rt-a83-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a83-obj-21",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						199.5,
						1383.0,
						1269.5,
						1383.0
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
						"rt-a85-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a85-obj-24",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						349.5,
						1383.0,
						1269.5,
						1383.0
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
						"rt-a87-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a87-obj-27",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						499.5,
						1383.0,
						1269.5,
						1383.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r90",
						0
					],
					"destination": [
						"rt-a89-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a89-obj-33",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						649.5,
						1383.0,
						1269.5,
						1383.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r91",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						799.5,
						1383.0,
						1269.5,
						1383.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r92",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						949.5,
						1383.0,
						1269.5,
						1383.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r93",
						0
					],
					"destination": [
						"obj-60",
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
						"rt-r95",
						0
					],
					"destination": [
						"rt-a94-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a94-obj-21",
						0
					],
					"destination": [
						"obj-60",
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
						"rt-r97",
						0
					],
					"destination": [
						"rt-a96-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a96-obj-24",
						0
					],
					"destination": [
						"obj-60",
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
						"rt-r99",
						0
					],
					"destination": [
						"rt-a98-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a98-obj-27",
						0
					],
					"destination": [
						"obj-60",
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
						"rt-r101",
						0
					],
					"destination": [
						"rt-a100-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a100-obj-33",
						0
					],
					"destination": [
						"obj-60",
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
						"rt-r102",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						799.5,
						1493.0,
						1269.5,
						1493.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r103",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						949.5,
						1493.0,
						1269.5,
						1493.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r104",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						49.5,
						1603.0,
						1269.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r106",
						0
					],
					"destination": [
						"rt-a105-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a105-obj-21",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						199.5,
						1603.0,
						1269.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r108",
						0
					],
					"destination": [
						"rt-a107-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a107-obj-24",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						349.5,
						1603.0,
						1269.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r110",
						0
					],
					"destination": [
						"rt-a109-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a109-obj-27",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						499.5,
						1603.0,
						1269.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r112",
						0
					],
					"destination": [
						"rt-a111-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a111-obj-33",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						649.5,
						1603.0,
						1269.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r113",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						799.5,
						1603.0,
						1269.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r114",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						949.5,
						1603.0,
						1269.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r115",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						49.5,
						1713.0,
						1269.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r117",
						0
					],
					"destination": [
						"rt-a116-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a116-obj-21",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						199.5,
						1713.0,
						1269.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r119",
						0
					],
					"destination": [
						"rt-a118-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a118-obj-24",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						349.5,
						1713.0,
						1269.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r121",
						0
					],
					"destination": [
						"rt-a120-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a120-obj-27",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						499.5,
						1713.0,
						1269.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r123",
						0
					],
					"destination": [
						"rt-a122-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a122-obj-33",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						649.5,
						1713.0,
						1269.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r124",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						799.5,
						1713.0,
						1269.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r125",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						949.5,
						1713.0,
						1269.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r126",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						49.5,
						1823.0,
						1269.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r128",
						0
					],
					"destination": [
						"rt-a127-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a127-obj-21",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						199.5,
						1823.0,
						1269.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r130",
						0
					],
					"destination": [
						"rt-a129-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a129-obj-24",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						349.5,
						1823.0,
						1269.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r132",
						0
					],
					"destination": [
						"rt-a131-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a131-obj-27",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						499.5,
						1823.0,
						1269.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r134",
						0
					],
					"destination": [
						"rt-a133-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a133-obj-33",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						649.5,
						1823.0,
						1269.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r135",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						799.5,
						1823.0,
						1269.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r136",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						949.5,
						1823.0,
						1269.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r137",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						49.5,
						1933.0,
						1269.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r139",
						0
					],
					"destination": [
						"rt-a138-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a138-obj-21",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						199.5,
						1933.0,
						1269.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r141",
						0
					],
					"destination": [
						"rt-a140-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a140-obj-24",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						349.5,
						1933.0,
						1269.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r143",
						0
					],
					"destination": [
						"rt-a142-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a142-obj-27",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						499.5,
						1933.0,
						1269.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r145",
						0
					],
					"destination": [
						"rt-a144-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a144-obj-33",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						649.5,
						1933.0,
						1269.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r146",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						799.5,
						1933.0,
						1269.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r147",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						949.5,
						1933.0,
						1269.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r148",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						49.5,
						2043.0,
						1269.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r150",
						0
					],
					"destination": [
						"rt-a149-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a149-obj-21",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						199.5,
						2043.0,
						1269.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r152",
						0
					],
					"destination": [
						"rt-a151-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a151-obj-24",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						349.5,
						2043.0,
						1269.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r154",
						0
					],
					"destination": [
						"rt-a153-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a153-obj-27",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						499.5,
						2043.0,
						1269.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r156",
						0
					],
					"destination": [
						"rt-a155-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a155-obj-33",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						649.5,
						2043.0,
						1269.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r157",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						799.5,
						2043.0,
						1269.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r158",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						949.5,
						2043.0,
						1269.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r159",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						49.5,
						2153.0,
						1269.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r161",
						0
					],
					"destination": [
						"rt-a160-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a160-obj-21",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						199.5,
						2153.0,
						1269.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r163",
						0
					],
					"destination": [
						"rt-a162-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a162-obj-24",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						349.5,
						2153.0,
						1269.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r165",
						0
					],
					"destination": [
						"rt-a164-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a164-obj-27",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						499.5,
						2153.0,
						1269.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r167",
						0
					],
					"destination": [
						"rt-a166-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a166-obj-33",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						649.5,
						2153.0,
						1269.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r168",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						799.5,
						2153.0,
						1269.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r169",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						949.5,
						2153.0,
						1269.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r170",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						49.5,
						2263.0,
						1269.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r172",
						0
					],
					"destination": [
						"rt-a171-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a171-obj-21",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						199.5,
						2263.0,
						1269.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r174",
						0
					],
					"destination": [
						"rt-a173-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a173-obj-24",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						349.5,
						2263.0,
						1269.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r176",
						0
					],
					"destination": [
						"rt-a175-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a175-obj-27",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						499.5,
						2263.0,
						1269.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r178",
						0
					],
					"destination": [
						"rt-a177-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a177-obj-33",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						649.5,
						2263.0,
						1269.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r179",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						799.5,
						2263.0,
						1269.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r180",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						949.5,
						2263.0,
						1269.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r181",
						0
					],
					"destination": [
						"obj-68",
						0
					],
					"midpoints": [
						49.5,
						2373.0,
						1269.5,
						2373.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r183",
						0
					],
					"destination": [
						"rt-a182-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a182-obj-21",
						0
					],
					"destination": [
						"obj-68",
						0
					],
					"midpoints": [
						199.5,
						2373.0,
						1269.5,
						2373.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r185",
						0
					],
					"destination": [
						"rt-a184-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a184-obj-24",
						0
					],
					"destination": [
						"obj-68",
						0
					],
					"midpoints": [
						349.5,
						2373.0,
						1269.5,
						2373.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r187",
						0
					],
					"destination": [
						"rt-a186-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a186-obj-27",
						0
					],
					"destination": [
						"obj-68",
						0
					],
					"midpoints": [
						499.5,
						2373.0,
						1269.5,
						2373.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r189",
						0
					],
					"destination": [
						"rt-a188-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a188-obj-33",
						0
					],
					"destination": [
						"obj-68",
						0
					],
					"midpoints": [
						649.5,
						2373.0,
						1269.5,
						2373.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r190",
						0
					],
					"destination": [
						"obj-68",
						0
					],
					"midpoints": [
						799.5,
						2373.0,
						1269.5,
						2373.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r191",
						0
					],
					"destination": [
						"obj-68",
						0
					],
					"midpoints": [
						949.5,
						2373.0,
						1269.5,
						2373.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r192",
						0
					],
					"destination": [
						"obj-69",
						0
					],
					"midpoints": [
						49.5,
						2483.0,
						1269.5,
						2483.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r194",
						0
					],
					"destination": [
						"rt-a193-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a193-obj-21",
						0
					],
					"destination": [
						"obj-69",
						0
					],
					"midpoints": [
						199.5,
						2483.0,
						1269.5,
						2483.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r196",
						0
					],
					"destination": [
						"rt-a195-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a195-obj-24",
						0
					],
					"destination": [
						"obj-69",
						0
					],
					"midpoints": [
						349.5,
						2483.0,
						1269.5,
						2483.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r198",
						0
					],
					"destination": [
						"rt-a197-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a197-obj-27",
						0
					],
					"destination": [
						"obj-69",
						0
					],
					"midpoints": [
						499.5,
						2483.0,
						1269.5,
						2483.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r200",
						0
					],
					"destination": [
						"rt-a199-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a199-obj-33",
						0
					],
					"destination": [
						"obj-69",
						0
					],
					"midpoints": [
						649.5,
						2483.0,
						1269.5,
						2483.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r201",
						0
					],
					"destination": [
						"obj-69",
						0
					],
					"midpoints": [
						799.5,
						2483.0,
						1269.5,
						2483.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r202",
						0
					],
					"destination": [
						"obj-69",
						0
					],
					"midpoints": [
						949.5,
						2483.0,
						1269.5,
						2483.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r203",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						49.5,
						2593.0,
						1269.5,
						2593.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r205",
						0
					],
					"destination": [
						"rt-a204-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a204-obj-21",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						199.5,
						2593.0,
						1269.5,
						2593.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r207",
						0
					],
					"destination": [
						"rt-a206-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a206-obj-24",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						349.5,
						2593.0,
						1269.5,
						2593.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r209",
						0
					],
					"destination": [
						"rt-a208-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a208-obj-27",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						499.5,
						2593.0,
						1269.5,
						2593.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r211",
						0
					],
					"destination": [
						"rt-a210-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a210-obj-33",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						649.5,
						2593.0,
						1269.5,
						2593.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r212",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						799.5,
						2593.0,
						1269.5,
						2593.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r213",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						949.5,
						2593.0,
						1269.5,
						2593.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r214",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						49.5,
						2703.0,
						1269.5,
						2703.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r216",
						0
					],
					"destination": [
						"rt-a215-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a215-obj-21",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						199.5,
						2703.0,
						1269.5,
						2703.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r218",
						0
					],
					"destination": [
						"rt-a217-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a217-obj-24",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						349.5,
						2703.0,
						1269.5,
						2703.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r220",
						0
					],
					"destination": [
						"rt-a219-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a219-obj-27",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						499.5,
						2703.0,
						1269.5,
						2703.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r222",
						0
					],
					"destination": [
						"rt-a221-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a221-obj-33",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						649.5,
						2703.0,
						1269.5,
						2703.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r223",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						799.5,
						2703.0,
						1269.5,
						2703.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r224",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						949.5,
						2703.0,
						1269.5,
						2703.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r225",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						49.5,
						2813.0,
						1269.5,
						2813.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r227",
						0
					],
					"destination": [
						"rt-a226-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a226-obj-21",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						199.5,
						2813.0,
						1269.5,
						2813.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r229",
						0
					],
					"destination": [
						"rt-a228-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a228-obj-24",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						349.5,
						2813.0,
						1269.5,
						2813.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r231",
						0
					],
					"destination": [
						"rt-a230-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a230-obj-27",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						499.5,
						2813.0,
						1269.5,
						2813.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r233",
						0
					],
					"destination": [
						"rt-a232-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a232-obj-33",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						649.5,
						2813.0,
						1269.5,
						2813.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r234",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						799.5,
						2813.0,
						1269.5,
						2813.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r235",
						0
					],
					"destination": [
						"obj-72",
						0
					],
					"midpoints": [
						949.5,
						2813.0,
						1269.5,
						2813.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r236",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						49.5,
						2923.0,
						1269.5,
						2923.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r238",
						0
					],
					"destination": [
						"rt-a237-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a237-obj-21",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						199.5,
						2923.0,
						1269.5,
						2923.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r240",
						0
					],
					"destination": [
						"rt-a239-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a239-obj-24",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						349.5,
						2923.0,
						1269.5,
						2923.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r242",
						0
					],
					"destination": [
						"rt-a241-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a241-obj-27",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						499.5,
						2923.0,
						1269.5,
						2923.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r244",
						0
					],
					"destination": [
						"rt-a243-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a243-obj-33",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						649.5,
						2923.0,
						1269.5,
						2923.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r245",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						799.5,
						2923.0,
						1269.5,
						2923.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r246",
						0
					],
					"destination": [
						"obj-73",
						0
					],
					"midpoints": [
						949.5,
						2923.0,
						1269.5,
						2923.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r247",
						0
					],
					"destination": [
						"obj-74",
						0
					],
					"midpoints": [
						49.5,
						3033.0,
						1269.5,
						3033.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r249",
						0
					],
					"destination": [
						"rt-a248-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a248-obj-21",
						0
					],
					"destination": [
						"obj-74",
						0
					],
					"midpoints": [
						199.5,
						3033.0,
						1269.5,
						3033.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r251",
						0
					],
					"destination": [
						"rt-a250-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a250-obj-24",
						0
					],
					"destination": [
						"obj-74",
						0
					],
					"midpoints": [
						349.5,
						3033.0,
						1269.5,
						3033.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r253",
						0
					],
					"destination": [
						"rt-a252-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a252-obj-27",
						0
					],
					"destination": [
						"obj-74",
						0
					],
					"midpoints": [
						499.5,
						3033.0,
						1269.5,
						3033.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r255",
						0
					],
					"destination": [
						"rt-a254-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a254-obj-33",
						0
					],
					"destination": [
						"obj-74",
						0
					],
					"midpoints": [
						649.5,
						3033.0,
						1269.5,
						3033.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r256",
						0
					],
					"destination": [
						"obj-74",
						0
					],
					"midpoints": [
						799.5,
						3033.0,
						1269.5,
						3033.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r257",
						0
					],
					"destination": [
						"obj-74",
						0
					],
					"midpoints": [
						949.5,
						3033.0,
						1269.5,
						3033.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r258",
						0
					],
					"destination": [
						"obj-75",
						0
					],
					"midpoints": [
						49.5,
						3143.0,
						1269.5,
						3143.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r260",
						0
					],
					"destination": [
						"rt-a259-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a259-obj-21",
						0
					],
					"destination": [
						"obj-75",
						0
					],
					"midpoints": [
						199.5,
						3143.0,
						1269.5,
						3143.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r262",
						0
					],
					"destination": [
						"rt-a261-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a261-obj-24",
						0
					],
					"destination": [
						"obj-75",
						0
					],
					"midpoints": [
						349.5,
						3143.0,
						1269.5,
						3143.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r264",
						0
					],
					"destination": [
						"rt-a263-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a263-obj-27",
						0
					],
					"destination": [
						"obj-75",
						0
					],
					"midpoints": [
						499.5,
						3143.0,
						1269.5,
						3143.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r266",
						0
					],
					"destination": [
						"rt-a265-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a265-obj-33",
						0
					],
					"destination": [
						"obj-75",
						0
					],
					"midpoints": [
						649.5,
						3143.0,
						1269.5,
						3143.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r267",
						0
					],
					"destination": [
						"obj-75",
						0
					],
					"midpoints": [
						799.5,
						3143.0,
						1269.5,
						3143.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r268",
						0
					],
					"destination": [
						"obj-75",
						0
					],
					"midpoints": [
						949.5,
						3143.0,
						1269.5,
						3143.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r269",
						0
					],
					"destination": [
						"obj-76",
						0
					],
					"midpoints": [
						49.5,
						3253.0,
						1269.5,
						3253.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r271",
						0
					],
					"destination": [
						"rt-a270-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a270-obj-21",
						0
					],
					"destination": [
						"obj-76",
						0
					],
					"midpoints": [
						199.5,
						3253.0,
						1269.5,
						3253.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r273",
						0
					],
					"destination": [
						"rt-a272-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a272-obj-24",
						0
					],
					"destination": [
						"obj-76",
						0
					],
					"midpoints": [
						349.5,
						3253.0,
						1269.5,
						3253.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r275",
						0
					],
					"destination": [
						"rt-a274-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a274-obj-27",
						0
					],
					"destination": [
						"obj-76",
						0
					],
					"midpoints": [
						499.5,
						3253.0,
						1269.5,
						3253.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r277",
						0
					],
					"destination": [
						"rt-a276-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a276-obj-33",
						0
					],
					"destination": [
						"obj-76",
						0
					],
					"midpoints": [
						649.5,
						3253.0,
						1269.5,
						3253.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r278",
						0
					],
					"destination": [
						"obj-76",
						0
					],
					"midpoints": [
						799.5,
						3253.0,
						1269.5,
						3253.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r279",
						0
					],
					"destination": [
						"obj-76",
						0
					],
					"midpoints": [
						949.5,
						3253.0,
						1269.5,
						3253.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r280",
						0
					],
					"destination": [
						"obj-77",
						0
					],
					"midpoints": [
						49.5,
						3363.0,
						1269.5,
						3363.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r282",
						0
					],
					"destination": [
						"rt-a281-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a281-obj-21",
						0
					],
					"destination": [
						"obj-77",
						0
					],
					"midpoints": [
						199.5,
						3363.0,
						1269.5,
						3363.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r284",
						0
					],
					"destination": [
						"rt-a283-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a283-obj-24",
						0
					],
					"destination": [
						"obj-77",
						0
					],
					"midpoints": [
						349.5,
						3363.0,
						1269.5,
						3363.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r286",
						0
					],
					"destination": [
						"rt-a285-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a285-obj-27",
						0
					],
					"destination": [
						"obj-77",
						0
					],
					"midpoints": [
						499.5,
						3363.0,
						1269.5,
						3363.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r288",
						0
					],
					"destination": [
						"rt-a287-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a287-obj-33",
						0
					],
					"destination": [
						"obj-77",
						0
					],
					"midpoints": [
						649.5,
						3363.0,
						1269.5,
						3363.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r289",
						0
					],
					"destination": [
						"obj-77",
						0
					],
					"midpoints": [
						799.5,
						3363.0,
						1269.5,
						3363.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r290",
						0
					],
					"destination": [
						"obj-77",
						0
					],
					"midpoints": [
						949.5,
						3363.0,
						1269.5,
						3363.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r291",
						0
					],
					"destination": [
						"obj-78",
						0
					],
					"midpoints": [
						49.5,
						3473.0,
						1269.5,
						3473.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r293",
						0
					],
					"destination": [
						"rt-a292-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a292-obj-21",
						0
					],
					"destination": [
						"obj-78",
						0
					],
					"midpoints": [
						199.5,
						3473.0,
						1269.5,
						3473.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r295",
						0
					],
					"destination": [
						"rt-a294-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a294-obj-24",
						0
					],
					"destination": [
						"obj-78",
						0
					],
					"midpoints": [
						349.5,
						3473.0,
						1269.5,
						3473.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r297",
						0
					],
					"destination": [
						"rt-a296-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a296-obj-27",
						0
					],
					"destination": [
						"obj-78",
						0
					],
					"midpoints": [
						499.5,
						3473.0,
						1269.5,
						3473.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r299",
						0
					],
					"destination": [
						"rt-a298-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a298-obj-33",
						0
					],
					"destination": [
						"obj-78",
						0
					],
					"midpoints": [
						649.5,
						3473.0,
						1269.5,
						3473.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r300",
						0
					],
					"destination": [
						"obj-78",
						0
					],
					"midpoints": [
						799.5,
						3473.0,
						1269.5,
						3473.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r301",
						0
					],
					"destination": [
						"obj-78",
						0
					],
					"midpoints": [
						949.5,
						3473.0,
						1269.5,
						3473.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r302",
						0
					],
					"destination": [
						"obj-79",
						0
					],
					"midpoints": [
						49.5,
						3583.0,
						1269.5,
						3583.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r304",
						0
					],
					"destination": [
						"rt-a303-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a303-obj-21",
						0
					],
					"destination": [
						"obj-79",
						0
					],
					"midpoints": [
						199.5,
						3583.0,
						1269.5,
						3583.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r306",
						0
					],
					"destination": [
						"rt-a305-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a305-obj-24",
						0
					],
					"destination": [
						"obj-79",
						0
					],
					"midpoints": [
						349.5,
						3583.0,
						1269.5,
						3583.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r308",
						0
					],
					"destination": [
						"rt-a307-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a307-obj-27",
						0
					],
					"destination": [
						"obj-79",
						0
					],
					"midpoints": [
						499.5,
						3583.0,
						1269.5,
						3583.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r310",
						0
					],
					"destination": [
						"rt-a309-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a309-obj-33",
						0
					],
					"destination": [
						"obj-79",
						0
					],
					"midpoints": [
						649.5,
						3583.0,
						1269.5,
						3583.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r311",
						0
					],
					"destination": [
						"obj-79",
						0
					],
					"midpoints": [
						799.5,
						3583.0,
						1269.5,
						3583.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r312",
						0
					],
					"destination": [
						"obj-79",
						0
					],
					"midpoints": [
						949.5,
						3583.0,
						1269.5,
						3583.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r313",
						0
					],
					"destination": [
						"obj-80",
						0
					],
					"midpoints": [
						49.5,
						3693.0,
						1269.5,
						3693.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r315",
						0
					],
					"destination": [
						"rt-a314-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a314-obj-21",
						0
					],
					"destination": [
						"obj-80",
						0
					],
					"midpoints": [
						199.5,
						3693.0,
						1269.5,
						3693.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r317",
						0
					],
					"destination": [
						"rt-a316-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a316-obj-24",
						0
					],
					"destination": [
						"obj-80",
						0
					],
					"midpoints": [
						349.5,
						3693.0,
						1269.5,
						3693.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r319",
						0
					],
					"destination": [
						"rt-a318-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a318-obj-27",
						0
					],
					"destination": [
						"obj-80",
						0
					],
					"midpoints": [
						499.5,
						3693.0,
						1269.5,
						3693.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r321",
						0
					],
					"destination": [
						"rt-a320-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a320-obj-33",
						0
					],
					"destination": [
						"obj-80",
						0
					],
					"midpoints": [
						649.5,
						3693.0,
						1269.5,
						3693.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r322",
						0
					],
					"destination": [
						"obj-80",
						0
					],
					"midpoints": [
						799.5,
						3693.0,
						1269.5,
						3693.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r323",
						0
					],
					"destination": [
						"obj-80",
						0
					],
					"midpoints": [
						949.5,
						3693.0,
						1269.5,
						3693.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r324",
						0
					],
					"destination": [
						"obj-81",
						0
					],
					"midpoints": [
						49.5,
						3803.0,
						1269.5,
						3803.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r326",
						0
					],
					"destination": [
						"rt-a325-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a325-obj-21",
						0
					],
					"destination": [
						"obj-81",
						0
					],
					"midpoints": [
						199.5,
						3803.0,
						1269.5,
						3803.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r328",
						0
					],
					"destination": [
						"rt-a327-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a327-obj-24",
						0
					],
					"destination": [
						"obj-81",
						0
					],
					"midpoints": [
						349.5,
						3803.0,
						1269.5,
						3803.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r330",
						0
					],
					"destination": [
						"rt-a329-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a329-obj-27",
						0
					],
					"destination": [
						"obj-81",
						0
					],
					"midpoints": [
						499.5,
						3803.0,
						1269.5,
						3803.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r332",
						0
					],
					"destination": [
						"rt-a331-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a331-obj-33",
						0
					],
					"destination": [
						"obj-81",
						0
					],
					"midpoints": [
						649.5,
						3803.0,
						1269.5,
						3803.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r333",
						0
					],
					"destination": [
						"obj-81",
						0
					],
					"midpoints": [
						799.5,
						3803.0,
						1269.5,
						3803.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r334",
						0
					],
					"destination": [
						"obj-81",
						0
					],
					"midpoints": [
						949.5,
						3803.0,
						1269.5,
						3803.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r335",
						0
					],
					"destination": [
						"obj-82",
						0
					],
					"midpoints": [
						49.5,
						3913.0,
						1269.5,
						3913.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r337",
						0
					],
					"destination": [
						"rt-a336-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a336-obj-21",
						0
					],
					"destination": [
						"obj-82",
						0
					],
					"midpoints": [
						199.5,
						3913.0,
						1269.5,
						3913.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r339",
						0
					],
					"destination": [
						"rt-a338-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a338-obj-24",
						0
					],
					"destination": [
						"obj-82",
						0
					],
					"midpoints": [
						349.5,
						3913.0,
						1269.5,
						3913.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r341",
						0
					],
					"destination": [
						"rt-a340-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a340-obj-27",
						0
					],
					"destination": [
						"obj-82",
						0
					],
					"midpoints": [
						499.5,
						3913.0,
						1269.5,
						3913.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r343",
						0
					],
					"destination": [
						"rt-a342-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a342-obj-33",
						0
					],
					"destination": [
						"obj-82",
						0
					],
					"midpoints": [
						649.5,
						3913.0,
						1269.5,
						3913.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r344",
						0
					],
					"destination": [
						"obj-82",
						0
					],
					"midpoints": [
						799.5,
						3913.0,
						1269.5,
						3913.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r345",
						0
					],
					"destination": [
						"obj-82",
						0
					],
					"midpoints": [
						949.5,
						3913.0,
						1269.5,
						3913.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r346",
						0
					],
					"destination": [
						"obj-83",
						0
					],
					"midpoints": [
						49.5,
						4023.0,
						1269.5,
						4023.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r348",
						0
					],
					"destination": [
						"rt-a347-obj-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a347-obj-21",
						0
					],
					"destination": [
						"obj-83",
						0
					],
					"midpoints": [
						199.5,
						4023.0,
						1269.5,
						4023.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r350",
						0
					],
					"destination": [
						"rt-a349-obj-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a349-obj-24",
						0
					],
					"destination": [
						"obj-83",
						0
					],
					"midpoints": [
						349.5,
						4023.0,
						1269.5,
						4023.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r352",
						0
					],
					"destination": [
						"rt-a351-obj-27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a351-obj-27",
						0
					],
					"destination": [
						"obj-83",
						0
					],
					"midpoints": [
						499.5,
						4023.0,
						1269.5,
						4023.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r354",
						0
					],
					"destination": [
						"rt-a353-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a353-obj-33",
						0
					],
					"destination": [
						"obj-83",
						0
					],
					"midpoints": [
						649.5,
						4023.0,
						1269.5,
						4023.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r355",
						0
					],
					"destination": [
						"obj-83",
						0
					],
					"midpoints": [
						799.5,
						4023.0,
						1269.5,
						4023.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r356",
						0
					],
					"destination": [
						"obj-83",
						0
					],
					"midpoints": [
						949.5,
						4023.0,
						1269.5,
						4023.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r357",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						4133.0,
						1269.5,
						4133.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r358",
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
						199.5,
						4133.0,
						1269.5,
						4133.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r359",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						349.5,
						4133.0,
						1269.5,
						4133.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r360",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						499.5,
						4133.0,
						1269.5,
						4133.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r361",
						0
					],
					"destination": [
						"obj-84",
						0
					],
					"midpoints": [
						49.5,
						4243.0,
						1269.5,
						4243.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r362",
						0
					],
					"destination": [
						"obj-84",
						0
					],
					"midpoints": [
						199.5,
						4243.0,
						1269.5,
						4243.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r363",
						0
					],
					"destination": [
						"obj-84",
						0
					],
					"midpoints": [
						349.5,
						4243.0,
						1269.5,
						4243.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"regime",
				"regime",
				0
			],
			"obj-23": [
				"scale",
				"scale",
				0
			],
			"obj-26": [
				"rate",
				"rate",
				0
			],
			"obj-29": [
				"gain",
				"gain",
				0
			],
			"obj-32": [
				"mix",
				"mix",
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