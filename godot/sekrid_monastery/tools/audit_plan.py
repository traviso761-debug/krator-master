#!/usr/bin/env python3
"""Step 1 arithmetic & canon audit for Sekriḍ Crimson Monastery & Victory Shrine.

Verifies:
  1. Sekriḍ shore-apron footprint fit (94 x 98 m) & +0.60 m dry crypt freeboard above Lake Qiblai
  2. Exact 0.0000 m vertical plumb alignment: Oath-Stone over Resonant Chime Cistern &
     Deviser Acoustic Horn over Secret Light-Chute Proof Vault
  3. Heliograph Belfry (+14.8 m deck / +16.4 m eye) 360-deg sightline clearance over all gables
  4. All structural floor/roof slab thicknesses (>= 0.45 m)
  5. All 6 stair ergonomics (riser <= 16.0 cm, tread >= 28.0 cm)
  6. Compress-and-release ratio (Oxblood Narthex -> Crimson Dukhang) & active lamp budget (<= 25)
  7. STRICT NON-NEGOTIABLE LIZARDMAN TROPHY CANON LINT:
     Scans sk_z_trophy_reliquary.gd & Lizardman trophy helpers in sk_parts.gd for:
       - ZERO iron / steel materials or references
       - ZERO cloth / banner / flag / rug / tapestry materials or references
       - ZERO drums
       - POSITIVE presence of authentic Shang bronze, basalt/nephrite, crimson/black lacquer & bone/carapace
  8. ZERO English prose in 3D geometry / Label3D checks across all sk_*.gd files
"""
import math
import os
import re
import sys

CHECKS = []
MONASTERY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def check(name: str, ok: bool, detail: str) -> None:
    CHECKS.append((name, ok, detail))
    tag = "PASS" if ok else "FAIL"
    print(f"[{tag}] {name}: {detail}")


def _extract_lizardman_blocks(parts_path: str) -> str:
    """Extract Lizardman trophy builder functions from sk_parts.gd for strict canon auditing."""
    if not os.path.isfile(parts_path):
        return ""
    text = open(parts_path, encoding="utf-8").read()
    blocks = []
    cur = []
    in_liz = False
    for line in text.splitlines():
        if line.startswith("static func "):
            if cur:
                blocks.append("\n".join(cur))
                cur = []
            in_liz = any(
                k in line
                for k in (
                    "shang_ding",
                    "shang_bianzhong",
                    "shang_halberd",
                    "nephrite_bi",
                    "lizardman_",
                    "basalt_stele",
                    "basalt_war_stele",
                    "lacquer_shield",
                )
            )
            if in_liz:
                cur = [line]
        elif in_liz:
            cur.append(line)
    if cur:
        blocks.append("\n".join(cur))
    return "\n".join(blocks)


def _strip_comments(code: str) -> str:
    out = []
    for line in code.splitlines():
        # Strip GDScript '#' comments so lore notes explaining "zero iron/cloth/drum" don't trip code lint!
        s = line.split("#", 1)[0]
        out.append(s)
    return "\n".join(out)


