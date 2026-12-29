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
					"text": "Color separation and print",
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
						700.0,
						20.0
					],
					"text": "Split a picture into three colored inks, then draw each ink as dots or as engraved lines."
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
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
						1400.0,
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
						1400.0,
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
					"id": "separate15",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 4,
					"patching_rect": [
						470.0,
						90.0,
						300.0,
						118.0
					],
					"name": "f_separate.maxpat",
					"varname": "separate15",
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
					"id": "halftone19",
					"maxclass": "bpatcher",
					"numinlets": 4,
					"numoutlets": 4,
					"patching_rect": [
						560.0,
						300.0,
						290.0,
						197.0
					],
					"name": "f_halftone.maxpat",
					"varname": "halftone19",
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
					"id": "engrave23",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 4,
					"patching_rect": [
						20.0,
						330.0,
						190.0,
						309.0
					],
					"name": "f_engrave.maxpat",
					"varname": "engrave23",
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
					"id": "load",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						420.0,
						260.0,
						22.0
					],
					"text": "importmovie f_still_fruit.png",
					"outlettype": [
						""
					]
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
					"id": "mat",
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
					"id": "pic",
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
					"text": "jit.gl.pix vsynth @name press_pic @adapt 0 @dim 1280 720 @type char"
				}
			},
			{
				"box": {
					"id": "src",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						62.0,
						200.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "src",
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
					"id": "lc",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						232.0,
						62.0,
						170.0,
						20.0
					],
					"text": "Another picture (click)"
				}
			},
			{
				"box": {
					"id": "m_fruit",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						232.0,
						88.0,
						220.0,
						22.0
					],
					"text": "importmovie f_still_fruit.png",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m_balloons",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						232.0,
						116.0,
						220.0,
						22.0
					],
					"text": "importmovie f_still_letter.png",
					"outlettype": [
						""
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
						470.0,
						62.0,
						300.0,
						20.0
					],
					"text": "1. Split into inks: f_separate",
					"fontface": 1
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
					"text": "ink1_h 355, ink1_s 0.95, ink1_l 0.55, ink2_h 190, ink2_s 1., ink2_l 0.4, ink3_h 48, ink3_s 1., ink3_l 0.55",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vc",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						250.0,
						300.0,
						180.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vc",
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
					"id": "l1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						262.0,
						454.0,
						170.0,
						20.0
					],
					"text": "The three inks added up"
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
					"text": "screen 0, plate_mode 2, pitch 0.016",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "h2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						560.0,
						522.0,
						300.0,
						20.0
					],
					"text": "2. Screen each ink: f_halftone",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "vh",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						880.0,
						300.0,
						260.0,
						300.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vh",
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
					"id": "th0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						560.0,
						542.0,
						310.0,
						20.0
					],
					"text": "The plates go to inlets 1 to 3, one dot screen each."
				}
			},
			{
				"box": {
					"id": "th1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						560.0,
						560.0,
						310.0,
						20.0
					],
					"text": "The inks are light: where they overlap, they add."
				}
			},
			{
				"box": {
					"id": "h3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						300.0,
						200.0,
						20.0
					],
					"text": "3. Engrave one ink: f_engrave",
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
					"text": "plate_mode 1, pitch 0.011, areas 5",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "ve",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						250.0,
						490.0,
						260.0,
						200.0
					],
					"name": "vs_preview.maxpat",
					"varname": "ve",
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
					"id": "te0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						526.0,
						640.0,
						220.0,
						20.0
					],
					"text": "The first ink only, as lines."
				}
			},
			{
				"box": {
					"id": "te1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						526.0,
						658.0,
						220.0,
						20.0
					],
					"text": "Input is set to Plate."
				}
			},
			{
				"box": {
					"id": "play0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						616.0,
						270.0,
						20.0
					],
					"text": "Play this: the ink hues on f_separate,"
				}
			},
			{
				"box": {
					"id": "play1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						634.0,
						270.0,
						20.0
					],
					"text": "Pitch and Screen on f_halftone."
				}
			}
		],
		"lines": [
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
						"load",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"load",
						0
					],
					"destination": [
						"mat",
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
						"mat",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mat",
						0
					],
					"destination": [
						"pic",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pic",
						0
					],
					"destination": [
						"src",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m_fruit",
						0
					],
					"destination": [
						"mat",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m_balloons",
						0
					],
					"destination": [
						"mat",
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
						"separate15",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"src",
						0
					],
					"destination": [
						"separate15",
						0
					],
					"midpoints": [
						29.5,
						224.0,
						456.0,
						224.0,
						456.0,
						80.0,
						479.5,
						80.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"separate15",
						0
					],
					"destination": [
						"vc",
						0
					],
					"midpoints": [
						479.5,
						232.0,
						259.5,
						232.0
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
						"halftone19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"separate15",
						1
					],
					"destination": [
						"halftone19",
						1
					],
					"midpoints": [
						573.0,
						270.0,
						659.8,
						270.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"separate15",
						2
					],
					"destination": [
						"halftone19",
						2
					],
					"midpoints": [
						667.0,
						258.0,
						750.2,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"separate15",
						3
					],
					"destination": [
						"halftone19",
						3
					],
					"midpoints": [
						760.5,
						246.0,
						840.5,
						246.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"src",
						0
					],
					"destination": [
						"halftone19",
						0
					],
					"midpoints": [
						29.5,
						224.0,
						456.0,
						224.0,
						456.0,
						264.0,
						569.5,
						264.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"halftone19",
						0
					],
					"destination": [
						"vh",
						0
					],
					"midpoints": [
						569.5,
						512.0,
						866.0,
						512.0,
						866.0,
						290.0,
						889.5,
						290.0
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
						"engrave23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"separate15",
						1
					],
					"destination": [
						"engrave23",
						0
					],
					"midpoints": [
						573.0,
						284.0,
						29.5,
						284.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"engrave23",
						0
					],
					"destination": [
						"ve",
						0
					],
					"midpoints": [
						29.5,
						660.0,
						236.0,
						660.0,
						236.0,
						478.0,
						259.5,
						478.0
					]
				}
			}
		]
	}
}
