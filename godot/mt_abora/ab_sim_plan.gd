extends RefCounted
## SIMULATION WALK GRAPH, SEATS, STATION SLOTS & CLOCKWISE 8-SPOKE KORA RING FOR MT. ABORA.
## Every waypoint lies cleanly inside walkable flooded rooms across all 8 zones (-8.4 .. +5.6 m).

const WAYPOINTS := {
	# Zone I: ab_meridian_gate (-3.2 / 0.0 m)
	"switchback_s":   Vector3(  0.0, -3.2,  50.0),
	"switchback_top": Vector3(  0.0,  0.0,  38.5),
	"gate_court":     Vector3(  0.0,  0.0,  29.5),
	"stave_shelter":  Vector3(-18.0,  0.0,  30.0),
	"hoist_deck":     Vector3( 18.0,  0.0,  31.5),

	# Zone II: ab_refuge (0.0 / -0.8 / -2.4 m)
	"refuge_air":     Vector3(-29.0,  0.0,  21.5),
	"refuge_hearth":  Vector3(-31.0, -0.8,   9.5),
	"refuge_s":       Vector3(-31.0, -0.8,   3.0),
	"refuge_alcoves": Vector3(-34.0, -0.8,  -6.5),
	"geothermal_mid": Vector3(-42.0, -2.4,   7.5),

	# Zone III: ab_kora_court (0.0 m) — clockwise 8-spoke lowered-eye Kora ring!
	"kora_1_blue":    Vector3( -9.5,  0.0,  21.5),
	"kora_s_mid":     Vector3(  0.0,  0.0,  20.0),
	"kora_8_green":   Vector3(  9.5,  0.0,  21.5),
	"kora_sw":        Vector3(-18.5,  0.0,  18.5),
	"kora_2_saffron": Vector3(-21.2,  0.0,   9.0),
	"kora_w_mid":     Vector3(-16.5,  0.0,   3.0),
	"kora_3_gold":    Vector3(-21.2,  0.0,  -4.0),
	"kora_nw":        Vector3(-18.5,  0.0, -13.0),
	"kora_4_crimson": Vector3( -9.5,  0.0, -14.6),
	"kora_n_mid":     Vector3(  0.0,  0.0, -13.0),
	"kora_5_violet":  Vector3(  9.5,  0.0, -14.6),
	"kora_ne":        Vector3( 18.5,  0.0, -13.0),
	"kora_6_turq":    Vector3( 21.2,  0.0,  -4.0),
	"kora_e_mid":     Vector3( 16.5,  0.0,   3.0),
	"kora_7_white":   Vector3( 21.2,  0.0,   9.0),
	"kora_se":        Vector3( 18.5,  0.0,  18.5),
	"sundial_s":      Vector3(  0.0,  0.0,   8.0),
	"sundial_n":      Vector3(  0.0,  0.0,  -2.5),

	# Zone IV: ab_wheel_tunnel (-2.4 m)
	"tun_w_top":      Vector3(-14.0,  0.0, -17.0),
	"tun_w_bot":      Vector3(-14.0, -2.4, -24.5),
	"tun_e_top":      Vector3( 14.0,  0.0, -17.0),
	"tun_e_bot":      Vector3( 14.0, -2.4, -24.5),
	"tun_gallery_w":  Vector3( -6.0, -2.4, -24.0),
	"tun_gallery_e":  Vector3(  6.0, -2.4, -24.0),
	"tun_great":      Vector3(  0.0, -2.4, -28.0),
	"tun_whisper":    Vector3(  0.0, -2.4, -32.2),

	# Zone V: ab_dulcimer_rotunda (0.0 m)
	"rotunda_entry":  Vector3(  0.0,  0.0, -38.5),
	"rotunda_w":      Vector3( -9.5,  0.0, -39.0),
	"rotunda_e":      Vector3(  9.5,  0.0, -39.0),
	"rotunda_stage":  Vector3(  0.0,  0.0, -44.0),
	"rotunda_prow":   Vector3(  0.0,  0.0, -52.5),

	# Zone VI: ab_armillary_spire (+5.6 m)
	"spire_w_bot":    Vector3(-21.0,  0.0, -17.0),
	"spire_w_mid":    Vector3(-21.0,  2.8, -28.5),
	"spire_w_top":    Vector3(-19.4,  5.6, -24.5),
	"spire_e_bot":    Vector3( 21.0,  0.0, -17.0),
	"spire_e_mid":    Vector3( 21.0,  2.8, -28.5),
	"spire_e_top":    Vector3( 19.4,  5.6, -24.5),
	"armillary_w":    Vector3( -6.5,  5.6, -22.5),
	"armillary_e":    Vector3(  6.5,  5.6, -22.5),
	"armillary_s":    Vector3(  0.0,  5.6, -18.5),
	"ephemeris_w":    Vector3( -4.8,  5.6, -28.8),
	"ephemeris_e":    Vector3(  5.2,  5.6, -28.8),

	# Zone VII: ab_cloister (0.0 / -1.6 m)
	"cloister_parlor":   Vector3( 31.0,  0.0,  16.0),
	"cloister_workshop": Vector3( 31.0,  0.0,   0.0),
	"cloister_cells":    Vector3( 31.0,  0.0, -13.5),
	"cloister_cellar":   Vector3( 29.5, -1.6, -24.0),

	# Zone VIII: ab_mirror_terrace (-8.4 m)
	"crater_w_top":   Vector3(-18.5,  0.0, -39.0),
	"crater_w_mid":   Vector3(-19.0, -4.2, -51.0),
	"crater_w_bot":   Vector3(-18.5, -8.4, -60.5),
	"crater_e_top":   Vector3( 18.5,  0.0, -39.0),
	"crater_e_mid":   Vector3( 19.0, -4.2, -51.0),
	"crater_e_bot":   Vector3( 18.5, -8.4, -60.5),
	"mirror_w":       Vector3( -6.2, -8.4, -61.5),
	"mirror_mid":     Vector3(  0.0, -8.4, -63.0),
	"mirror_e":       Vector3(  6.2, -8.4, -61.5),
	"lotus_pier":     Vector3(  0.0, -8.4, -73.0),
}

