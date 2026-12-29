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
			80.0,
			1100.0,
			930.0
		],
		"gridsize": [
			15.0,
			15.0
		],
		"boxes": [
			{
				"box": {
					"id": "title",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						8.0,
						600.0,
						30.0
					],
					"text": "What a vecfield can do",
					"fontface": 1,
					"fontsize": 20.0
				}
			},
			{
				"box": {
					"id": "sub",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						40.0,
						800.0,
						20.0
					],
					"text": "A vecfield is an arrow at every pixel. Watch: one slowly turning swirl bends, smears and focuses the same bars. Turn convergence on the vortex."
				}
			},
			{
				"box": {
					"id": "h_src",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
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
						20.0,
						96.0,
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
					"id": "psource",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						96.0,
						156.0,
						174.0
					],
					"name": "vs_preview.maxpat",
					"varname": "psource",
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
					"id": "h_field",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						450.0,
						72.0,
						250.0,
						20.0
					],
					"text": "The field (play this)",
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
						450.0,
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
					"id": "pfield",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						660.0,
						96.0,
						156.0,
						174.0
					],
					"name": "vs_preview.maxpat",
					"varname": "pfield",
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
						""
					]
				}
			},
			{
				"box": {
					"id": "h_warp",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						310.0,
						340.0,
						20.0
					],
					"text": "Bend: each pixel looks somewhere else",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "warp",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						334.0,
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
					"id": "pwarp",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						545.0,
						340.0,
						355.0
					],
					"name": "vs_preview.maxpat",
					"varname": "pwarp",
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
					"id": "h_advect",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						310.0,
						340.0,
						20.0
					],
					"text": "Smear: the flow builds up over time",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "advect",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						380.0,
						334.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect",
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
					"id": "padvect",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						545.0,
						340.0,
						355.0
					],
					"name": "vs_preview.maxpat",
					"varname": "padvect",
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
					"id": "h_caustic",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						310.0,
						340.0,
						20.0
					],
					"text": "Focus: only the light the field gathers",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "caustic",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						740.0,
						334.0,
						124.5,
						165.0
					],
					"name": "f_caustic.maxpat",
					"varname": "caustic",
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
					"id": "pcaustic",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						545.0,
						340.0,
						355.0
					],
					"name": "vs_preview.maxpat",
					"varname": "pcaustic",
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
					"id": "h_set",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						72.0,
						150.0,
						20.0
					],
					"text": "Opening settings",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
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
						1100.0,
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
					"id": "set0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						152.0,
						240.0,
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
					"id": "set1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						180.0,
						240.0,
						22.0
					],
					"text": "convergence 0.3, curl 0.8, falloff 1.6",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "set2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						208.0,
						240.0,
						22.0
					],
					"text": "gain 0.16, mix_pct 100.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "set3",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						236.0,
						240.0,
						22.0
					],
					"text": "dt 0.02, decay 0.97, injection 0.05",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "set4",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						264.0,
						240.0,
						22.0
					],
					"text": "mix_pct 100., gain 1.2, scale 0.45",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "set5",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						292.0,
						240.0,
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
					"id": "sweep",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						960.0,
						268.0,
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
					"id": "sweept",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						988.0,
						270.0,
						110.0,
						20.0
					],
					"text": "sweep curl"
				}
			},
			{
				"box": {
					"id": "lfo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						1100.0,
						360.0,
						330.0,
						156.0
					],
					"name": "f_lfo.maxpat",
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
						""
					]
				}
			},
			{
				"box": {
					"id": "gate",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						526.0,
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
					"id": "scl",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						554.0,
						130.0,
						22.0
					],
					"text": "scale 0. 1. -0.9 0.9",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "pre",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						582.0,
						90.0,
						22.0
					],
					"text": "prepend curl",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "set6",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						328.0,
						260.0,
						22.0
					],
					"text": "waveform 0, freq 0.05, curve 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "set7",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1370.0,
						328.0,
						30.0,
						22.0
					],
					"text": "1",
					"outlettype": [
						""
					]
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"source",
						0
					],
					"destination": [
						"warp",
						0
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
						"pwarp",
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
						"advect",
						0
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
						"advect",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"advect",
						0
					],
					"destination": [
						"padvect",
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
						"caustic",
						0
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
						"caustic",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"caustic",
						1
					],
					"destination": [
						"pcaustic",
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
						"psource",
						0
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
						"pfield",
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
						"advect",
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
						"set4",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set4",
						0
					],
					"destination": [
						"caustic",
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
						"set5",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set5",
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
						"sweep",
						0
					],
					"destination": [
						"gate",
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
						"gate",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"gate",
						0
					],
					"destination": [
						"scl",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"scl",
						0
					],
					"destination": [
						"pre",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pre",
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
						"set6",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set6",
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
						"del",
						0
					],
					"destination": [
						"set7",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set7",
						0
					],
					"destination": [
						"sweep",
						0
					],
					"hidden": 1
				}
			}
		]
	}
}
