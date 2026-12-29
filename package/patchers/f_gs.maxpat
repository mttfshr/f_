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
						30.0,
						2152.0,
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
						100.0,
						2152.0,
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
						511.0,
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
						30.0,
						380.0,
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
						30.0,
						430.0,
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
						30.0,
						480.0,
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
						30.0,
						530.0,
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
						30.0,
						580.0,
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
						30.0,
						630.0,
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
						30.0,
						680.0,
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
						30.0,
						730.0,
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
						30.0,
						780.0,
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
						30.0,
						830.0,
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
						30.0,
						880.0,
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
						30.0,
						930.0,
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
						30.0,
						980.0,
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
						30.0,
						1030.0,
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
						30.0,
						1080.0,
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
						30.0,
						1130.0,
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
						30.0,
						1180.0,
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
						30.0,
						1230.0,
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
						30.0,
						1280.0,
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
						30.0,
						1330.0,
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
						30.0,
						1380.0,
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
						30.0,
						1430.0,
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
						30.0,
						1480.0,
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
						30.0,
						1530.0,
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
						30.0,
						1580.0,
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
						30.0,
						1630.0,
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
						30.0,
						1680.0,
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
						30.0,
						1730.0,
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
						30.0,
						1780.0,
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
						30.0,
						1830.0,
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
						30.0,
						1880.0,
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
						30.0,
						1930.0,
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
						30.0,
						1980.0,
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
						30.0,
						2030.0,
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
						30.0,
						2080.0,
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
						250.0,
						2080.0,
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
						980.0,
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
						760.0,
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
						980.0,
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
						992.0,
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
					"param_connect": "#0_gs_s01::scale",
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
					"param_connect": "#0_gs_s01::rate",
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
						254.0,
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
					"param_connect": "#0_gs_s01::mix",
					"parameter_enable": 1,
					"patching_rect": [
						326.0,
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
						980.0,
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
						480.0,
						2242.0,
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
						2242.0,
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
						2272.0,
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
						2242.0,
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
						2272.0,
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
						2542.0,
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
						1060.0,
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
						2572.0,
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
						1060.0,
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
						2602.0,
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
						2632.0,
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
						2242.0,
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
						2242.0,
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
						2242.0,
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
						2268.0,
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
						2472.0,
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
						2507.0,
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
						2542.0,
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
						2577.0,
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
						2577.0,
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
						2577.0,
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
						2472.0,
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
						2502.0,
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
						2532.0,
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
						2562.0,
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
						2442.0,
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
						2547.0,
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
						2242.0,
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
						2268.0,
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
						2302.0,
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
						2252.0,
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
						2277.0,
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
						2342.0,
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
						2342.0,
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
						2342.0,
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
						2372.0,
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
						2342.0,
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
						2372.0,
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
						2402.0,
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
						2402.0,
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
						2432.0,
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
						2582.0,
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
						2612.0,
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
						2682.0,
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
						2622.0,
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
						"obj-20a",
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
						"obj-20a",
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
						"obj-20a",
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
						"obj-56",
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
						"obj-61",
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
						"obj-62",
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
						"obj-64",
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
						"obj-65",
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
						"obj-66",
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
						"obj-67",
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
						"obj-68",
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
						"obj-69",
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
						"obj-70",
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
						"obj-71",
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
						"obj-102",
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
						"obj-102",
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
						"obj-102",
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
						"obj-102",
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
						"obj-102",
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
						"obj-102",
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
						"obj-102",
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
						"obj-82",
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
						"obj-83",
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
						"obj-36",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-21",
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
						"obj-24",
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
						"obj-24",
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
						"obj-24",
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
						"obj-24",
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
						"obj-24",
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
						"obj-24",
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
						"obj-27",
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
						"obj-27",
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
						"obj-27",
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
						"obj-27",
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
						"obj-27",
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
						"obj-27",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-33",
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
						"obj-84",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-32",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-33",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-rd-35",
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
						"obj-gate-drop-on",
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
						"obj-gate-drop-off",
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
						"obj-raw-7",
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
						"obj-raw-9",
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
						"obj-raw-14",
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
						"obj-raw-16",
						0
					],
					"destination": [
						"obj-51",
						0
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