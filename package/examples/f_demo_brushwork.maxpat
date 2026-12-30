{
	"patcher": {
		"fileversion": 1,
		"appversion": {
			"major": 9,
			"minor": 2,
			"revision": 2,
			"architecture": "x64",
			"modernui": 1
		},
		"classnamespace": "box",
		"rect": [
			60.0,
			40.0,
			1140.0,
			720.0
		],
		"boxes": [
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
						2200.0,
						96.0,
						60.0,
						22.0
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "del",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						2200.0,
						124.0,
						65.0,
						22.0
					],
					"text": "delay 500"
				}
			},
			{
				"box": {
					"hidden": 1,
					"id": "rc_t",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"int",
						"bang"
					],
					"patching_rect": [
						2560.0,
						96.0,
						40.0,
						22.0
					],
					"text": "t 0 b"
				}
			},
			{
				"box": {
					"hidden": 1,
					"id": "rc_msg",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2610.0,
						126.0,
						45.0,
						22.0
					],
					"text": "check"
				}
			},
			{
				"box": {
					"hidden": 1,
					"id": "rc_r",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2670.0,
						96.0,
						45.0,
						22.0
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"hidden": 1,
					"id": "rc_gate",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2670.0,
						126.0,
						55.0,
						22.0
					],
					"text": "gate 1 1"
				}
			},
			{
				"box": {
					"hidden": 1,
					"id": "rc_js",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2560.0,
						156.0,
						120.0,
						22.0
					],
					"saved_object_attributes": {
						"filename": "f_render_check.js",
						"parameter_enable": 0
					},
					"text": "js f_render_check.js"
				}
			},
			{
				"box": {
					"hidden": 1,
					"id": "rc_pc",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2560.0,
						186.0,
						55.0,
						22.0
					],
					"text": "pcontrol"
				}
			},
			{
				"box": {
					"id": "o7",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2900.0,
						60.0,
						50.0,
						22.0
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"id": "o8",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						3000.0,
						200.0,
						70.0,
						22.0
					],
					"text": "loadmess 1"
				}
			},
			{
				"box": {
					"id": "o9",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						3000.0,
						230.0,
						70.0,
						22.0
					],
					"text": "metro 33"
				}
			},
			{
				"box": {
					"id": "o10",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"outlettype": [
						"int",
						"",
						"",
						"int"
					],
					"patching_rect": [
						3000.0,
						260.0,
						70.0,
						22.0
					],
					"text": "counter"
				}
			},
			{
				"box": {
					"id": "o11",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					],
					"patching_rect": [
						3000.0,
						290.0,
						60.0,
						22.0
					],
					"text": "* 0.03"
				}
			},
			{
				"box": {
					"id": "o12",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						3000.0,
						320.0,
						123.0,
						22.0
					],
					"text": "prepend param drift_t"
				}
			},
			{
				"box": {
					"id": "pic",
					"linecount": 3,
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patcher": {
						"fileversion": 1,
						"appversion": {
							"major": 9,
							"minor": 2,
							"revision": 2,
							"architecture": "x64",
							"modernui": 1
						},
						"classnamespace": "jit.gen",
						"rect": [
							100.0,
							100.0,
							600.0,
							450.0
						],
						"boxes": [
							{
								"box": {
									"id": "g0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										540.0,
										20.0,
										40.0,
										22.0
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"code": "Param drift_t(0);\na = norm.x * 9. + sin(norm.y * 7. + drift_t * 0.3);\nb = norm.y * 9. + cos(norm.x * 5. - drift_t * 0.2);\nk = step(0., sin(a * 3.14159) * sin(b * 3.14159));\nr = length(norm - vec(0.5, 0.5));\nca = mix(vec(0.05, 0.13, 0.33, 1.), vec(0.9, 0.3, 0.16, 1.), smoothstep(0.1, 0.65, r));\ncb = mix(vec(0.98, 0.86, 0.5, 1.), vec(0.2, 0.7, 0.65, 1.), smoothstep(0.1, 0.65, r));\ncol = mix(ca, cb, k);\nout1 = vec(col.x, col.y, col.z, 1.);",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "g1",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										20.0,
										500.0,
										300.0
									]
								}
							},
							{
								"box": {
									"id": "g2",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										340.0,
										40.0,
										22.0
									],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"destination": [
										"g2",
										0
									],
									"source": [
										"g1",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						360.0,
						96.0,
						170.0,
						50.0
					],
					"text": "jit.gl.pix vsynth @name demo_brushwork_scene @adapt 0 @dim 640 640 @type char"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "nem",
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
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						20.0,
						200.0,
						153.0,
						286.0
					],
					"varname": "f_nematic",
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
					"id": "flow",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_axisflow.maxpat",
					"numinlets": 2,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						195.0,
						200.0,
						133.5,
						268.0
					],
					"varname": "f_tf_axisflow",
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
					"id": "adv",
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
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						360.0,
						200.0,
						153.0,
						165.0
					],
					"varname": "f_vf_advect",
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
					"id": "hatch",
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
						360.0,
						420.0,
						190.0,
						168.0
					],
					"varname": "f_tf_hatch",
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
					"id": "blend",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_blend.maxpat",
					"numinlets": 2,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						550.0,
						260.0,
						155.0,
						246.0
					],
					"varname": "f_blend",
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
					"id": "result",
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
						730.0,
						60.0,
						400.0,
						440.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "m0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2900.0,
						200.0,
						320.0,
						22.0
					],
					"text": "zeta 0.71, align 0., gamma 0.28, scale 113.5, rate 0.2"
				}
			},
			{
				"box": {
					"id": "m1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2900.0,
						230.0,
						320.0,
						22.0
					],
					"text": "mode 0, gain 2."
				}
			},
			{
				"box": {
					"id": "m2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2900.0,
						260.0,
						320.0,
						22.0
					],
					"text": "dt 0.012, decay 0.97, injection 0.04, mode 2"
				}
			},
			{
				"box": {
					"id": "m3",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2900.0,
						290.0,
						320.0,
						22.0
					],
					"text": "lines_on 1, line_gap 0.02, bite 4., soften 0.01, line_hard 0., angle_offset 0.23, contrast 0.31, structure_floor 0."
				}
			},
			{
				"box": {
					"id": "m4",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2900.0,
						320.0,
						320.0,
						22.0
					],
					"text": "mode 18, in1 1., in2 1., master 1."
				}
			},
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
						20.0
					],
					"text": "Nematic line marbling",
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
						700.0,
						20.0
					],
					"text": "A liquid crystal combs a picture and rules lines over it."
				}
			},
			{
				"box": {
					"id": "cP",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						360.0,
						74.0,
						120.0,
						20.0
					],
					"text": "A picture"
				}
			},
			{
				"box": {
					"id": "cR",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						730.0,
						504.0,
						300.0,
						20.0
					],
					"text": "Lines over the combed picture",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "e0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						512.0,
						300.0,
						20.0
					],
					"text": "Nematic, a simulated liquid crystal, sets a"
				}
			},
			{
				"box": {
					"id": "e1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						530.0,
						300.0,
						20.0
					],
					"text": "direction at every point. It keeps changing"
				}
			},
			{
				"box": {
					"id": "e2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						548.0,
						300.0,
						20.0
					],
					"text": "with nothing patched in."
				}
			},
			{
				"box": {
					"id": "e4",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						576.0,
						300.0,
						20.0
					],
					"text": "Axis Flow turns that into motion, and Advect"
				}
			},
			{
				"box": {
					"id": "e5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						594.0,
						300.0,
						20.0
					],
					"text": "drags the picture along it. Hatch rules lines"
				}
			},
			{
				"box": {
					"id": "e6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						612.0,
						300.0,
						20.0
					],
					"text": "the same way. Blend takes the Difference."
				}
			},
			{
				"box": {
					"id": "e8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						640.0,
						300.0,
						20.0
					],
					"text": "Try Scale, Active, Offset and the Blend mode."
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"destination": [
						"blend",
						0
					],
					"source": [
						"adv",
						0
					],
					"midpoints": [
						369.5,
						380.0,
						530.0,
						380.0,
						530.0,
						245.0,
						559.5,
						245.0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"result",
						0
					],
					"source": [
						"blend",
						0
					],
					"midpoints": [
						559.5,
						520.0,
						722.0,
						520.0,
						722.0,
						50.0,
						739.5,
						50.0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"m0",
						0
					],
					"hidden": 1,
					"order": 4,
					"source": [
						"del",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"m1",
						0
					],
					"hidden": 1,
					"order": 3,
					"source": [
						"del",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"m2",
						0
					],
					"hidden": 1,
					"order": 2,
					"source": [
						"del",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"m3",
						0
					],
					"hidden": 1,
					"order": 1,
					"source": [
						"del",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"m4",
						0
					],
					"hidden": 1,
					"order": 0,
					"source": [
						"del",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"rc_t",
						0
					],
					"hidden": 1,
					"order": 5,
					"source": [
						"del",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"adv",
						1
					],
					"source": [
						"flow",
						0
					],
					"midpoints": [
						204.5,
						480.0,
						348.0,
						480.0,
						348.0,
						186.0,
						503.5,
						186.0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"blend",
						1
					],
					"source": [
						"hatch",
						0
					],
					"midpoints": [
						369.5,
						600.0,
						712.0,
						600.0,
						712.0,
						245.0,
						695.5,
						245.0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"del",
						0
					],
					"hidden": 1,
					"source": [
						"lb",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"nem",
						0
					],
					"hidden": 1,
					"source": [
						"m0",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"flow",
						0
					],
					"hidden": 1,
					"source": [
						"m1",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"adv",
						0
					],
					"hidden": 1,
					"source": [
						"m2",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"hatch",
						0
					],
					"hidden": 1,
					"source": [
						"m3",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"blend",
						0
					],
					"hidden": 1,
					"source": [
						"m4",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"flow",
						0
					],
					"order": 1,
					"source": [
						"nem",
						0
					],
					"midpoints": [
						29.5,
						496.0,
						180.0,
						496.0,
						180.0,
						186.0,
						204.5,
						186.0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"hatch",
						0
					],
					"order": 0,
					"source": [
						"nem",
						0
					],
					"midpoints": [
						29.5,
						496.0,
						340.0,
						496.0,
						340.0,
						405.0,
						369.5,
						405.0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"o11",
						0
					],
					"hidden": 1,
					"source": [
						"o10",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"o12",
						0
					],
					"hidden": 1,
					"source": [
						"o11",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"pic",
						0
					],
					"hidden": 1,
					"source": [
						"o12",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"pic",
						0
					],
					"hidden": 1,
					"source": [
						"o7",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"o9",
						0
					],
					"hidden": 1,
					"source": [
						"o8",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"o10",
						0
					],
					"hidden": 1,
					"source": [
						"o9",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"adv",
						0
					],
					"source": [
						"pic",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"rc_js",
						0
					],
					"hidden": 1,
					"source": [
						"rc_gate",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"rc_pc",
						0
					],
					"hidden": 1,
					"source": [
						"rc_js",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"rc_js",
						0
					],
					"hidden": 1,
					"source": [
						"rc_msg",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"rc_gate",
						1
					],
					"hidden": 1,
					"source": [
						"rc_r",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"rc_gate",
						0
					],
					"hidden": 1,
					"source": [
						"rc_t",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"rc_msg",
						0
					],
					"hidden": 1,
					"source": [
						"rc_t",
						1
					]
				}
			}
		],
		"parameters": {
			"adv::obj-20": [
				"dt",
				"dt",
				0
			],
			"adv::obj-23": [
				"decay",
				"decay",
				0
			],
			"adv::obj-26": [
				"injection",
				"injection",
				0
			],
			"adv::obj-29": [
				"gain",
				"gain",
				0
			],
			"adv::obj-32": [
				"mix_pct",
				"mix_pct",
				0
			],
			"adv::obj-35": [
				"separate",
				"separate",
				0
			],
			"adv::obj-38": [
				"mode[1]",
				"mode",
				0
			],
			"adv::obj-41": [
				"trail",
				"trail",
				0
			],
			"blend::obj-20": [
				"lvl_a",
				"lvl_a",
				0
			],
			"blend::obj-23": [
				"lvl_b",
				"lvl_b",
				0
			],
			"blend::obj-26": [
				"master",
				"master",
				0
			],
			"blend::obj-29": [
				"mode",
				"mode",
				0
			],
			"blend::obj-32": [
				"range_mode",
				"range_mode",
				0
			],
			"blend::obj-35": [
				"dissolve_share",
				"dissolve_share",
				0
			],
			"blend::obj-38": [
				"dissolve_seed",
				"dissolve_seed",
				0
			],
			"flow::obj-20": [
				"mode[2]",
				"mode",
				0
			],
			"flow::obj-23": [
				"angle",
				"angle",
				0
			],
			"flow::obj-26": [
				"gain[1]",
				"gain",
				0
			],
			"flow::obj-29": [
				"gate",
				"gate",
				0
			],
			"hatch::obj-20": [
				"lines_on",
				"lines_on",
				0
			],
			"hatch::obj-23": [
				"reach",
				"reach",
				0
			],
			"hatch::obj-26": [
				"grain",
				"grain",
				0
			],
			"hatch::obj-29": [
				"density",
				"density",
				0
			],
			"hatch::obj-32": [
				"contrast",
				"contrast",
				0
			],
			"hatch::obj-35": [
				"line_hard",
				"line_hard",
				0
			],
			"hatch::obj-38": [
				"structure_floor",
				"structure_floor",
				0
			],
			"hatch::obj-41": [
				"angle_offset",
				"angle_offset",
				0
			],
			"hatch::obj-44": [
				"coh_floor",
				"coh_floor",
				0
			],
			"hatch::obj-47": [
				"line_gap",
				"line_gap",
				0
			],
			"hatch::obj-50": [
				"bite",
				"bite",
				0
			],
			"hatch::obj-53": [
				"soften",
				"soften",
				0
			],
			"hatch::obj-56": [
				"tone",
				"tone",
				0
			],
			"nem::obj-20": [
				"zeta",
				"zeta",
				0
			],
			"nem::obj-23": [
				"align",
				"align",
				0
			],
			"nem::obj-26": [
				"gamma",
				"gamma",
				0
			],
			"nem::obj-29": [
				"scale",
				"scale",
				0
			],
			"nem::obj-32": [
				"rate",
				"rate",
				0
			],
			"nem::obj-35": [
				"defects",
				"defects",
				0
			],
			"nem::obj-38": [
				"orbit",
				"orbit",
				0
			],
			"nem::obj-41": [
				"look",
				"look",
				0
			],
			"nem::obj-44": [
				"source",
				"source",
				0
			],
			"parameterbanks": {
				"0": {
					"index": 0,
					"name": "",
					"parameters": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					],
					"buttons": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					]
				}
			},
			"parameter_overrides": {
				"adv::obj-20": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"adv::obj-23": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"adv::obj-26": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"adv::obj-29": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"adv::obj-32": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"adv::obj-35": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"adv::obj-38": {
					"parameter_invisible": 0,
					"parameter_longname": "mode[1]",
					"parameter_modmode": 0,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 9
				},
				"adv::obj-41": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"blend::obj-20": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"blend::obj-23": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"blend::obj-26": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"blend::obj-29": {
					"parameter_invisible": 0,
					"parameter_modmode": 0,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 9
				},
				"blend::obj-32": {
					"parameter_invisible": 0,
					"parameter_modmode": 0,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 9
				},
				"blend::obj-35": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"blend::obj-38": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"flow::obj-20": {
					"parameter_invisible": 0,
					"parameter_longname": "mode[2]",
					"parameter_modmode": 0,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 9
				},
				"flow::obj-23": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"flow::obj-26": {
					"parameter_invisible": 0,
					"parameter_longname": "gain[1]",
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"flow::obj-29": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-20": {
					"parameter_invisible": 0,
					"parameter_modmode": 0,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 9
				},
				"hatch::obj-23": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-26": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-29": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-32": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-35": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-38": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-41": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-44": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-47": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-50": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-53": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"hatch::obj-56": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"nem::obj-20": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"nem::obj-32": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"nem::obj-35": {
					"parameter_invisible": 0,
					"parameter_modmode": 0,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"nem::obj-41": {
					"parameter_invisible": 0,
					"parameter_modmode": 3,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				},
				"nem::obj-44": {
					"parameter_invisible": 0,
					"parameter_modmode": 0,
					"parameter_steps": 0,
					"parameter_type": 0,
					"parameter_unitstyle": 1
				}
			},
			"inherited_shortname": 1
		},
		"autosave": 0
	}
}