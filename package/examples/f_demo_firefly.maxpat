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
					"text": "Watch: eight clocks nudge each other, so they fire in small groups. The module's own texture, one column per clock, pushes a sheet of water."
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
						200,
						256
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
						356.0,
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
						356.0,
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
						356.0,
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
						356.0,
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
						356.0,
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
						356.0,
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
						388.0,
						340.0,
						20.0
					],
					"text": "Its texture: one column per clock",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						412.0,
						340.0,
						20.0
					],
					"text": "red: how full.  green: the flash"
				}
			},
			{
				"box": {
					"id": "preview10",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						436.0,
						320.0,
						340.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview10",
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
					"id": "c11",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						278.0,
						340.0,
						20.0
					],
					"text": "The same texture pushing water",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "field12",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						400.0,
						300.0,
						153.0,
						211.0
					],
					"name": "f_wave_field.maxpat",
					"varname": "field12",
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
					"id": "m13",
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
					"id": "preview14",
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
					"varname": "preview14",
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
					"id": "c15",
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
					"id": "m16",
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
					"id": "c17",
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
					"id": "m18",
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
					"id": "c19",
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
					"id": "m20",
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
					"id": "c21",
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
					"id": "m22",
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
					"id": "c23",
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
					"id": "m24",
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
					"id": "c25",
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
						1070.0,
						96.0,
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
						"firefly6",
						0
					],
					"destination": [
						"preview10",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly6",
						0
					],
					"destination": [
						"field12",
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
						"m13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m13",
						0
					],
					"destination": [
						"field12",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"field12",
						0
					],
					"destination": [
						"preview14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m16",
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
						"m18",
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
						"m20",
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
						"m22",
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
						"m24",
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
