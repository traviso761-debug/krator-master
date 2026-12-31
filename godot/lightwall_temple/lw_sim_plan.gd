extends RefCounted
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE WALK GRAPH, SEATS & WORK STATIONS (2026-12-30).
## Every waypoint, voting slot, and seat lies strictly inside walkable floor bounds of lw_plan.gd.
## Includes the Sa'arḍē Shadow-Vote Assembly voting rows between the 8 Count-Lamps (x=-2.2)
## and the Indigo-Ruled White Count Wall (x=-9.6) so raised hands cast crisp shadows across the wall!

const WAYPOINTS := {
	# Zone I: stair_foot_treaty (y = -10.2 m climbing up cliff_switchback_stair to 0.0 m)
	"plaza_south":     Vector3(  0.0, -10.20,  28.5),
	"plaza_stele":     Vector3( -6.5, -10.20,  25.5),
	"plaza_balance":   Vector3(  5.5, -10.20,  25.5),
	"bazaar_west":     Vector3(-18.5, -10.20,  16.5),
	"bazaar_east":     Vector3( 18.5, -10.20,  16.5),
	"stair_foot":      Vector3( -4.2, -10.20,  18.6),
	"stair_l1":        Vector3(  4.5,  -7.65,  15.6),
	"stair_l2":        Vector3( -4.5,  -5.10,  12.8),
	"stair_l3":        Vector3(  4.5,  -2.55,  10.0),
	"stair_top":       Vector3( -4.5,   0.00,   7.4),

	# Zone II: wheel_walk_terrace (Band 1 0.0 m, Upper Visitor Balcony +5.2 m, Band 2 +10.2 m)
	"band1_mid":       Vector3(  0.0,   0.00,   4.0),
	"band1_east":      Vector3(  7.5,   0.00,   4.2),
	"wheel_walk_e":    Vector3(-14.2,   0.00,   4.5),
	"wheel_walk_mid":  Vector3(-24.0,   0.00,   4.8),
	"wheel_walk_w":    Vector3(-32.5,   0.00,   4.8),
	"asc_bot":         Vector3(-14.5,   0.00,   0.8),
	"asc_mid1":        Vector3(-13.0,   2.60,  -5.6),
	"asc_balc_land":   Vector3(-11.5,   5.20,   0.8),
	"balcony_w":       Vector3( -5.5,   5.20,   0.0),
	"balcony_mid":     Vector3(  0.0,   5.20,   0.0),
	"balcony_e":       Vector3(  5.5,   5.20,   0.0),
	"asc_mid2":        Vector3(-13.0,   7.70,  -5.6),
	"asc_top":         Vector3(-14.5,  10.20,   0.8),
	"band2_west":      Vector3(-24.0,  10.20,  -2.0),
	"band2_west_n":    Vector3(-24.0,  10.20, -18.0),
	"band2_north_w":   Vector3(-12.0,  10.20, -25.5),
	"band2_north_e":   Vector3(  4.0,  10.20, -25.5),
	"band2_helio_n":   Vector3( 18.0,  10.20, -16.0),
	"band2_helio":     Vector3( 19.0,  10.20,  -2.0),
	"east_st_top":     Vector3( 31.0,  10.20,   0.6),
	"east_st_m2":      Vector3( 31.0,   5.10,   0.6),
	"east_st_bot":     Vector3( 29.5,   0.00,   0.4),

	# Zone III: glaziers_tea_hall (y = 0.0 m)
	"tea_porch":       Vector3( 19.0,   0.00,   5.6),
	"tea_south":       Vector3( 19.0,   0.00,   1.8),
	"tea_center":      Vector3( 19.0,   0.00,  -2.5),
	"tea_west":        Vector3( 13.0,   0.00,  -4.5),
	"tea_north":       Vector3( 19.0,   0.00,  -6.6),

	# Zone IV: count_wall_temple (y = 0.0 m)
	"narthex_mid":     Vector3(  0.0,   0.00,   0.0),
	"nave_south":      Vector3(  0.0,   0.00,  -4.8),
	"nave_center":     Vector3(  2.0,   0.00, -11.5),
	"nave_vote_s":     Vector3( -5.2,   0.00,  -8.2),
	"nave_vote_m":     Vector3( -5.2,   0.00, -11.8),
	"nave_vote_n":     Vector3( -5.2,   0.00, -15.4),
	"nave_shrine":     Vector3(  0.0,   0.00, -18.2),
	"nave_west_door":  Vector3( -8.2,   0.00, -19.5),
	"nave_east_door":  Vector3(  8.2,   0.00, -13.0),
	"back_pass_w":     Vector3( -6.2,   0.00, -24.0),
	"back_pass_e":     Vector3(  6.2,   0.00, -24.0),

	# Zone V: register_monks (y = +0.4 m)
	"reg_south":       Vector3( 19.0,   0.40, -10.0),
	"reg_center":      Vector3( 18.5,   0.40, -13.2),
	"reg_east":        Vector3( 24.0,   0.40, -13.2),
	"mill_center":     Vector3( 19.0,   0.40, -21.0),
	"mill_west":       Vector3( 12.5,   0.40, -22.8),

	# Zone VI: moonglass_glassworks (y = 0.0 m)
	"gw_vestibule":    Vector3(-24.0,   0.00,  -1.5),
	"gw_lapidary":     Vector3(-28.5,   0.00,  -4.2),
	"gw_gloryhole":    Vector3(-26.0,   0.00, -10.5),
	"gw_gangsaw":      Vector3(-16.0,   0.00, -10.5),
	"gw_mirror":       Vector3(-21.5,   0.00, -18.0),

	# Zone VII: potch_vein_gallery (y = -1.8 m)
	"adit_w_top":      Vector3(-19.0,   0.00, -23.4),
	"adit_w_bot":      Vector3(-19.0,  -1.80, -28.6),
	"adit_e_top":      Vector3(  6.0,   0.00, -26.2),
	"adit_e_bot":      Vector3(  6.0,  -1.80, -29.8),
	"vein_west":       Vector3(-19.0,  -1.80, -34.5),
	"vein_mid":        Vector3( -6.0,  -1.80, -35.0),
	"vein_east":       Vector3(  6.0,  -1.80, -34.5),

	# Zone VIII: dark_adit_face (y = -3.6 m)
	"dark_st_w":       Vector3( -7.0,  -2.70, -42.0),
	"dark_st_e":       Vector3( -1.0,  -2.70, -42.0),
	"dark_head_w":     Vector3( -8.5,  -3.60, -45.8),
	"dark_head_mid":   Vector3( -4.0,  -3.60, -46.0),
	"dark_head_e":     Vector3(  1.5,  -3.60, -45.8),
}

