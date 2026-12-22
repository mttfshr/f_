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
   99.0,
   871.0,
   900.0
  ],
  "gridonopen": 2,
  "toolbarvisible": 0,
  "helpsidebarclosed": 1,
  "boxes": [
   {
    "box": {
     "bgcolor": [
      0.2,
      0.2,
      0.2,
      0.0
     ],
     "fontface": 0,
     "fontname": "Ableton Sans Medium",
     "id": "h-1",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      15.0,
      15.0,
      270.0,
      50.0
     ],
     "text": "Rayleigh-Taylor",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "fontsize": 26.0,
     "varname": "autohelp_top_digest[4]"
    }
   },
   {
    "box": {
     "bgcolor": [
      0.2,
      0.2,
      0.2,
      0.0
     ],
     "fontface": 0,
     "fontname": "Ableton Sans Light",
     "id": "h-2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      15.0,
      75.0,
      270.0,
      63.0
     ],
     "text": "A fluid, or your own picture, falling in curling plumes or branching outward: a moving picture and a flow field for other modules",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "fontsize": 14.0,
     "varname": "autohelp_top_digest[3]",
     "linecount": 3
    }
   },
   {
    "box": {
     "bgcolor": [
      0.2,
      0.2,
      0.2,
      0.0
     ],
     "fontface": 0,
     "fontname": "Ableton Sans Light",
     "id": "d-8",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      15.0,
      150.0,
      270.0,
      265.0
     ],
     "text": "External Control Messages\n\nphysics [0 = Weight, 1 = Finger]\nmode [0 = Drop, 1 = Pour]\nshape [0 = Down, 1 = Ring, 2 = Image]\nlook [0 = Color, 1 = Gray]\nbuoyancy (Drive) [0.0 – 1.0]\nviscosity [0.0 – 1.0]\nripples [5 – 24]\nflow [0.0 – 8.0]\nthreshold [0.0 – 1.0]\ncut [0.0 – 1.0]\nbend [0.0 – 1.0]\ninvert [0 / 1]\ndrop",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "linecount": 12
    }
   },
   {
    "box": {
     "bgcolor": [
      0.2,
      0.2,
      0.2,
      0.0
     ],
     "fontface": 0,
     "fontname": "Ableton Sans Light",
     "id": "i-1",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      15.0,
      430.0,
      270.0,
      400.0
     ],
     "text": "Drop releases a new start; put a metro on it to re-release in time.\n\nPhysics Weight: heavy fluid falls in plumes. Pour keeps it going. Physics Finger: thin fluid pushes into thick and branches.\n\nShape Image turns the picture on the inlet into the fluid, colors carried. Press Drop after patching a picture. Weight: bright is heavy. Finger: areas darker than Cut are the sources, and fingers grow toward the light. Invert swaps light and dark.\n\nIn Weight, Pour feeds the picture back in all the time (video stays live); raise Thresh to feed only part of it.\n\nIn Down and Ring, Bend lets a picture shape the starting edge.\n\nOutlet 0: the look. Outlet 1: the flow as a vecfield, for f_vf_warp and friends. Outlet 2: density.",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "linecount": 21
    }
   },
   {
    "box": {
     "bgcolor": [
      0.2,
      0.2,
      0.2,
      0.0
     ],
     "fontface": 0,
     "fontname": "Ableton Sans Light",
     "id": "r-1",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      15.0,
      845.0,
      270.0,
      135.0
     ],
     "text": "References\n\nFluid solver: Jos Stam, \"A Simple Fluid Solver based on the FFT\" (2001).\nWeight: the Rayleigh-Taylor instability.\nFinger: Saffman and Taylor (1958); Tan and Homsy (1988).\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_rt.md",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "fontsize": 12.0
    }
   },
   {
    "box": {
     "id": "obj-1",
     "maxclass": "panel",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      0.0,
      -2.0,
      303.0,
      1000.0
     ]
    }
   },
   {
    "box": {
     "bgmode": 1,
     "border": 1,
     "clickthrough": 0,
     "enablehscroll": 0,
     "enablevscroll": 0,
     "id": "d-4",
     "lockeddragscroll": 0,
     "lockedsize": 0,
     "maxclass": "bpatcher",
     "name": "f_rt.maxpat",
     "numinlets": 1,
     "numoutlets": 3,
     "offset": [
      0.0,
      0.0
     ],
     "outlettype": [
      "jit_gl_texture",
      "jit_gl_texture",
      "jit_gl_texture"
     ],
     "patching_rect": [
      338.0,
      250.0,
      190.0,
      190.0
     ],
     "viewvisibility": 1,
     "varname": "f_rt"
    }
   },
   {
    "box": {
     "bgmode": 1,
     "border": 1,
     "clickthrough": 0,
     "enablehscroll": 0,
     "enablevscroll": 0,
     "id": "d-5",
     "lockeddragscroll": 0,
     "lockedsize": 0,
     "maxclass": "bpatcher",
     "name": "vs_preview.maxpat",
     "numinlets": 1,
     "numoutlets": 1,
     "offset": [
      0.0,
      0.0
     ],
     "outlettype": [
      "jit_gl_texture"
     ],
     "patching_rect": [
      338.0,
      465.0,
      236.0,
      200.0
     ],
     "viewvisibility": 1
    }
   },
   {
    "box": {
     "bgmode": 1,
     "border": 1,
     "clickthrough": 0,
     "enablehscroll": 0,
     "enablevscroll": 0,
     "id": "d-10",
     "lockeddragscroll": 0,
     "lockedsize": 0,
     "maxclass": "bpatcher",
     "name": "vs_preview.maxpat",
     "numinlets": 1,
     "numoutlets": 1,
     "offset": [
      0.0,
      0.0
     ],
     "outlettype": [
      "jit_gl_texture"
     ],
     "patching_rect": [
      590.0,
      465.0,
      236.0,
      200.0
     ],
     "viewvisibility": 1
    }
   },
   {
    "box": {
     "bgmode": 1,
     "border": 1,
     "clickthrough": 0,
     "enablehscroll": 0,
     "enablevscroll": 0,
     "id": "d-3",
     "lockeddragscroll": 0,
     "lockedsize": 0,
     "maxclass": "bpatcher",
     "name": "vs_sources_main.maxpat",
     "numinlets": 1,
     "numoutlets": 1,
     "offset": [
      0.0,
      0.0
     ],
     "outlettype": [
      "jit_gl_texture"
     ],
     "patching_rect": [
      338.0,
      24.0,
      296.0,
      126.0
     ],
     "viewvisibility": 1
    }
   },
   {
    "box": {
     "id": "m-0",
     "maxclass": "message",
     "text": "shape 2",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      338.0,
      200.0,
      55.0,
      22.0
     ]
    }
   },
   {
    "box": {
     "id": "m-1",
     "maxclass": "message",
     "text": "mode 1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      400.0,
      200.0,
      55.0,
      22.0
     ]
    }
   },
   {
    "box": {
     "id": "m-2",
     "maxclass": "message",
     "text": "drop",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      455.0,
      200.0,
      55.0,
      22.0
     ]
    }
   },
   {
    "box": {
     "id": "m-3",
     "maxclass": "message",
     "text": "physics 1",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      515.0,
      200.0,
      70.0,
      22.0
     ]
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "source": [
      "d-3",
      0
     ],
     "destination": [
      "d-4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "d-4",
      0
     ],
     "destination": [
      "d-5",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "d-4",
      1
     ],
     "destination": [
      "d-10",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-0",
      0
     ],
     "destination": [
      "d-4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-1",
      0
     ],
     "destination": [
      "d-4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-2",
      0
     ],
     "destination": [
      "d-4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-3",
      0
     ],
     "destination": [
      "d-4",
      0
     ]
    }
   }
  ],
  "autosave": 0
 }
}
