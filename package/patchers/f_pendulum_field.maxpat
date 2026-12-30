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
					"comment": "pattern",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1410.0,
						2792.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "state (R, G wrapped angles over 2 pi + 1/2; B, A speeds as 1/2 + 1/2 tanh(w/4)): a modulation texture, not a vecfield",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1480.0,
						2792.0,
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
						997.0,
						22.0
					],
					"text": "route view speed spread coupling sync damp gain push reset"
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
						1410.0,
						450.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_hold @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_hold"
				}
			},
			{
				"box": {
					"id": "obj-51",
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
									"code": "// codebox_pass.gen -- f_pendulum_field: the seed stage in front of the steps. Holds last frame's state, or writes the\n// seed field, and applies the torque push once per frame. float32, grid_w x grid_h. Mirror: pf_mirror.pass_stage() / seed() /\n// torque_stage(). No hash anywhere: the seed is a closed-form gradient, so two resets with the same spread give\n// identical openings.\n// Inputs: in1 = the `r draw` bang (unused), in2 = the feedback state (R, G, B, A = theta1, theta2, omega1, omega2),\n// in3 = the torque texture (read only when src_torque = 1, i.e. a picture is connected),\n// in4 = the angles picture (read only when src_img = 1, the connected flag from vs_inState; the seed then takes\n// theta1 = pi spread (2R - 1), theta2 = pi spread (2G - 1) from it, at every reseed and heal; a picture connected later\n// changes nothing until the next reset). NOTE: an unbound pix inlet reads as OPAQUE BLACK, not zero, so the flag is the only\n// way to tell connected from not (found 2026-12-16: an alpha test seeded every texel at -pi, nothing ever flipped).\n// Seed (texel centers u, v in 0..1): theta1 = pi spread (2u - 1), theta2 = pi spread (2v - 1), omega = 0.\n// The state is replaced by the seed when reseed = 1, when it is exactly all zero (a context rebuild or a resize) or when\n// any component is not finite.\n// Torque (src_torque = 1 and push > 0): Q1 = push (2R - 1), Q2 = push (2G - 1), mid-gray = none; the speeds get\n// n_steps DT M^-1 Q, once per frame (the same canonical kick as the coupling), so the push scales with the step count.\nParam reseed(0);\nParam spread(1);\nParam grid_w(640);\nParam grid_h(360);\nParam n_steps(0);\nParam push(0);\nParam src_torque(0);\nParam src_img(0);\n\nix = floor(norm.x * grid_w);\niy = floor(norm.y * grid_h);\nu = (ix + 0.5) / grid_w;\nv = (iy + 0.5) / grid_h;\npic = sample(in4, norm);\nsd = switch(src_img >= 0.5, vec(PI * spread * (2 * pic.x - 1), PI * spread * (2 * pic.y - 1), 0, 0),\n            vec(PI * spread * (2 * u - 1), PI * spread * (2 * v - 1), 0, 0));\nprev = nearest(in2, norm);\nfin = (abs(prev.x) < 1e30) * (abs(prev.y) < 1e30) * (abs(prev.z) < 1e30) * (abs(prev.w) < 1e30);\ndead = (prev.x == 0) * (prev.y == 0) * (prev.z == 0) * (prev.w == 0);\nheal = (reseed >= 0.5) + dead + (1 - fin);\n\n// torque\nw1 = prev.z;\nw2 = prev.w;\nif ((src_torque >= 0.5) && (push > 0) && (n_steps > 0)) {\n    tx = sample(in3, norm);\n    q1 = push * (2 * tx.x - 1);\n    q2 = push * (2 * tx.y - 1);\n    tc = cos(prev.x - prev.y);\n    tdet = 2 - tc * tc;\n    tf = n_steps * 0.02;\n    w1 = w1 + tf * (q1 - tc * q2) / tdet;\n    w2 = w2 + tf * (2 * q2 - tc * q1) / tdet;\n}\n\nout1 = switch(heal > 0.5, sd, vec(prev.x, prev.y, w1, w2));\n",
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
						1410.0,
						510.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_pass @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_pass"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 0;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						620.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s01 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s01"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 1;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						730.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s02 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s02"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 2;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						840.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s03 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s03"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 3;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						950.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s04 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s04"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 4;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1060.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s05 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s05"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 5;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1170.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s06 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s06"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 6;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1280.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s07 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s07"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 7;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1390.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s08 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s08"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 8;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1500.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s09 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s09"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 9;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1610.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s10 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s10"
				}
			},
			{
				"box": {
					"id": "obj-62",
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 10;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1720.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s11 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s11"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 11;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1830.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s12 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s12"
				}
			},
			{
				"box": {
					"id": "obj-64",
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 12;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						1940.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s13 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s13"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 13;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						2050.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s14 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s14"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 14;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						2160.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s15 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s15"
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
									"code": "// codebox_step.gen -- f_pendulum_field: one stage (one step) of a double-pendulum lattice, float32, grid_w x grid_h.\n// The module chains 16; stage `idx` runs only while idx < n_steps, else it passes the state through.\n// Mirror: tests/modules/pendulum_field/pf_mirror.step(). Equations: .specify/f_pendulum_field/plan.md \"Equations of motion\".\n//\n// Inputs: in1 = the state, R = theta1, G = theta2, B = omega1, A = omega2 (g = l = m = 1; angles unwrapped inside a frame).\n// Step: (1) if coupling > 0, a kick  omega += DT M^-1 Q  with Q from the four periodic neighbors,\n//         Q_i = coupling * sum sin(theta_nb - theta_i) + sync * sum (omega_nb - omega_i);\n//       (2) one RK4 step of the isolated pendulum, the four evaluations as ONE loop body (statement budget).\n// DT is a constant: chosen by the energy-drift measurement (tasks T007). omega is clamped to +-60 (a guard; the\n// stability sweep in the mirror runs without it). No `dim` read: grid_w and grid_h come from the patcher.\n// 2 a1 + cd a2 = -w2^2 sd - 2 sin t1 + Q1 ;  cd a1 + a2 = w1^2 sd - sin t2 + Q2 ; det = 2 - cd^2.\naccel1(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (r1 - cd * r2) / (2 - cd * cd);\n}\naccel2(t1, t2, w1, w2, q1, q2) {\n    s1 = sin(t1); c1 = cos(t1); s2 = sin(t2); c2 = cos(t2);\n    sd = s1 * c2 - c1 * s2;\n    cd = c1 * c2 + s1 * s2;\n    r1 = -w2 * w2 * sd - 2 * s1 + q1;\n    r2 = w1 * w1 * sd - s2 + q2;\n    return (2 * r2 - cd * r1) / (2 - cd * cd);\n}\n\nParam n_steps(0);\nParam coupling(0);\nParam sync(0);\nParam damp(0);\nParam grid_w(640);\nParam grid_h(360);\nidx = 15;\n\nDT = 0.02;\ncur = nearest(in1, norm);\nt1 = cur.x;\nt2 = cur.y;\nw1 = cur.z;\nw2 = cur.w;\n\n// kick\nif (coupling + sync > 0) {\n    ix = floor(norm.x * grid_w);\n    iy = floor(norm.y * grid_h);\n    xl = (wrap(ix - 1, 0, grid_w) + 0.5) / grid_w;\n    xr = (wrap(ix + 1, 0, grid_w) + 0.5) / grid_w;\n    yu = (wrap(iy - 1, 0, grid_h) + 0.5) / grid_h;\n    yd = (wrap(iy + 1, 0, grid_h) + 0.5) / grid_h;\n    nl = nearest(in1, vec(xl, norm.y));\n    nr = nearest(in1, vec(xr, norm.y));\n    nu = nearest(in1, vec(norm.x, yu));\n    nd = nearest(in1, vec(norm.x, yd));\n    g = sync;\n    kq1 = coupling * (sin(nl.x - t1) + sin(nr.x - t1) + sin(nu.x - t1) + sin(nd.x - t1))\n        + g * (nl.z + nr.z + nu.z + nd.z - 4 * w1);\n    kq2 = coupling * (sin(nl.y - t2) + sin(nr.y - t2) + sin(nu.y - t2) + sin(nd.y - t2))\n        + g * (nl.w + nr.w + nu.w + nd.w - 4 * w2);\n    kc = cos(t1 - t2);\n    kdet = 2 - kc * kc;\n    w1 = w1 + DT * (kq1 - kc * kq2) / kdet;\n    w2 = w2 + DT * (2 * kq2 - kc * kq1) / kdet;\n}\n\n// damp: friction on the speeds, once per step before RK4 (mirror pf_mirror.damp_stage)\nif (damp > 0) {\n    df = 1 - damp * DT;\n    w1 = w1 * df;\n    w2 = w2 * df;\n}\n\n// RK4: k holds the previous stage's derivative (d t1, d t2, d w1, d w2); stage state = y + c DT k\nkt1 = 0; kt2 = 0; kw1 = 0; kw2 = 0;\nat1 = 0; at2 = 0; aw1 = 0; aw2 = 0;\nfor (i = 0; i < 4; i += 1) {\n    c = switch(i == 0, 0, switch(i == 3, 1, 0.5));\n    wt = switch(i == 0, 1, switch(i == 3, 1, 2));\n    st1 = t1 + c * DT * kt1;\n    st2 = t2 + c * DT * kt2;\n    sw1 = w1 + c * DT * kw1;\n    sw2 = w2 + c * DT * kw2;\n    kt1 = sw1;\n    kt2 = sw2;\n    kw1 = accel1(st1, st2, sw1, sw2, 0, 0);\n    kw2 = accel2(st1, st2, sw1, sw2, 0, 0);\n    at1 = at1 + wt * kt1;\n    at2 = at2 + wt * kt2;\n    aw1 = aw1 + wt * kw1;\n    aw2 = aw2 + wt * kw2;\n}\nnt1 = t1 + DT / 6 * at1;\nnt2 = t2 + DT / 6 * at2;\nnw1 = clamp(w1 + DT / 6 * aw1, -60, 60);\nnw2 = clamp(w2 + DT / 6 * aw2, -60, 60);\nrun = idx < n_steps;\nout1 = switch(run, vec(nt1, nt2, nw1, nw2), cur);\n",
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
						1410.0,
						2270.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_s16 @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_s16"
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
									"code": "// codebox_wrap.gen -- f_pendulum_field: once per frame, maps theta1 and theta2 to (-pi, pi]; omega unchanged.\n// Mirror: pf_mirror.wrap_stage(). Input: in1 = the state after the last step.\nTWO_PI = 6.28318530717959;\ns = nearest(in1, norm);\nout1 = vec(s.x - TWO_PI * floor((s.x + PI) / TWO_PI), s.y - TWO_PI * floor((s.y + PI) / TWO_PI), s.z, s.w);\n",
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
						1410.0,
						2380.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_wr @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_wr"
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
						1410.0,
						2550.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_holdA @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_holdA"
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
									"code": "// codebox_flip.gen -- f_pendulum_field: first-flip time. R = the time (in model time units) at which |theta2| first\n// exceeded pi, measured at a frame end; 0 = not yet. reseed clears it. Mirror: pf_mirror.flip_stage().\n// Inputs: in1 = the UNWRAPPED state from the last step stage, in2 = this stage's previous output (cold).\nParam reseed(0);\nParam t_now(0);\ns = nearest(in1, norm);\nprev = nearest(in2, norm);\nold = switch(abs(prev.x) < 1e30, prev.x, 0);\nflipped = (abs(s.y) > 3.14159265358979) * (old == 0);\nt = switch(flipped > 0.5, t_now, old);\nout1 = vec(switch(reseed >= 0.5, 0, t), 0, 0, 1);\n",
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
						1410.0,
						2440.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_fa @adapt 0 @dim 640 360 @type float32",
					"varname": "#0_pf_fa"
				}
			},
			{
				"box": {
					"id": "obj-5",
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
									"code": "// codebox_enc.gen -- f_pendulum_field: the look outlet. Four periodic taps of the grid state, the view color computed\n// per tap (one loop body) and blended bilinearly. Mirror: pf_mirror.view_color() and the four-tap blend.\n// Inputs: in1 = `r draw` bang (unused), in2 = the wrapped state, in3 = the flip aux (R = first-flip time).\n// look (the `view` menu) 0 Angle: hue from theta1 (cosine palette), brightness 0.6 + 0.4 cos theta2; 1 Speed: gray from |w1| + |w2|;\n// 2 Flip time: black until flipped, then a ramp that is brighter for earlier flips (60 time units = dark end).\n// bypass_gate = 1 outputs black, alpha 1; the solver keeps running upstream.\nParam look(0);\nParam gain(1);\nParam bypass_gate(0);\nParam grid_w(640);\nParam grid_h(360);\n\nTWO_PI = 6.28318530717959;\nfx = norm.x * grid_w - 0.5;\nfy = norm.y * grid_h - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nacc_r = 0; acc_g = 0; acc_b = 0;\nfor (i = 0; i < 4; i += 1) {\n    dx = mod(i, 2);\n    dy = floor(i / 2);\n    px = (wrap(x0 + dx, 0, grid_w) + 0.5) / grid_w;\n    py = (wrap(y0 + dy, 0, grid_h) + 0.5) / grid_h;\n    wgt = switch(dx > 0.5, tx, 1 - tx) * switch(dy > 0.5, ty, 1 - ty);\n    s = nearest(in2, vec(px, py));\n    f = nearest(in3, vec(px, py)).x;\n    // Angle\n    bri = 0.6 + 0.4 * cos(s.y);\n    ar = (0.5 + 0.5 * cos(s.x)) * bri;\n    ag = (0.5 + 0.5 * cos(s.x - TWO_PI / 3)) * bri;\n    ab = (0.5 + 0.5 * cos(s.x - 2 * TWO_PI / 3)) * bri;\n    // Speed\n    sp = gain * (abs(s.z) + abs(s.w)) / 4;\n    lum = pow(sp / (1 + sp), 0.7);\n    // Flip time\n    fv = clamp(1 - log(1 + f) / log(61), 0, 1) * (f > 0);\n    ph = 1.8 * (1 - fv);\n    fb = (0.3 + 0.7 * fv) * (f > 0);\n    fr = (0.5 + 0.5 * cos(ph)) * fb;\n    fg = (0.5 + 0.5 * cos(ph - TWO_PI / 3)) * fb;\n    fbl = (0.5 + 0.5 * cos(ph - 2 * TWO_PI / 3)) * fb;\n    cr = switch(look < 0.5, ar * gain, switch(look < 1.5, lum, fr * gain));\n    cg = switch(look < 0.5, ag * gain, switch(look < 1.5, lum, fg * gain));\n    cb = switch(look < 0.5, ab * gain, switch(look < 1.5, lum, fbl * gain));\n    acc_r = acc_r + wgt * cr;\n    acc_g = acc_g + wgt * cg;\n    acc_b = acc_b + wgt * cb;\n}\nkeep = 1 - bypass_gate;\nout1 = vec(clamp(acc_r, 0, 1) * keep, clamp(acc_g, 0, 1) * keep, clamp(acc_b, 0, 1) * keep, 1);\n",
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
						1410.0,
						2610.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_enc @adapt 0 @type float32",
					"varname": "#0_pf_enc"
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
									"code": "// codebox_encs.gen -- f_pendulum_field: the state outlet (outlet 1, Phase 6 / US5). A modulation texture, NOT a vecfield:\n// R = wrapped theta1 / 2 pi + 1/2, G = wrapped theta2 / 2 pi + 1/2, B = 1/2 + 1/2 tanh(omega1 / 4), A = the same for omega2.\n// Four periodic taps of the grid state at the render size, blended bilinearly; the angles are blended by their shortest\n// difference from the first tap, so the +-pi seam does not produce a wrong mid value. Mirror: pf_mirror.state_encode().\n// Inputs: in1 = `r draw` bang (unused), in2 = the wrapped state.\n// bypass_gate = 1 outputs the neutral (0.5, 0.5, 0.5, 0.5) = angles 0, speeds 0; the solver keeps running upstream.\nParam bypass_gate(0);\nParam grid_w(640);\nParam grid_h(360);\n\nTWO_PI = 6.28318530717959;\nfx = norm.x * grid_w - 0.5;\nfy = norm.y * grid_h - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nref = nearest(in2, vec((wrap(x0, 0, grid_w) + 0.5) / grid_w, (wrap(y0, 0, grid_h) + 0.5) / grid_h));\nr1 = 0; r2 = 0; s3 = 0; s4 = 0;\nfor (i = 0; i < 4; i += 1) {\n    dx = mod(i, 2);\n    dy = floor(i / 2);\n    px = (wrap(x0 + dx, 0, grid_w) + 0.5) / grid_w;\n    py = (wrap(y0 + dy, 0, grid_h) + 0.5) / grid_h;\n    wgt = switch(dx > 0.5, tx, 1 - tx) * switch(dy > 0.5, ty, 1 - ty);\n    s = nearest(in2, vec(px, py));\n    d1 = s.x - ref.x;\n    d2 = s.y - ref.y;\n    r1 = r1 + wgt * (d1 - TWO_PI * floor((d1 + PI) / TWO_PI));\n    r2 = r2 + wgt * (d2 - TWO_PI * floor((d2 + PI) / TWO_PI));\n    s3 = s3 + wgt * (0.5 + 0.5 * tanh(s.z / 4));\n    s4 = s4 + wgt * (0.5 + 0.5 * tanh(s.w / 4));\n}\na1 = ref.x + r1;\na2 = ref.y + r2;\na1 = a1 - TWO_PI * floor((a1 + PI) / TWO_PI);\na2 = a2 - TWO_PI * floor((a2 + PI) / TWO_PI);\nkeep = 1 - bypass_gate;\nout1 = vec(clamp(a1 / TWO_PI + 0.5, 0, 1) * keep + 0.5 * bypass_gate,\n           clamp(a2 / TWO_PI + 0.5, 0, 1) * keep + 0.5 * bypass_gate,\n           clamp(s3, 0, 1) * keep + 0.5 * bypass_gate,\n           clamp(s4, 0, 1) * keep + 0.5 * bypass_gate);\n",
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
						1410.0,
						2720.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_pf_encs @adapt 0 @type float32",
					"varname": "#0_pf_encs"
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
						2151.5154980048837,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "pf_autopattr"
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
						1931.5154980048837,
						260.0,
						226.0,
						156.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						211.0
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
						2151.5154980048837,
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
					"text": "Pendulum Field"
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
						2151.5154980048837,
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
						2151.5154980048837,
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
					"comment": "torque picture (R and G push the two arms, mid-gray = none; unconnected = no push)",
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
					"comment": "angles picture (R to theta1, G to theta2 at reset and reseed; unconnected = the gradient)",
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
					"text": "prepend param src_torque"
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
					"text": "prepend param src_img"
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Angle: hue from the first arm, brightness from the second. Speed: how fast the arms swing. Flip time: when the second arm first went over the top. Changing it does not restart the run",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						30.0,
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
								"Angle",
								"Speed",
								"Flip time"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "view",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "view",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "view"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "look",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						2570.0,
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
						30.0,
						18.0
					],
					"text": "View",
					"textjustification": 0,
					"varname": "lbl_view"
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
					"hint": "Pendulum steps per second (fixed step, up to 16 a frame): 0 holds the picture; above 16 times the frame rate it saturates",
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
								50.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "speed",
							"parameter_mmax": 960.0,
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
					"id": "obj-26",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "How far apart the starting angles are across the frame: 1 is the full map; takes effect at the next reset",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_pf_pass::spread",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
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
							"parameter_longname": "spread",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.01,
							"parameter_modmode": 3,
							"parameter_shortname": "spread",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "spread"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "spread",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						470.0,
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
						31.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Spread",
					"textjustification": 1,
					"varname": "lbl_spread"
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
					"hint": "Sine springs between each pendulum and its four neighbors: 0 is independent cells",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_pf_s01::coupling",
					"parameter_enable": 1,
					"patching_rect": [
						376.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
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
							"parameter_longname": "coupling",
							"parameter_mmax": 20.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "coupling",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "coupling"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						580.0,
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
						40.0,
						50.0,
						18.0
					],
					"text": "Couple",
					"textjustification": 1,
					"varname": "lbl_coupling"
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
					"hint": "Pulls neighbors' speeds together: high values settle the frame into one state",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_pf_s01::sync",
					"parameter_enable": 1,
					"patching_rect": [
						486.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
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
							"parameter_longname": "sync",
							"parameter_mmax": 4.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "sync",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "sync"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
						40.0,
						50.0,
						18.0
					],
					"text": "Sync",
					"textjustification": 1,
					"varname": "lbl_sync"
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
					"hint": "Friction: the pendulums slow and settle toward hanging; 0 keeps all the energy",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_pf_s01::damp",
					"parameter_enable": 1,
					"patching_rect": [
						596.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						154.0,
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
							"parameter_longname": "damp",
							"parameter_mmax": 5.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "damp",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "damp"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
						142.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Damp",
					"textjustification": 1,
					"varname": "lbl_damp"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Brightness of the view",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_pf_enc::gain",
					"parameter_enable": 1,
					"patching_rect": [
						698.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						154.0,
						143.0,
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
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "gain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						2570.0,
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
						142.5,
						115.0,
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
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How hard a connected picture twists the pendulums: gray is no push, red and green steer the two arms; 0 ignores the picture",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_pf_pass::push",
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
						143.0,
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
							"parameter_longname": "push",
							"parameter_mmax": 10.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "push",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "push"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "push",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						470.0,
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
						115.0,
						50.0,
						18.0
					],
					"text": "Push",
					"textjustification": 1,
					"varname": "lbl_push"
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
						2151.5154980048837,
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
						2151.5154980048837,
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
						420.0,
						2882.0,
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
						560.0,
						2882.0,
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
						560.0,
						2912.0,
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
						470.0,
						2882.0,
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
						470.0,
						2912.0,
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
						770.0,
						3182.0,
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
						1000.0,
						3182.0,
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
						770.0,
						3212.0,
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
						1000.0,
						3212.0,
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
						770.0,
						3242.0,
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
						770.0,
						3272.0,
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
					"id": "obj-raw-1",
					"maxclass": "button",
					"patching_rect": [
						30.0,
						2882.0,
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
						11.0,
						179.0,
						24.0,
						24.0
					],
					"varname": "reset_button",
					"hint": "Restart from the starting angles",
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
						30.0,
						2908.0,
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
						161.0,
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
						30.0,
						2942.0,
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
						140.0,
						2892.0,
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
						140.0,
						2917.0,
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
						90.0,
						2982.0,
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
						30.0,
						2982.0,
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
					"id": "obj-raw-10",
					"maxclass": "newobj",
					"patching_rect": [
						200.0,
						2982.0,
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
						200.0,
						3012.0,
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
						240.0,
						3042.0,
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
						200.0,
						3042.0,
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
						200.0,
						3072.0,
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
					"id": "obj-raw-20",
					"maxclass": "newobj",
					"patching_rect": [
						360.0,
						2892.0,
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
					"id": "obj-raw-21",
					"maxclass": "newobj",
					"patching_rect": [
						360.0,
						2922.0,
						60.0,
						22.0
					],
					"text": "cpuclock",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-22",
					"maxclass": "newobj",
					"patching_rect": [
						360.0,
						2952.0,
						40.0,
						22.0
					],
					"text": "t f f",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"float",
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-23",
					"maxclass": "newobj",
					"patching_rect": [
						380.0,
						2982.0,
						170.0,
						22.0
					],
					"text": "expr min(max($f1-$f2,0),100)",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-24",
					"maxclass": "newobj",
					"patching_rect": [
						380.0,
						3012.0,
						170.0,
						22.0
					],
					"text": "expr $f1 * $f2 / 1000. + $f3",
					"numinlets": 3,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-25",
					"maxclass": "newobj",
					"patching_rect": [
						380.0,
						3042.0,
						40.0,
						22.0
					],
					"text": "t f f",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"float",
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-26",
					"maxclass": "newobj",
					"patching_rect": [
						440.0,
						3072.0,
						120.0,
						22.0
					],
					"text": "expr $f1 - floor($f1)",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-27",
					"maxclass": "newobj",
					"patching_rect": [
						380.0,
						3072.0,
						150.0,
						22.0
					],
					"text": "expr min(floor($f1), 16)",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-28",
					"maxclass": "newobj",
					"patching_rect": [
						380.0,
						3102.0,
						40.0,
						22.0
					],
					"text": "t f f",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"float",
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-29",
					"maxclass": "newobj",
					"patching_rect": [
						440.0,
						3132.0,
						130.0,
						22.0
					],
					"text": "prepend param n_steps",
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
						380.0,
						3132.0,
						30.0,
						22.0
					],
					"text": "+",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-31",
					"maxclass": "newobj",
					"patching_rect": [
						380.0,
						3162.0,
						100.0,
						22.0
					],
					"text": "expr $f1 * 0.02",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-32",
					"maxclass": "newobj",
					"patching_rect": [
						380.0,
						3192.0,
						120.0,
						22.0
					],
					"text": "prepend param t_now",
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
					"maxclass": "message",
					"patching_rect": [
						270.0,
						2982.0,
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
					"id": "obj-raw-34",
					"maxclass": "message",
					"patching_rect": [
						580.0,
						2962.0,
						30.0,
						22.0
					],
					"text": "50",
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
						580.0,
						2932.0,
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
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"speed",
						"speed_arrow",
						0.0,
						960.0,
						5.5,
						0.0,
						"spread",
						"spread",
						0.01,
						1.0,
						42.5,
						0.0,
						"coupling",
						"springs",
						0.0,
						20.0,
						79.5,
						0.0,
						"sync",
						"agreement",
						0.0,
						4.0,
						116.5,
						0.0,
						"damp",
						"fade_tail",
						0.0,
						5.0,
						153.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						340.0,
						3262.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						101.0,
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
						"push",
						"push_arrows",
						0.0,
						10.0,
						9.0,
						0.0,
						"gain",
						"gain_bar",
						0.0,
						10.0,
						157.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						340.0,
						3282.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						130.0,
						190.0,
						12.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_torque",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						154.0,
						96.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_img",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						430.0,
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
						2151.5154980048837,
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
					"text": "s #0_look",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_spread",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_coupling",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						376.5,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_sync",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						486.5,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_damp",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						596.5,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_push",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_grid_w",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						770.0,
						3246.0,
						72.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_grid_h",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1000.0,
						3246.0,
						72.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reseed",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						3016.0,
						72.0,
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
						200.0,
						3106.0,
						84.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_t_now",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						3226.0,
						66.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_n_steps",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						440.0,
						3166.0,
						78.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_torque",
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
					"text": "r #0_src_img",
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
					"text": "r #0_spread",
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
					"text": "r #0_push",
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
					"text": "r #0_grid_w",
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
					"text": "r #0_grid_h",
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
					"text": "r #0_reseed",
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
					"text": "r #0_reseed_2",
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
					"text": "r #0_n_steps",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						442.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_sync",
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
					"id": "rt-r11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_damp",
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
					"id": "rt-r12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r15"
				}
			},
			{
				"box": {
					"id": "rt-a16-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r17"
				}
			},
			{
				"box": {
					"id": "rt-a18-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r19"
				}
			},
			{
				"box": {
					"id": "rt-a20-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r24"
				}
			},
			{
				"box": {
					"id": "rt-a25-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r26"
				}
			},
			{
				"box": {
					"id": "rt-a27-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r28"
				}
			},
			{
				"box": {
					"id": "rt-a29-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r30"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r31"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r32"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r33"
				}
			},
			{
				"box": {
					"id": "rt-a34-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r35"
				}
			},
			{
				"box": {
					"id": "rt-a36-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r37"
				}
			},
			{
				"box": {
					"id": "rt-a38-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r39"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r40"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r41"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r42"
				}
			},
			{
				"box": {
					"id": "rt-a43-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r44"
				}
			},
			{
				"box": {
					"id": "rt-a45-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r46"
				}
			},
			{
				"box": {
					"id": "rt-a47-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r48"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r49"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r50"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r51"
				}
			},
			{
				"box": {
					"id": "rt-a52-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r53"
				}
			},
			{
				"box": {
					"id": "rt-a54-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r55"
				}
			},
			{
				"box": {
					"id": "rt-a56-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
						490.0,
						1102.0,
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
						640.0,
						1102.0,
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
					"text": "r #0_n_steps",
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
					"id": "rt-r60"
				}
			},
			{
				"box": {
					"id": "rt-a61-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r62"
				}
			},
			{
				"box": {
					"id": "rt-a63-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r64"
				}
			},
			{
				"box": {
					"id": "rt-a65-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r66"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r67"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r68"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r69"
				}
			},
			{
				"box": {
					"id": "rt-a70-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r71"
				}
			},
			{
				"box": {
					"id": "rt-a72-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r73"
				}
			},
			{
				"box": {
					"id": "rt-a74-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r75"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r76"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r77"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r78"
				}
			},
			{
				"box": {
					"id": "rt-a79-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r80"
				}
			},
			{
				"box": {
					"id": "rt-a81-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r82"
				}
			},
			{
				"box": {
					"id": "rt-a83-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r84"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r85"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r86"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r87"
				}
			},
			{
				"box": {
					"id": "rt-a88-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r89"
				}
			},
			{
				"box": {
					"id": "rt-a90-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r91"
				}
			},
			{
				"box": {
					"id": "rt-a92-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r93"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r94"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r95"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r96"
				}
			},
			{
				"box": {
					"id": "rt-a97-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r98"
				}
			},
			{
				"box": {
					"id": "rt-a99-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r100"
				}
			},
			{
				"box": {
					"id": "rt-a101-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r102"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r103"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r104"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r105"
				}
			},
			{
				"box": {
					"id": "rt-a106-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r107"
				}
			},
			{
				"box": {
					"id": "rt-a108-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r109"
				}
			},
			{
				"box": {
					"id": "rt-a110-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r111"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r112"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r113"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r114"
				}
			},
			{
				"box": {
					"id": "rt-a115-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r116"
				}
			},
			{
				"box": {
					"id": "rt-a117-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r118"
				}
			},
			{
				"box": {
					"id": "rt-a119-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r120"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r121"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r122"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r123"
				}
			},
			{
				"box": {
					"id": "rt-a124-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r125"
				}
			},
			{
				"box": {
					"id": "rt-a126-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r127"
				}
			},
			{
				"box": {
					"id": "rt-a128-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r129"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r130"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r131"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r132"
				}
			},
			{
				"box": {
					"id": "rt-a133-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r134"
				}
			},
			{
				"box": {
					"id": "rt-a135-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r136"
				}
			},
			{
				"box": {
					"id": "rt-a137-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r138"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r139"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r140"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r141"
				}
			},
			{
				"box": {
					"id": "rt-a142-obj-30",
					"maxclass": "attrui",
					"attr": "coupling",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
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
					"text": "r #0_coupling",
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
					"id": "rt-r143"
				}
			},
			{
				"box": {
					"id": "rt-a144-obj-33",
					"maxclass": "attrui",
					"attr": "sync",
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
					"text": "r #0_sync",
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
					"id": "rt-r145"
				}
			},
			{
				"box": {
					"id": "rt-a146-obj-36",
					"maxclass": "attrui",
					"attr": "damp",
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
					"text": "r #0_damp",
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
					"id": "rt-r147"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_w",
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
					"id": "rt-r148"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_grid_h",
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
					"id": "rt-r149"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_n_steps",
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
					"id": "rt-r150"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_reseed",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						2372.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r151"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_reseed_2",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2372.0,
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
					"maxclass": "newobj",
					"text": "r #0_t_now",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2372.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r153"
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
						2542.0,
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
					"maxclass": "newobj",
					"text": "r #0_look",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2542.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r155"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						2542.0,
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
						490.0,
						2542.0,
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
						640.0,
						2542.0,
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
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						2652.0,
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
					"maxclass": "newobj",
					"text": "r #0_grid_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						2652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r160"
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
						2652.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r161"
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
						2604.0,
						1419.5,
						2604.0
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
						2604.0,
						1419.5,
						2604.0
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
						1419.5,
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
						"obj-71",
						0
					],
					"midpoints": [
						39.5,
						148.0,
						13.0,
						148.0,
						13.0,
						2714.0,
						1419.5,
						2714.0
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
						1419.5,
						2638.0,
						1626.0,
						2638.0,
						1626.0,
						2786.0,
						1419.5,
						2786.0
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
						"obj-51",
						2
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						504.0,
						1540.1666666666667,
						504.0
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
						"obj-51",
						3
					],
					"midpoints": [
						439.5,
						98.0,
						28.0,
						98.0,
						28.0,
						504.0,
						1600.5,
						504.0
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
						"obj-50",
						0
					],
					"midpoints": [
						1419.5,
						2411.0,
						1638.0,
						2411.0,
						1638.0,
						441.0,
						1419.5,
						441.0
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
						"obj-70",
						0
					],
					"midpoints": [
						1419.5,
						2304.0,
						1650.0,
						2304.0,
						1650.0,
						2428.0,
						1419.5,
						2428.0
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
						1
					],
					"midpoints": [
						1419.5,
						2578.0,
						1662.0,
						2578.0,
						1662.0,
						2434.0,
						1600.5,
						2434.0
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
						"obj-69",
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
						"obj-5",
						1
					],
					"midpoints": [
						1419.5,
						2411.0,
						1674.0,
						2411.0,
						1674.0,
						2601.0,
						1510.0,
						2601.0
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
						"obj-5",
						2
					],
					"midpoints": [
						1419.5,
						2474.0,
						1686.0,
						2474.0,
						1686.0,
						2598.0,
						1600.5,
						2598.0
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
						"obj-71",
						1
					],
					"midpoints": [
						1419.5,
						2408.0,
						1698.0,
						2408.0,
						1698.0,
						2714.0,
						1600.5,
						2714.0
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
						429.5,
						2910.0,
						23.0,
						2910.0,
						23.0,
						2604.0,
						1419.5,
						2604.0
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
						"obj-71",
						0
					],
					"midpoints": [
						429.5,
						2910.0,
						18.0,
						2910.0,
						18.0,
						2714.0,
						1419.5,
						2714.0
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
						779.5,
						3300.0,
						13.0,
						3300.0,
						13.0,
						444.0,
						1419.5,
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
						779.5,
						3300.0,
						8.0,
						3300.0,
						8.0,
						504.0,
						1419.5,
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
						779.5,
						3300.0,
						28.0,
						3300.0,
						28.0,
						614.0,
						1419.5,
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
						779.5,
						3300.0,
						23.0,
						3300.0,
						23.0,
						724.0,
						1419.5,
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
						779.5,
						3300.0,
						18.0,
						3300.0,
						18.0,
						834.0,
						1419.5,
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
						779.5,
						3300.0,
						13.0,
						3300.0,
						13.0,
						944.0,
						1419.5,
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
						779.5,
						3300.0,
						8.0,
						3300.0,
						8.0,
						1054.0,
						1419.5,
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
						779.5,
						3300.0,
						28.0,
						3300.0,
						28.0,
						1164.0,
						1419.5,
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
						779.5,
						3300.0,
						23.0,
						3300.0,
						23.0,
						1274.0,
						1419.5,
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
						779.5,
						3300.0,
						18.0,
						3300.0,
						18.0,
						1384.0,
						1419.5,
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
						779.5,
						3300.0,
						13.0,
						3300.0,
						13.0,
						1494.0,
						1419.5,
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
						779.5,
						3300.0,
						8.0,
						3300.0,
						8.0,
						1604.0,
						1419.5,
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
						779.5,
						3300.0,
						28.0,
						3300.0,
						28.0,
						1714.0,
						1419.5,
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
						779.5,
						3300.0,
						23.0,
						3300.0,
						23.0,
						1824.0,
						1419.5,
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
						779.5,
						3300.0,
						18.0,
						3300.0,
						18.0,
						1934.0,
						1419.5,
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
						779.5,
						3300.0,
						13.0,
						3300.0,
						13.0,
						2044.0,
						1419.5,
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
						779.5,
						3300.0,
						8.0,
						3300.0,
						8.0,
						2154.0,
						1419.5,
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
						779.5,
						3300.0,
						28.0,
						3300.0,
						28.0,
						2264.0,
						1419.5,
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
						779.5,
						3300.0,
						23.0,
						3300.0,
						23.0,
						2374.0,
						1419.5,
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
						779.5,
						3300.0,
						18.0,
						3300.0,
						18.0,
						2544.0,
						1419.5,
						2544.0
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
						779.5,
						3300.0,
						13.0,
						3300.0,
						13.0,
						2434.0,
						1419.5,
						2434.0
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
						"obj-raw-24",
						2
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
						"obj-raw-30",
						1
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
						"obj-raw-20",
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
						"obj-raw-22",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-22",
						1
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
						"obj-raw-22",
						0
					],
					"destination": [
						"obj-raw-23",
						1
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
						"obj-raw-24",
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
						"obj-raw-24",
						1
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
						"obj-raw-24",
						1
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
						"obj-raw-25",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-25",
						1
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
						"obj-raw-24",
						2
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
						"obj-raw-28",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-28",
						1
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
						"obj-raw-28",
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
						"obj-raw-30",
						1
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
						"obj-raw-32",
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
						"obj-105",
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
						"obj-45",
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
						"obj-35",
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
						"obj-38",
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
						"obj-41",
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
						"obj-rd-32",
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
						"obj-rd-33",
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
						"obj-raw-7",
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
						"obj-raw-32",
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
						"obj-raw-29",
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
						1419.5,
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
						1419.5,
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
						349.5,
						503.0,
						1419.5,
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
					],
					"midpoints": [
						499.5,
						503.0,
						1419.5,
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
						1419.5,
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
						1419.5,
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
						1419.5,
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
						1419.5,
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
						"obj-51",
						0
					],
					"midpoints": [
						1249.5,
						503.0,
						1419.5,
						503.0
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
					],
					"midpoints": [
						49.5,
						613.0,
						1419.5,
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
						199.5,
						613.0,
						1419.5,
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
						"obj-52",
						0
					],
					"midpoints": [
						349.5,
						613.0,
						1419.5,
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
						"obj-52",
						0
					],
					"midpoints": [
						499.5,
						613.0,
						1419.5,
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
						649.5,
						613.0,
						1419.5,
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
						799.5,
						613.0,
						1419.5,
						613.0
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
						"rt-a16-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a16-obj-30",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						49.5,
						723.0,
						1419.5,
						723.0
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
						"rt-a18-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a18-obj-33",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						199.5,
						723.0,
						1419.5,
						723.0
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
						"rt-a20-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a20-obj-36",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						349.5,
						723.0,
						1419.5,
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
						"obj-53",
						0
					],
					"midpoints": [
						499.5,
						723.0,
						1419.5,
						723.0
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
						"obj-53",
						0
					],
					"midpoints": [
						649.5,
						723.0,
						1419.5,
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
						"obj-53",
						0
					],
					"midpoints": [
						799.5,
						723.0,
						1419.5,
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
						"rt-a25-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a25-obj-30",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						49.5,
						833.0,
						1419.5,
						833.0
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
						"rt-a27-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a27-obj-33",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						199.5,
						833.0,
						1419.5,
						833.0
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
						"rt-a29-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a29-obj-36",
						0
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						349.5,
						833.0,
						1419.5,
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
						"obj-54",
						0
					],
					"midpoints": [
						499.5,
						833.0,
						1419.5,
						833.0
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
						649.5,
						833.0,
						1419.5,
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
						"obj-54",
						0
					],
					"midpoints": [
						799.5,
						833.0,
						1419.5,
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
						"rt-a34-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a34-obj-30",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						49.5,
						943.0,
						1419.5,
						943.0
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
						"rt-a36-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a36-obj-33",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						199.5,
						943.0,
						1419.5,
						943.0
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
						"rt-a38-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a38-obj-36",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						349.5,
						943.0,
						1419.5,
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
						"obj-55",
						0
					],
					"midpoints": [
						499.5,
						943.0,
						1419.5,
						943.0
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
						"obj-55",
						0
					],
					"midpoints": [
						649.5,
						943.0,
						1419.5,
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
						"obj-55",
						0
					],
					"midpoints": [
						799.5,
						943.0,
						1419.5,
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
						"rt-a43-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a43-obj-30",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						49.5,
						1053.0,
						1419.5,
						1053.0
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
						"obj-56",
						0
					],
					"midpoints": [
						199.5,
						1053.0,
						1419.5,
						1053.0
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
						"rt-a47-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a47-obj-36",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						349.5,
						1053.0,
						1419.5,
						1053.0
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
						499.5,
						1053.0,
						1419.5,
						1053.0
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
						"obj-56",
						0
					],
					"midpoints": [
						649.5,
						1053.0,
						1419.5,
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
						"obj-56",
						0
					],
					"midpoints": [
						799.5,
						1053.0,
						1419.5,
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
						"rt-a52-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a52-obj-30",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						49.5,
						1163.0,
						1419.5,
						1163.0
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
						"rt-a54-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a54-obj-33",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						199.5,
						1163.0,
						1419.5,
						1163.0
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
						"rt-a56-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a56-obj-36",
						0
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						349.5,
						1163.0,
						1419.5,
						1163.0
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
						"obj-57",
						0
					],
					"midpoints": [
						499.5,
						1163.0,
						1419.5,
						1163.0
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
						"obj-57",
						0
					],
					"midpoints": [
						649.5,
						1163.0,
						1419.5,
						1163.0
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
						799.5,
						1163.0,
						1419.5,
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
						"rt-a61-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a61-obj-30",
						0
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						49.5,
						1273.0,
						1419.5,
						1273.0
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
						"obj-58",
						0
					],
					"midpoints": [
						199.5,
						1273.0,
						1419.5,
						1273.0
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
						"obj-58",
						0
					],
					"midpoints": [
						349.5,
						1273.0,
						1419.5,
						1273.0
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
						"obj-58",
						0
					],
					"midpoints": [
						499.5,
						1273.0,
						1419.5,
						1273.0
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
						"obj-58",
						0
					],
					"midpoints": [
						649.5,
						1273.0,
						1419.5,
						1273.0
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
						"obj-58",
						0
					],
					"midpoints": [
						799.5,
						1273.0,
						1419.5,
						1273.0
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
						"rt-a70-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a70-obj-30",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						49.5,
						1383.0,
						1419.5,
						1383.0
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
						"rt-a72-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a72-obj-33",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						199.5,
						1383.0,
						1419.5,
						1383.0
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
						"rt-a74-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a74-obj-36",
						0
					],
					"destination": [
						"obj-59",
						0
					],
					"midpoints": [
						349.5,
						1383.0,
						1419.5,
						1383.0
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
						"obj-59",
						0
					],
					"midpoints": [
						499.5,
						1383.0,
						1419.5,
						1383.0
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
						"obj-59",
						0
					],
					"midpoints": [
						649.5,
						1383.0,
						1419.5,
						1383.0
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
						"obj-59",
						0
					],
					"midpoints": [
						799.5,
						1383.0,
						1419.5,
						1383.0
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
						"rt-a79-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a79-obj-30",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						49.5,
						1493.0,
						1419.5,
						1493.0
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
						"rt-a81-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a81-obj-33",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						199.5,
						1493.0,
						1419.5,
						1493.0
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
						"rt-a83-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a83-obj-36",
						0
					],
					"destination": [
						"obj-60",
						0
					],
					"midpoints": [
						349.5,
						1493.0,
						1419.5,
						1493.0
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
						"obj-60",
						0
					],
					"midpoints": [
						499.5,
						1493.0,
						1419.5,
						1493.0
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
						"obj-60",
						0
					],
					"midpoints": [
						649.5,
						1493.0,
						1419.5,
						1493.0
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
						"obj-60",
						0
					],
					"midpoints": [
						799.5,
						1493.0,
						1419.5,
						1493.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r89",
						0
					],
					"destination": [
						"rt-a88-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a88-obj-30",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						49.5,
						1603.0,
						1419.5,
						1603.0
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
						"rt-a90-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a90-obj-33",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						199.5,
						1603.0,
						1419.5,
						1603.0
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
						"rt-a92-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a92-obj-36",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						349.5,
						1603.0,
						1419.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r94",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						499.5,
						1603.0,
						1419.5,
						1603.0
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
						"obj-61",
						0
					],
					"midpoints": [
						649.5,
						1603.0,
						1419.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r96",
						0
					],
					"destination": [
						"obj-61",
						0
					],
					"midpoints": [
						799.5,
						1603.0,
						1419.5,
						1603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r98",
						0
					],
					"destination": [
						"rt-a97-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a97-obj-30",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						49.5,
						1713.0,
						1419.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r100",
						0
					],
					"destination": [
						"rt-a99-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a99-obj-33",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						199.5,
						1713.0,
						1419.5,
						1713.0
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
						"rt-a101-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a101-obj-36",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						349.5,
						1713.0,
						1419.5,
						1713.0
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
						"obj-62",
						0
					],
					"midpoints": [
						499.5,
						1713.0,
						1419.5,
						1713.0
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
						"obj-62",
						0
					],
					"midpoints": [
						649.5,
						1713.0,
						1419.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r105",
						0
					],
					"destination": [
						"obj-62",
						0
					],
					"midpoints": [
						799.5,
						1713.0,
						1419.5,
						1713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r107",
						0
					],
					"destination": [
						"rt-a106-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a106-obj-30",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						49.5,
						1823.0,
						1419.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r109",
						0
					],
					"destination": [
						"rt-a108-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a108-obj-33",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						199.5,
						1823.0,
						1419.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r111",
						0
					],
					"destination": [
						"rt-a110-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a110-obj-36",
						0
					],
					"destination": [
						"obj-63",
						0
					],
					"midpoints": [
						349.5,
						1823.0,
						1419.5,
						1823.0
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
						"obj-63",
						0
					],
					"midpoints": [
						499.5,
						1823.0,
						1419.5,
						1823.0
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
						"obj-63",
						0
					],
					"midpoints": [
						649.5,
						1823.0,
						1419.5,
						1823.0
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
						"obj-63",
						0
					],
					"midpoints": [
						799.5,
						1823.0,
						1419.5,
						1823.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r116",
						0
					],
					"destination": [
						"rt-a115-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a115-obj-30",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						49.5,
						1933.0,
						1419.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r118",
						0
					],
					"destination": [
						"rt-a117-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a117-obj-33",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						199.5,
						1933.0,
						1419.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r120",
						0
					],
					"destination": [
						"rt-a119-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a119-obj-36",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						349.5,
						1933.0,
						1419.5,
						1933.0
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
						"obj-64",
						0
					],
					"midpoints": [
						499.5,
						1933.0,
						1419.5,
						1933.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r122",
						0
					],
					"destination": [
						"obj-64",
						0
					],
					"midpoints": [
						649.5,
						1933.0,
						1419.5,
						1933.0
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
						"obj-64",
						0
					],
					"midpoints": [
						799.5,
						1933.0,
						1419.5,
						1933.0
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
						"rt-a124-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a124-obj-30",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						49.5,
						2043.0,
						1419.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r127",
						0
					],
					"destination": [
						"rt-a126-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a126-obj-33",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						199.5,
						2043.0,
						1419.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r129",
						0
					],
					"destination": [
						"rt-a128-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a128-obj-36",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						349.5,
						2043.0,
						1419.5,
						2043.0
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
						"obj-65",
						0
					],
					"midpoints": [
						499.5,
						2043.0,
						1419.5,
						2043.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r131",
						0
					],
					"destination": [
						"obj-65",
						0
					],
					"midpoints": [
						649.5,
						2043.0,
						1419.5,
						2043.0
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
						"obj-65",
						0
					],
					"midpoints": [
						799.5,
						2043.0,
						1419.5,
						2043.0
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
						"rt-a133-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a133-obj-30",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						49.5,
						2153.0,
						1419.5,
						2153.0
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
						"rt-a135-obj-33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a135-obj-33",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						199.5,
						2153.0,
						1419.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r138",
						0
					],
					"destination": [
						"rt-a137-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a137-obj-36",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						349.5,
						2153.0,
						1419.5,
						2153.0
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
						"obj-66",
						0
					],
					"midpoints": [
						499.5,
						2153.0,
						1419.5,
						2153.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r140",
						0
					],
					"destination": [
						"obj-66",
						0
					],
					"midpoints": [
						649.5,
						2153.0,
						1419.5,
						2153.0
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
						"obj-66",
						0
					],
					"midpoints": [
						799.5,
						2153.0,
						1419.5,
						2153.0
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
						"rt-a142-obj-30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a142-obj-30",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						49.5,
						2263.0,
						1419.5,
						2263.0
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
						"obj-67",
						0
					],
					"midpoints": [
						199.5,
						2263.0,
						1419.5,
						2263.0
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
						"rt-a146-obj-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-a146-obj-36",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						349.5,
						2263.0,
						1419.5,
						2263.0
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
						"obj-67",
						0
					],
					"midpoints": [
						499.5,
						2263.0,
						1419.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r149",
						0
					],
					"destination": [
						"obj-67",
						0
					],
					"midpoints": [
						649.5,
						2263.0,
						1419.5,
						2263.0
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
						"obj-67",
						0
					],
					"midpoints": [
						799.5,
						2263.0,
						1419.5,
						2263.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r151",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						49.5,
						2433.0,
						1419.5,
						2433.0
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
						"obj-70",
						0
					],
					"midpoints": [
						199.5,
						2433.0,
						1419.5,
						2433.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r153",
						0
					],
					"destination": [
						"obj-70",
						0
					],
					"midpoints": [
						349.5,
						2433.0,
						1419.5,
						2433.0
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
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						2603.0,
						1419.5,
						2603.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r155",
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
						2603.0,
						1419.5,
						2603.0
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
					],
					"midpoints": [
						349.5,
						2603.0,
						1419.5,
						2603.0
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
						"obj-5",
						0
					],
					"midpoints": [
						499.5,
						2603.0,
						1419.5,
						2603.0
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
						"obj-5",
						0
					],
					"midpoints": [
						649.5,
						2603.0,
						1419.5,
						2603.0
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
						"obj-71",
						0
					],
					"midpoints": [
						49.5,
						2713.0,
						1419.5,
						2713.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r160",
						0
					],
					"destination": [
						"obj-71",
						0
					],
					"midpoints": [
						199.5,
						2713.0,
						1419.5,
						2713.0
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
						"obj-71",
						0
					],
					"midpoints": [
						349.5,
						2713.0,
						1419.5,
						2713.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"view",
				"view",
				0
			],
			"obj-23": [
				"speed",
				"speed",
				0
			],
			"obj-26": [
				"spread",
				"spread",
				0
			],
			"obj-29": [
				"coupling",
				"coupling",
				0
			],
			"obj-32": [
				"sync",
				"sync",
				0
			],
			"obj-35": [
				"damp",
				"damp",
				0
			],
			"obj-38": [
				"gain",
				"gain",
				0
			],
			"obj-41": [
				"push",
				"push",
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