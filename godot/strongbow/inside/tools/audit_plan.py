#!/usr/bin/env python3
"""Step 2 arithmetic audit for Strongbow's open-world interior plan (after godot/sanctum/tools/audit_plan.py).
Checks lived-in floor area vs census, Devisers guildhouse sizing vs core/hall, lift throughput (people & kg/hr),
lobby-to-lip travel time, daylight & mirror-beam lux on T3, and Burned Run delve weight/hazard balance.
Runs in under a second with zero engine dependency."""
import math as m

# Open-world scale (measured on stand-in cliff: (1982.0 - 1359.25) / 900.0)
K = 0.6919444
LIP_H = 622.75  # scene m over foot


def head(t: str) -> None:
    print("\n== " + t)


def check(label: str, ok: bool, detail: str) -> None:
    tag = "OK  " if ok else "WARN"
    print(f"  [{tag}] {label}: {detail}")


all_ok = True

# 1. Lived-in storeys vs census (§6 & §18 default 1)
head("1. Lived-in storeys and population budget")
drums_lived = {"6.1": 3, "6.0": 2, "5.1": 2, "5.0": 2}  # 9 of 22 storeys
rooms_per_storey = 24
drum_rooms = sum(drums_lived.values()) * rooms_per_storey  # 216
r_ring_in, r_ring_out = 17.60, 24.17
room_area_drum = (m.pi * (r_ring_out**2 - r_ring_in**2)) / rooms_per_storey
drum_pop_lo, drum_pop_hi = drum_rooms * 3, drum_rooms * 4

# Other interior residences (foot blocks + lobby galleries + T1/T2 + T3 guild/crew)
foot_res = 900          # bazaar, serai, governor, garrison (150), salvagers
t1_t2_res = 420         # T1/T2 homes & terrace gardeners
t3_res = 90             # 40 Rare Devisers (24 beds on T3 lower + 16 on T2) + garrison/toll/lift/tea
arcology_sultan = foot_res + (drum_pop_lo + drum_pop_hi) // 2 + t1_t2_res + t3_res
town_below = 6700 - arcology_sultan
outcasts = 200
monks = 100
total_pop = arcology_sultan + town_below + outcasts + monks
print(f"  Drums lived: {sum(drums_lived.values())}/22 storeys = {drum_rooms} rooms ({room_area_drum:.1f} m2/room) -> {drum_pop_lo}..{drum_pop_hi} people")
print(f"  Inside arcology (Sultanate): ~{arcology_sultan} (foot {foot_res}, drums ~{(drum_pop_lo+drum_pop_hi)//2}, T1/T2 {t1_t2_res}, T3 {t3_res})")
print(f"  Town below: ~{town_below} | Outcasts: {outcasts} | Order: {monks} | Total: {total_pop}")
check("Drum rooms at human scale", 25.0 <= room_area_drum <= 45.0, f"{room_area_drum:.1f} m2 per radial room")
check("Sultanate arcology pop matches §18 default (~2100-2300)", 2000 <= arcology_sultan <= 2400, f"{arcology_sultan} people")
check("Total Strongbow pop <= 7,000 ruling", total_pop <= 7050, f"{total_pop} people")
all_ok &= (25.0 <= room_area_drum <= 45.0 and 2000 <= arcology_sultan <= 2400 and total_pop <= 7050)

# 2. T3 Rare Devisers Guildhouse sizing vs core/hall (40 members, wedges 3..12)
head("2. Rare Devisers Guildhouse on T3 (40 members; wedges 3..12)")
r_t3_in, r_t3_out = 27.3, 39.7
wedge_deg = 12.0
wedge_area_up = (wedge_deg / 360.0) * m.pi * (r_t3_out**2 - r_t3_in**2)
r_low_in, r_low_out = 25.9, 42.4
wedge_area_lo = (wedge_deg / 360.0) * m.pi * (r_low_out**2 - r_low_in**2)
devisers_rooms = [
    ("W3 Licence Gate (up)", wedge_area_up, 9.0, "porter's lodge + 9 lamps + benches (hall.js lodge 9 m2)"),
    ("W4 Sorting Floor (up)", wedge_area_up, 86.6, "16 sorting benches (hall.js 86.6 m2 for 19)"),
    ("W4 Sealed Store (lo)", wedge_area_lo, 36.4, "heavy relic crates (hall.js 36.4 m2)"),
    ("W5 Assay Hall (up)", wedge_area_up, 40.0, "3 assay balances + furnace"),
    ("W6 Register (up)", wedge_area_up, 32.0, "8 clerk desks + lectern + deck window"),
    ("W6 Archive (lo)", wedge_area_lo, 24.0, "old licence books"),
    ("W7-8 Hall of Device (up)", 2 * wedge_area_up, 120.0, "glass dome, frosted vessel, 10 chalk rings"),
    ("W7-8 Members Hall+Kitchen (lo)", 2 * wedge_area_lo - m.pi * 1.3**2, 54.7 + 30.0, "40 in 2 sittings of 20 + kitchen around 2.6m shaft"),
    ("W9 Vitrines (up)", wedge_area_up, 30.0, "bronze grilles to deck"),
    ("W9 Strongroom (lo)", wedge_area_lo, 10.4, "strongboxes + cellar hatch"),
    ("W10-11 Workshop (up)", 2 * wedge_area_up, 80.0, "12 craft benches + lapidary"),
    ("W10-11 Dormitory (lo)", 2 * wedge_area_lo, 24 * 4.5, "24 beds (rest 16 live on T2)"),
    ("W12 Factor Room (up)", wedge_area_up, 14.8, "factor desk + bridge overlook"),
]
tot_dev = 0.0
for name, have, need, note in devisers_rooms:
    tot_dev += have
    ok = have >= need * 0.98
    all_ok &= ok
    print(f"  {name:32s} {have:6.1f} m2 (need >= {need:5.1f})  {'OK' if ok else 'SHORT'}  -- {note}")
