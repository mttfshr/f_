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
          "text": "Nematic",
          "fontsize": 36.0,
          "varname": "autohelp_top_digest[4]",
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
          "id": "h-2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            15.0,
            75.0,
            270.0,
            62.0
          ],
          "text": "A living oriented texture that outputs tensors, with no input needed. Unverified.",
          "fontsize": 14.0,
          "varname": "autohelp_top_digest[3]",
          "linecount": 3,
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
          "id": "d-8",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            15.0,
            150.0,
            270.0,
            190.0
          ],
          "text": "External Control Messages\n\nzeta [0.0 – 4.0]\nalign [-1.0 – 1.0]\ngamma [0.1 – 1.0]\nscale [48.0 – 192.0]\nrate [0.0 – 0.2]\ndefects [1 – 4]\norbit [-0.02 – 0.02]\nlook [0.0 – 180.0]\nsource [0 / 1]\nreset [bang]",
          "linecount": 11,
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
          "id": "d-10",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            15.0,
            355.0,
            270.0,
            215.0
          ],
          "text": "Reading the dials\n\nActive (zeta): sustained above about 0.3; defect density grows with it. The step shrinks as it rises, so the motion saturates.\nAlign: 0 = the sign of Active does not matter.\nFriction: low = long swirls, high = calm and ordered.\nScale: bigger = more, finer defects.\nRate: time step per frame (0.2 is the ceiling).\nSource Kinem: analytic moving defect pairs (Pairs, Orbit); the solver still runs.\nSet a consumer's own strength dial to 1.",
          "linecount": 9,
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
            585.0,
            270.0,
            185.0
          ],
          "text": "References\n\nModel: an overdamped active nematic in 2D (Q-tensor with Landau relaxation and an elastic term, coupled to a Stokes flow driven by an active stress zeta Q). Implemented from the equations in development; physics and sign conventions from memory, not checked against a source.\n\nBackground to look up: Landau-de Gennes theory; hydrodynamics of active nematics (Simha and Ramaswamy; Marchetti and co-authors).\n\nTensor encodings: docs/f-reference/f_tensor_type.md\n\nFull reference: docs/f-reference/f_nematic.md",
          "fontsize": 12.0,
          "linecount": 15,
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          }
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
          "id": "d-4",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_nematic.maxpat",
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
            24.0,
            191.0,
            150.0
          ],
          "viewvisibility": 1,
          "varname": "f_nematic"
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
            0.0,
            0.0,
            0.0,
            0.0
          ],
          "fontface": 0,
          "fontname": "Ableton Sans Light",
          "id": "d-9",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            600.0,
            38.0,
            260.0,
            150.0
          ],
          "text": "Three outlets: the raw tensor, the packed tensor, and the schlieren look (outlet 3, previewed here). Outlet 1 into f_tf_hatch is the confirmed pairing (strokes follow the pattern, seen live); f_tf_glyph, f_tf_aniso_blur, f_tf_smooth, f_tf_sharpen and, via f_tf_axisflow, the vecfield modules are expected to work but not looked at yet. Set the consumer's strength to 1. No texture inlet.",
          "fontsize": 12.0,
          "linecount": 9,
          "bubble": 1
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
            2
          ]
        }
      }
    ],
    "autosave": 0
  }
}