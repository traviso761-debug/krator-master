extends RefCounted
## GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE WALK GRAPH, SEATS & STATIONS (2026-12-30).
## Every waypoint, edge, seat, and station slot sits cleanly inside walkable floor bounds of gm_plan.gd.

const WAYPOINTS := {
	# Zone I: outer_gate_court (y = 0.0)
	"north_bridge":    Vector3(  0.0, 0.0, -46.0),
	"north_gate":      Vector3(  0.0, 0.0, -37.0),
	"parade_n":        Vector3(  0.0, 0.0, -24.0),
	"parade_nw":       Vector3(-12.0, 0.0, -24.0),
	"parade_center":   Vector3( -2.0, 0.0,  -4.0),
	"parade_w":        Vector3(-12.5, 0.0,   4.0),
	"parade_e":        Vector3( 10.0, 0.0,   0.0),
	"parade_s":        Vector3(  0.0, 0.0,  14.0),
	"parade_sw":       Vector3(-12.5, 0.0,  14.0),
	"parade_se":       Vector3( 11.0, 0.0,  14.0),
	"terrace_steps":   Vector3( 15.0, 1.2,   0.0),
	"south_gate":      Vector3(  0.0, 0.0,  27.0),

	# Zone II: assay_court (y = +0.4)
	"assay_cloister":  Vector3(-21.0, 0.4, -24.0),
	"assay_scales":    Vector3(-34.0, 0.4, -27.0),
	"assay_w":         Vector3(-39.5, 0.4, -27.0),
	"tribunal_mid":    Vector3(-34.0, 0.4, -17.0),

	# Zone III: royal_mint (y = +0.4)
	"mint_vest":       Vector3(-21.0, 0.4,   4.0),
	"mint_press":      Vector3(-30.5, 0.4,   0.0),
	"mint_rollers":    Vector3(-38.0, 0.4,  -8.5),
	"mint_cutter":     Vector3(-38.0, 0.4,  -2.0),
	"mint_furnace":    Vector3(-38.0, 0.4,   5.5),
	"mint_vats":       Vector3(-32.0, 0.4,  10.0),
	"dynamo_mid":      Vector3(-34.0, 0.4,  19.0),

	# Zone IV: bullion_treasury (y = -4.2)
	"vault_stair_top": Vector3(-21.0, 0.4,  -9.0),
	"vault_stair_bot": Vector3(-22.0, -4.2, -9.0),
	"vault_gold":      Vector3(-34.0, -4.2, -2.0),
	"vault_anvil":     Vector3(-28.0, -4.2,  4.0),
	"vault_opals":     Vector3(-34.0, -4.2, 17.0),
	"tears_stair_bot": Vector3(-21.5, -4.2, 19.0),

	# Zone V: heirs_throne_hall (y = +2.4)
	"screen_loggia":   Vector3( 21.0, 2.4,   0.0),
	"throne_mid":      Vector3( 31.0, 2.4,   0.0),
	"throne_dais":     Vector3( 38.5, 2.4,   0.0),

	# Zone VI: privy_map_gallery (y = +2.4 & +7.6)
	"palace_stair_lo": Vector3( 21.0, 2.4, -22.0),
	"privy_study":     Vector3( 34.0, 2.4, -24.0),
	"palace_stair_hi": Vector3( 21.0, 7.6, -22.0),
	"upper_gallery":   Vector3( 34.0, 7.6, -24.0),
	"sky_bridge_e":    Vector3( 10.0, 7.6,  -7.0),
	"sky_bridge_w":    Vector3(-10.0, 7.6,  -7.0),
	"mint_overlook":   Vector3(-21.0, 7.6,  -7.0),

	# Zone VII: heirs_garden_pavilion (y = +2.4)
	"garden_n":        Vector3( 26.0, 2.4,  18.0),
	"garden_fountain": Vector3( 26.0, 2.4,  25.0),
	"envoys_tea":      Vector3( 39.0, 2.4,  25.0),

	# Zone VIII: rampart_tears_bastion (y = +0.4, +4.4, +7.6)
	"barracks_w":      Vector3(-12.5, 0.4,  27.0),
	"commandant_mid":  Vector3( 12.5, 0.4,  27.0),
	"tears_vest":      Vector3(-22.0, 0.4,  30.0),
	"tears_cipher":    Vector3(-35.0, 0.4,  30.0),
	"dovecote_mid":    Vector3(-35.0, 4.4,  30.0),
	"rampart_sw":      Vector3(-22.0, 7.6,  39.0),
	"rampart_s":       Vector3(  0.0, 7.6,  39.0),
	"rampart_se":      Vector3( 46.0, 7.6,  39.0),
	"rampart_e":       Vector3( 46.0, 7.6,   0.0),
	"rampart_ne":      Vector3( 46.0, 7.6, -24.0),
	"rampart_w":       Vector3(-46.0, 7.6,   0.0),
	"rampart_nw":      Vector3(-46.0, 7.6, -24.0),
}

