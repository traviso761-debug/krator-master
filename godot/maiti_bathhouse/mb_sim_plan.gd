extends RefCounted
## MĀITI-PHĀUNTAN HERO BATHHOUSE WALK GRAPH, SEATS & WORK STATIONS (2026-12-30).
## Every waypoint and seat sits strictly inside walkable floor bounds of mb_plan.gd.
## Three continuous loops connect Lake Erehwon Noble Quay, Mighty Fountain Forecourt,
## Grand Octagonal Hammam, White Lily Annex, Retreat Lobby, Aristocratic Suites,
## Panoramic Dulcimer Loggia, Stargazing Roof, Geothermal Hypocaust, and Smugglers' Sea-Cave.

const WAYPOINTS := {
	# Zone I: ghat_launch_quay (y = 0.0 m)
	"quay_pier":       Vector3(-23.0, 0.0,  36.0),
	"quay_bell":       Vector3(-16.0, 0.0,  34.0),
	"quay_palanquin":  Vector3(-26.0, 0.0,  30.0),
	"ghat_steps":      Vector3(  0.0, 0.0,  35.0),
	"ghat_west":       Vector3( -8.0, 0.0,  31.0),
	"ghat_east":       Vector3( 10.0, 0.0,  31.0),
	"toll_booth":      Vector3( 22.0, 0.0,  33.0),
	"shore_rocks":     Vector3( 36.2, 0.0,  31.5),
	"ramp_bot":        Vector3(-37.0, 0.0,  30.0),
	"ramp_mid":        Vector3(-37.0, 1.6,  14.0),
	"ramp_top":        Vector3(-37.0, 3.2,  -2.0),

	# Zone II: fountain_forecourt (y = 0.0 / +1.2 / +2.4 m)
	"sinter_mid":      Vector3(  0.0, 1.2,  22.0),
	"fountain_s":      Vector3(  0.0, 1.2,  16.0),
	"fountain_w":      Vector3( -7.5, 1.2,  13.0),
	"fountain_e":      Vector3(  8.0, 1.2,  13.0),
	"fountain_n":      Vector3(  0.0, 1.2,   9.8),
	"samovar_mid":     Vector3( 21.0, 1.2,  16.0),
	"samovar_s":       Vector3( 21.0, 1.2,  22.0),
	"vestibule_mid":   Vector3(  0.0, 2.4,   5.0),

	# Zone III: grand_hammam (y = +2.4 m)
	"hammam_s":        Vector3(  0.0, 2.4,  -0.6),
	"hammam_w":        Vector3( -7.8, 2.4,  -8.0),
	"hammam_e":        Vector3(  7.8, 2.4,  -8.0),
	"hammam_n":        Vector3(  0.0, 2.4, -15.5),
	"caldarium_mid":   Vector3( -9.0, 2.4,   5.0),
	"plunge_mid":      Vector3(  9.0, 2.4,   5.0),
	"tepidarium_w":    Vector3( -7.5, 2.4, -20.0),
	"tepidarium_e":    Vector3(  6.0, 2.4, -20.0),

	# Zone IV: white_lily_annex (y = +1.2 / +2.4 m)
	"cure_w":          Vector3( 15.0, 2.4,  -6.0),
	"cure_n":          Vector3( 20.0, 2.4, -11.5),
	"cure_e":          Vector3( 25.5, 2.4,  -6.0),
	"dispensary_mid":  Vector3( 31.0, 2.4,  -6.0),
	"cloister_mid":    Vector3( 20.0, 2.4, -18.0),
	"petition_mid":    Vector3( 31.0, 1.2,  14.0),

	# Zone V: retreat_lobby (y = +1.2 / +3.2 m)
	"guard_bot":       Vector3(-17.0, 1.2,  13.5),
	"gatehouse_mid":   Vector3(-28.0, 3.2,  -2.0),
	"tally_mid":       Vector3(-17.0, 3.2,   0.0),
	"wardrobe_mid":    Vector3(-28.0, 3.2,   9.0),

	# Zone VI: aristocratic_suites (y = +3.2 / +4.2 m)
	"stair_low":       Vector3(-14.0, 3.2,  -9.5),
	"stair_mid":       Vector3(-14.0, 4.2, -16.5),
	"emerald_mid":     Vector3(-24.0, 4.2, -15.0),
	"corridor_w":      Vector3(-10.0, 4.2, -23.5),
	"corridor_e":      Vector3( 12.0, 4.2, -23.5),
	"copper_mid":      Vector3( -4.0, 4.2, -30.0),
	"lattice_outer":   Vector3( 14.0, 4.2, -29.5),
	"lattice_inner":   Vector3( 24.5, 4.2, -30.5),

	# Zone VII: dulcimer_pavilion (y = +7.4 m & +10.8 m)
	"dulcimer_n":      Vector3(-18.0, 7.4,  -4.5),
	"dulcimer_mid":    Vector3(-23.0, 7.4,   3.0),
	"dulcimer_dais":   Vector3(-29.5, 7.4,   2.0),
	"parley_mid":      Vector3(-28.0, 7.4,  18.5),
	"roof_stair_bot":  Vector3(-37.0, 7.4,   0.0),
	"roof_stair_top":  Vector3(-37.0, 10.8, -12.0),
	"stargazing_mid":  Vector3(-25.0, 10.8, -15.0),

	# Zone VIII: sulfur_hypocaust (y = -3.6 m & 0.0 m sea-cave ledge)
	"hypo_stair_top":  Vector3( 29.5,  2.4, -18.0),
	"hypo_stair_bot":  Vector3( 31.0, -3.6, -15.2),
	"sluice_mid":      Vector3( 22.0, -3.6,  -7.0),
	"cistern_mid":     Vector3(  1.0, -3.6,  -8.0),
	"valve_mid":       Vector3(  1.0, -3.6, -25.0),
	"cave_bot":        Vector3( 37.5, -3.6,  -7.0),
	"cave_ledge":      Vector3( 36.2,  0.0,  15.0),
}

