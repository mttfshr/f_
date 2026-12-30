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
					"comment": "picture / control",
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
					"comment": "look",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2010.0,
						1466.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "vecfield: the flow velocity",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2080.0,
						1466.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-202",
					"maxclass": "outlet",
					"comment": "density",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2150.0,
						1466.0,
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
					"text": "route physics mode shape look buoyancy viscosity ripples flow threshold cut bend drop invert"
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
						2010.0,
						544.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_dhold @adapt 0 @dim 512 512 @type float32",
					"varname": "#0_rt_dhold"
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
						2010.0,
						1334.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_vhold @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rt_vhold"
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
									"code": "// codebox_seed.gen -- f_rt stage 0: the starting density. The render size, float32.\n// Mirror: tests/modules/rt/rt_mirror.seed().\n//\n// Inlets: first = the draw bang (unused), second = the optional picture at render size (all black when\n// unconnected, which bends nothing). Output: R = density in [0, 1], G B A = the carried color.\n//   - shape_mode 0 Down, 1 Ring, 2 Image (the picture's brightness is the density, its colors ride along)\n//   - Shape Down: a heavy slab with a rippled lower edge. Ring: a heavy ring rippled inside.\n//   - the domain is aspect wide and 1 high; ripple wave numbers are per frame height\n//   - the picture moves the edge by bend x 0.12 x (luminance - its mean along the undisturbed edge, 16 taps)\n//   - salt changes the four ripple phases; it advances on every drop\n//   - finger 1: a small disk of thin fluid with a lumpy edge. Image instead: the picture's parts darker than cut\n//     (from_light 1: lighter than 1 - cut) are the thin fluid, and the picture gives the colors\n//   - scalars only: components are read inline on sample()\nbright_at(x, y, flip) {\n\tpr = sample(in2, vec(x, y), boundmode=\"clamp\").x;\n\tpg = sample(in2, vec(x, y), boundmode=\"clamp\").y;\n\tpb = sample(in2, vec(x, y), boundmode=\"clamp\").z;\n\tpl = clamp(0.299 * pr + 0.587 * pg + 0.114 * pb, 0, 1);\n\treturn switch(flip >= 0.5, 1 - pl, pl);\n}\nrip(coord, m0, m1, m2, m3, p0, p1, p2, p3) {\n\tsm = 0.5 * sin(twopi * (m0 * coord + p0));\n\tsm += 0.7 * sin(twopi * (m1 * coord + p1));\n\tsm += sin(twopi * (m2 * coord + p2));\n\tsm += 0.6 * sin(twopi * (m3 * coord + p3));\n\treturn sm;\n}\n\nParam ripples(9);\nParam aspect(1);\nParam salt(0);\nParam shape_mode(0);\nParam finger(0);\nParam cut(0.35);\nParam from_light(0);\nParam bend(0);\n\nrn = floor(ripples + 0.5);        // whole waves, or the ring would not close\ns = min(aspect, 1);\nringed = switch(abs(shape_mode - 1) < 0.5, 1, 0);\nimaged = switch(shape_mode > 1.5, 1, 0);\np0 = fract(0.13 + salt * 0.6180340);\np1 = fract(0.61 + salt * 0.7548777);\np2 = fract(0.37 + salt * 0.5698403);\np3 = fract(0.82 + salt * 0.4301597);\n\n// picture: mean luminance along the undisturbed edge\nmsum = 0;\nfor (k = 0; k < 16; k += 1) {\n\ta = (k + 0.5) / 16;\n\tqx = switch(ringed >= 0.5, 0.5 + 0.27 * s / aspect * cos(twopi * a), a);\n\tqy = switch(ringed >= 0.5, 0.5 + 0.27 * s * sin(twopi * a), 0.4);\n\tmsum += 0.299 * sample(in2, vec(qx, qy), boundmode=\"clamp\").x;\n\tmsum += 0.587 * sample(in2, vec(qx, qy), boundmode=\"clamp\").y;\n\tmsum += 0.114 * sample(in2, vec(qx, qy), boundmode=\"clamp\").z;\n}\nlum = 0.299 * sample(in2, norm, boundmode=\"clamp\").x + 0.587 * sample(in2, norm, boundmode=\"clamp\").y + 0.114 * sample(in2, norm, boundmode=\"clamp\").z;\npush = 0.12 * bend * (lum - msum / 16);\n\n// slab: waves per frame height, times aspect, rounded\nm0 = max(1, floor((rn - 4) * aspect + 0.5));\nm1 = max(1, floor((rn - 1) * aspect + 0.5));\nm2 = max(1, floor((rn + 2) * aspect + 0.5));\nm3 = max(1, floor((rn + 4) * aspect + 0.5));\nedge = 0.4 + 0.004 * rip(norm.x, m0, m1, m2, m3, p0, p1, p2, p3) + push;\nslab = smoothstep(-0.006, 0.006, edge - norm.y) * smoothstep(0.03, 0.09, norm.y);\n\n// ring: waves around\nrx = (norm.x - 0.5) * aspect;\nry = norm.y - 0.5;\nr = sqrt(rx * rx + ry * ry);\nth = atan2(ry, rx + 0.0000001) / twopi;\nwr = rip(th, max(1, rn - 2), max(1, rn + 2), max(1, rn + 7), max(1, rn + 10), p0, p1, p2, p3);\ninner = (0.27 + 0.003 * wr - push) * s;\nring = smoothstep(-0.006, 0.006, r - inner) * smoothstep(-0.006, 0.006, 0.37 * s - r);\n\nd = switch(ringed >= 0.5, ring, slab);\n\n// image: the ripples wobble where the picture is read\nyy = norm.y - 0.004 * rip(norm.x, m0, m1, m2, m3, p0, p1, p2, p3);\npr = sample(in2, vec(norm.x, yy), boundmode=\"clamp\").x;\npg = sample(in2, vec(norm.x, yy), boundmode=\"clamp\").y;\npb = sample(in2, vec(norm.x, yy), boundmode=\"clamp\").z;\ndi = clamp(0.299 * pr + 0.587 * pg + 0.114 * pb, 0, 1);\n\nod = switch(imaged >= 0.5, di, d);\ncr = switch(imaged >= 0.5, pr, d);\ncg = switch(imaged >= 0.5, pg, d);\ncb = switch(imaged >= 0.5, pb, d);\n\nif (finger >= 0.5) {\n\tlump = rip(th, max(1, rn - 2), max(1, rn + 2), max(1, rn + 7), max(1, rn + 10), p0, p1, p2, p3) / 2.8;\n\tod = smoothstep(-0.006, 0.006, 0.05 * s * (1 + 0.03 * lump) - r);\n\tod = switch(imaged >= 0.5, clamp((cut - bright_at(norm.x, norm.y, from_light)) / 0.05, 0, 1), od);\n\tcr = switch(imaged >= 0.5, sample(in2, norm, boundmode=\"clamp\").x, od);\n\tcg = switch(imaged >= 0.5, sample(in2, norm, boundmode=\"clamp\").y, od);\n\tcb = switch(imaged >= 0.5, sample(in2, norm, boundmode=\"clamp\").z, od);\n}\nout1 = vec(od, cr, cg, cb);\n",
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
						2010.0,
						604.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_seed @adapt 0 @dim 512 512 @type float32",
					"varname": "#0_rt_seed"
				}
			},
			{
				"box": {
					"id": "obj-58",
					"maxclass": "newobj",
					"numinlets": 5,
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
									"code": "// codebox_dye.gen -- f_rt stage 1: carry the density with last frame's velocity, pour and drain, or take the\n// starting density on a drop. The render size, float32. Mirror: tests/modules/rt/rt_mirror.dye_step().\n//\n// Inlets: first = the draw bang (unused), second = the velocity state (R = u, B = v, 256x256), third = the\n// density of the last frame, fourth = the starting density from the seed stage, fifth = the picture at render size\n// (Image only: Pour feeds the whole picture, brightness and color as they are now, where it is at least as bright\n// as pour_thresh; no source band and no drain).\n//   - both reads are manual periodic 4-taps with wrapped integer indices\n//   - velocity is in domain units: x displacement is divided by aspect\n//   - src_ph is the pour ripple drift in turns (the patcher counts frames x 0.0007)\n//   - R is the density; G B A are the carried color, moved by the same read and left alone by pour and drain\n//   - selection uses switch(), not mix(): a NaN must not survive a drop\n//   - finger 1: the velocity input is only u', so the radial source is added here; departure points stop at the\n//     edge (no re-entry); R diffuses (from the last frame's 4 neighbors) and is held at 1 in the middle; no pour\n//   - finger 1 with Image: the input velocity is the whole flow (no source added), and R is held at least at the\n//     source strength of the picture as it is now\nParam load(0);\nParam dt(0.01);\nParam aspect(1);\nParam pour_on(0);\nParam shape_mode(0);\nParam src_ph(0);\nParam pour_thresh(0);\nParam finger(0);\nParam buoyancy(0.5);\nParam cut(0.35);\nParam from_light(0);\nParam dye_w(512);\nParam dye_h(512);\n\nN = 256;\n\n// velocity at this texel\nfx = norm.x * N - 0.5;\nfy = norm.y * N - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxa = (wrap(x0, 0, N) + 0.5) / N;\nxb = (wrap(x0 + 1, 0, N) + 0.5) / N;\nya = (wrap(y0, 0, N) + 0.5) / N;\nyb = (wrap(y0 + 1, 0, N) + 0.5) / N;\nu = mix(mix(nearest(in2, vec(xa, ya)).x, nearest(in2, vec(xb, ya)).x, tx), mix(nearest(in2, vec(xa, yb)).x, nearest(in2, vec(xb, yb)).x, tx), ty);\nv = mix(mix(nearest(in2, vec(xa, ya)).z, nearest(in2, vec(xb, ya)).z, tx), mix(nearest(in2, vec(xa, yb)).z, nearest(in2, vec(xb, yb)).z, tx), ty);\nu = switch(abs(u) < 1e30, u, 0);\nv = switch(abs(v) < 1e30, v, 0);\n\n// density at the departure point\nqx = norm.x - u * dt / aspect;\nqy = norm.y - v * dt;\nif (finger >= 0.5) {\n\tax = (norm.x - 0.5) * aspect;\n\tay = norm.y - 0.5;\n\ta0 = 0.05 * min(aspect, 1);\n\tk = switch(shape_mode > 1.5, 0, 0.00133 * buoyancy / dt / (twopi * max(ax * ax + ay * ay, a0 * a0)));\n\tqx = clamp(norm.x - (u + k * ax) * dt / aspect, 0.5 / dye_w, 1 - 0.5 / dye_w);\n\tqy = clamp(norm.y - (v + k * ay) * dt, 0.5 / dye_h, 1 - 0.5 / dye_h);\n}\npx = qx * dye_w - 0.5;\npy = qy * dye_h - 0.5;\nix0 = floor(px);\niy0 = floor(py);\nsx = px - ix0;\nsy = py - iy0;\nca = (wrap(ix0, 0, dye_w) + 0.5) / dye_w;\ncb = (wrap(ix0 + 1, 0, dye_w) + 0.5) / dye_w;\nra = (wrap(iy0, 0, dye_h) + 0.5) / dye_h;\nrb = (wrap(iy0 + 1, 0, dye_h) + 0.5) / dye_h;\nd = mix(mix(nearest(in3, vec(ca, ra)).x, nearest(in3, vec(cb, ra)).x, sx), mix(nearest(in3, vec(ca, rb)).x, nearest(in3, vec(cb, rb)).x, sx), sy);\nd = switch(abs(d) < 1e30, d, 0);\ncol_g = mix(mix(nearest(in3, vec(ca, ra)).y, nearest(in3, vec(cb, ra)).y, sx), mix(nearest(in3, vec(ca, rb)).y, nearest(in3, vec(cb, rb)).y, sx), sy);\ncol_b = mix(mix(nearest(in3, vec(ca, ra)).z, nearest(in3, vec(cb, ra)).z, sx), mix(nearest(in3, vec(ca, rb)).z, nearest(in3, vec(cb, rb)).z, sx), sy);\ncol_a = mix(mix(nearest(in3, vec(ca, ra)).w, nearest(in3, vec(cb, ra)).w, sx), mix(nearest(in3, vec(ca, rb)).w, nearest(in3, vec(cb, rb)).w, sx), sy);\ncol_g = switch(abs(col_g) < 1e30, col_g, 0);\ncol_b = switch(abs(col_b) < 1e30, col_b, 0);\ncol_a = switch(abs(col_a) < 1e30, col_a, 0);\n\nd_in = d;\ng_in = col_g;\nb_in = col_b;\na_in = col_a;\n\n// pour: a rippled source whose ripples drift, and a drain at the other side\ns = min(aspect, 1);\nrx = (norm.x - 0.5) * aspect;\nry = norm.y - 0.5;\nr = sqrt(rx * rx + ry * ry) / s;\nth = atan2(ry, rx + 0.0000001) / twopi;\n\nm0 = max(1, floor(5 * aspect + 0.5));\nm1 = max(1, floor(8 * aspect + 0.5));\nm2 = max(1, floor(13 * aspect + 0.5));\nwob = 0.5 * sin(twopi * (m0 * norm.x + src_ph));\nwob += 0.7 * sin(twopi * (m1 * norm.x - 1.7 * src_ph));\nwob += sin(twopi * (m2 * norm.x + 2.3 * src_ph));\nsrc_d = smoothstep(0.02, 0.04, norm.y) * smoothstep(-0.006, 0.006, 0.1 + 0.012 * wob - norm.y);\ndrn_d = smoothstep(0.86, 0.94, norm.y);\n\nwr = 0.5 * sin(twopi * (7 * th + src_ph));\nwr += 0.7 * sin(twopi * (11 * th - 1.7 * src_ph));\nwr += sin(twopi * (17 * th + 2.3 * src_ph));\nsrc_r = smoothstep(-0.006, 0.006, r - (0.34 + 0.008 * wr)) * smoothstep(-0.006, 0.006, 0.39 - r);\ndrn_r = 1 - smoothstep(0.08, 0.16, r);\n\nringed = switch(abs(shape_mode - 1) < 0.5, 1, 0);\nsrc = switch(ringed >= 0.5, src_r, src_d) * switch(pour_on >= 0.5, 1, 0);\ndrn = switch(ringed >= 0.5, drn_r, drn_d) * switch(pour_on >= 0.5, 1, 0);\nimaged = switch(shape_mode > 1.5, 1, 0);\npr = sample(in5, norm, boundmode=\"clamp\").x;\npg = sample(in5, norm, boundmode=\"clamp\").y;\npb = sample(in5, norm, boundmode=\"clamp\").z;\npl = clamp(0.299 * pr + 0.587 * pg + 0.114 * pb, 0, 1);\npt = switch(from_light >= 0.5, 1 - pl, pl);      // Invert: Thresh keeps the dark parts (Finger: the sources)\ngate = smoothstep(pour_thresh - 0.02, pour_thresh, pt) * switch(pour_on >= 0.5, 1, 0);\nwt = switch(imaged >= 0.5, 0.005 * gate, 0.15 * src);\nd = d + (switch(imaged >= 0.5, pl, 1) - d) * wt;\nwc = switch(imaged >= 0.5, wt, 0);\ncol_g += (pr - col_g) * wc;\ncol_b += (pg - col_b) * wc;\ncol_a += (pb - col_a) * wc;\nd = d * (1 - 0.08 * drn * (1 - imaged));\nif (finger >= 0.5) {\n\tlx = 0.5 / dye_w;\n\tly = 0.5 / dye_h;\n\tc0 = nearest(in3, norm).x;\n\tlap = nearest(in3, vec(clamp(norm.x - 1.0 / dye_w, lx, 1 - lx), norm.y)).x + nearest(in3, vec(clamp(norm.x + 1.0 / dye_w, lx, 1 - lx), norm.y)).x;\n\tlap += nearest(in3, vec(norm.x, clamp(norm.y - 1.0 / dye_h, ly, 1 - ly))).x + nearest(in3, vec(norm.x, clamp(norm.y + 1.0 / dye_h, ly, 1 - ly))).x;\n\tlap -= 4 * c0;\n\td = d_in + min(0.02 * (dye_h / 512.0) * (dye_h / 512.0), 0.2) * lap;\n\td = switch(abs(d) < 1e30, clamp(d, 0, 1), 0);\n\td = switch(imaged >= 0.5, max(d, clamp((cut - pt) / 0.05, 0, 1)), switch(r * s < 0.8 * 0.05 * s, 1, d));\n\tcol_g = switch(imaged >= 0.5, g_in, d);\n\tcol_b = switch(imaged >= 0.5, b_in, d);\n\tcol_a = switch(imaged >= 0.5, a_in, d);\n}\nout1 = vec(switch(load >= 0.5, nearest(in4, norm).x, d), switch(load >= 0.5, nearest(in4, norm).y, col_g),\n           switch(load >= 0.5, nearest(in4, norm).z, col_b), switch(load >= 0.5, nearest(in4, norm).w, col_a));\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 5,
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
						2010.0,
						714.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_dye @adapt 0 @dim 512 512 @type float32",
					"varname": "#0_rt_dye"
				}
			},
			{
				"box": {
					"id": "obj-59",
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
									"code": "// codebox_adv.gen -- f_rt stage 2: self-advect the velocity and add buoyancy from the density; zero on a drop.\n// 256x256 float32. Mirror: tests/modules/rt/rt_mirror.adv().\n//\n// Inlets: first = the new density (the render size, from the dye stage; it also triggers the pass), second = the velocity\n// state of the last frame (R = u, B = v). Output: vec(u, 0, v, 0), domain units (frame heights).\n//   - buoyancy is the dial 0..1 -> 0..0.0048 velocity per frame at density 1; gravity is down, or toward the\n//     center on a ring, fading out at the middle\n//   - the velocity is a manual periodic 4-tap (as in f_vf_fluid); the density is the 2x2 average\n//   - finger 1: out R is the vorticity w of Darcy flow (viscosity exp(R (1 - c)), static roughness k), taken half\n//     way from last frame's (velocity input G): w = -(grad(ln mu - ln k) x (U + u')). G B A = 0\n//   - finger 1 with Image (shape_mode 2): the third input is the picture, the velocity state is the whole flow, and\n//     B = the divergence wanted in the sources, A = the sink weight (spec balances the two)\nbright_at(x, y, flip) {\n\tpr = sample(in3, vec(x, y), boundmode=\"clamp\").x;\n\tpg = sample(in3, vec(x, y), boundmode=\"clamp\").y;\n\tpb = sample(in3, vec(x, y), boundmode=\"clamp\").z;\n\tpl = clamp(0.299 * pr + 0.587 * pg + 0.114 * pb, 0, 1);\n\treturn switch(flip >= 0.5, 1 - pl, pl);\n}\nsrc_of(pt, cut) {\n\treturn clamp((cut - pt) / 0.05, 0, 1);\n}\nsink_of(pt, cut) {\n\tfar = clamp((pt - cut) / max(1 - cut, 0.001), 0, 1);\n\treturn (1 - clamp((cut - pt) / 0.05, 0, 1)) * far * far * far * far;\n}\ndens(x, y) {\n\th = 0.5 / 512.0;\n\ttot = nearest(in1, vec(wrap(x - h, 0, 1), wrap(y - h, 0, 1))).x + nearest(in1, vec(wrap(x + h, 0, 1), wrap(y - h, 0, 1))).x;\n\ttot += nearest(in1, vec(wrap(x - h, 0, 1), wrap(y + h, 0, 1))).x + nearest(in1, vec(wrap(x + h, 0, 1), wrap(y + h, 0, 1))).x;\n\treturn tot * 0.25;\n}\nrough(x, y, rp, asp, sl) {\n\tsm = 0;\n\tfor (i = 0; i < 12; i += 1) {\n\t\tturn = fract(i * 0.6180340 + 0.11);\n\t\twsize = floor(rp + 0.5) * (1.3 + 1.4 * fract(i * 0.7548777 + 0.29));\n\t\twx = floor(wsize * cos(twopi * turn) * asp + 0.5);\n\t\twy = floor(wsize * sin(twopi * turn) + 0.5);\n\t\tph = fract(i * 0.5698403 + sl * (0.4301597 + 0.0731 * i));\n\t\tsm += sin(twopi * fract(wx * x + wy * y + ph));\n\t}\n\treturn sm * 0.25 * sqrt(2.0 / 12.0);\n}\n\nParam load(0);\nParam dt(0.01);\nParam aspect(1);\nParam buoyancy(0.5);\nParam shape_mode(0);\nParam finger(0);\nParam viscosity(0.3);\nParam ripples(9);\nParam salt(0);\nParam cut(0.35);\nParam from_light(0);\n\nN = 256;\nu = nearest(in2, norm).x;\nv = nearest(in2, norm).z;\n\nfx = (norm.x - u * dt / aspect) * N - 0.5;\nfy = (norm.y - v * dt) * N - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxa = (wrap(x0, 0, N) + 0.5) / N;\nxb = (wrap(x0 + 1, 0, N) + 0.5) / N;\nya = (wrap(y0, 0, N) + 0.5) / N;\nyb = (wrap(y0 + 1, 0, N) + 0.5) / N;\nau = mix(mix(nearest(in2, vec(xa, ya)).x, nearest(in2, vec(xb, ya)).x, tx), mix(nearest(in2, vec(xa, yb)).x, nearest(in2, vec(xb, yb)).x, tx), ty);\nav = mix(mix(nearest(in2, vec(xa, ya)).z, nearest(in2, vec(xb, ya)).z, tx), mix(nearest(in2, vec(xa, yb)).z, nearest(in2, vec(xb, yb)).z, tx), ty);\n\nh = 0.5 / 512.0;\nrho = nearest(in1, vec(norm.x - h, norm.y - h)).x + nearest(in1, vec(norm.x + h, norm.y - h)).x;\nrho += nearest(in1, vec(norm.x - h, norm.y + h)).x + nearest(in1, vec(norm.x + h, norm.y + h)).x;\nrho = rho * 0.25;\n\ns = min(aspect, 1);\nrx = (norm.x - 0.5) * aspect;\nry = norm.y - 0.5;\nr = sqrt(rx * rx + ry * ry);\nw = smoothstep(0.02 * s, 0.12 * s, r);\nringed = switch(abs(shape_mode - 1) < 0.5, 1, 0);\ngx = switch(ringed >= 0.5, 0 - rx / (r + 0.000001) * w, 0);\ngy = switch(ringed >= 0.5, 0 - ry / (r + 0.000001) * w, 1);\n\nforce = 0.0048 * buoyancy * rho;\n// Invert in Image: dark is heavy. The same flow as density 1 - rho (the uniform part is projected out), and live\nforce = force * switch(shape_mode > 1.5 && from_light >= 0.5, -1, 1);\nsrc_b = 0;\nsink_a = 0;\nnu = switch(load >= 0.5, 0, au + force * gx);\nnv = switch(load >= 0.5, 0, av + force * gy);\nif (finger >= 0.5) {\n\tratio = 2 + 2 * viscosity;\n\tstep_x = 1.0 / N;\n\txm = wrap(norm.x - step_x, 0, 1);\n\txp = wrap(norm.x + step_x, 0, 1);\n\tym = wrap(norm.y - step_x, 0, 1);\n\typ = wrap(norm.y + step_x, 0, 1);\n\tlx = 0 - ratio * (dens(xp, norm.y) - dens(xm, norm.y)) - (rough(xp, norm.y, ripples, aspect, salt) - rough(xm, norm.y, ripples, aspect, salt));\n\tly = 0 - ratio * (dens(norm.x, yp) - dens(norm.x, ym)) - (rough(norm.x, yp, ripples, aspect, salt) - rough(norm.x, ym, ripples, aspect, salt));\n\tlx = lx * N / (2 * aspect);\n\tly = ly * N / 2;\n\ta0 = 0.05 * s;\n\tk = switch(shape_mode > 1.5, 0, 0.00133 * buoyancy / dt / (twopi * max(r * r, a0 * a0)));\n\tif (shape_mode > 1.5) {\n\t\t// 4 reads per texel (a single read of a larger picture is nearest-like on the GPU)\n\t\thp = 0.5 / 512.0;\n\t\tp1 = bright_at(norm.x - hp, norm.y - hp, from_light);\n\t\tp2 = bright_at(norm.x + hp, norm.y - hp, from_light);\n\t\tp3 = bright_at(norm.x - hp, norm.y + hp, from_light);\n\t\tp4 = bright_at(norm.x + hp, norm.y + hp, from_light);\n\t\tamp = switch(load >= 0.5, 0, 0.032 * buoyancy / dt);\n\t\tsrc_b = amp * 0.25 * (src_of(p1, cut) + src_of(p2, cut) + src_of(p3, cut) + src_of(p4, cut));\n\t\tsink_a = amp * 0.25 * (sink_of(p1, cut) + sink_of(p2, cut) + sink_of(p3, cut) + sink_of(p4, cut));\n\t}\n\twnew = 0 - (lx * (v + k * ry) - ly * (u + k * rx));\n\twold = nearest(in2, norm).y;\n\tnu = switch(load >= 0.5, 0, wold + 0.5 * (wnew - wold));\n\tnv = 0;\n}\nout1 = vec(nu, 0, switch(finger >= 0.5, src_b, nv), sink_a);\n",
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
						2010.0,
						824.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_adv @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rt_adv"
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
									"code": "// codebox_dft_fx.gen -- f_rt stage 3: forward DFT along x.\n// GENERATED by src/f_rt/gen_dft.py from f_vf_fluid's DFT template -- edit the template, not this file.\n// Mirror: tests/math/test_fft_separable.pass_dft(axis=\"x\", inverse=0).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.x * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec((n + 0.5) / N, norm.y);\n\tang = 0 - twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3);\n",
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
						2010.0,
						934.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_fx @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rt_fx"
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
									"code": "// codebox_dft_fy.gen -- f_rt stage 4: forward DFT along y.\n// GENERATED by src/f_rt/gen_dft.py from f_vf_fluid's DFT template -- edit the template, not this file.\n// Mirror: tests/math/test_fft_separable.pass_dft(axis=\"y\", inverse=0).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.y * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec(norm.x, (n + 0.5) / N);\n\tang = 0 - twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3);\n",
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
						2010.0,
						994.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_fy @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rt_fy"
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
									"code": "// codebox_spec.gen -- f_rt stage 5: projection, then viscosity and drag decay, mean flow zeroed. 256x256 float32.\n// Mirror: tests/modules/rt/rt_mirror.spec().\n//\n// f_vf_fluid's spec on a domain aspect wide and 1 high: kx = 2 pi mx / aspect, ky = 2 pi my.\n// Packing: R,G = Re,Im of u-hat; B,A = Re,Im of v-hat. The viscosity dial 0..1 maps to 0.03..0.20 of\n// f_vf_fluid's viscosity, whose per-frame coefficient is 0.0016 * viscosity^3.\n// finger 1: in R, G is the spectrum of the vorticity w. Out u-hat = (i ky, -i kx) w-hat / k^2, with i w-hat added to\n// u so that w comes back in the imaginary part of u (ix keeps it). No decay.\n// B, A in: the spectrum of source + i sink (two real fields, zero outside Image). They are separated with the mirrored\n// bin, the sink is scaled by the ratio of their means (bin 0, at most 10), and -i k Q / k^2 is added.\nParam finger(0);\nParam viscosity(0.3);\nParam aspect(1);\nParam drag(0.5);\nParam dt(0.01);\n\nN = 256;\nbx = floor(norm.x * N);\nby = floor(norm.y * N);\nmx = switch(bx < N * 0.5, bx, bx - N);\nmy = switch(by < N * 0.5, by, by - N);\nkx = twopi * mx / aspect;\nky = twopi * my;\nk2 = kx * kx + ky * ky;\nkxo = switch(abs(mx) == N * 0.5, 0, kx);\nkyo = switch(abs(my) == N * 0.5, 0, ky);\nk2o = kxo * kxo + kyo * kyo;\nik2 = switch(k2o > 0, 1 / max(k2o, 1e-30), 0);\n\nur = nearest(in1, norm).x;\nui = nearest(in1, norm).y;\nvr = nearest(in1, norm).z;\nvi = nearest(in1, norm).w;\n\ndr = (kxo * ur + kyo * vr) * ik2;\ndi = (kxo * ui + kyo * vi) * ik2;\n\nsv = 0.03 + 0.17 * viscosity;\nnu_dt = 0.0016 * sv * sv * sv;\ndc = (1 - step(0.5, bx)) * (1 - step(0.5, by));\ng = exp(0 - (nu_dt * k2 + drag * dt)) * (1 - dc);\nout1 = vec((ur - kxo * dr) * g, (ui - kxo * di) * g, (vr - kyo * dr) * g, (vi - kyo * di) * g);\nif (finger >= 0.5) {\n\tback = vec((mod(N - bx, N) + 0.5) / N, (mod(N - by, N) + 0.5) / N);\n\tmr = nearest(in1, back).z;\n\tmi = nearest(in1, back).w;\n\ts0 = nearest(in1, vec(0.5 / N, 0.5 / N)).z;\n\tk0 = nearest(in1, vec(0.5 / N, 0.5 / N)).w;\n\tratio = switch(k0 > 0.000000001, min(s0 / max(k0, 0.000000001), 10), 0);\n\tqr = 0.5 * (vr + mr) - ratio * 0.5 * (vi + mi);\n\tqi = 0.5 * (vi - mi) + ratio * 0.5 * (vr - mr);\n\tout1 = vec(0 - kyo * ui * ik2 - ui + kxo * qi * ik2, kyo * ur * ik2 + ur - kxo * qr * ik2,\n\t           kxo * ui * ik2 + kyo * qi * ik2, 0 - kxo * ur * ik2 - kyo * qr * ik2);\n}\n",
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
						2010.0,
						1054.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_spec @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rt_spec"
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
									"code": "// codebox_dft_iy.gen -- f_rt stage 6: inverse DFT along y.\n// GENERATED by src/f_rt/gen_dft.py from f_vf_fluid's DFT template -- edit the template, not this file.\n// Mirror: tests/math/test_fft_separable.pass_dft(axis=\"y\", inverse=1).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nN = 256;\nk = floor(norm.y * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec(norm.x, (n + 0.5) / N);\n\tang = twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\nout1 = vec(acc0, acc1, acc2, acc3) / N;\n",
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
						2010.0,
						1164.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_iy @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rt_iy"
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
									"code": "// codebox_dft_ix.gen -- f_rt stage 7: inverse DFT along x, real part + NaN/Inf guard.\n// GENERATED by src/f_rt/gen_dft.py from f_vf_fluid's DFT template -- edit the template, not this file.\n// Mirror: tests/math/test_fft_separable.pass_dft(axis=\"x\", inverse=1).\n//\n// Packing (float32 RGBA): R,G = Re,Im of u; B,A = Re,Im of v.\n// Carried findings (bench-verified 2026-09-22/23):\n//   - integer bin index is floor(norm * N), NOT `cell` (= norm*(dim-1) on jit.gl.pix)\n//   - nearest() at texel centers, twiddle index mod(k*n, N) before the angle\n//   - components accessed inline on nearest(), never on a stored vector\n//   - a NaN/Inf guard must use abs(x) < 1e30 (NaN == NaN is TRUE on this GPU)\n//   - no unary minus in front of a product/parenthesis: write `0 - ...` (GenExpr mis-parses it)\n\nParam finger(0);\nN = 256;\nk = floor(norm.x * N);\n\nacc0 = 0;\nacc1 = 0;\nacc2 = 0;\nacc3 = 0;\n\nfor (n = 0; n < 256; n += 1) {\n\tuv = vec((n + 0.5) / N, norm.y);\n\tang = twopi * mod(k * n, N) / N;\n\tc = cos(ang);\n\ts = sin(ang);\n\tacc0 += nearest(in1, uv).x * c - nearest(in1, uv).y * s;\n\tacc1 += nearest(in1, uv).x * s + nearest(in1, uv).y * c;\n\tacc2 += nearest(in1, uv).z * c - nearest(in1, uv).w * s;\n\tacc3 += nearest(in1, uv).z * s + nearest(in1, uv).w * c;\n}\n\n// inverse along x is the last transform: keep only the real parts (drops the\n// numerical imaginary residue every frame) and zap non-finite values, so a NaN\n// can never persist in the feedback loop.\nru = acc0 / N;\nrv = acc2 / N;\nru = switch(abs(ru) < 1e30, ru, 0);\nrv = switch(abs(rv) < 1e30, rv, 0);\n// f_rt, finger 1: keep the imaginary part of u (the vorticity w) in G\nwi = acc1 / N;\nwi = switch(abs(wi) < 1e30, wi, 0);\nout1 = vec(ru, switch(finger >= 0.5, wi, 0), rv, 0);\n",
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
						2010.0,
						1224.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_ix @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_rt_ix"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 3,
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
									"code": "// codebox_enc.gen -- f_rt stage 8: the three outlets at render size, and the bypass gate.\n// Mirror: tests/modules/rt/rt_mirror.enc().\n//\n// Inlets: first = the draw bang (unused), second = the velocity state (R = u, B = v, 256x256), third = the\n// density (the render size; R = density, G B A = carried color). Outlets: the look (color ramp, the picture's carried\n// colors when shape_mode is Image, or gray), the velocity as an f_vecfield, the density.\n//   - both upsamples are manual periodic 4-taps\n//   - finger 1: the velocity input is only u', so the radial source is added to outlet 1; an Image look is the\n//     carried colors, the thin fluid in the color it brought from its source; Image adds no source to outlet 1\n//   - the velocity is in frame heights; outlet 1's x is a fraction of the frame width, so it is divided by aspect\n//   - flow_gain clips by rescaling the whole vector, so the direction is kept\nParam gray_on(0);\nParam shape_mode(0);\nParam flow_gain(1);\nParam bypass_gate(0);\nParam finger(0);\nParam buoyancy(0.5);\nParam aspect(1);\nParam dt(0.01);\n\nParam dye_w(512);\nParam dye_h(512);\n\nN = 256;\n\nfx = norm.x * N - 0.5;\nfy = norm.y * N - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxa = (wrap(x0, 0, N) + 0.5) / N;\nxb = (wrap(x0 + 1, 0, N) + 0.5) / N;\nya = (wrap(y0, 0, N) + 0.5) / N;\nyb = (wrap(y0 + 1, 0, N) + 0.5) / N;\nu = mix(mix(nearest(in2, vec(xa, ya)).x, nearest(in2, vec(xb, ya)).x, tx), mix(nearest(in2, vec(xa, yb)).x, nearest(in2, vec(xb, yb)).x, tx), ty);\nv = mix(mix(nearest(in2, vec(xa, ya)).z, nearest(in2, vec(xb, ya)).z, tx), mix(nearest(in2, vec(xa, yb)).z, nearest(in2, vec(xb, yb)).z, tx), ty);\nu = switch(abs(u) < 1e30, u, 0);\nv = switch(abs(v) < 1e30, v, 0);\n\npx = norm.x * dye_w - 0.5;\npy = norm.y * dye_h - 0.5;\nix0 = floor(px);\niy0 = floor(py);\nsx = px - ix0;\nsy = py - iy0;\nca = (wrap(ix0, 0, dye_w) + 0.5) / dye_w;\ncb = (wrap(ix0 + 1, 0, dye_w) + 0.5) / dye_w;\nra = (wrap(iy0, 0, dye_h) + 0.5) / dye_h;\nrb = (wrap(iy0 + 1, 0, dye_h) + 0.5) / dye_h;\nd = mix(mix(nearest(in3, vec(ca, ra)).x, nearest(in3, vec(cb, ra)).x, sx), mix(nearest(in3, vec(ca, rb)).x, nearest(in3, vec(cb, rb)).x, sx), sy);\nd = switch(abs(d) < 1e30, d, 0);\n\n// color ramp: stops at 0, 0.2, 0.5, 0.8, 1\na = clamp(d / 0.2, 0, 1);\nb = clamp((d - 0.2) / 0.3, 0, 1);\nc = clamp((d - 0.5) / 0.3, 0, 1);\nhi = clamp((d - 0.8) / 0.2, 0, 1);\ncr = mix(mix(mix(mix(6.0 / 255.0, 30.0 / 255.0, a), 190.0 / 255.0, b), 250.0 / 255.0, c), 1.0, hi);\ncg = mix(mix(mix(mix(8.0 / 255.0, 40.0 / 255.0, a), 60.0 / 255.0, b), 160.0 / 255.0, c), 236.0 / 255.0, hi);\ncl = mix(mix(mix(mix(20.0 / 255.0, 110.0 / 255.0, a), 40.0 / 255.0, b), 50.0 / 255.0, c), 190.0 / 255.0, hi);\n// image: the carried colors, the same 4 taps\nimg_r = mix(mix(nearest(in3, vec(ca, ra)).y, nearest(in3, vec(cb, ra)).y, sx), mix(nearest(in3, vec(ca, rb)).y, nearest(in3, vec(cb, rb)).y, sx), sy);\nimg_g = mix(mix(nearest(in3, vec(ca, ra)).z, nearest(in3, vec(cb, ra)).z, sx), mix(nearest(in3, vec(ca, rb)).z, nearest(in3, vec(cb, rb)).z, sx), sy);\nimg_b = mix(mix(nearest(in3, vec(ca, ra)).w, nearest(in3, vec(cb, ra)).w, sx), mix(nearest(in3, vec(ca, rb)).w, nearest(in3, vec(cb, rb)).w, sx), sy);\nimaged = switch(shape_mode > 1.5, 1, 0);\n\nlr = switch(gray_on >= 0.5, d, switch(imaged >= 0.5, img_r, cr));\nlg = switch(gray_on >= 0.5, d, switch(imaged >= 0.5, img_g, cg));\nlb = switch(gray_on >= 0.5, d, switch(imaged >= 0.5, img_b, cl));\n\nif (finger >= 0.5) {\n\tax = (norm.x - 0.5) * aspect;\n\tay = norm.y - 0.5;\n\ta0 = 0.05 * min(aspect, 1);\n\tk = switch(imaged >= 0.5, 0, 0.00133 * buoyancy / dt / (twopi * max(ax * ax + ay * ay, a0 * a0)));\n\tu = u + k * ax;\n\tv = v + k * ay;\n}\ngu = flow_gain * u / aspect;\ngv = flow_gain * v;\nkk = 1 / max(max(abs(gu), abs(gv)), 1);\n\noff = switch(bypass_gate >= 0.5, 1, 0);\nout1 = vec(lr * (1 - off), lg * (1 - off), lb * (1 - off), 1);\nout2 = vec(switch(off >= 0.5, 0.5, 0.5 + 0.5 * gu * kk), switch(off >= 0.5, 0.5, 0.5 + 0.5 * gv * kk), 0.5, 1);\nout3 = vec(d * (1 - off), d * (1 - off), d * (1 - off), 1);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 3,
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
						2010.0,
						1394.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_rt_enc @adapt 0 @type float32",
					"varname": "#0_rt_enc"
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
						2710.4991349455076,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "rt_autopattr"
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
						2490.4991349455076,
						260.0,
						190.0,
						190.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						206.7,
						271.0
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
						2710.4991349455076,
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
					"text": "Rayleigh-Taylor"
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
						2710.4991349455076,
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
						2710.4991349455076,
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
						2722.4991349455076,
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
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Weight: heavy fluid falls through light. Finger: thin fluid is pushed from the middle into thick and branches (the picture, in Image). Takes full effect at the next drop",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_rt_seed::finger",
					"parameter_enable": 1,
					"patching_rect": [
						30.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						54.0,
						21.0,
						70.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Weight",
								"Finger"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "finger",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "finger",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "finger"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "finger",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						564.0,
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
					"attr": "finger",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						674.0,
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
					"attr": "finger",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						784.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-702",
					"maxclass": "attrui",
					"attr": "finger",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1014.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-703",
					"maxclass": "attrui",
					"attr": "finger",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						1184.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-704",
					"maxclass": "attrui",
					"attr": "finger",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						1354.0,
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
						48.0,
						18.0
					],
					"text": "Physics",
					"textjustification": 0,
					"varname": "lbl_finger"
				}
			},
			{
				"box": {
					"id": "obj-23",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Drop: one clean release. Pour: heavy fluid is fed on one side and drained on the other, so it never stops. No effect in Finger",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_rt_dye::pour_on",
					"parameter_enable": 1,
					"patching_rect": [
						140.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						36.0,
						41.0,
						70.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Drop",
								"Pour"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "pour_on",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "pour_on",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "pour_on"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "pour_on",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						674.0,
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
						30.0,
						18.0
					],
					"text": "Mode",
					"textjustification": 0,
					"varname": "lbl_pour_on"
				}
			},
			{
				"box": {
					"id": "obj-26",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Down: a heavy slab falling down the frame. Ring: a heavy ring with fingers growing inward. Image: the picture on the inlet is the fluid, bright parts heavy, colors carried (Pour keeps feeding it in, see Thresh). Takes full effect at the next drop",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_rt_seed::shape_mode",
					"parameter_enable": 1,
					"patching_rect": [
						250.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						42.0,
						61.0,
						70.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Down",
								"Ring",
								"Image"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "shape_mode",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "shape_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "shape_mode"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "shape_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						564.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-705",
					"maxclass": "attrui",
					"attr": "shape_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						674.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-706",
					"maxclass": "attrui",
					"attr": "shape_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						784.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-707",
					"maxclass": "attrui",
					"attr": "shape_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						1354.0,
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
						6.0,
						59.0,
						36.0,
						18.0
					],
					"text": "Shape",
					"textjustification": 0,
					"varname": "lbl_shape_mode"
				}
			},
			{
				"box": {
					"id": "obj-29",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "What the first outlet shows: the density through a color ramp, or gray",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_rt_enc::gray_on",
					"parameter_enable": 1,
					"patching_rect": [
						360.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						36.0,
						81.0,
						70.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Color",
								"Gray"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "gray_on",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "gray_on",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "gray_on"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "gray_on",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						1354.0,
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
						6.0,
						79.0,
						30.0,
						18.0
					],
					"text": "Look",
					"textjustification": 0,
					"varname": "lbl_gray_on"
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
					"hint": "Weight: how hard the heavy fluid is pulled, the speed of the fall. Finger: how fast thin fluid is injected. 0 holds still",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rt_adv::buoyancy",
					"parameter_enable": 1,
					"patching_rect": [
						486.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						24.949999999999996,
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
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "buoyancy",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "buoyancy",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "buoyancy"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "buoyancy",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						784.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-708",
					"maxclass": "attrui",
					"attr": "buoyancy",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						674.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-709",
					"maxclass": "attrui",
					"attr": "buoyancy",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						1354.0,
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
						13.449999999999996,
						100.0,
						50.0,
						18.0
					],
					"text": "Drive",
					"textjustification": 1,
					"varname": "lbl_buoyancy"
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
					"hint": "Weight: low gives thin curling fingers, high fat calm ones. Finger: how much thicker the outer fluid is; higher branches more",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rt_spec::viscosity",
					"parameter_enable": 1,
					"patching_rect": [
						596.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						89.84999999999998,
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
								0.3
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "viscosity",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "viscosity",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "viscosity"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "viscosity",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						1014.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-710",
					"maxclass": "attrui",
					"attr": "viscosity",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						784.0,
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
						78.34999999999998,
						100.0,
						50.0,
						18.0
					],
					"text": "Viscosity",
					"textjustification": 1,
					"varname": "lbl_viscosity"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Weight: ripples on the starting boundary (per frame height). Finger: how fine the plate's roughness is. Takes effect at the next drop",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rt_seed::ripples",
					"parameter_enable": 1,
					"patching_rect": [
						706.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						154.75,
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
								9.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "ripples",
							"parameter_mmax": 24.0,
							"parameter_mmin": 5.0,
							"parameter_modmode": 3,
							"parameter_shortname": "ripples",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "ripples"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "ripples",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						564.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-711",
					"maxclass": "attrui",
					"attr": "ripples",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						784.0,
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
						143.25,
						100.0,
						50.0,
						18.0
					],
					"text": "Ripples",
					"textjustification": 1,
					"varname": "lbl_ripples"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Strength of the velocity outlet. The simulation is not changed",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rt_enc::flow_gain",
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
						203.0,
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
							"parameter_longname": "flow_gain",
							"parameter_mmax": 8.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "flow_gain",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "flow_gain"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "flow_gain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						1354.0,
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
						175.0,
						50.0,
						18.0
					],
					"text": "Flow",
					"textjustification": 1,
					"varname": "lbl_flow_gain"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Pour in Image: only parts of the picture at least this bright (dark, with Invert) are fed in. 0 feeds the whole picture",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rt_dye::pour_thresh",
					"parameter_enable": 1,
					"patching_rect": [
						918.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						203.0,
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
							"parameter_longname": "pour_thresh",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "pour_thresh",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "pour_thresh"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "pour_thresh",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						674.0,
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
						31.5,
						175.0,
						50.0,
						18.0
					],
					"text": "Thresh",
					"textjustification": 1,
					"varname": "lbl_pour_thresh"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Finger in Image: parts of the picture darker than this are where the fluid comes from (lighter than 1 - this, inverted)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rt_seed::cut",
					"parameter_enable": 1,
					"patching_rect": [
						1028.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						203.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.35
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "cut",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "cut",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "cut"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "cut",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						564.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-712",
					"maxclass": "attrui",
					"attr": "cut",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						674.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-713",
					"maxclass": "attrui",
					"attr": "cut",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						784.0,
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
						68.5,
						175.0,
						50.0,
						18.0
					],
					"text": "Cut",
					"textjustification": 1,
					"varname": "lbl_cut"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Down and Ring: how far the picture's brightness pushes the starting edge. 0 ignores the picture. Takes effect at the next drop",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_rt_seed::bend",
					"parameter_enable": 1,
					"patching_rect": [
						1138.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						203.0,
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
							"parameter_longname": "bend",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "bend",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "bend"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "bend",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						564.0,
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
						105.5,
						175.0,
						50.0,
						18.0
					],
					"text": "Bend",
					"textjustification": 1,
					"varname": "lbl_bend"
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
						2710.4991349455076,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						184.7,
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
						2710.4991349455076,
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
						1556.0,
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
						1556.0,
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
						1586.0,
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
						1556.0,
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
						1586.0,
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
						1616.0,
						120.0,
						22.0
					],
					"text": "prepend param dye_w",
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
						1616.0,
						120.0,
						22.0
					],
					"text": "prepend param dye_h",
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
						1556.0,
						24.0,
						24.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"parameter_enable": 0,
					"presentation": 1,
					"presentation_rect": [
						11.0,
						239.0,
						24.0,
						24.0
					],
					"varname": "drop_button",
					"hint": "Drop: clear the flow and release a new starting boundary",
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
						1582.0,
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
						221.0,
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
					"id": "obj-raw-40",
					"maxclass": "live.text",
					"patching_rect": [
						760.0,
						1556.0,
						48.0,
						16.0
					],
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"mode": 1,
					"text": "Invert",
					"texton": "Invert",
					"presentation": 1,
					"presentation_rect": [
						137.5,
						3.0,
						43.2,
						16.0
					],
					"varname": "invert_toggle",
					"hint": "Invert, in Image. Weight: dark parts are heavy instead of light. Finger: light parts are the sources",
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "invert",
							"parameter_shortname": "invert",
							"parameter_mmin": 0.0,
							"parameter_mmax": 1.0,
							"parameter_modmode": 0,
							"parameter_type": 2,
							"parameter_unitstyle": 0,
							"parameter_enum": [
								"off",
								"on"
							]
						}
					},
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
						0.95,
						0.65,
						0.3,
						1.0
					],
					"activetextoncolor": [
						0.0,
						0.0,
						0.0,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-42",
					"maxclass": "newobj",
					"patching_rect": [
						760.0,
						1616.0,
						150.0,
						22.0
					],
					"text": "prepend param from_light",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-3",
					"maxclass": "newobj",
					"patching_rect": [
						90.0,
						1616.0,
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
						1566.0,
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
						1591.0,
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
						1656.0,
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
						1656.0,
						80.0,
						22.0
					],
					"text": "param load 1",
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
						1656.0,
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
						1686.0,
						50.0,
						22.0
					],
					"text": "% 1000",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-10",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1716.0,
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
					"id": "obj-raw-11",
					"maxclass": "newobj",
					"patching_rect": [
						260.0,
						1626.0,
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
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"patching_rect": [
						260.0,
						1656.0,
						45.0,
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
					"id": "obj-raw-13",
					"maxclass": "newobj",
					"patching_rect": [
						300.0,
						1686.0,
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
					"id": "obj-raw-14",
					"maxclass": "newobj",
					"patching_rect": [
						340.0,
						1716.0,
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
					"id": "obj-raw-15",
					"maxclass": "newobj",
					"patching_rect": [
						300.0,
						1746.0,
						60.0,
						22.0
					],
					"text": "split 0 2",
					"numinlets": 3,
					"numoutlets": 2,
					"outlettype": [
						"int",
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-16",
					"maxclass": "newobj",
					"patching_rect": [
						300.0,
						1776.0,
						30.0,
						22.0
					],
					"text": "t b",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-17",
					"maxclass": "newobj",
					"patching_rect": [
						380.0,
						1746.0,
						40.0,
						22.0
					],
					"text": "sel 3",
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
					"id": "obj-raw-18",
					"maxclass": "message",
					"patching_rect": [
						380.0,
						1776.0,
						85.0,
						22.0
					],
					"text": "param load 0",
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
						500.0,
						1626.0,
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
						500.0,
						1656.0,
						100.0,
						22.0
					],
					"text": "counter 0 99999",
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
					"id": "obj-raw-22",
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						1686.0,
						60.0,
						22.0
					],
					"text": "* 0.0007",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-23",
					"maxclass": "newobj",
					"patching_rect": [
						500.0,
						1716.0,
						130.0,
						22.0
					],
					"text": "prepend param src_ph",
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
						660.0,
						1626.0,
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
					"id": "obj-raw-31",
					"maxclass": "newobj",
					"patching_rect": [
						660.0,
						1656.0,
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
					"id": "obj-raw-32",
					"maxclass": "newobj",
					"patching_rect": [
						660.0,
						1686.0,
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
					"id": "obj-raw-33",
					"maxclass": "newobj",
					"patching_rect": [
						660.0,
						1716.0,
						90.0,
						22.0
					],
					"text": "expr $f1 / $f2",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-34",
					"maxclass": "newobj",
					"patching_rect": [
						660.0,
						1746.0,
						130.0,
						22.0
					],
					"text": "prepend param aspect",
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
						"buoyancy",
						"speed_arrow",
						0.0,
						1.0,
						24.449999999999996,
						0.0,
						"viscosity",
						"swirl_calm",
						0.0,
						1.0,
						89.34999999999998,
						0.0,
						"ripples",
						"noise_freq",
						5.0,
						24.0,
						154.25,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						400.0,
						1936.0,
						206.7,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						161.0,
						206.7,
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
						"flow_gain",
						"gain_bar",
						0.0,
						8.0,
						9.0,
						0.0,
						"pour_thresh",
						"threshold",
						0.0,
						1.0,
						46.0,
						0.0,
						"cut",
						"threshold",
						0.0,
						1.0,
						83.0,
						0.0,
						"bend",
						"bend",
						0.0,
						1.0,
						120.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						400.0,
						1956.0,
						206.7,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						190.0,
						206.7,
						12.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2710.4991349455076,
						194.0,
						102.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_finger",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_pour_on",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						140.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_shape_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						250.0,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gray_on",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						360.0,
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
					"text": "s #0_buoyancy",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						486.5,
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
					"text": "s #0_viscosity",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						596.5,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_ripples",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						706.5,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_flow_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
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
					"text": "s #0_pour_thresh",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						310.0,
						102.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_cut",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1028.0,
						310.0,
						54.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bend",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1138.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_dye_w",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						480.0,
						1650.0,
						66.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_dye_h",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						610.0,
						1650.0,
						66.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_from_light",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						760.0,
						1650.0,
						96.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_load",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						90.0,
						1690.0,
						60.0,
						22.0
					],
					"id": "rt-s16"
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
						1750.0,
						60.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_load_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						1810.0,
						72.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_ph",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						1750.0,
						72.0,
						22.0
					],
					"id": "rt-s19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_aspect",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						1780.0,
						72.0,
						22.0
					],
					"id": "rt-s20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_finger",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						536.0,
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
					"text": "r #0_shape_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						536.0,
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
					"text": "r #0_ripples",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						536.0,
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
					"text": "r #0_cut",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						536.0,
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
					"text": "r #0_bend",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						536.0,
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
					"text": "r #0_from_light",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						536.0,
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
					"text": "r #0_salt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						536.0,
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
					"text": "r #0_aspect",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						536.0,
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
					"text": "r #0_pour_on",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						646.0,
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
					"text": "r #0_pour_thresh",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						646.0,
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
					"text": "r #0_finger",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						646.0,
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
					"text": "r #0_shape_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						646.0,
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
					"text": "r #0_buoyancy",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						646.0,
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
					"text": "r #0_cut",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						646.0,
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
					"text": "r #0_dye_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						646.0,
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
					"text": "r #0_dye_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						646.0,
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
					"text": "r #0_from_light",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						646.0,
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
					"text": "r #0_load",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						646.0,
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
					"text": "r #0_load_2",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1540.0,
						646.0,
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
					"text": "r #0_src_ph",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1690.0,
						646.0,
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
					"text": "r #0_aspect",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1840.0,
						646.0,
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
					"text": "r #0_buoyancy",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						756.0,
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
					"text": "r #0_finger",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						756.0,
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
					"text": "r #0_shape_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						756.0,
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
					"text": "r #0_viscosity",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						756.0,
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
					"text": "r #0_ripples",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						756.0,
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
					"text": "r #0_cut",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						756.0,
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
					"maxclass": "newobj",
					"text": "r #0_from_light",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						756.0,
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
					"maxclass": "newobj",
					"text": "r #0_load",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						756.0,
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
					"maxclass": "newobj",
					"text": "r #0_salt",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						756.0,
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
					"text": "r #0_load_2",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						756.0,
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
					"text": "r #0_aspect",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1540.0,
						756.0,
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
					"text": "r #0_viscosity",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						986.0,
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
					"maxclass": "newobj",
					"text": "r #0_finger",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						986.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r34"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_aspect",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						986.0,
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
					"text": "r #0_finger",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1156.0,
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
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						1326.0,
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
					"text": "r #0_gray_on",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						1326.0,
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
					"maxclass": "newobj",
					"text": "r #0_flow_gain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						1326.0,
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
					"text": "r #0_finger",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						1326.0,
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
					"text": "r #0_shape_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						1326.0,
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
					"text": "r #0_buoyancy",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						1326.0,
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
					"maxclass": "newobj",
					"text": "r #0_dye_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						1326.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r43"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_dye_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						1326.0,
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
					"maxclass": "newobj",
					"text": "r #0_aspect",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						1326.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r45"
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
						1
					],
					"midpoints": [
						39.5,
						148.0,
						28.0,
						148.0,
						28.0,
						598.0,
						2200.5,
						598.0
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
						4
					],
					"midpoints": [
						39.5,
						148.0,
						23.0,
						148.0,
						23.0,
						708.0,
						2200.5,
						708.0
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
					],
					"midpoints": [
						39.5,
						148.0,
						18.0,
						148.0,
						18.0,
						818.0,
						2200.5,
						818.0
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
						139.5,
						148.0,
						13.0,
						148.0,
						13.0,
						1388.0,
						2019.5,
						1388.0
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
						"obj-5",
						2
					],
					"destination": [
						"obj-202",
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
						"obj-56",
						0
					],
					"destination": [
						"obj-58",
						1
					],
					"midpoints": [
						2019.5,
						1362.0,
						2226.0,
						1362.0,
						2226.0,
						708.0,
						2064.75,
						708.0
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
						"obj-59",
						1
					],
					"midpoints": [
						2019.5,
						1365.0,
						2238.0,
						1365.0,
						2238.0,
						815.0,
						2110.0,
						815.0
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
						"obj-58",
						2
					],
					"midpoints": [
						2019.5,
						578.0,
						2250.0,
						578.0,
						2250.0,
						702.0,
						2110.0,
						702.0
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
						"obj-59",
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
						"obj-55",
						0
					],
					"midpoints": [
						2019.5,
						742.0,
						2262.0,
						742.0,
						2262.0,
						538.0,
						2019.5,
						538.0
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
						2
					],
					"midpoints": [
						2019.5,
						745.0,
						2274.0,
						745.0,
						2274.0,
						1385.0,
						2200.5,
						1385.0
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
						"obj-56",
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
						1584.0,
						8.0,
						1584.0,
						8.0,
						1388.0,
						2019.5,
						1388.0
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
						"obj-57",
						0
					],
					"midpoints": [
						489.5,
						1584.0,
						28.0,
						1584.0,
						28.0,
						598.0,
						2019.5,
						598.0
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
						"obj-58",
						0
					],
					"midpoints": [
						489.5,
						1584.0,
						23.0,
						1584.0,
						23.0,
						708.0,
						2019.5,
						708.0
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
						"obj-55",
						0
					],
					"midpoints": [
						489.5,
						1584.0,
						18.0,
						1584.0,
						18.0,
						538.0,
						2019.5,
						538.0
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
						11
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
						"obj-4",
						12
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
						"obj-raw-42",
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
						"obj-raw-13",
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
						"obj-raw-9",
						0
					],
					"destination": [
						"obj-raw-10",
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
						1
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
						"obj-raw-13",
						1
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
						"obj-57",
						0
					],
					"midpoints": [
						309.5,
						1804.0,
						13.0,
						1804.0,
						13.0,
						598.0,
						2019.5,
						598.0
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
						"obj-raw-17",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-17",
						0
					],
					"destination": [
						"obj-raw-18",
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
						"obj-58",
						0
					],
					"midpoints": [
						269.5,
						1684.0,
						8.0,
						1684.0,
						8.0,
						708.0,
						2019.5,
						708.0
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
						1
					],
					"destination": [
						"obj-raw-33",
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
						"obj-raw-34",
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
						"rt-s1",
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
						"rt-s2",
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
						"rt-s3",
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
						"rt-s4",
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
						"rt-s5",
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
						"rt-s6",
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
						"obj-47",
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
						"obj-50",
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
						"obj-rd-3",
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
						"obj-rd-4",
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
						"obj-raw-42",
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
						"obj-raw-7",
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
						"obj-raw-10",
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
						"obj-raw-18",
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
						"obj-raw-23",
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
						"obj-raw-34",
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
						"obj-57",
						0
					],
					"midpoints": [
						49.5,
						597.0,
						2019.5,
						597.0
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
					],
					"midpoints": [
						199.5,
						597.0,
						2019.5,
						597.0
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
						"obj-57",
						0
					],
					"midpoints": [
						349.5,
						597.0,
						2019.5,
						597.0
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
						"obj-57",
						0
					],
					"midpoints": [
						499.5,
						597.0,
						2019.5,
						597.0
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
						"obj-57",
						0
					],
					"midpoints": [
						649.5,
						597.0,
						2019.5,
						597.0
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
						"obj-57",
						0
					],
					"midpoints": [
						799.5,
						597.0,
						2019.5,
						597.0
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
						"obj-57",
						0
					],
					"midpoints": [
						949.5,
						597.0,
						2019.5,
						597.0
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
						"obj-57",
						0
					],
					"midpoints": [
						1099.5,
						597.0,
						2019.5,
						597.0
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
						"obj-58",
						0
					],
					"midpoints": [
						49.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						199.5,
						707.0,
						2019.5,
						707.0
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
					],
					"midpoints": [
						349.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						499.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						649.5,
						707.0,
						2019.5,
						707.0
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
					],
					"midpoints": [
						799.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						949.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						1099.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						1249.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						1399.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						1549.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						1699.5,
						707.0,
						2019.5,
						707.0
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
						"obj-58",
						0
					],
					"midpoints": [
						1849.5,
						707.0,
						2019.5,
						707.0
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
						"obj-59",
						0
					],
					"midpoints": [
						49.5,
						817.0,
						2019.5,
						817.0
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
					],
					"midpoints": [
						199.5,
						817.0,
						2019.5,
						817.0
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
						"obj-59",
						0
					],
					"midpoints": [
						349.5,
						817.0,
						2019.5,
						817.0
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
					],
					"midpoints": [
						499.5,
						817.0,
						2019.5,
						817.0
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
						"obj-59",
						0
					],
					"midpoints": [
						649.5,
						817.0,
						2019.5,
						817.0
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
					],
					"midpoints": [
						799.5,
						817.0,
						2019.5,
						817.0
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
						"obj-59",
						0
					],
					"midpoints": [
						949.5,
						817.0,
						2019.5,
						817.0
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
						"obj-59",
						0
					],
					"midpoints": [
						1099.5,
						817.0,
						2019.5,
						817.0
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
						"obj-59",
						0
					],
					"midpoints": [
						1249.5,
						817.0,
						2019.5,
						817.0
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
						"obj-59",
						0
					],
					"midpoints": [
						1399.5,
						817.0,
						2019.5,
						817.0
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
						"obj-59",
						0
					],
					"midpoints": [
						1549.5,
						817.0,
						2019.5,
						817.0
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
					],
					"midpoints": [
						49.5,
						1047.0,
						2019.5,
						1047.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r34",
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
						"obj-62",
						0
					],
					"midpoints": [
						199.5,
						1047.0,
						2019.5,
						1047.0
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
						"obj-62",
						0
					],
					"midpoints": [
						349.5,
						1047.0,
						2019.5,
						1047.0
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
						"obj-64",
						0
					],
					"midpoints": [
						49.5,
						1217.0,
						2019.5,
						1217.0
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
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						1387.0,
						2019.5,
						1387.0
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
						1387.0,
						2019.5,
						1387.0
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
						349.5,
						1387.0,
						2019.5,
						1387.0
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
						"obj-5",
						0
					],
					"midpoints": [
						499.5,
						1387.0,
						2019.5,
						1387.0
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
						"obj-5",
						0
					],
					"midpoints": [
						649.5,
						1387.0,
						2019.5,
						1387.0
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
						"obj-5",
						0
					],
					"midpoints": [
						799.5,
						1387.0,
						2019.5,
						1387.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r43",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						949.5,
						1387.0,
						2019.5,
						1387.0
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
						"obj-5",
						0
					],
					"midpoints": [
						1099.5,
						1387.0,
						2019.5,
						1387.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r45",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						1249.5,
						1387.0,
						2019.5,
						1387.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"finger",
				"finger",
				0
			],
			"obj-23": [
				"pour_on",
				"pour_on",
				0
			],
			"obj-26": [
				"shape_mode",
				"shape_mode",
				0
			],
			"obj-29": [
				"gray_on",
				"gray_on",
				0
			],
			"obj-32": [
				"buoyancy",
				"buoyancy",
				0
			],
			"obj-35": [
				"viscosity",
				"viscosity",
				0
			],
			"obj-38": [
				"ripples",
				"ripples",
				0
			],
			"obj-41": [
				"flow_gain",
				"flow_gain",
				0
			],
			"obj-44": [
				"pour_thresh",
				"pour_thresh",
				0
			],
			"obj-47": [
				"cut",
				"cut",
				0
			],
			"obj-50": [
				"bend",
				"bend",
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