const EDGES: Array[Array] = [
	# Zone I Parade & Gates
	["north_bridge", "north_gate"], ["north_gate", "parade_n"],
	["parade_n", "parade_nw"], ["parade_n", "parade_center"],
	["parade_nw", "parade_w"], ["parade_center", "parade_w"], ["parade_center", "parade_e"],
	["parade_center", "parade_s"], ["parade_w", "parade_sw"], ["parade_s", "parade_sw"],
	["parade_s", "parade_se"], ["parade_e", "parade_se"],
	["parade_e", "terrace_steps"], ["parade_s", "south_gate"],

	# Zone II Assay Court
	["parade_nw", "assay_cloister"], ["assay_cloister", "assay_scales"],
	["assay_scales", "assay_w"], ["assay_cloister", "tribunal_mid"], ["assay_scales", "tribunal_mid"],

	# Zone III Royal Mint
	["parade_w", "mint_vest"], ["mint_vest", "mint_press"],
	["tribunal_mid", "mint_rollers"], ["mint_press", "mint_rollers"],
	["mint_rollers", "mint_cutter"], ["mint_cutter", "mint_furnace"],
	["mint_press", "mint_furnace"], ["mint_press", "mint_vats"],
	["mint_furnace", "mint_vats"], ["mint_vats", "dynamo_mid"],

	# Zone IV Subterranean Bullion Treasury
	["assay_cloister", "vault_stair_top"], ["mint_vest", "vault_stair_top"],
	["vault_stair_top", "vault_stair_bot"], ["vault_stair_bot", "vault_gold"],
	["vault_gold", "vault_anvil"], ["vault_anvil", "vault_opals"],
	["vault_gold", "vault_opals"], ["vault_opals", "tears_stair_bot"],
	["tears_stair_bot", "tears_vest"],

	# Zone V Heir's Throne Audience Hall
	["terrace_steps", "screen_loggia"], ["screen_loggia", "throne_mid"], ["throne_mid", "throne_dais"],

	# Zone VI Privy Council, Map Gallery & Sky-Bridge
	["screen_loggia", "palace_stair_lo"], ["throne_mid", "privy_study"],
	["palace_stair_lo", "privy_study"], ["palace_stair_lo", "palace_stair_hi"],
	["palace_stair_hi", "upper_gallery"], ["palace_stair_hi", "sky_bridge_e"],
	["sky_bridge_e", "sky_bridge_w"], ["sky_bridge_w", "mint_overlook"],

	# Zone VII Chahar-Bagh Garden & Envoys' Pavilion
	["screen_loggia", "garden_n"], ["throne_mid", "garden_n"],
	["garden_n", "garden_fountain"], ["garden_fountain", "envoys_tea"],

	# Zone VIII Musketeers, Commandant, Golden Tears HQ & Guarded Ramparts
	["parade_sw", "barracks_w"], ["south_gate", "barracks_w"],
	["parade_se", "commandant_mid"], ["south_gate", "commandant_mid"],
	["commandant_mid", "garden_fountain"],
	["barracks_w", "tears_vest"], ["tears_vest", "tears_cipher"],
	["tears_vest", "dovecote_mid"], ["tears_vest", "rampart_sw"],
	["upper_gallery", "rampart_ne"], ["rampart_ne", "rampart_e"],
	["rampart_e", "rampart_se"], ["rampart_se", "rampart_s"],
	["rampart_s", "rampart_sw"], ["rampart_sw", "rampart_w"], ["rampart_w", "rampart_nw"],
]

