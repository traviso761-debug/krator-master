extends RefCounted
## SIMULATION WALK GRAPH, SEATS & NON-STACKING STATION SLOTS FOR EREWHON IZIZ EMBASSY.
## Covers all 8 zones, 32 rooms & 6 vertical levels (-3.6 / 0.0 / +0.6 / +4.4 / +11.0 / +22.0 m)
## with exact forward-offset seated poses (10-14 cm ahead of backrests -> ZERO chair clipping!).

const WAYPOINTS := {
	# Zone 1: Forecourt, Stele, Checkpost & Courier Bay (y = 0.0)
	"south_gate":         Vector3(-2.0,  0.0,  35.0),
	"watch_checkpost":    Vector3(-14.0, 0.0,  35.0),
	"dasri_plaza":        Vector3(-30.0, 0.0,  24.0),
	"embassy_mast":       Vector3(-24.0, 0.0,  30.0),
	"courier_bay":        Vector3(-6.0,  0.0,  20.0),
	"courier_truck":      Vector3(-11.0, 0.0,  18.0),
	"sun_apron":          Vector3(0.0,   0.0,   7.5),

	# Zone 2: Mech-Parts Yard & iz_catulus Workshop (y = 0.0)
	"twins_arch":         Vector3(13.0,  0.0,  30.0),
	"catulus_bay":        Vector3(31.0,  0.0,  25.0),
	"actuator_hall":      Vector3(13.0,  0.0,  14.0),
	"munitions_store":    Vector3(32.0,  0.0,   9.0),

	# Zone 3: Octagonal Verdigris-Copper Audience Dome (y = +0.6)
	"sun_portico":        Vector3(0.0,   0.6,   1.2),
	"rotunda_center":     Vector3(0.0,   0.6,  -9.0),
	"rotunda_dais":       Vector3(0.0,   0.6, -13.5),
	"banquet_west":       Vector3(-14.0, 0.6,  -7.0),
	"vitrine_east":       Vector3(14.0,  0.6,  -7.0),

	# Zone 4: Twin-House Factors' Bourse & Watch Contract Office (y = 0.0)
	"bourse_loggia":      Vector3(-22.0, 0.0,  -4.0),
	"getmastarz_hall":    Vector3(-34.0, 0.0,  -4.0),
	"goldanda_hall":      Vector3(-34.0, 0.0, -26.0),
	"contract_office":    Vector3(-22.0, 0.0, -30.0),

	# Zone 5: Solar Chapel, Watch Barracks & Transformer Closet (y = 0.0)
	"chapel_cloister":    Vector3(20.0,  0.0, -12.0),
	"solar_chapel":       Vector3(32.0,  0.0, -13.0),
	"watch_barracks":     Vector3(32.0,  0.0,   0.0),
	"transformer_closet": Vector3(18.0,  0.0, -32.0),

	# Zone 6: North Arcade, Perron Stair & +4.4 m Legate Chancery + Quiet-Copy Attic
	"north_arcade":       Vector3(0.0,   0.0, -28.0),
	"perron_bot":         Vector3(-14.0, 0.0, -32.0),
	"perron_mid":         Vector3(-14.0, 2.2, -21.0),
	"perron_top":         Vector3(-14.0, 4.4, -32.0),
	"jettied_gallery":    Vector3(4.0,   4.4, -33.0),
	"legate_salon":       Vector3(0.0,   4.4, -24.0),
	"quiet_copy_attic":   Vector3(14.0,  4.4, -18.0),

	# Zone 7: Four-Sided Badgir Ancient-Radio & Heliograph Tower (0.0 / +4.4 / +11.0 / +22.0 m)
	"badgir_ground":      Vector3(25.0,  0.0, -32.0),
	"badgir_chancery":    Vector3(25.0,  4.4, -33.0),
	"badgir_mid":         Vector3(26.0, 11.0, -30.0),
	"ancient_radio":      Vector3(34.0, 11.0, -30.0),
	"badgir_upper":       Vector3(26.0, 16.5, -26.0),
	"heliograph_deck":    Vector3(30.0, 22.0, -30.0),

	# Zone 8: Subterranean Rare-Earth Assay & 0.5 t Pouch Strongroom (-3.6 m)
	"vault_stair_top":    Vector3(16.0,  0.0, -21.0),
	"vault_stair_mid":    Vector3(14.0, -1.8, -26.0),
	"vault_stair_bot":    Vector3(12.0, -3.6, -21.0),
	"vault_guard":        Vector3(6.0,  -3.6, -16.0),
	"assay_vault":        Vector3(-6.0, -3.6, -16.0),
	"pouch_cage":         Vector3(-2.0, -3.6,  -2.0),
}

