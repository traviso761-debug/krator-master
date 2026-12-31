extends RefCounted
## THE LANDING DOCKYARDS & QUAY WALK GRAPH, SEATS & WORK STATIONS (2026-12-30).
## Every waypoint, seat, and work slot lies strictly inside walkable floor bounds of ld_plan.gd
## across all 8 zones and 6 vertical levels (-1.80, +0.20, +2.40, +3.60, +7.20, +18.50 m).

const WAYPOINTS := {
	# Zone I: south_pier (+2.40 -> +3.60 m breakwater pier!)
	"pier_root":      Vector3( 15.0,  2.4,  -2.0),
	"pier_ramp_top":  Vector3( 23.0,  3.6,  -3.0),
	"pier_crane":     Vector3( 34.0,  3.6,  -3.0),
	"pier_berth":     Vector3( 48.0,  3.6,  -3.0),

	# Zone II: lighthouse_tower (+0.20 m Lower Quay/Arches/Sluice -> +3.60 m Base -> +18.50 m Lantern!)
	"contra_top":     Vector3( 14.5,  2.4, -11.4),
	"contra_bot":     Vector3( 25.5,  0.2, -11.4),
	"under_pier_w":   Vector3( 28.0,  0.2,  -3.0),
	"under_pier_mid": Vector3( 39.0,  0.2,  -3.0),
	"sluice_vault":   Vector3( 56.0,  0.2,  -3.0),
	"sluice_st_bot":  Vector3( 56.0,  0.2,   5.0),
	"sluice_st_top":  Vector3( 61.0,  3.6,   5.0),
	"light_base":     Vector3( 57.5,  3.6,  -3.0),
	"light_mid1":     Vector3( 62.0,  7.32,  1.2),
	"light_mid2":     Vector3( 62.0, 11.04, -7.6),
	"light_mid3":     Vector3( 53.6, 14.76, -7.6),
	"light_belfry":   Vector3( 54.0, 18.5,   1.2),

	# Zone III: customs_escrow (+2.40 m)
	"customs_ver":    Vector3( 15.0,  2.4,   8.0),
	"customs_hall":   Vector3( 15.0,  2.4,  20.0),
	"customs_desk":   Vector3( 12.0,  2.4,  16.5),
	"escrow_vault":   Vector3( 20.0,  2.4,  32.5),

	# Zone IV: harbour_warehouses (+2.40 m)
	"wh_apron":       Vector3( -4.0,  2.4,   0.0),
	"wh_timber":      Vector3( -9.0,  2.4,  16.0),
	"wh_trade":       Vector3(  1.0,  2.4,  16.0),
	"oil_yard":       Vector3(  1.0,  2.4,  33.0),

	# Zone V: portage_serai (+2.40 m)
	"serai_arc":      Vector3( 32.0,  2.4,   9.0),
	"taproom_mid":    Vector3( 46.5,  2.4,  14.0),
	"serai_court":    Vector3( 32.0,  2.4,  24.0),
	"serai_stables":  Vector3( 46.5,  2.4,  29.0),
	"wagon_corral":   Vector3( 38.0,  2.4,  39.0),

	# Zone VI: graving_drydock (+2.40 m rims & -1.80 m sunken basin / pump cellar!)
	"dd_east_rim":    Vector3(-17.0,  2.4,   2.0),
	"dd_west_rim":    Vector3(-41.0,  2.4,   2.0),
	"dd_stair_top":   Vector3(-29.0,  2.4,  17.0),
	"dd_stair_mid":   Vector3(-36.0,  0.3,  16.0),
	"dd_basin_s":     Vector3(-29.0, -1.8,  12.0),
	"dd_basin_w":     Vector3(-35.2, -1.8,   2.0),
	"dd_basin_e":     Vector3(-22.8, -1.8,   2.0),
	"dd_pump_cellar": Vector3(-41.0, -1.8,   6.0),

	# Zone VII: shipwright_yards (+2.40 m)
	"sw_slipway":     Vector3(-29.0,  2.4,  28.0),
	"sw_caulk":       Vector3(-41.0,  2.4,  26.0),
	"sw_east":        Vector3(-17.0,  2.4,  26.0),

	# Zone VIII: sail_cordage_loft (+7.20 m via twin stairs!)
	"loft_w_bot":     Vector3(-41.0,  2.4,  39.5),
	"loft_w_top":     Vector3(-41.0,  7.2,  36.5),
	"loft_e_bot":     Vector3(-17.0,  2.4,  39.5),
	"loft_e_top":     Vector3(-17.0,  7.2,  36.5),
	"sail_floor":     Vector3(-33.0,  7.2,  28.0),
	"rope_walk_w":    Vector3(-18.0,  7.2,  33.0),
	"rope_walk_e":    Vector3(  4.0,  7.2,  33.0),
	"chart_room":     Vector3(-19.0,  7.2,  23.0),
}

