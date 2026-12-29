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
			700.0,
			520.0
		],
		"openinpresentation": 1,
		"boxes": [
			{
				"box": {
					"id": "bg",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500,
						20,
						150,
						104
					],
					"presentation": 1,
					"presentation_rect": [
						0,
						0,
						150,
						104
					],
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
					"proportion": 0.5
				}
			},
			{
				"box": {
					"id": "obj-19f",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500,
						255.0,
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
					"background": 0,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Takes: no vecfield or tensor",
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "obj-19g",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500,
						262.0,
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
					"background": 0,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Outputs: no vecfield or tensor",
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "title",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500,
						140,
						100,
						21
					],
					"presentation": 1,
					"presentation_rect": [
						10.5,
						0.0,
						92.0,
						21.0
					],
					"text": "Brush",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "menu",
					"maxclass": "umenu",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						20,
						150,
						130,
						20
					],
					"outlettype": [
						"int",
						"",
						""
					],
					"presentation": 1,
					"presentation_rect": [
						8.0,
						25.0,
						134.0,
						20.0
					],
					"items": [],
					"fontname": "Ableton Sans Light",
					"fontsize": 10.0,
					"hint": "built-in brushes, your own picture, or a folder of them"
				}
			},
			{
				"box": {
					"id": "droptext",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500,
						215,
						134,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						8.0,
						57.0,
						134.0,
						17.0
					],
					"text": "drop a picture or folder",
					"textjustification": 1,
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "drop",
					"maxclass": "dropfile",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						500,
						240,
						134,
						30
					],
					"outlettype": [
						"",
						""
					],
					"presentation": 1,
					"presentation_rect": [
						8.0,
						50.0,
						134.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "dropbg",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500,
						180,
						134,
						30
					],
					"presentation": 1,
					"presentation_rect": [
						8.0,
						50.0,
						134.0,
						30.0
					],
					"bgcolor": [
						0.08,
						0.08,
						0.08,
						1.0
					],
					"border": 1,
					"bordercolor": [
						0.3,
						0.3,
						0.3,
						1.0
					],
					"mode": 0
				}
			},
			{
				"box": {
					"id": "inv",
					"maxclass": "live.text",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						500,
						300,
						46,
						16
					],
					"outlettype": [
						"",
						""
					],
					"presentation": 1,
					"presentation_rect": [
						8.0,
						83.5,
						46.0,
						16.0
					],
					"parameter_enable": 1,
					"varname": "invert",
					"text": "Invert",
					"texton": "Invert",
					"hint": "for black drawings on white",
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"off",
								"on"
							],
							"parameter_initial": [
								0
							],
							"parameter_initial_enable": 1,
							"parameter_longname": "invert",
							"parameter_mmax": 1,
							"parameter_modmode": 0,
							"parameter_shortname": "invert",
							"parameter_type": 2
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
					"id": "in0",
					"maxclass": "inlet",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						20,
						20,
						30,
						30
					],
					"outlettype": [
						""
					],
					"comment": "control: brush <n>, path <file or folder>, invert <0/1>"
				}
			},
			{
				"box": {
					"id": "rt",
					"maxclass": "newobj",
					"numinlets": 4,
					"numoutlets": 4,
					"patching_rect": [
						20,
						60,
						149.5,
						22
					],
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"text": "route brush path invert"
				}
			},
			{
				"box": {
					"id": "pb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20,
						90,
						84.5,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend brush"
				}
			},
			{
				"box": {
					"id": "pp",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						130,
						90,
						78.0,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend path"
				}
			},
			{
				"box": {
					"id": "js",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"patching_rect": [
						130,
						220,
						84.5,
						22
					],
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"text": "js f_brush.js",
					"varname": "brushes"
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300,
						60,
						52.0,
						22
					],
					"outlettype": [
						"bang"
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "dl",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300,
						90,
						52.0,
						22
					],
					"outlettype": [
						""
					],
					"text": "deferlow"
				}
			},
			{
				"box": {
					"id": "init",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						300,
						120,
						40,
						22
					],
					"outlettype": [
						""
					],
					"text": "init"
				}
			},
			{
				"box": {
					"id": "pc",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20,
						180,
						91.0,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend choose"
				}
			},
			{
				"box": {
					"id": "pt",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						300,
						260,
						104.0,
						22
					],
					"outlettype": [
						"",
						"",
						""
					],
					"text": "pattr brush_path",
					"varname": "brush_path"
				}
			},
			{
				"box": {
					"id": "pp2",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300,
						290,
						78.0,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend path"
				}
			},
			{
				"box": {
					"id": "ap",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"patching_rect": [
						420,
						260,
						58.5,
						22
					],
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"text": "autopattr",
					"varname": "brush_autopattr"
				}
			},
			{
				"box": {
					"id": "sel",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						300,
						320,
						65.0,
						22
					],
					"outlettype": [
						"bang",
						"bang",
						""
					],
					"text": "select 0 1"
				}
			},
			{
				"box": {
					"id": "od",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						300,
						350,
						65.0,
						22
					],
					"outlettype": [
						"",
						"bang"
					],
					"text": "opendialog"
				}
			},
			{
				"box": {
					"id": "of",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						420,
						350,
						97.5,
						22
					],
					"outlettype": [
						"",
						"bang"
					],
					"text": "opendialog fold"
				}
			},
			{
				"box": {
					"id": "mx",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						130,
						260,
						220,
						22
					],
					"outlettype": [
						"jit_matrix",
						""
					],
					"text": "jit.matrix #0_brush_m 4 char 256 256"
				}
			},
			{
				"box": {
					"id": "draw",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						20,
						260,
						40,
						22
					],
					"outlettype": [
						""
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"id": "tb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20,
						290,
						40,
						22
					],
					"outlettype": [
						"bang"
					],
					"text": "t b"
				}
			},
			{
				"box": {
					"id": "piv",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						200,
						320,
						130.0,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend param invert"
				}
			},
			{
				"box": {
					"id": "pix",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						130,
						390,
						360,
						22
					],
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name #0_brush_pix @adapt 0 @dim 256 256",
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
							600.0,
							450.0
						],
						"boxes": [
							{
								"box": {
									"id": "g-in",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"patching_rect": [
										20,
										20,
										30,
										22
									],
									"outlettype": [
										""
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "g-code",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"patching_rect": [
										20,
										60,
										520,
										200
									],
									"outlettype": [
										""
									],
									"code": "Param invert(0);\nv = dot(sample(in1, norm), vec(0.299, 0.587, 0.114, 0.0));\nv = mix(v, 1.0 - v, invert) * sample(in1, norm).w;\nout1 = vec(v, v, v, 1.0);\n"
								}
							},
							{
								"box": {
									"id": "g-out",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20,
										280,
										40,
										22
									],
									"outlettype": [],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g-in",
										0
									],
									"destination": [
										"g-code",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										0
									],
									"destination": [
										"g-out",
										0
									]
								}
							}
						]
					}
				}
			},
			{
				"box": {
					"id": "out0",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						130,
						440,
						30,
						30
					],
					"comment": "brush texture (to Hatch's second inlet)"
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"in0",
						0
					],
					"destination": [
						"rt",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt",
						0
					],
					"destination": [
						"pb",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt",
						1
					],
					"destination": [
						"pp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt",
						2
					],
					"destination": [
						"inv",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pb",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pp",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"dl",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"init",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"init",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"menu",
						0
					],
					"destination": [
						"pc",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pc",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"drop",
						0
					],
					"destination": [
						"pp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"od",
						0
					],
					"destination": [
						"pp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"of",
						0
					],
					"destination": [
						"pp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						0
					],
					"destination": [
						"menu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						1
					],
					"destination": [
						"mx",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						2
					],
					"destination": [
						"pt",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						3
					],
					"destination": [
						"sel",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt",
						0
					],
					"destination": [
						"pp2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pp2",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sel",
						0
					],
					"destination": [
						"od",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sel",
						1
					],
					"destination": [
						"of",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"draw",
						0
					],
					"destination": [
						"tb",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tb",
						0
					],
					"destination": [
						"mx",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mx",
						0
					],
					"destination": [
						"pix",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"inv",
						0
					],
					"destination": [
						"piv",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"piv",
						0
					],
					"destination": [
						"pix",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix",
						0
					],
					"destination": [
						"out0",
						0
					]
				}
			}
		],
		"parameters": {
			"inv": [
				"invert",
				"invert",
				0
			],
			"inherited_shortname": 1
		},
		"autosave": 0
	}
}