## Seats with exact facing yaw (radians; 0 = +Z south, PI = -Z north, PI/2 = +X east, -PI/2 = -X west).
const SEATS := {
	"heir_throne": {"at": Vector3(39.85, 2.88,   0.0), "yaw": -PI * 0.5, "node": "throne_dais"},
	"divan_n1":    {"at": Vector3(33.2,  2.40, -10.8), "yaw":  0.0,      "node": "throne_mid"},
	"divan_n2":    {"at": Vector3(36.4,  2.40, -10.8), "yaw":  0.0,      "node": "throne_mid"},
	"divan_s1":    {"at": Vector3(33.2,  2.40,  10.8), "yaw":  PI,       "node": "throne_mid"},
	"divan_s2":    {"at": Vector3(36.4,  2.40,  10.8), "yaw":  PI,       "node": "throne_mid"},
	"tea_1":       {"at": Vector3(37.65, 2.40,  24.1), "yaw":  PI * 0.5, "node": "envoys_tea"},
	"tea_2":       {"at": Vector3(37.65, 2.40,  25.9), "yaw":  PI * 0.5, "node": "envoys_tea"},
	"tea_3":       {"at": Vector3(40.35, 2.40,  24.1), "yaw": -PI * 0.5, "node": "envoys_tea"},
	"tea_4":       {"at": Vector3(40.35, 2.40,  25.9), "yaw": -PI * 0.5, "node": "envoys_tea"},
	"assay_1":     {"at": Vector3(-34.8, 0.40, -28.4), "yaw":  0.0,      "node": "assay_scales"},
	"assay_2":     {"at": Vector3(-33.2, 0.40, -28.4), "yaw":  0.0,      "node": "assay_scales"},
	"mag_1":       {"at": Vector3(-40.85, 1.08, -17.0), "yaw": PI * 0.5, "node": "tribunal_mid"},
	"cipher_1":    {"at": Vector3(-38.0, 0.40,  30.4), "yaw":  PI,       "node": "tears_cipher"},
	"cipher_2":    {"at": Vector3(-32.0, 0.40,  30.4), "yaw":  PI,       "node": "tears_cipher"},
	"study_1":     {"at": Vector3( 37.1, 2.40, -28.0), "yaw":  PI * 0.5, "node": "privy_study"},
	"study_2":     {"at": Vector3( 37.1, 2.40, -20.0), "yaw":  PI * 0.5, "node": "privy_study"},
}

