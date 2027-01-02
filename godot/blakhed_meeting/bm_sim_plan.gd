extends RefCounted
## BLAKHED MEETING GROUNDS WALK GRAPH, SEATS & DISPERSED WORK/ASSEMBLY SLOTS (2027-01-02).
## Every waypoint, seat, and slot lies strictly inside walkable floor bounds of bm_plan.gd
## across all 8 zones and 7 elevations (-3.2 m Dugout Ice-House to +4.2 m Double Hall Gallery!).

const WAYPOINTS := {
	# Zone 1: bm_truce_square (y = 0.0 m)
	"sq_north":      Vector3(  0.0,  0.00, -31.0),
	"sq_north_w":    Vector3( -9.5,  0.00, -26.5),
	"sq_north_e":    Vector3(  9.5,  0.00, -26.5),
	"sq_peace_n":    Vector3(  0.0,  0.00,  -9.5),
	"sq_peace_w":    Vector3( -9.5,  0.00,   0.0),
	"sq_peace_e":    Vector3(  9.5,  0.00,   0.0),
	"sq_peace_s":    Vector3(  0.0,  0.00,   9.5),
	"sq_west_mid":   Vector3(-28.0,  0.00,   0.0),
	"sq_west_n":     Vector3(-26.0,  0.00, -22.0),
	"sq_west_s":     Vector3(-32.0,  0.00,  26.0),
	"sq_east_mid":   Vector3( 28.0,  0.00,   0.0),
	"sq_east_n":     Vector3( 26.0,  0.00, -22.0),
	"sq_east_s":     Vector3( 25.0,  0.00,  26.0),
	"sq_south":      Vector3(  0.0,  0.00,  31.0),

	# Zone 2: bm_double_hall (y = 0.0 / +4.2 m)
	"dh_entry":      Vector3(-46.8,  0.00,   0.0),
	"dh_east":       Vector3(-52.8,  0.00,  -2.0),
	"dh_east_n":     Vector3(-52.8,  0.00,  -8.8),
	"dh_center":     Vector3(-60.8,  0.00,   0.0),
	"dh_dais":       Vector3(-60.8,  0.00, -10.5),
	"dh_fowlers":    Vector3(-70.2,  0.00,   0.0),
	"dh_stair_bot":  Vector3(-53.6,  0.00,   5.8),
	"dh_stair_mid":  Vector3(-53.6,  2.10,  14.2),
	"dh_gallery":    Vector3(-47.2,  4.20,   0.0),
	"dh_gallery_s":  Vector3(-47.2,  4.20,  11.8),

	# Zone 3: bm_market_hall (y = 0.0 m)
	"mh_weigh":      Vector3( 54.0,  0.00,   2.8),
	"mh_weigh_n":    Vector3( 54.0,  0.00,  -8.5),
	"mh_smithy":     Vector3( 54.0,  0.00, -18.0),
	"mh_ropewalk":   Vector3( 71.2,  0.00,   0.0),
	"mh_ropewalk_n": Vector3( 71.2,  0.00, -14.0),

	# Zone 4: bm_heads_house (y = 0.0 / +3.6 m)
	"hh_parlor":     Vector3(  0.0,  0.00, -44.0),
	"hh_archive":    Vector3(  0.0,  0.00, -58.0),
	"hh_granary":    Vector3( 21.0,  0.00, -44.0),
	"hh_stair_bot":  Vector3( 18.6,  0.00, -53.2),
	"hh_stair_mid":  Vector3( 18.6,  1.80, -46.2),
	"hh_porch":      Vector3(  0.0,  3.60, -42.5),

	# Zone 5: bm_icehouse (y = 0.0 -> -3.2 m)
	"ih_bay":        Vector3(  0.0,  0.00,  40.0),
	"ih_ramp_top":   Vector3(  0.0,  0.00,  43.8),
	"ih_ramp_bot":   Vector3(  0.0, -3.20,  50.2),
	"ih_vault":      Vector3(  0.0, -3.20,  54.2),
	"ih_vault_w":    Vector3( -6.5, -3.20,  56.5),
	"ih_vault_e":    Vector3(  6.5, -3.20,  56.5),

	# Zone 6: bm_halting (y = 0.0 m)
	"ht_hearth":     Vector3(-32.0,  0.00,  44.5),
	"ht_bunks":      Vector3(-32.0,  0.00,  60.0),
	"ht_copper":     Vector3(-56.5,  0.00,  45.5),
	"ht_kradz":      Vector3(-56.5,  0.00,  58.5),

	# Zone 7: bm_cairn_hall (y = 0.0 -> +1.8 -> +0.6 m)
	"ch_approach":   Vector3( 23.0,  0.00,  48.0),
	"ch_vestibule":  Vector3( 30.6,  1.80,  48.0),
	"ch_vault":      Vector3( 42.0,  1.80,  48.0),
	"ch_tallies":    Vector3( 45.8,  1.80,  48.0),
	"ch_overlook":   Vector3( 58.0,  1.80,  48.0),
	"ch_steps_top":  Vector3( 58.0,  1.80,  60.5),

	# Zone 8: bm_fairfell (y = +0.6 / +2.4 m)
	"ff_apron_w":    Vector3(-24.0,  0.60,  73.0),
	"ff_apron_e":    Vector3( 24.0,  0.60,  73.0),
	"ff_judges":     Vector3(  0.0,  2.40,  73.6),
	"ff_oval_n":     Vector3(  0.0,  0.60,  80.2),
	"ff_oval_w":     Vector3(-32.8,  0.60,  97.0),
	"ff_oval_e":     Vector3( 32.8,  0.60,  97.0),
	"ff_winterings": Vector3(-52.5,  0.60,  90.5),
	"ff_winter_n":   Vector3(-56.0,  0.60,  73.0),
	"ff_pens":       Vector3( 44.0,  0.60,  90.5),
	"ff_pens_n":     Vector3( 56.0,  0.60,  72.0),
}