const EDGES: Array[Array] = [
	# Forecourt
	["south_gate", "watch_checkpost"],
	["south_gate", "courier_bay"],
	["watch_checkpost", "courier_bay"],
	["watch_checkpost", "dasri_plaza"],
	["dasri_plaza", "embassy_mast"],
	["embassy_mast", "courier_bay"],
	["courier_bay", "courier_truck"],
	["courier_bay", "sun_apron"],
	# Mech Bay
	["courier_bay", "twins_arch"],
	["courier_bay", "actuator_hall"],
	["twins_arch", "catulus_bay"],
	["twins_arch", "actuator_hall"],
	["actuator_hall", "catulus_bay"],
	["actuator_hall", "munitions_store"],
	["catulus_bay", "munitions_store"],
	# Audience Dome
	["sun_apron", "sun_portico"],
	["sun_portico", "rotunda_center"],
	["sun_portico", "banquet_west"],
	["sun_portico", "vitrine_east"],
	["rotunda_center", "rotunda_dais"],
	["rotunda_center", "banquet_west"],
	["rotunda_center", "vitrine_east"],
	["rotunda_dais", "north_arcade"],
	# Bourse
	["dasri_plaza", "bourse_loggia"],
	["dasri_plaza", "getmastarz_hall"],
	["courier_bay", "bourse_loggia"],
	["bourse_loggia", "banquet_west"],
	["bourse_loggia", "getmastarz_hall"],
	["bourse_loggia", "goldanda_hall"],
	["getmastarz_hall", "goldanda_hall"],
	["bourse_loggia", "contract_office"],
	["goldanda_hall", "contract_office"],
	# Solar Chapel & Barracks
	["vitrine_east", "chapel_cloister"],
	["munitions_store", "watch_barracks"],
	["chapel_cloister", "solar_chapel"],
	["chapel_cloister", "watch_barracks"],
	["solar_chapel", "watch_barracks"],
	["chapel_cloister", "transformer_closet"],
	# North Arcade, Perron Stair & Chancery (+4.4 m)
	["contract_office", "perron_bot"],
	["north_arcade", "perron_bot"],
	["north_arcade", "transformer_closet"],
	["perron_bot", "perron_mid"],
	["perron_mid", "perron_top"],
	["perron_top", "jettied_gallery"],
	["perron_top", "legate_salon"],
	["jettied_gallery", "legate_salon"],
	["legate_salon", "quiet_copy_attic"],
	# Badgir Tower (0.0 -> +4.4 -> +11.0 -> +22.0 m)
	["transformer_closet", "badgir_ground"],
	["badgir_ground", "badgir_chancery"],
	["jettied_gallery", "badgir_chancery"],
	["badgir_chancery", "badgir_mid"],
	["badgir_mid", "ancient_radio"],
	["badgir_mid", "badgir_upper"],
	["badgir_upper", "heliograph_deck"],
	# Subterranean Vault (-3.6 m)
	["chapel_cloister", "vault_stair_top"],
	["vault_stair_top", "vault_stair_mid"],
	["vault_stair_mid", "vault_stair_bot"],
	["vault_stair_bot", "vault_guard"],
	["vault_guard", "assay_vault"],
	["assay_vault", "pouch_cage"],
]

