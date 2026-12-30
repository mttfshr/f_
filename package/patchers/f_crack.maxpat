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
					"comment": "cracks",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						810.0,
						852.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "vecfield: the pull, away from the cracks",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						852.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-202",
					"maxclass": "outlet",
					"comment": "vecfield: the flow, along the cracks",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						950.0,
						852.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-203",
					"maxclass": "outlet",
					"comment": "flash where a crack has just opened",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1020.0,
						852.0,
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
					"numoutlets": 16,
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
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						1767.0,
						22.0
					],
					"text": "route shrink bond dry run level spacing width gain reach fade heal steer hit wet restart timing"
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
									"code": "// codebox_pic.gen -- f_crack: what heals the film, as brightness on a 64 x 64 grid for any frame shape. The script reads it back.\n// Mirror: tests/modules/crack/crack_mirror.pic().\n//\n// Averaged over each texel by 8 x 8 reads. First input: only a bang each frame. Second: the picture, black when nothing is patched.\n// fw, fh = the render size.\nParam fw(640);\nParam fh(640);\n\nacc = 0;\nfor (j = 0; j < 8; j += 1) {\n\tfor (i = 0; i < 8; i += 1) {\n\t\ttu = (floor((norm.x + ((i + 0.47) / 8 - 0.5) / 64) * fw) + 0.5) / fw;\n\t\ttv = (floor((norm.y + ((j + 0.47) / 8 - 0.5) / 64) * fh) + 0.5) / fh;\n\t\tacc += nearest(in2, vec(tu, tv)).x * 0.299 + nearest(in2, vec(tu, tv)).y * 0.587 + nearest(in2, vec(tu, tv)).z * 0.114;\n\t}\n}\nv = acc / 64 + nearest(in1, norm).x * 0;\n\nout1 = vec(v, v, v, 1);\n",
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
						810.0,
						450.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crack_pic @adapt 0 @dim 64 64 @type float32",
					"varname": "#0_crack_pic"
				}
			},
			{
				"box": {
					"id": "obj-5",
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
									"code": "// codebox_line.gen -- f_crack: the captured mesh -> white lines over black, soft at the edge, with a radius at each end of a piece.\n// Mirror: tests/modules/crack/crack_mirror.line(). How the color is packed: package/javascript/f_lines.js.\n//\n// All zero in the capture = nothing drawn there. Radii are in pixels of a frame 720 high. fw, fh = the render size.\nParam fw(640);\nParam fh(640);\nParam bypass_gate(0);\n\nka = nearest(in1, norm).x * 256;\nkb = nearest(in1, norm).y * 256;\nkc = nearest(in1, norm).z * 256;\nkd = nearest(in1, norm).w * 256;\nax = ((ka - floor(ka)) * 1.5 - 0.25) * fw;\nay = ((kb - floor(kb)) * 1.5 - 0.25) * fh;\nbx = ((kc - floor(kc)) * 1.5 - 0.25) * fw;\nby = ((kd - floor(kd)) * 1.5 - 0.25) * fh;\nra = floor(ka) / 8 * fh / 720;\nrb = floor(kc) / 8 * fh / 720;\npx = norm.x * fw;\npy = norm.y * fh;\ndx = bx - ax;\ndy = by - ay;\nalong = clamp(((px - ax) * dx + (py - ay) * dy) / max(dx * dx + dy * dy, 0.000001), 0, 1);\nex = px - ax - along * dx;\ney = py - ay - along * dy;\nd = sqrt(ex * ex + ey * ey);\nv = clamp(0.5 - (d - (ra + (rb - ra) * along)), 0, 1);\nv = switch(ka + kc > 0, v, 0) * switch(bypass_gate >= 0.5, 0, 1);\n\nout1 = vec(v, v, v, 1);\n",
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
						810.0,
						560.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crack_line @adapt 0 @dim 640 640 @type float32",
					"varname": "#0_crack_line"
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
									"code": "// codebox_field.gen -- f_crack: the captured film -> how far each place has been pulled, as an f_vecfield (0.5 = zero, x right, y down).\n// Mirror: tests/modules/crack/crack_mirror.field(). What the capture holds: makeTearer() in package/javascript/f_crack.js.\n//\n// The capture's first two channels are 0.5 + the pull in shares of the frame's width and height; the fourth is 0 where there is no film.\n// Times 24, so a pull of a thirtieth of the frame height is full strength at Gain 1. Longer pulls are cut to full strength, keeping\n// their direction. A negative Gain points toward the cracks.\nParam gain(1);\nParam bypass_gate(0);\n\non = switch(nearest(in1, norm).w > 0.5, 1, 0) * switch(bypass_gate >= 0.5, 0, 1);\nvx = (nearest(in1, norm).x - 0.5) * 24 * gain * on;\nvy = (nearest(in1, norm).y - 0.5) * 24 * gain * on;\nfar = max(1, sqrt(vx * vx + vy * vy));\n\nout1 = vec(vx / far * 0.5 + 0.5, vy / far * 0.5 + 0.5, 0.5, 1);\n",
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
						810.0,
						670.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crack_field @adapt 0 @dim 640 640 @type float32",
					"varname": "#0_crack_field"
				}
			},
			{
				"box": {
					"id": "obj-60",
					"maxclass": "newobj",
					"numinlets": 1,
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
									"code": "// codebox_flow.gen -- f_crack, from the capture codebox_line.gen reads. Mirror: tests/modules/crack/crack_mirror.flow().\n//   out1  an f_vecfield (0.5 = zero, x right, y down) that runs along the cracks, the way each one ran when it opened\n//   out2  white around a crack that has just opened, gray as it ages (the brightness the script gives each piece), black elsewhere\n//\n// Both are strongest on the line and fade to nothing Reach away from its edge. Reach is in pixels of a frame 720 high; the script draws its\n// mesh that much wider, so a place always reads its nearest line. A negative Gain runs the flow backward. fw, fh = the render size.\nParam fw(640);\nParam fh(640);\nParam reach(20);\nParam gain(1);\nParam bypass_gate(0);\n\nka = nearest(in1, norm).x * 256;\nkb = nearest(in1, norm).y * 256;\nkc = nearest(in1, norm).z * 256;\nkd = nearest(in1, norm).w * 256;\nax = ((ka - floor(ka)) * 1.5 - 0.25) * fw;\nay = ((kb - floor(kb)) * 1.5 - 0.25) * fh;\nbx = ((kc - floor(kc)) * 1.5 - 0.25) * fw;\nby = ((kd - floor(kd)) * 1.5 - 0.25) * fh;\nra = floor(ka) / 8 * fh / 720;\nrb = floor(kc) / 8 * fh / 720;\npx = norm.x * fw;\npy = norm.y * fh;\ndx = bx - ax;\ndy = by - ay;\nlen = max(sqrt(dx * dx + dy * dy), 0.0001);\nalong = clamp(((px - ax) * dx + (py - ay) * dy) / (len * len), 0, 1);\nex = px - ax - along * dx;\ney = py - ay - along * dy;\naway = max(0, sqrt(ex * ex + ey * ey) - ra - (rb - ra) * along);\nq = clamp(1 - away / max(reach * fh / 720, 0.0001), 0, 1);\nnear = q * q * (3 - 2 * q) * switch(ka + kc > 0, 1, 0) * switch(bypass_gate >= 0.5, 0, 1);\nsmall = min(fw, fh);\nvx = dx / len * small / fw * near * gain;\nvy = dy / len * small / fh * near * gain;\nfar = max(1, sqrt(vx * vx + vy * vy));\nf = near * (floor(kb) + (floor(kd) - floor(kb)) * along) / 200;\n\nout1 = vec(vx / far * 0.5 + 0.5, vy / far * 0.5 + 0.5, 0.5, 1);\nout2 = vec(f, f, f, 1);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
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
						810.0,
						780.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_crack_flow @adapt 0 @dim 640 640 @type float32",
					"varname": "#0_crack_flow"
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
						2103.5,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "crack_autopattr"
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
						1883.5,
						260.0,
						196.0,
						208.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						193.5,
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
						2103.5,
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
					"text": "Crack"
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
						2103.5,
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
						2103.5,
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
						2115.5,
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
					"comment": "picture: its light heals the film",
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
					"hint": "How far the film pulls in as it dries. More opens more cracks, and wider ones",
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
						6.0,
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
								0.1
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "shrink",
							"parameter_mmax": 0.2,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "shrink",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "shrink"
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
						-5.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Shrink",
					"textjustification": 1,
					"varname": "lbl_shrink"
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
					"hint": "How firmly the film holds to the surface. More makes more, smaller plates",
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
						43.0,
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
								0.1
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "bond",
							"parameter_mmax": 0.2,
							"parameter_mmin": 0.01,
							"parameter_modmode": 3,
							"parameter_shortname": "bond",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "bond"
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
						31.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Bond",
					"textjustification": 1,
					"varname": "lbl_bond"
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
					"hint": "How quickly wet film dries and pulls again: from about 15 seconds down to 1",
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
						80.0,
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
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "dry",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "dry",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "dry"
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
						68.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Dry",
					"textjustification": 1,
					"varname": "lbl_dry"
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
					"hint": "How easily a crack goes on from its end. Low runs far, 1 leaves scattered dashes",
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
						117.0,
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
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "run",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.3,
							"parameter_modmode": 3,
							"parameter_shortname": "run",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "run"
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
						105.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Run",
					"textjustification": 1,
					"varname": "lbl_run"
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
					"hint": "The brightness where the picture changes from breaking the film to healing it",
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
						154.0,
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
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "level",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "level",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "level"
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
						142.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Level",
					"textjustification": 1,
					"varname": "lbl_level"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Size of the film's grain. Small is finer and slower. A change starts over",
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
								40.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "spacing",
							"parameter_mmax": 60.0,
							"parameter_mmin": 16.0,
							"parameter_modmode": 3,
							"parameter_shortname": "spacing",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "spacing"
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
					"text": "Spacing",
					"textjustification": 1,
					"varname": "lbl_spacing"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How wide the cracks are drawn",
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
								0.3
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "width",
							"parameter_mmax": 3.0,
							"parameter_mmin": 0.1,
							"parameter_modmode": 3,
							"parameter_shortname": "width",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "width"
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
					"text": "Width",
					"textjustification": 1,
					"varname": "lbl_width"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Strength of the two fields. Below 0, outlet 1 points toward the cracks instead of away, and outlet 2 runs backward",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crack_field::gain",
					"parameter_enable": 1,
					"patching_rect": [
						808.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						157.5,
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
							"parameter_longname": "gain",
							"parameter_mmax": 4.0,
							"parameter_mmin": -4.0,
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
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "gain",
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
					"id": "obj-700",
					"maxclass": "attrui",
					"attr": "gain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						740.0,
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
						146.0,
						95.0,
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
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How far from a crack the flow (outlet 2) and the flash (outlet 3) are felt. 720 would be the frame's height",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_crack_flow::reach",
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
						123.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								20.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "reach",
							"parameter_mmax": 60.0,
							"parameter_mmin": 2.0,
							"parameter_modmode": 3,
							"parameter_shortname": "reach",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "reach"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "reach",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						740.0,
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
						95.0,
						50.0,
						18.0
					],
					"text": "Reach",
					"textjustification": 1,
					"varname": "lbl_reach"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How long the flash on outlet 3 lasts after a crack opens, in seconds",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1028.0,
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
							"parameter_longname": "fade",
							"parameter_mmax": 5.0,
							"parameter_mmin": 0.05,
							"parameter_modmode": 3,
							"parameter_shortname": "fade",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "fade"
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
						105.5,
						95.0,
						50.0,
						18.0
					],
					"text": "Fade",
					"textjustification": 1,
					"varname": "lbl_fade"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.text",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"hint": "On: cracks close where the picture is brighter than Level.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"patching_rect": [
						1130.0,
						250.0,
						60.0,
						17.0
					],
					"presentation": 1,
					"presentation_rect": [
						92.5,
						3.0,
						34.0,
						16.0
					],
					"text": "Heal",
					"texton": "Heal",
					"saved_attribute_attributes": {
						"bgoncolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_enum": [
								"Heal off",
								"Heal on"
							],
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "heal",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "heal",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "heal",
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
					"id": "obj-53",
					"maxclass": "live.text",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"hint": "On: dark parts of the picture are weaker, so cracks follow them",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"patching_rect": [
						1237.0,
						250.0,
						66.5,
						17.0
					],
					"presentation": 1,
					"presentation_rect": [
						129.5,
						3.0,
						38.0,
						16.0
					],
					"text": "Steer",
					"texton": "Steer",
					"saved_attribute_attributes": {
						"bgoncolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_enum": [
								"Steer off",
								"Steer on"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "steer",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "steer",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "steer",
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
					"id": "obj-56",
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
						2103.5,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						171.5,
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
					"id": "obj-57",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2103.5,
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
						1102.0,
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
						1102.0,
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
						1132.0,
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
						1102.0,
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
						1132.0,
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
						1162.0,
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
						1162.0,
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
						1182.0,
						400.0,
						22.0
					],
					"text": "v8 f_crack.js"
				}
			},
			{
				"box": {
					"id": "obj-raw-2",
					"maxclass": "newobj",
					"numinlets": 9,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						130.0,
						1232.0,
						900.0,
						22.0
					],
					"text": "jit.gl.mesh #0.crscene @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @depth_enable 1 @blend_enable 0 @cull_face 0 @transform_reset 2"
				}
			},
			{
				"box": {
					"id": "obj-raw-3",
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
						1272.0,
						600.0,
						22.0
					],
					"text": "jit.gl.node vsynth @name #0.crscene @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-6",
					"maxclass": "newobj",
					"numinlets": 9,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						130.0,
						1312.0,
						960.0,
						22.0
					],
					"text": "jit.gl.mesh #0.crfield @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @depth_enable 1 @blend_enable 0 @cull_face 0 @smooth_shading 1 @transform_reset 2"
				}
			},
			{
				"box": {
					"id": "obj-raw-7",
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
						1352.0,
						600.0,
						22.0
					],
					"text": "jit.gl.node vsynth @name #0.crfield @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0"
				}
			},
			{
				"box": {
					"id": "obj-raw-4",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					],
					"patching_rect": [
						590.0,
						1182.0,
						220.0,
						22.0
					],
					"text": "jit.gl.asyncread vsynth @enable 1"
				}
			},
			{
				"box": {
					"id": "obj-raw-5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						590.0,
						1222.0,
						130.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						187.0,
						183.5,
						18.0
					],
					"text": "",
					"varname": "crack_info",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 0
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
						1042.0,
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
					"numoutlets": 2,
					"outlettype": [
						"bang",
						"bang"
					],
					"patching_rect": [
						130.0,
						1072.0,
						60.0,
						22.0
					],
					"text": "t b b"
				}
			},
			{
				"box": {
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						210.0,
						1112.0,
						60.0,
						22.0
					],
					"text": "gate 1 1"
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
						1072.0,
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
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						310.0,
						1072.0,
						40.0,
						22.0
					],
					"text": "r dim"
				}
			},
			{
				"box": {
					"id": "obj-raw-15",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						590.0,
						1252.0,
						90.0,
						22.0
					],
					"text": "print f_crack"
				}
			},
			{
				"box": {
					"id": "obj-raw-60",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend shrink"
				}
			},
			{
				"box": {
					"id": "obj-raw-61",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						230.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend bond"
				}
			},
			{
				"box": {
					"id": "obj-raw-62",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend dry"
				}
			},
			{
				"box": {
					"id": "obj-raw-63",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend run"
				}
			},
			{
				"box": {
					"id": "obj-raw-64",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend level"
				}
			},
			{
				"box": {
					"id": "obj-raw-65",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						630.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend spacing"
				}
			},
			{
				"box": {
					"id": "obj-raw-66",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						730.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend width"
				}
			},
			{
				"box": {
					"id": "obj-raw-67",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						830.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend reach"
				}
			},
			{
				"box": {
					"id": "obj-raw-68",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						930.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend fade"
				}
			},
			{
				"box": {
					"id": "obj-raw-69",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1030.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend heal"
				}
			},
			{
				"box": {
					"id": "obj-raw-70",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1130.0,
						1002.0,
						95.0,
						22.0
					],
					"text": "prepend steer"
				}
			},
			{
				"box": {
					"id": "obj-raw-30",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						972.0,
						95.0,
						22.0
					],
					"text": "prepend hit"
				}
			},
			{
				"box": {
					"id": "obj-raw-31",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						250.0,
						972.0,
						95.0,
						22.0
					],
					"text": "prepend timing"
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
						370.0,
						972.0,
						50.0,
						22.0
					],
					"text": "wet"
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
						490.0,
						972.0,
						50.0,
						22.0
					],
					"text": "restart"
				}
			},
			{
				"box": {
					"id": "obj-raw-40",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						130.0,
						942.0,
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
					"varname": "hit_button",
					"hint": "Hit the film somewhere. Best just after Wet. As a message: hit, across and down, 0 to 1",
					"annotation": "Hit the film somewhere. Best just after Wet. As a message: hit, across and down, 0 to 1",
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
					"id": "obj-raw-50",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						160.0,
						942.0,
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
					"text": "Hit",
					"varname": "lbl_hit",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "obj-raw-41",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						250.0,
						942.0,
						24.0,
						24.0
					],
					"presentation": 1,
					"presentation_rect": [
						48.0,
						159.0,
						24.0,
						24.0
					],
					"varname": "wet_button",
					"hint": "Wet the whole film: every crack closes, and it dries again from there",
					"annotation": "Wet the whole film: every crack closes, and it dries again from there",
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
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						280.0,
						942.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						35.0,
						141.0,
						50.0,
						18.0
					],
					"text": "Wet",
					"varname": "lbl_wet",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "obj-raw-42",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						370.0,
						942.0,
						24.0,
						24.0
					],
					"presentation": 1,
					"presentation_rect": [
						85.0,
						159.0,
						24.0,
						24.0
					],
					"varname": "restart_button",
					"hint": "Start over with a new film",
					"annotation": "Start over with a new film",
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
					"id": "obj-raw-52",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						400.0,
						942.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						72.0,
						141.0,
						50.0,
						18.0
					],
					"text": "Restart",
					"varname": "lbl_restart",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"shrink",
						"gap_split",
						0,
						0.2,
						5.5,
						0.0,
						"bond",
						"pull_home",
						0.01,
						0.2,
						42.5,
						0.0,
						"dry",
						"speed_arrow",
						0,
						1,
						79.5,
						0.0,
						"run",
						"crack_run",
						0.3,
						1,
						116.5,
						0.0,
						"level",
						"threshold",
						0,
						1,
						153.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						1482.0,
						193.5,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						81.0,
						193.5,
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
						"spacing",
						"grain_size",
						16,
						60,
						9.0,
						0.0,
						"width",
						"thickness",
						0.1,
						3,
						46.0,
						0.0,
						"reach",
						"mark_radius",
						2,
						60,
						83.0,
						0.0,
						"fade",
						"trail",
						0.05,
						5,
						120.0,
						0.0,
						"gain",
						"push_sign",
						-4,
						4,
						160.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						30.0,
						1502.0,
						193.5,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						110.0,
						193.5,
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
						2103.5,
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
					"text": "s #0_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reach",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						310.0,
						66.0,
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
						1196.0,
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
						1196.0,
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
					"text": "r #0_fh",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						382.0,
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
					"text": "r #0_bypass_gate",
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
					"id": "rt-r3"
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
						492.0,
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
					"text": "r #0_fh",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						492.0,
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
					"text": "r #0_bypass_gate",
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
					"id": "rt-r6"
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
						602.0,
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
					"text": "r #0_bypass_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						712.0,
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
					"text": "r #0_reach",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						712.0,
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
					"text": "r #0_gain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						712.0,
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
						490.0,
						712.0,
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
						640.0,
						712.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r12"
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
						819.5,
						588.0,
						1026.0,
						588.0,
						1026.0,
						846.0,
						819.5,
						846.0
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
						"obj-201",
						0
					],
					"midpoints": [
						819.5,
						701.0,
						1038.0,
						701.0,
						1038.0,
						843.0,
						889.5,
						843.0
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
						"obj-202",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-60",
						1
					],
					"destination": [
						"obj-203",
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
						"obj-58",
						1
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						444.0,
						1000.5,
						444.0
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
						1130.0,
						23.0,
						1130.0,
						23.0,
						554.0,
						819.5,
						554.0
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
						"obj-59",
						0
					],
					"midpoints": [
						119.5,
						1130.0,
						18.0,
						1130.0,
						18.0,
						664.0,
						819.5,
						664.0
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
						"obj-60",
						0
					],
					"midpoints": [
						119.5,
						1130.0,
						13.0,
						1130.0,
						13.0,
						774.0,
						819.5,
						774.0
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
						"obj-raw-12",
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
						"obj-58",
						0
					],
					"midpoints": [
						139.5,
						1100.0,
						8.0,
						1100.0,
						8.0,
						444.0,
						819.5,
						444.0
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
						"obj-raw-1",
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
						"obj-raw-1",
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
						"obj-raw-3",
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
						"obj-raw-7",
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
						3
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
						"obj-raw-5",
						0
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
						"obj-raw-15",
						0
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
						"obj-raw-6",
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
						"obj-raw-6",
						3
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
						"obj-59",
						0
					],
					"midpoints": [
						139.5,
						1380.0,
						28.0,
						1380.0,
						28.0,
						664.0,
						819.5,
						664.0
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
						"obj-5",
						0
					],
					"midpoints": [
						139.5,
						1300.0,
						23.0,
						1300.0,
						23.0,
						554.0,
						819.5,
						554.0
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
						"obj-60",
						0
					],
					"midpoints": [
						139.5,
						1300.0,
						18.0,
						1300.0,
						18.0,
						774.0,
						819.5,
						774.0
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
						"obj-raw-4",
						0
					],
					"midpoints": [
						819.5,
						484.0,
						1050.0,
						484.0,
						1050.0,
						1170.0,
						599.5,
						1170.0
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
						"obj-raw-1",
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
						"obj-raw-60",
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
						"obj-raw-1",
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
						"obj-raw-61",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-61",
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
						"obj-raw-62",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-62",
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
						"obj-raw-63",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-63",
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
						"obj-raw-64",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-64",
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
						"obj-raw-65",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-65",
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
						"obj-raw-66",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-66",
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
						"obj-raw-67",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-67",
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
						"obj-47",
						0
					],
					"destination": [
						"obj-raw-68",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-68",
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
						"obj-50",
						0
					],
					"destination": [
						"obj-raw-69",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-69",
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
						"obj-53",
						0
					],
					"destination": [
						"obj-raw-70",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-70",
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
						"obj-raw-30",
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
						"obj-raw-1",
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
						"obj-raw-32",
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
						"obj-raw-1",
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
						"obj-raw-33",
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
						"obj-raw-1",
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
						"obj-raw-1",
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
						"rt-s1",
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
						"rt-s2",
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
						"obj-58",
						0
					],
					"midpoints": [
						49.5,
						443.0,
						819.5,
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
						"obj-58",
						0
					],
					"midpoints": [
						199.5,
						443.0,
						819.5,
						443.0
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
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						553.0,
						819.5,
						553.0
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
						"obj-5",
						0
					],
					"midpoints": [
						199.5,
						553.0,
						819.5,
						553.0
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
						"obj-5",
						0
					],
					"midpoints": [
						349.5,
						553.0,
						819.5,
						553.0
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
						"obj-59",
						0
					],
					"midpoints": [
						49.5,
						663.0,
						819.5,
						663.0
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
						"obj-59",
						0
					],
					"midpoints": [
						199.5,
						663.0,
						819.5,
						663.0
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
						"obj-60",
						0
					],
					"midpoints": [
						49.5,
						773.0,
						819.5,
						773.0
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
						"obj-60",
						0
					],
					"midpoints": [
						199.5,
						773.0,
						819.5,
						773.0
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
						"obj-60",
						0
					],
					"midpoints": [
						349.5,
						773.0,
						819.5,
						773.0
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
						"obj-60",
						0
					],
					"midpoints": [
						499.5,
						773.0,
						819.5,
						773.0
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
						"obj-60",
						0
					],
					"midpoints": [
						649.5,
						773.0,
						819.5,
						773.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"shrink",
				"shrink",
				0
			],
			"obj-23": [
				"bond",
				"bond",
				0
			],
			"obj-26": [
				"dry",
				"dry",
				0
			],
			"obj-29": [
				"run",
				"run",
				0
			],
			"obj-32": [
				"level",
				"level",
				0
			],
			"obj-35": [
				"spacing",
				"spacing",
				0
			],
			"obj-38": [
				"width",
				"width",
				0
			],
			"obj-41": [
				"gain",
				"gain",
				0
			],
			"obj-44": [
				"reach",
				"reach",
				0
			],
			"obj-47": [
				"fade",
				"fade",
				0
			],
			"obj-50": [
				"heal",
				"heal",
				0
			],
			"obj-53": [
				"steer",
				"steer",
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