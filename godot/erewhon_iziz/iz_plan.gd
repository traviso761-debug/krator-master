extends RefCounted
## CUSTOM IZIZ EMBASSY & TRADE MISSION FOR EREWHON — ARCHITECTURAL PLAN AS DATA.
## "The Copper-Domed House of the Sun and Orb, Rare-Earth Strongroom & Mech-Parts Fondaco"
## (godot/erewhon_iziz_embassy.tscn)
##
## Sized 1:1 to Erewhon District D7 East (local X in [-44, +44], Z in [-38, +38];
## Lake Erehwon datum -520.0 m, 1.71 atm, 26.9 C, SITE_PX = (841.0, 1507.9)):
##   - West border (X = -44): Dasri neighbor spice-khan wall & shared plaza
##   - North border (Z = -38): Caravan & Embassy North Road overlooking Lake Erehwon
##   - South border (Z = +38): Fondaco & Embassy South Avenue opposite xa_generator & Rare Devisers
##
## 8 zones, 32 strictly non-overlapping rooms, 40 face-aligned links across 5 vertical levels:
##   -3.6 m : Subterranean Rare-Earth Spectral Assay Vault & 0.5 t Customs-Immune Diplomatic Pouch Cage
##    0.0 m : Extraterritorial Forecourt, Mech-Parts Bay & iz_catulus Cradle, Twin-House Factors' Bourse,
##            Whitewashed Solar Chapel, Watch Barracks, Municipal Transformer Closet & Lake Arcade
##   +0.6 m : Octagonal Ribbed Verdigris-Copper Audience Dome (11.2 m clear), Banquet Klinae & Vitrine
##   +4.4 m : Dark Oiled Hardwood Jettied Lake-View Gallery, Legate's Crater-Map Salon & Watch Quiet-Copy Attic
##  +11.0 m : Repaired Ancient-Radio Relay Console & 4-Sided Badgir Wind-Catcher Damper Room
##  +22.0 m : 360-deg Optical Heliograph Roof Deck overlooking Lake Erehwon & Rare Devisers' District

const ORDER: Array[String] = [
	"iz_forecourt",
	"iz_mech_bay",
	"iz_audience",
	"iz_bourse",
	"iz_solar_chapel",
	"iz_chancery",
	"iz_badgir_tower",
	"iz_pouch_vault",
]

