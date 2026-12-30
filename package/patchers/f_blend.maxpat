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
					"comment": "blended texture",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1410.0,
						522.0,
						30.0,
						30.0
					],
					"hint": "The base (inlet 0) blended with the blend layer (inlet 1) by the chosen mode, times Master. Float32; clamped to 0..1 unless Range is Unbounded. Nothing on inlet 1: the base. Bypass: the base"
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
					"numoutlets": 7,
					"outlettype": [
						"",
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
						777.0,
						22.0
					],
					"text": "route in1 in2 master mode range_mode dissolve_share dissolve_seed"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 2,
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
									"id": "gen-obj-10",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										80.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "gen-obj-11",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										138.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 2"
								}
							},
							{
								"box": {
									"code": "// codebox_blend.gen -- f_blend: 26 image-editor blend modes of two textures, float32, one pass.\n// Blend formulas derived from W3C Compositing and Blending Level 1, Copyright (c) 2024 World Wide Web Consortium; see package/licenses/w3c-software-document.txt\n// Spec .specify/stable/f_blend/spec.md (G4 table); mirror tests/modules/blend/blend_mirror.py.\n//\n// Inputs: in1 = base a (inlet 0), in2 = blend layer b (inlet 1, via vs_inState; src_blend 0 = nothing connected).\n// result = B(a, b) * master per channel, as vs_blendmode_mixer (vs_bm_*.genjit: * lvlin on each input, * master on the result); Dissolve's B takes b where hash < dissolve_share / 100.\n// range_mode 0 = Clamp to 0..1 (default), 1 = Unbounded (float32 headroom). Alpha 1. Empty inlet 1 gives the base times lvl_a (clamped like any result).\n// bypass_gate 1 outputs the unscaled base on the outlet (rgb and alpha).\n//\n// Mode index (menu order, same as the mirror's MODES):\n//  0 Additive 1 Dissolve 2 Darken 3 Multiply 4 Color Burn 5 Linear Burn 6 Darker Color 7 Lighten 8 Screen 9 Color Dodge\n//  10 Lighter Color 11 Overlay 12 Soft Light 13 Hard Light 14 Vivid Light 15 Linear Light 16 Pin Light 17 Hard Mix\n//  18 Difference 19 Exclusion 20 Subtract 21 Divide 22 Hue 23 Saturation 24 Color 25 Luminosity\n// lvl_a / lvl_b (-1 to 1, the mixer's In 1 / In 2 dials) scale the base and the blend layer before the mode.\n// Every divisor is floored at eps so no unselected rung can make inf or NaN (a switch may be evaluated as a mix).\n// Param names: bypass_gate (never `bypass`), master, range_mode (not `range`), dissolve_seed.\n// Functions come first (before Param and every statement); Params and eps are not visible inside them, so eps is the literal 0.000001.\n// one channel of the separable modes; other indices return b, the caller picks by mode\nsepf(a, b, md, rg) {\n  r = b;\n  r = switch(abs(md - 0) < 0.5, a + b, r);\n  r = switch(abs(md - 2) < 0.5, min(a, b), r);\n  r = switch(abs(md - 3) < 0.5, a * b, r);\n  burn = 1 - min(1, (1 - a) / max(b, 0.000001));\n  r = switch(abs(md - 4) < 0.5, switch(a == 1, 1, switch(b == 0, 0, burn)), r);\n  r = switch(abs(md - 5) < 0.5, a + b - 1, r);\n  r = switch(abs(md - 7) < 0.5, max(a, b), r);\n  r = switch(abs(md - 8) < 0.5, 1 - (1 - a) * (1 - b), r);\n  dodge = min(1, a / max(1 - b, 0.000001));\n  r = switch(abs(md - 9) < 0.5, switch(a == 0, 0, switch(b == 1, 1, dodge)), r);\n  hard = switch(b <= 0.5, 2 * a * b, 1 - 2 * (1 - a) * (1 - b));\n  r = switch(abs(md - 11) < 0.5, switch(a <= 0.5, 2 * a * b, 1 - 2 * (1 - a) * (1 - b)), r);\n  dd = switch(a <= 0.25, ((16 * a - 12) * a + 4) * a, sqrt(max(a, 0)));\n  soft = switch(b <= 0.5, a - (1 - 2 * b) * a * (1 - a), a + (2 * b - 1) * (dd - a));\n  r = switch(abs(md - 12) < 0.5, soft, r);\n  r = switch(abs(md - 13) < 0.5, hard, r);\n  vivid = switch(b <= 0.5, 1 - (1 - a) / max(2 * b, 0.000001), a / max(2 * (1 - b), 0.000001));\n  r = switch(abs(md - 14) < 0.5, vivid, r);\n  r = switch(abs(md - 15) < 0.5, a + 2 * b - 1, r);\n  pin = switch(b <= 0.5, min(a, 2 * b), max(a, 2 * b - 1));\n  r = switch(abs(md - 16) < 0.5, pin, r);\n  r = switch(abs(md - 17) < 0.5, switch(a + b >= 1, 1, 0), r);\n  r = switch(abs(md - 18) < 0.5, abs(a - b), r);\n  r = switch(abs(md - 19) < 0.5, a + b - 2 * a * b, r);\n  r = switch(abs(md - 20) < 0.5, a - b, r);\n  dv = a / max(b, 0.000001);\n  r = switch(abs(md - 21) < 0.5, switch(rg < 0.5, switch(b <= 0.000001, 1, dv), dv), r);\n  return r;\n}\n\nlumf(r, g, b) {\n  return 0.3 * r + 0.59 * g + 0.11 * b;\n}\n\n// SetSat on one channel of a color whose min / max channel values are cn / cx: min -> 0, max -> s, mid scaled\nsetsat1(c, cn, cx, s) {\n  return switch(cx > cn, (c - cn) * s / max(cx - cn, 0.000001), 0);\n}\n\n// ClipColor on one channel, given the (already lum-shifted) color's luma L, min n and max x\nclip1(c, L, n, x) {\n  c1 = switch(n < 0, L + (c - L) * L / max(L - n, 0.000001), c);\n  return switch(x > 1, L + (c1 - L) * (1 - L) / max(x - L, 0.000001), c1);\n}\n\nParam mode(11);\nParam lvl_a(1);\nParam lvl_b(1);\nParam master(1);\nParam dissolve_share(50);\nParam range_mode(0);\nParam dissolve_seed(0);\nParam src_blend(0);\nParam bypass_gate(0);\n\n\nar0 = sample(in1, norm).x;\nag0 = sample(in1, norm).y;\nab0 = sample(in1, norm).z;\naw = sample(in1, norm).w;\nar = ar0 * lvl_a;\nag = ag0 * lvl_a;\nab = ab0 * lvl_a;\nbr = sample(in2, norm).x * lvl_b;\nbg = sample(in2, norm).y * lvl_b;\nbb = sample(in2, norm).z * lvl_b;\n\n// separable modes, per channel\nsr = sepf(ar, br, mode, range_mode);\nsg = sepf(ag, bg, mode, range_mode);\nsb = sepf(ab, bb, mode, range_mode);\n\n// Darker / Lighter Color: the whole pixel with the lower / higher luma, tie -> a\nla = lumf(ar, ag, ab);\nlb = lumf(br, bg, bb);\nisdl = (abs(mode - 6) < 0.5) + (abs(mode - 10) < 0.5);\npickb = switch(abs(mode - 6) < 0.5, lb < la, lb > la);\ndr = switch(pickb, br, ar);\ndg = switch(pickb, bg, ag);\ndb = switch(pickb, bb, ab);\n\n// non-separable modes 22 Hue, 23 Saturation, 24 Color, 25 Luminosity (W3C 10.2): C = the color that keeps its hue\nisns = mode > 21.5;\nis_hue = abs(mode - 22) < 0.5;\nis_sat = abs(mode - 23) < 0.5;\ncolr = abs(mode - 24) < 0.5;\nuseb = is_hue + colr;\ncr = switch(useb, br, ar);\ncg = switch(useb, bg, ag);\ncb = switch(useb, bb, ab);\ncn = min(cr, min(cg, cb));\ncx = max(cr, max(cg, cb));\nsa = max(ar, max(ag, ab)) - min(ar, min(ag, ab));\nsbv = max(br, max(bg, bb)) - min(br, min(bg, bb));\nts = switch(is_hue, sa, sbv);\ndosat = is_hue + is_sat;\npr = switch(dosat, setsat1(cr, cn, cx, ts), cr);\npg = switch(dosat, setsat1(cg, cn, cx, ts), cg);\npb = switch(dosat, setsat1(cb, cn, cx, ts), cb);\ntl = switch(abs(mode - 25) < 0.5, lb, la);\ndl = tl - lumf(pr, pg, pb);\nqr = pr + dl;\nqg = pg + dl;\nqb = pb + dl;\nql = lumf(qr, qg, qb);\nqn = min(qr, min(qg, qb));\nqx = max(qr, max(qg, qb));\nnr = clip1(qr, ql, qn, qx);\nng = clip1(qg, ql, qn, qx);\nnb = clip1(qb, ql, qn, qx);\n\n// blend function B per channel\nBr = switch(isns, nr, switch(isdl, dr, sr));\nBg = switch(isns, ng, switch(isdl, dg, sg));\nBb = switch(isns, nb, switch(isdl, db, sb));\n\n// Master on the result, Dissolve (whole pixel from a sin hash on the pixel coordinate; dissolve_share is its threshold)\nm = dissolve_share / 100;\nhh = sin(norm.x * 127.1 + norm.y * 311.7 + dissolve_seed * 17.0) * 43758.5453;\nhh = hh - floor(hh);\nisdis = abs(mode - 1) < 0.5;\npickd = hh < m;\nrr = switch(isdis, switch(pickd, br, ar), Br) * master;\nrg = switch(isdis, switch(pickd, bg, ag), Bg) * master;\nrb = switch(isdis, switch(pickd, bb, ab), Bb) * master;\n\n// empty inlet 1 (src_blend 0: the base, times Master), range, bypass\nrr = switch(src_blend > 0.5, rr, ar * master);\nrg = switch(src_blend > 0.5, rg, ag * master);\nrb = switch(src_blend > 0.5, rb, ab * master);\ncl = range_mode < 0.5;\nrr = switch(cl, clamp(rr, 0, 1), rr);\nrg = switch(cl, clamp(rg, 0, 1), rg);\nrb = switch(cl, clamp(rb, 0, 1), rb);\n\nout1 = vec(mix(rr, ar0, bypass_gate), mix(rg, ag0, bypass_gate), mix(rb, ab0, bypass_gate), mix(1, aw, bypass_gate));\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 2,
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
										"gen-obj-10",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										1
									],
									"source": [
										"gen-obj-11",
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
						1410.0,
						450.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_blend_pix @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_blend_pix"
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
						2041.8946638440411,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "blend_autopattr"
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
						1821.8946638440411,
						260.0,
						190.0,
						136.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						155.0,
						246.0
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
						2041.8946638440411,
						200.0,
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
					"text": "Blend"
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
						2041.8946638440411,
						232.0,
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
						2041.8946638440411,
						244.0,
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
					"id": "obj-101",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						260.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-103",
					"maxclass": "inlet",
					"comment": "blend layer texture (none = base unchanged)",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-104",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						430.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-105",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_blend"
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
					"hint": "Level of the base (inlet 0), -1 to 1, multiplied in before the mode (as vs_blendmode_mixer's In 1). 1 = as is, 0 = black, negative inverts the sign (it only shows with Range Unbounded or in a mode that brings it back above 0)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_blend_pix::lvl_a",
					"parameter_enable": 1,
					"patching_rect": [
						46.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						178.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "lvl_a",
							"parameter_mmax": 1.0,
							"parameter_mmin": -1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "lvl_a",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "lvl_a"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "lvl_a",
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
					"id": "obj-22",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						35.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-5.5,
						160.0,
						50.0,
						18.0
					],
					"text": "In 1",
					"textjustification": 1,
					"varname": "lbl_lvl_a"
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
					"hint": "Level of the blend layer (inlet 1), -1 to 1, multiplied in before the mode (as vs_blendmode_mixer's In 2)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_blend_pix::lvl_b",
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						56.0,
						178.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "lvl_b",
							"parameter_mmax": 1.0,
							"parameter_mmin": -1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "lvl_b",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "lvl_b"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "lvl_b",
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
					"id": "obj-25",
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
						44.5,
						160.0,
						50.0,
						18.0
					],
					"text": "In 2",
					"textjustification": 1,
					"varname": "lbl_lvl_b"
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
					"hint": "Level of the result, 0 to 1, as vs_blendmode_mixer's Master: 1 as is, 0 black",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_blend_pix::master",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						106.0,
						178.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "master",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "master",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "master"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "master",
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
					"id": "obj-28",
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
						94.5,
						160.0,
						50.0,
						18.0
					],
					"text": "Master",
					"textjustification": 1,
					"varname": "lbl_master"
				}
			},
			{
				"box": {
					"id": "obj-29",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "The blend mode, in the usual order. Color Burn / Dodge, Overlay, Soft Light, Hard Light and the four Hue / Saturation / Color / Luminosity modes follow the W3C Compositing and Blending formulas (Soft Light is the W3C form). Linear Burn / Light, Vivid Light, Pin Light, Hard Mix and Divide are per channel; Darker / Lighter Color pick a whole pixel by luma. Dissolve takes the blend layer's pixel at random places, as many as Share says",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_blend_pix::mode",
					"parameter_enable": 1,
					"patching_rect": [
						360.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						36.0,
						21.0,
						110.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Additive",
								"Dissolve",
								"Darken",
								"Multiply",
								"Color Burn",
								"Linear Burn",
								"Darker Color",
								"Lighten",
								"Screen",
								"Color Dodge",
								"Lighter Color",
								"Overlay",
								"Soft Light",
								"Hard Light",
								"Vivid Light",
								"Linear Light",
								"Pin Light",
								"Hard Mix",
								"Difference",
								"Exclusion",
								"Subtract",
								"Divide",
								"Hue",
								"Saturation",
								"Color",
								"Luminosity"
							],
							"parameter_initial": [
								11.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "mode",
							"parameter_mmax": 25.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "mode"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "mode",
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
					"id": "obj-31",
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
						6.0,
						19.0,
						30.0,
						18.0
					],
					"text": "Mode",
					"textjustification": 0,
					"varname": "lbl_mode"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Clamp: the result is held to 0..1 (the usual behavior). Unbounded: no clamp, so Linear Light above 1 and Linear Burn below 0 survive for later modules (Divide by black becomes very large). The Hue, Saturation, Color and Luminosity modes stay in range either way",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_blend_pix::range_mode",
					"parameter_enable": 1,
					"patching_rect": [
						470.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						42.0,
						41.0,
						82.5,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Clamp",
								"Unbounded"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "range_mode",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "range_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "range_mode"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "range_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						940.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-34",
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
						6.0,
						39.0,
						36.0,
						18.0
					],
					"text": "Range",
					"textjustification": 0,
					"varname": "lbl_range_mode"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Dissolve only: the share of pixels taken from the blend layer, in percent",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_blend_pix::dissolve_share",
					"parameter_enable": 1,
					"patching_rect": [
						588.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						42.0,
						223.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								50.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "dissolve_share",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "dissolve_share",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "dissolve_share"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "dissolve_share",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1090.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-37",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						585.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						221.0,
						36.0,
						18.0
					],
					"text": "Share",
					"textjustification": 0,
					"varname": "lbl_dissolve_share"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Dissolve only: changes the random pattern. The pattern is fixed in time and depends on the render size",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_blend_pix::dissolve_seed",
					"parameter_enable": 1,
					"patching_rect": [
						698.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						114.0,
						223.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "dissolve_seed",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "dissolve_seed",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "dissolve_seed"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "dissolve_seed",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1240.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-40",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						695.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						84.0,
						221.0,
						30.0,
						18.0
					],
					"text": "Seed",
					"textjustification": 0,
					"varname": "lbl_dissolve_seed"
				}
			},
			{
				"box": {
					"id": "obj-41",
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
						2041.8946638440411,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						133.0,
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
					"id": "obj-42",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2041.8946638440411,
						160.0,
						131.0,
						22.0
					],
					"text": "prepend param bypass_gate"
				}
			},
			{
				"box": {
					"id": "obj-rd-0",
					"maxclass": "newobj",
					"patching_rect": [
						110.0,
						702.0,
						40.0,
						22.0
					],
					"text": "r dim",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-5",
					"maxclass": "newobj",
					"patching_rect": [
						250.0,
						702.0,
						60.0,
						22.0
					],
					"text": "loadbang",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-6",
					"maxclass": "newobj",
					"patching_rect": [
						250.0,
						732.0,
						70.0,
						22.0
					],
					"text": "s trig_res",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": []
				}
			},
			{
				"box": {
					"id": "obj-vis-1",
					"maxclass": "newobj",
					"text": "loadbang",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						612.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-2",
					"maxclass": "newobj",
					"text": "deferlow",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						642.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-3",
					"maxclass": "newobj",
					"text": "!= 1",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						672.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-4",
					"maxclass": "message",
					"text": "script sendbox dissolve_share hidden $1, script sendbox lbl_dissolve_share hidden $1, script sendbox dissolve_seed hidden $1, script sendbox lbl_dissolve_seed hidden $1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						702.0,
						420.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-5",
					"maxclass": "newobj",
					"text": "thispatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						330.0,
						732.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-graph",
					"maxclass": "jsui",
					"filename": "f_panel_graph.js",
					"jsarguments": [
						"blend",
						0.0,
						96.0,
						143.0,
						"inline"
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "graph",
					"patching_rect": [
						30.0,
						1142.0,
						190.0,
						108.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						60.0,
						143.0,
						96.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_blend",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						430.0,
						154.0,
						90.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2041.8946638440411,
						194.0,
						102.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_lvl_a",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.5,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_lvl_b",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_master",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						360.0,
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
					"text": "s #0_range_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						470.0,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_dissolve_share",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						588.0,
						310.0,
						120.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_dissolve_seed",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
						310.0,
						114.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_blend",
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
					"text": "r #0_bypass_gate",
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
					"text": "r #0_lvl_a",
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
					"text": "r #0_lvl_b",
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
					"text": "r #0_master",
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
					"text": "r #0_mode",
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
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_range_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_dissolve_share",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_dissolve_seed",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r9"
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
						1419.5,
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
						"obj-3",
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
						"obj-5",
						0
					],
					"midpoints": [
						269.5,
						98.0,
						23.0,
						98.0,
						23.0,
						444.0,
						1419.5,
						444.0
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
						"obj-5",
						1
					],
					"midpoints": [
						439.5,
						98.0,
						18.0,
						98.0,
						18.0,
						444.0,
						1600.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-104",
						1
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
						"obj-4",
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
						"obj-4",
						1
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
						2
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
						3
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
						4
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
						"obj-4",
						5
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
						6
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
						"obj-rd-5",
						0
					],
					"destination": [
						"obj-rd-6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-0",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						119.5,
						730.0,
						13.0,
						730.0,
						13.0,
						444.0,
						1419.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-1",
						0
					],
					"destination": [
						"obj-vis-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-2",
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
						"obj-vis-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-3",
						0
					],
					"destination": [
						"obj-vis-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-4",
						0
					],
					"destination": [
						"obj-vis-5",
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
						"rt-s1",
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
						"rt-s2",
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
						"rt-s3",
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
						"rt-s4",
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
						"rt-s5",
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
						"rt-s6",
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
						"rt-s7",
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
						"rt-s8",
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
						"rt-s9",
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
						"obj-5",
						0
					],
					"midpoints": [
						49.5,
						443.0,
						1419.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						199.5,
						443.0,
						1419.5,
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
						349.5,
						443.0,
						1419.5,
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
						499.5,
						443.0,
						1419.5,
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
						649.5,
						443.0,
						1419.5,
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
						799.5,
						443.0,
						1419.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r7",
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
						949.5,
						443.0,
						1419.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r8",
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
						1099.5,
						443.0,
						1419.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r9",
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
						"obj-5",
						0
					],
					"midpoints": [
						1249.5,
						443.0,
						1419.5,
						443.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"lvl_a",
				"lvl_a",
				0
			],
			"obj-23": [
				"lvl_b",
				"lvl_b",
				0
			],
			"obj-26": [
				"master",
				"master",
				0
			],
			"obj-29": [
				"mode",
				"mode",
				0
			],
			"obj-32": [
				"range_mode",
				"range_mode",
				0
			],
			"obj-35": [
				"dissolve_share",
				"dissolve_share",
				0
			],
			"obj-38": [
				"dissolve_seed",
				"dissolve_seed",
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