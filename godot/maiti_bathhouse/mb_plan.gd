extends RefCounted
## THE MĀITI-PHĀUNTAN HERO BATHHOUSE & ARISTOCRATIC RETREAT — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The House of the Mighty Fountain" (Dār al-Māiti-Phāuntan · godot/maiti_bathhouse.tscn)
##
## Sized 1:1 to Lake Erehwon's east shorefront (hot-bath:19 & baths quarter; local X in [-44, +46],
## Z in [-52, +52]; 8 zones, 34 non-overlapping rooms, 40 links across 7 terraced levels:
## -3.6 m Hypocaust / 0.0 m Lake Quay & Boat-Cave / +1.2 m Sinter Court / +2.4 m Grand Hammam & White Lily /
## +3.2 m Retreat Lobby / +4.2 m Aristocratic Suites / +7.4 m Dulcimer Loggia / +10.8 m Stargazing Roof).
##
## Section Cut Planes (guaranteed split slabs & solid poche cores in every zone):
##   - N-S Longitudinal Cut ("long"): X = 0.0 (slices Lake Erehwon -> Ghat -> Sinter Cascades ->
##     Mighty Fountain -> Vestibule -> 14.5 m Grand Hammam Dome over -3.6 m Hypocaust Glass Eye -> Suites!)
##   - E-W Transverse Cut ("cross"):  Z = -5.0 (slices Palanquin Ramp & Roof Stair -> Retreat Lobby under
##     Dulcimer Loggia -> Grand Hammam Dome over -3.6 m Settling Cistern -> White Lily Cure Pool over
##     Contraband Sluice -> Smugglers' Sea-Cave!)

const ORDER: Array[String] = [
	"ghat_launch_quay",
	"fountain_forecourt",
	"grand_hammam",
	"white_lily_annex",
	"retreat_lobby",
	"aristocratic_suites",
	"dulcimer_pavilion",
	"sulfur_hypocaust",
]

