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
   987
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
     "text": "Gray-Scott",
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
     "text": "A living reaction-diffusion texture: gliding spots, mazes, dividing cells and churn, to use as a picture or a moving vector field",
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
      165.0
     ],
     "text": "External Control Messages\n\nregime [0.0 – 4.0]\nscale [1.0 – 6.0]\nrate [0.0 – 2.0]\ngain [0.0 – 10.0]\nmix [0.0 – 100.0]\nreset\ndrop",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "linecount": 11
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
      335.0,
      270.0,
      345.0
     ],
     "text": "Regime: 0 Gliders, 1 Maze, 2 Worms, 3 Mitosis, 4 Chaos. In between blends the neighbors. Gliders and Chaos keep moving; the others settle.\n\nScale: higher is finer. Rate: speed.\n\nDrop (hold) stamps new patches into the running picture; Reset starts over.\n\nInlet 1 (optional): a parameter map. Red sets feed, green sets kill, at each point; Mix sets how far it steers from the regime. Black areas use the regime. A colored or dim texture works best: a bright gray one empties the field.\n\nOutlet 0: the pattern. Outlet 1: its slope as a vecfield, for f_vf_warp and friends.",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "linecount": 19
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
      700.0,
      270.0,
      100.0
     ],
     "text": "References\n\nEquations, parameter-map idea and two feed/kill pairs: VisualPDE (MIT).\nHash: Dave Hoskins (MIT).\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_gs.md",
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
      990.0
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
     "name": "f_gs.maxpat",
     "numinlets": 2,
     "numoutlets": 2,
     "offset": [
      0.0,
      0.0
     ],
     "outlettype": [
      "jit_gl_texture",
      "jit_gl_texture"
     ],
     "patching_rect": [
      338.0,
      24.0,
      155.0,
      130.0
     ],
     "viewvisibility": 1,
     "varname": "f_gs"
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
      180.0,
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
      338.0,
      400.0,
      236.0,
      200.0
     ],
     "viewvisibility": 1
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "destination": [
      "d-5",
      0
     ],
     "source": [
      "d-4",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "d-10",
      0
     ],
     "source": [
      "d-4",
      1
     ]
    }
   }
  ],
  "autosave": 0
 }
}