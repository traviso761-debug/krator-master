extends RefCounted
## SEKRIḌ CRIMSON MONASTERY WALK GRAPH, SEATS & WORK STATIONS (2026-12-30).
## Every waypoint, Kora ring station, work slot, and seat lies strictly inside walkable floors of sk_plan.gd.
## Includes the unbroken 12-station clockwise Eyes-Open Kora ring around the 16 m Rayed-Eye Quadrangle!

const WAYPOINTS := {
	# Zone I: wadi_pilgrim_gate (y = 0.0)
	"quay_south":      Vector3(  0.0,  0.0,  42.0),
	"quay_west":       Vector3(-12.0,  0.0,  42.0),
	"quay_east":       Vector3( 12.0,  0.0,  42.0),
	"chorten_e":       Vector3( -9.5,  0.0,  38.5),
	"pishtaq_gate":    Vector3(  0.0,  0.0,  31.6),
	"askari_post":     Vector3(-20.0,  0.0,  26.5),
	"hospice_mid":     Vector3( 20.0,  0.0,  26.5),
	"stair_foot":      Vector3(  0.0,  0.0,  26.2),
	"stair_top":       Vector3(  0.0,  1.8,  20.0),

	# Zone II: open_kora_court (y = +1.8) — 12-station Clockwise Eyes-Open Kora Ring!
	"kora_s":          Vector3(  0.0,  1.8,  15.0),
	"kora_sw":         Vector3(-15.0,  1.8,  15.0),
	"kora_w_s":        Vector3(-15.0,  1.8,   6.0),
	"kora_w":          Vector3(-15.0,  1.8,  -2.0),
	"kora_w_n":        Vector3(-15.0,  1.8, -12.0),
	"kora_nw":         Vector3( -8.0,  1.8, -14.0),
	"kora_n_w":        Vector3( -8.0,  1.8,  -9.5),
	"kora_n_e":        Vector3(  8.0,  1.8,  -9.5),
	"kora_ne":         Vector3(  8.0,  1.8, -14.0),
	"kora_e_n":        Vector3( 15.0,  1.8, -12.0),
	"kora_e":          Vector3( 15.0,  1.8,  -2.0),
	"kora_e_s":        Vector3( 15.4,  1.8,   5.2),
	"kora_se":         Vector3( 15.0,  1.8,  15.0),
	"quad_s":          Vector3(  0.0,  1.8,   9.2),
	"quad_w":          Vector3( -9.2,  1.8,   0.0),
	"quad_n":          Vector3(  0.0,  1.8,  -9.2),
	"quad_e":          Vector3(  9.2,  1.8,   0.0),

	# Zone III: victory_dukhang (y = +2.4)
	"narthex_mid":     Vector3(  0.0,  2.4, -14.0),
	"dukhang_s":       Vector3(  0.0,  2.4, -17.8),
	"dukhang_w":       Vector3( -6.5,  2.4, -22.0),
	"dukhang_e":       Vector3(  6.5,  2.4, -22.0),
	"dukhang_n":       Vector3(  0.0,  2.4, -29.5),
	"statue_apse":     Vector3(  0.0,  2.4, -32.4),
	"west_vest":       Vector3(-11.0,  2.4, -35.0),

	# Zone IV: trophy_reliquary (y = +2.4)
	"trophy_entry":    Vector3(-23.0,  2.4,  -2.0),
	"trophy_alcove":   Vector3(-32.0,  2.4,  -2.0),
	"reliquary_e":     Vector3(-17.5,  2.4, -22.0),
	"reliquary_mid":   Vector3(-24.0,  2.4, -22.0),
	"reliquary_w":     Vector3(-32.0,  2.4, -22.0),
	"archive_mid":     Vector3(-24.0,  2.4, -31.0),

	# Zone V: scriptorium_monastery (y = +2.4 & +7.2)
	"abbot_tea":       Vector3( 25.0,  2.4,  -2.0),
	"workshop_mid":    Vector3( 22.0,  2.4, -19.5),
	"refectory_mid":   Vector3( 22.0,  2.4, -31.5),
	"east_st_bot":     Vector3( 33.5,  2.4,  -6.0),
	"east_st_mid":     Vector3( 35.0,  4.8, -13.5),
	"east_st_top":     Vector3( 34.5,  7.2,  -5.5),
	"dorm_mid":        Vector3( 25.0,  7.2,  -6.0),
	"dorm_n":          Vector3( 25.0,  7.2, -18.0),

	# Zone VI: heliograph_belfry (y = +7.2 & +14.8)
	"signal_landing":  Vector3( 25.0,  7.2,  11.0),
	"belfry_st_bot":   Vector3( 33.5,  7.2,  11.0),
	"belfry_st_mid":   Vector3( 35.0, 13.6,   6.3),
	"belfry_st_top":   Vector3( 33.5, 14.8,  11.2),
	"belfry_deck":     Vector3( 25.0, 14.8,  11.0),

	# Zone VII: rift_bearing_vault (y = -3.4)
	"bearing_mid":     Vector3(  0.0, -3.4,   4.5),
	"bearing_n":       Vector3(  0.0, -3.4,  -6.5),
	"bearing_w":       Vector3( -8.5, -3.4,   0.0),
	"bearing_e":       Vector3(  8.5, -3.4,   0.0),
	"beacon_study":    Vector3( 18.0, -3.4,   0.0),
	"crypt_e_bot":     Vector3( 20.0, -3.4,   7.5),
	"crypt_e_top":     Vector3( 22.0,  0.0,  17.5),

	# Zone VIII: wadi_memorial_crypt (y = -3.4)
	"crypt_nw_top":    Vector3(-11.4,  2.4, -38.8),
	"crypt_nw_mid":    Vector3(-10.0, -0.5, -45.0),
	"crypt_nw_bot":    Vector3( -8.0, -3.4, -37.2),
	"cistern_n":       Vector3(  0.0, -3.4, -29.0),
	"cistern_s":       Vector3(  0.0, -3.4, -15.0),
	"cistern_e":       Vector3(  7.8, -3.4, -22.0),
	"cistern_w":       Vector3( -7.8, -3.4, -22.0),
	"proof_vault":     Vector3(-18.5, -3.4, -22.0),
}

