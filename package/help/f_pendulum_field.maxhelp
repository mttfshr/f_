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
   1087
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
     "text": "Pendulum Field",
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
     "text": "A grid of double pendulums, one per pixel: a smooth gradient that breaks into chaos, as a living texture and a modulation source",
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
      195.0
     ],
     "text": "External Control Messages\n\nview [0 \u2013 2]\nspeed [0.0 \u2013 960.0]\nspread [0.01 \u2013 1.0]\ncoupling [0.0 \u2013 20.0]\nsync [0.0 \u2013 4.0]\ndamp [0.0 \u2013 5.0]\ngain [0.0 \u2013 10.0]\npush [0.0 \u2013 10.0]\nkick_amt [0.0 \u2013 20.0]\nreset\nkick [0 / 1]",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "linecount": 13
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
      365.0,
      270.0,
      560.0
     ],
     "text": "Every pixel is a double pendulum released from rest at a slightly different pair of angles. At first neighbors move alike and the picture is a smooth gradient; within seconds the pendulums go chaotic and the picture breaks up. Reset gives the same opening every time.\n\nView: Angle (hue and brightness from the two angles), Speed, or Flip time (when each arm first swung over the top). Changing it does not reset.\n\nSpeed is steps per second; 0 holds the picture. At most 16 steps run per frame, so the dial tops out at 16 times the frame rate. Spread: how wide the opening gradient is; it takes effect at the next reset.\n\nCoupling joins each pendulum to its four neighbors with springs, so domains form. Sync pulls neighbors toward the same motion and calms the frame. Damp drains energy so the cells settle.\n\nKick (hold) hits patches of the running picture; Hit sets how hard. Inlet 1 (optional): a torque picture. Red and green push the two arms, mid-gray is no push; Push sets how hard. Damp, sync and push are not energy-conserving.\n\nInlet 2 (optional): an angles picture. At reset, red sets the first arm's starting angle and green the second's, in place of the gradient; Spread scales it. Connecting it later changes nothing until the next reset.\n\nOutlet 0: the picture. Outlet 1: the state as a modulation texture, not a vecfield: red and green are the two angles, blue and alpha the two speeds (0.5 is still), for the modulation inlet of another module.",
     "saved_attribute_attributes": {
      "textcolor": {
       "expression": "themecolor.live_control_fg"
      }
     },
     "linecount": 38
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
      945.0,
      270.0,
      110.0
     ],
     "text": "References\n\nDouble pendulum equations: derived for this module and checked against a finite-difference Lagrangian; no outside source.\nKick placement hash: Dave Hoskins (MIT).\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_pendulum_field.md",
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
      1080.0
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
     "name": "f_pendulum_field.maxpat",
     "numinlets": 3,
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
      228.0,
      130.0
     ],
     "viewvisibility": 1,
     "varname": "f_pendulum_field"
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