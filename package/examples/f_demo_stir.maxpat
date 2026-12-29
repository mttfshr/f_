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
			930.0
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
					"text": "Stir with your hands",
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
					"text": "Turn the camera on and move in front of it. Your motion stirs a fluid, and the swirls keep going after you stop."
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
					"id": "preview6",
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
						1400.0,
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
						450.0,
						72.0,
						340.0,
						20.0
					],
					"text": "Your camera (turn it on)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "camera",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						450.0,
						96.0,
						220.0,
						236.0
					],
					"name": "vs_camera_s.maxpat",
					"varname": "camera",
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
					"id": "m9",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
						240.0,
						320.0,
						22.0
					],
					"text": "camera 0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "lk",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						360.0,
						153.0,
						191.0
					],
					"name": "f_vf_lk.maxpat",
					"varname": "lk",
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
						1400.0,
						268.0,
						320.0,
						22.0
					],
					"text": "gain 3., decay 0.9",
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
						20.0,
						336.0,
						340.0,
						20.0
					],
					"text": "The motion it finds",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview12",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						572.0,
						340.0,
						330.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview12",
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
					"id": "fluid",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						360.0,
						190.0,
						148.0
					],
					"name": "f_vf_fluid.maxpat",
					"varname": "fluid",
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
						1400.0,
						296.0,
						320.0,
						22.0
					],
					"text": "force 0.08, viscosity 0.05, drag 0.3, gain 2., drift 0.",
					"outlettype": [
						""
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
						380.0,
						336.0,
						340.0,
						20.0
					],
					"text": "The fluid it stirs",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview15",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						572.0,
						340.0,
						330.0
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
					"id": "advect16",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						740.0,
						360.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect16",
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
					"id": "m17",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
						324.0,
						320.0,
						22.0
					],
					"text": "dt 0.03, decay 0.97, injection 0.022",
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
						740.0,
						336.0,
						340.0,
						20.0
					],
					"text": "The bars, carried",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview19",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						572.0,
						340.0,
						330.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview19",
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
						"camera",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"camera",
						0
					],
					"destination": [
						"lk",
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
						"lk",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lk",
						0
					],
					"destination": [
						"preview12",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lk",
						0
					],
					"destination": [
						"fluid",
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
						"fluid",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"fluid",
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
						"source",
						0
					],
					"destination": [
						"advect16",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fluid",
						0
					],
					"destination": [
						"advect16",
						1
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
						"m17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m17",
						0
					],
					"destination": [
						"advect16",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"advect16",
						0
					],
					"destination": [
						"preview19",
						0
					]
				}
			}
		]
	}
}
