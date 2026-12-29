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
			1110.0,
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
						700.0,
						30.0
					],
					"text": "f_ and Vsynth",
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
						900.0,
						20.0
					],
					"text": "f_ is a set of modules that run inside Vsynth, on the same render, patch cords and textures."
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
					"id": "c5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						68.0,
						200.0,
						20.0
					],
					"text": "Vsynth: oscillator",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "bars",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						96.0,
						190.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "bars",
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
					"id": "m6",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "freq 70, angle 30, speed 0.02, shape 0.9, bias 50.",
					"outlettype": [
						""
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
						380.0,
						68.0,
						200.0,
						20.0
					],
					"text": "f_: vecfield and warp",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "vortex",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						96.0,
						210.0,
						182.0
					],
					"name": "f_vf_vortex.maxpat",
					"varname": "vortex",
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
					"id": "m8",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "cx 0.5, cy 0.5, convergence 0., curl 1., falloff 1.2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "warp",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						380.0,
						320.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp",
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
					"id": "m9",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "gain 0.25",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c10",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						870.0,
						330.0,
						160.0,
						20.0
					],
					"text": "Vsynth: crossfade",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "mix",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						740.0,
						320.0,
						120.0,
						90.0
					],
					"name": "vs_crssfade.maxpat",
					"varname": "mix",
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
						296.0,
						320.0,
						22.0
					],
					"text": "crossfade 0.3",
					"outlettype": [
						""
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
						40.0,
						320.0,
						300.0,
						20.0
					],
					"text": "Vsynth provides the render, oscillators,"
				}
			},
			{
				"box": {
					"id": "c13",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						338.0,
						300.0,
						20.0
					],
					"text": "mixers and effects that work on pictures."
				}
			},
			{
				"box": {
					"id": "c14",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						96.0,
						340.0,
						20.0
					],
					"text": "f_ adds two more kinds of data on the same"
				}
			},
			{
				"box": {
					"id": "c15",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						114.0,
						340.0,
						20.0
					],
					"text": "cords: vecfields (a direction at each pixel)"
				}
			},
			{
				"box": {
					"id": "c16",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						132.0,
						340.0,
						20.0
					],
					"text": "and tensor fields (an orientation at each"
				}
			},
			{
				"box": {
					"id": "c17",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						150.0,
						340.0,
						20.0
					],
					"text": "pixel). It also adds simulations that keep"
				}
			},
			{
				"box": {
					"id": "c18",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						168.0,
						340.0,
						20.0
					],
					"text": "state from frame to frame."
				}
			},
			{
				"box": {
					"id": "c19",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						204.0,
						340.0,
						20.0
					],
					"text": "A vecfield or tensor field is still a texture,"
				}
			},
			{
				"box": {
					"id": "c20",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						222.0,
						340.0,
						20.0
					],
					"text": "so Vsynth modules can view or process it."
				}
			},
			{
				"box": {
					"id": "c21",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						428.0,
						100.0,
						20.0
					],
					"text": "Source",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview22",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						450.0,
						340.0,
						262.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview22",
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
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						428.0,
						200.0,
						20.0
					],
					"text": "Warped by the vecfield",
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
						380.0,
						450.0,
						340.0,
						262.0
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
						428.0,
						200.0,
						20.0
					],
					"text": "Mixed with the source",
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
						450.0,
						340.0,
						262.0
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
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						1000.0,
						8.0,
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
						1050.0,
						38.0,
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
						1110.0,
						8.0,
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
						1110.0,
						38.0,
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
						1000.0,
						68.0,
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
						1000.0,
						98.0,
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
						"m6",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m6",
						0
					],
					"destination": [
						"bars",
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
						"m8",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m8",
						0
					],
					"destination": [
						"vortex",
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
						"m9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m9",
						0
					],
					"destination": [
						"warp",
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
						"mix",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"bars",
						0
					],
					"destination": [
						"warp",
						0
					],
					"midpoints": [
						29.5,
						288.0,
						389.5,
						288.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vortex",
						0
					],
					"destination": [
						"warp",
						1
					],
					"midpoints": [
						389.5,
						304.0,
						486.5,
						304.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bars",
						0
					],
					"destination": [
						"mix",
						1
					],
					"midpoints": [
						29.5,
						288.0,
						800.0,
						288.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"warp",
						0
					],
					"destination": [
						"mix",
						0
					],
					"midpoints": [
						389.5,
						402.0,
						720.0,
						402.0,
						720.0,
						302.0,
						749.5,
						302.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bars",
						0
					],
					"destination": [
						"preview22",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"warp",
						0
					],
					"destination": [
						"preview24",
						0
					],
					"midpoints": [
						389.5,
						402.0,
						372.0,
						402.0,
						372.0,
						424.0,
						389.5,
						424.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mix",
						0
					],
					"destination": [
						"preview26",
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
			}
		]
	}
}