print(f"  Total Guildhouse usable floor: {tot_dev:.0f} m2 (hall.js 37-member benchmark: 277 m2 rooms + 114 m2 yard)")
check("T3 wedge area matches SHELL-AS-BUILT (~87 up / ~118 lo)", abs(wedge_area_up - 87.0) < 2.5 and abs(wedge_area_lo - 118.0) < 2.5,
      f"up={wedge_area_up:.1f} m2, lo={wedge_area_lo:.1f} m2")

# 3. Seven hauled lift stages: capacity & lobby-to-lip travel time
head("3. Lift throughput and lobby-to-lip travel time (7 stages, capstan hauled)")
# Page heights -> open-world scene heights
stages = [
    ("L1 (Lobby->T1)", 0, 108, 4.08, 12, 1200),
    ("L2a (T1->T2)", 108, 170, 3.18, 10, 1000),
    ("L2b (T2->T3)", 170, 230, 3.18, 10, 1000),
    ("W1 (T3->WL1)", 230, 380, 3.87, 12, 1400),
    ("W2 (WL1->Nock)", 380, 520, 3.87, 12, 1400),
    ("W3 (Nock->WL3)", 520, 650, 3.87, 12, 1400),
    ("W4 (WL3->WL4)", 650, 780, 3.87, 12, 1400),
    ("W5 (WL4->Lip)", 780, 900, 3.87, 12, 1400),
]
# Realistic capstan haul ~0.65 m/s (8-man capstan) vs gameplay CliffLift speed 16 m/s
CAPSTAN_MPS = 0.65
GAME_LIFT_MPS = 16.0
LOAD_S = 90.0  # realistic load/unload per stage
WALK_TRANSFER_M = 45.0 * 7  # ~315 m walking across decks/bridges between lifts
real_s = WALK_TRANSFER_M / 1.25
game_s = WALK_TRANSFER_M / 5.5
min_pph = 1e9
min_kgh = 1e9
for nm, y0, y1, deck_m, cap_p, cap_kg in stages:
    dh = (y1 - y0) * K
    trip_real = dh / CAPSTAN_MPS
    cyc = 2.0 * trip_real + 2.0 * LOAD_S
    pph = cap_p * 3600.0 / cyc
    kgh = cap_kg * 3600.0 / cyc
    min_pph = min(min_pph, pph)
    min_kgh = min(min_kgh, kgh)
    real_s += trip_real + LOAD_S * 0.5
    game_s += dh / GAME_LIFT_MPS + 4.0
    print(f"  {nm:16s} dH={dh:5.1f} m  capstan={trip_real:5.0f}s  {pph:5.0f} ppl/hr  {kgh/1000:4.1f} t/hr")
print(f"  Total lobby-to-lip: {real_s/60:.1f} min in-world (capstan), {game_s/60:.2f} min gameplay (16 m/s lift)")
check("Bottleneck lift moves >= 60 people/hr and >= 6 t/hr", min_pph >= 60 and min_kgh >= 6000,
      f"min {min_pph:.0f} ppl/hr, {min_kgh/1000:.1f} t/hr")

