extends RefCounted
## GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE WALK GRAPH, SEATS & WORK STATIONS (2026-12-30).
## Every waypoint and seat lies strictly inside walkable floor bounds of gb_plan.gd.
## Includes the unbroken 360-deg clockwise Kora Cloister ring for live Station-pass processions!

const WAYPOINTS := {
	# Zone I: orchard_gate_rills (y = 0.0)
	"gate_south":     Vector3(  0.0, 0.0,  42.0),
	"orchard_w":      Vector3(-12.0, 0.0,  37.5),
	"orchard_mid":    Vector3(  0.0, 0.0,  36.0),
	"orchard_e":      Vector3( 12.0, 0.0,  37.5),
	"weir_mid":       Vector3(-17.5, 0.0,  29.4),
	"stair_foot":     Vector3(  0.0, 0.0,  29.5),
	"stair_top":      Vector3(  0.0, 2.4,  20.8),
	"cistern_mid":    Vector3( 17.5, 0.0,  26.0),

	# Zone II: kora_cloister (y = +2.4) — clockwise Kora procession ring!
	"kora_s":         Vector3(  0.0, 2.4,  17.0),
	"kora_sw":        Vector3(-15.0, 2.4,  17.0),
	"kora_w_s":       Vector3(-15.0, 2.4,   7.0),
	"kora_w":         Vector3(-15.0, 2.4,   0.0),
	"kora_w_n":       Vector3(-15.0, 2.4,  -7.0),
	"kora_nw":        Vector3(-15.0, 2.4, -17.0),
	"kora_n":         Vector3(  0.0, 2.4, -17.0),
	"kora_ne":        Vector3( 15.0, 2.4, -17.0),
	"kora_e_n":       Vector3( 15.0, 2.4,  -7.0),
	"kora_e":         Vector3( 15.0, 2.4,   0.0),
	"kora_e_s":       Vector3( 15.0, 2.4,   7.0),
	"kora_se":        Vector3( 15.0, 2.4,  17.0),
	"honey_niche":    Vector3( -8.0, 2.4,  13.2),
	"great_wheel":    Vector3(  8.0, 2.4,  13.2),

	# Zone III: triplet_sanctum (y = +2.8)
	"sanctum_s":      Vector3(  0.0, 2.8,   9.2),
	"sanctum_w":      Vector3( -9.2, 2.8,   0.0),
	"sanctum_n":      Vector3(  0.0, 2.8,  -9.6),
	"sanctum_e":      Vector3(  9.2, 2.8,   0.0),
	"mirror_s":       Vector3(  0.0, 2.8,   3.6),
	"mirror_n":       Vector3(  0.0, 2.8,  -3.4),

	# Zone IV: ephemeris_gallery (y = +6.8 via west/east watch stairs)
	"watch_w_bot":    Vector3(-19.5, 2.4,   9.0),
	"watch_w_top":    Vector3(-15.5, 6.8,   9.0),
	"watch_w_walk":   Vector3(-15.0, 6.8,   0.0),
	"meridian_w":     Vector3( -8.0, 6.8,  16.0),
	"meridian_mid":   Vector3(  0.0, 6.8,  16.2),
	"meridian_e":     Vector3(  8.0, 6.8,  16.0),
	"watch_e_bot":    Vector3( 19.5, 2.4,   9.0),
	"watch_e_top":    Vector3( 15.5, 6.8,   9.0),
	"chart_room":     Vector3( 15.0, 6.8,   0.0),

	# Zone V: singers_amphitheater (y = +2.4)
	"shell_mid":      Vector3(-25.5, 2.4,  -4.5),
	"shell_steps":    Vector3(-30.5, 2.4,  -4.5),
	"baffle_bay":     Vector3(-37.8, 2.4,  -4.0),
	"singers_vest":   Vector3(-27.0, 2.4, -17.0),

	# Zone VI: grammarians_house (y = +2.4)
	"study_mid":      Vector3(  0.0, 2.4, -26.0),
	"study_east":     Vector3(  6.5, 2.4, -26.5),
	"dairy_mid":      Vector3( 17.5, 2.4, -26.5),
	"cells_mid":      Vector3( 24.5, 2.4, -11.5),

	# Zone VII: villa_pavilion_annex (y = +1.2)
	"villa_link":     Vector3( 21.0, 1.8,   0.0),
	"villa_tea":      Vector3( 32.5, 1.2,  22.5),
	"villa_parley":   Vector3( 32.5, 1.2,   5.0),

	# Zone VIII: resonator_crypt (y = -3.6)
	"crypt_top":      Vector3(-15.5, 2.4, -21.5),
	"crypt_bot":      Vector3(-12.0, -3.6, -18.0),
	"crypt_north":    Vector3(  0.0, -3.6, -11.5),
	"crypt_mid":      Vector3(  0.0, -3.6,   0.0),
	"crypt_root2":    Vector3( -6.5, -3.6,   6.0),
	"crypt_chest":    Vector3(  7.5, -3.6,  -7.5),
	"drain_mid":      Vector3(-14.5, -3.6,  17.0),
	"drain_top":      Vector3(-21.0,  0.0,  21.5),
}

