extends RefCounted
## DALAB TRADE MISSION & BIO-HUB WALK GRAPH, SEATS & WORK STATIONS (2026-12-30).
## Every waypoint and seat sits cleanly inside walkable floor bounds of td_plan.gd.
## Giants (is_giant: true) route strictly across Giant-order nodes (bench_court, biogel_vat,
## giant_hall), respecting the dual-scale caste boundary enforced by architecture!

const WAYPOINTS := {
	# Zone I: bench_court (Giant-accessible)
	"gate_west":     Vector3(-45.0, 0.0,  0.0),
	"gate_weigh":    Vector3(-37.5, 0.0, -4.5),
	"gate_lizards":  Vector3(-38.0, 0.0,  5.2),
	"court_w":       Vector3(-29.0, 0.0,  0.0),
	"court_center":  Vector3(-19.0, 0.0,  0.0),
	"court_benches": Vector3(-22.0, 0.0, -6.5),
	"court_token":   Vector3(-10.5, 0.0,  6.2),
	"court_e":       Vector3( -5.0, 0.0,  0.0),
	"causeway_w":    Vector3(  2.0, 0.0,  0.0),
	"causeway_vat":  Vector3(  7.0, 0.0, -4.8),
	"causeway_gdn":  Vector3(  7.0, 0.0,  4.8),
	"causeway_e":    Vector3( 16.5, 0.0,  0.0),
	"causeway_drm":  Vector3( 23.5, 0.0, -5.5),
	"causeway_ramp": Vector3( 22.0, 0.3,  2.0),

	# Zone II: healers_trade (human-only)
	"healers_door":  Vector3(-26.0, 0.0, -10.5),
	"healers_mid":   Vector3(-26.0, 0.0, -19.5),
	"healers_hearth":Vector3(-29.4, 0.0, -21.8),
	"herb_mid":      Vector3(-26.0, 0.0, -32.0),
	"count_door":    Vector3(-11.0, 0.0, -10.5),
	"count_mid":     Vector3(-11.0, 0.0, -21.0),
	"count_scales":  Vector3(-10.5, 0.0, -28.0),

	# Zone III: reformation_clinic (human-only)
	"dromos_entry":  Vector3(-19.0, 0.0,  10.4),
	"dromos_mid":    Vector3(-19.0, 0.4,  15.0),
	"rotunda_n":     Vector3(-19.0, 0.4,  21.5),
	"rotunda_couch": Vector3(-20.0, 0.4,  28.0),
	"rotunda_e":     Vector3(-13.5, 0.4,  29.0),
	"rotunda_w":     Vector3(-26.5, 0.4,  28.0),
	"recovery_mid":  Vector3( -7.0, 0.4,  29.0),
	"reagent_mid":   Vector3(-11.0, 0.4,  15.0),

	# Zone IV: biogel_vat (Giant-accessible on vat_floor)
	"vat_door":      Vector3(  7.0, 0.0,  -9.8),
	"vat_center":    Vector3(  7.0, 0.0, -19.0),
	"vat_valve":     Vector3(  7.0, 0.0, -27.2),
	"furnace_mid":   Vector3(  7.0, 0.0, -33.0),
	"coldchain_mid": Vector3( 18.5, 0.0, -18.0),

	# Zone V: gene_garden (human-only)
	"garden_door":   Vector3(  7.0, 0.0,  10.0),
	"garden_bridge": Vector3(  7.0, 0.58, 20.0),
	"garden_south":  Vector3(  7.0, 0.0,  28.5),
	"drying_mid":    Vector3( 19.0, 0.0,  20.0),
	"botanist_mid":  Vector3( 10.0, 0.0,  35.0),

	# Zone VI: giant_hall (Giant-accessible in longhouse & armory; Dispensary human-only!)
	"giant_portal":  Vector3( 28.5, 0.6,   2.0),
	"giant_center":  Vector3( 38.5, 0.6,   4.5),
	"giant_hatch":   Vector3( 31.2, 0.6,  -1.2),
	"giant_north":   Vector3( 43.0, 0.6,  -7.5),
	"dispensary_in": Vector3( 30.7, 0.6,  -5.6),
	"disp_door":     Vector3( 24.5, 0.0,  -6.0),

	# Zone VII: seed_vault (human-only, y = -3.6)
	"dromos_top":    Vector3( 23.5, 0.0,  -8.4),
	"dromos_bot":    Vector3( 23.5, -3.6, -16.6),
	"amphora_mid":   Vector3( 30.5, -3.6, -27.5),
	"shrine_mid":    Vector3( 43.5, -3.6, -28.0),

	# Zone VIII: specimen_wing (human-only, y = -3.6)
	"vault_hatch":   Vector3( 27.8, -3.6, -14.0),
	"flue_corner":   Vector3( 27.8, -3.6,  16.0),
	"flue_mid":      Vector3( 10.0, -3.6,  16.0),
	"reagent_bot":   Vector3( -6.0, -3.6,  16.5),
	"specimen_mid":  Vector3(-17.0, -3.6,  23.0),
	"tea_closet":    Vector3(-29.5, -3.6,  20.0),
}

