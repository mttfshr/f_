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
					"comment": "texture / control",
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
					"comment": "blurred",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						510.0,
						1062.0,
						30.0,
						30.0
					],
					"hint": "The input blurred, times Gain. With Charge on, gray: 0.5 plus Gain times (red - green). Float32, at the render size; values under 0 and over 1 pass. Bypass: the input"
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
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						337.0,
						22.0
					],
					"text": "route charge width gain"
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
									"code": "// f_blur: halve a texture. Source texels 2j-1 .. 2j+2 weighted 1, 3, 3, 1 on each axis, read mirrored past the edges.\n// 16 point reads: sample() reads like nearest() when shrinking, so the blend is done here.\n// Mirror: tests/modules/blur/blur_mirror.py `halve`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam src_w(1);\nParam src_h(1);\nParam dst_w(1);\nParam dst_h(1);\njx = floor(norm.x * dst_w);\njy = floor(norm.y * dst_h);\nu0 = (fold_index(2.0 * jx - 1.0, src_w) + 0.5) / src_w;\nu1 = (fold_index(2.0 * jx, src_w) + 0.5) / src_w;\nu2 = (fold_index(2.0 * jx + 1.0, src_w) + 0.5) / src_w;\nu3 = (fold_index(2.0 * jx + 2.0, src_w) + 0.5) / src_w;\nv0 = (fold_index(2.0 * jy - 1.0, src_h) + 0.5) / src_h;\nv1 = (fold_index(2.0 * jy, src_h) + 0.5) / src_h;\nv2 = (fold_index(2.0 * jy + 1.0, src_h) + 0.5) / src_h;\nv3 = (fold_index(2.0 * jy + 2.0, src_h) + 0.5) / src_h;\nr0 = nearest(in1, vec(u0, v0)) + 3.0 * nearest(in1, vec(u1, v0)) + 3.0 * nearest(in1, vec(u2, v0)) + nearest(in1, vec(u3, v0));\nr1 = nearest(in1, vec(u0, v1)) + 3.0 * nearest(in1, vec(u1, v1)) + 3.0 * nearest(in1, vec(u2, v1)) + nearest(in1, vec(u3, v1));\nr2 = nearest(in1, vec(u0, v2)) + 3.0 * nearest(in1, vec(u1, v2)) + 3.0 * nearest(in1, vec(u2, v2)) + nearest(in1, vec(u3, v2));\nr3 = nearest(in1, vec(u0, v3)) + 3.0 * nearest(in1, vec(u1, v3)) + 3.0 * nearest(in1, vec(u2, v3)) + nearest(in1, vec(u3, v3));\nout1 = (r0 + 3.0 * r1 + 3.0 * r2 + r3) / 64.0;\n",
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
						510.0,
						450.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_down1 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_down1"
				}
			},
			{
				"box": {
					"id": "obj-51",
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
									"code": "// f_blur: halve a texture. Source texels 2j-1 .. 2j+2 weighted 1, 3, 3, 1 on each axis, read mirrored past the edges.\n// 16 point reads: sample() reads like nearest() when shrinking, so the blend is done here.\n// Mirror: tests/modules/blur/blur_mirror.py `halve`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam src_w(1);\nParam src_h(1);\nParam dst_w(1);\nParam dst_h(1);\njx = floor(norm.x * dst_w);\njy = floor(norm.y * dst_h);\nu0 = (fold_index(2.0 * jx - 1.0, src_w) + 0.5) / src_w;\nu1 = (fold_index(2.0 * jx, src_w) + 0.5) / src_w;\nu2 = (fold_index(2.0 * jx + 1.0, src_w) + 0.5) / src_w;\nu3 = (fold_index(2.0 * jx + 2.0, src_w) + 0.5) / src_w;\nv0 = (fold_index(2.0 * jy - 1.0, src_h) + 0.5) / src_h;\nv1 = (fold_index(2.0 * jy, src_h) + 0.5) / src_h;\nv2 = (fold_index(2.0 * jy + 1.0, src_h) + 0.5) / src_h;\nv3 = (fold_index(2.0 * jy + 2.0, src_h) + 0.5) / src_h;\nr0 = nearest(in1, vec(u0, v0)) + 3.0 * nearest(in1, vec(u1, v0)) + 3.0 * nearest(in1, vec(u2, v0)) + nearest(in1, vec(u3, v0));\nr1 = nearest(in1, vec(u0, v1)) + 3.0 * nearest(in1, vec(u1, v1)) + 3.0 * nearest(in1, vec(u2, v1)) + nearest(in1, vec(u3, v1));\nr2 = nearest(in1, vec(u0, v2)) + 3.0 * nearest(in1, vec(u1, v2)) + 3.0 * nearest(in1, vec(u2, v2)) + nearest(in1, vec(u3, v2));\nr3 = nearest(in1, vec(u0, v3)) + 3.0 * nearest(in1, vec(u1, v3)) + 3.0 * nearest(in1, vec(u2, v3)) + nearest(in1, vec(u3, v3));\nout1 = (r0 + 3.0 * r1 + 3.0 * r2 + r3) / 64.0;\n",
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
						510.0,
						510.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_down2 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_down2"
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
									"code": "// f_blur: halve a texture. Source texels 2j-1 .. 2j+2 weighted 1, 3, 3, 1 on each axis, read mirrored past the edges.\n// 16 point reads: sample() reads like nearest() when shrinking, so the blend is done here.\n// Mirror: tests/modules/blur/blur_mirror.py `halve`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam src_w(1);\nParam src_h(1);\nParam dst_w(1);\nParam dst_h(1);\njx = floor(norm.x * dst_w);\njy = floor(norm.y * dst_h);\nu0 = (fold_index(2.0 * jx - 1.0, src_w) + 0.5) / src_w;\nu1 = (fold_index(2.0 * jx, src_w) + 0.5) / src_w;\nu2 = (fold_index(2.0 * jx + 1.0, src_w) + 0.5) / src_w;\nu3 = (fold_index(2.0 * jx + 2.0, src_w) + 0.5) / src_w;\nv0 = (fold_index(2.0 * jy - 1.0, src_h) + 0.5) / src_h;\nv1 = (fold_index(2.0 * jy, src_h) + 0.5) / src_h;\nv2 = (fold_index(2.0 * jy + 1.0, src_h) + 0.5) / src_h;\nv3 = (fold_index(2.0 * jy + 2.0, src_h) + 0.5) / src_h;\nr0 = nearest(in1, vec(u0, v0)) + 3.0 * nearest(in1, vec(u1, v0)) + 3.0 * nearest(in1, vec(u2, v0)) + nearest(in1, vec(u3, v0));\nr1 = nearest(in1, vec(u0, v1)) + 3.0 * nearest(in1, vec(u1, v1)) + 3.0 * nearest(in1, vec(u2, v1)) + nearest(in1, vec(u3, v1));\nr2 = nearest(in1, vec(u0, v2)) + 3.0 * nearest(in1, vec(u1, v2)) + 3.0 * nearest(in1, vec(u2, v2)) + nearest(in1, vec(u3, v2));\nr3 = nearest(in1, vec(u0, v3)) + 3.0 * nearest(in1, vec(u1, v3)) + 3.0 * nearest(in1, vec(u2, v3)) + nearest(in1, vec(u3, v3));\nout1 = (r0 + 3.0 * r1 + 3.0 * r2 + r3) / 64.0;\n",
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
						510.0,
						570.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_down3 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_down3"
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
									"code": "// f_blur: halve a texture. Source texels 2j-1 .. 2j+2 weighted 1, 3, 3, 1 on each axis, read mirrored past the edges.\n// 16 point reads: sample() reads like nearest() when shrinking, so the blend is done here.\n// Mirror: tests/modules/blur/blur_mirror.py `halve`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam src_w(1);\nParam src_h(1);\nParam dst_w(1);\nParam dst_h(1);\njx = floor(norm.x * dst_w);\njy = floor(norm.y * dst_h);\nu0 = (fold_index(2.0 * jx - 1.0, src_w) + 0.5) / src_w;\nu1 = (fold_index(2.0 * jx, src_w) + 0.5) / src_w;\nu2 = (fold_index(2.0 * jx + 1.0, src_w) + 0.5) / src_w;\nu3 = (fold_index(2.0 * jx + 2.0, src_w) + 0.5) / src_w;\nv0 = (fold_index(2.0 * jy - 1.0, src_h) + 0.5) / src_h;\nv1 = (fold_index(2.0 * jy, src_h) + 0.5) / src_h;\nv2 = (fold_index(2.0 * jy + 1.0, src_h) + 0.5) / src_h;\nv3 = (fold_index(2.0 * jy + 2.0, src_h) + 0.5) / src_h;\nr0 = nearest(in1, vec(u0, v0)) + 3.0 * nearest(in1, vec(u1, v0)) + 3.0 * nearest(in1, vec(u2, v0)) + nearest(in1, vec(u3, v0));\nr1 = nearest(in1, vec(u0, v1)) + 3.0 * nearest(in1, vec(u1, v1)) + 3.0 * nearest(in1, vec(u2, v1)) + nearest(in1, vec(u3, v1));\nr2 = nearest(in1, vec(u0, v2)) + 3.0 * nearest(in1, vec(u1, v2)) + 3.0 * nearest(in1, vec(u2, v2)) + nearest(in1, vec(u3, v2));\nr3 = nearest(in1, vec(u0, v3)) + 3.0 * nearest(in1, vec(u1, v3)) + 3.0 * nearest(in1, vec(u2, v3)) + nearest(in1, vec(u3, v3));\nout1 = (r0 + 3.0 * r1 + 3.0 * r2 + r3) / 64.0;\n",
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
						510.0,
						630.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_down4 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_down4"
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
									"code": "// f_blur: halve a texture. Source texels 2j-1 .. 2j+2 weighted 1, 3, 3, 1 on each axis, read mirrored past the edges.\n// 16 point reads: sample() reads like nearest() when shrinking, so the blend is done here.\n// Mirror: tests/modules/blur/blur_mirror.py `halve`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam src_w(1);\nParam src_h(1);\nParam dst_w(1);\nParam dst_h(1);\njx = floor(norm.x * dst_w);\njy = floor(norm.y * dst_h);\nu0 = (fold_index(2.0 * jx - 1.0, src_w) + 0.5) / src_w;\nu1 = (fold_index(2.0 * jx, src_w) + 0.5) / src_w;\nu2 = (fold_index(2.0 * jx + 1.0, src_w) + 0.5) / src_w;\nu3 = (fold_index(2.0 * jx + 2.0, src_w) + 0.5) / src_w;\nv0 = (fold_index(2.0 * jy - 1.0, src_h) + 0.5) / src_h;\nv1 = (fold_index(2.0 * jy, src_h) + 0.5) / src_h;\nv2 = (fold_index(2.0 * jy + 1.0, src_h) + 0.5) / src_h;\nv3 = (fold_index(2.0 * jy + 2.0, src_h) + 0.5) / src_h;\nr0 = nearest(in1, vec(u0, v0)) + 3.0 * nearest(in1, vec(u1, v0)) + 3.0 * nearest(in1, vec(u2, v0)) + nearest(in1, vec(u3, v0));\nr1 = nearest(in1, vec(u0, v1)) + 3.0 * nearest(in1, vec(u1, v1)) + 3.0 * nearest(in1, vec(u2, v1)) + nearest(in1, vec(u3, v1));\nr2 = nearest(in1, vec(u0, v2)) + 3.0 * nearest(in1, vec(u1, v2)) + 3.0 * nearest(in1, vec(u2, v2)) + nearest(in1, vec(u3, v2));\nr3 = nearest(in1, vec(u0, v3)) + 3.0 * nearest(in1, vec(u1, v3)) + 3.0 * nearest(in1, vec(u2, v3)) + nearest(in1, vec(u3, v3));\nout1 = (r0 + 3.0 * r1 + 3.0 * r2 + r3) / 64.0;\n",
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
						510.0,
						690.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_down5 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_down5"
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
									"code": "// f_blur: halve a texture. Source texels 2j-1 .. 2j+2 weighted 1, 3, 3, 1 on each axis, read mirrored past the edges.\n// 16 point reads: sample() reads like nearest() when shrinking, so the blend is done here.\n// Mirror: tests/modules/blur/blur_mirror.py `halve`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam src_w(1);\nParam src_h(1);\nParam dst_w(1);\nParam dst_h(1);\njx = floor(norm.x * dst_w);\njy = floor(norm.y * dst_h);\nu0 = (fold_index(2.0 * jx - 1.0, src_w) + 0.5) / src_w;\nu1 = (fold_index(2.0 * jx, src_w) + 0.5) / src_w;\nu2 = (fold_index(2.0 * jx + 1.0, src_w) + 0.5) / src_w;\nu3 = (fold_index(2.0 * jx + 2.0, src_w) + 0.5) / src_w;\nv0 = (fold_index(2.0 * jy - 1.0, src_h) + 0.5) / src_h;\nv1 = (fold_index(2.0 * jy, src_h) + 0.5) / src_h;\nv2 = (fold_index(2.0 * jy + 1.0, src_h) + 0.5) / src_h;\nv3 = (fold_index(2.0 * jy + 2.0, src_h) + 0.5) / src_h;\nr0 = nearest(in1, vec(u0, v0)) + 3.0 * nearest(in1, vec(u1, v0)) + 3.0 * nearest(in1, vec(u2, v0)) + nearest(in1, vec(u3, v0));\nr1 = nearest(in1, vec(u0, v1)) + 3.0 * nearest(in1, vec(u1, v1)) + 3.0 * nearest(in1, vec(u2, v1)) + nearest(in1, vec(u3, v1));\nr2 = nearest(in1, vec(u0, v2)) + 3.0 * nearest(in1, vec(u1, v2)) + 3.0 * nearest(in1, vec(u2, v2)) + nearest(in1, vec(u3, v2));\nr3 = nearest(in1, vec(u0, v3)) + 3.0 * nearest(in1, vec(u1, v3)) + 3.0 * nearest(in1, vec(u2, v3)) + nearest(in1, vec(u3, v3));\nout1 = (r0 + 3.0 * r1 + 3.0 * r2 + r3) / 64.0;\n",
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
						510.0,
						750.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_down6 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_down6"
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
									"code": "// f_blur: halve a texture. Source texels 2j-1 .. 2j+2 weighted 1, 3, 3, 1 on each axis, read mirrored past the edges.\n// 16 point reads: sample() reads like nearest() when shrinking, so the blend is done here.\n// Mirror: tests/modules/blur/blur_mirror.py `halve`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam src_w(1);\nParam src_h(1);\nParam dst_w(1);\nParam dst_h(1);\njx = floor(norm.x * dst_w);\njy = floor(norm.y * dst_h);\nu0 = (fold_index(2.0 * jx - 1.0, src_w) + 0.5) / src_w;\nu1 = (fold_index(2.0 * jx, src_w) + 0.5) / src_w;\nu2 = (fold_index(2.0 * jx + 1.0, src_w) + 0.5) / src_w;\nu3 = (fold_index(2.0 * jx + 2.0, src_w) + 0.5) / src_w;\nv0 = (fold_index(2.0 * jy - 1.0, src_h) + 0.5) / src_h;\nv1 = (fold_index(2.0 * jy, src_h) + 0.5) / src_h;\nv2 = (fold_index(2.0 * jy + 1.0, src_h) + 0.5) / src_h;\nv3 = (fold_index(2.0 * jy + 2.0, src_h) + 0.5) / src_h;\nr0 = nearest(in1, vec(u0, v0)) + 3.0 * nearest(in1, vec(u1, v0)) + 3.0 * nearest(in1, vec(u2, v0)) + nearest(in1, vec(u3, v0));\nr1 = nearest(in1, vec(u0, v1)) + 3.0 * nearest(in1, vec(u1, v1)) + 3.0 * nearest(in1, vec(u2, v1)) + nearest(in1, vec(u3, v1));\nr2 = nearest(in1, vec(u0, v2)) + 3.0 * nearest(in1, vec(u1, v2)) + 3.0 * nearest(in1, vec(u2, v2)) + nearest(in1, vec(u3, v2));\nr3 = nearest(in1, vec(u0, v3)) + 3.0 * nearest(in1, vec(u1, v3)) + 3.0 * nearest(in1, vec(u2, v3)) + nearest(in1, vec(u3, v3));\nout1 = (r0 + 3.0 * r1 + 3.0 * r2 + r3) / 64.0;\n",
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
						510.0,
						810.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_down7 @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_down7"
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
									"code": "// f_blur: one Gaussian pass, 25 point reads, mirrored past the edges. Across when vertical is 0, down when 1.\n// Sigma is in texels of the texture read. Mirror: tests/modules/blur/blur_mirror.py `gauss`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam tex_w(1);\nParam tex_h(1);\nParam sigma(0);\nParam vertical(0);\njx = floor(norm.x * tex_w);\njy = floor(norm.y * tex_h);\nhere = switch(vertical >= 0.5, jy, jx);\ncount = switch(vertical >= 0.5, tex_h, tex_w);\nacross_u = (jx + 0.5) / tex_w;\ndown_v = (jy + 0.5) / tex_h;\nspread = max(sigma, 0.001);\nacc = vec(0.0, 0.0, 0.0, 0.0);\ntotal = 0.0;\nq = 0.0;\nw = 0.0;\nfor (k = -12; k <= 12; k += 1) {\n    w = exp(0.0 - 0.5 * (k / spread) * (k / spread));\n    q = (fold_index(here + k, count) + 0.5) / count;\n    acc += w * nearest(in1, vec(switch(vertical >= 0.5, across_u, q), switch(vertical >= 0.5, q, down_v)));\n    total += w;\n}\nout1 = acc / total;\n",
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
						510.0,
						870.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_blurh @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_blurh"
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
									"code": "// f_blur: one Gaussian pass, 25 point reads, mirrored past the edges. Across when vertical is 0, down when 1.\n// Sigma is in texels of the texture read. Mirror: tests/modules/blur/blur_mirror.py `gauss`.\nfold_index(i, n) {\n    m = mod(i, 2.0 * n);\n    return switch(m >= n, 2.0 * n - 1.0 - m, m);\n}\nParam tex_w(1);\nParam tex_h(1);\nParam sigma(0);\nParam vertical(0);\njx = floor(norm.x * tex_w);\njy = floor(norm.y * tex_h);\nhere = switch(vertical >= 0.5, jy, jx);\ncount = switch(vertical >= 0.5, tex_h, tex_w);\nacross_u = (jx + 0.5) / tex_w;\ndown_v = (jy + 0.5) / tex_h;\nspread = max(sigma, 0.001);\nacc = vec(0.0, 0.0, 0.0, 0.0);\ntotal = 0.0;\nq = 0.0;\nw = 0.0;\nfor (k = -12; k <= 12; k += 1) {\n    w = exp(0.0 - 0.5 * (k / spread) * (k / spread));\n    q = (fold_index(here + k, count) + 0.5) / count;\n    acc += w * nearest(in1, vec(switch(vertical >= 0.5, across_u, q), switch(vertical >= 0.5, q, down_v)));\n    total += w;\n}\nout1 = acc / total;\n",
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
						510.0,
						930.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_blurv @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_blurv"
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
									"code": "// f_blur: enlarge the blurred texture to render size (cubic B-spline in 4 bilinear reads; a straight read at level 0),\n// then Gain, Charge and bypass. in1 = blurred, in2 = the source. The far edges need no fold here: the blurred texture\n// reaches past the frame. The near edges fold with abs(). Mirror: tests/modules/blur/blur_mirror.py `enlarge`, `blur`.\nParam tex_w(1);\nParam tex_h(1);\nParam ren_w(1);\nParam ren_h(1);\nParam level(0);\nParam gain(1);\nParam charge(0);\nParam bypass_gate(0);\nshrink = pow(2.0, level);\nsx = norm.x * ren_w / shrink - 0.5;\nsy = norm.y * ren_h / shrink - 0.5;\nix = floor(sx);\niy = floor(sy);\nax = sx - ix;\nay = sy - iy;\nwx0 = (1.0 - ax) * (1.0 - ax) * (1.0 - ax) / 6.0;\nwx1 = (3.0 * ax * ax * ax - 6.0 * ax * ax + 4.0) / 6.0;\nwx2 = (-3.0 * ax * ax * ax + 3.0 * ax * ax + 3.0 * ax + 1.0) / 6.0;\nwx3 = ax * ax * ax / 6.0;\nwy0 = (1.0 - ay) * (1.0 - ay) * (1.0 - ay) / 6.0;\nwy1 = (3.0 * ay * ay * ay - 6.0 * ay * ay + 4.0) / 6.0;\nwy2 = (-3.0 * ay * ay * ay + 3.0 * ay * ay + 3.0 * ay + 1.0) / 6.0;\nwy3 = ay * ay * ay / 6.0;\ngx0 = wx0 + wx1;\ngx1 = wx2 + wx3;\ngy0 = wy0 + wy1;\ngy1 = wy2 + wy3;\nua = abs(ix - 0.5 + wx1 / gx0) / tex_w;\nub = abs(ix + 1.5 + wx3 / gx1) / tex_w;\nva = abs(iy - 0.5 + wy1 / gy0) / tex_h;\nvb = abs(iy + 1.5 + wy3 / gy1) / tex_h;\nbig = gy0 * (gx0 * sample(in1, vec(ua, va), boundmode=\"clamp\") + gx1 * sample(in1, vec(ub, va), boundmode=\"clamp\"))\n    + gy1 * (gx0 * sample(in1, vec(ua, vb), boundmode=\"clamp\") + gx1 * sample(in1, vec(ub, vb), boundmode=\"clamp\"));\nflat_read = nearest(in1, vec((floor(norm.x * ren_w) + 0.5) / tex_w, (floor(norm.y * ren_h) + 0.5) / tex_h));\nsoft = switch(level >= 0.5, big, flat_read);\nridge = dot(soft, vec(1.0, -1.0, 0.0, 0.0));\nhill = 0.5 + gain * ridge;\ncolor = soft * gain;\nplain = color * vec(1.0, 1.0, 1.0, 0.0) + vec(0.0, 0.0, 0.0, 1.0);\ncharged = vec(hill, hill, hill, 1.0);\nmade = switch(charge >= 0.5, charged, plain);\nout1 = switch(bypass_gate >= 0.5, nearest(in2, norm), made);\n",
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
						510.0,
						990.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blur_last @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blur_last"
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
						1158.951600308978,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "blur_autopattr"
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
						938.951600308978,
						260.0,
						120.0,
						150.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						116.0,
						156.0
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
						1158.951600308978,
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
					"text": "Blur"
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
						1158.951600308978,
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
						1158.951600308978,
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
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Off: each color is blurred on its own. On: red counts up and green down, and the result is gray, 0.5 where nothing is",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_blur_last::charge",
					"parameter_enable": 1,
					"patching_rect": [
						30.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						48.0,
						21.0,
						64.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Off",
								"On"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "charge",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "charge",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "charge"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "charge",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						950.0,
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
						42.0,
						18.0
					],
					"text": "Charge",
					"textjustification": 0,
					"varname": "lbl_charge"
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
					"hint": "How wide the blur is, as a share of the frame height (its sigma). The same value looks the same at any render size. 0 passes the input",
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
						46.5,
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
								0.02
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "width",
							"parameter_mmax": 0.2,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_exponent": 2.0,
							"parameter_shortname": "width",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "width"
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
						35.0,
						40.0,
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
					"id": "obj-26",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Multiplies the result. A small dot spread wide is very faint, so dots need a high Gain, about 20",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_blur_last::gain",
					"parameter_enable": 1,
					"patching_rect": [
						258.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						133.0,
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
							"parameter_mmax": 200.0,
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
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "gain",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						950.0,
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
						68.5,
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
					"id": "obj-29",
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
						1158.951600308978,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						94.0,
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
					"id": "obj-30",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1158.951600308978,
						160.0,
						131.0,
						22.0
					],
					"text": "prepend param bypass_gate"
				}
			},
			{
				"box": {
					"id": "obj-raw-1",
					"maxclass": "newobj",
					"text": "t l l",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						330.0,
						1152.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-2",
					"maxclass": "newobj",
					"text": "v8 f_blur.js",
					"numinlets": 1,
					"numoutlets": 17,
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
						""
					],
					"patching_rect": [
						330.0,
						1412.0,
						600.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-3",
					"maxclass": "newobj",
					"text": "r dim",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						1352.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-4",
					"maxclass": "newobj",
					"text": "loadbang",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						410.0,
						1352.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-5",
					"maxclass": "newobj",
					"text": "s trig_res",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						410.0,
						1382.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-6",
					"maxclass": "newobj",
					"text": "prepend width",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						510.0,
						1352.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-10",
					"maxclass": "newobj",
					"text": "gate 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1128.951600308978,
						732.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-11",
					"maxclass": "newobj",
					"text": "gate 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1128.951600308978,
						792.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"text": "gate 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1128.951600308978,
						852.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-13",
					"maxclass": "newobj",
					"text": "gate 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1128.951600308978,
						912.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-14",
					"maxclass": "newobj",
					"text": "gate 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1128.951600308978,
						972.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-15",
					"maxclass": "newobj",
					"text": "gate 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1128.951600308978,
						1032.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-16",
					"maxclass": "newobj",
					"text": "gate 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						1128.951600308978,
						1092.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"width",
						"feather",
						0.0,
						0.2,
						46.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						1792.0,
						116.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						101.0,
						116.0,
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
						1158.951600308978,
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
					"text": "s #0_charge",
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
					"text": "s #0_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						258.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s3"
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
						922.0,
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
					"text": "r #0_charge",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						922.0,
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
					"text": "r #0_gain",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						922.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r3"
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
						"obj-raw-1",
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
						"obj-5",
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
						"obj-raw-1",
						1
					],
					"destination": [
						"obj-5",
						1
					],
					"midpoints": [
						360.5,
						1180.0,
						28.0,
						1180.0,
						28.0,
						984.0,
						700.5,
						984.0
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
						"obj-raw-10",
						1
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
						"obj-raw-2",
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
						"obj-23",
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
						"obj-raw-6",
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
						"obj-raw-2",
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
						"obj-raw-2",
						1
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
						"obj-raw-2",
						2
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
						"obj-raw-2",
						3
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
						"obj-raw-2",
						4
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
						"obj-raw-2",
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
						"obj-raw-2",
						6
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
						"obj-raw-10",
						0
					],
					"destination": [
						"obj-50",
						0
					],
					"midpoints": [
						1138.451600308978,
						760.0,
						23.0,
						760.0,
						23.0,
						444.0,
						519.5,
						444.0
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
						"obj-51",
						0
					],
					"midpoints": [
						1138.451600308978,
						820.0,
						18.0,
						820.0,
						18.0,
						504.0,
						519.5,
						504.0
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
						"obj-52",
						0
					],
					"midpoints": [
						1138.451600308978,
						880.0,
						13.0,
						880.0,
						13.0,
						564.0,
						519.5,
						564.0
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
						"obj-53",
						0
					],
					"midpoints": [
						1138.451600308978,
						940.0,
						8.0,
						940.0,
						8.0,
						624.0,
						519.5,
						624.0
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
						"obj-54",
						0
					],
					"midpoints": [
						1138.451600308978,
						1000.0,
						28.0,
						1000.0,
						28.0,
						684.0,
						519.5,
						684.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1138.451600308978,
						1060.0,
						23.0,
						1060.0,
						23.0,
						744.0,
						519.5,
						744.0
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
						"obj-56",
						0
					],
					"midpoints": [
						1138.451600308978,
						1120.0,
						18.0,
						1120.0,
						18.0,
						804.0,
						519.5,
						804.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-10",
						1
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						1169.451600308978,
						760.0,
						13.0,
						760.0,
						13.0,
						864.0,
						519.5,
						864.0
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
						"obj-57",
						0
					],
					"midpoints": [
						1169.451600308978,
						820.0,
						8.0,
						820.0,
						8.0,
						864.0,
						519.5,
						864.0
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
						"obj-57",
						0
					],
					"midpoints": [
						1169.451600308978,
						880.0,
						28.0,
						880.0,
						28.0,
						864.0,
						519.5,
						864.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-13",
						1
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						1169.451600308978,
						940.0,
						23.0,
						940.0,
						23.0,
						864.0,
						519.5,
						864.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-14",
						1
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						1169.451600308978,
						1000.0,
						18.0,
						1000.0,
						18.0,
						864.0,
						519.5,
						864.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-15",
						1
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						1169.451600308978,
						1060.0,
						13.0,
						1060.0,
						13.0,
						864.0,
						519.5,
						864.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-16",
						1
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						1169.451600308978,
						1120.0,
						8.0,
						1120.0,
						8.0,
						864.0,
						519.5,
						864.0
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
						"obj-raw-11",
						1
					],
					"midpoints": [
						519.5,
						478.0,
						726.0,
						478.0,
						726.0,
						786.0,
						1169.451600308978,
						786.0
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
						"obj-raw-12",
						1
					],
					"midpoints": [
						519.5,
						541.0,
						738.0,
						541.0,
						738.0,
						843.0,
						1169.451600308978,
						843.0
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
						"obj-raw-13",
						1
					],
					"midpoints": [
						519.5,
						604.0,
						750.0,
						604.0,
						750.0,
						900.0,
						1169.451600308978,
						900.0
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
						"obj-raw-14",
						1
					],
					"midpoints": [
						519.5,
						658.0,
						762.0,
						658.0,
						762.0,
						966.0,
						1169.451600308978,
						966.0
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
						"obj-raw-15",
						1
					],
					"midpoints": [
						519.5,
						721.0,
						774.0,
						721.0,
						774.0,
						1023.0,
						1169.451600308978,
						1023.0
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
						"obj-raw-16",
						1
					],
					"midpoints": [
						519.5,
						784.0,
						786.0,
						784.0,
						786.0,
						1080.0,
						1169.451600308978,
						1080.0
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
						"obj-raw-2",
						7
					],
					"destination": [
						"obj-50",
						0
					],
					"midpoints": [
						593.6875,
						1440.0,
						28.0,
						1440.0,
						28.0,
						444.0,
						519.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						8
					],
					"destination": [
						"obj-51",
						0
					],
					"midpoints": [
						630.0,
						1440.0,
						23.0,
						1440.0,
						23.0,
						504.0,
						519.5,
						504.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						9
					],
					"destination": [
						"obj-52",
						0
					],
					"midpoints": [
						666.3125,
						1440.0,
						18.0,
						1440.0,
						18.0,
						564.0,
						519.5,
						564.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						10
					],
					"destination": [
						"obj-53",
						0
					],
					"midpoints": [
						702.625,
						1440.0,
						13.0,
						1440.0,
						13.0,
						624.0,
						519.5,
						624.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						11
					],
					"destination": [
						"obj-54",
						0
					],
					"midpoints": [
						738.9375,
						1440.0,
						8.0,
						1440.0,
						8.0,
						684.0,
						519.5,
						684.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						12
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						775.25,
						1440.0,
						28.0,
						1440.0,
						28.0,
						744.0,
						519.5,
						744.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						13
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						811.5625,
						1440.0,
						23.0,
						1440.0,
						23.0,
						804.0,
						519.5,
						804.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						14
					],
					"destination": [
						"obj-57",
						0
					],
					"midpoints": [
						847.875,
						1440.0,
						18.0,
						1440.0,
						18.0,
						864.0,
						519.5,
						864.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						15
					],
					"destination": [
						"obj-58",
						0
					],
					"midpoints": [
						884.1875,
						1440.0,
						13.0,
						1440.0,
						13.0,
						924.0,
						519.5,
						924.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						16
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						920.5,
						1440.0,
						8.0,
						1440.0,
						8.0,
						984.0,
						519.5,
						984.0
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
						"obj-26",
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
						"rt-r1",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						983.0,
						519.5,
						983.0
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
						983.0,
						519.5,
						983.0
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
						"obj-5",
						0
					],
					"midpoints": [
						349.5,
						983.0,
						519.5,
						983.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"charge",
				"charge",
				0
			],
			"obj-23": [
				"width",
				"width",
				0
			],
			"obj-26": [
				"gain",
				"gain",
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