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
			20.0,
			45.0,
			1160.0,
			720.0
		],
		"gridsize": [
			15.0,
			15.0
		],
		"boxes": [
			{
				"box": {
					"id": "c1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						8.0,
						600.0,
						30.0
					],
					"text": "Routing and compositing",
					"fontface": 1,
					"fontsize": 20.0
				}
			},
			{
				"box": {
					"id": "c2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						36.0,
						600.0,
						20.0
					],
					"text": "Send four pictures to four places, then put them together two ways."
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						96.0,
						60.0,
						22.0
					],
					"text": "loadbang",
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "del",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						124.0,
						65.0,
						22.0
					],
					"text": "delay 500",
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "c3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2100.0,
						160.0,
						200.0,
						20.0
					],
					"text": "Opening settings",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "texrouter29",
					"maxclass": "bpatcher",
					"numinlets": 4,
					"numoutlets": 4,
					"patching_rect": [
						190.0,
						250.0,
						213.0,
						130.0
					],
					"name": "f_texrouter.maxpat",
					"varname": "texrouter29",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "t30",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						248.0,
						24.0,
						24.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "o33",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						280.0,
						90.0,
						22.0
					],
					"text": "metro 4000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o34",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						20.0,
						308.0,
						90.0,
						22.0
					],
					"text": "counter 0 1",
					"outlettype": [
						"",
						"",
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "o35",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						20.0,
						336.0,
						90.0,
						22.0
					],
					"text": "select 0 1",
					"outlettype": [
						"",
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "m36",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						366.0,
						150.0,
						36.0
					],
					"text": "cell 0 0 0, cell 1 1 0, cell 0 1 1, cell 1 0 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m37",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						408.0,
						50.0,
						22.0
					],
					"text": "reset",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "splitscreen43",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 2,
					"patching_rect": [
						700.0,
						110.0,
						190.0,
						270.0
					],
					"name": "f_splitscreen.maxpat",
					"varname": "splitscreen43",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "blend52",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						110.0,
						155.0,
						246.0
					],
					"name": "f_blend.maxpat",
					"varname": "blend52",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						960.0,
						96.0,
						40.0,
						22.0
					],
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_msg",
					"maxclass": "message",
					"text": "check",
					"patching_rect": [
						1010.0,
						126.0,
						45.0,
						22.0
					],
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_r",
					"maxclass": "newobj",
					"text": "r draw",
					"patching_rect": [
						2100.0,
						360.0,
						45.0,
						22.0
					],
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_gate",
					"maxclass": "newobj",
					"text": "gate 1 1",
					"patching_rect": [
						1070.0,
						126.0,
						55.0,
						22.0
					],
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_js",
					"maxclass": "newobj",
					"text": "js f_render_check.js",
					"patching_rect": [
						960.0,
						156.0,
						120.0,
						22.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_pc",
					"maxclass": "newobj",
					"text": "pcontrol",
					"patching_rect": [
						960.0,
						186.0,
						55.0,
						22.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rdraw",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						392.0,
						50.0,
						22.0
					],
					"text": "r draw",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "load0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						420.0,
						260.0,
						22.0
					],
					"text": "importmovie f_still_balloons.png",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mat0",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2100.0,
						448.0,
						170.0,
						22.0
					],
					"text": "jit.matrix 4 char 1280 720",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "pic0",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2100.0,
						480.0,
						220.0,
						22.0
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
							600.0,
							450.0
						],
						"boxes": [
							{
								"box": {
									"id": "g0",
									"maxclass": "newobj",
									"text": "in 1",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										20.0,
										40.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "g2",
									"maxclass": "newobj",
									"text": "out 1",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										90.0,
										40.0,
										22.0
									]
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g2",
										0
									]
								}
							}
						]
					},
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name route_pic0 @adapt 0 @dim 1280 720 @type char"
				}
			},
			{
				"box": {
					"id": "src0",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						62.0,
						130.0,
						108.0
					],
					"name": "vs_preview.maxpat",
					"varname": "src0",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "load1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2380.0,
						420.0,
						260.0,
						22.0
					],
					"text": "importmovie f_still_leaves.png",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mat1",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2380.0,
						448.0,
						170.0,
						22.0
					],
					"text": "jit.matrix 4 char 1280 720",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "pic1",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2380.0,
						480.0,
						220.0,
						22.0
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
							600.0,
							450.0
						],
						"boxes": [
							{
								"box": {
									"id": "g0",
									"maxclass": "newobj",
									"text": "in 1",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										20.0,
										40.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "g2",
									"maxclass": "newobj",
									"text": "out 1",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										90.0,
										40.0,
										22.0
									]
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g2",
										0
									]
								}
							}
						]
					},
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name route_pic1 @adapt 0 @dim 1280 720 @type char"
				}
			},
			{
				"box": {
					"id": "src1",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						160.0,
						62.0,
						130.0,
						108.0
					],
					"name": "vs_preview.maxpat",
					"varname": "src1",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "load2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2660.0,
						420.0,
						260.0,
						22.0
					],
					"text": "importmovie f_still_tiles.png",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mat2",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2660.0,
						448.0,
						170.0,
						22.0
					],
					"text": "jit.matrix 4 char 1280 720",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "pic2",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2660.0,
						480.0,
						220.0,
						22.0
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
							600.0,
							450.0
						],
						"boxes": [
							{
								"box": {
									"id": "g0",
									"maxclass": "newobj",
									"text": "in 1",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										20.0,
										40.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "g2",
									"maxclass": "newobj",
									"text": "out 1",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										90.0,
										40.0,
										22.0
									]
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g2",
										0
									]
								}
							}
						]
					},
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name route_pic2 @adapt 0 @dim 1280 720 @type char"
				}
			},
			{
				"box": {
					"id": "src2",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300.0,
						62.0,
						130.0,
						108.0
					],
					"name": "vs_preview.maxpat",
					"varname": "src2",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "load3",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2940.0,
						420.0,
						260.0,
						22.0
					],
					"text": "importmovie f_still_planet.png",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mat3",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2940.0,
						448.0,
						170.0,
						22.0
					],
					"text": "jit.matrix 4 char 1280 720",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "pic3",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2940.0,
						480.0,
						220.0,
						22.0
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
							600.0,
							450.0
						],
						"boxes": [
							{
								"box": {
									"id": "g0",
									"maxclass": "newobj",
									"text": "in 1",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										20.0,
										40.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "g2",
									"maxclass": "newobj",
									"text": "out 1",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										90.0,
										40.0,
										22.0
									]
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g2",
										0
									]
								}
							}
						]
					},
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name route_pic3 @adapt 0 @dim 1280 720 @type char"
				}
			},
			{
				"box": {
					"id": "src3",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						440.0,
						62.0,
						130.0,
						108.0
					],
					"name": "vs_preview.maxpat",
					"varname": "src3",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "h1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						410.0,
						224.0,
						180.0,
						20.0
					],
					"text": "1. Route: f_texrouter",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "rt0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						410.0,
						246.0,
						180.0,
						20.0
					],
					"text": "Each square sends one"
				}
			},
			{
				"box": {
					"id": "rt1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						410.0,
						264.0,
						180.0,
						20.0
					],
					"text": "input to one output."
				}
			},
			{
				"box": {
					"id": "rt2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						410.0,
						282.0,
						180.0,
						20.0
					],
					"text": "Click a square."
				}
			},
			{
				"box": {
					"id": "set0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "reset",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "hs",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						222.0,
						150.0,
						20.0
					],
					"text": "The swap",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "st",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						50.0,
						250.0,
						100.0,
						20.0
					],
					"text": "every 4 s"
				}
			},
			{
				"box": {
					"id": "set1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o0v",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						440.0,
						112.0,
						100.0
					],
					"name": "vs_preview.maxpat",
					"varname": "o0v",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "ol0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						206.0,
						540.0,
						80.0,
						20.0
					],
					"text": "output 0"
				}
			},
			{
				"box": {
					"id": "o1v",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						312.0,
						440.0,
						112.0,
						100.0
					],
					"name": "vs_preview.maxpat",
					"varname": "o1v",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "ol1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						328.0,
						540.0,
						80.0,
						20.0
					],
					"text": "output 1"
				}
			},
			{
				"box": {
					"id": "o2v",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						434.0,
						440.0,
						112.0,
						100.0
					],
					"name": "vs_preview.maxpat",
					"varname": "o2v",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "ol2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						450.0,
						540.0,
						80.0,
						20.0
					],
					"text": "output 2"
				}
			},
			{
				"box": {
					"id": "o3v",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						556.0,
						440.0,
						112.0,
						100.0
					],
					"name": "vs_preview.maxpat",
					"varname": "o3v",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "ol3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						572.0,
						540.0,
						80.0,
						20.0
					],
					"text": "output 3"
				}
			},
			{
				"box": {
					"id": "h2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700.0,
						40.0,
						200.0,
						20.0
					],
					"text": "2. Wedges: f_splitscreen",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "set2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "split_mode 1, angle1 0., angle2 270., feather_px 2., gap_px 6.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "va",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						700.0,
						402.0,
						200.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "va",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "h3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						940.0,
						40.0,
						180.0,
						20.0
					],
					"text": "3. Blend two: f_blend",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "set3",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "mode 18",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vb",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						402.0,
						200.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vb",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "bt0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						940.0,
						560.0,
						210.0,
						20.0
					],
					"text": "Outputs 0 and 1, in Difference:"
				}
			},
			{
				"box": {
					"id": "bt1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						940.0,
						578.0,
						210.0,
						20.0
					],
					"text": "equal colors come out black."
				}
			},
			{
				"box": {
					"id": "why0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						190.0,
						644.0,
						420.0,
						20.0
					],
					"text": "Both results follow the router: when it swaps"
				}
			},
			{
				"box": {
					"id": "why1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						190.0,
						662.0,
						420.0,
						20.0
					],
					"text": "two pictures, they change places in each."
				}
			},
			{
				"box": {
					"id": "why2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						190.0,
						680.0,
						420.0,
						20.0
					],
					"text": "Play this: Angle 1 on f_splitscreen, Mode on f_blend."
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"rc_t",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_t",
						1
					],
					"destination": [
						"rc_msg",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_msg",
						0
					],
					"destination": [
						"rc_js",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_t",
						0
					],
					"destination": [
						"rc_gate",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_r",
						0
					],
					"destination": [
						"rc_gate",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_gate",
						0
					],
					"destination": [
						"rc_js",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_js",
						0
					],
					"destination": [
						"rc_pc",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"del",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"load0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"load0",
						0
					],
					"destination": [
						"mat0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rdraw",
						0
					],
					"destination": [
						"mat0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mat0",
						0
					],
					"destination": [
						"pic0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pic0",
						0
					],
					"destination": [
						"src0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"load1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"load1",
						0
					],
					"destination": [
						"mat1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rdraw",
						0
					],
					"destination": [
						"mat1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mat1",
						0
					],
					"destination": [
						"pic1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pic1",
						0
					],
					"destination": [
						"src1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"load2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"load2",
						0
					],
					"destination": [
						"mat2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rdraw",
						0
					],
					"destination": [
						"mat2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mat2",
						0
					],
					"destination": [
						"pic2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pic2",
						0
					],
					"destination": [
						"src2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"load3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"load3",
						0
					],
					"destination": [
						"mat3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rdraw",
						0
					],
					"destination": [
						"mat3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mat3",
						0
					],
					"destination": [
						"pic3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pic3",
						0
					],
					"destination": [
						"src3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"set0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set0",
						0
					],
					"destination": [
						"texrouter29",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"src0",
						0
					],
					"destination": [
						"texrouter29",
						0
					],
					"midpoints": [
						29.5,
						212.0,
						199.5,
						212.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"src1",
						0
					],
					"destination": [
						"texrouter29",
						1
					],
					"midpoints": [
						169.5,
						202.0,
						264.0,
						202.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"src2",
						0
					],
					"destination": [
						"texrouter29",
						2
					],
					"midpoints": [
						309.5,
						192.0,
						328.0,
						192.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"src3",
						0
					],
					"destination": [
						"texrouter29",
						3
					],
					"midpoints": [
						449.5,
						182.0,
						393.5,
						182.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"set1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set1",
						0
					],
					"destination": [
						"t30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t30",
						0
					],
					"destination": [
						"o33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o33",
						0
					],
					"destination": [
						"o34",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o34",
						0
					],
					"destination": [
						"o35",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o35",
						0
					],
					"destination": [
						"m36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o35",
						1
					],
					"destination": [
						"m37",
						0
					],
					"midpoints": [
						59.5,
						362.0,
						176.0,
						362.0,
						176.0,
						405.0,
						29.5,
						405.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m36",
						0
					],
					"destination": [
						"texrouter29",
						0
					],
					"midpoints": [
						29.5,
						405.0,
						176.0,
						405.0,
						176.0,
						240.0,
						199.5,
						240.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m37",
						0
					],
					"destination": [
						"texrouter29",
						0
					],
					"midpoints": [
						29.5,
						436.0,
						176.0,
						436.0,
						176.0,
						240.0,
						199.5,
						240.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						0
					],
					"destination": [
						"o0v",
						0
					],
					"midpoints": [
						199.5,
						414.0,
						199.5,
						414.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						1
					],
					"destination": [
						"o1v",
						0
					],
					"midpoints": [
						264.0,
						404.0,
						321.5,
						404.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						2
					],
					"destination": [
						"o2v",
						0
					],
					"midpoints": [
						328.0,
						396.0,
						443.5,
						396.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						3
					],
					"destination": [
						"o3v",
						0
					],
					"midpoints": [
						393.5,
						388.0,
						565.5,
						388.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"set2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set2",
						0
					],
					"destination": [
						"splitscreen43",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o0v",
						0
					],
					"destination": [
						"splitscreen43",
						0
					],
					"midpoints": [
						199.5,
						600.0,
						684.0,
						600.0,
						684.0,
						102.0,
						709.5,
						102.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o1v",
						0
					],
					"destination": [
						"splitscreen43",
						1
					],
					"midpoints": [
						321.5,
						592.0,
						676.0,
						592.0,
						676.0,
						94.0,
						752.2,
						94.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o2v",
						0
					],
					"destination": [
						"splitscreen43",
						2
					],
					"midpoints": [
						443.5,
						584.0,
						668.0,
						584.0,
						668.0,
						86.0,
						795.0,
						86.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o3v",
						0
					],
					"destination": [
						"splitscreen43",
						3
					],
					"midpoints": [
						565.5,
						576.0,
						660.0,
						576.0,
						660.0,
						78.0,
						837.7,
						78.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"splitscreen43",
						0
					],
					"destination": [
						"va",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"set3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set3",
						0
					],
					"destination": [
						"blend52",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o0v",
						0
					],
					"destination": [
						"blend52",
						0
					],
					"midpoints": [
						199.5,
						620.0,
						912.0,
						620.0,
						912.0,
						100.0,
						949.5,
						100.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o1v",
						0
					],
					"destination": [
						"blend52",
						1
					],
					"midpoints": [
						321.5,
						612.0,
						922.0,
						612.0,
						922.0,
						90.0,
						1085.5,
						90.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"blend52",
						0
					],
					"destination": [
						"vb",
						0
					]
				}
			}
		]
	}
}