const EDGES: Array[Array] = [
	# Zone I
	["plaza_south", "plaza_stele"], ["plaza_south", "plaza_balance"],
	["plaza_stele", "plaza_balance"], ["plaza_stele", "bazaar_west"],
	["plaza_balance", "bazaar_east"], ["plaza_stele", "stair_foot"],
	["plaza_balance", "stair_foot"], ["stair_foot", "stair_l1"],
	["stair_l1", "stair_l2"], ["stair_l2", "stair_l3"],
	["stair_l3", "stair_top"], ["stair_top", "band1_mid"],

	# Zone II Band 1 -> Balcony -> Band 2 loop
	["band1_mid", "band1_east"], ["band1_mid", "wheel_walk_e"],
	["wheel_walk_e", "wheel_walk_mid"], ["wheel_walk_mid", "wheel_walk_w"],
	["wheel_walk_e", "asc_bot"], ["asc_bot", "asc_mid1"],
	["asc_mid1", "asc_balc_land"], ["asc_balc_land", "balcony_w"],
	["balcony_w", "balcony_mid"], ["balcony_mid", "balcony_e"],
	["asc_balc_land", "asc_mid2"], ["asc_mid2", "asc_top"],
	["asc_top", "band2_west"], ["band2_west", "band2_west_n"],
	["band2_west_n", "band2_north_w"], ["band2_north_w", "band2_north_e"],
	["band2_north_e", "band2_helio_n"], ["band2_helio_n", "band2_helio"],
	["band2_helio", "east_st_top"], ["east_st_top", "east_st_m2"],
	["east_st_m2", "east_st_bot"], ["east_st_bot", "tea_south"],

	# Zone III Tea Hall
	["band1_east", "tea_porch"], ["band1_east", "tea_south"],
	["tea_porch", "tea_south"], ["tea_south", "tea_center"],
	["tea_center", "tea_west"], ["tea_center", "tea_north"],
	["tea_west", "nave_south"], ["tea_north", "reg_south"],

	# Zone IV Count-Wall Temple
	["band1_mid", "narthex_mid"], ["narthex_mid", "nave_south"],
	["nave_south", "nave_center"], ["nave_south", "nave_vote_s"],
	["nave_vote_s", "nave_vote_m"], ["nave_vote_m", "nave_vote_n"],
	["nave_center", "nave_vote_m"], ["nave_center", "nave_east_door"],
	["nave_center", "nave_shrine"], ["nave_vote_n", "nave_shrine"],
	["nave_vote_n", "nave_west_door"], ["nave_shrine", "nave_west_door"],
	["nave_shrine", "back_pass_w"], ["nave_shrine", "back_pass_e"],
	["back_pass_w", "back_pass_e"],

	# Zone V Oidong Register & Pigment Mill
	["nave_east_door", "reg_center"], ["reg_south", "reg_center"],
	["reg_center", "reg_east"], ["reg_center", "mill_center"],
	["mill_center", "mill_west"], ["mill_west", "back_pass_e"],

	# Zone VI Moonglass Glassworks
	["wheel_walk_mid", "gw_vestibule"], ["gw_vestibule", "gw_lapidary"],
	["gw_vestibule", "gw_gloryhole"], ["gw_gloryhole", "gw_gangsaw"],
	["gw_gloryhole", "gw_mirror"], ["gw_gangsaw", "gw_mirror"],
	["gw_mirror", "nave_west_door"],

	# Zone VII Potch Vein Gallery Loop
	["gw_mirror", "adit_w_top"], ["adit_w_top", "adit_w_bot"],
	["adit_w_bot", "vein_west"], ["vein_west", "vein_mid"],
	["vein_mid", "vein_east"], ["vein_east", "adit_e_bot"],
	["adit_e_bot", "adit_e_top"], ["adit_e_top", "back_pass_e"],

	# Zone VIII Dark Adit Twin Loop
	["vein_mid", "dark_st_w"], ["vein_mid", "dark_st_e"],
	["dark_st_w", "dark_head_w"], ["dark_st_e", "dark_head_e"],
	["dark_head_w", "dark_head_mid"], ["dark_head_mid", "dark_head_e"],
]

