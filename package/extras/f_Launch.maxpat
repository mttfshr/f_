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
			100.0,
			1034.0,
			726.0
		],
		"gridsize": [
			15.0,
			15.0
		],
		"showrootpatcherontab": 0,
		"showontab": 0,
		"boxes": [
			{
				"box": {
					"id": "obj-1",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p Generate",
					"varname": "tab_generate",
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
							0.0,
							26.0,
							1034.0,
							700.0
						],
						"openinpresentation": 1,
						"gridsize": [
							15.0,
							15.0
						],
						"enablevscroll": 1,
						"enablehscroll": 0,
						"showontab": 1,
						"boxes": [
							{
								"box": {
									"id": "obj-1",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										420.0,
										20.0,
										60.0,
										22.0
									],
									"text": "pcontrol"
								}
							},
							{
								"box": {
									"id": "obj-2",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										20.0,
										150.0,
										22.0
									],
									"text": "Growth",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										50.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										20.0,
										150.0,
										22.0
									],
									"text": "f_branch",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										97.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										48.0,
										230.0,
										22.0
									],
									"text": "loadunique f_branch.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-5",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "A tree that grows toward light and lets go; drag or cut it; tips, flow and flash drive other modules",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										99.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										80.0,
										150.0,
										22.0
									],
									"text": "f_crack",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										165.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										108.0,
										230.0,
										22.0
									],
									"text": "loadunique f_crack.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-8",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "A drying film that cracks and heals; two fields and a flash from its cracks drive other modules",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										167.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-9",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										140.0,
										150.0,
										22.0
									],
									"text": "f_fn",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										233.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										168.0,
										230.0,
										22.0
									],
									"text": "loadunique f_fn.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-11",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "FitzHugh-Nagumo excitable medium: motion or brightness in a picture launches waves that collide and curl",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										235.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										200.0,
										150.0,
										22.0
									],
									"text": "f_cgl",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										301.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-13",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_cgl.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-14",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										200.0,
										150.0,
										20.0
									],
									"text": "Complex Ginzburg-Landau generator: self-sustaining color spirals and defects, vecfield outlet",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										303.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-15",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_cgl_thumb.png",
									"patching_rect": [
										800.0,
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										280.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-16",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										280.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-17",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										260.0,
										150.0,
										22.0
									],
									"text": "f_gs",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										369.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-18",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										288.0,
										230.0,
										22.0
									],
									"text": "loadunique f_gs.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-19",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "Gray-Scott reaction-diffusion: gliders, mazes, worms, dividing spots and chaos, blendable",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										371.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-20",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										320.0,
										150.0,
										22.0
									],
									"text": "f_ks",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										437.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-21",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										348.0,
										230.0,
										22.0
									],
									"text": "loadunique f_ks.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-22",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										320.0,
										150.0,
										20.0
									],
									"text": "Kuramoto-Sivashinsky generator: a self-sustaining chaotic pattern, solved on the GPU",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										439.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-23",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_ks_thumb.png",
									"patching_rect": [
										800.0,
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										416.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-24",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										416.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-25",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										380.0,
										150.0,
										22.0
									],
									"text": "f_rt",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										505.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-26",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										408.0,
										230.0,
										22.0
									],
									"text": "loadunique f_rt.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-27",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										380.0,
										150.0,
										20.0
									],
									"text": "Rayleigh-Taylor and Saffman-Taylor fingers: a fluid or your picture curls and falls, or branches outward",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										507.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-28",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										440.0,
										150.0,
										22.0
									],
									"text": "f_rivalry",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										573.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-29",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										468.0,
										230.0,
										22.0
									],
									"text": "loadunique f_rivalry.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-30",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										440.0,
										150.0,
										20.0
									],
									"text": "Two pictures compete in patches and waves; modes: Seamless (no hard edges), Frequency (bin by bin)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										575.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-31",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										500.0,
										150.0,
										22.0
									],
									"text": "f_wc",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										641.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-32",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										528.0,
										230.0,
										22.0
									],
									"text": "loadunique f_wc.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-33",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										500.0,
										150.0,
										20.0
									],
									"text": "Wilson-Cowan form-constant generator: fixed 1024² solver, retinal map; a texture pulses it",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										643.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-34",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_wc_thumb.png",
									"patching_rect": [
										800.0,
										500.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										620.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-35",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										500.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										620.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-36",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										560.0,
										150.0,
										22.0
									],
									"text": "Waves & flows",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										692.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-37",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										560.0,
										150.0,
										22.0
									],
									"text": "f_faraday",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										739.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-38",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										588.0,
										230.0,
										22.0
									],
									"text": "loadunique f_faraday.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-39",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										560.0,
										150.0,
										20.0
									],
									"text": "Standing waves on a shaken liquid, played by pitch and loudness: stripes, squares, dots; slope vecfield out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										741.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-40",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										620.0,
										150.0,
										22.0
									],
									"text": "f_pendulum_field",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										807.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-41",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										648.0,
										230.0,
										22.0
									],
									"text": "loadunique f_pendulum_field.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-42",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										620.0,
										150.0,
										20.0
									],
									"text": "A double pendulum in every pixel: smooth angles break into chaos; coupling and sync dials",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										809.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-43",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										680.0,
										150.0,
										22.0
									],
									"text": "f_soap",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										875.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-44",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										708.0,
										230.0,
										22.0
									],
									"text": "loadunique f_soap.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-45",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										680.0,
										150.0,
										20.0
									],
									"text": "Draining soap film to pop, push, tilt and mask; color from thickness; thickness and flow vecfield out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										877.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-46",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										740.0,
										150.0,
										22.0
									],
									"text": "f_wave_field",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										943.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-47",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										768.0,
										230.0,
										22.0
									],
									"text": "loadunique f_wave_field.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-48",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										740.0,
										150.0,
										20.0
									],
									"text": "Spectral wave field: held outline strike, LFO inlet, tunable dispersion; luma and gradient out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										945.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-49",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										800.0,
										150.0,
										22.0
									],
									"text": "Cells",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										994.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-50",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										800.0,
										150.0,
										22.0
									],
									"text": "f_bitfield",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1041.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-51",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										828.0,
										230.0,
										22.0
									],
									"text": "loadunique f_bitfield.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-52",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										800.0,
										150.0,
										20.0
									],
									"text": "Integer formulas per cell (bytebeat idea), from a menu or typed; a texture can shift time",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1043.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-53",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										860.0,
										150.0,
										22.0
									],
									"text": "f_ca",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1109.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-54",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										888.0,
										230.0,
										22.0
									],
									"text": "loadunique f_ca.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-55",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										860.0,
										150.0,
										20.0
									],
									"text": "Grid automata: Life family, Ising spins and forest fire, with a fading trail on a second outlet",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1111.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-56",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										920.0,
										150.0,
										22.0
									],
									"text": "f_rulerow",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1177.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-57",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										948.0,
										230.0,
										22.0
									],
									"text": "loadunique f_rulerow.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-58",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										920.0,
										150.0,
										20.0
									],
									"text": "One-row automata: a rule number draws a scrolling history, rule changes stay as bands",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1179.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-59",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										980.0,
										150.0,
										22.0
									],
									"text": "f_sandpile",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1245.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-60",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1008.0,
										230.0,
										22.0
									],
									"text": "loadunique f_sandpile.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-61",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										980.0,
										150.0,
										20.0
									],
									"text": "Sandpile avalanches; textures shape where grains fall and pile, a vecfield pushes them",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1247.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-62",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1040.0,
										150.0,
										22.0
									],
									"text": "f_substitution",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1313.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-63",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1068.0,
										230.0,
										22.0
									],
									"text": "loadunique f_substitution.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-64",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1040.0,
										150.0,
										20.0
									],
									"text": "Substitution tiles: one byte is the rule, expanding at every level and drifting",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1315.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-65",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										1100.0,
										150.0,
										22.0
									],
									"text": "Geometry",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1364.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-66",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1100.0,
										150.0,
										22.0
									],
									"text": "f_chladni",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1411.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-67",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1128.0,
										230.0,
										22.0
									],
									"text": "loadunique f_chladni.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-68",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1100.0,
										150.0,
										20.0
									],
									"text": "Chladni plate figures (Bessel-style modes) played by note and amp, with a vecfield outlet",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1413.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-69",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_chladni_thumb.png",
									"patching_rect": [
										800.0,
										1100.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1390.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-70",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1100.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1390.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-71",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1160.0,
										150.0,
										22.0
									],
									"text": "f_masonry",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1479.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-72",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1188.0,
										230.0,
										22.0
									],
									"text": "loadunique f_masonry.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-73",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1160.0,
										150.0,
										20.0
									],
									"text": "Parametric masonry texture -- courses, bond, mortar, drift, color",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1481.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-74",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1220.0,
										150.0,
										22.0
									],
									"text": "f_quasi",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1547.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-75",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1248.0,
										230.0,
										22.0
									],
									"text": "loadunique f_quasi.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-76",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1220.0,
										150.0,
										20.0
									],
									"text": "Shepard-zoom quasicrystal generator: endless zoom, banded pattern; gradient vecfield and potential outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1549.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-77",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_quasi_thumb.png",
									"patching_rect": [
										800.0,
										1220.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1526.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-78",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1220.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1526.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-79",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1280.0,
										150.0,
										22.0
									],
									"text": "f_wavetable",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1615.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-80",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1308.0,
										230.0,
										22.0
									],
									"text": "loadunique f_wavetable.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-81",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1280.0,
										150.0,
										20.0
									],
									"text": "Texture-table waveform generator: scan, blend, additive, FM/PM/PWM; Accumulate: per-pixel phase",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1617.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-82",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_wavetable_thumb.png",
									"patching_rect": [
										800.0,
										1280.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1594.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-83",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1280.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1594.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-84",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1340.0,
										150.0,
										22.0
									],
									"text": "f_weave",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1683.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-85",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1368.0,
										230.0,
										22.0
									],
									"text": "loadunique f_weave.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-86",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1340.0,
										150.0,
										20.0
									],
									"text": "Parametric distance-field line texture with per-line phase variation; optional across and along inlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1685.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-87",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										1400.0,
										150.0,
										20.0
									],
									"text": "f_cmap",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1753.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-88",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1400.0,
										150.0,
										20.0
									],
									"text": "⚠ Paused. Complex-map feedback pull (z^n + w) for live input; built and benched, look not confirmed",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1753.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-89",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_cmap_thumb.png",
									"patching_rect": [
										800.0,
										1400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1730.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-90",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										1460.0,
										150.0,
										22.0
									],
									"text": "Marks",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1802.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-91",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1460.0,
										150.0,
										22.0
									],
									"text": "f_grain",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1849.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-92",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1488.0,
										230.0,
										22.0
									],
									"text": "loadunique f_grain.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-93",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1460.0,
										150.0,
										20.0
									],
									"text": "Stochastic grain field with per-grain displacement and luma gating",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1851.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-94",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1520.0,
										150.0,
										22.0
									],
									"text": "f_jam",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1917.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-95",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1548.0,
										230.0,
										22.0
									],
									"text": "loadunique f_jam.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-96",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1520.0,
										150.0,
										20.0
									],
									"text": "Discs that collide, jam and slip, pushed by a vecfield; outputs their centers for other modules",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1919.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-97",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1580.0,
										150.0,
										22.0
									],
									"text": "f_particles",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1985.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-98",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1608.0,
										230.0,
										22.0
									],
									"text": "loadunique f_particles.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-99",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1580.0,
										150.0,
										20.0
									],
									"text": "Particles pushed by a vecfield or a scalar's slope, drawn as density; seen live 2026-11-29",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1987.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-100",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_particles_thumb.png",
									"patching_rect": [
										800.0,
										1580.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1964.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-101",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1580.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1964.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-102",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1640.0,
										150.0,
										22.0
									],
									"text": "f_vf_seeds",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										2053.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-103",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1668.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_seeds.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-104",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1640.0,
										150.0,
										20.0
									],
									"text": "Discrete mark placement and orientation from a vecfield and shape tex -- Voronoi-style seeds with overlap",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										2055.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-105",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1700.0,
										150.0,
										22.0
									],
									"text": "f_vf_stamp",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										2121.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-106",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1728.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_stamp.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-107",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1700.0,
										150.0,
										20.0
									],
									"text": "Gated stamp: a texture and a held press give ink and an impulse vecfield (radial, swirl or masked inlet)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										2123.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-108",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_stamp_thumb.png",
									"patching_rect": [
										800.0,
										1700.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2100.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-109",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1700.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2100.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-110",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1760.0,
										150.0,
										22.0
									],
									"text": "f_stipple",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										2189.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-111",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1788.0,
										230.0,
										22.0
									],
									"text": "loadunique f_stipple.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-112",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1760.0,
										150.0,
										20.0
									],
									"text": "Stipple grain, alone or from a picture; it can follow the lines of a tensor",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										2191.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-113",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										620.0,
										20.0,
										150.0,
										22.0
									],
									"text": "New patch",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										12.0,
										120.0,
										24.0
									]
								}
							},
							{
								"box": {
									"id": "obj-114",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										620.0,
										48.0,
										40.0,
										22.0
									],
									"text": "bang"
								}
							},
							{
								"box": {
									"id": "obj-115",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										620.0,
										76.0,
										120.0,
										22.0
									],
									"text": "js f_newpatch.js"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"obj-3",
										0
									],
									"destination": [
										"obj-4",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-4",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-6",
										0
									],
									"destination": [
										"obj-7",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-7",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-9",
										0
									],
									"destination": [
										"obj-10",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-10",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-12",
										0
									],
									"destination": [
										"obj-13",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-13",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-16",
										0
									],
									"destination": [
										"obj-13",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-17",
										0
									],
									"destination": [
										"obj-18",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-18",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-20",
										0
									],
									"destination": [
										"obj-21",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-21",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-24",
										0
									],
									"destination": [
										"obj-21",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-25",
										0
									],
									"destination": [
										"obj-26",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-26",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-28",
										0
									],
									"destination": [
										"obj-29",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-29",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-31",
										0
									],
									"destination": [
										"obj-32",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-32",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-35",
										0
									],
									"destination": [
										"obj-32",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-37",
										0
									],
									"destination": [
										"obj-38",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-38",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-40",
										0
									],
									"destination": [
										"obj-41",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-41",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-43",
										0
									],
									"destination": [
										"obj-44",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-44",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-46",
										0
									],
									"destination": [
										"obj-47",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-47",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-50",
										0
									],
									"destination": [
										"obj-51",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-51",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-53",
										0
									],
									"destination": [
										"obj-54",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-54",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-56",
										0
									],
									"destination": [
										"obj-57",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-57",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-59",
										0
									],
									"destination": [
										"obj-60",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-60",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-62",
										0
									],
									"destination": [
										"obj-63",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-63",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-66",
										0
									],
									"destination": [
										"obj-67",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-67",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-70",
										0
									],
									"destination": [
										"obj-67",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-71",
										0
									],
									"destination": [
										"obj-72",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-72",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-74",
										0
									],
									"destination": [
										"obj-75",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-75",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-78",
										0
									],
									"destination": [
										"obj-75",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-79",
										0
									],
									"destination": [
										"obj-80",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-80",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-83",
										0
									],
									"destination": [
										"obj-80",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-84",
										0
									],
									"destination": [
										"obj-85",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-85",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-91",
										0
									],
									"destination": [
										"obj-92",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-92",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-94",
										0
									],
									"destination": [
										"obj-95",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-95",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-97",
										0
									],
									"destination": [
										"obj-98",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-98",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-101",
										0
									],
									"destination": [
										"obj-98",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-102",
										0
									],
									"destination": [
										"obj-103",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-103",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-105",
										0
									],
									"destination": [
										"obj-106",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-106",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-109",
										0
									],
									"destination": [
										"obj-106",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-110",
										0
									],
									"destination": [
										"obj-111",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-111",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-113",
										0
									],
									"destination": [
										"obj-114",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-114",
										0
									],
									"destination": [
										"obj-115",
										0
									]
								}
							}
						]
					}
				}
			},
			{
				"box": {
					"id": "obj-2",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						220.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p Fields",
					"varname": "tab_fields",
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
							0.0,
							26.0,
							1034.0,
							700.0
						],
						"openinpresentation": 1,
						"gridsize": [
							15.0,
							15.0
						],
						"enablevscroll": 1,
						"enablehscroll": 0,
						"showontab": 1,
						"boxes": [
							{
								"box": {
									"id": "obj-1",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										420.0,
										20.0,
										60.0,
										22.0
									],
									"text": "pcontrol"
								}
							},
							{
								"box": {
									"id": "obj-2",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										20.0,
										150.0,
										22.0
									],
									"text": "∇ Make",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										50.0,
										210.0,
										22.0
									],
									"textcolor": [
										0.0,
										0.45,
										0.7,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										20.0,
										150.0,
										22.0
									],
									"text": "f_vf_fieldmap",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										97.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										48.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_fieldmap.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-5",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Scalar texture to vecfield via central difference gradient -- primary source: jit.gl.bfg",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										99.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										80.0,
										150.0,
										22.0
									],
									"text": "f_vf_flow",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										165.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										108.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_flow.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-8",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Texture-driven direction field -- the red channel sets the flow angle; feeds any vecfield consumer",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										167.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-9",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										140.0,
										150.0,
										20.0
									],
									"text": "f_vf_lbm",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										235.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "Lattice Boltzmann channel flow around a mask-shaped obstacle; velocity vecfield out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										235.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_lbm_thumb.png",
									"patching_rect": [
										800.0,
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										212.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										200.0,
										150.0,
										22.0
									],
									"text": "f_vf_lk",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										301.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-13",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_lk.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-14",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										200.0,
										150.0,
										20.0
									],
									"text": "Lucas-Kanade optical flow from source motion -- confidence-gated, with aperture-problem fill; two outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										303.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-15",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_lk_thumb.png",
									"patching_rect": [
										800.0,
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										280.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-16",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										280.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-17",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										260.0,
										150.0,
										22.0
									],
									"text": "f_vf_repulse",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										369.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-18",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										288.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_repulse.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-19",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "Texture-driven repulsion vecfield -- 16-sample ring accumulation, luma threshold, four accumulation modes",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										371.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-20",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_repulse_thumb.png",
									"patching_rect": [
										800.0,
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										348.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-21",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										348.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-22",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										320.0,
										150.0,
										22.0
									],
									"text": "f_vf_vortex",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										437.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-23",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										348.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_vortex.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-24",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										320.0,
										150.0,
										20.0
									],
									"text": "Single fixed-point vortex field -- convergence, curl, position, 4 mod inlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										439.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-25",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_vortex_thumb.png",
									"patching_rect": [
										800.0,
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										416.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-26",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										416.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-27",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										380.0,
										150.0,
										22.0
									],
									"text": "f_vf_vortex_multi",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										505.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-28",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										408.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_vortex_multi.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-29",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										380.0,
										150.0,
										20.0
									],
									"text": "Three-site additive vortex field -- per-site position/conv/curl, 4 global mod inlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										507.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-30",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_vortex_multi_thumb.png",
									"patching_rect": [
										800.0,
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										484.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-31",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										484.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-32",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										440.0,
										150.0,
										22.0
									],
									"text": "∇ Change",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										556.0,
										210.0,
										22.0
									],
									"textcolor": [
										0.0,
										0.45,
										0.7,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-33",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										440.0,
										150.0,
										22.0
									],
									"text": "f_vf_ch",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										603.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-34",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										468.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_ch.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-35",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										440.0,
										150.0,
										20.0
									],
									"text": "Blends two velocity vecfields (two Fluids) via a Cahn-Hilliard phase field; blended vecfield and phase out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										605.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-36",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_ch_thumb.png",
									"patching_rect": [
										800.0,
										440.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										582.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-37",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										440.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										582.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-38",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										500.0,
										150.0,
										22.0
									],
									"text": "f_vf_fluid",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										671.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-39",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										528.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_fluid.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-40",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										500.0,
										150.0,
										20.0
									],
									"text": "Incompressible-flow solver -- force vecfield in, evolving velocity field out; feed it to advect / warp / glow",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										673.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-41",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_fluid_thumb.png",
									"patching_rect": [
										800.0,
										500.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										650.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-42",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										500.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										650.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-43",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										560.0,
										150.0,
										22.0
									],
									"text": "f_vf_potential",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										739.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-44",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										588.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_potential.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-45",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										560.0,
										150.0,
										20.0
									],
									"text": "Scalar potential-field integrator -- accumulates vecfield magnitude over time; feeds f_weave's scalar inlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										741.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-46",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_potential_thumb.png",
									"patching_rect": [
										800.0,
										560.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										718.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-47",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										560.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										718.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-48",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										620.0,
										150.0,
										22.0
									],
									"text": "f_vf_split",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										807.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-49",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										648.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_split.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-50",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										620.0,
										150.0,
										20.0
									],
									"text": "Splits an f_vecfield's X/Y channels to two separate grayscale outlets, unipolar or bipolar",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										809.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-51",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										680.0,
										150.0,
										22.0
									],
									"text": "f_vf_vorticity",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										875.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-52",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										708.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_vorticity.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-53",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										680.0,
										150.0,
										20.0
									],
									"text": "Vorticity confinement (\"curl amp\"): adds back the fine swirl a vecfield's curl implies; shows via f_vf_advect",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										877.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-54",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										740.0,
										150.0,
										22.0
									],
									"text": "∇ Draw",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										926.0,
										210.0,
										22.0
									],
									"textcolor": [
										0.0,
										0.45,
										0.7,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-55",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										740.0,
										150.0,
										22.0
									],
									"text": "f_vf_advect",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										973.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-56",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										768.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_advect.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-57",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										740.0,
										150.0,
										20.0
									],
									"text": "Temporal fluid advection via f_vecfield -- accumulates flow across frames; decay >1.0 is excitable",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										975.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-58",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_advect_thumb.png",
									"patching_rect": [
										800.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										952.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-59",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										952.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-60",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										800.0,
										150.0,
										22.0
									],
									"text": "f_caustic",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1041.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-61",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										828.0,
										230.0,
										22.0
									],
									"text": "loadunique f_caustic.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-62",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										800.0,
										150.0,
										20.0
									],
									"text": "Optical caustic -- GPU forward scatter forming folded sheets; composited / isolated outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1043.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-63",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_caustic_thumb.png",
									"patching_rect": [
										800.0,
										800.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1020.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-64",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										800.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1020.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-65",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										860.0,
										150.0,
										22.0
									],
									"text": "f_vf_chroma",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1109.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-66",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										888.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_chroma.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-67",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										860.0,
										150.0,
										20.0
									],
									"text": "⚠ Paused. Vecfield-driven chromatic aberration -- rainbow streak along the field; composite / isolated outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1111.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-68",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										920.0,
										150.0,
										22.0
									],
									"text": "f_vf_glow",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1177.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-69",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										948.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_glow.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-70",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										920.0,
										150.0,
										20.0
									],
									"text": "Bloom along a vecfield's local direction -- halos, trails, feathered edges; composite / glow-layer outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1179.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-71",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_glow_thumb.png",
									"patching_rect": [
										800.0,
										920.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1156.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-72",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										920.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1156.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-73",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										980.0,
										150.0,
										22.0
									],
									"text": "f_vf_prism",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1245.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-74",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1008.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_prism.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-75",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										980.0,
										150.0,
										20.0
									],
									"text": "Vecfield-driven prism separation -- brightness-gated RGB displacement; composite, isolated, vecfield outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1247.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-76",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1040.0,
										150.0,
										22.0
									],
									"text": "f_vf_resonate",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1313.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-77",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1068.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_resonate.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-78",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1040.0,
										150.0,
										20.0
									],
									"text": "Resonant filter along a vecfield: edges shed fading ripples; composite / signed-layer outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1315.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-79",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_resonate_thumb.png",
									"patching_rect": [
										800.0,
										1040.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1292.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-80",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1040.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1292.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-81",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1100.0,
										150.0,
										22.0
									],
									"text": "f_vf_streak",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1381.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-82",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1128.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_streak.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-83",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1100.0,
										150.0,
										20.0
									],
									"text": "Directional blur via f_vecfield -- accumulates along streamlines; composite / isolated streak outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1383.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-84",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_streak_thumb.png",
									"patching_rect": [
										800.0,
										1100.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1360.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-85",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1100.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1360.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-86",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1160.0,
										150.0,
										22.0
									],
									"text": "f_vf_warp",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1449.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-87",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1188.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_warp.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-88",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1160.0,
										150.0,
										20.0
									],
									"text": "Bends a source texture by a vecfield, one offset read per pixel -- the plainest field distortion",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1451.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-89",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										1220.0,
										150.0,
										22.0
									],
									"text": "T Make",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1500.0,
										210.0,
										22.0
									],
									"textcolor": [
										0.7,
										0.42,
										0.05,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-90",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1220.0,
										150.0,
										22.0
									],
									"text": "f_tf_tensormap",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1547.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-91",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1248.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_tensormap.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-92",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1220.0,
										150.0,
										20.0
									],
									"text": "Structure tensor: raw tensor (outlet 0), packed direction/trace/coherence (outlet 1)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1549.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-93",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_tensormap_thumb.png",
									"patching_rect": [
										800.0,
										1220.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1526.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-94",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1220.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1526.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-95",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1280.0,
										150.0,
										22.0
									],
									"text": "f_tf_strain",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1615.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-96",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1308.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_strain.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-97",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1280.0,
										150.0,
										20.0
									],
									"text": "Vecfield to tensor: draw where a flow stretches or squeezes; spreading and spin outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1617.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-98",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1340.0,
										150.0,
										22.0
									],
									"text": "f_tf_author",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1683.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-99",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1368.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_author.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-100",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1340.0,
										150.0,
										20.0
									],
									"text": "Line field set by hand, for Hatch and Glyph: an angle plus up to four draggable points that bend it",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1685.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-101",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1400.0,
										150.0,
										22.0
									],
									"text": "f_nematic",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1751.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-102",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1428.0,
										230.0,
										22.0
									],
									"text": "loadunique f_nematic.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-103",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1400.0,
										150.0,
										20.0
									],
									"text": "Active-nematic demo source, no input: raw, packed and schlieren tensor-field outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1753.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-104",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_nematic_thumb.png",
									"patching_rect": [
										800.0,
										1400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1730.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-105",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1730.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-106",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										1460.0,
										150.0,
										22.0
									],
									"text": "T Change",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1802.0,
										210.0,
										22.0
									],
									"textcolor": [
										0.7,
										0.42,
										0.05,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-107",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1460.0,
										150.0,
										22.0
									],
									"text": "f_tf_blend",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1849.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-108",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1488.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_blend.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-109",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1460.0,
										150.0,
										20.0
									],
									"text": "Blends two line fields: fill gaps, add, borrow direction, or turn one's lines by the other's",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1851.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-110",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1520.0,
										150.0,
										22.0
									],
									"text": "f_tf_smooth",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1917.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-111",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1548.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_smooth.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-112",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1520.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. One-pole temporal tensor smoother (inertia) — stabilizes structure-tensor fields across frames",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1919.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-113",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_smooth_thumb.png",
									"patching_rect": [
										800.0,
										1520.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1896.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-114",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1520.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1896.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-115",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1580.0,
										150.0,
										22.0
									],
									"text": "f_tf_sharpen",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1985.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-116",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1608.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_sharpen.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-117",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1580.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Eigengap exaggerator/relaxer: contrast dial on anisotropy; axis untouched, trace fixed",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1987.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-118",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_sharpen_thumb.png",
									"patching_rect": [
										800.0,
										1580.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1964.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-119",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1580.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1964.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-120",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1640.0,
										150.0,
										22.0
									],
									"text": "f_tf_axisflow",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										2053.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-121",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1668.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_axisflow.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-122",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1640.0,
										150.0,
										20.0
									],
									"text": "Tensor map axis to a seam-free vecfield: flow along or across image edges",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										2055.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-123",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_axisflow_thumb.png",
									"patching_rect": [
										800.0,
										1640.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2032.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-124",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1640.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2032.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-125",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										1700.0,
										150.0,
										22.0
									],
									"text": "T Draw",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2104.0,
										210.0,
										22.0
									],
									"textcolor": [
										0.7,
										0.42,
										0.05,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-126",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1700.0,
										150.0,
										22.0
									],
									"text": "f_tf_aniso_blur",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										2151.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-127",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1728.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_aniso_blur.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-128",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1700.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Structure-aligned smoother: blurs along the tensor axis, isotropic fallback where no direction",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										2153.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-129",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_aniso_blur_thumb.png",
									"patching_rect": [
										800.0,
										1700.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2130.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-130",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1700.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2130.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-131",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1760.0,
										150.0,
										22.0
									],
									"text": "f_tf_glyph",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										2219.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-132",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1788.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_glyph.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-133",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1760.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Tensor glyph view: one oriented ellipse per cell from the raw tensor (also the debug tool)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										2221.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-134",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_glyph_thumb.png",
									"patching_rect": [
										800.0,
										1760.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2198.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-135",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1760.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2198.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-136",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1820.0,
										150.0,
										22.0
									],
									"text": "f_tf_hatch",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										2287.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-137",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1848.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_hatch.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-138",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1820.0,
										150.0,
										20.0
									],
									"text": "Streamline (LIC) renderer: strokes follow the tensor axis; optional texture inlet for the marks",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										2289.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-139",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_hatch_thumb.png",
									"patching_rect": [
										800.0,
										1820.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2266.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-140",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1820.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										2266.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-141",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										620.0,
										20.0,
										150.0,
										22.0
									],
									"text": "New patch",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										12.0,
										120.0,
										24.0
									]
								}
							},
							{
								"box": {
									"id": "obj-142",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										620.0,
										48.0,
										40.0,
										22.0
									],
									"text": "bang"
								}
							},
							{
								"box": {
									"id": "obj-143",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										620.0,
										76.0,
										120.0,
										22.0
									],
									"text": "js f_newpatch.js"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"obj-3",
										0
									],
									"destination": [
										"obj-4",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-4",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-6",
										0
									],
									"destination": [
										"obj-7",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-7",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-12",
										0
									],
									"destination": [
										"obj-13",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-13",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-16",
										0
									],
									"destination": [
										"obj-13",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-17",
										0
									],
									"destination": [
										"obj-18",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-18",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-21",
										0
									],
									"destination": [
										"obj-18",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-22",
										0
									],
									"destination": [
										"obj-23",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-23",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-26",
										0
									],
									"destination": [
										"obj-23",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-27",
										0
									],
									"destination": [
										"obj-28",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-28",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-31",
										0
									],
									"destination": [
										"obj-28",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-33",
										0
									],
									"destination": [
										"obj-34",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-34",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-37",
										0
									],
									"destination": [
										"obj-34",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-38",
										0
									],
									"destination": [
										"obj-39",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-39",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-42",
										0
									],
									"destination": [
										"obj-39",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-43",
										0
									],
									"destination": [
										"obj-44",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-44",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-47",
										0
									],
									"destination": [
										"obj-44",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-48",
										0
									],
									"destination": [
										"obj-49",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-49",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-51",
										0
									],
									"destination": [
										"obj-52",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-52",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-55",
										0
									],
									"destination": [
										"obj-56",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-56",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-59",
										0
									],
									"destination": [
										"obj-56",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-60",
										0
									],
									"destination": [
										"obj-61",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-61",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-64",
										0
									],
									"destination": [
										"obj-61",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-65",
										0
									],
									"destination": [
										"obj-66",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-66",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-68",
										0
									],
									"destination": [
										"obj-69",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-69",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-72",
										0
									],
									"destination": [
										"obj-69",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-73",
										0
									],
									"destination": [
										"obj-74",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-74",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-76",
										0
									],
									"destination": [
										"obj-77",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-77",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-80",
										0
									],
									"destination": [
										"obj-77",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-81",
										0
									],
									"destination": [
										"obj-82",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-82",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-85",
										0
									],
									"destination": [
										"obj-82",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-86",
										0
									],
									"destination": [
										"obj-87",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-87",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-90",
										0
									],
									"destination": [
										"obj-91",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-91",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-94",
										0
									],
									"destination": [
										"obj-91",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-95",
										0
									],
									"destination": [
										"obj-96",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-96",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-98",
										0
									],
									"destination": [
										"obj-99",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-99",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-101",
										0
									],
									"destination": [
										"obj-102",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-102",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-105",
										0
									],
									"destination": [
										"obj-102",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-107",
										0
									],
									"destination": [
										"obj-108",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-108",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-110",
										0
									],
									"destination": [
										"obj-111",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-111",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-114",
										0
									],
									"destination": [
										"obj-111",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-115",
										0
									],
									"destination": [
										"obj-116",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-116",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-119",
										0
									],
									"destination": [
										"obj-116",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-120",
										0
									],
									"destination": [
										"obj-121",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-121",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-124",
										0
									],
									"destination": [
										"obj-121",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-126",
										0
									],
									"destination": [
										"obj-127",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-127",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-130",
										0
									],
									"destination": [
										"obj-127",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-131",
										0
									],
									"destination": [
										"obj-132",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-132",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-135",
										0
									],
									"destination": [
										"obj-132",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-136",
										0
									],
									"destination": [
										"obj-137",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-137",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-140",
										0
									],
									"destination": [
										"obj-137",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-141",
										0
									],
									"destination": [
										"obj-142",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-142",
										0
									],
									"destination": [
										"obj-143",
										0
									]
								}
							}
						]
					}
				}
			},
			{
				"box": {
					"id": "obj-3",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						410.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p Image",
					"varname": "tab_image",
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
							0.0,
							26.0,
							1034.0,
							700.0
						],
						"openinpresentation": 1,
						"gridsize": [
							15.0,
							15.0
						],
						"enablevscroll": 1,
						"enablehscroll": 0,
						"showontab": 1,
						"boxes": [
							{
								"box": {
									"id": "obj-1",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										420.0,
										20.0,
										60.0,
										22.0
									],
									"text": "pcontrol"
								}
							},
							{
								"box": {
									"id": "obj-2",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										20.0,
										150.0,
										22.0
									],
									"text": "Warp",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										50.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										20.0,
										150.0,
										22.0
									],
									"text": "f_droste",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										97.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										48.0,
										230.0,
										22.0
									],
									"text": "loadunique f_droste.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-5",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Log-polar spiral transform -- Droste / Escher-style recursive zoom",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										99.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_droste_thumb.png",
									"patching_rect": [
										800.0,
										20.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										76.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										20.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										76.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-8",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										80.0,
										150.0,
										22.0
									],
									"text": "f_lens",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										165.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-9",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										108.0,
										230.0,
										22.0
									],
									"text": "loadunique f_lens.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-10",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Filmic lens -- aberration, distortion, transmission, ghost images, halation, spatial modulation",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										167.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_lens_thumb.png",
									"patching_rect": [
										800.0,
										80.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										144.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										80.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										144.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-13",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										140.0,
										150.0,
										22.0
									],
									"text": "f_mobius",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										233.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										168.0,
										230.0,
										22.0
									],
									"text": "loadunique f_mobius.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-15",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "Mobius transformation UV-space processor",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										235.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-16",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_mobius_thumb.png",
									"patching_rect": [
										800.0,
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										212.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-17",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										212.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-18",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										200.0,
										150.0,
										22.0
									],
									"text": "f_ngon",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										301.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_ngon.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-20",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										200.0,
										150.0,
										20.0
									],
									"text": "Kaleidoscope fold of the input into a regular polygon, with live mirror count, rotation and scale",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										303.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-21",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_ngon_thumb.png",
									"patching_rect": [
										800.0,
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										280.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-22",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										280.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-23",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										260.0,
										150.0,
										22.0
									],
									"text": "f_poincare",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										369.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-24",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										288.0,
										230.0,
										22.0
									],
									"text": "loadunique f_poincare.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-25",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "Poincare disk tiling: folds a texture into a hyperbolic {p,q} tiling, Whole or Sliver, with a camera",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										371.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-26",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_poincare_thumb.png",
									"patching_rect": [
										800.0,
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										348.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-27",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										348.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-28",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										320.0,
										150.0,
										22.0
									],
									"text": "f_rain",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										437.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-29",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										348.0,
										230.0,
										22.0
									],
									"text": "loadunique f_rain.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-30",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										320.0,
										150.0,
										20.0
									],
									"text": "Rain on glass over your picture: drops join, run and bend it; landings and two fields drive others",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										439.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-31",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										380.0,
										150.0,
										22.0
									],
									"text": "f_sirds",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										505.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-32",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										408.0,
										230.0,
										22.0
									],
									"text": "loadunique f_sirds.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-33",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										380.0,
										150.0,
										20.0
									],
									"text": "Single Image Random Dot Stereogram -- real-time strips; a depth texture displaces a repeating pattern",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										507.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-34",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_sirds_thumb.png",
									"patching_rect": [
										800.0,
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										484.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-35",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										484.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-36",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										440.0,
										150.0,
										22.0
									],
									"text": "f_stereo",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										573.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-37",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										468.0,
										230.0,
										22.0
									],
									"text": "loadunique f_stereo.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-38",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										440.0,
										150.0,
										20.0
									],
									"text": "Stereographic projection display layer",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										575.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-39",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_stereo_thumb.png",
									"patching_rect": [
										800.0,
										440.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										552.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-40",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										440.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										552.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-41",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										500.0,
										150.0,
										22.0
									],
									"text": "Filter",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										624.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-42",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										500.0,
										150.0,
										20.0
									],
									"text": "f_convolve",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										673.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-43",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										500.0,
										150.0,
										20.0
									],
									"text": "Convolve a texture with an IR texture: each bright feature becomes a copy of it (soft, 256 grid)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										673.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-44",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										560.0,
										150.0,
										22.0
									],
									"text": "f_crossover",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										739.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-45",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										588.0,
										230.0,
										22.0
									],
									"text": "loadunique f_crossover.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-46",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										560.0,
										150.0,
										20.0
									],
									"text": "Splits an image by spatial frequency into low, mid and high bands; band gains, Split sum or EQ mix, Norm",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										741.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-47",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_crossover_thumb.png",
									"patching_rect": [
										800.0,
										560.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										718.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-48",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										560.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										718.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-49",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										620.0,
										150.0,
										22.0
									],
									"text": "f_dynamics",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										807.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-50",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										648.0,
										230.0,
										22.0
									],
									"text": "loadunique f_dynamics.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-51",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										620.0,
										150.0,
										20.0
									],
									"text": "Per-pixel dynamics in ms: slew, gate, peak hold, compressor with sidechain inlet; temporal",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										809.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-52",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_dynamics_thumb.png",
									"patching_rect": [
										800.0,
										620.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										786.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-53",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										620.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										786.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-54",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										680.0,
										150.0,
										22.0
									],
									"text": "f_phasemag",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										875.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-55",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										708.0,
										230.0,
										22.0
									],
									"text": "loadunique f_phasemag.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-56",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										680.0,
										150.0,
										20.0
									],
									"text": "Magnitude of A with phase of B: B's layout, A's grain (gray, soft 256 grid)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										877.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-57",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										740.0,
										150.0,
										22.0
									],
									"text": "Time",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										926.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-58",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										740.0,
										150.0,
										22.0
									],
									"text": "f_slip",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										973.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-59",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										768.0,
										230.0,
										22.0
									],
									"text": "loadunique f_slip.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-60",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										740.0,
										150.0,
										20.0
									],
									"text": "A picture whose rows lose their lock and catch it again: hit it, detune it, or let it bend itself",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										975.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-61",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										800.0,
										150.0,
										22.0
									],
									"text": "f_timemap",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1041.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-62",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										828.0,
										230.0,
										22.0
									],
									"text": "loadunique f_timemap.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-63",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										800.0,
										150.0,
										20.0
									],
									"text": "Per-pixel frame delay: slit scan and time displacement up to 120 frames back",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1043.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-64",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										860.0,
										150.0,
										22.0
									],
									"text": "Color",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1092.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-65",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										860.0,
										150.0,
										22.0
									],
									"text": "f_channel_grader",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1139.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-66",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										888.0,
										230.0,
										22.0
									],
									"text": "loadunique f_channel_grader.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-67",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										860.0,
										150.0,
										20.0
									],
									"text": "Per-channel color grading",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1141.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-68",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_channel_grader_thumb.png",
									"patching_rect": [
										800.0,
										860.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1118.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-69",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										860.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1118.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-70",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										920.0,
										150.0,
										22.0
									],
									"text": "f_hue_processor",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1207.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-71",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										948.0,
										230.0,
										22.0
									],
									"text": "loadunique f_hue_processor.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-72",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										920.0,
										150.0,
										20.0
									],
									"text": "Hue-selective processing",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1209.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-73",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_hue_processor_thumb.png",
									"patching_rect": [
										800.0,
										920.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1186.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-74",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										920.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1186.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-75",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										980.0,
										150.0,
										22.0
									],
									"text": "f_luma_processor",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1275.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-76",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1008.0,
										230.0,
										22.0
									],
									"text": "loadunique f_luma_processor.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-77",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										980.0,
										150.0,
										20.0
									],
									"text": "Luminance-selective processing",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1277.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-78",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_luma_processor_thumb.png",
									"patching_rect": [
										800.0,
										980.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1254.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-79",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										980.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1254.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-80",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1040.0,
										150.0,
										22.0
									],
									"text": "f_tone_curve",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1343.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-81",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1068.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tone_curve.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-82",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1040.0,
										150.0,
										20.0
									],
									"text": "Lifts or lowers shadows, mids and highlights separately, with movable crossovers; not a curve editor",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1345.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-83",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										1100.0,
										150.0,
										22.0
									],
									"text": "Combine",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1394.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-84",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1100.0,
										150.0,
										22.0
									],
									"text": "f_blend",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1441.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-85",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1128.0,
										230.0,
										22.0
									],
									"text": "loadunique f_blend.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-86",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1100.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Blend modes the Vsynth mixer lacks (overlay, vivid / linear light, HSL, divide); not seen in Max",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1443.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-87",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1160.0,
										150.0,
										22.0
									],
									"text": "f_splitscreen",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1509.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-88",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1188.0,
										230.0,
										22.0
									],
									"text": "loadunique f_splitscreen.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-89",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1160.0,
										150.0,
										20.0
									],
									"text": "Splits the frame into up to four regions, one texture each; rect, angled, ring, spiral or stripes; mask out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1511.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-90",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										1220.0,
										150.0,
										22.0
									],
									"text": "Print",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1560.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-91",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1220.0,
										150.0,
										22.0
									],
									"text": "f_engrave",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1607.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-92",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1248.0,
										230.0,
										22.0
									],
									"text": "loadunique f_engrave.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-93",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1220.0,
										150.0,
										20.0
									],
									"text": "Engraving of a picture: lines, dashes and dots that define its tone areas",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1609.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-94",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1280.0,
										150.0,
										22.0
									],
									"text": "f_vf_erode",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1675.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-95",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1308.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_erode.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-96",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1280.0,
										150.0,
										20.0
									],
									"text": "Ink that pools like a wash: a terrain and a vecfield steer water that lifts and drops a picture's pigment",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1677.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-97",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_erode_thumb.png",
									"patching_rect": [
										800.0,
										1280.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1654.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-98",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1280.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1654.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-99",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1340.0,
										150.0,
										22.0
									],
									"text": "f_halftone",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1743.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-100",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1368.0,
										230.0,
										22.0
									],
									"text": "loadunique f_halftone.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-101",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1340.0,
										150.0,
										20.0
									],
									"text": "Tone to dots, lines or dithers at a fixed angle per plate; plates also out one by one, gray or color",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1745.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-102",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_halftone_thumb.png",
									"patching_rect": [
										800.0,
										1340.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1722.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-103",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1340.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1722.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-104",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										1400.0,
										150.0,
										22.0
									],
									"text": "f_separate",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1811.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-105",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										1428.0,
										230.0,
										22.0
									],
									"text": "loadunique f_separate.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-106",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										1400.0,
										150.0,
										20.0
									],
									"text": "Splits an image into up to three spot-color plates of additive HSL inks, plus their composite",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1813.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-107",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_separate_thumb.png",
									"patching_rect": [
										800.0,
										1400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1790.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-108",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										1400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1790.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-109",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										620.0,
										20.0,
										150.0,
										22.0
									],
									"text": "New patch",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										12.0,
										120.0,
										24.0
									]
								}
							},
							{
								"box": {
									"id": "obj-110",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										620.0,
										48.0,
										40.0,
										22.0
									],
									"text": "bang"
								}
							},
							{
								"box": {
									"id": "obj-111",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										620.0,
										76.0,
										120.0,
										22.0
									],
									"text": "js f_newpatch.js"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"obj-3",
										0
									],
									"destination": [
										"obj-4",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-4",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-7",
										0
									],
									"destination": [
										"obj-4",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-8",
										0
									],
									"destination": [
										"obj-9",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-9",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-12",
										0
									],
									"destination": [
										"obj-9",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-13",
										0
									],
									"destination": [
										"obj-14",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-14",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-17",
										0
									],
									"destination": [
										"obj-14",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-18",
										0
									],
									"destination": [
										"obj-19",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-19",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-22",
										0
									],
									"destination": [
										"obj-19",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-23",
										0
									],
									"destination": [
										"obj-24",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-24",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-27",
										0
									],
									"destination": [
										"obj-24",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-28",
										0
									],
									"destination": [
										"obj-29",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-29",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-31",
										0
									],
									"destination": [
										"obj-32",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-32",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-35",
										0
									],
									"destination": [
										"obj-32",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-36",
										0
									],
									"destination": [
										"obj-37",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-37",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-40",
										0
									],
									"destination": [
										"obj-37",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-44",
										0
									],
									"destination": [
										"obj-45",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-45",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-48",
										0
									],
									"destination": [
										"obj-45",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-49",
										0
									],
									"destination": [
										"obj-50",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-50",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-53",
										0
									],
									"destination": [
										"obj-50",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-54",
										0
									],
									"destination": [
										"obj-55",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-55",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-58",
										0
									],
									"destination": [
										"obj-59",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-59",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-61",
										0
									],
									"destination": [
										"obj-62",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-62",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-65",
										0
									],
									"destination": [
										"obj-66",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-66",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-69",
										0
									],
									"destination": [
										"obj-66",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-70",
										0
									],
									"destination": [
										"obj-71",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-71",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-74",
										0
									],
									"destination": [
										"obj-71",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-75",
										0
									],
									"destination": [
										"obj-76",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-76",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-79",
										0
									],
									"destination": [
										"obj-76",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-80",
										0
									],
									"destination": [
										"obj-81",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-81",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-84",
										0
									],
									"destination": [
										"obj-85",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-85",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-87",
										0
									],
									"destination": [
										"obj-88",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-88",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-91",
										0
									],
									"destination": [
										"obj-92",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-92",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-94",
										0
									],
									"destination": [
										"obj-95",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-95",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-98",
										0
									],
									"destination": [
										"obj-95",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-99",
										0
									],
									"destination": [
										"obj-100",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-100",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-103",
										0
									],
									"destination": [
										"obj-100",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-104",
										0
									],
									"destination": [
										"obj-105",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-105",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-108",
										0
									],
									"destination": [
										"obj-105",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-109",
										0
									],
									"destination": [
										"obj-110",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-110",
										0
									],
									"destination": [
										"obj-111",
										0
									]
								}
							}
						]
					}
				}
			},
			{
				"box": {
					"id": "obj-4",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p Utility",
					"varname": "tab_utility",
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
							0.0,
							26.0,
							1034.0,
							700.0
						],
						"openinpresentation": 1,
						"gridsize": [
							15.0,
							15.0
						],
						"enablevscroll": 1,
						"enablehscroll": 0,
						"showontab": 1,
						"boxes": [
							{
								"box": {
									"id": "obj-1",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										420.0,
										20.0,
										60.0,
										22.0
									],
									"text": "pcontrol"
								}
							},
							{
								"box": {
									"id": "obj-2",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										20.0,
										150.0,
										22.0
									],
									"text": "Control",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										50.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										20.0,
										150.0,
										22.0
									],
									"text": "f_lfo",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										97.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										48.0,
										230.0,
										22.0
									],
									"text": "loadunique f_lfo.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-5",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "CPU LFO: a float and a 1x1 texture out; 5 shapes, skew, steps, window, curve, Hz rate; display",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										99.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										80.0,
										150.0,
										22.0
									],
									"text": "f_pendulum_lfo",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										165.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										108.0,
										230.0,
										22.0
									],
									"text": "loadunique f_pendulum_lfo.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-8",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Double-pendulum control source: color and gray 1x1 textures, a list; energy, speed, display",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										167.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-9",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										140.0,
										150.0,
										22.0
									],
									"text": "f_util_vary",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										233.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										168.0,
										230.0,
										22.0
									],
									"text": "loadunique f_util_vary.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-11",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "Control utility -- varies named control values per destination (amount, chance, groups, wobble)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										235.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										200.0,
										150.0,
										22.0
									],
									"text": "Routing & measure",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										284.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-13",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										200.0,
										150.0,
										20.0
									],
									"text": "f_util_matrix_2",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										333.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										200.0,
										150.0,
										20.0
									],
									"text": "⚠ Draft. Modulation routing matrix (2 sources): textures in, scalar per-param routing messages out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										333.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-15",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										260.0,
										150.0,
										22.0
									],
									"text": "f_util_profile",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										399.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-16",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										288.0,
										230.0,
										22.0
									],
									"text": "loadunique f_util_profile.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-17",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "CPU-side dual-axis luminance profiler -- outputs row/column profile textures for modulation",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										401.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-18",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										20.0,
										320.0,
										150.0,
										22.0
									],
									"text": "f_singularities",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										467.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										348.0,
										230.0,
										22.0
									],
									"text": "loadunique f_singularities.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-20",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										320.0,
										150.0,
										20.0
									],
									"text": "Marks swirl centers of a vecfield with dots and counts them as control signals; count seen live once only",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										469.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-21",
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_singularities_thumb.png",
									"patching_rect": [
										800.0,
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										446.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-22",
									"maxclass": "ubutton",
									"numinlets": 1,
									"numoutlets": 4,
									"outlettype": [
										"bang",
										"bang",
										"",
										"int"
									],
									"parameter_enable": 0,
									"patching_rect": [
										880.0,
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										446.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-23",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										380.0,
										150.0,
										20.0
									],
									"text": "f_texrouter",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										537.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-24",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										380.0,
										150.0,
										20.0
									],
									"text": "4x4 texture routing matrix with preset system",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										537.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-25",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										440.0,
										150.0,
										22.0
									],
									"text": "Audio",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										586.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-26",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										440.0,
										150.0,
										20.0
									],
									"text": "f_a_decorrelate",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										635.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-27",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										440.0,
										150.0,
										20.0
									],
									"text": "⚠ De-correlating modulation processor (audio in → out, pfft~); rebuilt 2026-11-16, not yet heard",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										635.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-28",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										500.0,
										150.0,
										20.0
									],
									"text": "f_a_purr",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										703.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-29",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										500.0,
										150.0,
										20.0
									],
									"text": "⚠ Cat-purr generator with a breath phase out (audio, gen~); built 2026-11-16, not yet heard",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										703.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-30",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										560.0,
										150.0,
										20.0
									],
									"text": "f_a_ripple",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										771.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-31",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										560.0,
										150.0,
										20.0
									],
									"text": "⚠ De-correlating ripple stimulus generator (audio, gen~); rebuilt 2026-11-16, not yet heard in Max",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										771.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-32",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										620.0,
										150.0,
										20.0
									],
									"text": "f_chladni_audio",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										839.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-33",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										620.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Eight-band audio analyzer sending m0amp-m7amp; f_chladni now takes note/amp instead",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										839.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-34",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 14.0,
									"patching_rect": [
										440.0,
										680.0,
										150.0,
										22.0
									],
									"text": "Menus",
									"presentation": 1,
									"presentation_rect": [
										10.0,
										888.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-35",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										680.0,
										150.0,
										20.0
									],
									"text": "f_menubar",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										937.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-36",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										680.0,
										150.0,
										20.0
									],
									"text": "Module menu as a bar with search: open a heading, pick a module; hover for ports and description",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										937.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-37",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										740.0,
										150.0,
										20.0
									],
									"text": "f_modules",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1005.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-38",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										740.0,
										150.0,
										20.0
									],
									"text": "Module menu -- pick a module to add it as a bpatcher; ∇ marks vecfield categories, Tensor ones",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1005.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-39",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										800.0,
										150.0,
										20.0
									],
									"text": "f_search",
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1073.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-40",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										800.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Module search: type a name, click a match (or press Return) to add it; not yet seen in Max",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1073.0,
										720.0,
										20.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									]
								}
							},
							{
								"box": {
									"id": "obj-41",
									"maxclass": "textbutton",
									"numinlets": 1,
									"numoutlets": 3,
									"outlettype": [
										"",
										"",
										"int"
									],
									"parameter_enable": 0,
									"fontsize": 12.0,
									"patching_rect": [
										620.0,
										20.0,
										150.0,
										22.0
									],
									"text": "New patch",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										12.0,
										120.0,
										24.0
									]
								}
							},
							{
								"box": {
									"id": "obj-42",
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										620.0,
										48.0,
										40.0,
										22.0
									],
									"text": "bang"
								}
							},
							{
								"box": {
									"id": "obj-43",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										620.0,
										76.0,
										120.0,
										22.0
									],
									"text": "js f_newpatch.js"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"obj-3",
										0
									],
									"destination": [
										"obj-4",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-4",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-6",
										0
									],
									"destination": [
										"obj-7",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-7",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-9",
										0
									],
									"destination": [
										"obj-10",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-10",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-15",
										0
									],
									"destination": [
										"obj-16",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-16",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-18",
										0
									],
									"destination": [
										"obj-19",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-19",
										0
									],
									"destination": [
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-22",
										0
									],
									"destination": [
										"obj-19",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-41",
										0
									],
									"destination": [
										"obj-42",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-42",
										0
									],
									"destination": [
										"obj-43",
										0
									]
								}
							}
						]
					}
				}
			}
		],
		"lines": []
	}
}
