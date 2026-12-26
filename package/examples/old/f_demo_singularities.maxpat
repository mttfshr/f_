{
	"patcher": {
		"fileversion": 1,
		"appversion": {
			"major": 9,
			"minor": 2,
			"revision": 0,
			"architecture": "x64",
			"modernui": 1
		},
		"classnamespace": "box",
		"rect": [
			68.0,
			152.0,
			1260.0,
			700.0
		],
		"openinpresentation": 0,
		"boxes": [
			{
				"box": {
					"bgmode": 0,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-4",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_modules.maxpat",
					"numinlets": 0,
					"numoutlets": 0,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						153,
						11,
						96,
						420
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-5",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_modules.maxpat",
					"numinlets": 0,
					"numoutlets": 0,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						62,
						11,
						79,
						316
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-2",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_render.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						1130,
						20,
						96.9,
						146.5
					],
					"viewvisibility": 1,
					"outlettype": [
						""
					],
					"varname": "vs_render"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "obj-3",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_output.maxpat",
					"numinlets": 1,
					"numoutlets": 0,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						830,
						620,
						157,
						22
					],
					"viewvisibility": 1,
					"varname": "vs_output[1]"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "n",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_nematic.maxpat",
					"numinlets": 1,
					"numoutlets": 3,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						290,
						60,
						190,
						150
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"varname": "f_nematic"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "c",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_singularities.maxpat",
					"numinlets": 1,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						290,
						250,
						190,
						120
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"varname": "f_singularities"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "s",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_vf_stamp.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						520,
						60,
						190,
						232
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"varname": "f_vf_stamp"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "f",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_vf_fluid.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						520,
						330,
						190,
						122
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"varname": "f_vf_fluid"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "a",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_vf_advect.maxpat",
					"numinlets": 2,
					"numoutlets": 3,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						760,
						60,
						190,
						160
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"varname": "f_vf_advect"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "p1",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						290,
						380,
						190,
						120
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
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						520,
						10,
						60,
						22
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "m",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						520,
						35,
						50,
						22
					],
					"text": "stamp 1"
				}
			},
			{
				"box": {
					"id": "t1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290,
						10,
						230,
						34
					],
					"text": "f_singularities demo: a living field's own cores drive a second field",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "t2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						760,
						230,
						330,
						110
					],
					"text": "f_nematic out 1 -> f_singularities out 0 (dots) -> f_vf_stamp (held on by the loadbang message) -> ink to f_vf_advect, impulse to f_vf_fluid -> fluid back into advect. Plus dots push and drag ink; the output is the advected ink.",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "t3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						760,
						350,
						300,
						50
					],
					"text": "Draft, built offline 2026-11-29, not opened in Max. No presets saved (no vs_presets).",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"destination": [
						"c",
						0
					],
					"source": [
						"n",
						1
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"s",
						0
					],
					"source": [
						"c",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"m",
						0
					],
					"source": [
						"lb",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"s",
						0
					],
					"source": [
						"m",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"a",
						0
					],
					"source": [
						"s",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"f",
						0
					],
					"source": [
						"s",
						1
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"a",
						1
					],
					"source": [
						"f",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"obj-3",
						0
					],
					"source": [
						"a",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"p1",
						0
					],
					"source": [
						"n",
						1
					]
				}
			}
		],
		"parameters": {},
		"autosave": 0
	}
}