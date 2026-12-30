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
			1140.0,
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
					"text": "Soap film simulation",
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
					"text": "A draining film whose flow warps and advects another picture. Pop it or tilt it."
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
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
						2200.0,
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
						2200.0,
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
						300.0,
						72.0,
						250.0,
						20.0
					],
					"text": "The picture: a Vsynth oscillator",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "source",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						300.0,
						108.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "source",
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
					"id": "preview6",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						320.0,
						262.0,
						150.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview6",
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
					"id": "m7",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						212.0,
						320.0,
						22.0
					],
					"text": "freq 420, angle 0, speed 0.05, shape 1., bias 18.",
					"outlettype": [
						""
					]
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
						72.0,
						260.0,
						20.0
					],
					"text": "The film (adjust)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "soap",
					"maxclass": "bpatcher",
					"numinlets": 4,
					"numoutlets": 3,
					"patching_rect": [
						20.0,
						108.0,
						190.0,
						211.0
					],
					"name": "f_soap.maxpat",
					"varname": "soap",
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
					"id": "m9",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						240.0,
						320.0,
						22.0
					],
					"text": "light 0, flow 2.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "t10",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						60.0,
						340.0,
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
					"id": "c11",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						88.0,
						342.0,
						120.0,
						20.0
					],
					"text": "a pop every 3 s"
				}
			},
			{
				"box": {
					"id": "m12",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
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
					"id": "t13",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						60.0,
						370.0,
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
					"id": "c14",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						88.0,
						372.0,
						120.0,
						20.0
					],
					"text": "rock the frame"
				}
			},
			{
				"box": {
					"id": "m15",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						296.0,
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
					"id": "lfo16",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2560.0,
						192.0,
						200,
						300
					],
					"name": "f_lfo.maxpat",
					"varname": "lfo16",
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
					"id": "o17",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2910.0,
						192.0,
						60.0,
						22.0
					],
					"text": "gate 1 0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o18",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						2910.0,
						220.0,
						160.0,
						22.0
					],
					"text": "scale 0. 1. -60.0 60.0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o19",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2910.0,
						248.0,
						130.0,
						22.0
					],
					"text": "prepend tilt",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m20",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						324.0,
						320.0,
						22.0
					],
					"text": "waveform 0, freq 0.04, curve 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o21",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2560.0,
						40.0,
						90.0,
						22.0
					],
					"text": "metro 3000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o22",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2560.0,
						68.0,
						70.0,
						22.0
					],
					"text": "random 60",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o23",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2640.0,
						68.0,
						70.0,
						22.0
					],
					"text": "random 60",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o24",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2560.0,
						96.0,
						140.0,
						22.0
					],
					"text": "expr ($i1 + 20) / 100.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o25",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2710.0,
						96.0,
						140.0,
						22.0
					],
					"text": "expr ($i1 + 20) / 100.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o26",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2560.0,
						124.0,
						80.0,
						22.0
					],
					"text": "pak 0.5 0.5",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o27",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2560.0,
						152.0,
						80.0,
						22.0
					],
					"text": "prepend pop",
					"outlettype": [
						""
					]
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
						694.0,
						340.0,
						20.0
					],
					"text": "The film",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview29",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						464.0,
						340.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview29",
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
					"id": "warp30",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						620.0,
						108.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp30",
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
					"id": "m31",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						352.0,
						320.0,
						22.0
					],
					"text": "gain 0.2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c32",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						694.0,
						340.0,
						20.0
					],
					"text": "Its flow bends the bars",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview33",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						464.0,
						340.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview33",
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
					"id": "advect34",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						900.0,
						108.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect34",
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
					"id": "m35",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						380.0,
						320.0,
						22.0
					],
					"text": "dt 0.03, decay 0.97, injection 0.05",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						780.0,
						694.0,
						340.0,
						20.0
					],
					"text": "Its flow smears the bars",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview37",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						780.0,
						464.0,
						340.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview37",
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
						2560.0,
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
						2610.0,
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
						2670.0,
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
						2670.0,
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
						2560.0,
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
						2560.0,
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
						"source",
						0
					],
					"destination": [
						"preview6",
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
						"m7",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m7",
						0
					],
					"destination": [
						"source",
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
						"soap",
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
						"t10",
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
						"t13",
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
						"m20",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m20",
						0
					],
					"destination": [
						"lfo16",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t13",
						0
					],
					"destination": [
						"o17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lfo16",
						1
					],
					"destination": [
						"o17",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o17",
						0
					],
					"destination": [
						"o18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o18",
						0
					],
					"destination": [
						"o19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o19",
						0
					],
					"destination": [
						"soap",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t10",
						0
					],
					"destination": [
						"o21",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o21",
						0
					],
					"destination": [
						"o22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o21",
						0
					],
					"destination": [
						"o23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o22",
						0
					],
					"destination": [
						"o24",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o23",
						0
					],
					"destination": [
						"o25",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o25",
						0
					],
					"destination": [
						"o26",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o24",
						0
					],
					"destination": [
						"o26",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o26",
						0
					],
					"destination": [
						"o27",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o27",
						0
					],
					"destination": [
						"soap",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"soap",
						0
					],
					"destination": [
						"preview29",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"source",
						0
					],
					"destination": [
						"warp30",
						0
					],
					"midpoints": [
						309.5,
						250.0,
						560.0,
						250.0,
						560.0,
						102.0,
						629.5,
						102.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"soap",
						2
					],
					"destination": [
						"warp30",
						1
					],
					"midpoints": [
						200.5,
						328.0,
						260.0,
						328.0,
						260.0,
						96.0,
						726.5,
						96.0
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
						"m31",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m31",
						0
					],
					"destination": [
						"warp30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"warp30",
						0
					],
					"destination": [
						"preview33",
						0
					],
					"midpoints": [
						629.5,
						444.0,
						409.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"source",
						0
					],
					"destination": [
						"advect34",
						0
					],
					"midpoints": [
						309.5,
						250.0,
						560.0,
						250.0,
						560.0,
						102.0,
						909.5,
						102.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"soap",
						2
					],
					"destination": [
						"advect34",
						1
					],
					"midpoints": [
						200.5,
						328.0,
						260.0,
						328.0,
						260.0,
						96.0,
						1043.5,
						96.0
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
						"m35",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m35",
						0
					],
					"destination": [
						"advect34",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"advect34",
						0
					],
					"destination": [
						"preview37",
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
