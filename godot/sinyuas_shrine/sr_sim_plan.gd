extends RefCounted
## SINYUAS-RILZ MOVING REED SHRINE WALK GRAPH, SEATS & DISPERSED WORK STATIONS (2026-12-30).
## Split cleanly into:
##   - SHORE_WAYPOINTS & SHORE_EDGES (fixed bay coordinates across Zones I, II, III, IV, VIII)
##   - VESSEL_WAYPOINTS & VESSEL_EDGES (vessel-local coordinates across Zones V, VI, VII)
## Dynamically joined by live gangplank edge `berth_<id>_dock <-> v_porch` whenever docked!

const PIER_Y := 0.90
const DECK_Y := 1.50
const BILGE_Y := -0.85
const LOFT_Y := 4.30
const KNOLL_Y := 4.50

const SHORE_WAYPOINTS := {
	# Zone I: knoll_ghat
	"knoll_mid":       Vector3(  0.0, KNOLL_Y,  48.0),
	"knoll_w":         Vector3(-10.0, KNOLL_Y,  48.0),
	"knoll_e":         Vector3( 10.0, KNOLL_Y,  48.0),
	"stair_top":       Vector3(  0.0, KNOLL_Y,  43.5),
	"stair_bot":       Vector3(  0.0, PIER_Y,   34.5),
	"berth_a_dock":    Vector3(  0.0, PIER_Y,   27.4),
	"berth_a_mid":     Vector3(  0.0, PIER_Y,   30.5),
	"berth_a_e":       Vector3( 11.0, PIER_Y,   30.0),
	"punt_dock":       Vector3(-20.0, PIER_Y,   30.0),

	# Zone II: mat_weaving_sheds
	"west_walk_s":     Vector3(-32.0, PIER_Y,   29.0),
	"west_walk_m":     Vector3(-32.0, PIER_Y,   19.5),
	"west_walk_n":     Vector3(-32.0, PIER_Y,   11.5),
	"loom_mid":        Vector3(-44.0, 1.10,     20.0),
	"loom_w":          Vector3(-49.0, 1.10,     20.0),
	"dye_mid":         Vector3(-44.0, 1.10,      9.5),
	"curing_loft":     Vector3(-44.0, 2.70,     30.0),

	# Zone III: blue_lotus_ponds
	"berth_b_dock":    Vector3(-27.4, PIER_Y,    0.0),
	"berth_b_mid":     Vector3(-31.5, PIER_Y,    0.0),
	"lotus_dike":      Vector3(-45.0, PIER_Y,   -2.0),
	"scales_mid":      Vector3(-44.5, PIER_Y,  -14.0),
	"tea_hut_mid":     Vector3(-31.0, PIER_Y,  -18.0),

	# Zone IV: rill_mouth_berths
	"se_bridge":       Vector3( 24.0, PIER_Y,   30.0),
	"east_walk_m":     Vector3( 31.0, PIER_Y,   17.0),
	"berth_c_dock":    Vector3( 27.4, PIER_Y,    0.0),
	"berth_c_mid":     Vector3( 31.5, PIER_Y,   -1.0),
	"weir_mid":        Vector3( 38.6, PIER_Y,   -1.0),
	"north_dike_m":    Vector3( 31.0, PIER_Y,  -22.0),
	"berth_d_e":       Vector3( 14.0, PIER_Y,  -32.0),
	"berth_d_dock":    Vector3(  0.0, PIER_Y,  -27.4),
	"berth_d_mid":     Vector3(  0.0, PIER_Y,  -32.0),
	"berth_d_w":       Vector3(-14.0, PIER_Y,  -32.0),

	# Zone VIII: azure_hermit_cove
	"skiff_mid":       Vector3(-29.0, PIER_Y,  -34.0),
	"hermit_walk":     Vector3(-45.0, PIER_Y,  -24.0),
	"hermit_hearth":   Vector3(-44.5, PIER_Y,  -35.0),
}

