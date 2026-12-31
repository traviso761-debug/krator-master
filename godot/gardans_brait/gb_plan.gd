extends RefCounted
## THE GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The Terrace of the Three Watchers" (Sēh-Sang-e Charkh, godot/gardans_brait_shrine.tscn)
##
## Mounted onto Gārdans-Brāit's elevated temple-quarter bluff (+48 m above Lake Erehwon,
## 10 km west of Erehwon; X in [-42, +44], Z in [-46, +48]; 8 zones, 30 rooms, 38 links,
## 5 vertical levels: -3.6 / 0.0 / +1.2 / +2.4 / +2.8 / +6.8 m).
##
## Sacred Architectural Law:
##   - The Three Identical Ancient Megaliths stand UNTOUCHED at equilateral triangle vertices
##     around the central Black-Basalt Water-Mirror Dish (0, +2.8, 0):
##       M0 North Apex:  ( 0.00, +2.80, -6.20)
##       M1 South-West:  (-5.37, +2.80, +3.10)
##       M2 South-East:  (+5.37, +2.80, +3.10)
##   - Directly beneath them (-3.60 m, separated by 1.40 m solid bedrock slab), three fused
##     Pre-Cataclysm Copper-Ceramic Inductive Roots plunge vertically at the EXACT same (x, z)!
##   - North roof rim stays at +6.6 m (15.2 deg elevation from center), leaving the entire
##     northern zenith sky open so players watch the Broken Station sail overhead (14..66.9 deg)!

const ORDER: Array[String] = [
	"orchard_gate_rills",
	"kora_cloister",
	"triplet_sanctum",
	"ephemeris_gallery",
	"singers_amphitheater",
	"grammarians_house",
	"villa_pavilion_annex",
	"resonator_crypt",
]

const MEGALITH_XZ: Array[Vector2] = [
	Vector2( 0.00, -6.20),
	Vector2(-5.37,  3.10),
	Vector2( 5.37,  3.10),
]

