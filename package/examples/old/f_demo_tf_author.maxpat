{
	"patcher": {
		"fileversion": 1,
		"appversion": {
			"major": 9,
			"minor": 2,
			"revision": 0,
			"architecture": "x64",
			"modernui": 1
		},
		"classnamespace": "box",
		"rect": [
			80.0,
			100.0,
			1040.0,
			800.0
		],
		"autosave": 0,
		"boxes": [
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 20.0,
					"id": "t-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						12.0,
						560.0,
						30.0
					],
					"text": "Author: a line field set by hand"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						42.0,
						760.0,
						22.0
					],
					"text": "Click OFF in the Render box (bottom left) to start. Then drag points 1 and 2 on Author's pad."
				}
			},
			{
				"box": {
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"parameter_enable": 0,
					"patching_rect": [
						20.0,
						80.0,
						24.0,
						24.0
					],
					"id": "obj-20"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						81.0,
						120.0,
						22.0
					],
					"text": "turn Angle slowly"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						72.0,
						110.0,
						45.0,
						22.0
					],
					"text": "r draw",
					"id": "obj-21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20.0,
						138.0,
						71.0,
						22.0
					],
					"text": "gate",
					"id": "obj-22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"outlettype": [
						"int",
						"",
						"",
						"int"
					],
					"patching_rect": [
						20.0,
						164.0,
						95.0,
						22.0
					],
					"text": "counter 0 719",
					"id": "obj-23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					],
					"patching_rect": [
						20.0,
						190.0,
						50.0,
						22.0
					],
					"text": "* 0.25",
					"id": "obj-24"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20.0,
						216.0,
						90.0,
						22.0
					],
					"text": "prepend angle",
					"id": "obj-25"
				}
			},
			{
				"box": {
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"parameter_enable": 0,
					"patching_rect": [
						165.0,
						80.0,
						24.0,
						24.0
					],
					"id": "obj-30"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-4",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						81.0,
						115.0,
						22.0
					],
					"text": "gradient on mask"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						110.0,
						45.0,
						22.0
					],
					"text": "r draw",
					"id": "obj-31"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						190.0,
						138.0,
						130.0,
						36.0
					],
					"text": "jit.gl.pix vsynth @adapt 0 @dim 256 256",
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
									"id": "obj-1",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										50.0,
										20.0,
										30.0,
										22.0
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"code": "// black in the left third, then up to white at the right\nramp = clamp((norm.x - 0.33) / 0.6, 0, 1);\nout1 = vec(ramp, ramp, ramp, 1);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										50.0,
										60.0,
										320.0,
										80.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										50.0,
										160.0,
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
										"obj-1",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							}
						]
					},
					"linecount": 2,
					"id": "obj-32"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						165.0,
						190.0,
						71.0,
						22.0
					],
					"text": "gate",
					"id": "obj-33"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-5",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_author.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						20.0,
						250.0,
						140.0,
						218.0
					],
					"varname": "f_tf_author",
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-11",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						215.0,
						250.0,
						100.0,
						103.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						215.0,
						355.0,
						100.0,
						22.0
					],
					"text": "the gradient"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-6",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_render.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						""
					],
					"patching_rect": [
						20.0,
						490.0,
						97.0,
						146.5
					],
					"varname": "vs_render",
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						125.0,
						510.0,
						130.0,
						38.0
					],
					"text": "START HERE:\nclick OFF",
					"linecount": 2
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-7",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_hatch.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						330.0,
						80.0,
						191.0,
						149.0
					],
					"varname": "f_tf_hatch",
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-8",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_glyph.maxpat",
					"numinlets": 2,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						680.0,
						80.0,
						191.0,
						149.0
					],
					"varname": "f_tf_glyph",
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-9",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						330.0,
						245.0,
						330.0,
						345.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-10",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						680.0,
						245.0,
						330.0,
						345.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						330.0,
						595.0,
						330.0,
						22.0
					],
					"text": "Hatch: strokes follow the lines"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-7",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						680.0,
						595.0,
						350.0,
						22.0
					],
					"text": "Glyph: needles where Stretch is high, circles at each point"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						330.0,
						630.0,
						690.0,
						120.0
					],
					"text": "1. Drag the points: does the whole field follow smoothly? Shift drags finely. Is the pad big enough?\n2. Swap the Type menus. A Whorl should go from star to spiral to rings as Angle goes to 90.\n3. Turn on points 3 and 4. Do four make something you'd use, or are two enough?\n4. Stretch and Core: is the useful part of each dial easy to find?\n5. Switch the gradient on: no marks where it is black, and the others keep their direction.\n    Hatch's Floor and Glyph's Gate move the edge.\n6. Switch \"turn Angle slowly\" on: there should be no jump when it starts over.",
					"linecount": 7
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"obj-20",
						0
					],
					"destination": [
						"obj-22",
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
						"obj-22",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-22",
						0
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
						"obj-25",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-25",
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
						"obj-30",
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
						"obj-31",
						0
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
						1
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
						"obj-11",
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
						1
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
						"obj-7",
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
						"obj-8",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-7",
						0
					],
					"destination": [
						"obj-9",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-8",
						0
					],
					"destination": [
						"obj-10",
						0
					]
				}
			}
		]
	}
}