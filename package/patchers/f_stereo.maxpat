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
			800.0,
			600.0
		],
		"openinpresentation": 1,
		"boxes": [
			{
				"box": {
					"id": "obj-1",
					"maxclass": "inlet",
					"comment": "texture / control",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						30.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-2",
					"maxclass": "outlet",
					"comment": "texture",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						960.0,
						522.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-3",
					"maxclass": "newobj",
					"numinlets": 3,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						30.0,
						70.0,
						215.0,
						22.0
					],
					"text": "routepass jit_gl_texture jit_matrix"
				}
			},
			{
				"box": {
					"id": "obj-4",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 6,
					"outlettype": [
						"",
						"",
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						667.0,
						22.0
					],
					"text": "route bypass lon lat spin proj circ"
				}
			},
			{
				"box": {
					"id": "obj-5",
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
							"minor": 1,
							"revision": 4,
							"architecture": "x64",
							"modernui": 1
						},
						"classnamespace": "jit.gen",
						"rect": [
							100.0,
							100.0,
							700.0,
							600.0
						],
						"boxes": [
							{
								"box": {
									"id": "gen-obj-1",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"code": "Param lon(0.5);\nParam lat(0.5);\nParam spin(0.0);\nParam proj(0.0);\nParam bypass(0.0);\nParam circ(1.0);\n\n// 1. UV to centered complex plane\nzx = (norm.x - 0.5) * 2.0;\nzy = (norm.y - 0.5) * 2.0;\n\n// 2. Display projection: sphere point from screen UV\nr2 = zx*zx + zy*zy;\n\n// Stereographic\ndenom = 1.0 + r2;\nsx_s = 2.0 * zx / denom;\nsy_s = 2.0 * zy / denom;\nsz_s = (1.0 - r2) / denom;\n\n// Orthographic\nsx_o = zx;\nsy_o = zy;\nsz_o = sqrt(max(1.0 - r2, 0.0));\n\n// Blend: 0 = ortho, 1 = stereo, outside range = extended effects\nsx = mix(sx_o, sx_s, proj);\nsy = mix(sy_o, sy_s, proj);\nsz = mix(sz_o, sz_s, proj);\n\n// 3. Rotation angles\nTWO_PI = 3.14159265359 * 2.0;\npi_val = 3.14159265359;\nlon_a  = (lon - 0.5) * TWO_PI;\nlat_a  = (lat - 0.5) * pi_val;\nspin_a = spin * TWO_PI;\n\nca = cos(lat_a);  sa = sin(lat_a);\ncb = cos(lon_a);  sb = sin(lon_a);\ncs = cos(spin_a); ss = sin(spin_a);\n\n// 4. R = Rz(spin) x Ry(lon) x Rx(lat)\nrx = cs*cb*sx + (cs*sb*sa - ss*ca)*sy + (cs*sb*ca + ss*sa)*sz;\nry = ss*cb*sx + (ss*sb*sa + cs*ca)*sy + (ss*sb*ca - cs*sa)*sz;\nrz =   -sb*sx +              cb*sa*sy +              cb*ca*sz;\n\n// 5. Equirectangular sampling\nux = atan2(ry, rx) / TWO_PI + 0.5;\nuy = asin(rz) / pi_val + 0.5;\neffect_out = sample(in1, vec(ux, uy, 0));\n\n// 6. Circular mask (optional)\ndist = length(vec(norm.x - 0.5, norm.y - 0.5));\noutside = step(0.5, dist);\nmasked = mix(effect_out, vec(0, 0, 0, 1), outside * circ);\n\n// 7. Bypass\nout1 = mix(masked, sample(in1, norm), bypass);",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										80.0,
										550.0,
										380.0
									]
								}
							},
							{
								"box": {
									"id": "gen-obj-3",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22.0,
										490.0,
										35.0,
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
										"gen-obj-2",
										0
									],
									"source": [
										"gen-obj-1",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-3",
										0
									],
									"source": [
										"gen-obj-2",
										0
									]
								}
							}
						]
					},
					"patching_rect": [
						960.0,
						450.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_stereo_pix @type char",
					"varname": "#0_stereo_pix"
				}
			},
			{
				"box": {
					"id": "obj-6",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						1572.2849891178812,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "stereo_autopattr"
				}
			},
			{
				"box": {
					"id": "obj-9",
					"maxclass": "panel",
					"angle": 270.0,
					"background": 1,
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						1.0
					],
					"border": 1,
					"bordercolor": [
						0.0,
						0.03529411765,
						0.2274509804,
						1.0
					],
					"mode": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1352.2849891178812,
						260.0,
						160.0,
						102.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						159.5,
						230.0
					],
					"proportion": 0.5
				}
			},
			{
				"box": {
					"id": "obj-10",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1572.2849891178812,
						200.0,
						80.0,
						21.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.5,
						1.0,
						112.0,
						21.0
					],
					"text": "Stereo Projection",
					"linecount": 2
				}
			},
			{
				"box": {
					"id": "obj-19f",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Takes texture",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1572.2849891178812,
						232.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						6.0,
						5.0,
						5.0
					],
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "obj-19g",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Outputs texture",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1572.2849891178812,
						244.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						13.0,
						5.0,
						5.0
					],
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "lon",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_stereo_pix::lon",
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						182.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "lon",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "lon",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "lon"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "lon",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-22",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						145.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-5.5,
						164.0,
						50.0,
						18.0
					],
					"text": "Lon",
					"varname": "lbl_lon",
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "obj-23",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "lat",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_stereo_pix::lat",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						182.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "lat",
							"parameter_mmax": 1.0,
							"parameter_mmin": -1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "lat",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "lat"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "lat",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-25",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						255.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						31.5,
						164.0,
						50.0,
						18.0
					],
					"text": "Lat",
					"varname": "lbl_lat",
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "obj-26",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "spin",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_stereo_pix::spin",
					"parameter_enable": 1,
					"patching_rect": [
						376.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						182.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "spin",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "spin",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "spin"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "spin",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-28",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						365.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						68.5,
						164.0,
						50.0,
						18.0
					],
					"text": "Spin",
					"varname": "lbl_spin",
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "obj-29",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "proj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_stereo_pix::proj",
					"parameter_enable": 1,
					"patching_rect": [
						486.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						182.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "proj",
							"parameter_mmax": 2.0,
							"parameter_mmin": -2.0,
							"parameter_modmode": 3,
							"parameter_shortname": "proj",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "proj"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "proj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-31",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						475.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						105.5,
						164.0,
						50.0,
						18.0
					],
					"text": "Proj",
					"varname": "lbl_proj",
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.text",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"patching_rect": [
						592.5,
						250.0,
						35.0,
						17.0
					],
					"presentation": 1,
					"presentation_rect": [
						36.0,
						21.0,
						70.0,
						16.0
					],
					"text": "full",
					"texton": "mask",
					"saved_attribute_attributes": {
						"bordercolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_enum": [
								"val1",
								"val2"
							],
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "circ",
							"parameter_mmax": 1,
							"parameter_modmode": 0,
							"parameter_shortname": "circ",
							"parameter_speedlim": 0.0,
							"parameter_type": 2
						}
					},
					"varname": "circ",
					"activebgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activebgoncolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"activetextoncolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"bordercolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"rounded": 4.0
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "circ",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						790.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "jsui",
					"filename": "bypass_toggle.js",
					"hint": "Bypass",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"presentation": 1,
					"patching_rect": [
						51.0,
						250.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						138.0,
						5.0,
						18.0,
						12.0
					],
					"valuepopuplabel": 1,
					"varname": "bypass",
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_invisible": 1,
							"parameter_longname": "bypass",
							"parameter_modmode": 4,
							"parameter_shortname": "bypass",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					}
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "bypass",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-graph",
					"maxclass": "jsui",
					"filename": "f_panel_graph.js",
					"jsarguments": [
						"stereo",
						0.0,
						120.0,
						147.5,
						"inline"
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "graph",
					"patching_rect": [
						380.0,
						1242.0,
						159.5,
						132.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						40.0,
						147.5,
						120.0
					]
				}
			},
			{
				"box": {
					"id": "obj-menulabel-circ",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						612.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						19.0,
						30.0,
						18.0
					],
					"text": "Circ",
					"varname": "lbl_circ",
					"textjustification": 0
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						51.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_lon",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
						310.0,
						54.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_lat",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						54.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_spin",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						376.5,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_proj",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						486.5,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_circ",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						592.5,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_bypass",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_lon",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_lat",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_spin",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_proj",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_circ",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r6"
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"obj-1",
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
						"obj-5",
						0
					],
					"midpoints": [
						39.5,
						98.0,
						28.0,
						98.0,
						28.0,
						444.0,
						969.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-3",
						2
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
						"obj-5",
						0
					],
					"destination": [
						"obj-2",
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
						"obj-35",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						1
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
						"obj-4",
						2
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
						"obj-4",
						3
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
						"obj-4",
						4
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
						"obj-4",
						5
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
						"obj-35",
						0
					],
					"destination": [
						"rt-s1",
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
						"rt-s2",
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
						"rt-s3",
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
						"rt-s4",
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
						"rt-s5",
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
						"rt-s6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r1",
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
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						443.0,
						969.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r2",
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
						"obj-5",
						0
					],
					"midpoints": [
						199.5,
						443.0,
						969.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r3",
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
						"obj-5",
						0
					],
					"midpoints": [
						349.5,
						443.0,
						969.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r4",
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
						"obj-5",
						0
					],
					"midpoints": [
						499.5,
						443.0,
						969.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r5",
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
						"obj-5",
						0
					],
					"midpoints": [
						649.5,
						443.0,
						969.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r6",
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
						"obj-5",
						0
					],
					"midpoints": [
						799.5,
						443.0,
						969.5,
						443.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"lon",
				"lon",
				0
			],
			"obj-23": [
				"lat",
				"lat",
				0
			],
			"obj-26": [
				"spin",
				"spin",
				0
			],
			"obj-29": [
				"proj",
				"proj",
				0
			],
			"obj-32": [
				"circ",
				"circ",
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
			"inherited_shortname": 1
		},
		"autosave": 0
	}
}