## Strict CLOCKWISE pilgrimage circuit around the sunlit 16 m Rayed-Eye Quadrangle!
const KORA_RING: Array[String] = [
	"quad_s", "kora_sw", "kora_w_s", "quad_w", "kora_w_n", "kora_nw",
	"quad_n", "kora_ne", "kora_e_n", "quad_e", "kora_e_s", "kora_se",
]

const EDGES: Array[Array] = [
	# Zone I
	["quay_south", "quay_west"], ["quay_south", "quay_east"], ["quay_south", "pishtaq_gate"],
	["quay_west", "chorten_e"], ["chorten_e", "pishtaq_gate"], ["quay_west", "askari_post"],
	["pishtaq_gate", "askari_post"], ["pishtaq_gate", "stair_foot"], ["pishtaq_gate", "hospice_mid"],
	["quay_east", "hospice_mid"], ["stair_foot", "hospice_mid"], ["stair_foot", "stair_top"],
	["stair_top", "kora_s"],

	# Zone II Open-Kora Quadrangle & Watch Cloisters
	["kora_s", "kora_sw"], ["kora_s", "kora_se"], ["kora_s", "quad_s"],
	["kora_sw", "kora_w_s"], ["kora_w_s", "kora_w"], ["kora_w", "kora_w_n"], ["kora_w_n", "kora_nw"],
	["kora_se", "kora_e_s"], ["kora_e_s", "kora_e"], ["kora_e", "kora_e_n"], ["kora_e_n", "kora_ne"],
	["quad_s", "quad_w"], ["quad_w", "quad_n"], ["quad_n", "quad_e"], ["quad_e", "quad_s"],
	["kora_w", "quad_w"], ["kora_e", "quad_e"], ["kora_nw", "quad_n"], ["kora_ne", "quad_n"],
	["kora_nw", "kora_n_w"], ["kora_n_w", "quad_n"], ["kora_ne", "kora_n_e"], ["kora_n_e", "quad_n"],

	# Zone III Dukhang
	["quad_n", "narthex_mid"], ["kora_nw", "narthex_mid"], ["kora_ne", "narthex_mid"],
	["narthex_mid", "dukhang_s"], ["dukhang_s", "dukhang_w"], ["dukhang_s", "dukhang_e"],
	["dukhang_w", "dukhang_n"], ["dukhang_e", "dukhang_n"], ["dukhang_n", "statue_apse"],
	["dukhang_n", "west_vest"], ["statue_apse", "west_vest"],

	# Zone IV Trophy Reliquary & Locked Acoustic Archive
	["kora_w", "trophy_entry"], ["trophy_entry", "trophy_alcove"],
	["trophy_entry", "reliquary_mid"], ["trophy_alcove", "reliquary_w"],
	["dukhang_w", "reliquary_e"], ["reliquary_e", "reliquary_mid"], ["reliquary_mid", "reliquary_w"],
	["reliquary_mid", "archive_mid"], ["west_vest", "archive_mid"],

	# Zone V Scriptorium, Tea Cloister, Kitchen & Upper Dormitory
	["kora_e", "abbot_tea"], ["abbot_tea", "workshop_mid"], ["dukhang_e", "workshop_mid"],
	["workshop_mid", "refectory_mid"], ["dukhang_e", "refectory_mid"],
	["abbot_tea", "east_st_bot"], ["east_st_bot", "east_st_mid"], ["east_st_mid", "east_st_top"],
	["east_st_top", "dorm_mid"], ["dorm_mid", "dorm_n"],

	# Zone VI Speculum Heliograph Belfry
	["dorm_mid", "signal_landing"], ["signal_landing", "belfry_st_bot"],
	["belfry_st_bot", "belfry_st_mid"], ["belfry_st_mid", "belfry_st_top"],
	["belfry_st_top", "belfry_deck"],

	# Zone VII & VIII Subterranean Loop
	["west_vest", "crypt_nw_top"], ["crypt_nw_top", "crypt_nw_mid"], ["crypt_nw_mid", "crypt_nw_bot"],
	["crypt_nw_bot", "cistern_n"], ["cistern_n", "cistern_w"], ["cistern_n", "cistern_e"],
	["cistern_w", "cistern_s"], ["cistern_e", "cistern_s"], ["cistern_w", "proof_vault"],
	["cistern_s", "bearing_n"], ["bearing_n", "bearing_w"], ["bearing_n", "bearing_e"],
	["bearing_w", "bearing_mid"], ["bearing_e", "bearing_mid"],
	["bearing_e", "beacon_study"], ["beacon_study", "crypt_e_bot"],
	["crypt_e_bot", "crypt_e_top"], ["crypt_e_top", "hospice_mid"],
]