const EDGES: Array[Array] = [
	# Zone I: Quay & Ramp
	["quay_pier", "quay_bell"], ["quay_pier", "quay_palanquin"], ["quay_bell", "quay_palanquin"],
	["quay_bell", "ghat_west"], ["ghat_west", "ghat_steps"], ["ghat_steps", "ghat_east"],
	["ghat_east", "toll_booth"], ["toll_booth", "shore_rocks"],
	["quay_palanquin", "ramp_bot"], ["ramp_bot", "ramp_mid"], ["ramp_mid", "ramp_top"],

	# Zone II: Sinter Forecourt & Vestibule
	["ghat_steps", "sinter_mid"], ["sinter_mid", "fountain_s"],
	["fountain_s", "fountain_w"], ["fountain_s", "fountain_e"],
	["fountain_w", "fountain_n"], ["fountain_e", "fountain_n"],
	["fountain_e", "samovar_mid"], ["samovar_mid", "samovar_s"], ["samovar_s", "toll_booth"],
	["fountain_n", "vestibule_mid"],

	# Zone III: Grand Hammam
	["vestibule_mid", "hammam_s"], ["vestibule_mid", "caldarium_mid"], ["vestibule_mid", "plunge_mid"],
	["hammam_s", "caldarium_mid"], ["hammam_s", "plunge_mid"],
	["hammam_s", "hammam_w"], ["hammam_s", "hammam_e"],
	["hammam_w", "hammam_n"], ["hammam_e", "hammam_n"],
	["hammam_n", "tepidarium_w"], ["hammam_n", "tepidarium_e"], ["tepidarium_w", "tepidarium_e"],

	# Zone IV: White Lily Annex
	["hammam_e", "cure_w"], ["cure_w", "cure_n"], ["cure_n", "cure_e"], ["cure_w", "cure_e"],
	["cure_e", "dispensary_mid"], ["cure_n", "cloister_mid"], ["tepidarium_e", "cloister_mid"],
	["dispensary_mid", "petition_mid"], ["samovar_mid", "petition_mid"], ["petition_mid", "toll_booth"],

	# Zone V: Retreat Lobby
	["fountain_w", "guard_bot"], ["guard_bot", "tally_mid"],
	["ramp_top", "gatehouse_mid"], ["gatehouse_mid", "tally_mid"],
	["gatehouse_mid", "wardrobe_mid"], ["tally_mid", "wardrobe_mid"],

	# Zone VI: Aristocratic Suites
	["tally_mid", "stair_low"], ["stair_low", "stair_mid"],
	["stair_mid", "emerald_mid"], ["stair_mid", "corridor_w"],
	["corridor_w", "corridor_e"], ["corridor_w", "copper_mid"],
	["corridor_e", "lattice_outer"], ["lattice_outer", "lattice_inner"],

	# Zone VII: Dulcimer Pavilion & Roof
	["stair_mid", "dulcimer_n"], ["dulcimer_n", "dulcimer_mid"],
	["dulcimer_mid", "dulcimer_dais"], ["dulcimer_mid", "parley_mid"],
	["dulcimer_mid", "roof_stair_bot"], ["roof_stair_bot", "roof_stair_top"],
	["roof_stair_top", "stargazing_mid"],

	# Zone VIII: Hypocaust & Smugglers' Cave
	["cloister_mid", "hypo_stair_top"], ["hypo_stair_top", "hypo_stair_bot"],
	["hypo_stair_bot", "sluice_mid"], ["sluice_mid", "cistern_mid"],
	["cistern_mid", "valve_mid"], ["sluice_mid", "cave_bot"],
	["cave_bot", "cave_ledge"], ["cave_ledge", "shore_rocks"],
]