const EDGES: Array[Array] = [
	# Zone I: South Pier
	["wh_apron", "pier_root"], ["customs_ver", "pier_root"],
	["pier_root", "pier_ramp_top"], ["pier_ramp_top", "pier_crane"], ["pier_crane", "pier_berth"],

	# Zone II: Contraband Stair, Under-Pier Arches, Sluice Vault & +18.5 m Lighthouse
	["pier_root", "contra_top"], ["contra_top", "contra_bot"], ["contra_bot", "under_pier_w"],
	["under_pier_w", "under_pier_mid"], ["under_pier_mid", "sluice_vault"],
	["sluice_vault", "sluice_st_bot"], ["sluice_st_bot", "sluice_st_top"], ["sluice_st_top", "light_base"],
	["pier_berth", "light_base"],
	["light_base", "light_mid1"], ["light_mid1", "light_mid2"],
	["light_mid2", "light_mid3"], ["light_mid3", "light_belfry"],

	# Zone III: Customs & Escrow Vault
	["customs_ver", "customs_desk"], ["customs_desk", "customs_hall"],
	["customs_ver", "serai_arc"], ["customs_hall", "escrow_vault"],
	["customs_hall", "wh_trade"], ["customs_hall", "oil_yard"],
	["customs_hall", "serai_court"], ["escrow_vault", "serai_court"],

	# Zone IV: Bonded Warehouses & Oil Yard
	["wh_apron", "wh_timber"], ["wh_apron", "wh_trade"], ["wh_apron", "dd_east_rim"],
	["wh_timber", "wh_trade"], ["wh_timber", "oil_yard"], ["wh_trade", "oil_yard"],

	# Zone V: Portage Serai, Taproom & Wagon Corrals
	["serai_arc", "taproom_mid"], ["serai_arc", "serai_court"],
	["serai_court", "taproom_mid"], ["taproom_mid", "serai_stables"],
	["serai_court", "serai_stables"], ["serai_court", "wagon_corral"],
	["serai_stables", "wagon_corral"],

	# Zone VI: Graving Drydock & Pump-Cellar
	["dd_east_rim", "sw_east"], ["dd_west_rim", "sw_caulk"],
	["sw_slipway", "dd_stair_top"], ["dd_stair_top", "dd_stair_mid"], ["dd_stair_mid", "dd_basin_s"],
	["dd_basin_s", "dd_basin_w"], ["dd_basin_s", "dd_basin_e"], ["dd_basin_w", "dd_pump_cellar"],

	# Zone VII: Shipwright Yards
	["sw_slipway", "sw_caulk"], ["sw_slipway", "sw_east"],
	["sw_east", "wh_timber"], ["sw_east", "oil_yard"],

	# Zone VIII: Twin Stairs + Upper Sail Loft / 44 m Rope-Walk / Chart Room
	["sw_caulk", "loft_w_bot"], ["loft_w_bot", "loft_w_top"], ["loft_w_top", "sail_floor"],
	["sw_east", "loft_e_bot"], ["loft_e_bot", "loft_e_top"], ["loft_e_top", "rope_walk_w"],
	["sail_floor", "rope_walk_w"], ["rope_walk_w", "rope_walk_e"],
	["sail_floor", "chart_room"], ["rope_walk_w", "chart_room"],
]