const SHORE_EDGES: Array[Array] = [
	# Zone I
	["knoll_w", "knoll_mid"], ["knoll_mid", "knoll_e"], ["knoll_mid", "stair_top"],
	["stair_top", "stair_bot"], ["stair_bot", "berth_a_mid"],
	["berth_a_mid", "berth_a_dock"], ["berth_a_mid", "berth_a_e"], ["berth_a_mid", "punt_dock"],
	# Zone II
	["punt_dock", "west_walk_s"], ["west_walk_s", "west_walk_m"], ["west_walk_m", "west_walk_n"],
	["west_walk_m", "loom_mid"], ["loom_mid", "loom_w"], ["loom_mid", "curing_loft"],
	["loom_mid", "dye_mid"], ["west_walk_n", "dye_mid"],
	# Zone III
	["west_walk_n", "berth_b_mid"], ["berth_b_mid", "berth_b_dock"],
	["berth_b_mid", "lotus_dike"], ["dye_mid", "lotus_dike"],
	["lotus_dike", "scales_mid"], ["berth_b_mid", "tea_hut_mid"], ["scales_mid", "tea_hut_mid"],
	# Zone VIII
	["tea_hut_mid", "skiff_mid"], ["scales_mid", "hermit_walk"], ["tea_hut_mid", "hermit_walk"],
	["hermit_walk", "hermit_hearth"], ["hermit_hearth", "skiff_mid"],
	# Zone IV
	["berth_a_e", "se_bridge"], ["se_bridge", "east_walk_m"], ["east_walk_m", "berth_c_mid"],
	["berth_c_mid", "berth_c_dock"], ["berth_c_mid", "weir_mid"],
	["berth_c_mid", "north_dike_m"], ["north_dike_m", "berth_d_e"],
	["berth_d_e", "berth_d_mid"], ["berth_d_mid", "berth_d_dock"],
	["berth_d_mid", "berth_d_w"], ["berth_d_w", "skiff_mid"],
]

## Vessel-local waypoints (transformed by vessel_xf!)
const VESSEL_WAYPOINTS := {
	"v_porch":         Vector3(  0.0, DECK_Y,  11.0),
	"v_nave_s":        Vector3(  0.0, DECK_Y,   6.2),
	"v_nave_w":        Vector3( -3.0, DECK_Y,   2.2),
	"v_nave_e":        Vector3(  3.0, DECK_Y,   2.2),
	"v_sanctum":       Vector3(  0.0, DECK_Y,  -3.2),
	"v_tea":           Vector3( -6.0, DECK_Y,   2.0),
	"v_aisle":         Vector3(  6.0, DECK_Y,  -1.8),
	"v_gallery":       Vector3( -1.5, DECK_Y,  -7.2),
	"v_helm":          Vector3( -1.2, DECK_Y, -11.4),
	"v_stair_bot":     Vector3(  5.8, DECK_Y, -11.0),
	"v_loft":          Vector3(  0.0, LOFT_Y,  -7.2),
	"v_hold_top":      Vector3(  6.0, DECK_Y,   2.4),
	"v_hold_bot":      Vector3(  5.8, BILGE_Y,  7.6),
	"v_hold_mid":      Vector3( -2.8, BILGE_Y,  2.2),
}

const VESSEL_EDGES: Array[Array] = [
	["v_porch", "v_nave_s"], ["v_nave_s", "v_nave_w"], ["v_nave_s", "v_nave_e"],
	["v_nave_w", "v_sanctum"], ["v_nave_e", "v_sanctum"],
	["v_nave_w", "v_tea"], ["v_sanctum", "v_tea"],
	["v_nave_e", "v_aisle"], ["v_sanctum", "v_aisle"],
	["v_sanctum", "v_gallery"], ["v_tea", "v_gallery"], ["v_gallery", "v_helm"],
	["v_helm", "v_stair_bot"], ["v_stair_bot", "v_loft"],
	["v_aisle", "v_hold_top"], ["v_nave_e", "v_hold_top"],
	["v_hold_top", "v_hold_bot"], ["v_hold_bot", "v_hold_mid"],
]