const KORA_RING: Array[String] = [
	"kora_s", "kora_sw", "kora_w_s", "kora_w", "kora_w_n", "kora_nw",
	"kora_n", "kora_ne", "kora_e_n", "kora_e", "kora_e_s", "kora_se",
]

const EDGES: Array[Array] = [
	# Zone I
	["gate_south", "orchard_w"], ["gate_south", "orchard_mid"], ["gate_south", "orchard_e"],
	["orchard_w", "orchard_mid"], ["orchard_mid", "orchard_e"],
	["orchard_w", "weir_mid"], ["weir_mid", "stair_foot"], ["orchard_mid", "stair_foot"],
	["orchard_e", "cistern_mid"], ["stair_foot", "cistern_mid"],
	["stair_foot", "stair_top"], ["stair_top", "kora_s"],

	# Zone II 360-deg Kora Ring + Alms bays
	["kora_s", "kora_sw"], ["kora_sw", "kora_w_s"], ["kora_w_s", "kora_w"],
	["kora_w", "kora_w_n"], ["kora_w_n", "kora_nw"], ["kora_nw", "kora_n"],
	["kora_n", "kora_ne"], ["kora_ne", "kora_e_n"], ["kora_e_n", "kora_e"],
	["kora_e", "kora_e_s"], ["kora_e_s", "kora_se"], ["kora_se", "kora_s"],
	["kora_s", "honey_niche"], ["kora_s", "great_wheel"],

	# Zone III Cardinal Portals + Inner Ring
	["kora_s", "sanctum_s"], ["kora_w", "sanctum_w"], ["kora_n", "sanctum_n"], ["kora_e", "sanctum_e"],
	["sanctum_s", "sanctum_w"], ["sanctum_w", "sanctum_n"], ["sanctum_n", "sanctum_e"], ["sanctum_e", "sanctum_s"],
	["sanctum_s", "mirror_s"], ["sanctum_n", "mirror_n"], ["mirror_s", "sanctum_w"], ["mirror_s", "sanctum_e"],
	["mirror_n", "sanctum_w"], ["mirror_n", "sanctum_e"],

	# Zone IV Twin Stairs + Upper Horseshoe Gallery
	["kora_w_s", "watch_w_bot"], ["watch_w_bot", "watch_w_top"],
	["watch_w_top", "watch_w_walk"], ["watch_w_top", "meridian_w"],
	["meridian_w", "meridian_mid"], ["meridian_mid", "meridian_e"],
	["meridian_e", "watch_e_top"], ["watch_e_top", "chart_room"],
	["kora_e_s", "watch_e_bot"], ["watch_e_bot", "watch_e_top"],

	# Zone V Singers' Amphitheater
	["kora_w_n", "shell_mid"], ["kora_w", "shell_mid"],
	["shell_mid", "shell_steps"], ["shell_steps", "baffle_bay"],
	["shell_mid", "singers_vest"], ["singers_vest", "kora_nw"],

	# Zone VI Grammarians' House
	["kora_n", "study_mid"], ["study_mid", "study_east"],
	["study_east", "dairy_mid"], ["kora_ne", "dairy_mid"],
	["kora_e_n", "cells_mid"], ["dairy_mid", "cells_mid"],

	# Zone VII Villa Pavilion Annex
	["cistern_mid", "villa_tea"], ["villa_tea", "villa_parley"],
	["kora_e", "villa_link"], ["villa_link", "villa_parley"],

	# Zone VIII Sub-Megalith Resonator Crypt Loop
	["kora_nw", "crypt_top"], ["crypt_top", "crypt_bot"],
	["crypt_bot", "crypt_north"], ["crypt_north", "crypt_mid"],
	["crypt_north", "crypt_chest"], ["crypt_mid", "crypt_root2"],
	["crypt_mid", "crypt_chest"], ["crypt_root2", "drain_mid"],
	["drain_mid", "drain_top"], ["drain_top", "weir_mid"],
]