## Seated positions with exact facing yaw & knee clearance (ZERO furniture clipping!)
const SEATS := {
	# Dukhang Dawn-to-Dusk Eyes-Open Chant Vigil cushions (facing North -Z toward Oath-Stone & Statue!)
	"vigil_1": {"at": Vector3(-4.2, 2.4, -19.4), "yaw": PI, "node": "dukhang_w"},
	"vigil_2": {"at": Vector3(-4.2, 2.4, -22.0), "yaw": PI, "node": "dukhang_w"},
	"vigil_3": {"at": Vector3(-4.2, 2.4, -24.6), "yaw": PI, "node": "dukhang_w"},
	"vigil_4": {"at": Vector3(-4.2, 2.4, -27.2), "yaw": PI, "node": "dukhang_w"},
	"vigil_5": {"at": Vector3( 4.2, 2.4, -19.4), "yaw": PI, "node": "dukhang_e"},
	"vigil_6": {"at": Vector3( 4.2, 2.4, -22.0), "yaw": PI, "node": "dukhang_e"},
	"vigil_7": {"at": Vector3( 4.2, 2.4, -24.6), "yaw": PI, "node": "dukhang_e"},
	"vigil_8": {"at": Vector3( 4.2, 2.4, -27.2), "yaw": PI, "node": "dukhang_e"},

	# Abbot's Tea Cloister audience cushions (facing across Abbot's butter-tea table!)
	"tea_1":   {"at": Vector3(24.2, 2.4, -6.4),  "yaw": 0.0, "node": "abbot_tea"},
	"tea_2":   {"at": Vector3(25.8, 2.4, -6.4),  "yaw": 0.0, "node": "abbot_tea"},
	"tea_3":   {"at": Vector3(24.2, 2.4, -3.6),  "yaw": PI,  "node": "abbot_tea"},
	"tea_4":   {"at": Vector3(25.8, 2.4, -3.6),  "yaw": PI,  "node": "abbot_tea"},

	# Monastic Butter-Tea Refectory legged benches (exact alignment on 0.46 m cedar planks!)
	"ref_1":   {"at": Vector3(18.2, 2.4, -31.65), "yaw": PI,  "node": "refectory_mid"},
	"ref_2":   {"at": Vector3(19.5, 2.4, -31.65), "yaw": PI,  "node": "refectory_mid"},
	"ref_3":   {"at": Vector3(20.8, 2.4, -31.65), "yaw": PI,  "node": "refectory_mid"},
	"ref_4":   {"at": Vector3(18.2, 2.4, -34.75), "yaw": 0.0, "node": "refectory_mid"},
	"ref_5":   {"at": Vector3(19.5, 2.4, -34.75), "yaw": 0.0, "node": "refectory_mid"},
	"ref_6":   {"at": Vector3(20.8, 2.4, -34.75), "yaw": 0.0, "node": "refectory_mid"},

	# Mirror-Polishing Workshop active craft seats (craftsman's stool at treadle bench + north inspection bench!)
	"ws_stool": {"at": Vector3(21.56, 2.4, -21.08), "yaw": PI,  "node": "workshop_mid"},
	"ws_bench": {"at": Vector3(26.40, 2.4, -25.40), "yaw": 0.0, "node": "workshop_mid"},
}