## Seats with exact facing yaw & generous backrest clearance (ZERO bench backrest clipping!).
const SEATS := {
	# Boatmen's Taproom benches around carved teak tables (Zone V — shifted 0.26 m forward of backrest!)
	"tap_1": {"at": Vector3(44.2, 2.4,  9.48), "yaw": 0.0,       "node": "taproom_mid"},
	"tap_2": {"at": Vector3(45.8, 2.4,  9.48), "yaw": 0.0,       "node": "taproom_mid"},
	"tap_3": {"at": Vector3(44.2, 2.4, 12.32), "yaw": PI,        "node": "taproom_mid"},
	"tap_4": {"at": Vector3(45.8, 2.4, 12.32), "yaw": PI,        "node": "taproom_mid"},
	"tap_5": {"at": Vector3(44.2, 2.4, 16.68), "yaw": 0.0,       "node": "taproom_mid"},
	"tap_6": {"at": Vector3(45.8, 2.4, 16.68), "yaw": 0.0,       "node": "taproom_mid"},

	# Customs Verandah shaded colonnade waiting benches (Zone III)
	"ver_1": {"at": Vector3( 9.5, 2.4,  5.92), "yaw": PI,        "node": "customs_ver"},
	"ver_2": {"at": Vector3(11.3, 2.4,  5.92), "yaw": PI,        "node": "customs_ver"},
	"ver_3": {"at": Vector3(18.7, 2.4,  5.92), "yaw": PI,        "node": "customs_ver"},
	"ver_4": {"at": Vector3(20.5, 2.4,  5.92), "yaw": PI,        "node": "customs_ver"},

	# Upper Sail-Making Loft sewing benches (Zone VIII — shifted 0.28 m east of west backrest at x=-40.8, 2.8 m clear of sail bolt!)
	"sail_1": {"at": Vector3(-40.52, 7.2, 25.0), "yaw": PI * 0.5, "node": "sail_floor"},
	"sail_2": {"at": Vector3(-40.52, 7.2, 28.0), "yaw": PI * 0.5, "node": "sail_floor"},
	"sail_3": {"at": Vector3(-40.52, 7.2, 31.0), "yaw": PI * 0.5, "node": "sail_floor"},
}