## Fixed shore seats (with exact facing yaw & 12 cm backrest clearance -> ZERO clipping!)
const SEATS := {
	# Knoll Overlook timber benches facing North (-Z) toward the lagoon & Moving Shrine!
	"knoll_1":  {"at": Vector3(-8.5, KNOLL_Y, 47.4), "yaw": PI, "node": "knoll_w", "vessel": false},
	"knoll_2":  {"at": Vector3(-6.8, KNOLL_Y, 47.4), "yaw": PI, "node": "knoll_w", "vessel": false},
	"knoll_3":  {"at": Vector3( 6.8, KNOLL_Y, 47.4), "yaw": PI, "node": "knoll_e", "vessel": false},
	"knoll_4":  {"at": Vector3( 8.5, KNOLL_Y, 47.4), "yaw": PI, "node": "knoll_e", "vessel": false},
	# Fishermonks' Tea Hut cushions facing West toward the pond & tea tray
	"tea_1":    {"at": Vector3(-29.2, PIER_Y, -16.5), "yaw": -PI * 0.5, "node": "tea_hut_mid", "vessel": false},
	"tea_2":    {"at": Vector3(-29.2, PIER_Y, -19.5), "yaw": -PI * 0.5, "node": "tea_hut_mid", "vessel": false},
	# Azure Dream Sleeping-Wheel Doctrinal Debate Circle around low scroll table (-44.6, -34.2) & hearth (-45.0, -37.2)!
	"debate_1": {"at": Vector3(-45.60, PIER_Y + 0.04, -32.42), "yaw": PI,         "node": "hermit_hearth", "vessel": false},
	"debate_2": {"at": Vector3(-43.60, PIER_Y + 0.04, -32.42), "yaw": PI,         "node": "hermit_hearth", "vessel": false},
	"debate_3": {"at": Vector3(-47.36, PIER_Y + 0.04, -34.30), "yaw": PI * 0.5,   "node": "hermit_hearth", "vessel": false},
	"debate_4": {"at": Vector3(-41.84, PIER_Y + 0.04, -34.30), "yaw": -PI * 0.5,  "node": "hermit_hearth", "vessel": false},
	# Keeper's Floating Tea-Hearth seats (vessel-local!)
	"v_tea_1":  {"at": Vector3(-5.9, DECK_Y,  0.4), "yaw":  0.0, "node": "v_tea", "vessel": true},
	"v_tea_2":  {"at": Vector3(-5.9, DECK_Y,  3.6), "yaw":  PI,  "node": "v_tea", "vessel": true},
}

## Dispersed active work slots so ZERO rooms ever cluster NPCs on a single point!
const SHORE_SLOTS := {
	"knoll_mid":    [Vector3(-3.2, KNOLL_Y, 47.6), Vector3(3.2, KNOLL_Y, 47.6), Vector3(0.0, KNOLL_Y, 49.5)],
	"knoll_w":      [Vector3(-11.5, KNOLL_Y, 48.0), Vector3(-7.6, KNOLL_Y, 49.8)],
	"knoll_e":      [Vector3(11.5, KNOLL_Y, 48.0), Vector3(7.6, KNOLL_Y, 49.8)],
	"berth_a_mid":  [Vector3(-4.5, PIER_Y, 30.2), Vector3(4.5, PIER_Y, 30.2), Vector3(-8.5, PIER_Y, 29.0), Vector3(8.5, PIER_Y, 29.0)],
	"berth_a_e":    [Vector3(11.2, PIER_Y, 29.5), Vector3(13.8, PIER_Y, 31.2)],
	"punt_dock":    [Vector3(-18.2, PIER_Y, 29.5), Vector3(-22.5, PIER_Y, 30.8), Vector3(-16.0, PIER_Y, 31.4)],
	"west_walk_s":  [Vector3(-31.8, PIER_Y, 27.5), Vector3(-31.2, PIER_Y, 23.0)],
	"west_walk_m":  [Vector3(-31.6, PIER_Y, 18.0), Vector3(-32.2, PIER_Y, 14.5)],
	"west_walk_n":  [Vector3(-31.8, PIER_Y, 11.2), Vector3(-30.5, PIER_Y, 12.8)],
	"loom_mid":     [Vector3(-41.2, 1.10, 17.5), Vector3(-41.2, 1.10, 22.5), Vector3(-45.8, 1.10, 17.5), Vector3(-45.8, 1.10, 22.5), Vector3(-38.6, 1.10, 20.0)],
	"loom_w":       [Vector3(-50.2, 1.10, 17.5), Vector3(-50.2, 1.10, 22.5), Vector3(-48.4, 1.10, 20.0)],
	"dye_mid":      [Vector3(-40.6, 1.10, 9.1), Vector3(-45.2, 1.10, 9.1), Vector3(-49.6, 1.10, 9.2), Vector3(-42.5, 1.10, 11.6)],
	"curing_loft":  [Vector3(-41.5, 2.70, 29.5), Vector3(-47.5, 2.70, 30.2), Vector3(-44.5, 2.70, 31.6)],
	"berth_b_mid":  [Vector3(-30.2, PIER_Y, -3.5), Vector3(-30.2, PIER_Y, 3.5), Vector3(-33.4, PIER_Y, 5.5), Vector3(-33.4, PIER_Y, -5.5), Vector3(-28.6, PIER_Y, 5.2)],
	"lotus_dike":   [Vector3(-45.0, PIER_Y, -2.0), Vector3(-41.2, PIER_Y, -2.0), Vector3(-48.8, PIER_Y, -2.0), Vector3(-45.0, PIER_Y, 1.6), Vector3(-45.0, PIER_Y, -5.6)],
	"scales_mid":   [Vector3(-42.0, PIER_Y, -13.5), Vector3(-47.2, PIER_Y, -13.5), Vector3(-44.5, PIER_Y, -16.8), Vector3(-40.0, PIER_Y, -16.2)],
	"tea_hut_mid":  [Vector3(-31.8, PIER_Y, -14.0), Vector3(-31.8, PIER_Y, -21.5), Vector3(-33.2, PIER_Y, -18.0)],
	"se_bridge":    [Vector3(21.5, PIER_Y, 30.0), Vector3(28.5, PIER_Y, 30.0)],
	"east_walk_m":  [Vector3(31.0, PIER_Y, 19.5), Vector3(31.0, PIER_Y, 13.5)],
	"berth_c_mid":  [Vector3(30.4, PIER_Y, -4.5), Vector3(30.4, PIER_Y, 3.5), Vector3(33.2, PIER_Y, -1.0)],
	"weir_mid":     [Vector3(41.5, PIER_Y, -4.4), Vector3(41.5, PIER_Y, 2.4), Vector3(38.6, PIER_Y, -1.0)],
	"north_dike_m": [Vector3(31.0, PIER_Y, -18.0), Vector3(31.0, PIER_Y, -28.0)],
	"berth_d_mid":  [Vector3(-4.5, PIER_Y, -31.0), Vector3(4.5, PIER_Y, -31.0), Vector3(-9.5, PIER_Y, -32.2), Vector3(9.5, PIER_Y, -32.2), Vector3(0.0, PIER_Y, -34.2)],
	"berth_d_e":    [Vector3(14.5, PIER_Y, -31.8), Vector3(19.5, PIER_Y, -32.4)],
	"berth_d_w":    [Vector3(-13.5, PIER_Y, -31.8), Vector3(-18.2, PIER_Y, -32.4)],
	"skiff_mid":    [Vector3(-27.2, PIER_Y, -33.5), Vector3(-31.8, PIER_Y, -35.8), Vector3(-28.5, PIER_Y, -37.8)],
	"hermit_walk":  [Vector3(-42.5, PIER_Y, -24.0), Vector3(-47.5, PIER_Y, -24.0)],
	"hermit_hearth":[Vector3(-44.5, PIER_Y, -36.5), Vector3(-48.5, PIER_Y, -35.5), Vector3(-40.5, PIER_Y, -35.5)],
}