const EDGES: Array[Array] = [
	# Zone I
	["switchback_s", "switchback_top"],
	["switchback_top", "gate_court"],
	["gate_court", "stave_shelter"],
	["gate_court", "hoist_deck"],
	["gate_court", "kora_s_mid"],
	["stave_shelter", "kora_sw"],
	["hoist_deck", "kora_se"],

	# Zone II
	["stave_shelter", "refuge_air"],
	["kora_sw", "refuge_air"],
	["refuge_air", "refuge_hearth"],
	["refuge_hearth", "refuge_s"],
	["refuge_hearth", "geothermal_mid"],
	["refuge_s", "refuge_alcoves"],
	["refuge_alcoves", "kora_3_gold"],
	["refuge_hearth", "kora_2_saffron"],

	# Zone III (Clockwise Kora Ring + Sundial Hub)
	["kora_s_mid", "kora_1_blue"],
	["kora_1_blue", "kora_sw"],
	["kora_sw", "kora_2_saffron"],
	["kora_2_saffron", "kora_w_mid"],
	["kora_w_mid", "kora_3_gold"],
	["kora_3_gold", "kora_nw"],
	["kora_nw", "kora_4_crimson"],
	["kora_4_crimson", "kora_n_mid"],
	["kora_n_mid", "kora_5_violet"],
	["kora_5_violet", "kora_ne"],
	["kora_ne", "kora_6_turq"],
	["kora_6_turq", "kora_e_mid"],
	["kora_e_mid", "kora_7_white"],
	["kora_7_white", "kora_se"],
	["kora_se", "kora_8_green"],
	["kora_8_green", "kora_s_mid"],
	["kora_s_mid", "sundial_s"],
	["sundial_s", "sundial_n"],
	["sundial_n", "kora_n_mid"],
	["kora_w_mid", "sundial_s"],
	["kora_e_mid", "sundial_s"],

	# Zone IV
	["kora_nw", "tun_w_top"],
	["kora_4_crimson", "tun_w_top"],
	["tun_w_top", "tun_w_bot"],
	["tun_w_bot", "tun_gallery_w"],
	["kora_ne", "tun_e_top"],
	["kora_5_violet", "tun_e_top"],
	["tun_e_top", "tun_e_bot"],
	["tun_e_bot", "tun_gallery_e"],
	["tun_gallery_w", "tun_great"],
	["tun_gallery_e", "tun_great"],
	["tun_great", "tun_whisper"],
	["tun_whisper", "rotunda_entry"],

	# Zone V
	["rotunda_entry", "rotunda_w"],
	["rotunda_entry", "rotunda_e"],
	["rotunda_entry", "rotunda_stage"],
	["rotunda_stage", "rotunda_prow"],

	# Zone VI
	["kora_nw", "spire_w_bot"],
	["spire_w_bot", "spire_w_mid"],
	["spire_w_mid", "spire_w_top"],
	["spire_w_top", "armillary_w"],
	["armillary_w", "armillary_s"],
	["armillary_s", "armillary_e"],
	["armillary_w", "ephemeris_w"],
	["ephemeris_w", "ephemeris_e"],
	["ephemeris_e", "armillary_e"],
	["armillary_e", "spire_e_top"],
	["spire_e_top", "spire_e_mid"],
	["spire_e_mid", "spire_e_bot"],
	["spire_e_bot", "kora_ne"],

	# Zone VII
	["kora_se", "cloister_parlor"],
	["kora_7_white", "cloister_parlor"],
	["kora_e_mid", "cloister_workshop"],
	["cloister_parlor", "cloister_workshop"],
	["cloister_workshop", "cloister_cells"],
	["kora_ne", "cloister_cells"],
	["cloister_cells", "cloister_cellar"],

	# Zone VIII
	["rotunda_w", "crater_w_top"],
	["crater_w_top", "crater_w_mid"],
	["crater_w_mid", "crater_w_bot"],
	["crater_w_bot", "mirror_w"],
	["mirror_w", "mirror_mid"],
	["mirror_mid", "mirror_e"],
	["mirror_e", "crater_e_bot"],
	["crater_e_bot", "crater_e_mid"],
	["crater_e_mid", "crater_e_top"],
	["crater_e_top", "rotunda_e"],
	["mirror_mid", "lotus_pier"],
]