## Seated positions with exact facing yaw (radians; 0 = +Z south, PI = -Z north, PI/2 = +X east).
## Every seated actor is positioned 12 cm forward of the bench/chair center so robes NEVER clip backrests!
const SEATS := {
	# Samovar Tea Arbor wooden benches (facing table center)
	"tea_1":    {"at": Vector3( 18.2, 1.2,  14.8), "yaw":  PI * 0.5, "node": "samovar_mid"},
	"tea_2":    {"at": Vector3( 18.2, 1.2,  17.2), "yaw":  PI * 0.5, "node": "samovar_mid"},
	"tea_3":    {"at": Vector3( 23.6, 1.2,  14.8), "yaw": -PI * 0.5, "node": "samovar_mid"},
	"tea_4":    {"at": Vector3( 23.6, 1.2,  17.2), "yaw": -PI * 0.5, "node": "samovar_mid"},

	# Grand Hammam heated marble benches flanking the central Göbek Taşı
	"ham_1":    {"at": Vector3( -7.4, 2.4,  -5.5), "yaw":  PI * 0.5, "node": "hammam_w"},
	"ham_2":    {"at": Vector3( -7.4, 2.4, -10.5), "yaw":  PI * 0.5, "node": "hammam_w"},
	"ham_3":    {"at": Vector3(  7.4, 2.4,  -5.5), "yaw": -PI * 0.5, "node": "hammam_e"},
	"ham_4":    {"at": Vector3(  7.4, 2.4, -10.5), "yaw": -PI * 0.5, "node": "hammam_e"},

	# White Lily Consultation Cloister healing benches (facing north wall alcove)
	"lily_1":   {"at": Vector3( 16.5, 2.4, -17.2), "yaw":  0.0, "node": "cloister_mid"},
	"lily_2":   {"at": Vector3( 20.0, 2.4, -17.2), "yaw":  0.0, "node": "cloister_mid"},
	"lily_3":   {"at": Vector3( 23.5, 2.4, -17.2), "yaw":  0.0, "node": "cloister_mid"},

	# Panoramic Dulcimer & Sorbet Loggia: Nard game table + Musicians' Dais + Parley Divans!
	"nard_1":   {"at": Vector3(-20.4, 7.4,   5.2), "yaw":  PI * 0.5, "node": "dulcimer_mid"},
	"nard_2":   {"at": Vector3(-17.6, 7.4,   5.2), "yaw": -PI * 0.5, "node": "dulcimer_mid"},
	"nard_3":   {"at": Vector3(-19.0, 7.4,   3.8), "yaw":  0.0,      "node": "dulcimer_mid"},
	"nard_4":   {"at": Vector3(-19.0, 7.4,   6.6), "yaw":  PI,       "node": "dulcimer_mid"},
	"mus_1":    {"at": Vector3(-30.5, 7.75,  1.1), "yaw":  PI * 0.5, "node": "dulcimer_dais"},
	"mus_2":    {"at": Vector3(-30.5, 7.75,  3.3), "yaw":  PI * 0.5, "node": "dulcimer_dais"},
	"parley_1": {"at": Vector3(-28.0, 7.4,  17.4), "yaw":  0.0,      "node": "parley_mid"},
	"parley_2": {"at": Vector3(-28.0, 7.4,  20.6), "yaw":  PI,       "node": "parley_mid"},

	# Aristocratic Suites divans (Emerald Suite, Copper-Tub Suite, Veiled Envoy's Lattice Suite)
	"em_1":     {"at": Vector3(-28.2, 4.2, -14.2), "yaw":  PI * 0.5, "node": "emerald_mid"},
	"em_2":     {"at": Vector3(-28.2, 4.2, -16.8), "yaw":  PI * 0.5, "node": "emerald_mid"},
	"cop_1":    {"at": Vector3( -8.5, 4.2, -31.5), "yaw":  0.0,      "node": "copper_mid"},
	"cop_2":    {"at": Vector3(  0.5, 4.2, -31.5), "yaw":  0.0,      "node": "copper_mid"},
	"lat_1":    {"at": Vector3( 24.5, 4.2, -32.2), "yaw":  0.0,      "node": "lattice_inner"},
	"lat_2":    {"at": Vector3( 27.5, 4.2, -30.5), "yaw": -PI * 0.5, "node": "lattice_inner"},
}