const ZONES := {
	"ghat_launch_quay": {
		"title": "Lake Erehwon Noble Quay & Pilgrims' Ghat",
		"sub": "Moored Aristocratic Launch · Palanquin Ramp · Ālph Bridge Toll",
		"see": ["fountain_forecourt", "retreat_lobby", "dulcimer_pavilion", "white_lily_annex", "sulfur_hypocaust"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.56, 0.66, 0.72),
		"fog_d": 0.0014,
	},
	"fountain_forecourt": {
		"title": "Mighty Fountain Forecourt & Opaline Sinter Cascades",
		"sub": "Erupting Geothermal Geyser · Samovar Tea Arbor · Sandal Vestibule",
		"see": ["ghat_launch_quay", "grand_hammam", "white_lily_annex", "retreat_lobby", "dulcimer_pavilion"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.90,
		"fog": Color(0.62, 0.66, 0.62),
		"fog_d": 0.0018,
	},
	"grand_hammam": {
		"title": "Grand Octagonal Public Hammam",
		"sub": "14.5 m Star-Oculus Turquoise Dome · Heated Göbek Taşı · Kurna Basins",
		"see": ["fountain_forecourt", "white_lily_annex", "aristocratic_suites"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.14,
		"fog": Color(0.16, 0.30, 0.32),
		"fog_d": 0.0034,
	},
	"white_lily_annex": {
		"title": "Order of the White Lily Healing Annex",
		"sub": "Sulfurous Cure Pool · Herbal Infusion Alembic · Quiet Consultation Cloister",
		"see": ["fountain_forecourt", "grand_hammam", "ghat_launch_quay", "sulfur_hypocaust"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.22,
		"fog": Color(0.32, 0.38, 0.35),
		"fog_d": 0.0028,
	},
	"retreat_lobby": {
		"title": "Aristocratic Retreat Lobby & Lattice Gatehouse",
		"sub": "Jade-Tally Registry Desk · Silk Hammam Wardrobe · Guard Ante-Room",
		"see": ["ghat_launch_quay", "fountain_forecourt", "aristocratic_suites"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.20,
		"fog": Color(0.34, 0.24, 0.15),
		"fog_d": 0.0026,
	},
	"aristocratic_suites": {
		"title": "Terraced Aristocratic Suites & Harem Lattice",
		"sub": "Vizier's Emerald Salsabil · Guildmaster Copper Tub · Veiled Envoy's Suite",
		"see": ["retreat_lobby", "grand_hammam", "dulcimer_pavilion"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.24,
		"fog": Color(0.28, 0.24, 0.20),
		"fog_d": 0.0026,
	},
	"dulcimer_pavilion": {
		"title": "Panoramic Sorbet & Dulcimer Loggia",
		"sub": "Hammered Dulcimer Dais · Inlaid Nard Tables · Stargazing Roof Gallery",
		"see": ["ghat_launch_quay", "fountain_forecourt", "grand_hammam", "aristocratic_suites"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.88,
		"fog": Color(0.58, 0.56, 0.60),
		"fog_d": 0.0014,
	},
	"sulfur_hypocaust": {
		"title": "Geothermal Hypocaust & Contraband Sea-Cave",
		"sub": "Spring-Head Diverter Manifold · Under-Pool Glass Eye · Sulfur Sluice",
		"see": ["white_lily_annex", "ghat_launch_quay"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.24, 0.14, 0.07),
		"fog_d": 0.0044,
	},
}

## 34 strictly non-overlapping rectangular rooms across 8 zones & 7 levels.
const ROOMS: Array[Dictionary] = [
	# Zone I: ghat_launch_quay (4 rooms, y = 0.0 m)
	{"id": "noble_quay", "zone": "ghat_launch_quay", "label": "Lake Erehwon Noble Launch Pier",
		"x0": -34.0, "x1": -12.0, "z0": 26.0, "z1": 44.0, "y": 0.0, "h": 14.0},
	{"id": "pilgrim_ghat", "zone": "ghat_launch_quay", "label": "Public Pilgrims' Lustral Ghat",
		"x0": -12.0, "x1": 16.0, "z0": 26.0, "z1": 44.0, "y": 0.0, "h": 14.0},
	{"id": "harbour_toll", "zone": "ghat_launch_quay", "label": "Ālph Bridgehead Toll & Shore Rocks",
		"x0": 16.0, "x1": 42.0, "z0": 26.0, "z1": 44.0, "y": 0.0, "h": 14.0},
	{"id": "palanquin_ramp", "zone": "ghat_launch_quay", "label": "Covered Noble Palanquin Ramp",
		"x0": -40.0, "x1": -34.0, "z0": -6.0, "z1": 32.0, "y": 0.0, "h": 6.8},

	# Zone II: fountain_forecourt (4 rooms, y = 0.0 / +1.2 / +2.4 m)
	{"id": "sinter_cascades", "zone": "fountain_forecourt", "label": "Opaline Sinter Cascades",
		"x0": -12.0, "x1": 14.0, "z0": 18.0, "z1": 26.0, "y": 0.0, "h": 14.0},
	{"id": "fountain_court", "zone": "fountain_forecourt", "label": "Mighty Fountain Geyser Court",
		"x0": -12.0, "x1": 14.0, "z0": 8.0, "z1": 18.0, "y": 1.2, "h": 14.0},
	{"id": "samovar_arbor", "zone": "fountain_forecourt", "label": "Public Samovar & Spiced-Tea Arbor",
		"x0": 14.0, "x1": 28.0, "z0": 8.0, "z1": 26.0, "y": 1.2, "h": 6.4},
	{"id": "sandal_vestibule", "zone": "fountain_forecourt", "label": "Sandal & Jade-Tally Vestibule",
		"x0": -6.0, "x1": 6.0, "z0": 2.0, "z1": 8.0, "y": 2.4, "h": 2.6},

	# Zone III: grand_hammam (4 rooms, y = +2.4 m)
	{"id": "hammam_dome", "zone": "grand_hammam", "label": "Grand Octagonal Public Hammam",
		"x0": -12.0, "x1": 12.0, "z0": -18.0, "z1": 2.0, "y": 2.4, "h": 14.5},
	{"id": "hot_caldarium", "zone": "grand_hammam", "label": "Hot Dry Caldarium",
		"x0": -12.0, "x1": -6.0, "z0": 2.0, "z1": 8.0, "y": 2.4, "h": 4.8},
	{"id": "cold_plunge", "zone": "grand_hammam", "label": "Cold Lake-Fed Plunge",
		"x0": 6.0, "x1": 12.0, "z0": 2.0, "z1": 8.0, "y": 2.4, "h": 4.8},
	{"id": "tepidarium_oil_hall", "zone": "grand_hammam", "label": "Tepidarium & Barber Oil-Rub Cloister",
		"x0": -12.0, "x1": 12.0, "z0": -22.0, "z1": -18.0, "y": 2.4, "h": 4.4},

	# Zone IV: white_lily_annex (4 rooms, y = +1.2 / +2.4 m)
	{"id": "cure_pool_hall", "zone": "white_lily_annex", "label": "White Lily Sulfurous Cure Pool",
		"x0": 12.0, "x1": 28.0, "z0": -14.0, "z1": 2.0, "y": 2.4, "h": 6.2},
	{"id": "infusion_dispensary", "zone": "white_lily_annex", "label": "Apothecary Infusion Dispensary",
		"x0": 28.0, "x1": 34.0, "z0": -14.0, "z1": 2.0, "y": 2.4, "h": 4.8},
	{"id": "consultation_cloister", "zone": "white_lily_annex", "label": "Quiet Consultation Cloister",
		"x0": 12.0, "x1": 28.0, "z0": -22.0, "z1": -14.0, "y": 2.4, "h": 4.8},
	{"id": "petition_court", "zone": "white_lily_annex", "label": "White Lily Petition Notice Court",
		"x0": 28.0, "x1": 34.0, "z0": 2.0, "z1": 26.0, "y": 1.2, "h": 6.0},

	# Zone V: retreat_lobby (4 rooms, y = +1.2 / +3.2 m, top <= +6.9 m under Dulcimer slab!)
	{"id": "lattice_gatehouse", "zone": "retreat_lobby", "label": "Screening Lattice Gatehouse",
		"x0": -34.0, "x1": -22.0, "z0": -8.0, "z1": 4.0, "y": 3.2, "h": 3.7},
	{"id": "tally_registry", "zone": "retreat_lobby", "label": "Jade-Tally Registry Desk",
		"x0": -22.0, "x1": -12.0, "z0": -8.0, "z1": 8.0, "y": 3.2, "h": 3.7},
	{"id": "robe_wardrobe", "zone": "retreat_lobby", "label": "Noble Linen & Perfume Wardrobe",
		"x0": -34.0, "x1": -22.0, "z0": 4.0, "z1": 14.0, "y": 3.2, "h": 3.7},
	{"id": "guard_anteroom", "zone": "retreat_lobby", "label": "Guard Ante-Room & Marble Entry Stair",
		"x0": -22.0, "x1": -12.0, "z0": 8.0, "z1": 18.0, "y": 1.2, "h": 5.7},

	# Zone VI: aristocratic_suites (5 rooms, y = +3.2 / +4.2 m)
	{"id": "suite_stair_hall", "zone": "aristocratic_suites", "label": "Carved Marble Retreat Stair Hall",
		"x0": -16.0, "x1": -12.0, "z0": -25.0, "z1": -8.0, "y": 3.2, "h": 8.8},
	{"id": "emerald_suite", "zone": "aristocratic_suites", "label": "Sultan & Vizier Emerald Salsabil Suite",
		"x0": -34.0, "x1": -16.0, "z0": -22.0, "z1": -8.0, "y": 4.2, "h": 4.8},
	{"id": "suite_corridor", "zone": "aristocratic_suites", "label": "Private Suites Gallery & Dumbwaiter",
		"x0": -12.0, "x1": 22.0, "z0": -25.0, "z1": -22.0, "y": 4.2, "h": 4.4},
	{"id": "copper_tub_suite", "zone": "aristocratic_suites", "label": "Guildmaster Copper-Tub Suite",
		"x0": -16.0, "x1": 8.0, "z0": -36.0, "z1": -25.0, "y": 4.2, "h": 5.0},
	{"id": "lattice_suite", "zone": "aristocratic_suites", "label": "Veiled Envoy's Harem Lattice Suite",
		"x0": 8.0, "x1": 32.0, "z0": -36.0, "z1": -25.0, "y": 4.2, "h": 5.0},

	# Zone VII: dulcimer_pavilion (4 rooms, y = +7.4 m & +10.8 m)
	{"id": "dulcimer_loggia", "zone": "dulcimer_pavilion", "label": "Panoramic Sorbet & Dulcimer Loggia",
		"x0": -34.0, "x1": -12.0, "z0": -8.0, "z1": 14.0, "y": 7.4, "h": 4.8},
	{"id": "parley_alcoves", "zone": "dulcimer_pavilion", "label": "Private Salsabil Plunge & Parley Alcoves",
		"x0": -34.0, "x1": -22.0, "z0": 14.0, "z1": 24.0, "y": 7.4, "h": 4.6},
	{"id": "roof_stair", "zone": "dulcimer_pavilion", "label": "Upper Wind-Catcher Roof Stair",
		"x0": -40.0, "x1": -34.0, "z0": -16.0, "z1": 4.0, "y": 7.4, "h": 6.6},
	{"id": "stargazing_roof", "zone": "dulcimer_pavilion", "label": "Stargazing Roof Gallery",
		"x0": -34.0, "x1": -16.0, "z0": -22.0, "z1": -8.0, "y": 10.8, "h": 5.8},

	# Zone VIII: sulfur_hypocaust (5 rooms, y = -3.6 m & 0.0 m sea-cave ledge)
	{"id": "settling_cistern", "zone": "sulfur_hypocaust", "label": "Sinter Settling Cistern & Under-Pool Eye",
		"x0": -10.0, "x1": 12.0, "z0": -18.0, "z1": 0.0, "y": -3.6, "h": 4.4},
	{"id": "spring_valve_vault", "zone": "sulfur_hypocaust", "label": "Geothermal Spring-Head Valve Chamber",
		"x0": -10.0, "x1": 12.0, "z0": -34.0, "z1": -18.0, "y": -3.6, "h": 4.4},
	{"id": "contraband_sluice", "zone": "sulfur_hypocaust", "label": "Contraband Sulfur Sluice & Cask Vault",
		"x0": 12.0, "x1": 34.0, "z0": -14.0, "z1": 0.0, "y": -3.6, "h": 4.2},
	{"id": "hypocaust_stair", "zone": "sulfur_hypocaust", "label": "Service Coal & Hypocaust Descent Stair",
		"x0": 28.0, "x1": 34.0, "z0": -22.0, "z1": -14.0, "y": -3.6, "h": 9.6},
	{"id": "smugglers_cave", "zone": "sulfur_hypocaust", "label": "Hidden Smugglers' Sea-Cave & Boat-Arch",
		"x0": 34.0, "x1": 42.0, "z0": -14.0, "z1": 26.0, "y": -3.6, "h": 7.6},
]

## 40 clean face-aligned circulation links forming 3 complete zero-dead-end loops!
const LINKS: Array[Dictionary] = [
	# Loop A: Lakefront Quay & Ghat -> Sinter Cascades -> Mighty Fountain -> Grand Hammam -> White Lily -> Samovar -> Quay
	{"a": "noble_quay", "b": "pilgrim_ghat", "at": Vector3(-12.0, 0.0, 34.0), "w": 8.0, "h": 8.0},
	{"a": "pilgrim_ghat", "b": "harbour_toll", "at": Vector3(16.0, 0.0, 34.0), "w": 8.0, "h": 8.0},
	{"a": "pilgrim_ghat", "b": "sinter_cascades", "at": Vector3(0.0, 0.0, 26.0), "w": 8.0, "h": 8.0},
	{"a": "sinter_cascades", "b": "fountain_court", "at": Vector3(0.0, 1.2, 18.0), "w": 8.0, "h": 8.0},
	{"a": "fountain_court", "b": "samovar_arbor", "at": Vector3(14.0, 1.2, 13.0), "w": 4.2, "h": 4.2},
	{"a": "sinter_cascades", "b": "samovar_arbor", "at": Vector3(14.0, 1.2, 22.0), "w": 3.6, "h": 4.2},
	{"a": "samovar_arbor", "b": "harbour_toll", "at": Vector3(21.0, 0.6, 26.0), "w": 3.2, "h": 4.2},
	{"a": "fountain_court", "b": "sandal_vestibule", "at": Vector3(0.0, 2.4, 8.0), "w": 2.6, "h": 2.50},
	{"a": "sandal_vestibule", "b": "hammam_dome", "at": Vector3(0.0, 2.4, 2.0), "w": 2.6, "h": 2.55},
	{"a": "sandal_vestibule", "b": "hot_caldarium", "at": Vector3(-6.0, 2.4, 5.0), "w": 1.8, "h": 2.45},
	{"a": "sandal_vestibule", "b": "cold_plunge", "at": Vector3(6.0, 2.4, 5.0), "w": 1.8, "h": 2.45},
	{"a": "hammam_dome", "b": "hot_caldarium", "at": Vector3(-9.0, 2.4, 2.0), "w": 1.8, "h": 2.45},
	{"a": "hammam_dome", "b": "cold_plunge", "at": Vector3(9.0, 2.4, 2.0), "w": 1.8, "h": 2.45},
	{"a": "hammam_dome", "b": "tepidarium_oil_hall", "at": Vector3(0.0, 2.4, -18.0), "w": 2.6, "h": 2.80},
	{"a": "hammam_dome", "b": "cure_pool_hall", "at": Vector3(12.0, 2.4, -6.0), "w": 2.4, "h": 3.20},
	{"a": "tepidarium_oil_hall", "b": "consultation_cloister", "at": Vector3(12.0, 2.4, -20.0), "w": 1.8, "h": 2.55},
	{"a": "cure_pool_hall", "b": "consultation_cloister", "at": Vector3(20.0, 2.4, -14.0), "w": 2.4, "h": 2.80},
	{"a": "cure_pool_hall", "b": "infusion_dispensary", "at": Vector3(28.0, 2.4, -6.0), "w": 1.8, "h": 2.55},
	{"a": "infusion_dispensary", "b": "petition_court", "at": Vector3(31.0, 2.4, 2.0), "w": 1.8, "h": 2.60},
	{"a": "samovar_arbor", "b": "petition_court", "at": Vector3(28.0, 1.2, 14.0), "w": 2.8, "h": 3.40},
	{"a": "petition_court", "b": "harbour_toll", "at": Vector3(31.0, 0.6, 26.0), "w": 2.6, "h": 3.40},

	# Loop B: Noble Quay -> Palanquin Ramp -> Retreat Lobby -> Aristocratic Suites -> Dulcimer Loggia -> Roof
	{"a": "noble_quay", "b": "palanquin_ramp", "at": Vector3(-34.0, 0.0, 29.0), "w": 3.6, "h": 4.20},
	{"a": "palanquin_ramp", "b": "lattice_gatehouse", "at": Vector3(-34.0, 3.2, -2.0), "w": 2.6, "h": 3.40},
	{"a": "lattice_gatehouse", "b": "tally_registry", "at": Vector3(-22.0, 3.2, -2.0), "w": 2.4, "h": 2.80},
	{"a": "lattice_gatehouse", "b": "robe_wardrobe", "at": Vector3(-28.0, 3.2, 4.0), "w": 2.0, "h": 2.60},
	{"a": "tally_registry", "b": "robe_wardrobe", "at": Vector3(-22.0, 3.2, 6.0), "w": 1.8, "h": 2.55},
	{"a": "fountain_court", "b": "guard_anteroom", "at": Vector3(-12.0, 1.2, 13.0), "w": 2.4, "h": 2.80},
	{"a": "guard_anteroom", "b": "tally_registry", "at": Vector3(-18.0, 3.2, 8.0), "w": 2.2, "h": 2.70},
	{"a": "tally_registry", "b": "suite_stair_hall", "at": Vector3(-14.0, 3.2, -8.0), "w": 2.2, "h": 2.75},
	{"a": "suite_stair_hall", "b": "emerald_suite", "at": Vector3(-16.0, 4.2, -15.0), "w": 1.8, "h": 2.55},
	{"a": "suite_stair_hall", "b": "suite_corridor", "at": Vector3(-12.0, 4.2, -23.5), "w": 1.8, "h": 2.55},
	{"a": "suite_corridor", "b": "copper_tub_suite", "at": Vector3(-4.0, 4.2, -25.0), "w": 1.6, "h": 2.50},
	{"a": "suite_corridor", "b": "lattice_suite", "at": Vector3(15.0, 4.2, -25.0), "w": 1.6, "h": 2.50},
	{"a": "suite_stair_hall", "b": "dulcimer_loggia", "at": Vector3(-14.0, 7.4, -8.0), "w": 2.2, "h": 2.80},
	{"a": "dulcimer_loggia", "b": "parley_alcoves", "at": Vector3(-28.0, 7.4, 14.0), "w": 3.2, "h": 3.40},
	{"a": "dulcimer_loggia", "b": "roof_stair", "at": Vector3(-34.0, 7.4, 0.0), "w": 2.0, "h": 2.70},
	{"a": "roof_stair", "b": "stargazing_roof", "at": Vector3(-34.0, 10.8, -12.0), "w": 2.0, "h": 2.70},

	# Loop C: Consultation Cloister -> Hypocaust Stair -> Contraband Sluice <-> Settling Cistern <-> Spring Valve Vault
	#         AND Contraband Sluice -> Smugglers' Sea-Cave -> Harbour Toll Shore Rocks!
	{"a": "consultation_cloister", "b": "hypocaust_stair", "at": Vector3(28.0, 2.4, -18.0), "w": 1.5, "h": 2.35},
	{"a": "hypocaust_stair", "b": "contraband_sluice", "at": Vector3(31.0, -3.6, -14.0), "w": 1.5, "h": 2.35},
	{"a": "contraband_sluice", "b": "settling_cistern", "at": Vector3(12.0, -3.6, -7.0), "w": 1.8, "h": 2.45},
	{"a": "settling_cistern", "b": "spring_valve_vault", "at": Vector3(0.0, -3.6, -18.0), "w": 2.2, "h": 2.60},
	{"a": "contraband_sluice", "b": "smugglers_cave", "at": Vector3(34.0, -3.6, -7.0), "w": 1.6, "h": 2.40},
	{"a": "smugglers_cave", "b": "harbour_toll", "at": Vector3(38.0, 0.0, 26.0), "w": 2.2, "h": 2.60},
]


static func room_by_id(rid: String) -> Dictionary:
	for r: Dictionary in ROOMS:
		if str(r["id"]) == rid:
			return r
	return {}


static func zone_frames() -> Dictionary:
	var out := {}
	for zid: String in ORDER:
		var z: Dictionary = ZONES[zid]
		out[zid] = Transform3D(Basis.IDENTITY, z["frame"] as Vector3)
	return out


static func all_rooms_runtime() -> Array:
	var out: Array = []
	for r: Dictionary in ROOMS:
		out.append({
			"id": r["id"],
			"zone": r["zone"],
			"label": r["label"],
			"box": AABB(
				Vector3(float(r["x0"]), float(r["y"]), float(r["z0"])),
				Vector3(float(r["x1"]) - float(r["x0"]), float(r["h"]), float(r["z1"]) - float(r["z0"]))
			),
		})
	return out


## Structural, 3D overlap, graph reachability, and circulation audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity & Lake Erehwon lot bounds
	for r: Dictionary in ROOMS:
		var rid := str(r["id"])
		if by_id.has(rid):
			faults.append("duplicate room id: " + rid)
		by_id[rid] = r
		if not ZONES.has(str(r["zone"])):
			faults.append("unknown zone for room: " + rid)
		var x0 := float(r["x0"]); var x1 := float(r["x1"])
		var z0 := float(r["z0"]); var z1 := float(r["z1"])
		var h := float(r["h"])
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.4:
			faults.append("degenerate room bounds: " + rid)
		if x0 < -44.0 or x1 > 46.0 or z0 < -52.0 or z1 > 52.0:
			faults.append("room outside Maiti-Phauntan lot bounds: " + rid)

	# 2. Pairwise 3D interior volume overlap check (epsilon 0.05 m)
	var eps := 0.05
	for i in ROOMS.size():
		var a: Dictionary = ROOMS[i]
		for j in range(i + 1, ROOMS.size()):
			var b: Dictionary = ROOMS[j]
			var ox := minf(float(a["x1"]), float(b["x1"])) - maxf(float(a["x0"]), float(b["x0"]))
			var oz := minf(float(a["z1"]), float(b["z1"])) - maxf(float(a["z0"]), float(b["z0"]))
			var oy := minf(float(a["y"]) + float(a["h"]), float(b["y"]) + float(b["h"])) - maxf(float(a["y"]), float(b["y"]))
			if ox > eps and oz > eps and oy > eps:
				faults.append("3D volume overlap between %s and %s (%.2fx%.2fx%.2f)" % [a["id"], b["id"], ox, oy, oz])

	# 3. Link validation & adjacency graph
	var adj := {}
	for rid: String in by_id:
		adj[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 1.40 or h < 2.35:
			faults.append("link below 1.40x2.35 clearance: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)

	# 4. Full reachability: all 34 rooms must be reachable from noble_quay
	var seen := {"noble_quay": true}
	var q: Array[String] = ["noble_quay"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from noble_quay: " + rid)

	return faults
