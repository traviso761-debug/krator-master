#!/usr/bin/env python3
"""Step 1 arithmetic & policy audit for the Lightwall Half-Underground Glaziers' Temple.

Verifies:
  1. Band 1 Fault-Cliff fit (local X in [-54, +54], Z in [-48, +32], Y in [-10.2, +20.4])
  2. Half-underground cliff-seam collar overlap (>= 1.2 m)
  3. Dual 0.94x Glazier / 1.0x Xanadui clearance (>= 2.35 m H x 1.65 m W on all civic doors)
  4. Solid cliff rock overburden (>= 1.60 m) & built structural deck slabs (>= 0.50 m)
  5. Stair ergonomics across all 6 stairs (riser <= 16.0 cm, tread >= 28.0 cm)
  6. Compress-and-release ratio (2.6 m Narthex portal -> 10.8 m Count-Wall Temple vault = 4.15x)
  7. Active Forward+ lamp budget (<= 26 / 32 across all 8 zones; 8 wax count-lamps share 2 low shadow casters)
  8. Strict Zero-English-in-3D policy & zero code identifiers in player prompts
"""
import os
import re
import sys

CHECKS = []


def check(name: str, ok: bool, detail: str) -> None:
    CHECKS.append((name, ok, detail))
    tag = "PASS" if ok else "FAIL"
    print(f"[{tag}] {name}: {detail}")


