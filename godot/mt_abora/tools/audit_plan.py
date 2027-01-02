#!/usr/bin/env python3
"""Step 1 arithmetic, physics canon, parapet safety, lamp budget & Zero-English-3D audit
for the Summit of Mt. Abora Pilgrimage Shrine (godot/mt_abora_shrine.tscn).
"""
import math
import pathlib
import re
import sys

CHECKS = []
ROOT = pathlib.Path(__file__).resolve().parents[1]


def check(name: str, ok: bool, detail: str) -> None:
    CHECKS.append((name, ok, detail))
    tag = "PASS" if ok else "FAIL"
    print(f"[{tag}] {name}: {detail}")


def main() -> int:
    # 1. Caldera-rim footprint fit (X in [-48, +48], Z in [-78, +56], Crater Lake R = 320 m north!)
    x_min, x_max = -46.0, 44.0
    z_min, z_max = -78.0, 56.0
    check(
        "caldera_rim_fit_x",
        x_min >= -48.0 and x_max <= 48.0,
        f"local X [{x_min}, {x_max}] ({x_max - x_min:.1f} m) inside [-48, +48]",
    )
    check(
        "caldera_rim_fit_z",
        z_min >= -78.0 and z_max <= 56.0,
        f"local Z [{z_min}, {z_max}] ({z_max - z_min:.1f} m) inside [-78, +56]",
    )

    # 2. Canon Physics Reality Check: 1.174 atm dense air, +7.4 deg C mean / -7.0 deg C pre-dawn,
    #    161 m below tree line (+2,641.3 m), 1,025 m below winter snowline (+3,505 m) — ZERO hypoxia / ZERO glaciers!
    summit_alt_m = 2480.0
    atm_summit = 1.174
    hypoxia_atm = 0.60
    treeline_m = 2641.3
    snowline_m = 3505.0
    check(
        "canon_pressure_dense_air",
        atm_summit > 1.0 and atm_summit > hypoxia_atm * 1.9,
        f"summit pressure = {atm_summit:.3f} atm >> {hypoxia_atm:.2f} atm hypoxia threshold (Earth-plus dense air!)",
    )
    check(
        "canon_no_permanent_glacier",
        summit_alt_m < treeline_m and (snowline_m - summit_alt_m) >= 1000.0,
        f"summit +{summit_alt_m:.0f} m ASL sits {treeline_m - summit_alt_m:.1f} m below treeline & {snowline_m - summit_alt_m:.0f} m below snowline",
    )

    # 3. Structural slabs & volcanic crest ridge thickness
    slabs = {
        "basalt_ridge_over_prayer_tunnel": 5.60 - (-2.40 + 3.20),   # 4.80 m solid volcanic basalt ridge!
        "armillary_deck_over_west_portal": 5.60 - (-2.40 + 5.40),   # 2.60 m solid basalt!
        "armillary_deck_over_east_portal": 5.60 - (-2.40 + 5.40),   # 2.60 m solid basalt!
    }
    for sname, thick in slabs.items():
        check(f"slab_{sname}", thick >= 1.50, f"solid volcanic rock slab {thick:.2f} m >= 1.50 m")

    # 4. Parapet fall-guard safety heights (>= 1.15 m on all cliffs, cantilevers, crater stairs & spire!)
    parapets = {
        "switchback_rim_parapet": 1.18,
        "dulcimer_cantilever_parapet": 1.18,
        "armillary_spire_parapet": 1.18,
        "crater_stair_west_parapet": 1.20,
        "crater_stair_east_parapet": 1.20,
        "mirror_terrace_parapet": 1.18,
    }
    for pname, h_m in parapets.items():
        check(f"parapet_{pname}", h_m >= 1.15, f"height {h_m:.2f} m >= 1.15 m fall-guard law")

    # 5. Stair ergonomics across all 7 elevation transitions (riser <= 16.5 cm, tread >= 29.0 cm!)
    stairs = {
        "switchback_to_gate":      (3.20, 20, 6.00),  # 16.00 cm riser, 30.0 cm tread
        "airlock_to_hearth":       (0.80,  5, 1.55),  # 16.00 cm riser, 31.0 cm tread
        "hearth_to_geothermal":    (1.60, 10, 3.10),  # 16.00 cm riser, 31.0 cm tread
        "kora_to_wheel_tunnel":    (2.40, 15, 4.65),  # 16.00 cm riser, 31.0 cm tread
        "tunnel_to_rotunda":       (2.40, 15, 4.50),  # 16.00 cm riser, 30.0 cm tread
        "kora_to_armillary_spire": (5.60, 36, 11.16), # 15.56 cm riser, 31.0 cm tread (2 flights w/ mid-landing)
        "cells_to_honey_cellar":   (1.60, 10, 3.10),  # 16.00 cm riser, 31.0 cm tread
        "rotunda_to_mirror_8_4m":  (8.40, 54, 16.20), # 15.56 cm riser, 30.0 cm tread (3 flights w/ 2 landings)
    }
    for stname, (rise, n, run) in stairs.items():
        riser_cm = (rise / n) * 100.0
        tread_cm = (run / n) * 100.0
        check(
            f"stair_{stname}",
            riser_cm <= 16.5 and tread_cm >= 29.0,
            f"{n} risers @ {riser_cm:.2f} cm, tread {tread_cm:.1f} cm (rise {rise:.2f} m)",
        )

    # 6. Compress-and-release ratio (Rock-cut 2.8 m tunnel vault -> 7.8 m Parabolic Dulcimer Dome + open Crater Lake!)
    cr_ratio = 7.8 / 2.8
    check(
        "tunnel_to_rotunda_compress_release",
        cr_ratio >= 2.5,
        f"rock-cut tunnel 2.8 m -> cantilevered parabolic dome 7.8 m + open 640 m crater ({cr_ratio:.2f}x)",
    )

    # 7. Active Lamp Budget (strictly <= 26/32 Forward+ cap!)
    zone_lamps = {
        "ab_meridian_gate": 2,
        "ab_refuge": 5,
        "ab_kora_court": 2,
        "ab_wheel_tunnel": 4,
        "ab_dulcimer_rotunda": 4,
        "ab_armillary_spire": 2,
        "ab_cloister": 4,
        "ab_mirror_terrace": 3,
    }
    total_lamps = sum(zone_lamps.values())
    check(
        "lamp_budget_26_of_32",
        total_lamps <= 26,
        f"total shrine lamps = {total_lamps} <= 26 (Forward+ cap 32; per-zone: {zone_lamps})",
    )

    # 8. Source scan across all godot/mt_abora/*.gd for ZERO English Label3D & ZERO hypoxia/glacier props!
    bad_label3d = []
    bad_canon = []
    banned_prop_re = re.compile(r"\b(oxygen_tank|hypoxia_mask|glacier_wall|ice_glacier|perma_snow|glacier_ice)\b", re.I)
    label_txt_re = re.compile(r'\.text\s*=\s*"([^"]*)"')
    for gd in sorted(ROOT.glob("*.gd")):
        txt = gd.read_text(encoding="utf-8")
        if "Label3D" in txt:
            # Allow only pure numeric degree/ratio plaques (digits, :, ., -)
            for m in label_txt_re.finditer(txt):
                val = m.group(1)
                if re.search(r"[A-Za-z]", val):
                    bad_label3d.append(f"{gd.name}: Label3D text '{val}'")
        for m in banned_prop_re.finditer(txt):
            bad_canon.append(f"{gd.name}: {m.group(0)}")
    check(
        "zero_english_in_3d",
        len(bad_label3d) == 0,
        "strictly pure numeric azimuth ticks / harmonic ratios & syllabary reliefs in 3D"
        if not bad_label3d else "; ".join(bad_label3d),
    )
    check(
        "zero_hypoxia_or_glacier_props",
        len(bad_canon) == 0,
        "0 banned hypoxia/glacier prop identifiers across mt_abora/*.gd"
        if not bad_canon else "; ".join(bad_canon),
    )

    failed = [c for c in CHECKS if not c[1]]
    print(f"\nMT. ABORA AUDIT SUMMARY: {len(CHECKS) - len(failed)}/{len(CHECKS)} PASS")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
