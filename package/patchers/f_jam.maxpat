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
					"comment": "discs",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						2452.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "center map: R, G = center of the pixel's disc (y down), B = radius in frame heights",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						730.0,
						2452.0,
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
						800.0,
						2452.0,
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
						1327.0,
						22.0
					],
					"text": "route push drag gravity angle turn count fill sizemix friction shade spread restart"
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
									"code": "out1 = sample(in1, norm);\n",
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
					"text": "jit.gl.pix vsynth @name #0_jam_small @adapt 0 @dim 128 72 @type float32",
					"varname": "#0_jam_small"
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
									"code": "// codebox_half.gen -- f_jam: the capture at half size, for the flood (plan D-2). Takes one of the four full-size texels under\n// each half-size texel; the exact disc interiors come from the capture itself, later. Mirror: jam_mirror.half().\n// fw, fh = the render size (`dim` reads 1 inside a live module). This stage renders at half of it.\nParam fw(640);\nParam fh(640);\n\ntu = norm.x - 0.25 / floor(fw * 0.5);\ntv = norm.y - 0.25 / floor(fh * 0.5);\n\nout1 = nearest(in1, vec(tu, tv));\n",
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
						510.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_half @adapt 0 @dim 320 320 @type float32",
					"varname": "#0_jam_half"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 1024;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						620.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f0 @adapt 1 @type float32",
					"varname": "#0_jam_f0"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 512;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						730.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f1 @adapt 1 @type float32",
					"varname": "#0_jam_f1"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 256;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
					"text": "jit.gl.pix vsynth @name #0_jam_f2 @adapt 1 @type float32",
					"varname": "#0_jam_f2"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 128;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						950.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f3 @adapt 1 @type float32",
					"varname": "#0_jam_f3"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 64;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						1060.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f4 @adapt 1 @type float32",
					"varname": "#0_jam_f4"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 32;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						1170.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f5 @adapt 1 @type float32",
					"varname": "#0_jam_f5"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 16;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						1280.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f6 @adapt 1 @type float32",
					"varname": "#0_jam_f6"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 8;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						1390.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f7 @adapt 1 @type float32",
					"varname": "#0_jam_f7"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 4;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						1500.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f8 @adapt 1 @type float32",
					"varname": "#0_jam_f8"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 2;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						1610.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f9 @adapt 1 @type float32",
					"varname": "#0_jam_f9"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 1;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						1720.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f10 @adapt 1 @type float32",
					"varname": "#0_jam_f10"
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
									"code": "// codebox_flood.gen -- f_jam: one jump of the flood that fills the gaps between discs (plan D-1, D-2).\n// Mirror: tests/modules/jam/jam_mirror.flood_pass().\n//\n// State texture: R, G = the disc's center (0..1, y down), B = its radius in frame heights (0 = no disc yet), A = its shade.\n// Each pixel keeps the disc whose edge is nearest among itself and its eight neighbors `jump` pixels away. Neighbors\n// outside the frame are ignored. The chain runs this with jump halving from 1024 to 1, then once more at 1; the\n// definition writes each pass's jump into its copy of this file. fw, fh = the render size; this grid is half of it.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\n\njump = 1;\ngw = floor(fw * 0.5);\ngh = floor(fh * 0.5);\nasp = gw / gh;\nbx = nearest(in1, norm).x;\nby = nearest(in1, norm).y;\nbr = nearest(in1, norm).z;\nbs = nearest(in1, norm).w;\nbd = edge_dist(bx, by, br, norm.x, norm.y, asp);\n\nfor (j = 0; j < 3; j += 1) {\n\tfor (i = 0; i < 3; i += 1) {\n\t\ttu = norm.x + (i - 1) * jump / gw;\n\t\ttv = norm.y + (j - 1) * jump / gh;\n\t\tok = switch(tu > 0 && tu < 1 && tv > 0 && tv < 1, 1, 0);\n\t\tqx = nearest(in1, vec(tu, tv)).x;\n\t\tqy = nearest(in1, vec(tu, tv)).y;\n\t\tqr = nearest(in1, vec(tu, tv)).z * ok;\n\t\tqs = nearest(in1, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\n\nout1 = vec(bx, by, br, bs);\n",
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
						1830.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_f11 @adapt 1 @type float32",
					"varname": "#0_jam_f11"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 2,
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
									"code": "// codebox_comp.gen -- f_jam: joins the capture and the half-size flood, then makes the disc picture and the center map.\n// Mirror: tests/modules/jam/jam_mirror.join() and comp().\n//\n// First input: the capture, at the render size. Second: the flooded state, at half of it. Inside a disc the capture is exact.\n// Elsewhere, of the four nearest flood texels, the disc whose edge is nearest to this pixel wins.\n// First outlet: discs over black, gray by each disc's shade, with a one-pixel soft edge. Second outlet: the center map,\n// R, G = the center of the pixel's disc (0..1, y down), B = its radius in frame heights, A = 1. fw, fh = the render size.\nedge_dist(cx, cy, r, px, py, asp) {\n\tdx = (px - cx) * asp;\n\tdy = py - cy;\n\treturn switch(r > 0, sqrt(dx * dx + dy * dy) - r, 1000000);\n}\n\nParam fw(640);\nParam fh(640);\nParam shade_amt(1);\nParam bypass_gate(0);\n\non = switch(bypass_gate >= 0.5, 0, 1);\nasp = fw / fh;\nlw = floor(fw * 0.5);\nlh = floor(fh * 0.5);\nix = floor(norm.x * lw - 0.5);\niy = floor(norm.y * lh - 0.5);\nbx = 0;\nby = 0;\nbr = 0;\nbs = 0;\nbd = 2000000;\nfor (j = 0; j < 2; j += 1) {\n\tfor (i = 0; i < 2; i += 1) {\n\t\ttu = (clamp(ix + i, 0, lw - 1) + 0.5) / lw;\n\t\ttv = (clamp(iy + j, 0, lh - 1) + 0.5) / lh;\n\t\tqx = nearest(in2, vec(tu, tv)).x;\n\t\tqy = nearest(in2, vec(tu, tv)).y;\n\t\tqr = nearest(in2, vec(tu, tv)).z;\n\t\tqs = nearest(in2, vec(tu, tv)).w;\n\t\tqd = edge_dist(qx, qy, qr, norm.x, norm.y, asp);\n\t\ttake = switch(qd < bd, 1, 0);\n\t\tbx = switch(take > 0.5, qx, bx);\n\t\tby = switch(take > 0.5, qy, by);\n\t\tbr = switch(take > 0.5, qr, br);\n\t\tbs = switch(take > 0.5, qs, bs);\n\t\tbd = switch(take > 0.5, qd, bd);\n\t}\n}\ndrawn = switch(nearest(in1, norm).z > 0, 1, 0);\ncx = switch(drawn > 0.5, nearest(in1, norm).x, bx);\ncy = switch(drawn > 0.5, nearest(in1, norm).y, by);\nr = switch(drawn > 0.5, nearest(in1, norm).z, br);\ns = switch(drawn > 0.5, nearest(in1, norm).w, bs);\nd = edge_dist(cx, cy, r, norm.x, norm.y, asp);\nv = clamp(0.5 - d * fh, 0, 1) * (1 + shade_amt * (0.65 * s - 0.65)) * on;\n\nout1 = vec(v, v, v, 1);\nout2 = vec(cx * on, cy * on, r * on, 1);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 2,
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
						660.0,
						1940.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_comp @adapt 0 @dim 640 640 @type float32",
					"varname": "#0_jam_comp"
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
									"code": "// codebox_cov.gen -- f_jam density 1 of 4: the share of each texel covered by discs, from 4 x 4 point reads of the\n// flooded state. Runs at 128 x 128 for any frame shape. Mirror: tests/modules/jam/jam_mirror.cov().\n// Reads the center map. fw, fh = the render size, for the frame's shape.\nParam fw(640);\nParam fh(640);\n\ndens_n = 128;\nasp = fw / fh;\nacc = 0;\nfor (j = 0; j < 4; j += 1) {\n\tfor (i = 0; i < 4; i += 1) {\n\t\ttu = norm.x + ((i + 0.5) / 4 - 0.5) / dens_n;\n\t\ttv = norm.y + ((j + 0.5) / 4 - 0.5) / dens_n;\n\t\tr = nearest(in1, vec(tu, tv)).z;\n\t\tdx = (tu - nearest(in1, vec(tu, tv)).x) * asp;\n\t\tdy = tv - nearest(in1, vec(tu, tv)).y;\n\t\tacc += switch(r > 0 && dx * dx + dy * dy < r * r, 1, 0);\n\t}\n}\nacc = acc / 16;\n\nout1 = vec(acc, acc, acc, 1);\n",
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
						2050.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_cov @adapt 0 @dim 128 128 @type float32",
					"varname": "#0_jam_cov"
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
									"code": "// codebox_blur.gen -- f_jam density 2 and 3 of 4: a Gaussian along x (vertical 0) or y (vertical 1), at 128 x 128.\n// Mirror: tests/modules/jam/jam_mirror.blur().\n//\n// The definition writes vertical = 1 into the second copy. fw, fh = the render size.\n// spread is the Gaussian's sigma as a share of the frame's shorter side; 48 texels each way hold three sigma at its top,\n// 0.12. Reads past the frame reflect (by hand: the native mirror wraps on y), so a wall does not darken what leans on\n// it and the average is kept.\nParam spread(0.05);\nParam fw(640);\nParam fh(640);\n\ndens_n = 128;\nvertical = 0;\nframe_aspect = fw / fh;\nsig = spread * min(frame_aspect, 1) * dens_n / switch(vertical >= 0.5, 1, frame_aspect);\nhere = floor(switch(vertical >= 0.5, norm.y, norm.x) * dens_n);\nacc = 0;\nwsum = 0;\nfor (k = 0; k < 97; k += 1) {\n\toff = k - 48;\n\tz = off / sig;\n\tw = exp(0 - 0.5 * z * z);\n\tq = here + off;\n\tq = switch(q < 0, 0 - 1 - q, q);\n\tq = switch(q >= dens_n, 2 * dens_n - 1 - q, q);\n\tq = (q + 0.5) / dens_n;\n\tacc += w * nearest(in1, vec(switch(vertical >= 0.5, norm.x, q), switch(vertical >= 0.5, q, norm.y))).x;\n\twsum += w;\n}\nacc = acc / wsum;\n\nout1 = vec(acc, acc, acc, 1);\n",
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
						2160.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_blurx @adapt 0 @dim 128 128 @type float32",
					"varname": "#0_jam_blurx"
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
									"code": "// codebox_blur.gen -- f_jam density 2 and 3 of 4: a Gaussian along x (vertical 0) or y (vertical 1), at 128 x 128.\n// Mirror: tests/modules/jam/jam_mirror.blur().\n//\n// The definition writes vertical = 1 into the second copy. fw, fh = the render size.\n// spread is the Gaussian's sigma as a share of the frame's shorter side; 48 texels each way hold three sigma at its top,\n// 0.12. Reads past the frame reflect (by hand: the native mirror wraps on y), so a wall does not darken what leans on\n// it and the average is kept.\nParam spread(0.05);\nParam fw(640);\nParam fh(640);\n\ndens_n = 128;\nvertical = 1;\nframe_aspect = fw / fh;\nsig = spread * min(frame_aspect, 1) * dens_n / switch(vertical >= 0.5, 1, frame_aspect);\nhere = floor(switch(vertical >= 0.5, norm.y, norm.x) * dens_n);\nacc = 0;\nwsum = 0;\nfor (k = 0; k < 97; k += 1) {\n\toff = k - 48;\n\tz = off / sig;\n\tw = exp(0 - 0.5 * z * z);\n\tq = here + off;\n\tq = switch(q < 0, 0 - 1 - q, q);\n\tq = switch(q >= dens_n, 2 * dens_n - 1 - q, q);\n\tq = (q + 0.5) / dens_n;\n\tacc += w * nearest(in1, vec(switch(vertical >= 0.5, norm.x, q), switch(vertical >= 0.5, q, norm.y))).x;\n\twsum += w;\n}\nacc = acc / wsum;\n\nout1 = vec(acc, acc, acc, 1);\n",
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
						2270.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_blury @adapt 0 @dim 128 128 @type float32",
					"varname": "#0_jam_blury"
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
									"code": "// codebox_dens.gen -- f_jam density 4 of 4: the blurred 128 x 128 share brought up to the render size, blended by hand from\n// four texels, and the bypass gate. Mirror: tests/modules/jam/jam_mirror.density().\nParam bypass_gate(0);\n\ndens_n = 128;\nfx = clamp(norm.x * dens_n - 0.5, 0, dens_n - 1);\nfy = clamp(norm.y * dens_n - 0.5, 0, dens_n - 1);\nix = floor(fx);\niy = floor(fy);\ntx = fx - ix;\nty = fy - iy;\nua = (ix + 0.5) / dens_n;\nub = (min(ix + 1, dens_n - 1) + 0.5) / dens_n;\nva = (iy + 0.5) / dens_n;\nvb = (min(iy + 1, dens_n - 1) + 0.5) / dens_n;\ntop = mix(nearest(in1, vec(ua, va)).x, nearest(in1, vec(ub, va)).x, tx);\nbot = mix(nearest(in1, vec(ua, vb)).x, nearest(in1, vec(ub, vb)).x, tx);\nv = mix(top, bot, ty) * switch(bypass_gate >= 0.5, 0, 1);\n\nout1 = vec(v, v, v, 1);\n",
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
						2380.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_jam_dens @adapt 0 @dim 640 640 @type float32",
					"varname": "#0_jam_dens"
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
						1663.5,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "jam_autopattr"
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
						1443.5,
						260.0,
						196.0,
						199.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						227.0,
						209.0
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
						1663.5,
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
					"text": "Jam"
				}
			},
			{
				"box": {
					"id": "obj-19f",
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
						1663.5,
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
						1663.5,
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
					"comment": "vecfield: pushes the discs",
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
					"id": "obj-20",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "How hard the vecfield pushes. With Drag it sets how fast the discs travel",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						46.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						14.399999999999999,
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
								30.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "push",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "push",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "push"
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
						2.8999999999999986,
						20.0,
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
					"id": "obj-23",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Slows moving discs. 0 lets them coast, 1 stops them almost at once",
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
						58.2,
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
								0.6
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "drag",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "drag",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "drag"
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
						46.7,
						20.0,
						50.0,
						18.0
					],
					"text": "Drag",
					"textjustification": 1,
					"varname": "lbl_drag"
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
					"hint": "Constant pull toward Angle. 0 leaves only the vecfield",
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
						102.0,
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
								9.8
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "gravity",
							"parameter_mmax": 20.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "gravity",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "gravity"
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
						90.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Gravity",
					"textjustification": 1,
					"varname": "lbl_gravity"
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
					"hint": "Which way gravity pulls, in degrees: 0 is down, 90 is right",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						376.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						145.8,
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
							"parameter_longname": "angle",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 3,
							"parameter_shortname": "angle",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "angle"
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
						134.3,
						20.0,
						50.0,
						18.0
					],
					"text": "Angle",
					"textjustification": 1,
					"varname": "lbl_angle"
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
					"hint": "Turns gravity, in degrees per second, so a pile keeps slipping. 0 holds it at Angle",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						486.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						189.6,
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
								10.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "turn",
							"parameter_mmax": 60.0,
							"parameter_mmin": -60.0,
							"parameter_modmode": 3,
							"parameter_shortname": "turn",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "turn"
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
						178.1,
						20.0,
						50.0,
						18.0
					],
					"text": "Turn",
					"textjustification": 1,
					"varname": "lbl_turn"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How many discs. The physics runs on the CPU, so high counts slow the patch. A change starts over",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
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
						123.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1000.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "count",
							"parameter_mmax": 3000.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "count",
							"parameter_type": 0,
							"parameter_unitstyle": 0
						}
					},
					"varname": "count"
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
						95.0,
						50.0,
						18.0
					],
					"text": "Count",
					"textjustification": 1,
					"varname": "lbl_count"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Share of the frame the discs cover. A change starts over",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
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
						123.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.4
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "fill",
							"parameter_mmax": 0.6,
							"parameter_mmin": 0.05,
							"parameter_modmode": 3,
							"parameter_shortname": "fill",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "fill"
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
						95.0,
						50.0,
						18.0
					],
					"text": "Fill",
					"textjustification": 1,
					"varname": "lbl_fill"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How much larger the large half is. 1 is all equal, which packs in neat rows. A change starts over",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						808.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						123.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.4
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "sizemix",
							"parameter_mmax": 3.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "sizemix",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "sizemix"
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
						68.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Size mix",
					"textjustification": 1,
					"varname": "lbl_sizemix"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Grip between touching discs. Higher piles steeper and jams sooner",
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
						117.0,
						123.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "friction",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "friction",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "friction"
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
						105.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Friction",
					"textjustification": 1,
					"varname": "lbl_friction"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Outlet 0: gives each disc its own gray. 0 draws all white",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_jam_comp::shade_amt",
					"parameter_enable": 1,
					"patching_rect": [
						1028.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						154.0,
						123.0,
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
							"parameter_longname": "shade_amt",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "shade_amt",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "shade_amt"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "shade_amt",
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
						142.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Shade",
					"textjustification": 1,
					"varname": "lbl_shade_amt"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Outlet 2: how far the density is smoothed, as a share of the frame's shorter side",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_jam_blurx::spread",
					"parameter_enable": 1,
					"patching_rect": [
						1138.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						191.0,
						123.0,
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
							"parameter_longname": "spread",
							"parameter_mmax": 0.12,
							"parameter_mmin": 0.03,
							"parameter_modmode": 3,
							"parameter_shortname": "spread",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "spread"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "spread",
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
					"id": "obj-700",
					"maxclass": "attrui",
					"attr": "spread",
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
						179.5,
						95.0,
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
						1663.5,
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
					"id": "obj-54",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1663.5,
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
						2682.0,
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
						2682.0,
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
						2712.0,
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
						2682.0,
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
						2712.0,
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
						2742.0,
						120.0,
						22.0
					],
					"text": "prepend param fw",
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
						2742.0,
						120.0,
						22.0
					],
					"text": "prepend param fh",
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
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 8,
					"outlettype": [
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
						130.0,
						2762.0,
						560.0,
						22.0
					],
					"text": "v8 f_jam.js"
				}
			},
			{
				"box": {
					"id": "obj-raw-2",
					"maxclass": "newobj",
					"numinlets": 3,
					"numoutlets": 3,
					"outlettype": [
						"jit_matrix",
						"jit_matrix",
						""
					],
					"patching_rect": [
						130.0,
						2822.0,
						720.0,
						22.0
					],
					"text": "jit.phys.multiple 3 @worldname #0.jworld @physparams position scale force @shape sphere @kinematic 0 @friction 0.5 @restitution 0.1"
				}
			},
			{
				"box": {
					"id": "obj-raw-3",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						870.0,
						2822.0,
						480.0,
						22.0
					],
					"text": "jit.phys.world @drawto vsynth @name #0.jworld @automatic 0 @remove_plane 3 @worldbox 0 @fixedtimestep 120 @maxsubsteps 2"
				}
			},
			{
				"box": {
					"id": "obj-raw-4",
					"maxclass": "newobj",
					"numinlets": 3,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						130.0,
						2902.0,
						360.0,
						22.0
					],
					"text": "jit.gl.multiple #0.jscene 3 @glparams position scale color"
				}
			},
			{
				"box": {
					"id": "obj-raw-5",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					],
					"patching_rect": [
						130.0,
						2932.0,
						640.0,
						22.0
					],
					"text": "jit.gl.gridshape #0.jscene @shape circle @dim 24 24 @transform_reset 2 @lighting_enable 0 @depth_enable 0 @blend_enable 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-6",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"jit_gl_texture",
						"",
						""
					],
					"patching_rect": [
						130.0,
						2972.0,
						600.0,
						22.0
					],
					"text": "jit.gl.node vsynth @name #0.jscene @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-7",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						130.0,
						3002.0,
						40.0,
						22.0
					],
					"text": "t l l"
				}
			},
			{
				"box": {
					"id": "obj-raw-8",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						2852.0,
						100.0,
						22.0
					],
					"text": "prepend discpos"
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
						2662.0,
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
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						2692.0,
						60.0,
						22.0
					],
					"text": "gate 1 1"
				}
			},
			{
				"box": {
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"bang",
						"bang",
						"bang"
					],
					"patching_rect": [
						130.0,
						2722.0,
						60.0,
						22.0
					],
					"text": "t b b b"
				}
			},
			{
				"box": {
					"id": "obj-raw-13",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						210.0,
						2662.0,
						40.0,
						22.0
					],
					"text": "== 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-14",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					],
					"patching_rect": [
						870.0,
						2762.0,
						220.0,
						22.0
					],
					"text": "jit.gl.asyncread vsynth @enable 1"
				}
			},
			{
				"box": {
					"id": "obj-raw-20",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1130.0,
						2662.0,
						40.0,
						22.0
					],
					"text": "r dim"
				}
			},
			{
				"box": {
					"id": "obj-raw-21",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1190.0,
						2692.0,
						60.0,
						22.0
					],
					"text": "route dim"
				}
			},
			{
				"box": {
					"id": "obj-raw-22",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"int",
						"int"
					],
					"patching_rect": [
						1190.0,
						2722.0,
						70.0,
						22.0
					],
					"text": "unpack 0 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-23",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						1190.0,
						2752.0,
						40.0,
						22.0
					],
					"text": "/ 2"
				}
			},
			{
				"box": {
					"id": "obj-raw-24",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						1250.0,
						2752.0,
						40.0,
						22.0
					],
					"text": "/ 2"
				}
			},
			{
				"box": {
					"id": "obj-raw-25",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1190.0,
						2782.0,
						80.0,
						22.0
					],
					"text": "pak 320 320"
				}
			},
			{
				"box": {
					"id": "obj-raw-26",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1190.0,
						2812.0,
						80.0,
						22.0
					],
					"text": "prepend dim"
				}
			},
			{
				"box": {
					"id": "obj-raw-30",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						870.0,
						2852.0,
						70.0,
						22.0
					],
					"text": "route wall"
				}
			},
			{
				"box": {
					"id": "obj-raw-31",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 5,
					"outlettype": [
						"",
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						870.0,
						2882.0,
						100.0,
						22.0
					],
					"text": "route 0 1 2 3"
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
						2912.0,
						200.0,
						22.0
					],
					"text": "position $1 $2 0., scale $3 $4 $5"
				}
			},
			{
				"box": {
					"id": "obj-raw-33",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2942.0,
						200.0,
						22.0
					],
					"text": "position $1 $2 0., scale $3 $4 $5"
				}
			},
			{
				"box": {
					"id": "obj-raw-34",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2972.0,
						200.0,
						22.0
					],
					"text": "position $1 $2 0., scale $3 $4 $5"
				}
			},
			{
				"box": {
					"id": "obj-raw-35",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						3002.0,
						200.0,
						22.0
					],
					"text": "position $1 $2 0., scale $3 $4 $5"
				}
			},
			{
				"box": {
					"id": "obj-raw-36",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1090.0,
						2912.0,
						320.0,
						22.0
					],
					"text": "jit.phys.body @worldname #0.jworld @shape cube @mass 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-37",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1090.0,
						2942.0,
						320.0,
						22.0
					],
					"text": "jit.phys.body @worldname #0.jworld @shape cube @mass 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-38",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1090.0,
						2972.0,
						320.0,
						22.0
					],
					"text": "jit.phys.body @worldname #0.jworld @shape cube @mass 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-39",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1090.0,
						3002.0,
						320.0,
						22.0
					],
					"text": "jit.phys.body @worldname #0.jworld @shape cube @mass 0"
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
						2602.0,
						95.0,
						22.0
					],
					"text": "prepend push"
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
						2602.0,
						95.0,
						22.0
					],
					"text": "prepend gravity"
				}
			},
			{
				"box": {
					"id": "obj-raw-42",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						2602.0,
						95.0,
						22.0
					],
					"text": "prepend angle"
				}
			},
			{
				"box": {
					"id": "obj-raw-43",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						2602.0,
						95.0,
						22.0
					],
					"text": "prepend turn"
				}
			},
			{
				"box": {
					"id": "obj-raw-44",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						2602.0,
						95.0,
						22.0
					],
					"text": "prepend count"
				}
			},
			{
				"box": {
					"id": "obj-raw-45",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						630.0,
						2602.0,
						95.0,
						22.0
					],
					"text": "prepend fill"
				}
			},
			{
				"box": {
					"id": "obj-raw-46",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						730.0,
						2602.0,
						95.0,
						22.0
					],
					"text": "prepend sizemix"
				}
			},
			{
				"box": {
					"id": "obj-raw-47",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						870.0,
						2602.0,
						95.0,
						22.0
					],
					"text": "prepend friction"
				}
			},
			{
				"box": {
					"id": "obj-raw-48",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						970.0,
						2602.0,
						95.0,
						22.0
					],
					"text": "damping $1 $1"
				}
			},
			{
				"box": {
					"id": "obj-raw-50",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						130.0,
						2542.0,
						24.0,
						24.0
					],
					"presentation": 1,
					"presentation_rect": [
						11.0,
						159.0,
						24.0,
						24.0
					],
					"varname": "restart_button",
					"hint": "Lay the discs out again, at rest",
					"annotation": "Lay the discs out again, at rest",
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
					"id": "obj-raw-51",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						2572.0,
						50.0,
						22.0
					],
					"text": "restart"
				}
			},
			{
				"box": {
					"id": "obj-raw-52",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						190.0,
						2542.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-2.0,
						141.0,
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
					"id": "obj-raw-53",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						710.0,
						2762.0,
						115.0,
						30.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						187.0,
						217.0,
						18.0
					],
					"text": "",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"linecount": 2,
					"varname": "jam_info"
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"push",
						"speed_arrow",
						0,
						100,
						13.899999999999999,
						0.0,
						"drag",
						"fade_tail",
						0,
						1,
						57.7,
						0.0,
						"gravity",
						"fall",
						0,
						20,
						101.5,
						0.0,
						"angle",
						"aim",
						-180,
						180,
						145.3,
						0.0,
						"turn",
						"signed_rate",
						-60,
						60,
						189.1,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						3062.0,
						227.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						81.0,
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
						"count",
						"grain_count",
						1,
						3000,
						9.0,
						0.0,
						"fill",
						"mark_radius",
						0.05,
						0.6,
						46.0,
						0.0,
						"sizemix",
						"two_sizes",
						1,
						3,
						83.0,
						0.0,
						"friction",
						"grip",
						0,
						1,
						120.0,
						0.0,
						"shade_amt",
						"contrast",
						0,
						1,
						157.0,
						0.0,
						"spread",
						"feather",
						0.03,
						0.12,
						194.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						30.0,
						3082.0,
						227.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						110.0,
						227.0,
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
						1663.5,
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
					"text": "s #0_shade_amt",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1028.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_spread",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1138.0,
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
					"text": "s #0_fw",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						110.0,
						2776.0,
						50.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_fh",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						240.0,
						2776.0,
						50.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"text": "r #0_fh",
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
					"text": "r #0_fw",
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
					"id": "rt-r3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r24"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r25"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r26"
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
						1872.0,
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
					"text": "r #0_shade_amt",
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
					"id": "rt-r28"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r29"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r30"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r31"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r32"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_spread",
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
					"id": "rt-r33"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r34"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r35"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_spread",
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
					"id": "rt-r36"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fw",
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
					"id": "rt-r37"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fh",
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
					"id": "rt-r38"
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
						2312.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r39"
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
						1934.0,
						669.5,
						1934.0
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
						"obj-55",
						0
					],
					"midpoints": [
						39.5,
						148.0,
						23.0,
						148.0,
						23.0,
						444.0,
						669.5,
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
					],
					"midpoints": [
						669.5,
						1968.0,
						876.0,
						1968.0,
						876.0,
						2446.0,
						669.5,
						2446.0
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
						760.0,
						1971.0,
						888.0,
						1971.0,
						888.0,
						2443.0,
						739.5,
						2443.0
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
						"obj-202",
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
						"obj-55",
						0
					],
					"midpoints": [
						269.5,
						98.0,
						18.0,
						98.0,
						18.0,
						444.0,
						669.5,
						444.0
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
						"obj-5",
						1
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
						119.5,
						2710.0,
						13.0,
						2710.0,
						13.0,
						1934.0,
						669.5,
						1934.0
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
						"obj-72",
						0
					],
					"midpoints": [
						119.5,
						2710.0,
						8.0,
						2710.0,
						8.0,
						2374.0,
						669.5,
						2374.0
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
						"obj-raw-10",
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
						"obj-53",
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
						2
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
						"obj-raw-12",
						1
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
						"obj-raw-12",
						0
					],
					"destination": [
						"obj-raw-2",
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
						"obj-raw-2",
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
						"obj-raw-2",
						1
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
						"obj-raw-2",
						2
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
						"obj-raw-1",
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
						"obj-raw-4",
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
						"obj-raw-4",
						1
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
						"obj-raw-6",
						0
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
						1
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						160.5,
						3030.0,
						28.0,
						3030.0,
						28.0,
						504.0,
						669.5,
						504.0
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
						"obj-5",
						0
					],
					"midpoints": [
						139.5,
						3030.0,
						23.0,
						3030.0,
						23.0,
						1934.0,
						669.5,
						1934.0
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
						"obj-raw-31",
						0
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
						"obj-raw-3",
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
						"obj-raw-31",
						1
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
						"obj-raw-31",
						2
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
						"obj-raw-31",
						3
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
						"obj-raw-32",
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
						"obj-raw-33",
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
						"obj-raw-34",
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
						"obj-raw-35",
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
						"obj-raw-1",
						7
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
						"obj-55",
						0
					],
					"destination": [
						"obj-raw-14",
						0
					],
					"midpoints": [
						669.5,
						484.0,
						900.0,
						484.0,
						900.0,
						2750.0,
						879.5,
						2750.0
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
						"obj-raw-1",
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
						"obj-raw-1",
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
						"obj-raw-6",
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
						"obj-raw-22",
						1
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
						"obj-raw-23",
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
						"obj-raw-24",
						0
					],
					"destination": [
						"obj-raw-25",
						1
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
						"obj-56",
						0
					],
					"midpoints": [
						1199.5,
						2840.0,
						18.0,
						2840.0,
						18.0,
						504.0,
						669.5,
						504.0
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
						"obj-26",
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
						"obj-29",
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
						"obj-raw-1",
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
						"obj-raw-43",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-43",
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
						"obj-raw-44",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-44",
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
						"obj-38",
						0
					],
					"destination": [
						"obj-raw-45",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-45",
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
						"obj-41",
						0
					],
					"destination": [
						"obj-raw-46",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-46",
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
						"obj-44",
						0
					],
					"destination": [
						"obj-raw-47",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-47",
						0
					],
					"destination": [
						"obj-raw-2",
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
						"obj-raw-48",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-48",
						0
					],
					"destination": [
						"obj-raw-2",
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
						"obj-raw-51",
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
						"obj-47",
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
						"obj-50",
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
						"obj-rd-3",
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
						"obj-rd-4",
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
						"rt-r1",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						49.5,
						503.0,
						669.5,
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
						"obj-56",
						0
					],
					"midpoints": [
						199.5,
						503.0,
						669.5,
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
						"obj-57",
						0
					],
					"midpoints": [
						49.5,
						613.0,
						669.5,
						613.0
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
						"obj-57",
						0
					],
					"midpoints": [
						199.5,
						613.0,
						669.5,
						613.0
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
						"obj-58",
						0
					],
					"midpoints": [
						49.5,
						723.0,
						669.5,
						723.0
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
						"obj-58",
						0
					],
					"midpoints": [
						199.5,
						723.0,
						669.5,
						723.0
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
						"obj-59",
						0
					],
					"midpoints": [
						49.5,
						833.0,
						669.5,
						833.0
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
						"obj-59",
						0
					],
					"midpoints": [
						199.5,
						833.0,
						669.5,
						833.0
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
						"obj-60",
						0
					],
					"midpoints": [
						49.5,
						943.0,
						669.5,
						943.0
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
						"obj-60",
						0
					],
					"midpoints": [
						199.5,
						943.0,
						669.5,
						943.0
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
						"obj-61",
						0
					],
					"midpoints": [
						49.5,
						1053.0,
						669.5,
						1053.0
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
						"obj-61",
						0
					],
					"midpoints": [
						199.5,
						1053.0,
						669.5,
						1053.0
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
						"obj-62",
						0
					],
					"midpoints": [
						49.5,
						1163.0,
						669.5,
						1163.0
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
						"obj-62",
						0
					],
					"midpoints": [
						199.5,
						1163.0,
						669.5,
						1163.0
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
						"obj-63",
						0
					],
					"midpoints": [
						49.5,
						1273.0,
						669.5,
						1273.0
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
						"obj-63",
						0
					],
					"midpoints": [
						199.5,
						1273.0,
						669.5,
						1273.0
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
						"obj-64",
						0
					],
					"midpoints": [
						49.5,
						1383.0,
						669.5,
						1383.0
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
						"obj-64",
						0
					],
					"midpoints": [
						199.5,
						1383.0,
						669.5,
						1383.0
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
						"obj-65",
						0
					],
					"midpoints": [
						49.5,
						1493.0,
						669.5,
						1493.0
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
						"obj-65",
						0
					],
					"midpoints": [
						199.5,
						1493.0,
						669.5,
						1493.0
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
						"obj-66",
						0
					],
					"midpoints": [
						49.5,
						1603.0,
						669.5,
						1603.0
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
						"obj-66",
						0
					],
					"midpoints": [
						199.5,
						1603.0,
						669.5,
						1603.0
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
						"obj-67",
						0
					],
					"midpoints": [
						49.5,
						1713.0,
						669.5,
						1713.0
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
						"obj-67",
						0
					],
					"midpoints": [
						199.5,
						1713.0,
						669.5,
						1713.0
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
						"obj-68",
						0
					],
					"midpoints": [
						49.5,
						1823.0,
						669.5,
						1823.0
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
						"obj-68",
						0
					],
					"midpoints": [
						199.5,
						1823.0,
						669.5,
						1823.0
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
						49.5,
						1933.0,
						669.5,
						1933.0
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
						199.5,
						1933.0,
						669.5,
						1933.0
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
						"obj-5",
						0
					],
					"midpoints": [
						349.5,
						1933.0,
						669.5,
						1933.0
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
						"obj-5",
						0
					],
					"midpoints": [
						499.5,
						1933.0,
						669.5,
						1933.0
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
						"obj-69",
						0
					],
					"midpoints": [
						49.5,
						2043.0,
						669.5,
						2043.0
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
						"obj-69",
						0
					],
					"midpoints": [
						199.5,
						2043.0,
						669.5,
						2043.0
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
						"obj-70",
						0
					],
					"midpoints": [
						49.5,
						2153.0,
						669.5,
						2153.0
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
						"obj-70",
						0
					],
					"midpoints": [
						199.5,
						2153.0,
						669.5,
						2153.0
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
						"obj-70",
						0
					],
					"midpoints": [
						349.5,
						2153.0,
						669.5,
						2153.0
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
						"obj-71",
						0
					],
					"midpoints": [
						49.5,
						2263.0,
						669.5,
						2263.0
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
						"obj-71",
						0
					],
					"midpoints": [
						199.5,
						2263.0,
						669.5,
						2263.0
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
						"obj-71",
						0
					],
					"midpoints": [
						349.5,
						2263.0,
						669.5,
						2263.0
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
						"obj-72",
						0
					],
					"midpoints": [
						49.5,
						2373.0,
						669.5,
						2373.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"push",
				"push",
				0
			],
			"obj-23": [
				"drag",
				"drag",
				0
			],
			"obj-26": [
				"gravity",
				"gravity",
				0
			],
			"obj-29": [
				"angle",
				"angle",
				0
			],
			"obj-32": [
				"turn",
				"turn",
				0
			],
			"obj-35": [
				"count",
				"count",
				0
			],
			"obj-38": [
				"fill",
				"fill",
				0
			],
			"obj-41": [
				"sizemix",
				"sizemix",
				0
			],
			"obj-44": [
				"friction",
				"friction",
				0
			],
			"obj-47": [
				"shade_amt",
				"shade_amt",
				0
			],
			"obj-50": [
				"spread",
				"spread",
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