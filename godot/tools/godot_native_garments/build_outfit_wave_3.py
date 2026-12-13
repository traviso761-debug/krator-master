#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/build_outfit_wave_3.py

Wave 3 Production Outfit Quality Pass Builder — Heavy Plate, Arcology & State Military.
Builds 8 canonical M+F outfits (16 verified 1K PBR GLBs) across 4 cultural groups:
  3A — Voth Empire & SW Arcologies (Damascus Panoply, SW Arcology Technocrat Mantle)
  3B — Eternian State & Order of Battle (Primarch Hex-Plate, OOB Banner-Guard Coat)
  3C — Hayrant (Basalt & Copper Warden Plate, Terrace Scribe Tunic)
  3D — Iron Republic, Kuruneva & True Heir Bodyguards (Kuruneva Cuirassier, True Heir Ceremonial Plate)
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

OUT_DIR = wk.REPO_ROOT / "godot" / "data" / "characters" / "outfit_wave_3"
GEN_NAME = "build_outfit_wave_3.py"


def build_wave_3_materials() -> dict[str, PBRMatSpec]:
    mats = {
        # 3A Voth & SW Arcologies
        "voth_damascus": PBRMatSpec("voth_damascus", "metal.damascus.forged", tint=(0.74, 0.77, 0.82), keep=0.38, rough_bias=-0.12, metallic=0.95, tile_m=0.26),
        "voth_bronze_gilt": PBRMatSpec("voth_bronze_gilt", "metal.bronze.clockwork", tint=(0.88, 0.68, 0.28), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.24),
        "voth_crimson_wool": PBRMatSpec("voth_crimson_wool", "cloth.wool.fulled", tint=(0.56, 0.14, 0.14), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.30),
        "voth_kilt_leather": PBRMatSpec("voth_kilt_leather", "leather.cuir_bouilli", tint=(0.28, 0.16, 0.11), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.34),
        "sw_arcology_slate": PBRMatSpec("sw_arcology_slate", "cloth.weave.twill", tint=(0.24, 0.28, 0.34), keep=0.36, rough_bias=0.05, metallic=0.0, tile_m=0.28),
        "sw_copper_cable": PBRMatSpec("sw_copper_cable", "cloth.silk.golden_cable", tint=(0.84, 0.56, 0.22), keep=0.36, rough_bias=-0.04, metallic=0.25, tile_m=0.24),
        "sw_titanium": PBRMatSpec("sw_titanium", "metal.titanium", tint=(0.78, 0.81, 0.86), keep=0.38, rough_bias=-0.14, metallic=0.94, tile_m=0.26),

        # 3B Eternian State & Order of Battle
        "et_hex_plate": PBRMatSpec("et_hex_plate", "armor.ancient.hex_weave", tint=(0.68, 0.74, 0.72), keep=0.38, rough_bias=-0.10, metallic=0.88, tile_m=0.24),
        "et_verdigris_trim": PBRMatSpec("et_verdigris_trim", "metal.bronze.verdigris", tint=(0.36, 0.68, 0.58), keep=0.40, rough_bias=-0.06, metallic=0.86, tile_m=0.26),
        "et_shell_linen": PBRMatSpec("et_shell_linen", "cloth.silk.slub", tint=(0.88, 0.85, 0.78), keep=0.46, rough_bias=0.04, metallic=0.0, tile_m=0.30),
        "et_indigo_kilt": PBRMatSpec("et_indigo_kilt", "cloth.bazin.damask", tint=(0.14, 0.22, 0.38), keep=0.32, rough_bias=0.05, metallic=0.0, tile_m=0.28),
        "et_paktong": PBRMatSpec("et_paktong", "metal.paktong.brushed", tint=(0.82, 0.86, 0.88), keep=0.40, rough_bias=-0.14, metallic=0.94, tile_m=0.24),
        "et_opal_seal": PBRMatSpec("et_opal_seal", "inlay.opal", tint=(0.18, 0.72, 0.78), keep=0.36, rough_bias=-0.18, metallic=0.24, tile_m=0.22),

        # 3C Hayrant
        "hay_basalt_plate": PBRMatSpec("hay_basalt_plate", "metal.steel.hammered", tint=(0.32, 0.34, 0.38), keep=0.36, rough_bias=-0.04, metallic=0.90, tile_m=0.26),
        "hay_copper_trim": PBRMatSpec("hay_copper_trim", "metal.copper.mantra", tint=(0.86, 0.44, 0.20), keep=0.22, rough_bias=-0.10, metallic=0.92, tile_m=0.24),
        "hay_terracotta_wool": PBRMatSpec("hay_terracotta_wool", "cloth.wool", tint=(0.66, 0.26, 0.16), keep=0.36, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "hay_ochre_silk": PBRMatSpec("hay_ochre_silk", "cloth.brocade.damask", tint=(0.84, 0.60, 0.22), keep=0.34, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "hay_horn_scroll": PBRMatSpec("hay_horn_scroll", "bone.horn", tint=(0.80, 0.74, 0.60), keep=0.46, rough_bias=0.04, metallic=0.0, tile_m=0.28),

        # 3D Iron Republic, Kuruneva & True Heir Bodyguards
        "rep_steel_brushed": PBRMatSpec("rep_steel_brushed", "metal.steel.brushed", tint=(0.62, 0.65, 0.70), keep=0.38, rough_bias=-0.12, metallic=0.95, tile_m=0.26),
        "rep_brass_trim": PBRMatSpec("rep_brass_trim", "metal.brass.burnished", tint=(0.90, 0.70, 0.28), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.24),
        "rep_navy_wool": PBRMatSpec("rep_navy_wool", "cloth.wool.fulled", tint=(0.14, 0.18, 0.28), keep=0.32, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "th_ancient_white": PBRMatSpec("th_ancient_white", "metal.ancient.white", tint=(0.90, 0.91, 0.94), keep=0.40, rough_bias=-0.14, metallic=0.88, tile_m=0.26),
        "th_imperial_gold": PBRMatSpec("th_imperial_gold", "metal.gold", tint=(0.96, 0.78, 0.26), keep=0.40, rough_bias=-0.14, metallic=0.96, tile_m=0.24),
        "th_royal_velvet": PBRMatSpec("th_royal_velvet", "cloth.velvet", tint=(0.48, 0.10, 0.16), keep=0.32, rough_bias=0.06, metallic=0.0, tile_m=0.28),
    }
    wk.assert_material_library_hydrated(mats)
    return mats


GROUPS = [
    {"id": "3A_voth_arcology", "label": "3A Voth/Arcology", "title": "3A — Voth Empire & SW Arcologies"},
    {"id": "3B_eternian", "label": "3B Eternian", "title": "3B — Eternian State & Order of Battle"},
    {"id": "3C_hayrant", "label": "3C Hayrant", "title": "3C — Hayrant Basalt & Terrace Wardens"},
    {"id": "3D_republic_heir", "label": "3D Republic/Heir", "title": "3D — Iron Republic, Kuruneva & True Heir"},
]

SPECS = [
    # 3A
    {
        "id": "voth_imperial_damascus_panoply",
        "group": "3A_voth_arcology",
        "label": "Voth Imperial Damascus Panoply",
        "kind": "forged",
        "breech_mat": "voth_crimson_wool",
        "kilt_mat": "voth_kilt_leather",
        "plate_mat": "voth_damascus",
        "trim_mat": "voth_bronze_gilt",
        "lames": 4,
        "helm_mode": "galea",
        "rigid_medallion_mat": "voth_bronze_gilt",
        "star_flute": 0.16,
        "star_lobes": 8,
        "notes": "Voth Empire heavy forged Damascus musculata cuirass, clockwork-bronze gorget, zero-clip full-dome 4-lame pauldrons, 6-part galea helm, and *rigid imperial sun-gear boss over crimson wool breeches.",
    },
    {
        "id": "sw_arcology_technocrat_mantle",
        "group": "3A_voth_arcology",
        "label": "SW Arcology Technocrat Mantle",
        "kind": "parametric",
        "preset": "coat",
        "cloth_mat": "sw_arcology_slate",
        "sash_mat": "sw_copper_cable",
        "collar_mat": "sw_copper_cable",
        "medallion_mat": "sw_titanium",
        "scroll_mat": "voth_bronze_gilt",
        "satchel_mat": "voth_kilt_leather",
        "pauldron_mat": "sw_titanium",
        "pauldron_lames": 3,
        "star_flute": 0.10,
        "star_lobes": 6,
        "save_morph_delta": True,
        "notes": "SW Arcology civic-military engineer coat: slate-twill PBD mantle + flush copper-cable sash & tight standing collar + snug titanium 3-lame shoulder guards + *rigid hex-seal, brass schematic tube & leather satchel.",
    },
    # 3B
    {
        "id": "et_primarch_hex_panoply",
        "group": "3B_eternian",
        "label": "Eternian Primarch Hex-Plate",
        "kind": "forged",
        "breech_mat": "et_indigo_kilt",
        "kilt_mat": "et_shell_linen",
        "plate_mat": "et_hex_plate",
        "trim_mat": "et_verdigris_trim",
        "pauldron_mat": "et_paktong",
        "lames": 4,
        "helm_mode": "galea",
        "rigid_medallion_mat": "et_opal_seal",
        "star_flute": 0.14,
        "star_lobes": 6,
        "notes": "Eternian State Primarch armor: Ancient hex-weave lamellar cuirass, verdigris bronze gorget, paktong 4-lame full-dome pauldrons, and *rigid hexagonal opal state seal over indigo damask breeches.",
    },
    {
        "id": "et_oob_banner_guard_coat",
        "group": "3B_eternian",
        "label": "Eternian Order of Battle Coat",
        "kind": "parametric",
        "preset": "robe",
        "cloth_mat": "et_shell_linen",
        "sash_mat": "et_indigo_kilt",
        "collar_mat": "et_indigo_kilt",
        "medallion_mat": "et_paktong",
        "scroll_mat": "et_verdigris_trim",
        "satchel_mat": "voth_kilt_leather",
        "pauldron_mat": "et_verdigris_trim",
        "pauldron_lames": 3,
        "star_flute": 0.12,
        "star_lobes": 6,
        "notes": "Order of Battle banner-officer long coat: shell-limewash slub-silk robe + indigo damask sash & collar + verdigris-bronze 3-lame pauldrons + *rigid paktong badge & dispatch cylinder.",
    },
    # 3C
    {
        "id": "hay_basalt_copper_warden",
        "group": "3C_hayrant",
        "label": "Hayrant Basalt & Copper Warden",
        "kind": "forged",
        "breech_mat": "hay_terracotta_wool",
        "kilt_mat": "voth_kilt_leather",
        "plate_mat": "hay_basalt_plate",
        "trim_mat": "hay_copper_trim",
        "lames": 3,
        "helm_mode": "desert_cap",
        "rigid_medallion_mat": "hay_copper_trim",
        "star_flute": 0.18,
        "star_lobes": 8,
        "notes": "Hayrant citadel guard panoply: blackened hammered-steel basalt-finish cuirass + burnished mantra-copper gorget & 3-lame pauldrons + open-faced terrace helm over terracotta wool breeches.",
    },
    {
        "id": "hay_terrace_scribe_tunic",
        "group": "3C_hayrant",
        "label": "Hayrant Terrace Scribe Tunic",
        "kind": "parametric",
        "preset": "doublet",
        "cloth_mat": "hay_terracotta_wool",
        "sash_mat": "hay_ochre_silk",
        "collar_mat": "hay_ochre_silk",
        "medallion_mat": "hay_copper_trim",
        "scroll_mat": "hay_horn_scroll",
        "satchel_mat": "voth_kilt_leather",
        "star_flute": 0.08,
        "star_lobes": 8,
        "notes": "Hayrant civic terrace scribe: terracotta wool tailored tunic + flush ochre damask sash & standing collar + *rigid copper terrace emblem, horn scroll tube & leather ledger satchel.",
    },
    # 3D
    {
        "id": "rep_kuruneva_cuirassier",
        "group": "3D_republic_heir",
        "label": "Iron Republic Kuruneva Cuirassier",
        "kind": "forged",
        "breech_mat": "rep_navy_wool",
        "kilt_mat": "voth_kilt_leather",
        "plate_mat": "rep_steel_brushed",
        "trim_mat": "rep_brass_trim",
        "lames": 4,
        "helm_mode": "galea",
        "rigid_medallion_mat": "rep_brass_trim",
        "star_flute": 0.12,
        "star_lobes": 10,
        "notes": "Iron Republic / Kuruneva heavy line cuirassier: brushed steel musculata plate + burnished brass gorget & 4-lame full-dome pauldrons + crested galea helm over navy fulled-wool breeches.",
    },
    {
        "id": "th_bodyguard_ceremonial_plate",
        "group": "3D_republic_heir",
        "label": "True Heir Bodyguard Plate",
        "kind": "forged",
        "breech_mat": "th_royal_velvet",
        "kilt_mat": "voth_kilt_leather",
        "plate_mat": "th_ancient_white",
        "trim_mat": "th_imperial_gold",
        "lames": 4,
        "helm_mode": "galea",
        "rigid_medallion_mat": "th_imperial_gold",
        "star_flute": 0.20,
        "star_lobes": 12,
        "geodesic_cfg": {
            "filename": "th_heraldry_geodesic_1024.png",
            "col_primary": (235.0, 185.0, 52.0),
            "col_accent": (165.0, 28.0, 38.0),
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
            ],
        },
        "notes": "True Heir Palace Bodyguard: gleaming Ancient-white vault-alloy cuirass + 12-ray imperial gold star medallion, zero-clip 4-lame pauldrons, 1024px geodesic heraldry, and royal crimson velvet under-breeches.",
    },
]


def main() -> None:
    mats = build_wave_3_materials()
    runner.run_wave_build(3, "Wave 3: Heavy Forged Plate, Arcology & State Military", OUT_DIR, GEN_NAME, mats, GROUPS, SPECS)


if __name__ == "__main__":
    main()
