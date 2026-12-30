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
					"comment": "composite",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1860.0,
						742.0,
						30.0,
						30.0
					]
				}
			},
			{
				"box": {
					"id": "obj-201",
					"maxclass": "outlet",
					"comment": "density",
					"index": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1930.0,
						742.0,
						30.0,
						30.0
					],
					"tricolor": [
						0.6196078431372549,
						0.9529411764705882,
						0.6588235294117647,
						1.0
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
					"numoutlets": 12,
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
					"patching_rect": [
						56.5,
						204.0,
						1327.0,
						22.0
					],
					"text": "route speed_pct respawn_pct inertia ease gain expo mix_pct size hardness thresh push_mode reset"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 3,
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
									"text": "in 2"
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
									"text": "in 3"
								}
							},
							{
								"box": {
									"code": "// codebox_composite.gen -- f_particles COMPOSITE stage (.specify/stable/f_particles/spec.md FR-007, D7): the density capture through an exposure curve, added\n// to the source, with the same outlet contract as f_caustic (src/f_caustic/codebox_sheets.gen, read 2026-11-29): the composite and the isolated layer.\n//\n// Inlet 1 = the source texture, or vs_black when nothing is connected (dual mode, Matt 2026-11-29: an unplugged cable must stop being drawn) (any size; read with sample(), so the output follows the RENDER size, not the source).\n// Inlet 2 = the float32 capture of the scatter: the render size and aspect, HDR; R = how many particles (times the splat weight) landed in each pixel. Read with\n//           sample(), which upscales it bilinearly to the output size.\n// Inlet 3 = the field, read ONLY by the unconnected-field guard (R + G at four fixed points sum to 0 when the inlet is empty: a black texture).\n//\n// First outlet  = composite: mix(source, clamp(source + layer, 0, 1), mix_pct / 100)\n// Second outlet = the density layer alone, tone mapped: white where particles pile up, black elsewhere\n// Bypass: bypass_gate mixes both outlets to the source last (every outlet mixes to its passthrough).\n//\n// The exposure: v = (the largest count within `size` capture pixels) * gain * k_dens, layer = (v / (1 + v)) ^ expo. k_dens = 1 / 16 at a 1024 x 1024 capture (scaled by capture area / 1048576 at other sizes), so a pixel holding 16 particles at gain 1 reads v = 1 there (0.62 at expo 0.7).\n// A uniform sprinkle of 262,144 particles over a 1024 x 1024 capture is 0.25 per pixel (v = 0.016, layer 0.05, near black); a converged line holds\n// thousands per pixel and saturates. PROVISIONAL: the constants and the gain range are tuned live (tasks T033).\n\ntm(v, ex) {\n    t = v / (1.0 + v);\n    return pow(t, ex);\n}\n\nParam gain(1.0);\nParam mix_pct(100.0);\nParam expo(0.7);\nParam size(1.0);\nParam capw(1024.0);\nParam caph(1024.0);\nParam hardness(1.0);\nParam thresh(0.0);\nParam bypass_gate(0.0);\nParam src_mode(0.0);   // from vs_inState on inlet 0 (1 = a source is connected); the source is vs_black (all zeros) when nothing is, so an empty inlet draws the layer over black\n\nk_dens = 0.0625;\nuv = norm;\n\nfsum = sample(in3, vec(0.25, 0.25)).x + sample(in3, vec(0.25, 0.25)).y\n     + sample(in3, vec(0.75, 0.25)).x + sample(in3, vec(0.75, 0.25)).y\n     + sample(in3, vec(0.25, 0.75)).x + sample(in3, vec(0.25, 0.75)).y\n     + sample(in3, vec(0.75, 0.75)).x + sample(in3, vec(0.75, 0.75)).y;\npresent = switch(fsum > 0.0, 1.0, 0.0);\n\n// The capture is a jit.gl.node framebuffer texture, stored vertically flipped against a pix's own coordinates (f_caustic bakes the same flip; first live run of\n// this module, tests/logs/20261129-200122-bench.log: the density landed mirrored against the field), so it is read at 1 - v.\n// Size (spec follow-up, Matt 2026-11-29: \"composite dilation, crisp\"): the density is grown by a disk of radius `size` capture pixels (a max filter, so a dot keeps its brightness\n// and gets bigger; 0 is the undilated look). The taps are capture pixels; the capture follows the render size and aspect (capw, caph from the patcher), so a tap is one output pixel and the disk is round.\n// Out-of-frame taps clamp, so dots at the edge do not wrap to the other side. The loop counts come from `size`, so size 0 costs one tap.\n// Hardness (Matt, 2026-11-29: \"edge hardness of dots + threshold\"): 1 is the hard disk; below 1 each tap is weighted 1 - (1 - hardness) * (distance / (size + 0.5))^2,\n// so the dot falls off toward its rim (0: a soft round dot). Thresh is a black point on the tone-mapped layer: below it black, above it rescaled to 0..1, so faint\n// background and thin halos drop out and lines stay crisp.\nrr = floor(size + 0.5);\nnw = 2.0 * rr + 1.0;\ndmax = 0.0;\n// BEGIN dilate\nfor (jj = 0; jj < nw; jj += 1) {\n    oy = jj - rr;\n    for (ii = 0; ii < nw; ii += 1) {\n        ox = ii - rr;\n        dist2 = ox * ox + oy * oy;\n        inside = switch(dist2 <= rr * rr + 0.5, 1.0, 0.0);\n        wgt = max(1.0 - (1.0 - hardness) * dist2 / ((rr + 0.5) * (rr + 0.5)), 0.0);\n        dmax = max(dmax, inside * wgt * sample(in2, vec(uv.x + ox / capw, 1.0 - uv.y + oy / caph), boundmode=\"clamp\").x);\n    }\n}\n// END dilate\n// Size-normalized density (Matt, 2026-11-29): the capture follows the render size, so the same particles land in more or fewer pixels; the count per pixel is scaled by the capture's\n// area over the 1024 x 1024 the exposure was tuned at, so a render of any size reads the same brightness for the same particles per frame.\ndens = dmax * gain * k_dens * (capw * caph) / 1048576.0;\nlay_tm = tm(dens, expo) * present;\nlay = clamp((lay_tm - thresh) / (1.0 - thresh), 0.0, 1.0);\nlayer_out = vec(lay, lay, lay, 1.0);\n\nsrcg = step(0.0, src_mode);   // always 1: it only keeps the Param alive in the compiled shader\nsrc_r = sample(in1, uv).x * srcg;\nsrc_g = sample(in1, uv).y;\nsrc_b = sample(in1, uv).z;\n\ncomposite = vec(clamp(src_r + lay, 0.0, 1.0),\n                clamp(src_g + lay, 0.0, 1.0),\n                clamp(src_b + lay, 0.0, 1.0),\n                1.0);\n\nsource_pass = vec(src_r, src_g, src_b, 1.0);\n\nwet = mix(source_pass, composite, mix_pct / 100.0);\nout1 = mix(wet, source_pass, bypass_gate);\nout2 = mix(layer_out, source_pass, bypass_gate);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 3,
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
										"gen-obj-1",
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
										"gen-obj-10",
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
						1860.0,
						450.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_particles_comp @adapt 0 @dim 640 640 @type float32",
					"varname": "#0_particles_comp"
				}
			},
			{
				"box": {
					"id": "obj-55",
					"maxclass": "newobj",
					"numinlets": 3,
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
									"text": "in 2"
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
									"text": "in 3"
								}
							},
							{
								"box": {
									"code": "// codebox_update.gen -- f_particles UPDATE stage (.specify/stable/f_particles/spec.md FR-002 to FR-005, plan.md): one particle per texel of the state\n// texture; the pass moves each particle by the field read at the particle's OWN position, respawns a share, and can reset to the seed.\n// Mirror: tests/modules/particles/particles_mirror.py step(). Scratch ancestor, bench-verified in Field mode (T2.1): tests/records/codebox_particles_spike.gen.\n//\n// Inlets (the state is on inlet 2 because the temporal bench and the builder's feedback wire the previous state into inlet 2):\n//   in1 = the field, fw x fh texels. push_mode 0 (Field): a vecfield, R, G = 0.5 + 0.5 * F. push_mode 1 (Descend) and 2 (Ascend): a scalar in R (the third outlet of f_chladni).\n//   in2 = the previous state, nstate x nstate texels, R, G = position in [0, 1), periodic; B, A = velocity (texels per frame). The pass runs at the state's size.\n//   in3 = the seed (package/media/f_particles_seed512.jxf, 512 x 512, the same size as the state): R, G = a position, B = u in [0, 1), A = 1.\n// Output: R, G = the new position in [0, 1), B, A = the particle's velocity in field texels per frame (vx, vy; 0 after a respawn or a reset).\n//\n// Velocity, in field texels per frame: speed_tex = speed_pct / 100 * fh (so a step is isotropic in pixels). Field: (decoded F) * speed_tex, x times fw / fh as well:\n// a vecfield's x is a fraction of the frame width, so F = 1 crosses speed_pct percent of the width, or of the height, each frame.\n// Descend: minus the unit gradient of the scalar (toward darker), speed_tex long; Ascend (Matt, 2026-11-29: \"flowing toward the brighter areas\"): plus the unit gradient (toward brighter); the gradient is a central difference at each of the four texels around the particle,\n// normalized there (floor gfloor: a flat or clamped scalar gives no push), then blended bilinearly (what tests/records/spike_particles.py did).\n// The field is read by nearest() taps at texel centers, never sample(): a particle position is a jumpy, data-dependent coordinate (jit-gen-codebox rule 9).\n// An unconnected field (black, so a full -1 vecfield) is detected like f_caustic's guard (R + G at four fixed points sum to 0) and gives no push.\n// Respawn: a particle respawns when fract(u + rphase) < respawn_pct / 100 (u is its own seed texel's B, rphase = fract(frame * 0.61803398875) from the patcher),\n// to the seed position read at index (own index + roff) mod nstate^2 (roff an integer from the patcher). nstate must be a power of two.\n// Reset: reset_gate 1 returns every particle to its own seed position. No hash anywhere: positions come from the seed texture.\n\nsrd(xi, yi, fw_, fh_) {\n    return nearest(in1, vec((wrap(xi, 0, fw_) + 0.5) / fw_, (wrap(yi, 0, fh_) + 0.5) / fh_)).x;\n}\ncgx(xi, yi, fw_, fh_) {\n    return (srd(xi + 1, yi, fw_, fh_) - srd(xi - 1, yi, fw_, fh_)) * 0.5;\n}\ncgy(xi, yi, fw_, fh_) {\n    return (srd(xi, yi + 1, fw_, fh_) - srd(xi, yi - 1, fw_, fh_)) * 0.5;\n}\n\nParam fw(256.0);\nParam fh(256.0);\nParam nstate(512.0);\nParam push_mode(0.0);\nParam speed_pct(0.15);\nParam inertia(0.85);\nParam ease(0.1);\nParam respawn_pct(0.0);\nParam rphase(0.0);\nParam roff(0.0);\nParam reset_gate(0.0);\n\ngfloor = 0.00001;\n\npx = nearest(in2, norm).x;\npy = nearest(in2, norm).y;\nfx = px * fw - 0.5;\nfy = py * fh - 0.5;\nx0 = floor(fx);\ny0 = floor(fy);\ntx = fx - x0;\nty = fy - y0;\nxa = wrap(x0, 0, fw);\nxb = wrap(x0 + 1, 0, fw);\nya = wrap(y0, 0, fh);\nyb = wrap(y0 + 1, 0, fh);\nua = (xa + 0.5) / fw;\nub = (xb + 0.5) / fw;\nva = (ya + 0.5) / fh;\nvb = (yb + 0.5) / fh;\nspd = speed_pct / 100.0 * fh;\n\nfsum = sample(in1, vec(0.25, 0.25)).x + sample(in1, vec(0.25, 0.25)).y\n     + sample(in1, vec(0.75, 0.25)).x + sample(in1, vec(0.75, 0.25)).y\n     + sample(in1, vec(0.25, 0.75)).x + sample(in1, vec(0.25, 0.75)).y\n     + sample(in1, vec(0.75, 0.75)).x + sample(in1, vec(0.75, 0.75)).y;\npresent = switch(fsum > 0.0, 1.0, 0.0);\n\nvx = 0.0;\nvy = 0.0;\nif (push_mode > 0.5) {\n    gxa = cgx(xa, ya, fw, fh);\n    gya = cgy(xa, ya, fw, fh);\n    gxb = cgx(xb, ya, fw, fh);\n    gyb = cgy(xb, ya, fw, fh);\n    gxc = cgx(xa, yb, fw, fh);\n    gyc = cgy(xa, yb, fw, fh);\n    gxd = cgx(xb, yb, fw, fh);\n    gyd = cgy(xb, yb, fw, fh);\n    ma = max(sqrt(gxa * gxa + gya * gya), gfloor);\n    mb = max(sqrt(gxb * gxb + gyb * gyb), gfloor);\n    mc = max(sqrt(gxc * gxc + gyc * gyc), gfloor);\n    md = max(sqrt(gxd * gxd + gyd * gyd), gfloor);\n    dx = (gxa / ma * (1 - tx) + gxb / mb * tx) * (1 - ty) + (gxc / mc * (1 - tx) + gxd / md * tx) * ty;\n    dy = (gya / ma * (1 - tx) + gyb / mb * tx) * (1 - ty) + (gyc / mc * (1 - tx) + gyd / md * tx) * ty;\n    // Ease (Matt, 2026-11-29): near the attractor the speed shrinks linearly to zero. The attractor's level is 0 (Descend: dark) or 1 (Ascend: bright); within `ease` of it,\n    // in scalar units, the push is scaled by (distance from that level) / ease. 0 is off. It is what lets a particle come to rest instead of ticking (the residual speed at\n    // the end of a settle fell by a factor of 2 to 7 in the NumPy mirror) and it makes the arrival a little later.\n    sc = (srd(xa, ya, fw, fh) * (1 - tx) + srd(xb, ya, fw, fh) * tx) * (1 - ty) + (srd(xa, yb, fw, fh) * (1 - tx) + srd(xb, yb, fw, fh) * tx) * ty;\n    lvl = switch(push_mode > 1.5, 1.0 - sc, sc);\n    tp = switch(ease > 0.0, clamp(lvl / max(ease, 0.000001), 0.0, 1.0), 1.0);\n    sg = switch(push_mode > 1.5, 1.0, -1.0);\n    vx = sg * dx * spd * tp;\n    vy = sg * dy * spd * tp;\n} else {\n    fr = (nearest(in1, vec(ua, va)).x * (1 - tx) + nearest(in1, vec(ub, va)).x * tx) * (1 - ty) + (nearest(in1, vec(ua, vb)).x * (1 - tx) + nearest(in1, vec(ub, vb)).x * tx) * ty;\n    fg = (nearest(in1, vec(ua, va)).y * (1 - tx) + nearest(in1, vec(ub, va)).y * tx) * (1 - ty) + (nearest(in1, vec(ua, vb)).y * (1 - tx) + nearest(in1, vec(ub, vb)).y * tx) * ty;\n    vx = (fr - 0.5) * 2.0 * spd * (fw / max(fh, 1.0));\n    vy = (fg - 0.5) * 2.0 * spd;\n}\nvx = vx * present;\nvy = vy * present;\n\n// Inertia (Matt, 2026-11-29: \"settle more naturally\"): the push above is the TARGET velocity; the particle's own velocity (field texels per frame, kept in the state's\n// B and A) relaxes toward it: v = inertia * v_old + (1 - inertia) * target. inertia 0 is the plain first-order push; near 1 the sand is slow to start and slow to stop.\n// Around an attractor the target flips sign across the node, so the smoothed velocity averages to zero and the particle eases to rest instead of ticking at full speed.\nsvx = inertia * nearest(in2, norm).z + (1.0 - inertia) * vx;\nsvy = inertia * nearest(in2, norm).w + (1.0 - inertia) * vy;\n\nnpx = px + svx / fw;\nnpy = py + svy / fh;\nnpx = npx - floor(npx);\nnpy = npy - floor(npy);\n\nix = floor(norm.x * nstate);\niy = floor(norm.y * nstate);\nsidx = mod(iy * nstate + ix + roff, nstate * nstate);\nsx = mod(sidx, nstate);\nsy = floor(sidx / nstate);\nrx = nearest(in3, vec((sx + 0.5) / nstate, (sy + 0.5) / nstate)).x;\nry = nearest(in3, vec((sx + 0.5) / nstate, (sy + 0.5) / nstate)).y;\nrsp = switch(fract(nearest(in3, norm).z + rphase) < respawn_pct / 100.0, 1.0, 0.0);\nnpx = switch(rsp > 0.5, rx, npx);\nnpy = switch(rsp > 0.5, ry, npy);\nsvx = switch(rsp > 0.5, 0.0, svx);\nsvy = switch(rsp > 0.5, 0.0, svy);\n\nnpx = switch(reset_gate > 0.5, nearest(in3, norm).x, npx);\nnpy = switch(reset_gate > 0.5, nearest(in3, norm).y, npy);\nsvx = switch(reset_gate > 0.5, 0.0, svx);\nsvy = switch(reset_gate > 0.5, 0.0, svy);\n\nout1 = vec(npx, npy, svx, svy);\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"id": "gen-obj-2",
									"maxclass": "codebox",
									"numinlets": 3,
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
										"gen-obj-2",
										1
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
										2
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
						1860.0,
						560.0,
						232.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_particles_update @adapt 0 @dim 512 512 @type float32",
					"varname": "#0_particles_update"
				}
			},
			{
				"box": {
					"id": "obj-56",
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
									"code": "// codebox_pass.gen -- f_particles state hold: the previous frame's particle state, one frame late (the builder's feedback loop,\n// docs/max-reference/temporal_synthesis_architecture.md Pattern 1). An identity pass at the state size.\nout1 = in1;\n",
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
						1860.0,
						670.0,
						216.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name #0_particles_pass @adapt 0 @dim 512 512 @type float32",
					"varname": "#0_particles_pass"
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
						2577.243955371228,
						100.0,
						56.0,
						22.0
					],
					"text": "autopattr",
					"varname": "particles_autopattr"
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
						2357.243955371228,
						260.0,
						200.0,
						199.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						153.0,
						257.0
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
						2577.243955371228,
						200.0,
						80.0,
						21.0
					],
					"presentation": 1,
					"presentation_rect": [
						17.0,
						0.0,
						92.0,
						21.0
					],
					"text": "Particles"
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
						2577.243955371228,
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
					"id": "obj-19h",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.35,
						0.75,
						0.95,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Takes vecfield",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2589.243955371228,
						232.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						10.5,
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
						2577.243955371228,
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
					"id": "obj-17",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						30.0,
						120.0,
						80.0,
						22.0
					],
					"text": "vs_inState"
				}
			},
			{
				"box": {
					"id": "obj-18",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						30.0,
						150.0,
						145.0,
						22.0
					],
					"text": "prepend param src_mode"
				}
			},
			{
				"box": {
					"id": "obj-20a",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						130.0,
						120.0,
						50.0,
						22.0
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"id": "obj-100",
					"maxclass": "inlet",
					"comment": "vecfield: the flow the particles ride (Push = Field), or a scalar in R (Descend, Ascend)",
					"index": 0,
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						260.0,
						20.0,
						30.0,
						30.0
					]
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
					"id": "obj-20",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"fontname": "Ableton Sans Light",
					"hint": "How far a particle moves each frame, as a percent of the frame height (0.15 is about 0.4 texel on a 256-texel field). Field: the vecfield's strength times this. Descend: always this far, down the gradient.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_update::speed_pct",
					"parameter_enable": 1,
					"patching_rect": [
						46.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						16.666666666666668,
						58.0,
						27.0,
						43.0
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
							"parameter_longname": "speed_pct",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "speed_pct",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "speed_pct"
				}
			},
			{
				"box": {
					"id": "obj-21",
					"maxclass": "attrui",
					"attr": "speed_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						40.0,
						520.0,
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
						5.166666666666668,
						40.0,
						50.0,
						18.0
					],
					"text": "Speed",
					"textjustification": 1,
					"varname": "lbl_speed_pct"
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
					"hint": "Percent of the particles moved to a random position each frame. 0 is as sharp as the field allows; raising it keeps the picture alive and blurs it (1 percent leaves about two thirds of the sand on the lines).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_update::respawn_pct",
					"parameter_enable": 1,
					"patching_rect": [
						156.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						65.0,
						58.0,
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
							"parameter_longname": "respawn_pct",
							"parameter_mmax": 20.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "respawn_pct",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "respawn_pct"
				}
			},
			{
				"box": {
					"id": "obj-24",
					"maxclass": "attrui",
					"attr": "respawn_pct",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						190.0,
						520.0,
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
						53.5,
						40.0,
						50.0,
						18.0
					],
					"text": "Respawn",
					"textjustification": 1,
					"varname": "lbl_respawn_pct"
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
					"hint": "How slowly the sand starts and stops. 0 is the plain push (full speed until the particle reaches its resting place). Higher: each particle's velocity relaxes toward the push, so sand starts and turns softly. The time constant is 1 / (1 - Inertia) frames: 0.7 is about 3 frames, 0.9 is 10, 0.95 is 20, 0.99 is 100. Strong values overshoot a line and settle back, and take longer to arrive. Provisional default: tuned live.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_update::inertia",
					"parameter_enable": 1,
					"patching_rect": [
						266.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						113.33333333333333,
						58.0,
						27.0,
						43.0
					],
					"saved_attribute_attributes": {
						"activedialcolor": {
							"expression": ""
						},
						"valueof": {
							"parameter_initial": [
								0.85
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "inertia",
							"parameter_mmax": 0.99,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "inertia",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "inertia"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "inertia",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340.0,
						520.0,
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
						101.83333333333333,
						40.0,
						50.0,
						18.0
					],
					"text": "Inertia",
					"textjustification": 1,
					"varname": "lbl_inertia"
				}
			},
			{
				"box": {
					"id": "obj-29",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Descend and Ascend only: the particles slow down as they near the attractor, which is the darkest level for Descend and the brightest for Ascend (a scalar from 0 to 1). Within this brightness distance of it the speed shrinks to zero, so sand comes to rest instead of ticking. 0 is off. Higher values start slowing earlier and arrive later. Provisional default: tuned live.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_update::ease",
					"parameter_enable": 1,
					"patching_rect": [
						368.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						143.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.1
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "ease",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "ease",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "ease"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "ease",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						490.0,
						520.0,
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
						105.5,
						115.0,
						50.0,
						18.0
					],
					"text": "Ease",
					"textjustification": 1,
					"varname": "lbl_ease"
				}
			},
			{
				"box": {
					"id": "obj-32",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Density brightness. The same particles read the same brightness at any render size (normalized to a 1024 x 1024 render). Provisional range and default: tuned live.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_comp::gain",
					"parameter_enable": 1,
					"patching_rect": [
						478.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						189.0,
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
							"parameter_longname": "gain",
							"parameter_mmax": 4.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "gain",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "gain"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "gain",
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
						68.5,
						161.0,
						50.0,
						18.0
					],
					"text": "Gain",
					"textjustification": 1,
					"varname": "lbl_gain"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Exposure curve exponent, (v / (1 + v)) ^ expo: lower compresses highlights harder, higher keeps more contrast.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_comp::expo",
					"parameter_enable": 1,
					"patching_rect": [
						588.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						189.0,
						34.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.7
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "expo",
							"parameter_mmax": 1.5,
							"parameter_mmin": 0.3,
							"parameter_modmode": 3,
							"parameter_shortname": "expo",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "expo"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "expo",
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
						-5.5,
						161.0,
						50.0,
						18.0
					],
					"text": "Expo",
					"textjustification": 1,
					"varname": "lbl_expo"
				}
			},
			{
				"box": {
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Crossfade from the source alone (0) to the source plus the particle density (100).",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_comp::mix_pct",
					"parameter_enable": 1,
					"patching_rect": [
						698.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						117.0,
						189.0,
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
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "mix_pct",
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
						105.5,
						161.0,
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
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Grain size: each particle's dot is grown by this many capture pixels (a crisp disk, 1 pixel is 1/1024 of the frame). 0 is the plain dot. Costs output pixels, not particles.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_comp::size",
					"parameter_enable": 1,
					"patching_rect": [
						808.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						143.0,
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
							"parameter_longname": "size",
							"parameter_mmax": 4.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "size",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "size"
				}
			},
			{
				"box": {
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "size",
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
						-5.5,
						115.0,
						50.0,
						18.0
					],
					"text": "Size",
					"textjustification": 1,
					"varname": "lbl_size"
				}
			},
			{
				"box": {
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Edge hardness of the grown dots (Size above 0): 1 is a crisp disk, lower falls off toward the rim, 0 is a soft round dot.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_comp::hardness",
					"parameter_enable": 1,
					"patching_rect": [
						918.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						43.0,
						143.0,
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
							"parameter_longname": "hardness",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "hardness",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "hardness"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "hardness",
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
						31.5,
						115.0,
						50.0,
						18.0
					],
					"text": "Hard",
					"textjustification": 1,
					"varname": "lbl_hardness"
				}
			},
			{
				"box": {
					"id": "obj-47",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "A black point on the density layer: everything below it goes black and the rest is rescaled, so faint sprinkle and thin halos drop out and the lines stay crisp.",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_particles_comp::thresh",
					"parameter_enable": 1,
					"patching_rect": [
						1028.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						80.0,
						143.0,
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
							"parameter_longname": "thresh",
							"parameter_mmax": 0.95,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "thresh",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "thresh"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "thresh",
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
						68.5,
						115.0,
						50.0,
						18.0
					],
					"text": "Thresh",
					"textjustification": 1,
					"varname": "lbl_thresh"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Field: the particles ride the field as a vecfield (tracers in a flow; patch an f_vf_fluid out). Descend: the particles slide down the gradient of the scalar in R, toward the darker (sand on a Chladni figure; patch f_chladni's third outlet in with its gain at 0.5 or lower, since a clamped scalar has no gradient). Ascend: the same, toward the brighter (patch a smooth brightness image). A scalar that is flat, clamped to black or white, has no gradient there and the particles do not move: f_chladni's first outlet is black almost everywhere at its default sharpness, so use its third outlet with Descend, or lower the sharpness a lot.",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_particles_update::push_mode",
					"parameter_enable": 1,
					"patching_rect": [
						1130.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						36.0,
						21.0,
						70.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Field",
								"Descend",
								"Ascend"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "push_mode",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "push_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "push_mode"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "push_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						640.0,
						520.0,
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
						6.0,
						19.0,
						30.0,
						18.0
					],
					"text": "Push",
					"textjustification": 0,
					"varname": "lbl_push_mode"
				}
			},
			{
				"box": {
					"id": "obj-53",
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
						2577.243955371228,
						130.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						131.0,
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
					"id": "obj-54",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2577.243955371228,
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
						490.0,
						1132.0,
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
						630.0,
						1132.0,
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
						630.0,
						1162.0,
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
						540.0,
						1132.0,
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
						540.0,
						1162.0,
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
						490.0,
						1192.0,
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
						620.0,
						1192.0,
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
					"id": "obj-raw-1",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1512.0,
						330.0,
						22.0
					],
					"text": "jit.gl.slab vsynth @inputs 1 @rectangle 0 @type float32",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-2",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1542.0,
						100.0,
						22.0
					],
					"text": "route out_name",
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
					"id": "obj-raw-3",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1572.0,
						110.0,
						22.0
					],
					"text": "prepend texture",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-4",
					"maxclass": "newobj",
					"patching_rect": [
						190.0,
						1512.0,
						50.0,
						22.0
					],
					"text": "r draw",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-5",
					"maxclass": "message",
					"patching_rect": [
						190.0,
						1542.0,
						90.0,
						22.0
					],
					"text": "getout_name",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-6",
					"maxclass": "newobj",
					"patching_rect": [
						410.0,
						1512.0,
						400.0,
						22.0
					],
					"text": "jit.gl.node vsynth @capture 1 @name #0.pnode @type float32 @adapt 0 @dim 1024 1024 @erase_color 0 0 0 0",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"jit_gl_texture",
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-7",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1612.0,
						330.0,
						22.0
					],
					"text": "jit.gl.shader vsynth @name #0.ps @file f_particles_points.jxs",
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
					"id": "obj-raw-8",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1642.0,
						400.0,
						22.0
					],
					"text": "jit.gl.gridshape vsynth @shape plane @dim 2 2 @matrixoutput 1 @automatic 0",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-9",
					"maxclass": "newobj",
					"patching_rect": [
						30.0,
						1682.0,
						600.0,
						22.0
					],
					"text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0",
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
					"id": "obj-raw-10",
					"maxclass": "newobj",
					"patching_rect": [
						650.0,
						1512.0,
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
					"id": "obj-raw-11",
					"maxclass": "newobj",
					"patching_rect": [
						650.0,
						1542.0,
						60.0,
						22.0
					],
					"text": "delay 300",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-12",
					"maxclass": "newobj",
					"patching_rect": [
						650.0,
						1572.0,
						100.0,
						22.0
					],
					"text": "t b b b b b b",
					"numinlets": 1,
					"numoutlets": 6,
					"outlettype": [
						"bang",
						"bang",
						"bang",
						"bang",
						"bang",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-13",
					"maxclass": "message",
					"patching_rect": [
						650.0,
						1612.0,
						90.0,
						22.0
					],
					"text": "param weight 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-15",
					"maxclass": "message",
					"patching_rect": [
						850.0,
						1612.0,
						90.0,
						22.0
					],
					"text": "param n 512",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-17",
					"maxclass": "message",
					"patching_rect": [
						1050.0,
						1612.0,
						110.0,
						22.0
					],
					"text": "dim 512 512, bang",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-18",
					"maxclass": "message",
					"patching_rect": [
						1170.0,
						1612.0,
						110.0,
						22.0
					],
					"text": "param nstate 512",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-60",
					"maxclass": "newobj",
					"patching_rect": [
						410.0,
						1412.0,
						40.0,
						22.0
					],
					"text": "r dim",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						"dim"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-61",
					"maxclass": "newobj",
					"patching_rect": [
						410.0,
						1442.0,
						70.0,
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
					"id": "obj-raw-62",
					"maxclass": "message",
					"patching_rect": [
						410.0,
						1472.0,
						70.0,
						22.0
					],
					"text": "dim $1 $2",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-63",
					"maxclass": "newobj",
					"patching_rect": [
						510.0,
						1442.0,
						70.0,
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
					"id": "obj-raw-64",
					"maxclass": "newobj",
					"patching_rect": [
						510.0,
						1472.0,
						120.0,
						22.0
					],
					"text": "prepend param resx",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-65",
					"maxclass": "newobj",
					"patching_rect": [
						650.0,
						1472.0,
						120.0,
						22.0
					],
					"text": "prepend param resy",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-66",
					"maxclass": "newobj",
					"patching_rect": [
						510.0,
						1502.0,
						120.0,
						22.0
					],
					"text": "prepend param capw",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-67",
					"maxclass": "newobj",
					"patching_rect": [
						650.0,
						1502.0,
						120.0,
						22.0
					],
					"text": "prepend param caph",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-20",
					"maxclass": "newobj",
					"patching_rect": [
						910.0,
						832.0,
						58.0,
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
					"id": "obj-raw-21",
					"maxclass": "newobj",
					"patching_rect": [
						910.0,
						862.0,
						40.0,
						22.0
					],
					"text": "t b b",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-22",
					"maxclass": "message",
					"patching_rect": [
						940.0,
						892.0,
						190.0,
						22.0
					],
					"text": "read f_particles_seed512.jxf, bang",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-23",
					"maxclass": "newobj",
					"patching_rect": [
						940.0,
						922.0,
						190.0,
						22.0
					],
					"text": "jit.matrix 4 float32 512 512",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-24",
					"maxclass": "newobj",
					"patching_rect": [
						910.0,
						952.0,
						300.0,
						22.0
					],
					"text": "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-30",
					"maxclass": "button",
					"patching_rect": [
						40.0,
						1112.0,
						24.0,
						24.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"presentation": 1,
					"presentation_rect": [
						11.0,
						225.0,
						24.0,
						24.0
					],
					"varname": "reset_button",
					"hint": "Return every particle to its seed position",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"outlinecolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"blinkcolor": [
						0.95,
						0.65,
						0.3,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-31",
					"maxclass": "comment",
					"patching_rect": [
						40.0,
						1138.0,
						50.0,
						18.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"presentation": 1,
					"presentation_rect": [
						-2.0,
						207.0,
						50.0,
						18.0
					],
					"text": "Reset",
					"textjustification": 1,
					"varname": "lbl_reset"
				}
			},
			{
				"box": {
					"id": "obj-raw-32",
					"maxclass": "newobj",
					"patching_rect": [
						40.0,
						1172.0,
						40.0,
						22.0
					],
					"text": "t b b",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-33",
					"maxclass": "newobj",
					"patching_rect": [
						130.0,
						1112.0,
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
					"id": "obj-raw-34",
					"maxclass": "newobj",
					"patching_rect": [
						130.0,
						1142.0,
						60.0,
						22.0
					],
					"text": "delay 400",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-35",
					"maxclass": "message",
					"patching_rect": [
						100.0,
						1212.0,
						30.0,
						22.0
					],
					"text": "0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-36",
					"maxclass": "message",
					"patching_rect": [
						40.0,
						1212.0,
						110.0,
						22.0
					],
					"text": "param reset_gate 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-37",
					"maxclass": "newobj",
					"patching_rect": [
						210.0,
						1212.0,
						50.0,
						22.0
					],
					"text": "r draw",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-38",
					"maxclass": "newobj",
					"patching_rect": [
						210.0,
						1242.0,
						30.0,
						22.0
					],
					"text": "i",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-39",
					"maxclass": "newobj",
					"patching_rect": [
						250.0,
						1272.0,
						30.0,
						22.0
					],
					"text": "+ 1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-40",
					"maxclass": "newobj",
					"patching_rect": [
						210.0,
						1272.0,
						40.0,
						22.0
					],
					"text": "sel 2",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-41",
					"maxclass": "message",
					"patching_rect": [
						210.0,
						1302.0,
						120.0,
						22.0
					],
					"text": "param reset_gate 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-50",
					"maxclass": "newobj",
					"patching_rect": [
						410.0,
						1112.0,
						50.0,
						22.0
					],
					"text": "r draw",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-51",
					"maxclass": "newobj",
					"patching_rect": [
						410.0,
						1142.0,
						110.0,
						22.0
					],
					"text": "counter 0 262143",
					"numinlets": 5,
					"numoutlets": 4,
					"outlettype": [
						"int",
						"",
						"",
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-52",
					"maxclass": "newobj",
					"patching_rect": [
						410.0,
						1182.0,
						330.0,
						22.0
					],
					"text": "expr $i1*0.61803398875 - floor($i1*0.61803398875)",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"float"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-53",
					"maxclass": "newobj",
					"patching_rect": [
						410.0,
						1212.0,
						140.0,
						22.0
					],
					"text": "prepend param rphase",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-54",
					"maxclass": "newobj",
					"patching_rect": [
						760.0,
						1182.0,
						190.0,
						22.0
					],
					"text": "expr ($i1*7919+13) % 262144",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					]
				}
			},
			{
				"box": {
					"id": "obj-raw-55",
					"maxclass": "newobj",
					"patching_rect": [
						760.0,
						1212.0,
						130.0,
						22.0
					],
					"text": "prepend param roff",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"speed_pct",
						"speed_arrow",
						0.0,
						2.0,
						16.166666666666668,
						0.0,
						"respawn_pct",
						"rebirth",
						0.0,
						20.0,
						64.5,
						0.0,
						"inertia",
						"trail",
						0.0,
						0.99,
						112.83333333333333,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						410.0,
						1512.0,
						153.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						101.0,
						153.0,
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
						"size",
						"dot_size",
						0,
						4,
						9.0,
						0.0,
						"hardness",
						"soft_dot",
						0.0,
						1.0,
						46.0,
						0.0,
						"thresh",
						"threshold",
						0.0,
						0.95,
						83.0,
						0.0,
						"ease",
						"ease",
						0.0,
						1.0,
						120.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_1",
					"patching_rect": [
						410.0,
						1532.0,
						153.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						130.0,
						153.0,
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
						"expo",
						"curve_expo",
						0.3,
						1.5,
						9.0,
						0.0,
						"gain",
						"gain_bar",
						0.0,
						4.0,
						83.0,
						0.0,
						"mix_pct",
						"a_to_b",
						0.0,
						100.0,
						120.0,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_2",
					"patching_rect": [
						410.0,
						1552.0,
						153.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						176.0,
						153.0,
						12.0
					]
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_src_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30.0,
						184.0,
						84.0,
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
						2577.243955371228,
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
					"text": "s #0_speed_pct",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.5,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s3"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_respawn_pct",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						156.5,
						310.0,
						102.0,
						22.0
					],
					"id": "rt-s4"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_inertia",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						266.5,
						310.0,
						78.0,
						22.0
					],
					"id": "rt-s5"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_ease",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						368.0,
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
					"text": "s #0_gain",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						478.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s7"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_expo",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						588.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s8"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_mix_pct",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						698.0,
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
					"text": "s #0_size",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						808.0,
						310.0,
						60.0,
						22.0
					],
					"id": "rt-s10"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_hardness",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						310.0,
						84.0,
						22.0
					],
					"id": "rt-s11"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_thresh",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1028.0,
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
					"text": "s #0_push_mode",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1130.0,
						310.0,
						90.0,
						22.0
					],
					"id": "rt-s13"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_fw",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						490.0,
						1226.0,
						50.0,
						22.0
					],
					"id": "rt-s14"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_fh",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						620.0,
						1226.0,
						50.0,
						22.0
					],
					"id": "rt-s15"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_nstate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1170.0,
						1646.0,
						72.0,
						22.0
					],
					"id": "rt-s16"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_capw",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						510.0,
						1536.0,
						60.0,
						22.0
					],
					"id": "rt-s17"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_caph",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						650.0,
						1536.0,
						60.0,
						22.0
					],
					"id": "rt-s18"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reset_gate",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						1246.0,
						96.0,
						22.0
					],
					"id": "rt-s19"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_reset_gate_2",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						210.0,
						1336.0,
						108.0,
						22.0
					],
					"id": "rt-s20"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_rphase",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						410.0,
						1246.0,
						72.0,
						22.0
					],
					"id": "rt-s21"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "s #0_roff",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						760.0,
						1246.0,
						60.0,
						22.0
					],
					"id": "rt-s22"
				}
			},
			{
				"box": {
					"maxclass": "newobj",
					"text": "r #0_src_mode",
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
					"text": "r #0_gain",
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
					"text": "r #0_expo",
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
					"text": "r #0_mix_pct",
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
					"text": "r #0_size",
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
					"text": "r #0_hardness",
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
					"text": "r #0_thresh",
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
					"text": "r #0_capw",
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
					"text": "r #0_caph",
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
					"text": "r #0_speed_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						492.0,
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
					"text": "r #0_respawn_pct",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						190.0,
						492.0,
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
					"text": "r #0_inertia",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						492.0,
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
					"text": "r #0_ease",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						492.0,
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
					"text": "r #0_push_mode",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						492.0,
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
					"text": "r #0_fw",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						492.0,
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
					"text": "r #0_fh",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						940.0,
						492.0,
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
					"text": "r #0_nstate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1090.0,
						492.0,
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
					"text": "r #0_reset_gate",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1240.0,
						492.0,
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
					"text": "r #0_reset_gate_2",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1390.0,
						492.0,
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
					"text": "r #0_rphase",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1540.0,
						492.0,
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
					"text": "r #0_roff",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						1690.0,
						492.0,
						110.0,
						22.0
					],
					"outlettype": [
						""
					],
					"id": "rt-r22"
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
						"obj-5",
						0
					],
					"midpoints": [
						39.5,
						148.0,
						28.0,
						148.0,
						28.0,
						444.0,
						1869.5,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-17",
						1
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
						"obj-20a",
						0
					],
					"destination": [
						"obj-55",
						0
					],
					"midpoints": [
						139.5,
						148.0,
						23.0,
						148.0,
						23.0,
						554.0,
						1869.5,
						554.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-20a",
						0
					],
					"destination": [
						"obj-56",
						0
					],
					"midpoints": [
						139.5,
						148.0,
						18.0,
						148.0,
						18.0,
						664.0,
						1869.5,
						664.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-20a",
						0
					],
					"destination": [
						"obj-5",
						0
					],
					"midpoints": [
						139.5,
						148.0,
						13.0,
						148.0,
						13.0,
						444.0,
						1869.5,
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
					],
					"midpoints": [
						1869.5,
						478.0,
						2108.0,
						478.0,
						2108.0,
						736.0,
						1869.5,
						736.0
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
					],
					"midpoints": [
						1968.0,
						481.0,
						2120.0,
						481.0,
						2120.0,
						733.0,
						1939.5,
						733.0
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
						"obj-55",
						0
					],
					"midpoints": [
						269.5,
						98.0,
						8.0,
						98.0,
						8.0,
						554.0,
						1869.5,
						554.0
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
						2
					],
					"midpoints": [
						269.5,
						98.0,
						28.0,
						98.0,
						28.0,
						444.0,
						2066.5,
						444.0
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
						"obj-55",
						1
					],
					"midpoints": [
						1869.5,
						704.0,
						2132.0,
						704.0,
						2132.0,
						548.0,
						1976.0,
						548.0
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
						499.5,
						1160.0,
						23.0,
						1160.0,
						23.0,
						444.0,
						1869.5,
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
						"obj-55",
						0
					],
					"destination": [
						"obj-raw-1",
						0
					],
					"midpoints": [
						1869.5,
						588.0,
						2144.0,
						588.0,
						2144.0,
						1506.0,
						39.5,
						1506.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-4",
						0
					],
					"destination": [
						"obj-raw-5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-5",
						0
					],
					"destination": [
						"obj-raw-1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-1",
						1
					],
					"destination": [
						"obj-raw-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-2",
						0
					],
					"destination": [
						"obj-raw-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-3",
						0
					],
					"destination": [
						"obj-raw-9",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-8",
						0
					],
					"destination": [
						"obj-raw-9",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-6",
						0
					],
					"destination": [
						"obj-5",
						1
					],
					"midpoints": [
						419.5,
						1540.0,
						18.0,
						1540.0,
						18.0,
						444.0,
						1968.0,
						444.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-10",
						0
					],
					"destination": [
						"obj-raw-11",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-11",
						0
					],
					"destination": [
						"obj-raw-12",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-12",
						5
					],
					"destination": [
						"obj-raw-18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-12",
						4
					],
					"destination": [
						"obj-raw-13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-13",
						0
					],
					"destination": [
						"obj-raw-7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-12",
						2
					],
					"destination": [
						"obj-raw-15",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-15",
						0
					],
					"destination": [
						"obj-raw-7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-12",
						0
					],
					"destination": [
						"obj-raw-17",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-17",
						0
					],
					"destination": [
						"obj-raw-8",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-60",
						0
					],
					"destination": [
						"obj-raw-61",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-61",
						0
					],
					"destination": [
						"obj-raw-62",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-62",
						0
					],
					"destination": [
						"obj-raw-6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-61",
						0
					],
					"destination": [
						"obj-raw-63",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-63",
						0
					],
					"destination": [
						"obj-raw-64",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-64",
						0
					],
					"destination": [
						"obj-raw-7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-63",
						1
					],
					"destination": [
						"obj-raw-65",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-65",
						0
					],
					"destination": [
						"obj-raw-7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-63",
						0
					],
					"destination": [
						"obj-raw-66",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-63",
						1
					],
					"destination": [
						"obj-raw-67",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-20",
						0
					],
					"destination": [
						"obj-raw-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-21",
						1
					],
					"destination": [
						"obj-raw-22",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-22",
						0
					],
					"destination": [
						"obj-raw-23",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-23",
						0
					],
					"destination": [
						"obj-raw-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-21",
						0
					],
					"destination": [
						"obj-raw-24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-24",
						0
					],
					"destination": [
						"obj-55",
						2
					],
					"midpoints": [
						919.5,
						980.0,
						13.0,
						980.0,
						13.0,
						554.0,
						2082.5,
						554.0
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
						"obj-raw-32",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-30",
						0
					],
					"destination": [
						"obj-raw-32",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-33",
						0
					],
					"destination": [
						"obj-raw-34",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-34",
						0
					],
					"destination": [
						"obj-raw-32",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-32",
						1
					],
					"destination": [
						"obj-raw-35",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-35",
						0
					],
					"destination": [
						"obj-raw-38",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-32",
						0
					],
					"destination": [
						"obj-raw-36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-37",
						0
					],
					"destination": [
						"obj-raw-38",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-38",
						0
					],
					"destination": [
						"obj-raw-39",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-39",
						0
					],
					"destination": [
						"obj-raw-38",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-38",
						0
					],
					"destination": [
						"obj-raw-40",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-40",
						0
					],
					"destination": [
						"obj-raw-41",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-50",
						0
					],
					"destination": [
						"obj-raw-51",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-51",
						0
					],
					"destination": [
						"obj-raw-52",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-52",
						0
					],
					"destination": [
						"obj-raw-53",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-51",
						0
					],
					"destination": [
						"obj-raw-54",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-raw-54",
						0
					],
					"destination": [
						"obj-raw-55",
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
						"rt-s1",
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
						"obj-41",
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
						"obj-44",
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
						"obj-47",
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
						"obj-50",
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
						"obj-rd-3",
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
						"obj-rd-4",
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
						"obj-raw-18",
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
						"obj-raw-66",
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
						"obj-raw-67",
						0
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
						"obj-raw-36",
						0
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
						"obj-raw-41",
						0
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
						"obj-raw-53",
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
						"obj-raw-55",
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
						1869.5,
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
						1869.5,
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
						349.5,
						443.0,
						1869.5,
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
						499.5,
						443.0,
						1869.5,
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
						649.5,
						443.0,
						1869.5,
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
						799.5,
						443.0,
						1869.5,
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
						949.5,
						443.0,
						1869.5,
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
						"obj-48",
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
						"obj-5",
						0
					],
					"midpoints": [
						1099.5,
						443.0,
						1869.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						1249.5,
						443.0,
						1869.5,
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
						"obj-5",
						0
					],
					"midpoints": [
						1399.5,
						443.0,
						1869.5,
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
						"obj-55",
						0
					],
					"midpoints": [
						49.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						199.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						349.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						499.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						649.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						799.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						949.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1099.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1249.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1399.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1549.5,
						553.0,
						1869.5,
						553.0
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
						"obj-55",
						0
					],
					"midpoints": [
						1699.5,
						553.0,
						1869.5,
						553.0
					]
				}
			}
		],
		"parameters": {
			"obj-20": [
				"speed_pct",
				"speed_pct",
				0
			],
			"obj-23": [
				"respawn_pct",
				"respawn_pct",
				0
			],
			"obj-26": [
				"inertia",
				"inertia",
				0
			],
			"obj-29": [
				"ease",
				"ease",
				0
			],
			"obj-32": [
				"gain",
				"gain",
				0
			],
			"obj-35": [
				"expo",
				"expo",
				0
			],
			"obj-38": [
				"mix_pct",
				"mix_pct",
				0
			],
			"obj-41": [
				"size",
				"size",
				0
			],
			"obj-44": [
				"hardness",
				"hardness",
				0
			],
			"obj-47": [
				"thresh",
				"thresh",
				0
			],
			"obj-50": [
				"push_mode",
				"push_mode",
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