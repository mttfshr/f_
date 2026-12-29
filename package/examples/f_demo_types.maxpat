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
					"text": "Signal types and notation",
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
						700.0,
						20.0
					],
					"text": "Every cord carries a texture. The type says how its channels are meant to be read."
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
					"text": "Texture: a picture",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						68.0,
						200.0,
						20.0
					],
					"text": "Picture in, tensor out",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c7",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						560.0,
						68.0,
						200.0,
						20.0
					],
					"text": "Tensor in, vecfield out",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						68.0,
						200.0,
						20.0
					],
					"text": "Both in, picture out",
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
						100.0,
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
					"id": "m9",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "freq 90, angle 30, speed 0.02, shape 0.9, bias 50.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "tensormap10",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						290.0,
						120.0,
						116.0,
						99.0
					],
					"name": "f_tf_tensormap.maxpat",
					"varname": "tensormap10",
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
					"text": "strength 100., radius 10.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "axisflow12",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						560.0,
						120.0,
						133.5,
						268.0
					],
					"name": "f_tf_axisflow.maxpat",
					"varname": "axisflow12",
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
					"id": "m13",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "mode 0, gain 1., angle -90.",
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
						830.0,
						160.0,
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
					"id": "m14",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "gain 0.15",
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
						20.0,
						400.0,
						250.0,
						150.0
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
					"id": "preview16",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						290.0,
						400.0,
						250.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview16",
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
					"id": "preview17",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						560.0,
						400.0,
						250.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview17",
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
					"id": "preview18",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						830.0,
						400.0,
						250.0,
						150.0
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
					"id": "c19",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						562.0,
						200.0,
						20.0
					],
					"text": "Panel dots",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "dot20",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						26.0,
						590.0,
						10.0,
						10.0
					],
					"mode": 0,
					"rounded": 10,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0
				}
			},
			{
				"box": {
					"id": "c21",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						44.0,
						585.0,
						180.0,
						20.0
					],
					"text": "gray: texture"
				}
			},
			{
				"box": {
					"id": "dot22",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						26.0,
						610.0,
						10.0,
						10.0
					],
					"mode": 0,
					"rounded": 10,
					"bgcolor": [
						0.35,
						0.75,
						0.95,
						1.0
					],
					"border": 0
				}
			},
			{
				"box": {
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						44.0,
						605.0,
						180.0,
						20.0
					],
					"text": "cyan: vecfield"
				}
			},
			{
				"box": {
					"id": "dot24",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						26.0,
						630.0,
						10.0,
						10.0
					],
					"mode": 0,
					"rounded": 10,
					"bgcolor": [
						0.85,
						0.55,
						0.2,
						1.0
					],
					"border": 0
				}
			},
			{
				"box": {
					"id": "c25",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						44.0,
						625.0,
						180.0,
						20.0
					],
					"text": "orange: tensor field"
				}
			},
			{
				"box": {
					"id": "dotbg",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						585.0,
						22.0,
						60.0
					],
					"mode": 0,
					"rounded": 4,
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						1.0
					],
					"border": 0
				}
			},
			{
				"box": {
					"id": "c26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						650.0,
						250.0,
						20.0
					],
					"text": "Top row: a module's inlet types."
				}
			},
			{
				"box": {
					"id": "c27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						668.0,
						250.0,
						20.0
					],
					"text": "Bottom row: its outlet types."
				}
			},
			{
				"box": {
					"id": "c28",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						686.0,
						250.0,
						20.0
					],
					"text": "Audio modules have no dots."
				}
			},
			{
				"box": {
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						562.0,
						200.0,
						20.0
					],
					"text": "Channel encoding",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c30",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						584.0,
						480.0,
						20.0
					],
					"text": "Texture: red, green, blue are a color."
				}
			},
			{
				"box": {
					"id": "c31",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						602.0,
						480.0,
						20.0
					],
					"text": "Vecfield: red is x, green is y; 0.5 is zero. Blue is unused."
				}
			},
			{
				"box": {
					"id": "c32",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						620.0,
						480.0,
						20.0
					],
					"text": "Tensor, outlet 0: red is x strength, green is tilt (0.5 is none),"
				}
			},
			{
				"box": {
					"id": "c33",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						638.0,
						480.0,
						20.0
					],
					"text": "blue is y strength."
				}
			},
			{
				"box": {
					"id": "c34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						656.0,
						480.0,
						20.0
					],
					"text": "Tensor, outlet 1: red and green are the orientation angle,"
				}
			},
			{
				"box": {
					"id": "c35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						674.0,
						480.0,
						20.0
					],
					"text": "doubled; blue is strength, alpha is confidence."
				}
			},
			{
				"box": {
					"id": "c36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						562.0,
						200.0,
						20.0
					],
					"text": "Names",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						584.0,
						280.0,
						20.0
					],
					"text": "f_vf_ : vecfield modules"
				}
			},
			{
				"box": {
					"id": "c38",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						602.0,
						280.0,
						20.0
					],
					"text": "f_tf_ : tensor field modules"
				}
			},
			{
				"box": {
					"id": "c39",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						620.0,
						280.0,
						20.0
					],
					"text": "f_a_ : audio modules"
				}
			},
			{
				"box": {
					"id": "c40",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						638.0,
						280.0,
						20.0
					],
					"text": "In the f_modules menu, ∇ marks"
				}
			},
			{
				"box": {
					"id": "c41",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						656.0,
						280.0,
						20.0
					],
					"text": "vecfield ports, Ⓣ tensor ports."
				}
			},
			{
				"box": {
					"id": "c42",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						674.0,
						280.0,
						20.0
					],
					"text": "Ports are numbered from 0."
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						1010.0,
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
						1060.0,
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
						1120.0,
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
						1120.0,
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
						1010.0,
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
						1010.0,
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
						"tensormap10",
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
						"axisflow12",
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
						"warp",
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
						"tensormap10",
						0
					],
					"midpoints": [
						29.5,
						240.0,
						262.0,
						240.0,
						262.0,
						96.0,
						299.5,
						96.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tensormap10",
						1
					],
					"destination": [
						"axisflow12",
						0
					],
					"midpoints": [
						396.5,
						240.0,
						520.0,
						240.0,
						520.0,
						110.0,
						569.5,
						110.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"axisflow12",
						0
					],
					"destination": [
						"warp",
						1
					],
					"midpoints": [
						569.5,
						393.0,
						800.0,
						393.0,
						800.0,
						140.0,
						936.5,
						140.0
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
						"warp",
						0
					],
					"midpoints": [
						29.5,
						240.0,
						262.0,
						240.0,
						262.0,
						96.0,
						839.5,
						96.0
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
						"preview15",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tensormap10",
						0
					],
					"destination": [
						"preview16",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"axisflow12",
						0
					],
					"destination": [
						"preview17",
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
						"preview18",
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
