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
			80.0,
			80.0,
			1200.0,
			720.0
		],
		"openinpresentation": 1,
		"boxes": [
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
						20.0,
						20.0,
						156,
						182
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						156,
						182
					],
					"proportion": 0.5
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
						20.0,
						20.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						5.0,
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
						20.0,
						20.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						12.0,
						5.0,
						5.0
					],
					"rounded": 6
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
						20.0,
						20.0,
						80.0,
						21.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.5,
						0.0,
						92.0,
						21.0
					],
					"text": "Attractor"
				}
			},
			{
				"box": {
					"id": "bypass",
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
						134.0,
						5.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						134.0,
						5.0,
						18.0,
						12.0
					],
					"valuepopuplabel": 1,
					"varname": "bypass"
				}
			},
			{
				"box": {
					"id": "c_circuit",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "which circuit",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						50.0,
						80.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						48,
						22,
						100,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Chua",
								"Duffing",
								"Lorenz"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "circuit",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "circuit",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "circuit"
				}
			},
			{
				"box": {
					"id": "c_gray",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "color of the figure; gray for coloring downstream",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						100.0,
						80.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						48,
						41,
						100,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Warm",
								"Gray"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "gray",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "gray",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "gray"
				}
			},
			{
				"box": {
					"id": "c_hz",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Hz; messages: hz, note",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						150.0,
						80.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						14,
						78,
						27,
						43
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								220.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "hz",
							"parameter_mmax": 1000.0,
							"parameter_mmin": 40.0,
							"parameter_modmode": 3,
							"parameter_exponent": 2.5,
							"parameter_shortname": "hz",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "hz"
				}
			},
			{
				"box": {
					"id": "l_hz",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						800,
						20,
						50,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						2.5,
						60,
						50,
						18
					],
					"text": "Pitch",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "c_chaos",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "steady tone, doubled, chaos",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						200.0,
						80.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						64,
						78,
						27,
						43
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.15
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "chaos",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "chaos",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "chaos"
				}
			},
			{
				"box": {
					"id": "l_chaos",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						850,
						20,
						50,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						52.5,
						60,
						50,
						18
					],
					"text": "Chaos",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "c_bright",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "adds overtones",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						250.0,
						80.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						114,
						78,
						27,
						43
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
							"parameter_longname": "bright",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "bright",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "bright"
				}
			},
			{
				"box": {
					"id": "l_bright",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900,
						20,
						50,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						102.5,
						60,
						50,
						18
					],
					"text": "Bright",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "c_fade",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "how long old light stays",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						300.0,
						80.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4,
						138,
						34,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "fade",
							"parameter_mmax": 4.0,
							"parameter_mmin": 0.25,
							"parameter_modmode": 3,
							"parameter_shortname": "fade",
							"parameter_type": 0,
							"parameter_unitstyle": 1,
							"parameter_exponent": 2.0
						}
					},
					"varname": "fade"
				}
			},
			{
				"box": {
					"id": "l_fade",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						950,
						20,
						40,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						1.0,
						122,
						40,
						18
					],
					"text": "Fade",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "c_size",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "size of the figure",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						350.0,
						80.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						42,
						138,
						34,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "size",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.2,
							"parameter_modmode": 3,
							"parameter_shortname": "size",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "size"
				}
			},
			{
				"box": {
					"id": "l_size",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1000,
						20,
						40,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						39.0,
						122,
						40,
						18
					],
					"text": "Size",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "c_push",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "how hard the picture at inlet 1 pushes the circuit",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						400.0,
						80.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80,
						138,
						34,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "push",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "push",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "push"
				}
			},
			{
				"box": {
					"id": "l_push",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1050,
						20,
						40,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						77.0,
						122,
						40,
						18
					],
					"text": "Push",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "c_level",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "loudness of outlets 1 and 2",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						450.0,
						80.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						118,
						138,
						34,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.25
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "level",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "level",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "level"
				}
			},
			{
				"box": {
					"id": "l_level",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100,
						20,
						40,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						115.0,
						122,
						40,
						18
					],
					"text": "Level",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "l_circuit",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700,
						111,
						44,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						4,
						21,
						44,
						18
					],
					"text": "Circuit",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5
				}
			},
			{
				"box": {
					"id": "l_gray",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700,
						130,
						44,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						4,
						40,
						44,
						18
					],
					"text": "Color",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5
				}
			},
			{
				"box": {
					"id": "note",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700,
						60,
						150,
						18
					],
					"presentation": 1,
					"presentation_rect": [
						3,
						162,
						150,
						18
					],
					"text": "",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"textcolor": [
						0.9,
						0.55,
						0.2,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "in0",
					"maxclass": "inlet",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						20,
						20,
						30,
						30
					],
					"outlettype": [
						""
					],
					"comment": "control: circuit, chaos, hz, note, bright, fade, size, push, level, gray, bypass"
				}
			},
			{
				"box": {
					"id": "in1",
					"maxclass": "inlet",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						700,
						300,
						30,
						30
					],
					"outlettype": [
						""
					],
					"comment": "picture that pushes the circuit (optional)"
				}
			},
			{
				"box": {
					"id": "route",
					"maxclass": "newobj",
					"numinlets": 12,
					"numoutlets": 12,
					"patching_rect": [
						20,
						60,
						560,
						22
					],
					"outlettype": [
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						""
					],
					"text": "route circuit chaos hz note bright fade size push level gray bypass"
				}
			},
			{
				"box": {
					"id": "mtof",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						250,
						90,
						40,
						22
					],
					"outlettype": [
						""
					],
					"text": "mtof"
				}
			},
			{
				"box": {
					"id": "js",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 5,
					"patching_rect": [
						220,
						360,
						130,
						22
					],
					"outlettype": [
						"",
						"",
						"",
						"",
						""
					],
					"text": "v8 f_attractor.js #0"
				}
			},
			{
				"box": {
					"id": "p_circuit",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20,
						130,
						97,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend circuit"
				}
			},
			{
				"box": {
					"id": "p_gray",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						120,
						130,
						78,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend gray"
				}
			},
			{
				"box": {
					"id": "p_hz",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						220,
						130,
						65,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend hz"
				}
			},
			{
				"box": {
					"id": "p_chaos",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						320,
						130,
						84,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend chaos"
				}
			},
			{
				"box": {
					"id": "p_bright",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						420,
						130,
						91,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend bright"
				}
			},
			{
				"box": {
					"id": "p_fade",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20,
						160,
						78,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend fade"
				}
			},
			{
				"box": {
					"id": "p_size",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						120,
						160,
						78,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend size"
				}
			},
			{
				"box": {
					"id": "p_push",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						220,
						160,
						78,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend push"
				}
			},
			{
				"box": {
					"id": "p_level",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						320,
						160,
						84,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend level"
				}
			},
			{
				"box": {
					"id": "p_bypass",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						420,
						160,
						91,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend bypass"
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						620,
						100,
						52,
						22
					],
					"outlettype": [
						"bang"
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "dl",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						620,
						130,
						52,
						22
					],
					"outlettype": [
						"bang"
					],
					"text": "deferlow"
				}
			},
			{
				"box": {
					"id": "ap",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"patching_rect": [
						620,
						160,
						58,
						22
					],
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"text": "autopattr",
					"varname": "attractor_autopattr"
				}
			},
			{
				"box": {
					"id": "buf_tab",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						420,
						330,
						170,
						22
					],
					"outlettype": [
						"float",
						"bang"
					],
					"text": "buffer~ #0_att_tab 100 5"
				}
			},
			{
				"box": {
					"id": "buf_st",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						600,
						330,
						170,
						22
					],
					"outlettype": [
						"float",
						"bang"
					],
					"text": "buffer~ #0_att_st 100 5"
				}
			},
			{
				"box": {
					"id": "buf_pic",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						780,
						330,
						170,
						22
					],
					"outlettype": [
						"float",
						"bang"
					],
					"text": "buffer~ #0_att_pic 100 1"
				}
			},
			{
				"box": {
					"id": "circ",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 5,
					"patching_rect": [
						220,
						400,
						250,
						22
					],
					"outlettype": [
						"signal",
						"signal",
						"signal",
						"signal",
						"signal"
					],
					"text": "gen~",
					"patcher": {
						"fileversion": 1,
						"appversion": {
							"major": 9,
							"minor": 1,
							"revision": 4,
							"architecture": "x64",
							"modernui": 1
						},
						"classnamespace": "dsp.gen",
						"rect": [
							100,
							100,
							720,
							620
						],
						"boxes": [
							{
								"box": {
									"id": "g-in0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										20,
										35,
										22
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "g-code",
									"maxclass": "codebox",
									"code": "// f_attractor: the circuit, for gen~ (tasks.md T013). Follows tests/modules/attractor/attractor_mirror.py, kernel(), sample for sample.\n// out1, out2: the audio outlets (after Level). out3, out4: the same pair before Level, which the figure is drawn from. out5: restarts so far.\n// att_tab: buffer~, 5 channels (number, rate, gain L, gain R, settled peak), circuit k at samples k*401 to k*401+400.\n// att_st: buffer~, 5 channels (x, y, z, DC left, DC right), circuit k at samples k*41 to k*41+40.\n// att_pic: buffer~, 1 channel, the small picture's brightness, 128 x 72, rows from the top.\n// The patch names the three buffers by message (att_tab <name>), one set an instance; the script fills them.\nrk_chua(x, y, z, p, h, u) {\n\ta = p * (y - x - (-0.72245 * x - 0.20798 * (abs(x + 1) - abs(x - 1)))) + u;\n\tb = x - y + z;\n\tc = -14.79032 * y - 0.01607 * z;\n\tx2 = x + h / 2 * a;\n\ty2 = y + h / 2 * b;\n\tz2 = z + h / 2 * c;\n\td = p * (y2 - x2 - (-0.72245 * x2 - 0.20798 * (abs(x2 + 1) - abs(x2 - 1)))) + u;\n\tee = x2 - y2 + z2;\n\tg = -14.79032 * y2 - 0.01607 * z2;\n\tx3 = x + h / 2 * d;\n\ty3 = y + h / 2 * ee;\n\tz3 = z + h / 2 * g;\n\tl = p * (y3 - x3 - (-0.72245 * x3 - 0.20798 * (abs(x3 + 1) - abs(x3 - 1)))) + u;\n\tm = x3 - y3 + z3;\n\tn = -14.79032 * y3 - 0.01607 * z3;\n\tx4 = x + h * l;\n\ty4 = y + h * m;\n\tz4 = z + h * n;\n\tq = p * (y4 - x4 - (-0.72245 * x4 - 0.20798 * (abs(x4 + 1) - abs(x4 - 1)))) + u;\n\tr = x4 - y4 + z4;\n\ts = -14.79032 * y4 - 0.01607 * z4;\n\treturn x + h / 6 * (a + 2 * d + 2 * l + q), y + h / 6 * (b + 2 * ee + 2 * m + r), z + h / 6 * (c + 2 * g + 2 * n + s);\n}\n\nrk_duffing(x, y, z, p, h, u) {\n\ta = y;\n\tb = -0.3 * y + x - x * x * x + p * cos(z) + u;\n\tx2 = x + h / 2 * a;\n\ty2 = y + h / 2 * b;\n\tz2 = z + h / 2 * 1.2;\n\td = y2;\n\tee = -0.3 * y2 + x2 - x2 * x2 * x2 + p * cos(z2) + u;\n\tx3 = x + h / 2 * d;\n\ty3 = y + h / 2 * ee;\n\tl = y3;\n\tm = -0.3 * y3 + x3 - x3 * x3 * x3 + p * cos(z2) + u;\n\tx4 = x + h * l;\n\ty4 = y + h * m;\n\tz4 = z + h * 1.2;\n\tq = y4;\n\tr = -0.3 * y4 + x4 - x4 * x4 * x4 + p * cos(z4) + u;\n\treturn x + h / 6 * (a + 2 * d + 2 * l + q), y + h / 6 * (b + 2 * ee + 2 * m + r), mod(z + h / 6 * (1.2 + 2 * 1.2 + 2 * 1.2 + 1.2), twopi);\n}\n\nrk_lorenz(x, y, z, p, h, u) {\n\ta = 10 * (y - x);\n\tb = x * (p - z) - y + u;\n\tc = x * y - 8 / 3 * z;\n\tx2 = x + h / 2 * a;\n\ty2 = y + h / 2 * b;\n\tz2 = z + h / 2 * c;\n\td = 10 * (y2 - x2);\n\tee = x2 * (p - z2) - y2 + u;\n\tg = x2 * y2 - 8 / 3 * z2;\n\tx3 = x + h / 2 * d;\n\ty3 = y + h / 2 * ee;\n\tz3 = z + h / 2 * g;\n\tl = 10 * (y3 - x3);\n\tm = x3 * (p - z3) - y3 + u;\n\tn = x3 * y3 - 8 / 3 * z3;\n\tx4 = x + h * l;\n\ty4 = y + h * m;\n\tz4 = z + h * n;\n\tq = 10 * (y4 - x4);\n\tr = x4 * (p - z4) - y4 + u;\n\ts = x4 * y4 - 8 / 3 * z4;\n\treturn x + h / 6 * (a + 2 * d + 2 * l + q), y + h / 6 * (b + 2 * ee + 2 * m + r), z + h / 6 * (c + 2 * g + 2 * n + s);\n}\n\nBuffer att_tab;\nBuffer att_st;\nBuffer att_pic;\nData need(512);\nData held(512);\nData dl(512);\nData dr(512);\n\nParam chaos(0.15);\nParam hz(220);\nParam circuit(0);\nParam bright(0);\nParam level(0.25);\nParam push_amt(0);\nParam figsize(1);\nParam aspect(1.7777777777777777);\nParam bypass_gate(0);\n\nHistory started(0);\nHistory vx(0);\nHistory vy(0);\nHistory vz(0);\nHistory dcl(0);\nHistory dcr(0);\nHistory fade(0);\nHistory smoothed(0);\nHistory cur(0);\nHistory leaving(0);\nHistory restarts(0);\nHistory lg(1);\nHistory li(0);\nHistory lsum(0);\nHistory dial_held(0);\nHistory hz_held(220);\nHistory pen_x(0);\nHistory pen_y(0);\nHistory lv(0);\nHistory pv(0);\nHistory live(0);\nHistory a0(0);\nHistory a1(0);\nHistory a2(0);\nHistory a3(0);\nHistory a4(0);\nHistory a5(0);\nHistory a6(0);\nHistory b0(0);\nHistory b1(0);\nHistory b2(0);\nHistory b3(0);\nHistory b4(0);\nHistory b5(0);\nHistory b6(0);\n\nol = 0;\nor2 = 0;\nfl = 0;\nfr2 = 0;\n\n// nothing runs until the script has filled the tables\nif (peek(att_tab, 0, 0) > 1) {\n\tg4 = 1 - exp(-1 / (0.004 * samplerate));\n\tdcg = 1 - exp(-twopi * 8 / samplerate);\n\trel = 1 - exp(-1 / (0.06 * samplerate));\n\tlook = min(floor(0.002 * samplerate + 0.5), 512);\n\n\tdial = clamp(chaos, 0, 1);\n\tnote = hz_held;\n\tif (hz > 0) {\n\t\tnote = hz;\n\t}\n\tdial_held = dial;\n\thz_held = note;\n\n\tk = cur;\n\twant = floor(clamp(circuit, 0, 2) + 0.5);\n\tgoing = leaving;\n\tf = fade;\n\twas_smoothed = smoothed;\n\treload = 0;\n\tif (started == 0) {\n\t\tfor (i = 0; i < look; i += 1) {\n\t\t\tpoke(need, 1, i);\n\t\t\tpoke(held, 1, i);\n\t\t\tpoke(dl, 0, i);\n\t\t\tpoke(dr, 0, i);\n\t\t}\n\t\tk = want;\n\t\tf = 0;\n\t\treload = 1;\n\t\tlg = 1;\n\t\tli = 0;\n\t\tlsum = look;\n\t\tlv = level;\n\t\tpv = push_amt;\n\t\tlive = switch(bypass_gate > 0.5, 0, 1);\n\t\tstarted = 1;\n\t}\n\tif (want != k) {\n\t\tgoing = 1;\n\t}\n\tif (going > 0 && f <= 0) {\n\t\tk = want;\n\t\tgoing = 0;\n\t\twas_smoothed = 0;\n\t\treload = 1;\n\t}\n\n\t// the dial's tables, blended by hand\n\tv = dial * 400;\n\tj = min(floor(v), 399);\n\tfrc = v - j;\n\tcell_at = k * 401 + j;\n\tt0 = peek(att_tab, cell_at, 0) + frc * (peek(att_tab, cell_at + 1, 0) - peek(att_tab, cell_at, 0));\n\tt1 = peek(att_tab, cell_at, 1) + frc * (peek(att_tab, cell_at + 1, 1) - peek(att_tab, cell_at, 1));\n\tt2 = peek(att_tab, cell_at, 2) + frc * (peek(att_tab, cell_at + 1, 2) - peek(att_tab, cell_at, 2));\n\tt3 = peek(att_tab, cell_at, 3) + frc * (peek(att_tab, cell_at + 1, 3) - peek(att_tab, cell_at, 3));\n\tt4 = peek(att_tab, cell_at, 4) + frc * (peek(att_tab, cell_at + 1, 4) - peek(att_tab, cell_at, 4));\n\tt5 = clamp(bright, 0, 1);\n\tt6 = note;\n\tq0 = t0;\n\tq1 = t1;\n\tq2 = t2;\n\tq3 = t3;\n\tq4 = t4;\n\tq5 = t5;\n\tq6 = t6;\n\tr0 = t0;\n\tr1 = t1;\n\tr2 = t2;\n\tr3 = t3;\n\tr4 = t4;\n\tr5 = t5;\n\tr6 = t6;\n\tif (was_smoothed > 0) {\n\t\tq0 = a0;\n\t\tq1 = a1;\n\t\tq2 = a2;\n\t\tq3 = a3;\n\t\tq4 = a4;\n\t\tq5 = a5;\n\t\tq6 = a6;\n\t\tr0 = b0;\n\t\tr1 = b1;\n\t\tr2 = b2;\n\t\tr3 = b3;\n\t\tr4 = b4;\n\t\tr5 = b5;\n\t\tr6 = b6;\n\t}\n\tq0 = q0 + g4 * (t0 - q0);\n\tq1 = q1 + g4 * (t1 - q1);\n\tq2 = q2 + g4 * (t2 - q2);\n\tq3 = q3 + g4 * (t3 - q3);\n\tq4 = q4 + g4 * (t4 - q4);\n\tq5 = q5 + g4 * (t5 - q5);\n\tq6 = q6 + g4 * (t6 - q6);\n\tr0 = r0 + g4 * (q0 - r0);\n\tr1 = r1 + g4 * (q1 - r1);\n\tr2 = r2 + g4 * (q2 - r2);\n\tr3 = r3 + g4 * (q3 - r3);\n\tr4 = r4 + g4 * (q4 - r4);\n\tr5 = r5 + g4 * (q5 - r5);\n\tr6 = r6 + g4 * (q6 - r6);\n\ta0 = q0;\n\ta1 = q1;\n\ta2 = q2;\n\ta3 = q3;\n\ta4 = q4;\n\ta5 = q5;\n\ta6 = q6;\n\tb0 = r0;\n\tb1 = r1;\n\tb2 = r2;\n\tb3 = r3;\n\tb4 = r4;\n\tb5 = r5;\n\tb6 = r6;\n\tsmoothed = 1;\n\th = r6 / (r1 * samplerate * 4);\n\n\t// the circuit's stored settled state, for a start or a switch\n\tsi = k * 41 + floor(dial * 40 + 0.5);\n\tx = vx;\n\ty = vy;\n\tz = vz;\n\tcl = dcl;\n\tcr = dcr;\n\tif (reload > 0) {\n\t\tx = peek(att_st, si, 0);\n\t\ty = peek(att_st, si, 1);\n\t\tz = peek(att_st, si, 2);\n\t\tcl = peek(att_st, si, 3);\n\t\tcr = peek(att_st, si, 4);\n\t}\n\n\t// push by the brightness under the pen\n\tpv = pv + g4 * (push_amt - pv);\n\tu = 0;\n\tif (pv > 0.00001) {\n\t\tsc = switch(k > 1.5, 0.833, 1.083) * figsize;\n\t\tamt = switch(k > 1.5, 150, switch(k > 0.5, 0.05, 0.15));\n\t\tpa = min(max((0.5 + pen_x * sc / aspect) * 127, 0), 126.999);\n\t\tpc = min(max((0.5 - pen_y * sc) * 71, 0), 70.999);\n\t\tia = floor(pa);\n\t\tic = floor(pc);\n\t\twa = pa - ia;\n\t\twc = pc - ic;\n\t\ttop = peek(att_pic, ic * 128 + ia, 0) * (1 - wa) + peek(att_pic, ic * 128 + ia + 1, 0) * wa;\n\t\tbot = peek(att_pic, ic * 128 + 128 + ia, 0) * (1 - wa) + peek(att_pic, ic * 128 + 128 + ia + 1, 0) * wa;\n\t\tu = pv * amt * (top * (1 - wc) + bot * wc);\n\t}\n\n\t// four steps of the chosen circuit; a voltage that is not a number, or far out of reach, restarts it\n\trx = switch(k > 1.5, 480, switch(k > 0.5, 14.4, 20.8));\n\try = switch(k > 1.5, 1200, switch(k > 0.5, 17.6, 5.6));\n\t// Duffing's z is a phase under twopi. Keep every whole number here under 2 to the 31: 8000000000 restarted Duffing on every sample in Max (2026-12-27)\n\trz = switch(k > 1.5, 4000, switch(k > 0.5, 1000, 32));\n\tbad = 0;\n\tml = 0;\n\tmr = 0;\n\tnx = 0;\n\tny = 0;\n\tnz = 0;\n\tfor (i = 0; i < 4; i += 1) {\n\t\tif (bad == 0) {\n\t\t\tif (k < 0.5) {\n\t\t\t\tnx, ny, nz = rk_chua(x, y, z, r0, h, u);\n\t\t\t} else if (k < 1.5) {\n\t\t\t\tnx, ny, nz = rk_duffing(x, y, z, r0, h, u);\n\t\t\t} else {\n\t\t\t\tnx, ny, nz = rk_lorenz(x, y, z, r0, h, u);\n\t\t\t}\n\t\t\tx = nx;\n\t\t\ty = ny;\n\t\t\tz = nz;\n\t\t\tif (abs(x) < rx && abs(y) < ry && abs(z) < rz) {\n\t\t\t\tml = ml + x / 4;\n\t\t\t\tmr = mr + switch(k > 1.5, z, y) / 4;\n\t\t\t} else {\n\t\t\t\tbad = 1;\n\t\t\t}\n\t\t}\n\t}\n\tif (bad > 0) {\n\t\tx = peek(att_st, si, 0);\n\t\ty = peek(att_st, si, 1);\n\t\tz = peek(att_st, si, 2);\n\t\tcl = peek(att_st, si, 3);\n\t\tcr = peek(att_st, si, 4);\n\t\tf = 0;\n\t\trestarts = restarts + 1;\n\t\tml = x;\n\t\tmr = switch(k > 1.5, z, y);\n\t}\n\tvx = x;\n\tvy = y;\n\tvz = z;\n\tcl = cl + dcg * (ml - cl);\n\tcr = cr + dcg * (mr - cr);\n\tdcl = cl;\n\tdcr = cr;\n\n\t// 5 ms out, 10 ms in\n\tif (going > 0) {\n\t\tf = max(0, f - 1 / (0.005 * samplerate));\n\t} else {\n\t\tf = min(1, f + 1 / (0.01 * samplerate));\n\t}\n\tfade = f;\n\tcur = k;\n\tleaving = going;\n\tsn = sin(halfpi * f);\n\tenv = sn * sn;\n\tyl = r2 * (ml - cl) * env;\n\tyr = r3 * (mr - cr) * env;\n\n\t// limiter, 2 ms look-ahead: lowest gain needed over the window, released slowly, averaged over the window\n\tc = li;\n\tpeak = max(abs(yl), abs(yr));\n\tpoke(need, min(1, 1.15 * r4 / (peak + 0.000000000001)), c);\n\tlow = 1;\n\tfor (i = 0; i < look; i += 1) {\n\t\tlow = min(low, peek(need, i, 0));\n\t}\n\tg = lg;\n\tif (low < g) {\n\t\tg = low;\n\t} else {\n\t\tg = g + rel * (low - g);\n\t}\n\tlg = g;\n\ts2 = lsum + (g - peek(held, c, 0));\n\tlsum = s2;\n\tpoke(held, g, c);\n\tpoke(dl, yl, c);\n\tpoke(dr, yr, c);\n\tc = c + 1;\n\tif (c >= look) {\n\t\tc = 0;\n\t}\n\tli = c;\n\tgn = s2 / look;\n\tyl = peek(dl, c, 0) * gn;\n\tyr = peek(dr, c, 0) * gn;\n\n\t// Bright: a fold, its level made up from the formula for a sine (J0 by its series)\n\tamp = 0.2 * pow(13, r5);\n\tterm = 1;\n\tbessel = 1;\n\targ = 0 - amp * amp;\n\tfor (i = 1; i < 16; i += 1) {\n\t\tterm = term * arg / (i * i);\n\t\tbessel = bessel + term;\n\t}\n\tfg = amp / (0.16 * sqrt2);\n\tfs = 0.16 / sqrt((1 - bessel) / 2);\n\tfl = sin(yl * fg) * fs;\n\tfr2 = sin(yr * fg) * fs;\n\tpen_x = fl;\n\tpen_y = fr2;\n\n\t// bypass fades the sound out; Level; the ceiling\n\tlv = lv + g4 * (level - lv);\n\tlive = clamp(live + switch(bypass_gate > 0.5, -1, 1) / (0.01 * samplerate), 0, 1);\n\topened = live;\n\tol = clamp(lv * fl, -0.9, 0.9) * opened;\n\tor2 = clamp(lv * fr2, -0.9, 0.9) * opened;\n}\nout1 = ol + in1 * 0;\nout2 = or2;\nout3 = fl;\nout4 = fr2;\nout5 = restarts;\n",
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 1,
									"numoutlets": 5,
									"outlettype": [
										"",
										"",
										"",
										"",
										""
									],
									"patching_rect": [
										22,
										60,
										640,
										460
									]
								}
							},
							{
								"box": {
									"id": "g-out0",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22,
										540,
										40,
										22
									],
									"text": "out 1"
								}
							},
							{
								"box": {
									"id": "g-out1",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										82,
										540,
										40,
										22
									],
									"text": "out 2"
								}
							},
							{
								"box": {
									"id": "g-out2",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										142,
										540,
										40,
										22
									],
									"text": "out 3"
								}
							},
							{
								"box": {
									"id": "g-out3",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										202,
										540,
										40,
										22
									],
									"text": "out 4"
								}
							},
							{
								"box": {
									"id": "g-out4",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										262,
										540,
										40,
										22
									],
									"text": "out 5"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g-in0",
										0
									],
									"destination": [
										"g-code",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										0
									],
									"destination": [
										"g-out0",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										1
									],
									"destination": [
										"g-out1",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										2
									],
									"destination": [
										"g-out2",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										3
									],
									"destination": [
										"g-out3",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										4
									],
									"destination": [
										"g-out4",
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
					"id": "outl",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						520,
						440,
						30,
						30
					],
					"comment": "left audio"
				}
			},
			{
				"box": {
					"id": "outr",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						580,
						440,
						30,
						30
					],
					"comment": "right audio"
				}
			},
			{
				"box": {
					"id": "draw",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						20,
						300,
						40,
						22
					],
					"outlettype": [
						""
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"id": "order",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20,
						330,
						40,
						22
					],
					"outlettype": [
						"bang",
						"bang"
					],
					"text": "t b b"
				}
			},
			{
				"box": {
					"id": "catch",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						220,
						440,
						130,
						22
					],
					"outlettype": [
						"jit_matrix",
						""
					],
					"text": "jit.catch~ 2 @mode 0"
				}
			},
			{
				"box": {
					"id": "pa",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						220,
						470,
						71,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend aud"
				}
			},
			{
				"box": {
					"id": "lb2",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						860,
						300,
						52,
						22
					],
					"outlettype": [
						"bang"
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "dsp",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"patching_rect": [
						860,
						330,
						58,
						22
					],
					"outlettype": [
						"int",
						"float",
						"int",
						"int"
					],
					"text": "dspstate~"
				}
			},
			{
				"box": {
					"id": "psr",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						960,
						360,
						65,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend sr"
				}
			},
			{
				"box": {
					"id": "sel",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						860,
						360,
						65,
						22
					],
					"outlettype": [
						"bang",
						"bang",
						""
					],
					"text": "select 0 1"
				}
			},
			{
				"box": {
					"id": "off",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						860,
						390,
						100,
						22
					],
					"outlettype": [
						""
					],
					"text": "set audio is off"
				}
			},
			{
				"box": {
					"id": "on",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						970,
						390,
						40,
						22
					],
					"outlettype": [
						""
					],
					"text": "set"
				}
			},
			{
				"box": {
					"id": "mesh",
					"maxclass": "newobj",
					"numinlets": 9,
					"numoutlets": 2,
					"patching_rect": [
						20,
						520,
						900,
						22
					],
					"outlettype": [
						"",
						""
					],
					"text": "jit.gl.mesh #0_attractor_node @smooth_shading 1 @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @cull_face 0 @transform_reset 2 @depth_enable 0 @blend_enable 1 @blend_mode 1 1"
				}
			},
			{
				"box": {
					"id": "node",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						20,
						550,
						600,
						22
					],
					"outlettype": [
						"jit_gl_texture",
						"",
						""
					],
					"text": "jit.gl.node vsynth @name #0_attractor_node @capture 1 @type float32 @adapt 0 @dim 640 640 @erase_color 0 0 0 0"
				}
			},
			{
				"box": {
					"id": "fade",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						20,
						580,
						430,
						22
					],
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name #0_attractor_fade @adapt 0 @dim 640 640 @type float32",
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
							100,
							100,
							720,
							620
						],
						"boxes": [
							{
								"box": {
									"id": "g-in0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										20,
										35,
										22
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "g-in1",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										82,
										20,
										35,
										22
									],
									"text": "in 2"
								}
							},
							{
								"box": {
									"id": "g-code",
									"maxclass": "codebox",
									"code": "// f_attractor: the last light dimmed, plus this frame's. in1: the lines as drawn. in2: the last result (through codebox_hold).\n// kr, kg, kb: what is left of the old light, per color; the new light gets the rest, so a steady figure keeps its brightness at any frame rate and Fade.\n// Blue goes first, so old light turns warm. A bad number is dropped, or the loop would keep it for good.\nParam kr(0.97);\nParam kg(0.95);\nParam kb(0.92);\n\npr = sample(in2, norm).x;\npg = sample(in2, norm).y;\npb = sample(in2, norm).z;\ngr = switch(abs(pr) < 100000, pr, 0) * kr + sample(in1, norm).x * (1 - kr);\ngg = switch(abs(pg) < 100000, pg, 0) * kg + sample(in1, norm).y * (1 - kg);\ngb = switch(abs(pb) < 100000, pb, 0) * kb + sample(in1, norm).z * (1 - kb);\nout1 = vec(gr, gg, gb, 1);\n",
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 2,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										60,
										640,
										460
									]
								}
							},
							{
								"box": {
									"id": "g-out0",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22,
										540,
										40,
										22
									],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g-in0",
										0
									],
									"destination": [
										"g-code",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-in1",
										0
									],
									"destination": [
										"g-code",
										1
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										0
									],
									"destination": [
										"g-out0",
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
					"id": "hold",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						480,
						580,
						430,
						22
					],
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name #0_attractor_hold @adapt 0 @dim 640 640 @type float32",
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
							100,
							100,
							720,
							620
						],
						"boxes": [
							{
								"box": {
									"id": "g-in0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										20,
										35,
										22
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "g-code",
									"maxclass": "codebox",
									"code": "// f_attractor: keeps the faded light for the next frame.\nout1 = sample(in1, norm);\n",
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										60,
										640,
										460
									]
								}
							},
							{
								"box": {
									"id": "g-out0",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22,
										540,
										40,
										22
									],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g-in0",
										0
									],
									"destination": [
										"g-code",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										0
									],
									"destination": [
										"g-out0",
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
					"id": "look",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20,
						610,
						430,
						22
					],
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name #0_attractor_look @adapt 0 @dim 640 640 @type float32",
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
							100,
							100,
							720,
							620
						],
						"boxes": [
							{
								"box": {
									"id": "g-in0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										20,
										35,
										22
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "g-code",
									"maxclass": "codebox",
									"code": "// f_attractor: light to screen brightness. gray 1: for coloring downstream. bypass_gate 1: black.\nParam gray(0);\nParam bypass_gate(0);\n\nlr = sample(in1, norm).x;\nlg = sample(in1, norm).y;\nlb = sample(in1, norm).z;\nmono = lr * 0.299 + lg * 0.587 + lb * 0.114;\nkept = switch(bypass_gate > 0.5, 0, 1);\noutr = (1 - exp(0 - switch(gray > 0.5, mono, lr))) * kept;\noutg = (1 - exp(0 - switch(gray > 0.5, mono, lg))) * kept;\noutb = (1 - exp(0 - switch(gray > 0.5, mono, lb))) * kept;\nout1 = vec(outr, outg, outb, 1);\n",
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										60,
										640,
										460
									]
								}
							},
							{
								"box": {
									"id": "g-out0",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22,
										540,
										40,
										22
									],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g-in0",
										0
									],
									"destination": [
										"g-code",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										0
									],
									"destination": [
										"g-out0",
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
					"id": "out0",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20,
						650,
						30,
						30
					],
					"comment": "texture out"
				}
			},
			{
				"box": {
					"id": "rdim",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						960,
						500,
						40,
						22
					],
					"outlettype": [
						""
					],
					"text": "r dim"
				}
			},
			{
				"box": {
					"id": "lb3",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1060,
						500,
						52,
						22
					],
					"outlettype": [
						"bang"
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "d0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1060,
						530,
						80,
						22
					],
					"outlettype": [
						""
					],
					"text": "dim 640 640"
				}
			},
			{
				"box": {
					"id": "inst",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						700,
						340,
						65,
						22
					],
					"outlettype": [
						"",
						""
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "pic",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						700,
						370,
						430,
						22
					],
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name #0_attractor_pic @adapt 0 @dim 128 72 @type float32",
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
							100,
							100,
							720,
							620
						],
						"boxes": [
							{
								"box": {
									"id": "g-in0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										20,
										35,
										22
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "g-code",
									"maxclass": "codebox",
									"code": "// f_attractor: the picture the push reads, as brightness on a 128 x 72 grid (the pix's dim). in1: the picture inlet.\nacc = 0;\nfor (j = 0; j < 4; j += 1) {\n\tfor (i = 0; i < 4; i += 1) {\n\t\ttu = norm.x + ((i + 0.5) / 4 - 0.5) / 128;\n\t\ttv = norm.y + ((j + 0.5) / 4 - 0.5) / 72;\n\t\tacc += sample(in1, vec(tu, tv)).x * 0.299 + sample(in1, vec(tu, tv)).y * 0.587 + sample(in1, vec(tu, tv)).z * 0.114;\n\t}\n}\nv = acc / 16;\nout1 = vec(v, v, v, 1);\n",
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22,
										60,
										640,
										460
									]
								}
							},
							{
								"box": {
									"id": "g-out0",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22,
										540,
										40,
										22
									],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"g-in0",
										0
									],
									"destination": [
										"g-code",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"g-code",
										0
									],
									"destination": [
										"g-out0",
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
					"id": "rd",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						700,
						400,
						220,
						22
					],
					"outlettype": [
						"jit_matrix",
						""
					],
					"text": "jit.gl.asyncread vsynth @enable 1"
				}
			},
			{
				"box": {
					"id": "pp",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						700,
						430,
						71,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend pic"
				}
			},
			{
				"box": {
					"id": "obj-11",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						50.0,
						60.0,
						22.0
					],
					"text": "loadbang"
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
						600.0,
						80.0,
						180.0,
						22.0
					],
					"text": "getattr presentation_rect"
				}
			},
			{
				"box": {
					"id": "obj-13",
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
						600.0,
						110.0,
						80.0,
						22.0
					],
					"text": "thispatcher"
				}
			},
			{
				"box": {
					"id": "obj-14",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						600.0,
						140.0,
						60.0,
						22.0
					],
					"text": "zl slice 2"
				}
			},
			{
				"box": {
					"id": "obj-15",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						170.0,
						80.0,
						22.0
					],
					"text": "prepend tam"
				}
			},
			{
				"box": {
					"id": "obj-16",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						200.0,
						100.0,
						22.0
					],
					"saved_object_attributes": {
						"filename": "moduleSize.js",
						"parameter_enable": 0
					},
					"text": "js moduleSize.js"
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"in0",
						0
					],
					"destination": [
						"route",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						0
					],
					"destination": [
						"c_circuit",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						1
					],
					"destination": [
						"c_chaos",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						2
					],
					"destination": [
						"c_hz",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						3
					],
					"destination": [
						"mtof",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mtof",
						0
					],
					"destination": [
						"c_hz",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						4
					],
					"destination": [
						"c_bright",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						5
					],
					"destination": [
						"c_fade",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						6
					],
					"destination": [
						"c_size",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						7
					],
					"destination": [
						"c_push",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						8
					],
					"destination": [
						"c_level",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						9
					],
					"destination": [
						"c_gray",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"route",
						10
					],
					"destination": [
						"bypass",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_circuit",
						0
					],
					"destination": [
						"p_circuit",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_circuit",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_gray",
						0
					],
					"destination": [
						"p_gray",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_gray",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_hz",
						0
					],
					"destination": [
						"p_hz",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_hz",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_chaos",
						0
					],
					"destination": [
						"p_chaos",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_chaos",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_bright",
						0
					],
					"destination": [
						"p_bright",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_bright",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_fade",
						0
					],
					"destination": [
						"p_fade",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_fade",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_size",
						0
					],
					"destination": [
						"p_size",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_size",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_push",
						0
					],
					"destination": [
						"p_push",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_push",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_level",
						0
					],
					"destination": [
						"p_level",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_level",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bypass",
						0
					],
					"destination": [
						"p_bypass",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_bypass",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"dl",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_circuit",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_gray",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_hz",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_chaos",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_bright",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_fade",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_size",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_push",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dl",
						0
					],
					"destination": [
						"c_level",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						2
					],
					"destination": [
						"circ",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"draw",
						0
					],
					"destination": [
						"order",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"circ",
						2
					],
					"destination": [
						"catch",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"circ",
						3
					],
					"destination": [
						"catch",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"order",
						1
					],
					"destination": [
						"catch",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"catch",
						0
					],
					"destination": [
						"pa",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pa",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"order",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lb2",
						0
					],
					"destination": [
						"dsp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dsp",
						1
					],
					"destination": [
						"psr",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"psr",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dsp",
						0
					],
					"destination": [
						"sel",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sel",
						0
					],
					"destination": [
						"off",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sel",
						1
					],
					"destination": [
						"on",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"off",
						0
					],
					"destination": [
						"note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"on",
						0
					],
					"destination": [
						"note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						1
					],
					"destination": [
						"mesh",
						3
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						0
					],
					"destination": [
						"mesh",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"node",
						0
					],
					"destination": [
						"fade",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fade",
						0
					],
					"destination": [
						"hold",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hold",
						0
					],
					"destination": [
						"fade",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fade",
						0
					],
					"destination": [
						"look",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"look",
						0
					],
					"destination": [
						"out0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						3
					],
					"destination": [
						"fade",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						4
					],
					"destination": [
						"look",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"circ",
						0
					],
					"destination": [
						"outl",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"circ",
						1
					],
					"destination": [
						"outr",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lb3",
						0
					],
					"destination": [
						"d0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rdim",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d0",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rdim",
						0
					],
					"destination": [
						"node",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d0",
						0
					],
					"destination": [
						"node",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rdim",
						0
					],
					"destination": [
						"fade",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d0",
						0
					],
					"destination": [
						"fade",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rdim",
						0
					],
					"destination": [
						"hold",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d0",
						0
					],
					"destination": [
						"hold",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rdim",
						0
					],
					"destination": [
						"look",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d0",
						0
					],
					"destination": [
						"look",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"in1",
						0
					],
					"destination": [
						"inst",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"inst",
						0
					],
					"destination": [
						"pic",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pic",
						0
					],
					"destination": [
						"rd",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rd",
						0
					],
					"destination": [
						"pp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pp",
						0
					],
					"destination": [
						"js",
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
						"obj-14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-14",
						1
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
						"obj-16",
						0
					]
				}
			}
		],
		"parameters": {
			"c_circuit": [
				"circuit",
				"circuit",
				0
			],
			"c_gray": [
				"gray",
				"gray",
				0
			],
			"c_hz": [
				"hz",
				"hz",
				0
			],
			"c_chaos": [
				"chaos",
				"chaos",
				0
			],
			"c_bright": [
				"bright",
				"bright",
				0
			],
			"c_fade": [
				"fade",
				"fade",
				0
			],
			"c_size": [
				"size",
				"size",
				0
			],
			"c_push": [
				"push",
				"push",
				0
			],
			"c_level": [
				"level",
				"level",
				0
			],
			"inherited_shortname": 1
		},
		"autosave": 0
	}
}