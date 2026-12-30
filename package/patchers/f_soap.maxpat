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
					"comment": "the film in color",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						1552.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "how thick the film is (gray, 2 microns is white)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						730.0,
						1552.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-202",
					"maxclass": "outlet",
					"comment": "vecfield: how the film moves",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						800.0,
						1552.0,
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
					"numoutlets": 13,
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
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						1437.0,
						22.0
					],
					"text": "route light weight tilt drain feed heal hold force flow pop push pushsize restart"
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
									"code": "// codebox_table.gen -- f_soap: thickness to color, one row of 2048: texel i is 4 i / 2047 microns. Linear light, 0 to 1.\n// Mirror: tests/modules/soap/soap_mirror.table(). No inlet is read; it only has to be drawn.\n//\n// lamp_on 0, white light: light reflected from the front and the back of the film (index 1.33) adds up or cancels, summed over 390 to 720 nm.\n// It is a broad light, seen over a 12% range of path; the average of a cosine over a range is exact (plan P-8). The eye's response is the fit of\n// Wyman, Sloan and Shirley 2013, equation 2; the last three lines turn it into linear sRGB, scaled so that a perfect mirror is white.\n// lamp_on 1: one yellow lamp, 589 nm.\nbump(z) {\n\treturn exp(0 - 0.5 * z * z);\n}\nParam lamp_on(1);\n\nh = floor(norm.x * 2048) * 4 / 2047;\nsx = 0;\nsy = 0;\nsz = 0;\nfor (i = 0; i < 111; i += 1) {\n\tl = 390 + 3 * i;\n\tk = 16713.2729 * h / l;\n\trefl = 0.5 - 0.5 * cos(0.94 * k) * switch(k > 0.000001, sin(0.06 * k) / max(0.06 * k, 0.000001), 1);\n\tsx += refl * (1.065 * bump((l - 595.8) / 33.33) + 0.366 * bump((l - 446.8) / 19.44));\n\tsy += refl * 1.014 * bump(log(l / 556.3) / 0.075);\n\tsz += refl * 1.839 * bump(log(l / 449.8) / 0.051);\n}\nr = 0.074834362 * sx - 0.035498174 * sy - 0.011514045 * sz;\ng = 0.056082565 * sy - 0.028968119 * sx + 0.001240765 * sz;\nb = 0.001740858 * sx - 0.006375855 * sy + 0.033035681 * sz;\none = 0.5 - 0.5 * cos(16713.2729 * h / 589);\nr = switch(lamp_on >= 0.5, one, r);\ng = switch(lamp_on >= 0.5, one * 0.62, g);\nb = switch(lamp_on >= 0.5, one * 0.16, b);\n// colors out of range fade toward gray\ngray = 0.2126 * r + 0.7152 * g + 0.0722 * b;\nleast = min(r, min(g, b));\nkeep = switch(least < 0, gray / max(gray - least, 0.000000001), 1);\nout1 = vec(clamp(gray + (r - gray) * keep, 0, 1), clamp(gray + (g - gray) * keep, 0, 1), clamp(gray + (b - gray) * keep, 0, 1), 1);\n",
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
						660.0,
						450.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_table @adapt 0 @dim 2048 1 @type float32",
					"varname": "#0_soap_table"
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
									"code": "// codebox_wall.gen -- f_soap: the mask on inlet 3 as a wall the film cannot leave. White holds film, black is wall, gray slows the film. (plan P-18)\n// Mirror: tests/modules/soap/soap_mirror.wall(). grid_w x grid_h, the film's cells, float32.\n//\n// Inlets in order: a bang (nothing is read there); the mask, any size (src_mask 1 when one is connected).\n// R = the mask averaged down over mask_taps x mask_taps reads. G and B = how much of what lies just above and just below along gravity is wall:\n// thick film runs in from the first and thin patches from the second, as at the frame's own edges; gray over a quarter is not wall and feeds nothing. With no mask: all film, no wall.\nbright(c) {\n\tl = dot(c, vec(0.2126, 0.7152, 0.0722, 0));\n\treturn clamp(switch(abs(l) < 1e30, l, 0), 0, 1);\n}\nfar(x, y) {\n\treturn 1 - min(4 * bright(sample(in2, vec(x, y), boundmode=\"clamp\")), 1);\n}\nParam grid_w(512);\nParam grid_h(288);\nParam grav_x(0);\nParam grav_y(1);\nParam mask_taps(4);\nParam src_mask(0);\n\non = switch(src_mask >= 0.5, 1, 0);\nlong_side = max(grid_w, grid_h);\ndx = grav_x * long_side / grid_w;\ndy = grav_y * long_side / grid_h;\nup = 0.35 * far(norm.x - 0.003 * dx, norm.y - 0.003 * dy) + 0.3 * far(norm.x - 0.008 * dx, norm.y - 0.008 * dy) + 0.22 * far(norm.x - 0.016 * dx, norm.y - 0.016 * dy) + 0.13 * far(norm.x - 0.03 * dx, norm.y - 0.03 * dy);\ndown = 0.35 * far(norm.x + 0.003 * dx, norm.y + 0.003 * dy) + 0.3 * far(norm.x + 0.008 * dx, norm.y + 0.008 * dy) + 0.22 * far(norm.x + 0.016 * dx, norm.y + 0.016 * dy) + 0.13 * far(norm.x + 0.03 * dx, norm.y + 0.03 * dy);\n\ntn = mask_taps * on;\ntotal = vec(0, 0, 0, 0);\nfor (j = 0; j < tn; j += 1) {\n\toy = ((j + 0.5) / mask_taps - 0.5) / grid_h;\n\tfor (i = 0; i < tn; i += 1) {\n\t\ttotal = total + sample(in2, vec(norm.x + ((i + 0.5) / mask_taps - 0.5) / grid_w, norm.y + oy), boundmode=\"clamp\");\n\t}\n}\nroom = bright(total * (1 / (mask_taps * mask_taps)));\nout1 = vec(mix(1, room, on), up * on, down * on, 1);\n",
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
						660.0,
						560.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_wall @adapt 0 @dim 512 288 @type float32",
					"varname": "#0_soap_wall"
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
									"code": "// last frame's result, on inlet 1; the bang on inlet 0 draws the copy\nout1 = nearest(in2, norm);\n",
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
						660.0,
						1080.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_vhold @adapt 0 @dim 256 144 @type float32",
					"varname": "#0_soap_vhold"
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
									"code": "// codebox_carry.gen -- f_soap: the flow carries itself, then weight, the vecfield and the pushes are added.\n// Mirror: tests/modules/soap/soap_mirror.carry(). grid_w x grid_h, float32. R = u, G = v, long sides a second, y down.\n//\n// Inlets in order: flow of the last frame; thickness of the last frame (twice the grid); the pushing f_vecfield at the render size;\n// the wall (twice the grid, R = 1 where film can be): nothing moves inside it.\n// Gray drags the flow, 4 (1 - m) / m a second (plan P-18).\n// Carrying reads 16 texels by hand (Catmull-Rom), held between the four nearest so it cannot overshoot; edges are clamped.\n// Weight: film thicker than 0.3 micron sinks, thinner rises, along gravity.\n// Vecfield: averaged down over taps x taps reads, as in f_vf_fluid. A real one has 0.5 in blue and an empty inlet 0, so an empty inlet does\n// nothing. It counts in frame widths and heights, the push is on screen: hence grid_w / long_side and grid_h / long_side.\n// Pushes: four round spots from f_soap.js, places in long sides, speeds to add on this frame.\nrowq(ix, y, px, a, b, c, d) {\n\treturn a * nearest(in1, vec((ix - 0.5) * px, y), boundmode=\"clamp\") + b * nearest(in1, vec((ix + 0.5) * px, y), boundmode=\"clamp\") + c * nearest(in1, vec((ix + 1.5) * px, y), boundmode=\"clamp\") + d * nearest(in1, vec((ix + 2.5) * px, y), boundmode=\"clamp\");\n}\nspot(x, y, sx, sy, size) {\n\treturn exp(0 - ((x - sx) * (x - sx) + (y - sy) * (y - sy)) / (2 * size * size));\n}\nParam grid_w(256);\nParam grid_h(144);\nParam frame_dt(0.0166667);\nParam film_restart(0);\nParam weight(1);\nParam grav_x(0);\nParam grav_y(1);\nParam force(1);\nParam taps(8);\nParam push_size(0.03);\nParam push_xa(0);\nParam push_ya(0);\nParam push_ua(0);\nParam push_va(0);\nParam push_xb(0);\nParam push_yb(0);\nParam push_ub(0);\nParam push_vb(0);\nParam push_xc(0);\nParam push_yc(0);\nParam push_uc(0);\nParam push_vc(0);\nParam push_xd(0);\nParam push_yd(0);\nParam push_ud(0);\nParam push_vd(0);\n\nlong_side = max(grid_w, grid_h);\npx = 1 / grid_w;\npy = 1 / grid_h;\ngx = floor(norm.x * grid_w);\ngy = floor(norm.y * grid_h);\n\n// where this liquid was one frame ago, in texels\nfx = gx - frame_dt * long_side * nearest(in1, norm).x;\nfy = gy - frame_dt * long_side * nearest(in1, norm).y;\nix = floor(fx);\niy = floor(fy);\nf = fx - ix;\ng = fy - iy;\na = f * f - 0.5 * f - 0.5 * f * f * f;\nb = 1 - 2.5 * f * f + 1.5 * f * f * f;\nc = 0.5 * f + 2 * f * f - 1.5 * f * f * f;\nd = 0.5 * f * f * f - 0.5 * f * f;\nga = g * g - 0.5 * g - 0.5 * g * g * g;\ngb = 1 - 2.5 * g * g + 1.5 * g * g * g;\ngc = 0.5 * g + 2 * g * g - 1.5 * g * g * g;\ngd = 0.5 * g * g * g - 0.5 * g * g;\nq = ga * rowq(ix, (iy - 0.5) * py, px, a, b, c, d) + gb * rowq(ix, (iy + 0.5) * py, px, a, b, c, d) + gc * rowq(ix, (iy + 1.5) * py, px, a, b, c, d) + gd * rowq(ix, (iy + 2.5) * py, px, a, b, c, d);\nn00 = nearest(in1, vec((ix + 0.5) * px, (iy + 0.5) * py), boundmode=\"clamp\");\nn10 = nearest(in1, vec((ix + 1.5) * px, (iy + 0.5) * py), boundmode=\"clamp\");\nn01 = nearest(in1, vec((ix + 0.5) * px, (iy + 1.5) * py), boundmode=\"clamp\");\nn11 = nearest(in1, vec((ix + 1.5) * px, (iy + 1.5) * py), boundmode=\"clamp\");\nq = min(max(q, min(min(n00, n10), min(n01, n11))), max(max(n00, n10), max(n01, n11)));\n\n// weight: the four thickness texels of this cell\nxl = (gx + 0.25) * px;\nxr = (gx + 0.75) * px;\nyt = (gy + 0.25) * py;\nyb = (gy + 0.75) * py;\nhc = (nearest(in2, vec(xl, yt)).x + nearest(in2, vec(xr, yt)).x + nearest(in2, vec(xl, yb)).x + nearest(in2, vec(xr, yb)).x) * 0.25;\npull = frame_dt * 0.5 * weight * (hc - 0.3) / max(hc, 0.3);\n\n// the vecfield\ngate = switch(abs(sample(in3, norm, boundmode=\"clamp\").z - 0.5) < 0.25, 1, 0);\ntn = max(1, floor(taps));\ntotal = vec(0, 0, 0, 0);\nfor (j = 0; j < tn; j += 1) {\n\toy = ((j + 0.5) / tn - 0.5) * py;\n\tfor (i = 0; i < tn; i += 1) {\n\t\tox = ((i + 0.5) / tn - 0.5) * px;\n\t\ttotal = total + sample(in3, vec(norm.x + ox, norm.y + oy), boundmode=\"clamp\");\n\t}\n}\nwx = dot(total, vec(1, 0, 0, 0)) / (tn * tn) - 0.5;\nwy = dot(total, vec(0, 1, 0, 0)) / (tn * tn) - 0.5;\nwx = switch(abs(wx) < 1e30, wx, 0) * gate * 2 * frame_dt * force * grid_w / long_side;\nwy = switch(abs(wy) < 1e30, wy, 0) * gate * 2 * frame_dt * force * grid_h / long_side;\n\n// the pushes\nx = (gx + 0.5) / long_side;\ny = (gy + 0.5) / long_side;\nea = spot(x, y, push_xa, push_ya, push_size);\neb = spot(x, y, push_xb, push_yb, push_size);\nec = spot(x, y, push_xc, push_yc, push_size);\ned = spot(x, y, push_xd, push_yd, push_size);\nax = push_ua * ea + push_ub * eb + push_uc * ec + push_ud * ed;\nay = push_va * ea + push_vb * eb + push_vc * ec + push_vd * ed;\n\n// the wall: the four texels of this cell\nroom = (nearest(in4, vec(xl, yt)).x + nearest(in4, vec(xr, yt)).x + nearest(in4, vec(xl, yb)).x + nearest(in4, vec(xr, yb)).x) * 0.25;\nkeep = switch(room > 0.001, exp((room - 1) * 4 * frame_dt / max(room, 0.001)), 0);\n\nout1 = keep * (q + vec(pull * grav_x + wx + ax, pull * grav_y + wy + ay, 0, 0)) * switch(film_restart >= 0.5, 0, 1);\n",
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
						660.0,
						670.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_carry @adapt 0 @dim 256 144 @type float32",
					"varname": "#0_soap_carry"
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
									"code": "// codebox_dst_fx.gen -- f_soap: forward transform along x.\n// GENERATED by gen_dst.py from one template -- edit the template, not this file.\n// Mirror: tests/modules/soap/dst_mirror.py. R = u (sine), G = v (cosine). Texel index = wavenumber.\n// Only the modes_kept longest waves are worked out: damping wipes out the finer ones within a frame or two (plan P-16).\n// Rules kept from f_vf_fluid: floor(norm * N) for the index (not `cell`), nearest() at texel centers, the angle's whole number\n// reduced by mod() first, no unary minus before a parenthesis. One read a term, both channels at once.\nParam axis_cells(256);\nParam modes_kept(128);\n\nm = floor(norm.x * modes_kept);\nacc = vec(0, 0, 0, 0);\nfor (n = 0; n < axis_cells; n += 1) {\n\tang = pi * mod((2 * n + 1) * m, 4 * axis_cells) / (2 * axis_cells);\n\tacc = acc + nearest(in1, vec((n + 0.5) / axis_cells, norm.y)) * vec(sin(ang), cos(ang), 0, 0);\n}\nfirst = switch(m < 0.5, sqrt(0.5), 1);\nres = acc * sqrt(2 / axis_cells) * vec(1, first, 0, 0);\nout1 = res;\n",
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
						660.0,
						780.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_fx @adapt 0 @dim 128 144 @type float32",
					"varname": "#0_soap_fx"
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
									"code": "// codebox_dst_fy.gen -- f_soap: forward transform along y.\n// GENERATED by gen_dst.py from one template -- edit the template, not this file.\n// Mirror: tests/modules/soap/dst_mirror.py. R = u (cosine), G = v (sine). Texel index = wavenumber.\n// Only the modes_kept longest waves are worked out: damping wipes out the finer ones within a frame or two (plan P-16).\n// Rules kept from f_vf_fluid: floor(norm * N) for the index (not `cell`), nearest() at texel centers, the angle's whole number\n// reduced by mod() first, no unary minus before a parenthesis. One read a term, both channels at once.\nParam axis_cells(144);\nParam modes_kept(72);\n\nm = floor(norm.y * modes_kept);\nacc = vec(0, 0, 0, 0);\nfor (n = 0; n < axis_cells; n += 1) {\n\tang = pi * mod((2 * n + 1) * m, 4 * axis_cells) / (2 * axis_cells);\n\tacc = acc + nearest(in1, vec(norm.x, (n + 0.5) / axis_cells)) * vec(cos(ang), sin(ang), 0, 0);\n}\nfirst = switch(m < 0.5, sqrt(0.5), 1);\nres = acc * sqrt(2 / axis_cells) * vec(first, 1, 0, 0);\nout1 = res;\n",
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
						660.0,
						840.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_fy @adapt 0 @dim 128 72 @type float32",
					"varname": "#0_soap_fy"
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
									"code": "// codebox_spec.gen -- f_soap: one read per wavenumber. Takes out the part of the flow that would pile liquid up, then damps the rest.\n// Mirror: tests/modules/soap/soap_mirror.spec(). R = u, G = v; a texel's index is its wavenumber (gen_dst.py), across for x, down for y.\n// modes_w x modes_h texels: only the longest waves of a grid_w x grid_h flow (plan P-16).\n// Drag 1 a second and viscosity 0.0005, as exact exponentials, so the frame rate does not matter (plan P-7).\nParam grid_w(256);\nParam grid_h(144);\nParam modes_w(128);\nParam modes_h(72);\nParam frame_dt(0.0166667);\n\nlong_side = max(grid_w, grid_h);\nkx = pi * long_side / grid_w * floor(norm.x * modes_w);\nky = pi * long_side / grid_h * floor(norm.y * modes_h);\nk2 = kx * kx + ky * ky;\np = nearest(in1, norm).x;\nq = nearest(in1, norm).y;\ndv = (kx * p + ky * q) / max(k2, 1);\ndamp = exp(0 - frame_dt * (1 + 0.0005 * k2));\nout1 = vec((p - kx * dv) * damp, (q - ky * dv) * damp, 0, 0);\n",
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
						660.0,
						900.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_spec @adapt 0 @dim 128 72 @type float32",
					"varname": "#0_soap_spec"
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
									"code": "// codebox_dst_iy.gen -- f_soap: inverse transform along y.\n// GENERATED by gen_dst.py from one template -- edit the template, not this file.\n// Mirror: tests/modules/soap/dst_mirror.py. R = u (cosine), G = v (sine). Texel index = wavenumber.\n// Only the modes_kept longest waves are worked out: damping wipes out the finer ones within a frame or two (plan P-16).\n// Rules kept from f_vf_fluid: floor(norm * N) for the index (not `cell`), nearest() at texel centers, the angle's whole number\n// reduced by mod() first, no unary minus before a parenthesis. One read a term, both channels at once.\nParam axis_cells(144);\nParam modes_kept(72);\n\ni = floor(norm.y * axis_cells);\n// the constant term weighs sqrt(1/2) of the others; the loop adds it at full weight\nacc = nearest(in1, vec(norm.x, (0 + 0.5) / modes_kept)) * vec(1, 0, 0, 0) * (sqrt(0.5) - 1);\nfor (m = 0; m < modes_kept; m += 1) {\n\tang = pi * mod((2 * i + 1) * m, 4 * axis_cells) / (2 * axis_cells);\n\tacc = acc + nearest(in1, vec(norm.x, (m + 0.5) / modes_kept)) * vec(cos(ang), sin(ang), 0, 0);\n}\nres = acc * sqrt(2 / axis_cells);\nout1 = res;\n",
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
						660.0,
						960.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_iy @adapt 0 @dim 128 144 @type float32",
					"varname": "#0_soap_iy"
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
									"code": "// codebox_dst_ix.gen -- f_soap: inverse transform along x, with NaN/Inf guard.\n// GENERATED by gen_dst.py from one template -- edit the template, not this file.\n// Mirror: tests/modules/soap/dst_mirror.py. R = u (sine), G = v (cosine). Texel index = wavenumber.\n// Only the modes_kept longest waves are worked out: damping wipes out the finer ones within a frame or two (plan P-16).\n// Rules kept from f_vf_fluid: floor(norm * N) for the index (not `cell`), nearest() at texel centers, the angle's whole number\n// reduced by mod() first, no unary minus before a parenthesis. One read a term, both channels at once.\nParam axis_cells(256);\nParam modes_kept(128);\n\ni = floor(norm.x * axis_cells);\n// the constant term weighs sqrt(1/2) of the others; the loop adds it at full weight\nacc = nearest(in1, vec((0 + 0.5) / modes_kept, norm.y)) * vec(0, 1, 0, 0) * (sqrt(0.5) - 1);\nfor (m = 0; m < modes_kept; m += 1) {\n\tang = pi * mod((2 * i + 1) * m, 4 * axis_cells) / (2 * axis_cells);\n\tacc = acc + nearest(in1, vec((m + 0.5) / modes_kept, norm.y)) * vec(sin(ang), cos(ang), 0, 0);\n}\nres = acc * sqrt(2 / axis_cells);\n// last transform before the feedback loop: a NaN or Inf must not persist (NaN == NaN is TRUE on this GPU)\nu = dot(res, vec(1, 0, 0, 0));\nv = dot(res, vec(0, 1, 0, 0));\nres = vec(switch(abs(u) < 1e30, u, 0), switch(abs(v) < 1e30, v, 0), 0, 0);\nout1 = res;\n",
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
						660.0,
						1020.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_ix @adapt 0 @dim 256 144 @type float32",
					"varname": "#0_soap_ix"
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
									"code": "// last frame's result, on inlet 1; the bang on inlet 0 draws the copy\nout1 = nearest(in2, norm);\n",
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
						660.0,
						1480.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_ohold @adapt 0 @dim 512 288 @type float32",
					"varname": "#0_soap_ohold"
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
									"code": "// codebox_hole.gen -- f_soap: four holes, one a channel. Each channel is the distance to that hole's edge in long sides, below 0 inside, held to\n// 0.02 either way. Mirror: tests/modules/soap/soap_mirror.hole(). grid_w x grid_h, twice the flow's cells, float32.\n//\n// Inlets in order: these distances one frame ago; thickness of the last frame.\n// f_soap.js keeps the clocks: age under 0 on the frame of the pop (a small round hole is drawn), then half a second of opening, then closing\n// until hole_life, then nothing.\n// Opening: the smallest value on a ring of 16 reads, as wide as the edge moves in this frame. Closing: the largest on a ring 1.5 texels wide, and a\n// part of the way there. Every hole has a ring of its own size;\n// f_soap.js sets ring_a to ring_d to 0 where there is no hole, and nothing is read.\n// The reads are blended by hand: the ring's size changes from texel to texel, and there sample() stops blending (bench, 2026-12-24).\n// Thin film opens faster. Its thickness is read 0.035 ahead of the edge, past the rim (plan P-5a).\nblend(x, y, px, py) {\n\tix = floor(x);\n\tiy = floor(y);\n\tf = x - ix;\n\tg = y - iy;\n\ttop = nearest(in1, vec((ix + 0.5) * px, (iy + 0.5) * py), boundmode=\"clamp\") * (1 - f) + nearest(in1, vec((ix + 1.5) * px, (iy + 0.5) * py), boundmode=\"clamp\") * f;\n\tlow = nearest(in1, vec((ix + 0.5) * px, (iy + 1.5) * py), boundmode=\"clamp\") * (1 - f) + nearest(in1, vec((ix + 1.5) * px, (iy + 1.5) * py), boundmode=\"clamp\") * f;\n\treturn top * (1 - g) + low * g;\n}\nthick(x, y, px, py) {\n\tix = floor(x);\n\tiy = floor(y);\n\tf = x - ix;\n\tg = y - iy;\n\ttop = nearest(in2, vec((ix + 0.5) * px, (iy + 0.5) * py), boundmode=\"clamp\").x * (1 - f) + nearest(in2, vec((ix + 1.5) * px, (iy + 0.5) * py), boundmode=\"clamp\").x * f;\n\tlow = nearest(in2, vec((ix + 0.5) * px, (iy + 1.5) * py), boundmode=\"clamp\").x * (1 - f) + nearest(in2, vec((ix + 1.5) * px, (iy + 1.5) * py), boundmode=\"clamp\").x * f;\n\treturn top * (1 - g) + low * g;\n}\nradius(age, p, dx, dy, gx, gy, px, py, reach, travel) {\n\tfar = switch(p < 0.0196, (0.035 - p) * reach, 0) / (sqrt(dx * dx + dy * dy) + 0.000000001);\n\ths = thick(gx + far * dx, gy + far * dy, px, py);\n\treturn switch(age < 0.5, 0.145 * clamp(sqrt(0.4 / max(hs, 0.05)), 0.8, 1.4) * travel, 1.5);\n}\nfurther(age, b, v) {\n\treturn switch(age < 0.5, min(b, v), max(b, v));\n}\nsettle(age, p, b, x, y, hx, hy, rate, life) {\n\tcircle = clamp(sqrt((x - hx) * (x - hx) + (y - hy) * (y - hy)) - 0.008, 0 - 0.02, 0.02);\n\tshut = switch(age <= life, min(p + (b - p) * rate, 0.02), 0.02);\n\tv = switch(age < 0, circle, switch(age < 0.5, b, shut));\n\treturn switch(abs(v) < 1e30, v, 0.02);\n}\nParam grid_w(512);\nParam grid_h(288);\nParam frame_dt(0.0166667);\nParam film_restart(0);\nParam age_a(10000);\nParam age_b(10000);\nParam age_c(10000);\nParam age_d(10000);\nParam hole_xa(0);\nParam hole_ya(0);\nParam hole_xb(0);\nParam hole_yb(0);\nParam hole_xc(0);\nParam hole_yc(0);\nParam hole_xd(0);\nParam hole_yd(0);\nParam ring_a(16);\nParam ring_b(16);\nParam ring_c(16);\nParam ring_d(16);\nParam close_speed(0.0256667);\nParam hole_life(5.3);\nParam ring_turn(0);\n\nlong_side = max(grid_w, grid_h);\ntravel = frame_dt * long_side;\npx = 1 / grid_w;\npy = 1 / grid_h;\ngx = floor(norm.x * grid_w);\ngy = floor(norm.y * grid_h);\npa = nearest(in1, norm).x;\npb = nearest(in1, norm).y;\npc = nearest(in1, norm).z;\npd = nearest(in1, norm).w;\n// slopes: away from each hole\nsx = nearest(in1, vec(norm.x + px, norm.y), boundmode=\"clamp\") - nearest(in1, vec(norm.x - px, norm.y), boundmode=\"clamp\");\nsy = nearest(in1, vec(norm.x, norm.y + py), boundmode=\"clamp\") - nearest(in1, vec(norm.x, norm.y - py), boundmode=\"clamp\");\nra = radius(age_a, pa, dot(sx, vec(1, 0, 0, 0)), dot(sy, vec(1, 0, 0, 0)), gx, gy, px, py, long_side, travel);\nrb = radius(age_b, pb, dot(sx, vec(0, 1, 0, 0)), dot(sy, vec(0, 1, 0, 0)), gx, gy, px, py, long_side, travel);\nrc = radius(age_c, pc, dot(sx, vec(0, 0, 1, 0)), dot(sy, vec(0, 0, 1, 0)), gx, gy, px, py, long_side, travel);\nrd = radius(age_d, pd, dot(sx, vec(0, 0, 0, 1)), dot(sy, vec(0, 0, 0, 1)), gx, gy, px, py, long_side, travel);\n\nba = pa;\nbb = pb;\nbc = pc;\nbd = pd;\nfor (k = 0; k < ring_a; k += 1) {\n\tba = further(age_a, ba, dot(blend(gx + ra * cos(ring_turn + k * 0.39269908), gy + ra * sin(ring_turn + k * 0.39269908), px, py), vec(1, 0, 0, 0)));\n}\nfor (k = 0; k < ring_b; k += 1) {\n\tbb = further(age_b, bb, dot(blend(gx + rb * cos(ring_turn + k * 0.39269908), gy + rb * sin(ring_turn + k * 0.39269908), px, py), vec(0, 1, 0, 0)));\n}\nfor (k = 0; k < ring_c; k += 1) {\n\tbc = further(age_c, bc, dot(blend(gx + rc * cos(ring_turn + k * 0.39269908), gy + rc * sin(ring_turn + k * 0.39269908), px, py), vec(0, 0, 1, 0)));\n}\nfor (k = 0; k < ring_d; k += 1) {\n\tbd = further(age_d, bd, dot(blend(gx + rd * cos(ring_turn + k * 0.39269908), gy + rd * sin(ring_turn + k * 0.39269908), px, py), vec(0, 0, 0, 1)));\n}\n\nx = (gx + 0.5) / long_side;\ny = (gy + 0.5) / long_side;\nrate = close_speed * travel / 1.5;\nva = settle(age_a, pa, ba, x, y, hole_xa, hole_ya, rate, hole_life);\nvb = settle(age_b, pb, bb, x, y, hole_xb, hole_yb, rate, hole_life);\nvc = settle(age_c, pc, bc, x, y, hole_xc, hole_yc, rate, hole_life);\nvd = settle(age_d, pd, bd, x, y, hole_xd, hole_yd, rate, hole_life);\nfresh = switch(film_restart >= 0.5, 1, 0);\nout1 = vec(mix(va, 0.02, fresh), mix(vb, 0.02, fresh), mix(vc, 0.02, fresh), mix(vd, 0.02, fresh));\n",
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
						660.0,
						1250.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_hole @adapt 0 @dim 512 288 @type float32",
					"varname": "#0_soap_hole"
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
									"code": "// last frame's result, on inlet 1; the bang on inlet 0 draws the copy\nout1 = nearest(in2, norm);\n",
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
						660.0,
						1310.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_fhold @adapt 0 @dim 512 288 @type float32",
					"varname": "#0_soap_fhold"
				}
			},
			{
				"box": {
					"id": "obj-62",
					"maxclass": "newobj",
					"numinlets": 6,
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
									"code": "// codebox_film.gen -- f_soap: the film's thickness in microns, in R; in G the distance to the nearest hole's edge, for the look stage. Carried by the flow, drained, fed at the edges, thinned by a picture, and\n// pushed aside by opening holes. Mirror: tests/modules/soap/soap_mirror.film(). grid_w x grid_h, twice the flow's cells, float32.\n//\n// Inlets in order: thickness of the last frame; hole distances of the last frame; hole distances of this frame; this frame's flow; the picture\n// at the render size (src_picture 1 when one is connected); the wall (R = 1 where film can be, G and B = wall just above and just below).\n// Inside a wall a fresh film waits, so that a mask that moves does not uncover nothing.\n// One set of 16 reads does both the carrying (Catmull-Rom, held between the four nearest) and the slight spreading.\n// Draining: Monier et al. 2025, thinning as thickness to the 5/2. Swept liquid piles up into a rim of at most 1 micron.\n// Feed: six fixed sines a stream, moved by feed_clock (f_soap.js wraps it every 200 pi seconds, where all of them repeat).\nrow(ix, y, px, a, b, c, d) {\n\treturn a * nearest(in1, vec((ix - 0.5) * px, y), boundmode=\"clamp\").x + b * nearest(in1, vec((ix + 0.5) * px, y), boundmode=\"clamp\").x + c * nearest(in1, vec((ix + 1.5) * px, y), boundmode=\"clamp\").x + d * nearest(in1, vec((ix + 2.5) * px, y), boundmode=\"clamp\").x;\n}\nthick(x, y, px, py) {\n\tix = floor(x);\n\tiy = floor(y);\n\tf = x - ix;\n\tg = y - iy;\n\ttop = nearest(in1, vec((ix + 0.5) * px, (iy + 0.5) * py), boundmode=\"clamp\").x * (1 - f) + nearest(in1, vec((ix + 1.5) * px, (iy + 0.5) * py), boundmode=\"clamp\").x * f;\n\tlow = nearest(in1, vec((ix + 0.5) * px, (iy + 1.5) * py), boundmode=\"clamp\").x * (1 - f) + nearest(in1, vec((ix + 1.5) * px, (iy + 1.5) * py), boundmode=\"clamp\").x * f;\n\treturn top * (1 - g) + low * g;\n}\n// speed the opening edge gives the film here; the same thickness ahead as in the hole stage\nedge_push(p, dx, dy, r, gx, gy, px, py, reach) {\n\tfar = (0.035 - p) * reach / r;\n\ths = thick(gx + far * dx, gy + far * dy, px, py);\n\treturn 0.145 * clamp(sqrt(0.4 / max(hs, 0.05)), 0.8, 1.4) * exp(0 - max(p, 0) / 0.012);\n}\ncounts(age, p, low) {\n\treturn switch(age >= 0, 1, 0) * switch(age < 0.5, 1, 0) * switch(p < 0.0196, 1, 0) * switch(p < low, 1, 0);\n}\nthick_streams(z, clock) {\n\treturn clamp(0.5 * (sin(14.451326 * z + 0.4 + 0.31 * clock) + sin(25.761060 * z + 2.9 - 0.74 * clock) + sin(37.070793 * z + 5.1 + 1.12 * clock) + sin(51.522120 * z + 1.7 - 0.47 * clock) + sin(67.230083 * z + 3.8 + 0.88 * clock) + sin(84.194683 * z + 0.9 - 1.05 * clock)) - 0.1, 0, 1);\n}\nthin_streams(z, clock) {\n\treturn clamp(0.5 * (sin(18.221237 * z + 4.4 - 0.63 * clock) + sin(23.247786 * z + 1.2 + 0.97 * clock) + sin(41.469023 * z + 3.3 - 0.28 * clock) + sin(49.637164 * z + 5.7 + 1.17 * clock) + sin(70.999994 * z + 0.2 - 0.91 * clock) + sin(80.424772 * z + 2.4 + 0.52 * clock)) - 0.1, 0, 1);\n}\nfed(q, far, along, up, band, amount, clock) {\n\tk = switch(far < 0.12, exp(0 - far / band), 0) * amount * abs(up);\n\ts = switch(up > 0, thick_streams(along, clock), thin_streams(along, clock));\n\treturn q + k * s * (switch(up > 0, 0.6, 0.05) - q);\n}\nfresh_film(x, y, down, seed) {\n\twaves = sin(6.2831853 * (3.1 * x - 1.4 * y) + 1.13 * seed) + sin(6.2831853 * (-4.2 * x + 2.3 * y) + 2.37 * seed) + sin(6.2831853 * (1.7 * x + 4.6 * y) + 3.71 * seed) + sin(6.2831853 * (4.8 * x + 0.8 * y) + 4.93 * seed) + sin(6.2831853 * (-2.6 * x - 3.9 * y) + 5.59 * seed) + sin(6.2831853 * (0.9 * x - 2.8 * y) + 6.17 * seed) + sin(6.2831853 * (-3.7 * x + 1.1 * y) + 7.43 * seed) + sin(6.2831853 * (2.2 * x + 3.4 * y) + 8.89 * seed);\n\treturn clamp(0.05 + 0.45 * down + 0.02 * waves, 0.03, 2);\n}\nParam grid_w(512);\nParam grid_h(288);\nParam frame_dt(0.0166667);\nParam film_restart(0);\nParam start_seed(0);\nParam feed_clock(0);\nParam grav_x(0);\nParam grav_y(1);\nParam drain(0.5);\nParam feed(0.5);\nParam hold(1.5);\nParam src_picture(0);\nParam pic_taps(4);\nParam age_a(10000);\nParam age_b(10000);\nParam age_c(10000);\nParam age_d(10000);\n\nlong_side = max(grid_w, grid_h);\npx = 1 / grid_w;\npy = 1 / grid_h;\ngx = floor(norm.x * grid_w);\ngy = floor(norm.y * grid_h);\n\n// the push of the opening edges; where holes overlap, the innermost one counts\nsx = nearest(in2, vec(norm.x + px, norm.y), boundmode=\"clamp\") - nearest(in2, vec(norm.x - px, norm.y), boundmode=\"clamp\");\nsy = nearest(in2, vec(norm.x, norm.y + py), boundmode=\"clamp\") - nearest(in2, vec(norm.x, norm.y - py), boundmode=\"clamp\");\nwx = 0;\nwy = 0;\nsqueeze = 0;\nlow = 0.02;\np = nearest(in2, norm).x;\ndx = dot(sx, vec(1, 0, 0, 0));\ndy = dot(sy, vec(1, 0, 0, 0));\nr = sqrt(dx * dx + dy * dy) + 0.000000001;\non = counts(age_a, p, low);\npush = edge_push(p, dx, dy, r, gx, gy, px, py, long_side);\nwx = mix(wx, push * dx / r, on);\nwy = mix(wy, push * dy / r, on);\nsqueeze = mix(squeeze, switch(p > 0, push / 0.012, 0), on);\nlow = min(low, nearest(in3, norm).x);\np = nearest(in2, norm).y;\ndx = dot(sx, vec(0, 1, 0, 0));\ndy = dot(sy, vec(0, 1, 0, 0));\nr = sqrt(dx * dx + dy * dy) + 0.000000001;\non = counts(age_b, p, low);\npush = edge_push(p, dx, dy, r, gx, gy, px, py, long_side);\nwx = mix(wx, push * dx / r, on);\nwy = mix(wy, push * dy / r, on);\nsqueeze = mix(squeeze, switch(p > 0, push / 0.012, 0), on);\nlow = min(low, nearest(in3, norm).y);\np = nearest(in2, norm).z;\ndx = dot(sx, vec(0, 0, 1, 0));\ndy = dot(sy, vec(0, 0, 1, 0));\nr = sqrt(dx * dx + dy * dy) + 0.000000001;\non = counts(age_c, p, low);\npush = edge_push(p, dx, dy, r, gx, gy, px, py, long_side);\nwx = mix(wx, push * dx / r, on);\nwy = mix(wy, push * dy / r, on);\nsqueeze = mix(squeeze, switch(p > 0, push / 0.012, 0), on);\nlow = min(low, nearest(in3, norm).z);\np = nearest(in2, norm).w;\ndx = dot(sx, vec(0, 0, 0, 1));\ndy = dot(sy, vec(0, 0, 0, 1));\nr = sqrt(dx * dx + dy * dy) + 0.000000001;\non = counts(age_d, p, low);\npush = edge_push(p, dx, dy, r, gx, gy, px, py, long_side);\nwx = mix(wx, push * dx / r, on);\nwy = mix(wy, push * dy / r, on);\nsqueeze = mix(squeeze, switch(p > 0, push / 0.012, 0), on);\nlow = min(low, nearest(in3, norm).w);\n\n// the wall\nw4 = nearest(in6, norm);\nroom = dot(w4, vec(1, 0, 0, 0));\nfree = min(room * 4, 1);          // gray has slowed the flow already; only near black is the film held\n\n// where this liquid was one frame ago, in texels\nfx = gx - frame_dt * long_side * (sample(in4, norm, boundmode=\"clamp\").x + wx) * free;\nfy = gy - frame_dt * long_side * (sample(in4, norm, boundmode=\"clamp\").y + wy) * free;\nix = floor(fx);\niy = floor(fy);\nf = fx - ix;\ng = fy - iy;\na = f * f - 0.5 * f - 0.5 * f * f * f;\nb = 1 - 2.5 * f * f + 1.5 * f * f * f;\nc = 0.5 * f + 2 * f * f - 1.5 * f * f * f;\nd = 0.5 * f * f * f - 0.5 * f * f;\nya = (iy - 0.5) * py;\nyb = (iy + 0.5) * py;\nyc = (iy + 1.5) * py;\nyd = (iy + 2.5) * py;\nq = (g * g - 0.5 * g - 0.5 * g * g * g) * row(ix, ya, px, a, b, c, d) + (1 - 2.5 * g * g + 1.5 * g * g * g) * row(ix, yb, px, a, b, c, d) + (0.5 * g + 2 * g * g - 1.5 * g * g * g) * row(ix, yc, px, a, b, c, d) + (0.5 * g * g * g - 0.5 * g * g) * row(ix, yd, px, a, b, c, d);\nn00 = nearest(in1, vec((ix + 0.5) * px, yb), boundmode=\"clamp\").x;\nn10 = nearest(in1, vec((ix + 1.5) * px, yb), boundmode=\"clamp\").x;\nn01 = nearest(in1, vec((ix + 0.5) * px, yc), boundmode=\"clamp\").x;\nn11 = nearest(in1, vec((ix + 1.5) * px, yc), boundmode=\"clamp\").x;\nq = min(max(q, min(min(n00, n10), min(n01, n11))), max(max(n00, n10), max(n01, n11)));\nq = max(q, min(q * (1 + frame_dt * min(squeeze, 20)), 1));\n\n// spreading: the five-point sum at the same place, as straight-line weights on the same 16 texels\nmid = row(ix, yb, px, 1 - f, f - 4 * (1 - f), 1 - f - 4 * f, f) * (1 - g) + row(ix, yc, px, 1 - f, f - 4 * (1 - f), 1 - f - 4 * f, f) * g;\nrim = row(ix, ya, px, 0, 1 - f, f, 0) * (1 - g) + row(ix, yb, px, 0, 1 - f, f, 0) * g + row(ix, yc, px, 0, 1 - f, f, 0) * (1 - g) + row(ix, yd, px, 0, 1 - f, f, 0) * g;\nq = q + frame_dt * 0.000004 * long_side * long_side * (mid + rim);\n\n// draining\nh = max(q, 0);\nq = q - frame_dt * drain * 0.25 * h * h * sqrt(h);\n\n// feed: thick liquid from the edges that face up, thin patches from those that face down; the band widens with the film's height along gravity\nx = (gx + 0.5) / long_side;\ny = (gy + 0.5) / long_side;\nwide = grid_w / long_side;\nhigh = grid_h / long_side;\nband = 0.012 * (abs(grav_x) * wide + abs(grav_y) * high) / 0.5625;\namount = frame_dt * 8 * feed;\nq = fed(q, y, x, grav_y, band, amount, feed_clock);\nq = fed(q, high - y, x, 0 - grav_y, band, amount, feed_clock);\nq = fed(q, x, y, grav_x, band, amount, feed_clock);\nq = fed(q, wide - x, y, 0 - grav_x, band, amount, feed_clock);\n// and the same from the edges of the wall\nalong = x * grav_y - y * grav_x;\nq = q + amount * dot(w4, vec(0, 1, 0, 0)) * thick_streams(along, feed_clock) * (0.6 - q);\nq = q + amount * dot(w4, vec(0, 0, 1, 0)) * thin_streams(along, feed_clock) * (0.05 - q);\n\n// picture: bright = warm = thin\ntn = pic_taps * switch(src_picture >= 0.5, 1, 0);\nlum = 0;\nfor (j = 0; j < tn; j += 1) {\n\toy = ((j + 0.5) / pic_taps - 0.5) * py;\n\tfor (i = 0; i < tn; i += 1) {\n\t\tlum += dot(sample(in5, vec(norm.x + ((i + 0.5) / pic_taps - 0.5) * px, norm.y + oy), boundmode=\"clamp\"), vec(0.2126, 0.7152, 0.0722, 0));\n\t}\n}\nlum = lum / (pic_taps * pic_taps);\nlum = clamp(switch(abs(lum) < 1e30, lum, 0), 0, 1);\nq = q + switch(src_picture >= 0.5, 1, 0) * (1 - exp(0 - hold * frame_dt)) * (0.65 - 0.6 * lum - q);\n\n// new film inside the holes\nq = q + switch(low < 0, 1 - pow(0.7, frame_dt * 60), 0) * (0.04 - q);\nq = switch(abs(q) < 1e30, clamp(q, 0, 4), 0.3);\nfresh = switch(film_restart >= 0.5, 1, 0);\nout1 = vec(switch(max(fresh, switch(room < 0.02, 1, 0)) > 0.5, fresh_film(x, y, norm.y, start_seed), q), mix(low, 0.02, fresh), 0, 0);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 6,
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
						660.0,
						1140.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_film @adapt 0 @dim 512 288 @type float32",
					"varname": "#0_soap_film"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"outlettype": [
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
									"code": "// codebox_look.gen -- f_soap: what comes out, at the render size. First the film in color, second its thickness as gray (2 microns is white),\n// third the flow as an f_vecfield. Mirror: tests/modules/soap/soap_mirror.look().\n//\n// Inlets in order: anything of the render size (it only sets the size); the film (thickness, and distance to the nearest\n// hole's edge); the color table; the flow; the mask, any size (src_mask 1 when one is connected), which cuts all three pictures sharp.\n// grid_w x grid_h are the film's cells. Thickness and distances are read with a smooth 16-point curve: color changes fast with thickness, so\n// straight lines between cells would show as creases (plan P-9). The hole's edge is one film cell wide on either side.\n// The flow leaves in frame widths and heights a second times flow_gain; past full length the whole arrow is shortened, so it keeps its direction.\n// Bypass: black, black, no flow.\nrowt(ix, y, px, a, b, c, d) {\n\treturn a * nearest(in2, vec((ix - 0.5) * px, y), boundmode=\"clamp\") + b * nearest(in2, vec((ix + 0.5) * px, y), boundmode=\"clamp\") + c * nearest(in2, vec((ix + 1.5) * px, y), boundmode=\"clamp\") + d * nearest(in2, vec((ix + 2.5) * px, y), boundmode=\"clamp\");\n}\nParam grid_w(512);\nParam grid_h(288);\nParam flow_gain(1);\nParam src_mask(0);\nParam bypass_gate(0);\n\nlong_side = max(grid_w, grid_h);\npx = 1 / grid_w;\npy = 1 / grid_h;\nfx = norm.x * grid_w - 0.5;\nfy = norm.y * grid_h - 0.5;\nix = floor(fx);\niy = floor(fy);\nf = fx - ix;\ng = fy - iy;\na = f * f - 0.5 * f - 0.5 * f * f * f;\nb = 1 - 2.5 * f * f + 1.5 * f * f * f;\nc = 0.5 * f + 2 * f * f - 1.5 * f * f * f;\nd = 0.5 * f * f * f - 0.5 * f * f;\nga = g * g - 0.5 * g - 0.5 * g * g * g;\ngb = 1 - 2.5 * g * g + 1.5 * g * g * g;\ngc = 0.5 * g + 2 * g * g - 1.5 * g * g * g;\ngd = 0.5 * g * g * g - 0.5 * g * g;\nya = (iy - 0.5) * py;\nyb = (iy + 0.5) * py;\nyc = (iy + 1.5) * py;\nyd = (iy + 2.5) * py;\np = ga * rowt(ix, ya, px, a, b, c, d) + gb * rowt(ix, yb, px, a, b, c, d) + gc * rowt(ix, yc, px, a, b, c, d) + gd * rowt(ix, yd, px, a, b, c, d);\nh = clamp(dot(p, vec(1, 0, 0, 0)), 0, 4);\nlow = dot(p, vec(0, 1, 0, 0));\nedge = clamp(0.5 + low * long_side * 0.5, 0, 1);\n\nlight = dot(sample(in5, norm, boundmode=\"clamp\"), vec(0.2126, 0.7152, 0.0722, 0));\nlight = clamp(switch(abs(light) < 1e30, light, 0), 0, 1);\ncut = mix(1, light, switch(src_mask >= 0.5, 1, 0));\n\n// color: straight line between the table's two nearest texels, then linear light to screen values\nat = h * 511.75;\ni = floor(at);\nnear = nearest(in3, vec((i + 0.5) / 2048, 0.5), boundmode=\"clamp\");\nnext = nearest(in3, vec((i + 1.5) / 2048, 0.5), boundmode=\"clamp\");\ncol = pow(clamp(mix(near, next, at - i) * (edge * cut), 0, 1), vec(0.45454545, 0.45454545, 0.45454545, 1));\n\nu = sample(in4, norm, boundmode=\"clamp\").x * cut * flow_gain * long_side / grid_w;\nv = sample(in4, norm, boundmode=\"clamp\").y * cut * flow_gain * long_side / grid_h;\nfull = max(1, max(abs(u), abs(v)));\nlive = switch(bypass_gate >= 0.5, 0, 1);\ngray = min(h * 0.5, 1) * cut * live;\nout1 = col * vec(live, live, live, 0) + vec(0, 0, 0, 1);\nout2 = vec(gray, gray, gray, 1);\nout3 = vec(0.5 + 0.5 * live * u / full, 0.5 + 0.5 * live * v / full, 0.5, 1);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 5,
									"numoutlets": 3,
									"outlettype": [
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
							}
						]
					},
					"patching_rect": [
						660.0,
						1370.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_soap_look @adapt 0 @dim 640 640 @type float32",
					"varname": "#0_soap_look"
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
						1773.5,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "soap_autopattr"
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
						1553.5,
						260.0,
						190.0,
						172.0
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
						1773.5,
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
					"text": "Soap"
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
						1773.5,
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
						1785.5,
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
						1773.5,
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
						1785.5,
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
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "vecfield: pushes the film (optional)",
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
					"comment": "picture: its bright parts thin the film (optional)",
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
					"comment": "mask: white holds the film, black is wall (optional)",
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
					"text": "prepend param src_picture"
				}
			},
			{
				"box": {
					"id": "obj-108",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_mask"
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "What lights the film. White gives soap colors; Lamp is one yellow lamp, black and amber",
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
						42.0,
						21.0,
						70.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"White",
								"Lamp"
							],
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "light",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "light",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "light"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "lamp_on",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						410.0,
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
						36.0,
						18.0
					],
					"text": "Light",
					"textjustification": 0,
					"varname": "lbl_light"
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
					"hint": "How strongly thick film sinks and thin film rises. At 0 the film calms down",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_soap_carry::weight",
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
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "weight",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "weight",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "weight"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "weight",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						630.0,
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
						-5.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Weight",
					"textjustification": 1,
					"varname": "lbl_weight"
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
					"hint": "Turns the frame, in degrees: down moves, and new film comes in from the edges now on top",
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
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "tilt",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 3,
							"parameter_shortname": "tilt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "tilt"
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
					"text": "Tilt",
					"textjustification": 1,
					"varname": "lbl_tilt"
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
					"hint": "How fast the film gets thinner by itself. With Feed at 0 it goes black",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_soap_film::drain",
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
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "drain",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "drain",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "drain"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "drain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1100.0,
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
					"text": "Drain",
					"textjustification": 1,
					"varname": "lbl_drain"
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
					"hint": "How much new liquid runs in from the top edge",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_soap_film::feed",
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
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "feed",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "feed",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "feed"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "feed",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1100.0,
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
					"text": "Feed",
					"textjustification": 1,
					"varname": "lbl_feed"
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
					"hint": "How long a popped hole takes to close, in seconds",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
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
								3.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "heal",
							"parameter_mmax": 10.0,
							"parameter_mmin": 0.5,
							"parameter_modmode": 3,
							"parameter_shortname": "heal",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "heal"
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
					"text": "Heal",
					"textjustification": 1,
					"varname": "lbl_heal"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How firmly the picture on inlet 2 shapes the film. Does nothing without a picture",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_soap_film::hold",
					"parameter_enable": 1,
					"patching_rect": [
						698.0,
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
								1.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "hold",
							"parameter_mmax": 4.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "hold",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "hold"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "hold",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1100.0,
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
						-5.5,
						115.0,
						50.0,
						18.0
					],
					"text": "Hold",
					"textjustification": 1,
					"varname": "lbl_hold"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How hard the vecfield on inlet 1 pushes. Does nothing without one",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_soap_carry::force",
					"parameter_enable": 1,
					"patching_rect": [
						808.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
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
							"parameter_longname": "force",
							"parameter_mmax": 5.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "force",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "force"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "force",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						630.0,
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
						31.5,
						115.0,
						50.0,
						18.0
					],
					"text": "Push in",
					"textjustification": 1,
					"varname": "lbl_force"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Strength of outlet 2, how the film moves. Below 0 it points backward",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						918.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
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
							"parameter_longname": "flow",
							"parameter_mmax": 4.0,
							"parameter_mmin": -4.0,
							"parameter_modmode": 3,
							"parameter_shortname": "flow",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "flow"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "flow_gain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1330.0,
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
						68.5,
						115.0,
						50.0,
						18.0
					],
					"text": "Flow out",
					"textjustification": 1,
					"varname": "lbl_flow"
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
						1773.5,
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
					"id": "obj-48",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1773.5,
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
						1812.0,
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
						1812.0,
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
						1842.0,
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
					"id": "obj-raw-10",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						130.0,
						1762.0,
						50.0,
						22.0
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"id": "obj-raw-11",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 7,
					"outlettype": [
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
						1792.0,
						135.0,
						22.0
					],
					"text": "t b b b b b b b"
				}
			},
			{
				"box": {
					"id": "obj-raw-1",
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
						130.0,
						1892.0,
						300.0,
						22.0
					],
					"text": "v8 f_soap.js"
				}
			},
			{
				"box": {
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						290.0,
						1792.0,
						40.0,
						22.0
					],
					"text": "r dim"
				}
			},
			{
				"box": {
					"id": "obj-raw-13",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						530.0,
						1932.0,
						70.0,
						22.0
					],
					"text": "route grid"
				}
			},
			{
				"box": {
					"id": "obj-raw-14",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						1962.0,
						90.0,
						22.0
					],
					"text": "vexpr $i1 * 2"
				}
			},
			{
				"box": {
					"id": "obj-raw-20",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						2002.0,
						320.0,
						22.0
					],
					"text": "dim $1 $2"
				}
			},
			{
				"box": {
					"id": "obj-raw-21",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						2032.0,
						320.0,
						22.0
					],
					"text": "dim $1 $2, param grid_w $1, param grid_h $2"
				}
			},
			{
				"box": {
					"id": "obj-raw-22",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						2062.0,
						320.0,
						22.0
					],
					"text": "dim $3 $2, param axis_cells $1, param modes_kept $3"
				}
			},
			{
				"box": {
					"id": "obj-raw-23",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						2092.0,
						320.0,
						22.0
					],
					"text": "dim $3 $4, param axis_cells $2, param modes_kept $4"
				}
			},
			{
				"box": {
					"id": "obj-raw-24",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						2122.0,
						320.0,
						22.0
					],
					"text": "dim $3 $4, param grid_w $1, param grid_h $2, param modes_w $3, param modes_h $4"
				}
			},
			{
				"box": {
					"id": "obj-raw-25",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						2152.0,
						320.0,
						22.0
					],
					"text": "dim $3 $2, param axis_cells $2, param modes_kept $4"
				}
			},
			{
				"box": {
					"id": "obj-raw-26",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						2182.0,
						320.0,
						22.0
					],
					"text": "dim $1 $2, param axis_cells $1, param modes_kept $3"
				}
			},
			{
				"box": {
					"id": "obj-raw-27",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2002.0,
						320.0,
						22.0
					],
					"text": "dim $1 $2, param grid_w $1, param grid_h $2"
				}
			},
			{
				"box": {
					"id": "obj-raw-28",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2032.0,
						320.0,
						22.0
					],
					"text": "dim $1 $2"
				}
			},
			{
				"box": {
					"id": "obj-raw-29",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2062.0,
						320.0,
						22.0
					],
					"text": "dim $1 $2, param grid_w $1, param grid_h $2"
				}
			},
			{
				"box": {
					"id": "obj-raw-30",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2092.0,
						320.0,
						22.0
					],
					"text": "dim $1 $2"
				}
			},
			{
				"box": {
					"id": "obj-raw-31",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2122.0,
						320.0,
						22.0
					],
					"text": "dim $1 $2, param grid_w $1, param grid_h $2"
				}
			},
			{
				"box": {
					"id": "obj-raw-32",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2152.0,
						320.0,
						22.0
					],
					"text": "param grid_w $1, param grid_h $2"
				}
			},
			{
				"box": {
					"id": "obj-raw-40",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						1712.0,
						95.0,
						22.0
					],
					"text": "prepend tilt"
				}
			},
			{
				"box": {
					"id": "obj-raw-41",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						230.0,
						1712.0,
						95.0,
						22.0
					],
					"text": "prepend heal"
				}
			},
			{
				"box": {
					"id": "obj-raw-50",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						1682.0,
						105.0,
						22.0
					],
					"text": "prepend pop"
				}
			},
			{
				"box": {
					"id": "obj-raw-51",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						240.0,
						1682.0,
						105.0,
						22.0
					],
					"text": "prepend push"
				}
			},
			{
				"box": {
					"id": "obj-raw-52",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						350.0,
						1682.0,
						105.0,
						22.0
					],
					"text": "prepend pushsize"
				}
			},
			{
				"box": {
					"id": "obj-raw-53",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						460.0,
						1682.0,
						105.0,
						22.0
					],
					"text": "restart"
				}
			},
			{
				"box": {
					"id": "obj-raw-60",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						460.0,
						1642.0,
						24.0,
						24.0
					],
					"presentation": 1,
					"presentation_rect": [
						11.0,
						179.0,
						24.0,
						24.0
					],
					"varname": "restart_button",
					"hint": "Start over with a fresh film, thin at the top and thick at the bottom",
					"annotation": "Start over with a fresh film, thin at the top and thick at the bottom",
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
					"id": "obj-raw-61",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						490.0,
						1642.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-2.0,
						161.0,
						50.0,
						18.0
					],
					"text": "Restart",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"varname": "lbl_restart"
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"weight",
						"sink",
						0,
						2,
						5.5,
						0.0,
						"tilt",
						"roll_arrow",
						-180,
						180,
						42.5,
						0.0,
						"drain",
						"fall",
						0,
						1,
						79.5,
						0.0,
						"feed",
						"deposit",
						0,
						1,
						116.5,
						0.0,
						"heal",
						"gap_split",
						0.5,
						10,
						153.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						2192.0,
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
						"hold",
						"persist",
						0,
						4,
						9.0,
						0.0,
						"force",
						"push_arrows",
						0,
						5,
						46.0,
						0.0,
						"flow",
						"push_sign",
						-4,
						4,
						83.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						30.0,
						2212.0,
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
					"text": "s #0_src_picture",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						430.0,
						154.0,
						102.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_mask",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						154.0,
						84.0,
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
						1773.5,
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
					"text": "s #0_lamp_on",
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
					"text": "s #0_weight",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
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
					"text": "s #0_drain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						376.5,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_feed",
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
					"text": "s #0_hold",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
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
					"text": "s #0_force",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_flow_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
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
					"text": "r #0_lamp_on",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						382.0,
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
					"text": "r #0_src_mask",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						492.0,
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
					"text": "r #0_weight",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						602.0,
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
					"text": "r #0_force",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						602.0,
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
					"text": "r #0_src_picture",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1072.0,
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
					"text": "r #0_drain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1072.0,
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
					"text": "r #0_feed",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1072.0,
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
					"text": "r #0_hold",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1072.0,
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
					"text": "r #0_src_mask",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1302.0,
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
						190.0,
						1302.0,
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
					"text": "r #0_flow_gain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1302.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r11"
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
						669.5,
						1398.0,
						876.0,
						1398.0,
						876.0,
						1546.0,
						669.5,
						1546.0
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
					],
					"midpoints": [
						729.8333333333334,
						1401.0,
						888.0,
						1401.0,
						888.0,
						1543.0,
						739.5,
						1543.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-5",
						2
					],
					"destination": [
						"obj-202",
						0
					],
					"midpoints": [
						790.1666666666667,
						1404.0,
						900.0,
						1404.0,
						900.0,
						1540.0,
						809.5,
						1540.0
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
						"obj-53",
						2
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						664.0,
						790.1666666666667,
						664.0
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
						"obj-62",
						4
					],
					"midpoints": [
						439.5,
						98.0,
						23.0,
						98.0,
						23.0,
						1134.0,
						814.3,
						1134.0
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
						"obj-51",
						1
					],
					"midpoints": [
						609.5,
						98.0,
						18.0,
						98.0,
						18.0,
						554.0,
						850.5,
						554.0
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
						4
					],
					"midpoints": [
						609.5,
						98.0,
						13.0,
						98.0,
						13.0,
						1364.0,
						850.5,
						1364.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-107",
						1
					],
					"destination": [
						"obj-108",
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
						"obj-52",
						0
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						669.5,
						1108.0,
						912.0,
						1108.0,
						912.0,
						664.0,
						669.5,
						664.0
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
						"obj-52",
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
						3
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
						"obj-5",
						3
					],
					"midpoints": [
						669.5,
						1051.0,
						924.0,
						1051.0,
						924.0,
						1361.0,
						805.25,
						1361.0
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
					],
					"midpoints": [
						669.5,
						1514.0,
						936.0,
						1514.0,
						936.0,
						1238.0,
						669.5,
						1238.0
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
					],
					"midpoints": [
						669.5,
						1508.0,
						948.0,
						1508.0,
						948.0,
						1134.0,
						705.7,
						1134.0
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
						"obj-59",
						1
					],
					"midpoints": [
						669.5,
						1281.0,
						960.0,
						1281.0,
						960.0,
						1471.0,
						850.5,
						1471.0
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
						2
					],
					"midpoints": [
						669.5,
						1284.0,
						972.0,
						1284.0,
						972.0,
						1128.0,
						741.9,
						1128.0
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
					],
					"midpoints": [
						669.5,
						1338.0,
						984.0,
						1338.0,
						984.0,
						1134.0,
						669.5,
						1134.0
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
						"obj-61",
						1
					],
					"midpoints": [
						669.5,
						1171.0,
						996.0,
						1171.0,
						996.0,
						1301.0,
						850.5,
						1301.0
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
						"obj-53",
						1
					],
					"midpoints": [
						669.5,
						1174.0,
						1008.0,
						1174.0,
						1008.0,
						658.0,
						729.8333333333334,
						658.0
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
						"obj-60",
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
						"obj-5",
						1
					],
					"midpoints": [
						669.5,
						1168.0,
						1020.0,
						1168.0,
						1020.0,
						1364.0,
						714.75,
						1364.0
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
						2
					],
					"midpoints": [
						669.5,
						481.0,
						1032.0,
						481.0,
						1032.0,
						1361.0,
						760.0,
						1361.0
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
						"obj-53",
						3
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
						"obj-62",
						5
					],
					"midpoints": [
						669.5,
						594.0,
						1044.0,
						594.0,
						1044.0,
						1128.0,
						850.5,
						1128.0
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
						119.5,
						1840.0,
						8.0,
						1840.0,
						8.0,
						1364.0,
						669.5,
						1364.0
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
						6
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
						"obj-raw-11",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						139.5,
						1820.0,
						28.0,
						1820.0,
						28.0,
						1364.0,
						669.5,
						1364.0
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
						"obj-61",
						0
					],
					"midpoints": [
						158.83333333333334,
						1820.0,
						23.0,
						1820.0,
						23.0,
						1304.0,
						669.5,
						1304.0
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
						"obj-59",
						0
					],
					"midpoints": [
						178.16666666666666,
						1820.0,
						18.0,
						1820.0,
						18.0,
						1474.0,
						669.5,
						1474.0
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
						"obj-52",
						0
					],
					"midpoints": [
						197.5,
						1820.0,
						13.0,
						1820.0,
						13.0,
						1074.0,
						669.5,
						1074.0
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
						"obj-51",
						0
					],
					"midpoints": [
						216.83333333333331,
						1820.0,
						8.0,
						1820.0,
						8.0,
						554.0,
						669.5,
						554.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-11",
						5
					],
					"destination": [
						"obj-50",
						0
					],
					"midpoints": [
						236.16666666666669,
						1820.0,
						28.0,
						1820.0,
						28.0,
						444.0,
						669.5,
						444.0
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
						"obj-53",
						0
					],
					"midpoints": [
						139.5,
						1920.0,
						23.0,
						1920.0,
						23.0,
						664.0,
						669.5,
						664.0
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
						"obj-56",
						0
					],
					"midpoints": [
						195.7,
						1920.0,
						18.0,
						1920.0,
						18.0,
						894.0,
						669.5,
						894.0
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
						"obj-60",
						0
					],
					"midpoints": [
						251.9,
						1920.0,
						13.0,
						1920.0,
						13.0,
						1244.0,
						669.5,
						1244.0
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
						"obj-62",
						0
					],
					"midpoints": [
						308.1,
						1920.0,
						8.0,
						1920.0,
						8.0,
						1134.0,
						669.5,
						1134.0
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
						"obj-51",
						0
					],
					"midpoints": [
						420.5,
						1920.0,
						28.0,
						1920.0,
						28.0,
						554.0,
						669.5,
						554.0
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
						"obj-raw-1",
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
						"obj-raw-13",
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
					],
					"midpoints": [
						539.5,
						2030.0,
						23.0,
						2030.0,
						23.0,
						1074.0,
						669.5,
						1074.0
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
						"obj-53",
						0
					],
					"midpoints": [
						539.5,
						2060.0,
						18.0,
						2060.0,
						18.0,
						664.0,
						669.5,
						664.0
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
						"obj-54",
						0
					],
					"midpoints": [
						539.5,
						2090.0,
						13.0,
						2090.0,
						13.0,
						774.0,
						669.5,
						774.0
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
						"obj-55",
						0
					],
					"midpoints": [
						539.5,
						2120.0,
						8.0,
						2120.0,
						8.0,
						834.0,
						669.5,
						834.0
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
					],
					"midpoints": [
						539.5,
						2150.0,
						28.0,
						2150.0,
						28.0,
						894.0,
						669.5,
						894.0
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
						"obj-57",
						0
					],
					"midpoints": [
						539.5,
						2180.0,
						23.0,
						2180.0,
						23.0,
						954.0,
						669.5,
						954.0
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
						"obj-58",
						0
					],
					"midpoints": [
						539.5,
						2210.0,
						18.0,
						2210.0,
						18.0,
						1014.0,
						669.5,
						1014.0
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
						"obj-51",
						0
					],
					"midpoints": [
						879.5,
						2030.0,
						13.0,
						2030.0,
						13.0,
						554.0,
						669.5,
						554.0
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
						"obj-raw-28",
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
						"obj-59",
						0
					],
					"midpoints": [
						879.5,
						2060.0,
						8.0,
						2060.0,
						8.0,
						1474.0,
						669.5,
						1474.0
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
						"obj-60",
						0
					],
					"midpoints": [
						879.5,
						2090.0,
						28.0,
						2090.0,
						28.0,
						1244.0,
						669.5,
						1244.0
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
						"obj-61",
						0
					],
					"midpoints": [
						879.5,
						2120.0,
						23.0,
						2120.0,
						23.0,
						1304.0,
						669.5,
						1304.0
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
						"obj-62",
						0
					],
					"midpoints": [
						879.5,
						2150.0,
						18.0,
						2150.0,
						18.0,
						1134.0,
						669.5,
						1134.0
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
						"obj-5",
						0
					],
					"midpoints": [
						879.5,
						2180.0,
						13.0,
						2180.0,
						13.0,
						1364.0,
						669.5,
						1364.0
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
						"obj-raw-1",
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
						"obj-raw-1",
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
						"obj-raw-50",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-50",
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
						"obj-4",
						10
					],
					"destination": [
						"obj-raw-51",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-51",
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
						"obj-4",
						11
					],
					"destination": [
						"obj-raw-52",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-52",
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
						"obj-4",
						12
					],
					"destination": [
						"obj-raw-53",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-53",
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
						"obj-raw-60",
						0
					],
					"destination": [
						"obj-raw-53",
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
						"rt-s1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-108",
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
						"obj-48",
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
						"obj-38",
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
						"obj-41",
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
						"obj-44",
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
						"rt-r1",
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
					],
					"midpoints": [
						49.5,
						443.0,
						669.5,
						443.0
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
						49.5,
						553.0,
						669.5,
						553.0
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
						"obj-53",
						0
					],
					"midpoints": [
						49.5,
						663.0,
						669.5,
						663.0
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
						"obj-53",
						0
					],
					"midpoints": [
						199.5,
						663.0,
						669.5,
						663.0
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
						"obj-62",
						0
					],
					"midpoints": [
						49.5,
						1133.0,
						669.5,
						1133.0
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
						"obj-62",
						0
					],
					"midpoints": [
						199.5,
						1133.0,
						669.5,
						1133.0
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
					],
					"midpoints": [
						349.5,
						1133.0,
						669.5,
						1133.0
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
						"obj-62",
						0
					],
					"midpoints": [
						499.5,
						1133.0,
						669.5,
						1133.0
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
						49.5,
						1363.0,
						669.5,
						1363.0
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
						199.5,
						1363.0,
						669.5,
						1363.0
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
						349.5,
						1363.0,
						669.5,
						1363.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"light",
				"light",
				0
			],
			"obj-23": [
				"weight",
				"weight",
				0
			],
			"obj-26": [
				"tilt",
				"tilt",
				0
			],
			"obj-29": [
				"drain",
				"drain",
				0
			],
			"obj-32": [
				"feed",
				"feed",
				0
			],
			"obj-35": [
				"heal",
				"heal",
				0
			],
			"obj-38": [
				"hold",
				"hold",
				0
			],
			"obj-41": [
				"force",
				"force",
				0
			],
			"obj-44": [
				"flow",
				"flow",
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