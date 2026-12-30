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
					"comment": "table A (texture: x = one cycle, y = frames) / control",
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
					"comment": "waveform (0..1)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3060.0,
						692.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "inverted waveform (1 - outlet 1)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3130.0,
						692.0,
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
					"numoutlets": 22,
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
						2427.0,
						22.0
					],
					"text": "route wt_mode tbl_pol freq rotation position blend harmonics fm pm pwm phase speed table_w table_h sync_lock sync_invert time phase_mode rate rate_gain leak reset"
				}
			},
			{
				"box": {
					"id": "obj-85",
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
									"code": "// codebox_hold.gen -- f_wavetable Accumulate: the loop break and one-frame delay of the phase state (the f_vf_erode /\n// f_vf_lbm hold idiom). An identity pass over the state: W x H float32 at the render size, R the phase, A the load flag\n// (see codebox_step.gen). Inlets (outer order): first = the frame bang and the `dim W H` message (hot; unused in the code),\n// second = the state from the step stage (cold). The step stage is triggered by this stage's output, so the loop advances\n// once per frame. Not benched on its own (an identity); the live module bench covers it.\nout1 = nearest(in2, norm);\n",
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
						3060.0,
						450.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_wavetable_hold @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_wavetable_hold"
				}
			},
			{
				"box": {
					"id": "obj-86",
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
									"code": "// codebox_step.gen -- f_wavetable Accumulate: one step of the per-pixel phase accumulator (spec User Story 9, FR-013 to\n// FR-016; tasks Phase 6, D1 to D8). Mirror: tests/modules/wavetable/wavetable_mirror.accumulate_step.\n//\n// State: W x H float32 at the render size. R = the phase in [0, 1). A = the load flag 2 * loaded + the reset gate as last\n// seen (the f_vf_erode idiom): a texture nothing has written reads (0, 0, 0, 1), which decodes as not loaded, gate seen 1.\n// Inlets (outer order): first = the held state (hot, from the hold stage), second = the FM texture, the rate input (cold;\n// unconnected reads black = 0 = no rate input).\n//   seed  = phase wrapped to [0, 1)   (the `phase` value AS READ, not minus phase as in Stateless; Matt 2026-11-26)\n//   reseed frame (never loaded, the press press of reset_gate, or phase_mode 0 = Stateless, D7): the phase IS the seed, no\n//     integration that frame.\n//   otherwise  pc1 = pc + rate + rate_gain * in_fm ;  pc2 = pc1 + leak * wrapdiff(seed - pc1) ;  pc = fract(pc2)\n//   wrapdiff(d) = d - floor(d + 0.5): the shortest signed way round the cycle, in [-0.5, 0.5)\n// Non-finite (NaN, infinite or |x| >= 1e30) state reads as the seed, a non-finite rate texel as 0, a non-finite result as\n// the seed (FR-016). Frame-based: rate is in cycles per frame.\n// The phase variable is `pc`, not `phi`: phi is a predefined GenExpr constant (the golden ratio) and assigning to it fails to\n// compile (the first live load, 2026-11-26). Compile hazards avoided (skills/jit-gen-codebox): no type declarations, components read inline on the call, no unary minus\n// before a parenthesis.\nParam rate(0.01);\nParam rate_gain(0.05);\nParam leak(0.02);\nParam phase(0);\nParam reset_gate(0);\nParam phase_mode(0);\n\nseed = phase - floor(phase);\npc = nearest(in1, norm).x;\nfg = nearest(in1, norm).w;\nfg = switch(abs(fg) < 1e30, fg, 0);\nfg = clamp(floor(fg + 0.5), 0, 3);\nloaded = step(1.5, fg);\nprevg = fg - 2 * loaded;\ngate = step(0.5, reset_gate);\npress = gate * (1 - prevg);\nreseed = max(max(1 - loaded, press), 1 - step(0.5, phase_mode));\n\npc = switch(abs(pc) < 1e30, pc, seed);\nrin = sample(in2, norm).x;\nrin = switch(abs(rin) < 1e30, rin, 0);\npc1 = pc + rate + rate_gain * rin;\nd = seed - pc1;\nwd = d - floor(d + 0.5);\npc2 = pc1 + leak * wd;\nstepped = pc2 - floor(pc2);\nstepped = switch(abs(stepped) < 1e30, stepped, seed);\nnewp = switch(reseed > 0.5, seed, stepped);\n\nout1 = vec(newp, 0, 0, 2 + gate);\n",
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
						3060.0,
						510.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_wavetable_step @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_wavetable_step"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 7,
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
									"id": "gen-obj-13",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										254.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 5"
								}
							},
							{
								"box": {
									"id": "gen-obj-14",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										312.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 6"
								}
							},
							{
								"box": {
									"id": "gen-obj-15",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										370.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 7"
								}
							},
							{
								"box": {
									"code": "// codebox_wavetable.gen -- f_wavetable: a waveform read from a texture (x = one cycle, y = frames), Wavetable and Additive.\n// Mirror: tests/modules/wavetable/wavetable_mirror.py (phase_field, pwm_warp, read_wave, read_additive, builtin_table,\n// wavetable). Bench: tests/modules/wavetable/bench_wavetable.py. Spec: .specify/f_wavetable/{spec,plan,tasks}.md.\n//\n// Inlets (codebox): first = table A (vs_inState; src_mode 0 = nothing patched, the built-in table is drawn instead), second =\n// table B (b_on = connected), third = position modulation, fourth = FM, fifth = PM, sixth = PWM. An unconnected modulation\n// inlet reads black = 0 = no modulation. Seventh (Accumulate, T083): the phase state from the step stage (R = phase), wired\n// inside the module and always connected; phase_mode 0 (Stateless) ignores it, so the Stateless read is as before.\n// A codebox cannot read a texture's size (references/sampling.md), so the table size is the Params table_w / table_h.\n// Formulas (tasks.md \"Formulas\", G9 to G13 confirmed by Matt 2026-11-25):\n//   p  = fract(x * freq * (1 + fm * in_fm) + pm * in_pm - phase + time_clk)     x = rotated, aspect-correct stripe axis\n//   w  = clamp(0.5 + pwm * in_pwm, 0.02, 0.98);  pp = warped p (identity at pwm 0)\n//   read: u = pp * W - 0.5, two nearest() taps at texel centers, wrapped; rows floor / ceil of clamp(pos) * (H - 1)\n//   Additive: a_k = max(texel k - 1, 0), s = sum a_k sin(2 pi k pp) / max(sum a_k, 1e-6); v = 0.5 + 0.5 s\n//   bipolar table: v = 0.5 + 0.5 v;  out0 = clamp(v, 0, 1), non-finite -> 0;  out1 = 1 - out0\n// Built-in table (nothing patched): four frames sine, triangle, saw, pulse scanned by position; Additive with no table uses\n// the amplitudes 1 / k (a saw spectrum).\n// bypass_gate = 1: first outlet black, second white, alpha 1 (a generator has no source to pass through).\n// Compile hazards avoided (skills/jit-gen-codebox): no type declarations, components read inline on the call, functions\n// before everything with Params passed as arguments, accumulators declared before loops, no unary minus before a parenthesis.\n\nrdw1(pp, w, h, pos) {\n  u = pp * w - 0.5;\n  fl = floor(u);\n  tx = u - fl;\n  i0 = fl - w * floor(fl / w);\n  i1 = i0 + 1.0;\n  x0 = (i0 + 0.5) / w;\n  x1 = (i1 + 0.5) / w;\n  r = clamp(pos, 0.0, 1.0) * (h - 1.0);\n  j0 = floor(r);\n  ty = r - j0;\n  j1 = min(j0 + 1.0, h - 1.0);\n  y0 = (j0 + 0.5) / h;\n  y1 = (j1 + 0.5) / h;\n  a0 = nearest(in1, vec(x0, y0)).x * (1.0 - tx) + nearest(in1, vec(x1, y0)).x * tx;\n  a1 = nearest(in1, vec(x0, y1)).x * (1.0 - tx) + nearest(in1, vec(x1, y1)).x * tx;\n  return a0 * (1.0 - ty) + a1 * ty;\n}\n\nrdw2(pp, w, h, pos) {\n  u = pp * w - 0.5;\n  fl = floor(u);\n  tx = u - fl;\n  i0 = fl - w * floor(fl / w);\n  i1 = i0 + 1.0;\n  x0 = (i0 + 0.5) / w;\n  x1 = (i1 + 0.5) / w;\n  r = clamp(pos, 0.0, 1.0) * (h - 1.0);\n  j0 = floor(r);\n  ty = r - j0;\n  j1 = min(j0 + 1.0, h - 1.0);\n  y0 = (j0 + 0.5) / h;\n  y1 = (j1 + 0.5) / h;\n  a0 = nearest(in2, vec(x0, y0)).x * (1.0 - tx) + nearest(in2, vec(x1, y0)).x * tx;\n  a1 = nearest(in2, vec(x0, y1)).x * (1.0 - tx) + nearest(in2, vec(x1, y1)).x * tx;\n  return a0 * (1.0 - ty) + a1 * ty;\n}\n\nrda1(pp, w, h, pos, nh) {\n  r = clamp(pos, 0.0, 1.0) * (h - 1.0);\n  j0 = floor(r);\n  ty = r - j0;\n  j1 = min(j0 + 1.0, h - 1.0);\n  y0 = (j0 + 0.5) / h;\n  y1 = (j1 + 0.5) / h;\n  acc = 0.0;\n  asum = 0.0;\n  for (k = 1; k <= nh; k += 1) {\n    xk = (k - 0.5) / w;\n    ak = max(nearest(in1, vec(xk, y0)).x * (1.0 - ty) + nearest(in1, vec(xk, y1)).x * ty, 0.0);\n    ak = ak * step(k, w);\n    acc = acc + ak * sin(twopi * k * pp);\n    asum = asum + ak;\n  }\n  return 0.5 + 0.5 * acc / max(asum, 0.000001);\n}\n\nrda2(pp, w, h, pos, nh) {\n  r = clamp(pos, 0.0, 1.0) * (h - 1.0);\n  j0 = floor(r);\n  ty = r - j0;\n  j1 = min(j0 + 1.0, h - 1.0);\n  y0 = (j0 + 0.5) / h;\n  y1 = (j1 + 0.5) / h;\n  acc = 0.0;\n  asum = 0.0;\n  for (k = 1; k <= nh; k += 1) {\n    xk = (k - 0.5) / w;\n    ak = max(nearest(in2, vec(xk, y0)).x * (1.0 - ty) + nearest(in2, vec(xk, y1)).x * ty, 0.0);\n    ak = ak * step(k, w);\n    acc = acc + ak * sin(twopi * k * pp);\n    asum = asum + ak;\n  }\n  return 0.5 + 0.5 * acc / max(asum, 0.000001);\n}\n\n// built-in table: frames sine, triangle, saw, pulse, linear in position\nrdbi(pp, pos) {\n  r = clamp(pos, 0.0, 1.0) * 3.0;\n  j0 = floor(r);\n  ty = r - j0;\n  f0 = 0.5 + 0.5 * sin(twopi * pp);\n  f1 = 1.0 - 2.0 * abs(pp - 0.5);\n  f2 = pp;\n  f3 = step(pp, 0.4999999);\n  va = mix(f0, f1, step(0.5, j0)) ;\n  va = mix(va, f2, step(1.5, j0));\n  va = mix(va, f3, step(2.5, j0));\n  j1 = min(j0 + 1.0, 3.0);\n  vb = mix(f0, f1, step(0.5, j1));\n  vb = mix(vb, f2, step(1.5, j1));\n  vb = mix(vb, f3, step(2.5, j1));\n  return va * (1.0 - ty) + vb * ty;\n}\n\n// built-in additive: amplitudes 1 / k\nrdbia(pp, nh) {\n  acc = 0.0;\n  asum = 0.0;\n  for (k = 1; k <= nh; k += 1) {\n    ak = 1.0 / k;\n    acc = acc + ak * sin(twopi * k * pp);\n    asum = asum + ak;\n  }\n  return 0.5 + 0.5 * acc / max(asum, 0.000001);\n}\n\nParam wt_mode(0);\nParam phase_mode(0);\nParam freq(6);\nParam fm(0);\nParam pm(0);\nParam pwm(0);\nParam phase(0);\nParam rotation(0);\nParam frame_pos(0);\nParam tbl_blend(0);\nParam harmonics(16);\nParam tbl_pol(0);\nParam table_w(128);\nParam table_h(1);\nParam time_clk(0);\nParam src_mode(0);\nParam b_on(0);\nParam bypass_gate(0);\nParam width(640.0);\nParam height(480.0);\n\nasp = width / height;\nux = norm.x * max(asp, 1.0);\nvy = norm.y * max(1.0 / asp, 1.0);\nrr = rotation * 0.017453292519943295;\nxr = ux * cos(rr) + vy * sin(rr);\n\nin_pos = sample(in3, norm).x;\nin_fm = sample(in4, norm).x;\nin_pm = sample(in5, norm).x;\nin_pwm = sample(in6, norm).x;\n\npa = xr * freq * (1.0 + fm * in_fm) + pm * in_pm - phase + time_clk;\nsp = nearest(in7, norm).x;\npa = switch(phase_mode < 0.5, pa, sp + pm * in_pm);\np = pa - floor(pa);\nkw = clamp(0.5 + pwm * in_pwm, 0.02, 0.98);\npp = mix(0.5 * p / kw, 0.5 + 0.5 * (p - kw) / (1.0 - kw), step(kw, p));\npe = clamp(frame_pos + in_pos, 0.0, 1.0);\n// bypassed: no harmonics, so the loops run zero times (the sums fall to 0.5 and the bypass mix hides them)\nnh = floor(clamp(harmonics, 1.0, 64.0)) * (1.0 - step(0.5, bypass_gate));\ntw = max(floor(table_w), 1.0);\nth = max(floor(table_h), 1.0);\n\nvA = rdw1(pp, tw, th, pe);\nvAa = rda1(pp, tw, th, pe, nh);\nvB = rdw2(pp, tw, th, pe);\nvBa = rda2(pp, tw, th, pe, nh);\nvI = rdbi(pp, pe);\nvIa = rdbia(pp, nh);\n\nvA = mix(vA, vAa, step(0.5, wt_mode));\nvB = mix(vB, vBa, step(0.5, wt_mode));\nvI = mix(vI, vIa, step(0.5, wt_mode));\n\nvt = mix(vI, vA, step(0.5, src_mode));\nvt = mix(vt, mix(vt, vB, tbl_blend), step(0.5, b_on) * step(0.5, src_mode));\nvt = mix(vt, 0.5 + 0.5 * vt, step(0.5, tbl_pol) * step(0.5, src_mode));\nif (!(abs(vt) < 1000000.0)) {\n  vt = 0.0;\n}\no0 = clamp(vt, 0.0, 1.0);\no0 = mix(o0, 0.0, bypass_gate);\no1 = mix(1.0 - o0, 1.0, bypass_gate);\n\nout1 = vec(o0, o0, o0, 1.0);\nout2 = vec(o1, o1, o1, 1.0);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 7,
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
										"gen-obj-2",
										4
									],
									"source": [
										"gen-obj-13",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										5
									],
									"source": [
										"gen-obj-14",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										6
									],
									"source": [
										"gen-obj-15",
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
						3060.0,
						620.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_wavetable_pix @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_wavetable_pix"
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
						3766.699665923862,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "wavetable_autopattr"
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
						3546.699665923862,
						260.0,
						227.0,
						284.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						227.0,
						297.0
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
						3766.699665923862,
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
					"text": "Wavetable"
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
						3766.699665923862,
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
						3766.699665923862,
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
						145.0,
						22.0
					],
					"text": "prepend param src_mode"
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
						130.0,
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
					"comment": "table B (optional; crossfaded in by blend)",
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
					"comment": "position modulation (optional; added to position, 0..1)",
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
					"comment": "FM (optional; Stateless: frequency scaled by 1 + fm * input. Accumulate: the per-pixel rate input)",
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
					"id": "obj-109",
					"maxclass": "inlet",
					"comment": "PM (optional; phase shifted by pm * input)",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						770.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-110",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						770.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-112",
					"maxclass": "inlet",
					"comment": "PWM (optional; warps the cycle: a pulse-width skew)",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						940.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-113",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						940.0,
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
					"text": "prepend param b_on"
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Wavetable: the table row is the waveform. Additive: texel k of the row is the amplitude of harmonic k",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::wt_mode",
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
								"Wavetable",
								"Additive"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "wt_mode",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "wt_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "wt_mode"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "wt_mode",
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
					"text": "Mode",
					"textjustification": 0,
					"varname": "lbl_wt_mode"
				}
			},
			{
				"box": {
					"id": "obj-23",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Unipolar: table values 0..1 as given. Bipolar: -1..1 mapped to 0..1. Applies to a patched table, not the built-in one",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::tbl_pol",
					"parameter_enable": 1,
					"patching_rect": [
						140.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						42.0,
						41.0,
						76.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Unipolar",
								"Bipolar"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "tbl_pol",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "tbl_pol",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "tbl_pol"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "tbl_pol",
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
						6.0,
						39.0,
						36.0,
						18.0
					],
					"text": "Table",
					"textjustification": 0,
					"varname": "lbl_tbl_pol"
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
					"hint": "Cycles across the frame height (aspect-correct stripes)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::freq",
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
						98.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								6.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "freq",
							"parameter_mmax": 40.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "freq",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "freq"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "freq",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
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
						-5.5,
						80.0,
						50.0,
						18.0
					],
					"text": "Freq",
					"textjustification": 1,
					"varname": "lbl_freq"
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
					"hint": "Rotates the stripes (degrees)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::rotation",
					"parameter_enable": 1,
					"patching_rect": [
						376.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						98.0,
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
							"parameter_longname": "rotation",
							"parameter_mmax": 360.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "rotation",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "rotation"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "rotation",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						940.0,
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
						31.5,
						80.0,
						50.0,
						18.0
					],
					"text": "Rot",
					"textjustification": 1,
					"varname": "lbl_rotation"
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
					"hint": "Frame scan: 0 is the first row of the table, 1 the last, linear between. Clamps. The position inlet adds to it",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::frame_pos",
					"parameter_enable": 1,
					"patching_rect": [
						486.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						98.0,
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
							"parameter_longname": "frame_pos",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "frame_pos",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "frame_pos"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "frame_pos",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1090.0,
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
						68.5,
						80.0,
						50.0,
						18.0
					],
					"text": "Pos",
					"textjustification": 1,
					"varname": "lbl_frame_pos"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "0 is table A, 1 is table B. No effect without a table on the second inlet",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::tbl_blend",
					"parameter_enable": 1,
					"patching_rect": [
						588.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						183.0,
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
							"parameter_longname": "tbl_blend",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "tbl_blend",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "tbl_blend"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "tbl_blend",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1240.0,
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
						-5.5,
						155.0,
						50.0,
						18.0
					],
					"text": "Blend",
					"textjustification": 1,
					"varname": "lbl_tbl_blend"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Additive: how many harmonics are summed (the sum is normalized, so the wave stays 0..1)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::harmonics",
					"parameter_enable": 1,
					"patching_rect": [
						698.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						183.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								16.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "harmonics",
							"parameter_mmax": 64.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "harmonics",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "harmonics"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "harmonics",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1390.0,
						580.0,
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
						31.5,
						155.0,
						50.0,
						18.0
					],
					"text": "Harm",
					"textjustification": 1,
					"varname": "lbl_harmonics"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "FM depth: frequency times 1 + fm * the FM inlet",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::fm",
					"parameter_enable": 1,
					"patching_rect": [
						816.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						98.0,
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
							"parameter_longname": "fm",
							"parameter_mmax": 5.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "fm",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "fm"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "fm",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1540.0,
						580.0,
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
						105.5,
						80.0,
						50.0,
						18.0
					],
					"text": "FM",
					"textjustification": 1,
					"varname": "lbl_fm"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "PM depth: phase shifted by pm * the PM inlet, in cycles",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::pm",
					"parameter_enable": 1,
					"patching_rect": [
						926.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						154.0,
						98.0,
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
							"parameter_longname": "pm",
							"parameter_mmax": 5.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "pm",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "pm"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "pm",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1690.0,
						580.0,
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
						142.5,
						80.0,
						50.0,
						18.0
					],
					"text": "PM",
					"textjustification": 1,
					"varname": "lbl_pm"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "PWM depth: pulse-width skew of the cycle by pwm * the PWM inlet; 0 is the plain read",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::pwm",
					"parameter_enable": 1,
					"patching_rect": [
						1036.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						191.0,
						98.0,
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
							"parameter_longname": "pwm",
							"parameter_mmax": 1.0,
							"parameter_mmin": -1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "pwm",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "pwm"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "pwm",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1840.0,
						580.0,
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
						179.5,
						80.0,
						50.0,
						18.0
					],
					"text": "PWM",
					"textjustification": 1,
					"varname": "lbl_pwm"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Stateless: phase offset in cycles. Accumulate: the starting phase every pixel resets and leaks to (read as given)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::phase",
					"parameter_enable": 1,
					"patching_rect": [
						1138.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						183.0,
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
							"parameter_longname": "phase",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "phase",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "phase"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "phase",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1990.0,
						580.0,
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
					"attr": "phase",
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
					"id": "obj-52",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1135.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						68.5,
						155.0,
						50.0,
						18.0
					],
					"text": "Phase",
					"textjustification": 1,
					"varname": "lbl_phase"
				}
			},
			{
				"box": {
					"id": "obj-53",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Animation speed through vs_newTime (global time times speed, wrapped), either direction. 0 freezes. trig_res resets it",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1248.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						183.0,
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
							"parameter_longname": "speed",
							"parameter_mmax": 10.0,
							"parameter_mmin": -10.0,
							"parameter_modmode": 3,
							"parameter_shortname": "speed",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "speed"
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
						1245.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						105.5,
						155.0,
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
					"id": "obj-56",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Width of the table texture in texels (a codebox cannot read it). 128 is an f_util_profile row",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::table_w",
					"parameter_enable": 1,
					"patching_rect": [
						1358.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						154.0,
						183.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								128.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "table_w",
							"parameter_mmax": 4096.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "table_w",
							"parameter_type": 0,
							"parameter_unitstyle": 0
						}
					},
					"varname": "table_w"
				}
			},
			{
				"box": {
					"id": "obj-57",
					"maxclass": "attrui",
					"attr": "table_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2140.0,
						580.0,
						140.0,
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
						1355.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						142.5,
						155.0,
						50.0,
						18.0
					],
					"text": "Tbl W",
					"textjustification": 1,
					"varname": "lbl_table_w"
				}
			},
			{
				"box": {
					"id": "obj-59",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Height of the table texture in texels (the number of frames)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_pix::table_h",
					"parameter_enable": 1,
					"patching_rect": [
						1468.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						191.0,
						183.0,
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
							"parameter_longname": "table_h",
							"parameter_mmax": 4096.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "table_h",
							"parameter_type": 0,
							"parameter_unitstyle": 0
						}
					},
					"varname": "table_h"
				}
			},
			{
				"box": {
					"id": "obj-60",
					"maxclass": "attrui",
					"attr": "table_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2290.0,
						580.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-61",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1465.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						179.5,
						155.0,
						50.0,
						18.0
					],
					"text": "Tbl H",
					"textjustification": 1,
					"varname": "lbl_table_h"
				}
			},
			{
				"box": {
					"id": "obj-71",
					"maxclass": "live.text",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"hint": "Stateless: the phase is the stripe ramp plus time (Freq, Rot, Speed). Accumulate: every pixel keeps its own phase; the FM inlet is its rate (Rate, Gain, Leak, Reset) and the Phase number is the starting phase. Switching to Accumulate starts from the flat seed",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"param_connect": "#0_wavetable_pix::phase_mode",
					"parameter_enable": 1,
					"patching_rect": [
						1896.0,
						250.0,
						68.0,
						17.0
					],
					"presentation": 1,
					"presentation_rect": [
						42.0,
						61.0,
						89.0,
						16.0
					],
					"text": "Stateless",
					"texton": "Accumulate",
					"saved_attribute_attributes": {
						"bgoncolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_enum": [
								"Stateless",
								"Accumulate"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "phase_mode",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "phase_mode",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "phase_mode",
					"activebgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"activebgoncolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextoncolor": [
						0.8,
						0.8,
						0.8,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "obj-72",
					"maxclass": "attrui",
					"attr": "phase_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2440.0,
						580.0,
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
					"attr": "phase_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						470.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-74",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Accumulate only: phase added to every pixel each frame, in cycles per frame (60 fps assumed). 0.01 is about 0.6 cycles per second. PROVISIONAL",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_step::rate",
					"parameter_enable": 1,
					"patching_rect": [
						2018.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						229.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.01
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rate",
							"parameter_mmax": 0.1,
							"parameter_mmin": -0.1,
							"parameter_modmode": 3,
							"parameter_shortname": "rate",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "rate"
				}
			},
			{
				"box": {
					"id": "obj-75",
					"maxclass": "attrui",
					"attr": "rate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						470.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-76",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2015.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-5.5,
						201.0,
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
					"id": "obj-77",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Accumulate only: how much the FM texture adds to the rate, in cycles per frame at full white. Negative runs the other way. PROVISIONAL",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_step::rate_gain",
					"parameter_enable": 1,
					"patching_rect": [
						2128.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						229.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.05
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rate_gain",
							"parameter_mmax": 0.1,
							"parameter_mmin": -0.1,
							"parameter_modmode": 3,
							"parameter_shortname": "rate_gain",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "rate_gain"
				}
			},
			{
				"box": {
					"id": "obj-78",
					"maxclass": "attrui",
					"attr": "rate_gain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						470.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-79",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2125.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						31.5,
						201.0,
						50.0,
						18.0
					],
					"text": "R.gain",
					"textjustification": 1,
					"varname": "lbl_rate_gain"
				}
			},
			{
				"box": {
					"id": "obj-80",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Accumulate only: how fast each pixel's phase relaxes to the starting phase, the short way round the cycle. 0 never; 1 snaps back each frame. About 1 / Leak frames to fade. PROVISIONAL",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_wavetable_step::leak",
					"parameter_enable": 1,
					"patching_rect": [
						2238.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						229.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.02
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "leak",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "leak",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "leak"
				}
			},
			{
				"box": {
					"id": "obj-81",
					"maxclass": "attrui",
					"attr": "leak",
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
					"id": "obj-82",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2235.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						68.5,
						201.0,
						50.0,
						18.0
					],
					"text": "Leak",
					"textjustification": 1,
					"varname": "lbl_leak"
				}
			},
			{
				"box": {
					"id": "obj-83",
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
						3766.699665923862,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						205.0,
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
					"id": "obj-84",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						3766.699665923862,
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
						972.0,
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
						972.0,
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
						1002.0,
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
						972.0,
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
						1002.0,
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
						480.0,
						1032.0,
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
						610.0,
						1032.0,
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
					"id": "obj-gate-reset-face",
					"maxclass": "panel",
					"patching_rect": [
						30.0,
						972.0,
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
						265.0,
						24.0,
						24.0
					],
					"varname": "reset_face"
				}
			},
			{
				"box": {
					"id": "obj-gate-reset-button",
					"maxclass": "ubutton",
					"patching_rect": [
						30.0,
						972.0,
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
						265.0,
						24.0,
						24.0
					],
					"varname": "reset_button",
					"hint": "Accumulate only: put every pixel back on the starting phase. Holding does not reset again"
				}
			},
			{
				"box": {
					"id": "obj-gate-reset-outline",
					"maxclass": "panel",
					"patching_rect": [
						30.0,
						972.0,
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
						265.0,
						24.0,
						24.0
					],
					"varname": "reset_outline"
				}
			},
			{
				"box": {
					"id": "obj-gate-reset-label",
					"maxclass": "comment",
					"patching_rect": [
						30.0,
						998.0,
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
						247.0,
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
					"id": "obj-gate-reset-sel",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1202.0,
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
					"id": "obj-gate-reset-tap",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1237.0,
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
					"id": "obj-gate-reset-press",
					"maxclass": "newobj",
					"patching_rect": [
						90.0,
						1272.0,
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
					"id": "obj-gate-reset-release",
					"maxclass": "message",
					"patching_rect": [
						30.0,
						1307.0,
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
					"id": "obj-gate-reset-on",
					"maxclass": "message",
					"patching_rect": [
						90.0,
						1307.0,
						120.0,
						22.0
					],
					"text": "param reset_gate 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-reset-arm",
					"maxclass": "message",
					"patching_rect": [
						230.0,
						1307.0,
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
					"id": "obj-gate-reset-count",
					"maxclass": "newobj",
					"patching_rect": [
						300.0,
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
					"id": "obj-gate-reset-add",
					"maxclass": "newobj",
					"patching_rect": [
						340.0,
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
					"id": "obj-gate-reset-match",
					"maxclass": "newobj",
					"patching_rect": [
						300.0,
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
					"id": "obj-gate-reset-off",
					"maxclass": "message",
					"patching_rect": [
						300.0,
						1292.0,
						120.0,
						22.0
					],
					"text": "param reset_gate 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-gate-reset-draw",
					"maxclass": "newobj",
					"patching_rect": [
						300.0,
						1172.0,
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
					"id": "obj-gate-reset-load",
					"maxclass": "newobj",
					"patching_rect": [
						230.0,
						1277.0,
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
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						972.0,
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
					"id": "obj-raw-2",
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						1012.0,
						60.0,
						22.0
					],
					"text": "loadbang",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-3",
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						1052.0,
						30.0,
						22.0
					],
					"text": "1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-4",
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						1092.0,
						80.0,
						22.0
					],
					"text": "vs_newTime",
					"numinlets": 3,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-5",
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						1132.0,
						70.0,
						22.0
					],
					"text": "zl slice 1",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-6",
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						1172.0,
						140.0,
						22.0
					],
					"text": "prepend param time_clk",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-7",
					"maxclass": "newobj",
					"patching_rect": [
						700.0,
						1012.0,
						100.0,
						22.0
					],
					"text": "expr 45. * $f1",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-8",
					"maxclass": "newobj",
					"patching_rect": [
						700.0,
						1092.0,
						80.0,
						22.0
					],
					"text": "vs_oldTime",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-menulabel-phase_mode",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						50.0,
						782.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						59.0,
						36.0,
						18.0
					],
					"text": "Phase",
					"textjustification": 0,
					"varname": "lbl_phase_mode"
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"freq",
						"line_count",
						0.0,
						40.0,
						5.5,
						0.0,
						"rotation",
						"hatch_angle",
						0.0,
						360.0,
						42.5,
						0.0,
						"frame_pos",
						"a_to_b",
						0.0,
						1.0,
						79.5,
						0.0,
						"fm",
						"freq_mod",
						0.0,
						5.0,
						116.5,
						0.0,
						"pm",
						"wave_shift",
						0.0,
						5.0,
						153.5,
						0.0,
						"pwm",
						"pulse_width",
						-1.0,
						1.0,
						190.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						400.0,
						1352.0,
						227.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						141.0,
						227.0,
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
						"tbl_blend",
						"a_to_b",
						0.0,
						1.0,
						9.0,
						0.0,
						"harmonics",
						"octaves",
						1.0,
						64.0,
						46.0,
						0.0,
						"phase",
						"wave_shift",
						0.0,
						1.0,
						83.0,
						0.0,
						"speed",
						"speed_arrow",
						-10.0,
						10.0,
						120.0,
						0.0,
						"table_w",
						"cell_count",
						1,
						4096,
						157.0,
						0.0,
						"table_h",
						"cell_count",
						1,
						4096,
						194.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						400.0,
						1372.0,
						227.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						170.0,
						227.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-2",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"rate",
						"speed_arrow",
						-0.1,
						0.1,
						9.0,
						0.0,
						"rate_gain",
						"gain_bar",
						-0.1,
						0.1,
						46.0,
						0.0,
						"leak",
						"fade_tail",
						0.0,
						1.0,
						83.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_2",
					"patching_rect": [
						400.0,
						1392.0,
						227.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						216.0,
						227.0,
						12.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						184.0,
						84.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_b_on",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						154.0,
						60.0,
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
						3766.699665923862,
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
					"text": "s #0_wt_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_tbl_pol",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						140.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_freq",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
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
					"text": "s #0_rotation",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						376.5,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_frame_pos",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						486.5,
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
					"text": "s #0_tbl_blend",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						588.0,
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
					"text": "s #0_harmonics",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_fm",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						816.5,
						310.0,
						50.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_pm",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						926.5,
						310.0,
						50.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_pwm",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1036.5,
						310.0,
						54.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_phase",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1138.0,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_table_w",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1358.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_table_h",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1468.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_phase_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1896.0,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_rate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2018.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_rate_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2128.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_leak",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2238.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_width",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						480.0,
						1066.0,
						66.0,
						22.0
					],
					"id": "rt-s21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_height",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						610.0,
						1066.0,
						72.0,
						22.0
					],
					"id": "rt-s22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reset_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						90.0,
						1341.0,
						96.0,
						22.0
					],
					"id": "rt-s23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reset_gate_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						1326.0,
						108.0,
						22.0
					],
					"id": "rt-s24"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_time_clk",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						1206.0,
						84.0,
						22.0
					],
					"id": "rt-s25"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_rate",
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
					"text": "r #0_rate_gain",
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
					"text": "r #0_leak",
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
					"text": "r #0_phase",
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
					"text": "r #0_phase_mode",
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
					"text": "r #0_reset_gate",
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
					"text": "r #0_reset_gate_2",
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
					"text": "r #0_src_mode",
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
					"id": "rt-r8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_b_on",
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
						340.0,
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
					"text": "r #0_wt_mode",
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
					"id": "rt-r11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_tbl_pol",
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
					"id": "rt-r12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_freq",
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
					"id": "rt-r13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_rotation",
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
					"id": "rt-r14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_frame_pos",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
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
					"text": "r #0_tbl_blend",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						552.0,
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
					"text": "r #0_harmonics",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						552.0,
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
					"text": "r #0_fm",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1540.0,
						552.0,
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
					"text": "r #0_pm",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1690.0,
						552.0,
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
					"text": "r #0_pwm",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1840.0,
						552.0,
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
					"text": "r #0_phase",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1990.0,
						552.0,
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
					"text": "r #0_table_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2140.0,
						552.0,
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
					"text": "r #0_table_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2290.0,
						552.0,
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
					"text": "r #0_phase_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2440.0,
						552.0,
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
					"text": "r #0_width",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2590.0,
						552.0,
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
					"text": "r #0_height",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2740.0,
						552.0,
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
					"text": "r #0_time_clk",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2890.0,
						552.0,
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
						"obj-5",
						0
					],
					"midpoints": [
						39.5,
						148.0,
						28.0,
						148.0,
						28.0,
						614.0,
						3069.5,
						614.0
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
						"obj-20a",
						0
					],
					"destination": [
						"obj-85",
						0
					],
					"midpoints": [
						139.5,
						148.0,
						23.0,
						148.0,
						23.0,
						444.0,
						3069.5,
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
						"obj-5",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						614.0,
						3101.0,
						614.0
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
						"obj-5",
						2
					],
					"midpoints": [
						439.5,
						98.0,
						13.0,
						98.0,
						13.0,
						614.0,
						3132.5,
						614.0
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
						"obj-5",
						3
					],
					"midpoints": [
						609.5,
						98.0,
						8.0,
						98.0,
						8.0,
						614.0,
						3164.0,
						614.0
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
						"obj-86",
						1
					],
					"midpoints": [
						609.5,
						98.0,
						28.0,
						98.0,
						28.0,
						504.0,
						3266.5,
						504.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-109",
						0
					],
					"destination": [
						"obj-110",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-110",
						0
					],
					"destination": [
						"obj-5",
						4
					],
					"midpoints": [
						779.5,
						98.0,
						23.0,
						98.0,
						23.0,
						614.0,
						3195.5,
						614.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-112",
						0
					],
					"destination": [
						"obj-113",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-113",
						0
					],
					"destination": [
						"obj-5",
						5
					],
					"midpoints": [
						949.5,
						98.0,
						18.0,
						98.0,
						18.0,
						614.0,
						3227.0,
						614.0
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
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-85",
						0
					],
					"destination": [
						"obj-86",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-86",
						0
					],
					"destination": [
						"obj-85",
						1
					],
					"midpoints": [
						3069.5,
						538.0,
						3292.0,
						538.0,
						3292.0,
						444.0,
						3266.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-86",
						0
					],
					"destination": [
						"obj-5",
						6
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
						"obj-4",
						13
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
						"obj-4",
						17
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
						"obj-4",
						18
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
						"obj-4",
						19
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
						"obj-4",
						20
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
						1000.0,
						13.0,
						1000.0,
						13.0,
						614.0,
						3069.5,
						614.0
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
						"obj-85",
						0
					],
					"midpoints": [
						489.5,
						1000.0,
						8.0,
						1000.0,
						8.0,
						444.0,
						3069.5,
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
						"obj-86",
						0
					],
					"midpoints": [
						489.5,
						1000.0,
						28.0,
						1000.0,
						28.0,
						504.0,
						3069.5,
						504.0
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
						"obj-4",
						21
					],
					"destination": [
						"obj-gate-reset-sel",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-button",
						1
					],
					"destination": [
						"obj-gate-reset-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-button",
						0
					],
					"destination": [
						"obj-gate-reset-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-sel",
						0
					],
					"destination": [
						"obj-gate-reset-tap",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-sel",
						1
					],
					"destination": [
						"obj-gate-reset-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-sel",
						2
					],
					"destination": [
						"obj-gate-reset-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-tap",
						1
					],
					"destination": [
						"obj-gate-reset-press",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-tap",
						0
					],
					"destination": [
						"obj-gate-reset-release",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-press",
						1
					],
					"destination": [
						"obj-gate-reset-arm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-arm",
						0
					],
					"destination": [
						"obj-gate-reset-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-press",
						0
					],
					"destination": [
						"obj-gate-reset-on",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-release",
						0
					],
					"destination": [
						"obj-gate-reset-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-draw",
						0
					],
					"destination": [
						"obj-gate-reset-count",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-count",
						0
					],
					"destination": [
						"obj-gate-reset-add",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-add",
						0
					],
					"destination": [
						"obj-gate-reset-count",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-count",
						0
					],
					"destination": [
						"obj-gate-reset-match",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-match",
						0
					],
					"destination": [
						"obj-gate-reset-off",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-load",
						0
					],
					"destination": [
						"obj-gate-reset-arm",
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
						"obj-raw-4",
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
						"obj-raw-4",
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
						"obj-raw-4",
						2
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
						1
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
						"obj-4",
						14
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
						"obj-29",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						15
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
						16
					],
					"destination": [
						"obj-raw-8",
						1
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
						"obj-53",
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
					],
					"midpoints": [
						509.5,
						1000.0,
						23.0,
						1000.0,
						23.0,
						614.0,
						3069.5,
						614.0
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
						"obj-84",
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
						"obj-23",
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
						"obj-26",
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
						"obj-29",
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
						"obj-32",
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
						"obj-35",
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
						"obj-38",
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
						"obj-41",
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
						"obj-44",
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
						"obj-47",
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
						"obj-50",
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
						"obj-56",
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
						"obj-59",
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
						"obj-71",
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
						"obj-74",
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
						"obj-77",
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
						"obj-80",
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
						"obj-rd-3",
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
						"obj-rd-4",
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
						"obj-gate-reset-on",
						0
					],
					"destination": [
						"rt-s23",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-gate-reset-off",
						0
					],
					"destination": [
						"rt-s24",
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
						"rt-s25",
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
						"obj-86",
						0
					],
					"midpoints": [
						49.5,
						503.0,
						3069.5,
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
						"obj-86",
						0
					],
					"midpoints": [
						199.5,
						503.0,
						3069.5,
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
						"obj-86",
						0
					],
					"midpoints": [
						349.5,
						503.0,
						3069.5,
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
						"obj-86",
						0
					],
					"midpoints": [
						499.5,
						503.0,
						3069.5,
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
						"obj-86",
						0
					],
					"midpoints": [
						649.5,
						503.0,
						3069.5,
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
						"obj-86",
						0
					],
					"midpoints": [
						799.5,
						503.0,
						3069.5,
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
						"obj-86",
						0
					],
					"midpoints": [
						949.5,
						503.0,
						3069.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						613.0,
						3069.5,
						613.0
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
						"obj-5",
						0
					],
					"midpoints": [
						199.5,
						613.0,
						3069.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						349.5,
						613.0,
						3069.5,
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
						499.5,
						613.0,
						3069.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						649.5,
						613.0,
						3069.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						799.5,
						613.0,
						3069.5,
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
						949.5,
						613.0,
						3069.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						1099.5,
						613.0,
						3069.5,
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
					],
					"midpoints": [
						1249.5,
						613.0,
						3069.5,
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
						1399.5,
						613.0,
						3069.5,
						613.0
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
						"obj-5",
						0
					],
					"midpoints": [
						1549.5,
						613.0,
						3069.5,
						613.0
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
						1699.5,
						613.0,
						3069.5,
						613.0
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
					],
					"midpoints": [
						1849.5,
						613.0,
						3069.5,
						613.0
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
					],
					"midpoints": [
						1999.5,
						613.0,
						3069.5,
						613.0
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
						"obj-5",
						0
					],
					"midpoints": [
						2149.5,
						613.0,
						3069.5,
						613.0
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
					],
					"midpoints": [
						2299.5,
						613.0,
						3069.5,
						613.0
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
						"obj-5",
						0
					],
					"midpoints": [
						2449.5,
						613.0,
						3069.5,
						613.0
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
						"obj-5",
						0
					],
					"midpoints": [
						2599.5,
						613.0,
						3069.5,
						613.0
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
						"obj-5",
						0
					],
					"midpoints": [
						2749.5,
						613.0,
						3069.5,
						613.0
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
						"obj-5",
						0
					],
					"midpoints": [
						2899.5,
						613.0,
						3069.5,
						613.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"wt_mode",
				"wt_mode",
				0
			],
			"obj-23": [
				"tbl_pol",
				"tbl_pol",
				0
			],
			"obj-26": [
				"freq",
				"freq",
				0
			],
			"obj-29": [
				"rotation",
				"rotation",
				0
			],
			"obj-32": [
				"frame_pos",
				"frame_pos",
				0
			],
			"obj-35": [
				"tbl_blend",
				"tbl_blend",
				0
			],
			"obj-38": [
				"harmonics",
				"harmonics",
				0
			],
			"obj-41": [
				"fm",
				"fm",
				0
			],
			"obj-44": [
				"pm",
				"pm",
				0
			],
			"obj-47": [
				"pwm",
				"pwm",
				0
			],
			"obj-50": [
				"phase",
				"phase",
				0
			],
			"obj-53": [
				"speed",
				"speed",
				0
			],
			"obj-56": [
				"table_w",
				"table_w",
				0
			],
			"obj-59": [
				"table_h",
				"table_h",
				0
			],
			"obj-71": [
				"phase_mode",
				"phase_mode",
				0
			],
			"obj-74": [
				"rate",
				"rate",
				0
			],
			"obj-77": [
				"rate_gain",
				"rate_gain",
				0
			],
			"obj-80": [
				"leak",
				"leak",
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