## Seats with exact facing yaw & cushion clearance (ZERO clipping!).
const SEATS := {
	# Glaziers' Tea Hall Samovar Carpets & Cushions (Sanḍē Shared Tea Morning & daily social hearth!)
	"tea_1": {"at": Vector3(16.6, 0.0, -0.6), "yaw":  PI * 0.5, "node": "tea_center"},
	"tea_2": {"at": Vector3(16.6, 0.0, -2.4), "yaw":  PI * 0.5, "node": "tea_center"},
	"tea_3": {"at": Vector3(16.6, 0.0, -4.2), "yaw":  PI * 0.5, "node": "tea_center"},
	"tea_4": {"at": Vector3(21.4, 0.0, -0.6), "yaw": -PI * 0.5, "node": "tea_center"},
	"tea_5": {"at": Vector3(21.4, 0.0, -2.4), "yaw": -PI * 0.5, "node": "tea_center"},
	"tea_6": {"at": Vector3(21.4, 0.0, -4.2), "yaw": -PI * 0.5, "node": "tea_center"},
	"tea_7": {"at": Vector3(15.2, 0.0,  5.6), "yaw":  0.0,      "node": "tea_porch"},
	"tea_8": {"at": Vector3(22.8, 0.0,  5.6), "yaw":  0.0,      "node": "tea_porch"},

	# Oidong Register of the Veins Long-Watch Reading Benches (Vensḍē Audit — close enough to reach desk!)
	"reg_1": {"at": Vector3(17.1, 0.4, -12.1), "yaw":  PI * 0.5, "node": "reg_center"},
	"reg_2": {"at": Vector3(17.1, 0.4, -14.3), "yaw":  PI * 0.5, "node": "reg_center"},
	"reg_3": {"at": Vector3(20.5, 0.4, -12.1), "yaw": -PI * 0.5, "node": "reg_east"},
	"reg_4": {"at": Vector3(20.5, 0.4, -14.3), "yaw": -PI * 0.5, "node": "reg_east"},

	# Band 2 Sinter Lake Overlook Bench
	"b2_1":  {"at": Vector3(-24.8, 10.2, 0.2), "yaw": 0.0, "node": "band2_west"},
	"b2_2":  {"at": Vector3(-23.2, 10.2, 0.2), "yaw": 0.0, "node": "band2_west"},
}