## Seats with exact facing yaw & 10-14 cm forward offset from backrest (ZERO chair clipping!).
const SEATS := {
	# Orchard Forecourt stone benches (facing North toward the Pilgrims' Stair & Megaliths!)
	"orch_1":  {"at": Vector3(-13.3, 0.0, 41.8), "yaw": PI, "node": "orchard_w"},
	"orch_2":  {"at": Vector3(-11.9, 0.0, 41.8), "yaw": PI, "node": "orchard_w"},
	"orch_3":  {"at": Vector3( 11.9, 0.0, 41.8), "yaw": PI, "node": "orchard_e"},
	"orch_4":  {"at": Vector3( 13.3, 0.0, 41.8), "yaw": PI, "node": "orchard_e"},

	# Singers' Acoustic Amphitheater tiered benches (facing East +X toward the Three Megaliths!)
	"sing_1":  {"at": Vector3(-28.4, 2.4, -7.8), "yaw": PI * 0.5, "node": "shell_steps"},
	"sing_2":  {"at": Vector3(-28.4, 2.4, -5.8), "yaw": PI * 0.5, "node": "shell_steps"},
	"sing_3":  {"at": Vector3(-28.4, 2.4, -3.2), "yaw": PI * 0.5, "node": "shell_steps"},
	"sing_4":  {"at": Vector3(-28.4, 2.4, -1.2), "yaw": PI * 0.5, "node": "shell_steps"},
	"sing_5":  {"at": Vector3(-31.6, 2.9, -6.5), "yaw": PI * 0.5, "node": "shell_steps"},
	"sing_6":  {"at": Vector3(-31.6, 2.9, -2.5), "yaw": PI * 0.5, "node": "shell_steps"},

	# Temple Grammarians' Study writing benches (facing North -Z at desks with knee clearance!)
	"study_1": {"at": Vector3(-4.2, 2.4, -27.2), "yaw": PI, "node": "study_mid"},
	"study_2": {"at": Vector3(-2.4, 2.4, -27.2), "yaw": PI, "node": "study_mid"},
	"study_3": {"at": Vector3( 2.4, 2.4, -27.2), "yaw": PI, "node": "study_east"},
	"study_4": {"at": Vector3( 4.2, 2.4, -27.2), "yaw": PI, "node": "study_east"},

	# Merchant Summer-Villa Tea Pavilion cushions/benches around gilded Tea Samovar!
	"villa_1": {"at": Vector3(31.2, 1.2, 21.1), "yaw": 0.0,       "node": "villa_tea"},
	"villa_2": {"at": Vector3(34.8, 1.2, 21.1), "yaw": 0.0,       "node": "villa_tea"},
	"villa_3": {"at": Vector3(31.2, 1.2, 24.3), "yaw": PI,        "node": "villa_tea"},
	"villa_4": {"at": Vector3(34.8, 1.2, 24.3), "yaw": PI,        "node": "villa_tea"},
}