const EDGES: Array[Array] = [
	# Giant-order spine
	["gate_west", "gate_weigh"], ["gate_west", "gate_lizards"], ["gate_west", "court_w"],
	["gate_weigh", "court_w"], ["gate_lizards", "court_w"],
	["court_w", "court_center"], ["court_w", "court_benches"], ["court_center", "court_benches"],
	["court_center", "court_token"], ["court_center", "court_e"], ["court_token", "court_e"],
	["court_e", "causeway_w"], ["causeway_w", "causeway_vat"], ["causeway_w", "causeway_gdn"],
	["causeway_w", "causeway_e"], ["causeway_vat", "causeway_e"], ["causeway_gdn", "causeway_e"],
	["causeway_e", "causeway_drm"], ["causeway_e", "causeway_ramp"],
	["causeway_vat", "vat_door"], ["vat_door", "vat_center"], ["vat_center", "vat_valve"],
	["causeway_ramp", "giant_portal"], ["giant_portal", "giant_center"],
	["giant_portal", "giant_hatch"], ["giant_center", "giant_hatch"], ["giant_center", "giant_north"],

	# Human-only branches
	["court_benches", "healers_door"], ["healers_door", "healers_mid"],
	["healers_mid", "healers_hearth"], ["healers_mid", "herb_mid"], ["healers_mid", "count_mid"],
	["court_e", "count_door"], ["count_door", "count_mid"], ["count_mid", "count_scales"],
	["court_center", "dromos_entry"], ["dromos_entry", "dromos_mid"],
	["dromos_mid", "rotunda_n"], ["dromos_mid", "reagent_mid"],
	["rotunda_n", "rotunda_couch"], ["rotunda_couch", "rotunda_e"], ["rotunda_couch", "rotunda_w"],
	["rotunda_e", "recovery_mid"], ["recovery_mid", "garden_south"],
	["vat_valve", "furnace_mid"], ["vat_center", "coldchain_mid"],
	["causeway_gdn", "garden_door"], ["garden_door", "garden_bridge"],
	["garden_bridge", "garden_south"], ["garden_bridge", "drying_mid"],
	["garden_south", "botanist_mid"], ["drying_mid", "botanist_mid"],
	["causeway_drm", "disp_door"], ["disp_door", "dispensary_in"],
	["causeway_drm", "dromos_top"], ["dromos_top", "dromos_bot"],
	["dromos_bot", "amphora_mid"], ["amphora_mid", "shrine_mid"],
	["amphora_mid", "vault_hatch"], ["vault_hatch", "flue_corner"],
	["flue_corner", "flue_mid"], ["flue_mid", "reagent_bot"],
	["reagent_bot", "specimen_mid"], ["specimen_mid", "tea_closet"],
	["reagent_bot", "reagent_mid"],
]

## Seats with exact facing yaw (radians; 0 = faces +Z south, PI = faces -Z north, PI/2 = +X east).
const SEATS := {
	# South-facing courtyard sun-basking benches (Tyusde basking & midday sun! Clear of x=-26 & x=-11 doors!)
	"sun_1": {"at": Vector3(-22.7, 0.0, -10.08), "yaw": 0.0, "node": "court_benches"},
	"sun_2": {"at": Vector3(-21.5, 0.0, -10.08), "yaw": 0.0, "node": "court_benches"},
	"sun_3": {"at": Vector3(-19.1, 0.0, -10.08), "yaw": 0.0, "node": "court_benches"},
	"sun_4": {"at": Vector3(-17.9, 0.0, -10.08), "yaw": 0.0, "node": "court_benches"},
	"sun_5": {"at": Vector3(-15.5, 0.0, -10.08), "yaw": 0.0, "node": "court_benches"},
	"sun_6": {"at": Vector3(-14.3, 0.0, -10.08), "yaw": 0.0, "node": "court_benches"},

	# Healers' Hall patient benches (facing +Z south cleanly off backrests!) & Counting-House Tithe Table stools!
	"heal_1": {"at": Vector3(-29.8, 0.0, -18.10), "yaw": 0.0, "node": "healers_mid"},
	"heal_2": {"at": Vector3(-29.8, 0.0, -25.10), "yaw": 0.0, "node": "healers_mid"},
	"heal_3": {"at": Vector3(-21.6, 0.0, -20.10), "yaw": 0.0, "node": "healers_mid"},
	"tithe_1":{"at": Vector3(-11.8, 0.0, -29.32), "yaw": 0.0, "node": "count_scales"},
	"tithe_2":{"at": Vector3(-10.2, 0.0, -29.32), "yaw": 0.0, "node": "count_scales"},
	"tithe_3":{"at": Vector3(-11.8, 0.0, -26.28), "yaw": PI,  "node": "count_scales"},
	"tithe_4":{"at": Vector3(-10.2, 0.0, -26.28), "yaw": PI,  "node": "count_scales"},

	# Recovery Ward cots
	"rec_1":  {"at": Vector3( -5.5, 0.4,  26.5), "yaw": -PI * 0.5, "node": "recovery_mid"},
	"rec_2":  {"at": Vector3( -5.5, 0.4,  31.5), "yaw": -PI * 0.5, "node": "recovery_mid"},

	# Giant Longhouse oversized benches (facing inward toward hearth/center)
	"gbench_1":{"at": Vector3( 36.0, 0.6,  11.0), "yaw": PI,       "node": "giant_center"},
	"gbench_2":{"at": Vector3( 41.5, 0.6,  11.0), "yaw": PI,       "node": "giant_center"},
}

