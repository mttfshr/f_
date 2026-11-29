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
			520.0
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
					"id": "c",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_cores.maxpat",
					"numinlets": 1,
					"numoutlets": 6,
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
						"float",
						"bang",
						"bang",
						"float"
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
					"id": "f2",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"parameter_enable": 0,
					"patching_rect": [
						520,
						230,
						70,
						22
					]
				}
			},
			{
				"box": {
					"id": "b3",
					"maxclass": "bng",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"parameter_enable": 0,
					"patching_rect": [
						620,
						222,
						40,
						40
					]
				}
			},
			{
				"box": {
					"id": "b4",
					"maxclass": "bng",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"parameter_enable": 0,
					"patching_rect": [
						700,
						222,
						40,
						40
					]
				}
			},
			{
				"box": {
					"id": "f5",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"parameter_enable": 0,
					"patching_rect": [
						790,
						230,
						70,
						22
					]
				}
			},
			{
				"box": {
					"id": "l2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						520,
						260,
						120,
						20
					],
					"text": "out 2: count / Scale",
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
						610,
						265,
						100,
						20
					],
					"text": "out 3: went up",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "l4",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						690,
						265,
						110,
						20
					],
					"text": "out 4: went down",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "l5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						790,
						260,
						100,
						20
					],
					"text": "out 5: rate",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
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
						430,
						22
					],
					"text": "f_cores demo: marks, and the field's core count as floats and bangs",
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
						300,
						700,
						80
					],
					"text": "f_nematic out 1 -> f_cores. The preview shows the marks (out 0), the cores being counted. Below: count and rate as floats, and a bang each time the count goes up or down. Try Scale and Smooth. Set the quench harder or Reset f_nematic to see the count change. Patch a float into an LFO's phase to turn it back into a texture. Messages lag the field by about a frame (a GPU readback).",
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
						390,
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
						"c",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"f2",
						0
					],
					"source": [
						"c",
						2
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"b3",
						0
					],
					"source": [
						"c",
						3
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"b4",
						0
					],
					"source": [
						"c",
						4
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"f5",
						0
					],
					"source": [
						"c",
						5
					]
				}
			}
		],
		"parameters": {},
		"autosave": 0
	}
}