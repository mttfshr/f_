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
						30.0,
						452.0,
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
						100.0,
						452.0,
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
					"numoutlets": 18,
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
						"",
						"",
						""
					],
					"patching_rect": [
						56.5,
						204.0,
						1303.0,
						22.0
					],
					"text": "route split_mode split_axes split_lines split_x split_y angle1 angle2 ring_r rings thickness_px profile_mode wavy_amp feather_px gap_px gap_r gap_g gap_b fit_mode"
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
									"code": "// codebox_split.gen -- f_splitscreen: the one stage. Divides the frame into up to four regions, one texture each.\n// Stateless, per pixel. Float32. Mirror: tests/modules/splitscreen/splitscreen_mirror.py (conventions in its\n// docstring; T001/T002 record the numbers).\n//\n// Conventions (the mirror's, settled 2026-12-18):\n//   - angles are true screen line directions (0 = horizontal), aspect-corrected: x scaled by w/h (the pix's\n//     dim, safe here because in1 carries a render-sized texture in the module), so 45 reads as 45 on any frame\n//     and the ring stays circular.\n//   - signed distance to the line through the pivot at angle a: s = dy*cos(a) - dx*sin(a); the NEGATIVE side\n//     is the region-A side.\n//   - region index = side(line1) + 2*side(line2), side 0 = s < 0:\n//       Rect:  line1 = the X split, line2 = the Y split -> A TL, B TR, C BL, D BR\n//       Angle: line1 = the ANGLE-2 line, line2 = the ANGLE-1 line (defaults 0/270 reproduce Rect XY);\n//              split_lines 0 turns the angle-1 line OFF (one line -> regions A/B; FR-004's wording corrected\n//              in T002: the disableable line is angle1's)\n//       Ring:  line1 = the ring boundary (side 0 = inside), line2 = the angle-1 line;\n//              split_lines 0 = disc/ring only (regions A/B; FR-005)\n//   - feather and gap are px at 1080p, scaled by dim.y/1080; region weights renormalize (sum to 1);\n//   - fit (Rect only, D1): Reveal samples each input at the pixel's own UV; Fit samples the input at the UV\n//     remapped into its region rectangle (clamped bilinear sample(); 2026-12-18: the four-tap nearest\n//     version used dim as the INPUT's texel grid \u2014 a codebox cannot size an input texture (f_formconstants\n//     precedent) \u2014 so it read blocky color blocks at every input not render-sized; sample() sizes itself);\n//   - multi-ring (2026-12-19/20, Matt: \"a rings number, each ring's thickness\n//     controllable\"; WFG-driven: ring k reads the profile's column k, so a WFG's\n//     vertical stripes ARE the ring thicknesses; the radar-sweep semantics):\n//     rings = the ring count 1..24; ring k's ABSOLUTE radius = ring_r x\n//     thickness_px x in5's R channel at u = k / (rings + 1) (Index mode; Wavy\n//     adds wavy_amp * theta/2pi to u first, theta the aspect-corrected angle\n//     with the (0,0) atan2 bias); NESTED CLAMP: the drawn radii are a running\n//     min outermost-in, so rings never cross (a stripe pinches shut and\n//     reopens as the sweep moves); each ring carries its own input\n//     (ring k -> input k-1 mod 4); the region beyond the outermost DRAWN\n//     boundary continues the cycle (outermost drawn boundary's input + 1); no\n//     profile -> EVEN rings (Matt 2026-12-19: \"nothing on 5 should show 8\n//     equally sized rings\"): ring k at ring_r x (rings+1-k)/rings, rings=1\n//     unchanged (the plain disc/ring at ring_r); NO angle line in Ring mode\n//     (split_lines is ignored there).\n//   - unconnected inputs (src_a..d, driven by vs_inState) are black; bypass_gate passes input A on out1 and\n//     a neutral mask (A = 1) on out2.\n//   - mode 0 Rect, 1 Angle, 2 Ring; axes 0 X, 1 Y, 2 XY (Rect); split_lines 0 One, 1 Two (Angle/Ring);\n//     fit 0 Reveal, 1 Fit.\n// Params are named so none equals a jit.gl.pix attribute (split_mode, split_axes, split_lines, fit_mode, gap_px).\n\n// a smoothstep that works with a param-driven edge (step() with two literals folds wrong)\nsstep(e0, e1, xv) {\n    tv = clamp((xv - e0) / (e1 - e0), 0, 1);\n    return tv * tv * (3 - 2 * tv);\n}\n\n\nParam split_mode(0);\nParam split_axes(2);\nParam split_lines(1);\nParam split_x(0.5);\nParam split_y(0.5);\nParam angle1(0);\nParam angle2(270);\nParam ring_r(0.5);\nParam rings(1);   // Ring only: the ring count 1..24 (Matt 2026-12-19)\nParam thickness_px(1.0);\nParam profile_mode(0);\nParam wavy_amp(0.08);\nParam feather_px(1);\nParam gap_px(0);\nParam gap_r(0);\nParam gap_g(0);\nParam gap_b(0);\nParam fit_mode(0);\nParam src_a(1);\nParam src_b(0);\nParam src_c(0);\nParam src_d(0);\nParam bypass_gate(0);\n\nasp = dim.x / dim.y;\n\n// ---- the two signed distances (screen units, x aspect-corrected) ----\ndx = (norm.x - split_x) * asp;\ndy = norm.y - split_y;\noff = -1000;                          // an unused line: all side-0\n\na1 = angle1 * DEGTORAD;\na2 = angle2 * DEGTORAD;\ns_ang1 = dy * cos(a1) - dx * sin(a1);  // the angle-1 line (line2)\ns_ang2 = dy * cos(a2) - dx * sin(a2);  // the angle-2 line (line1)\n\ns_rect1 = norm.x - split_x;            // the X split (line1, side 0 = left)\ns_rect2 = norm.y - split_y;            // the Y split (line2, side 0 = top)\n\nring_rad = sqrt(dx * dx + dy * dy);\ns_ring1 = ring_rad - ring_r;                // the ring boundary (line1, side 0 = inside)\n\n// Rect: line1/2 by the axes menu; Angle: line1 = angle2's line, line2 = angle1's (off when split_lines 0);\n// Ring: line1 = the boundary, line2 = the angle line (off when split_lines 0)\n// Rect axes Y: the mirror puts the Y split on LINE2 and line1 off (regions A top / B bottom,\n// C/D unused); axes X mirrors that on line1 (A left / B right)\ns1 = switch(split_mode < 0.5,\n            switch(split_axes > 0.5 && split_axes < 1.5, off, s_rect1),\n            switch(split_mode < 1.5, s_ang2, s_ring1));\ns2 = switch(split_mode < 0.5,\n            switch(split_axes > 0.5, s_rect2, off),\n            switch(split_mode < 1.5, switch(split_lines < 0.5, off, s_ang1),\n                   switch(split_lines < 0.5, off, s_ang1)));\n\n// ---- region weights, renormalized to sum to 1 ----\nfuv = feather_px * dim.y / 1080;\n// Rect and Angle: the two-line weights (Ring overrides below)\nw1n = switch(fuv <= 0, switch(s1 < 0, 1, 0), 1 - sstep(0 - fuv, fuv, s1));\nw2n = switch(fuv <= 0, switch(s2 < 0, 1, 0), 1 - sstep(0 - fuv, fuv, s2));\nwa = w1n * w2n;\nwb = (1 - w1n) * w2n;\nwc = w1n * (1 - w2n);\nwd = (1 - w1n) * (1 - w2n);\nwtot = wa + wb + wc + wd + 1e-9;       // the renormalization (sum identity)\nwa = wa / wtot;\nwb = wb / wtot;\nwc = wc / wtot;\nwd = wd / wtot;\n\n// ---- Ring: the multi-ring partition (2026-12-18) ----\n// Boundaries outermost-in: boundary 1 at ring_r; boundary b+1 sits\n// thickness_px * profile(u_b) inside boundary b, u_b = b/(bands+1) (index) or\n// u_b + wavy_amp*theta/(2pi) (wavy). Band b (innermost band 1) is the shell\n// between boundary b-1 and boundary b, input (b-1) mod 4; the region beyond\n// the outermost boundary continues the cycle (rings mod 4). NO angle line in\n// Ring mode at all.\nin_ring = split_mode > 1.5;\n// The Rings control (Matt 2026-12-19, ABSOLUTE profile-as-radius, his \"radar\n// sweep\"): ring k sits AT ring_r x profile(u = k/(rings+1)) -- the profile\n// texture's R channel, Thickness a global scale. A WFG there makes the rings\n// travel outward/inward independently (never change their own width); a\n// column at 0 puts its ring at the pivot (ring gone), at 1 at ring_r.\n// Rings carry their own input: ring k -> input k-1 mod 4, and the rings\n// NEVER cross (Matt, 2026-12-19: the b/w-stripe metaphor) -- the clamp\n// walk below enforces monotone radii. No angle line in Ring (split_lines\n// ignored).\nnb = clamp(floor(rings + 0.5), 1, 24);             // the boundary count = the ring count, 1..24\ntheta = atan2(dy + 1e-7, dx);                      // biased: (0,0) never reaches atan2\n                                                   // (the mirror's own convention); the\n                                                   // /2pi happens at each wavy use\n// NESTED CLAMP (Matt's pick, 2026-12-19; the mirror's ring_weights): the drawn\n// radii walk the rings outermost-in with a running min -- a ring's drawn radius\n// = min(its profile tap, the ring outside it). Rings never cross: a ring whose\n// column rises above its outer neighbor's collapses onto it (a stripe pinching\n// shut; it reopens as the sweep moves). No arrays, no sort (GenExpr has neither\n// on the GPU); pure scalar accumulators. Ring k carries its own input\n// ((k-1) mod 4); the region beyond the outermost drawn boundary = that input\n// + 1 mod 4 (the continuation; at rings=1 it is the old disc/ring: A in, B out).\nracc_a = 0; racc_b = 0; racc_c = 0; racc_d = 0;    // band shell sums (loop-carried)\nrprev_in = 1;                                      // I_0: the pivot is inside everything\nrmin = 1.01;                                       // the running min above any radius\nracc_last_a = 0; racc_last_i = 0; racc_last_s = 0;       // the LAST emitted shell (the\n                                                   // innermost band) and its input\ndrawn_count = 0;                                   // rings that actually drew (rk_rad > 0)\n// Wavy offset hoisted (the GL3 transformer trips on statements nested three ifs\n// deep; every hoistable expression goes to the top -- measured in the bisection,\n// 2026-12-19, tests/jobs 00:37..00:44)\nwav_off = switch(profile_mode > 0.5, wavy_amp * theta / 6.28318530718, 0);\n// The connected guard (the f_caustic probe: an unconnected pix inlet reads the\n// constant (0, 0, 0, 1); sum the R channel at the four corners): a corner sum\n// of 0 (unconnected, OR a connected all-black frame -- the probe cannot tell\n// the two apart) takes the no-profile arm: EVEN rings from the pivot to\n// ring_r, and Thickness is inert there.\nwalk1 = switch(fuv <= 0, 0, 1);                    // 1 = feathered, 0 = hard edges\nrconn_sum = sample(in5, vec(0.25, 0.25)).x + sample(in5, vec(0.75, 0.25)).x\n          + sample(in5, vec(0.25, 0.75)).x + sample(in5, vec(0.75, 0.75)).x;\nrconn = switch(rconn_sum > 0, 1, 0);\npv_out = sample(in5, vec(1.0 / (nb + 1) + wav_off, 0.5), boundmode=\"clamp\").x * thickness_px;\nbeyond_rad = ring_r * switch(rconn > 0.5, pv_out, 1 - rconn) * in_ring;\n                                                   // no-profile arm = 1: ring 1\n                                                   // of the even spread sits at\n                                                   // ring_r ((nb - 0)/nb)\nbeyond_in = switch(walk1 > 0.5, 1 - sstep(0 - fuv, fuv, ring_rad - beyond_rad), switch(ring_rad - beyond_rad < 0, 1, 0));\nracc_b2 = switch(beyond_rad > 1e-6, 1 - beyond_in, 0.0);\nfor (rk = 0; rk < 24; rk += 1) {\n    pv = sample(in5, vec((rk + 1) / (nb + 1) + wav_off, 0.5), boundmode=\"clamp\").x * thickness_px;\n    rk_rad = ring_r * switch(rconn > 0.5, pv, (nb - rk) / nb) *\n             switch(rk < nb, 1, 0) * in_ring;\n                                                   // the no-profile arm (Matt\n                                                   // 2026-12-19): even rings --\n                                                   // ring 1 (rk 0) at ring_r,\n                                                   // ring nb at ring_r/nb\n    rk_rad = min(rk_rad, rmin - 1e-4);             // the clamp: nested, rings never cross\n    // kin_v: inside(rk_rad), EXCEPT an inactive ring (r <= 0): its inside = the\n    // previous boundary's inside (rprev_in -- the shell it emits is 0).\n    kin_inside = switch(walk1 > 0.5, 1 - sstep(0 - fuv, fuv, ring_rad - rk_rad),\n                                  switch(ring_rad - rk_rad < 0, 1, 0));\n    kin_v = switch(in_ring > 0.5 && rk_rad > 1e-6, kin_inside, rprev_in);\n    band = rprev_in - kin_v;                         // the shell this boundary closes\n    // BAND OWNERSHIP (the mirror's model, 31/31): the zone between ring k and\n    // ring k+1 belongs to ring k -- the OUTER of the pair -- so the shell that\n    // ring k's step closes (between rings k-1 and k) carries ring k-1's input:\n    kin_imod = mod(rk - 1, 4);                     // input (rk - 1) mod 4 (the\n                                                   // step's band belongs to ring\n                                                   // rk, 1-based: rings 1..4 map to\n                                                   // A..D, 5..8 wrap to A..D); the\n                                                   // rk = 0 step's band (the beyond\n                                                   // region) is excluded below\n                                                         // (ring 1's step's band);\n                                                         // the post block adds it\n    racc_a = racc_a + switch(kin_imod < 0.5 && rk > 0.5, band, 0);\n    racc_b = racc_b + switch(kin_imod > 0.5 && kin_imod < 1.5 && rk > 0.5, band, 0);\n    racc_c = racc_c + switch(kin_imod > 1.5 && kin_imod < 2.5 && rk > 0.5, band, 0);\n    racc_d = racc_d + switch(kin_imod > 2.5 && rk > 0.5, band, 0);\n    rprev_in = kin_v;                              // the walk's I_{k}: the next band\n                                                   // closes against this boundary\n    drawn_count = drawn_count + switch(rk_rad > 1e-6, 1, 0);\n    rmin = min(rmin, rk_rad);\n    // outer_inp: the outermost drawn ring is ring 1 whenever anything is drawn\n    // (radii clamp monotonically), so the beyond-region's owner is always\n    // ring 1's input + 1 = 1 (B): hardcode outmod, no tracker needed.\n}\n// the innermost band: inside the innermost drawn boundary = the shell still\n// pending after the loop (rprev_in). Its ring is the innermost DRAWN one:\n// the loop walked all 24; the drawn rings are 1..(active count); the innermost\n// drawn ring's input = ((active count) - 1) mod 4 -- recompute by walking the\n// clamp again is overkill: with the clamp, drawn rings are 1..k for the LAST\n// k whose radius stayed > 0; since radii collapse monotonically, the drawn\n// count = the number of rings whose tap kept its radius (rk_rad > 0), tracked\n// in the loop as drawn_count. The innermost drawn ring (1-based count d) has\n// input (d-1) mod 4.\ndisc_inp = switch(drawn_count < 1.5, 0, switch(drawn_count < 2.5, 1,\n             switch(drawn_count < 3.5, 2, switch(drawn_count < 4.5, 3,\n             mod(drawn_count - 1, 4)))));\n                                                   // (drawn_count - 1) mod 4, the\n                                                   // innermost drawn ring's input\nif (in_ring > 0.5 && drawn_count > 0.5) {\n    racc_a = racc_a + switch(disc_inp < 0.5, rprev_in, 0);\n    racc_b = racc_b + switch(disc_inp > 0.5 && disc_inp < 1.5, rprev_in, 0);\n    racc_c = racc_c + switch(disc_inp > 1.5 && disc_inp < 2.5, rprev_in, 0);\n    racc_d = racc_d + switch(disc_inp > 2.5, rprev_in, 0);\n                                                   // band at ring 1's step; owner B\n                                                   // (ring 1's input 0 + 1)\n}\nif (in_ring > 0.5) {\n    // no angle line in Ring: the bands themselves cycle A/B/C/D (the line\n    // branch used to cross them; removed for the rings rework, 2026-12-18/19)\n    racc_b = racc_b + racc_b2 * in_ring;       // the beyond band (owner B)\n    wa = racc_a; wb = racc_b; wc = racc_c; wd = racc_d;\n    wtot = wa + wb + wc + wd + 1e-9;\n    wa = wa / wtot; wb = wb / wtot; wc = wc / wtot; wd = wd / wtot;\n}\n\n// ---- the four sources: black where unconnected ----\nsrcv = vec(src_a, src_b, src_c, src_d);\nca = sample(in1, norm) * src_a;\ncb = sample(in2, norm) * src_b;\ncc = sample(in3, norm) * src_c;\ncd = sample(in4, norm) * src_d;\n\n// ---- Fit (Rect only): remap each input's UV into its region rectangle ----\n// region rectangle per (side1, side2); the pixel samples its own region's input at the remapped UV\nfa = fit_mode > 0.5 && split_mode < 0.5;\nux0 = switch(s1 < 0, 0, split_x);          // region x0: left edge of the pixel's x half\nux1 = switch(s1 < 0, split_x, 1);\nvy0 = switch(s2 < 0, 0, split_y);\nvy1 = switch(s2 < 0, split_y, 1);\nfu = (norm.x - ux0) / max(ux1 - ux0, 1e-6);\nfv = (norm.y - vy0) / max(vy1 - vy0, 1e-6);\n// one line (axes X or Y, or split_lines 0): the collapsed dimension maps the whole frame\n// one line: the other side's bounds span the whole axis (the off-line side0 region keeps\n// vy0=0, vy1=1 / ux0=0, ux1=1), so the remap degenerates correctly with no special case\nfu = switch(fa, fu, norm.x);\nfv = switch(fa, fv, norm.y);\nca = switch(fa, sample(in1, vec(fu, fv), boundmode=\"clamp\"), ca);\ncb = switch(fa, sample(in2, vec(fu, fv), boundmode=\"clamp\"), cb);\ncc = switch(fa, sample(in3, vec(fu, fv), boundmode=\"clamp\"), cc);\ncd = switch(fa, sample(in4, vec(fu, fv), boundmode=\"clamp\"), cd);\n\n// ---- composite and gap ----\ncomp = ca * wa + cb * wb + cc * wc + cd * wd;\nguv = gap_px * dim.y / 1080;\ngapc = vec(gap_r, gap_g, gap_b, 1);   // divider alpha is 1 (the sources' alpha region)\non1 = abs(s1) < guv && s1 > -999;       // an off line (off = -1000) never draws\non2 = abs(s2) < guv && s2 > -999;\n// Ring: every drawn boundary draws the divider; the SAME flattened walk as the\n// band weights (the sample is free to repeat: one more texture fetch per ring).\nrgap = 0;\nrgap_min = 1.01;\nfor (gi = 0; gi < 24; gi += 1) {\n    rgap_pv = sample(in5, vec((gi + 1) / (nb + 1) + wav_off, 0.5), boundmode=\"clamp\").x * thickness_px;\n    rgap_r = ring_r * switch(rconn > 0.5, rgap_pv, (nb - gi) / nb) *\n             switch(gi < nb, 1, 0) * in_ring;\n    rgap_r = min(rgap_r, rgap_min - 1e-4);\n    rgap = rgap + switch(rgap_r > 0 && abs(ring_rad - rgap_r) < guv, 1, 0);\n    rgap_min = min(rgap_min, rgap_r);\n}\n\ngon = switch(gap_px > 0, max(switch(on1, 1, 0), switch(on2, 1, 0)), 0) + switch(in_ring > 0.5 && rgap > 0.5, 1, 0);\ncomp = comp * (1 - switch(gon > 0.5, 1, 0)) + gapc * switch(gon > 0.5, 1, 0);\n\n// ---- outlets: composite, packed region mask (A, B, C, D) ----\nout1 = comp;\nout2 = vec(wa, wb, wc, wd);\n\n// ---- bypass: input A and a neutral mask ----\nout1 = switch(bypass_gate > 0.5, sample(in1, norm), out1);\nout2 = switch(bypass_gate > 0.5, vec(1, 0, 0, 0), out2);\n",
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
						30.0,
						380.0,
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
						1639.5,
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
						1419.5,
						260.0,
						190.0,
						300.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						0.0,
						190.0,
						300.0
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
						1639.5,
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
						1639.5,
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
						1639.5,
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
						1419.5,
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
						1419.5,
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
						1419.5,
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
						1419.5,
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
						1419.5,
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
						1419.5,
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
					"comment": "ring profile (R channel; radius per ring; Index or Wavy)",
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
					"id": "obj-20",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Rect: axis-aligned splits (the Axes menu picks X, Y or both). Angle: two lines through the pivot at screen-true angles, a rotated cross or unequal wedges. Ring: concentric rings about the pivot (1 to 24 rings cycling the inputs, radii set by the profile inlet), no line crossing them",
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
						4.0,
						42.0,
						56.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Rect",
								"Angle",
								"Ring"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "split_mode",
							"parameter_mmax": 2.0,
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
						24.0,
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
					"hint": "Rect only. X: one vertical line, regions A left / B right. Y: one horizontal line, A above / B below. XY: four quadrants A, B, C, D in reading order",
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
						102.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						66.0,
						42.0,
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
						58.5,
						24.0,
						50.0,
						18.0
					],
					"text": "Axes",
					"textjustification": 1,
					"varname": "lbl_split_axes"
				}
			},
			{
				"box": {
					"id": "obj-26",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Angle: One runs only Angle 2's line (two wedges, A/B). Rect and Ring ignore this (Ring's rings never have a line crossing them)",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::split_lines",
					"parameter_enable": 1,
					"patching_rect": [
						174.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						128.0,
						42.0,
						56.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"One",
								"Two"
							],
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "split_lines",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "split_lines",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "split_lines"
				}
			},
			{
				"box": {
					"id": "obj-27",
					"maxclass": "attrui",
					"attr": "split_lines",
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
						120.5,
						24.0,
						50.0,
						18.0
					],
					"text": "Lines",
					"textjustification": 1,
					"varname": "lbl_split_lines"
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
						262.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						12.0,
						106.0,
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
							"parameter_longname": "split_x",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "split_x",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "split_x"
				}
			},
			{
				"box": {
					"id": "obj-30",
					"maxclass": "attrui",
					"attr": "split_x",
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
						3.0,
						88.0,
						46.0,
						18.0
					],
					"text": "X",
					"textjustification": 1,
					"varname": "lbl_split_x"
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
						334.5,
						250.0,
						27.0,
						43.0
					],
					"presentation": 1,
					"presentation_rect": [
						58.0,
						106.0,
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
							"parameter_longname": "split_y",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "split_y",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"triangle": 1,
					"valuepopup": 1,
					"valuepopuplabel": 1,
					"varname": "split_y"
				}
			},
			{
				"box": {
					"id": "obj-33",
					"maxclass": "attrui",
					"attr": "split_y",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						314.0,
						310.0,
						68.0,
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
						323.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						49.0,
						88.0,
						46.0,
						18.0
					],
					"text": "Y",
					"textjustification": 1,
					"varname": "lbl_split_y"
				}
			},
			{
				"box": {
					"id": "obj-35",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Angle: the second boundary line's angle in degrees on screen (0 horizontal). With Lines One it is turned off and Angle 2's line runs alone. Unused in Rect and Ring",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::angle1",
					"parameter_enable": 1,
					"patching_rect": [
						398.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						166.0,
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
							"parameter_longname": "angle1",
							"parameter_mmax": 360.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "angle1",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "angle1"
				}
			},
			{
				"box": {
					"id": "obj-36",
					"maxclass": "attrui",
					"attr": "angle1",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						386.0,
						310.0,
						68.0,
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
						395.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-7.5,
						148.0,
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
					"id": "obj-38",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Angle mode's first boundary (the low bit of the region index): at the 0/270 defaults Angle reproduces Rect XY exactly, labels included",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::angle2",
					"parameter_enable": 1,
					"patching_rect": [
						470.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						52.0,
						166.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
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
					"varname": "angle2"
				}
			},
			{
				"box": {
					"id": "obj-39",
					"maxclass": "attrui",
					"attr": "angle2",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						458.0,
						310.0,
						68.0,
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
						467.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						41.5,
						148.0,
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
					"id": "obj-41",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Ring only: the OUTERMOST boundary's radius, a screen-true circle about the pivot (0.5 is half the frame height)",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::ring_r",
					"parameter_enable": 1,
					"patching_rect": [
						542.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						98.0,
						166.0,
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
					"id": "obj-42",
					"maxclass": "attrui",
					"attr": "ring_r",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						530.0,
						310.0,
						68.0,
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
						539.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						90.5,
						148.0,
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
					"id": "obj-44",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Ring only: the ring count. Ring k's radius is Radius x Thickness x the profile texture's column k, so a WFG's vertical stripes are the ring radii; the inputs cycle A, B, C, D outermost inward and the region beyond the outermost ring continues the cycle. With no profile connected the rings spread evenly from the pivot to Radius",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::rings",
					"parameter_enable": 1,
					"patching_rect": [
						614.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						144.0,
						166.0,
						40.0,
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
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "rings"
				}
			},
			{
				"box": {
					"id": "obj-45",
					"maxclass": "attrui",
					"attr": "rings",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						602.0,
						310.0,
						68.0,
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
						611.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						136.5,
						148.0,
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
					"id": "obj-47",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Ring only: a global scale on every ring's radius -- radius = Radius x Thickness x the profile column's brightness, so at 1 a white (full-height) WFG stripe puts its ring exactly at Radius, at 0.5 halfway to the pivot. With no profile the rings spread evenly and Thickness is inert",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::thickness_px",
					"parameter_enable": 1,
					"patching_rect": [
						686.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						214.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "thickness_px",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "thickness_px",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "thickness_px"
				}
			},
			{
				"box": {
					"id": "obj-48",
					"maxclass": "attrui",
					"attr": "thickness_px",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						674.0,
						310.0,
						68.0,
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
						683.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-7.5,
						196.0,
						50.0,
						18.0
					],
					"text": "Thickness",
					"textjustification": 1,
					"varname": "lbl_thickness_px"
				}
			},
			{
				"box": {
					"id": "obj-50",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Ring only, how the profile inlet's texture is read. Index: every point of a boundary samples one column (u = band / (rings + 1)); the rings stay circles whose thickness animates per band. Wavy: the column also moves with the pixel's angle around the pivot (u + Wavy x angle/2pi), so boundaries undulate radially",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::profile_mode",
					"parameter_enable": 1,
					"patching_rect": [
						750.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						52.0,
						214.0,
						56.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Index",
								"Wavy"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "profile_mode",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "profile_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "profile_mode"
				}
			},
			{
				"box": {
					"id": "obj-51",
					"maxclass": "attrui",
					"attr": "profile_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						746.0,
						310.0,
						68.0,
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
						755.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						47.5,
						196.0,
						50.0,
						18.0
					],
					"text": "Profile",
					"textjustification": 1,
					"varname": "lbl_profile_mode"
				}
			},
			{
				"box": {
					"id": "obj-53",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "Wavy profile mode only: how far the boundary column shifts over one full turn, in fractions of the profile's width. 0 is circles; 0.08 is a gentle wobble. Sharp stripe columns turn the undulation into a radial staircase -- smooth profiles give round wavy rings",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::wavy_amp",
					"parameter_enable": 1,
					"patching_rect": [
						830.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						114.0,
						214.0,
						40.0,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.08
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "wavy_amp",
							"parameter_mmax": 0.5,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "wavy_amp",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "wavy_amp"
				}
			},
			{
				"box": {
					"id": "obj-54",
					"maxclass": "attrui",
					"attr": "wavy_amp",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						818.0,
						310.0,
						68.0,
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
						827.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						106.5,
						196.0,
						50.0,
						18.0
					],
					"text": "Wavy",
					"textjustification": 1,
					"varname": "lbl_wavy_amp"
				}
			},
			{
				"box": {
					"id": "obj-56",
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
						902.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						6.0,
						262.0,
						40.0,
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
					"id": "obj-57",
					"maxclass": "attrui",
					"attr": "feather_px",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						890.0,
						310.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-58",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						899.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						-7.5,
						244.0,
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
					"id": "obj-59",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"hint": "A divider drawn along every active boundary, this many pixels at 1080p, in the gap color below. 0 draws nothing",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"param_connect": "#0_ss_pix::gap_px",
					"parameter_enable": 1,
					"patching_rect": [
						974.0,
						250.0,
						44.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						52.0,
						262.0,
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
					"id": "obj-60",
					"maxclass": "attrui",
					"attr": "gap_px",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						962.0,
						310.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-61",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						971.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						47.5,
						244.0,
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
					"id": "obj-63",
					"maxclass": "attrui",
					"attr": "gap_r",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1034.0,
						310.0,
						68.0,
						22.0
					],
					"style": "",
					"varname": "gap_r"
				}
			},
			{
				"box": {
					"id": "obj-66",
					"maxclass": "attrui",
					"attr": "gap_g",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1106.0,
						310.0,
						68.0,
						22.0
					],
					"style": "",
					"varname": "gap_g"
				}
			},
			{
				"box": {
					"id": "obj-69",
					"maxclass": "attrui",
					"attr": "gap_b",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1178.0,
						310.0,
						68.0,
						22.0
					],
					"style": "",
					"varname": "gap_b"
				}
			},
			{
				"box": {
					"id": "obj-71",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"hint": "Reveal: each region is a window onto its full-frame input. Fit (Rect only): each input is remapped to fill its own region, a multi-viewport. In Angle and Ring Fit does nothing (a wedge has no natural rectangle)",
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
						1254.0,
						250.0,
						60.0,
						15.0
					],
					"presentation": 1,
					"presentation_rect": [
						128.0,
						106.0,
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
					"id": "obj-72",
					"maxclass": "attrui",
					"attr": "fit_mode",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1250.0,
						310.0,
						68.0,
						22.0
					],
					"style": ""
				}
			},
			{
				"box": {
					"id": "obj-73",
					"maxclass": "comment",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1259.0,
						180.0,
						50.0,
						18.0
					],
					"presentation": 1,
					"presentation_rect": [
						120.5,
						88.0,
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
					"id": "obj-74",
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
						1639.5,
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
					"id": "obj-75",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						1639.5,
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
						620.0,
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
						620.0,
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
						650.0,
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
					"id": "obj-glyphs-0",
					"maxclass": "jsui",
					"filename": "f_dial_glyphs.js",
					"jsarguments": [
						"split_x",
						"split",
						0.0,
						1.0,
						11.5,
						0.0,
						"split_y",
						"split",
						0.0,
						1.0,
						57.5,
						0.0
					],
					"numinlets": 1,
					"numoutlets": 0,
					"border": 0,
					"varname": "glyphs_0",
					"patching_rect": [
						30.0,
						1000.0,
						190.0,
						12.0
					],
					"presentation": 1,
					"presentation_rect": [
						0.0,
						152.0,
						190.0,
						12.0
					]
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
						"obj-102",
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
						"obj-108",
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
						"obj-111",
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
						"obj-112",
						0
					],
					"destination": [
						"obj-5",
						4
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
						"obj-5",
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
						"obj-5",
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
						"obj-5",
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
						"obj-5",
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
						"obj-47",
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
						"obj-5",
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
						"obj-5",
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
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						16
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
						"obj-5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						17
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
				"split_lines",
				"split_lines",
				0
			],
			"obj-29": [
				"split_x",
				"split_x",
				0
			],
			"obj-32": [
				"split_y",
				"split_y",
				0
			],
			"obj-35": [
				"angle1",
				"angle1",
				0
			],
			"obj-38": [
				"angle2",
				"angle2",
				0
			],
			"obj-41": [
				"ring_r",
				"ring_r",
				0
			],
			"obj-44": [
				"rings",
				"rings",
				0
			],
			"obj-47": [
				"thickness_px",
				"thickness_px",
				0
			],
			"obj-50": [
				"profile_mode",
				"profile_mode",
				0
			],
			"obj-53": [
				"wavy_amp",
				"wavy_amp",
				0
			],
			"obj-56": [
				"feather_px",
				"feather_px",
				0
			],
			"obj-59": [
				"gap_px",
				"gap_px",
				0
			],
			"obj-71": [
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