## Dispersed active work slots so zero rooms cluster idle NPCs in one lump!
const STATION_SLOTS := {
	"north_bridge":    [Vector3(-4.2, 0.0, -44.2), Vector3( 4.2, 0.0, -44.2), Vector3(-4.2, 0.0, -40.8)],
	"north_gate":      [Vector3(-3.6, 0.0, -34.2), Vector3( 3.6, 0.0, -34.2), Vector3( 0.0, 0.0, -32.8)],
	"parade_n":        [Vector3(-5.0, 0.0, -24.5), Vector3( 5.0, 0.0, -24.5), Vector3( 0.5, 0.0, -21.0)],
	"parade_center":   [Vector3(-6.2, 0.0,  -3.5), Vector3( 4.2, 0.0,  -2.5), Vector3(-1.5, 0.0,   4.5), Vector3( 5.5, 0.0,   6.0)],
	"parade_w":        [Vector3(-14.2, 0.0,   2.2), Vector3(-14.2, 0.0,   6.5), Vector3(-10.5, 0.0,   4.0)],
	"parade_s":        [Vector3(-5.2, 0.0,  14.0), Vector3( 5.2, 0.0,  14.0), Vector3( 0.0, 0.0,  11.5)],
	"south_gate":      [Vector3(-3.5, 0.0,  26.0), Vector3( 3.5, 0.0,  26.0)],
	"assay_cloister":  [Vector3(-21.0, 0.4, -31.8), Vector3(-20.4, 0.4, -29.2), Vector3(-21.8, 0.4, -28.6)],
	"assay_scales":    [Vector3(-31.2, 0.4, -25.8), Vector3(-36.5, 0.4, -25.8), Vector3(-34.0, 0.4, -24.0)],
	"tribunal_mid":    [Vector3(-33.2, 0.4, -18.7), Vector3(-31.2, 0.4, -15.3), Vector3(-38.6, 0.4, -18.7)],
	"mint_vest":       [Vector3(-21.0, 0.4,   1.8), Vector3(-21.0, 0.4,   8.2)],
	"mint_press":      [Vector3(-28.0, 0.4,   0.0), Vector3(-30.5, 0.4,   3.0), Vector3(-30.5, 0.4,  -3.0)],
	"mint_rollers":    [Vector3(-36.2, 0.4,  -8.5), Vector3(-39.6, 0.4,  -8.5)],
	"mint_cutter":     [Vector3(-36.2, 0.4,  -2.0), Vector3(-39.6, 0.4,  -2.0)],
	"mint_furnace":    [Vector3(-36.2, 0.4,   5.5), Vector3(-39.2, 0.4,   7.5), Vector3(-35.5, 0.4,   8.5)],
	"mint_vats":       [Vector3(-31.5, 0.4,   9.3), Vector3(-27.8, 0.4,  10.2)],
	"dynamo_mid":      [Vector3(-31.4, 0.4,  17.4), Vector3(-37.0, 0.4,  18.5)],
	"vault_stair_top": [Vector3(-20.8, 0.4,  -5.5), Vector3(-22.2, 0.4,  -5.5)],
	"vault_gold":      [Vector3(-30.0, -4.2, -3.5), Vector3(-36.0, -4.2,  1.5), Vector3(-32.0, -4.2, -6.5)],
	"vault_opals":     [Vector3(-32.0, -4.2, 15.5), Vector3(-36.5, -4.2, 18.0)],
	"screen_loggia":   [Vector3( 21.4, 2.4,  -4.6), Vector3( 21.4, 2.4,   3.6), Vector3( 20.4, 2.4,  -7.2)],
	"throne_mid":      [Vector3( 29.0, 2.4,  -4.2), Vector3( 29.0, 2.4,   4.2), Vector3( 34.5, 2.4,  -5.2), Vector3( 34.5, 2.4,   5.2)],
	"privy_study":     [Vector3( 31.0, 2.4, -22.0), Vector3( 31.0, 2.4, -26.5), Vector3( 34.5, 2.4, -18.5)],
	"upper_gallery":   [Vector3( 31.5, 7.6, -22.0), Vector3( 36.5, 7.6, -26.0)],
	"mint_overlook":   [Vector3(-22.2, 7.6,  -8.5), Vector3(-19.2, 7.6,  -5.8)],
	"garden_fountain": [Vector3( 23.0, 2.4,  21.5), Vector3( 29.0, 2.4,  21.5), Vector3( 23.0, 2.4,  28.5), Vector3( 29.0, 2.4,  28.5)],
	"envoys_tea":      [Vector3( 36.2, 2.4,  21.0), Vector3( 36.2, 2.4,  29.0)],
	"barracks_w":      [Vector3(-14.2, 0.4,  23.5), Vector3(-11.0, 0.4,  28.5), Vector3(-14.5, 0.4,  31.5)],
	"commandant_mid":  [Vector3( 11.0, 0.4,  24.5), Vector3( 14.5, 0.4,  28.5), Vector3( 11.5, 0.4,  31.5)],
	"tears_cipher":    [Vector3(-38.8, 0.4,  32.8), Vector3(-31.2, 0.4,  27.0), Vector3(-39.0, 0.4,  27.2)],
	"dovecote_mid":    [Vector3(-35.0, 4.4,  28.5), Vector3(-39.0, 4.4,  31.5)],
	"rampart_s":       [Vector3(-18.0, 7.6,  39.0), Vector3( -6.0, 7.6,  39.0), Vector3(  6.0, 7.6,  39.0), Vector3( 18.0, 7.6,  39.0), Vector3( 32.0, 7.6,  39.0)],
	"rampart_se":      [Vector3( 46.0, 7.6,  35.0), Vector3( 46.0, 7.6,  26.0)],
	"rampart_e":       [Vector3( 46.0, 7.6, -10.0), Vector3( 46.0, 7.6,  10.0)],
	"rampart_w":       [Vector3(-46.0, 7.6, -10.0), Vector3(-46.0, 7.6,  10.0)],
}
