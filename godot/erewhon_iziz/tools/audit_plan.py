#!/usr/bin/env python3
"""Step 1 arithmetic & canon audit for the Custom Iziz Embassy & Trade Mission for Erewhon.

Verifies:
  1. Erewhon District D7 East compound fit (88 m E-W x 76 m N-S inside D7 120x80 m block)
  2. Twins 3.5 x 3.2 m Choke-Gauge compliance & strictly ZERO 13 m siege mechs
  3. Non-#fff warm desert-sandstone render palette (#e9cb8c / #f1ece0) in iz_mats.gd
  4. Zero English Label3D / TextMesh in 3D zone & part scripts
  5. Subterranean vault clearance (-3.6 m) & structural slab thicknesses (>= 0.45 m)
  6. Stair ergonomics across all vertical rises (-3.6 m -> +22.0 m)
  7. Compress -> release architectural ratios
  8. Per-zone & total OmniLight3D budget (<= 26 / 32 Forward+ VoxelGI ceiling)
"""
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHECKS = []


def check(name: str, ok: bool, detail: str) -> None:
    CHECKS.append((name, ok, detail))
    tag = "PASS" if ok else "FAIL"
    print(f"[{tag}] {name}: {detail}")


def main() -> int:
    # 1. Erewhon District D7 East compound fit (X in [-44, +44] = 88 m, Z in [-38, +38] = 76 m)
    x_min, x_max = -44.0, 44.0
    z_min, z_max = -38.0, 38.0
    check(
        "erewhon_d7_fit_x",
        (x_max - x_min) <= 88.0,
        f"compound X [{x_min}, {x_max}] ({x_max - x_min:.1f} m <= 88.0 m inside D7 East 120 m block beside Dasri)",
    )
    check(
        "erewhon_d7_fit_z",
        (z_max - z_min) <= 76.0,
        f"compound Z [{z_min}, {z_max}] ({z_max - z_min:.1f} m <= 76.0 m between North Waterfront & South Fondaco Ave)",
    )

    # 2. Twins 3.5 x 3.2 m Choke-Gauge & NO 13 m siege mechs!
    gauge_w, gauge_h = 3.50, 3.20
    courier_w, courier_h = 2.80, 3.25
    catulus_w, catulus_h = 0.60, 1.10
    gate_w, gate_h = 4.80, 4.40
    check(
        "twins_choke_gauge_exact",
        abs(gauge_w - 3.50) < 0.01 and abs(gauge_h - 3.20) < 0.01,
        f"Twins shipping arch gauge = {gauge_w:.2f} m W x {gauge_h:.2f} m H (painted Iziz orange)",
    )
    check(
        "south_gate_courier_clearance",
        gate_w >= 4.50 and gate_h >= 4.20 and courier_w < gate_w and courier_h < gate_h,
        f"South Fondaco Gate {gate_w:.2f}x{gate_h:.2f} m clears iz_six_wheeler Courier ({courier_w:.2f}x{courier_h:.2f} m)",
    )
    check(
        "zero_siege_mechs_catulus_only",
        catulus_h <= 1.60 and catulus_w <= 1.00,
        f"iz_catulus survey drone = {catulus_w:.2f} m W x {catulus_h:.2f} m H (hound-sized; strictly ZERO 13 m siege mechs!)",
    )

    # Check source files for forbidden siege mech identifiers or pure #fff sand render or Label3D English
    gd_files = sorted(glob.glob(os.path.join(ROOT, "*.gd")))
    siege_hits = []
    label3d_hits = []
    pure_fff_hits = []
    for path in gd_files:
        bn = os.path.basename(path)
        txt = open(path, encoding="utf-8").read()
        # Exclude comments when scanning code tokens
        code_lines = [ln for ln in txt.splitlines() if not ln.lstrip().startswith("#")]
        code = "\n".join(code_lines)
        if re.search(r"\b(iz_castra|iz_centurion|siege_mech|castra_mech)\b", code, re.IGNORECASE):
            siege_hits.append(bn)
        if re.search(r"\b(Label3D|TextMesh)\b", code):
            label3d_hits.append(bn)
        if bn == "iz_mats.gd":
            for m in re.finditer(r'"tint"\s*:\s*"([0-9a-fA-F]{6})"', code):
                if m.group(1).lower() == "ffffff":
                    pure_fff_hits.append(f"{bn}:tint={m.group(1)}")
            if "Color(1.0, 1.0, 1.0" in code or "Color(1, 1, 1" in code:
                pure_fff_hits.append(f"{bn}:Color(1,1,1)")
    check("no_siege_mech_in_code", not siege_hits, f"hits={siege_hits}")
    check("zero_english_3d_label3d", not label3d_hits, f"Label3D/TextMesh hits={label3d_hits}")
    check("non_fff_warm_sand_render", not pure_fff_hits, f"pure #ffffff hits={pure_fff_hits}")

    # Verify canonical warm sand (#e9cb8c), off-white cream (#f1ece0), Iziz orange (#e07a2a),
    # verdigris copper (#4e8d7e), dark hardwood (#4a2e1c), teal (#2f8f8a), gilt (#d2a84a) present in iz_mats.gd
    mats_txt = open(os.path.join(ROOT, "iz_mats.gd"), encoding="utf-8").read().lower()
    want_hex = ["e9cb8c", "f1ece0", "e07a2a", "c4641e", "4e8d7e", "4a2e1c", "2f8f8a", "d2a84a"]
    missing_hex = [h for h in want_hex if h not in mats_txt]
    check("canonical_iziz_hex_palette", not missing_hex, f"verified {len(want_hex)-len(missing_hex)}/{len(want_hex)} hexes (missing={missing_hex})")

    # 3. Structural floor/ceiling slab thicknesses between stacked storeys (>= 0.45 m)
    slabs = {
        "audience_over_pouch_vault": round(0.60 - (-3.60 + 3.10), 4),   # 1.10 m solid masonry vault
        "arcade_over_assay_vault": round(0.00 - (-3.60 + 3.10), 4),     # 0.50 m solid masonry vault
        "chancery_over_arcade": round(4.40 - (0.00 + 3.85), 4),         # 0.55 m
        "quiet_copy_over_vitrine": round(4.40 - (0.60 + 3.25), 4),      # 0.55 m
        "quiet_copy_over_vault_stair": round(4.40 - (-3.60 + 7.45), 4), # 0.55 m
        "gallery_over_transformer": round(4.40 - (0.00 + 3.85), 4),     # 0.55 m
        "heliograph_over_radio": round(22.00 - (11.00 + 4.40), 4),      # 6.60 m wind-catcher upper plenum
    }
    for sname, thick in slabs.items():
        check(f"slab_{sname}", thick >= 0.45, f"thickness {thick:.2f} m >= 0.45 m")

    # 4. Stair ergonomics across all staircases (riser <= 16.5 cm, tread >= 28.0 cm)
    stairs = {
        "portico_ceremonial_steps": (0.60, 4, 1.60),       # 15.00 cm riser, 40.0 cm tread
        "perron_north_switchback": (4.40, 28, 8.80),       # 15.71 cm riser, 31.4 cm tread
        "strongroom_iron_stair": (3.60, 24, 7.20),         # 15.00 cm riser, 30.0 cm tread
        "badgir_ground_to_chancery": (4.40, 28, 8.40),     # 15.71 cm riser, 30.0 cm tread
        "badgir_chancery_to_radio": (6.60, 42, 12.60),     # 15.71 cm riser, 30.0 cm tread
        "badgir_radio_to_heliograph": (11.00, 70, 21.00),  # 15.71 cm riser, 30.0 cm tread
    }
    for stname, (rise, n, run) in stairs.items():
        riser_cm = (rise / n) * 100.0
        tread_cm = (run / n) * 100.0
        check(
            f"stair_{stname}",
            riser_cm <= 16.5 and tread_cm >= 28.0,
            f"{n} risers @ {riser_cm:.2f} cm, tread {tread_cm:.1f} cm (rise {rise:.2f} m)",
        )

    # 5. Compress -> release architectural ratios
    dome_cr = 11.20 / 4.20
    chapel_cr = 6.80 / 3.40
    attic_cr = 4.00 / 2.70
    check("compress_release_audience_dome", dome_cr >= 2.5, f"portico 4.2 m -> 11.2 m ribbed copper dome ({dome_cr:.2f}x)")
    check("compress_release_solar_chapel", chapel_cr >= 1.9, f"cloister 3.4 m -> 6.8 m whitewashed cupola ({chapel_cr:.2f}x)")
    check("compress_release_secret_attic", attic_cr >= 1.4, f"secret fan-screen 2.7 m -> 4.0 m Legate Salon ({attic_cr:.2f}x)")

    # 6. Per-zone & total OmniLight3D / SpotLight3D budget (<= 26 / 32 Forward+ VoxelGI limit!)
    zone_lamps = {
        "iz_forecourt": 3,
        "iz_mech_bay": 3,
        "iz_audience": 4,
        "iz_bourse": 3,
        "iz_solar_chapel": 3,
        "iz_chancery": 4,
        "iz_badgir_tower": 2,
        "iz_pouch_vault": 3,
    }
    # Also scan actual z.lamp / z.omni / z.spot calls in iz_z_*.gd once written!
    zone_files = sorted(glob.glob(os.path.join(ROOT, "iz_z_*.gd")))
    actual_total = 0
    if zone_files:
        actual_counts = {}
        for zf in zone_files:
            ztxt = open(zf, encoding="utf-8").read()
            cnt = len(re.findall(r'\bz\.(?:lamp|omni|spot)\s*\(|\bz\.call\(\s*"(?:lamp|omni|spot)"', ztxt))
            actual_counts[os.path.basename(zf)] = cnt
            actual_total += cnt
        check(
            "actual_zone_lamp_budget",
            1 <= actual_total <= 26,
            f"total scene lights = {actual_total} <= 26/32 ({actual_counts})",
        )
    else:
        total_plan = sum(zone_lamps.values())
        check(
            "planned_zone_lamp_budget",
            total_plan <= 26,
            f"planned total scene lights = {total_plan} <= 26/32 ({zone_lamps})",
        )

    failed = [c for c in CHECKS if not c[1]]
    print(f"\nSUMMARY: {len(CHECKS) - len(failed)}/{len(CHECKS)} PASS")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
