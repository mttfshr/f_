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
			987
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
						15,
						15,
						270,
						76
					],
					"text": "Complex\nGinzburg-Landau",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"fontsize": 26.0,
					"varname": "autohelp_top_digest[4]"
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
						15,
						100,
						270,
						63
					],
					"text": "A self-sustaining color pattern of spirals\nand defects that never settles; calm and\nKS-like at one end, swirling at the other",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"fontsize": 14.0,
					"varname": "autohelp_top_digest[3]",
					"linecount": 3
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
						15,
						185,
						270,
						193
					],
					"text": "External Control Messages\n\nc1 [0.5 – 4.0]\neps [-1.5 – 0.5]\nscale [10.0 – 200.0]\nrate [0.0 – 0.2]\nseed [0 / 1]\nview [0 – 3]\ntwist [1 – 4]\ngain [0.0 – 20.0]\nreset",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"linecount": 11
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
					"id": "i-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15,
						404,
						270,
						329
					],
					"text": "Outlets\n\nOut 0: the look. view 0 = phase as hue and\namplitude as brightness, 1 = hue only, 2 =\nbrightness only, 3 = Gradient (how fast the\nphase changes; the view for the smooth phase\nturbulence).\n\nOut 1: the field A itself as a vecfield (Re A,\nIm A). Zero at a defect core. It drives\nf_vf_warp usefully (seen live, 2026-12-06);\nf_singularities reads it and marks the cores.\n\nSeed 0 = Noise (many defects at once), 1 =\nUniform (defect-free start; needed for phase\nturbulence, which is slow to appear just below\neps 0). Eps above 0 from Uniform stays flat.\nBypass: black, and a neutral vecfield; the\nsolver keeps running.",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"linecount": 19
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
						15,
						759,
						270,
						273
					],
					"text": "References\n\nHash: Dave Hoskins (MIT).\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_cgl.md\n\nComplex Ginzburg-Landau equation:\ndA/dt = A + (1 + i c1) lap A - (1 + i c3)|A|^2 A\nc3 is derived from eps = 1 + c1 c3 (eps 0 is the\nBenjamin-Feir line).\n\nRegimes mapped in a NumPy spike, 2026-11-27 (see\ndocs/f-reference/f_cgl.md). Solver architecture as\nf_ks (docs/f-reference/f_ks.md). The equation and\nthe Benjamin-Feir threshold were checked against\nWikipedia, 2026-11-27.",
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
					"id": "obj-1",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						0.0,
						-2.0,
						303.0,
						1042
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
					"name": "f_cgl.maxpat",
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
						338,
						24,
						190.0,
						209.0
					],
					"viewvisibility": 1,
					"varname": "f_cgl"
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
						338,
						237.0,
						236,
						200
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
					"id": "d-10",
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
						338,
						441.0,
						236,
						200
					],
					"viewvisibility": 1
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"destination": [
						"d-5",
						0
					],
					"source": [
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"d-10",
						0
					],
					"source": [
						"d-4",
						1
					]
				}
			}
		],
		"autosave": 0
	}
}