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
   40.0,
   80.0,
   1700.0,
   860.0
  ],
  "boxes": [
   {
    "box": {
     "id": "t1",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      30.0,
      12.0,
      900.0,
      22.0
     ],
     "text": "ATTRACTOR RECORDING: 1. turn the render module ON   2. click the speaker to turn audio on   3. raise Volume slowly if you want to listen. About 3 minutes; leave Max in front."
    }
   },
   {
    "box": {
     "id": "rnd",
     "maxclass": "bpatcher",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30.0,
      40.0,
      95.0,
      147.0
     ],
     "name": "vs_render.maxpat",
     "viewvisibility": 1,
     "bgmode": 1,
     "border": 1,
     "enablehscroll": 0,
     "enablevscroll": 0,
     "offset": [
      0.0,
      0.0
     ],
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "go",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      150.0,
      45.0,
      40.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "run"
    }
   },
   {
    "box": {
     "id": "t2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      195.0,
      45.0,
      120.0,
      22.0
     ],
     "text": "start all over"
    }
   },
   {
    "box": {
     "id": "dac",
     "maxclass": "ezdac~",
     "numinlets": 2,
     "numoutlets": 0,
     "patching_rect": [
      150.0,
      80.0,
      45.0,
      45.0
     ]
    }
   },
   {
    "box": {
     "id": "t3",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      215.0,
      76.0,
      260.0,
      22.0
     ],
     "text": "Volume (does not change the recording)"
    }
   },
   {
    "box": {
     "id": "vol",
     "maxclass": "slider",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      215.0,
      98.0,
      200.0,
      22.0
     ],
     "orientation": 1,
     "size": 128.0,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "lb",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      480.0,
      45.0,
      80.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess 30"
    }
   },
   {
    "box": {
     "id": "ex",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      430.0,
      98.0,
      160.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "expr ($f1/127.)*($f1/127.)"
    }
   },
   {
    "box": {
     "id": "pk",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      430.0,
      126.0,
      70.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "pack 0. 30"
    }
   },
   {
    "box": {
     "id": "ln",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      510.0,
      126.0,
      40.0,
      22.0
     ],
     "outlettype": [
      "signal",
      "bang"
     ],
     "text": "line~"
    }
   },
   {
    "box": {
     "id": "draw",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      30.0,
      195.0,
      50.0,
      22.0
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
      30.0,
      222.0,
      40.0,
      22.0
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
     "id": "drv",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 6,
     "patching_rect": [
      30.0,
      260.0,
      150.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      "",
      "",
      "",
      ""
     ],
     "text": "v8 attractor_driver.js"
    }
   },
   {
    "box": {
     "id": "lm",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30.0,
      300.0,
      55.0,
      22.0
     ],
     "outlettype": [
      "bang"
     ],
     "text": "loadbang"
    }
   },
   {
    "box": {
     "id": "met",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30.0,
      326.0,
      130.0,
      22.0
     ],
     "outlettype": [
      "bang"
     ],
     "text": "metro 1000 @active 0"
    }
   },
   {
    "box": {
     "id": "on",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      95.0,
      300.0,
      30.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "tk",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30.0,
      352.0,
      35.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "tick"
    }
   },
   {
    "box": {
     "id": "js",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 5,
     "patching_rect": [
      220.0,
      300.0,
      170.0,
      22.0
     ],
     "outlettype": [
      "",
      "",
      "",
      "",
      ""
     ],
     "text": "v8 f_attractor.js atrec"
    }
   },
   {
    "box": {
     "id": "dsp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      700.0,
      200.0,
      65.0,
      22.0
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
     "id": "pd",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      700.0,
      228.0,
      80.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend dsp"
    }
   },
   {
    "box": {
     "id": "ps",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      790.0,
      228.0,
      75.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend sr"
    }
   },
   {
    "box": {
     "id": "cpu",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      880.0,
      200.0,
      85.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "adstatus cpu"
    }
   },
   {
    "box": {
     "id": "pc",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      880.0,
      228.0,
      80.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend cpu"
    }
   },
   {
    "box": {
     "id": "b1",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      480.0,
      250.0,
      190.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "buffer~ atrec_att_tab 100 5"
    }
   },
   {
    "box": {
     "id": "b2",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      680.0,
      270.0,
      190.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "buffer~ atrec_att_st 100 5"
    }
   },
   {
    "box": {
     "id": "b3",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      880.0,
      290.0,
      190.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "buffer~ atrec_att_pic 200 1"
    }
   },
   {
    "box": {
     "id": "circ",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 5,
     "patching_rect": [
      220.0,
      340.0,
      240.0,
      22.0
     ],
     "outlettype": [
      "signal",
      "signal",
      "signal",
      "signal",
      "signal"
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
         "code": "// f_attractor: the circuit, for gen~ (tasks.md T013). Follows tests/modules/attractor/attractor_mirror.py, kernel(), sample for sample.\n// out1, out2: the audio outlets (after Level). out3, out4: the same pair before Level, which the figure is drawn from. out5: restarts so far.\n// att_tab: buffer~, 5 channels (number, rate, gain L, gain R, settled peak), circuit k at samples k*401 to k*401+400.\n// att_st: buffer~, 5 channels (x, y, z, DC left, DC right), circuit k at samples k*41 to k*41+40.\n// att_pic: buffer~, 1 channel, the small picture's brightness, 128 x 72, rows from the top.\n// The patch names the three buffers by message (att_tab <name>), one set an instance; the script fills them.\nrk_chua(x, y, z, p, h, u) {\n\ta = p * (y - x - (-0.72245 * x - 0.20798 * (abs(x + 1) - abs(x - 1)))) + u;\n\tb = x - y + z;\n\tc = -14.79032 * y - 0.01607 * z;\n\tx2 = x + h / 2 * a;\n\ty2 = y + h / 2 * b;\n\tz2 = z + h / 2 * c;\n\td = p * (y2 - x2 - (-0.72245 * x2 - 0.20798 * (abs(x2 + 1) - abs(x2 - 1)))) + u;\n\tee = x2 - y2 + z2;\n\tg = -14.79032 * y2 - 0.01607 * z2;\n\tx3 = x + h / 2 * d;\n\ty3 = y + h / 2 * ee;\n\tz3 = z + h / 2 * g;\n\tl = p * (y3 - x3 - (-0.72245 * x3 - 0.20798 * (abs(x3 + 1) - abs(x3 - 1)))) + u;\n\tm = x3 - y3 + z3;\n\tn = -14.79032 * y3 - 0.01607 * z3;\n\tx4 = x + h * l;\n\ty4 = y + h * m;\n\tz4 = z + h * n;\n\tq = p * (y4 - x4 - (-0.72245 * x4 - 0.20798 * (abs(x4 + 1) - abs(x4 - 1)))) + u;\n\tr = x4 - y4 + z4;\n\ts = -14.79032 * y4 - 0.01607 * z4;\n\treturn x + h / 6 * (a + 2 * d + 2 * l + q), y + h / 6 * (b + 2 * ee + 2 * m + r), z + h / 6 * (c + 2 * g + 2 * n + s);\n}\n\nrk_duffing(x, y, z, p, h, u) {\n\ta = y;\n\tb = -0.3 * y + x - x * x * x + p * cos(z) + u;\n\tx2 = x + h / 2 * a;\n\ty2 = y + h / 2 * b;\n\tz2 = z + h / 2 * 1.2;\n\td = y2;\n\tee = -0.3 * y2 + x2 - x2 * x2 * x2 + p * cos(z2) + u;\n\tx3 = x + h / 2 * d;\n\ty3 = y + h / 2 * ee;\n\tl = y3;\n\tm = -0.3 * y3 + x3 - x3 * x3 * x3 + p * cos(z2) + u;\n\tx4 = x + h * l;\n\ty4 = y + h * m;\n\tz4 = z + h * 1.2;\n\tq = y4;\n\tr = -0.3 * y4 + x4 - x4 * x4 * x4 + p * cos(z4) + u;\n\treturn x + h / 6 * (a + 2 * d + 2 * l + q), y + h / 6 * (b + 2 * ee + 2 * m + r), mod(z + h / 6 * (1.2 + 2 * 1.2 + 2 * 1.2 + 1.2), twopi);\n}\n\nrk_lorenz(x, y, z, p, h, u) {\n\ta = 10 * (y - x);\n\tb = x * (p - z) - y + u;\n\tc = x * y - 8 / 3 * z;\n\tx2 = x + h / 2 * a;\n\ty2 = y + h / 2 * b;\n\tz2 = z + h / 2 * c;\n\td = 10 * (y2 - x2);\n\tee = x2 * (p - z2) - y2 + u;\n\tg = x2 * y2 - 8 / 3 * z2;\n\tx3 = x + h / 2 * d;\n\ty3 = y + h / 2 * ee;\n\tz3 = z + h / 2 * g;\n\tl = 10 * (y3 - x3);\n\tm = x3 * (p - z3) - y3 + u;\n\tn = x3 * y3 - 8 / 3 * z3;\n\tx4 = x + h * l;\n\ty4 = y + h * m;\n\tz4 = z + h * n;\n\tq = 10 * (y4 - x4);\n\tr = x4 * (p - z4) - y4 + u;\n\ts = x4 * y4 - 8 / 3 * z4;\n\treturn x + h / 6 * (a + 2 * d + 2 * l + q), y + h / 6 * (b + 2 * ee + 2 * m + r), z + h / 6 * (c + 2 * g + 2 * n + s);\n}\n\nBuffer att_tab;\nBuffer att_st;\nBuffer att_pic;\nData need(512);\nData held(512);\nData dl(512);\nData dr(512);\n\nParam chaos(0.15);\nParam hz(220);\nParam circuit(0);\nParam bright(0);\nParam level(0.25);\nParam push_amt(0);\nParam figsize(1);\nParam aspect(1.7777777777777777);\nParam bypass_gate(0);\n\nHistory started(0);\nHistory vx(0);\nHistory vy(0);\nHistory vz(0);\nHistory dcl(0);\nHistory dcr(0);\nHistory fade(0);\nHistory smoothed(0);\nHistory cur(0);\nHistory leaving(0);\nHistory restarts(0);\nHistory lg(1);\nHistory li(0);\nHistory lsum(0);\nHistory dial_held(0);\nHistory hz_held(220);\nHistory pen_x(0);\nHistory pen_y(0);\nHistory lv(0);\nHistory pv(0);\nHistory live(0);\nHistory a0(0);\nHistory a1(0);\nHistory a2(0);\nHistory a3(0);\nHistory a4(0);\nHistory a5(0);\nHistory a6(0);\nHistory b0(0);\nHistory b1(0);\nHistory b2(0);\nHistory b3(0);\nHistory b4(0);\nHistory b5(0);\nHistory b6(0);\n\nol = 0;\nor2 = 0;\nfl = 0;\nfr2 = 0;\n\n// nothing runs until the script has filled the tables\nif (peek(att_tab, 0, 0) > 1) {\n\tg4 = 1 - exp(-1 / (0.004 * samplerate));\n\tdcg = 1 - exp(-twopi * 8 / samplerate);\n\trel = 1 - exp(-1 / (0.06 * samplerate));\n\tlook = min(floor(0.002 * samplerate + 0.5), 512);\n\n\tdial = clamp(chaos, 0, 1);\n\tnote = hz_held;\n\tif (hz > 0) {\n\t\tnote = hz;\n\t}\n\tdial_held = dial;\n\thz_held = note;\n\n\tk = cur;\n\twant = floor(clamp(circuit, 0, 2) + 0.5);\n\tgoing = leaving;\n\tf = fade;\n\twas_smoothed = smoothed;\n\treload = 0;\n\tif (started == 0) {\n\t\tfor (i = 0; i < look; i += 1) {\n\t\t\tpoke(need, 1, i);\n\t\t\tpoke(held, 1, i);\n\t\t\tpoke(dl, 0, i);\n\t\t\tpoke(dr, 0, i);\n\t\t}\n\t\tk = want;\n\t\tf = 0;\n\t\treload = 1;\n\t\tlg = 1;\n\t\tli = 0;\n\t\tlsum = look;\n\t\tlv = level;\n\t\tpv = push_amt;\n\t\tlive = switch(bypass_gate > 0.5, 0, 1);\n\t\tstarted = 1;\n\t}\n\tif (want != k) {\n\t\tgoing = 1;\n\t}\n\tif (going > 0 && f <= 0) {\n\t\tk = want;\n\t\tgoing = 0;\n\t\twas_smoothed = 0;\n\t\treload = 1;\n\t}\n\n\t// the dial's tables, blended by hand\n\tv = dial * 400;\n\tj = min(floor(v), 399);\n\tfrc = v - j;\n\tcell_at = k * 401 + j;\n\tt0 = peek(att_tab, cell_at, 0) + frc * (peek(att_tab, cell_at + 1, 0) - peek(att_tab, cell_at, 0));\n\tt1 = peek(att_tab, cell_at, 1) + frc * (peek(att_tab, cell_at + 1, 1) - peek(att_tab, cell_at, 1));\n\tt2 = peek(att_tab, cell_at, 2) + frc * (peek(att_tab, cell_at + 1, 2) - peek(att_tab, cell_at, 2));\n\tt3 = peek(att_tab, cell_at, 3) + frc * (peek(att_tab, cell_at + 1, 3) - peek(att_tab, cell_at, 3));\n\tt4 = peek(att_tab, cell_at, 4) + frc * (peek(att_tab, cell_at + 1, 4) - peek(att_tab, cell_at, 4));\n\tt5 = clamp(bright, 0, 1);\n\tt6 = note;\n\tq0 = t0;\n\tq1 = t1;\n\tq2 = t2;\n\tq3 = t3;\n\tq4 = t4;\n\tq5 = t5;\n\tq6 = t6;\n\tr0 = t0;\n\tr1 = t1;\n\tr2 = t2;\n\tr3 = t3;\n\tr4 = t4;\n\tr5 = t5;\n\tr6 = t6;\n\tif (was_smoothed > 0) {\n\t\tq0 = a0;\n\t\tq1 = a1;\n\t\tq2 = a2;\n\t\tq3 = a3;\n\t\tq4 = a4;\n\t\tq5 = a5;\n\t\tq6 = a6;\n\t\tr0 = b0;\n\t\tr1 = b1;\n\t\tr2 = b2;\n\t\tr3 = b3;\n\t\tr4 = b4;\n\t\tr5 = b5;\n\t\tr6 = b6;\n\t}\n\tq0 = q0 + g4 * (t0 - q0);\n\tq1 = q1 + g4 * (t1 - q1);\n\tq2 = q2 + g4 * (t2 - q2);\n\tq3 = q3 + g4 * (t3 - q3);\n\tq4 = q4 + g4 * (t4 - q4);\n\tq5 = q5 + g4 * (t5 - q5);\n\tq6 = q6 + g4 * (t6 - q6);\n\tr0 = r0 + g4 * (q0 - r0);\n\tr1 = r1 + g4 * (q1 - r1);\n\tr2 = r2 + g4 * (q2 - r2);\n\tr3 = r3 + g4 * (q3 - r3);\n\tr4 = r4 + g4 * (q4 - r4);\n\tr5 = r5 + g4 * (q5 - r5);\n\tr6 = r6 + g4 * (q6 - r6);\n\ta0 = q0;\n\ta1 = q1;\n\ta2 = q2;\n\ta3 = q3;\n\ta4 = q4;\n\ta5 = q5;\n\ta6 = q6;\n\tb0 = r0;\n\tb1 = r1;\n\tb2 = r2;\n\tb3 = r3;\n\tb4 = r4;\n\tb5 = r5;\n\tb6 = r6;\n\tsmoothed = 1;\n\th = r6 / (r1 * samplerate * 4);\n\n\t// the circuit's stored settled state, for a start or a switch\n\tsi = k * 41 + floor(dial * 40 + 0.5);\n\tx = vx;\n\ty = vy;\n\tz = vz;\n\tcl = dcl;\n\tcr = dcr;\n\tif (reload > 0) {\n\t\tx = peek(att_st, si, 0);\n\t\ty = peek(att_st, si, 1);\n\t\tz = peek(att_st, si, 2);\n\t\tcl = peek(att_st, si, 3);\n\t\tcr = peek(att_st, si, 4);\n\t}\n\n\t// push by the brightness under the pen\n\tpv = pv + g4 * (push_amt - pv);\n\tu = 0;\n\tif (pv > 0.00001) {\n\t\tsc = switch(k > 1.5, 0.833, 1.083) * figsize;\n\t\tamt = switch(k > 1.5, 150, switch(k > 0.5, 0.05, 0.15));\n\t\tpa = min(max((0.5 + pen_x * sc / aspect) * 127, 0), 126.999);\n\t\tpc = min(max((0.5 - pen_y * sc) * 71, 0), 70.999);\n\t\tia = floor(pa);\n\t\tic = floor(pc);\n\t\twa = pa - ia;\n\t\twc = pc - ic;\n\t\ttop = peek(att_pic, ic * 128 + ia, 0) * (1 - wa) + peek(att_pic, ic * 128 + ia + 1, 0) * wa;\n\t\tbot = peek(att_pic, ic * 128 + 128 + ia, 0) * (1 - wa) + peek(att_pic, ic * 128 + 128 + ia + 1, 0) * wa;\n\t\tu = pv * amt * (top * (1 - wc) + bot * wc);\n\t}\n\n\t// four steps of the chosen circuit; a voltage that is not a number, or far out of reach, restarts it\n\trx = switch(k > 1.5, 480, switch(k > 0.5, 14.4, 20.8));\n\try = switch(k > 1.5, 1200, switch(k > 0.5, 17.6, 5.6));\n\t// Duffing's z is a phase under twopi. Keep every whole number here under 2 to the 31: 8000000000 restarted Duffing on every sample in Max (2026-12-27)\n\trz = switch(k > 1.5, 4000, switch(k > 0.5, 1000, 32));\n\tbad = 0;\n\tml = 0;\n\tmr = 0;\n\tnx = 0;\n\tny = 0;\n\tnz = 0;\n\tfor (i = 0; i < 4; i += 1) {\n\t\tif (bad == 0) {\n\t\t\tif (k < 0.5) {\n\t\t\t\tnx, ny, nz = rk_chua(x, y, z, r0, h, u);\n\t\t\t} else if (k < 1.5) {\n\t\t\t\tnx, ny, nz = rk_duffing(x, y, z, r0, h, u);\n\t\t\t} else {\n\t\t\t\tnx, ny, nz = rk_lorenz(x, y, z, r0, h, u);\n\t\t\t}\n\t\t\tx = nx;\n\t\t\ty = ny;\n\t\t\tz = nz;\n\t\t\tif (abs(x) < rx && abs(y) < ry && abs(z) < rz) {\n\t\t\t\tml = ml + x / 4;\n\t\t\t\tmr = mr + switch(k > 1.5, z, y) / 4;\n\t\t\t} else {\n\t\t\t\tbad = 1;\n\t\t\t}\n\t\t}\n\t}\n\tif (bad > 0) {\n\t\tx = peek(att_st, si, 0);\n\t\ty = peek(att_st, si, 1);\n\t\tz = peek(att_st, si, 2);\n\t\tcl = peek(att_st, si, 3);\n\t\tcr = peek(att_st, si, 4);\n\t\tf = 0;\n\t\trestarts = restarts + 1;\n\t\tml = x;\n\t\tmr = switch(k > 1.5, z, y);\n\t}\n\tvx = x;\n\tvy = y;\n\tvz = z;\n\tcl = cl + dcg * (ml - cl);\n\tcr = cr + dcg * (mr - cr);\n\tdcl = cl;\n\tdcr = cr;\n\n\t// 5 ms out, 10 ms in\n\tif (going > 0) {\n\t\tf = max(0, f - 1 / (0.005 * samplerate));\n\t} else {\n\t\tf = min(1, f + 1 / (0.01 * samplerate));\n\t}\n\tfade = f;\n\tcur = k;\n\tleaving = going;\n\tsn = sin(halfpi * f);\n\tenv = sn * sn;\n\tyl = r2 * (ml - cl) * env;\n\tyr = r3 * (mr - cr) * env;\n\n\t// limiter, 2 ms look-ahead: lowest gain needed over the window, released slowly, averaged over the window\n\tc = li;\n\tpeak = max(abs(yl), abs(yr));\n\tpoke(need, min(1, 1.15 * r4 / (peak + 0.000000000001)), c);\n\tlow = 1;\n\tfor (i = 0; i < look; i += 1) {\n\t\tlow = min(low, peek(need, i, 0));\n\t}\n\tg = lg;\n\tif (low < g) {\n\t\tg = low;\n\t} else {\n\t\tg = g + rel * (low - g);\n\t}\n\tlg = g;\n\ts2 = lsum + (g - peek(held, c, 0));\n\tlsum = s2;\n\tpoke(held, g, c);\n\tpoke(dl, yl, c);\n\tpoke(dr, yr, c);\n\tc = c + 1;\n\tif (c >= look) {\n\t\tc = 0;\n\t}\n\tli = c;\n\tgn = s2 / look;\n\tyl = peek(dl, c, 0) * gn;\n\tyr = peek(dr, c, 0) * gn;\n\n\t// Bright: a fold, its level made up from the formula for a sine (J0 by its series)\n\tamp = 0.2 * pow(13, r5);\n\tterm = 1;\n\tbessel = 1;\n\targ = 0 - amp * amp;\n\tfor (i = 1; i < 16; i += 1) {\n\t\tterm = term * arg / (i * i);\n\t\tbessel = bessel + term;\n\t}\n\tfg = amp / (0.16 * sqrt2);\n\tfs = 0.16 / sqrt((1 - bessel) / 2);\n\tfl = sin(yl * fg) * fs;\n\tfr2 = sin(yr * fg) * fs;\n\tpen_x = fl;\n\tpen_y = fr2;\n\n\t// bypass fades the sound out; Level; the ceiling\n\tlv = lv + g4 * (level - lv);\n\tlive = clamp(live + switch(bypass_gate > 0.5, -1, 1) / (0.01 * samplerate), 0, 1);\n\topened = live;\n\tol = clamp(lv * fl, -0.9, 0.9) * opened;\n\tor2 = clamp(lv * fr2, -0.9, 0.9) * opened;\n}\nout1 = ol + in1 * 0;\nout2 = or2;\nout3 = fl;\nout4 = fr2;\nout5 = restarts;\n",
         "fontface": 0,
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
       },
       {
        "box": {
         "id": "o2",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          142.0,
          540.0,
          40.0,
          22.0
         ],
         "text": "out 3"
        }
       },
       {
        "box": {
         "id": "o3",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          202.0,
          540.0,
          40.0,
          22.0
         ],
         "text": "out 4"
        }
       },
       {
        "box": {
         "id": "o4",
         "maxclass": "newobj",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          262.0,
          540.0,
          40.0,
          22.0
         ],
         "text": "out 5"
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
       },
       {
        "patchline": {
         "source": [
          "cb",
          2
         ],
         "destination": [
          "o2",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "cb",
          3
         ],
         "destination": [
          "o3",
          0
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "cb",
          4
         ],
         "destination": [
          "o4",
          0
         ]
        }
       }
      ]
     },
     "text": "gen~"
    }
   },
   {
    "box": {
     "id": "ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      480.0,
      340.0,
      40.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "cll",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 1,
     "patching_rect": [
      480.0,
      368.0,
      85.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "clip~ -0.5 0.5"
    }
   },
   {
    "box": {
     "id": "mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      570.0,
      340.0,
      40.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "clr",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 1,
     "patching_rect": [
      570.0,
      368.0,
      85.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "clip~ -0.5 0.5"
    }
   },
   {
    "box": {
     "id": "cat",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      220.0,
      380.0,
      130.0,
      22.0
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
      220.0,
      408.0,
      80.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend aud"
    }
   },
   {
    "box": {
     "id": "snap",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      660.0,
      340.0,
      65.0,
      22.0
     ],
     "outlettype": [
      "float"
     ],
     "text": "snapshot~"
    }
   },
   {
    "box": {
     "id": "pb",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      660.0,
      368.0,
      80.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend bad"
    }
   },
   {
    "box": {
     "id": "sm",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      760.0,
      340.0,
      40.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "sig~"
    }
   },
   {
    "box": {
     "id": "se",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      810.0,
      340.0,
      40.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "sig~"
    }
   },
   {
    "box": {
     "id": "rec",
     "maxclass": "newobj",
     "numinlets": 4,
     "numoutlets": 1,
     "patching_rect": [
      760.0,
      380.0,
      100.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "sfrecord~ 4"
    }
   },
   {
    "box": {
     "id": "mesh",
     "maxclass": "newobj",
     "numinlets": 9,
     "numoutlets": 2,
     "patching_rect": [
      30.0,
      450.0,
      900.0,
      22.0
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.mesh atrec_v @smooth_shading 1 @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @cull_face 0 @transform_reset 2 @depth_enable 0 @blend_enable 1 @blend_mode 1 1"
    }
   },
   {
    "box": {
     "id": "node",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      30.0,
      478.0,
      640.0,
      22.0
     ],
     "outlettype": [
      "jit_gl_texture",
      "",
      ""
     ],
     "text": "jit.gl.node vsynth @name atrec_v @capture 1 @type float32 @adapt 0 @dim 1280 720 @erase_color 0 0 0 0"
    }
   },
   {
    "box": {
     "id": "fade",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      30.0,
      506.0,
      430.0,
      22.0
     ],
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
         "id": "i1",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          82.0,
          20.0,
          35.0,
          22.0
         ],
         "text": "in 2"
        }
       },
       {
        "box": {
         "id": "cb",
         "maxclass": "codebox",
         "code": "// f_attractor: the last light dimmed, plus this frame's. in1: the lines as drawn. in2: the last result (through codebox_hold).\n// kr, kg, kb: what is left of the old light, per color; the new light gets the rest, so a steady figure keeps its brightness at any frame rate and Fade.\n// Blue goes first, so old light turns warm. A bad number is dropped, or the loop would keep it for good.\nParam kr(0.97);\nParam kg(0.95);\nParam kb(0.92);\n\npr = sample(in2, norm).x;\npg = sample(in2, norm).y;\npb = sample(in2, norm).z;\ngr = switch(abs(pr) < 100000, pr, 0) * kr + sample(in1, norm).x * (1 - kr);\ngg = switch(abs(pg) < 100000, pg, 0) * kg + sample(in1, norm).y * (1 - kg);\ngb = switch(abs(pb) < 100000, pb, 0) * kb + sample(in1, norm).z * (1 - kb);\nout1 = vec(gr, gg, gb, 1);\n",
         "fontface": 0,
         "fontname": "<Monospaced>",
         "fontsize": 12.0,
         "numinlets": 2,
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
          "i1",
          0
         ],
         "destination": [
          "cb",
          1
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
     "text": "jit.gl.pix vsynth @name atrec_fade @adapt 0 @dim 1280 720 @type float32"
    }
   },
   {
    "box": {
     "id": "hold",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      480.0,
      506.0,
      430.0,
      22.0
     ],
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
         "code": "// f_attractor: keeps the faded light for the next frame.\nout1 = sample(in1, norm);\n",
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
     "text": "jit.gl.pix vsynth @name atrec_hold @adapt 0 @dim 1280 720 @type float32"
    }
   },
   {
    "box": {
     "id": "look",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      30.0,
      534.0,
      430.0,
      22.0
     ],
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
         "code": "// f_attractor: light to screen brightness. gray 1: for coloring downstream. bypass_gate 1: black.\nParam gray(0);\nParam bypass_gate(0);\n\nlr = sample(in1, norm).x;\nlg = sample(in1, norm).y;\nlb = sample(in1, norm).z;\nmono = lr * 0.299 + lg * 0.587 + lb * 0.114;\nkept = switch(bypass_gate > 0.5, 0, 1);\noutr = (1 - exp(0 - switch(gray > 0.5, mono, lr))) * kept;\noutg = (1 - exp(0 - switch(gray > 0.5, mono, lg))) * kept;\noutb = (1 - exp(0 - switch(gray > 0.5, mono, lb))) * kept;\nout1 = vec(outr, outg, outb, 1);\n",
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
     "text": "jit.gl.pix vsynth @name atrec_look @adapt 0 @dim 1280 720 @type float32"
    }
   },
   {
    "box": {
     "id": "prev",
     "maxclass": "bpatcher",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30.0,
      565.0,
      236.0,
      249.0
     ],
     "name": "vs_preview.maxpat",
     "viewvisibility": 1,
     "bgmode": 1,
     "border": 1,
     "enablehscroll": 0,
     "enablevscroll": 0,
     "offset": [
      0.0,
      0.0
     ],
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "bars",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      480.0,
      565.0,
      430.0,
      22.0
     ],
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
         "code": "v = switch(sin(norm.x * 6 * pi) > 0, 1, 0) + sample(in1, norm).x * 0;\nout1 = vec(v, v, v, 1);\n",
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
     "text": "jit.gl.pix vsynth @name atrec_bars @adapt 0 @dim 1280 720 @type float32"
    }
   },
   {
    "box": {
     "id": "pic",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      480.0,
      593.0,
      430.0,
      22.0
     ],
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
         "code": "// f_attractor: the picture the push reads, as brightness on a 128 x 72 grid (the pix's dim). in1: the picture inlet.\nacc = 0;\nfor (j = 0; j < 4; j += 1) {\n\tfor (i = 0; i < 4; i += 1) {\n\t\ttu = norm.x + ((i + 0.5) / 4 - 0.5) / 128;\n\t\ttv = norm.y + ((j + 0.5) / 4 - 0.5) / 72;\n\t\tacc += sample(in1, vec(tu, tv)).x * 0.299 + sample(in1, vec(tu, tv)).y * 0.587 + sample(in1, vec(tu, tv)).z * 0.114;\n\t}\n}\nv = acc / 16;\nout1 = vec(v, v, v, 1);\n",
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
     "text": "jit.gl.pix vsynth @name atrec_pic @adapt 0 @dim 128 72 @type float32"
    }
   },
   {
    "box": {
     "id": "rdp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      480.0,
      621.0,
      220.0,
      22.0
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
      480.0,
      649.0,
      80.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend pic"
    }
   },
   {
    "box": {
     "id": "eye",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 2,
     "patching_rect": [
      480.0,
      690.0,
      430.0,
      22.0
     ],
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
         "id": "i1",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          82.0,
          20.0,
          35.0,
          22.0
         ],
         "text": "in 2"
        }
       },
       {
        "box": {
         "id": "i2",
         "maxclass": "newobj",
         "numinlets": 0,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          142.0,
          20.0,
          35.0,
          22.0
         ],
         "text": "in 3"
        }
       },
       {
        "box": {
         "id": "cb",
         "maxclass": "codebox",
         "code": "// f_attractor probe: is the figure there? Largest red in each 10 x 10 block: R as drawn, G after the fade, B as shown.\nma = 0;\nmb = 0;\nmc = 0;\nfor (j = 0; j < 10; j += 1) {\n\tfor (i = 0; i < 10; i += 1) {\n\t\ttu = norm.x + ((i + 0.5) / 10 - 0.5) / 128;\n\t\ttv = norm.y + ((j + 0.5) / 10 - 0.5) / 72;\n\t\tma = max(ma, nearest(in1, vec(tu, tv)).x);\n\t\tmb = max(mb, nearest(in2, vec(tu, tv)).x);\n\t\tmc = max(mc, nearest(in3, vec(tu, tv)).x);\n\t}\n}\nout1 = vec(ma, mb, mc, 1);\n",
         "fontface": 0,
         "fontname": "<Monospaced>",
         "fontsize": 12.0,
         "numinlets": 3,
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
          "i1",
          0
         ],
         "destination": [
          "cb",
          1
         ]
        }
       },
       {
        "patchline": {
         "source": [
          "i2",
          0
         ],
         "destination": [
          "cb",
          2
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
     "text": "jit.gl.pix vsynth @name atrec_eye @adapt 0 @dim 128 72 @type float32"
    }
   },
   {
    "box": {
     "id": "rde",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      480.0,
      718.0,
      220.0,
      22.0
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
     "id": "pe",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      480.0,
      746.0,
      80.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend eye"
    }
   },
   {
    "box": {
     "id": "t4",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1100.0,
      12.0,
      500.0,
      22.0
     ],
     "text": "Results, saved in attractor_record.txt next to this patch."
    }
   },
   {
    "box": {
     "id": "rep",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 26,
     "patching_rect": [
      1100.0,
      760.0,
      640.0,
      22.0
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
     "text": "route 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24"
    }
   },
   {
    "box": {
     "id": "r24",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      36.0,
      640.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "waiting for the render module"
    }
   },
   {
    "box": {
     "id": "r0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      68.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      94.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      120.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      146.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r4",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      172.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r5",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      198.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r6",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      224.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r7",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      250.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r8",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      276.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r9",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      302.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r10",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      328.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r11",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      354.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r12",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      380.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r13",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      406.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r14",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      432.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r15",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      458.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r16",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      484.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r17",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      510.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r18",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      536.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r19",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      562.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r20",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      588.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r21",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      614.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r22",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      640.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   },
   {
    "box": {
     "id": "r23",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100.0,
      666.0,
      900.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": ""
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "source": [
      "lb",
      0
     ],
     "destination": [
      "vol",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "vol",
      0
     ],
     "destination": [
      "ex",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ex",
      0
     ],
     "destination": [
      "pk",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pk",
      0
     ],
     "destination": [
      "ln",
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
      "order",
      0
     ],
     "destination": [
      "drv",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "go",
      0
     ],
     "destination": [
      "drv",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lm",
      0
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
      "on",
      0
     ],
     "destination": [
      "met",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "met",
      0
     ],
     "destination": [
      "tk",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "tk",
      0
     ],
     "destination": [
      "drv",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "drv",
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
      "pd",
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
      "ps",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pd",
      0
     ],
     "destination": [
      "drv",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ps",
      0
     ],
     "destination": [
      "drv",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cpu",
      0
     ],
     "destination": [
      "pc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pc",
      0
     ],
     "destination": [
      "drv",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "drv",
      5
     ],
     "destination": [
      "cpu",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "drv",
      5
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
      "circ",
      0
     ],
     "destination": [
      "ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ln",
      0
     ],
     "destination": [
      "ml",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ml",
      0
     ],
     "destination": [
      "cll",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cll",
      0
     ],
     "destination": [
      "dac",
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
      "mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ln",
      0
     ],
     "destination": [
      "mr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "mr",
      0
     ],
     "destination": [
      "clr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "clr",
      0
     ],
     "destination": [
      "dac",
      1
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
      "cat",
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
      "cat",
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
      "cat",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cat",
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
      "circ",
      4
     ],
     "destination": [
      "snap",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "drv",
      5
     ],
     "destination": [
      "snap",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "snap",
      0
     ],
     "destination": [
      "pb",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pb",
      0
     ],
     "destination": [
      "drv",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "drv",
      1
     ],
     "destination": [
      "sm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "drv",
      2
     ],
     "destination": [
      "se",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "drv",
      3
     ],
     "destination": [
      "rec",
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
      "rec",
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
      "rec",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sm",
      0
     ],
     "destination": [
      "rec",
      2
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "se",
      0
     ],
     "destination": [
      "rec",
      3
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
      "look",
      0
     ],
     "destination": [
      "prev",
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
      "bars",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bars",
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
      "rdp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rdp",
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
      "look",
      0
     ],
     "destination": [
      "eye",
      2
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
      "eye",
      1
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
      "eye",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "eye",
      0
     ],
     "destination": [
      "rde",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rde",
      0
     ],
     "destination": [
      "pe",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pe",
      0
     ],
     "destination": [
      "drv",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "drv",
      4
     ],
     "destination": [
      "rep",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      24
     ],
     "destination": [
      "r24",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      0
     ],
     "destination": [
      "r0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      1
     ],
     "destination": [
      "r1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      2
     ],
     "destination": [
      "r2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      3
     ],
     "destination": [
      "r3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      4
     ],
     "destination": [
      "r4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      5
     ],
     "destination": [
      "r5",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      6
     ],
     "destination": [
      "r6",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      7
     ],
     "destination": [
      "r7",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      8
     ],
     "destination": [
      "r8",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      9
     ],
     "destination": [
      "r9",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      10
     ],
     "destination": [
      "r10",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      11
     ],
     "destination": [
      "r11",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      12
     ],
     "destination": [
      "r12",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      13
     ],
     "destination": [
      "r13",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      14
     ],
     "destination": [
      "r14",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      15
     ],
     "destination": [
      "r15",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      16
     ],
     "destination": [
      "r16",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      17
     ],
     "destination": [
      "r17",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      18
     ],
     "destination": [
      "r18",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      19
     ],
     "destination": [
      "r19",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      20
     ],
     "destination": [
      "r20",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      21
     ],
     "destination": [
      "r21",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      22
     ],
     "destination": [
      "r22",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rep",
      23
     ],
     "destination": [
      "r23",
      0
     ]
    }
   }
  ]
 }
}