## Clockwise 8-spoke pilgrimage circuit order around ab_kora_court!
const KORA_RING: Array[String] = [
	"kora_1_blue",
	"kora_sw",
	"kora_2_saffron",
	"kora_3_gold",
	"kora_nw",
	"kora_4_crimson",
	"kora_5_violet",
	"kora_ne",
	"kora_6_turq",
	"kora_7_white",
	"kora_se",
	"kora_8_green",
]

## Seated benches, chanting cushions & study stools (12 cm forward of backrest -> ZERO backrest clipping!).
const SEATS := {
	# Sunken Refuge Butter-Tea Hearth benches (y = -0.80 m, facing hearth!)
	"hearth_1": {"at": Vector3(-28.4, -0.80,  4.8), "yaw": -PI * 0.5},
	"hearth_2": {"at": Vector3(-28.4, -0.80,  7.0), "yaw": -PI * 0.5},
	"hearth_3": {"at": Vector3(-28.4, -0.80,  9.2), "yaw": -PI * 0.5},
	"hearth_4": {"at": Vector3(-33.8, -0.80,  4.8), "yaw":  PI * 0.5},
	"hearth_5": {"at": Vector3(-33.8, -0.80,  7.0), "yaw":  PI * 0.5},
	"hearth_6": {"at": Vector3(-33.8, -0.80,  9.2), "yaw":  PI * 0.5},

	# Damsel Cantors' Chanting Steps in Dulcimer Rotunda (y = 0.0 m, subtle organic posture variation!)
	"cantor_1": {"at": Vector3( -5.2,  0.00, -40.82), "yaw": PI - 0.22},
	"cantor_2": {"at": Vector3( -3.0,  0.00, -40.82), "yaw": PI - 0.05},
	"cantor_3": {"at": Vector3( -1.0,  0.00, -40.82), "yaw": PI + 0.07},
	"cantor_4": {"at": Vector3(  1.0,  0.00, -40.82), "yaw": PI - 0.08},
	"cantor_5": {"at": Vector3(  3.0,  0.00, -40.82), "yaw": PI + 0.13},
	"cantor_6": {"at": Vector3(  5.2,  0.00, -40.82), "yaw": PI + 0.24},

	# Azure-Dream Steward's Parlor council cushions (y = 0.0 m, facing central low tea table!)
	"council_1": {"at": Vector3( 31.8,  0.00,  14.2), "yaw": 0.0},
	"council_2": {"at": Vector3( 34.4,  0.00,  14.2), "yaw": 0.0},
	"council_3": {"at": Vector3( 31.8,  0.00,  18.8), "yaw": PI},
	"council_4": {"at": Vector3( 34.4,  0.00,  18.8), "yaw": PI},

	# Cantors' Stringing Workshop benches (y = 0.0 m)
	"bench_1": {"at": Vector3( 32.8,  0.00,  1.52), "yaw": PI},
	"bench_2": {"at": Vector3( 35.2,  0.00,  1.52), "yaw": PI},

	# History Monk's +5.6 m Ephemeris Desk stool (pulled right up to the ledger & 8th calibration vane box!)
	"ephem_1": {"at": Vector3( -4.8,  5.60, -29.18), "yaw": PI},
}

