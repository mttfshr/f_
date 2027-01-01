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
   780.0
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
     "text": "Blur",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "fontsize": 36.0,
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
      40.0
     ],
     "text": "A wide, smooth blur that keeps color; it also turns dots into soft hills that can be used as forces",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "fontsize": 14.0,
     "varname": "autohelp_top_digest[3]"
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
      100.0
     ],
     "text": "External Control Messages\n\ncharge [0 \u2013 1] Off, On\nwidth [0.0 \u2013 0.2]\ngain [0.0 \u2013 200.0]",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     }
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
      280.0,
      270.0,
      190.0
     ],
     "text": "Inlets and outlets\n\nIn 0: the picture.\n\nOut 0: the blurred picture times Gain, float32, at the render size. Values under 0 and over 1 pass.\n\nBypass gives the input back. It does not save GPU time. With the input cable pulled the output is black.",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     }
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
      500.0,
      270.0,
      150.0
     ],
     "text": "References\n\nSeparable Gaussian blur, halving with weights 1, 3, 3, 1 (\"dual filtering\") and a cubic B-spline enlarge: standard methods from model memory, not checked. No code taken from another implementation.\n\nFull notes: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_blur.md",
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
      765.0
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
      23.75,
      296.4,
      125.5
     ],
     "viewvisibility": 1
    }
   },
   {
    "box": {
     "bgcolor": [
      0,
      0,
      0,
      0
     ],
     "fontface": 0,
     "fontname": "Ableton Sans Light",
     "id": "d-9",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      352.0,
      154.0,
      260.0,
      26.0
     ],
     "text": "source (camera or movie)",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "bubble": 1,
     "bubbleside": 1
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
     "name": "f_blur.maxpat",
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
      200.0,
      120.0,
      156.0
     ],
     "viewvisibility": 1,
     "varname": "f_blur"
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
      500.0,
      200.0,
      236.0,
      249.0
     ],
     "viewvisibility": 1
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
     "id": "u-1",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      338.0,
      470.0,
      420.0,
      200.0
     ],
     "text": "What it is for\n\nSoften a picture by any amount without blocks or grain. Width is a share of the frame height, so it looks the same at any render size, and at 0 the picture passes unchanged.\n\nDots become hills: send white dots (f_tf_tracer out 0) with Charge Off, or the red and green marks of f_singularities (out 1) with Charge On, set Gain to about 20 and patch into f_vf_fieldmap. Its rotate turns the slopes into pull (0), swirl (90) or push (180). Set fieldmap's Thresh below 0, such as -1, so the hollows push too.",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     }
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "destination": [
      "d-4",
      0
     ],
     "source": [
      "d-3",
      0
     ]
    }
   },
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
   }
  ],
  "autosave": 0
 }
}