const ZONES := {
	"iz_forecourt": {
		"title": "Extraterritorial Forecourt, Boundary Stele & Courier Yard",
		"sub": "South Fondaco Gate · Protecting-Power Mast · Dasri Neighbor Wall · Six-Wheeler Courier",
		"see": ["iz_mech_bay", "iz_audience", "iz_bourse", "iz_chancery", "iz_badgir_tower"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.70, 0.64, 0.54),
		"fog_d": 0.0012,
	},
	"iz_mech_bay": {
		"title": "Mech-Parts Crane Yard & Catulus Survey Drone Workshop",
		"sub": "Twins 3.5x3.2 m Choke-Gauge Arch · Catulus Service Cradle · Actuator Racks · Forgemaster Bench",
		"see": ["iz_forecourt", "iz_audience", "iz_solar_chapel", "iz_badgir_tower"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.72,
		"fog": Color(0.56, 0.48, 0.38),
		"fog_d": 0.0016,
	},
	"iz_audience": {
		"title": "Octagonal Verdigris-Copper Audience Dome & Banquet Hall",
		"sub": "Sun-and-Orb Portico · Vinzenda IX Lararium · Electric Great Chandelier · Diplomatic Klinae",
		"see": ["iz_forecourt", "iz_bourse", "iz_solar_chapel", "iz_chancery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.34,
		"fog": Color(0.50, 0.40, 0.28),
		"fog_d": 0.0018,
	},
	"iz_bourse": {
		"title": "Twin-House Factors' Bourse & Watch Contract Office",
		"sub": "House Getmastarz vs. House Goldanda · 20 Quds = 1 Izani Talent Exchange · Musketeer Ledger",
		"see": ["iz_forecourt", "iz_audience", "iz_chancery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.26,
		"fog": Color(0.46, 0.38, 0.28),
		"fog_d": 0.0020,
	},
	"iz_solar_chapel": {
		"title": "Imperial Solar Chapel, Watch Barracks & Transformer Closet",
		"sub": "Whitewashed Flamen Cupola · Copper-Sallet Watch Armoury · Municipal Generator Power Tap",
		"see": ["iz_mech_bay", "iz_audience", "iz_chancery", "iz_badgir_tower", "iz_pouch_vault"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.30,
		"fog": Color(0.48, 0.42, 0.32),
		"fog_d": 0.0020,
	},
	"iz_chancery": {
		"title": "Imperial Legate's Crater-Map Salon & Watch Quiet-Copy Attic",
		"sub": "Jettied Hardwood Lake Gallery (+4.4 m) · Hook-Voth Front Map · Hidden Fan-Screen Cipher Bench",
		"see": ["iz_forecourt", "iz_audience", "iz_bourse", "iz_solar_chapel", "iz_badgir_tower"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.36,
		"fog": Color(0.44, 0.36, 0.26),
		"fog_d": 0.0018,
	},
	"iz_badgir_tower": {
		"title": "Four-Sided Badgir Ancient-Radio & Heliograph Tower",
		"sub": "22 m Wind-Catcher Shaft · Repaired Ancient Radio (+11.0 m) · Lake Erehwon Heliograph Deck (+22.0 m)",
		"see": ["iz_forecourt", "iz_mech_bay", "iz_audience", "iz_solar_chapel", "iz_chancery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.88,
		"fog": Color(0.56, 0.58, 0.56),
		"fog_d": 0.0014,
	},
	"iz_pouch_vault": {
		"title": "Subterranean Rare-Earth Assay & 0.5 t Diplomatic Pouch Strongroom",
		"sub": "Iron-Barred Strongroom (-3.6 m) · Spectral Ore Assay Bench · 498/500 kg Sovereign Pouch Cage",
		"see": ["iz_solar_chapel", "iz_audience"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.18, 0.16, 0.14),
		"fog_d": 0.0032,
	},
}

## 32 strictly non-overlapping rooms in shared embassy-local metres.
## Each entry: {id, zone, label, x0, x1, z0, z1, y, h, convoy}
const ROOMS: Array[Dictionary] = [
	# Zone 1: iz_forecourt (4 rooms, y = 0.0, open sky + covered watch checkpost)
	{"id": "south_fondaco_gate", "zone": "iz_forecourt", "label": "South Fondaco Gate & Extraterritorial Boundary Stele",
		"x0": -10.0, "x1": 6.0, "z0": 32.0, "z1": 38.0, "y": 0.0, "h": 10.0, "convoy": true},
	{"id": "watch_checkpost", "zone": "iz_forecourt", "label": "Copper-Sallet Watch Check-Post Pavilion",
		"x0": -18.0, "x1": -10.0, "z0": 32.0, "z1": 38.0, "y": 0.0, "h": 3.85, "convoy": false},
	{"id": "dasri_plaza_west", "zone": "iz_forecourt", "label": "Dasri Neighbor Spice-Wall & Protecting-Power Mast Plaza",
		"x0": -44.0, "x1": -18.0, "z0": 10.0, "z1": 38.0, "y": 0.0, "h": 10.0, "convoy": false},
	{"id": "courier_bay", "zone": "iz_forecourt", "label": "Sun-Emblem Forecourt & Six-Wheeler Courier Bay",
		"x0": -18.0, "x1": 6.0, "z0": 4.0, "z1": 32.0, "y": 0.0, "h": 10.0, "convoy": true},

	# Zone 2: iz_mech_bay (4 rooms, y = 0.0)
	{"id": "twins_gauge_arch", "zone": "iz_mech_bay", "label": "Twins 3.5x3.2 m Choke-Gauge Shipping Arch",
		"x0": 6.0, "x1": 20.0, "z0": 24.0, "z1": 38.0, "y": 0.0, "h": 6.2, "convoy": true},
	{"id": "catulus_service_bay", "zone": "iz_mech_bay", "label": "Catulus Survey Drone Hydraulic Service Cradle Bay",
		"x0": 20.0, "x1": 44.0, "z0": 14.0, "z1": 38.0, "y": 0.0, "h": 6.2, "convoy": true},
	{"id": "actuator_rack_hall", "zone": "iz_mech_bay", "label": "Mech-Actuator Racks & Forgemaster's Caliper Bench",
		"x0": 6.0, "x1": 20.0, "z0": 4.0, "z1": 24.0, "y": 0.0, "h": 5.8, "convoy": true},
	{"id": "munitions_oil_store", "zone": "iz_mech_bay", "label": "Gunpowder, Refined-Oil & Spare Iron Store",
		"x0": 20.0, "x1": 44.0, "z0": 4.0, "z1": 14.0, "y": 0.0, "h": 4.2, "convoy": false},

	# Zone 3: iz_audience (4 rooms, y = +0.6)
	{"id": "sun_orb_portico", "zone": "iz_audience", "label": "Battered-Ashlar Sun-and-Orb Ceremonial Portico",
		"x0": -10.0, "x1": 10.0, "z0": -2.0, "z1": 4.0, "y": 0.6, "h": 5.2, "convoy": false},
	{"id": "audience_rotunda", "zone": "iz_audience", "label": "Octagonal Verdigris-Copper Audience Dome & Lararium",
		"x0": -10.0, "x1": 10.0, "z0": -18.0, "z1": -2.0, "y": 0.6, "h": 11.2, "convoy": false},
	{"id": "banquet_klinae_west", "zone": "iz_audience", "label": "West Diplomatic Banquet Klinae Aisle",
		"x0": -18.0, "x1": -10.0, "z0": -18.0, "z1": 4.0, "y": 0.6, "h": 3.25, "convoy": false},
	{"id": "clockwork_vitrine_east", "zone": "iz_audience", "label": "East Clockwork Diplomatic Gift Vitrine Gallery",
		"x0": 10.0, "x1": 18.0, "z0": -18.0, "z1": 4.0, "y": 0.6, "h": 3.25, "convoy": false},

	# Zone 4: iz_bourse (4 rooms, y = 0.0)
	{"id": "bourse_loggia", "zone": "iz_bourse", "label": "Columned Factors' Loggia & Qud-Talent Exchange",
		"x0": -26.0, "x1": -18.0, "z0": -24.0, "z1": 10.0, "y": 0.0, "h": 3.85, "convoy": false},
	{"id": "house_getmastarz_hall", "zone": "iz_bourse", "label": "House Getmastarz Rare-Earth Factor Hall",
		"x0": -44.0, "x1": -26.0, "z0": -18.0, "z1": 10.0, "y": 0.0, "h": 4.4, "convoy": false},
	{"id": "house_goldanda_hall", "zone": "iz_bourse", "label": "House Goldanda Rare-Earth Factor Hall",
		"x0": -44.0, "x1": -26.0, "z0": -36.0, "z1": -18.0, "y": 0.0, "h": 4.4, "convoy": false},
	{"id": "musketeer_contract_office", "zone": "iz_bourse", "label": "Izani Watch Hired-Musketeer Contract Desk",
		"x0": -26.0, "x1": -18.0, "z0": -36.0, "z1": -24.0, "y": 0.0, "h": 3.85, "convoy": false},

	# Zone 5: iz_solar_chapel (4 rooms, y = 0.0)
	{"id": "chapel_cloister", "zone": "iz_solar_chapel", "label": "East Sandstone Cloister & Strongroom Entry",
		"x0": 18.0, "x1": 22.0, "z0": -28.0, "z1": 4.0, "y": 0.0, "h": 3.85, "convoy": false},
	{"id": "solar_chapel_nave", "zone": "iz_solar_chapel", "label": "Whitewashed Imperial Solar Flamen Chapel",
		"x0": 22.0, "x1": 44.0, "z0": -22.0, "z1": -4.0, "y": 0.0, "h": 6.8, "convoy": false},
	{"id": "watch_barracks", "zone": "iz_solar_chapel", "label": "Copper-Sallet Watch Barracks & Armoury",
		"x0": 22.0, "x1": 44.0, "z0": -4.0, "z1": 4.0, "y": 0.0, "h": 3.85, "convoy": false},
	{"id": "transformer_closet", "zone": "iz_solar_chapel", "label": "Municipal Generator Electric Transformer Closet",
		"x0": 10.0, "x1": 22.0, "z0": -36.0, "z1": -28.0, "y": 0.0, "h": 3.85, "convoy": false},

	# Zone 6: iz_chancery (5 rooms, y = 0.0 supporting arcade/stair & y = +4.4 upper chancery)
	{"id": "north_waterfront_arcade", "zone": "iz_chancery", "label": "Lake-Facing North Sandstone Colonnade Arcade",
		"x0": -10.0, "x1": 10.0, "z0": -36.0, "z1": -18.0, "y": 0.0, "h": 3.85, "convoy": false},
	{"id": "perron_stair_north", "zone": "iz_chancery", "label": "Imperial Stone-and-Hardwood Perron Staircase",
		"x0": -18.0, "x1": -10.0, "z0": -36.0, "z1": -18.0, "y": 0.0, "h": 8.2, "convoy": false},
	{"id": "jettied_lake_gallery", "zone": "iz_chancery", "label": "Dark Oiled Hardwood Jettied Lake-View Gallery",
		"x0": -10.0, "x1": 22.0, "z0": -36.0, "z1": -30.0, "y": 4.4, "h": 3.8, "convoy": false},
	{"id": "legate_crater_salon", "zone": "iz_chancery", "label": "Imperial Legate's Crater-Map Salon & Library",
		"x0": -10.0, "x1": 10.0, "z0": -30.0, "z1": -18.0, "y": 4.4, "h": 4.0, "convoy": false},
	{"id": "quiet_copy_attic", "zone": "iz_chancery", "label": "Watch Intelligence Quiet-Copy Cipher Attic",
		"x0": 10.0, "x1": 18.0, "z0": -30.0, "z1": -4.0, "y": 4.4, "h": 3.4, "convoy": false},

	# Zone 7: iz_badgir_tower (3 rooms, y = 0.0..+22.0 -> +26.8 m)
	{"id": "badgir_wind_stair", "zone": "iz_badgir_tower", "label": "Louvred Badgir Wind-Catcher Stair Shaft",
		"x0": 22.0, "x1": 30.0, "z0": -38.0, "z1": -22.0, "y": 0.0, "h": 22.0, "convoy": false},
	{"id": "ancient_radio_room", "zone": "iz_badgir_tower", "label": "Repaired Ancient-Radio Relay & Damper Room (+11.0 m)",
		"x0": 30.0, "x1": 38.0, "z0": -38.0, "z1": -22.0, "y": 11.0, "h": 4.4, "convoy": false},
	{"id": "heliograph_roof_deck", "zone": "iz_badgir_tower", "label": "Optical Heliograph Roof Deck (+22.0 m)",
		"x0": 22.0, "x1": 38.0, "z0": -38.0, "z1": -22.0, "y": 22.0, "h": 4.8, "convoy": false},

	# Zone 8: iz_pouch_vault (4 rooms, y = -3.6 m subterranean strongroom & stairwell)
	{"id": "strongroom_stairwell", "zone": "iz_pouch_vault", "label": "Wrought-Iron Strongroom Descent Stairwell",
		"x0": 10.0, "x1": 18.0, "z0": -28.0, "z1": -18.0, "y": -3.6, "h": 7.45, "convoy": false},
	{"id": "vault_guard_grate", "zone": "iz_pouch_vault", "label": "Iron-Barred Vault Cell Grate & Guard Desk (-3.6 m)",
		"x0": 2.0, "x1": 10.0, "z0": -24.0, "z1": -8.0, "y": -3.6, "h": 3.1, "convoy": false},
	{"id": "rare_earth_assay_vault", "zone": "iz_pouch_vault", "label": "Rare-Earth Spectral Assay Vault (-3.6 m)",
		"x0": -14.0, "x1": 2.0, "z0": -24.0, "z1": -8.0, "y": -3.6, "h": 3.1, "convoy": false},
	{"id": "diplomatic_pouch_cage", "zone": "iz_pouch_vault", "label": "0.5 t Customs-Immune Diplomatic Pouch Weigh-Cage (-3.6 m)",
		"x0": -14.0, "x1": 10.0, "z0": -8.0, "z1": 4.0, "y": -3.6, "h": 3.1, "convoy": false},
]

## 40 face-aligned architectural links connecting all 32 rooms across -3.6 m to +22.0 m!
const LINKS: Array[Dictionary] = [
	# Zone 1: Forecourt spine & Dasri interface
	{"a": "south_fondaco_gate", "b": "courier_bay", "at": Vector3(-2.0, 0.0, 32.0), "w": 4.8, "h": 4.4, "convoy": true},
	{"a": "south_fondaco_gate", "b": "watch_checkpost", "at": Vector3(-10.0, 0.0, 35.0), "w": 2.2, "h": 3.0, "convoy": false},
	{"a": "watch_checkpost", "b": "courier_bay", "at": Vector3(-14.0, 0.0, 32.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "watch_checkpost", "b": "dasri_plaza_west", "at": Vector3(-18.0, 0.0, 35.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "courier_bay", "b": "dasri_plaza_west", "at": Vector3(-18.0, 0.0, 21.0), "w": 8.0, "h": 6.0, "convoy": false},

	# Zone 2: Mech-Parts Yard & Twins 3.5x3.2 m Choke-Gauge Shipping Arch
	{"a": "courier_bay", "b": "twins_gauge_arch", "at": Vector3(6.0, 0.0, 28.0), "w": 3.5, "h": 3.2, "convoy": true},
	{"a": "courier_bay", "b": "actuator_rack_hall", "at": Vector3(6.0, 0.0, 14.0), "w": 3.5, "h": 3.2, "convoy": true},
	{"a": "twins_gauge_arch", "b": "catulus_service_bay", "at": Vector3(20.0, 0.0, 29.0), "w": 4.2, "h": 4.2, "convoy": true},
	{"a": "twins_gauge_arch", "b": "actuator_rack_hall", "at": Vector3(13.0, 0.0, 24.0), "w": 3.5, "h": 3.2, "convoy": true},
	{"a": "actuator_rack_hall", "b": "catulus_service_bay", "at": Vector3(20.0, 0.0, 19.0), "w": 3.5, "h": 3.2, "convoy": true},
	{"a": "actuator_rack_hall", "b": "munitions_oil_store", "at": Vector3(20.0, 0.0, 9.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "catulus_service_bay", "b": "munitions_oil_store", "at": Vector3(32.0, 0.0, 14.0), "w": 2.6, "h": 3.0, "convoy": false},

	# Zone 3: Octagonal Verdigris-Copper Audience Dome (+0.6 m)
	{"a": "courier_bay", "b": "sun_orb_portico", "at": Vector3(0.0, 0.6, 4.0), "w": 4.8, "h": 4.2, "convoy": false},
	{"a": "sun_orb_portico", "b": "audience_rotunda", "at": Vector3(0.0, 0.6, -2.0), "w": 4.4, "h": 4.6, "convoy": false},
	{"a": "sun_orb_portico", "b": "banquet_klinae_west", "at": Vector3(-10.0, 0.6, 1.0), "w": 2.6, "h": 2.9, "convoy": false},
	{"a": "sun_orb_portico", "b": "clockwork_vitrine_east", "at": Vector3(10.0, 0.6, 1.0), "w": 2.6, "h": 2.9, "convoy": false},
	{"a": "audience_rotunda", "b": "banquet_klinae_west", "at": Vector3(-10.0, 0.6, -10.0), "w": 4.2, "h": 3.0, "convoy": false},
	{"a": "audience_rotunda", "b": "clockwork_vitrine_east", "at": Vector3(10.0, 0.6, -10.0), "w": 4.2, "h": 3.0, "convoy": false},
	{"a": "audience_rotunda", "b": "north_waterfront_arcade", "at": Vector3(0.0, 0.6, -18.0), "w": 2.8, "h": 3.0, "convoy": false},

	# Zone 4: Twin-House Factors' Bourse & Watch Contract Office
	{"a": "dasri_plaza_west", "b": "bourse_loggia", "at": Vector3(-22.0, 0.0, 10.0), "w": 3.6, "h": 3.2, "convoy": false},
	{"a": "dasri_plaza_west", "b": "house_getmastarz_hall", "at": Vector3(-35.0, 0.0, 10.0), "w": 2.8, "h": 3.2, "convoy": false},
	{"a": "courier_bay", "b": "bourse_loggia", "at": Vector3(-18.0, 0.0, 7.0), "w": 3.0, "h": 3.2, "convoy": false},
	{"a": "bourse_loggia", "b": "banquet_klinae_west", "at": Vector3(-18.0, 0.6, -7.0), "w": 2.8, "h": 2.9, "convoy": false},
	{"a": "bourse_loggia", "b": "house_getmastarz_hall", "at": Vector3(-26.0, 0.0, -4.0), "w": 3.6, "h": 3.2, "convoy": false},
	{"a": "bourse_loggia", "b": "house_goldanda_hall", "at": Vector3(-26.0, 0.0, -21.0), "w": 2.8, "h": 3.2, "convoy": false},
	{"a": "house_getmastarz_hall", "b": "house_goldanda_hall", "at": Vector3(-35.0, 0.0, -18.0), "w": 3.8, "h": 3.4, "convoy": false},
	{"a": "bourse_loggia", "b": "musketeer_contract_office", "at": Vector3(-22.0, 0.0, -24.0), "w": 2.6, "h": 3.0, "convoy": false},
	{"a": "house_goldanda_hall", "b": "musketeer_contract_office", "at": Vector3(-26.0, 0.0, -30.0), "w": 2.4, "h": 3.0, "convoy": false},

	# Zone 5: Imperial Solar Chapel, Watch Barracks & Municipal Transformer Closet
	{"a": "clockwork_vitrine_east", "b": "chapel_cloister", "at": Vector3(18.0, 0.6, -7.0), "w": 2.8, "h": 2.9, "convoy": false},
	{"a": "munitions_oil_store", "b": "watch_barracks", "at": Vector3(32.0, 0.0, 4.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "chapel_cloister", "b": "solar_chapel_nave", "at": Vector3(22.0, 0.0, -13.0), "w": 3.4, "h": 3.4, "convoy": false},
	{"a": "chapel_cloister", "b": "watch_barracks", "at": Vector3(22.0, 0.0, 0.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "solar_chapel_nave", "b": "watch_barracks", "at": Vector3(33.0, 0.0, -4.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "chapel_cloister", "b": "transformer_closet", "at": Vector3(20.0, 0.0, -28.0), "w": 2.2, "h": 3.0, "convoy": false},

	# Zone 6: North Waterfront Arcade, Perron Stair & +4.4 m Chancery + Quiet-Copy Attic
	{"a": "musketeer_contract_office", "b": "perron_stair_north", "at": Vector3(-18.0, 0.0, -32.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "north_waterfront_arcade", "b": "perron_stair_north", "at": Vector3(-10.0, 0.0, -32.0), "w": 2.8, "h": 3.0, "convoy": false},
	{"a": "north_waterfront_arcade", "b": "transformer_closet", "at": Vector3(10.0, 0.0, -32.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "perron_stair_north", "b": "jettied_lake_gallery", "at": Vector3(-10.0, 4.4, -33.0), "w": 2.8, "h": 3.0, "convoy": false},
	{"a": "perron_stair_north", "b": "legate_crater_salon", "at": Vector3(-10.0, 4.4, -24.0), "w": 2.8, "h": 3.2, "convoy": false},
	{"a": "jettied_lake_gallery", "b": "legate_crater_salon", "at": Vector3(0.0, 4.4, -30.0), "w": 4.4, "h": 3.2, "convoy": false},
	{"a": "legate_crater_salon", "b": "quiet_copy_attic", "at": Vector3(10.0, 4.4, -22.0), "w": 1.8, "h": 2.7, "convoy": false},

	# Zone 7: Four-Sided Badgir Ancient-Radio & Heliograph Tower (0.0 / +4.4 / +11.0 / +22.0 m)
	{"a": "transformer_closet", "b": "badgir_wind_stair", "at": Vector3(22.0, 0.0, -32.0), "w": 2.2, "h": 3.0, "convoy": false},
	{"a": "jettied_lake_gallery", "b": "badgir_wind_stair", "at": Vector3(22.0, 4.4, -33.0), "w": 2.4, "h": 3.0, "convoy": false},
	{"a": "badgir_wind_stair", "b": "ancient_radio_room", "at": Vector3(30.0, 11.0, -30.0), "w": 2.2, "h": 3.0, "convoy": false},
	{"a": "badgir_wind_stair", "b": "heliograph_roof_deck", "at": Vector3(26.0, 22.0, -25.0), "w": 2.4, "h": 3.0, "convoy": false},

	# Zone 8: Subterranean Rare-Earth Assay & 0.5 t Diplomatic Pouch Strongroom (-3.6 m)
	{"a": "chapel_cloister", "b": "strongroom_stairwell", "at": Vector3(18.0, 0.0, -21.0), "w": 2.2, "h": 3.0, "convoy": false},
	{"a": "strongroom_stairwell", "b": "vault_guard_grate", "at": Vector3(10.0, -3.6, -21.0), "w": 2.0, "h": 2.5, "convoy": false},
	{"a": "vault_guard_grate", "b": "rare_earth_assay_vault", "at": Vector3(2.0, -3.6, -16.0), "w": 2.4, "h": 2.5, "convoy": false},
	{"a": "rare_earth_assay_vault", "b": "diplomatic_pouch_cage", "at": Vector3(-6.0, -3.6, -8.0), "w": 2.8, "h": 2.5, "convoy": false},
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


## Structural, 3D volume overlap, Erewhon D7 East bounds, Twins 3.5x3.2 m choke-gauge & reachability audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity & Erewhon District D7 East compound bounds (X in [-44, +44], Z in [-38, +38])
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
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.8:
			faults.append("degenerate room bounds: " + rid)
		if x0 < -44.0 or x1 > 44.0 or z0 < -38.0 or z1 > 38.0:
			faults.append("room outside Erewhon D7 East compound bounds: " + rid)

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

	# 3. Link validation & adjacency graphs (human & convoy / Twins choke-gauge)
	var adj := {}
	var adj_convoy := {}
	for rid: String in by_id:
		adj[rid] = []
		adj_convoy[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 1.35 or h < 2.25:
			faults.append("link too narrow/low: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)
		if bool(lk.get("convoy", false)):
			if w < 3.45 or h < 3.15:
				faults.append("convoy link below Twins 3.5x3.2 m gauge: %s <-> %s" % [a, b])
			(adj_convoy[a] as Array).append(b)
			(adj_convoy[b] as Array).append(a)

	# 4. Human reachability: all 32 rooms reachable from south_fondaco_gate
	var seen := {"south_fondaco_gate": true}
	var q: Array[String] = ["south_fondaco_gate"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from south_fondaco_gate: " + rid)

	# 5. Courier & Twins-gauge mech-parts reachability
	var seen_c := {"south_fondaco_gate": true}
	var qc: Array[String] = ["south_fondaco_gate"]
	while not qc.is_empty():
		var cur: String = qc.pop_front()
		for nxt: String in adj_convoy[cur]:
			if not seen_c.has(nxt):
				seen_c[nxt] = true
				qc.append(nxt)
	for want_c: String in ["courier_bay", "twins_gauge_arch", "catulus_service_bay", "actuator_rack_hall"]:
		if not seen_c.has(want_c):
			faults.append("convoy/choke-gauge route missing room: " + want_c)

	return faults