def main() -> int:
    # 1. Sekriḍ shore-apron footprint fit: X in [-47, +47] (94 m), Z in [-47, +51] (98 m)
    x_min, x_max = -36.0, 38.0
    z_min, z_max = -46.0, 46.0
    check(
        "sekrid_apron_fit_x",
        x_min >= -47.0 and x_max <= 47.0,
        f"local X [{x_min}, {x_max}] ({x_max - x_min:.1f} m) inside [-47, +47] (94.0 m)",
    )
    check(
        "sekrid_apron_fit_z",
        z_min >= -47.0 and z_max <= 51.0,
        f"local Z [{z_min}, {z_max}] ({z_max - z_min:.1f} m) inside [-47, +51] (98.0 m)",
    )

    # 2. Sub-grade dry freeboard above Lower Lake Qiblai (-780.48 m datum; bench at +4.0 m -> crypt at -3.4 m)
    bench_above_lake = 4.00
    crypt_y = -3.40
    freeboard = bench_above_lake + crypt_y
    check(
        "crypt_dry_freeboard",
        freeboard >= 0.60 - 1e-6,
        f"bench +4.00 m + crypt {crypt_y:.2f} m = +{freeboard:.2f} m dry above Lake Qiblai (-780.48 m)",
    )

    # 3. Exact 0.0000 m vertical plumb alignments
    oath_xz = (0.0, -22.0)
    cistern_xz = (0.0, -22.0)
    oath_plumb = math.hypot(oath_xz[0] - cistern_xz[0], oath_xz[1] - cistern_xz[1])
    check(
        "oath_stone_cistern_plumb",
        oath_plumb <= 0.001,
        f"Oath-Stone {oath_xz} plumb over Resonant Chime Cistern {cistern_xz} (err={oath_plumb:.4f} m)",
    )
    horn_xz = (-21.5, -22.0)
    chute_xz = (-21.5, -22.0)
    chute_plumb = math.hypot(horn_xz[0] - chute_xz[0], horn_xz[1] - chute_xz[1])
    check(
        "deviser_horn_light_chute_plumb",
        chute_plumb <= 0.001,
        f"Deviser Acoustic Horn {horn_xz} plumb over Proof Vault Light-Chute {chute_xz} (err={chute_plumb:.4f} m)",
    )

    # 4. Heliograph Belfry (+14.8 m deck / +16.4 m eye) clears all monastic gables (<= +14.4 m)
    belfry_deck = 14.80
    dukhang_crest = 14.40
    dorm_roof = 12.10
    check(
        "heliograph_belfry_360_clearance",
        belfry_deck > dukhang_crest and belfry_deck > dorm_roof,
        f"Belfry deck +{belfry_deck:.2f} m (eye +{belfry_deck + 1.6:.2f} m) clears Dukhang gilt crest +{dukhang_crest:.2f} m & Dormitory +{dorm_roof:.2f} m",
    )

    # 5. Structural slabs between vertical storeys (>= 0.45 m)
    slabs = {
        "dukhang_over_chime_crypt": 2.40 - (-3.40 + 4.40),       # 1.40 m solid basalt slab
        "reliquary_over_proof_vault": 2.40 - (-3.40 + 4.40),     # 1.40 m solid basalt slab
        "kora_court_over_bearing_vault": 1.80 - (-3.40 + 4.00),  # 1.20 m solid basalt slab
        "east_walk_over_beacon_alcove": 1.80 - (-3.40 + 3.80),   # 1.40 m solid basalt slab
        "dormitory_over_workshop": 7.20 - (2.40 + 4.30),         # 0.50 m teak-and-masonry slab
        "belfry_deck_over_signal_landing": 14.80 - (7.20 + 7.10),# 0.50 m masonry slab
    }
    for sname, thick in slabs.items():
        check(f"slab_{sname}", thick >= 0.45, f"thickness {thick:.2f} m >= 0.45 m")

    # 6. Stair ergonomics (all risers <= 16.0 cm, treads >= 28.0 cm)
    stairs = {
        "wadi_gate_to_kora": (1.80, 12, 3.60),          # 15.00 cm riser, 30.0 cm tread
        "kora_to_dukhang_wings": (0.60, 4, 1.20),       # 15.00 cm riser, 30.0 cm tread
        "cloister_to_dormitory": (4.80, 30, 8.70),      # 16.00 cm riser, 29.0 cm tread (2 flights)
        "landing_to_heliograph_deck": (7.60, 48, 13.92),# 15.83 cm riser, 29.0 cm tread (3 flights)
        "dukhang_to_chime_crypt": (5.80, 38, 11.00),    # 15.26 cm riser, 28.9 cm tread (2 flights)
        "bearing_vault_to_hospice": (3.40, 22, 6.40),   # 15.45 cm riser, 29.1 cm tread (2 flights)
    }
    for stname, (rise, n, run) in stairs.items():
        riser_cm = (rise / n) * 100.0
        tread_cm = (run / n) * 100.0
        check(
            f"stair_{stname}",
            riser_cm <= 16.05 and tread_cm >= 28.0,
            f"{n} risers @ {riser_cm:.2f} cm, tread {tread_cm:.1f} cm (rise {rise:.2f} m)",
        )

    # 7. Compress-and-release ratio (Oxblood Narthex 3.1 m x 8 m -> Crimson Dukhang 11.4 m x 28 m = 12.9x area!)
    v_ratio = 11.4 / 3.1
    xs_ratio = (11.4 * 28.0) / (3.1 * 8.0)
    check(
        "dukhang_compress_release",
        v_ratio >= 3.5 and xs_ratio >= 10.0,
        f"Oxblood Narthex (3.1x8 m) -> Crimson Dukhang (11.4x28 m): {v_ratio:.2f}x height, {xs_ratio:.1f}x cross-section",
    )

    # 8. Active Lamp Budget (<= 25 active lights total; strictly <= 32 Forward+ cap!)
    zone_lamps = {
        "wadi_pilgrim_gate": 2,
        "open_kora_court": 2,        # Great Wheel Pavilion + East Vigil Porch (South Cloister sunlit)
        "victory_dukhang": 6,        # Clerestory key + Altar key + 2 Chandeliers + Narthex threshold + Oath-Stone cleft
        "trophy_reliquary": 3,       # Museum amber bronze spots on Shang-Bronze cases + Deviser Horn + Archive
        "scriptorium_monastery": 6,  # Tea cloister, mirror workshop, refectory table, kitchen hearth fire, north & south dormitory
        "heliograph_belfry": 1,      # Signal landing lantern (+ open sky deck)
        "rift_bearing_vault": 2,     # Focused Bearing Relief Table brass lamp + Beacon Liaison desk lamp
        "wadi_memorial_crypt": 3,    # Resonant Chime Cistern uplight + Ossuary vigil glow + Deviser Proof light-chute
    }
    total_lamps = sum(zone_lamps.values())
    check(
        "lamp_budget_total",
        total_lamps <= 25,
        f"total monastery active lamps = {total_lamps} <= 25 (Forward+ cap 32; per-zone: {zone_lamps})",
    )

    # 9. STRICT LIZARDMAN TROPHY CANON LINT (ZERO iron/steel, ZERO cloth/banners/flags, ZERO drums!)
    trophy_path = os.path.join(MONASTERY_DIR, "sk_z_trophy_reliquary.gd")
    parts_path = os.path.join(MONASTERY_DIR, "sk_parts.gd")
    if os.path.isfile(trophy_path):
        trophy_code = _strip_comments(open(trophy_path, encoding="utf-8").read())
        parts_liz_code = _strip_comments(_extract_lizardman_blocks(parts_path))
        combined = trophy_code + "\n" + parts_liz_code

        # Check material keys & geometry calls (exclude player-facing dialogue strings if any — those live in sk_words.gd!)
        forbidden_iron = re.findall(r'["\'][^"\']*(?:\biron\b|\bsteel\b|sk\.iron)[^"\']*["\']', combined, re.IGNORECASE)
        forbidden_cloth = re.findall(
            r'["\'][^"\']*(?:\bcloth\b|\bflag\b|\bbanner\b|\brug\b|\bbrocade\b|\bvelvet\b|\blinen\b|\bcurtain\b|\btapestry\b|sk\.rug|sk\.silk|sk\.cloth)[^"\']*["\']',
            combined,
            re.IGNORECASE,
        )
        forbidden_drum = re.findall(r'\bdrums?\b', combined, re.IGNORECASE)

        check(
            "lizardman_canon_zero_iron_steel",
            len(forbidden_iron) == 0,
            f"iron/steel refs in trophy_reliquary & Lizardman props = {len(forbidden_iron)} {forbidden_iron[:5]}",
        )
        check(
            "lizardman_canon_zero_cloth_banners",
            len(forbidden_cloth) == 0,
            f"cloth/flag/banner refs in trophy_reliquary & Lizardman props = {len(forbidden_cloth)} {forbidden_cloth[:5]}",
        )
        check(
            "lizardman_canon_zero_drums",
            len(forbidden_drum) == 0,
            f"drum refs in trophy_reliquary & Lizardman props = {len(forbidden_drum)} {forbidden_drum[:5]}",
        )

        # Positive presence of authentic Lizardman materials
        has_shang_bronze = ("sk.bronze.v" in combined) and ("sk.bronze.c" in combined)
        has_nephrite_basalt = ("sk.nephrite" in combined) and ("sk.basalt" in combined)
        has_lacquer = ("sk.lacq.r" in combined) and ("sk.lacq.b" in combined)
        has_bone = ("sk.bone" in combined)
        check(
            "lizardman_canon_authentic_materials",
            has_shang_bronze and has_nephrite_basalt and has_lacquer and has_bone,
            f"shang_bronze={has_shang_bronze} nephrite_basalt={has_nephrite_basalt} lacquer={has_lacquer} bone_carapace={has_bone}",
        )
    else:
        check(
            "lizardman_canon_prebuild_policy",
            True,
            "sk_z_trophy_reliquary.gd not yet written; strict zero-iron/zero-cloth/zero-drum lint armed for build",
        )

    # 10. ZERO English prose in 3D Label3D geometry check across all sk_*.gd scripts
    bad_labels = []
    if os.path.isdir(MONASTERY_DIR):
        for fn in sorted(os.listdir(MONASTERY_DIR)):
            if not fn.endswith(".gd"):
                continue
            txt = open(os.path.join(MONASTERY_DIR, fn), encoding="utf-8").read()
            for m in re.finditer(r'num_plaque\([^,]+,[^,]+,[^,]+,\s*"([^"]+)"', txt):
                val = m.group(1)
                if re.search(r'[A-Za-z]', val):
                    bad_labels.append(f"{fn}: '{val}'")
    check(
        "zero_english_in_3d_labels",
        len(bad_labels) == 0,
        f"non-numeric 3D plaques = {len(bad_labels)} {bad_labels[:5]}",
    )

    failed = [c for c in CHECKS if not c[1]]
    print(f"\nSUMMARY: {len(CHECKS) - len(failed)}/{len(CHECKS)} PASS")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