const EDGES: Array[Array] = [
	# Zone 1 Square
	["sq_north", "sq_north_w"], ["sq_north", "sq_north_e"], ["sq_north", "sq_peace_n"],
	["sq_north_w", "sq_west_n"], ["sq_north_e", "sq_east_n"],
	["sq_peace_n", "sq_peace_w"], ["sq_peace_n", "sq_peace_e"],
	["sq_peace_w", "sq_peace_s"], ["sq_peace_e", "sq_peace_s"],
	["sq_peace_s", "sq_south"], ["sq_west_n", "sq_west_mid"], ["sq_west_mid", "sq_west_s"],
	["sq_west_mid", "sq_peace_w"], ["sq_west_s", "sq_south"],
	["sq_east_n", "sq_east_mid"], ["sq_east_mid", "sq_east_s"],
	["sq_east_mid", "sq_peace_e"], ["sq_east_s", "sq_south"],

	# Zone 2 Double Hall
	["sq_west_mid", "dh_entry"], ["dh_entry", "dh_east"], ["dh_east", "dh_east_n"],
	["dh_east", "dh_center"], ["dh_center", "dh_dais"], ["dh_center", "dh_fowlers"],
	["dh_dais", "dh_fowlers"], ["dh_east", "dh_stair_bot"], ["dh_stair_bot", "dh_stair_mid"],
	["dh_stair_mid", "dh_gallery_s"], ["dh_gallery_s", "dh_gallery"],

	# Zone 3 Market Hall & Ropewalk & Smithy
	["sq_east_mid", "mh_weigh"], ["sq_east_n", "mh_smithy"],
	["mh_weigh", "mh_weigh_n"], ["mh_weigh_n", "mh_smithy"],
	["mh_weigh", "mh_ropewalk"], ["mh_ropewalk", "mh_ropewalk_n"], ["mh_smithy", "mh_ropewalk_n"],

	# Zone 4 Head's House
	["sq_north", "hh_parlor"], ["sq_east_n", "hh_granary"],
	["hh_parlor", "hh_archive"], ["hh_parlor", "hh_granary"],
	["hh_granary", "hh_stair_bot"], ["hh_stair_bot", "hh_stair_mid"], ["hh_stair_mid", "hh_porch"],

	# Zone 5 Ice-House (-3.2 m)
	["sq_south", "ih_bay"], ["ih_bay", "ih_ramp_top"], ["ih_ramp_top", "ih_ramp_bot"],
	["ih_ramp_bot", "ih_vault"], ["ih_vault", "ih_vault_w"], ["ih_vault", "ih_vault_e"],

	# Zone 6 Halting House, Coppersmith & Kradz
	["sq_west_s", "ht_hearth"], ["ih_bay", "ht_hearth"],
	["ht_hearth", "ht_bunks"], ["ht_hearth", "ht_copper"],
	["ht_copper", "ht_kradz"], ["ht_bunks", "ht_kradz"],

	# Zone 7 Cairn Hall (+1.8 m)
	["sq_east_s", "ch_approach"], ["ih_bay", "ch_approach"],
	["ch_approach", "ch_vestibule"], ["ch_vestibule", "ch_vault"],
	["ch_vault", "ch_tallies"], ["ch_vault", "ch_overlook"], ["ch_overlook", "ch_steps_top"],

	# Zone 8 Fairfell (+0.6 / +2.4 m)
	["ht_bunks", "ff_apron_w"], ["ht_kradz", "ff_winter_n"], ["ch_steps_top", "ff_pens_n"],
	["ff_apron_w", "ff_judges"], ["ff_apron_e", "ff_judges"],
	["ff_apron_w", "ff_oval_n"], ["ff_apron_e", "ff_oval_n"],
	["ff_apron_w", "ff_winter_n"], ["ff_winter_n", "ff_winterings"],
	["ff_winterings", "ff_oval_w"], ["ff_oval_n", "ff_oval_w"], ["ff_oval_n", "ff_oval_e"],
	["ff_apron_e", "ff_pens_n"], ["ff_pens_n", "ff_pens"], ["ff_pens", "ff_oval_e"],
]

