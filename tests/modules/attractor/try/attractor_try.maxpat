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
   60.0,
   80.0,
   1000.0,
   660.0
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
      10.0,
      900.0,
      22.0
     ],
     "text": "1. Turn the render module ON.  2. Click the speaker.  3. Raise Volume. Then: sweep Chaos, play Pitch, try each circuit on a held note, raise Push, bypass."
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
     "id": "m",
     "maxclass": "bpatcher",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      160.0,
      40.0,
      156.0,
      168.0
     ],
     "name": "f_attractor.maxpat",
     "viewvisibility": 1,
     "bgmode": 1,
     "border": 1,
     "offset": [
      0.0,
      0.0
     ],
     "outlettype": [
      "jit_gl_texture",
      "signal",
      "signal"
     ]
    }
   },
   {
    "box": {
     "id": "t2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      340.0,
      40.0,
      330.0,
      22.0
     ],
     "text": "4. A message box below moves the module from outside."
    }
   },
   {
    "box": {
     "id": "s0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      340.0,
      66.0,
      140.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "note 57"
    }
   },
   {
    "box": {
     "id": "s1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490.0,
      66.0,
      140.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "note 69"
    }
   },
   {
    "box": {
     "id": "s2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      340.0,
      92.0,
      140.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "circuit 2, chaos 0.9"
    }
   },
   {
    "box": {
     "id": "s3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490.0,
      92.0,
      140.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "chaos 0.15"
    }
   },
   {
    "box": {
     "id": "s4",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      340.0,
      118.0,
      140.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "gray 1"
    }
   },
   {
    "box": {
     "id": "s5",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490.0,
      118.0,
      140.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "gray 0"
    }
   },
   {
    "box": {
     "id": "s6",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      340.0,
      144.0,
      140.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "bypass 1"
    }
   },
   {
    "box": {
     "id": "s7",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490.0,
      144.0,
      140.0,
      22.0
     ],
     "outlettype": [
      ""
     ],
     "text": "bypass 0"
    }
   },
   {
    "box": {
     "id": "t3",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      30.0,
      230.0,
      300.0,
      22.0
     ],
     "text": "Picture for Push: bars (already wired to inlet 1)"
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
      256.0,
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
     "id": "tb",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30.0,
      282.0,
      30.0,
      22.0
     ],
     "outlettype": [
      "bang"
     ],
     "text": "t b"
    }
   },
   {
    "box": {
     "id": "bars",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      30.0,
      308.0,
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
     "text": "jit.gl.pix vsynth @name attractor_try_bars @adapt 0 @dim 320 180 @type float32"
    }
   },
   {
    "box": {
     "id": "prev",
     "maxclass": "bpatcher",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      160.0,
      345.0,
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
     "id": "dac",
     "maxclass": "ezdac~",
     "numinlets": 2,
     "numoutlets": 0,
     "patching_rect": [
      640.0,
      200.0,
      45.0,
      45.0
     ]
    }
   },
   {
    "box": {
     "id": "t4",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      700.0,
      180.0,
      60.0,
      22.0
     ],
     "text": "Volume"
    }
   },
   {
    "box": {
     "id": "vol",
     "maxclass": "slider",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      700.0,
      205.0,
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
     "id": "ex",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      700.0,
      232.0,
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
      700.0,
      258.0,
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
      780.0,
      258.0,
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
     "id": "mull",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      640.0,
      290.0,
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
     "id": "mulr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      700.0,
      290.0,
      40.0,
      22.0
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "source": [
      "s0",
      0
     ],
     "destination": [
      "m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "s1",
      0
     ],
     "destination": [
      "m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "s2",
      0
     ],
     "destination": [
      "m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "s3",
      0
     ],
     "destination": [
      "m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "s4",
      0
     ],
     "destination": [
      "m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "s5",
      0
     ],
     "destination": [
      "m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "s6",
      0
     ],
     "destination": [
      "m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "s7",
      0
     ],
     "destination": [
      "m",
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
      "tb",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "tb",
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
      "m",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m",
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
      "m",
      1
     ],
     "destination": [
      "mull",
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
      "mull",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "mull",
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
      "m",
      2
     ],
     "destination": [
      "mulr",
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
      "mulr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "mulr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   }
  ]
 }
}