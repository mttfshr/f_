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
			100.0,
			99.0,
			871.0,
			780.0
		],
		"gridonopen": 2,
		"toolbarvisible": 0,
		"helpsidebarclosed": 1,
		"boxes": [
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Medium",
					"id": "h-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						15.0,
						270.0,
						50.0
					],
					"text": "Cell Grid",
					"fontsize": 36.0,
					"varname": "autohelp_top_digest[4]",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "h-2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						75.0,
						270.0,
						56.0
					],
					"text": "Cells that live, align or burn by looking at their neighbors: a moving image with a fading trail",
					"fontsize": 14.0,
					"varname": "autohelp_top_digest[3]",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						145.0,
						270.0,
						222.0
					],
					"text": "External Control Messages\n\nrule [0 – 6]\na [0 – 1]\nb [0 – 1]\nspeed [0 – 60]\ncells [1 – 3840]\ntrail [0 – 1]\ndecay [0 – 1]\ndensity [0 – 1]\nseed [0 / 1]\nedge [0 / 1]\nreset",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-10",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						380.0,
						270.0,
						196.0
					],
					"text": "Using it\n\nRule: five Life rules, Ising, Forest fire.\nThe first two dials change with it.\nSpeed: generations per second, 0 holds.\nCells: a change starts over.\nTrail: how long out1 remembers.\nDecay: cells that stay put fade out.\nDensity, Seed: used at the next Reset.\nEdge: wrap round, or nothing beyond.\nReset: start over.",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "r-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						590.0,
						270.0,
						180.0
					],
					"text": "References\n\nConway's Life and Life-like rules,\nthe Ising model, the forest-fire\nmodel: classical constructions.\nRule list and trail idea: webgpgpu\nlessons by Michael Rule.\nMore: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_ca.md",
					"fontsize": 12.0,
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-11",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						505.0,
						420.0,
						240.0
					],
					"text": "The two shared dials\n\nLife        Noise: cells that turn on by themselves.\nIsing       Temp: cold domains, patches near 0.45,\n            hot noise. Field: below or above 0.5.\nForest    Grow: new trees. Lightning: 0 is none.\n\nInlet texture: with Seed on Texture, the start\n(light is on). In Ising it also pushes each cell.\n\nTo try: a slow video into the inlet with Ising.\nOr out1 alone from Forest fire: the fire fronts.",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"fontsize": 12.0
				}
			},
			{
				"box": {
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-12",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						24.0,
						230.0,
						80.0
					],
					"text": "out0 is the cells, out1 the trail.\nBoth are ordinary textures: feed them to a color, warp or halftone module.",
					"fontsize": 12.0,
					"bubble": 1
				}
			},
			{
				"box": {
					"id": "obj-1",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						0.0,
						-2.0,
						303.0,
						787.0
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
					"id": "d-4",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_ca.maxpat",
					"numinlets": 1,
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
						338.0,
						24.0,
						190.0,
						188.0
					],
					"viewvisibility": 1,
					"varname": "f_ca"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "d-5",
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
						338.0,
						236.0,
						236.0,
						249.0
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
					"id": "d-13",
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
						590.0,
						236.0,
						236.0,
						249.0
					],
					"viewvisibility": 1
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"d-4",
						0
					],
					"destination": [
						"d-5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-4",
						1
					],
					"destination": [
						"d-13",
						0
					]
				}
			}
		],
		"autosave": 0
	}
}
