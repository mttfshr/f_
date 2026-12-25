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
          "text": "Soap",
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
            63.0
          ],
          "text": "A soap film that never settles: pop it, push it, tilt it. For a living picture, or a flow to carry another one",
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
            265.0
          ],
          "text": "External Control Messages\n\npop x y [0.0 – 1.0]\npush x y dx dy\npushsize [0.005 – 0.5]\nrestart\nlight [0 / 1]\nweight [0.0 – 2.0]\ntilt [-180 – 180]\ndrain [0.0 – 1.0]\nfeed [0.0 – 1.0]\nheal [0.5 – 10.0]\nhold [0.0 – 4.0]\nforce (Push in) [0.0 – 5.0]\nflow (Flow out) [-4.0 – 4.0]",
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
            430.0,
            270.0,
            385.0
          ],
          "text": "Thick film sinks, thin film rises, and the color is its thickness. Light: White gives soap colors, Lamp black and amber.\n\nDrain thins the film and Feed brings new liquid in from the top. With Feed at 0 it ends up black; Restart brings it back.\n\npop opens a hole that closes after Heal seconds. push shoves the film: x y is the place, dx dy how far the hand moved. Places run 0 to 1 from the top left.\n\nInlet 1, a vecfield, pushes the film (Push in). Inlet 2, a picture, thins it where bright (Hold). Inlet 3, a mask, walls it in: white holds film, black is wall, gray slows and dims it.\n\nOutlet 0: the film. Outlet 1: its thickness, gray, for a color map. Outlet 2: its flow as a vecfield, for f_vf_advect.",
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
            830.0,
            270.0,
            215.0
          ],
          "text": "References\n\nWhite light: Wyman, Sloan and Shirley (2013), equation 2, https://jcgt.org/published/0002/02/01/\nDraining: Monier et al., two papers on soap films.\nOpening holes: Petit, Le Merrer and Biance.\nThin-film interference: Wikipedia.\nFlow: after Stam, through f_vf_fluid.\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_soap.md",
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
            1070.0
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
          "name": "f_soap.maxpat",
          "numinlets": 4,
          "numoutlets": 3,
          "offset": [
            0.0,
            0.0
          ],
          "outlettype": [
            "",
            "",
            ""
          ],
          "patching_rect": [
            338.0,
            90.0,
            190.0,
            172.0
          ],
          "viewvisibility": 1,
          "varname": "f_soap"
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
            290.0,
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
            290.0,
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
            560.0,
            296.0,
            126.0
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
          "id": "c-1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            338.0,
            530.0,
            490.0,
            22.0
          ],
          "text": "Wire this into inlet 2 to thin the film with a picture, or inlet 3 as a mask",
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          }
        }
      },
      {
        "box": {
          "id": "m-0",
          "maxclass": "message",
          "text": "pop 0.5 0.5",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            338.0,
            44.0,
            84.6,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "m-2",
          "maxclass": "message",
          "text": "push 0.5 0.5 0.2 0.",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            430.6,
            44.0,
            137.4,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "m-3",
          "maxclass": "message",
          "text": "push 0.5 0.5 0. -0.2",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            576.0,
            44.0,
            144.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "m-4",
          "maxclass": "message",
          "text": "restart",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            728.0,
            44.0,
            58.2,
            22.0
          ]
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
          "id": "c-2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            338.0,
            18.0,
            400.0,
            22.0
          ],
          "text": "Click to pop it and push it",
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
      },
      {
        "patchline": {
          "source": [
            "m-4",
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