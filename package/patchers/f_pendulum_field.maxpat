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
						30.0,
						1402.0,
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
						100.0,
						1402.0,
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
						799.0,
						22.0
					],
					"text": "route view speed spread coupling sync damp gain push kick_amt reset kick"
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
									"code": "// codebox_pass.gen -- f_pendulum_field: the seed stage in front of the steps. Holds last frame's state, or writes the\n// seed field, and applies the two once-per-frame pushes. float32, grid_w x grid_h. Mirror: pf_mirror.pass_stage() / seed() /\n// kick_stage() / torque_stage(). No hash in the seed: it is a closed-form gradient, so two resets with the same spread give\n// identical openings.\n// Inputs: in1 = the `r draw` bang (unused), in2 = the feedback state (R, G, B, A = theta1, theta2, omega1, omega2),\n// in3 = the torque texture (read only when src_torque = 1, i.e. a picture is connected),\n// in4 = the angles picture (read only when src_img = 1, the connected flag from vs_inState; the seed then takes\n// theta1 = pi spread (2R - 1), theta2 = pi spread (2G - 1) from it, at every reseed and heal; a picture connected later\n// changes nothing until the next reset). NOTE: an unbound pix inlet reads as OPAQUE BLACK, not zero, so the flag is the only\n// way to tell connected from not (found 2026-12-16: an alpha test seeded every texel at -pi, nothing ever flipped).\n// Seed (texel centers u, v in 0..1): theta1 = pi spread (2u - 1), theta2 = pi spread (2v - 1), omega = 0.\n// The state is replaced by the seed when reseed = 1, when it is exactly all zero (a context rebuild or a resize) or when\n// any component is not finite.\n// Kick (while kick_gate = 1): 4 cone patches of radius 12 texels at positions from kick_salt (the patcher counts it up on\n// each press); both speeds get kick_amt times the cone.\n// Torque (src_torque = 1 and push > 0): Q1 = push (2R - 1), Q2 = push (2G - 1), mid-gray = none; the speeds get\n// n_steps DT M^-1 Q, once per frame (the same canonical kick as the coupling), so the push scales with the step count.\nhash2(a, b) {\n    ha = fract(a * 0.1031);\n    hb = fract(b * 0.1031);\n    hc = ha;\n    hd = ha * (hb + 33.33) + hb * (hc + 33.33) + hc * (ha + 33.33);\n    ha = ha + hd;\n    hb = hb + hd;\n    hc = hc + hd;\n    return fract((ha + hb) * hc);\n}\n\nParam reseed(0);\nParam spread(1);\nParam grid_w(640);\nParam grid_h(360);\nParam n_steps(0);\nParam push(0);\nParam src_torque(0);\nParam src_img(0);\nParam kick_gate(0);\nParam kick_amt(6);\nParam kick_salt(0);\n\nix = floor(norm.x * grid_w);\niy = floor(norm.y * grid_h);\nu = (ix + 0.5) / grid_w;\nv = (iy + 0.5) / grid_h;\npic = sample(in4, norm);\nsd = switch(src_img >= 0.5, vec(PI * spread * (2 * pic.x - 1), PI * spread * (2 * pic.y - 1), 0, 0),\n            vec(PI * spread * (2 * u - 1), PI * spread * (2 * v - 1), 0, 0));\nprev = nearest(in2, norm);\nfin = (abs(prev.x) < 1e30) * (abs(prev.y) < 1e30) * (abs(prev.z) < 1e30) * (abs(prev.w) < 1e30);\ndead = (prev.x == 0) * (prev.y == 0) * (prev.z == 0) * (prev.w == 0);\nheal = (reseed >= 0.5) + dead + (1 - fin);\n\n// torque\nw1 = prev.z;\nw2 = prev.w;\nif ((src_torque >= 0.5) && (push > 0) && (n_steps > 0)) {\n    tx = sample(in3, norm);\n    q1 = push * (2 * tx.x - 1);\n    q2 = push * (2 * tx.y - 1);\n    tc = cos(prev.x - prev.y);\n    tdet = 2 - tc * tc;\n    tf = n_steps * 0.02;\n    w1 = w1 + tf * (q1 - tc * q2) / tdet;\n    w2 = w2 + tf * (2 * q2 - tc * q1) / tdet;\n}\n\n// kick\nif (kick_gate >= 0.5) {\n    bump = 0;\n    for (i = 0; i < 4; i += 1) {\n        cx = floor(hash2(i * 3 + 101, kick_salt * 7 + 41) * grid_w);\n        cy = floor(hash2(i * 5 + 103, kick_salt * 13 + 59) * grid_h);\n        dx = abs(ix - cx);\n        dx = min(dx, grid_w - dx);\n        dy = abs(iy - cy);\n        dy = min(dy, grid_h - dy);\n        bump = max(bump, max(1 - sqrt(dx * dx + dy * dy) / 12, 0));\n    }\n    w1 = w1 + kick_amt * bump;\n    w2 = w2 + kick_amt * bump;\n}\n\nout1 = switch(heal > 0.5, sd, vec(prev.x, prev.y, w1, w2));\n",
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
						430.0,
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
						30.0,
						480.0,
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
						30.0,
						530.0,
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
						30.0,
						580.0,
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
						30.0,
						630.0,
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
						30.0,
						680.0,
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
						30.0,
						730.0,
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
						30.0,
						780.0,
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
						30.0,
						830.0,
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
						30.0,
						880.0,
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
						30.0,
						930.0,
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
						30.0,
						980.0,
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
						30.0,
						1030.0,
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
						30.0,
						1080.0,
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
						30.0,
						1130.0,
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
						30.0,
						1180.0,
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
						30.0,
						1230.0,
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
						30.0,
						1280.0,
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
						30.0,
						1330.0,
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
						250.0,
						1280.0,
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
						250.0,
						1330.0,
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
						470.0,
						1330.0,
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
						1135.5,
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
						915.5,
						260.0,
						226.0,
						130.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						226.0,
						130.0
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
						1135.5,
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
						1135.5,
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
						1135.5,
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
						915.5,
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
						915.5,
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
						915.5,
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
						915.5,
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
						915.5,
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
						915.5,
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
					"param_connect": "#0_pf_enc::view",
					"parameter_enable": 1,
					"patching_rect": [
						30.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						52.0,
						45.0,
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
						-7.5,
						20.0,
						50.0,
						18.0
					],
					"text": "View",
					"textjustification": 1,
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
					"param_connect": "#0_pf_enc::speed",
					"parameter_enable": 1,
					"patching_rect": [
						118.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.0,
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
						190.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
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
						334.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						152.0,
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
						406.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						189.0,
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
						177.5,
						20.0,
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
						470.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						100.0,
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
						2.0,
						82.0,
						38.0,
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
						542.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						100.0,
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
						41.0,
						82.0,
						38.0,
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
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How hard the Kick button hits",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_pf_pass::kick_amt",
					"parameter_enable": 1,
					"patching_rect": [
						614.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						82.0,
						100.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								6.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "kick_amt",
							"parameter_mmax": 20.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "kick_amt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "kick_amt"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "kick_amt",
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
						80.0,
						82.0,
						38.0,
						18.0
					],
					"text": "Hit",
					"textjustification": 1,
					"varname": "lbl_kick_amt"
				}
			},
			{
				"box": {
					"id": "obj-47",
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
						1135.5,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						204.0,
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
					"id": "obj-48",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1135.5,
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
						1492.0,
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
						1492.0,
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
						1522.0,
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
						1492.0,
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
						1522.0,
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
						1792.0,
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
						1792.0,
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
						1822.0,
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
						1822.0,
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
						1852.0,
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
						1882.0,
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
					"id": "obj-gate-kick-face",
					"maxclass": "panel",
					"patching_rect": [
						640.0,
						1492.0,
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
					"rounded": 14,
					"presentation": 1,
					"presentation_rect": [
						120.0,
						96.0,
						28.0,
						28.0
					],
					"varname": "kick_face"
				}
			},
			{
				"box": {
					"id": "obj-gate-kick-button",
					"maxclass": "ubutton",
					"patching_rect": [
						640.0,
						1492.0,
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
						1.0,
						1.0,
						1.0,
						0.45
					],
					"presentation": 1,
					"presentation_rect": [
						120.0,
						96.0,
						28.0,
						28.0
					],
					"varname": "kick_button",
					"hint": "Hit four patches of the running field with a burst of speed (keeps hitting while held)"
				}
			},
			{
				"box": {
					"id": "obj-gate-kick-outline",
					"maxclass": "panel",
					"patching_rect": [
						640.0,
						1492.0,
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
					"rounded": 14,
					"presentation": 1,
					"presentation_rect": [
						120.0,
						96.0,
						28.0,
						28.0
					],
					"varname": "kick_outline"
				}
			},
			{
				"box": {
					"id": "obj-gate-kick-label",
					"maxclass": "comment",
					"patching_rect": [
						640.0,
						1518.0,
						50.0,
						18.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"presentation": 1,
					"presentation_rect": [
						115.0,
						78.0,
						38.0,
						18.0
					],
					"text": "Kick",
					"textjustification": 1,
					"varname": "lbl_kick"
				}
			},
			{
				"box": {
					"id": "obj-gate-kick-sel",
					"maxclass": "newobj",
					"patching_rect": [
						640.0,
						1722.0,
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
					"id": "obj-gate-kick-tap",
					"maxclass": "newobj",
					"patching_rect": [
						640.0,
						1757.0,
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
					"id": "obj-gate-kick-press",
					"maxclass": "newobj",
					"patching_rect": [
						700.0,
						1792.0,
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
					"id": "obj-gate-kick-release",
					"maxclass": "message",
					"patching_rect": [
						640.0,
						1827.0,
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
					"id": "obj-gate-kick-on",
					"maxclass": "message",
					"patching_rect": [
						700.0,
						1827.0,
						120.0,
						22.0
					],
					"text": "param kick_gate 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-kick-arm",
					"maxclass": "message",
					"patching_rect": [
						840.0,
						1827.0,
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
					"id": "obj-gate-kick-count",
					"maxclass": "newobj",
					"patching_rect": [
						910.0,
						1722.0,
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
					"id": "obj-gate-kick-add",
					"maxclass": "newobj",
					"patching_rect": [
						950.0,
						1752.0,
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
					"id": "obj-gate-kick-match",
					"maxclass": "newobj",
					"patching_rect": [
						910.0,
						1782.0,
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
					"id": "obj-gate-kick-off",
					"maxclass": "message",
					"patching_rect": [
						910.0,
						1812.0,
						120.0,
						22.0
					],
					"text": "param kick_gate 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-kick-draw",
					"maxclass": "newobj",
					"patching_rect": [
						910.0,
						1692.0,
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
					"id": "obj-gate-kick-load",
					"maxclass": "newobj",
					"patching_rect": [
						840.0,
						1797.0,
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
						30.0,
						1492.0,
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
						154.0,
						96.0,
						28.0,
						28.0
					],
					"varname": "reset_button",
					"hint": "Restart from the starting angles"
				}
			},
			{
				"box": {
					"id": "obj-raw-2",
					"maxclass": "comment",
					"patching_rect": [
						30.0,
						1518.0,
						50.0,
						18.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"presentation": 1,
					"presentation_rect": [
						149.0,
						78.0,
						38.0,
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
						1552.0,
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
						1502.0,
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
						1527.0,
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
						1592.0,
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
						1592.0,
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
						1592.0,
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
						1622.0,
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
						1652.0,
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
						1652.0,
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
						1682.0,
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
						1502.0,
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
						1532.0,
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
						1562.0,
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
						1592.0,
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
						1622.0,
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
						1652.0,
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
						1682.0,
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
						1682.0,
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
						1712.0,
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
						1742.0,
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
						1742.0,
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
						1772.0,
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
						1802.0,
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
						1592.0,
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
						1572.0,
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
						1542.0,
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
					"id": "obj-raw-36",
					"maxclass": "newobj",
					"patching_rect": [
						640.0,
						1552.0,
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
					"id": "obj-raw-37",
					"maxclass": "newobj",
					"patching_rect": [
						640.0,
						1582.0,
						140.0,
						22.0
					],
					"text": "prepend param kick_salt",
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
						"obj-71",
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
						"obj-51",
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
						"obj-105",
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
						"obj-48",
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
						"obj-5",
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
						"obj-52",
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
						"obj-53",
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
						"obj-54",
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
						"obj-55",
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
						"obj-30",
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
						"obj-30",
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
						"obj-30",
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
						"obj-30",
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
						"obj-30",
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
						"obj-30",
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
						"obj-30",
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
						"obj-52",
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
						"obj-54",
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
						"obj-55",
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
						"obj-36",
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
						"obj-36",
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
						"obj-36",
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
						"obj-36",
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
						"obj-36",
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
						"obj-36",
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
						"obj-36",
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
						"obj-36",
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
						"obj-36",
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
						"obj-36",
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
						"obj-71",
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
						"obj-4",
						10
					],
					"destination": [
						"obj-gate-kick-sel",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-button",
						1
					],
					"destination": [
						"obj-gate-kick-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-button",
						0
					],
					"destination": [
						"obj-gate-kick-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-sel",
						0
					],
					"destination": [
						"obj-gate-kick-tap",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-sel",
						1
					],
					"destination": [
						"obj-gate-kick-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-sel",
						2
					],
					"destination": [
						"obj-gate-kick-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-tap",
						1
					],
					"destination": [
						"obj-gate-kick-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-tap",
						0
					],
					"destination": [
						"obj-gate-kick-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-press",
						1
					],
					"destination": [
						"obj-gate-kick-arm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-arm",
						0
					],
					"destination": [
						"obj-gate-kick-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-press",
						0
					],
					"destination": [
						"obj-gate-kick-on",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-release",
						0
					],
					"destination": [
						"obj-gate-kick-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-draw",
						0
					],
					"destination": [
						"obj-gate-kick-count",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-count",
						0
					],
					"destination": [
						"obj-gate-kick-add",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-add",
						0
					],
					"destination": [
						"obj-gate-kick-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-count",
						0
					],
					"destination": [
						"obj-gate-kick-match",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-match",
						0
					],
					"destination": [
						"obj-gate-kick-off",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-load",
						0
					],
					"destination": [
						"obj-gate-kick-arm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-kick-on",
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
						"obj-gate-kick-off",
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
						9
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
						"obj-raw-7",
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
						"obj-raw-14",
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
						"obj-raw-32",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-raw-29",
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
						"obj-gate-kick-press",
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
						"obj-raw-37",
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
			"obj-44": [
				"kick_amt",
				"kick_amt",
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