const VESSEL_SLOTS := {
	"v_porch":      [Vector3(-1.8, DECK_Y, 10.6), Vector3(1.8, DECK_Y, 10.6)],
	"v_nave_s":     [Vector3(-2.2, DECK_Y, 6.2), Vector3(2.2, DECK_Y, 6.2), Vector3(0.0, DECK_Y, 7.2)],
	"v_nave_w":     [Vector3(-3.0, DECK_Y, 4.2), Vector3(-3.0, DECK_Y, 0.4), Vector3(-2.15, DECK_Y, 2.2)],
	"v_nave_e":     [Vector3( 3.0, DECK_Y, 4.2), Vector3( 3.0, DECK_Y, 0.4), Vector3( 2.15, DECK_Y, 2.2)],
	"v_sanctum":    [Vector3(-2.2, DECK_Y, -2.6), Vector3(2.2, DECK_Y, -2.6), Vector3(0.0, DECK_Y, -2.2)],
	"v_tea":        [Vector3(-5.5, DECK_Y, 5.2), Vector3(-5.5, DECK_Y, -2.4)],
	"v_aisle":      [Vector3( 5.2, DECK_Y, -0.5), Vector3( 5.2, DECK_Y, -3.5)],
	"v_gallery":    [Vector3(-3.5, DECK_Y, -7.2), Vector3(1.5, DECK_Y, -7.2)],
	# Strictly outside capstan spoke sweep radius (r = 1.68 m around (-1.2, -11.4)) -> ZERO spoke impalement!
	"v_helm":       [Vector3(-3.05, DECK_Y, -11.4), Vector3(0.65, DECK_Y, -11.4), Vector3(-1.2, DECK_Y, -9.55), Vector3(-4.8, DECK_Y, -10.8)],
	"v_loft":       [Vector3(-2.2, LOFT_Y, -6.8), Vector3(2.2, LOFT_Y, -6.8)],
	"v_hold_mid":   [Vector3(-2.6, BILGE_Y, 4.6), Vector3(-2.6, BILGE_Y, -1.8), Vector3(1.4, BILGE_Y, -2.0), Vector3(2.4, BILGE_Y, 5.4)],
}
