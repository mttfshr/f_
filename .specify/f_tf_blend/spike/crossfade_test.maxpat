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
			80.0,
			100.0,
			1040.0,
			800.0
		],
		"autosave": 0,
		"boxes": [
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 20.0,
					"id": "t-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						12.0,
						760.0,
						30.0
					],
					"text": "A picture's edges and Author, through Vsynth's crossfade"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						42.0,
						760.0,
						22.0
					],
					"text": "Click OFF in the Render box (bottom left) to start, pick a source, then drag the crossfade slider."
				}
			},
			{
				"box": {
					"id": "src",
					"maxclass": "bpatcher",
					"name": "vs_sources_main.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						20.0,
						75.0,
						296.4,
						125.5
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "tm",
					"maxclass": "bpatcher",
					"name": "f_tf_tensormap.maxpat",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						20.0,
						215.0,
						154.0,
						97.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"varname": "f_tf_tensormap"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "au",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_author.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						183.0,
						215.0,
						133.0,
						212.0
					],
					"varname": "f_tf_author",
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-3b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						315.0,
						30.0,
						22.0
					],
					"text": "A"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-4b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						183.0,
						430.0,
						30.0,
						22.0
					],
					"text": "B"
				}
			},
			{
				"box": {
					"id": "vsx",
					"maxclass": "bpatcher",
					"name": "vs_crssfade.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						20.0,
						465.0,
						173.0,
						45.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"varname": "vs_crssfade"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-5b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						515.0,
						300.0,
						38.0
					],
					"text": "vs_crssfade: left is A (the picture),\nright is B (Author)",
					"linecount": 2
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "ren",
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
					"outlettype": [
						""
					],
					"patching_rect": [
						20.0,
						615.0,
						97.0,
						146.5
					],
					"varname": "vs_render",
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						125.0,
						635.0,
						130.0,
						38.0
					],
					"text": "START HERE:\nclick OFF",
					"linecount": 2
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "hl",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_hatch.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						345.0,
						75.0,
						191.0,
						149.0
					],
					"varname": "hatch_l",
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
					"id": "pl",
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
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						345.0,
						240.0,
						330.0,
						345.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "hr",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_hatch.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						695.0,
						75.0,
						191.0,
						149.0
					],
					"varname": "hatch_r",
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
					"id": "pr",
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
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						695.0,
						240.0,
						330.0,
						345.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						345.0,
						591.0,
						340.0,
						22.0
					],
					"text": "The crossfade: picture edges and Author"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-7",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						695.0,
						591.0,
						340.0,
						22.0
					],
					"text": "For comparison: picture edges alone (A)"
				}
			},
			{
				"box": {
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"id": "t-8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						345.0,
						623.0,
						690.0,
						88.0
					],
					"text": "1. Is there one slider spot where the edges hold and Author fills the empty areas?\n2. On live video, do the lines flicker or jump where the two meet?\n3. Drag Tensormap's Strength down to about 10. Do the edges smear? Up near 1000, does Author vanish?\n4. Ride the slider. Does it turn smoothly, or sit on the picture and jump at the end?\nFill (not built) would hold the edges at any slider spot.",
					"linecount": 5
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"src",
						0
					],
					"destination": [
						"tm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tm",
						0
					],
					"destination": [
						"hr",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tm",
						0
					],
					"destination": [
						"vsx",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"au",
						0
					],
					"destination": [
						"vsx",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vsx",
						0
					],
					"destination": [
						"hl",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hl",
						0
					],
					"destination": [
						"pl",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hr",
						0
					],
					"destination": [
						"pr",
						0
					]
				}
			}
		]
	}
}