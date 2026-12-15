#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/build_outfit_wave_6.py

Wave 6 Production Outfit Quality Pass Builder — Therians, 4-Arm Body-Mods, Ancients Valley & Extraplanar.
Builds 8 canonical M+F outfits (16 verified 1K PBR GLBs) across 4 cultural groups:
  6A — Therian Peoples (Hueru-Kuran Serpentinite Ring-Lodge Tunic, Timpar-Kuran/Khaayken Pelt-Armor + geodesic)
  6B — 4-Arm Body Mods (Cflit Dual-Armscye Artisan Vest, Qbon 4-Arm Cyber-Link Carapace — clearing lower-arm sockets!)
  6C — Ancients Valley & Cyber-Liches (Cyber-Thrall Vault-Polymer Plate, Cyber-Lich Relic-Bronze Regalia)
  6D — Extraplanar Entities (Void-Obsidian Herald Robe + geodesic sigil, Prismatic Sentinel Carapace)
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

OUT_DIR = wk.REPO_ROOT / "godot" / "data" / "characters" / "outfit_wave_6"
GEN_NAME = "build_outfit_wave_6.py"


def build_wave_6_materials() -> dict[str, PBRMatSpec]:
    mats = {
        # 6A Therians (Hueru-Kuran, Timpar-Kuran, Khaayken)
        "hk_serp_wool": PBRMatSpec("hk_serp_wool", "cloth.wool.fulled", tint=(0.22, 0.34, 0.26), keep=0.34, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "hk_flame_terra": PBRMatSpec("hk_flame_terra", "cloth.brocade.damask", tint=(0.76, 0.32, 0.16), keep=0.34, rough_bias=0.05, metallic=0.0, tile_m=0.28),
        "hk_whalebone": PBRMatSpec("hk_whalebone", "bone.ivory", tint=(0.86, 0.80, 0.68), keep=0.48, rough_bias=0.04, metallic=0.0, tile_m=0.26),
        "tk_pelt_plate": PBRMatSpec("tk_pelt_plate", "leather.chitin.carapace", tint=(0.44, 0.32, 0.22), keep=0.38, rough_bias=0.06, metallic=0.0, tile_m=0.30),
        "tk_muskox_trim": PBRMatSpec("tk_muskox_trim", "fur.muskox", tint=(0.30, 0.24, 0.18), keep=0.40, rough_bias=0.12, metallic=0.0, tile_m=0.30),
        "tk_antler_clasp": PBRMatSpec("tk_antler_clasp", "bone.antler", tint=(0.76, 0.68, 0.54), keep=0.46, rough_bias=0.06, metallic=0.0, tile_m=0.28),
        "tk_buckskin": PBRMatSpec("tk_buckskin", "leather.buckskin", tint=(0.54, 0.38, 0.24), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.32),

        # 6B 4-Arm Body Mods (Cflit & Qbon)
        "cf_artisan_canvas": PBRMatSpec("cf_artisan_canvas", "cloth.canvas.oiled", tint=(0.30, 0.38, 0.42), keep=0.36, rough_bias=0.06, metallic=0.0, tile_m=0.30),
        "cf_amber_strap": PBRMatSpec("cf_amber_strap", "cloth.silk.golden_cable", tint=(0.88, 0.60, 0.18), keep=0.36, rough_bias=-0.04, metallic=0.22, tile_m=0.24),
        "cf_brass_rig": PBRMatSpec("cf_brass_rig", "metal.brass.burnished", tint=(0.88, 0.68, 0.26), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.24),
        "qb_cyber_plate": PBRMatSpec("qb_cyber_plate", "cyber.hydraulic", tint=(0.54, 0.60, 0.66), keep=0.38, rough_bias=-0.12, metallic=0.90, tile_m=0.24),
        "qb_opal_node": PBRMatSpec("qb_opal_node", "inlay.opal", tint=(0.16, 0.78, 0.84), keep=0.36, rough_bias=-0.20, metallic=0.28, tile_m=0.22),
        "qb_elastomer": PBRMatSpec("qb_elastomer", "cloth.cryo.elastomer", tint=(0.18, 0.20, 0.24), keep=0.34, rough_bias=-0.04, metallic=0.14, tile_m=0.28),

        # 6C Ancients Valley & Cyber-Liches
        "av_vault_polymer": PBRMatSpec("av_vault_polymer", "armor.ancient.hex_weave", tint=(0.78, 0.80, 0.84), keep=0.40, rough_bias=-0.12, metallic=0.84, tile_m=0.24),
        "av_ancient_gold": PBRMatSpec("av_ancient_gold", "metal.ancient", tint=(0.82, 0.72, 0.42), keep=0.40, rough_bias=-0.12, metallic=0.92, tile_m=0.26),
        "cl_lich_velvet": PBRMatSpec("cl_lich_velvet", "cloth.velvet.cut", tint=(0.18, 0.12, 0.24), keep=0.32, rough_bias=0.06, metallic=0.0, tile_m=0.28),
        "cl_relic_bronze": PBRMatSpec("cl_relic_bronze", "metal.bronze.verdigris", tint=(0.44, 0.66, 0.56), keep=0.40, rough_bias=-0.08, metallic=0.88, tile_m=0.24),
        "cl_phylactery_gold": PBRMatSpec("cl_phylactery_gold", "metal.gold", tint=(0.96, 0.76, 0.22), keep=0.40, rough_bias=-0.14, metallic=0.96, tile_m=0.22),

        # 6D Extraplanar Entities
        "xp_void_silk": PBRMatSpec("xp_void_silk", "cloth.silk.spider", tint=(0.12, 0.10, 0.18), keep=0.30, rough_bias=-0.08, metallic=0.16, tile_m=0.26),
        "xp_prismatic_sash": PBRMatSpec("xp_prismatic_sash", "stone.ammolite.opalshell", tint=(0.36, 0.76, 0.82), keep=0.40, rough_bias=-0.18, metallic=0.24, tile_m=0.22),
        "xp_obsidian_plate": PBRMatSpec("xp_obsidian_plate", "stone.obsidian", tint=(0.18, 0.16, 0.24), keep=0.36, rough_bias=-0.22, metallic=0.18, tile_m=0.24),
        "xp_titanium_trim": PBRMatSpec("xp_titanium_trim", "metal.titanium", tint=(0.82, 0.86, 0.94), keep=0.40, rough_bias=-0.16, metallic=0.96, tile_m=0.24),
    }
    wk.assert_material_library_hydrated(mats)
    return mats


GROUPS = [
    {"id": "6A_therians", "label": "6A Therians", "title": "6A — Therian Peoples (Hueru-Kuran & Timpar-Kuran)"},
    {"id": "6B_four_arm_mods", "label": "6B 4-Arm Cflit/Qbon", "title": "6B — 4-Arm Body-Mod Outfits (Cflit & Qbon)"},
    {"id": "6C_ancients_valley", "label": "6C Valley/Cyber-Lich", "title": "6C — Ancients Valley Thralls & Cyber-Liches"},
    {"id": "6D_extraplanar", "label": "6D Extraplanar", "title": "6D — Extraplanar Entities"},
]

SPECS = [
    # 6A
    {
        "id": "hk_serpentinite_lodge_tunic",
        "group": "6A_therians",
        "label": "Hueru-Kuran Ring-Lodge Tunic",
        "kind": "parametric",
        "preset": "doublet",
        "cloth_mat": "hk_serp_wool",
        "sash_mat": "hk_flame_terra",
        "collar_mat": "hk_flame_terra",
        "medallion_mat": "hk_whalebone",
        "scroll_mat": "tk_antler_clasp",
        "satchel_mat": "tk_buckskin",
        "save_morph_delta": True,
        "notes": "Hueru-Kuran coastal therian lodge tunic: serpentinite-green fulled wool + flame-terracotta damask waist sash & tight collar + *rigid carved whalebone ring-clasp & antler tally.",
    },
    {
        "id": "tk_highland_pelt_armor",
        "group": "6A_therians",
        "label": "Timpar-Kuran / Khaayken Pelt-Armor",
        "kind": "forged",
        "breech_mat": "tk_buckskin",
        "kilt_mat": "tk_muskox_trim",
        "plate_mat": "tk_pelt_plate",
        "trim_mat": "tk_antler_clasp",
        "include_pauldrons": False,
        "helm_mode": "brow_crown",
        "rigid_medallion_mat": "hk_whalebone",
        "geodesic_cfg": {
            "filename": "tk_therian_warpaint_1024.png",
            "col_primary": (212.0, 148.0, 48.0),
            "col_accent": (176.0, 44.0, 32.0),
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
            ],
        },
        "notes": "Timpar-Kuran / Khaayken highland warrior: hardened chitin-rawhide cuirass + antler gorget & brow crown + open shoulders for 1024px geodesic clan warpaint over muskox-fur war-kilt.",
    },
    # 6B
    {
        "id": "cf_fourarm_artisan_vest",
        "group": "6B_four_arm_mods",
        "label": "Cflit 4-Arm Dual-Armscye Vest",
        "kind": "parametric",
        "preset": "sleeveless",
        "sleeveless": True,
        "cloth_mat": "cf_artisan_canvas",
        "sash_mat": "cf_amber_strap",
        "collar_mat": "cf_amber_strap",
        "medallion_mat": "cf_brass_rig",
        "scroll_mat": "cf_brass_rig",
        "satchel_mat": "tk_buckskin",
        "star_flute": 0.12,
        "star_lobes": 6,
        "notes": "Cflit 4-arm body-mod artisan rig: sleeveless high-cut waxed canvas vest engineered to clear both upper & lower rib-mounted arm sockets + flush amber tool harness & *rigid brass caliper clasp.",
    },
    {
        "id": "qb_fourarm_cyber_carapace",
        "group": "6B_four_arm_mods",
        "label": "Qbon 4-Arm Cyber-Link Carapace",
        "kind": "forged",
        "breech_mat": "qb_elastomer",
        "kilt_mat": "qb_elastomer",
        "plate_mat": "qb_cyber_plate",
        "trim_mat": "qb_opal_node",
        "include_pauldrons": False,
        "helm_mode": "brow_crown",
        "rigid_medallion_mat": "qb_opal_node",
        "star_flute": 0.18,
        "star_lobes": 8,
        "notes": "Qbon 4-arm cybernetic carapace: open-shoulder hydraulic alloy cuirass leaving upper & lower arm joints unobstructed + cryo-elastomer under-suit & *rigid glowing cyan neural link core.",
    },
    # 6C
    {
        "id": "av_cyber_thrall_polymer",
        "group": "6C_ancients_valley",
        "label": "Ancients Valley Cyber-Thrall Plate",
        "kind": "forged",
        "breech_mat": "qb_elastomer",
        "kilt_mat": "qb_cyber_plate",
        "plate_mat": "av_vault_polymer",
        "trim_mat": "av_ancient_gold",
        "lames": 4,
        "helm_mode": "galea",
        "rigid_medallion_mat": "qb_opal_node",
        "star_flute": 0.14,
        "star_lobes": 6,
        "notes": "Ancients Valley Vault-Thrall panoply: hexagonal vault-polymer alloy cuirass + Ancient-gold gorget, zero-clip 4-lame full-dome pauldrons & sealed galea visor + *rigid opal control seal.",
    },
    {
        "id": "cl_relic_bronze_regalia",
        "group": "6C_ancients_valley",
        "label": "Cyber-Lich Relic-Bronze Regalia",
        "kind": "parametric",
        "preset": "robe",
        "cloth_mat": "cl_lich_velvet",
        "sash_mat": "cl_phylactery_gold",
        "collar_mat": "cl_relic_bronze",
        "medallion_mat": "cl_phylactery_gold",
        "scroll_mat": "cl_relic_bronze",
        "satchel_mat": "qb_elastomer",
        "pauldron_mat": "cl_relic_bronze",
        "pauldron_lames": 3,
        "star_flute": 0.22,
        "star_lobes": 12,
        "notes": "Ancients Valley Cyber-Lich sovereign regalia: cut-velvet burial mantle + verdigris relic-bronze 3-lame shoulder guards & standing collar + *rigid 12-ray gold phylactery core & data reliquary.",
    },
    # 6D
    {
        "id": "xp_void_obsidian_herald",
        "group": "6D_extraplanar",
        "label": "Extraplanar Void-Obsidian Herald",
        "kind": "parametric",
        "preset": "robe",
        "cloth_mat": "xp_void_silk",
        "sash_mat": "xp_prismatic_sash",
        "collar_mat": "xp_prismatic_sash",
        "medallion_mat": "xp_titanium_trim",
        "scroll_mat": "xp_titanium_trim",
        "satchel_mat": "xp_obsidian_plate",
        "star_flute": 0.24,
        "star_lobes": 10,
        "geodesic_cfg": {
            "filename": "xp_void_sigil_1024.png",
            "col_primary": (76.0, 214.0, 232.0),
            "col_accent": (212.0, 118.0, 244.0),
            "decals": [
                {"anchor": (0.395, 1.245, 0.020), "radius": 0.115, "motif": "sun_spiral"},
                {"anchor": (-0.395, 1.245, 0.020), "radius": 0.115, "motif": "sun_spiral"},
            ],
        },
        "notes": "Extraplanar Void Herald: dark spider-silk void mantle + iridescent ammolite-shell sash & standing collar + *rigid mirrored titanium planar sigil & 1024px geodesic cyan-violet ward rings.",
    },
    {
        "id": "xp_prismatic_sentinel_plate",
        "group": "6D_extraplanar",
        "label": "Extraplanar Prismatic Sentinel",
        "kind": "forged",
        "breech_mat": "xp_void_silk",
        "kilt_mat": "xp_prismatic_sash",
        "plate_mat": "xp_obsidian_plate",
        "trim_mat": "xp_titanium_trim",
        "lames": 4,
        "helm_mode": "galea",
        "rigid_medallion_mat": "xp_prismatic_sash",
        "star_flute": 0.20,
        "star_lobes": 8,
        "notes": "Extraplanar Sentinel carapace: faceted obsidian cuirass + chrome-titanium gorget, full-dome 4-lame pauldrons & crested helm over iridescent ammolite-shell war-kilt & *rigid planar prism core.",
    },
]


def main() -> None:
    mats = build_wave_6_materials()
    runner.run_wave_build(6, "Wave 6: Therian, 4-Arm Body-Mod, Ancients Valley & Extraplanar", OUT_DIR, GEN_NAME, mats, GROUPS, SPECS)


if __name__ == "__main__":
    main()