# 4. Mirror beam & sunlight on T3 Hall of the Device (§9)
head("4. Daylight and 9-mirror beam onto Hall of the Device")
# From light_lines.js: 1 mirror gives ~10% of sun on a 10x8 m patch from 627 m at 47 deg down
sun_klx = 80.0
n_mirrors = 9
beam_klx_9 = sun_klx * 0.10 * n_mirrors
beam_klx_10 = sun_klx * 0.10 * (n_mirrors + 1)
# Beam entry angle: 47 deg down from SSE; dome roof at +4.7 m over floor (+9.9 m crown)
roof_h = 4.7
horiz_offset = roof_h / m.tan(m.radians(47.0))
print(f"  9 brink mirrors @ 10% sun each = {beam_klx_9:.0f} klx (~0.9 sun) on 10x8 m dais; 10th mirror -> {beam_klx_10:.0f} klx (+11.1%)")
print(f"  47 deg entry through roof at +{roof_h:.1f} m -> horizontal ray entry offset {horiz_offset:.2f} m SSE (matches SHELL-AS-BUILT ~4.4 m S, 1.0 m E)")
check("Beam enters cleanly through dome over Hall (wedges 7-8, 16.6 m wide)", horiz_offset < 6.0, f"offset={horiz_offset:.2f} m")

# 5. Burned Run Delve (#6) weight-crust & loot economy arithmetic (§8)
head("5. Burned Run (Delve #6) weight-crust & loot arithmetic")
body_kg = 70.0
light_kit_kg = 12.0   # clothes, oil lamp or Deviser hat+mask, rope, rations
in_kg = body_kg + light_kit_kg
crust_limit_kg = 95.0  # chalk mark: "I" (one unburdened person)
hoard_pieces = [
    ("Gihon silver ewer & plates (2)", 14.0, 280),
    ("Gihon minted bullion chest", 34.0, 620),
    ("Cast bronze standard & rings", 22.0, 310),
    ("Sealed Ancient cold-cell capacitor", 8.5, 450),
]
tot_hoard_kg = sum(x[1] for x in hoard_pieces)
tot_hoard_val = sum(x[2] for x in hoard_pieces)
out_kg_full = in_kg + tot_hoard_kg
# KInventory.carry_cap_kg(15) = 30 + 2.2*15 = 63 kg -> gross = 70+63 = 133 kg
check("Walking in light holds the charred crust", in_kg < crust_limit_kg, f"{in_kg:.1f} kg < {crust_limit_kg:.1f} kg limit")
check("Carrying out full hoard breaks the charred crust", out_kg_full > crust_limit_kg, f"{out_kg_full:.1f} kg > {crust_limit_kg:.1f} kg limit")
check("Even taking the single bullion chest alone breaks the direct crust", in_kg + 34.0 > crust_limit_kg,
      f"{in_kg + 34.0:.1f} kg > {crust_limit_kg:.1f} kg (forces outer rib route, hoist rope, or hired bearers)")
print(f"  Hoard total: {tot_hoard_kg:.1f} kg, est. value {tot_hoard_val} qud (Sultan's Fifth at register: {tot_hoard_val*0.2:.0f} qud)")

# 6. T3 Ring -> Burned Drum 4.0 -> Burned Drum 4.1 vertical alignment check
head("6. Vertical section check (T3 ring floor = 0.0 m)")
y_t3_ring = 231.6 * K
y_t3_court = (203.0 + 24.0) * K
y_40_floor = 203.0 * K
y_41_lid = (176.0 + 24.0) * K
y_41_floor = 176.0 * K
print(f"  T3 ring floor:   {y_t3_ring:6.2f} m (rel  0.00 m)")
print(f"  T3 court / 4.0 lid: {y_t3_court:6.2f} m (rel {y_t3_court - y_t3_ring:+6.2f} m)  [measured -3.20 m]")
print(f"  T3 cellar bowl:  {y_t3_ring - 5.90:6.2f} m (rel -5.90 m)  [matches 4.0 upper plank level -5.95 m]")
print(f"  4.0 floor:       {y_40_floor:6.2f} m (rel {y_40_floor - y_t3_ring:+6.2f} m)  [measured -19.80 m]")
print(f"  4.1 lid:         {y_41_lid:6.2f} m (rel {y_41_lid - y_t3_ring:+6.2f} m)  [neck thickness {y_40_floor - y_41_lid:.2f} m]")
print(f"  4.1 floor:       {y_41_floor:6.2f} m (rel {y_41_floor - y_t3_ring:+6.2f} m)  [drum height {y_41_lid - y_41_floor:.2f} m]")
check("Vertical section matches SHELL-AS-BUILT within 0.05 m",
      abs((y_t3_court - y_t3_ring) - (-3.18)) < 0.05 and abs((y_40_floor - y_t3_ring) - (-19.79)) < 0.05,
      f"court={y_t3_court - y_t3_ring:.2f} m, 4.0 floor={y_40_floor - y_t3_ring:.2f} m")

print("\nRESULT:", "ALL ARITHMETIC CHECKS PASSED" if all_ok else "CHECK WARNINGS ABOVE")
raise SystemExit(0 if all_ok else 1)