## Clean non-clipping seats across Double Hall benches, Halting House & Truce Square!
const SEATS := {
	"dh_f1": {"at": Vector3(-67.9, 0.0, -9.8), "yaw":  PI * 0.5, "node": "dh_fowlers"},
	"dh_f2": {"at": Vector3(-67.9, 0.0, -8.2), "yaw":  PI * 0.5, "node": "dh_fowlers"},
	"dh_f3": {"at": Vector3(-67.9, 0.0, -3.8), "yaw":  PI * 0.5, "node": "dh_fowlers"},
	"dh_f4": {"at": Vector3(-67.9, 0.0, -2.2), "yaw":  PI * 0.5, "node": "dh_fowlers"},
	"dh_f5": {"at": Vector3(-67.9, 0.0,  2.2), "yaw":  PI * 0.5, "node": "dh_fowlers"},
	"dh_f6": {"at": Vector3(-67.9, 0.0,  3.8), "yaw":  PI * 0.5, "node": "dh_fowlers"},
	"dh_i1": {"at": Vector3(-54.5, 0.0, -9.8), "yaw": -PI * 0.5, "node": "dh_east_n"},
	"dh_i2": {"at": Vector3(-54.5, 0.0, -8.2), "yaw": -PI * 0.5, "node": "dh_east_n"},
	"dh_i3": {"at": Vector3(-54.5, 0.0, -3.8), "yaw": -PI * 0.5, "node": "dh_east"},
	"dh_i4": {"at": Vector3(-54.5, 0.0, -2.2), "yaw": -PI * 0.5, "node": "dh_east"},
	"dh_i5": {"at": Vector3(-54.5, 0.0,  2.2), "yaw": -PI * 0.5, "node": "dh_east"},
	"dh_i6": {"at": Vector3(-54.5, 0.0,  3.8), "yaw": -PI * 0.5, "node": "dh_east"},
	"ht_s1": {"at": Vector3(-38.6, 0.0, 40.5), "yaw":  0.0,      "node": "ht_hearth"},
	"ht_s2": {"at": Vector3(-36.4, 0.0, 40.5), "yaw":  0.0,      "node": "ht_hearth"},
	"ht_s3": {"at": Vector3(-38.6, 0.0, 49.5), "yaw":  PI,       "node": "ht_hearth"},
	"ht_s4": {"at": Vector3(-36.4, 0.0, 49.5), "yaw":  PI,       "node": "ht_hearth"},
	"sq_b1": {"at": Vector3( -5.2, 0.0,  5.6), "yaw":  PI,       "node": "sq_peace_s"},
	"sq_b2": {"at": Vector3( -3.8, 0.0,  5.6), "yaw":  PI,       "node": "sq_peace_s"},
	"sq_b3": {"at": Vector3(  3.8, 0.0,  5.6), "yaw":  PI,       "node": "sq_peace_s"},
	"sq_b4": {"at": Vector3(  5.2, 0.0,  5.6), "yaw":  PI,       "node": "sq_peace_s"},
}