## 32 dedicated Sa'arḍē Shadow-Vote Assembly standing positions strictly BETWEEN
## the 8 Low Wax Count-Lamps (x = -2.2) and the Indigo-Ruled White Count Wall (x = -9.6)!
## Arranged in organic, human-jittered clusters (NEVER rigid military grid rows, ZERO voters behind lamps!)
const SHADOW_VOTE_SLOTS: Array[Vector3] = [
	# Inner front clusters (x in [-7.2 .. -5.9], organic spacing!)
	Vector3(-6.8, 0.0,  -6.3), Vector3(-6.1, 0.0,  -7.2), Vector3(-6.9, 0.0,  -8.1), Vector3(-6.2, 0.0,  -9.0),
	Vector3(-7.0, 0.0,  -9.9), Vector3(-6.3, 0.0, -10.8), Vector3(-6.8, 0.0, -11.9), Vector3(-6.0, 0.0, -12.8),
	Vector3(-6.9, 0.0, -13.7), Vector3(-6.2, 0.0, -14.6), Vector3(-6.7, 0.0, -15.6), Vector3(-6.0, 0.0, -16.6),
	# Mid-beam hero clusters (x in [-5.4 .. -4.1], squarely in the Count-Lamp beam -> giant crisp voting shadows!)
	Vector3(-5.1, 0.0,  -6.7), Vector3(-4.4, 0.0,  -7.7), Vector3(-5.2, 0.0,  -8.6), Vector3(-4.3, 0.0,  -9.5),
	Vector3(-5.1, 0.0, -10.4), Vector3(-4.5, 0.0, -11.3), Vector3(-5.3, 0.0, -12.4), Vector3(-4.4, 0.0, -13.3),
	Vector3(-5.2, 0.0, -14.2), Vector3(-4.3, 0.0, -15.1), Vector3(-5.0, 0.0, -16.1), Vector3(-4.5, 0.0, -17.0),
	# Near-lamp tall-shadow rank (x in [-3.7 .. -3.0], still strictly WEST of the x = -2.2 lamp line!)
	Vector3(-3.5, 0.0,  -7.1), Vector3(-3.2, 0.0,  -8.5), Vector3(-3.6, 0.0,  -9.8), Vector3(-3.1, 0.0, -11.2),
	Vector3(-3.6, 0.0, -12.6), Vector3(-3.2, 0.0, -13.9), Vector3(-3.5, 0.0, -15.3), Vector3(-3.2, 0.0, -16.5),
]

