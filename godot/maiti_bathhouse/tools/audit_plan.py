#!/usr/bin/env python3
"""Step 1 arithmetic audit for The Māiti-Phāuntan Hero Bathhouse & Aristocratic Retreat.

Verifies Lake Erehwon shorefront lot fit, waterline & dry subterranean hypocaust clearance,
palanquin ramp width & grade, doorway clearances across public/private/service orders,
structural slab depths, stair ergonomics (all 8 stairs), compress-and-release ratio,
and per-zone active lamp budgets before any zone geometry is rendered.
"""
import sys

CHECKS = []


def check(name: str, ok: bool, detail: str) -> None:
    CHECKS.append((name, ok, detail))
    tag = "PASS" if ok else "FAIL"
    print(f"[{tag}] {name}: {detail}")


def main() -> int:
    # 1. Lake Erehwon shorefront lot fit: local X in [-44, +46] (90 m), Z in [-52, +52] (104 m)
    x_min, x_max = -40.0, 42.0
    z_min, z_max = -36.0, 44.0
    check(
        "shorefront_lot_fit_x",
        x_min >= -44.0 and x_max <= 46.0,
        f"local X [{x_min}, {x_max}] ({x_max - x_min:.1f} m) inside [-44, +46] (90.0 m)",
    )
    check(
        "shorefront_lot_fit_z",
        z_min >= -52.0 and z_max <= 52.0,
        f"local Z [{z_min}, {z_max}] ({z_max - z_min:.1f} m) inside [-52, +52] (104.0 m)",
    )

    # 2. Waterline & Sub-Grade Dry Hypocaust Clearance
    lake_y = -0.35
    hypo_y = -3.60
    hypo_max_z = 0.0   # strictly inland of seawall (z >= +26 lakefront)
    boat_ledge_y = 0.0
    check(
        "hypocaust_inland_dry_seawall",
        hypo_max_z <= 2.0 and boat_ledge_y > lake_y,
        f"hypocaust z <= {hypo_max_z:.1f} m (26 m inland of lake), boat-cave loading ledge y={boat_ledge_y:.2f} m > lake {lake_y:.2f} m",
    )

    # 3. Palanquin & Noble Ramp Width & Grade (3.20 m clear path, slope <= 12%, gate >= 2.60x3.40 m)
    ramp_rise = 3.20
    ramp_run = 32.00
    ramp_grade = (ramp_rise / ramp_run) * 100.0
    ramp_clear_w = 4.60
    gate_w, gate_h = 2.60, 3.40
    check(
        "palanquin_ramp_grade_and_width",
        ramp_grade <= 11.5 and ramp_clear_w >= 3.20,
        f"{ramp_rise:.2f} m over {ramp_run:.1f} m = {ramp_grade:.1f}% <= 11.5%, width {ramp_clear_w:.2f} m >= 3.20 m",
    )
    check(
        "screening_gate_clearance",
        gate_w >= 2.60 and gate_h >= 3.40,
        f"Screening Gate {gate_w:.2f} m W x {gate_h:.2f} m H (clears xanadu_court_palanquin + 4 bearers)",
    )

    # 4. Hammam, Suite & Service Door Clearances (>= 1.40 m W, >= 2.35 m H)
    doors = {
        "pishtaq_vestibule_arch": (2.60, 2.50),
        "hammam_grand_portal": (2.60, 2.55),
        "caldarium_door": (1.80, 2.45),
        "cold_plunge_door": (1.80, 2.45),
        "white_lily_arch": (2.40, 3.20),
        "emerald_suite_door": (1.80, 2.55),
        "copper_suite_door": (1.60, 2.50),
        "lattice_suite_door": (1.60, 2.50),
        "dulcimer_loggia_portal": (2.20, 2.80),
        "hypocaust_service_door": (1.50, 2.35),
        "smugglers_sluice_arch": (1.50, 2.35),
    }
    for dname, (dw, dh) in doors.items():
        check(
            f"door_{dname}",
            dw >= 1.40 and dh >= 2.35,
            f"{dw:.2f} m W x {dh:.2f} m H (>= 1.40 x 2.35 m)",
        )

    # 5. Structural Slabs Between Vertical Storeys (>= 0.45 m)
    slabs = {
        "hammam_over_settling_cistern": 2.40 - (-3.60 + 4.40),   # 1.60 m (holds 1.0 m pool + glass floor-eye!)
        "suites_over_spring_vault": 4.20 - (-3.60 + 4.40),       # 3.40 m
        "white_lily_over_sluice": 2.40 - (-3.60 + 4.20),         # 1.80 m
        "dulcimer_over_retreat_lobby": 7.40 - (3.20 + 3.70),     # 0.50 m
        "roof_stair_over_palanquin_ramp": 7.40 - (0.00 + 6.80),  # 0.60 m
        "stargazing_over_emerald_suite": 10.80 - (4.20 + 4.80),  # 1.80 m
    }
    for sname, thick in slabs.items():
        check(f"slab_{sname}", thick >= 0.45, f"thickness {thick:.2f} m >= 0.45 m")

    # 6. Stair Ergonomics (all <= 16.0 cm riser, >= 28.0 cm tread)
    stairs = {
        "sinter_cascades_ghat_to_court": (1.20, 8, 2.56),        # 15.00 cm riser, 32.0 cm tread
        "pishtaq_court_to_vestibule": (1.20, 8, 2.40),           # 15.00 cm riser, 30.0 cm tread
        "guard_anteroom_to_retreat": (2.00, 13, 3.90),           # 15.38 cm riser, 30.0 cm tread
        "retreat_to_suites_lower": (1.00, 7, 2.10),              # 14.29 cm riser, 30.0 cm tread
        "suites_to_dulcimer_loggia": (3.20, 21, 6.30),           # 15.24 cm riser, 30.0 cm tread
        "dulcimer_to_stargazing_roof": (3.40, 22, 6.60),         # 15.45 cm riser, 30.0 cm tread
        "service_to_hypocaust_vault": (6.00, 38, 11.40),         # 15.79 cm riser, 30.0 cm tread (2 landings)
        "sluice_to_smugglers_boat_cave": (3.60, 24, 7.20),       # 15.00 cm riser, 30.0 cm tread
    }
    for stname, (rise, n, run) in stairs.items():
        riser_cm = (rise / n) * 100.0
        tread_cm = (run / n) * 100.0
        check(
            f"stair_{stname}",
            riser_cm <= 16.05 and tread_cm >= 28.0,
            f"{n} risers @ {riser_cm:.2f} cm, tread {tread_cm:.1f} cm (rise {rise:.2f} m)",
        )

    # 7. Dramatic Compress-and-Release Ratio (Sandal Vestibule 2.6 m -> Grand Octagonal Hammam Dome 14.5 m)
    cr_ratio = 14.5 / 2.6
    check(
        "hammam_compress_release",
        cr_ratio >= 5.0,
        f"sandal_vestibule 2.6 m -> hammam_dome 14.5 m ({cr_ratio:.2f}x)",
    )

    # 8. Active Lamp Budget (<= 25 active lamps across visible zones, well below 32 Forward+ cap)
    zone_lamps = {
        "ghat_launch_quay": 4,
        "fountain_forecourt": 4,
        "grand_hammam": 8,
        "white_lily_annex": 6,
        "retreat_lobby": 6,
        "aristocratic_suites": 8,
        "dulcimer_pavilion": 5,
        "sulfur_hypocaust": 8,
    }
    max_pair = max(zone_lamps.values()) + sorted(zone_lamps.values())[-2]
    check(
        "lamp_budget",
        max_pair <= 25,
        f"max visible zone-pair lamps = {max_pair} <= 25 (per-zone: {zone_lamps})",
    )

    failed = [c for c in CHECKS if not c[1]]
    print(f"\nSUMMARY: {len(CHECKS) - len(failed)}/{len(CHECKS)} PASS")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