## Dispersed active work slots so zero rooms ever cluster idle NPCs in a clump!
const STATION_SLOTS := {
	"quay_pier":      [Vector3(-25.5, 0.0, 36.8), Vector3(-21.0, 0.0, 37.2), Vector3(-18.0, 0.0, 35.4), Vector3(-28.0, 0.0, 34.0)],
	"quay_bell":      [Vector3(-16.2, 0.0, 33.4), Vector3(-14.2, 0.0, 35.0)],
	"quay_palanquin": [Vector3(-24.2, 0.0, 29.8), Vector3(-28.4, 0.0, 29.8), Vector3(-26.0, 0.0, 32.0)],
	"ghat_steps":     [Vector3( -3.5, 0.0, 34.5), Vector3(  2.5, 0.0, 35.2), Vector3(  7.2, 0.0, 34.0), Vector3( -7.5, 0.0, 34.2)],
	"toll_booth":     [Vector3( 20.5, 0.0, 33.5), Vector3( 24.2, 0.0, 32.0), Vector3( 28.5, 0.0, 34.2)],
	"shore_rocks":    [Vector3( 31.8, 0.0, 33.5), Vector3( 33.0, 0.0, 31.2)],
	"sinter_mid":     [Vector3( -5.0, 1.2, 22.0), Vector3(  5.0, 1.2, 22.0), Vector3(  0.0, 1.2, 21.0)],
	"fountain_s":     [Vector3( -5.2, 1.2, 15.8), Vector3(  5.2, 1.2, 15.8), Vector3(  0.0, 1.2, 16.8), Vector3( -8.5, 1.2, 14.5)],
	"fountain_w":     [Vector3( -8.5, 1.2, 12.2), Vector3( -6.8, 1.2, 15.0)],
	"fountain_e":     [Vector3(  8.5, 1.2, 12.2), Vector3(  6.8, 1.2, 15.0)],
	"samovar_mid":    [Vector3( 20.8, 1.2, 13.0), Vector3( 20.8, 1.2, 19.5), Vector3( 16.5, 1.2, 20.5)],
	"vestibule_mid":  [Vector3( -2.8, 2.4,  5.2), Vector3(  2.8, 2.4,  5.2)],
	"hammam_w":       [Vector3( -8.6, 2.4, -4.0), Vector3( -8.6, 2.4, -12.0), Vector3( -5.8, 2.4, -1.8)],
	"hammam_e":       [Vector3(  8.6, 2.4, -4.0), Vector3(  8.6, 2.4, -12.0), Vector3(  5.8, 2.4, -1.8)],
	"hammam_n":       [Vector3( -3.5, 2.4, -15.5), Vector3(  3.5, 2.4, -15.5)],
	"caldarium_mid":  [Vector3( -9.2, 2.4,  4.2), Vector3( -8.2, 2.4,  6.2)],
	"plunge_mid":     [Vector3(  8.8, 2.4,  4.2), Vector3(  9.5, 2.4,  6.0)],
	"tepidarium_w":   [Vector3( -8.0, 2.4, -20.0), Vector3( -4.2, 2.4, -20.0)],
	"cure_w":         [Vector3( 15.0, 2.4, -3.5), Vector3( 15.0, 2.4, -9.5)],
	"cure_e":         [Vector3( 25.0, 2.4, -3.5), Vector3( 25.0, 2.4, -9.5)],
	"dispensary_mid": [Vector3( 30.2, 2.4, -7.8), Vector3( 31.8, 2.4, -5.0)],
	"cloister_mid":   [Vector3( 17.0, 2.4, -18.5), Vector3( 22.5, 2.4, -18.5)],
	"petition_mid":   [Vector3( 30.5, 1.2, 11.0), Vector3( 31.5, 1.2, 17.5)],
	"gatehouse_mid":  [Vector3(-28.0, 3.2, -3.5), Vector3(-26.5, 3.2,  1.0)],
	"tally_mid":      [Vector3(-17.2, 3.2, -2.0), Vector3(-16.0, 3.2,  3.0), Vector3(-19.5, 3.2,  2.2)],
	"wardrobe_mid":   [Vector3(-27.5, 3.2,  8.5), Vector3(-30.0, 3.2, 10.5)],
	"emerald_mid":    [Vector3(-21.2, 4.2, -13.0), Vector3(-20.4, 4.2, -17.4)],
	"copper_mid":     [Vector3( -6.8, 4.2, -28.6), Vector3(  1.6, 4.2, -29.2)],
	"lattice_outer":  [Vector3( 12.8, 4.2, -28.5), Vector3( 15.8, 4.2, -31.5)],
	"lattice_inner":  [Vector3( 23.0, 4.2, -28.5), Vector3( 26.8, 4.2, -32.2)],
	"dulcimer_mid":   [Vector3(-23.5, 7.4, -1.5), Vector3(-24.5, 7.4,  8.2), Vector3(-16.0, 7.4,  1.0), Vector3(-16.5, 7.4,  9.5)],
	"parley_mid":     [Vector3(-26.0, 7.4, 16.5), Vector3(-30.5, 7.4, 19.5)],
	"stargazing_mid": [Vector3(-24.0, 10.8, -13.5), Vector3(-27.5, 10.8, -16.8)],
	"cistern_mid":    [Vector3( -3.5, -3.6, -7.5), Vector3(  4.5, -3.6, -9.5)],
	"valve_mid":      [Vector3( -2.8, -3.6, -24.5), Vector3(  4.2, -3.6, -25.5), Vector3(  0.8, -3.6, -28.2)],
	"sluice_mid":     [Vector3( 19.5, -3.6, -6.5), Vector3( 24.5, -3.6, -8.2)],
	"cave_ledge":     [Vector3( 36.4,  0.0, 13.5), Vector3( 36.2,  0.0, 17.2)],
}