## Multi-slot spread per node so citizens NEVER stack on one point!
const STATION_SLOTS := {
	"switchback_s": [
		Vector3(-2.6, -3.2, 49.0), Vector3(-0.4, -3.2, 48.2), Vector3( 1.8, -3.2, 47.6),
		Vector3(-4.2, -3.2, 50.6), Vector3(-1.4, -3.2, 51.0),
	],
	"gate_court": [
		Vector3(-4.2, 0.0, 27.4), Vector3(-1.4, 0.0, 28.4), Vector3( 3.2, 0.0, 28.8),
		Vector3(-2.4, 0.0, 31.2), Vector3( 2.4, 0.0, 31.2), Vector3( 5.0, 0.0, 26.8),
	],
	"stave_shelter": [
		Vector3(-15.5, 0.0, 29.5), Vector3(-18.5, 0.0, 31.5), Vector3(-20.5, 0.0, 28.5),
	],
	"hoist_deck": [
		Vector3(16.6, 0.0, 35.8), Vector3(20.4, 0.0, 35.6), Vector3(17.8, 0.0, 32.8),
	],
	"refuge_hearth": [
		Vector3(-30.4, -0.8, 9.6), Vector3(-27.0, -0.8, 10.7), Vector3(-30.4, -0.8, 9.6),
		Vector3(-27.0, -0.8, 10.7), Vector3(-35.4, -0.8, 4.6), Vector3(-31.2, -0.8, 1.8),
	],
	"refuge_alcoves": [
		Vector3(-29.0, -0.8, -6.5), Vector3(-33.0, -0.8, -6.5), Vector3(-37.0, -0.8, -6.5),
		Vector3(-41.0, -0.8, -6.5), Vector3(-31.0, -0.8, -4.5), Vector3(-39.0, -0.8, -4.5),
	],
	"geothermal_mid": [
		Vector3(-40.2, -2.4, 3.6), Vector3(-43.6, -2.4, 9.4), Vector3(-41.8, -2.4, 3.25),
	],
	# Clockwise Lowered-Eye Kora Circumambulation Procession RIGHT ON the r=13.8..15.2 m Travertine Ring!
	"kora_1_blue": [
		Vector3(-5.8, 0.0, 16.4), Vector3(-7.6, 0.0, 15.2), Vector3(-4.2, 0.0, 17.2),
	],
	"kora_sw": [
		Vector3(-10.8, 0.0, 12.8), Vector3(-12.2, 0.0, 11.2), Vector3(-9.4, 0.0, 14.0),
	],
	"kora_2_saffron": [
		Vector3(-13.8, 0.0, 7.6), Vector3(-14.6, 0.0, 5.6), Vector3(-13.2, 0.0, 9.4),
	],
	"kora_3_gold": [
		Vector3(-14.6, 0.0, -0.8), Vector3(-13.8, 0.0, -3.2), Vector3(-14.8, 0.0, 1.6),
	],
	"kora_nw": [
		Vector3(-11.8, 0.0, -6.8), Vector3(-10.2, 0.0, -8.4), Vector3(-12.8, 0.0, -5.2),
	],
	"kora_4_crimson": [
		Vector3(-6.4, 0.0, -10.4), Vector3(-4.0, 0.0, -11.4), Vector3(-8.2, 0.0, -9.4),
	],
	"kora_5_violet": [
		Vector3( 3.8, 0.0, -11.4), Vector3( 6.4, 0.0, -10.4), Vector3( 1.2, 0.0, -11.8),
	],
	"kora_ne": [
		Vector3(10.2, 0.0, -8.4), Vector3(11.8, 0.0, -6.8), Vector3( 8.6, 0.0, -9.4),
	],
	"kora_6_turq": [
		Vector3(13.8, 0.0, -3.0), Vector3(14.6, 0.0, -0.6), Vector3(13.0, 0.0, -5.0),
	],
	"kora_7_white": [
		Vector3(14.6, 0.0, 5.6), Vector3(13.8, 0.0, 7.8), Vector3(14.8, 0.0, 2.8),
	],
	"kora_se": [
		Vector3(11.8, 0.0, 11.4), Vector3(10.2, 0.0, 13.0), Vector3(12.8, 0.0, 9.8),
	],
	"kora_8_green": [
		Vector3( 6.2, 0.0, 16.0), Vector3( 3.8, 0.0, 17.0), Vector3( 8.2, 0.0, 14.8),
	],
	"sundial_s": [
		Vector3(-5.2, 0.0, 8.2), Vector3( 5.2, 0.0, 8.2), Vector3(-3.0, 0.0, 10.6),
		Vector3( 3.0, 0.0, 10.6), Vector3(-6.8, 0.0, 4.8), Vector3( 6.8, 0.0, 4.8),
	],
	"sundial_n": [
		Vector3(-5.0, 0.0, -2.2), Vector3( 5.0, 0.0, -2.2), Vector3(-2.8, 0.0, -5.2),
		Vector3( 2.8, 0.0, -5.2),
	],
	# Tunnel pilgrims stand right along the 16 brass prayer-drum banks spinning wheels (NOT single-file on runner!)
	"tun_gallery_w": [
		Vector3(-7.0, -2.4, -18.35), Vector3(-4.6, -2.4, -18.35), Vector3(-5.8, -2.4, -20.8),
	],
	"tun_gallery_e": [
		Vector3( 7.0, -2.4, -18.35), Vector3( 4.6, -2.4, -18.35), Vector3( 5.8, -2.4, -20.8),
	],
	"tun_great": [
		Vector3(-2.4, -2.4, -25.8), Vector3( 2.4, -2.4, -25.8), Vector3( 0.0, -2.4, -27.2),
	],
	"rotunda_stage": [
		Vector3(-4.5, 0.0, -45.5), Vector3( 4.5, 0.0, -45.5), Vector3(-6.5, 0.0, -48.5),
		Vector3( 6.5, 0.0, -48.5), Vector3(-3.5, 0.0, -50.8), Vector3( 3.5, 0.0, -50.8),
	],
	"armillary_w": [
		Vector3(-7.2, 5.6, -21.5), Vector3(-5.0, 5.6, -24.5), Vector3(-9.5, 5.6, -22.5),
	],
	"armillary_e": [
		Vector3( 7.2, 5.6, -21.5), Vector3( 5.0, 5.6, -24.5), Vector3( 9.5, 5.6, -22.5),
	],
	"ephemeris_w": [
		Vector3(-6.2, 5.6, -28.8), Vector3(-2.6, 5.6, -28.8),
	],
	"ephemeris_e": [
		Vector3( 3.2, 5.6, -28.8), Vector3( 7.2, 5.6, -28.8),
	],
	"cloister_parlor": [
		Vector3(40.2, 0.0, 11.4), Vector3(28.2, 0.0, 12.1), Vector3(36.8, 0.0, 9.8),
		Vector3(27.4, 0.0, 20.6),
	],
	"cloister_workshop": [
		Vector3(29.8, 0.0, -3.2), Vector3(37.2, 0.0, -3.6), Vector3(38.6, 0.0, 2.4),
	],
	"cloister_cells": [
		Vector3(28.5, 0.0, -13.5), Vector3(33.5, 0.0, -13.5), Vector3(38.5, 0.0, -13.5),
		Vector3(31.0, 0.0, -10.5), Vector3(36.0, 0.0, -10.5),
	],
	"cloister_cellar": [
		Vector3(28.0, -1.6, -24.5), Vector3(32.0, -1.6, -24.5),
	],
	"mirror_mid": [
		Vector3(-4.2, -8.4, -62.2), Vector3( 4.2, -8.4, -62.2), Vector3(-9.2, -8.4, -63.0),
		Vector3( 9.2, -8.4, -63.0), Vector3(-4.8, -8.4, -66.8), Vector3( 4.8, -8.4, -66.8),
	],
	"lotus_pier": [
		Vector3(-5.2, -8.4, -71.8), Vector3( 5.2, -8.4, -71.8), Vector3(-3.0, -8.4, -75.6),
		Vector3( 3.0, -8.4, -75.6), Vector3(-6.4, -8.4, -75.0), Vector3( 6.4, -8.4, -75.0),
	],
}
