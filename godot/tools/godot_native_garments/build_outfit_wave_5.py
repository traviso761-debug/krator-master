#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/build_outfit_wave_5.py

Wave 5 Production Outfit Quality Pass Builder — Highland, Frontier, Specialist Guild & Mercenary.
Builds 8 canonical M+F outfits (16 verified 1K PBR GLBs) across 4 cultural groups:
  5A — Jimjam & Skywatch (Observatory Brass-Trimmed Robe, Skywatch High-Mesa Brigandine)
  5B — Tabisti & Yusar (Tabisti Terraces Mercenary Plate, Yusar Wheelwright Leather Coat)
  5C — Free Clans, Screamers & Bandits (Free Clans Plaid Scout, Screamers Bone-Mask Raider [0% script!])
  5D — Specialist Guilds (Glazier Sand-Coat & Optic Rig, Geomancer Oil-Town Hazard Rig)
"""
from __future__ import annotations

import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import _wave_upgrade_kernel as wk  # noqa: E402
import _wave_spec_runner as runner  # noqa: E402
from _trailside_pbr import PBRMatSpec  # noqa: E402

OUT_DIR = wk.REPO_ROOT / "godot" / "data" / "characters" / "outfit_wave_5"
GEN_NAME = "build_outfit_wave_5.py"


def build_wave_5_materials() -> dict[str, PBRMatSpec]:
    mats = {
        # 5A Jimjam & Skywatch
        "jj_astro_velvet": PBRMatSpec("jj_astro_velvet", "cloth.velvet", tint=(0.14, 0.16, 0.34), keep=0.32, rough_bias=0.06, metallic=0.0, tile_m=0.28),
        "jj_brass_cable": PBRMatSpec("jj_brass_cable", "cloth.silk.golden_cable", tint=(0.88, 0.68, 0.24), keep=0.36, rough_bias=-0.04, metallic=0.28, tile_m=0.24),
        "jj_clock_brass": PBRMatSpec("jj_clock_brass", "metal.bronze.clockwork", tint=(0.88, 0.70, 0.30), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.24),
        "sw_mesa_steel": PBRMatSpec("sw_mesa_steel", "metal.steel.brushed", tint=(0.58, 0.62, 0.68), keep=0.38, rough_bias=-0.12, metallic=0.94, tile_m=0.26),
        "sw_copper_trim": PBRMatSpec("sw_copper_trim", "metal.copper.mantra", tint=(0.84, 0.44, 0.22), keep=0.22, rough_bias=-0.10, metallic=0.92, tile_m=0.24),
        "sw_mesa_wool": PBRMatSpec("sw_mesa_wool", "cloth.wool", tint=(0.56, 0.32, 0.18), keep=0.36, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "sw_saddle_leather": PBRMatSpec("sw_saddle_leather", "leather.cuir_bouilli", tint=(0.30, 0.18, 0.12), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.34),

        # 5B Tabisti & Yusar
        "tb_merc_damascus": PBRMatSpec("tb_merc_damascus", "metal.damascus.forged", tint=(0.64, 0.66, 0.70), keep=0.38, rough_bias=-0.10, metallic=0.94, tile_m=0.26),
        "tb_terrace_ochre": PBRMatSpec("tb_terrace_ochre", "cloth.brocade.damask", tint=(0.76, 0.50, 0.18), keep=0.34, rough_bias=0.05, metallic=0.0, tile_m=0.28),
        "ys_wheel_leather": PBRMatSpec("ys_wheel_leather", "leather.buckskin", tint=(0.44, 0.28, 0.16), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "ys_guild_canvas": PBRMatSpec("ys_guild_canvas", "cloth.canvas.oiled", tint=(0.36, 0.34, 0.28), keep=0.38, rough_bias=0.06, metallic=0.0, tile_m=0.32),
        "ys_iron_buckle": PBRMatSpec("ys_iron_buckle", "metal.steel.hammered", tint=(0.48, 0.50, 0.54), keep=0.38, rough_bias=-0.06, metallic=0.92, tile_m=0.26),

        # 5C Free Clans, Screamers (0% script!) & Bandits
        "fc_plaid_twill": PBRMatSpec("fc_plaid_twill", "cloth.weave.twill", tint=(0.24, 0.38, 0.26), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.28),
        "fc_crimson_sash": PBRMatSpec("fc_crimson_sash", "cloth.wool.fulled", tint=(0.58, 0.16, 0.14), keep=0.34, rough_bias=0.08, metallic=0.0, tile_m=0.28),
        "fc_horn_clasp": PBRMatSpec("fc_horn_clasp", "bone.horn", tint=(0.82, 0.76, 0.62), keep=0.46, rough_bias=0.04, metallic=0.0, tile_m=0.26),
        "scr_scrap_plate": PBRMatSpec("scr_scrap_plate", "metal.iron.pitted", tint=(0.38, 0.34, 0.32), keep=0.36, rough_bias=-0.02, metallic=0.86, tile_m=0.28),
        "scr_bone_trim": PBRMatSpec("scr_bone_trim", "bone.ivory", tint=(0.86, 0.80, 0.66), keep=0.48, rough_bias=0.04, metallic=0.0, tile_m=0.26),
        "scr_rawhide_kilt": PBRMatSpec("scr_rawhide_kilt", "armor.lamellar.rawhide", tint=(0.42, 0.26, 0.18), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "scr_ash_breech": PBRMatSpec("scr_ash_breech", "cloth.weave.burlap", tint=(0.34, 0.30, 0.26), keep=0.40, rough_bias=0.10, metallic=0.0, tile_m=0.32),

        # 5D Specialist Guilds (Glaziers & Geomancers)
        "glz_sand_coat": PBRMatSpec("glz_sand_coat", "cloth.cotton.coarse", tint=(0.82, 0.76, 0.62), keep=0.46, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "glz_cobalt_sash": PBRMatSpec("glz_cobalt_sash", "cloth.silk", tint=(0.16, 0.42, 0.68), keep=0.34, rough_bias=-0.02, metallic=0.06, tile_m=0.28),
        "glz_optic_lens": PBRMatSpec("glz_optic_lens", "inlay.opal", tint=(0.24, 0.80, 0.86), keep=0.36, rough_bias=-0.20, metallic=0.26, tile_m=0.22),
        "geo_oil_rubber": PBRMatSpec("geo_oil_rubber", "cloth.cryo.elastomer", tint=(0.22, 0.24, 0.22), keep=0.34, rough_bias=-0.06, metallic=0.12, tile_m=0.28),
        "geo_hazard_steel": PBRMatSpec("geo_hazard_steel", "metal.painted.chipped", tint=(0.76, 0.56, 0.16), keep=0.36, rough_bias=-0.04, metallic=0.72, tile_m=0.28),
        "geo_brass_valve": PBRMatSpec("geo_brass_valve", "metal.brass.burnished", tint=(0.90, 0.70, 0.26), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.24),
    }
    wk.assert_material_library_hydrated(mats)
    return mats


GROUPS = [
    {"id": "5A_jimjam_skywatch", "label": "5A Jimjam/Skywatch", "title": "5A — Jimjam Observatory & Skywatch"},
    {"id": "5B_tabisti_yusar", "label": "5B Tabisti/Yusar", "title": "5B — Tabisti Mercenaries & Yusar Guilds"},
    {"id": "5C_freeclans_screamers", "label": "5C Clans/Screamers", "title": "5C — Free Clans & Screamers (0% Script)"},
    {"id": "5D_specialist_guilds", "label": "5D Guilds/Hazmat", "title": "5D — Glaziers & Geomancer Oil-Town Rig"},
]

SPECS = [
    # 5A
    {
        "id": "jj_observatory_brass_robe",
        "group": "5A_jimjam_skywatch",
        "label": "Jimjam Observatory Astronomer Robe",
        "kind": "parametric",
        "preset": "robe",
        "cloth_mat": "jj_astro_velvet",
        "sash_mat": "jj_brass_cable",
        "collar_mat": "jj_brass_cable",
        "medallion_mat": "jj_clock_brass",
        "scroll_mat": "jj_clock_brass",
        "satchel_mat": "sw_saddle_leather",
        "star_flute": 0.18,
        "star_lobes": 12,
        "save_morph_delta": True,
        "notes": "Jimjam highland observatory scholar: deep-indigo velvet star-robe + golden cable sash & standing collar + *rigid 12-point clockwork astrolabe medallion, brass lens tube & chart satchel.",
    },
    {
        "id": "sw_high_mesa_brigandine",
        "group": "5A_jimjam_skywatch",
        "label": "Skywatch High-Mesa Guard Plate",
        "kind": "forged",
        "breech_mat": "sw_mesa_wool",
        "kilt_mat": "sw_saddle_leather",
        "plate_mat": "sw_mesa_steel",
        "trim_mat": "sw_copper_trim",
        "lames": 3,
        "helm_mode": "desert_cap",
        "rigid_medallion_mat": "jj_clock_brass",
        "star_flute": 0.12,
        "star_lobes": 8,
        "notes": "Skywatch cliff-fortress guard: wind-brushed steel cuirass + copper-riveted gorget & 3-lame full-dome pauldrons + wind-shielded cap over terracotta mesa-wool breeches.",
    },
    # 5B
    {
        "id": "tb_terrace_merc_plate",
        "group": "5B_tabisti_yusar",
        "label": "Tabisti Terraces Mercenary Captain",
        "kind": "forged",
        "breech_mat": "tb_terrace_ochre",
        "kilt_mat": "sw_saddle_leather",
        "plate_mat": "tb_merc_damascus",
        "trim_mat": "jj_clock_brass",
        "lames": 4,
        "helm_mode": "galea",
        "rigid_medallion_mat": "jj_clock_brass",
        "star_flute": 0.14,
        "star_lobes": 8,
        "notes": "Tabisti free-company captain: forged Damascus breastplate + burnished brass gorget & 4-lame pauldrons + crested galea helm over ochre brocade breeches & cuir-bouilli pteruges.",
    },
    {
        "id": "ys_wheelwright_leather_coat",
        "group": "5B_tabisti_yusar",
        "label": "Yusar Wheelwright Guild Coat",
        "kind": "parametric",
        "preset": "coat",
        "cloth_mat": "ys_wheel_leather",
        "sash_mat": "ys_guild_canvas",
        "collar_mat": "ys_guild_canvas",
        "medallion_mat": "ys_iron_buckle",
        "scroll_mat": "fc_horn_clasp",
        "satchel_mat": "sw_saddle_leather",
        "notes": "Yusar artisan wheelwright & wainwright guild coat: buckskin work coat + oiled-canvas tool belt & collar + *rigid hammered-iron wheel badge, horn grease-tube & tool pouch.",
    },
    # 5C
    {
        "id": "fc_plaid_scout_tunic",
        "group": "5C_freeclans_screamers",
        "label": "Free Clans Plaid-Tunic Scout",
        "kind": "parametric",
        "preset": "doublet",
        "cloth_mat": "fc_plaid_twill",
        "sash_mat": "fc_crimson_sash",
        "collar_mat": "fc_crimson_sash",
        "medallion_mat": "fc_horn_clasp",
        "scroll_mat": "fc_horn_clasp",
        "satchel_mat": "ys_wheel_leather",
        "notes": "Free Clans frontier scout: highland forest-twill tunic + fulled-crimson clan sash & tight collar + *rigid carved horn clan clasp, powder horn & buckskin field satchel.",
    },
    {
        "id": "scr_bone_mask_raider",
        "group": "5C_freeclans_screamers",
        "label": "Screamers Bone-Plate Raider (0% Script)",
        "kind": "forged",
        "breech_mat": "scr_ash_breech",
        "kilt_mat": "scr_rawhide_kilt",
        "plate_mat": "scr_scrap_plate",
        "trim_mat": "scr_bone_trim",
        "include_pauldrons": False,
        "helm_mode": "brow_crown",
        "rigid_medallion_mat": "scr_bone_trim",
        "taboo_profile": "screamers",
        "geodesic_cfg": {
            "filename": "scr_raider_warpaint_1024.png",
            "col_primary": (232.0, 224.0, 206.0),
            "col_accent": (176.0, 34.0, 28.0),
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
            ],
        },
        "notes": "SCREAMERS TABOO VERIFIED (0% script): pitted salvaged-iron cuirass + carved ivory-bone gorget & brow crown + open deltoids showing 1024px geodesic chalk-bone & blood-ochre warpaint.",
    },
    # 5D
    {
        "id": "glz_sand_optic_coat",
        "group": "5D_specialist_guilds",
        "label": "Glazier Sand-Coat & Optic Rig",
        "kind": "parametric",
        "preset": "coat",
        "cloth_mat": "glz_sand_coat",
        "sash_mat": "glz_cobalt_sash",
        "collar_mat": "glz_cobalt_sash",
        "medallion_mat": "glz_optic_lens",
        "scroll_mat": "jj_clock_brass",
        "satchel_mat": "sw_saddle_leather",
        "notes": "Glaziers Guild furnace & lens specialist: heavy pale silica-cotton coat + cobalt silk sash & collar + *rigid prismatic opal optic-lens badge, brass blowpipe case & annealing satchel.",
    },
    {
        "id": "geo_oil_hazard_rig",
        "group": "5D_specialist_guilds",
        "label": "Geomancer Oil-Town Hazard Suit",
        "kind": "forged",
        "breech_mat": "geo_oil_rubber",
        "kilt_mat": "sw_saddle_leather",
        "plate_mat": "geo_hazard_steel",
        "trim_mat": "geo_brass_valve",
        "lames": 3,
        "helm_mode": "desert_cap",
        "rigid_medallion_mat": "geo_brass_valve",
        "star_flute": 0.10,
        "star_lobes": 6,
        "notes": "Locus Geomancer oil-derrick hazard rig: hazard-ochre chipped-steel pressure cuirass + burnished brass valve gorget & 3-lame pauldrons + *rigid hex pressure-regulator over oilproof elastomer breeches.",
    },
]


def main() -> None:
    mats = build_wave_5_materials()
    runner.run_wave_build(5, "Wave 5: Highland, Frontier, Specialist Guild & Mercenary", OUT_DIR, GEN_NAME, mats, GROUPS, SPECS)


if __name__ == "__main__":
    main()