## Dispersed active work slots so zero rooms ever clump NPCs in one stack!
const STATION_SLOTS := {
	"plaza_south":    [Vector3(-4.5, -10.2, 28.5), Vector3(0.4, -10.2, 29.2), Vector3(4.5, -10.2, 28.3), Vector3(-9.5, -10.2, 27.2), Vector3(9.5, -10.2, 27.2)],
	"plaza_stele":    [Vector3(-8.4, -10.2, 25.4), Vector3(-5.2, -10.2, 26.2), Vector3(-11.0, -10.2, 24.0)],
	"plaza_balance":  [Vector3( 3.6, -10.2, 25.4), Vector3( 7.2, -10.2, 25.4), Vector3( 5.5, -10.2, 27.0), Vector3( 9.4, -10.2, 24.6), Vector3( 1.8, -10.2, 24.8), Vector3( 8.0, -10.2, 26.6)],
	"bazaar_west":    [Vector3(-14.5, -10.2, 16.5), Vector3(-19.0, -10.2, 16.8), Vector3(-23.5, -10.2, 16.2)],
	"bazaar_east":    [Vector3( 14.5, -10.2, 16.5), Vector3( 19.0, -10.2, 16.8), Vector3( 23.5, -10.2, 16.2)],
	"band1_mid":      [Vector3(-3.2, 0.0, 4.2), Vector3(3.2, 0.0, 4.2), Vector3(0.0, 0.0, 4.8)],
	"wheel_walk_mid": [Vector3(-17.8, 0.0, 5.1), Vector3(-22.6, 0.0, 4.2), Vector3(-27.9, 0.0, 5.3), Vector3(-31.6, 0.0, 4.4)],
	"wheel_walk_w":   [Vector3(-31.5, 0.0, 4.5), Vector3(-34.0, 0.0, 5.0)],
	"balcony_mid":    [Vector3(-3.8, 5.2, -0.4), Vector3(-1.2, 5.2, -0.4), Vector3(1.4, 5.2, -0.4), Vector3(4.0, 5.2, -0.4)],
	"band2_west":     [Vector3(-22.0, 10.2, -4.5), Vector3(-26.5, 10.2, -6.5), Vector3(-24.0, 10.2, -11.5)],
	"band2_helio":    [Vector3( 17.5, 10.2, -1.5), Vector3( 21.0, 10.2, -3.2), Vector3( 19.0, 10.2, -8.5)],
	"tea_porch":      [Vector3( 15.5, 0.0, 5.8), Vector3( 22.5, 0.0, 5.8)],
	"tea_center":     [Vector3( 14.5, 0.0, -1.5), Vector3( 23.5, 0.0, -1.5), Vector3( 18.8, 0.0, 1.0), Vector3( 19.2, 0.0, -5.8)],
	"nave_center":    [Vector3(-2.5, 0.0, -7.2), Vector3( 3.2, 0.0, -9.5), Vector3(-3.0, 0.0, -13.5), Vector3( 3.5, 0.0, -14.8), Vector3( 5.8, 0.0, -11.0)],
	"nave_shrine":    [Vector3( 0.0, 0.0, -17.4), Vector3(-2.6, 0.0, -17.8), Vector3( 2.6, 0.0, -17.8), Vector3( 0.0, 0.0, -15.6)],
	"reg_center":     [Vector3( 14.2, 0.4, -10.5), Vector3( 21.8, 0.4, -12.6), Vector3( 18.8, 0.4, -15.6), Vector3( 24.5, 0.4, -10.2)],
	"mill_center":    [Vector3( 15.2, 0.4, -20.5), Vector3( 23.2, 0.4, -20.8), Vector3( 19.2, 0.4, -22.8)],
	"gw_vestibule":   [Vector3(-21.5, 0.0, -1.8), Vector3(-26.5, 0.0, -2.0)],
	"gw_lapidary":    [Vector3(-26.8, 0.0, -4.6), Vector3(-29.8, 0.0, -3.2), Vector3(-24.2, 0.0, -5.0), Vector3(-31.2, 0.0, -5.2)],
	"gw_gloryhole":   [Vector3(-26.2, 0.0, -10.2), Vector3(-24.8, 0.0, -11.4), Vector3(-26.5, 0.0, -8.8)],
	"gw_gangsaw":     [Vector3(-14.2, 0.0, -10.2), Vector3(-18.2, 0.0, -10.6), Vector3(-16.0, 0.0, -8.6)],
	"gw_mirror":      [Vector3(-23.5, 0.0, -17.8), Vector3(-18.5, 0.0, -17.6), Vector3(-14.0, 0.0, -18.8)],
	"vein_west":      [Vector3(-20.8, -1.8, -33.4), Vector3(-16.2, -1.8, -36.4), Vector3(-12.2, -1.8, -33.2)],
	"vein_mid":       [Vector3( -8.6, -1.8, -35.4), Vector3( -4.9, -1.8, -37.2), Vector3( -1.6, -1.8, -33.6), Vector3(-10.5, -1.8, -37.8)],
	"vein_east":      [Vector3(  3.4, -1.8, -33.8), Vector3(  8.0, -1.8, -36.4), Vector3( 11.0, -1.8, -33.0)],
	"dark_head_mid":  [Vector3( -6.8, -3.6, -45.6), Vector3( -3.5, -3.6, -45.8), Vector3(  0.6, -3.6, -45.6)],
}
