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
			660.0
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
						700.0,
						30.0
					],
					"text": "Stamp and swirl",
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
						40.0,
						1060.0,
						20.0
					],
					"text": "One shape puts in color and push together."
				}
			},
			{
				"box": {
					"id": "render",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1040.0,
						8.0,
						97.0,
						147.0
					],
					"name": "vs_render.maxpat",
					"varname": "render",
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
					"id": "m4",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						184.0,
						320.0,
						22.0
					],
					"text": "enable 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "lfo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						72.0,
						75.0,
						73.5
					],
					"name": "vs_lfo.maxpat",
					"varname": "lfo",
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
					"id": "m5",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "waveform 3, freq 0.12",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						100.0,
						74.0,
						160.0,
						20.0
					],
					"text": "LFO: where the dot is",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "o7",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						76.0,
						154.0,
						125.0,
						22.0
					],
					"text": "prepend param turn",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "pix8",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						184.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_stamp_dot @adapt 0 @dim 640 640 @type char",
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
										540.0,
										20.0,
										40.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "g1",
									"maxclass": "codebox",
									"code": "Param turn(0);\na = turn * 6.2831853;\nc = vec(0.5 + 0.27 * cos(a), 0.5 + 0.27 * sin(a));\nv = 1 - smoothstep(0.06, 0.065, length(norm - c));\nout1 = vec(0.95 * v, 0.60 * v, 0.22 * v, 1.);",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										20.0,
										500.0,
										300.0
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
										340.0,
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
										"g1",
										0
									],
									"destination": [
										"g2",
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
					"id": "o9",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						3600.0,
						124.0,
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
					"id": "stamp10",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						300.0,
						90.0,
						190.0,
						331.0
					],
					"name": "f_vf_stamp.maxpat",
					"varname": "stamp10",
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
					"id": "m11",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "threshold 0.1, amount 1., force 1., release 20., impulse 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "hold",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300.0,
						8.0,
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
					"id": "m12",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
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
					"id": "c13",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						328.0,
						10.0,
						90.0,
						20.0
					],
					"text": "hold Stamp"
				}
			},
			{
				"box": {
					"id": "o14",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300.0,
						40.0,
						95.0,
						22.0
					],
					"text": "prepend stamp",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m15",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2600.0,
						40.0,
						40.0,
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
					"id": "o16",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						40.0,
						90.0,
						22.0
					],
					"text": "metro 30",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c17",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						258.0,
						100.0,
						20.0
					],
					"text": "The dot",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview18",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						280.0,
						240.0,
						160.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview18",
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
					"id": "fluid19",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						530.0,
						90.0,
						153.0,
						145.0
					],
					"name": "f_vf_fluid.maxpat",
					"varname": "fluid19",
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
					"id": "advect20",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						545.0,
						270.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect20",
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
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "m21",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "force 0.1, viscosity 0.05, drag 0.3, gain 2., drift 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m22",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "dt 0.02, decay 0.99, injection 0.15",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						550.0,
						472.0,
						120.0,
						20.0
					],
					"text": "Fluid output",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview24",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						530.0,
						494.0,
						185.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview24",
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
					"id": "c25",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						760.0,
						169.0,
						250.0,
						20.0
					],
					"text": "Ink, carried by Fluid",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview26",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						190.0,
						400.0,
						440.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview26",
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
					"id": "c27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						470.0,
						230.0,
						20.0
					],
					"text": "Stamp turns a shape into two things."
				}
			},
			{
				"box": {
					"id": "c28",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						506.0,
						230.0,
						20.0
					],
					"text": "Output 0 is ink: the shape's own"
				}
			},
			{
				"box": {
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						524.0,
						230.0,
						20.0
					],
					"text": "color. It goes to Advect, as the"
				}
			},
			{
				"box": {
					"id": "c30",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						542.0,
						230.0,
						20.0
					],
					"text": "picture to carry."
				}
			},
			{
				"box": {
					"id": "c31",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						470.0,
						235.0,
						20.0
					],
					"text": "Output 1 is push: arrows around the"
				}
			},
			{
				"box": {
					"id": "c32",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						488.0,
						235.0,
						20.0
					],
					"text": "shape's edge. On Swirl they turn"
				}
			},
			{
				"box": {
					"id": "c33",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						506.0,
						235.0,
						20.0
					],
					"text": "around it. They go to Fluid, which"
				}
			},
			{
				"box": {
					"id": "c34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						524.0,
						235.0,
						20.0
					],
					"text": "moves the ink."
				}
			},
			{
				"box": {
					"id": "c35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						560.0,
						235.0,
						20.0
					],
					"text": "Both stop when Stamp is let go."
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
						"m4",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m4",
						0
					],
					"destination": [
						"render",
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
						"m5",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m5",
						0
					],
					"destination": [
						"lfo",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lfo",
						1
					],
					"destination": [
						"o7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o9",
						0
					],
					"destination": [
						"pix8",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o7",
						0
					],
					"destination": [
						"pix8",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix8",
						0
					],
					"destination": [
						"stamp10",
						0
					],
					"midpoints": [
						29.5,
						248.0,
						262.0,
						248.0,
						262.0,
						78.0,
						309.5,
						78.0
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
						"m11",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m11",
						0
					],
					"destination": [
						"stamp10",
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
						"m12",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m12",
						0
					],
					"destination": [
						"hold",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"hold",
						0
					],
					"destination": [
						"o14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o14",
						0
					],
					"destination": [
						"stamp10",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hold",
						0
					],
					"destination": [
						"o16",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o16",
						0
					],
					"destination": [
						"m15",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m15",
						0
					],
					"destination": [
						"o14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix8",
						0
					],
					"destination": [
						"preview18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"stamp10",
						1
					],
					"destination": [
						"fluid19",
						0
					],
					"midpoints": [
						480.5,
						430.0,
						504.0,
						430.0,
						504.0,
						78.0,
						539.5,
						78.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fluid19",
						0
					],
					"destination": [
						"advect20",
						1
					],
					"midpoints": [
						539.5,
						246.0,
						688.5,
						246.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"stamp10",
						0
					],
					"destination": [
						"advect20",
						0
					],
					"midpoints": [
						309.5,
						441.0,
						518.0,
						441.0,
						518.0,
						256.0,
						554.5,
						256.0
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
						"m21",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m21",
						0
					],
					"destination": [
						"fluid19",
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
						"m22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m22",
						0
					],
					"destination": [
						"advect20",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"advect20",
						0
					],
					"destination": [
						"preview26",
						0
					],
					"midpoints": [
						554.5,
						445.0,
						726.0,
						445.0,
						726.0,
						160.0,
						749.5,
						160.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fluid19",
						0
					],
					"destination": [
						"preview24",
						0
					]
				}
			}
		]
	}
}
