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
					"text": "p Solvers",
					"varname": "tab_solvers",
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
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"id": "obj-4",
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
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
									"text": "f_cgl",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
									"text": "loadunique f_cgl.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Complex Ginzburg-Landau generator: self-sustaining color spirals and defects, vecfield outlet",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-8",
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
										80.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										114.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-9",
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
										114.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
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
									"text": "f_crack",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
									"text": "loadunique f_crack.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "A drying film that cracks and heals; two fields and a flash from its cracks drive other modules",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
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
										200.0,
										150.0,
										22.0
									],
									"text": "f_fn",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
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
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_fn.maxhelp"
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
										200.0,
										150.0,
										20.0
									],
									"text": "FitzHugh-Nagumo excitable medium: motion or brightness in a picture launches waves that collide and curl",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-16",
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
										339.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-17",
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
									"id": "obj-18",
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
										341.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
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
										407.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-20",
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
									"id": "obj-21",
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
										409.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-22",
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
										386.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-23",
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
										386.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-24",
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
									"text": "f_nematic",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										475.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-25",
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
									"text": "loadunique f_nematic.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-26",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										380.0,
										150.0,
										20.0
									],
									"text": "Active-nematic demo source, no input: raw, packed and schlieren tensor-field outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										477.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-27",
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
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										454.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-28",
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
										454.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-29",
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
									"text": "f_pendulum_field",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										543.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-30",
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
									"text": "loadunique f_pendulum_field.maxhelp"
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
										440.0,
										150.0,
										20.0
									],
									"text": "A double pendulum in every pixel: smooth angles break into chaos; coupling and sync dials",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										545.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-32",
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
									"text": "f_rivalry",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										611.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-33",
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
									"text": "loadunique f_rivalry.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-34",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										500.0,
										150.0,
										20.0
									],
									"text": "Two pictures compete in patches and waves; modes: Seamless (no hard edges), Frequency (bin by bin)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										613.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-35",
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
									"text": "f_rt",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										679.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-36",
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
									"text": "loadunique f_rt.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-37",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										560.0,
										150.0,
										20.0
									],
									"text": "Rayleigh-Taylor and Saffman-Taylor fingers: a fluid or your picture curls and falls, or branches outward",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										681.0,
										720.0,
										20.0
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
										620.0,
										150.0,
										22.0
									],
									"text": "f_soap",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										747.0,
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
										648.0,
										230.0,
										22.0
									],
									"text": "loadunique f_soap.maxhelp"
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
										620.0,
										150.0,
										20.0
									],
									"text": "Draining soap film to pop, push, tilt and mask; color from thickness; thickness and flow vecfield out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										749.0,
										720.0,
										20.0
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
										20.0,
										680.0,
										150.0,
										22.0
									],
									"text": "f_vf_ch",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										815.0,
										210.0,
										22.0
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
										20.0,
										708.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_ch.maxhelp"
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
										680.0,
										150.0,
										20.0
									],
									"text": "Blends two velocity vecfields (two Fluids) via a Cahn-Hilliard phase field; blended vecfield and phase out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										817.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-44",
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
										680.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										794.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-45",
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
										680.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										794.0,
										64.0,
										64.0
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
									"text": "f_vf_fluid",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										883.0,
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
									"text": "loadunique f_vf_fluid.maxhelp"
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
									"text": "Incompressible-flow solver -- force vecfield in, evolving velocity field out; feed it to advect / warp / glow",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										885.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-49",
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
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										862.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-50",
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
										862.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-51",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										800.0,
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
										953.0,
										210.0,
										20.0
									]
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
									"text": "Lattice Boltzmann channel flow around a mask-shaped obstacle; velocity vecfield out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										953.0,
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
									"id": "obj-53",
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
										800.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										930.0,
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
										860.0,
										150.0,
										22.0
									],
									"text": "f_wave_field",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1019.0,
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
										888.0,
										230.0,
										22.0
									],
									"text": "loadunique f_wave_field.maxhelp"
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
										860.0,
										150.0,
										20.0
									],
									"text": "Spectral wave field: held outline strike, LFO inlet, tunable dispersion; luma and gradient out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1021.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-57",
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
									"text": "f_wc",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										1087.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-58",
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
									"text": "loadunique f_wc.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-59",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										920.0,
										150.0,
										20.0
									],
									"text": "Wilson-Cowan form-constant generator: fixed 1024² solver, retinal map; a texture pulses it",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										1089.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-60",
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
										920.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										1066.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-61",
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
										1066.0,
										64.0,
										64.0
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
									"id": "obj-63",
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
									"id": "obj-64",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-5",
										0
									],
									"destination": [
										"obj-6",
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
										"obj-6",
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
										"obj-11",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-11",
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
										"obj-16",
										0
									],
									"destination": [
										"obj-17",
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
										"obj-1",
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
										"obj-20",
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
										"obj-1",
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
										"obj-20",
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
										"obj-25",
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
										"obj-25",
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
										"obj-30",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-30",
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
										"obj-32",
										0
									],
									"destination": [
										"obj-33",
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
										"obj-36",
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
										"obj-1",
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
										"obj-1",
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
										"obj-42",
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
										"obj-47",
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
										"obj-57",
										0
									],
									"destination": [
										"obj-58",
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
										"obj-58",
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
										"obj-64",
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
					"text": "p Cells",
					"varname": "tab_cells",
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
									"text": "f_bitfield",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_bitfield.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Integer formulas per cell (bytebeat idea), from a menu or typed; a texture can shift time",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
									"text": "f_ca",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
									"text": "loadunique f_ca.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Grid automata: Life family, Ising spins and forest fire, with a fading trail on a second outlet",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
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
										140.0,
										150.0,
										22.0
									],
									"text": "f_rulerow",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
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
										168.0,
										230.0,
										22.0
									],
									"text": "loadunique f_rulerow.maxhelp"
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
									"text": "One-row automata: a rule number draws a scrolling history, rule changes stay as bands",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
									"text": "f_sandpile",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-12",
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
									"text": "loadunique f_sandpile.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-13",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										200.0,
										150.0,
										20.0
									],
									"text": "Sandpile avalanches; textures shape where grains fall and pile, a vecfield pushes them",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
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
									"text": "f_substitution",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										339.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-15",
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
									"text": "loadunique f_substitution.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-16",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "Substitution tiles: one byte is the rule, expanding at every level and drifting",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										341.0,
										720.0,
										20.0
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
									"id": "obj-18",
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
									"id": "obj-19",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-5",
										0
									],
									"destination": [
										"obj-6",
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
										"obj-1",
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
										"obj-11",
										0
									],
									"destination": [
										"obj-12",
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
										"obj-1",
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
										"obj-15",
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
										"obj-19",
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
					"text": "p Patterns",
					"varname": "tab_patterns",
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
									"text": "f_chladni",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_chladni.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Chladni plate figures (Bessel-style modes) played by note and amp, with a vecfield outlet",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
										20.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										46.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
										46.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										80.0,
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
										137.0,
										210.0,
										20.0
									]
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
									"text": "⚠ Paused. Complex-map feedback pull (z^n + w) for live input; built and benched, look not confirmed",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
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
									"id": "obj-9",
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
										80.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										114.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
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
									"text": "f_quasi",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
									"text": "loadunique f_quasi.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "Shepard-zoom quasicrystal generator: endless zoom, banded pattern; gradient vecfield and potential outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-13",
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
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										182.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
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
										182.0,
										64.0,
										64.0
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
										200.0,
										150.0,
										22.0
									],
									"text": "f_wavetable",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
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
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_wavetable.maxhelp"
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
										200.0,
										150.0,
										20.0
									],
									"text": "Texture-table waveform generator: scan, blend, additive, FM/PM/PWM; Accumulate: per-pixel phase",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-18",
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
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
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
										250.0,
										64.0,
										64.0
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
									"id": "obj-21",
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
									"id": "obj-22",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-3",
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
										"obj-11",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-11",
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
										"obj-14",
										0
									],
									"destination": [
										"obj-11",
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
										"obj-19",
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
										"obj-22",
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
					"text": "p \"Discrete Items\"",
					"varname": "tab_discrete_items",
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
									"text": "f_grain",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_grain.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Stochastic grain field with per-grain displacement and luma gating",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
									"text": "f_jam",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
									"text": "loadunique f_jam.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Discs that collide, jam and slip, pushed by a vecfield; outputs their centers for other modules",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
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
										140.0,
										150.0,
										22.0
									],
									"text": "f_masonry",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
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
										168.0,
										230.0,
										22.0
									],
									"text": "loadunique f_masonry.maxhelp"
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
									"text": "Parametric masonry texture -- courses, bond, mortar, drift, color",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
									"text": "f_particles",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-12",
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
									"text": "loadunique f_particles.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-13",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										200.0,
										150.0,
										20.0
									],
									"text": "Particles pushed by a vecfield or a scalar's slope, drawn as density; seen live 2026-11-29",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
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
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-15",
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
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-16",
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
									"text": "f_stipple",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										339.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-17",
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
									"text": "loadunique f_stipple.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-18",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "Stipple grain, alone or from a picture; it can follow the lines of a tensor",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										341.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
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
									"text": "f_vf_seeds",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										407.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-20",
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
									"text": "loadunique f_vf_seeds.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-21",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										320.0,
										150.0,
										20.0
									],
									"text": "Discrete mark placement and orientation from a vecfield and shape tex -- Voronoi-style seeds with overlap",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										409.0,
										720.0,
										20.0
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
										380.0,
										150.0,
										22.0
									],
									"text": "f_weave",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										475.0,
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
										408.0,
										230.0,
										22.0
									],
									"text": "loadunique f_weave.maxhelp"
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
									"text": "Parametric distance-field line texture with per-line phase variation; optional across and along inlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										477.0,
										720.0,
										20.0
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
									"id": "obj-26",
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
									"id": "obj-27",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-5",
										0
									],
									"destination": [
										"obj-6",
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
										"obj-1",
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
										"obj-11",
										0
									],
									"destination": [
										"obj-12",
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
										"obj-12",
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
										"obj-17",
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
										"obj-1",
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
										"obj-20",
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
										"obj-27",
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
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						790.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p \"∇ Fields\"",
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
									"text": "f_faraday",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_faraday.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Standing waves on a shaken liquid, played by pitch and loudness: stripes, squares, dots; slope vecfield out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
									"text": "f_vf_fieldmap",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
									"text": "loadunique f_vf_fieldmap.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Scalar texture to vecfield via central difference gradient -- primary source: jit.gl.bfg",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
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
										140.0,
										150.0,
										22.0
									],
									"text": "f_vf_flow",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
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
										168.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_flow.maxhelp"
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
									"text": "Texture-driven direction field -- the red channel sets the flow angle; feeds any vecfield consumer",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
										271.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-12",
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
									"id": "obj-13",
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
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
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
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-15",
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
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-16",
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
										339.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-17",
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
									"id": "obj-18",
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
										341.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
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
										318.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-20",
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
										318.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-21",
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
										407.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-22",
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
									"id": "obj-23",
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
										409.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-24",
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
										386.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-25",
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
										386.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-26",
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
										475.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-27",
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
									"id": "obj-28",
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
										477.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-29",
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
										454.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-30",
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
										454.0,
										64.0,
										64.0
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
										440.0,
										150.0,
										22.0
									],
									"text": "f_vf_vorticity",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										543.0,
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
										468.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_vorticity.maxhelp"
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
										440.0,
										150.0,
										20.0
									],
									"text": "Vorticity confinement (\"curl amp\"): adds back the fine swirl a vecfield's curl implies; shows via f_vf_advect",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										545.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-34",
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
									"id": "obj-35",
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
									"id": "obj-36",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-5",
										0
									],
									"destination": [
										"obj-6",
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
										"obj-1",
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
										"obj-11",
										0
									],
									"destination": [
										"obj-12",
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
										"obj-12",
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
										"obj-17",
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
										"obj-17",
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
										"obj-22",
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
										"obj-1",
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
										"obj-22",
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
										"obj-27",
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
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-30",
										0
									],
									"destination": [
										"obj-27",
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
										"obj-34",
										0
									],
									"destination": [
										"obj-35",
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
										"obj-36",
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
					"id": "obj-6",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						980.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p \"∇ Effects\"",
					"varname": "tab_effects",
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
									"text": "f_caustic",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_caustic.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Optical caustic -- GPU forward scatter forming folded sheets; composited / isolated outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
										20.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										46.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
										46.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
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
									"text": "f_vf_advect",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-8",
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
									"text": "loadunique f_vf_advect.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-9",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Temporal fluid advection via f_vecfield -- accumulates flow across frames; decay >1.0 is excitable",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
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
										80.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										114.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
										114.0,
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
										140.0,
										150.0,
										22.0
									],
									"text": "f_vf_chroma",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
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
										168.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_chroma.maxhelp"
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
										140.0,
										150.0,
										20.0
									],
									"text": "⚠ Paused. Vecfield-driven chromatic aberration -- rainbow streak along the field; composite / isolated outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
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
										200.0,
										150.0,
										22.0
									],
									"text": "f_vf_glow",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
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
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_glow.maxhelp"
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
										200.0,
										150.0,
										20.0
									],
									"text": "Bloom along a vecfield's local direction -- halos, trails, feathered edges; composite / glow-layer outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-18",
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
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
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
										250.0,
										64.0,
										64.0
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
										260.0,
										150.0,
										22.0
									],
									"text": "f_vf_potential",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										339.0,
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
										288.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_potential.maxhelp"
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
										260.0,
										150.0,
										20.0
									],
									"text": "Scalar potential-field integrator -- accumulates vecfield magnitude over time; feeds f_weave's scalar inlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										341.0,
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
									"pic": "f_vf_potential_thumb.png",
									"patching_rect": [
										800.0,
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										318.0,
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
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										318.0,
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
										320.0,
										150.0,
										22.0
									],
									"text": "f_vf_prism",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										407.0,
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
										348.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_prism.maxhelp"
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
										320.0,
										150.0,
										20.0
									],
									"text": "Vecfield-driven prism separation -- brightness-gated RGB displacement; composite, isolated, vecfield outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										409.0,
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
										380.0,
										150.0,
										22.0
									],
									"text": "f_vf_resonate",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										475.0,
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
										408.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_resonate.maxhelp"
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
										380.0,
										150.0,
										20.0
									],
									"text": "Resonant filter along a vecfield: edges shed fading ripples; composite / signed-layer outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										477.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-31",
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
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										454.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-32",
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
										454.0,
										64.0,
										64.0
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
									"text": "f_vf_streak",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										543.0,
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
									"text": "loadunique f_vf_streak.maxhelp"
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
									"text": "Directional blur via f_vecfield -- accumulates along streamlines; composite / isolated streak outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										545.0,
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
									"pic": "f_vf_streak_thumb.png",
									"patching_rect": [
										800.0,
										440.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										522.0,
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
										522.0,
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
									"text": "f_vf_warp",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										611.0,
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
									"text": "loadunique f_vf_warp.maxhelp"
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
									"text": "Bends a source texture by a vecfield, one offset read per pixel -- the plainest field distortion",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										613.0,
										720.0,
										20.0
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-3",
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
										"obj-8",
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
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-11",
										0
									],
									"destination": [
										"obj-8",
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
										"obj-19",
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
										"obj-32",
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
			},
			{
				"box": {
					"id": "obj-7",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						1170.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p Tensor",
					"varname": "tab_tensor",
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
									"text": "f_tf_tensormap",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_tf_tensormap.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Structure tensor: raw tensor (outlet 0), packed direction/trace/coherence (outlet 1)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
										20.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										46.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
										46.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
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
									"text": "f_tf_strain",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-8",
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
									"text": "loadunique f_tf_strain.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-9",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Vecfield to tensor: draw where a flow stretches or squeezes; spreading and spin outlets",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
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
									"text": "f_tf_author",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
									"text": "loadunique f_tf_author.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "Line field set by hand, for Hatch and Glyph: an angle plus up to four draggable points that bend it",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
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
										200.0,
										150.0,
										22.0
									],
									"text": "f_tf_blend",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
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
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_blend.maxhelp"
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
										200.0,
										150.0,
										20.0
									],
									"text": "Blends two line fields: fill gaps, add, borrow direction, or turn one's lines by the other's",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-16",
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
									"text": "f_tf_smooth",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										339.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-17",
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
									"text": "loadunique f_tf_smooth.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-18",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. One-pole temporal tensor smoother (inertia) — stabilizes structure-tensor fields across frames",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										341.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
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
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										318.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-20",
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
										318.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-21",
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
									"text": "f_tf_sharpen",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										407.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-22",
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
									"text": "loadunique f_tf_sharpen.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-23",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										320.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Eigengap exaggerator/relaxer: contrast dial on anisotropy; axis untouched, trace fixed",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										409.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-24",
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
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										386.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-25",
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
										386.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-26",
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
									"text": "f_tf_axisflow",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										475.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-27",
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
									"text": "loadunique f_tf_axisflow.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-28",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										380.0,
										150.0,
										20.0
									],
									"text": "Tensor map axis to a seam-free vecfield: flow along or across image edges",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										477.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-29",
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
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										454.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-30",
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
										454.0,
										64.0,
										64.0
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
										440.0,
										150.0,
										22.0
									],
									"text": "f_tf_aniso_blur",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										543.0,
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
										468.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_aniso_blur.maxhelp"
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
										440.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Structure-aligned smoother: blurs along the tensor axis, isotropic fallback where no direction",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										545.0,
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
									"pic": "f_tf_aniso_blur_thumb.png",
									"patching_rect": [
										800.0,
										440.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										522.0,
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
										440.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										522.0,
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
										500.0,
										150.0,
										22.0
									],
									"text": "f_tf_glyph",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										611.0,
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
										528.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_glyph.maxhelp"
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
										500.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Tensor glyph view: one oriented ellipse per cell from the raw tensor (also the debug tool)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										613.0,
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
									"pic": "f_tf_glyph_thumb.png",
									"patching_rect": [
										800.0,
										500.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										590.0,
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
										500.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										590.0,
										64.0,
										64.0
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
										20.0,
										560.0,
										150.0,
										22.0
									],
									"text": "f_tf_hatch",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										679.0,
										210.0,
										22.0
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
										20.0,
										588.0,
										230.0,
										22.0
									],
									"text": "loadunique f_tf_hatch.maxhelp"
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
										560.0,
										150.0,
										20.0
									],
									"text": "Streamline (LIC) renderer: strokes follow the tensor axis; optional texture inlet for the marks",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										681.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-44",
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
										560.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										658.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-45",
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
										658.0,
										64.0,
										64.0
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
									"id": "obj-47",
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
									"id": "obj-48",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-3",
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
										"obj-8",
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
										"obj-1",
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
										"obj-11",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-11",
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
										"obj-16",
										0
									],
									"destination": [
										"obj-17",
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
										"obj-17",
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
										"obj-22",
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
										"obj-1",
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
										"obj-22",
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
										"obj-27",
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
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-30",
										0
									],
									"destination": [
										"obj-27",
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
										"obj-1",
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
										"obj-42",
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
										"obj-48",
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
					"id": "obj-8",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						1360.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p \"Space & Optics\"",
					"varname": "tab_space_optics",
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
									"patching_rect": [
										20.0,
										20.0,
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
										69.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Convolve a texture with an IR texture: each bright feature becomes a copy of it (soft, 256 grid)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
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
									"id": "obj-4",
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
									"text": "f_droste",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
									"text": "loadunique f_droste.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-6",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Log-polar spiral transform -- Droste / Escher-style recursive zoom",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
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
										80.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										114.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-8",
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
										114.0,
										64.0,
										64.0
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
									"text": "f_lens",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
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
									"text": "loadunique f_lens.maxhelp"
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
									"text": "Filmic lens -- aberration, distortion, transmission, ghost images, halation, spatial modulation",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-12",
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
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										182.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-13",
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
										182.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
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
									"text": "f_mobius",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-15",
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
									"text": "loadunique f_mobius.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-16",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										200.0,
										150.0,
										20.0
									],
									"text": "Mobius transformation UV-space processor",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-17",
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
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-18",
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
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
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
									"text": "f_ngon",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										339.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-20",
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
									"text": "loadunique f_ngon.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-21",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "Kaleidoscope fold of the input into a regular polygon, with live mirror count, rotation and scale",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										341.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-22",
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
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										318.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-23",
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
										318.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-24",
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
									"text": "f_phasemag",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										407.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-25",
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
									"text": "loadunique f_phasemag.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-26",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										320.0,
										150.0,
										20.0
									],
									"text": "Magnitude of A with phase of B: B's layout, A's grain (gray, soft 256 grid)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										409.0,
										720.0,
										20.0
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
									"text": "f_poincare",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										475.0,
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
									"text": "loadunique f_poincare.maxhelp"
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
									"text": "Poincare disk tiling: folds a texture into a hyperbolic {p,q} tiling, Whole or Sliver, with a camera",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										477.0,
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
									"pic": "f_poincare_thumb.png",
									"patching_rect": [
										800.0,
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										454.0,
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
										454.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-32",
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
									"text": "f_rain",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										543.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-33",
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
									"text": "loadunique f_rain.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-34",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										440.0,
										150.0,
										20.0
									],
									"text": "Rain on glass over your picture: drops join, run and bend it; landings and two fields drive others",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										545.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-35",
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
									"text": "f_sirds",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										611.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-36",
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
									"text": "loadunique f_sirds.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-37",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										500.0,
										150.0,
										20.0
									],
									"text": "Single Image Random Dot Stereogram -- real-time strips; a depth texture displaces a repeating pattern",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										613.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-38",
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
										500.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										590.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-39",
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
										590.0,
										64.0,
										64.0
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
										560.0,
										150.0,
										22.0
									],
									"text": "f_slip",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										679.0,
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
										588.0,
										230.0,
										22.0
									],
									"text": "loadunique f_slip.maxhelp"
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
										560.0,
										150.0,
										20.0
									],
									"text": "A picture whose rows lose their lock and catch it again: hit it, detune it, or let it bend itself",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										681.0,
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
										620.0,
										150.0,
										22.0
									],
									"text": "f_stereo",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										747.0,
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
										648.0,
										230.0,
										22.0
									],
									"text": "loadunique f_stereo.maxhelp"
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
										620.0,
										150.0,
										20.0
									],
									"text": "Stereographic projection display layer",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										749.0,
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
									"pic": "f_stereo_thumb.png",
									"patching_rect": [
										800.0,
										620.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										726.0,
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
										620.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										726.0,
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
										680.0,
										150.0,
										22.0
									],
									"text": "f_timemap",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										815.0,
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
										708.0,
										230.0,
										22.0
									],
									"text": "loadunique f_timemap.maxhelp"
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
										680.0,
										150.0,
										20.0
									],
									"text": "Per-pixel frame delay: slit scan and time displacement up to 120 frames back",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										817.0,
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
									"id": "obj-52",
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
									"id": "obj-53",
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
										"obj-4",
										0
									],
									"destination": [
										"obj-5",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-5",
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
										"obj-8",
										0
									],
									"destination": [
										"obj-5",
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
										"obj-13",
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
										"obj-14",
										0
									],
									"destination": [
										"obj-15",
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
										"obj-15",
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
										"obj-20",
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
										"obj-1",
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
										"obj-20",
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
										"obj-25",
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
										"obj-32",
										0
									],
									"destination": [
										"obj-33",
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
										"obj-36",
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
										"obj-1",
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
										"obj-36",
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
										"obj-53",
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
					"id": "obj-9",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						1550.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p \"Color / Tone\"",
					"varname": "tab_color_tone",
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
									"text": "f_blend",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_blend.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Blend modes the Vsynth mixer lacks (overlay, vivid / linear light, HSL, divide); not seen in Max",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
									"text": "f_splitscreen",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
									"text": "loadunique f_splitscreen.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Splits the frame into up to four regions, one texture each; rect, angled, ring, spiral or stripes; mask out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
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
										140.0,
										150.0,
										22.0
									],
									"text": "f_channel_grader",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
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
										168.0,
										230.0,
										22.0
									],
									"text": "loadunique f_channel_grader.maxhelp"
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
									"text": "Per-channel color grading",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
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
									"pic": "f_channel_grader_thumb.png",
									"patching_rect": [
										800.0,
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										182.0,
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
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										182.0,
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
										200.0,
										150.0,
										22.0
									],
									"text": "f_crossover",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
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
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_crossover.maxhelp"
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
										200.0,
										150.0,
										20.0
									],
									"text": "Splits an image by spatial frequency into low, mid and high bands; band gains, Split sum or EQ mix, Norm",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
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
									"pic": "f_crossover_thumb.png",
									"patching_rect": [
										800.0,
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										250.0,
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
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										250.0,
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
										260.0,
										150.0,
										22.0
									],
									"text": "f_dynamics",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										339.0,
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
										288.0,
										230.0,
										22.0
									],
									"text": "loadunique f_dynamics.maxhelp"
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
										260.0,
										150.0,
										20.0
									],
									"text": "Per-pixel dynamics in ms: slew, gate, peak hold, compressor with sidechain inlet; temporal",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										341.0,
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
									"pic": "f_dynamics_thumb.png",
									"patching_rect": [
										800.0,
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										318.0,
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
										260.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										318.0,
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
										320.0,
										150.0,
										22.0
									],
									"text": "f_hue_processor",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										407.0,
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
										348.0,
										230.0,
										22.0
									],
									"text": "loadunique f_hue_processor.maxhelp"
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
										320.0,
										150.0,
										20.0
									],
									"text": "Hue-selective processing",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										409.0,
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
									"pic": "f_hue_processor_thumb.png",
									"patching_rect": [
										800.0,
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										386.0,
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
										320.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										386.0,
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
										380.0,
										150.0,
										22.0
									],
									"text": "f_luma_processor",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										475.0,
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
										408.0,
										230.0,
										22.0
									],
									"text": "loadunique f_luma_processor.maxhelp"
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
										380.0,
										150.0,
										20.0
									],
									"text": "Luminance-selective processing",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										477.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-31",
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
										380.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										454.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-32",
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
										454.0,
										64.0,
										64.0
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
									"text": "f_tone_curve",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										543.0,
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
									"text": "loadunique f_tone_curve.maxhelp"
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
									"text": "Lifts or lowers shadows, mids and highlights separately, with movable crossovers; not a curve editor",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										545.0,
										720.0,
										20.0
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
									"id": "obj-37",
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
									"id": "obj-38",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-5",
										0
									],
									"destination": [
										"obj-6",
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
										"obj-1",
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
										"obj-32",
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
										"obj-38",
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
					"id": "obj-10",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						1740.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p Print",
					"varname": "tab_print",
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
									"text": "f_engrave",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_engrave.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Engraving of a picture: lines, dashes and dots that define its tone areas",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
									"text": "f_halftone",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
									"text": "loadunique f_halftone.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Tone to dots, lines or dithers at a fixed angle per plate; plates also out one by one, gray or color",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-8",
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
										80.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										114.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-9",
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
										114.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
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
									"text": "f_separate",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
									"text": "loadunique f_separate.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "Splits an image into up to three spot-color plates of additive HSL inks, plus their composite",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-13",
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
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										182.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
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
										182.0,
										64.0,
										64.0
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
										200.0,
										150.0,
										22.0
									],
									"text": "f_vf_erode",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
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
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_vf_erode.maxhelp"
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
										200.0,
										150.0,
										20.0
									],
									"text": "Ink that pools like a wash: a terrain and a vecfield steer water that lifts and drops a picture's pigment",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-18",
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
										200.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										250.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-19",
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
										250.0,
										64.0,
										64.0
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
									"id": "obj-21",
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
									"id": "obj-22",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-5",
										0
									],
									"destination": [
										"obj-6",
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
										"obj-6",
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
										"obj-11",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-11",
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
										"obj-14",
										0
									],
									"destination": [
										"obj-11",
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
										"obj-19",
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
										"obj-22",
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
					"id": "obj-11",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						1930.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p Adapters",
					"varname": "tab_adapters",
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
									"text": "f_singularities",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"text": "loadunique f_singularities.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "Marks swirl centers of a vecfield with dots and counts them as control signals; count seen live once only",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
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
										20.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										46.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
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
										46.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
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
									"text": "f_vf_split",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										135.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-8",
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
									"text": "loadunique f_vf_split.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-9",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "Splits an f_vecfield's X/Y channels to two separate grayscale outlets, unipolar or bipolar",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-10",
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
									"text": "f_vf_stamp",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										203.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-11",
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
									"text": "loadunique f_vf_stamp.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-12",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "Gated stamp: a texture and a held press give ink and an impulse vecfield (radial, swirl or masked inlet)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-13",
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
										140.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										10.0,
										182.0,
										64.0,
										64.0
									]
								}
							},
							{
								"box": {
									"id": "obj-14",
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
										182.0,
										64.0,
										64.0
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
									"id": "obj-16",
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
									"id": "obj-17",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-3",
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
										"obj-8",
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
										"obj-1",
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
										"obj-11",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-11",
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
										"obj-14",
										0
									],
									"destination": [
										"obj-11",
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
										"obj-17",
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
					"id": "obj-12",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						2120.0,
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
										67.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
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
									"id": "obj-4",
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
										69.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-5",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										80.0,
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
										137.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-6",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										80.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Module menu as a bar with search: open a heading, pick a module; not yet seen in Max",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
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
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										140.0,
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
										205.0,
										210.0,
										20.0
									]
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
										140.0,
										150.0,
										20.0
									],
									"text": "Module menu -- pick a module to add it as a bpatcher; ∇ marks vecfield categories, Tensor ones",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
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
										200.0,
										150.0,
										22.0
									],
									"text": "f_pendulum_lfo",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										271.0,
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
										228.0,
										230.0,
										22.0
									],
									"text": "loadunique f_pendulum_lfo.maxhelp"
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
										200.0,
										150.0,
										20.0
									],
									"text": "Double-pendulum control source: color and gray 1x1 textures, a list; energy, speed, display",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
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
									"patching_rect": [
										20.0,
										260.0,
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
										341.0,
										210.0,
										20.0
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
										260.0,
										260.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Module search: type a name, click a match (or press Return) to add it; not yet seen in Max",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										341.0,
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
									"id": "obj-14",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										320.0,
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
										409.0,
										210.0,
										20.0
									]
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
										320.0,
										150.0,
										20.0
									],
									"text": "4x4 texture routing matrix with preset system",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										409.0,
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
									"id": "obj-16",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										380.0,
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
										477.0,
										210.0,
										20.0
									]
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
										380.0,
										150.0,
										20.0
									],
									"text": "⚠ Draft. Modulation routing matrix (2 sources): textures in, scalar per-param routing messages out",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										477.0,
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
										440.0,
										150.0,
										22.0
									],
									"text": "f_util_profile",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										543.0,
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
										468.0,
										230.0,
										22.0
									],
									"text": "loadunique f_util_profile.maxhelp"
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
										440.0,
										150.0,
										20.0
									],
									"text": "CPU-side dual-axis luminance profiler -- outputs row/column profile textures for modulation",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										545.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-21",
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
									"text": "f_util_vary",
									"presentation": 1,
									"presentation_rect": [
										84.0,
										611.0,
										210.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "obj-22",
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
									"text": "loadunique f_util_vary.maxhelp"
								}
							},
							{
								"box": {
									"id": "obj-23",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										500.0,
										150.0,
										20.0
									],
									"text": "Control utility -- varies named control values per destination (amount, chance, groups, wobble)",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										613.0,
										720.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-24",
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
									"id": "obj-25",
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
									"id": "obj-26",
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
										"obj-2",
										0
									],
									"destination": [
										"obj-3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-3",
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
										"obj-21",
										0
									],
									"destination": [
										"obj-22",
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
										"obj-25",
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
							}
						]
					}
				}
			},
			{
				"box": {
					"id": "obj-13",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 0,
					"patching_rect": [
						2310.0,
						40.0,
						170.0,
						22.0
					],
					"text": "p Audio",
					"varname": "tab_audio",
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
									"patching_rect": [
										20.0,
										20.0,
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
										69.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-3",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										20.0,
										150.0,
										20.0
									],
									"text": "⚠ De-correlating modulation processor (audio in → out, pfft~); rebuilt 2026-11-16, not yet heard",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										69.0,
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
									"id": "obj-4",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										80.0,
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
										137.0,
										210.0,
										20.0
									]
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
										80.0,
										150.0,
										20.0
									],
									"text": "⚠ Cat-purr generator with a breath phase out (audio, gen~); built 2026-11-16, not yet heard",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										137.0,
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
									"id": "obj-6",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										140.0,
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
										205.0,
										210.0,
										20.0
									]
								}
							},
							{
								"box": {
									"id": "obj-7",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										260.0,
										140.0,
										150.0,
										20.0
									],
									"text": "⚠ De-correlating ripple stimulus generator (audio, gen~); rebuilt 2026-11-16, not yet heard in Max",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										205.0,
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
									"id": "obj-8",
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										200.0,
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
										273.0,
										210.0,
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
										260.0,
										200.0,
										150.0,
										20.0
									],
									"text": "⚠ Unverified. Eight-band audio analyzer sending m0amp-m7amp; f_chladni now takes note/amp instead",
									"presentation": 1,
									"presentation_rect": [
										304.0,
										273.0,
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
									"id": "obj-10",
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
									"id": "obj-11",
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
									"id": "obj-12",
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
										"obj-10",
										0
									],
									"destination": [
										"obj-11",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-11",
										0
									],
									"destination": [
										"obj-12",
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
