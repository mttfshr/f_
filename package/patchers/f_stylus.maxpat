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
			1100.0,
			800.0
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
						196,
						168
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						196,
						168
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
					"text": "Stylus"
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
					"id": "obj-1",
					"maxclass": "inlet",
					"comment": "picture / control",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						30.0,
						30.0,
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
						200.0,
						90.0,
						215.0,
						22.0
					],
					"text": "routepass jit_gl_texture jit_matrix"
				}
			},
			{
				"box": {
					"id": "obj-17",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						200.0,
						60.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-2",
					"maxclass": "outlet",
					"comment": "picture with the circles",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						700.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "audio left (signal)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						120.0,
						700.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-202",
					"maxclass": "outlet",
					"comment": "audio right (signal)",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						210.0,
						700.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "ring",
					"maxclass": "newobj",
					"text": "jit.gl.pix vsynth @name #0_stylus_ring @adapt 0 @dim 1024 2 @type float32",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						30.0,
						300.0,
						420.0,
						22.0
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
							720.0,
							620.0
						],
						"boxes": [
							{
								"box": {
									"id": "i0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										20.0,
										35.0,
										22.0
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "cb",
									"maxclass": "codebox",
									"code": "// f_stylus ring: two circles read from the picture into a strip 1024 x 2 (float32, fixed dim) for the script.\n// Top row the left channel, bottom row the right, its circle shifted by stereo_width. R brightness, B which row.\n// fw and fh are the frame's size, sent from outside (`dim` reads 1 inside a live jit.gl.pix). Off the edge the edge value\n// is held. The four pixels around each point are blended here: sample() reads only the nearest one at these points\n// (bench, 2026-12-27).\nParam fw(1280);\nParam fh(720);\nParam center_x(0.5);\nParam center_y(0.5);\nParam radius(0.2);\nParam stereo_width(0.5);\n\naspect = fw / fh;\nrow = floor(norm.y * 2);\nth = twopi * norm.x;\npx = center_x + (row * 0.08 * stereo_width + radius * cos(th)) / aspect;\npy = center_y + row * 0.06 * stereo_width + radius * sin(th);\n\nsx = px * fw - 0.5;\nsy = py * fh - 0.5;\nx0 = floor(sx);\ny0 = floor(sy);\nua = (clamp(x0, 0, fw - 1) + 0.5) / fw;\nub = (clamp(x0 + 1, 0, fw - 1) + 0.5) / fw;\nva = (clamp(y0, 0, fh - 1) + 0.5) / fh;\nvb = (clamp(y0 + 1, 0, fh - 1) + 0.5) / fh;\ntop = mix(nearest(in1, vec(ua, va), boundmode=\"clamp\"), nearest(in1, vec(ub, va), boundmode=\"clamp\"), sx - x0);\nbot = mix(nearest(in1, vec(ua, vb), boundmode=\"clamp\"), nearest(in1, vec(ub, vb), boundmode=\"clamp\"), sx - x0);\nlum = dot(mix(top, bot, sy - y0), vec(0.2126, 0.7152, 0.0722, 0));\nout1 = vec(lum, 0, row, 1);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										60.0,
										640.0,
										460.0
									]
								}
							},
							{
								"box": {
									"id": "o0",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22.0,
										540.0,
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
									"source": [
										"i0",
										0
									],
									"destination": [
										"cb",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"cb",
										0
									],
									"destination": [
										"o0",
										0
									]
								}
							}
						]
					},
					"varname": "#0_stylus_ring"
				}
			},
			{
				"box": {
					"id": "show",
					"maxclass": "newobj",
					"text": "jit.gl.pix vsynth @name #0_stylus_show @adapt 0 @dim 1280 720",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						470.0,
						300.0,
						420.0,
						22.0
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
							720.0,
							620.0
						],
						"boxes": [
							{
								"box": {
									"id": "i0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										20.0,
										35.0,
										22.0
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "cb",
									"maxclass": "codebox",
									"code": "// f_stylus show: the picture with the two circles on it, white in a dark edge, the right one dimmer.\n// fw and fh are the frame's size, sent from outside: `dim` reads 1 inside a live jit.gl.pix.\nParam fw(1280);\nParam fh(720);\nParam center_x(0.5);\nParam center_y(0.5);\nParam radius(0.2);\nParam stereo_width(0.5);\nParam bypass_gate(0);\n\ncol = sample(in1, norm, boundmode=\"clamp\");\naspect = fw / fh;\ndx = (norm.x - center_x) * aspect;\ndy = norm.y - center_y;\ndist_l = abs(sqrt(dx * dx + dy * dy) - radius) * fh;\nex = dx - 0.08 * stereo_width;\ney = dy - 0.06 * stereo_width;\ndist_r = abs(sqrt(ex * ex + ey * ey) - radius) * fh;\n\ndark = col * vec(0, 0, 0, 1);\nres = switch(dist_r < 2.5, dark, col);\nres = switch(dist_r < 1, dark + vec(0.6, 0.6, 0.6, 0), res);\nres = switch(dist_l < 2.5, dark, res);\nres = switch(dist_l < 1, dark + vec(1, 1, 1, 0), res);\nout1 = switch(bypass_gate > 0.5, col, res);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										60.0,
										640.0,
										460.0
									]
								}
							},
							{
								"box": {
									"id": "o0",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22.0,
										540.0,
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
									"source": [
										"i0",
										0
									],
									"destination": [
										"cb",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"cb",
										0
									],
									"destination": [
										"o0",
										0
									]
								}
							}
						]
					},
					"varname": "#0_stylus_show"
				}
			},
			{
				"box": {
					"id": "read",
					"maxclass": "newobj",
					"text": "jit.gl.asyncread vsynth @enable 1",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					],
					"patching_rect": [
						30.0,
						340.0,
						200.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "js",
					"maxclass": "newobj",
					"text": "v8 f_stylus.js #0_stylus_wave",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						30.0,
						380.0,
						200.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "buf",
					"maxclass": "newobj",
					"text": "buffer~ #0_stylus_wave 100 2",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"float",
						"bang"
					],
					"patching_rect": [
						250.0,
						420.0,
						180.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "play",
					"maxclass": "newobj",
					"text": "gen~",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"signal",
						"signal"
					],
					"patching_rect": [
						30.0,
						460.0,
						120.0,
						22.0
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
						"classnamespace": "dsp.gen",
						"rect": [
							100.0,
							100.0,
							720.0,
							620.0
						],
						"boxes": [
							{
								"box": {
									"id": "i0",
									"maxclass": "newobj",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										20.0,
										35.0,
										22.0
									],
									"text": "in 1"
								}
							},
							{
								"box": {
									"id": "cb",
									"maxclass": "codebox",
									"code": "// f_stylus player (gen~): plays the script's waves at the note's pitch. Out: left, right.\n// The buffer~ holds 16 slots of 18432 points, two channels: ten versions of 8192, 4096, 2048, 1024, then 512 points.\n// A new slot fades in once the last fade has finished. When the pitch crosses into another version, the old one\n// keeps its old pitch while it fades out. The gen~ needs an `in 1` object, or no Param ever arrives.\nBuffer wave(\"f_stylus_wave\");\nParam hz(98);\nParam level(0.25);\nParam glide(0);\nParam slot(0);\nParam fade_ms(17);\nParam bypass_gate(0);\nHistory cur_h(0);\nHistory old_h(0);\nHistory xf_h(1);\nHistory va_h(0);\nHistory vb_h(0);\nHistory vx_h(1);\nHistory lf_h(6.614709844);\nHistory turn_h(0);\nHistory was_turn_h(0);\nHistory was_f_h(98);\nHistory last_f_h(98);\nHistory gain_h(0);\nHistory gate_h(0);\n\ncc = cur_h;\noo = old_h;\nxf = xf_h;\nva = va_h;\nvb = vb_h;\nvx = vx_h;\nlf = lf_h;\nturn = turn_h;\nwas_turn = was_turn_h;\nwas_f = was_f_h;\nlast_f = last_f_h;\ngain = gain_h;\ngate = gate_h;\n\nif (xf >= 1 && slot != cc) {\n\too = cc;\n\tcc = slot;\n\txf = 0;\n}\nxf = min(1, xf + 1000 / (max(fade_ms, 1) * samplerate));\n\nfollow = glide > 0 ? 1 - exp(-1 / (glide * 0.001 * samplerate)) : 1;\nlf = lf + (log2(hz) - lf) * follow;\nf = pow(2, lf);\nver = clamp(ceil(log2(512 * f / (0.45 * samplerate))), 0, 9);\nif (ver != vb && vx >= 1) {\n\tva = vb;\n\tvb = ver;\n\tvx = 0;\n\twas_turn = turn;\n\twas_f = last_f;\n}\nvx = min(1, vx + 1000 / (5 * samplerate));\nturn = wrap(turn + f / samplerate, 0, 1);\nwas_turn = wrap(was_turn + was_f / samplerate, 0, 1);\n\nsmooth = 1 - exp(-1 / (0.01 * samplerate));\ngain = gain + (level - gain) * smooth;\ngate = gate + ((bypass_gate > 0 ? 0 : 1) - gate) * smooth;\n\n// where the two versions start in a slot, and their lengths\noff_new = 0;\nlen_new = 8192;\nfor (j = 0; j < vb; j += 1) {\n\toff_new = off_new + len_new;\n\tlen_new = max(len_new * 0.5, 512);\n}\noff_was = 0;\nlen_was = 8192;\nfor (j = 0; j < va; j += 1) {\n\toff_was = off_was + len_was;\n\tlen_was = max(len_was * 0.5, 512);\n}\n\n// up to four readings: the new or old slot, in the new or old version; four points each\nleft = 0;\nright = 0;\nfor (k = 0; k < 4; k += 1) {\n\tis_old_slot = k % 2;\n\tis_old_ver = floor(k / 2);\n\tweight = (is_old_slot ? 1 - xf : xf) * (is_old_ver ? 1 - vx : vx);\n\tif (weight > 0) {\n\t\tlen = is_old_ver ? len_was : len_new;\n\t\tbase = (is_old_slot ? oo : cc) * 18432 + (is_old_ver ? off_was : off_new);\n\t\tpos = (is_old_ver ? was_turn : turn) * len;\n\t\ti1 = floor(pos);\n\t\tu = pos - i1;\n\t\tp0 = base + (i1 + len - 1) % len;\n\t\tp1 = base + i1 % len;\n\t\tp2 = base + (i1 + 1) % len;\n\t\tp3 = base + (i1 + 2) % len;\n\t\ta = peek(wave, p0, 0);\n\t\tb = peek(wave, p1, 0);\n\t\tc = peek(wave, p2, 0);\n\t\td = peek(wave, p3, 0);\n\t\tleft = left + weight * (b + 0.5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a))));\n\t\ta = peek(wave, p0, 1);\n\t\tb = peek(wave, p1, 1);\n\t\tc = peek(wave, p2, 1);\n\t\td = peek(wave, p3, 1);\n\t\tright = right + weight * (b + 0.5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a))));\n\t}\n}\n\n// gain, then the ceiling: straight to half scale, then bending, never past 0.9\nleft = left * gain;\nright = right * gain;\nleft = abs(left) <= 0.5 ? left : sign(left) * (0.5 + 0.4 * tanh((abs(left) - 0.5) / 0.4));\nright = abs(right) <= 0.5 ? right : sign(right) * (0.5 + 0.4 * tanh((abs(right) - 0.5) / 0.4));\n\ncur_h = cc;\nold_h = oo;\nxf_h = xf;\nva_h = va;\nvb_h = vb;\nvx_h = vx;\nlf_h = lf;\nturn_h = turn;\nwas_turn_h = was_turn;\nwas_f_h = was_f;\nlast_f_h = f;\ngain_h = gain;\ngate_h = gate;\n\nout1 = left * gate + in1 * 0;\nout2 = right * gate;\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 1,
									"numoutlets": 2,
									"outlettype": [
										"",
										""
									],
									"patching_rect": [
										22.0,
										60.0,
										640.0,
										460.0
									]
								}
							},
							{
								"box": {
									"id": "o0",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22.0,
										540.0,
										40.0,
										22.0
									],
									"text": "out 1"
								}
							},
							{
								"box": {
									"id": "o1",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										82.0,
										540.0,
										40.0,
										22.0
									],
									"text": "out 2"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"i0",
										0
									],
									"destination": [
										"cb",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"cb",
										0
									],
									"destination": [
										"o0",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"cb",
										1
									],
									"destination": [
										"o1",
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
					"id": "own",
					"maxclass": "newobj",
					"text": "loadmess wave #0_stylus_wave",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						170.0,
						460.0,
						180.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "obj-rd-0",
					"maxclass": "newobj",
					"patching_rect": [
						480.0,
						320.0,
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
						620.0,
						320.0,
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
						620.0,
						350.0,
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
						530.0,
						320.0,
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
						530.0,
						350.0,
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
						480.0,
						380.0,
						120.0,
						22.0
					],
					"text": "prepend param fw",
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
						610.0,
						380.0,
						120.0,
						22.0
					],
					"text": "prepend param fh",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "disp",
					"maxclass": "jsui",
					"filename": "f_stylus_display.js",
					"varname": "wave_display",
					"numinlets": 1,
					"numoutlets": 0,
					"hint": "One cycle of the sound: left bright, right dim",
					"patching_rect": [
						900.0,
						400.0,
						184.0,
						44.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						22.0,
						184.0,
						44.0
					]
				}
			},
			{
				"box": {
					"id": "dspq",
					"maxclass": "newobj",
					"text": "dspstate~",
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"int",
						"float",
						"int",
						"int"
					],
					"patching_rect": [
						600.0,
						420.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "dspp",
					"maxclass": "newobj",
					"text": "prepend dsp",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						600.0,
						450.0,
						80.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "ld2",
					"maxclass": "newobj",
					"text": "loadbang",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						600.0,
						390.0,
						60.0,
						22.0
					]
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
					"hint": "The note played. As messages: note 43, or hz 98",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						50.0,
						80.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						12.5,
						84.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								43.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "pitch",
							"parameter_mmax": 96.0,
							"parameter_mmin": 24.0,
							"parameter_modmode": 3,
							"parameter_shortname": "pitch",
							"parameter_type": 0,
							"parameter_unitstyle": 8
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "pitch"
				}
			},
			{
				"box": {
					"id": "lbl-pitch",
					"maxclass": "comment",
					"text": "Pitch",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						68.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						1.0,
						68.0,
						50.0,
						18.0
					],
					"varname": "lbl_pitch"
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
					"hint": "Size of the circle, as a share of the picture's height",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						100.0,
						80.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						60.5,
						84.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.2
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "radius",
							"parameter_mmax": 0.5,
							"parameter_mmin": 0.02,
							"parameter_modmode": 3,
							"parameter_shortname": "radius",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "radius"
				}
			},
			{
				"box": {
					"id": "lbl-radius",
					"maxclass": "comment",
					"text": "Radius",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						68.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						49.0,
						68.0,
						50.0,
						18.0
					],
					"varname": "lbl_radius"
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
					"hint": "Where the circle sits, left to right",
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
						108.5,
						84.0,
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
							"parameter_longname": "center_x",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "center_x",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "center_x"
				}
			},
			{
				"box": {
					"id": "lbl-center_x",
					"maxclass": "comment",
					"text": "X",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						68.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						97.0,
						68.0,
						50.0,
						18.0
					],
					"varname": "lbl_center_x"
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
					"hint": "Where the circle sits, top to bottom",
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
						156.5,
						84.0,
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
							"parameter_longname": "center_y",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "center_y",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "center_y"
				}
			},
			{
				"box": {
					"id": "lbl-center_y",
					"maxclass": "comment",
					"text": "Y",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						68.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						145.0,
						68.0,
						50.0,
						18.0
					],
					"varname": "lbl_center_y"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "How far the right channel's circle sits from the left's. 0 is mono",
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
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						14.0,
						147.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "width",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "width",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "width"
				}
			},
			{
				"box": {
					"id": "lbl-width",
					"maxclass": "comment",
					"text": "Width",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						131.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						9.0,
						131.0,
						50.0,
						18.0
					],
					"varname": "lbl_width"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Time to slide to a new note",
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
						78.0,
						147.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "glide",
							"parameter_mmax": 2000.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "glide",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "glide"
				}
			},
			{
				"box": {
					"id": "lbl-glide",
					"maxclass": "comment",
					"text": "Glide ms",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						131.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						73.0,
						131.0,
						50.0,
						18.0
					],
					"varname": "lbl_glide"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Loudness",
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
						142.0,
						147.0,
						40.0,
						15.0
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
					"id": "lbl-level",
					"maxclass": "comment",
					"text": "Level",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textjustification": 1,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						131.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						137.0,
						131.0,
						50.0,
						18.0
					],
					"varname": "lbl_level"
				}
			},
			{
				"box": {
					"id": "obj-4",
					"maxclass": "newobj",
					"text": "route pitch radius center_x center_y width glide level note hz",
					"numinlets": 1,
					"numoutlets": 10,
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
						""
					],
					"patching_rect": [
						200.0,
						130.0,
						420.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "ftom",
					"maxclass": "newobj",
					"text": "ftom 0.",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"float"
					],
					"patching_rect": [
						660.0,
						130.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "mtof",
					"maxclass": "newobj",
					"text": "mtof",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						30.0,
						200.0,
						40.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_pitch",
					"maxclass": "newobj",
					"text": "prepend hz",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						30.0,
						230.0,
						70.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_glide",
					"maxclass": "newobj",
					"text": "prepend glide",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						120.0,
						230.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_level",
					"maxclass": "newobj",
					"text": "prepend level",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						220.0,
						230.0,
						90.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_radius",
					"maxclass": "newobj",
					"text": "prepend param radius",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						230.0,
						160.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_center_x",
					"maxclass": "newobj",
					"text": "prepend param center_x",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						510.0,
						230.0,
						160.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_center_y",
					"maxclass": "newobj",
					"text": "prepend param center_y",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						680.0,
						230.0,
						160.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_width",
					"maxclass": "newobj",
					"text": "prepend param stereo_width",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						850.0,
						230.0,
						160.0,
						22.0
					]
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
						174.0,
						5.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						174.0,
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
					"id": "p_gate",
					"maxclass": "newobj",
					"text": "prepend param bypass_gate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						270.0,
						160.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_gate2",
					"maxclass": "newobj",
					"text": "prepend bypass_gate",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						510.0,
						270.0,
						130.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "p_byp",
					"maxclass": "newobj",
					"text": "prepend bypass",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						650.0,
						270.0,
						100.0,
						22.0
					]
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
						500.0,
						500.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "stylus_autopattr"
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
						"show",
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
						"ring",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"show",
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
						"ring",
						0
					],
					"destination": [
						"read",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"read",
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
						"js",
						0
					],
					"destination": [
						"play",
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
						"buf",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"play",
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
						"play",
						1
					],
					"destination": [
						"obj-202",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"own",
						0
					],
					"destination": [
						"play",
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
						"show",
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
						"obj-rd-3",
						0
					],
					"destination": [
						"ring",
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
						"show",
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
						"ring",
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
						"show",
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
						"disp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dspq",
						0
					],
					"destination": [
						"dspp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dspp",
						0
					],
					"destination": [
						"disp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ld2",
						0
					],
					"destination": [
						"dspq",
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
						"obj-20",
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
						"ftom",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ftom",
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
						"p_pitch",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_pitch",
						0
					],
					"destination": [
						"play",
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
						"p_glide",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_glide",
						0
					],
					"destination": [
						"play",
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
						"play",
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
						"p_radius",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_radius",
						0
					],
					"destination": [
						"ring",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_radius",
						0
					],
					"destination": [
						"show",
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
						"p_center_x",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_center_x",
						0
					],
					"destination": [
						"ring",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_center_x",
						0
					],
					"destination": [
						"show",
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
						"p_center_y",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_center_y",
						0
					],
					"destination": [
						"ring",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_center_y",
						0
					],
					"destination": [
						"show",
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
						"p_width",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_width",
						0
					],
					"destination": [
						"ring",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_width",
						0
					],
					"destination": [
						"show",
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
						"p_gate",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_gate",
						0
					],
					"destination": [
						"show",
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
						"p_gate2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_gate2",
						0
					],
					"destination": [
						"play",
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
						"p_byp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_byp",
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
						"p_byp",
						0
					],
					"destination": [
						"disp",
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
			"obj-20": [
				"pitch",
				"pitch",
				0
			],
			"obj-23": [
				"radius",
				"radius",
				0
			],
			"obj-26": [
				"center_x",
				"center_x",
				0
			],
			"obj-29": [
				"center_y",
				"center_y",
				0
			],
			"obj-32": [
				"width",
				"width",
				0
			],
			"obj-35": [
				"glide",
				"glide",
				0
			],
			"obj-38": [
				"level",
				"level",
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