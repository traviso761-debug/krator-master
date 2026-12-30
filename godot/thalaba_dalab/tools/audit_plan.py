#!/usr/bin/env python3
"""Step 1 arithmetic audit for the Dalab Trade Mission & Bio-Hub in Thalaba.

Verifies Thalaba East Bench footprint fit, subterranean water-table safety,
dual-scale Giant (>= 4.6 m H x 2.8 m W) vs caste-boundary human doors,
structural slab depths, stair ergonomics, compress-and-release ratios,
and per-zone lamp budgets before any zone geometry is rendered.
"""
import sys

CHECKS = []


def check(name: str, ok: bool, detail: str) -> None:
    CHECKS.append((name, ok, detail))
    tag = "PASS" if ok else "FAIL"
    print(f"[{tag}] {name}: {detail}")


def main() -> int:
    # 1. Thalaba East Bench footprint fit: X in [358, 469] (111 m), Z in [44, 148] (104 m)
    # Local origin = Thalaba (412.0, +9.0, 96.0) -> local X in [-54, +57], Z in [-52, +52]
    x_min, x_max = -48.0, 52.0
    z_min, z_max = -40.0, 42.0
    check(
        "east_bench_fit_x",
        x_min >= -54.0 and x_max <= 57.0,
        f"local X [{x_min}, {x_max}] ({x_max - x_min:.1f} m) inside [-54, +57] (111.0 m)",
    )
    check(
        "east_bench_fit_z",
        z_min >= -52.0 and z_max <= 52.0,
        f"local Z [{z_min}, {z_max}] ({z_max - z_min:.1f} m) inside [-52, +52] (104.0 m)",
    )

    # 2. Subterranean vault water-table safety (Thalaba sits ~1,507 m asl, ~2 km above lake)
    vault_y = -3.6
    thalaba_rel_y = 9.0 + vault_y  # +5.4 m above datum
    check(
        "subterranean_drainage",
        thalaba_rel_y > 0.0,
        f"vault local y={vault_y:.1f} m -> Thalaba rel_y=+{thalaba_rel_y:.1f} m (well-drained highland rock)",
    )

    # 3. Dual-scale Giant doorways (>= 4.60 m H x 2.80 m W)
    giant_doors = {
        "trilithon_gate_arch": (4.80, 3.40),
        "biogel_vat_portal": (4.80, 3.20),
        "giant_hall_portal": (4.80, 3.20),
    }
    for dname, (dh, dw) in giant_doors.items():
        check(
            f"giant_door_{dname}",
            dh >= 4.60 and dw >= 2.80,
            f"{dh:.2f} m H x {dw:.2f} m W (clears 3.6 m mpfb_giant capsule)",
        )

    # 4. Caste-boundary human-only doorways (strictly <= 2.70 m H so 3.6 m Giants cannot enter)
    human_doors = {
        "healers_hall_door": (2.45, 1.80),
        "clinic_dromos_door": (2.40, 1.80),
        "gene_garden_door": (2.50, 2.00),
        "hormone_dispensary_door": (2.40, 1.40),
        "seed_vault_dromos_door": (2.45, 1.80),
        "specimen_hatch": (2.25, 1.35),
    }
    for dname, (dh, dw) in human_doors.items():
        check(
            f"caste_door_{dname}",
            2.15 <= dh <= 2.70 and dw >= 1.25,
            f"{dh:.2f} m H x {dw:.2f} m W (passable by 1.8 m human, excludes 3.6 m Giant)",
        )

    # 5. Structural slabs between vertical storeys (>= 0.45 m)
    slabs = {
        "clinic_over_specimen": 0.40 - (-3.60 + 3.30),      # 0.70 m
        "garden_over_flue_tunnel": 0.00 - (-3.60 + 2.90),   # 0.70 m
        "giant_hall_over_north_link": 0.60 - (-3.60 + 2.90),# 1.30 m
        "catwalk_over_coldchain": 4.20 - (0.00 + 3.70),     # 0.50 m
        "obs_gallery_slab": 0.50,
    }
    for sname, thick in slabs.items():
        check(f"slab_{sname}", thick >= 0.45, f"thickness {thick:.2f} m >= 0.45 m")

    # 6. Stair & ramp ergonomics (riser <= 16.5 cm, tread >= 27 cm, ramp <= 12%)
    stairs = {
        "dromos_to_seed_vault": (3.60, 24, 6.96),     # 15.00 cm riser, 29.0 cm tread
        "reagent_service_stair": (4.00, 25, 7.00),    # 16.00 cm riser, 28.0 cm tread
        "vat_catwalk_stair": (4.20, 26, 7.28),        # 16.15 cm riser, 28.0 cm tread
        "priests_obs_stair": (7.10, 44, 12.32),       # 16.14 cm riser, 28.0 cm tread
    }
    for stname, (rise, n, run) in stairs.items():
        riser_cm = (rise / n) * 100.0
        tread_cm = (run / n) * 100.0
        check(
            f"stair_{stname}",
            riser_cm <= 16.5 and tread_cm >= 27.0,
            f"{n} risers @ {riser_cm:.2f} cm, tread {tread_cm:.1f} cm (rise {rise:.2f} m)",
        )
    ramp_grade = (0.60 / 6.00) * 100.0
    check("giant_ramp_grade", ramp_grade <= 12.0, f"0.60 m over 6.0 m = {ramp_grade:.1f}% <= 12%")

    # 7. Compress-and-release dramatic ratio
    cr_ratio = 13.5 / 2.6
    check(
        "clinic_compress_release",
        cr_ratio >= 4.0,
        f"clinic_dromos 2.6 m -> grafting_rotunda 13.5 m ({cr_ratio:.2f}x)",
    )

    # 8. Per-zone lamp budget (<= 28 active lamps across any zone + visible neighbors)
    zone_lamps = {
        "bench_court": 6,
        "healers_trade": 8,
        "reformation_clinic": 10,
        "biogel_vat": 9,
        "gene_garden": 7,
        "giant_hall": 8,
        "seed_vault": 9,
        "specimen_wing": 7,
    }
    max_pair = max(zone_lamps.values()) + sorted(zone_lamps.values())[-2]
    check(
        "lamp_budget",
        max_pair <= 28,
        f"max zone pair lamps = {max_pair} <= 28 (per-zone: {zone_lamps})",
    )

    failed = [c for c in CHECKS if not c[1]]
    print(f"\nSUMMARY: {len(CHECKS) - len(failed)}/{len(CHECKS)} PASS")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
