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
      974.0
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
            63.0
          ],
          "text": "A tensor-field source that needs no input:\na living oriented texture to patch into\nthe f_tf_ modules.",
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
            160.0,
            270.0,
            210.0
          ],
          "text": "External Control Messages\n\nzeta [0.0 – 4.0]\nalign [-1.0 – 1.0]\ngamma [0.1 – 1.0]\nscale [48.0 – 192.0]\nrate [0.0 – 0.2]\ndefects [1 – 4]\norbit [-0.02 – 0.02]\nlook [0.0 – 180.0]\nsource [0 / 1]\nreset [bang]",
          "linecount": 12,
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
            396.0,
            270.0,
            244.0
          ],
          "text": "Reading the dials\n\nActive (zeta): sustained above about 0.3;\ndefect density grows with it. The step shrinks\nas it rises, so the motion saturates.\nAlign: 0 = the sign of Active does not matter.\nFriction: low = long swirls, high = calm and\nordered.\nScale: bigger = more, finer defects.\nRate: time step per frame (0.2 is the\nceiling).\nSource Kinem: analytic moving defect pairs\n(Pairs, Orbit); the solver still runs.\nSet a consumer's own strength dial to 1.",
          "linecount": 14,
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
            666.0,
            270.0,
            353.0
          ],
          "text": "References\n\nHash: Dave Hoskins (MIT).\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_nematic.md\n\nModel: an overdamped active nematic in 2D\n(Q-tensor with Landau relaxation and an elastic\nterm, coupled to a Stokes flow driven by an active\nstress zeta Q). Implemented from the equations in\ndevelopment; physics and sign conventions from\nmemory, not checked against a source.\n\nBackground to look up: Landau-de Gennes theory;\nhydrodynamics of active nematics (Simha and\nRamaswamy; Marchetti and co-authors).\n\nTensor encodings:\ndocs/f-reference/f_tensor_type.md\n\nFull reference: docs/f-reference/f_nematic.md",
          "fontsize": 12.0,
          "linecount": 30,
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
            1029.0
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
            166.0
          ],
          "text": "Three outlets: 0 the raw tensor, 1 the packed\ntensor, 2 the schlieren look (previewed here).\nOutlet 0 into f_tf_hatch, f_tf_glyph and\nf_tf_aniso_blur has been seen live with the\nKinem source (strokes follow the director,\nglyphs aligned, blur along it); f_tf_smooth,\nf_tf_sharpen and, via f_tf_axisflow, the\nvecfield modules are expected to work but not\nlooked at yet. Set the consumer's strength to\n1. No texture inlet.",
          "fontsize": 12.0,
          "linecount": 10,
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