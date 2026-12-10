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
						30.0,
						452.0,
						30.0,
						30.0
					],
					"hint": "The base (inlet 0) blended with the blend layer (inlet 1) by the chosen mode, at the opacity set by Mix. Float32; clamped to 0..1 unless Range is Unbounded. Nothing on inlet 1: the base. Bypass: the base"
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
					"numoutlets": 4,
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						295.0,
						22.0
					],
					"text": "route mode mix range_mode dissolve_seed"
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
									"code": "// codebox_blend.gen -- f_blend: 27 Photoshop / Affinity blend modes of two textures, float32, one pass.\n// Spec .specify/f_blend/spec.md (G4 table); mirror tests/modules/blend/blend_mirror.py.\n//\n// Inputs: in1 = base a (inlet 0), in2 = blend layer b (inlet 1, via vs_inState; src_blend 0 = nothing connected).\n// result = a + (B(a, b) - a) * mix_pct / 100 per channel; Dissolve instead takes b where hash < mix_pct / 100.\n// range_mode 0 = Clamp to 0..1 (default), 1 = Unbounded (float32 headroom). Alpha 1. Empty inlet 1 gives a.\n// bypass_gate 1 outputs the base on the outlet (rgb and alpha).\n//\n// Mode index (menu order, same as the mirror's MODES):\n//  0 Normal 1 Dissolve 2 Darken 3 Multiply 4 Color Burn 5 Linear Burn 6 Darker Color 7 Lighten 8 Screen 9 Color Dodge\n//  10 Linear Dodge 11 Lighter Color 12 Overlay 13 Soft Light 14 Hard Light 15 Vivid Light 16 Linear Light 17 Pin Light\n//  18 Hard Mix 19 Difference 20 Exclusion 21 Subtract 22 Divide 23 Hue 24 Saturation 25 Color 26 Luminosity\n// Every divisor is floored at eps so no unselected rung can make inf or NaN (a switch may be evaluated as a mix).\n// Param names: bypass_gate (never `bypass`), mix_pct (never `mix`), range_mode (not `range`), dissolve_seed.\n// Functions come first (before Param and every statement); Params and eps are not visible inside them, so eps is the literal 0.000001.\n// one channel of the separable modes (0, 2-5, 7-10, 12-22); other indices return b, the caller picks by mode\nsepf(a, b, md, rg) {\n  r = b;\n  r = switch(abs(md - 2) < 0.5, min(a, b), r);\n  r = switch(abs(md - 3) < 0.5, a * b, r);\n  burn = 1 - min(1, (1 - a) / max(b, 0.000001));\n  r = switch(abs(md - 4) < 0.5, switch(a == 1, 1, switch(b == 0, 0, burn)), r);\n  r = switch(abs(md - 5) < 0.5, a + b - 1, r);\n  r = switch(abs(md - 7) < 0.5, max(a, b), r);\n  r = switch(abs(md - 8) < 0.5, 1 - (1 - a) * (1 - b), r);\n  dodge = min(1, a / max(1 - b, 0.000001));\n  r = switch(abs(md - 9) < 0.5, switch(a == 0, 0, switch(b == 1, 1, dodge)), r);\n  r = switch(abs(md - 10) < 0.5, a + b, r);\n  hard = switch(b <= 0.5, 2 * a * b, 1 - 2 * (1 - a) * (1 - b));\n  r = switch(abs(md - 12) < 0.5, switch(a <= 0.5, 2 * a * b, 1 - 2 * (1 - a) * (1 - b)), r);\n  dd = switch(a <= 0.25, ((16 * a - 12) * a + 4) * a, sqrt(max(a, 0)));\n  soft = switch(b <= 0.5, a - (1 - 2 * b) * a * (1 - a), a + (2 * b - 1) * (dd - a));\n  r = switch(abs(md - 13) < 0.5, soft, r);\n  r = switch(abs(md - 14) < 0.5, hard, r);\n  vivid = switch(b <= 0.5, 1 - (1 - a) / max(2 * b, 0.000001), a / max(2 * (1 - b), 0.000001));\n  r = switch(abs(md - 15) < 0.5, vivid, r);\n  r = switch(abs(md - 16) < 0.5, a + 2 * b - 1, r);\n  pin = switch(b <= 0.5, min(a, 2 * b), max(a, 2 * b - 1));\n  r = switch(abs(md - 17) < 0.5, pin, r);\n  r = switch(abs(md - 18) < 0.5, switch(a + b >= 1, 1, 0), r);\n  r = switch(abs(md - 19) < 0.5, abs(a - b), r);\n  r = switch(abs(md - 20) < 0.5, a + b - 2 * a * b, r);\n  r = switch(abs(md - 21) < 0.5, a - b, r);\n  dv = a / max(b, 0.000001);\n  r = switch(abs(md - 22) < 0.5, switch(rg < 0.5, switch(b <= 0.000001, 1, dv), dv), r);\n  return r;\n}\n\nlumf(r, g, b) {\n  return 0.3 * r + 0.59 * g + 0.11 * b;\n}\n\n// SetSat on one channel of a color whose min / max channel values are cn / cx: min -> 0, max -> s, mid scaled\nsetsat1(c, cn, cx, s) {\n  return switch(cx > cn, (c - cn) * s / max(cx - cn, 0.000001), 0);\n}\n\n// ClipColor on one channel, given the (already lum-shifted) color's luma L, min n and max x\nclip1(c, L, n, x) {\n  c1 = switch(n < 0, L + (c - L) * L / max(L - n, 0.000001), c);\n  return switch(x > 1, L + (c1 - L) * (1 - L) / max(x - L, 0.000001), c1);\n}\n\nParam mode(0);\nParam mix_pct(100);\nParam range_mode(0);\nParam dissolve_seed(0);\nParam src_blend(0);\nParam bypass_gate(0);\n\n\nar = sample(in1, norm).x;\nag = sample(in1, norm).y;\nab = sample(in1, norm).z;\naw = sample(in1, norm).w;\nbr = sample(in2, norm).x;\nbg = sample(in2, norm).y;\nbb = sample(in2, norm).z;\n\n// separable modes, per channel\nsr = sepf(ar, br, mode, range_mode);\nsg = sepf(ag, bg, mode, range_mode);\nsb = sepf(ab, bb, mode, range_mode);\n\n// Darker / Lighter Color: the whole pixel with the lower / higher luma, tie -> a\nla = lumf(ar, ag, ab);\nlb = lumf(br, bg, bb);\nisdl = (abs(mode - 6) < 0.5) + (abs(mode - 11) < 0.5);\npickb = switch(abs(mode - 6) < 0.5, lb < la, lb > la);\ndr = switch(pickb, br, ar);\ndg = switch(pickb, bg, ag);\ndb = switch(pickb, bb, ab);\n\n// non-separable modes 23 Hue, 24 Saturation, 25 Color, 26 Luminosity (W3C 10.2): C = the color that keeps its hue\nisns = mode > 22.5;\nis_hue = abs(mode - 23) < 0.5;\nis_sat = abs(mode - 24) < 0.5;\ncolr = abs(mode - 25) < 0.5;\nuseb = is_hue + colr;\ncr = switch(useb, br, ar);\ncg = switch(useb, bg, ag);\ncb = switch(useb, bb, ab);\ncn = min(cr, min(cg, cb));\ncx = max(cr, max(cg, cb));\nsa = max(ar, max(ag, ab)) - min(ar, min(ag, ab));\nsbv = max(br, max(bg, bb)) - min(br, min(bg, bb));\nts = switch(is_hue, sa, sbv);\ndosat = is_hue + is_sat;\npr = switch(dosat, setsat1(cr, cn, cx, ts), cr);\npg = switch(dosat, setsat1(cg, cn, cx, ts), cg);\npb = switch(dosat, setsat1(cb, cn, cx, ts), cb);\ntl = switch(abs(mode - 26) < 0.5, lb, la);\ndl = tl - lumf(pr, pg, pb);\nqr = pr + dl;\nqg = pg + dl;\nqb = pb + dl;\nql = lumf(qr, qg, qb);\nqn = min(qr, min(qg, qb));\nqx = max(qr, max(qg, qb));\nnr = clip1(qr, ql, qn, qx);\nng = clip1(qg, ql, qn, qx);\nnb = clip1(qb, ql, qn, qx);\n\n// blend function B per channel\nBr = switch(isns, nr, switch(isdl, dr, sr));\nBg = switch(isns, ng, switch(isdl, dg, sg));\nBb = switch(isns, nb, switch(isdl, db, sb));\n\n// opacity, Dissolve (whole pixel from a sin hash on the pixel coordinate; mix_pct is its threshold)\nm = mix_pct / 100;\nhh = sin(norm.x * 127.1 + norm.y * 311.7 + dissolve_seed * 17.0) * 43758.5453;\nhh = hh - floor(hh);\nisdis = abs(mode - 1) < 0.5;\npickd = hh < m;\nrr = switch(isdis, switch(pickd, br, ar), ar + (Br - ar) * m);\nrg = switch(isdis, switch(pickd, bg, ag), ag + (Bg - ag) * m);\nrb = switch(isdis, switch(pickd, bb, ab), ab + (Bb - ab) * m);\n\n// range, empty inlet 1 (src_blend 0: the base), bypass\ncl = range_mode < 0.5;\nrr = switch(cl, clamp(rr, 0, 1), rr);\nrg = switch(cl, clamp(rg, 0, 1), rg);\nrb = switch(cl, clamp(rb, 0, 1), rb);\nrr = switch(src_blend > 0.5, rr, ar);\nrg = switch(src_blend > 0.5, rg, ag);\nrb = switch(src_blend > 0.5, rb, ab);\n\nout1 = vec(mix(rr, ar, bypass_gate), mix(rg, ag, bypass_gate), mix(rb, ab, bypass_gate), mix(1, aw, bypass_gate));\n",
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
						30.0,
						380.0,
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
						980.0,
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
						760.0,
						260.0,
						190.0,
						100.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						100.0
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
						980.0,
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
						980.0,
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
						980.0,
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
					"id": "obj-11",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						760.0,
						20.0,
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
						760.0,
						50.0,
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
						760.0,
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
						760.0,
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
						760.0,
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
						760.0,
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
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "The blend mode, in Photoshop's order. Normal, Darken to Color Dodge and Overlay to Exclusion follow the W3C Compositing and Blending formulas (Soft Light is the W3C form). Linear Burn / Dodge / Light, Vivid Light, Pin Light, Hard Mix, Subtract and Divide are per channel; Darker / Lighter Color pick a whole pixel by luma; Hue, Saturation, Color and Luminosity work on a luma / chroma split. Dissolve takes the blend layer's pixel at random places, as many as Mix says",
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
						30.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						38.0,
						110.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Normal",
								"Dissolve",
								"Darken",
								"Multiply",
								"Color Burn",
								"Linear Burn",
								"Darker Color",
								"Lighten",
								"Screen",
								"Color Dodge",
								"Linear Dodge (Add)",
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
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "mode",
							"parameter_mmax": 26.0,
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
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						26.0,
						310.0,
						68.0,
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
						-7.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Mode",
					"textjustification": 1,
					"varname": "lbl_mode"
				}
			},
			{
				"box": {
					"id": "obj-23",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Opacity of the blend layer in percent: 0 is the base, 100 the full mode result. In Dissolve it is the share of pixels taken from the blend layer",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_blend_pix::mix_pct",
					"parameter_enable": 1,
					"patching_rect": [
						110.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						74.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								100.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "mix_pct",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "mix_pct",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "mix_pct"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "mix_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						98.0,
						310.0,
						68.0,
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
						107.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-7.5,
						56.0,
						50.0,
						18.0
					],
					"text": "Mix",
					"textjustification": 1,
					"varname": "lbl_mix_pct"
				}
			},
			{
				"box": {
					"id": "obj-26",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Clamp: the result is held to 0..1 (Photoshop's behavior). Unbounded: no clamp, so Linear Dodge sums above 1 and Subtract below 0 survive for later modules (Divide by black becomes very large). The Hue, Saturation, Color and Luminosity modes stay in range either way",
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
						174.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						122.0,
						38.0,
						62.0,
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
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "range_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						170.0,
						310.0,
						68.0,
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
						179.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						116.5,
						20.0,
						50.0,
						18.0
					],
					"text": "Range",
					"textjustification": 1,
					"varname": "lbl_range_mode"
				}
			},
			{
				"box": {
					"id": "obj-29",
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
						254.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						78.0,
						74.0,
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
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "dissolve_seed",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						242.0,
						310.0,
						68.0,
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
						251.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						66.5,
						56.0,
						50.0,
						18.0
					],
					"text": "Seed",
					"textjustification": 1,
					"varname": "lbl_dissolve_seed"
				}
			},
			{
				"box": {
					"id": "obj-32",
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
						980.0,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						168.0,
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
					"id": "obj-33",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						980.0,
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
						30.0,
						542.0,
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
						170.0,
						542.0,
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
						170.0,
						572.0,
						70.0,
						22.0
					],
					"text": "s trig_res",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": []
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
						"obj-105",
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
						"obj-5",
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
						"obj-5",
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
						"obj-5",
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
						"obj-5",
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
						"obj-5",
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
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"mode",
				"mode",
				0
			],
			"obj-23": [
				"mix_pct",
				"mix_pct",
				0
			],
			"obj-26": [
				"range_mode",
				"range_mode",
				0
			],
			"obj-29": [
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