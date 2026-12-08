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
					"comment": "tensor (raw) / control",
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
					"comment": "line plates",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						552.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"hint": "Engraved lines, one plate per channel; alpha from the tone input. float32, 0 to 1."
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
					"numoutlets": 6,
					"outlettype": [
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
						439.0,
						22.0
					],
					"text": "route pitch offset_r offset_g offset_b fallback_angle coh_floor"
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
									"code": "// f_engrave -- stage 1: align (one sweep per frame). Mirror: tests/modules/engrave/engrave_mirror.py\n// in1: raw tensor.  in2: previous state (R, G, B = phase of plates R, G, B; A = line axis at the kernel).\n// out1: the new state.\n\n// float32-exact permutation hash (the +0.5 keeps floor() off the integer boundaries)\nperm(x) {\n    v = (34.0 * x + 1.0) * x;\n    return v - floor((v + 0.5) / 289.0) * 289.0;\n}\nwrap289(x) { return x - floor((x + 0.5) / 289.0) * 289.0; }\nhash01(ix, iy, k) {\n    return (perm(perm(perm(wrap289(ix)) + wrap289(iy)) + k) + 0.5) / 289.0;\n}\nfinite(x) { return switch(abs(x) < 1e30, x, 0.0); }\n\n// line axis (radians) from raw tensor channels; weak structure blends to the fallback angle\nline_axis(r, gr, b, fb_deg, floor_c) {\n    jxx = finite(r);\n    jxy = (finite(gr) - 0.5) * 2.0;\n    jyy = finite(b);\n    trace = jxx + jyy;\n    diff = jxx - jyy;\n    root = sqrt(max(diff * diff + 4.0 * jxy * jxy, 0.0));\n    coh = clamp(root / max(trace, 0.0001), 0.0, 1.0);\n    w = switch(floor_c > 0.0, clamp((coh - floor_c) / 0.2 + 1.0, 0.0, 1.0), 1.0);\n    w = switch(trace > 0.0001 && coh > 0.0001, w, 0.0);\n    inv = 1.0 / max(root, 0.000000001);\n    fb = fb_deg * 2.0 * DEGTORAD;\n    x = w * (0.0 - diff * inv) + (1.0 - w) * cos(fb);\n    y = w * (0.0 - 2.0 * jxy * inv) + (1.0 - w) * sin(fb);\n    return 0.5 * atan2(y, x + 0.0000001);\n}\n\n// one neighbor's wave read at this kernel's center, for the three plates\nwave_near(jx, jy, cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2) {\n    inside = step(0.0, jx) * step(0.0, jy) * step(jx, cols - 1.0) * step(jy, rows - 1.0);\n    ox = (jx + 0.35 + 0.3 * hash01(jx, jy, 0.0)) * p;\n    oy = (jy + 0.35 + 0.3 * hash01(jx, jy, 1.0)) * p;\n    ex = cx - ox;\n    ey = cy - oy;\n    wt = inside * exp(0.0 - (ex * ex + ey * ey) / (0.49 * p * p));\n    uv = vec((jx + 0.5) / 320.0, (jy + 0.5) / 180.0);\n    ax = nearest(in2, uv).w;\n\n    mx = cos(ax + q0);\n    my = sin(ax + q0);\n    s = switch(a0x * mx + a0y * my < 0.0, -1.0, 1.0);\n    there = nearest(in2, uv).x + k * (mx * ex + my * ey);\n    re0 = wt * cos(there);\n    im0 = wt * s * sin(there);\n\n    mx = cos(ax + q1);\n    my = sin(ax + q1);\n    s = switch(a1x * mx + a1y * my < 0.0, -1.0, 1.0);\n    there = nearest(in2, uv).y + k * (mx * ex + my * ey);\n    re1 = wt * cos(there);\n    im1 = wt * s * sin(there);\n\n    mx = cos(ax + q2);\n    my = sin(ax + q2);\n    s = switch(a2x * mx + a2y * my < 0.0, -1.0, 1.0);\n    there = nearest(in2, uv).z + k * (mx * ex + my * ey);\n    re2 = wt * cos(there);\n    im2 = wt * s * sin(there);\n    return re0, im0, re1, im1, re2, im2;\n}\n\nParam pitch(0.012);\nParam offset_r(0.0);\nParam offset_g(90.0);\nParam offset_b(45.0);\nParam fallback_angle(45.0);\nParam coh_floor(0.1);\nParam width(640.0);    // render size; `dim` reads 1 live (render_dim drives these)\nParam height(480.0);\n\n// The state texture is a fixed 320 x 180 texels, one per kernel; the grid uses its top-left cols x rows.\naspect = width / max(height, 1.0);\np = max(max(pitch, 1.0 / 180.0), aspect / 320.0);\ncols = ceil(aspect / p - 0.0001);\nrows = ceil(1.0 / p - 0.0001);\nk = twopi / p;\nq0 = halfpi + offset_r * DEGTORAD;\nq1 = halfpi + offset_g * DEGTORAD;\nq2 = halfpi + offset_b * DEGTORAD;\n\nix = floor(norm.x * 320.0);\niy = floor(norm.y * 180.0);\ncx = (ix + 0.35 + 0.3 * hash01(ix, iy, 0.0)) * p;\ncy = (iy + 0.35 + 0.3 * hash01(ix, iy, 1.0)) * p;\ntu = vec(clamp(cx / aspect, 0.5 / width, 1.0 - 0.5 / width), clamp(cy, 0.5 / height, 1.0 - 0.5 / height));\naxis = line_axis(nearest(in1, tu).x, nearest(in1, tu).y, nearest(in1, tu).z, fallback_angle, coh_floor);\na0x = cos(axis + q0);\na0y = sin(axis + q0);\na1x = cos(axis + q1);\na1y = sin(axis + q1);\na2x = cos(axis + q2);\na2y = sin(axis + q2);\n\n// own phase; the axis is modulo pi, so a normal that now points the other way conjugates the stored phase\nflip = switch(cos(axis - nearest(in2, norm).w) < 0.0, -1.0, 1.0);\nr0 = cos(flip * finite(nearest(in2, norm).x));\ni0 = sin(flip * finite(nearest(in2, norm).x));\nr1 = cos(flip * finite(nearest(in2, norm).y));\ni1 = sin(flip * finite(nearest(in2, norm).y));\nr2 = cos(flip * finite(nearest(in2, norm).z));\ni2 = sin(flip * finite(nearest(in2, norm).z));\n\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (-1.0), iy + (-1.0), cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (0.0), iy + (-1.0), cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (1.0), iy + (-1.0), cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (-1.0), iy + (0.0), cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (1.0), iy + (0.0), cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (-1.0), iy + (1.0), cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (0.0), iy + (1.0), cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = wave_near(ix + (1.0), iy + (1.0), cx, cy, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\n\nout1 = vec(atan2(i0, r0 + 0.0000001), atan2(i1, r1 + 0.0000001), atan2(i2, r2 + 0.0000001), axis);\n",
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
						380.0,
						208.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_align @adapt 0 @dim 320 180 @type float32",
					"varname": "#0_engrave_align"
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
									"code": "// f_engrave -- state hold: passes the aligned state on; its outlet feeds the draw stage and loops back to align.\nout1 = nearest(in1, norm);\n",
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
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_hold @adapt 0 @dim 320 180 @type float32",
					"varname": "#0_engrave_hold"
				}
			},
			{
				"box": {
					"id": "obj-51",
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
									"code": "// f_engrave -- stage 2: draw. Mirror: tests/modules/engrave/engrave_mirror.py\n// in1: kernel state.  in2: raw tensor.  in3: tone plates (one ink per channel).  out1: the line plates.\n\n// float32-exact permutation hash (the +0.5 keeps floor() off the integer boundaries)\nperm(x) {\n    v = (34.0 * x + 1.0) * x;\n    return v - floor((v + 0.5) / 289.0) * 289.0;\n}\nwrap289(x) { return x - floor((x + 0.5) / 289.0) * 289.0; }\nhash01(ix, iy, k) {\n    return (perm(perm(perm(wrap289(ix)) + wrap289(iy)) + k) + 0.5) / 289.0;\n}\nfinite(x) { return switch(abs(x) < 1e30, x, 0.0); }\n\n// line axis (radians) from raw tensor channels; weak structure blends to the fallback angle\nline_axis(r, gr, b, fb_deg, floor_c) {\n    jxx = finite(r);\n    jxy = (finite(gr) - 0.5) * 2.0;\n    jyy = finite(b);\n    trace = jxx + jyy;\n    diff = jxx - jyy;\n    root = sqrt(max(diff * diff + 4.0 * jxy * jxy, 0.0));\n    coh = clamp(root / max(trace, 0.0001), 0.0, 1.0);\n    w = switch(floor_c > 0.0, clamp((coh - floor_c) / 0.2 + 1.0, 0.0, 1.0), 1.0);\n    w = switch(trace > 0.0001 && coh > 0.0001, w, 0.0);\n    inv = 1.0 / max(root, 0.000000001);\n    fb = fb_deg * 2.0 * DEGTORAD;\n    x = w * (0.0 - diff * inv) + (1.0 - w) * cos(fb);\n    y = w * (0.0 - 2.0 * jxy * inv) + (1.0 - w) * sin(fb);\n    return 0.5 * atan2(y, x + 0.0000001);\n}\n\n// one kernel's weighted wave at this pixel, for the three plates\nkern(jx, jy, x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2) {\n    inside = step(0.0, jx) * step(0.0, jy) * step(jx, cols - 1.0) * step(jy, rows - 1.0);\n    ex = x - (jx + 0.35 + 0.3 * hash01(jx, jy, 0.0)) * p;\n    ey = y - (jy + 0.35 + 0.3 * hash01(jx, jy, 1.0)) * p;\n    wt = inside * exp(0.0 - (ex * ex + ey * ey) / (p * p));\n    uv = vec((jx + 0.5) / 320.0, (jy + 0.5) / 180.0);\n    ax = nearest(in1, uv).w;\n\n    mx = cos(ax + q0);\n    my = sin(ax + q0);\n    s = switch(a0x * mx + a0y * my < 0.0, -1.0, 1.0);\n    ph = k * (mx * ex + my * ey) + nearest(in1, uv).x;\n    re0 = wt * cos(ph);\n    im0 = wt * s * sin(ph);\n\n    mx = cos(ax + q1);\n    my = sin(ax + q1);\n    s = switch(a1x * mx + a1y * my < 0.0, -1.0, 1.0);\n    ph = k * (mx * ex + my * ey) + nearest(in1, uv).y;\n    re1 = wt * cos(ph);\n    im1 = wt * s * sin(ph);\n\n    mx = cos(ax + q2);\n    my = sin(ax + q2);\n    s = switch(a2x * mx + a2y * my < 0.0, -1.0, 1.0);\n    ph = k * (mx * ex + my * ey) + nearest(in1, uv).z;\n    re2 = wt * cos(ph);\n    im2 = wt * s * sin(ph);\n    return re0, im0, re1, im1, re2, im2;\n}\n\n// where the tone is read: the center of the line this pixel belongs to\ntone_uv(frac_s, nx, ny, p, aspect, width, height) {\n    u = clamp(norm.x - frac_s * p * nx / aspect, 0.5 / width, 1.0 - 0.5 / width);\n    v = clamp(norm.y - frac_s * p * ny, 0.5 / height, 1.0 - 0.5 / height);\n    return vec(u, v);\n}\n\nink(t, frac_s, aa) {\n    cover = clamp((t * 0.5 - abs(frac_s)) / aa + 0.5, 0.0, 1.0);\n    return switch(t >= 1.0, 1.0, switch(t <= 0.0, 0.0, cover));\n}\n\nParam pitch(0.012);\nParam offset_r(0.0);\nParam offset_g(90.0);\nParam offset_b(45.0);\nParam fallback_angle(45.0);\nParam coh_floor(0.1);\nParam width(640.0);    // render size; `dim` reads 1 live (render_dim drives these)\nParam height(480.0);\nParam src_tensor(0.0);\nParam src_tone(0.0);\nParam bypass_gate(0.0);\n\n// The state texture is a fixed 320 x 180 texels, one per kernel; the grid uses its top-left cols x rows.\naspect = width / max(height, 1.0);\np = max(max(pitch, 1.0 / 180.0), aspect / 320.0);\ncols = ceil(aspect / p - 0.0001);\nrows = ceil(1.0 / p - 0.0001);\nk = twopi / p;\nq0 = halfpi + offset_r * DEGTORAD;\nq1 = halfpi + offset_g * DEGTORAD;\nq2 = halfpi + offset_b * DEGTORAD;\n\nx = norm.x * aspect;\ny = norm.y;\ncol = floor(x / p);\nrow = floor(y / p);\naxis = line_axis(nearest(in2, norm).x, nearest(in2, norm).y, nearest(in2, norm).z, fallback_angle, coh_floor);\na0x = cos(axis + q0);\na0y = sin(axis + q0);\na1x = cos(axis + q1);\na1y = sin(axis + q1);\na2x = cos(axis + q2);\na2y = sin(axis + q2);\nr0 = 0.0; i0 = 0.0; r1 = 0.0; i1 = 0.0; r2 = 0.0; i2 = 0.0;\n\nc0, d0, c1, d1, c2, d2 = kern(col + (-1.0), row + (-1.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = kern(col + (0.0), row + (-1.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = kern(col + (1.0), row + (-1.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = kern(col + (-1.0), row + (0.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = kern(col + (0.0), row + (0.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = kern(col + (1.0), row + (0.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = kern(col + (-1.0), row + (1.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = kern(col + (0.0), row + (1.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\nc0, d0, c1, d1, c2, d2 = kern(col + (1.0), row + (1.0), x, y, cols, rows, p, k, a0x, a0y, a1x, a1y, a2x, a2y, q0, q1, q2);\nr0 += c0; i0 += d0; r1 += c1; i1 += d1; r2 += c2; i2 += d2;\n\n// signed distance from the line center, in pitches\nf0 = atan2(i0, r0 + 0.0000001) / twopi;\nf1 = atan2(i1, r1 + 0.0000001) / twopi;\nf2 = atan2(i2, r2 + 0.0000001) / twopi;\naa = 1.0 / (p * height);\nink_r = ink(finite(nearest(in3, tone_uv(f0, a0x, a0y, p, aspect, width, height)).x), f0, aa);\nink_g = ink(finite(nearest(in3, tone_uv(f1, a1x, a1y, p, aspect, width, height)).y), f1, aa);\nink_b = ink(finite(nearest(in3, tone_uv(f2, a2x, a2y, p, aspect, width, height)).z), f2, aa);\nalpha = finite(nearest(in3, norm).w);\n\nlive = step(0.5, src_tensor) * step(0.5, src_tone);\neffect = vec(ink_r * live, ink_g * live, ink_b * live, mix(1.0, alpha, live));\nout1 = switch(bypass_gate >= 0.5, nearest(in3, norm), effect);\n",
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
						30.0,
						480.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_engrave_draw @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_engrave_draw"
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
					"varname": "engrave_autopattr"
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
						122.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						122.0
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
					"text": "Engrave"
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
					"id": "obj-19h",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.85,
						0.55,
						0.2,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Takes tensor",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						992.0,
						232.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.5,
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
						158.39999999999998,
						22.0
					],
					"text": "prepend param src_tensor"
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "tone plates (one ink per red, green, blue); bypass passes this through",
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
					"text": "prepend param src_tone"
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
					"hint": "Line spacing in frame heights, for all plates. The lines take a few seconds to settle after a change.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::pitch",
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
								0.012
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "pitch",
							"parameter_mmax": 0.1,
							"parameter_mmin": 0.006,
							"parameter_modmode": 3,
							"parameter_shortname": "pitch",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "pitch"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "pitch",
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
					"attr": "pitch",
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
					"text": "Pitch",
					"textjustification": 1,
					"varname": "lbl_pitch"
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
					"hint": "Red plate's lines, in degrees from the image's contours (0 = along them).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::offset_r",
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
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "offset_r",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 3,
							"parameter_shortname": "offset_r",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "offset_r"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "offset_r",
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
					"id": "obj-701",
					"maxclass": "attrui",
					"attr": "offset_r",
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
					"text": "Angle R",
					"textjustification": 1,
					"varname": "lbl_offset_r"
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
					"hint": "Green plate's lines, in degrees from the contours (90 = across them).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::offset_g",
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
								90.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "offset_g",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 3,
							"parameter_shortname": "offset_g",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "offset_g"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "offset_g",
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
					"id": "obj-702",
					"maxclass": "attrui",
					"attr": "offset_g",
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
					"text": "Angle G",
					"textjustification": 1,
					"varname": "lbl_offset_g"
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
					"hint": "Blue plate's lines, in degrees from the contours.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::offset_b",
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
								45.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "offset_b",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 3,
							"parameter_shortname": "offset_b",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "offset_b"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "offset_b",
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
					"id": "obj-703",
					"maxclass": "attrui",
					"attr": "offset_b",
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
					"text": "Angle B",
					"textjustification": 1,
					"varname": "lbl_offset_b"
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
					"hint": "Line direction where the tensor has none (flat areas).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::fallback_angle",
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
								45.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "fallback_angle",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 3,
							"parameter_shortname": "fallback_angle",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "fallback_angle"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "fallback_angle",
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
					"id": "obj-704",
					"maxclass": "attrui",
					"attr": "fallback_angle",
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
					"text": "Fallback",
					"textjustification": 1,
					"varname": "lbl_fallback_angle"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Coherence below which the lines turn toward the Fallback angle (ramped over the 0.2 below it).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_engrave_align::coh_floor",
					"parameter_enable": 1,
					"patching_rect": [
						398.0,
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
								0.1
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "coh_floor",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "coh_floor",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "coh_floor"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "coh_floor",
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
					"id": "obj-705",
					"maxclass": "attrui",
					"attr": "coh_floor",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						386.0,
						344.0,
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
						-7.5,
						82.0,
						50.0,
						18.0
					],
					"text": "Coh Floor",
					"textjustification": 1,
					"varname": "lbl_coh_floor"
				}
			},
			{
				"box": {
					"id": "obj-38",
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
					"id": "obj-39",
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
						30.0,
						642.0,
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
						170.0,
						642.0,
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
						170.0,
						672.0,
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
						80.0,
						642.0,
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
						80.0,
						672.0,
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
						30.0,
						702.0,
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
						160.0,
						702.0,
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
						"obj-51",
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
						"obj-51",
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
						"obj-5",
						1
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
						"obj-5",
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
						"obj-5",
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
						"obj-5",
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
						"obj-51",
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
						"obj-51",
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
						"obj-51",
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
						"obj-51",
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
						"obj-51",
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
						"obj-51",
						0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"pitch",
				"pitch",
				0
			],
			"obj-23": [
				"offset_r",
				"offset_r",
				0
			],
			"obj-26": [
				"offset_g",
				"offset_g",
				0
			],
			"obj-29": [
				"offset_b",
				"offset_b",
				0
			],
			"obj-32": [
				"fallback_angle",
				"fallback_angle",
				0
			],
			"obj-35": [
				"coh_floor",
				"coh_floor",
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