## Seated positions planted squarely over physical stool/chair/klinae cushions -> ZERO floating & ZERO clipping!
const SEATS := {
	"legate_throne": {"at": Vector3(0.0,   0.96, -14.55), "yaw": 0.0},
	"klinae_w1":     {"at": Vector3(-15.42, 0.60, -12.0),  "yaw": PI * 0.5},
	"klinae_w2":     {"at": Vector3(-15.42, 0.60,  -8.5),  "yaw": PI * 0.5},
	"klinae_w3":     {"at": Vector3(-15.42, 0.60,  -5.0),  "yaw": PI * 0.5},
	"klinae_w4":     {"at": Vector3(-15.42, 0.60,  -1.5),  "yaw": PI * 0.5},
	"getmastarz_1":  {"at": Vector3(-37.2, 0.00,  -3.5),  "yaw": PI * 0.5},
	"getmastarz_2":  {"at": Vector3(-37.2, 0.00,   1.5),  "yaw": PI * 0.5},
	"goldanda_1":    {"at": Vector3(-37.2, 0.00, -25.0),  "yaw": PI * 0.5},
	"goldanda_2":    {"at": Vector3(-37.2, 0.00, -29.5),  "yaw": PI * 0.5},
	"bourse_exch_1": {"at": Vector3(-23.8, 0.00,  -6.0),  "yaw": PI * 0.5},
	"contract_1":    {"at": Vector3(-23.6, 0.00, -31.0),  "yaw": PI * 0.5},
	"salon_1":       {"at": Vector3(-2.65, 4.40, -24.0),  "yaw": PI * 0.5},
	"salon_2":       {"at": Vector3( 2.65, 4.40, -24.0),  "yaw": -PI * 0.5},
	"dalab_tea_1":   {"at": Vector3( 1.5,  4.40, -32.22), "yaw": PI},
	"dalab_tea_2":   {"at": Vector3( 4.2,  4.40, -32.22), "yaw": PI},
	"cipher_1":      {"at": Vector3(14.35, 4.40, -13.2),  "yaw": PI * 0.5},
	"cipher_2":      {"at": Vector3(14.35, 4.40, -16.8),  "yaw": PI * 0.5},
	"radio_1":       {"at": Vector3(34.55, 11.00, -33.8), "yaw": PI * 0.5},
	"assay_1":       {"at": Vector3(-6.2, -3.60, -16.90), "yaw": PI},
}

