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
			1330.0,
			640.0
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
						1130,
						200,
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
					"id": "cc",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_cores_count.maxpat",
					"numinlets": 1,
					"numoutlets": 4,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						520,
						60,
						190,
						100
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"varname": "f_cores_count"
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
					"name": "f_cores.maxpat",
					"numinlets": 1,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"patching_rect": [
						520,
						190,
						190,
						100
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"varname": "f_cores"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "p0",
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
						330,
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
						500,
						330,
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
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "p2",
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
						710,
						330,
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
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "p3",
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
						920,
						330,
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
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "pm",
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
						760,
						60,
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
					"id": "t1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290,
						10,
						330,
						22
					],
					"text": "f_cores_count demo: the field's core count as control signals",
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
						290,
						480,
						700,
						60
					],
					"text": "f_nematic out 1 -> f_cores_count. The four previews below show its outlets: count / Scale (a gray level, brighter = more cores), went up and went down (flash white for one frame when the count changes), rate (a smoothed gray level). f_cores marks the same cores for comparison. Try Scale and Smooth. Set the quench harder or Reset f_nematic to see the count change.",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "l0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290,
						455,
						120,
						20
					],
					"text": "out 0: count",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "l1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500,
						455,
						120,
						20
					],
					"text": "out 1: went up",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "l2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						710,
						455,
						120,
						20
					],
					"text": "out 2: went down",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "l3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						920,
						455,
						120,
						20
					],
					"text": "out 3: rate",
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
						290,
						545,
						500,
						22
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
						"cc",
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
						"p0",
						0
					],
					"source": [
						"cc",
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
						"cc",
						1
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"p2",
						0
					],
					"source": [
						"cc",
						2
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"p3",
						0
					],
					"source": [
						"cc",
						3
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"pm",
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
						"obj-3",
						0
					],
					"source": [
						"cc",
						0
					]
				}
			}
		],
		"parameters": {},
		"autosave": 0
	}
}