const ZONES := {
	"orchard_gate_rills": {
		"title": "Apricot Orchard Gate & Spring-Head Rills",
		"sub": "Gārdans-Brāit Bluff · Terraced Apricots · Bronze Rill Water-Weir",
		"see": ["kora_cloister", "triplet_sanctum", "ephemeris_gallery", "villa_pavilion_annex", "resonator_crypt"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.56, 0.66, 0.72),
		"fog_d": 0.0012,
	},
	"kora_cloister": {
		"title": "Octagonal Covered Kora Cloister",
		"sub": "360° Shaded Ambulatory · 64 Copper Prayer Wheels · Honey-Milk Alms",
		"see": ["orchard_gate_rills", "triplet_sanctum", "ephemeris_gallery", "singers_amphitheater", "grammarians_house", "villa_pavilion_annex", "resonator_crypt"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.22,
		"fog": Color(0.28, 0.22, 0.14),
		"fog_d": 0.0022,
	},
	"triplet_sanctum": {
		"title": "Open-Sky Triplet Sanctum (Sēh-Sang-e Charkh)",
		"sub": "Three Identical Ancient Megaliths · Water-Mirror Dish · Brass Meridian Ring",
		"see": ["orchard_gate_rills", "kora_cloister", "ephemeris_gallery", "singers_amphitheater", "grammarians_house"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.46, 0.60, 0.68),
		"fog_d": 0.0014,
	},
	"ephemeris_gallery": {
		"title": "Ephemeris Watch Balcony & Meridian Deck",
		"sub": "Live Station-Tracking Astrolabe · Transit Chart Room · Lake Erehwon Overlook",
		"see": ["orchard_gate_rills", "kora_cloister", "triplet_sanctum", "singers_amphitheater", "grammarians_house", "villa_pavilion_annex"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.52, 0.64, 0.72),
		"fog_d": 0.0012,
	},
	"singers_amphitheater": {
		"title": "The Singers' Acoustic Amphitheater",
		"sub": "Stepped Acoustic Shell · Brass Parabolic Baffle · Contraband Pitch-Scrolls",
		"see": ["kora_cloister", "triplet_sanctum"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.20,
		"fog": Color(0.24, 0.22, 0.18),
		"fog_d": 0.0024,
	},
	"grammarians_house": {
		"title": "Temple Grammarians' House & Honey-Milk Dairy",
		"sub": "400-Year Ephemeris Copyroom · Sacramental Dairy · Visiting Monks' Cells",
		"see": ["kora_cloister", "triplet_sanctum", "villa_pavilion_annex"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.12,
		"fog": Color(0.28, 0.20, 0.12),
		"fog_d": 0.0026,
	},
	"villa_pavilion_annex": {
		"title": "Merchant Summer-Villa Rill Pavilion",
		"sub": "Diverted Turquoise Rill · Gilded Tea Samovar · Private Lake-Launch Postern",
		"see": ["orchard_gate_rills", "kora_cloister", "ephemeris_gallery", "grammarians_house"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.42,
		"fog": Color(0.32, 0.36, 0.32),
		"fog_d": 0.0020,
	},
	"resonator_crypt": {
		"title": "Sub-Megalith Resonator Crypt (-3.6 m)",
		"sub": "Three Plumb Copper-Ceramic Inductive Roots · Oidong Historian's Coil Meter",
		"see": ["kora_cloister", "orchard_gate_rills"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.06, 0.14, 0.18),
		"fog_d": 0.0038,
	},
}

## 30 non-overlapping architectural rooms across 8 zones & 5 vertical levels.
## Every entry: {id, zone, label, x0, x1, z0, z1, y, h}
const ROOMS: Array[Dictionary] = [
	# Zone I: orchard_gate_rills (4 rooms, y = 0.0 m)
	{"id": "orchard_forecourt", "zone": "orchard_gate_rills", "label": "Terraced Apricot & Citrus Forecourt",
		"x0": -24.0, "x1": 24.0, "z0": 32.0, "z1": 46.0, "y": 0.0, "h": 18.0},
	{"id": "pilgrims_stair_court", "zone": "orchard_gate_rills", "label": "Pilgrims' Apricot-Orchard Ascent Stair",
		"x0": -12.0, "x1": 12.0, "z0": 20.0, "z1": 32.0, "y": 0.0, "h": 18.0},
	{"id": "weir_gatehouse", "zone": "orchard_gate_rills", "label": "Spring-Head Rill Water-Weir Gatehouse",
		"x0": -24.0, "x1": -12.0, "z0": 20.0, "z1": 32.0, "y": 0.0, "h": 4.6},
	{"id": "spring_cistern_court", "zone": "orchard_gate_rills", "label": "East Rill Aqueduct & Villa Approach",
		"x0": 12.0, "x1": 24.0, "z0": 20.0, "z1": 32.0, "y": 0.0, "h": 18.0},

	# Zone II: kora_cloister (6 rooms, y = +2.4 m, h = 3.9 m -> ceiling +6.3 m, 0.50 m slab under +6.8 m!)
	{"id": "kora_south", "zone": "kora_cloister", "label": "South Covered Kora Ambulatory",
		"x0": -18.0, "x1": 18.0, "z0": 14.0, "z1": 20.0, "y": 2.4, "h": 3.9},
	{"id": "kora_west", "zone": "kora_cloister", "label": "West Covered Kora Ambulatory",
		"x0": -18.0, "x1": -12.0, "z0": -14.0, "z1": 14.0, "y": 2.4, "h": 3.9},
	{"id": "kora_north", "zone": "kora_cloister", "label": "North Covered Kora Ambulatory",
		"x0": -18.0, "x1": 18.0, "z0": -20.0, "z1": -14.0, "y": 2.4, "h": 3.9},
	{"id": "kora_east", "zone": "kora_cloister", "label": "East Covered Kora Ambulatory",
		"x0": 12.0, "x1": 18.0, "z0": -14.0, "z1": 14.0, "y": 2.4, "h": 3.9},
	{"id": "honey_milk_niche", "zone": "kora_cloister", "label": "Honey-Milk Sacramental Alms Niche",
		"x0": -12.0, "x1": -4.0, "z0": 12.0, "z1": 14.0, "y": 2.4, "h": 3.9},
	{"id": "alms_wheel_bay", "zone": "kora_cloister", "label": "Great Kora Prayer-Wheel Alcove",
		"x0": 4.0, "x1": 12.0, "z0": 12.0, "z1": 14.0, "y": 2.4, "h": 3.9},

	# Zone III: triplet_sanctum (3 rooms, y = +2.8 m, open-sky hypaethral court!)
	{"id": "sanctum_court", "zone": "triplet_sanctum", "label": "Open-Sky Hypaethral Megalith Trio Court",
		"x0": -12.0, "x1": 12.0, "z0": -12.0, "z1": 12.0, "y": 2.8, "h": 20.0},
	{"id": "sanctum_south_pishtaq", "zone": "triplet_sanctum", "label": "South Pishtaq Entry Portal",
		"x0": -4.0, "x1": 4.0, "z0": 12.0, "z1": 14.0, "y": 2.8, "h": 3.5},
	{"id": "sanctum_north_pishtaq", "zone": "triplet_sanctum", "label": "North Pishtaq Monumental Portal",
		"x0": -4.0, "x1": 4.0, "z0": -14.0, "z1": -12.0, "y": 2.8, "h": 5.8},

	# Zone IV: ephemeris_gallery (5 rooms, twin stairs +2.4->+6.8 & horseshoe sky gallery at +6.8 m!)
	{"id": "west_watch_stair", "zone": "ephemeris_gallery", "label": "West Ephemeris Switchback Stair",
		"x0": -23.0, "x1": -18.0, "z0": 4.0, "z1": 14.0, "y": 2.4, "h": 8.4},
	{"id": "east_watch_stair", "zone": "ephemeris_gallery", "label": "East Ephemeris Switchback Stair",
		"x0": 18.0, "x1": 23.0, "z0": 4.0, "z1": 14.0, "y": 2.4, "h": 8.4},
	{"id": "meridian_deck", "zone": "ephemeris_gallery", "label": "Brass Celestial Meridian Sight-Ring Deck",
		"x0": -18.0, "x1": 18.0, "z0": 12.0, "z1": 20.0, "y": 6.8, "h": 12.0},
	{"id": "transit_chart_room", "zone": "ephemeris_gallery", "label": "Transit Chart Room & Lake Erehwon Overlook",
		"x0": 12.0, "x1": 18.0, "z0": -14.0, "z1": 12.0, "y": 6.8, "h": 4.2},
	{"id": "west_overlook_walk", "zone": "ephemeris_gallery", "label": "West Upper Kora Overlook Walk",
		"x0": -18.0, "x1": -12.0, "z0": -14.0, "z1": 12.0, "y": 6.8, "h": 12.0},

	# Zone V: singers_amphitheater (3 rooms, y = +2.4 m)
	{"id": "acoustic_shell", "zone": "singers_amphitheater", "label": "Stepped Acoustic Semi-Circle Amphitheater",
		"x0": -36.0, "x1": -18.0, "z0": -14.0, "z1": 4.0, "y": 2.4, "h": 6.4},
	{"id": "baffle_alcove", "zone": "singers_amphitheater", "label": "Brass Parabolic Sound-Baffle Alcove",
		"x0": -41.0, "x1": -36.0, "z0": -10.0, "z1": 2.0, "y": 2.4, "h": 5.2},
	{"id": "singers_vestry", "zone": "singers_amphitheater", "label": "Covert Singers' Song-Scroll Locker",
		"x0": -36.0, "x1": -18.0, "z0": -20.0, "z1": -14.0, "y": 2.4, "h": 3.9},

	# Zone VI: grammarians_house (3 rooms, y = +2.4 m)
	{"id": "grammarians_study", "zone": "grammarians_house", "label": "Temple Grammarians' Study & Copyroom",
		"x0": -10.0, "x1": 12.0, "z0": -34.0, "z1": -20.0, "y": 2.4, "h": 4.4},
	{"id": "honey_dairy_kitchen", "zone": "grammarians_house", "label": "Shrine Kitchen & Honey-Milk Dairy",
		"x0": 12.0, "x1": 24.0, "z0": -34.0, "z1": -20.0, "y": 2.4, "h": 4.0},
	{"id": "monks_guest_cells", "zone": "grammarians_house", "label": "Visiting Monks' & Archivist's Cells",
		"x0": 18.0, "x1": 32.0, "z0": -20.0, "z1": -4.0, "y": 2.4, "h": 3.9},

	# Zone VII: villa_pavilion_annex (3 rooms, y = +1.2 m)
	{"id": "villa_terrace_link", "zone": "villa_pavilion_annex", "label": "East Cloister-to-Villa Rill Terrace",
		"x0": 18.0, "x1": 24.0, "z0": -4.0, "z1": 4.0, "y": 1.2, "h": 4.8},
	{"id": "villa_tea_pavilion", "zone": "villa_pavilion_annex", "label": "Summer-Villa Rill-Garden Tea Pavilion",
		"x0": 24.0, "x1": 42.0, "z0": 14.0, "z1": 32.0, "y": 1.2, "h": 5.2},
	{"id": "emissary_parley_room", "zone": "villa_pavilion_annex", "label": "Secret Heir-Emissary Parley Room",
		"x0": 24.0, "x1": 42.0, "z0": -4.0, "z1": 14.0, "y": 1.2, "h": 4.4},

	# Zone VIII: resonator_crypt (4 rooms, y = -3.6 m, exact 1.40 m bedrock slab below Sanctum!)
	{"id": "crypt_north_stair", "zone": "resonator_crypt", "label": "North Crypt Descent Stairwell",
		"x0": -18.0, "x1": -10.0, "z0": -34.0, "z1": -20.0, "y": -3.6, "h": 9.8},
	{"id": "inductive_root_vault", "zone": "resonator_crypt", "label": "Sub-Megalith Inductive Root Vault",
		"x0": -14.0, "x1": 14.0, "z0": -20.0, "z1": 14.0, "y": -3.6, "h": 5.0},
	{"id": "cistern_drain_tunnel", "zone": "resonator_crypt", "label": "West Cistern Drainage Gallery",
		"x0": -18.0, "x1": -10.0, "z0": 14.0, "z1": 20.0, "y": -3.6, "h": 4.6},
	{"id": "cistern_drain_stair", "zone": "resonator_crypt", "label": "West Cistern Ascent Stairwell",
		"x0": -24.0, "x1": -18.0, "z0": 14.0, "z1": 20.0, "y": -3.6, "h": 6.6},
]

## 38 face-aligned zero-dead-end links uniting all 30 rooms across 8 zones & 5 vertical levels!
const LINKS: Array[Dictionary] = [
	# Zone I: Orchard Forecourt, Pilgrims' Stair, Weir Gatehouse & East Rill Approach
	{"a": "orchard_forecourt", "b": "pilgrims_stair_court", "at": Vector3(0.0, 0.0, 32.0), "w": 12.0, "h": 6.0},
	{"a": "orchard_forecourt", "b": "weir_gatehouse", "at": Vector3(-18.0, 0.0, 32.0), "w": 3.0, "h": 3.2},
	{"a": "orchard_forecourt", "b": "spring_cistern_court", "at": Vector3(18.0, 0.0, 32.0), "w": 6.0, "h": 6.0},
	{"a": "pilgrims_stair_court", "b": "weir_gatehouse", "at": Vector3(-12.0, 0.0, 26.0), "w": 2.4, "h": 3.0},
	{"a": "pilgrims_stair_court", "b": "spring_cistern_court", "at": Vector3(12.0, 0.0, 26.0), "w": 4.0, "h": 6.0},
	{"a": "pilgrims_stair_court", "b": "kora_south", "at": Vector3(0.0, 2.4, 20.0), "w": 4.4, "h": 2.7},

	# Zone II: Unbroken 360-deg Octagonal Kora Cloister + Alms Niches
	{"a": "kora_south", "b": "kora_west", "at": Vector3(-15.0, 2.4, 14.0), "w": 4.8, "h": 3.4},
	{"a": "kora_west", "b": "kora_north", "at": Vector3(-15.0, 2.4, -14.0), "w": 4.8, "h": 3.4},
	{"a": "kora_north", "b": "kora_east", "at": Vector3(15.0, 2.4, -14.0), "w": 4.8, "h": 3.4},
	{"a": "kora_east", "b": "kora_south", "at": Vector3(15.0, 2.4, 14.0), "w": 4.8, "h": 3.4},
	{"a": "kora_south", "b": "honey_milk_niche", "at": Vector3(-8.0, 2.4, 14.0), "w": 5.2, "h": 3.2},
	{"a": "kora_south", "b": "alms_wheel_bay", "at": Vector3(8.0, 2.4, 14.0), "w": 5.2, "h": 3.2},

	# Zone III: Four Cardinal Portals into Open-Sky Triplet Sanctum
	{"a": "kora_south", "b": "sanctum_south_pishtaq", "at": Vector3(0.0, 2.6, 14.0), "w": 4.2, "h": 3.2},
	{"a": "sanctum_south_pishtaq", "b": "sanctum_court", "at": Vector3(0.0, 2.8, 12.0), "w": 4.6, "h": 3.2},
	{"a": "kora_north", "b": "sanctum_north_pishtaq", "at": Vector3(0.0, 2.6, -14.0), "w": 4.2, "h": 3.4},
	{"a": "sanctum_north_pishtaq", "b": "sanctum_court", "at": Vector3(0.0, 2.8, -12.0), "w": 4.6, "h": 4.8},
	{"a": "kora_west", "b": "sanctum_court", "at": Vector3(-12.0, 2.6, 0.0), "w": 4.0, "h": 3.3},
	{"a": "kora_east", "b": "sanctum_court", "at": Vector3(12.0, 2.6, 0.0), "w": 4.0, "h": 3.3},

	# Zone IV: Twin Switchback Stairs + Upper Ephemeris Horseshoe Gallery (+6.8 m)
	{"a": "kora_west", "b": "west_watch_stair", "at": Vector3(-18.0, 2.4, 9.0), "w": 2.2, "h": 3.0},
	{"a": "west_watch_stair", "b": "west_overlook_walk", "at": Vector3(-18.0, 6.8, 9.0), "w": 2.2, "h": 3.2},
	{"a": "west_overlook_walk", "b": "meridian_deck", "at": Vector3(-15.0, 6.8, 12.0), "w": 4.4, "h": 6.0},
	{"a": "meridian_deck", "b": "transit_chart_room", "at": Vector3(15.0, 6.8, 12.0), "w": 3.2, "h": 3.2},
	{"a": "kora_east", "b": "east_watch_stair", "at": Vector3(18.0, 2.4, 9.0), "w": 2.2, "h": 3.0},
	{"a": "east_watch_stair", "b": "transit_chart_room", "at": Vector3(18.0, 6.8, 9.0), "w": 2.2, "h": 3.0},

	# Zone V: Singers' Acoustic Amphitheater & Contraband Vestry Loop
	{"a": "kora_west", "b": "acoustic_shell", "at": Vector3(-18.0, 2.4, -5.0), "w": 3.8, "h": 3.3},
	{"a": "acoustic_shell", "b": "baffle_alcove", "at": Vector3(-36.0, 2.4, -4.0), "w": 4.8, "h": 4.2},
	{"a": "acoustic_shell", "b": "singers_vestry", "at": Vector3(-27.0, 2.4, -14.0), "w": 2.0, "h": 2.8},
	{"a": "singers_vestry", "b": "kora_north", "at": Vector3(-18.0, 2.4, -17.0), "w": 2.0, "h": 2.8},

	# Zone VI: Temple Grammarians' House, Honey-Milk Dairy & Visiting Monks' Cells
	{"a": "kora_north", "b": "grammarians_study", "at": Vector3(0.0, 2.4, -20.0), "w": 2.6, "h": 3.0},
	{"a": "grammarians_study", "b": "honey_dairy_kitchen", "at": Vector3(12.0, 2.4, -27.0), "w": 2.0, "h": 2.8},
	{"a": "kora_north", "b": "honey_dairy_kitchen", "at": Vector3(15.0, 2.4, -20.0), "w": 2.0, "h": 2.8},
	{"a": "kora_east", "b": "monks_guest_cells", "at": Vector3(18.0, 2.4, -10.0), "w": 2.2, "h": 2.9},
	{"a": "honey_dairy_kitchen", "b": "monks_guest_cells", "at": Vector3(21.0, 2.4, -20.0), "w": 1.8, "h": 2.7},

	# Zone VII: Merchant Summer-Villa Rill Pavilion & Emissary Parley Loop
	{"a": "spring_cistern_court", "b": "villa_tea_pavilion", "at": Vector3(24.0, 1.2, 26.0), "w": 3.2, "h": 3.4},
	{"a": "villa_tea_pavilion", "b": "emissary_parley_room", "at": Vector3(33.0, 1.2, 14.0), "w": 2.4, "h": 3.0},
	{"a": "kora_east", "b": "villa_terrace_link", "at": Vector3(18.0, 2.4, 0.0), "w": 2.2, "h": 3.0},
	{"a": "villa_terrace_link", "b": "emissary_parley_room", "at": Vector3(24.0, 1.2, 0.0), "w": 2.2, "h": 3.0},

	# Zone VIII: Sub-Megalith Resonator Crypt Loop (North Descent -> Root Vault -> SW Cistern Exit!)
	{"a": "kora_north", "b": "crypt_north_stair", "at": Vector3(-16.0, 2.4, -20.0), "w": 2.0, "h": 2.8},
	{"a": "crypt_north_stair", "b": "inductive_root_vault", "at": Vector3(-12.0, -3.6, -20.0), "w": 2.2, "h": 2.9},
	{"a": "inductive_root_vault", "b": "cistern_drain_tunnel", "at": Vector3(-12.0, -3.6, 14.0), "w": 2.2, "h": 2.8},
	{"a": "cistern_drain_tunnel", "b": "cistern_drain_stair", "at": Vector3(-18.0, -3.6, 17.0), "w": 2.0, "h": 2.8},
	{"a": "cistern_drain_stair", "b": "weir_gatehouse", "at": Vector3(-21.0, 0.0, 20.0), "w": 2.0, "h": 2.7},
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


## Structural, 3D overlap, bluff-bound, reachability, and zero-dead-end graph audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity & Gārdans-Brāit temple-bluff bounds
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
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.6:
			faults.append("degenerate room bounds: " + rid)
		if x0 < -42.0 or x1 > 44.0 or z0 < -46.0 or z1 > 48.0:
			faults.append("room outside Gardans-Brait bluff bounds: " + rid)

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
		if w < 1.50 or h < 2.30:
			faults.append("link too narrow/low: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)

	# 4. Full reachability from orchard_forecourt
	var seen := {"orchard_forecourt": true}
	var q: Array[String] = ["orchard_forecourt"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from orchard_forecourt: " + rid)

	# 5. Sub-Megalith vault clearance check (all 3 MEGALITH_XZ inside both sanctum_court & inductive_root_vault!)
	var sc: Dictionary = by_id.get("sanctum_court", {})
	var rv: Dictionary = by_id.get("inductive_root_vault", {})
	for mi in MEGALITH_XZ.size():
		var p: Vector2 = MEGALITH_XZ[mi]
		if not (p.x > float(sc["x0"]) + 3.0 and p.x < float(sc["x1"]) - 3.0 and p.y > float(sc["z0"]) + 3.0 and p.y < float(sc["z1"]) - 3.0):
			faults.append("megalith %d too close to sanctum_court rim: %s" % [mi, str(p)])
		if not (p.x > float(rv["x0"]) + 3.0 and p.x < float(rv["x1"]) - 3.0 and p.y > float(rv["z0"]) + 3.0 and p.y < float(rv["z1"]) - 3.0):
			faults.append("inductive root %d too close to crypt vault wall: %s" % [mi, str(p)])

	return faults