## Non-overlapping standing slots at each station so no two citizens ever stack!
const STATION_SLOTS := {
	"south_gate": [
		Vector3(-5.2, 0.0, 34.4), Vector3(1.6, 0.0, 34.4), Vector3(-6.6, 0.0, 36.2), Vector3(2.8, 0.0, 36.2),
	],
	"watch_checkpost": [
		Vector3(-13.5, 0.0, 34.8), Vector3(-15.8, 0.0, 35.0), Vector3(-12.2, 0.0, 33.4),
	],
	"dasri_plaza": [
		Vector3(-34.0, 0.0, 20.0), Vector3(-31.5, 0.0, 24.5), Vector3(-36.5, 0.0, 27.5),
		Vector3(-28.0, 0.0, 17.5), Vector3(-38.0, 0.0, 16.0),
	],
	"embassy_mast": [
		Vector3(-22.5, 0.0, 29.0), Vector3(-26.0, 0.0, 31.2), Vector3(-23.5, 0.0, 25.8),
	],
	"courier_bay": [
		Vector3(-3.0, 0.0, 22.0), Vector3(1.5, 0.0, 19.0), Vector3(-1.5, 0.0, 14.5),
		Vector3(2.8, 0.0, 23.0), Vector3(-7.0, 0.0, 26.5), Vector3(2.0, 0.0, 12.0),
		Vector3(-2.5, 0.0, 29.8), Vector3(-10.5, 0.0, 29.2), Vector3(-1.2, 0.0, 18.2), Vector3(-12.8, 0.0, 11.2),
	],
	"courier_truck": [
		Vector3(-7.8, 0.0, 17.5), Vector3(-7.8, 0.0, 21.5), Vector3(-14.6, 0.0, 18.0), Vector3(-14.2, 0.0, 22.0),
	],
	"sun_apron": [
		Vector3(-4.5, 0.0, 7.2), Vector3(4.5, 0.0, 7.2), Vector3(-8.5, 0.0, 6.8), Vector3(2.2, 0.0, 8.8),
	],
	"twins_arch": [
		Vector3(11.0, 0.0, 29.5), Vector3(15.2, 0.0, 29.5), Vector3(13.0, 0.0, 33.5),
	],
	"catulus_bay": [
		Vector3(27.5, 0.0, 25.0), Vector3(34.5, 0.0, 25.0), Vector3(31.0, 0.0, 20.5), Vector3(26.5, 0.0, 30.5),
	],
	"actuator_hall": [
		Vector3(10.5, 0.0, 12.5), Vector3(15.5, 0.0, 12.5), Vector3(12.5, 0.0, 18.5), Vector3(16.0, 0.0, 7.8),
	],
	"munitions_store": [
		Vector3(26.0, 0.0, 9.5), Vector3(34.0, 0.0, 9.5),
	],
	"sun_portico": [
		Vector3(-4.2, 0.6, 1.4), Vector3(4.2, 0.6, 1.4), Vector3(-6.8, 0.6, 1.0), Vector3(6.8, 0.6, 1.0),
	],
	"rotunda_center": [
		Vector3(-4.4, 0.6, -7.2), Vector3(4.0, 0.6, -6.5), Vector3(-5.2, 0.6, -11.2),
		Vector3(4.8, 0.6, -11.6), Vector3(-3.1, 0.6, -5.0), Vector3(2.8, 0.6, -4.6),
	],
	"rotunda_dais": [
		Vector3(-3.3, 0.6, -13.6), Vector3(3.6, 0.6, -13.8), Vector3(-4.1, 0.6, -14.8), Vector3(5.8, 0.6, -14.8),
	],
	"banquet_west": [
		Vector3(-12.4, 0.6, -11.0), Vector3(-12.4, 0.6, -6.5), Vector3(-12.4, 0.6, -2.0),
	],
	"vitrine_east": [
		Vector3(13.2, 0.6, -11.5), Vector3(13.2, 0.6, -6.5), Vector3(13.2, 0.6, -1.5),
	],
	"bourse_loggia": [
		Vector3(-20.8, 0.0, -2.0), Vector3(-20.8, 0.0, -9.0), Vector3(-21.2, 0.0, 3.5), Vector3(-21.2, 0.0, -15.5),
	],
	"getmastarz_hall": [
		Vector3(-33.6, 0.0, -3.2), Vector3(-31.8, 0.0, -8.4), Vector3(-33.6, 0.0, 1.6),
		Vector3(-31.8, 0.0, -11.2), Vector3(-34.8, 0.0, -13.4), Vector3(-28.4, 0.0, -9.6), Vector3(-31.8, 0.0, -5.8),
	],
	"goldanda_hall": [
		Vector3(-33.4, 0.0, -24.5), Vector3(-33.4, 0.0, -29.5), Vector3(-34.8, 0.0, -21.2),
		Vector3(-31.5, 0.0, -32.2), Vector3(-37.8, 0.0, -27.0),
	],
	"contract_office": [
		Vector3(-20.8, 0.0, -29.5), Vector3(-21.5, 0.0, -33.2), Vector3(-23.2, 0.0, -26.8),
	],
	"chapel_cloister": [
		Vector3(20.0, 0.0, -9.0), Vector3(20.0, 0.0, -17.5), Vector3(20.0, 0.0, -2.5),
	],
	"solar_chapel": [
		Vector3(31.0, 0.0, -14.8), Vector3(28.0, 0.0, -10.2), Vector3(28.0, 0.0, -15.8), Vector3(34.5, 0.0, -11.2),
	],
	"watch_barracks": [
		Vector3(27.5, 0.0, -0.5), Vector3(32.5, 0.0, -0.5), Vector3(37.5, 0.0, -0.5), Vector3(30.0, 0.0, 1.8),
	],
	"transformer_closet": [
		Vector3(16.5, 0.0, -32.0), Vector3(19.5, 0.0, -32.0),
	],
	"north_arcade": [
		Vector3(-4.5, 0.0, -28.0), Vector3(4.5, 0.0, -28.0), Vector3(0.0, 0.0, -32.5),
	],
	"jettied_gallery": [
		Vector3(-3.0, 4.4, -33.0), Vector3(6.5, 4.4, -33.0), Vector3(14.5, 4.4, -33.0),
	],
	"legate_salon": [
		Vector3(-3.2, 4.4, -22.2), Vector3(3.2, 4.4, -22.2), Vector3(0.0, 4.4, -27.2), Vector3(-6.2, 4.4, -27.0),
	],
	"quiet_copy_attic": [
		Vector3(14.0, 4.4, -22.5), Vector3(13.2, 4.4, -9.5), Vector3(15.2, 4.4, -19.5),
	],
	"ancient_radio": [
		Vector3(33.2, 11.0, -26.8), Vector3(35.0, 11.0, -33.5),
	],
	"heliograph_deck": [
		Vector3(30.0, 22.0, -27.5), Vector3(33.5, 22.0, -32.0),
	],
	"vault_guard": [
		Vector3(6.2, -3.6, -15.5), Vector3(6.2, -3.6, -20.5),
	],
	"assay_vault": [
		Vector3(-5.5, -3.6, -13.5), Vector3(-9.5, -3.6, -16.5), Vector3(-2.0, -3.6, -17.5),
	],
	"pouch_cage": [
		Vector3(-6.6, -3.6, -3.6), Vector3(4.6, -3.6, -4.8), Vector3(-7.5, -3.6, 0.2), Vector3(4.5, -3.6, 0.5),
	],
}
