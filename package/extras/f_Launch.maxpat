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
			1134.0,
			766.0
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
					"text": "p Lessons",
					"varname": "tab_lessons",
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
							1134.0,
							740.0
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
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "0. Orientation",
									"patching_rect": [
										12.0,
										120.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										52.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-2"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "What f_ adds inside Vsynth, and how to read it.",
									"patching_rect": [
										12.0,
										150.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										73.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-3"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "f_ and Vsynth",
									"patching_rect": [
										12.0,
										180.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										98.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_vsynth\nf_vf_vortex, f_vf_warp",
									"varname": "demo_vsynth",
									"id": "obj-4"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Same render, cords and textures, plus new data types",
									"patching_rect": [
										182.0,
										180.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										98.0,
										376.0,
										20.0
									],
									"hint": "f_demo_vsynth\nf_vf_vortex, f_vf_warp",
									"id": "obj-5"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_vsynth\nf_vf_vortex, f_vf_warp",
									"varname": "rundemo_vsynth",
									"patching_rect": [
										700.0,
										180.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										98.0,
										546.0,
										22.0
									],
									"id": "obj-6"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										180.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_vsynth.maxpat",
									"id": "obj-7"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Signal types and notation",
									"patching_rect": [
										12.0,
										210.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										122.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_types\nf_tf_tensormap, f_tf_axisflow, f_vf_warp",
									"varname": "demo_types",
									"id": "obj-8"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "The panel dots, channel encoding and names",
									"patching_rect": [
										182.0,
										210.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										122.0,
										376.0,
										20.0
									],
									"hint": "f_demo_types\nf_tf_tensormap, f_tf_axisflow, f_vf_warp",
									"id": "obj-9"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_types\nf_tf_tensormap, f_tf_axisflow, f_vf_warp",
									"varname": "rundemo_types",
									"patching_rect": [
										700.0,
										210.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										122.0,
										546.0,
										22.0
									],
									"id": "obj-10"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										210.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_types.maxpat",
									"id": "obj-11"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Mismatched inlet types",
									"patching_rect": [
										12.0,
										240.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										146.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_crossed\nf_vf_vortex, f_vf_warp, f_halftone, f_tf_glyph, f_tf_tensormap",
									"varname": "demo_crossed",
									"id": "obj-12"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "What each type does in the wrong inlet",
									"patching_rect": [
										182.0,
										240.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										146.0,
										376.0,
										20.0
									],
									"hint": "f_demo_crossed\nf_vf_vortex, f_vf_warp, f_halftone, f_tf_glyph, f_tf_tensormap",
									"id": "obj-13"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_crossed\nf_vf_vortex, f_vf_warp, f_halftone, f_tf_glyph, f_tf_tensormap",
									"varname": "rundemo_crossed",
									"patching_rect": [
										700.0,
										240.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										146.0,
										546.0,
										22.0
									],
									"id": "obj-14"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										240.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_crossed.maxpat",
									"id": "obj-15"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "1. Vecfields and displacement",
									"patching_rect": [
										12.0,
										270.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										178.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-16"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A vecfield stores a 2D vector per pixel, used to displace a picture.",
									"patching_rect": [
										12.0,
										300.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										199.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-17"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Displacement and vecfields",
									"patching_rect": [
										12.0,
										330.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										224.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_two_cords\nf_vf_warp, f_vf_vortex",
									"varname": "demo_two_cords",
									"id": "obj-18"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Separate x and y maps, or one vecfield",
									"patching_rect": [
										182.0,
										330.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										224.0,
										376.0,
										20.0
									],
									"hint": "f_demo_two_cords\nf_vf_warp, f_vf_vortex",
									"id": "obj-19"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_two_cords\nf_vf_warp, f_vf_vortex",
									"varname": "rundemo_two_cords",
									"patching_rect": [
										700.0,
										330.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										224.0,
										546.0,
										22.0
									],
									"id": "obj-20"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										330.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_two_cords.maxpat",
									"id": "obj-21"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Vecfield basics",
									"patching_rect": [
										12.0,
										360.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										248.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_vec_what\nf_vf_vortex, f_vf_seeds, f_vf_warp",
									"varname": "demo_vec_what",
									"id": "obj-22"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "One field shown as color, arrows and warp",
									"patching_rect": [
										182.0,
										360.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										248.0,
										376.0,
										20.0
									],
									"hint": "f_demo_vec_what\nf_vf_vortex, f_vf_seeds, f_vf_warp",
									"id": "obj-23"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_vec_what\nf_vf_vortex, f_vf_seeds, f_vf_warp",
									"varname": "rundemo_vec_what",
									"patching_rect": [
										700.0,
										360.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										248.0,
										546.0,
										22.0
									],
									"id": "obj-24"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										360.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_vec_what.maxpat",
									"id": "obj-25"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Warp displacement direction",
									"patching_rect": [
										12.0,
										390.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										272.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_which_way\nf_vf_warp, f_vf_seeds",
									"varname": "demo_which_way",
									"id": "obj-26"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Why the image moves opposite to the vectors",
									"patching_rect": [
										182.0,
										390.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										272.0,
										376.0,
										20.0
									],
									"hint": "f_demo_which_way\nf_vf_warp, f_vf_seeds",
									"id": "obj-27"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_which_way\nf_vf_warp, f_vf_seeds",
									"varname": "rundemo_which_way",
									"patching_rect": [
										700.0,
										390.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										272.0,
										546.0,
										22.0
									],
									"id": "obj-28"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										390.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_which_way.maxpat",
									"id": "obj-29"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Vecfields from luminance",
									"patching_rect": [
										12.0,
										420.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										296.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_fields\nf_vf_fieldmap, f_vf_repulse, f_vf_warp, f_vf_seeds",
									"varname": "demo_fields",
									"id": "obj-30"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Gradient and repulsion fields from a picture",
									"patching_rect": [
										182.0,
										420.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										296.0,
										376.0,
										20.0
									],
									"hint": "f_demo_fields\nf_vf_fieldmap, f_vf_repulse, f_vf_warp, f_vf_seeds",
									"id": "obj-31"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_fields\nf_vf_fieldmap, f_vf_repulse, f_vf_warp, f_vf_seeds",
									"varname": "rundemo_fields",
									"patching_rect": [
										700.0,
										420.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										296.0,
										546.0,
										22.0
									],
									"id": "obj-32"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										420.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_fields.maxpat",
									"id": "obj-33"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Three uses of one vecfield",
									"patching_rect": [
										12.0,
										450.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										320.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_one_field\nf_vf_vortex, f_vf_warp, f_vf_advect, f_caustic",
									"varname": "demo_one_field",
									"id": "obj-34"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Warp, advection and caustics from one vortex",
									"patching_rect": [
										182.0,
										450.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										320.0,
										376.0,
										20.0
									],
									"hint": "f_demo_one_field\nf_vf_vortex, f_vf_warp, f_vf_advect, f_caustic",
									"id": "obj-35"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_one_field\nf_vf_vortex, f_vf_warp, f_vf_advect, f_caustic",
									"varname": "rundemo_one_field",
									"patching_rect": [
										700.0,
										450.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										320.0,
										546.0,
										22.0
									],
									"id": "obj-36"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										450.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_one_field.maxpat",
									"id": "obj-37"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "2. Advection and fluids",
									"patching_rect": [
										12.0,
										480.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										352.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-38"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Feedback advection and fluid solvers that transport a picture.",
									"patching_rect": [
										12.0,
										510.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										373.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-39"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Advection by feedback",
									"patching_rect": [
										12.0,
										540.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										398.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_carry\nf_vf_advect, f_vf_warp, f_vf_seeds, f_lfo",
									"varname": "demo_carry",
									"id": "obj-40"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Small offsets accumulate over frames",
									"patching_rect": [
										182.0,
										540.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										398.0,
										376.0,
										20.0
									],
									"hint": "f_demo_carry\nf_vf_advect, f_vf_warp, f_vf_seeds, f_lfo",
									"id": "obj-41"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_carry\nf_vf_advect, f_vf_warp, f_vf_seeds, f_lfo",
									"varname": "rundemo_carry",
									"patching_rect": [
										700.0,
										540.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										398.0,
										546.0,
										22.0
									],
									"id": "obj-42"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										540.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_carry.maxpat",
									"id": "obj-43"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Persistent flow with Fluid",
									"patching_rect": [
										12.0,
										570.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										422.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_lasts\nf_vf_fluid, f_vf_vortex, f_vf_advect",
									"varname": "demo_lasts",
									"id": "obj-44"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Velocity persists after forcing stops",
									"patching_rect": [
										182.0,
										570.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										422.0,
										376.0,
										20.0
									],
									"hint": "f_demo_lasts\nf_vf_fluid, f_vf_vortex, f_vf_advect",
									"id": "obj-45"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_lasts\nf_vf_fluid, f_vf_vortex, f_vf_advect",
									"varname": "rundemo_lasts",
									"patching_rect": [
										700.0,
										570.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										422.0,
										546.0,
										22.0
									],
									"id": "obj-46"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										570.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_lasts.maxpat",
									"id": "obj-47"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Camera motion as fluid force",
									"patching_rect": [
										12.0,
										600.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										446.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_stir\nf_vf_lk, f_vf_fluid, f_vf_advect",
									"varname": "demo_stir",
									"id": "obj-48"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Optical flow from a camera drives a fluid",
									"patching_rect": [
										182.0,
										600.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										446.0,
										376.0,
										20.0
									],
									"hint": "f_demo_stir\nf_vf_lk, f_vf_fluid, f_vf_advect",
									"id": "obj-49"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_stir\nf_vf_lk, f_vf_fluid, f_vf_advect",
									"varname": "rundemo_stir",
									"patching_rect": [
										700.0,
										600.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										446.0,
										546.0,
										22.0
									],
									"id": "obj-50"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										600.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_stir.maxpat",
									"id": "obj-51"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Stamped dye and force",
									"patching_rect": [
										12.0,
										630.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										470.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_stamp\nf_vf_stamp, f_vf_fluid, f_vf_advect",
									"varname": "demo_stamp",
									"id": "obj-52"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "One shape injects color and force",
									"patching_rect": [
										182.0,
										630.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										470.0,
										376.0,
										20.0
									],
									"hint": "f_demo_stamp\nf_vf_stamp, f_vf_fluid, f_vf_advect",
									"id": "obj-53"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_stamp\nf_vf_stamp, f_vf_fluid, f_vf_advect",
									"varname": "rundemo_stamp",
									"patching_rect": [
										700.0,
										630.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										470.0,
										546.0,
										22.0
									],
									"id": "obj-54"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										630.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_stamp.maxpat",
									"id": "obj-55"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Flow past an obstacle",
									"patching_rect": [
										12.0,
										660.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										494.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_wake\nf_vf_lbm, f_vf_advect",
									"varname": "demo_wake",
									"id": "obj-56"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Vortex shedding behind a solid shape",
									"patching_rect": [
										182.0,
										660.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										494.0,
										376.0,
										20.0
									],
									"hint": "f_demo_wake\nf_vf_lbm, f_vf_advect",
									"id": "obj-57"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_wake\nf_vf_lbm, f_vf_advect",
									"varname": "rundemo_wake",
									"patching_rect": [
										700.0,
										660.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										494.0,
										546.0,
										22.0
									],
									"id": "obj-58"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										660.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_wake.maxpat",
									"id": "obj-59"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "3. Tensor fields",
									"patching_rect": [
										12.0,
										690.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										526.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-60"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "An orientation per pixel, for strokes that follow edges.",
									"patching_rect": [
										12.0,
										720.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										547.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-61"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Vectors vs. orientations",
									"patching_rect": [
										12.0,
										750.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										572.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_compare\nf_vf_fieldmap, f_tf_tensormap, f_vf_seeds, f_tf_glyph",
									"varname": "demo_compare",
									"id": "obj-62"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Why opposite edge gradients share one orientation",
									"patching_rect": [
										182.0,
										750.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										572.0,
										376.0,
										20.0
									],
									"hint": "f_demo_compare\nf_vf_fieldmap, f_tf_tensormap, f_vf_seeds, f_tf_glyph",
									"id": "obj-63"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_compare\nf_vf_fieldmap, f_tf_tensormap, f_vf_seeds, f_tf_glyph",
									"varname": "rundemo_compare",
									"patching_rect": [
										700.0,
										750.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										572.0,
										546.0,
										22.0
									],
									"id": "obj-64"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										750.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_compare.maxpat",
									"id": "obj-65"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Edge orientation analysis",
									"patching_rect": [
										12.0,
										780.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										596.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_grain_read\nf_tf_tensormap, f_tf_glyph",
									"varname": "demo_grain_read",
									"id": "obj-66"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Glyphs show local orientation and confidence",
									"patching_rect": [
										182.0,
										780.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										596.0,
										376.0,
										20.0
									],
									"hint": "f_demo_grain_read\nf_tf_tensormap, f_tf_glyph",
									"id": "obj-67"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_grain_read\nf_tf_tensormap, f_tf_glyph",
									"varname": "rundemo_grain_read",
									"patching_rect": [
										700.0,
										780.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										596.0,
										546.0,
										22.0
									],
									"id": "obj-68"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										780.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_grain_read.maxpat",
									"id": "obj-69"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Hatching along edges",
									"patching_rect": [
										12.0,
										810.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										620.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_strokes\nf_tf_tensormap, f_tf_hatch",
									"varname": "demo_strokes",
									"id": "obj-70"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Strokes follow edge orientation",
									"patching_rect": [
										182.0,
										810.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										620.0,
										376.0,
										20.0
									],
									"hint": "f_demo_strokes\nf_tf_tensormap, f_tf_hatch",
									"id": "obj-71"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_strokes\nf_tf_tensormap, f_tf_hatch",
									"varname": "rundemo_strokes",
									"patching_rect": [
										700.0,
										810.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										620.0,
										546.0,
										22.0
									],
									"id": "obj-72"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										810.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_strokes.maxpat",
									"id": "obj-73"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Authored tensor fields",
									"patching_rect": [
										12.0,
										840.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										644.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_draw_lines\nf_tf_tensormap, f_tf_author, f_tf_blend, f_tf_hatch",
									"varname": "demo_draw_lines",
									"id": "obj-74"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Blending an authored field with a measured one",
									"patching_rect": [
										182.0,
										840.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										644.0,
										376.0,
										20.0
									],
									"hint": "f_demo_draw_lines\nf_tf_tensormap, f_tf_author, f_tf_blend, f_tf_hatch",
									"id": "obj-75"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_draw_lines\nf_tf_tensormap, f_tf_author, f_tf_blend, f_tf_hatch",
									"varname": "rundemo_draw_lines",
									"patching_rect": [
										700.0,
										840.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										644.0,
										546.0,
										22.0
									],
									"id": "obj-76"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										840.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_draw_lines.maxpat",
									"id": "obj-77"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Advection along orientations",
									"patching_rect": [
										12.0,
										870.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										668.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_along\nf_tf_tensormap, f_tf_axisflow, f_vf_seeds, f_vf_advect",
									"varname": "demo_along",
									"id": "obj-78"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Axisflow converts orientations to vectors",
									"patching_rect": [
										182.0,
										870.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										668.0,
										376.0,
										20.0
									],
									"hint": "f_demo_along\nf_tf_tensormap, f_tf_axisflow, f_vf_seeds, f_vf_advect",
									"id": "obj-79"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_along\nf_tf_tensormap, f_tf_axisflow, f_vf_seeds, f_vf_advect",
									"varname": "rundemo_along",
									"patching_rect": [
										700.0,
										870.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										668.0,
										546.0,
										22.0
									],
									"id": "obj-80"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										870.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_along.maxpat",
									"id": "obj-81"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "4. Rule-based systems",
									"patching_rect": [
										12.0,
										900.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										700.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-82"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A rule makes the pattern; a signal or picture steers it.",
									"patching_rect": [
										12.0,
										930.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										721.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-83"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Automata as modulation",
									"patching_rect": [
										12.0,
										960.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										746.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_ca_mod\nf_rulerow",
									"varname": "demo_ca_mod",
									"id": "obj-84"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Rule Row history displaces one picture and masks another",
									"patching_rect": [
										182.0,
										960.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										746.0,
										376.0,
										20.0
									],
									"hint": "f_demo_ca_mod\nf_rulerow",
									"id": "obj-85"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_ca_mod\nf_rulerow",
									"varname": "rundemo_ca_mod",
									"patching_rect": [
										700.0,
										960.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										746.0,
										546.0,
										22.0
									],
									"id": "obj-86"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										960.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_ca_mod.maxpat",
									"id": "obj-87"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Grid automata and fields",
									"patching_rect": [
										12.0,
										990.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										770.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_ca_field\nf_ca",
									"varname": "demo_ca_field",
									"id": "obj-88"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A picture biases Ising cells; they switch two pictures",
									"patching_rect": [
										182.0,
										990.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										770.0,
										376.0,
										20.0
									],
									"hint": "f_demo_ca_field\nf_ca",
									"id": "obj-89"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_ca_field\nf_ca",
									"varname": "rundemo_ca_field",
									"patching_rect": [
										700.0,
										990.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										770.0,
										546.0,
										22.0
									],
									"id": "obj-90"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										990.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_ca_field.maxpat",
									"id": "obj-91"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Reaction-diffusion maps",
									"patching_rect": [
										12.0,
										1020.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										794.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_gs_map\nf_gs, f_vf_warp",
									"varname": "demo_gs_map",
									"id": "obj-92"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A picture sets feed and kill; the slope warps a grid",
									"patching_rect": [
										182.0,
										1020.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										794.0,
										376.0,
										20.0
									],
									"hint": "f_demo_gs_map\nf_gs, f_vf_warp",
									"id": "obj-93"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_gs_map\nf_gs, f_vf_warp",
									"varname": "rundemo_gs_map",
									"patching_rect": [
										700.0,
										1020.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										794.0,
										546.0,
										22.0
									],
									"id": "obj-94"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1020.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_gs_map.maxpat",
									"id": "obj-95"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Growth guided by light",
									"patching_rect": [
										12.0,
										1050.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										818.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_tree\nf_branch, f_vf_advect",
									"varname": "demo_tree",
									"id": "obj-96"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Branches follow moving light and carry color along",
									"patching_rect": [
										182.0,
										1050.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										818.0,
										376.0,
										20.0
									],
									"hint": "f_demo_tree\nf_branch, f_vf_advect",
									"id": "obj-97"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_tree\nf_branch, f_vf_advect",
									"varname": "rundemo_tree",
									"patching_rect": [
										700.0,
										1050.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										818.0,
										546.0,
										22.0
									],
									"id": "obj-98"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1050.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_tree.maxpat",
									"id": "obj-99"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Cracks as a force field",
									"patching_rect": [
										12.0,
										1080.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										842.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_crack_force\nf_crack, f_vf_warp, f_vf_advect",
									"varname": "demo_crack_force",
									"id": "obj-100"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Cracks push and drag a picture and flash as they open",
									"patching_rect": [
										182.0,
										1080.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										182.0,
										842.0,
										376.0,
										20.0
									],
									"hint": "f_demo_crack_force\nf_crack, f_vf_warp, f_vf_advect",
									"id": "obj-101"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_crack_force\nf_crack, f_vf_warp, f_vf_advect",
									"varname": "rundemo_crack_force",
									"patching_rect": [
										700.0,
										1080.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										12.0,
										842.0,
										546.0,
										22.0
									],
									"id": "obj-102"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1080.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_crack_force.maxpat",
									"id": "obj-103"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "5. Modulation",
									"patching_rect": [
										568.0,
										1110.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										52.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-104"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "One moving source drives several things.",
									"patching_rect": [
										568.0,
										1140.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										73.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-105"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Shared modulation sources",
									"patching_rect": [
										568.0,
										1170.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										98.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_shared_mod\nf_vf_advect, f_vf_vortex, f_ngon",
									"varname": "demo_shared_mod",
									"id": "obj-106"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "One slow signal moves all three stages of a feedback chain",
									"patching_rect": [
										738.0,
										1170.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										98.0,
										376.0,
										20.0
									],
									"hint": "f_demo_shared_mod\nf_vf_advect, f_vf_vortex, f_ngon",
									"id": "obj-107"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_shared_mod\nf_vf_advect, f_vf_vortex, f_ngon",
									"varname": "rundemo_shared_mod",
									"patching_rect": [
										700.0,
										1170.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										98.0,
										546.0,
										22.0
									],
									"id": "obj-108"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1170.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_shared_mod.maxpat",
									"id": "obj-109"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Chaotic modulation",
									"patching_rect": [
										568.0,
										1200.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										122.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_chaos_mod\nf_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor",
									"varname": "demo_chaos_mod",
									"id": "obj-110"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A double pendulum's four values drive zoom, warp and color",
									"patching_rect": [
										738.0,
										1200.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										122.0,
										376.0,
										20.0
									],
									"hint": "f_demo_chaos_mod\nf_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor",
									"id": "obj-111"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_chaos_mod\nf_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor",
									"varname": "rundemo_chaos_mod",
									"patching_rect": [
										700.0,
										1200.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										122.0,
										546.0,
										22.0
									],
									"id": "obj-112"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1200.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_chaos_mod.maxpat",
									"id": "obj-113"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Coupled-oscillator triggers",
									"patching_rect": [
										568.0,
										1230.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										146.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_osc_trig\nf_firefly, f_wave_field, f_gs, f_branch, f_vf_warp",
									"varname": "demo_osc_trig",
									"id": "obj-114"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Eight clocks strike a wave field and restart two systems",
									"patching_rect": [
										738.0,
										1230.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										146.0,
										376.0,
										20.0
									],
									"hint": "f_demo_osc_trig\nf_firefly, f_wave_field, f_gs, f_branch, f_vf_warp",
									"id": "obj-115"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_osc_trig\nf_firefly, f_wave_field, f_gs, f_branch, f_vf_warp",
									"varname": "rundemo_osc_trig",
									"patching_rect": [
										700.0,
										1230.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										146.0,
										546.0,
										22.0
									],
									"id": "obj-116"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1230.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_osc_trig.maxpat",
									"id": "obj-117"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Simulations as sources",
									"patching_rect": [
										568.0,
										1260.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										170.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_sim_source\nf_wave_field, f_vf_warp, f_blend",
									"varname": "demo_sim_source",
									"id": "obj-118"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A wave field's height shades a picture, its slope bends it",
									"patching_rect": [
										738.0,
										1260.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										170.0,
										376.0,
										20.0
									],
									"hint": "f_demo_sim_source\nf_wave_field, f_vf_warp, f_blend",
									"id": "obj-119"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_sim_source\nf_wave_field, f_vf_warp, f_blend",
									"varname": "rundemo_sim_source",
									"patching_rect": [
										700.0,
										1260.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										170.0,
										546.0,
										22.0
									],
									"id": "obj-120"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1260.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_sim_source.maxpat",
									"id": "obj-121"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Autonomous patches",
									"patching_rect": [
										568.0,
										1290.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										194.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_autonomous\nf_firefly, f_pendulum_lfo, f_gs, f_vf_vortex, f_vf_advect, f_tf_tensormap, f_tf_hatch",
									"varname": "demo_autonomous",
									"id": "obj-122"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A chain from chapters 1 to 4, run by clocks and a pendulum",
									"patching_rect": [
										738.0,
										1290.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										194.0,
										376.0,
										20.0
									],
									"hint": "f_demo_autonomous\nf_firefly, f_pendulum_lfo, f_gs, f_vf_vortex, f_vf_advect, f_tf_tensormap, f_tf_hatch",
									"id": "obj-123"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_autonomous\nf_firefly, f_pendulum_lfo, f_gs, f_vf_vortex, f_vf_advect, f_tf_tensormap, f_tf_hatch",
									"varname": "rundemo_autonomous",
									"patching_rect": [
										700.0,
										1290.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										194.0,
										546.0,
										22.0
									],
									"id": "obj-124"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1290.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_autonomous.maxpat",
									"id": "obj-125"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "6. Coordinate transforms",
									"patching_rect": [
										568.0,
										1320.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										226.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-126"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Change where each pixel samples.",
									"patching_rect": [
										568.0,
										1350.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										247.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-127"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "UV coordinates and polar",
									"patching_rect": [
										568.0,
										1380.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										272.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_uv_what\nf_droste",
									"varname": "demo_uv_what",
									"id": "obj-128"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Where each pixel samples, and reading that as polar",
									"patching_rect": [
										738.0,
										1380.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										272.0,
										376.0,
										20.0
									],
									"hint": "f_demo_uv_what\nf_droste",
									"id": "obj-129"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_uv_what\nf_droste",
									"varname": "rundemo_uv_what",
									"patching_rect": [
										700.0,
										1380.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										272.0,
										546.0,
										22.0
									],
									"id": "obj-130"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1380.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_uv_what.maxpat",
									"id": "obj-131"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Recursive and conformal maps",
									"patching_rect": [
										568.0,
										1410.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										296.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_zoom\nf_droste, f_poincare, f_mobius",
									"varname": "demo_zoom",
									"id": "obj-132"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A spiral and a tiling, bent before or after they repeat",
									"patching_rect": [
										738.0,
										1410.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										296.0,
										376.0,
										20.0
									],
									"hint": "f_demo_zoom\nf_droste, f_poincare, f_mobius",
									"id": "obj-133"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_zoom\nf_droste, f_poincare, f_mobius",
									"varname": "rundemo_zoom",
									"patching_rect": [
										700.0,
										1410.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										296.0,
										546.0,
										22.0
									],
									"id": "obj-134"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1410.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_zoom.maxpat",
									"id": "obj-135"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Lens and dome projection",
									"patching_rect": [
										568.0,
										1440.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										320.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_lens\nf_channel_grader, f_ngon, f_lens, f_stereo",
									"varname": "demo_lens",
									"id": "obj-136"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Fold with mirrors, bend with a lens, project on a sphere",
									"patching_rect": [
										738.0,
										1440.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										320.0,
										376.0,
										20.0
									],
									"hint": "f_demo_lens\nf_channel_grader, f_ngon, f_lens, f_stereo",
									"id": "obj-137"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_lens\nf_channel_grader, f_ngon, f_lens, f_stereo",
									"varname": "rundemo_lens",
									"patching_rect": [
										700.0,
										1440.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										320.0,
										546.0,
										22.0
									],
									"id": "obj-138"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1440.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_lens.maxpat",
									"id": "obj-139"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "7. Image processing",
									"patching_rect": [
										568.0,
										1470.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										352.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-140"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Separate, delay, mix and print color and detail.",
									"patching_rect": [
										568.0,
										1500.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										373.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-141"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Selective color and tone",
									"patching_rect": [
										568.0,
										1530.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										398.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_selective\nf_hue_processor, f_luma_processor, f_tone_curve",
									"varname": "demo_selective",
									"id": "obj-142"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Select by brightness, then by hue, then by tone",
									"patching_rect": [
										738.0,
										1530.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										398.0,
										376.0,
										20.0
									],
									"hint": "f_demo_selective\nf_hue_processor, f_luma_processor, f_tone_curve",
									"id": "obj-143"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_selective\nf_hue_processor, f_luma_processor, f_tone_curve",
									"varname": "rundemo_selective",
									"patching_rect": [
										700.0,
										1530.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										398.0,
										546.0,
										22.0
									],
									"id": "obj-144"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1530.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_selective.maxpat",
									"id": "obj-145"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Frequency-band processing",
									"patching_rect": [
										568.0,
										1560.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										422.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_bands\nf_crossover, f_halftone, f_blend",
									"varname": "demo_bands",
									"id": "obj-146"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Screen the broad shapes and keep the fine detail sharp",
									"patching_rect": [
										738.0,
										1560.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										422.0,
										376.0,
										20.0
									],
									"hint": "f_demo_bands\nf_crossover, f_halftone, f_blend",
									"id": "obj-147"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_bands\nf_crossover, f_halftone, f_blend",
									"varname": "rundemo_bands",
									"patching_rect": [
										700.0,
										1560.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										422.0,
										546.0,
										22.0
									],
									"id": "obj-148"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1560.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_bands.maxpat",
									"id": "obj-149"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Per-pixel time delay",
									"patching_rect": [
										568.0,
										1590.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										446.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_echoes\nf_fn, f_timemap",
									"varname": "demo_echoes",
									"id": "obj-150"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A second picture chooses how old each pixel is",
									"patching_rect": [
										738.0,
										1590.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										446.0,
										376.0,
										20.0
									],
									"hint": "f_demo_echoes\nf_fn, f_timemap",
									"id": "obj-151"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_echoes\nf_fn, f_timemap",
									"varname": "rundemo_echoes",
									"patching_rect": [
										700.0,
										1590.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										446.0,
										546.0,
										22.0
									],
									"id": "obj-152"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1590.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_echoes.maxpat",
									"id": "obj-153"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Scanline displacement",
									"patching_rect": [
										568.0,
										1620.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										470.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_sync\nf_slip, f_blend",
									"varname": "demo_sync",
									"id": "obj-154"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Slide the rows, then light the ones that moved",
									"patching_rect": [
										738.0,
										1620.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										470.0,
										376.0,
										20.0
									],
									"hint": "f_demo_sync\nf_slip, f_blend",
									"id": "obj-155"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_sync\nf_slip, f_blend",
									"varname": "rundemo_sync",
									"patching_rect": [
										700.0,
										1620.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										470.0,
										546.0,
										22.0
									],
									"id": "obj-156"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1620.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_sync.maxpat",
									"id": "obj-157"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Routing and compositing",
									"patching_rect": [
										568.0,
										1650.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										494.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_route\nf_texrouter, f_splitscreen, f_blend",
									"varname": "demo_route",
									"id": "obj-158"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Switch four pictures, then wedge and blend them",
									"patching_rect": [
										738.0,
										1650.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										494.0,
										376.0,
										20.0
									],
									"hint": "f_demo_route\nf_texrouter, f_splitscreen, f_blend",
									"id": "obj-159"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_route\nf_texrouter, f_splitscreen, f_blend",
									"varname": "rundemo_route",
									"patching_rect": [
										700.0,
										1650.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										494.0,
										546.0,
										22.0
									],
									"id": "obj-160"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1650.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_route.maxpat",
									"id": "obj-161"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Convolution and phase swap",
									"patching_rect": [
										568.0,
										1680.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										518.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_transplant\nf_convolve, f_phasemag",
									"varname": "demo_transplant",
									"id": "obj-162"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Stamp a shape on every dot; swap two pictures' phase",
									"patching_rect": [
										738.0,
										1680.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										518.0,
										376.0,
										20.0
									],
									"hint": "f_demo_transplant\nf_convolve, f_phasemag",
									"id": "obj-163"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_transplant\nf_convolve, f_phasemag",
									"varname": "rundemo_transplant",
									"patching_rect": [
										700.0,
										1680.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										518.0,
										546.0,
										22.0
									],
									"id": "obj-164"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1680.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_transplant.maxpat",
									"id": "obj-165"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Color separation and print",
									"patching_rect": [
										568.0,
										1710.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										542.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_press\nf_separate, f_halftone, f_engrave",
									"varname": "demo_press",
									"id": "obj-166"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Split into three inks, screen them, engrave one",
									"patching_rect": [
										738.0,
										1710.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										542.0,
										376.0,
										20.0
									],
									"hint": "f_demo_press\nf_separate, f_halftone, f_engrave",
									"id": "obj-167"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_press\nf_separate, f_halftone, f_engrave",
									"varname": "rundemo_press",
									"patching_rect": [
										700.0,
										1710.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										542.0,
										546.0,
										22.0
									],
									"id": "obj-168"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1710.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_press.maxpat",
									"id": "obj-169"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "8. Sound",
									"patching_rect": [
										568.0,
										1740.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										574.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-170"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Pictures and circuits you can hear.",
									"patching_rect": [
										568.0,
										1770.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										595.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-171"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Image as waveform",
									"patching_rect": [
										568.0,
										1800.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										620.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_stylus\nf_stylus, f_ngon",
									"varname": "demo_stylus",
									"id": "obj-172"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Repeats in a picture set the harmonics of its sound",
									"patching_rect": [
										738.0,
										1800.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										620.0,
										376.0,
										20.0
									],
									"hint": "f_demo_stylus\nf_stylus, f_ngon",
									"id": "obj-173"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_stylus\nf_stylus, f_ngon",
									"varname": "rundemo_stylus",
									"patching_rect": [
										700.0,
										1800.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										620.0,
										546.0,
										22.0
									],
									"id": "obj-174"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1800.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_stylus.maxpat",
									"id": "obj-175"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Chaotic circuits as audio",
									"patching_rect": [
										568.0,
										1830.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										644.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_attractor\nf_attractor",
									"varname": "demo_attractor",
									"id": "obj-176"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A circuit makes sound and figure; a picture pushes it",
									"patching_rect": [
										738.0,
										1830.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										644.0,
										376.0,
										20.0
									],
									"hint": "f_demo_attractor\nf_attractor",
									"id": "obj-177"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_attractor\nf_attractor",
									"varname": "rundemo_attractor",
									"patching_rect": [
										700.0,
										1830.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										644.0,
										546.0,
										22.0
									],
									"id": "obj-178"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1830.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_attractor.maxpat",
									"id": "obj-179"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Chladni figures",
									"patching_rect": [
										568.0,
										1860.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										668.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_sand\nf_chladni, f_particles",
									"varname": "demo_sand",
									"id": "obj-180"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "One note, heard as a tone and seen as sand",
									"patching_rect": [
										738.0,
										1860.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										668.0,
										376.0,
										20.0
									],
									"hint": "f_demo_sand\nf_chladni, f_particles",
									"id": "obj-181"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_sand\nf_chladni, f_particles",
									"varname": "rundemo_sand",
									"patching_rect": [
										700.0,
										1860.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										668.0,
										546.0,
										22.0
									],
									"id": "obj-182"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1860.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_sand.maxpat",
									"id": "obj-183"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 13.0,
									"text": "Examples",
									"patching_rect": [
										568.0,
										1890.0,
										300.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										700.0,
										300.0,
										22.0
									],
									"fontface": 1,
									"id": "obj-184"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Patches to open and take apart, in any order.",
									"patching_rect": [
										568.0,
										1920.0,
										546.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										721.0,
										546.0,
										20.0
									],
									"fontface": 2,
									"id": "obj-185"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Shaken dish",
									"patching_rect": [
										568.0,
										1950.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										746.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_dish\nf_faraday, f_caustic",
									"varname": "demo_dish",
									"id": "obj-186"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Pitch changes a lattice of focused light",
									"patching_rect": [
										738.0,
										1950.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										746.0,
										376.0,
										20.0
									],
									"hint": "f_demo_dish\nf_faraday, f_caustic",
									"id": "obj-187"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_dish\nf_faraday, f_caustic",
									"varname": "rundemo_dish",
									"patching_rect": [
										700.0,
										1950.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										746.0,
										546.0,
										22.0
									],
									"id": "obj-188"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1950.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_dish.maxpat",
									"id": "obj-189"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Order into chaos",
									"patching_rect": [
										568.0,
										1980.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										770.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_pendulums\nf_pendulum_field, f_timemap",
									"varname": "demo_pendulums",
									"id": "obj-190"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Thousands of pendulums drift into chaos",
									"patching_rect": [
										738.0,
										1980.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										770.0,
										376.0,
										20.0
									],
									"hint": "f_demo_pendulums\nf_pendulum_field, f_timemap",
									"id": "obj-191"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_pendulums\nf_pendulum_field, f_timemap",
									"varname": "rundemo_pendulums",
									"patching_rect": [
										700.0,
										1980.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										770.0,
										546.0,
										22.0
									],
									"id": "obj-192"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										1980.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_pendulums.maxpat",
									"id": "obj-193"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Waves and rivals",
									"patching_rect": [
										568.0,
										2010.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										794.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_waves\nf_wave_field, f_wavetable, f_rivalry",
									"varname": "demo_waves",
									"id": "obj-194"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Ripples bend stripes, then two pictures compete",
									"patching_rect": [
										738.0,
										2010.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										794.0,
										376.0,
										20.0
									],
									"hint": "f_demo_waves\nf_wave_field, f_wavetable, f_rivalry",
									"id": "obj-195"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_waves\nf_wave_field, f_wavetable, f_rivalry",
									"varname": "rundemo_waves",
									"patching_rect": [
										700.0,
										2010.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										794.0,
										546.0,
										22.0
									],
									"id": "obj-196"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2010.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_waves.maxpat",
									"id": "obj-197"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Clocks that find a rhythm",
									"patching_rect": [
										568.0,
										2040.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										818.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_firefly\nf_firefly, f_wave_field",
									"varname": "demo_firefly",
									"id": "obj-198"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Eight clocks nudge each other and drop ripples",
									"patching_rect": [
										738.0,
										2040.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										818.0,
										376.0,
										20.0
									],
									"hint": "f_demo_firefly\nf_firefly, f_wave_field",
									"id": "obj-199"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_firefly\nf_firefly, f_wave_field",
									"varname": "rundemo_firefly",
									"patching_rect": [
										700.0,
										2040.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										818.0,
										546.0,
										22.0
									],
									"id": "obj-200"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2040.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_firefly.maxpat",
									"id": "obj-201"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "One pendulum, many knobs",
									"patching_rect": [
										568.0,
										2070.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										842.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_modulate\nf_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor, f_util_matrix_2, f_util_vary",
									"varname": "demo_modulate",
									"id": "obj-202"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A chaotic pendulum plays several controls",
									"patching_rect": [
										738.0,
										2070.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										842.0,
										376.0,
										20.0
									],
									"hint": "f_demo_modulate\nf_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor, f_util_matrix_2, f_util_vary",
									"id": "obj-203"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_modulate\nf_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor, f_util_matrix_2, f_util_vary",
									"varname": "rundemo_modulate",
									"patching_rect": [
										700.0,
										2070.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										842.0,
										546.0,
										22.0
									],
									"id": "obj-204"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2070.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_modulate.maxpat",
									"id": "obj-205"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Rain on glass",
									"patching_rect": [
										568.0,
										2100.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										866.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_rain\nf_rain, f_vf_warp",
									"varname": "demo_rain",
									"id": "obj-206"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Drops run and bend the picture behind",
									"patching_rect": [
										738.0,
										2100.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										866.0,
										376.0,
										20.0
									],
									"hint": "f_demo_rain\nf_rain, f_vf_warp",
									"id": "obj-207"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_rain\nf_rain, f_vf_warp",
									"varname": "rundemo_rain",
									"patching_rect": [
										700.0,
										2100.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										866.0,
										546.0,
										22.0
									],
									"id": "obj-208"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2100.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_rain.maxpat",
									"id": "obj-209"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Laid and woven",
									"patching_rect": [
										568.0,
										2130.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										890.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_woven\nf_masonry, f_vf_flow, f_vf_warp, f_weave, f_vf_potential, f_vf_vortex_multi, f_grain, f_stipple",
									"varname": "demo_woven",
									"id": "obj-210"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Bricks, threads, grain and dots",
									"patching_rect": [
										738.0,
										2130.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										890.0,
										376.0,
										20.0
									],
									"hint": "f_demo_woven\nf_masonry, f_vf_flow, f_vf_warp, f_weave, f_vf_potential, f_vf_vortex_multi, f_grain, f_stipple",
									"id": "obj-211"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_woven\nf_masonry, f_vf_flow, f_vf_warp, f_weave, f_vf_potential, f_vf_vortex_multi, f_grain, f_stipple",
									"varname": "rundemo_woven",
									"patching_rect": [
										700.0,
										2130.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										890.0,
										546.0,
										22.0
									],
									"id": "obj-212"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2130.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_woven.maxpat",
									"id": "obj-213"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Crowded marks",
									"patching_rect": [
										568.0,
										2160.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										914.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_crowd\nf_vf_vortex, f_jam, f_vf_seeds",
									"varname": "demo_crowd",
									"id": "obj-214"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Discs jam and slip, each carrying a mark",
									"patching_rect": [
										738.0,
										2160.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										914.0,
										376.0,
										20.0
									],
									"hint": "f_demo_crowd\nf_vf_vortex, f_jam, f_vf_seeds",
									"id": "obj-215"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_crowd\nf_vf_vortex, f_jam, f_vf_seeds",
									"varname": "rundemo_crowd",
									"patching_rect": [
										700.0,
										2160.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										914.0,
										546.0,
										22.0
									],
									"id": "obj-216"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2160.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_crowd.maxpat",
									"id": "obj-217"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Streaks and echoes",
									"patching_rect": [
										568.0,
										2190.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										938.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_whirls\nf_vf_vortex_multi, f_vf_streak, f_vf_resonate, f_vf_vorticity, f_vf_advect",
									"varname": "demo_whirls",
									"id": "obj-218"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Three ways to draw dots along three whirls",
									"patching_rect": [
										738.0,
										2190.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										938.0,
										376.0,
										20.0
									],
									"hint": "f_demo_whirls\nf_vf_vortex_multi, f_vf_streak, f_vf_resonate, f_vf_vorticity, f_vf_advect",
									"id": "obj-219"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_whirls\nf_vf_vortex_multi, f_vf_streak, f_vf_resonate, f_vf_vorticity, f_vf_advect",
									"varname": "rundemo_whirls",
									"patching_rect": [
										700.0,
										2190.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										938.0,
										546.0,
										22.0
									],
									"id": "obj-220"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2190.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_whirls.maxpat",
									"id": "obj-221"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "What is a tensor field?",
									"patching_rect": [
										568.0,
										2220.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										962.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_tensor_what\nf_tf_author, f_tf_glyph, f_tf_hatch",
									"varname": "demo_tensor_what",
									"id": "obj-222"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A line with no head at every pixel",
									"patching_rect": [
										738.0,
										2220.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										962.0,
										376.0,
										20.0
									],
									"hint": "f_demo_tensor_what\nf_tf_author, f_tf_glyph, f_tf_hatch",
									"id": "obj-223"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_tensor_what\nf_tf_author, f_tf_glyph, f_tf_hatch",
									"varname": "rundemo_tensor_what",
									"patching_rect": [
										700.0,
										2220.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										962.0,
										546.0,
										22.0
									],
									"id": "obj-224"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2220.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_tensor_what.maxpat",
									"id": "obj-225"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Strokes with any brush",
									"patching_rect": [
										568.0,
										2250.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										986.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_brush\nf_brush, f_tf_tensormap, f_tf_hatch",
									"varname": "demo_brush",
									"id": "obj-226"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A picture stamps every stroke",
									"patching_rect": [
										738.0,
										2250.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										986.0,
										376.0,
										20.0
									],
									"hint": "f_demo_brush\nf_brush, f_tf_tensormap, f_tf_hatch",
									"id": "obj-227"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_brush\nf_brush, f_tf_tensormap, f_tf_hatch",
									"varname": "rundemo_brush",
									"patching_rect": [
										700.0,
										2250.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										986.0,
										546.0,
										22.0
									],
									"id": "obj-228"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2250.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_brush.maxpat",
									"id": "obj-229"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Where flow stretches",
									"patching_rect": [
										568.0,
										2280.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1010.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_stretch\nf_vf_vortex_multi, f_tf_strain, f_tf_hatch, f_tf_tensormap, f_tf_axisflow, f_vf_advect",
									"varname": "demo_stretch",
									"id": "obj-230"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Strokes show where swirls pull a fluid apart",
									"patching_rect": [
										738.0,
										2280.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1010.0,
										376.0,
										20.0
									],
									"hint": "f_demo_stretch\nf_vf_vortex_multi, f_tf_strain, f_tf_hatch, f_tf_tensormap, f_tf_axisflow, f_vf_advect",
									"id": "obj-231"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_stretch\nf_vf_vortex_multi, f_tf_strain, f_tf_hatch, f_tf_tensormap, f_tf_axisflow, f_vf_advect",
									"varname": "rundemo_stretch",
									"patching_rect": [
										700.0,
										2280.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1010.0,
										546.0,
										22.0
									],
									"id": "obj-232"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2280.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_stretch.maxpat",
									"id": "obj-233"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Living brushwork",
									"patching_rect": [
										568.0,
										2310.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1034.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_brushwork\nf_nematic, f_tf_hatch, f_singularities",
									"varname": "demo_brushwork",
									"id": "obj-234"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Swimming defects drag the strokes around",
									"patching_rect": [
										738.0,
										2310.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1034.0,
										376.0,
										20.0
									],
									"hint": "f_demo_brushwork\nf_nematic, f_tf_hatch, f_singularities",
									"id": "obj-235"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_brushwork\nf_nematic, f_tf_hatch, f_singularities",
									"varname": "rundemo_brushwork",
									"patching_rect": [
										700.0,
										2310.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1034.0,
										546.0,
										22.0
									],
									"id": "obj-236"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2310.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_brushwork.maxpat",
									"id": "obj-237"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Settling the grain",
									"patching_rect": [
										568.0,
										2340.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1058.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_settle\nf_tf_tensormap, f_tf_glyph, f_tf_smooth, f_tf_sharpen, f_tf_aniso_blur",
									"varname": "demo_settle",
									"id": "obj-238"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Smooth, sharpen or blur along a picture's lines",
									"patching_rect": [
										738.0,
										2340.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1058.0,
										376.0,
										20.0
									],
									"hint": "f_demo_settle\nf_tf_tensormap, f_tf_glyph, f_tf_smooth, f_tf_sharpen, f_tf_aniso_blur",
									"id": "obj-239"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_settle\nf_tf_tensormap, f_tf_glyph, f_tf_smooth, f_tf_sharpen, f_tf_aniso_blur",
									"varname": "rundemo_settle",
									"patching_rect": [
										700.0,
										2340.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1058.0,
										546.0,
										22.0
									],
									"id": "obj-240"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2340.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_settle.maxpat",
									"id": "obj-241"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Soap film",
									"patching_rect": [
										568.0,
										2370.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1082.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_soap\nf_soap, f_vf_warp, f_vf_advect",
									"varname": "demo_soap",
									"id": "obj-242"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A draining film to pop and shove",
									"patching_rect": [
										738.0,
										2370.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1082.0,
										376.0,
										20.0
									],
									"hint": "f_demo_soap\nf_soap, f_vf_warp, f_vf_advect",
									"id": "obj-243"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_soap\nf_soap, f_vf_warp, f_vf_advect",
									"varname": "rundemo_soap",
									"patching_rect": [
										700.0,
										2370.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1082.0,
										546.0,
										22.0
									],
									"id": "obj-244"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2370.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_soap.maxpat",
									"id": "obj-245"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Fluids that won't mix",
									"patching_rect": [
										568.0,
										2400.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1106.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_two_fluids\nf_vf_vortex, f_vf_fluid, f_vf_ch, f_vf_advect",
									"varname": "demo_two_fluids",
									"id": "obj-246"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Two fluids curl together and never blend",
									"patching_rect": [
										738.0,
										2400.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1106.0,
										376.0,
										20.0
									],
									"hint": "f_demo_two_fluids\nf_vf_vortex, f_vf_fluid, f_vf_ch, f_vf_advect",
									"id": "obj-247"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_two_fluids\nf_vf_vortex, f_vf_fluid, f_vf_ch, f_vf_advect",
									"varname": "rundemo_two_fluids",
									"patching_rect": [
										700.0,
										2400.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1106.0,
										546.0,
										22.0
									],
									"id": "obj-248"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2400.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_two_fluids.maxpat",
									"id": "obj-249"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Fingers and plumes",
									"patching_rect": [
										568.0,
										2430.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1130.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_plumes\nf_rt",
									"varname": "demo_plumes",
									"id": "obj-250"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Heavy sinks through light, carrying color",
									"patching_rect": [
										738.0,
										2430.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1130.0,
										376.0,
										20.0
									],
									"hint": "f_demo_plumes\nf_rt",
									"id": "obj-251"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_plumes\nf_rt",
									"varname": "rundemo_plumes",
									"patching_rect": [
										700.0,
										2430.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1130.0,
										546.0,
										22.0
									],
									"id": "obj-252"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2430.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_plumes.maxpat",
									"id": "obj-253"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Wet ink",
									"patching_rect": [
										568.0,
										2460.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1154.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_ink\nf_vf_erode, f_vf_vortex",
									"varname": "demo_ink",
									"id": "obj-254"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Three pens paint on wet paper and the ink bleeds",
									"patching_rect": [
										738.0,
										2460.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1154.0,
										376.0,
										20.0
									],
									"hint": "f_demo_ink\nf_vf_erode, f_vf_vortex",
									"id": "obj-255"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_ink\nf_vf_erode, f_vf_vortex",
									"varname": "rundemo_ink",
									"patching_rect": [
										700.0,
										2460.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1154.0,
										546.0,
										22.0
									],
									"id": "obj-256"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2460.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_ink.maxpat",
									"id": "obj-257"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Patterns that grow",
									"patching_rect": [
										568.0,
										2490.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1178.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_patterns\nf_cgl, f_ks, f_gs, f_wc",
									"varname": "demo_patterns",
									"id": "obj-258"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Four local rules build shapes from noise",
									"patching_rect": [
										738.0,
										2490.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1178.0,
										376.0,
										20.0
									],
									"hint": "f_demo_patterns\nf_cgl, f_ks, f_gs, f_wc",
									"id": "obj-259"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_patterns\nf_cgl, f_ks, f_gs, f_wc",
									"varname": "rundemo_patterns",
									"patching_rect": [
										700.0,
										2490.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1178.0,
										546.0,
										22.0
									],
									"id": "obj-260"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2490.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_patterns.maxpat",
									"id": "obj-261"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "One byte, one world",
									"patching_rect": [
										568.0,
										2520.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1202.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_one_byte\nf_rulerow, f_substitution, f_bitfield",
									"varname": "demo_one_byte",
									"id": "obj-262"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "One number sets the whole pattern of a rule",
									"patching_rect": [
										738.0,
										2520.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1202.0,
										376.0,
										20.0
									],
									"hint": "f_demo_one_byte\nf_rulerow, f_substitution, f_bitfield",
									"id": "obj-263"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_one_byte\nf_rulerow, f_substitution, f_bitfield",
									"varname": "rundemo_one_byte",
									"patching_rect": [
										700.0,
										2520.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1202.0,
										546.0,
										22.0
									],
									"id": "obj-264"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2520.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_one_byte.maxpat",
									"id": "obj-265"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Avalanches and fire",
									"patching_rect": [
										568.0,
										2550.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1226.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_avalanche\nf_sandpile, f_vf_vortex, f_ca",
									"varname": "demo_avalanche",
									"id": "obj-266"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Small local rules, large events",
									"patching_rect": [
										738.0,
										2550.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1226.0,
										376.0,
										20.0
									],
									"hint": "f_demo_avalanche\nf_sandpile, f_vf_vortex, f_ca",
									"id": "obj-267"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_avalanche\nf_sandpile, f_vf_vortex, f_ca",
									"varname": "rundemo_avalanche",
									"patching_rect": [
										700.0,
										2550.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1226.0,
										546.0,
										22.0
									],
									"id": "obj-268"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2550.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_avalanche.maxpat",
									"id": "obj-269"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A line that fills the light",
									"patching_rect": [
										568.0,
										2580.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1250.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_meander\nf_meander, f_blend",
									"varname": "demo_meander",
									"id": "obj-270"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "It grows where it is bright and never crosses",
									"patching_rect": [
										738.0,
										2580.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1250.0,
										376.0,
										20.0
									],
									"hint": "f_demo_meander\nf_meander, f_blend",
									"id": "obj-271"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_meander\nf_meander, f_blend",
									"varname": "rundemo_meander",
									"patching_rect": [
										700.0,
										2580.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1250.0,
										546.0,
										22.0
									],
									"id": "obj-272"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2580.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_meander.maxpat",
									"id": "obj-273"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Compressor for light",
									"patching_rect": [
										568.0,
										2610.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1274.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_dynamics\nf_dynamics",
									"varname": "demo_dynamics",
									"id": "obj-274"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Audio dynamics on pixels: trails and cut-outs",
									"patching_rect": [
										738.0,
										2610.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1274.0,
										376.0,
										20.0
									],
									"hint": "f_demo_dynamics\nf_dynamics",
									"id": "obj-275"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_dynamics\nf_dynamics",
									"varname": "rundemo_dynamics",
									"patching_rect": [
										700.0,
										2610.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1274.0,
										546.0,
										22.0
									],
									"id": "obj-276"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2610.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_dynamics.maxpat",
									"id": "obj-277"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Hear it",
									"patching_rect": [
										568.0,
										2640.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1298.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_hear\nf_a_purr, f_a_ripple, f_a_decorrelate, f_chladni_audio",
									"varname": "demo_hear",
									"id": "obj-278"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A purr and test tones; starts silent",
									"patching_rect": [
										738.0,
										2640.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1298.0,
										376.0,
										20.0
									],
									"hint": "f_demo_hear\nf_a_purr, f_a_ripple, f_a_decorrelate, f_chladni_audio",
									"id": "obj-279"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_hear\nf_a_purr, f_a_ripple, f_a_decorrelate, f_chladni_audio",
									"varname": "rundemo_hear",
									"patching_rect": [
										700.0,
										2640.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1298.0,
										546.0,
										22.0
									],
									"id": "obj-280"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2640.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_hear.maxpat",
									"id": "obj-281"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Hidden depth",
									"patching_rect": [
										568.0,
										2670.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1322.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_hidden\nf_sirds",
									"varname": "demo_hidden",
									"id": "obj-282"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "A stereogram with shapes moving inside",
									"patching_rect": [
										738.0,
										2670.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1322.0,
										376.0,
										20.0
									],
									"hint": "f_demo_hidden\nf_sirds",
									"id": "obj-283"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_hidden\nf_sirds",
									"varname": "rundemo_hidden",
									"patching_rect": [
										700.0,
										2670.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1322.0,
										546.0,
										22.0
									],
									"id": "obj-284"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2670.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_hidden.maxpat",
									"id": "obj-285"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Cracking paint",
									"patching_rect": [
										568.0,
										2700.0,
										162.0,
										21.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1346.0,
										162.0,
										21.0
									],
									"textcolor": [
										0.58,
										0.82,
										1.0,
										1.0
									],
									"bgcolor": [
										0.11,
										0.13,
										0.16,
										1.0
									],
									"hint": "f_demo_cracks\nf_crack, f_vf_warp, f_vf_glow",
									"varname": "demo_cracks",
									"id": "obj-286"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 12.0,
									"text": "Cracks push the picture and glow as they open",
									"patching_rect": [
										738.0,
										2700.0,
										376.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										738.0,
										1346.0,
										376.0,
										20.0
									],
									"hint": "f_demo_cracks\nf_crack, f_vf_warp, f_vf_glow",
									"id": "obj-287"
								}
							},
							{
								"box": {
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
									"hint": "f_demo_cracks\nf_crack, f_vf_warp, f_vf_glow",
									"varname": "rundemo_cracks",
									"patching_rect": [
										700.0,
										2700.0,
										40.0,
										22.0
									],
									"presentation": 1,
									"presentation_rect": [
										568.0,
										1346.0,
										546.0,
										22.0
									],
									"id": "obj-288"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										760.0,
										2700.0,
										200.0,
										22.0
									],
									"text": "loadunique f_demo_cracks.maxpat",
									"id": "obj-289"
								}
							},
							{
								"box": {
									"id": "obj-290",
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
										12.0,
										10.0,
										120.0,
										24.0
									]
								}
							},
							{
								"box": {
									"id": "obj-291",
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
									"id": "obj-292",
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
										"obj-42",
										0
									],
									"destination": [
										"obj-43",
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
										"obj-64",
										0
									],
									"destination": [
										"obj-65",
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
										"obj-73",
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
										"obj-108",
										0
									],
									"destination": [
										"obj-109",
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
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-112",
										0
									],
									"destination": [
										"obj-113",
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
										"obj-1",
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
										"obj-117",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-117",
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
										"obj-125",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-125",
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
										"obj-131",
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
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-134",
										0
									],
									"destination": [
										"obj-135",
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
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-138",
										0
									],
									"destination": [
										"obj-139",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-139",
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
										"obj-144",
										0
									],
									"destination": [
										"obj-145",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-145",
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
										"obj-148",
										0
									],
									"destination": [
										"obj-149",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-149",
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
										"obj-152",
										0
									],
									"destination": [
										"obj-153",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-153",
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
										"obj-156",
										0
									],
									"destination": [
										"obj-157",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-157",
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
										"obj-160",
										0
									],
									"destination": [
										"obj-161",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-161",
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
										"obj-164",
										0
									],
									"destination": [
										"obj-165",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-165",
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
										"obj-168",
										0
									],
									"destination": [
										"obj-169",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-169",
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
										"obj-174",
										0
									],
									"destination": [
										"obj-175",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-175",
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
										"obj-178",
										0
									],
									"destination": [
										"obj-179",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-179",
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
										"obj-182",
										0
									],
									"destination": [
										"obj-183",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-183",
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
										"obj-188",
										0
									],
									"destination": [
										"obj-189",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-189",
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
										"obj-192",
										0
									],
									"destination": [
										"obj-193",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-193",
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
										"obj-196",
										0
									],
									"destination": [
										"obj-197",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-197",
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
										"obj-200",
										0
									],
									"destination": [
										"obj-201",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-201",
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
										"obj-204",
										0
									],
									"destination": [
										"obj-205",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-205",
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
										"obj-208",
										0
									],
									"destination": [
										"obj-209",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-209",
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
										"obj-212",
										0
									],
									"destination": [
										"obj-213",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-213",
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
										"obj-216",
										0
									],
									"destination": [
										"obj-217",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-217",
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
										"obj-220",
										0
									],
									"destination": [
										"obj-221",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-221",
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
										"obj-224",
										0
									],
									"destination": [
										"obj-225",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-225",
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
										"obj-228",
										0
									],
									"destination": [
										"obj-229",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-229",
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
										"obj-232",
										0
									],
									"destination": [
										"obj-233",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-233",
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
										"obj-236",
										0
									],
									"destination": [
										"obj-237",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-237",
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
										"obj-240",
										0
									],
									"destination": [
										"obj-241",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-241",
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
										"obj-244",
										0
									],
									"destination": [
										"obj-245",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-245",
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
										"obj-248",
										0
									],
									"destination": [
										"obj-249",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-249",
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
										"obj-252",
										0
									],
									"destination": [
										"obj-253",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-253",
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
										"obj-256",
										0
									],
									"destination": [
										"obj-257",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-257",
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
										"obj-260",
										0
									],
									"destination": [
										"obj-261",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-261",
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
										"obj-264",
										0
									],
									"destination": [
										"obj-265",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-265",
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
										"obj-268",
										0
									],
									"destination": [
										"obj-269",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-269",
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
										"obj-272",
										0
									],
									"destination": [
										"obj-273",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-273",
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
										"obj-276",
										0
									],
									"destination": [
										"obj-277",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-277",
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
										"obj-280",
										0
									],
									"destination": [
										"obj-281",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-281",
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
										"obj-284",
										0
									],
									"destination": [
										"obj-285",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-285",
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
										"obj-288",
										0
									],
									"destination": [
										"obj-289",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-289",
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
										"obj-290",
										0
									],
									"destination": [
										"obj-291",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-291",
										0
									],
									"destination": [
										"obj-292",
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
							1134.0,
							740.0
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
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										60.0,
										100.0,
										22.0
									],
									"text": "Growth",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										75.0,
										104.0,
										22.0
									],
									"id": "obj-2"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_branch_thumb.png",
									"hint": "f_branch  ·  ∇ out\nA tree that grows toward light and lets go; drag or cut it; tips, flow and flash drive other modules",
									"patching_rect": [
										140.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-3"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_branch  ·  ∇ out\nA tree that grows toward light and lets go; drag or cut it; tips, flow and flash drive other modules",
									"textjustification": 1,
									"text": "Branch",
									"varname": "card_f_branch",
									"patching_rect": [
										140.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-4"
								}
							},
							{
								"box": {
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
									"hint": "f_branch  ·  ∇ out\nA tree that grows toward light and lets go; drag or cut it; tips, flow and flash drive other modules",
									"varname": "open_f_branch",
									"patching_rect": [
										140.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-5"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_branch.maxhelp",
									"id": "obj-6"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_crack_thumb.png",
									"hint": "f_crack  ·  ∇ out\nA drying film that cracks and heals; two fields and a flash from its cracks drive other modules",
									"patching_rect": [
										270.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-7"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_crack  ·  ∇ out\nA drying film that cracks and heals; two fields and a flash from its cracks drive other modules",
									"textjustification": 1,
									"text": "Crack",
									"varname": "card_f_crack",
									"patching_rect": [
										270.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-8"
								}
							},
							{
								"box": {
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
									"hint": "f_crack  ·  ∇ out\nA drying film that cracks and heals; two fields and a flash from its cracks drive other modules",
									"varname": "open_f_crack",
									"patching_rect": [
										270.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-9"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_crack.maxhelp",
									"id": "obj-10"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_fn_thumb.png",
									"hint": "f_fn\nFitzHugh-Nagumo excitable medium: motion or brightness in a picture launches waves that collide and curl",
									"patching_rect": [
										400.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-11"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_fn\nFitzHugh-Nagumo excitable medium: motion or brightness in a picture launches waves that collide and curl",
									"textjustification": 1,
									"text": "FitzHugh-Nagumo",
									"varname": "card_f_fn",
									"patching_rect": [
										400.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-12"
								}
							},
							{
								"box": {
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
									"hint": "f_fn\nFitzHugh-Nagumo excitable medium: motion or brightness in a picture launches waves that collide and curl",
									"varname": "open_f_fn",
									"patching_rect": [
										400.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-13"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_fn.maxhelp",
									"id": "obj-14"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_cgl_thumb.png",
									"hint": "f_cgl  ·  ∇ out\nComplex Ginzburg-Landau generator: self-sustaining color spirals and defects, vecfield outlet",
									"patching_rect": [
										530.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-15"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_cgl  ·  ∇ out\nComplex Ginzburg-Landau generator: self-sustaining color spirals and defects, vecfield outlet",
									"textjustification": 1,
									"text": "Ginzburg-Landau",
									"varname": "card_f_cgl",
									"patching_rect": [
										530.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-16"
								}
							},
							{
								"box": {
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
									"hint": "f_cgl  ·  ∇ out\nComplex Ginzburg-Landau generator: self-sustaining color spirals and defects, vecfield outlet",
									"varname": "open_f_cgl",
									"patching_rect": [
										530.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-17"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_cgl.maxhelp",
									"id": "obj-18"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_gs_thumb.png",
									"hint": "f_gs  ·  ∇ out\nGray-Scott reaction-diffusion: gliders, mazes, worms, dividing spots and chaos, blendable",
									"patching_rect": [
										660.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-19"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_gs  ·  ∇ out\nGray-Scott reaction-diffusion: gliders, mazes, worms, dividing spots and chaos, blendable",
									"textjustification": 1,
									"text": "Gray-Scott",
									"varname": "card_f_gs",
									"patching_rect": [
										660.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-20"
								}
							},
							{
								"box": {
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
									"hint": "f_gs  ·  ∇ out\nGray-Scott reaction-diffusion: gliders, mazes, worms, dividing spots and chaos, blendable",
									"varname": "open_f_gs",
									"patching_rect": [
										660.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-21"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_gs.maxhelp",
									"id": "obj-22"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_ks_thumb.png",
									"hint": "f_ks\nKuramoto-Sivashinsky generator: a self-sustaining chaotic pattern, solved on the GPU",
									"patching_rect": [
										790.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										690.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-23"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_ks\nKuramoto-Sivashinsky generator: a self-sustaining chaotic pattern, solved on the GPU",
									"textjustification": 1,
									"text": "Kuramoto-Sivashinsky",
									"varname": "card_f_ks",
									"patching_rect": [
										790.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-24"
								}
							},
							{
								"box": {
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
									"hint": "f_ks\nKuramoto-Sivashinsky generator: a self-sustaining chaotic pattern, solved on the GPU",
									"varname": "open_f_ks",
									"patching_rect": [
										790.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-25"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										790.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_ks.maxhelp",
									"id": "obj-26"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_meander_thumb.png",
									"hint": "f_meander\nA line that grows in a picture's light and never crosses itself; its inside is a mask",
									"patching_rect": [
										920.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										802.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-27"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_meander\nA line that grows in a picture's light and never crosses itself; its inside is a mask",
									"textjustification": 1,
									"text": "Meander",
									"varname": "card_f_meander",
									"patching_rect": [
										920.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										788.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-28"
								}
							},
							{
								"box": {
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
									"hint": "f_meander\nA line that grows in a picture's light and never crosses itself; its inside is a mask",
									"varname": "open_f_meander",
									"patching_rect": [
										920.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										788.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-29"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										920.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_meander.maxhelp",
									"id": "obj-30"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_rt_thumb.png",
									"hint": "f_rt  ·  ∇ out\nRayleigh-Taylor and Saffman-Taylor fingers: a fluid or your picture curls and falls, or branches outward",
									"patching_rect": [
										1050.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										914.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-31"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_rt  ·  ∇ out\nRayleigh-Taylor and Saffman-Taylor fingers: a fluid or your picture curls and falls, or branches outward",
									"textjustification": 1,
									"text": "Rayleigh-Taylor",
									"varname": "card_f_rt",
									"patching_rect": [
										1050.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										900.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-32"
								}
							},
							{
								"box": {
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
									"hint": "f_rt  ·  ∇ out\nRayleigh-Taylor and Saffman-Taylor fingers: a fluid or your picture curls and falls, or branches outward",
									"varname": "open_f_rt",
									"patching_rect": [
										1050.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										900.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-33"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										1050.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_rt.maxhelp",
									"id": "obj-34"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_rivalry_thumb.png",
									"hint": "f_rivalry\nTwo pictures compete in patches and waves; modes: Seamless (no hard edges), Frequency (bin by bin)",
									"patching_rect": [
										1180.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										1026.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-35"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_rivalry\nTwo pictures compete in patches and waves; modes: Seamless (no hard edges), Frequency (bin by bin)",
									"textjustification": 1,
									"text": "Rivalry",
									"varname": "card_f_rivalry",
									"patching_rect": [
										1180.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										1012.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-36"
								}
							},
							{
								"box": {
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
									"hint": "f_rivalry\nTwo pictures compete in patches and waves; modes: Seamless (no hard edges), Frequency (bin by bin)",
									"varname": "open_f_rivalry",
									"patching_rect": [
										1180.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										1012.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-37"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										1180.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_rivalry.maxhelp",
									"id": "obj-38"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_wc_thumb.png",
									"hint": "f_wc\nWilson-Cowan form-constant generator: fixed 1024² solver, retinal map; a texture pulses it",
									"patching_rect": [
										140.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-39"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_wc\nWilson-Cowan form-constant generator: fixed 1024² solver, retinal map; a texture pulses it",
									"textjustification": 1,
									"text": "Wilson-Cowan",
									"varname": "card_f_wc",
									"patching_rect": [
										140.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-40"
								}
							},
							{
								"box": {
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
									"hint": "f_wc\nWilson-Cowan form-constant generator: fixed 1024² solver, retinal map; a texture pulses it",
									"varname": "open_f_wc",
									"patching_rect": [
										140.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-41"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_wc.maxhelp",
									"id": "obj-42"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										400.0,
										100.0,
										22.0
									],
									"text": "Waves & flows",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										299.0,
										104.0,
										22.0
									],
									"id": "obj-43"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_faraday_thumb.png",
									"hint": "f_faraday  ·  ∇ out\nStanding waves on a shaken liquid, played by pitch and loudness: stripes, squares, dots; slope vecfield out",
									"patching_rect": [
										140.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-44"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_faraday  ·  ∇ out\nStanding waves on a shaken liquid, played by pitch and loudness: stripes, squares, dots; slope vecfield out",
									"textjustification": 1,
									"text": "Faraday",
									"varname": "card_f_faraday",
									"patching_rect": [
										140.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-45"
								}
							},
							{
								"box": {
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
									"hint": "f_faraday  ·  ∇ out\nStanding waves on a shaken liquid, played by pitch and loudness: stripes, squares, dots; slope vecfield out",
									"varname": "open_f_faraday",
									"patching_rect": [
										140.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-46"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_faraday.maxhelp",
									"id": "obj-47"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_pendulum_field_thumb.png",
									"hint": "f_pendulum_field\nA double pendulum in every pixel: smooth angles break into chaos; coupling and sync dials",
									"patching_rect": [
										270.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-48"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_pendulum_field\nA double pendulum in every pixel: smooth angles break into chaos; coupling and sync dials",
									"textjustification": 1,
									"text": "Pendulum Field",
									"varname": "card_f_pendulum_field",
									"patching_rect": [
										270.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-49"
								}
							},
							{
								"box": {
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
									"hint": "f_pendulum_field\nA double pendulum in every pixel: smooth angles break into chaos; coupling and sync dials",
									"varname": "open_f_pendulum_field",
									"patching_rect": [
										270.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-50"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_pendulum_field.maxhelp",
									"id": "obj-51"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_soap_thumb.png",
									"hint": "f_soap  ·  ∇ in/out\nDraining soap film to pop, push, tilt and mask; color from thickness; thickness and flow vecfield out",
									"patching_rect": [
										400.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-52"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_soap  ·  ∇ in/out\nDraining soap film to pop, push, tilt and mask; color from thickness; thickness and flow vecfield out",
									"textjustification": 1,
									"text": "Soap",
									"varname": "card_f_soap",
									"patching_rect": [
										400.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-53"
								}
							},
							{
								"box": {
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
									"hint": "f_soap  ·  ∇ in/out\nDraining soap film to pop, push, tilt and mask; color from thickness; thickness and flow vecfield out",
									"varname": "open_f_soap",
									"patching_rect": [
										400.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-54"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_soap.maxhelp",
									"id": "obj-55"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_wave_field_thumb.png",
									"hint": "f_wave_field  ·  ∇ out\nSpectral wave field: held outline strike, LFO inlet, tunable dispersion; luma and gradient out",
									"patching_rect": [
										530.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-56"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_wave_field  ·  ∇ out\nSpectral wave field: held outline strike, LFO inlet, tunable dispersion; luma and gradient out",
									"textjustification": 1,
									"text": "Wave Field",
									"varname": "card_f_wave_field",
									"patching_rect": [
										530.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-57"
								}
							},
							{
								"box": {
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
									"hint": "f_wave_field  ·  ∇ out\nSpectral wave field: held outline strike, LFO inlet, tunable dispersion; luma and gradient out",
									"varname": "open_f_wave_field",
									"patching_rect": [
										530.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-58"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_wave_field.maxhelp",
									"id": "obj-59"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										570.0,
										100.0,
										22.0
									],
									"text": "Cells",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										411.0,
										104.0,
										22.0
									],
									"id": "obj-60"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_bitfield_thumb.png",
									"hint": "f_bitfield\nInteger formulas per cell (bytebeat idea), from a menu or typed; a texture can shift time",
									"patching_rect": [
										140.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-61"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_bitfield\nInteger formulas per cell (bytebeat idea), from a menu or typed; a texture can shift time",
									"textjustification": 1,
									"text": "Bitfield",
									"varname": "card_f_bitfield",
									"patching_rect": [
										140.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-62"
								}
							},
							{
								"box": {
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
									"hint": "f_bitfield\nInteger formulas per cell (bytebeat idea), from a menu or typed; a texture can shift time",
									"varname": "open_f_bitfield",
									"patching_rect": [
										140.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-63"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_bitfield.maxhelp",
									"id": "obj-64"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_ca_thumb.png",
									"hint": "f_ca\nGrid automata: Life family, Ising spins and forest fire, with a fading trail on a second outlet",
									"patching_rect": [
										270.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-65"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_ca\nGrid automata: Life family, Ising spins and forest fire, with a fading trail on a second outlet",
									"textjustification": 1,
									"text": "Cell Grid",
									"varname": "card_f_ca",
									"patching_rect": [
										270.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-66"
								}
							},
							{
								"box": {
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
									"hint": "f_ca\nGrid automata: Life family, Ising spins and forest fire, with a fading trail on a second outlet",
									"varname": "open_f_ca",
									"patching_rect": [
										270.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-67"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_ca.maxhelp",
									"id": "obj-68"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_rulerow_thumb.png",
									"hint": "f_rulerow\nOne-row automata: a rule number draws a scrolling history, rule changes stay as bands",
									"patching_rect": [
										400.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-69"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_rulerow\nOne-row automata: a rule number draws a scrolling history, rule changes stay as bands",
									"textjustification": 1,
									"text": "Rule Row",
									"varname": "card_f_rulerow",
									"patching_rect": [
										400.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-70"
								}
							},
							{
								"box": {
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
									"hint": "f_rulerow\nOne-row automata: a rule number draws a scrolling history, rule changes stay as bands",
									"varname": "open_f_rulerow",
									"patching_rect": [
										400.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-71"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_rulerow.maxhelp",
									"id": "obj-72"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_sandpile_thumb.png",
									"hint": "f_sandpile  ·  ∇ in\nSandpile avalanches; textures shape where grains fall and pile, a vecfield pushes them",
									"patching_rect": [
										530.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-73"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_sandpile  ·  ∇ in\nSandpile avalanches; textures shape where grains fall and pile, a vecfield pushes them",
									"textjustification": 1,
									"text": "Sandpile",
									"varname": "card_f_sandpile",
									"patching_rect": [
										530.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-74"
								}
							},
							{
								"box": {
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
									"hint": "f_sandpile  ·  ∇ in\nSandpile avalanches; textures shape where grains fall and pile, a vecfield pushes them",
									"varname": "open_f_sandpile",
									"patching_rect": [
										530.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-75"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_sandpile.maxhelp",
									"id": "obj-76"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_substitution_thumb.png",
									"hint": "f_substitution\nSubstitution tiles: one byte is the rule, expanding at every level and drifting",
									"patching_rect": [
										660.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-77"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_substitution\nSubstitution tiles: one byte is the rule, expanding at every level and drifting",
									"textjustification": 1,
									"text": "Substitution",
									"varname": "card_f_substitution",
									"patching_rect": [
										660.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-78"
								}
							},
							{
								"box": {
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
									"hint": "f_substitution\nSubstitution tiles: one byte is the rule, expanding at every level and drifting",
									"varname": "open_f_substitution",
									"patching_rect": [
										660.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-79"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_substitution.maxhelp",
									"id": "obj-80"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										740.0,
										100.0,
										22.0
									],
									"text": "Geometry",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										523.0,
										104.0,
										22.0
									],
									"id": "obj-81"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_chladni_thumb.png",
									"hint": "f_chladni  ·  ∇ out\nChladni plate figures (Bessel-style modes) played by note and amp, with a vecfield outlet",
									"patching_rect": [
										140.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-82"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_chladni  ·  ∇ out\nChladni plate figures (Bessel-style modes) played by note and amp, with a vecfield outlet",
									"textjustification": 1,
									"text": "Chladni",
									"varname": "card_f_chladni",
									"patching_rect": [
										140.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-83"
								}
							},
							{
								"box": {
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
									"hint": "f_chladni  ·  ∇ out\nChladni plate figures (Bessel-style modes) played by note and amp, with a vecfield outlet",
									"varname": "open_f_chladni",
									"patching_rect": [
										140.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-84"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_chladni.maxhelp",
									"id": "obj-85"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_masonry_thumb.png",
									"hint": "f_masonry\nParametric masonry texture -- courses, bond, mortar, drift, color",
									"patching_rect": [
										270.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-86"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_masonry\nParametric masonry texture -- courses, bond, mortar, drift, color",
									"textjustification": 1,
									"text": "Masonry",
									"varname": "card_f_masonry",
									"patching_rect": [
										270.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-87"
								}
							},
							{
								"box": {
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
									"hint": "f_masonry\nParametric masonry texture -- courses, bond, mortar, drift, color",
									"varname": "open_f_masonry",
									"patching_rect": [
										270.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-88"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_masonry.maxhelp",
									"id": "obj-89"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_quasi_thumb.png",
									"hint": "f_quasi  ·  ∇ out\nShepard-zoom quasicrystal generator: endless zoom, banded pattern; gradient vecfield and potential outlets",
									"patching_rect": [
										400.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-90"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_quasi  ·  ∇ out\nShepard-zoom quasicrystal generator: endless zoom, banded pattern; gradient vecfield and potential outlets",
									"textjustification": 1,
									"text": "Quasi",
									"varname": "card_f_quasi",
									"patching_rect": [
										400.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-91"
								}
							},
							{
								"box": {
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
									"hint": "f_quasi  ·  ∇ out\nShepard-zoom quasicrystal generator: endless zoom, banded pattern; gradient vecfield and potential outlets",
									"varname": "open_f_quasi",
									"patching_rect": [
										400.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-92"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_quasi.maxhelp",
									"id": "obj-93"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_wavetable_thumb.png",
									"hint": "f_wavetable\nTexture-table waveform generator: scan, blend, additive, FM/PM/PWM; Accumulate: per-pixel phase",
									"patching_rect": [
										530.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-94"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_wavetable\nTexture-table waveform generator: scan, blend, additive, FM/PM/PWM; Accumulate: per-pixel phase",
									"textjustification": 1,
									"text": "Wavetable",
									"varname": "card_f_wavetable",
									"patching_rect": [
										530.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-95"
								}
							},
							{
								"box": {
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
									"hint": "f_wavetable\nTexture-table waveform generator: scan, blend, additive, FM/PM/PWM; Accumulate: per-pixel phase",
									"varname": "open_f_wavetable",
									"patching_rect": [
										530.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-96"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_wavetable.maxhelp",
									"id": "obj-97"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_weave_thumb.png",
									"hint": "f_weave\nParametric distance-field line texture with per-line phase variation; optional across and along inlets",
									"patching_rect": [
										660.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-98"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_weave\nParametric distance-field line texture with per-line phase variation; optional across and along inlets",
									"textjustification": 1,
									"text": "Weave",
									"varname": "card_f_weave",
									"patching_rect": [
										660.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-99"
								}
							},
							{
								"box": {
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
									"hint": "f_weave\nParametric distance-field line texture with per-line phase variation; optional across and along inlets",
									"varname": "open_f_weave",
									"patching_rect": [
										660.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-100"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_weave.maxhelp",
									"id": "obj-101"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_cmap_thumb.png",
									"hint": "f_cmap\n⚠ Paused. Complex-map feedback pull (z^n + w) for live input; built and benched, look not confirmed",
									"patching_rect": [
										790.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										690.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-102"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_cmap\n⚠ Paused. Complex-map feedback pull (z^n + w) for live input; built and benched, look not confirmed",
									"textjustification": 1,
									"text": "Cmap",
									"varname": "card_f_cmap",
									"patching_rect": [
										790.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										578.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-103"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										910.0,
										100.0,
										22.0
									],
									"text": "Marks",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										635.0,
										104.0,
										22.0
									],
									"id": "obj-104"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_grain_thumb.png",
									"hint": "f_grain\nStochastic grain field with per-grain displacement and luma gating",
									"patching_rect": [
										140.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-105"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_grain\nStochastic grain field with per-grain displacement and luma gating",
									"textjustification": 1,
									"text": "Grain",
									"varname": "card_f_grain",
									"patching_rect": [
										140.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-106"
								}
							},
							{
								"box": {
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
									"hint": "f_grain\nStochastic grain field with per-grain displacement and luma gating",
									"varname": "open_f_grain",
									"patching_rect": [
										140.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-107"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_grain.maxhelp",
									"id": "obj-108"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_jam_thumb.png",
									"hint": "f_jam  ·  ∇ in\nDiscs that collide, jam and slip, pushed by a vecfield; outputs their centers for other modules",
									"patching_rect": [
										270.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-109"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_jam  ·  ∇ in\nDiscs that collide, jam and slip, pushed by a vecfield; outputs their centers for other modules",
									"textjustification": 1,
									"text": "Jam",
									"varname": "card_f_jam",
									"patching_rect": [
										270.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-110"
								}
							},
							{
								"box": {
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
									"hint": "f_jam  ·  ∇ in\nDiscs that collide, jam and slip, pushed by a vecfield; outputs their centers for other modules",
									"varname": "open_f_jam",
									"patching_rect": [
										270.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-111"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_jam.maxhelp",
									"id": "obj-112"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_particles_thumb.png",
									"hint": "f_particles  ·  ∇ in\nParticles pushed by a vecfield or a scalar's slope, drawn as density; seen live 2026-11-29",
									"patching_rect": [
										400.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-113"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_particles  ·  ∇ in\nParticles pushed by a vecfield or a scalar's slope, drawn as density; seen live 2026-11-29",
									"textjustification": 1,
									"text": "Particles",
									"varname": "card_f_particles",
									"patching_rect": [
										400.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-114"
								}
							},
							{
								"box": {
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
									"hint": "f_particles  ·  ∇ in\nParticles pushed by a vecfield or a scalar's slope, drawn as density; seen live 2026-11-29",
									"varname": "open_f_particles",
									"patching_rect": [
										400.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-115"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_particles.maxhelp",
									"id": "obj-116"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_seeds_thumb.png",
									"hint": "f_vf_seeds  ·  ∇ in\nDiscrete mark placement and orientation from a vecfield and shape tex -- Voronoi-style seeds with overlap",
									"patching_rect": [
										530.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-117"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_seeds  ·  ∇ in\nDiscrete mark placement and orientation from a vecfield and shape tex -- Voronoi-style seeds with overlap",
									"textjustification": 1,
									"text": "Seeds",
									"varname": "card_f_vf_seeds",
									"patching_rect": [
										530.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-118"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_seeds  ·  ∇ in\nDiscrete mark placement and orientation from a vecfield and shape tex -- Voronoi-style seeds with overlap",
									"varname": "open_f_vf_seeds",
									"patching_rect": [
										530.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-119"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_seeds.maxhelp",
									"id": "obj-120"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_stamp_thumb.png",
									"hint": "f_vf_stamp  ·  ∇ in/out\nGated stamp: a texture and a held press give ink and an impulse vecfield (radial, swirl or masked inlet)",
									"patching_rect": [
										660.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-121"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_stamp  ·  ∇ in/out\nGated stamp: a texture and a held press give ink and an impulse vecfield (radial, swirl or masked inlet)",
									"textjustification": 1,
									"text": "Stamp",
									"varname": "card_f_vf_stamp",
									"patching_rect": [
										660.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-122"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_stamp  ·  ∇ in/out\nGated stamp: a texture and a held press give ink and an impulse vecfield (radial, swirl or masked inlet)",
									"varname": "open_f_vf_stamp",
									"patching_rect": [
										660.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-123"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_stamp.maxhelp",
									"id": "obj-124"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_stipple_thumb.png",
									"hint": "f_stipple  ·  T in\nStipple grain, alone or from a picture; it can follow the lines of a tensor",
									"patching_rect": [
										790.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										690.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-125"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_stipple  ·  T in\nStipple grain, alone or from a picture; it can follow the lines of a tensor",
									"textjustification": 1,
									"text": "Stipple",
									"varname": "card_f_stipple",
									"patching_rect": [
										790.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-126"
								}
							},
							{
								"box": {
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
									"hint": "f_stipple  ·  T in\nStipple grain, alone or from a picture; it can follow the lines of a tensor",
									"varname": "open_f_stipple",
									"patching_rect": [
										790.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-127"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										790.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_stipple.maxhelp",
									"id": "obj-128"
								}
							},
							{
								"box": {
									"id": "obj-129",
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
										12.0,
										10.0,
										120.0,
										24.0
									]
								}
							},
							{
								"box": {
									"id": "obj-130",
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
									"id": "obj-131",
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
										"obj-63",
										0
									],
									"destination": [
										"obj-64",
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
										"obj-1",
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
										"obj-68",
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
										"obj-1",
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
										"obj-88",
										0
									],
									"destination": [
										"obj-89",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-89",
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
										"obj-92",
										0
									],
									"destination": [
										"obj-93",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-93",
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
										"obj-96",
										0
									],
									"destination": [
										"obj-97",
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
										"obj-1",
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
										"obj-101",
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
										"obj-1",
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
										"obj-111",
										0
									],
									"destination": [
										"obj-112",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-112",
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
										"obj-120",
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
										"obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-123",
										0
									],
									"destination": [
										"obj-124",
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
										"obj-1",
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
										"obj-128",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-128",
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
										"obj-129",
										0
									],
									"destination": [
										"obj-130",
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
										"obj-131",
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
							1134.0,
							740.0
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
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										60.0,
										100.0,
										22.0
									],
									"text": "∇ Make",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										75.0,
										104.0,
										22.0
									],
									"textcolor": [
										0.0,
										0.45,
										0.7,
										1.0
									],
									"id": "obj-2"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_fieldmap_thumb.png",
									"hint": "f_vf_fieldmap  ·  ∇ out\nScalar texture to vecfield via central difference gradient -- primary source: jit.gl.bfg",
									"patching_rect": [
										140.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-3"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_fieldmap  ·  ∇ out\nScalar texture to vecfield via central difference gradient -- primary source: jit.gl.bfg",
									"textjustification": 1,
									"text": "Fieldmap",
									"varname": "card_f_vf_fieldmap",
									"patching_rect": [
										140.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-4"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_fieldmap  ·  ∇ out\nScalar texture to vecfield via central difference gradient -- primary source: jit.gl.bfg",
									"varname": "open_f_vf_fieldmap",
									"patching_rect": [
										140.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-5"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_fieldmap.maxhelp",
									"id": "obj-6"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_flow_thumb.png",
									"hint": "f_vf_flow  ·  ∇ out\nTexture-driven direction field -- the red channel sets the flow angle; feeds any vecfield consumer",
									"patching_rect": [
										270.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-7"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_flow  ·  ∇ out\nTexture-driven direction field -- the red channel sets the flow angle; feeds any vecfield consumer",
									"textjustification": 1,
									"text": "Flow",
									"varname": "card_f_vf_flow",
									"patching_rect": [
										270.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-8"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_flow  ·  ∇ out\nTexture-driven direction field -- the red channel sets the flow angle; feeds any vecfield consumer",
									"varname": "open_f_vf_flow",
									"patching_rect": [
										270.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-9"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_flow.maxhelp",
									"id": "obj-10"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_lbm_thumb.png",
									"hint": "f_vf_lbm  ·  ∇ out\nLattice Boltzmann channel flow around a mask-shaped obstacle; velocity vecfield out",
									"patching_rect": [
										400.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-11"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_lbm  ·  ∇ out\nLattice Boltzmann channel flow around a mask-shaped obstacle; velocity vecfield out",
									"textjustification": 1,
									"text": "Lattice Boltzmann",
									"varname": "card_f_vf_lbm",
									"patching_rect": [
										400.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										130.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-12"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_lk_thumb.png",
									"hint": "f_vf_lk  ·  ∇ out\nLucas-Kanade optical flow from source motion -- confidence-gated, with aperture-problem fill; two outlets",
									"patching_rect": [
										530.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-13"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_lk  ·  ∇ out\nLucas-Kanade optical flow from source motion -- confidence-gated, with aperture-problem fill; two outlets",
									"textjustification": 1,
									"text": "Lucas Kanade",
									"varname": "card_f_vf_lk",
									"patching_rect": [
										530.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-14"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_lk  ·  ∇ out\nLucas-Kanade optical flow from source motion -- confidence-gated, with aperture-problem fill; two outlets",
									"varname": "open_f_vf_lk",
									"patching_rect": [
										530.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-15"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_lk.maxhelp",
									"id": "obj-16"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_repulse_thumb.png",
									"hint": "f_vf_repulse  ·  ∇ out\nTexture-driven repulsion vecfield -- 16-sample ring accumulation, luma threshold, four accumulation modes",
									"patching_rect": [
										660.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-17"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_repulse  ·  ∇ out\nTexture-driven repulsion vecfield -- 16-sample ring accumulation, luma threshold, four accumulation modes",
									"textjustification": 1,
									"text": "Repulse",
									"varname": "card_f_vf_repulse",
									"patching_rect": [
										660.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-18"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_repulse  ·  ∇ out\nTexture-driven repulsion vecfield -- 16-sample ring accumulation, luma threshold, four accumulation modes",
									"varname": "open_f_vf_repulse",
									"patching_rect": [
										660.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-19"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_repulse.maxhelp",
									"id": "obj-20"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_vortex_thumb.png",
									"hint": "f_vf_vortex  ·  ∇ out\nSingle fixed-point vortex field -- convergence, curl, position, 4 mod inlets",
									"patching_rect": [
										790.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										690.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-21"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_vortex  ·  ∇ out\nSingle fixed-point vortex field -- convergence, curl, position, 4 mod inlets",
									"textjustification": 1,
									"text": "Vortex",
									"varname": "card_f_vf_vortex",
									"patching_rect": [
										790.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-22"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_vortex  ·  ∇ out\nSingle fixed-point vortex field -- convergence, curl, position, 4 mod inlets",
									"varname": "open_f_vf_vortex",
									"patching_rect": [
										790.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-23"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										790.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_vortex.maxhelp",
									"id": "obj-24"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_vortex_multi_thumb.png",
									"hint": "f_vf_vortex_multi  ·  ∇ out\nThree-site additive vortex field -- per-site position/conv/curl, 4 global mod inlets",
									"patching_rect": [
										920.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										802.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-25"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_vortex_multi  ·  ∇ out\nThree-site additive vortex field -- per-site position/conv/curl, 4 global mod inlets",
									"textjustification": 1,
									"text": "Vortex Multi",
									"varname": "card_f_vf_vortex_multi",
									"patching_rect": [
										920.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										788.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-26"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_vortex_multi  ·  ∇ out\nThree-site additive vortex field -- per-site position/conv/curl, 4 global mod inlets",
									"varname": "open_f_vf_vortex_multi",
									"patching_rect": [
										920.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										788.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-27"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										920.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_vortex_multi.maxhelp",
									"id": "obj-28"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										230.0,
										100.0,
										22.0
									],
									"text": "∇ Change",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										187.0,
										104.0,
										22.0
									],
									"textcolor": [
										0.0,
										0.45,
										0.7,
										1.0
									],
									"id": "obj-29"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_ch_thumb.png",
									"hint": "f_vf_ch  ·  ∇ in/out\nBlends two velocity vecfields (two Fluids) via a Cahn-Hilliard phase field; blended vecfield and phase out",
									"patching_rect": [
										140.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-30"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_ch  ·  ∇ in/out\nBlends two velocity vecfields (two Fluids) via a Cahn-Hilliard phase field; blended vecfield and phase out",
									"textjustification": 1,
									"text": "Cahn-Hilliard",
									"varname": "card_f_vf_ch",
									"patching_rect": [
										140.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-31"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_ch  ·  ∇ in/out\nBlends two velocity vecfields (two Fluids) via a Cahn-Hilliard phase field; blended vecfield and phase out",
									"varname": "open_f_vf_ch",
									"patching_rect": [
										140.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-32"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_ch.maxhelp",
									"id": "obj-33"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_fluid_thumb.png",
									"hint": "f_vf_fluid  ·  ∇ in/out\nIncompressible-flow solver -- force vecfield in, evolving velocity field out; feed it to advect / warp / glow",
									"patching_rect": [
										270.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-34"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_fluid  ·  ∇ in/out\nIncompressible-flow solver -- force vecfield in, evolving velocity field out; feed it to advect / warp / glow",
									"textjustification": 1,
									"text": "Fluid",
									"varname": "card_f_vf_fluid",
									"patching_rect": [
										270.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-35"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_fluid  ·  ∇ in/out\nIncompressible-flow solver -- force vecfield in, evolving velocity field out; feed it to advect / warp / glow",
									"varname": "open_f_vf_fluid",
									"patching_rect": [
										270.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-36"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_fluid.maxhelp",
									"id": "obj-37"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_potential_thumb.png",
									"hint": "f_vf_potential  ·  ∇ in\nScalar potential-field integrator -- accumulates vecfield magnitude over time; feeds f_weave's scalar inlets",
									"patching_rect": [
										400.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-38"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_potential  ·  ∇ in\nScalar potential-field integrator -- accumulates vecfield magnitude over time; feeds f_weave's scalar inlets",
									"textjustification": 1,
									"text": "Potential",
									"varname": "card_f_vf_potential",
									"patching_rect": [
										400.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-39"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_potential  ·  ∇ in\nScalar potential-field integrator -- accumulates vecfield magnitude over time; feeds f_weave's scalar inlets",
									"varname": "open_f_vf_potential",
									"patching_rect": [
										400.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-40"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_potential.maxhelp",
									"id": "obj-41"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_split_thumb.png",
									"hint": "f_vf_split  ·  ∇ in\nSplits an f_vecfield's X/Y channels to two separate grayscale outlets, unipolar or bipolar",
									"patching_rect": [
										530.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-42"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_split  ·  ∇ in\nSplits an f_vecfield's X/Y channels to two separate grayscale outlets, unipolar or bipolar",
									"textjustification": 1,
									"text": "Split",
									"varname": "card_f_vf_split",
									"patching_rect": [
										530.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-43"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_split  ·  ∇ in\nSplits an f_vecfield's X/Y channels to two separate grayscale outlets, unipolar or bipolar",
									"varname": "open_f_vf_split",
									"patching_rect": [
										530.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-44"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_split.maxhelp",
									"id": "obj-45"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_vorticity_thumb.png",
									"hint": "f_vf_vorticity  ·  ∇ in/out\nVorticity confinement (\"curl amp\"): adds back the fine swirl a vecfield's curl implies; shows via f_vf_advect",
									"patching_rect": [
										660.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-46"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_vorticity  ·  ∇ in/out\nVorticity confinement (\"curl amp\"): adds back the fine swirl a vecfield's curl implies; shows via f_vf_advect",
									"textjustification": 1,
									"text": "Vorticity",
									"varname": "card_f_vf_vorticity",
									"patching_rect": [
										660.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-47"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_vorticity  ·  ∇ in/out\nVorticity confinement (\"curl amp\"): adds back the fine swirl a vecfield's curl implies; shows via f_vf_advect",
									"varname": "open_f_vf_vorticity",
									"patching_rect": [
										660.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-48"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_vorticity.maxhelp",
									"id": "obj-49"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										400.0,
										100.0,
										22.0
									],
									"text": "∇ Draw",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										299.0,
										104.0,
										22.0
									],
									"textcolor": [
										0.0,
										0.45,
										0.7,
										1.0
									],
									"id": "obj-50"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_advect_thumb.png",
									"hint": "f_vf_advect  ·  ∇ in/out\nTemporal fluid advection via f_vecfield -- accumulates flow across frames; decay >1.0 is excitable",
									"patching_rect": [
										140.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-51"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_advect  ·  ∇ in/out\nTemporal fluid advection via f_vecfield -- accumulates flow across frames; decay >1.0 is excitable",
									"textjustification": 1,
									"text": "Advect",
									"varname": "card_f_vf_advect",
									"patching_rect": [
										140.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-52"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_advect  ·  ∇ in/out\nTemporal fluid advection via f_vecfield -- accumulates flow across frames; decay >1.0 is excitable",
									"varname": "open_f_vf_advect",
									"patching_rect": [
										140.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-53"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_advect.maxhelp",
									"id": "obj-54"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_caustic_thumb.png",
									"hint": "f_caustic  ·  ∇ in\nOptical caustic -- GPU forward scatter forming folded sheets; composited / isolated outlets",
									"patching_rect": [
										270.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-55"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_caustic  ·  ∇ in\nOptical caustic -- GPU forward scatter forming folded sheets; composited / isolated outlets",
									"textjustification": 1,
									"text": "Caustic",
									"varname": "card_f_caustic",
									"patching_rect": [
										270.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-56"
								}
							},
							{
								"box": {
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
									"hint": "f_caustic  ·  ∇ in\nOptical caustic -- GPU forward scatter forming folded sheets; composited / isolated outlets",
									"varname": "open_f_caustic",
									"patching_rect": [
										270.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-57"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_caustic.maxhelp",
									"id": "obj-58"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_vf_chroma  ·  ∇ in\n⚠ Paused. Vecfield-driven chromatic aberration -- rainbow streak along the field; composite / isolated outlets",
									"patching_rect": [
										400.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-59"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_chroma  ·  ∇ in\n⚠ Paused. Vecfield-driven chromatic aberration -- rainbow streak along the field; composite / isolated outlets",
									"textjustification": 1,
									"text": "Chroma",
									"varname": "card_f_vf_chroma",
									"patching_rect": [
										400.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-60"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_chroma  ·  ∇ in\n⚠ Paused. Vecfield-driven chromatic aberration -- rainbow streak along the field; composite / isolated outlets",
									"varname": "open_f_vf_chroma",
									"patching_rect": [
										400.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-61"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_chroma.maxhelp",
									"id": "obj-62"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_glow_thumb.png",
									"hint": "f_vf_glow  ·  ∇ in\nBloom along a vecfield's local direction -- halos, trails, feathered edges; composite / glow-layer outlets",
									"patching_rect": [
										530.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-63"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_glow  ·  ∇ in\nBloom along a vecfield's local direction -- halos, trails, feathered edges; composite / glow-layer outlets",
									"textjustification": 1,
									"text": "Glow",
									"varname": "card_f_vf_glow",
									"patching_rect": [
										530.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-64"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_glow  ·  ∇ in\nBloom along a vecfield's local direction -- halos, trails, feathered edges; composite / glow-layer outlets",
									"varname": "open_f_vf_glow",
									"patching_rect": [
										530.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-65"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_glow.maxhelp",
									"id": "obj-66"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_prism_thumb.png",
									"hint": "f_vf_prism  ·  ∇ in/out\nVecfield-driven prism separation -- brightness-gated RGB displacement; composite, isolated, vecfield outlets",
									"patching_rect": [
										660.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-67"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_prism  ·  ∇ in/out\nVecfield-driven prism separation -- brightness-gated RGB displacement; composite, isolated, vecfield outlets",
									"textjustification": 1,
									"text": "Prism",
									"varname": "card_f_vf_prism",
									"patching_rect": [
										660.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-68"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_prism  ·  ∇ in/out\nVecfield-driven prism separation -- brightness-gated RGB displacement; composite, isolated, vecfield outlets",
									"varname": "open_f_vf_prism",
									"patching_rect": [
										660.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-69"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_prism.maxhelp",
									"id": "obj-70"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_resonate_thumb.png",
									"hint": "f_vf_resonate  ·  ∇ in\nResonant filter along a vecfield: edges shed fading ripples; composite / signed-layer outlets",
									"patching_rect": [
										790.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										690.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-71"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_resonate  ·  ∇ in\nResonant filter along a vecfield: edges shed fading ripples; composite / signed-layer outlets",
									"textjustification": 1,
									"text": "Resonate",
									"varname": "card_f_vf_resonate",
									"patching_rect": [
										790.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-72"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_resonate  ·  ∇ in\nResonant filter along a vecfield: edges shed fading ripples; composite / signed-layer outlets",
									"varname": "open_f_vf_resonate",
									"patching_rect": [
										790.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-73"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										790.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_resonate.maxhelp",
									"id": "obj-74"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_streak_thumb.png",
									"hint": "f_vf_streak  ·  ∇ in\nDirectional blur via f_vecfield -- accumulates along streamlines; composite / isolated streak outlets",
									"patching_rect": [
										920.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										802.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-75"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_streak  ·  ∇ in\nDirectional blur via f_vecfield -- accumulates along streamlines; composite / isolated streak outlets",
									"textjustification": 1,
									"text": "Streak",
									"varname": "card_f_vf_streak",
									"patching_rect": [
										920.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										788.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-76"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_streak  ·  ∇ in\nDirectional blur via f_vecfield -- accumulates along streamlines; composite / isolated streak outlets",
									"varname": "open_f_vf_streak",
									"patching_rect": [
										920.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										788.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-77"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										920.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_streak.maxhelp",
									"id": "obj-78"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_warp_thumb.png",
									"hint": "f_vf_warp  ·  ∇ in\nBends a source texture by a vecfield, one offset read per pixel -- the plainest field distortion",
									"patching_rect": [
										1050.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										914.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-79"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_warp  ·  ∇ in\nBends a source texture by a vecfield, one offset read per pixel -- the plainest field distortion",
									"textjustification": 1,
									"text": "Warp",
									"varname": "card_f_vf_warp",
									"patching_rect": [
										1050.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										900.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-80"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_warp  ·  ∇ in\nBends a source texture by a vecfield, one offset read per pixel -- the plainest field distortion",
									"varname": "open_f_vf_warp",
									"patching_rect": [
										1050.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										900.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-81"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										1050.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_warp.maxhelp",
									"id": "obj-82"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										570.0,
										100.0,
										22.0
									],
									"text": "T Make",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										411.0,
										104.0,
										22.0
									],
									"textcolor": [
										0.7,
										0.42,
										0.05,
										1.0
									],
									"id": "obj-83"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_tensormap_thumb.png",
									"hint": "f_tf_tensormap  ·  T out\nStructure tensor: raw tensor (outlet 0), packed direction/trace/coherence (outlet 1)",
									"patching_rect": [
										140.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-84"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_tensormap  ·  T out\nStructure tensor: raw tensor (outlet 0), packed direction/trace/coherence (outlet 1)",
									"textjustification": 1,
									"text": "Tensormap",
									"varname": "card_f_tf_tensormap",
									"patching_rect": [
										140.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-85"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_tensormap  ·  T out\nStructure tensor: raw tensor (outlet 0), packed direction/trace/coherence (outlet 1)",
									"varname": "open_f_tf_tensormap",
									"patching_rect": [
										140.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-86"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_tensormap.maxhelp",
									"id": "obj-87"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_strain_thumb.png",
									"hint": "f_tf_strain  ·  ∇ in · T out\nVecfield to tensor: draw where a flow stretches or squeezes; spreading and spin outlets",
									"patching_rect": [
										270.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-88"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_strain  ·  ∇ in · T out\nVecfield to tensor: draw where a flow stretches or squeezes; spreading and spin outlets",
									"textjustification": 1,
									"text": "Strain",
									"varname": "card_f_tf_strain",
									"patching_rect": [
										270.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-89"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_strain  ·  ∇ in · T out\nVecfield to tensor: draw where a flow stretches or squeezes; spreading and spin outlets",
									"varname": "open_f_tf_strain",
									"patching_rect": [
										270.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-90"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_strain.maxhelp",
									"id": "obj-91"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_author_thumb.png",
									"hint": "f_tf_author  ·  T out\nLine field set by hand, for Hatch and Glyph: an angle plus up to four draggable points that bend it",
									"patching_rect": [
										400.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-92"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_author  ·  T out\nLine field set by hand, for Hatch and Glyph: an angle plus up to four draggable points that bend it",
									"textjustification": 1,
									"text": "Author",
									"varname": "card_f_tf_author",
									"patching_rect": [
										400.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-93"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_author  ·  T out\nLine field set by hand, for Hatch and Glyph: an angle plus up to four draggable points that bend it",
									"varname": "open_f_tf_author",
									"patching_rect": [
										400.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-94"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_author.maxhelp",
									"id": "obj-95"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_nematic_thumb.png",
									"hint": "f_nematic  ·  T out\nActive-nematic demo source, no input: raw, packed and schlieren tensor-field outlets",
									"patching_rect": [
										530.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-96"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_nematic  ·  T out\nActive-nematic demo source, no input: raw, packed and schlieren tensor-field outlets",
									"textjustification": 1,
									"text": "Nematic",
									"varname": "card_f_nematic",
									"patching_rect": [
										530.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-97"
								}
							},
							{
								"box": {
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
									"hint": "f_nematic  ·  T out\nActive-nematic demo source, no input: raw, packed and schlieren tensor-field outlets",
									"varname": "open_f_nematic",
									"patching_rect": [
										530.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-98"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_nematic.maxhelp",
									"id": "obj-99"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										740.0,
										100.0,
										22.0
									],
									"text": "T Change",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										523.0,
										104.0,
										22.0
									],
									"textcolor": [
										0.7,
										0.42,
										0.05,
										1.0
									],
									"id": "obj-100"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_blend_thumb.png",
									"hint": "f_tf_blend  ·  T in/out\nBlends two line fields: fill gaps, add, borrow direction, or turn one's lines by the other's",
									"patching_rect": [
										140.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-101"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_blend  ·  T in/out\nBlends two line fields: fill gaps, add, borrow direction, or turn one's lines by the other's",
									"textjustification": 1,
									"text": "Tensor Blend",
									"varname": "card_f_tf_blend",
									"patching_rect": [
										140.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-102"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_blend  ·  T in/out\nBlends two line fields: fill gaps, add, borrow direction, or turn one's lines by the other's",
									"varname": "open_f_tf_blend",
									"patching_rect": [
										140.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-103"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_blend.maxhelp",
									"id": "obj-104"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_smooth_thumb.png",
									"hint": "f_tf_smooth  ·  T in/out\n⚠ Unverified. One-pole temporal tensor smoother (inertia) — stabilizes structure-tensor fields across frames",
									"patching_rect": [
										270.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-105"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_smooth  ·  T in/out\n⚠ Unverified. One-pole temporal tensor smoother (inertia) — stabilizes structure-tensor fields across frames",
									"textjustification": 1,
									"text": "Smooth",
									"varname": "card_f_tf_smooth",
									"patching_rect": [
										270.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-106"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_smooth  ·  T in/out\n⚠ Unverified. One-pole temporal tensor smoother (inertia) — stabilizes structure-tensor fields across frames",
									"varname": "open_f_tf_smooth",
									"patching_rect": [
										270.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-107"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_smooth.maxhelp",
									"id": "obj-108"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_sharpen_thumb.png",
									"hint": "f_tf_sharpen  ·  T in/out\n⚠ Unverified. Eigengap exaggerator/relaxer: contrast dial on anisotropy; axis untouched, trace fixed",
									"patching_rect": [
										400.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-109"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_sharpen  ·  T in/out\n⚠ Unverified. Eigengap exaggerator/relaxer: contrast dial on anisotropy; axis untouched, trace fixed",
									"textjustification": 1,
									"text": "Sharpen",
									"varname": "card_f_tf_sharpen",
									"patching_rect": [
										400.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-110"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_sharpen  ·  T in/out\n⚠ Unverified. Eigengap exaggerator/relaxer: contrast dial on anisotropy; axis untouched, trace fixed",
									"varname": "open_f_tf_sharpen",
									"patching_rect": [
										400.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-111"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_sharpen.maxhelp",
									"id": "obj-112"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_axisflow_thumb.png",
									"hint": "f_tf_axisflow  ·  T in · ∇ out\nTensor map axis to a seam-free vecfield: flow along or across image edges",
									"patching_rect": [
										530.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-113"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_axisflow  ·  T in · ∇ out\nTensor map axis to a seam-free vecfield: flow along or across image edges",
									"textjustification": 1,
									"text": "Axis Flow",
									"varname": "card_f_tf_axisflow",
									"patching_rect": [
										530.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-114"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_axisflow  ·  T in · ∇ out\nTensor map axis to a seam-free vecfield: flow along or across image edges",
									"varname": "open_f_tf_axisflow",
									"patching_rect": [
										530.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-115"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_axisflow.maxhelp",
									"id": "obj-116"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										910.0,
										100.0,
										22.0
									],
									"text": "T Draw",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										635.0,
										104.0,
										22.0
									],
									"textcolor": [
										0.7,
										0.42,
										0.05,
										1.0
									],
									"id": "obj-117"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_aniso_blur_thumb.png",
									"hint": "f_tf_aniso_blur  ·  T in\n⚠ Unverified. Structure-aligned smoother: blurs along the tensor axis, isotropic fallback where no direction",
									"patching_rect": [
										140.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-118"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_aniso_blur  ·  T in\n⚠ Unverified. Structure-aligned smoother: blurs along the tensor axis, isotropic fallback where no direction",
									"textjustification": 1,
									"text": "Aniso Blur",
									"varname": "card_f_tf_aniso_blur",
									"patching_rect": [
										140.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-119"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_aniso_blur  ·  T in\n⚠ Unverified. Structure-aligned smoother: blurs along the tensor axis, isotropic fallback where no direction",
									"varname": "open_f_tf_aniso_blur",
									"patching_rect": [
										140.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-120"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_aniso_blur.maxhelp",
									"id": "obj-121"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_glyph_thumb.png",
									"hint": "f_tf_glyph  ·  T in\n⚠ Unverified. Tensor glyph view: one oriented ellipse per cell from the raw tensor (also the debug tool)",
									"patching_rect": [
										270.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-122"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_glyph  ·  T in\n⚠ Unverified. Tensor glyph view: one oriented ellipse per cell from the raw tensor (also the debug tool)",
									"textjustification": 1,
									"text": "Glyph",
									"varname": "card_f_tf_glyph",
									"patching_rect": [
										270.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-123"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_glyph  ·  T in\n⚠ Unverified. Tensor glyph view: one oriented ellipse per cell from the raw tensor (also the debug tool)",
									"varname": "open_f_tf_glyph",
									"patching_rect": [
										270.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-124"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_glyph.maxhelp",
									"id": "obj-125"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tf_hatch_thumb.png",
									"hint": "f_tf_hatch  ·  T in\nDraws a tensor field: hatch strokes, or unbroken lines that grow along its axis",
									"patching_rect": [
										400.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-126"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tf_hatch  ·  T in\nDraws a tensor field: hatch strokes, or unbroken lines that grow along its axis",
									"textjustification": 1,
									"text": "Hatch",
									"varname": "card_f_tf_hatch",
									"patching_rect": [
										400.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-127"
								}
							},
							{
								"box": {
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
									"hint": "f_tf_hatch  ·  T in\nDraws a tensor field: hatch strokes, or unbroken lines that grow along its axis",
									"varname": "open_f_tf_hatch",
									"patching_rect": [
										400.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-128"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tf_hatch.maxhelp",
									"id": "obj-129"
								}
							},
							{
								"box": {
									"id": "obj-130",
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
										12.0,
										10.0,
										120.0,
										24.0
									]
								}
							},
							{
								"box": {
									"id": "obj-131",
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
									"id": "obj-132",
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
										"obj-70",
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
										"obj-1",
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
										"obj-77",
										0
									],
									"destination": [
										"obj-78",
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
										"obj-1",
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
										"obj-103",
										0
									],
									"destination": [
										"obj-104",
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
										"obj-1",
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
										"obj-111",
										0
									],
									"destination": [
										"obj-112",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-112",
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
										"obj-125",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-125",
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
										"obj-128",
										0
									],
									"destination": [
										"obj-129",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-129",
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
										"obj-131",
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
							1134.0,
							740.0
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
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										60.0,
										100.0,
										22.0
									],
									"text": "Warp",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										75.0,
										104.0,
										22.0
									],
									"id": "obj-2"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_droste_thumb.png",
									"hint": "f_droste\nLog-polar spiral transform -- Droste / Escher-style recursive zoom",
									"patching_rect": [
										140.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-3"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_droste\nLog-polar spiral transform -- Droste / Escher-style recursive zoom",
									"textjustification": 1,
									"text": "Droste",
									"varname": "card_f_droste",
									"patching_rect": [
										140.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-4"
								}
							},
							{
								"box": {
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
									"hint": "f_droste\nLog-polar spiral transform -- Droste / Escher-style recursive zoom",
									"varname": "open_f_droste",
									"patching_rect": [
										140.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-5"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_droste.maxhelp",
									"id": "obj-6"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_lens_thumb.png",
									"hint": "f_lens\nFilmic lens -- aberration, distortion, transmission, ghost images, halation, spatial modulation",
									"patching_rect": [
										270.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-7"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_lens\nFilmic lens -- aberration, distortion, transmission, ghost images, halation, spatial modulation",
									"textjustification": 1,
									"text": "Lens",
									"varname": "card_f_lens",
									"patching_rect": [
										270.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-8"
								}
							},
							{
								"box": {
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
									"hint": "f_lens\nFilmic lens -- aberration, distortion, transmission, ghost images, halation, spatial modulation",
									"varname": "open_f_lens",
									"patching_rect": [
										270.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-9"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_lens.maxhelp",
									"id": "obj-10"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_mobius_thumb.png",
									"hint": "f_mobius\nMobius transformation UV-space processor",
									"patching_rect": [
										400.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-11"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_mobius\nMobius transformation UV-space processor",
									"textjustification": 1,
									"text": "Mobius",
									"varname": "card_f_mobius",
									"patching_rect": [
										400.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-12"
								}
							},
							{
								"box": {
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
									"hint": "f_mobius\nMobius transformation UV-space processor",
									"varname": "open_f_mobius",
									"patching_rect": [
										400.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-13"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_mobius.maxhelp",
									"id": "obj-14"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_ngon_thumb.png",
									"hint": "f_ngon\nKaleidoscope fold of the input into a regular polygon, with live mirror count, rotation and scale",
									"patching_rect": [
										530.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-15"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_ngon\nKaleidoscope fold of the input into a regular polygon, with live mirror count, rotation and scale",
									"textjustification": 1,
									"text": "Ngon",
									"varname": "card_f_ngon",
									"patching_rect": [
										530.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-16"
								}
							},
							{
								"box": {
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
									"hint": "f_ngon\nKaleidoscope fold of the input into a regular polygon, with live mirror count, rotation and scale",
									"varname": "open_f_ngon",
									"patching_rect": [
										530.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-17"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_ngon.maxhelp",
									"id": "obj-18"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_poincare_thumb.png",
									"hint": "f_poincare\nPoincare disk tiling: folds a texture into a hyperbolic {p,q} tiling, Whole or Sliver, with a camera",
									"patching_rect": [
										660.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-19"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_poincare\nPoincare disk tiling: folds a texture into a hyperbolic {p,q} tiling, Whole or Sliver, with a camera",
									"textjustification": 1,
									"text": "Poincare",
									"varname": "card_f_poincare",
									"patching_rect": [
										660.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-20"
								}
							},
							{
								"box": {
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
									"hint": "f_poincare\nPoincare disk tiling: folds a texture into a hyperbolic {p,q} tiling, Whole or Sliver, with a camera",
									"varname": "open_f_poincare",
									"patching_rect": [
										660.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-21"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_poincare.maxhelp",
									"id": "obj-22"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_rain_thumb.png",
									"hint": "f_rain  ·  ∇ out\nRain on glass over your picture: drops join, run and bend it; landings and two fields drive others",
									"patching_rect": [
										790.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										690.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-23"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_rain  ·  ∇ out\nRain on glass over your picture: drops join, run and bend it; landings and two fields drive others",
									"textjustification": 1,
									"text": "Rain",
									"varname": "card_f_rain",
									"patching_rect": [
										790.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-24"
								}
							},
							{
								"box": {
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
									"hint": "f_rain  ·  ∇ out\nRain on glass over your picture: drops join, run and bend it; landings and two fields drive others",
									"varname": "open_f_rain",
									"patching_rect": [
										790.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-25"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										790.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_rain.maxhelp",
									"id": "obj-26"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_sirds_thumb.png",
									"hint": "f_sirds\nSingle Image Random Dot Stereogram -- real-time strips; a depth texture displaces a repeating pattern",
									"patching_rect": [
										920.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										802.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-27"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_sirds\nSingle Image Random Dot Stereogram -- real-time strips; a depth texture displaces a repeating pattern",
									"textjustification": 1,
									"text": "SIRDS",
									"varname": "card_f_sirds",
									"patching_rect": [
										920.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										788.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-28"
								}
							},
							{
								"box": {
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
									"hint": "f_sirds\nSingle Image Random Dot Stereogram -- real-time strips; a depth texture displaces a repeating pattern",
									"varname": "open_f_sirds",
									"patching_rect": [
										920.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										788.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-29"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										920.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_sirds.maxhelp",
									"id": "obj-30"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_stereo_thumb.png",
									"hint": "f_stereo\nStereographic projection display layer",
									"patching_rect": [
										1050.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										914.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-31"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_stereo\nStereographic projection display layer",
									"textjustification": 1,
									"text": "Stereo",
									"varname": "card_f_stereo",
									"patching_rect": [
										1050.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										900.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-32"
								}
							},
							{
								"box": {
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
									"hint": "f_stereo\nStereographic projection display layer",
									"varname": "open_f_stereo",
									"patching_rect": [
										1050.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										900.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-33"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										1050.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_stereo.maxhelp",
									"id": "obj-34"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										230.0,
										100.0,
										22.0
									],
									"text": "Filter",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										187.0,
										104.0,
										22.0
									],
									"id": "obj-35"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_convolve_thumb.png",
									"hint": "f_convolve\nConvolve a texture with an IR texture: each bright feature becomes a copy of it (soft, 256 grid)",
									"patching_rect": [
										140.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-36"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_convolve\nConvolve a texture with an IR texture: each bright feature becomes a copy of it (soft, 256 grid)",
									"textjustification": 1,
									"text": "Convolve",
									"varname": "card_f_convolve",
									"patching_rect": [
										140.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										242.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-37"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_crossover_thumb.png",
									"hint": "f_crossover\nSplits an image by spatial frequency into low, mid and high bands; band gains, Split sum or EQ mix, Norm",
									"patching_rect": [
										270.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-38"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_crossover\nSplits an image by spatial frequency into low, mid and high bands; band gains, Split sum or EQ mix, Norm",
									"textjustification": 1,
									"text": "Crossover",
									"varname": "card_f_crossover",
									"patching_rect": [
										270.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-39"
								}
							},
							{
								"box": {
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
									"hint": "f_crossover\nSplits an image by spatial frequency into low, mid and high bands; band gains, Split sum or EQ mix, Norm",
									"varname": "open_f_crossover",
									"patching_rect": [
										270.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-40"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_crossover.maxhelp",
									"id": "obj-41"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_dynamics_thumb.png",
									"hint": "f_dynamics\nPer-pixel dynamics in ms: slew, gate, peak hold, compressor with sidechain inlet; temporal",
									"patching_rect": [
										400.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-42"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_dynamics\nPer-pixel dynamics in ms: slew, gate, peak hold, compressor with sidechain inlet; temporal",
									"textjustification": 1,
									"text": "Dynamics",
									"varname": "card_f_dynamics",
									"patching_rect": [
										400.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-43"
								}
							},
							{
								"box": {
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
									"hint": "f_dynamics\nPer-pixel dynamics in ms: slew, gate, peak hold, compressor with sidechain inlet; temporal",
									"varname": "open_f_dynamics",
									"patching_rect": [
										400.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-44"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_dynamics.maxhelp",
									"id": "obj-45"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_phasemag_thumb.png",
									"hint": "f_phasemag\nMagnitude of A with phase of B: B's layout, A's grain (gray, soft 256 grid)",
									"patching_rect": [
										530.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-46"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_phasemag\nMagnitude of A with phase of B: B's layout, A's grain (gray, soft 256 grid)",
									"textjustification": 1,
									"text": "Phase Mag",
									"varname": "card_f_phasemag",
									"patching_rect": [
										530.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-47"
								}
							},
							{
								"box": {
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
									"hint": "f_phasemag\nMagnitude of A with phase of B: B's layout, A's grain (gray, soft 256 grid)",
									"varname": "open_f_phasemag",
									"patching_rect": [
										530.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-48"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_phasemag.maxhelp",
									"id": "obj-49"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										400.0,
										100.0,
										22.0
									],
									"text": "Time",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										299.0,
										104.0,
										22.0
									],
									"id": "obj-50"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_slip_thumb.png",
									"hint": "f_slip\nA picture whose rows lose their lock and catch it again: hit it, detune it, or let it bend itself",
									"patching_rect": [
										140.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-51"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_slip\nA picture whose rows lose their lock and catch it again: hit it, detune it, or let it bend itself",
									"textjustification": 1,
									"text": "Slip",
									"varname": "card_f_slip",
									"patching_rect": [
										140.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-52"
								}
							},
							{
								"box": {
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
									"hint": "f_slip\nA picture whose rows lose their lock and catch it again: hit it, detune it, or let it bend itself",
									"varname": "open_f_slip",
									"patching_rect": [
										140.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-53"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_slip.maxhelp",
									"id": "obj-54"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_timemap_thumb.png",
									"hint": "f_timemap\nPer-pixel frame delay: slit scan and time displacement up to 120 frames back",
									"patching_rect": [
										270.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-55"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_timemap\nPer-pixel frame delay: slit scan and time displacement up to 120 frames back",
									"textjustification": 1,
									"text": "Timemap",
									"varname": "card_f_timemap",
									"patching_rect": [
										270.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-56"
								}
							},
							{
								"box": {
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
									"hint": "f_timemap\nPer-pixel frame delay: slit scan and time displacement up to 120 frames back",
									"varname": "open_f_timemap",
									"patching_rect": [
										270.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-57"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_timemap.maxhelp",
									"id": "obj-58"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										570.0,
										100.0,
										22.0
									],
									"text": "Color",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										411.0,
										104.0,
										22.0
									],
									"id": "obj-59"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_channel_grader_thumb.png",
									"hint": "f_channel_grader\nPer-channel color grading",
									"patching_rect": [
										140.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-60"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_channel_grader\nPer-channel color grading",
									"textjustification": 1,
									"text": "Channel Grader",
									"varname": "card_f_channel_grader",
									"patching_rect": [
										140.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-61"
								}
							},
							{
								"box": {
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
									"hint": "f_channel_grader\nPer-channel color grading",
									"varname": "open_f_channel_grader",
									"patching_rect": [
										140.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-62"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_channel_grader.maxhelp",
									"id": "obj-63"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_hue_processor_thumb.png",
									"hint": "f_hue_processor\nHue-selective processing",
									"patching_rect": [
										270.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-64"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_hue_processor\nHue-selective processing",
									"textjustification": 1,
									"text": "Hue Processor",
									"varname": "card_f_hue_processor",
									"patching_rect": [
										270.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-65"
								}
							},
							{
								"box": {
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
									"hint": "f_hue_processor\nHue-selective processing",
									"varname": "open_f_hue_processor",
									"patching_rect": [
										270.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-66"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_hue_processor.maxhelp",
									"id": "obj-67"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_luma_processor_thumb.png",
									"hint": "f_luma_processor\nLuminance-selective processing",
									"patching_rect": [
										400.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-68"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_luma_processor\nLuminance-selective processing",
									"textjustification": 1,
									"text": "Luma Processor",
									"varname": "card_f_luma_processor",
									"patching_rect": [
										400.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-69"
								}
							},
							{
								"box": {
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
									"hint": "f_luma_processor\nLuminance-selective processing",
									"varname": "open_f_luma_processor",
									"patching_rect": [
										400.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-70"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_luma_processor.maxhelp",
									"id": "obj-71"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_tone_curve_thumb.png",
									"hint": "f_tone_curve\nLifts or lowers shadows, mids and highlights separately, with movable crossovers; not a curve editor",
									"patching_rect": [
										530.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-72"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_tone_curve\nLifts or lowers shadows, mids and highlights separately, with movable crossovers; not a curve editor",
									"textjustification": 1,
									"text": "Tone Curve",
									"varname": "card_f_tone_curve",
									"patching_rect": [
										530.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										466.0,
										112.0,
										18.0
									],
									"id": "obj-73"
								}
							},
							{
								"box": {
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
									"hint": "f_tone_curve\nLifts or lowers shadows, mids and highlights separately, with movable crossovers; not a curve editor",
									"varname": "open_f_tone_curve",
									"patching_rect": [
										530.0,
										664.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										380.0,
										112.0,
										104.0
									],
									"id": "obj-74"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										692.0,
										125.0,
										22.0
									],
									"text": "loadunique f_tone_curve.maxhelp",
									"id": "obj-75"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										740.0,
										100.0,
										22.0
									],
									"text": "Combine",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										523.0,
										104.0,
										22.0
									],
									"id": "obj-76"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_blend_thumb.png",
									"hint": "f_blend\n⚠ Unverified. 26 blend modes in float32 (multiply to vivid light and HSL); not benched since change",
									"patching_rect": [
										140.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-77"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_blend\n⚠ Unverified. 26 blend modes in float32 (multiply to vivid light and HSL); not benched since change",
									"textjustification": 1,
									"text": "Blend",
									"varname": "card_f_blend",
									"patching_rect": [
										140.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-78"
								}
							},
							{
								"box": {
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
									"hint": "f_blend\n⚠ Unverified. 26 blend modes in float32 (multiply to vivid light and HSL); not benched since change",
									"varname": "open_f_blend",
									"patching_rect": [
										140.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-79"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_blend.maxhelp",
									"id": "obj-80"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_splitscreen_thumb.png",
									"hint": "f_splitscreen\nSplits the frame into up to four regions, one texture each; rect, angled, ring, spiral or stripes; mask out",
									"patching_rect": [
										270.0,
										740.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										492.0,
										84.0,
										84.0
									],
									"id": "obj-81"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_splitscreen\nSplits the frame into up to four regions, one texture each; rect, angled, ring, spiral or stripes; mask out",
									"textjustification": 1,
									"text": "Splitscreen",
									"varname": "card_f_splitscreen",
									"patching_rect": [
										270.0,
										810.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										578.0,
										112.0,
										18.0
									],
									"id": "obj-82"
								}
							},
							{
								"box": {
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
									"hint": "f_splitscreen\nSplits the frame into up to four regions, one texture each; rect, angled, ring, spiral or stripes; mask out",
									"varname": "open_f_splitscreen",
									"patching_rect": [
										270.0,
										834.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										492.0,
										112.0,
										104.0
									],
									"id": "obj-83"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										862.0,
										125.0,
										22.0
									],
									"text": "loadunique f_splitscreen.maxhelp",
									"id": "obj-84"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										910.0,
										100.0,
										22.0
									],
									"text": "Print",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										635.0,
										104.0,
										22.0
									],
									"id": "obj-85"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_engrave_thumb.png",
									"hint": "f_engrave  ·  ∇ in\nEngraving of a picture: lines, dashes and dots that define its tone areas",
									"patching_rect": [
										140.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-86"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_engrave  ·  ∇ in\nEngraving of a picture: lines, dashes and dots that define its tone areas",
									"textjustification": 1,
									"text": "Engrave",
									"varname": "card_f_engrave",
									"patching_rect": [
										140.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-87"
								}
							},
							{
								"box": {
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
									"hint": "f_engrave  ·  ∇ in\nEngraving of a picture: lines, dashes and dots that define its tone areas",
									"varname": "open_f_engrave",
									"patching_rect": [
										140.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-88"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_engrave.maxhelp",
									"id": "obj-89"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_vf_erode_thumb.png",
									"hint": "f_vf_erode  ·  ∇ in\nInk that pools like a wash: a terrain and a vecfield steer water that lifts and drops a picture's pigment",
									"patching_rect": [
										270.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-90"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_vf_erode  ·  ∇ in\nInk that pools like a wash: a terrain and a vecfield steer water that lifts and drops a picture's pigment",
									"textjustification": 1,
									"text": "Erode",
									"varname": "card_f_vf_erode",
									"patching_rect": [
										270.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-91"
								}
							},
							{
								"box": {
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
									"hint": "f_vf_erode  ·  ∇ in\nInk that pools like a wash: a terrain and a vecfield steer water that lifts and drops a picture's pigment",
									"varname": "open_f_vf_erode",
									"patching_rect": [
										270.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-92"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_vf_erode.maxhelp",
									"id": "obj-93"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_halftone_thumb.png",
									"hint": "f_halftone\nTone to dots, lines or dithers at a fixed angle per plate; plates also out one by one, gray or color",
									"patching_rect": [
										400.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-94"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_halftone\nTone to dots, lines or dithers at a fixed angle per plate; plates also out one by one, gray or color",
									"textjustification": 1,
									"text": "Halftone",
									"varname": "card_f_halftone",
									"patching_rect": [
										400.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-95"
								}
							},
							{
								"box": {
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
									"hint": "f_halftone\nTone to dots, lines or dithers at a fixed angle per plate; plates also out one by one, gray or color",
									"varname": "open_f_halftone",
									"patching_rect": [
										400.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-96"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_halftone.maxhelp",
									"id": "obj-97"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_separate_thumb.png",
									"hint": "f_separate\nSplits an image into up to three spot-color plates of additive HSL inks, plus their composite",
									"patching_rect": [
										530.0,
										910.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										604.0,
										84.0,
										84.0
									],
									"id": "obj-98"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_separate\nSplits an image into up to three spot-color plates of additive HSL inks, plus their composite",
									"textjustification": 1,
									"text": "Separate",
									"varname": "card_f_separate",
									"patching_rect": [
										530.0,
										980.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										690.0,
										112.0,
										18.0
									],
									"id": "obj-99"
								}
							},
							{
								"box": {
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
									"hint": "f_separate\nSplits an image into up to three spot-color plates of additive HSL inks, plus their composite",
									"varname": "open_f_separate",
									"patching_rect": [
										530.0,
										1004.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										604.0,
										112.0,
										104.0
									],
									"id": "obj-100"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										1032.0,
										125.0,
										22.0
									],
									"text": "loadunique f_separate.maxhelp",
									"id": "obj-101"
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
										620.0,
										20.0,
										150.0,
										22.0
									],
									"text": "New patch",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										10.0,
										120.0,
										24.0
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
									"id": "obj-104",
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
										"obj-84",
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
										"obj-1",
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
										"obj-89",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-89",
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
										"obj-92",
										0
									],
									"destination": [
										"obj-93",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"obj-93",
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
										"obj-96",
										0
									],
									"destination": [
										"obj-97",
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
										"obj-1",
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
										"obj-101",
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
										"obj-1",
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
										"obj-104",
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
							1134.0,
							740.0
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
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										60.0,
										100.0,
										22.0
									],
									"text": "Control",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										75.0,
										104.0,
										22.0
									],
									"id": "obj-2"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_brush_thumb.png",
									"hint": "f_brush\nSource of brush pictures for Hatch: built-in shapes, your own file or folder, Invert",
									"patching_rect": [
										140.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-3"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_brush\nSource of brush pictures for Hatch: built-in shapes, your own file or folder, Invert",
									"textjustification": 1,
									"text": "Brush",
									"varname": "card_f_brush",
									"patching_rect": [
										140.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-4"
								}
							},
							{
								"box": {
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
									"hint": "f_brush\nSource of brush pictures for Hatch: built-in shapes, your own file or folder, Invert",
									"varname": "open_f_brush",
									"patching_rect": [
										140.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-5"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_brush.maxhelp",
									"id": "obj-6"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_firefly_thumb.png",
									"hint": "f_firefly\n8 to 16 clocks that nudge each other into shifting groups: bangs, clock numbers, a count and a texture",
									"patching_rect": [
										270.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-7"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_firefly\n8 to 16 clocks that nudge each other into shifting groups: bangs, clock numbers, a count and a texture",
									"textjustification": 1,
									"text": "Firefly",
									"varname": "card_f_firefly",
									"patching_rect": [
										270.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-8"
								}
							},
							{
								"box": {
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
									"hint": "f_firefly\n8 to 16 clocks that nudge each other into shifting groups: bangs, clock numbers, a count and a texture",
									"varname": "open_f_firefly",
									"patching_rect": [
										270.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-9"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_firefly.maxhelp",
									"id": "obj-10"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_lfo_thumb.png",
									"hint": "f_lfo\nCPU LFO: a float and a 1x1 texture out; 5 shapes, skew, steps, window, curve, Hz rate; display",
									"patching_rect": [
										400.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-11"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_lfo\nCPU LFO: a float and a 1x1 texture out; 5 shapes, skew, steps, window, curve, Hz rate; display",
									"textjustification": 1,
									"text": "LFO",
									"varname": "card_f_lfo",
									"patching_rect": [
										400.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-12"
								}
							},
							{
								"box": {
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
									"hint": "f_lfo\nCPU LFO: a float and a 1x1 texture out; 5 shapes, skew, steps, window, curve, Hz rate; display",
									"varname": "open_f_lfo",
									"patching_rect": [
										400.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-13"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_lfo.maxhelp",
									"id": "obj-14"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_pendulum_lfo_thumb.png",
									"hint": "f_pendulum_lfo\nDouble-pendulum control source: color and gray 1x1 textures, a list; energy, speed, display",
									"patching_rect": [
										530.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-15"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_pendulum_lfo\nDouble-pendulum control source: color and gray 1x1 textures, a list; energy, speed, display",
									"textjustification": 1,
									"text": "Pendulum LFO",
									"varname": "card_f_pendulum_lfo",
									"patching_rect": [
										530.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-16"
								}
							},
							{
								"box": {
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
									"hint": "f_pendulum_lfo\nDouble-pendulum control source: color and gray 1x1 textures, a list; energy, speed, display",
									"varname": "open_f_pendulum_lfo",
									"patching_rect": [
										530.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-17"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										530.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_pendulum_lfo.maxhelp",
									"id": "obj-18"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_util_vary_thumb.png",
									"hint": "f_util_vary\nControl utility -- varies named control values per destination (amount, chance, groups, wobble)",
									"patching_rect": [
										660.0,
										60.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										44.0,
										84.0,
										84.0
									],
									"id": "obj-19"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_util_vary\nControl utility -- varies named control values per destination (amount, chance, groups, wobble)",
									"textjustification": 1,
									"text": "Vary",
									"varname": "card_f_util_vary",
									"patching_rect": [
										660.0,
										130.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										130.0,
										112.0,
										18.0
									],
									"id": "obj-20"
								}
							},
							{
								"box": {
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
									"hint": "f_util_vary\nControl utility -- varies named control values per destination (amount, chance, groups, wobble)",
									"varname": "open_f_util_vary",
									"patching_rect": [
										660.0,
										154.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										44.0,
										112.0,
										104.0
									],
									"id": "obj-21"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										182.0,
										125.0,
										22.0
									],
									"text": "loadunique f_util_vary.maxhelp",
									"id": "obj-22"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										230.0,
										100.0,
										22.0
									],
									"text": "Routing & measure",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										187.0,
										104.0,
										22.0
									],
									"id": "obj-23"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_util_matrix_2\n⚠ Draft. Modulation routing matrix (2 sources): textures in, scalar per-param routing messages out",
									"patching_rect": [
										140.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-24"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_util_matrix_2\n⚠ Draft. Modulation routing matrix (2 sources): textures in, scalar per-param routing messages out",
									"textjustification": 1,
									"text": "Matrix 2",
									"varname": "card_f_util_matrix_2",
									"patching_rect": [
										140.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										242.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-25"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_util_profile_thumb.png",
									"hint": "f_util_profile\nCPU-side dual-axis luminance profiler -- outputs row/column profile textures for modulation",
									"patching_rect": [
										270.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-26"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_util_profile\nCPU-side dual-axis luminance profiler -- outputs row/column profile textures for modulation",
									"textjustification": 1,
									"text": "Profile",
									"varname": "card_f_util_profile",
									"patching_rect": [
										270.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-27"
								}
							},
							{
								"box": {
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
									"hint": "f_util_profile\nCPU-side dual-axis luminance profiler -- outputs row/column profile textures for modulation",
									"varname": "open_f_util_profile",
									"patching_rect": [
										270.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-28"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										270.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_util_profile.maxhelp",
									"id": "obj-29"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_singularities_thumb.png",
									"hint": "f_singularities  ·  ∇ in\nMarks swirl centers of a vecfield with dots and counts them as control signals; count seen live once only",
									"patching_rect": [
										400.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-30"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_singularities  ·  ∇ in\nMarks swirl centers of a vecfield with dots and counts them as control signals; count seen live once only",
									"textjustification": 1,
									"text": "Singularities",
									"varname": "card_f_singularities",
									"patching_rect": [
										400.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										242.0,
										112.0,
										18.0
									],
									"id": "obj-31"
								}
							},
							{
								"box": {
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
									"hint": "f_singularities  ·  ∇ in\nMarks swirl centers of a vecfield with dots and counts them as control signals; count seen live once only",
									"varname": "open_f_singularities",
									"patching_rect": [
										400.0,
										324.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										156.0,
										112.0,
										104.0
									],
									"id": "obj-32"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										400.0,
										352.0,
										125.0,
										22.0
									],
									"text": "loadunique f_singularities.maxhelp",
									"id": "obj-33"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_texrouter\n4x4 texture routing matrix with preset system",
									"patching_rect": [
										530.0,
										230.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										156.0,
										84.0,
										84.0
									],
									"id": "obj-34"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_texrouter\n4x4 texture routing matrix with preset system",
									"textjustification": 1,
									"text": "Tex Router",
									"varname": "card_f_texrouter",
									"patching_rect": [
										530.0,
										300.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										242.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-35"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										400.0,
										100.0,
										22.0
									],
									"text": "Audio",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										299.0,
										104.0,
										22.0
									],
									"id": "obj-36"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_attractor_thumb.png",
									"hint": "f_attractor\nChaotic circuits you hear and see at once: two audio outlets and a glowing figure; pictures push it",
									"patching_rect": [
										140.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-37"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_attractor\nChaotic circuits you hear and see at once: two audio outlets and a glowing figure; pictures push it",
									"textjustification": 1,
									"text": "Attractor",
									"varname": "card_f_attractor",
									"patching_rect": [
										140.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-38"
								}
							},
							{
								"box": {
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
									"hint": "f_attractor\nChaotic circuits you hear and see at once: two audio outlets and a glowing figure; pictures push it",
									"varname": "open_f_attractor",
									"patching_rect": [
										140.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-39"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										140.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_attractor.maxhelp",
									"id": "obj-40"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_a_decorrelate\n⚠ De-correlating modulation processor (audio in → out, pfft~); rebuilt 2026-11-16, not yet heard",
									"patching_rect": [
										270.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-41"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_a_decorrelate\n⚠ De-correlating modulation processor (audio in → out, pfft~); rebuilt 2026-11-16, not yet heard",
									"textjustification": 1,
									"text": "Decorrelate",
									"varname": "card_f_a_decorrelate",
									"patching_rect": [
										270.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										354.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-42"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_a_purr\n⚠ Cat-purr generator with a breath phase out (audio, gen~); built 2026-11-16, not yet heard",
									"patching_rect": [
										400.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-43"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_a_purr\n⚠ Cat-purr generator with a breath phase out (audio, gen~); built 2026-11-16, not yet heard",
									"textjustification": 1,
									"text": "Purr",
									"varname": "card_f_a_purr",
									"patching_rect": [
										400.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										354.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-44"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_a_ripple\n⚠ De-correlating ripple stimulus generator (audio, gen~); rebuilt 2026-11-16, not yet heard in Max",
									"patching_rect": [
										530.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										466.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-45"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_a_ripple\n⚠ De-correlating ripple stimulus generator (audio, gen~); rebuilt 2026-11-16, not yet heard in Max",
									"textjustification": 1,
									"text": "Ripple",
									"varname": "card_f_a_ripple",
									"patching_rect": [
										530.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										452.0,
										354.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-46"
								}
							},
							{
								"box": {
									"maxclass": "fpic",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										"jit_matrix"
									],
									"autofit": 1,
									"pic": "f_stylus_thumb.png",
									"hint": "f_stylus\nA circle through a moving picture, played as a note: hear the picture and see what is played",
									"patching_rect": [
										660.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										578.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-47"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_stylus\nA circle through a moving picture, played as a note: hear the picture and see what is played",
									"textjustification": 1,
									"text": "Stylus",
									"varname": "card_f_stylus",
									"patching_rect": [
										660.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										354.0,
										112.0,
										18.0
									],
									"id": "obj-48"
								}
							},
							{
								"box": {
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
									"hint": "f_stylus\nA circle through a moving picture, played as a note: hear the picture and see what is played",
									"varname": "open_f_stylus",
									"patching_rect": [
										660.0,
										494.0,
										64.0,
										24.0
									],
									"presentation": 1,
									"presentation_rect": [
										564.0,
										268.0,
										112.0,
										104.0
									],
									"id": "obj-49"
								}
							},
							{
								"box": {
									"maxclass": "message",
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										660.0,
										522.0,
										125.0,
										22.0
									],
									"text": "loadunique f_stylus.maxhelp",
									"id": "obj-50"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_chladni_audio\n⚠ Unverified. Eight-band audio analyzer sending m0amp-m7amp; f_chladni now takes note/amp instead",
									"patching_rect": [
										790.0,
										400.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										690.0,
										268.0,
										84.0,
										84.0
									],
									"id": "obj-51"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_chladni_audio\n⚠ Unverified. Eight-band audio analyzer sending m0amp-m7amp; f_chladni now takes note/amp instead",
									"textjustification": 1,
									"text": "Chladni Audio",
									"varname": "card_f_chladni_audio",
									"patching_rect": [
										790.0,
										470.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										676.0,
										354.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-52"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontface": 1,
									"fontsize": 13.0,
									"patching_rect": [
										20.0,
										570.0,
										100.0,
										22.0
									],
									"text": "Menus",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										411.0,
										104.0,
										22.0
									],
									"id": "obj-53"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_menubar\nModule menu as a bar with search: open a heading, pick a module; hover for ports and description",
									"patching_rect": [
										140.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										130.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-54"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_menubar\nModule menu as a bar with search: open a heading, pick a module; hover for ports and description",
									"textjustification": 1,
									"text": "Menu Bar",
									"varname": "card_f_menubar",
									"patching_rect": [
										140.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										116.0,
										466.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-55"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_modules\nModule menu -- pick a module to add it as a bpatcher; ∇ marks vecfield categories, Tensor ones",
									"patching_rect": [
										270.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										242.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-56"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_modules\nModule menu -- pick a module to add it as a bpatcher; ∇ marks vecfield categories, Tensor ones",
									"textjustification": 1,
									"text": "Modules",
									"varname": "card_f_modules",
									"patching_rect": [
										270.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										228.0,
										466.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-57"
								}
							},
							{
								"box": {
									"maxclass": "panel",
									"numinlets": 1,
									"numoutlets": 0,
									"mode": 0,
									"bgcolor": [
										0.9,
										0.9,
										0.9,
										1.0
									],
									"hint": "f_search\n⚠ Unverified. Module search: type a name, click a match (or press Return) to add it; not yet seen in Max",
									"patching_rect": [
										400.0,
										570.0,
										64.0,
										64.0
									],
									"presentation": 1,
									"presentation_rect": [
										354.0,
										380.0,
										84.0,
										84.0
									],
									"id": "obj-58"
								}
							},
							{
								"box": {
									"maxclass": "comment",
									"numinlets": 1,
									"numoutlets": 0,
									"fontsize": 11.0,
									"hint": "f_search\n⚠ Unverified. Module search: type a name, click a match (or press Return) to add it; not yet seen in Max",
									"textjustification": 1,
									"text": "Search",
									"varname": "card_f_search",
									"patching_rect": [
										400.0,
										640.0,
										120.0,
										20.0
									],
									"presentation": 1,
									"presentation_rect": [
										340.0,
										466.0,
										112.0,
										18.0
									],
									"textcolor": [
										0.55,
										0.55,
										0.55,
										1.0
									],
									"id": "obj-59"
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
										620.0,
										20.0,
										150.0,
										22.0
									],
									"text": "New patch",
									"presentation": 1,
									"presentation_rect": [
										12.0,
										10.0,
										120.0,
										24.0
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
									"id": "obj-62",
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
										"obj-39",
										0
									],
									"destination": [
										"obj-40",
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
										"obj-1",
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
										"obj-62",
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