## Dispersed active work slots so NPCs never pile onto one point!
const STATION_SLOTS := {
	"quay_south":    [Vector3(-4.5, 0.0, 41.5), Vector3(4.5, 0.0, 41.5), Vector3(-2.0, 0.0, 43.2), Vector3(2.5, 0.0, 43.2)],
	"quay_west":     [Vector3(-15.5, 0.0, 41.5), Vector3(-11.0, 0.0, 42.8), Vector3(-16.0, 0.0, 36.2)],
	"quay_east":     [Vector3(10.5, 0.0, 41.5), Vector3(15.5, 0.0, 42.5), Vector3(11.5, 0.0, 35.5)],
	"chorten_e":     [Vector3(-8.5, 0.0, 38.5), Vector3(-10.0, 0.0, 35.5)],
	"askari_post":   [Vector3(-17.8, 0.0, 26.8), Vector3(-22.2, 0.0, 26.8), Vector3(-20.0, 0.0, 29.0)],
	"hospice_mid":   [Vector3(19.0, 0.0, 25.0), Vector3(22.2, 0.0, 27.8), Vector3(18.0, 0.0, 29.5)],
	"kora_s":        [Vector3(-5.0, 1.8, 15.0), Vector3(5.0, 1.8, 15.0), Vector3(0.0, 1.8, 15.5)],
	"kora_sw":       [Vector3(-14.8, 1.8, 14.5), Vector3(-12.5, 1.8, 15.8)],
	"kora_se":       [Vector3( 14.8, 1.8, 14.5), Vector3( 12.5, 1.8, 15.8)],
	"kora_w":        [Vector3(-14.8, 1.8,  1.2), Vector3(-15.2, 1.8, -3.5)],
	"kora_e":        [Vector3( 14.8, 1.8,  1.2), Vector3( 15.2, 1.8, -3.5)],
	"kora_nw":       [Vector3( -6.2, 1.8, -13.6), Vector3( -9.8, 1.8, -13.6)],
	"kora_ne":       [Vector3(  6.2, 1.8, -13.6), Vector3(  9.8, 1.8, -13.6)],
	"quad_s":        [Vector3(-4.0, 1.8,  9.2), Vector3(4.0, 1.8,  9.2), Vector3(0.0, 1.8,  6.2)],
	"quad_w":        [Vector3(-9.2, 1.8,  3.5), Vector3(-9.2, 1.8, -3.5)],
	"quad_n":        [Vector3(-4.0, 1.8, -9.2), Vector3(4.0, 1.8, -9.2), Vector3(0.0, 1.8, -6.4)],
	"quad_e":        [Vector3( 9.2, 1.8,  3.5), Vector3( 9.2, 1.8, -3.5)],
	"dukhang_s":     [Vector3(-2.6, 2.4, -18.0), Vector3(2.6, 2.4, -18.0)],
	"dukhang_w":     [Vector3(-7.0, 2.4, -20.5), Vector3(-7.0, 2.4, -24.5), Vector3(-9.8, 2.4, -22.0)],
	"dukhang_e":     [Vector3( 7.0, 2.4, -20.5), Vector3( 7.0, 2.4, -24.5), Vector3( 9.8, 2.4, -22.0)],
	"dukhang_n":     [Vector3(-3.2, 2.4, -29.8), Vector3(3.2, 2.4, -29.8), Vector3(0.0, 2.4, -28.6)],
	"statue_apse":   [Vector3(-2.6, 2.4, -32.4), Vector3(2.6, 2.4, -32.4)],
	"trophy_entry":  [Vector3(-22.5, 2.4, -2.5), Vector3(-24.2, 2.4,  0.2)],
	"reliquary_mid": [Vector3(-24.2, 2.4, -21.0), Vector3(-27.2, 2.4, -22.0), Vector3(-19.2, 2.4, -20.2), Vector3(-23.0, 2.4, -24.2)],
	"archive_mid":   [Vector3(-24.0, 2.4, -30.8), Vector3(-27.5, 2.4, -31.2)],
	"abbot_tea":     [Vector3( 22.0, 2.4, -2.0), Vector3( 27.5, 2.4, -2.2), Vector3( 25.0, 2.4,  0.8)],
	"workshop_mid":  [Vector3( 19.0, 2.4, -24.6), Vector3( 25.2, 2.4, -19.5), Vector3( 28.4, 2.4, -23.4), Vector3( 27.2, 2.4, -26.4), Vector3( 21.8, 2.4, -24.2)],
	"refectory_mid": [Vector3( 24.5, 2.4, -32.5), Vector3( 23.0, 2.4, -34.2)],
	"dorm_mid":      [Vector3( 23.2, 7.2, -7.2), Vector3( 26.8, 7.2, -12.6), Vector3( 23.4, 7.2, -18.2), Vector3( 26.6, 7.2, -22.8)],
	"signal_landing":[Vector3( 23.5, 7.2, 10.5), Vector3( 27.0, 7.2, 11.5)],
	"belfry_deck":   [Vector3( 26.4, 14.8,  8.6), Vector3( 24.8, 14.8, 14.2), Vector3( 28.4, 14.8, 13.6), Vector3( 22.8, 14.8,  6.8), Vector3( 29.8, 14.8, 10.2), Vector3( 21.8, 14.8, 14.6)],
	"bearing_mid":   [
		Vector3( -3.5, -3.4,  3.2), Vector3(  3.5, -3.4,  3.2), Vector3(  0.0, -3.4,  4.8), Vector3( -4.2, -3.4, -3.2), Vector3(  4.2, -3.4, -3.2),
		Vector3( -5.0, -3.4,  0.0), Vector3(  5.0, -3.4,  0.0), Vector3( -1.8, -3.4,  3.8), Vector3(  1.8, -3.4,  3.8), Vector3( -2.2, -3.4, -3.8), Vector3(  2.2, -3.4, -3.8),
	],
	"beacon_study":  [Vector3( 17.5, -3.4, -1.2), Vector3( 18.8, -3.4,  2.2)],
	"cistern_s":     [Vector3( -3.5, -3.4, -16.0), Vector3(  3.5, -3.4, -16.0)],
	"cistern_e":     [Vector3(  7.8, -3.4, -21.0), Vector3(  7.8, -3.4, -24.0)],
	"proof_vault":   [Vector3(-18.2, -3.4, -21.5), Vector3(-19.5, -3.4, -24.0)],
}