## Dispersed active work slots so zero rooms ever clump NPCs in one spot!
const STATION_SLOTS := {
	"pier_root":      [Vector3(12.0, 2.4, -4.5), Vector3(15.5, 2.4, -5.5), Vector3(11.5, 2.4, 1.5), Vector3(17.5, 2.4, 1.2)],
	"pier_crane":     [Vector3(30.5, 3.6, -1.5), Vector3(33.5, 3.6, -0.8), Vector3(36.8, 3.6, -1.6), Vector3(39.5, 3.6, -4.5), Vector3(28.0, 3.6, -4.2), Vector3(34.5, 3.6, 1.4)],
	"pier_berth":     [Vector3(46.5, 3.6, -5.0), Vector3(48.5, 3.6, -0.8), Vector3(45.5, 3.6, 0.8)],
	"contra_bot":     [Vector3(24.8, 0.2, -11.4), Vector3(26.8, 0.2, -11.4)],
	"under_pier_w":   [Vector3(28.5, 0.2, -4.2), Vector3(31.5, 0.2, -1.8)],
	"under_pier_mid": [Vector3(38.0, 0.2, -4.0), Vector3(42.0, 0.2, -1.8)],
	"sluice_vault":   [Vector3(56.0, 0.2, -4.5), Vector3(59.0, 0.2, -1.5)],
	"light_base":     [Vector3(56.2, 3.6, -4.8), Vector3(59.2, 3.6, -1.4)],
	"light_belfry":   [Vector3(60.4, 18.5, -0.4), Vector3(60.8, 18.5, -5.2)],
	"customs_ver":    [Vector3(11.5, 2.4, 9.2), Vector3(18.5, 2.4, 9.2), Vector3(14.5, 2.4, 7.6)],
	"customs_desk":   [Vector3(11.0, 2.4, 15.8), Vector3(13.8, 2.4, 16.4), Vector3(18.4, 2.4, 16.0)],
	"customs_hall":   [Vector3(10.5, 2.4, 22.5), Vector3(15.0, 2.4, 23.8), Vector3(19.6, 2.4, 22.2), Vector3(17.5, 2.4, 25.5), Vector3(12.2, 2.4, 25.2)],
	"escrow_vault":   [Vector3(18.0, 2.4, 33.8), Vector3(21.4, 2.4, 33.8), Vector3(18.4, 2.4, 32.0), Vector3(21.6, 2.4, 32.0)],
	"wh_apron":       [Vector3(-9.0, 2.4, -0.6), Vector3(-3.5, 2.4, -0.8), Vector3(1.8, 2.4, -0.5), Vector3(-6.2, 2.4, 1.8)],
	"wh_timber":      [Vector3(-10.2, 2.4, 11.5), Vector3(-8.2, 2.4, 18.5), Vector3(-10.0, 2.4, 23.5)],
	"wh_trade":       [Vector3(-0.8, 2.4, 12.2), Vector3(2.4, 2.4, 16.8), Vector3(0.5, 2.4, 22.4)],
	"oil_yard":       [Vector3(-8.5, 2.4, 32.2), Vector3(-1.5, 2.4, 32.6), Vector3(6.5, 2.4, 32.2), Vector3(11.8, 2.4, 32.8)],
	"serai_arc":      [Vector3(28.0, 2.4, 8.8), Vector3(34.5, 2.4, 9.2), Vector3(37.5, 2.4, 11.2)],
	"taproom_mid":    [Vector3(49.5, 2.4, 11.5), Vector3(48.8, 2.4, 16.2), Vector3(43.2, 2.4, 20.5)],
	"serai_court":    [Vector3(27.8, 2.4, 20.2), Vector3(35.8, 2.4, 20.5), Vector3(28.2, 2.4, 28.5), Vector3(36.2, 2.4, 28.8), Vector3(31.8, 2.4, 18.2), Vector3(32.5, 2.4, 30.8)],
	"serai_stables":  [Vector3(44.5, 2.4, 27.2), Vector3(48.5, 2.4, 30.2), Vector3(45.2, 2.4, 31.8)],
	"wagon_corral":   [Vector3(28.5, 2.4, 38.5), Vector3(34.5, 2.4, 41.2), Vector3(41.5, 2.4, 37.8), Vector3(47.5, 2.4, 40.5), Vector3(30.5, 2.4, 41.5), Vector3(44.5, 2.4, 41.2)],
	"dd_east_rim":    [Vector3(-17.0, 2.4, -3.5), Vector3(-16.8, 2.4, 4.5), Vector3(-17.2, 2.4, 10.2)],
	"dd_west_rim":    [Vector3(-41.0, 2.4, -3.2), Vector3(-40.8, 2.4, 4.8), Vector3(-41.2, 2.4, 10.2)],
	"dd_basin_s":     [Vector3(-31.8, -1.8, 11.4), Vector3(-26.2, -1.8, 11.4), Vector3(-29.0, -1.8, 12.2)],
	"dd_basin_w":     [Vector3(-35.6, -1.8, -4.8), Vector3(-33.6, -1.8, -0.6), Vector3(-35.4, -1.8, 3.6), Vector3(-33.6, -1.8, 7.6), Vector3(-35.2, -1.8, 10.6)],
	"dd_basin_e":     [Vector3(-22.8, -1.8, -5.2), Vector3(-23.0, -1.8, -1.4), Vector3(-22.8, -1.8, 2.2), Vector3(-23.0, -1.8, 5.8), Vector3(-22.8, -1.8, 9.2)],
	"dd_pump_cellar": [Vector3(-41.0, -1.8, 4.8), Vector3(-40.5, -1.8, 9.4)],
	"sw_slipway":     [Vector3(-33.4, 2.4, 25.2), Vector3(-32.8, 2.4, 30.8), Vector3(-25.4, 2.4, 27.6), Vector3(-35.4, 2.4, 22.8)],
	"sw_caulk":       [Vector3(-39.6, 2.4, 22.8), Vector3(-38.8, 2.4, 27.6), Vector3(-35.8, 2.4, 24.4), Vector3(-39.6, 2.4, 32.6)],
	"sw_east":        [Vector3(-17.2, 2.4, 20.5), Vector3(-16.8, 2.4, 28.5), Vector3(-17.0, 2.4, 34.2)],
	"sail_floor":     [Vector3(-34.5, 7.2, 24.5), Vector3(-28.5, 7.2, 24.5), Vector3(-32.0, 7.2, 33.5)],
	"rope_walk_w":    [Vector3(-19.0, 7.2, 31.8), Vector3(-12.0, 7.2, 34.2)],
	"rope_walk_e":    [Vector3( -2.0, 7.2, 31.8), Vector3(  7.5, 7.2, 34.2)],
	"chart_room":     [Vector3(-20.2, 7.2, 22.0), Vector3(-17.5, 7.2, 24.5)],
}