## Dispersed active work slots so zero rooms ever cluster idle NPCs in one lump!
const STATION_SLOTS := {
	"gate_weigh":    [Vector3(-37.2, 0.0, -4.6), Vector3(-39.5, 0.0, -5.8), Vector3(-36.0, 0.0, -3.0)],
	"gate_lizards":  [Vector3(-37.4, 0.0,  5.6), Vector3(-40.5, 0.0,  5.2), Vector3(-35.5, 0.0,  4.0)],
	"court_center":  [Vector3(-22.5, 0.0,  2.8), Vector3(-16.5, 0.0,  1.2), Vector3(-14.5, 0.0,  3.8), Vector3(-26.5, 0.0,  1.6)],
	"court_benches": [Vector3(-27.2, 0.0, -5.0), Vector3(-13.0, 0.0, -5.2)],
	"court_token":   [Vector3(-11.5, 0.0,  5.2), Vector3( -6.1, 0.0,  7.4), Vector3(-12.6, 0.0,  7.2)],
	"healers_mid":   [Vector3(-26.2, 0.0, -17.2), Vector3(-23.5, 0.0, -22.2), Vector3(-27.2, 0.0, -21.4)],
	"count_mid":     [Vector3(-13.8, 0.0, -18.2), Vector3( -8.2, 0.0, -19.5), Vector3(-12.5, 0.0, -23.5)],
	"rotunda_couch": [Vector3(-22.1, 0.88, 28.0), Vector3(-17.9, 0.88, 28.0), Vector3(-20.0, 0.40, 23.4)],
	"vat_center":    [Vector3(  5.1, 0.0, -15.5), Vector3(  8.7, 0.0, -15.5), Vector3(  5.1, 0.0, -22.5), Vector3(  8.7, 0.0, -22.5)],
	"coldchain_mid": [Vector3( 18.0, 0.0, -14.5), Vector3( 18.0, 0.0, -22.5)],
	"garden_south":  [Vector3(  5.6, 0.0,  26.8), Vector3(  8.6, 0.0,  27.2), Vector3(  8.6, 0.0,  13.8)],
	"drying_mid":    [Vector3( 18.8, 0.0,  16.5), Vector3( 19.2, 0.0,  24.5)],
	"giant_center":  [Vector3( 35.5, 0.6,   2.8), Vector3( 42.5, 0.6,   2.8), Vector3( 46.5, 0.6,   6.2), Vector3( 38.5, 0.6,   7.8)],
	"giant_hatch":   [Vector3( 29.6, 0.6,  -1.4), Vector3( 32.8, 0.6,  -1.3), Vector3( 29.4, 0.6,   2.4), Vector3( 33.4, 0.6,   2.4)],
	"giant_north":   [Vector3( 40.0, 0.6,  -7.8), Vector3( 45.8, 0.6,  -7.8)],
	"amphora_mid":   [Vector3( 29.2, -3.6, -24.5), Vector3( 33.5, -3.6, -30.5)],
	"shrine_mid":    [Vector3( 43.2, -3.6, -26.8), Vector3( 43.2, -3.6, -29.2)],
	"specimen_mid":  [Vector3(-15.8, -3.6,  21.5), Vector3(-18.2, -3.6,  24.0)],
	"tea_closet":    [Vector3(-29.0, -3.6,  19.2), Vector3(-32.1, -3.6,  19.8)],
}
