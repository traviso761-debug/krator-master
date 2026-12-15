#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/build_outfit_wave_4.py

Wave 4 Production Outfit Quality Pass Builder — Arch, Maritime, Riverine & Steppe/Nomad.
Builds 10 canonical M+F outfits (20 verified 1K PBR GLBs) across 5 cultural groups:
  4A — Upper/Lower Ria & Shore-Kin (ZERO nephrite, ZERO red cypress enforced!)
  4B — Hookfleet & Kulanewa (Brass-Tide Brigandine, Reef-Shell Spearman + 1024px geodesic)
  4C — Ring Sea Islanders & Mariners (Kautoa Sumba Ikat + geodesic, Mariner Oilskin)
  4D — Beast Riders & Painted Men (Sleeveless + 1024px geodesic warpaint)
  4E — Steppe & Desert Nomads (Scyvoi Felt-Deel, Zeijani Bronze-Scale [ZERO ferrous iron/steel!])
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

OUT_DIR = wk.REPO_ROOT / "godot" / "data" / "characters" / "outfit_wave_4"
GEN_NAME = "build_outfit_wave_4.py"


def build_wave_4_materials() -> dict[str, PBRMatSpec]:
    mats = {
        # 4A Ria & Shore-Kin (strictly zero nephrite / zero red cypress on Shore-Kin!)
        "ria_lacquer_silk": PBRMatSpec("ria_lacquer_silk", "cloth.silk.shot", tint=(0.64, 0.14, 0.14), keep=0.34, rough_bias=-0.04, metallic=0.06, tile_m=0.28),
        "ria_gold_sash": PBRMatSpec("ria_gold_sash", "cloth.silk.golden_cable", tint=(0.90, 0.70, 0.24), keep=0.36, rough_bias=-0.04, metallic=0.26, tile_m=0.24),
        "ria_bronze_badge": PBRMatSpec("ria_bronze_badge", "metal.bronze.cast", tint=(0.82, 0.60, 0.28), keep=0.40, rough_bias=-0.10, metallic=0.92, tile_m=0.24),
        "sk_catechu_canvas": PBRMatSpec("sk_catechu_canvas", "cloth.canvas.oiled", tint=(0.44, 0.24, 0.16), keep=0.36, rough_bias=0.06, metallic=0.0, tile_m=0.30),
        "sk_brucite_sash": PBRMatSpec("sk_brucite_sash", "cloth.cotton.coarse", tint=(0.82, 0.84, 0.78), keep=0.46, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "sk_paktong_badge": PBRMatSpec("sk_paktong_badge", "metal.paktong.brushed", tint=(0.82, 0.86, 0.88), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.24),
        "sk_verdigris_tube": PBRMatSpec("sk_verdigris_tube", "metal.bronze.verdigris", tint=(0.34, 0.66, 0.56), keep=0.40, rough_bias=-0.06, metallic=0.86, tile_m=0.24),
        "sk_sharkskin_pouch": PBRMatSpec("sk_sharkskin_pouch", "leather.buckskin", tint=(0.34, 0.36, 0.38), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.32),

        # 4B Hookfleet & Kulanewa
        "hf_brass_plate": PBRMatSpec("hf_brass_plate", "metal.brass.burnished", tint=(0.84, 0.62, 0.24), keep=0.40, rough_bias=-0.10, metallic=0.92, tile_m=0.26),
        "hf_navy_sail": PBRMatSpec("hf_navy_sail", "cloth.canvas.sail", tint=(0.16, 0.22, 0.34), keep=0.34, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "hf_tar_leather": PBRMatSpec("hf_tar_leather", "leather.cuir_bouilli", tint=(0.24, 0.16, 0.12), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.34),
        "kul_nacre_plate": PBRMatSpec("kul_nacre_plate", "shell.nacre", tint=(0.82, 0.86, 0.84), keep=0.42, rough_bias=-0.16, metallic=0.18, tile_m=0.24),
        "kul_coral_trim": PBRMatSpec("kul_coral_trim", "metal.copper.mantra", tint=(0.86, 0.42, 0.24), keep=0.22, rough_bias=-0.10, metallic=0.90, tile_m=0.24),
        "kul_tapa_kilt": PBRMatSpec("kul_tapa_kilt", "cloth.bark.tapa", tint=(0.66, 0.52, 0.36), keep=0.44, rough_bias=0.10, metallic=0.0, tile_m=0.30),
        "kul_sea_cloth": PBRMatSpec("kul_sea_cloth", "cloth.ramie.stepped", tint=(0.16, 0.44, 0.46), keep=0.36, rough_bias=0.06, metallic=0.0, tile_m=0.28),

        # 4C Ring Sea Islanders & Mariners
        "isl_sumba_ikat": PBRMatSpec("isl_sumba_ikat", "cloth.brocade.damask", tint=(0.56, 0.18, 0.14), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.28),
        "isl_indigo_sash": PBRMatSpec("isl_indigo_sash", "cloth.bazin.damask", tint=(0.12, 0.20, 0.42), keep=0.32, rough_bias=0.05, metallic=0.0, tile_m=0.28),
        "rs_oilskin_ochre": PBRMatSpec("rs_oilskin_ochre", "cloth.canvas.oiled", tint=(0.66, 0.48, 0.18), keep=0.38, rough_bias=0.02, metallic=0.0, tile_m=0.32),
        "rs_rope_sash": PBRMatSpec("rs_rope_sash", "fibre.rope.twist", tint=(0.72, 0.62, 0.44), keep=0.44, rough_bias=0.12, metallic=0.0, tile_m=0.28),

        # 4D Beast Riders & Painted Men
        "br_raptor_hide": PBRMatSpec("br_raptor_hide", "leather.chitin.carapace", tint=(0.44, 0.28, 0.18), keep=0.36, rough_bias=0.06, metallic=0.0, tile_m=0.30),
        "br_bone_buckle": PBRMatSpec("br_bone_buckle", "bone.horn", tint=(0.84, 0.78, 0.64), keep=0.46, rough_bias=0.04, metallic=0.0, tile_m=0.26),
        "pm_rawhide_tunic": PBRMatSpec("pm_rawhide_tunic", "leather.buckskin", tint=(0.62, 0.44, 0.26), keep=0.40, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "pm_cobalt_sash": PBRMatSpec("pm_cobalt_sash", "cloth.wool", tint=(0.14, 0.34, 0.68), keep=0.34, rough_bias=0.08, metallic=0.0, tile_m=0.28),
        "pm_opal_charm": PBRMatSpec("pm_opal_charm", "inlay.opal", tint=(0.20, 0.68, 0.86), keep=0.36, rough_bias=-0.16, metallic=0.20, tile_m=0.22),

        # 4E Steppe & Desert Nomads (Zeijani strictly zero ferrous iron/steel!)
        "sc_steppe_felt": PBRMatSpec("sc_steppe_felt", "cloth.felt", tint=(0.52, 0.42, 0.30), keep=0.42, rough_bias=0.10, metallic=0.0, tile_m=0.30),
        "sc_madder_sash": PBRMatSpec("sc_madder_sash", "cloth.wool.fulled", tint=(0.62, 0.16, 0.14), keep=0.34, rough_bias=0.08, metallic=0.0, tile_m=0.28),
        "sc_yak_collar": PBRMatSpec("sc_yak_collar", "fur.yak", tint=(0.28, 0.22, 0.18), keep=0.38, rough_bias=0.12, metallic=0.0, tile_m=0.30),
        "zj_bronze_scale": PBRMatSpec("zj_bronze_scale", "metal.bronze.cast", tint=(0.80, 0.58, 0.26), keep=0.40, rough_bias=-0.10, metallic=0.92, tile_m=0.26),
        "zj_gilt_trim": PBRMatSpec("zj_gilt_trim", "metal.gold", tint=(0.94, 0.76, 0.26), keep=0.40, rough_bias=-0.14, metallic=0.95, tile_m=0.24),
        "zj_desert_linen": PBRMatSpec("zj_desert_linen", "cloth.cotton.coarse", tint=(0.82, 0.74, 0.58), keep=0.46, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "zj_camel_hide": PBRMatSpec("zj_camel_hide", "leather.buckskin", tint=(0.50, 0.34, 0.20), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.32),
    }
    wk.assert_material_library_hydrated(mats)
    return mats


GROUPS = [
    {"id": "4A_ria_shorekin", "label": "4A Ria/Shore-Kin", "title": "4A — Upper/Lower Ria & Shore-Kin"},
    {"id": "4B_hookfleet_kula", "label": "4B Hookfleet/Kulanewa", "title": "4B — Hookfleet & Kulanewa"},
    {"id": "4C_islanders", "label": "4C Ring Sea", "title": "4C — Ring Sea Islanders & Mariners"},
    {"id": "4D_beastriders_painted", "label": "4D Riders/Painted", "title": "4D — Beast Riders & Painted Men (Geodesic Warpaint)"},
    {"id": "4E_nomads", "label": "4E Steppe/Zeijani", "title": "4E — Steppe & Desert Nomads (Scyvoi & Zeijani)"},
]

SPECS = [
    # 4A
    {
        "id": "ria_upper_lacquer_robe",
        "group": "4A_ria_shorekin",
        "label": "Upper Ria Lacquer-Silk Court Robe",
        "kind": "parametric",
        "preset": "robe",
        "cloth_mat": "ria_lacquer_silk",
        "sash_mat": "ria_gold_sash",
        "collar_mat": "ria_gold_sash",
        "medallion_mat": "ria_bronze_badge",
        "scroll_mat": "ria_bronze_badge",
        "satchel_mat": "hf_tar_leather",
        "star_flute": 0.14,
        "star_lobes": 8,
        "save_morph_delta": True,
        "notes": "Upper Ria river-dynasty court robe: crimson shot-silk PBD drape + flush golden-cable sash & tight standing collar + *rigid cast-bronze crest, dispatch cylinder & lacquered leather pouch.",
    },
    {
        "id": "sk_brucite_harbour_coat",
        "group": "4A_ria_shorekin",
        "label": "Shore-Kin Catechu & Paktong Coat",
        "kind": "parametric",
        "preset": "coat",
        "cloth_mat": "sk_catechu_canvas",
        "sash_mat": "sk_brucite_sash",
        "collar_mat": "sk_brucite_sash",
        "medallion_mat": "sk_paktong_badge",
        "scroll_mat": "sk_verdigris_tube",
        "satchel_mat": "sk_sharkskin_pouch",
        "taboo_profile": "shore_kin",
        "star_flute": 0.10,
        "star_lobes": 6,
        "notes": "SHORE-KIN TABOO VERIFIED (zero nephrite, zero red cypress): catechu-dyed harbour oilcloth coat + shell-limewash sash & collar + *rigid paktong ancestor medallion, verdigris gauge tube & sharkskin pouch.",
    },
    # 4B
    {
        "id": "hf_brass_tide_brigandine",
        "group": "4B_hookfleet_kula",
        "label": "Hookfleet Brass-Tide Captain",
        "kind": "forged",
        "breech_mat": "hf_navy_sail",
        "kilt_mat": "hf_tar_leather",
        "plate_mat": "hf_brass_plate",
        "trim_mat": "sk_verdigris_tube",
        "lames": 3,
        "helm_mode": "desert_cap",
        "rigid_medallion_mat": "sk_paktong_badge",
        "star_flute": 0.16,
        "star_lobes": 8,
        "notes": "Hookfleet sea-captain panoply: salt-resistant burnished brass cuirass + verdigris bronze gorget & 3-lame full-dome pauldrons + marine brow cap over navy sailcloth breeches.",
    },
    {
        "id": "kul_reef_shell_spearman",
        "group": "4B_hookfleet_kula",
        "label": "Kulanewa Reef-Shell Spearman",
        "kind": "forged",
        "breech_mat": "kul_sea_cloth",
        "kilt_mat": "kul_tapa_kilt",
        "plate_mat": "kul_nacre_plate",
        "trim_mat": "kul_coral_trim",
        "include_pauldrons": False,
        "helm_mode": "brow_crown",
        "rigid_medallion_mat": "kul_coral_trim",
        "geodesic_cfg": {
            "filename": "kul_reef_warpaint_1024.png",
            "col_primary": (26.0, 168.0, 174.0),
            "col_accent": (235.0, 224.0, 198.0),
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
            ],
        },
        "notes": "Kulanewa reef warrior: iridescent nacre-shell breastplate + copper-coral gorget & brow crown + open deltoids showing 1024px geodesic sea-teal warpaint over tapa barkcloth war-kilt.",
    },
    # 4C
    {
        "id": "isl_kautoa_sumba_ikat",
        "group": "4C_islanders",
        "label": "Ring Sea Kautoa Sumba Ikat Tunic",
        "kind": "parametric",
        "preset": "doublet",
        "cloth_mat": "isl_sumba_ikat",
        "sash_mat": "isl_indigo_sash",
        "collar_mat": "isl_indigo_sash",
        "medallion_mat": "kul_nacre_plate",
        "scroll_mat": "br_bone_buckle",
        "satchel_mat": "kul_tapa_kilt",
        "geodesic_cfg": {
            "filename": "isl_sumba_tattoo_1024.png",
            "col_primary": (28.0, 44.0, 88.0),
            "col_accent": (184.0, 56.0, 42.0),
            "decals": [
                {"anchor": (0.395, 1.245, 0.020), "radius": 0.115, "motif": "war_bands"},
                {"anchor": (-0.395, 1.245, 0.020), "radius": 0.115, "motif": "war_bands"},
            ],
        },
        "notes": "Ring Sea Kautoa ceremonial Sumba-ikat madder damask tunic + indigo bazin waist wrap & collar + *rigid mother-of-pearl pectoral, bone tally & tapa pouch + 1024px geodesic forearm bands.",
    },
    {
        "id": "rs_mariner_oilskin_coat",
        "group": "4C_islanders",
        "label": "Ring Sea Mariner Oilskin Coat",
        "kind": "parametric",
        "preset": "coat",
        "cloth_mat": "rs_oilskin_ochre",
        "sash_mat": "rs_rope_sash",
        "collar_mat": "hf_navy_sail",
        "medallion_mat": "hf_brass_plate",
        "scroll_mat": "hf_brass_plate",
        "satchel_mat": "hf_tar_leather",
        "notes": "Ring Sea open-water mariner coat: waterproof ochre oiled-canvas deck coat + twisted hemp rope sash + navy sailcloth storm collar + *rigid brass mariner's buckle & spyglass case.",
    },
    # 4D
    {
        "id": "br_raptor_hide_harness",
        "group": "4D_beastriders_painted",
        "label": "Beast Rider Raptor-Hide Harness",
        "kind": "parametric",
        "preset": "sleeveless",
        "sleeveless": True,
        "cloth_mat": "br_raptor_hide",
        "sash_mat": "hf_tar_leather",
        "collar_mat": "sc_yak_collar",
        "medallion_mat": "br_bone_buckle",
        "scroll_mat": "br_bone_buckle",
        "satchel_mat": "pm_rawhide_tunic",
        "geodesic_cfg": {
            "filename": "br_raptor_warpaint_1024.png",
            "col_primary": (196.0, 62.0, 28.0),
            "col_accent": (236.0, 212.0, 152.0),
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
            ],
        },
        "notes": "Beast Rider mount-handler harness: sleeveless raptor-scale hide jerkin exposing bare shoulders for 1024px 4x-RGSS geodesic terracotta & bone warpaint + yak-fur collar & carved horn clasp.",
    },
    {
        "id": "pm_ochre_cobalt_wartunic",
        "group": "4D_beastriders_painted",
        "label": "Painted Men Ochre & Cobalt War-Tunic",
        "kind": "parametric",
        "preset": "sleeveless",
        "sleeveless": True,
        "cloth_mat": "pm_rawhide_tunic",
        "sash_mat": "pm_cobalt_sash",
        "collar_mat": "pm_cobalt_sash",
        "medallion_mat": "pm_opal_charm",
        "scroll_mat": "br_bone_buckle",
        "satchel_mat": "br_raptor_hide",
        "geodesic_cfg": {
            "filename": "pm_cobalt_warpaint_1024.png",
            "col_primary": (34.0, 102.0, 214.0),
            "col_accent": (232.0, 174.0, 44.0),
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.138, "motif": "sun_spiral"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.138, "motif": "sun_spiral"},
            ],
        },
        "notes": "Painted Men ritual warrior: sleeveless buckskin war-tunic with high-contrast 1024px 4x-RGSS geodesic cobalt-blue & golden-ochre deltoid spiral rings + cobalt wool sash & *rigid opal talisman.",
    },
    # 4E
    {
        "id": "sc_felt_deel_horseman",
        "group": "4E_nomads",
        "label": "Scyvoi Steppe Felt-Deel Coat",
        "kind": "parametric",
        "preset": "robe",
        "cloth_mat": "sc_steppe_felt",
        "sash_mat": "sc_madder_sash",
        "collar_mat": "sc_yak_collar",
        "medallion_mat": "ria_bronze_badge",
        "scroll_mat": "br_bone_buckle",
        "satchel_mat": "zj_camel_hide",
        "star_flute": 0.12,
        "star_lobes": 6,
        "notes": "Scyvoi steppe nomad horseman: heavy windproof felted wool deel robe + yak-fur standing collar + flush madder-red wool sash + *rigid cast-bronze steppe sun-clasp & camel-hide riding pouch.",
    },
    {
        "id": "zj_bronze_scale_nomad",
        "group": "4E_nomads",
        "label": "Zeijani Bronze-Scale Rider (0 Iron)",
        "kind": "forged",
        "breech_mat": "zj_desert_linen",
        "kilt_mat": "zj_camel_hide",
        "plate_mat": "zj_bronze_scale",
        "trim_mat": "zj_gilt_trim",
        "lames": 3,
        "helm_mode": "desert_cap",
        "rigid_medallion_mat": "zj_gilt_trim",
        "taboo_profile": "zeijani",
        "star_flute": 0.16,
        "star_lobes": 8,
        "notes": "ZEIJANI TABOO VERIFIED (0% ferrous iron/steel): pure cast-bronze & gilt-gold lamellar cuirass, 3-lame bronze pauldrons, and desert brow cap over coarse desert linen & camel-hide riding kilt.",
    },
]


def main() -> None:
    mats = build_wave_4_materials()
    runner.run_wave_build(4, "Wave 4: Arch, Maritime, Riverine & Steppe/Nomad", OUT_DIR, GEN_NAME, mats, GROUPS, SPECS)


if __name__ == "__main__":
    main()