## Dispersed active work, trade, moot & fair slots (zero stacked clumps, clean foreground sightlines!).
const STATION_SLOTS := {
	"sq_north":      [Vector3(-3.4, 0.0, -25.2), Vector3(3.4, 0.0, -24.6), Vector3(-10.4, 0.0, -20.8), Vector3(10.4, 0.0, -20.8), Vector3(-3.2, 0.0, -17.6), Vector3(3.6, 0.0, -16.8)],
	"sq_peace_n":    [Vector3(-4.6, 0.0, -8.2),  Vector3(-3.1, 0.0, -8.9), Vector3(1.8, 0.0, -8.6),  Vector3(3.4, 0.0, -8.0),  Vector3(-2.6, 0.0, -5.8), Vector3(0.9, 0.0, -6.1), Vector3(4.0, 0.0, -5.6)],
	"sq_peace_w":    [Vector3(-8.4, 0.0, -2.4),  Vector3(-9.5, 0.0, -0.8), Vector3(-8.2, 0.0,  2.6), Vector3(-9.8, 0.0,  3.8), Vector3(-11.2, 0.0, 1.2), Vector3(-6.8, 0.0, -3.8), Vector3(-6.6, 0.0, 4.0)],
	"sq_peace_e":    [Vector3( 8.4, 0.0, -2.6),  Vector3( 9.6, 0.0, -0.9), Vector3( 8.2, 0.0,  2.4), Vector3( 9.8, 0.0,  3.6), Vector3( 11.4, 0.0, 1.4), Vector3( 6.8, 0.0, -3.8), Vector3( 6.6, 0.0, 4.0)],
	"sq_peace_s":    [Vector3(-4.8, 0.0,  8.4),  Vector3(-3.2, 0.0,  9.0), Vector3( 1.8, 0.0,  8.8), Vector3(  3.6, 0.0,  8.2), Vector3( -7.8, 0.0,  9.8), Vector3( 7.6, 0.0,  9.6)],
	"sq_west_mid":   [Vector3(-19.2, 0.0, -10.8), Vector3(-19.0, 0.0, 10.6), Vector3(-25.8, 0.0, -9.2), Vector3(-25.4, 0.0, 9.6), Vector3(-31.8, 0.0, -2.2), Vector3(-31.5, 0.0, 2.6)],
	"sq_east_mid":   [Vector3( 19.0, 0.0, -10.8), Vector3( 19.2, 0.0, 10.6), Vector3( 25.8, 0.0, -9.2), Vector3( 25.4, 0.0, 9.6), Vector3( 31.8, 0.0, -2.2), Vector3( 31.5, 0.0, 2.6)],
	"dh_dais":       [Vector3(-60.8, 0.54, -12.6), Vector3(-58.2, 0.0, -10.8), Vector3(-63.4, 0.0, -10.8), Vector3(-60.8, 0.0, -9.4)],
	"dh_fowlers":    [Vector3(-70.4, 0.0, -9.8), Vector3(-70.9, 0.0, -6.4), Vector3(-66.6, 0.0, -3.6), Vector3(-67.4, 0.0, 5.4), Vector3(-70.3, 0.0, 5.0), Vector3(-70.6, 0.0, 8.9), Vector3(-65.4, 0.0, -7.2), Vector3(-66.3, 0.0, -0.4), Vector3(-65.2, 0.0, 7.3)],
	"dh_east_n":     [Vector3(-52.2, 0.0, -11.4), Vector3(-52.9, 0.0, -8.0), Vector3(-52.0, 0.0, -4.8), Vector3(-52.8, 0.0, -1.5), Vector3(-52.1, 0.0, 1.9), Vector3(-52.8, 0.0, 5.2), Vector3(-55.7, 0.0, -6.9), Vector3(-56.6, 0.0, 1.1), Vector3(-55.8, 0.0, 7.5)],
	"dh_gallery":    [Vector3(-47.8, 4.2, -10.2), Vector3(-47.8, 4.2, -6.4), Vector3(-47.8, 4.2, -2.6), Vector3(-47.8, 4.2, 1.4), Vector3(-47.8, 4.2, 5.2), Vector3(-47.8, 4.2, 8.8)],
	"mh_weigh":      [Vector3( 56.6, 0.0,  2.2), Vector3( 50.8, 0.0,  2.6), Vector3( 51.0, 0.0, -5.2), Vector3( 57.4, 0.0, -5.2), Vector3( 53.8, 0.0, 5.4), Vector3( 49.4, 0.0, -2.4), Vector3( 59.2, 0.0, 0.8)],
	"mh_ropewalk":   [Vector3( 71.2, 0.0, -11.5), Vector3( 71.2, 0.0, -6.2), Vector3( 77.6, 0.0, -3.5), Vector3( 77.6, 0.0, 4.2), Vector3( 71.4, 0.0, 10.8)],
	"mh_smithy":     [Vector3( 51.4, 0.0, -18.2), Vector3( 56.6, 0.0, -18.2), Vector3( 54.0, 0.0, -23.6)],
	"hh_parlor":     [Vector3( -6.2, 0.0, -46.5), Vector3( -3.2, 0.0, -46.5), Vector3( -1.8, 0.0, -43.9), Vector3( -4.4, 0.0, -41.3)],
	"hh_archive":    [Vector3( -1.4, 0.0, -58.4), Vector3(  1.4, 0.0, -58.4)],
	"hh_porch":      [Vector3( -3.5, 3.6, -38.8), Vector3(  3.5, 3.6, -38.8)],
	"ih_bay":        [Vector3( -4.6, 0.0,  39.4), Vector3(  4.6, 0.0,  39.4), Vector3( -1.8, 0.0,  37.8)],
	"ih_vault":      [Vector3( -4.8, -3.2, 54.2), Vector3(  4.8, -3.2, 54.2), Vector3( -4.4, -3.2, 58.6), Vector3( 4.4, -3.2, 58.6), Vector3(-6.2, -3.2, 56.2)],
	"ht_hearth":     [Vector3(-29.5, 0.0,  44.5), Vector3(-32.2, 0.0,  45.2), Vector3(-24.8, 0.0,  40.8), Vector3(-35.5, 0.0, 44.5)],
	"ht_copper":     [Vector3(-54.8, 0.0,  43.8), Vector3(-58.4, 0.0,  44.4), Vector3(-56.2, 0.0,  41.4)],
	"ht_kradz":      [Vector3(-55.2, 0.0,  57.6), Vector3(-61.2, 0.0,  58.5), Vector3(-57.8, 0.0,  62.6), Vector3(-53.4, 0.0, 61.8)],
	"ch_vault":      [Vector3( 38.5, 1.8,  48.0), Vector3( 43.2, 1.8,  51.5), Vector3( 45.2, 1.8,  46.2)],
	"ff_apron_w":    [Vector3(-27.4, 0.6,  82.0), Vector3(-21.6, 0.6,  83.6), Vector3(-23.2, 0.6,  76.8)],
	"ff_judges":     [Vector3(  0.0, 2.4,  73.2), Vector3( -5.8, 2.4,  73.6), Vector3(  5.6, 2.4,  73.6), Vector3(-2.4, 2.4, 72.4)],
	"ff_oval_n":     [Vector3(-13.2, 0.6,  80.8), Vector3(-11.4, 0.6,  79.4), Vector3( -5.4, 0.6,  80.6), Vector3( -3.8, 0.6,  79.2), Vector3( 2.8, 0.6,  80.4), Vector3( 4.6, 0.6,  79.3), Vector3(11.6, 0.6,  80.9), Vector3(17.8, 0.6,  81.2), Vector3(23.4, 0.6,  84.2), Vector3(-16.2, 0.6, 78.6), Vector3(28.4, 0.6, 85.8), Vector3(31.2, 0.6, 90.8), Vector3(33.2, 0.6, 94.4), Vector3(31.5, 0.6, 99.2)],
	"ff_winterings": [Vector3(-50.5, 0.6,  90.0), Vector3(-55.2, 0.6,  86.5), Vector3(-51.8, 0.6,  98.0), Vector3(-58.0, 0.6,  94.5), Vector3(-42.5, 0.6, 83.5), Vector3(-47.5, 0.6, 94.0)],
	"ff_pens":       [Vector3( 37.2, 0.6,  80.5), Vector3( 37.2, 0.6,  93.5), Vector3( 37.5, 0.6, 106.5), Vector3( 42.8, 0.6, 103.0)],
}
