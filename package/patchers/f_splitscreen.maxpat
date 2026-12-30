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
					"comment": "picture A / control",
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
					"comment": "composite texture",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3660.0,
						522.0,
						30.0,
						30.0
					],
					"hint": "The frame split into up to four regions, one input each (A top-left, B top-right, C bottom-left, D bottom-right at Rect defaults; reading order in the other modes). Feather softens the boundaries; Gap draws a divider. Bypass: input A"
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "region mask (R = A, G = B, B = C, A = D)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						3730.0,
						522.0,
						30.0,
						30.0
					],
					"hint": "One packed texture marking each region's area; the four channels sum to 1 everywhere, so a downstream module can weight, key or grade per region. Bypass: A's channel = 1"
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
					"numoutlets": 16,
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
						"",
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						1767.0,
						22.0
					],
					"text": "route split_mode split_axes split_x split_y angle1 angle2 ring_r rings arms speed feather_px gap_px gap_r gap_g gap_b fit_mode"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 3,
					"outlettype": [
						"jit_gl_texture",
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
									"id": "gen-obj-12",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										196.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 3"
								}
							},
							{
								"box": {
									"id": "gen-obj-13",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										254.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 4"
								}
							},
							{
								"box": {
									"id": "gen-obj-14",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										312.0,
										30.0,
										28.0,
										22.0
									],
									"text": "in 5"
								}
							},
							{
								"box": {
									"code": "// codebox_split.gen -- f_splitscreen: the one stage. Divides the frame into up to four regions, one texture each.\n// Stateless, per pixel. Float32. Mirror: tests/modules/splitscreen/splitscreen_mirror.py (conventions in its\n// docstring; T001/T002 record the numbers).\n//\n// Conventions (the mirror's, settled 2026-12-18):\n//   - angles are true screen line directions (0 = horizontal), aspect-corrected: x scaled by\n//     render_w/render_h, so 45 reads as 45 on any frame\n//     and the ring stays circular.\n//   - signed distance to the line through the pivot at angle a: s = dy*cos(a) - dx*sin(a); the NEGATIVE side\n//     is the region-A side.\n//   - region index = side(line1) + 2*side(line2), side 0 = s < 0:\n//       Rect:  first line = the X split, second = the Y split\n//       Angle: first line = the ANGLE-2 line, second = the ANGLE-1 line (defaults 0/270 reproduce Rect XY)\n//       The Split menu (split_axes; T088) picks: X = the first line alone, Y = the second alone, XY = both.\n//       One line always uses regions A and B; XY is A, B, C, D in reading order. Ring ignores it.\n//   - feather and gap are px at 1080p, i.e. px/1080 of the frame height; region weights renormalize (sum to 1);\n//   - fit (Rect only, D1): Reveal samples each input at the pixel's own UV; Fit samples the input at the UV\n//     remapped into its region rectangle (clamped bilinear sample(); 2026-12-18: the four-tap nearest\n//     version used dim as the INPUT's texel grid \u2014 a codebox cannot size an input texture (f_formconstants\n//     precedent) \u2014 so it read blocky color blocks at every input not render-sized; sample() sizes itself);\n//   - Ring, POLAR MAP (T087, 2026-12-19): the profile texture (in5, R channel) is read with u = radius and\n//     v = angle: u = fract(r / ring_r), so one texture width spans Radius and repeats outward; v = theta/2pi\n//     + 0.5 (the seam is on the left, -x). Vertical stripes are circles, diagonal stripes spirals; scrolling\n//     in x moves rings in or out, in y rotates the shape. The brightness picks the input: floor(value * n),\n//     n = 2, 3 or 4 from the highest connected input. No profile (src_p 0): `rings` even circles inside\n//     ring_r, A at the center, cycling outward, one more region beyond. Feather averages 16 taps over\n//     +/- feather along the radius; a gap is drawn where the input differs at r - gap and r + gap.\n//   - unconnected inputs (src_a..d, driven by vs_inState) are black; bypass_gate passes input A on out1 and\n//     a neutral mask (A = 1) on out2.\n//   - SPIRAL (mode 3, T091): input = floor(r*rings/ring_r + arms*n*(theta/2pi - frac(spin))) mod n.\n//   - STRIPES (mode 4, T092): across = distance from the angle1 line through the pivot; bands per frame\n//     height = rings, scrolled by spin; a profile is read across/along (one width = one frame height).\n//   - mode 0 Rect, 1 Angle, 2 Ring, 3 Spiral, 4 Stripes; split_axes 0 X, 1 Y, 2 XY (Rect and Angle); fit 0 Reveal, 1 Fit.\n// Params are named so none equals a jit.gl.pix attribute (split_mode, split_axes, fit_mode, gap_px).\n\n// a smoothstep that works with a param-driven edge (step() with two literals folds wrong)\nsstep(e0, e1, xv) {\n    tv = clamp((xv - e0) / (e1 - e0), 0, 1);\n    return tv * tv * (3 - 2 * tv);\n}\n\n\nParam split_mode(0);\nParam split_axes(2);\nParam split_x(0.5);\nParam split_y(0.5);\nParam angle1(0);\nParam angle2(270);\nParam ring_r(0.5);\nParam arms(1);   // Spiral: arms; negative winds the other way\nParam spin(0);   // Spiral: turns made so far, fed by the patcher's clock\nParam rings(1);   // Ring only: the ring count 1..24 (Matt 2026-12-19)\nParam feather_px(1);\nParam gap_px(0);\nParam gap_r(0);\nParam gap_g(0);\nParam gap_b(0);\nParam fit_mode(0);\nParam src_a(1);\nParam src_b(0);\nParam src_c(0);\nParam src_d(0);\nParam src_p(0);   // 1 = a profile is connected on in5\nParam bypass_gate(0);\nParam render_w(1);   // the render size, from `r dim` (render_dim): `dim` reads 1 in a live pix\nParam render_h(1);\n\nasp = render_w / render_h;\n\n// ---- the two signed distances (screen units, x aspect-corrected) ----\ndx = (norm.x - split_x) * asp;\ndy = norm.y - split_y;\noff = -1000;                          // an unused line: all side-0\n\na1 = angle1 * DEGTORAD;\na2 = angle2 * DEGTORAD;\ns_ang1 = dy * cos(a1) - dx * sin(a1);  // the angle-1 line (line2)\ns_ang2 = dy * cos(a2) - dx * sin(a2);  // the angle-2 line (line1)\n\ns_rect1 = (norm.x - split_x) * asp;    // the X split (line1, side 0 = left)\ns_rect2 = norm.y - split_y;            // the Y split (line2, side 0 = top)\n\nring_rad = sqrt(dx * dx + dy * dy);\n\n// the two candidate lines for the mode, then the Split menu: X = first alone, Y = second alone, XY = both.\n// A lone line is always line1, so its two sides are regions A and B.\nfirst = switch(split_mode < 0.5, s_rect1, s_ang2);\nsecond = switch(split_mode < 0.5, s_rect2, s_ang1);\ns1 = switch(split_axes > 0.5 && split_axes < 1.5, second, first);\ns2 = switch(split_axes > 1.5, second, off);\n\n// ---- region weights, renormalized to sum to 1 ----\nfuv = feather_px / 1080;                           // px at 1080p, in frame heights\n// Rect and Angle: the two-line weights (Ring overrides below)\nw1n = switch(fuv <= 0, switch(s1 < 0, 1, 0), 1 - sstep(0 - fuv, fuv, s1));\nw2n = switch(fuv <= 0, switch(s2 < 0, 1, 0), 1 - sstep(0 - fuv, fuv, s2));\nwa = w1n * w2n;\nwb = (1 - w1n) * w2n;\nwc = w1n * (1 - w2n);\nwd = (1 - w1n) * (1 - w2n);\nwtot = wa + wb + wc + wd + 1e-9;       // the renormalization (sum identity)\nwa = wa / wtot;\nwb = wb / wtot;\nwc = wc / wtot;\nwd = wd / wtot;\n\n// ---- Ring: the profile read as a polar map (u radius, v angle) ----\nin_ring = split_mode > 1.5;\nguv = gap_px / 1080;\nnb = clamp(floor(rings + 0.5), 1, 24);             // the even-ring count (no profile)\nrad = max(ring_r, 1e-4);                           // one profile width spans this radius\nnin = switch(src_d > 0.5, 4, switch(src_c > 0.5, 3, 2));\ntheta = atan2(dy + 1e-7, dx);                      // biased: (0,0) never reaches atan2\nspiral = split_mode > 2.5 && split_mode < 3.5;\nstripes = split_mode > 3.5;\nwind = floor(arms + 0.5) * nin;                    // a whole number of input steps per turn: no seam\nturn = theta / twopi - (spin - floor(spin));\nsa = dy * cos(angle1 * DEGTORAD) - dx * sin(angle1 * DEGTORAD);   // Stripes: across\nta = dx * cos(angle1 * DEGTORAD) + dy * sin(angle1 * DEGTORAD);   // and along\npang = theta / twopi + 0.5;                        // the map's vertical axis: the angle\n\nacc_a = 0; acc_b = 0; acc_c = 0; acc_d = 0;\ng_lo = 0; g_hi = 0;                                // the input just inside / outside, for the gap\n// taps 0..15: the feather average over r +/- feather; taps 16, 17: the gap pair\nif (in_ring > 0.5) {                               // gated: Rect and Angle skip the taps\n    for (j = 0; j < 18; j += 1) {\n        ofs = switch(j < 16, ((j + 0.5) / 8 - 1) * fuv, switch(j < 17, 0 - guv, guv));\n        rr = max(ring_rad + ofs, 0);\n        ss = sa + ofs;\n        pu = switch(stripes, ss - spin / nb, rr / rad);\n        pw = switch(stripes, ta + 0.5, pang);\n        pv = sample(in5, vec(pu - floor(pu), pw - floor(pw)), boundmode=\"wrap\").x;\n        k_prof = clamp(floor(pv * nin), 0, nin - 1);\n        k_even = mod(min(floor(rr * nb / rad), nb), 4);\n        k_arm = floor(rr * nb / rad + wind * turn);\n        k_arm = k_arm - nin * floor(k_arm / nin);\n        k_str = floor(ss * nb - spin);\n        k_str = k_str - nin * floor(k_str / nin);\n        k_even = switch(stripes, k_str, k_even);\n        kin = switch(spiral, k_arm, switch(src_p > 0.5, k_prof, k_even));\n        tap = switch(j < 16, 1, 0);\n        acc_a = acc_a + switch(kin < 0.5, tap, 0);\n        acc_b = acc_b + switch(kin > 0.5 && kin < 1.5, tap, 0);\n        acc_c = acc_c + switch(kin > 1.5 && kin < 2.5, tap, 0);\n        acc_d = acc_d + switch(kin > 2.5, tap, 0);\n        g_lo = switch(j > 15.5 && j < 16.5, kin, g_lo);\n        g_hi = switch(j > 16.5, kin, g_hi);\n    }\n}\nif (in_ring > 0.5) {\n    wa = acc_a / 16; wb = acc_b / 16; wc = acc_c / 16; wd = acc_d / 16;\n}\n\n// ---- the four sources: black where unconnected ----\nsrcv = vec(src_a, src_b, src_c, src_d);\nca = sample(in1, norm) * src_a;\ncb = sample(in2, norm) * src_b;\ncc = sample(in3, norm) * src_c;\ncd = sample(in4, norm) * src_d;\n\n// ---- Fit (Rect only): remap each input's UV into its region rectangle ----\n// region rectangle per (side1, side2); the pixel samples its own region's input at the remapped UV\nfa = fit_mode > 0.5 && split_mode < 0.5;\nuse_x = split_axes < 0.5 || split_axes > 1.5;    // an unsplit dimension maps the whole frame\nuse_y = split_axes > 0.5;\nux0 = switch(use_x && s_rect1 >= 0, split_x, 0);\nux1 = switch(use_x && s_rect1 < 0, split_x, 1);\nvy0 = switch(use_y && s_rect2 >= 0, split_y, 0);\nvy1 = switch(use_y && s_rect2 < 0, split_y, 1);\nfu = (norm.x - ux0) / max(ux1 - ux0, 1e-6);\nfv = (norm.y - vy0) / max(vy1 - vy0, 1e-6);\nfu = switch(fa, fu, norm.x);\nfv = switch(fa, fv, norm.y);\nca = switch(fa, sample(in1, vec(fu, fv), boundmode=\"clamp\"), ca);\ncb = switch(fa, sample(in2, vec(fu, fv), boundmode=\"clamp\"), cb);\ncc = switch(fa, sample(in3, vec(fu, fv), boundmode=\"clamp\"), cc);\ncd = switch(fa, sample(in4, vec(fu, fv), boundmode=\"clamp\"), cd);\n\n// ---- composite and gap ----\ncomp = ca * wa + cb * wb + cc * wc + cd * wd;\ngapc = vec(gap_r, gap_g, gap_b, 1);   // divider alpha is 1 (the sources' alpha region)\non1 = abs(s1) < guv && s1 > -999;       // an off line (off = -1000) never draws\non2 = abs(s2) < guv && s2 > -999;\nline_on = max(switch(on1, 1, 0), switch(on2, 1, 0));\nring_on = switch(abs(g_hi - g_lo) > 0.5, 1, 0);   // Ring: the input changes across the gap width\ngon = switch(gap_px > 0, switch(in_ring > 0.5, ring_on, line_on), 0);\ncomp = comp * (1 - gon) + gapc * gon;\n\n// ---- outlets: composite, packed region mask (A, B, C, D) ----\nout1 = comp;\nout2 = vec(wa, wb, wc, wd);\n\n// ---- bypass: input A and a neutral mask ----\nout1 = switch(bypass_gate > 0.5, sample(in1, norm), out1);\nout2 = switch(bypass_gate > 0.5, vec(1, 0, 0, 0), out2);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 5,
									"numoutlets": 2,
									"outlettype": [
										"",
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
							},
							{
								"box": {
									"id": "gen-obj-4",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										82.0,
										490.0,
										35.0,
										22.0
									],
									"text": "out 2"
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
										"gen-obj-2",
										2
									],
									"source": [
										"gen-obj-12",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										3
									],
									"source": [
										"gen-obj-13",
										0
									]
								}
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-2",
										4
									],
									"source": [
										"gen-obj-14",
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
							},
							{
								"patchline": {
									"destination": [
										"gen-obj-4",
										0
									],
									"source": [
										"gen-obj-2",
										1
									]
								}
							}
						]
					},
					"patching_rect": [
						3660.0,
						450.0,
						200.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_ss_pix @adapt 0 @dim 256 256 @type float32",
					"varname": "#0_ss_pix"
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
						4347.4534138012405,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "ss_autopattr"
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
						4127.4534138012405,
						260.0,
						190.0,
						270.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						270.0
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
						4347.4534138012405,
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
					"text": "Splitscreen"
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
						4347.4534138012405,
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
						4347.4534138012405,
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
					"comment": "picture B (region B, none = black)",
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
					"id": "obj-106",
					"maxclass": "inlet",
					"comment": "picture C (region C, none = black)",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-107",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						600.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-109",
					"maxclass": "inlet",
					"comment": "picture D (region D, none = black)",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						770.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-110",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						770.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-112",
					"maxclass": "inlet",
					"comment": "ring profile (R channel; polar map: x = radius, y = angle)",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						940.0,
						20.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-113",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						940.0,
						70.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-102",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						260.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_a"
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
					"text": "prepend param src_b"
				}
			},
			{
				"box": {
					"id": "obj-108",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_c"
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
						770.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_d"
				}
			},
			{
				"box": {
					"id": "obj-114",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						940.0,
						120.0,
						160.0,
						22.0
					],
					"text": "prepend param src_p"
				}
			},
			{
				"box": {
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Rect: axis-aligned splits (the Split menu picks X, Y or both). Angle: two lines through the pivot at screen-true angles, a rotated cross or unequal wedges. Ring: concentric rings about the pivot (1 to 24 rings cycling the inputs, radii set by the profile inlet), no line crossing them. Spiral: the same regions wound into turning arms. Stripes: scrolling parallel bands, or bands read from the profile inlet",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::split_mode",
					"parameter_enable": 1,
					"patching_rect": [
						30.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						40.0,
						56.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Rect",
								"Angle",
								"Ring",
								"Spiral",
								"Stripes"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "split_mode",
							"parameter_mmax": 4.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "split_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "split_mode"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "split_mode",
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
						9.0,
						22.0,
						50.0,
						18.0
					],
					"text": "Mode",
					"textjustification": 1,
					"varname": "lbl_split_mode"
				}
			},
			{
				"box": {
					"id": "obj-23",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Rect and Angle. X: one line (vertical in Rect, Angle 2's line in Angle). Y: one line (horizontal in Rect, Angle 1's line in Angle). XY: both, four regions A, B, C, D. One line always uses inputs A and B. The other modes ignore this",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::split_axes",
					"parameter_enable": 1,
					"patching_rect": [
						140.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						67.0,
						40.0,
						56.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"X",
								"Y",
								"XY"
							],
							"parameter_initial": [
								2.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "split_axes",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "split_axes",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "split_axes"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "split_axes",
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
						70.0,
						22.0,
						50.0,
						18.0
					],
					"text": "Split",
					"textjustification": 1,
					"varname": "lbl_split_axes"
				}
			},
			{
				"box": {
					"id": "obj-26",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "The pivot's horizontal position, 0 to 1 across. In Rect it is the X split; in Angle and Ring both lines and the disc center follow it",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::split_x",
					"parameter_enable": 1,
					"patching_rect": [
						258.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						98.0,
						108.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "split_x",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "split_x",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "split_x"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "split_x",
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
						90.0,
						78.0,
						50.0,
						18.0
					],
					"text": "X",
					"textjustification": 1,
					"varname": "lbl_split_x"
				}
			},
			{
				"box": {
					"id": "obj-29",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "The pivot's vertical position, 0 to 1 down. In Rect it is the Y split",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::split_y",
					"parameter_enable": 1,
					"patching_rect": [
						368.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						138.0,
						108.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "split_y",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "split_y",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "split_y"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "split_y",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1390.0,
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
						130.0,
						78.0,
						50.0,
						18.0
					],
					"text": "Y",
					"textjustification": 1,
					"varname": "lbl_split_y"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Stripes: their direction. Angle: the second line's angle in degrees on screen (0 horizontal). Used by Split Y and XY",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::angle1",
					"parameter_enable": 1,
					"patching_rect": [
						486.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						21.5,
						148.0,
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
							"parameter_longname": "angle1",
							"parameter_mmax": 360.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "angle1",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "angle1"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "angle1",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1540.0,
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
						10.0,
						130.0,
						50.0,
						18.0
					],
					"text": "Angle 1",
					"textjustification": 1,
					"varname": "lbl_angle1"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "Angle: the first line's angle in degrees on screen. Used by Split X and XY. At the 0/270 defaults Angle reproduces Rect exactly, labels included",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::angle2",
					"parameter_enable": 1,
					"patching_rect": [
						596.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						81.5,
						148.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								270.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "angle2",
							"parameter_mmax": 360.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "angle2",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "angle2"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "angle2",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1690.0,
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
						70.0,
						130.0,
						50.0,
						18.0
					],
					"text": "Angle 2",
					"textjustification": 1,
					"varname": "lbl_angle2"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Ring and Spiral: the radius one profile width covers (the pattern repeats beyond it); with no profile, the outermost even ring. 0.5 is half the frame height",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::ring_r",
					"parameter_enable": 1,
					"patching_rect": [
						698.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.0,
						247.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "ring_r",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "ring_r",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "ring_r"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "ring_r",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1840.0,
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
						2.0,
						214.0,
						50.0,
						18.0
					],
					"text": "Radius",
					"textjustification": 1,
					"varname": "lbl_ring_r"
				}
			},
			{
				"box": {
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Stripes (labelled Bands): stripes per frame height, with no profile. Spiral: how tightly the bands pack. Ring, with nothing on the profile inlet: that many even rings inside Radius, A at the center, cycling A, B, C, D outward, with one more region beyond. Ignored when a profile is connected",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::rings",
					"parameter_enable": 1,
					"patching_rect": [
						808.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						55.0,
						247.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rings",
							"parameter_mmax": 24.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 3,
							"parameter_shortname": "rings",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "rings"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "rings",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1990.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-43",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						805.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						47.0,
						214.0,
						50.0,
						18.0
					],
					"text": "Rings",
					"textjustification": 1,
					"varname": "lbl_rings"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Spiral only: how far it winds. Each arm carries every connected picture once; negative winds the other way, 0 gives circles",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::arms",
					"parameter_enable": 1,
					"patching_rect": [
						918.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						133.0,
						140.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "arms",
							"parameter_mmax": 8.0,
							"parameter_mmin": -8.0,
							"parameter_modmode": 3,
							"parameter_shortname": "arms",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "arms"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "arms",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2140.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-46",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						915.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						125.0,
						122.0,
						50.0,
						18.0
					],
					"text": "Arms",
					"textjustification": 1,
					"varname": "lbl_arms"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Spiral: turns per second, positive clockwise. Stripes: stripes per second. 0 holds still",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						1028.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						133.0,
						176.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.25
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "speed",
							"parameter_mmax": 2.0,
							"parameter_mmin": -2.0,
							"parameter_modmode": 3,
							"parameter_shortname": "speed",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "speed"
				}
			},
			{
				"box": {
					"id": "obj-49",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1025.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						125.0,
						158.0,
						50.0,
						18.0
					],
					"text": "Speed",
					"textjustification": 1,
					"varname": "lbl_speed"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Boundary softness in pixels at 1080p (scaled with the render height). The default 1 px keeps angled cuts from aliasing; 0 is a hard cut",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::feather_px",
					"parameter_enable": 1,
					"patching_rect": [
						1138.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						100.0,
						247.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "feather_px",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "feather_px",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "feather_px"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "feather_px",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2290.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-52",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1135.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						92.0,
						214.0,
						50.0,
						18.0
					],
					"text": "Feather",
					"textjustification": 1,
					"varname": "lbl_feather_px"
				}
			},
			{
				"box": {
					"id": "obj-53",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "A divider drawn along every active boundary, this many pixels at 1080p on each side of it. Black unless gap_r, gap_g, gap_b are sent. 0 draws nothing",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::gap_px",
					"parameter_enable": 1,
					"patching_rect": [
						1248.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						145.0,
						247.0,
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
							"parameter_longname": "gap_px",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "gap_px",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "gap_px"
				}
			},
			{
				"box": {
					"id": "obj-54",
					"maxclass": "attrui",
					"attr": "gap_px",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2440.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-55",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1245.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						137.0,
						214.0,
						50.0,
						18.0
					],
					"text": "Gap",
					"textjustification": 1,
					"varname": "lbl_gap_px"
				}
			},
			{
				"box": {
					"id": "obj-57",
					"maxclass": "attrui",
					"attr": "gap_r",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2590.0,
						410.0,
						140.0,
						22.0
					],
					"style": "",
					"varname": "gap_r"
				}
			},
			{
				"box": {
					"id": "obj-60",
					"maxclass": "attrui",
					"attr": "gap_g",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2740.0,
						410.0,
						140.0,
						22.0
					],
					"style": "",
					"varname": "gap_g"
				}
			},
			{
				"box": {
					"id": "obj-63",
					"maxclass": "attrui",
					"attr": "gap_b",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2890.0,
						410.0,
						140.0,
						22.0
					],
					"style": "",
					"varname": "gap_b"
				}
			},
			{
				"box": {
					"id": "obj-65",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Reveal: each region is a window onto its full-frame input. Fit (Rect only): each input is remapped to fill its own region, a multi-viewport. In the other modes Fit does nothing (a wedge has no natural rectangle)",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::fit_mode",
					"parameter_enable": 1,
					"patching_rect": [
						1680.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						128.0,
						40.0,
						56.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Reveal",
								"Fit"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "fit_mode",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "fit_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "fit_mode"
				}
			},
			{
				"box": {
					"id": "obj-66",
					"maxclass": "attrui",
					"attr": "fit_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						3040.0,
						410.0,
						140.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-67",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1685.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						131.0,
						22.0,
						50.0,
						18.0
					],
					"text": "Fit",
					"textjustification": 1,
					"varname": "lbl_fit_mode"
				}
			},
			{
				"box": {
					"id": "obj-68",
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
						4347.4534138012405,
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
					"id": "obj-69",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						4347.4534138012405,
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
						940.0,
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
						940.0,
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
						970.0,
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
					"id": "obj-rd-1",
					"maxclass": "newobj",
					"patching_rect": [
						160.0,
						940.0,
						60.0,
						22.0
					],
					"text": "route dim",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-2",
					"maxclass": "newobj",
					"patching_rect": [
						160.0,
						970.0,
						60.0,
						22.0
					],
					"text": "unpack i i",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"int",
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-3",
					"maxclass": "newobj",
					"patching_rect": [
						110.0,
						1000.0,
						120.0,
						22.0
					],
					"text": "prepend param render_w",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-4",
					"maxclass": "newobj",
					"patching_rect": [
						240.0,
						1000.0,
						120.0,
						22.0
					],
					"text": "prepend param render_h",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-0",
					"maxclass": "bpatcher",
					"name": "vsc_center_ctrl.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"bgmode": 0,
					"border": 0,
					"clickthrough": 0,
					"lockeddragscroll": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"varname": "center_pad",
					"patching_rect": [
						330.0,
						660.0,
						60.0,
						60.0
					],
					"presentation": 1,
					"presentation_rect": [
						17.0,
						62.0,
						60.0,
						60.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-1",
					"maxclass": "newobj",
					"text": "gate 1 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						730.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-2",
					"maxclass": "newobj",
					"text": "route center",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						330.0,
						760.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-3",
					"maxclass": "newobj",
					"text": "t b l b",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						330.0,
						790.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-4",
					"maxclass": "newobj",
					"text": "unpack f f",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						330.0,
						850.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-5",
					"maxclass": "newobj",
					"text": "t 0",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						820.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-6",
					"maxclass": "newobj",
					"text": "t 1",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						390.0,
						820.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-7",
					"maxclass": "newobj",
					"text": "!- 1.",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						550.0,
						660.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-8",
					"maxclass": "newobj",
					"text": "pak 0.5 0.5",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						690.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-9",
					"maxclass": "newobj",
					"text": "gate 1 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						730.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-10",
					"maxclass": "newobj",
					"text": "t b l b",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						490.0,
						760.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-11",
					"maxclass": "newobj",
					"text": "t 0",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						650.0,
						790.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-pad-12",
					"maxclass": "newobj",
					"text": "t 1",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						590.0,
						790.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-sel",
					"maxclass": "newobj",
					"text": "sel 0 1 2 3 4",
					"numinlets": 1,
					"numoutlets": 6,
					"outlettype": [
						"bang",
						"bang",
						"bang",
						"bang",
						"bang",
						""
					],
					"patching_rect": [
						330.0,
						910.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-this",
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
						1040.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-0",
					"maxclass": "message",
					"text": "script show split_axes, script show lbl_split_axes, script show fit_mode, script show lbl_fit_mode, script hide angle1, script hide lbl_angle1, script hide angle2, script hide lbl_angle2, script hide ring_r, script hide lbl_ring_r, script hide rings, script hide lbl_rings, script hide arms, script hide lbl_arms, script hide speed, script hide lbl_speed, script hide glyphs_1, script send lbl_rings set Rings, script sendbox feather_px presentation_rect 18 163 34 15, script sendbox lbl_feather_px presentation_rect 10 130 50 18, script sendbox gap_px presentation_rect 78 163 34 15, script sendbox lbl_gap_px presentation_rect 70 130 50 18, script sendbox glyphs_2 presentation_rect 18 148 34 12, script sendbox glyphs_3 presentation_rect 78 148 34 12",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						940.0,
						300.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-1",
					"maxclass": "message",
					"text": "script show split_axes, script show lbl_split_axes, script hide fit_mode, script hide lbl_fit_mode, script show angle1, script show lbl_angle1, script show angle2, script show lbl_angle2, script hide ring_r, script hide lbl_ring_r, script hide rings, script hide lbl_rings, script hide arms, script hide lbl_arms, script hide speed, script hide lbl_speed, script hide glyphs_1, script send lbl_rings set Rings, script sendbox feather_px presentation_rect 18 247 34 15, script sendbox lbl_feather_px presentation_rect 10 214 50 18, script sendbox gap_px presentation_rect 78 247 34 15, script sendbox lbl_gap_px presentation_rect 70 214 50 18, script sendbox glyphs_2 presentation_rect 18 232 34 12, script sendbox glyphs_3 presentation_rect 78 232 34 12",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						970.0,
						300.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-2",
					"maxclass": "message",
					"text": "script hide split_axes, script hide lbl_split_axes, script hide fit_mode, script hide lbl_fit_mode, script hide angle1, script hide lbl_angle1, script hide angle2, script hide lbl_angle2, script show ring_r, script show lbl_ring_r, script show rings, script show lbl_rings, script hide arms, script hide lbl_arms, script hide speed, script hide lbl_speed, script show glyphs_1, script send lbl_rings set Rings, script sendbox ring_r presentation_rect 10 163 34 15, script sendbox lbl_ring_r presentation_rect 2 130 50 18, script sendbox rings presentation_rect 55 163 34 15, script sendbox lbl_rings presentation_rect 47 130 50 18, script sendbox feather_px presentation_rect 100 163 34 15, script sendbox lbl_feather_px presentation_rect 92 130 50 18, script sendbox gap_px presentation_rect 145 163 34 15, script sendbox lbl_gap_px presentation_rect 137 130 50 18, script sendbox glyphs_1 presentation_rect 10 148 34 12, script sendbox glyphs_2 presentation_rect 100 148 34 12, script sendbox glyphs_3 presentation_rect 145 148 34 12, script sendbox glyphs_5 presentation_rect 55 148 34 12",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						1000.0,
						300.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-3",
					"maxclass": "message",
					"text": "script hide split_axes, script hide lbl_split_axes, script hide fit_mode, script hide lbl_fit_mode, script hide angle1, script hide lbl_angle1, script hide angle2, script hide lbl_angle2, script show ring_r, script show lbl_ring_r, script show rings, script show lbl_rings, script show arms, script show lbl_arms, script show speed, script show lbl_speed, script show glyphs_1, script send lbl_rings set Rings, script sendbox arms presentation_rect 10 163 34 15, script sendbox lbl_arms presentation_rect 2 130 50 18, script sendbox speed presentation_rect 55 163 34 15, script sendbox lbl_speed presentation_rect 47 130 50 18, script sendbox rings presentation_rect 100 163 34 15, script sendbox lbl_rings presentation_rect 92 130 50 18, script sendbox ring_r presentation_rect 145 163 34 15, script sendbox lbl_ring_r presentation_rect 137 130 50 18, script sendbox feather_px presentation_rect 10 221 34 15, script sendbox lbl_feather_px presentation_rect 2 188 50 18, script sendbox gap_px presentation_rect 55 221 34 15, script sendbox lbl_gap_px presentation_rect 47 188 50 18, script sendbox glyphs_1 presentation_rect 145 148 34 12, script sendbox glyphs_2 presentation_rect 10 206 34 12, script sendbox glyphs_3 presentation_rect 55 206 34 12, script sendbox glyphs_5 presentation_rect 100 148 34 12, script sendbox glyphs_6 presentation_rect 10 148 34 12, script sendbox glyphs_7 presentation_rect 55 148 34 12",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						1030.0,
						300.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-4",
					"maxclass": "message",
					"text": "script hide split_axes, script hide lbl_split_axes, script hide fit_mode, script hide lbl_fit_mode, script show angle1, script show lbl_angle1, script hide angle2, script hide lbl_angle2, script hide ring_r, script hide lbl_ring_r, script show rings, script show lbl_rings, script hide arms, script hide lbl_arms, script show speed, script show lbl_speed, script hide glyphs_1, script send lbl_rings set Bands, script sendbox rings presentation_rect 10 247 34 15, script sendbox lbl_rings presentation_rect 2 214 50 18, script sendbox speed presentation_rect 55 247 34 15, script sendbox lbl_speed presentation_rect 47 214 50 18, script sendbox feather_px presentation_rect 100 247 34 15, script sendbox lbl_feather_px presentation_rect 92 214 50 18, script sendbox gap_px presentation_rect 145 247 34 15, script sendbox lbl_gap_px presentation_rect 137 214 50 18, script sendbox glyphs_2 presentation_rect 100 232 34 12, script sendbox glyphs_3 presentation_rect 145 232 34 12, script sendbox glyphs_5 presentation_rect 10 232 34 12, script sendbox glyphs_7 presentation_rect 55 232 34 12",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						1060.0,
						300.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-load",
					"maxclass": "newobj",
					"text": "loadbang",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						330.0,
						850.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-vis-defer",
					"maxclass": "newobj",
					"text": "deferlow",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						330.0,
						880.0,
						60.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-clk-1",
					"maxclass": "newobj",
					"text": "loadbang",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						670.0,
						660.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-clk-2",
					"maxclass": "newobj",
					"text": "1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						670.0,
						690.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-clk-3",
					"maxclass": "newobj",
					"text": "/ 1048576.",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						760.0,
						690.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-clk-4",
					"maxclass": "newobj",
					"text": "vs_newTime",
					"numinlets": 3,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						670.0,
						730.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-clk-5",
					"maxclass": "newobj",
					"text": "zl slice 1",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						670.0,
						760.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-clk-6",
					"maxclass": "newobj",
					"text": "expr $f1 * 1048576.",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						670.0,
						790.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-clk-7",
					"maxclass": "newobj",
					"text": "prepend param spin",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						670.0,
						820.0,
						150.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"angle1",
						"hatch_angle",
						0.0,
						360.0,
						21.0,
						0.0,
						"angle2",
						"hatch_angle",
						0.0,
						360.0,
						81.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						1320.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						194.0,
						190.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-1",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"ring_r",
						"ring_radius",
						0.0,
						1.0,
						3.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						30.0,
						1340.0,
						34.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.0,
						232.0,
						34.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-2",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"feather_px",
						"soft_edge",
						0.0,
						100.0,
						3.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_2",
					"patching_rect": [
						30.0,
						1360.0,
						34.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						100.0,
						232.0,
						34.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-3",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"gap_px",
						"gap_split",
						0.0,
						100.0,
						3.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_3",
					"patching_rect": [
						30.0,
						1380.0,
						34.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						145.0,
						232.0,
						34.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-4",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"split_x",
						"pos_x",
						0.0,
						1.0,
						101.0,
						0.0,
						"split_y",
						"pos_y",
						0.0,
						1.0,
						141.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_4",
					"patching_rect": [
						30.0,
						1400.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						94.0,
						190.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-5",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"rings",
						"rings",
						1,
						24,
						3.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_5",
					"patching_rect": [
						30.0,
						1420.0,
						34.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						55.0,
						232.0,
						34.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-6",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"arms",
						"arms",
						-8,
						8,
						3.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_6",
					"patching_rect": [
						30.0,
						1440.0,
						34.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						133.0,
						125.0,
						34.0,
						12.0
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-7",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"speed",
						"signed_rate",
						-2.0,
						2.0,
						3.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_7",
					"patching_rect": [
						30.0,
						1460.0,
						34.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						133.0,
						161.0,
						34.0,
						12.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_a",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						154.0,
						66.0,
						22.0
					],
					"id": "rt-s1"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_b",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						430.0,
						154.0,
						66.0,
						22.0
					],
					"id": "rt-s2"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_c",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						154.0,
						66.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_d",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						770.0,
						154.0,
						66.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_p",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						940.0,
						154.0,
						66.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_bypass_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						4347.4534138012405,
						194.0,
						102.0,
						22.0
					],
					"id": "rt-s6"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_split_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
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
					"text": "s #0_split_axes",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						140.0,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_split_x",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						258.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s9"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_split_y",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						368.0,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_angle1",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						486.5,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_angle2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						596.5,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_ring_r",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_rings",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_arms",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_feather_px",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1138.0,
						310.0,
						96.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gap_px",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1248.0,
						310.0,
						72.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gap_r",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1454.9,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gap_g",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1571.4333333333334,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_gap_b",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1687.9666666666667,
						310.0,
						66.0,
						22.0
					],
					"id": "rt-s20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_fit_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1680.0,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_render_w",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						110.0,
						1034.0,
						84.0,
						22.0
					],
					"id": "rt-s22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_render_h",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						240.0,
						1034.0,
						84.0,
						22.0
					],
					"id": "rt-s23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_spin",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						670.0,
						854.0,
						60.0,
						22.0
					],
					"id": "rt-s24"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_a",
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
					"text": "r #0_src_b",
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
					"text": "r #0_src_c",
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
					"text": "r #0_src_d",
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
					"text": "r #0_src_p",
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
					"text": "r #0_bypass_gate",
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
					"text": "r #0_split_mode",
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
					"text": "r #0_split_axes",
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
					"text": "r #0_split_x",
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
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_split_y",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_angle1",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1540.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_angle2",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1690.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r12"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_ring_r",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1840.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_rings",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1990.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_arms",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2140.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_feather_px",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2290.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gap_px",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2440.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gap_r",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2590.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gap_g",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2740.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_gap_b",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						2890.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_fit_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						3040.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_render_w",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						3190.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_render_h",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						3340.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r23"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_spin",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						3490.0,
						382.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r24"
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
						3669.5,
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
						"obj-5",
						1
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
						3669.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-101",
						1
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
						3714.75,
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
						"obj-106",
						0
					],
					"destination": [
						"obj-107",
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
						"obj-5",
						2
					],
					"midpoints": [
						609.5,
						98.0,
						13.0,
						98.0,
						13.0,
						444.0,
						3760.0,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-107",
						1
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
						"obj-5",
						3
					],
					"midpoints": [
						779.5,
						98.0,
						8.0,
						98.0,
						8.0,
						444.0,
						3805.25,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-110",
						1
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
						"obj-5",
						4
					],
					"midpoints": [
						949.5,
						98.0,
						28.0,
						98.0,
						28.0,
						444.0,
						3850.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-113",
						1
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
						"obj-4",
						7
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
						"obj-4",
						8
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
						"obj-4",
						9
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
						"obj-4",
						10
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
						"obj-4",
						11
					],
					"destination": [
						"obj-53",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						15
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
						968.0,
						23.0,
						968.0,
						23.0,
						444.0,
						3669.5,
						444.0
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
						"obj-rd-1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-1",
						0
					],
					"destination": [
						"obj-rd-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-2",
						0
					],
					"destination": [
						"obj-rd-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-2",
						1
					],
					"destination": [
						"obj-rd-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-0",
						0
					],
					"destination": [
						"obj-pad-1",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-1",
						0
					],
					"destination": [
						"obj-pad-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-2",
						0
					],
					"destination": [
						"obj-pad-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-3",
						2
					],
					"destination": [
						"obj-pad-5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-5",
						0
					],
					"destination": [
						"obj-pad-9",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-3",
						1
					],
					"destination": [
						"obj-pad-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-4",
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
						"obj-pad-4",
						1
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
						"obj-pad-3",
						0
					],
					"destination": [
						"obj-pad-6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-6",
						0
					],
					"destination": [
						"obj-pad-9",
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
						"obj-pad-8",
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
						"obj-pad-7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-7",
						0
					],
					"destination": [
						"obj-pad-8",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-8",
						0
					],
					"destination": [
						"obj-pad-9",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-9",
						0
					],
					"destination": [
						"obj-pad-10",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-10",
						2
					],
					"destination": [
						"obj-pad-11",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-11",
						0
					],
					"destination": [
						"obj-pad-1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-10",
						1
					],
					"destination": [
						"obj-pad-0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-10",
						0
					],
					"destination": [
						"obj-pad-12",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-pad-12",
						0
					],
					"destination": [
						"obj-pad-1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-load",
						0
					],
					"destination": [
						"obj-vis-defer",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-defer",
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
						"obj-vis-sel",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-sel",
						0
					],
					"destination": [
						"obj-vis-0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-sel",
						1
					],
					"destination": [
						"obj-vis-1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-vis-sel",
						2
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
						"obj-vis-sel",
						3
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
						"obj-vis-sel",
						4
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
						"obj-vis-0",
						0
					],
					"destination": [
						"obj-vis-this",
						0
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
						"obj-vis-this",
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
						"obj-vis-this",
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
						"obj-vis-this",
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
						"obj-vis-this",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-clk-1",
						0
					],
					"destination": [
						"obj-clk-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-clk-2",
						0
					],
					"destination": [
						"obj-clk-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-clk-2",
						0
					],
					"destination": [
						"obj-clk-4",
						1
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
						"obj-clk-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-clk-3",
						0
					],
					"destination": [
						"obj-clk-4",
						2
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-clk-4",
						0
					],
					"destination": [
						"obj-clk-5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-clk-5",
						1
					],
					"destination": [
						"obj-clk-6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-clk-6",
						0
					],
					"destination": [
						"obj-clk-7",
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
						"rt-s1",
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
						"rt-s2",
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
						"rt-s3",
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
						"rt-s4",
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
						"rt-s5",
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
						"rt-s6",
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
						"rt-s7",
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
						"rt-s8",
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
						"rt-s9",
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
						"rt-s10",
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
						"rt-s11",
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
						"rt-s12",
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
						"rt-s13",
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
						"rt-s14",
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
						"rt-s15",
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
						"rt-s16",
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
						"rt-s17",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						12
					],
					"destination": [
						"rt-s18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						13
					],
					"destination": [
						"rt-s19",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						14
					],
					"destination": [
						"rt-s20",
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
						"rt-s21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-3",
						0
					],
					"destination": [
						"rt-s22",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-rd-4",
						0
					],
					"destination": [
						"rt-s23",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-clk-7",
						0
					],
					"destination": [
						"rt-s24",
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
						3669.5,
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
						3669.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						349.5,
						443.0,
						3669.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						499.5,
						443.0,
						3669.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						649.5,
						443.0,
						3669.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						799.5,
						443.0,
						3669.5,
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
						949.5,
						443.0,
						3669.5,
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
						1099.5,
						443.0,
						3669.5,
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
						1249.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r10",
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
						1399.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r11",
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
						1549.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r12",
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
						1699.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r13",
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
						1849.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r14",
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
						"obj-5",
						0
					],
					"midpoints": [
						1999.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r15",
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
						"obj-5",
						0
					],
					"midpoints": [
						2149.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r16",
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
						"obj-5",
						0
					],
					"midpoints": [
						2299.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r17",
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
						"obj-5",
						0
					],
					"midpoints": [
						2449.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r18",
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
						"obj-5",
						0
					],
					"midpoints": [
						2599.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r19",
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
						"obj-5",
						0
					],
					"midpoints": [
						2749.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r20",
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
						"obj-5",
						0
					],
					"midpoints": [
						2899.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r21",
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
						"obj-5",
						0
					],
					"midpoints": [
						3049.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r22",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						3199.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r23",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						3349.5,
						443.0,
						3669.5,
						443.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt-r24",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						3499.5,
						443.0,
						3669.5,
						443.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"split_mode",
				"split_mode",
				0
			],
			"obj-23": [
				"split_axes",
				"split_axes",
				0
			],
			"obj-26": [
				"split_x",
				"split_x",
				0
			],
			"obj-29": [
				"split_y",
				"split_y",
				0
			],
			"obj-32": [
				"angle1",
				"angle1",
				0
			],
			"obj-35": [
				"angle2",
				"angle2",
				0
			],
			"obj-38": [
				"ring_r",
				"ring_r",
				0
			],
			"obj-41": [
				"rings",
				"rings",
				0
			],
			"obj-44": [
				"arms",
				"arms",
				0
			],
			"obj-47": [
				"speed",
				"speed",
				0
			],
			"obj-50": [
				"feather_px",
				"feather_px",
				0
			],
			"obj-53": [
				"gap_px",
				"gap_px",
				0
			],
			"obj-65": [
				"fit_mode",
				"fit_mode",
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