## Dispersed active work slots so zero rooms ever cluster idle NPCs in one spot!
const STATION_SLOTS := {
	"gate_south":   [Vector3(-4.2, 0.0, 41.5), Vector3(4.2, 0.0, 41.5), Vector3(-1.5, 0.0, 43.0), Vector3(2.2, 0.0, 43.0)],
	"orchard_w":    [Vector3(-12.8, 0.0, 35.5), Vector3(-12.6, 0.0, 38.2), Vector3(-4.6, 0.0, 37.2)],
	"orchard_mid":  [Vector3(-4.2, 0.0, 35.5), Vector3(4.2, 0.0, 35.5), Vector3(0.0, 0.0, 37.5)],
	"orchard_e":    [Vector3(12.6, 0.0, 35.5), Vector3(12.8, 0.0, 38.2), Vector3(4.6, 0.0, 37.2)],
	"weir_mid":     [Vector3(-20.4, 0.0, 24.4), Vector3(-20.2, 0.0, 27.9), Vector3(-14.6, 0.0, 24.4), Vector3(-13.3, 0.0, 22.3), Vector3(-19.2, 0.0, 22.6), Vector3(-19.6, 0.0, 29.8), Vector3(-14.6, 0.0, 27.8), Vector3(-15.8, 0.0, 29.0)],
	"cistern_mid":  [Vector3(15.5, 0.0, 24.8), Vector3(19.2, 0.0, 27.2), Vector3(16.8, 0.0, 29.2)],
	"kora_s":       [Vector3(-4.8, 2.4, 16.4), Vector3(4.8, 2.4, 16.4), Vector3(-1.8, 2.4, 17.6), Vector3(2.2, 2.4, 17.6), Vector3(-9.6, 2.4, 16.8)],
	"kora_sw":      [Vector3(-15.8, 2.4, 15.6), Vector3(-13.4, 2.4, 18.2), Vector3(-11.4, 2.4, 16.2)],
	"kora_w_s":     [Vector3(-15.2, 2.4, 8.2), Vector3(-14.4, 2.4, 5.2)],
	"kora_w":       [Vector3(-15.2, 2.4, 1.2), Vector3(-14.6, 2.4, -1.8)],
	"kora_w_n":     [Vector3(-15.2, 2.4, -6.0), Vector3(-14.4, 2.4, -9.2)],
	"kora_nw":      [Vector3(-14.8, 2.4, -16.8), Vector3(-12.2, 2.4, -17.2)],
	"kora_n":       [Vector3(-4.8, 2.4, -17.0), Vector3(4.8, 2.4, -17.0), Vector3(0.0, 2.4, -17.6)],
	"kora_ne":      [Vector3(14.8, 2.4, -16.8), Vector3(11.8, 2.4, -17.2)],
	"kora_e_n":     [Vector3(15.2, 2.4, -6.2), Vector3(14.6, 2.4, -9.0)],
	"kora_e":       [Vector3(15.2, 2.4, 1.5), Vector3(14.6, 2.4, -1.6)],
	"kora_e_s":     [Vector3(15.2, 2.4, 8.0), Vector3(14.5, 2.4, 5.2)],
	"kora_se":      [Vector3(14.8, 2.4, 16.8), Vector3(12.2, 2.4, 17.4)],
	"honey_niche":  [Vector3(-8.4, 2.4, 15.0), Vector3(-6.2, 2.4, 15.0)],
	"great_wheel":  [Vector3(7.4, 2.4, 15.4), Vector3(9.8, 2.4, 15.4)],
	"sanctum_s":    [Vector3(-4.2, 2.8, 6.8), Vector3(4.2, 2.8, 6.8), Vector3(-1.8, 2.8, 8.4), Vector3(1.8, 2.8, 8.4)],
	"sanctum_w":    [Vector3(-8.8, 2.8, -2.5), Vector3(-8.8, 2.8, 2.5), Vector3(-7.6, 2.8, -5.2)],
	"sanctum_n":    [Vector3(-4.2, 2.8, -8.8), Vector3(4.2, 2.8, -8.8), Vector3(0.0, 2.8, -10.2)],
	"sanctum_e":    [Vector3(8.8, 2.8, -2.5), Vector3(8.8, 2.8, 2.5), Vector3(7.6, 2.8, -5.2)],
	"mirror_s":     [Vector3(-2.6, 2.8, 4.2), Vector3(2.6, 2.8, 4.2)],
	"mirror_n":     [Vector3(-2.8, 2.8, -3.4), Vector3(2.8, 2.8, -3.4)],
	"meridian_mid": [Vector3(-2.6, 6.8, 16.4), Vector3(2.6, 6.8, 16.4), Vector3(0.0, 6.8, 17.8)],
	"meridian_w":   [Vector3(-9.5, 6.8, 16.2), Vector3(-5.8, 6.8, 17.2)],
	"meridian_e":   [Vector3(9.5, 6.8, 16.2), Vector3(5.8, 6.8, 17.2)],
	"chart_room":   [Vector3(14.8, 6.8, -2.4), Vector3(14.8, 6.8, 2.6), Vector3(14.5, 6.8, -6.5)],
	"watch_w_walk": [Vector3(-15.0, 6.8, -2.5), Vector3(-15.0, 6.8, 3.2)],
	"shell_mid":    [Vector3(-23.5, 2.4, -4.5), Vector3(-25.5, 2.4, -7.2), Vector3(-25.5, 2.4, -1.8)],
	"baffle_bay":   [Vector3(-34.8, 2.4, -1.2), Vector3(-34.8, 2.4, -7.8)],
	"singers_vest": [Vector3(-26.8, 2.4, -17.2), Vector3(-30.5, 2.4, -16.6)],
	"study_mid":    [Vector3(-5.5, 2.4, -24.0), Vector3(0.0, 2.4, -23.5), Vector3(5.2, 2.4, -24.0)],
	"dairy_mid":    [Vector3(16.2, 2.4, -24.8), Vector3(19.6, 2.4, -29.2)],
	"cells_mid":    [Vector3(27.0, 2.4, -12.1), Vector3(25.2, 2.4, -7.6), Vector3(24.6, 2.4, -16.4)],
	"villa_tea":    [Vector3(27.8, 1.2, 25.4), Vector3(38.0, 1.2, 25.2), Vector3(28.2, 1.2, 18.4)],
	"villa_parley": [Vector3(29.8, 1.2, 4.6), Vector3(36.6, 1.2, 5.2), Vector3(39.0, 1.2, 6.8), Vector3(33.0, 1.2, 8.6)],
	"crypt_root2":  [Vector3(-4.2, -3.6, 5.8), Vector3(-7.6, -3.6, 3.5)],
	"crypt_mid":    [Vector3(-1.8, -3.6, -2.2), Vector3(2.2, -3.6, 1.8)],
}
