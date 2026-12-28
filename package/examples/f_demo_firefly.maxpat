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
			60.0,
			40.0,
			1100.0,
			900.0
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
					"text": "Clocks that find a rhythm",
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
					"text": "Watch: eight clocks nudge each other, so they fire in small groups. Each firing is a flash that drops a ripple in water."
				}
			},
			{
				"box": {
					"id": "render",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						960.0,
						96.0,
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
					"id": "m4",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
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
					"id": "c5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						72.0,
						200.0,
						20.0
					],
					"text": "Eight clocks",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "firefly6",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 11,
					"patching_rect": [
						20.0,
						96.0,
						254.0,
						114.0
					],
					"name": "f_firefly.maxpat",
					"varname": "firefly6",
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
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "b0",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						232.0,
						28.0,
						28.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "b1",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						54.0,
						232.0,
						28.0,
						28.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "b2",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						88.0,
						232.0,
						28.0,
						28.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "b3",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						122.0,
						232.0,
						28.0,
						28.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "b4",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						156.0,
						232.0,
						28.0,
						28.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "b5",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						232.0,
						28.0,
						28.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "b6",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						224.0,
						232.0,
						28.0,
						28.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "b7",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						258.0,
						232.0,
						28.0,
						28.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "c7",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						236.0,
						260.0,
						20.0
					],
					"text": "a bang per clock: patch these to anything"
				}
			},
			{
				"box": {
					"id": "c8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						278.0,
						340.0,
						20.0
					],
					"text": "Their flashes, drawn around a ring",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "pix9",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						330.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_firefly_dots @adapt 0 @dim 640 640 @type char",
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
									"code": "out_v = 0.5;\ns = vec(0., 0., 0., 1.);\nfor (k = 0; k < 8; k += 1) {\n    a = twopi * k / 8;\n    c = vec(0.5 + 0.32 * cos(a), 0.5 + 0.32 * sin(a));\n    s = nearest(in1, vec((k + 0.5) / 8, 0.5));\n    disk = 1 - smoothstep(0.06, 0.07, length(norm - c));\n    out_v = mix(out_v, clamp(0.36 + 0.14 * s.x + 0.5 * s.y, 0, 1), disk);\n}\nout1 = vec(out_v, out_v, out_v, 1);",
									"numinlets": 1,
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
							},
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g1",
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
					"id": "o10",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						302.0,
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
					"id": "preview11",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						370.0,
						320.0,
						340.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview11",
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
					"id": "c12",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						278.0,
						340.0,
						20.0
					],
					"text": "...pushing a sheet of water",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "field13",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						400.0,
						300.0,
						190.0,
						258.0
					],
					"name": "f_wave_field.maxpat",
					"varname": "field13",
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
					"id": "m14",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
						212.0,
						320.0,
						22.0
					],
					"text": "speed 0.2, damping 0.7, ring 0., edge 0.3, force 1., gain 7.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview15",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						610.0,
						300.0,
						440.0,
						440.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview15",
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
					"id": "c16",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						610.0,
						96.0,
						340.0,
						20.0
					],
					"text": "Play these",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "m17",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						610.0,
						120.0,
						110.0,
						22.0
					],
					"text": "coupling 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c18",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						728.0,
						121.0,
						150.0,
						20.0
					],
					"text": "each keeps its own time"
				}
			},
			{
				"box": {
					"id": "m19",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						610.0,
						148.0,
						110.0,
						22.0
					],
					"text": "coupling 0.3",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c20",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						728.0,
						149.0,
						150.0,
						20.0
					],
					"text": "they pull each other"
				}
			},
			{
				"box": {
					"id": "m21",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						610.0,
						176.0,
						110.0,
						22.0
					],
					"text": "balance 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c22",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						728.0,
						177.0,
						150.0,
						20.0
					],
					"text": "all fall into step"
				}
			},
			{
				"box": {
					"id": "m23",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						610.0,
						204.0,
						110.0,
						22.0
					],
					"text": "balance 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c24",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						728.0,
						205.0,
						150.0,
						20.0
					],
					"text": "shifting groups"
				}
			},
			{
				"box": {
					"id": "m25",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						610.0,
						232.0,
						110.0,
						22.0
					],
					"text": "scatter",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						728.0,
						233.0,
						150.0,
						20.0
					],
					"text": "start over"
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
						"firefly6",
						1
					],
					"destination": [
						"b0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						2
					],
					"destination": [
						"b1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						3
					],
					"destination": [
						"b2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						4
					],
					"destination": [
						"b3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						5
					],
					"destination": [
						"b4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						6
					],
					"destination": [
						"b5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						7
					],
					"destination": [
						"b6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						8
					],
					"destination": [
						"b7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o10",
						0
					],
					"destination": [
						"pix9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						0
					],
					"destination": [
						"pix9",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix9",
						0
					],
					"destination": [
						"preview11",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix9",
						0
					],
					"destination": [
						"field13",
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
						"m14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m14",
						0
					],
					"destination": [
						"field13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"field13",
						0
					],
					"destination": [
						"preview15",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m17",
						0
					],
					"destination": [
						"firefly6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m19",
						0
					],
					"destination": [
						"firefly6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m21",
						0
					],
					"destination": [
						"firefly6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m23",
						0
					],
					"destination": [
						"firefly6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m25",
						0
					],
					"destination": [
						"firefly6",
						0
					]
				}
			}
		]
	}
}
