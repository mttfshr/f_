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
					"text": "Hatching along edges",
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
					"text": "Hatch renders a tensor field as strokes that follow the edges of a moving picture."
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
						80.0,
						20.0
					],
					"text": "Bar angle",
					"fontface": 1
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
						90.0,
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
					"text": "waveform 0, freq_range 0, freq 0.03",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o7",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						6.0,
						172.0,
						110.0,
						22.0
					],
					"text": "scale 0. 1. -40. 40.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o8",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						6.0,
						198.0,
						90.0,
						22.0
					],
					"text": "prepend angle",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "bars",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						120.0,
						90.0,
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
						240.0,
						320.0,
						22.0
					],
					"text": "freq 150, angle 0, speed 0., shape 0.75, bias 50., pm 0.15",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "bend",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						330.0,
						90.0,
						190.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "bend",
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
					"id": "m10",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "freq 160, angle 90, speed 0.03, shape 0.75, bias 50.",
					"outlettype": [
						""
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
						524.0,
						90.0,
						100.0,
						20.0
					],
					"text": "bends the bars"
				}
			},
			{
				"box": {
					"id": "tensormap12",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						476.0,
						320.0,
						116.0,
						99.0
					],
					"name": "f_tf_tensormap.maxpat",
					"varname": "tensormap12",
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
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "strength 100., radius 8.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "hatch14",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						440.0,
						460.0,
						190.0,
						168.0
					],
					"name": "f_tf_hatch.maxpat",
					"varname": "hatch14",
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
					"id": "m15",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "reach 0.9, grain 0.6, density 0.65, contrast 0.85",
					"outlettype": [
						""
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
						650.0,
						170.0,
						330.0,
						20.0
					],
					"text": "Tensormap estimates orientation per pixel. Hatch"
				}
			},
			{
				"box": {
					"id": "c17",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						650.0,
						188.0,
						330.0,
						20.0
					],
					"text": "traces strokes along it, curving with the edges."
				}
			},
			{
				"box": {
					"id": "c18",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						650.0,
						206.0,
						330.0,
						20.0
					],
					"text": " "
				}
			},
			{
				"box": {
					"id": "c19",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						650.0,
						236.0,
						330.0,
						20.0
					],
					"text": "Length sets stroke length; Density, count."
				}
			},
			{
				"box": {
					"id": "c20",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						278.0,
						120.0,
						20.0
					],
					"text": "Source",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview21",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						300.0,
						400.0,
						412.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview21",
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
					"id": "c22",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						710.0,
						278.0,
						200.0,
						20.0
					],
					"text": "Hatch output",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview23",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						690.0,
						300.0,
						400.0,
						412.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview23",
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
						"o7",
						0
					],
					"destination": [
						"o8",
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
						"o8",
						0
					],
					"destination": [
						"bars",
						0
					],
					"midpoints": [
						15.5,
						224.0,
						115.0,
						224.0,
						115.0,
						80.0,
						129.5,
						80.0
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
						"m10",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m10",
						0
					],
					"destination": [
						"bend",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"bend",
						0
					],
					"destination": [
						"bars",
						1
					],
					"midpoints": [
						339.5,
						234.0,
						320.0,
						234.0,
						320.0,
						80.0,
						215.0,
						80.0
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
						"tensormap12",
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
						"hatch14",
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
						"tensormap12",
						0
					],
					"midpoints": [
						129.5,
						270.0,
						485.5,
						270.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tensormap12",
						0
					],
					"destination": [
						"hatch14",
						0
					],
					"midpoints": [
						485.5,
						440.0,
						449.5,
						440.0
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
						"preview21",
						0
					],
					"midpoints": [
						129.5,
						256.0,
						29.5,
						256.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hatch14",
						0
					],
					"destination": [
						"preview23",
						0
					],
					"midpoints": [
						449.5,
						660.0,
						660.0,
						660.0,
						660.0,
						286.0,
						699.5,
						286.0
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