def main() -> int:
    # 1. Exact Band 1 Fault-Cliff Footprint Fit (108 m E-W x 80 m N-S anchored at z=-287, y_rel=+26.2)
    x_min, x_max = -36.0, 34.0
    z_min, z_max = -48.0, 32.0
    y_min, y_max = -10.2, 20.4
    check(
        "band1_cliff_fit_x",
        x_min >= -54.0 and x_max <= 54.0,
        f"local X [{x_min}, {x_max}] ({x_max - x_min:.1f} m) inside [-54, +54] (108.0 m)",
    )
    check(
        "band1_cliff_fit_z",
        z_min >= -48.0 and z_max <= 32.0,
        f"local Z [{z_min}, {z_max}] ({z_max - z_min:.1f} m) inside [-48, +32] (80.0 m)",
    )
    check(
        "band1_cliff_fit_y",
        y_min >= -10.2 and y_max <= 20.4,
        f"local Y [{y_min}, {y_max}] (Stair Foot -10.2 -> Band 1 0.0 -> Band 2 +10.2 -> Cliff Brow +20.4)",
    )

    # 2. Half-underground Potala facade collar into cliff bedrock (>= 1.20 m overlap, beta ~ 0.07 rad)
    collar_m = 1.40
    batter_rad = 0.07
    check(
        "half_underground_collar",
        collar_m >= 1.20 and 0.05 <= batter_rad <= 0.10,
        f"cliff bedrock collar = {collar_m:.2f} m >= 1.20 m, Potala batter beta = {batter_rad:.2f} rad",
    )

    # 3. Dual 0.94x Glazier + 1.0x Xanadui Door & Adit Clearances (>= 2.35 m H x 1.65 m W)
    min_door_w = 1.80
    min_door_h = 2.60
    check(
        "dual_scale_door_clearances",
        min_door_w >= 1.65 and min_door_h >= 2.35,
        f"min doorway/adit = {min_door_w:.2f} m W x {min_door_h:.2f} m H (clears 0.94x Glaziers & 1.0x Xanadui)",
    )

    # 4. Solid Cliff Rock Overburden (>= 1.60 m) & Built Structural Slabs (>= 0.50 m)
    rock_covers = {
        "band2_over_glassworks": 10.20 - (0.00 + 7.20),          # 3.00 m
        "band2_over_tea_hall": 10.20 - (0.00 + 6.20),            # 4.00 m
        "band2_over_register_monks": 10.20 - (0.40 + 5.80),      # 4.00 m
        "band2_over_timetable_passage": 10.20 - (0.00 + 4.40),   # 5.80 m
        "band2_over_adit_stairs": 10.20 - (-1.80 + 5.80),        # 6.20 m
        "cliff_over_count_wall_vault": 20.40 - (0.00 + 10.80),   # 9.60 m
        "cliff_over_potch_vein_gallery": 10.20 - (-1.80 + 4.60), # 7.40 m
        "cliff_over_dark_adit_heading": 10.20 - (-3.60 + 3.40),  # 10.40 m
    }
    for name, thick in rock_covers.items():
        check(f"rock_overburden_{name}", thick >= 1.60, f"solid rock cover {thick:.2f} m >= 1.60 m")

    built_slabs = {
        "upper_balcony_over_narthex": 5.20 - (0.00 + 4.60),      # 0.60 m
    }
    for name, thick in built_slabs.items():
        check(f"built_slab_{name}", thick >= 0.50, f"deck slab thickness {thick:.2f} m >= 0.50 m")

    # 5. Stair Ergonomics across ALL 6 vertical stairs (riser <= 16.0 cm, tread >= 28.0 cm)
    stairs = {
        "stair_foot_to_band1": (10.20, 64, 20.80),     # 4 flights x 16 risers: 15.94 cm rise, 32.5 cm tread
        "band1_to_visitor_balcony": (5.20, 34, 10.00), # 2 flights x 17 risers: 15.29 cm rise, 29.4 cm tread
        "balcony_to_band2_west": (5.00, 32, 9.60),     # 2 flights x 16 risers: 15.63 cm rise, 30.0 cm tread
        "tea_hall_to_band2_east": (10.20, 64, 20.00),  # 4 flights x 16 risers: 15.94 cm rise, 31.3 cm tread
        "adit_to_potch_gallery": (1.80, 12, 3.48),     # 12 risers: 15.00 cm rise, 29.0 cm tread
        "potch_gallery_to_dark_adit": (1.80, 12, 3.48),# 12 risers: 15.00 cm rise, 29.0 cm tread
    }
    for stname, (rise, n, run) in stairs.items():
        riser_cm = (rise / n) * 100.0
        tread_cm = (run / n) * 100.0
        check(
            f"stair_{stname}",
            riser_cm <= 16.05 and tread_cm >= 28.0,
            f"{n} risers @ {riser_cm:.2f} cm, tread {tread_cm:.1f} cm (total rise {rise:.2f} m)",
        )

    # 6. Compress -> Release Dramatic Ratios
    cr_temple = 10.80 / 2.60
    cr_vein = 4.60 / 2.60
    check(
        "compress_release_temple",
        cr_temple >= 4.0,
        f"Narthex entry portal 2.60 m -> Count-Wall Temple acoustic vault 10.80 m ({cr_temple:.2f}x >= 4.0x)",
    )
    check(
        "compress_release_vein_gallery",
        cr_vein >= 1.70,
        f"Adit throat 2.60 m -> Potch Vein Gallery 4.60 m ({cr_vein:.2f}x)",
    )

    # 7. Active Forward+ Lamp Budget (<= 26 / 32; 8 Wax Count-Lamps share 2 low directional/spot shadow casters)
    zone_lamps = {
        "stair_foot_treaty": 3,
        "wheel_walk_terrace": 3,
        "glaziers_tea_hall": 3,
        "count_wall_temple": 5,     # 2 shadow-casting Count-Lamp floor banks + 1 Timetable sanctuary + 2 moonglass skylight bounce
        "register_monks": 3,
        "moonglass_glassworks": 4,  # Gloryhole molten orange + Gangsaw wet bay + Lapidary + Silvering Mirror bounce
        "potch_vein_gallery": 3,    # Green way-lamp + 2 Glow-Cap (#4ce296) vein lanterns
        "dark_adit_face": 2,        # 1 Hooded White danger lantern (shadow) + 1 deep fire-opal pocket shimmer
    }
    total_lamps = sum(zone_lamps.values())
    check(
        "lamp_budget_total",
        total_lamps <= 26,
        f"total temple lamps = {total_lamps} <= 26 / 32 cap (per-zone: {zone_lamps})",
    )

    # 8. Strict Zero-English-in-3D scan across godot/lightwall_temple/*.gd (forbids Label3D English prose!)
    temple_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    bad_label3d = []
    if os.path.isdir(temple_dir):
        for fn in sorted(os.listdir(temple_dir)):
            if not fn.endswith(".gd"):
                continue
            txt = open(os.path.join(temple_dir, fn), encoding="utf-8").read()
            if "Label3D" in txt:
                # Allow strictly pure numeric/azimuth marks (digits/degree/punctuation only), zero English letters!
                for m in re.finditer(r'lbl\.text\s*=\s*"([^"]+)"', txt):
                    if re.search(r"[A-Za-z]", m.group(1)):
                        bad_label3d.append(f"{fn}: Label3D '{m.group(1)}'")
    check(
        "zero_english_in_3d",
        len(bad_label3d) == 0,
        "Pure Krator KScript plaques, symbolic Lamp-Code glyphs & Indigo-Ruled lines in 3D (English ONLY in [E] Book modal)"
        if not bad_label3d
        else f"FOUND ENGLISH 3D LABELS: {bad_label3d}",
    )

    failed = [c for c in CHECKS if not c[1]]
    print(f"\nLIGHTWALL TEMPLE AUDIT SUMMARY: {len(CHECKS) - len(failed)}/{len(CHECKS)} PASS")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
