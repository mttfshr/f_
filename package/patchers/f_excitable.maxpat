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
					"comment": "waves (u)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						952.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "recovery (v)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						100.0,
						952.0,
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
					"numoutlets": 14,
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
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						1015.0,
						22.0
					],
					"text": "route excitability recovery curl rate gain floor noise mode life look hue pattern cores reset"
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
						30.0,
						380.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_hold @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_hold"
				}
			},
			{
				"box": {
					"id": "obj-62",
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
									"code": "// codebox_stim.gen -- f_excitable: the stimulus stage, grid_w x grid_h, float32. Reads this frame's stimulus picture,\n// compares its luma with last frame's (its own output, fed back), and writes the kick for the pass stage.\n// Mirror: tests/modules/excitable/excitable_mirror.stim_stage().\n//\n// Inputs: the first inlet is the `r draw` bang (unused), the second the stimulus texture (any size, read bilinear at\n// the grid; an unpatched inlet reads black), the third this stage's own last output.\n// Output: R = luma now, G = the kick, B = 1 (last frame's luma is valid), A = 1.\n// stim_mode 0 Difference: kick = gain x |luma now - luma before| when that is above floor, and 0 on the first frame\n// (B of the feedback is 0 until the stage has run once); stim_mode 1 Level: kick = gain x luma when above floor.\nParam stim_mode(0);\nParam gain(3);\nParam floor_amt(0.02);\n\nlum = 0.2126 * sample(in2, norm).x + 0.7152 * sample(in2, norm).y + 0.0722 * sample(in2, norm).z;\nbefore = nearest(in3, norm).x;\nvalid = nearest(in3, norm).z;\nchange = switch(stim_mode >= 0.5, lum, abs(lum - before) * valid);\nchange = switch(abs(change) < 1e30, change, 0);\nkick = switch(change > floor_amt, change * gain, 0);\nout1 = vec(lum, kick, 1, 1);\n",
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
						380.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_stim @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_stim"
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
						430.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_hstim @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_hstim"
				}
			},
			{
				"box": {
					"id": "obj-64",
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
									"code": "// codebox_pass.gen -- f_excitable: the seed and kick stage in front of the substeps, grid_w x grid_h, float32. Holds last\n// frame's state, reseeds it, adds the stimulus kick and the Noise kicks. Mirror: excitable_mirror.pass_stage().\n//\n// Inputs: the first inlet is the `r draw` bang (unused), the second the feedback state (R = u, G = v), the third the\n// stimulus stage's output (G = the kick).\n// Priority: reseed = 1, or a texel that is exactly (0, 0) -> the seed; else the state with the kick added (u capped at\n// UE) and then, where a Noise kick lands, u = UE.\n// life: 0 Auto (Seeded when no stimulus picture is patched, else Reactive), 1 Reactive, 2 Seeded, 3 Noise. src_stim = 1\n// when the stimulus inlet is patched (set by vs_inState).\n// Seed (Seeded): the wave's own path through (u, v), 13 points from a 0D run of the model, laid out over the whole\n// frame by a phase q = angular - radial / lam. pattern 0 spirals (angular = sign * angle / 2pi, radial = the\n// distance from the core), 1 rings, 2 plane waves. cores tiles the frame with that many cores across, the turn\n// direction alternating; curl_amt (the step's curl) sets lam = 48 * 3^(0.5 - curl_amt) texels, the spacing the medium\n// settles into at that curl. Reactive and Noise seed rest everywhere.\n// Noise (life 3 only): each 4 x 4 block draws once per frame, kicked when rand < noise_rate. frame_n is the frame\n// count, reset_num the reset count; both are in the hash, so a reset gives a new run.\n// Hash: the f_ca cube-mod-4091 chain (tests/modules/ca/ca_mirror.rand), stream 7.\nex_pu(i) {\n    r = -1.075;\n    if (i < 0.5) { r = 1.904; } else if (i < 1.5) { r = 1.767; } else if (i < 2.5) { r = 1.496; }\n    else if (i < 3.5) { r = 1.11; } else if (i < 4.5) { r = 0.154; } else if (i < 5.5) { r = -1.998; }\n    else if (i < 6.5) { r = -1.831; } else if (i < 7.5) { r = -1.684; } else if (i < 8.5) { r = -1.545; }\n    else if (i < 9.5) { r = -1.406; } else if (i < 10.5) { r = -1.286; } else if (i < 11.5) { r = -1.176; }\n    return r;\n}\n\nex_pv(i) {\n    r = -0.689;\n    if (i < 0.5) { r = -0.62; } else if (i < 1.5) { r = 0.012; } else if (i < 2.5) { r = 0.48; }\n    else if (i < 3.5) { r = 0.815; } else if (i < 4.5) { r = 0.951; } else if (i < 5.5) { r = 0.608; }\n    else if (i < 6.5) { r = 0.165; } else if (i < 7.5) { r = -0.141; } else if (i < 8.5) { r = -0.361; }\n    else if (i < 9.5) { r = -0.521; } else if (i < 10.5) { r = -0.616; } else if (i < 11.5) { r = -0.668; }\n    return r;\n}\n\nex_mod(a, m) {\n    r = a - floor(a / m) * m;\n    r = switch(r >= m, r - m, r);\n    return switch(r < 0, r + m, r);\n}\n\nex_cube(h) {\n    return ex_mod(ex_mod(h * h, 4091) * h, 4091);\n}\n\nex_chain(p, q, t, salt, num) {\n    h = ex_cube(ex_mod(p + salt, 4091));\n    h = ex_cube(ex_mod(h + q + 1709, 4091));\n    h = ex_cube(ex_mod(h + ex_mod(t, 4091) + num, 4091));\n    h = ex_cube(ex_mod(h + floor(t / 4091) + 2939, 4091));\n    return ex_cube(ex_mod(h + p * 7 + q * 13, 4091));\n}\n\nex_rand(x, y, t, num, stream) {\n    salt = ex_mod(stream * 1367 + 577, 4091);\n    num_mod = ex_mod(ex_mod(num, 4091) * 911, 4091);\n    h1 = ex_chain(x, y, t, salt, num_mod);\n    h2 = ex_chain(y, x, t, ex_mod(salt + 2053, 4091), num_mod);\n    return (h1 * 4091 + h2) / 16736281;\n}\n\n// the phase of the seed at texel (ix, iy): 0 = the wave's front, 0.7 / 0.7 = 1 its end, above 1 rest\nex_seed_t(ix, iy, gw, gh, pattern, cores, curl) {\n    x = ix + 0.5;\n    y = iy + 0.5;\n    ncx = max(floor(cores + 0.5), 1);\n    ncy = max(floor(ncx * gh / gw + 0.5), 1);\n    tx = min(floor(x / gw * ncx), ncx - 1);\n    ty = min(floor(y / gh * ncy), ncy - 1);\n    dx = x - (tx + 0.5) * gw / ncx;\n    dy = y - (ty + 0.5) * gh / ncy;\n    sgn = switch(ex_mod(tx + ty, 2) < 0.5, 1, -1);\n    r = sqrt(dx * dx + dy * dy);\n    th = atan2(dy, dx + 0.0000001);\n    angular = switch(pattern < 0.5, sgn * th / twopi, 0);\n    radial = switch(pattern > 1.5, dx, r);\n    q = angular - radial / (48 * pow(3, 0.5 - curl));\n    return (q - floor(q)) / 0.7;\n}\n\nParam reseed(0);\nParam life(0);\nParam src_stim(0);\nParam noise_rate(0.002);\nParam frame_n(0);\nParam reset_num(1);\nParam grid_w(640);\nParam grid_h(360);\nParam seed_pattern(0);\nParam seed_cores(1);\nParam curl_amt(0.5);\n\nix = floor(norm.x * grid_w);\niy = floor(norm.y * grid_h);\n\nspiral = ((life >= 1.5) && (life < 2.5)) || ((life < 0.5) && (src_stim < 0.5));\ntt = ex_seed_t(ix, iy, grid_w, grid_h, seed_pattern, seed_cores, curl_amt);\nt12 = clamp(tt, 0, 1) * 12;\ni0 = min(floor(t12), 11);\nfr = t12 - i0;\nin_pulse = spiral && (tt <= 1);\nsu = switch(in_pulse, mix(ex_pu(i0), ex_pu(i0 + 1), fr), -1.0324802);\nsv = switch(in_pulse, mix(ex_pv(i0), ex_pv(i0 + 1), fr), -0.6656003);\n\nfu = nearest(in2, norm).x;\nfv = nearest(in2, norm).y;\nfu = switch(abs(fu) < 1e30, fu, 0);\nfv = switch(abs(fv) < 1e30, fv, 0);\ndead = (fu == 0) && (fv == 0);\nheal = (reseed >= 0.5) || dead;\n\nkick = nearest(in3, norm).y;\nku = min(fu + kick, 1.8);\nnoisy = ex_rand(floor(ix / 4), floor(iy / 4), frame_n, reset_num, 7) < switch(life >= 2.5, noise_rate, 0);\nku = switch(noisy, 1.8, ku);\nout1 = vec(switch(heal, su, ku), switch(heal, sv, fv), 0, 1);\n",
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
						430.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_pass @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_pass"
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
									"code": "// codebox_step.gen -- f_excitable: one forward Euler substep of FitzHugh-Nagumo, float32, grid_w x grid_h. The module\n// chains 8. Mirror: tests/modules/excitable/excitable_mirror.step().\n// excite_amt 0..1 is the Excite dial: a = 0.7 - 0.25 x excite_amt, so more is easier to fire (0.45 is the edge of\n// oscillating, 0.7 lets spirals die out).\n// du/dt = u - u^3/3 - v + lap(u) ;  dv/dt = eps (u + a - 0.8 v)      (h = 1; kinetics from model memory, see the spec)\n//\n// Inputs: the first inlet carries the state (R = u, G = v); the previous stage's output arriving there also renders this one.\n// 5-point Laplacian on u only, periodic (nearest wraps), times diff_scale = 3^(1 - 2 curl_amt) (curl 0 loose .. 1 tight;\n// 1 at 0.5): spiral spacing goes as its square root. dt = clamp(step_rate, 0, 1) x 0.2 / max(diff_scale, 1) (0.8 of the\n// diffusion limit 0.25 at diff_scale 1; a step of 0.24 was unstable in the spike, so the dial stops at 1). u is clamped to [-2.5, 1.8], v to [-1.5, 1.5].\nParam step_rate(1);\nParam eps_rec(0.08);\nParam excite_amt(0.8);\nParam curl_amt(0.5);\nParam grid_w(640);\nParam grid_h(360);\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\na_exc = 0.7 - 0.25 * excite_amt;\ndiff_scale = pow(3, 1 - 2 * curl_amt);\nstep_dt = clamp(step_rate, 0, 1) * 0.2 / max(diff_scale, 1);\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nring_u = nearest(in1, norm + vec(px, 0)).x + nearest(in1, norm - vec(px, 0)).x + nearest(in1, norm + vec(0, py)).x + nearest(in1, norm - vec(0, py)).x;\ndu = u - u * u * u / 3 - v + diff_scale * (ring_u - u * 4);\ndv = eps_rec * (u + a_exc - 0.8 * v);\nout1 = vec(clamp(u + step_dt * du, -2.5, 1.8), clamp(v + step_dt * dv, -1.5, 1.5), 0, 1);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_s01 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_s01"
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
									"code": "// codebox_step.gen -- f_excitable: one forward Euler substep of FitzHugh-Nagumo, float32, grid_w x grid_h. The module\n// chains 8. Mirror: tests/modules/excitable/excitable_mirror.step().\n// excite_amt 0..1 is the Excite dial: a = 0.7 - 0.25 x excite_amt, so more is easier to fire (0.45 is the edge of\n// oscillating, 0.7 lets spirals die out).\n// du/dt = u - u^3/3 - v + lap(u) ;  dv/dt = eps (u + a - 0.8 v)      (h = 1; kinetics from model memory, see the spec)\n//\n// Inputs: the first inlet carries the state (R = u, G = v); the previous stage's output arriving there also renders this one.\n// 5-point Laplacian on u only, periodic (nearest wraps), times diff_scale = 3^(1 - 2 curl_amt) (curl 0 loose .. 1 tight;\n// 1 at 0.5): spiral spacing goes as its square root. dt = clamp(step_rate, 0, 1) x 0.2 / max(diff_scale, 1) (0.8 of the\n// diffusion limit 0.25 at diff_scale 1; a step of 0.24 was unstable in the spike, so the dial stops at 1). u is clamped to [-2.5, 1.8], v to [-1.5, 1.5].\nParam step_rate(1);\nParam eps_rec(0.08);\nParam excite_amt(0.8);\nParam curl_amt(0.5);\nParam grid_w(640);\nParam grid_h(360);\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\na_exc = 0.7 - 0.25 * excite_amt;\ndiff_scale = pow(3, 1 - 2 * curl_amt);\nstep_dt = clamp(step_rate, 0, 1) * 0.2 / max(diff_scale, 1);\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nring_u = nearest(in1, norm + vec(px, 0)).x + nearest(in1, norm - vec(px, 0)).x + nearest(in1, norm + vec(0, py)).x + nearest(in1, norm - vec(0, py)).x;\ndu = u - u * u * u / 3 - v + diff_scale * (ring_u - u * 4);\ndv = eps_rec * (u + a_exc - 0.8 * v);\nout1 = vec(clamp(u + step_dt * du, -2.5, 1.8), clamp(v + step_dt * dv, -1.5, 1.5), 0, 1);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_s02 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_s02"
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
									"code": "// codebox_step.gen -- f_excitable: one forward Euler substep of FitzHugh-Nagumo, float32, grid_w x grid_h. The module\n// chains 8. Mirror: tests/modules/excitable/excitable_mirror.step().\n// excite_amt 0..1 is the Excite dial: a = 0.7 - 0.25 x excite_amt, so more is easier to fire (0.45 is the edge of\n// oscillating, 0.7 lets spirals die out).\n// du/dt = u - u^3/3 - v + lap(u) ;  dv/dt = eps (u + a - 0.8 v)      (h = 1; kinetics from model memory, see the spec)\n//\n// Inputs: the first inlet carries the state (R = u, G = v); the previous stage's output arriving there also renders this one.\n// 5-point Laplacian on u only, periodic (nearest wraps), times diff_scale = 3^(1 - 2 curl_amt) (curl 0 loose .. 1 tight;\n// 1 at 0.5): spiral spacing goes as its square root. dt = clamp(step_rate, 0, 1) x 0.2 / max(diff_scale, 1) (0.8 of the\n// diffusion limit 0.25 at diff_scale 1; a step of 0.24 was unstable in the spike, so the dial stops at 1). u is clamped to [-2.5, 1.8], v to [-1.5, 1.5].\nParam step_rate(1);\nParam eps_rec(0.08);\nParam excite_amt(0.8);\nParam curl_amt(0.5);\nParam grid_w(640);\nParam grid_h(360);\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\na_exc = 0.7 - 0.25 * excite_amt;\ndiff_scale = pow(3, 1 - 2 * curl_amt);\nstep_dt = clamp(step_rate, 0, 1) * 0.2 / max(diff_scale, 1);\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nring_u = nearest(in1, norm + vec(px, 0)).x + nearest(in1, norm - vec(px, 0)).x + nearest(in1, norm + vec(0, py)).x + nearest(in1, norm - vec(0, py)).x;\ndu = u - u * u * u / 3 - v + diff_scale * (ring_u - u * 4);\ndv = eps_rec * (u + a_exc - 0.8 * v);\nout1 = vec(clamp(u + step_dt * du, -2.5, 1.8), clamp(v + step_dt * dv, -1.5, 1.5), 0, 1);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_s03 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_s03"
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
									"code": "// codebox_step.gen -- f_excitable: one forward Euler substep of FitzHugh-Nagumo, float32, grid_w x grid_h. The module\n// chains 8. Mirror: tests/modules/excitable/excitable_mirror.step().\n// excite_amt 0..1 is the Excite dial: a = 0.7 - 0.25 x excite_amt, so more is easier to fire (0.45 is the edge of\n// oscillating, 0.7 lets spirals die out).\n// du/dt = u - u^3/3 - v + lap(u) ;  dv/dt = eps (u + a - 0.8 v)      (h = 1; kinetics from model memory, see the spec)\n//\n// Inputs: the first inlet carries the state (R = u, G = v); the previous stage's output arriving there also renders this one.\n// 5-point Laplacian on u only, periodic (nearest wraps), times diff_scale = 3^(1 - 2 curl_amt) (curl 0 loose .. 1 tight;\n// 1 at 0.5): spiral spacing goes as its square root. dt = clamp(step_rate, 0, 1) x 0.2 / max(diff_scale, 1) (0.8 of the\n// diffusion limit 0.25 at diff_scale 1; a step of 0.24 was unstable in the spike, so the dial stops at 1). u is clamped to [-2.5, 1.8], v to [-1.5, 1.5].\nParam step_rate(1);\nParam eps_rec(0.08);\nParam excite_amt(0.8);\nParam curl_amt(0.5);\nParam grid_w(640);\nParam grid_h(360);\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\na_exc = 0.7 - 0.25 * excite_amt;\ndiff_scale = pow(3, 1 - 2 * curl_amt);\nstep_dt = clamp(step_rate, 0, 1) * 0.2 / max(diff_scale, 1);\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nring_u = nearest(in1, norm + vec(px, 0)).x + nearest(in1, norm - vec(px, 0)).x + nearest(in1, norm + vec(0, py)).x + nearest(in1, norm - vec(0, py)).x;\ndu = u - u * u * u / 3 - v + diff_scale * (ring_u - u * 4);\ndv = eps_rec * (u + a_exc - 0.8 * v);\nout1 = vec(clamp(u + step_dt * du, -2.5, 1.8), clamp(v + step_dt * dv, -1.5, 1.5), 0, 1);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_s04 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_s04"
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
									"code": "// codebox_step.gen -- f_excitable: one forward Euler substep of FitzHugh-Nagumo, float32, grid_w x grid_h. The module\n// chains 8. Mirror: tests/modules/excitable/excitable_mirror.step().\n// excite_amt 0..1 is the Excite dial: a = 0.7 - 0.25 x excite_amt, so more is easier to fire (0.45 is the edge of\n// oscillating, 0.7 lets spirals die out).\n// du/dt = u - u^3/3 - v + lap(u) ;  dv/dt = eps (u + a - 0.8 v)      (h = 1; kinetics from model memory, see the spec)\n//\n// Inputs: the first inlet carries the state (R = u, G = v); the previous stage's output arriving there also renders this one.\n// 5-point Laplacian on u only, periodic (nearest wraps), times diff_scale = 3^(1 - 2 curl_amt) (curl 0 loose .. 1 tight;\n// 1 at 0.5): spiral spacing goes as its square root. dt = clamp(step_rate, 0, 1) x 0.2 / max(diff_scale, 1) (0.8 of the\n// diffusion limit 0.25 at diff_scale 1; a step of 0.24 was unstable in the spike, so the dial stops at 1). u is clamped to [-2.5, 1.8], v to [-1.5, 1.5].\nParam step_rate(1);\nParam eps_rec(0.08);\nParam excite_amt(0.8);\nParam curl_amt(0.5);\nParam grid_w(640);\nParam grid_h(360);\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\na_exc = 0.7 - 0.25 * excite_amt;\ndiff_scale = pow(3, 1 - 2 * curl_amt);\nstep_dt = clamp(step_rate, 0, 1) * 0.2 / max(diff_scale, 1);\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nring_u = nearest(in1, norm + vec(px, 0)).x + nearest(in1, norm - vec(px, 0)).x + nearest(in1, norm + vec(0, py)).x + nearest(in1, norm - vec(0, py)).x;\ndu = u - u * u * u / 3 - v + diff_scale * (ring_u - u * 4);\ndv = eps_rec * (u + a_exc - 0.8 * v);\nout1 = vec(clamp(u + step_dt * du, -2.5, 1.8), clamp(v + step_dt * dv, -1.5, 1.5), 0, 1);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_s05 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_s05"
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
									"code": "// codebox_step.gen -- f_excitable: one forward Euler substep of FitzHugh-Nagumo, float32, grid_w x grid_h. The module\n// chains 8. Mirror: tests/modules/excitable/excitable_mirror.step().\n// excite_amt 0..1 is the Excite dial: a = 0.7 - 0.25 x excite_amt, so more is easier to fire (0.45 is the edge of\n// oscillating, 0.7 lets spirals die out).\n// du/dt = u - u^3/3 - v + lap(u) ;  dv/dt = eps (u + a - 0.8 v)      (h = 1; kinetics from model memory, see the spec)\n//\n// Inputs: the first inlet carries the state (R = u, G = v); the previous stage's output arriving there also renders this one.\n// 5-point Laplacian on u only, periodic (nearest wraps), times diff_scale = 3^(1 - 2 curl_amt) (curl 0 loose .. 1 tight;\n// 1 at 0.5): spiral spacing goes as its square root. dt = clamp(step_rate, 0, 1) x 0.2 / max(diff_scale, 1) (0.8 of the\n// diffusion limit 0.25 at diff_scale 1; a step of 0.24 was unstable in the spike, so the dial stops at 1). u is clamped to [-2.5, 1.8], v to [-1.5, 1.5].\nParam step_rate(1);\nParam eps_rec(0.08);\nParam excite_amt(0.8);\nParam curl_amt(0.5);\nParam grid_w(640);\nParam grid_h(360);\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\na_exc = 0.7 - 0.25 * excite_amt;\ndiff_scale = pow(3, 1 - 2 * curl_amt);\nstep_dt = clamp(step_rate, 0, 1) * 0.2 / max(diff_scale, 1);\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nring_u = nearest(in1, norm + vec(px, 0)).x + nearest(in1, norm - vec(px, 0)).x + nearest(in1, norm + vec(0, py)).x + nearest(in1, norm - vec(0, py)).x;\ndu = u - u * u * u / 3 - v + diff_scale * (ring_u - u * 4);\ndv = eps_rec * (u + a_exc - 0.8 * v);\nout1 = vec(clamp(u + step_dt * du, -2.5, 1.8), clamp(v + step_dt * dv, -1.5, 1.5), 0, 1);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_s06 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_s06"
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
									"code": "// codebox_step.gen -- f_excitable: one forward Euler substep of FitzHugh-Nagumo, float32, grid_w x grid_h. The module\n// chains 8. Mirror: tests/modules/excitable/excitable_mirror.step().\n// excite_amt 0..1 is the Excite dial: a = 0.7 - 0.25 x excite_amt, so more is easier to fire (0.45 is the edge of\n// oscillating, 0.7 lets spirals die out).\n// du/dt = u - u^3/3 - v + lap(u) ;  dv/dt = eps (u + a - 0.8 v)      (h = 1; kinetics from model memory, see the spec)\n//\n// Inputs: the first inlet carries the state (R = u, G = v); the previous stage's output arriving there also renders this one.\n// 5-point Laplacian on u only, periodic (nearest wraps), times diff_scale = 3^(1 - 2 curl_amt) (curl 0 loose .. 1 tight;\n// 1 at 0.5): spiral spacing goes as its square root. dt = clamp(step_rate, 0, 1) x 0.2 / max(diff_scale, 1) (0.8 of the\n// diffusion limit 0.25 at diff_scale 1; a step of 0.24 was unstable in the spike, so the dial stops at 1). u is clamped to [-2.5, 1.8], v to [-1.5, 1.5].\nParam step_rate(1);\nParam eps_rec(0.08);\nParam excite_amt(0.8);\nParam curl_amt(0.5);\nParam grid_w(640);\nParam grid_h(360);\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\na_exc = 0.7 - 0.25 * excite_amt;\ndiff_scale = pow(3, 1 - 2 * curl_amt);\nstep_dt = clamp(step_rate, 0, 1) * 0.2 / max(diff_scale, 1);\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nring_u = nearest(in1, norm + vec(px, 0)).x + nearest(in1, norm - vec(px, 0)).x + nearest(in1, norm + vec(0, py)).x + nearest(in1, norm - vec(0, py)).x;\ndu = u - u * u * u / 3 - v + diff_scale * (ring_u - u * 4);\ndv = eps_rec * (u + a_exc - 0.8 * v);\nout1 = vec(clamp(u + step_dt * du, -2.5, 1.8), clamp(v + step_dt * dv, -1.5, 1.5), 0, 1);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_s07 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_s07"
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
									"code": "// codebox_step.gen -- f_excitable: one forward Euler substep of FitzHugh-Nagumo, float32, grid_w x grid_h. The module\n// chains 8. Mirror: tests/modules/excitable/excitable_mirror.step().\n// excite_amt 0..1 is the Excite dial: a = 0.7 - 0.25 x excite_amt, so more is easier to fire (0.45 is the edge of\n// oscillating, 0.7 lets spirals die out).\n// du/dt = u - u^3/3 - v + lap(u) ;  dv/dt = eps (u + a - 0.8 v)      (h = 1; kinetics from model memory, see the spec)\n//\n// Inputs: the first inlet carries the state (R = u, G = v); the previous stage's output arriving there also renders this one.\n// 5-point Laplacian on u only, periodic (nearest wraps), times diff_scale = 3^(1 - 2 curl_amt) (curl 0 loose .. 1 tight;\n// 1 at 0.5): spiral spacing goes as its square root. dt = clamp(step_rate, 0, 1) x 0.2 / max(diff_scale, 1) (0.8 of the\n// diffusion limit 0.25 at diff_scale 1; a step of 0.24 was unstable in the spike, so the dial stops at 1). u is clamped to [-2.5, 1.8], v to [-1.5, 1.5].\nParam step_rate(1);\nParam eps_rec(0.08);\nParam excite_amt(0.8);\nParam curl_amt(0.5);\nParam grid_w(640);\nParam grid_h(360);\n\npx = 1.0 / grid_w;\npy = 1.0 / grid_h;\na_exc = 0.7 - 0.25 * excite_amt;\ndiff_scale = pow(3, 1 - 2 * curl_amt);\nstep_dt = clamp(step_rate, 0, 1) * 0.2 / max(diff_scale, 1);\nu = nearest(in1, norm).x;\nv = nearest(in1, norm).y;\nring_u = nearest(in1, norm + vec(px, 0)).x + nearest(in1, norm - vec(px, 0)).x + nearest(in1, norm + vec(0, py)).x + nearest(in1, norm - vec(0, py)).x;\ndu = u - u * u * u / 3 - v + diff_scale * (ring_u - u * 4);\ndv = eps_rec * (u + a_exc - 0.8 * v);\nout1 = vec(clamp(u + step_dt * du, -2.5, 1.8), clamp(v + step_dt * dv, -1.5, 1.5), 0, 1);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_s08 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_ex_s08"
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
									"code": "// codebox_enc.gen -- f_excitable: the look outlet. Upsamples the state (R = u, G = v) from the grid_w x grid_h grid to the\n// render size (periodic, four nearest taps per variable blended by hand). look_mode 0: gray = clamp((u + 1.2) / 3, 0, 1).\n// look_mode 1 (phase): the point (u, v) is taken relative to the rest state and scaled; its angle is the hue and its\n// distance from rest the brightness, so rest is black, the wavefront, the excited plateau and the refractory tail each\n// have their own color, and a spiral core is a pinwheel of every hue. hue_off (degrees, 0 to 360) turns the whole palette.\n// Mirror: excitable_mirror.look_encode().\n//\n// Inputs: the first inlet is `r draw` bang (not referenced; it triggers every frame), the second the state.\n// bypass_gate = 1 outputs black, alpha 1; the solver keeps running upstream.\nParam bypass_gate(0);\nParam grid_w(640);\nParam grid_h(360);\nParam look_mode(1);\nParam hue_off(0);\n\nfx = norm.x * grid_w - 0.5;\nfy = norm.y * grid_h - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxa = (wrap(x0, 0, grid_w) + 0.5) / grid_w;\nxb = (wrap(x0 + 1, 0, grid_w) + 0.5) / grid_w;\nya = (wrap(y0, 0, grid_h) + 0.5) / grid_h;\nyb = (wrap(y0 + 1, 0, grid_h) + 0.5) / grid_h;\ntopu = mix(nearest(in2, vec(xa, ya)).x, nearest(in2, vec(xb, ya)).x, tx);\nbotu = mix(nearest(in2, vec(xa, yb)).x, nearest(in2, vec(xb, yb)).x, tx);\ntopv = mix(nearest(in2, vec(xa, ya)).y, nearest(in2, vec(xb, ya)).y, tx);\nbotv = mix(nearest(in2, vec(xa, yb)).y, nearest(in2, vec(xb, yb)).y, tx);\nuu = mix(topu, botu, ty);\nvv = mix(topv, botv, ty);\nlum = clamp((uu + 1.2) / 3, 0, 1);\npx = (uu + 1.0324802) / 2.8;\npy = (vv + 0.6656003) / 1.7;\namp = clamp(sqrt(px * px + py * py) * 1.4, 0, 1);\nhh = atan2(py, px + 0.0000001) / twopi + hue_off / 360;\ncr = amp * (0.5 + 0.5 * cos(twopi * hh));\ncg = amp * (0.5 + 0.5 * cos(twopi * (hh + 0.3333333)));\ncb = amp * (0.5 + 0.5 * cos(twopi * (hh + 0.6666667)));\nkeep = 1 - bypass_gate;\nout1 = vec(mix(lum, cr, look_mode) * keep, mix(lum, cg, look_mode) * keep, mix(lum, cb, look_mode) * keep, 1);\n",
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
					"text": "jit.gl.pix vsynth @name #0_ex_enc @adapt 0 @type float32",
					"varname": "#0_ex_enc"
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
									"code": "// codebox_encv.gen -- f_excitable: the recovery outlet. Upsamples v from the grid_w x grid_h state to the render size\n// (periodic, four nearest taps blended by hand), gray = clamp((v + 1) / 2, 0, 1): rest is about 0.17.\n// Mirror: excitable_mirror.recovery_encode().\n//\n// Inputs: the first inlet is `r draw` bang (not referenced; it triggers every frame), the second the state (G = v).\n// bypass_gate = 1 outputs black, alpha 1; the solver keeps running upstream.\nParam bypass_gate(0);\nParam grid_w(640);\nParam grid_h(360);\n\nfx = norm.x * grid_w - 0.5;\nfy = norm.y * grid_h - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxa = (wrap(x0, 0, grid_w) + 0.5) / grid_w;\nxb = (wrap(x0 + 1, 0, grid_w) + 0.5) / grid_w;\nya = (wrap(y0, 0, grid_h) + 0.5) / grid_h;\nyb = (wrap(y0 + 1, 0, grid_h) + 0.5) / grid_h;\ntop = mix(nearest(in2, vec(xa, ya)).y, nearest(in2, vec(xb, ya)).y, tx);\nbot = mix(nearest(in2, vec(xa, yb)).y, nearest(in2, vec(xb, yb)).y, tx);\nlum = clamp((mix(top, bot, ty) + 1) / 2, 0, 1) * (1 - bypass_gate);\nout1 = vec(lum, lum, lum, 1);\n",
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
						880.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ex_encv @adapt 0 @type float32",
					"varname": "#0_ex_encv"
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
						1351.5,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "ex_autopattr"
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
						1131.5,
						260.0,
						190.0,
						292.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						292.0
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
						1351.5,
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
					"text": "Excitable"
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
						1351.5,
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
						1351.5,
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
						1131.5,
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
						1131.5,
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
						1131.5,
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
						1131.5,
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
						1131.5,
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
						1131.5,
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
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "stimulus picture (optional; its change or brightness kicks the medium)",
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
					"text": "prepend param src_stim"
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
					"hint": "How easily a kick starts a wave. High sits near the edge of oscillating; low lets spirals die out",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_s01::excitability",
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
								0.8
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "excitability",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "excitability",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "excitability"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "excite_amt",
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
						3.0,
						24.0,
						46.0,
						18.0
					],
					"text": "Excite",
					"textjustification": 1,
					"varname": "lbl_excitability"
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
					"hint": "How fast it recovers after a wave. Low gives long tails and slow spirals",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_s01::recovery",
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
								0.08
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "recovery",
							"parameter_mmax": 0.1,
							"parameter_mmin": 0.01,
							"parameter_modmode": 3,
							"parameter_shortname": "recovery",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "recovery"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "eps_rec",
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
						49.0,
						24.0,
						46.0,
						18.0
					],
					"text": "Recover",
					"textjustification": 1,
					"varname": "lbl_recovery"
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
					"hint": "How tight the spirals curl: 0 wide and loose, 1 close together. Scales the diffusion, so it holds, not only at the start",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_pass::curl",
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
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "curl",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "curl",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "curl"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "curl_amt",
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
						95.0,
						24.0,
						46.0,
						18.0
					],
					"text": "Curl",
					"textjustification": 1,
					"varname": "lbl_curl"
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
					"hint": "Speed: 0 holds the picture; 1 is the fastest stable step",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_s01::rate",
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
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rate",
							"parameter_mmax": 1.0,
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
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "step_rate",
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
						3.0,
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
					"id": "obj-32",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How hard the stimulus kicks. Low gain ignores small changes",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_stim::gain",
					"parameter_enable": 1,
					"patching_rect": [
						326.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						52.0,
						118.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								3.0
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
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "gain",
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
						49.0,
						100.0,
						46.0,
						18.0
					],
					"text": "Gain",
					"textjustification": 1,
					"varname": "lbl_gain"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Changes smaller than this are ignored (camera noise)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_stim::floor",
					"parameter_enable": 1,
					"patching_rect": [
						398.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						98.0,
						118.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.02
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "floor",
							"parameter_mmax": 0.5,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "floor",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "floor"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "floor_amt",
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
						95.0,
						100.0,
						46.0,
						18.0
					],
					"text": "Floor",
					"textjustification": 1,
					"varname": "lbl_floor"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Random kicks per block per frame, in Noise life only",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_pass::noise",
					"parameter_enable": 1,
					"patching_rect": [
						470.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						144.0,
						118.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.002
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "noise",
							"parameter_mmax": 0.05,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "noise",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "noise"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "noise_rate",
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
						141.0,
						100.0,
						46.0,
						18.0
					],
					"text": "Noise",
					"textjustification": 1,
					"varname": "lbl_noise"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Difference: what changes from frame to frame kicks it. Level: the picture's brightness kicks it",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ex_stim::mode",
					"parameter_enable": 1,
					"patching_rect": [
						534.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						3.0,
						196.0,
						80.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Difference",
								"Level"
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
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "stim_mode",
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
						3.0,
						178.0,
						60.0,
						18.0
					],
					"text": "Stimulus",
					"textjustification": 1,
					"varname": "lbl_mode"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Auto: a spiral pair when no stimulus is patched, else Reactive. Reactive rests when nothing moves. Seeded: a spiral pair. Noise: slow random kicks",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ex_pass::life",
					"parameter_enable": 1,
					"patching_rect": [
						606.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						95.0,
						196.0,
						80.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Auto",
								"Reactive",
								"Seeded",
								"Noise"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "life",
							"parameter_mmax": 3.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "life",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "life"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "life",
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
						95.0,
						178.0,
						46.0,
						18.0
					],
					"text": "Life",
					"textjustification": 1,
					"varname": "lbl_life"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Gray: the wave height. Phase: color by where each point is in the wave cycle, rest black, front, plateau and tail each a hue",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ex_enc::look",
					"parameter_enable": 1,
					"patching_rect": [
						678.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						3.0,
						232.0,
						80.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Gray",
								"Phase"
							],
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "look",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "look",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "look"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "look_mode",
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
						3.0,
						214.0,
						60.0,
						18.0
					],
					"text": "Look",
					"textjustification": 1,
					"varname": "lbl_look"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Turns the palette around the color wheel, in degrees (Phase look)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_enc::hue",
					"parameter_enable": 1,
					"patching_rect": [
						758.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						98.0,
						232.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "hue",
							"parameter_mmax": 360.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "hue",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "hue"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "hue_off",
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
						95.0,
						214.0,
						46.0,
						18.0
					],
					"text": "Hue",
					"textjustification": 1,
					"varname": "lbl_hue"
				}
			},
			{
				"box": {
					"id": "obj-53",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "The shape a reset starts from in Seeded life: spiral cores, rings from a point, or straight waves",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ex_pass::pattern",
					"parameter_enable": 1,
					"patching_rect": [
						822.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						3.0,
						268.0,
						80.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Spirals",
								"Rings",
								"Waves"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "pattern",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "pattern",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "pattern"
				}
			},
			{
				"box": {
					"id": "obj-54",
					"maxclass": "attrui",
					"attr": "seed_pattern",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						818.0,
						310.0,
						68.0,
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
						827.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						3.0,
						250.0,
						60.0,
						18.0
					],
					"text": "Pattern",
					"textjustification": 1,
					"varname": "lbl_pattern"
				}
			},
			{
				"box": {
					"id": "obj-56",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How many cores across the frame (neighbors turn opposite ways). Takes effect at the next reset",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ex_pass::cores",
					"parameter_enable": 1,
					"patching_rect": [
						902.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						98.0,
						268.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "cores",
							"parameter_mmax": 6.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "cores",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "cores"
				}
			},
			{
				"box": {
					"id": "obj-57",
					"maxclass": "attrui",
					"attr": "seed_cores",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						890.0,
						310.0,
						68.0,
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
						899.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						95.0,
						250.0,
						46.0,
						18.0
					],
					"text": "Cores",
					"textjustification": 1,
					"varname": "lbl_cores"
				}
			},
			{
				"box": {
					"id": "obj-59",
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
						1351.5,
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
					"id": "obj-60",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1351.5,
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
						1042.0,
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
						1042.0,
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
						1072.0,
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
						1042.0,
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
						1072.0,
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
						1342.0,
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
						1342.0,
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
						1372.0,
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
						1372.0,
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
						1402.0,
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
						1432.0,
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
					"id": "obj-raw-10",
					"maxclass": "newobj",
					"patching_rect": [
						260.0,
						1142.0,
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
						1172.0,
						110.0,
						22.0
					],
					"text": "t b b b b b",
					"numinlets": 1,
					"numoutlets": 5,
					"outlettype": [
						"bang",
						"bang",
						"bang",
						"bang",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"patching_rect": [
						400.0,
						1202.0,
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
					"id": "obj-raw-13",
					"maxclass": "newobj",
					"patching_rect": [
						440.0,
						1232.0,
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
					"id": "obj-raw-14",
					"maxclass": "newobj",
					"patching_rect": [
						400.0,
						1262.0,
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
					"id": "obj-raw-15",
					"maxclass": "message",
					"patching_rect": [
						400.0,
						1292.0,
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
					"id": "obj-raw-16",
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						1232.0,
						140.0,
						22.0
					],
					"text": "prepend param frame_n",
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
					"maxclass": "button",
					"patching_rect": [
						90.0,
						1042.0,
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
						156.0,
						24.0,
						24.0,
						24.0
					],
					"varname": "reset_button",
					"hint": "Restart from a new seed"
				}
			},
			{
				"box": {
					"id": "obj-raw-2",
					"maxclass": "comment",
					"patching_rect": [
						90.0,
						1068.0,
						50.0,
						18.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"presentation": 1,
					"presentation_rect": [
						151.0,
						49.0,
						34.0,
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
						1102.0,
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
						1052.0,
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
						1077.0,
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
						1142.0,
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
						1142.0,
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
						1142.0,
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
						1172.0,
						150.0,
						22.0
					],
					"text": "prepend param reset_num",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"excitability",
						"trigger_level",
						0.0,
						1.0,
						11.5,
						0.0,
						"recovery",
						"fade_tail",
						0.01,
						0.1,
						57.5,
						0.0,
						"curl",
						"tight_spiral",
						0.0,
						1.0,
						103.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						400.0,
						1422.0,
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
						"rate",
						"speed_arrow",
						0.0,
						1.0,
						11.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						400.0,
						1442.0,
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
						"obj-73",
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
						"obj-62",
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
						"obj-64",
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
						"obj-5",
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
						"obj-73",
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
						"obj-64",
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
						2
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
						"obj-62",
						2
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
						"obj-61",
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
						"obj-5",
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
						"obj-73",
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
						"obj-65",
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
						"obj-66",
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
						"obj-67",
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
						"obj-68",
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
						"obj-69",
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
						"obj-70",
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
						"obj-71",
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
						"obj-72",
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
						"obj-62",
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
						"obj-62",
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
						"obj-64",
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
						"obj-62",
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
						"obj-64",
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
						"obj-64",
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
						"obj-64",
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
						4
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
						"obj-raw-11",
						3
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
						"obj-raw-11",
						2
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
						"obj-raw-11",
						1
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
						"obj-raw-11",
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
						"obj-raw-13",
						0
					],
					"destination": [
						"obj-raw-12",
						1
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
						"obj-64",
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
						"obj-64",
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
						"obj-raw-12",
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
						"obj-64",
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
						"obj-64",
						0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"excitability",
				"excitability",
				0
			],
			"obj-23": [
				"recovery",
				"recovery",
				0
			],
			"obj-26": [
				"curl",
				"curl",
				0
			],
			"obj-29": [
				"rate",
				"rate",
				0
			],
			"obj-32": [
				"gain",
				"gain",
				0
			],
			"obj-35": [
				"floor",
				"floor",
				0
			],
			"obj-38": [
				"noise",
				"noise",
				0
			],
			"obj-41": [
				"mode",
				"mode",
				0
			],
			"obj-44": [
				"life",
				"life",
				0
			],
			"obj-47": [
				"look",
				"look",
				0
			],
			"obj-50": [
				"hue",
				"hue",
				0
			],
			"obj-53": [
				"pattern",
				"pattern",
				0
			],
			"obj-56": [
				"cores",
				"cores",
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