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
						760.0,
						30.0
					],
					"text": "Tensor Blend: a picture's edges and a hand-set line field"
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
					"text": "Click OFF in the Render box to start, pick a source, then change Mode in Tensor Blend."
				}
			},
			{
				"box": {
					"id": "src",
					"maxclass": "bpatcher",
					"name": "vs_sources_main.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						20.0,
						75.0,
						296.4,
						125.5
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "tm",
					"maxclass": "bpatcher",
					"name": "f_tf_tensormap.maxpat",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						20.0,
						215.0,
						154.0,
						97.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"varname": "f_tf_tensormap"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "au",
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
						183.0,
						215.0,
						133.0,
						212.0
					],
					"varname": "f_tf_author",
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
					"id": "bl",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_blend.maxpat",
					"numinlets": 3,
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
						340.0,
						133.0,
						128.0
					],
					"varname": "f_tf_blend",
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-3b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						314.0,
						20.0,
						22.0
					],
					"text": "A"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-4b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						183.0,
						428.0,
						20.0,
						22.0
					],
					"text": "B"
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
						20.0,
						484.0,
						160.0,
						22.0
					],
					"text": "START HERE: click OFF"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "ren",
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
						508.0,
						97.0,
						146.5
					],
					"varname": "vs_render",
					"viewvisibility": 1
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
						200.0,
						470.0,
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
						228.0,
						471.0,
						110.0,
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
						245.0,
						500.0,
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
						200.0,
						526.0,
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
						200.0,
						552.0,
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
						200.0,
						578.0,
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
						200.0,
						604.0,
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
						20.0,
						675.0,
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
						48.0,
						676.0,
						150.0,
						22.0
					],
					"text": "fade across (inlet 2)"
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
						200.0,
						650.0,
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
						200.0,
						676.0,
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
						20.0,
						712.0,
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
					"id": "hl",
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
						345.0,
						75.0,
						191.0,
						149.0
					],
					"varname": "hatch_l",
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
					"id": "pl",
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
						345.0,
						240.0,
						330.0,
						345.0
					],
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
					"id": "hr",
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
						695.0,
						75.0,
						191.0,
						149.0
					],
					"varname": "hatch_r",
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
					"id": "pr",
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
						695.0,
						240.0,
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
						345.0,
						591.0,
						340.0,
						22.0
					],
					"text": "Tensor Blend, drawn by Hatch"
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
						695.0,
						591.0,
						340.0,
						22.0
					],
					"text": "The picture's edges alone (A)"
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
						345.0,
						623.0,
						700.0,
						92.0
					],
					"text": "1. Fill: do the edges hold while Author fills the gaps? On live video, does it flicker where they meet?\n2. Add: does Author bend the whole figure? Then turn Level off: the edges should take over.\n3. Direction: set the left Hatch's Floor to about 0.5. Is the figure cut out of Author's strokes?\n4. Turn: switch on \"turn Angle slowly\". Do the picture's own strokes swivel in place?\n5. Ride In 1, In 2 and Master in each mode, through 0 too. Below 0 a side's lines turn by 90 degrees. Any spot dead or jumpy?",
					"linecount": 5
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"src",
						0
					],
					"destination": [
						"tm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tm",
						0
					],
					"destination": [
						"bl",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"au",
						0
					],
					"destination": [
						"bl",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bl",
						0
					],
					"destination": [
						"hl",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tm",
						0
					],
					"destination": [
						"hr",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hl",
						0
					],
					"destination": [
						"pl",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hr",
						0
					],
					"destination": [
						"pr",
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
						"bl",
						2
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
						"au",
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
			}
		]
	}
}