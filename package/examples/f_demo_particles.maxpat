{
    "patcher": {
        "fileversion": 1,
        "appversion": {
            "major": 9,
            "minor": 2,
            "revision": 0,
            "architecture": "x64",
            "modernui": 1
        },
        "classnamespace": "box",
        "rect": [ 99.0, 95.0, 1368.0, 785.0 ],
        "boxes": [
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "obj-2",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_preview.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1055.9499999999998, 499.0, 245.0, 183.0 ],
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
                    "id": "obj-1",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_preview.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 407.0, 455.0, 245.0, 183.0 ],
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "bgmode": 0,
                    "border": 0,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "menu",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_modules.maxpat",
                    "numinlets": 0,
                    "numoutlets": 0,
                    "offset": [ 0.0, 0.0 ],
                    "patching_rect": [ 153.0, 11.0, 96.0, 420.0 ],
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
                    "id": "vsmod",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_modules.maxpat",
                    "numinlets": 0,
                    "numoutlets": 0,
                    "offset": [ 0.0, 0.0 ],
                    "patching_rect": [ 62.0, 11.0, 79.0, 316.0 ],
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
                    "id": "render",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_render.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "" ],
                    "patching_rect": [ 1130.0, 20.0, 96.9, 146.5 ],
                    "varname": "vs_render",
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
                    "id": "output",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_output.maxpat",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "offset": [ 0.0, 0.0 ],
                    "patching_rect": [ 122.5, 594.0, 157.0, 22.0 ],
                    "varname": "vs_output[1]",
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
                    "id": "n",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_nematic.maxpat",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 375.0, 55.0, 190.0, 150.0 ],
                    "varname": "f_nematic",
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
                    "id": "c",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_singularities.maxpat",
                    "numinlets": 1,
                    "numoutlets": 6,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "", "", "", "" ],
                    "patching_rect": [ 685.0, 169.0, 190.0, 120.0 ],
                    "varname": "f_singularities",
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
                    "id": "f",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_fluid.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1002.0, 280.0, 190.0, 122.0 ],
                    "varname": "f_vf_fluid",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 0,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "pb",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_particles.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 780.0, 419.0, 200.0, 160.0 ],
                    "varname": "f_particles_tracer",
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
                    "id": "pvb",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_preview.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 766.0, 594.0, 245.0, 183.0 ],
                    "viewvisibility": 1
                }
            }
        ],
        "lines": [
            {
                "patchline": {
                    "destination": [ "f", 0 ],
                    "order": 0,
                    "source": [ "c", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "obj-1", 0 ],
                    "order": 1,
                    "source": [ "c", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "obj-2", 0 ],
                    "order": 1,
                    "source": [ "f", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "pb", 1 ],
                    "order": 0,
                    "source": [ "f", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "c", 0 ],
                    "source": [ "n", 1 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "output", 0 ],
                    "order": 0,
                    "source": [ "pb", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "pvb", 0 ],
                    "order": 1,
                    "source": [ "pb", 0 ]
                }
            }
        ],
        "parameters": {
            "c::obj-20": [ "size[1]", "size", 0 ],
            "c::obj-23": [ "debounce", "debounce", 0 ],
            "c::obj-26": [ "soft", "soft", 0 ],
            "c::obj-29": [ "full_scale", "full_scale", 0 ],
            "c::obj-32": [ "charge", "charge", 0 ],
            "f::obj-20": [ "force", "force", 0 ],
            "f::obj-23": [ "dt", "dt", 0 ],
            "f::obj-26": [ "viscosity", "viscosity", 0 ],
            "f::obj-29": [ "project", "project", 0 ],
            "f::obj-32": [ "drag", "drag", 0 ],
            "f::obj-35": [ "gain[1]", "gain", 0 ],
            "f::obj-38": [ "drift", "drift", 0 ],
            "menu::obj-12": [ "f_module_1_disp", "live.menu", 0 ],
            "menu::obj-13": [ "f_module_1_file", "live.menu", 0 ],
            "menu::obj-16": [ "f_module_2_disp", "live.menu", 0 ],
            "menu::obj-17": [ "f_module_2_file", "live.menu", 0 ],
            "menu::obj-20": [ "f_module_3_disp", "live.menu", 0 ],
            "menu::obj-21": [ "f_module_3_file", "live.menu", 0 ],
            "menu::obj-24": [ "f_module_4_disp", "live.menu", 0 ],
            "menu::obj-25": [ "f_module_4_file", "live.menu", 0 ],
            "menu::obj-28": [ "f_module_5_disp", "live.menu", 0 ],
            "menu::obj-29": [ "f_module_5_file", "live.menu", 0 ],
            "menu::obj-32": [ "f_module_6_disp", "live.menu", 0 ],
            "menu::obj-33": [ "f_module_6_file", "live.menu", 0 ],
            "menu::obj-36": [ "f_module_7_disp", "live.menu", 0 ],
            "menu::obj-37": [ "f_module_7_file", "live.menu", 0 ],
            "menu::obj-40": [ "f_module_8_disp", "live.menu", 0 ],
            "menu::obj-41": [ "f_module_8_file", "live.menu", 0 ],
            "menu::obj-44": [ "f_module_9_disp", "live.menu", 0 ],
            "menu::obj-45": [ "f_module_9_file", "live.menu", 0 ],
            "menu::obj-48": [ "f_module_10_disp", "live.menu", 0 ],
            "menu::obj-49": [ "f_module_10_file", "live.menu", 0 ],
            "menu::obj-8": [ "f_module_0_disp", "live.menu", 0 ],
            "menu::obj-9": [ "f_module_0_file", "live.menu", 0 ],
            "n::obj-20": [ "zeta", "zeta", 0 ],
            "n::obj-23": [ "align", "align", 0 ],
            "n::obj-26": [ "gamma", "gamma", 0 ],
            "n::obj-29": [ "scale", "scale", 0 ],
            "n::obj-32": [ "rate", "rate", 0 ],
            "n::obj-35": [ "defects", "defects", 0 ],
            "n::obj-38": [ "orbit", "orbit", 0 ],
            "n::obj-41": [ "look", "look", 0 ],
            "n::obj-44": [ "source", "source", 0 ],
            "output::obj-1": [ "toggle[1]", "toggle[1]", 0 ],
            "output::obj-10": [ "toggle[3]", "toggle[2]", 0 ],
            "output::obj-36": [ "uppr_x", "uppr_x", 0 ],
            "pb::obj-20": [ "speed_pct", "speed_pct", 0 ],
            "pb::obj-23": [ "respawn_pct", "respawn_pct", 0 ],
            "pb::obj-26": [ "inertia", "inertia", 0 ],
            "pb::obj-29": [ "ease", "ease", 0 ],
            "pb::obj-32": [ "gain", "gain", 0 ],
            "pb::obj-35": [ "expo", "expo", 0 ],
            "pb::obj-38": [ "mix_pct", "mix_pct", 0 ],
            "pb::obj-41": [ "size", "size", 0 ],
            "pb::obj-44": [ "hardness", "hardness", 0 ],
            "pb::obj-47": [ "thresh", "thresh", 0 ],
            "pb::obj-50": [ "push_mode", "push_mode", 0 ],
            "render::obj-19": [ "dim_x[2]", "dim_x", 0 ],
            "render::obj-23": [ "pwm[1]", "pwm", 0 ],
            "render::obj-36": [ "live.text[11]", "live.text", 0 ],
            "render::obj-40": [ "live.text[6]", "live.text", 0 ],
            "render::obj-41": [ "dim_y[2]", "dim_y", 0 ],
            "render::obj-42": [ "dim_x[3]", "dim_x", 0 ],
            "render::obj-45": [ "live.text[10]", "live.text", 0 ],
            "render::obj-48": [ "live.text[7]", "live.text", 0 ],
            "render::obj-5": [ "live.text[9]", "live.text", 0 ],
            "render::obj-6": [ "live.text[8]", "live.text", 0 ],
            "vsmod::obj-14": [ "live.menu[30]", "live.menu", 0 ],
            "vsmod::obj-16": [ "live.menu[31]", "live.menu", 0 ],
            "vsmod::obj-18": [ "live.menu[32]", "live.menu", 0 ],
            "vsmod::obj-2": [ "live.menu", "live.menu", 0 ],
            "vsmod::obj-22": [ "live.menu[33]", "live.menu", 0 ],
            "vsmod::obj-24": [ "live.menu[9]", "live.menu", 0 ],
            "vsmod::obj-25": [ "live.menu[10]", "live.menu", 0 ],
            "vsmod::obj-26": [ "live.menu[11]", "live.menu", 0 ],
            "vsmod::obj-27": [ "live.menu[12]", "live.menu", 0 ],
            "vsmod::obj-29": [ "live.menu[13]", "live.menu", 0 ],
            "vsmod::obj-30": [ "live.menu[14]", "live.menu", 0 ],
            "vsmod::obj-33": [ "live.menu[15]", "live.menu", 0 ],
            "vsmod::obj-36": [ "live.menu[3]", "live.menu", 0 ],
            "vsmod::obj-52": [ "live.menu[4]", "live.menu", 0 ],
            "vsmod::obj-53": [ "live.menu[5]", "live.menu", 0 ],
            "vsmod::obj-56": [ "live.menu[6]", "live.menu", 0 ],
            "parameterbanks": {
                "0": {
                    "index": 0,
                    "name": "",
                    "parameters": [ "-", "-", "-", "-", "-", "-", "-", "-" ],
                    "buttons": [ "-", "-", "-", "-", "-", "-", "-", "-" ]
                }
            },
            "parameter_overrides": {
                "c::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "size[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "c::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "c::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "f::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "f::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "f::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "f::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "f::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "f::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "f::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "n::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "n::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "n::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "n::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "n::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "pb::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                }
            },
            "inherited_shortname": 1
        },
        "autosave": 0
    }
}