extends RefCounted
## THE FAIRGROUND AT PHĒR — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The North-Shore Great Fair, Cacao-Press Yards & Strand of Swīṭ Siṭrīm" (godot/pher_fairground.tscn)
##
## Anchored 1:1 on Phēr's Lower Fair Square Oval (-8.0, +5.5, -158.0) on the north shore of Lake Erehwon:
##   - Precinct footprint: X in [-50, +50] (100 m E-W), Z in [-44, +48] (92 m N-S), well within 176 x 148 m envelope
##   - 8 zones, 32 rooms, 48 face-aligned zero-dead-end links across 6 vertical levels:
##       -1.40 m (Bonded Spirits Vault & Tally Cellar / Sluice Tunnel)
##       +0.80 m (Lake Erehwon Ferry Quays, Dragon-Boat Slip & Smuggler's Wet Cove)
##       +2.40 m (Customs Verification Arcade, Fair Warehouse & Two Horns Factor House horns.pher)
##       +5.20 m (Lower Fair Square Oval, Exhibition Ring, 32 Stalls, Roast-Pit Court, Cacao Yards, Oil-Licence Dynamo)
##       +5.80 m (North Valley Caravan Gate, Two Horns Livestock/Glyptodont Assay Yard & Thalaba Wagon Yard)
##       +6.80 m (Vice-Regal & Patrons' Tea-Box / High-Stakes Wager Pavilion overlooking Oval & Lake)
##       +9.20 m (Azure Dream Pilgrims' House, Indigo Tea Cloister & Grēṭ-Āil Panoramic Overlook Terrace)
##   - Section cut planes cleanly split at x = 0.0 (N-S long section) and z = 0.0 (E-W cross section)!

const ORDER: Array[String] = [
	"lake_quays",
	"customs_horns",
	"fair_oval",
	"cacao_yards",
	"oil_dynamo",
	"caravan_corral",
	"azure_cloister",
	"bonded_smuggler",
]

const ZONES := {
	"lake_quays": {
		"title": "Lake Erehwon Ferry Quays & Dragon-Boat Slip",
		"sub": "Wharf Timber Jib Crane · Xanadui Cargo Ferry · Ceremonial Dragon-Boat Slipway",
		"see": ["customs_horns", "fair_oval", "azure_cloister", "bonded_smuggler", "cacao_yards", "oil_dynamo"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.56, 0.66, 0.72),
		"fog_d": 0.0011,
	},
	"customs_horns": {
		"title": "Customs Arcade, Fair Warehouse & Two Horns Factor House",
		"sub": "horns.pher North-Shore X2 Factor · Silk & Spice Arcade · Patrons' Tea-Box Pavilion (+6.8 m)",
		"see": ["lake_quays", "fair_oval", "cacao_yards", "oil_dynamo", "azure_cloister", "bonded_smuggler"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.24,
		"fog": Color(0.30, 0.24, 0.16),
		"fog_d": 0.0020,
	},
	"fair_oval": {
		"title": "Lower Fair Square Oval & Grand Exhibition Arena",
		"sub": "32 Striped Fair Stalls (Vensḍē & Sa'arḍē) · Wayside Shrine · 115 Electric Lamps · Roast-Pit Court",
		"see": ["lake_quays", "customs_horns", "cacao_yards", "oil_dynamo", "caravan_corral", "azure_cloister"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.54, 0.62, 0.68),
		"fog_d": 0.0011,
	},
	"cacao_yards": {
		"title": "Twin Cacao Roasting & Hydraulic Pressing Houses",
		"sub": "110 t/yr North-Shore Cacao Works · Bronze Roasters · Twin Hydraulic Screw-Press Rigs",
		"see": ["fair_oval", "customs_horns", "caravan_corral", "azure_cloister"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.18,
		"fog": Color(0.32, 0.20, 0.12),
		"fog_d": 0.0024,
	},
	"oil_dynamo": {
		"title": "15% Sultan Oil-Licence Dynamo & Artisans' Backstage Yard",
		"sub": "12 t/yr Qiblai Fuel-Oil Flywheel · Copper Busbars · Main 115-Lamp Knife-Switch",
		"see": ["fair_oval", "customs_horns", "caravan_corral", "bonded_smuggler"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.16,
		"fog": Color(0.24, 0.22, 0.20),
		"fog_d": 0.0026,
	},
	"caravan_corral": {
		"title": "North Valley Caravan Gate & Livestock Assay Yards",
		"sub": "105 km Qol Siṭrīm Mountain Caravan Road · Glyptodont & Pack-Mule Corrals · Weigh-Bridge",
		"see": ["fair_oval", "cacao_yards", "oil_dynamo"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.95,
		"fog": Color(0.58, 0.62, 0.66),
		"fog_d": 0.0012,
	},
	"azure_cloister": {
		"title": "Azure Dream Pilgrims' House & Grēṭ-Āil Overlook Terrace",
		"sub": "Elevated +9.2 m Timber Cloister · Indigo Prayer Cloths · Contemplative Tea Hall",
		"see": ["lake_quays", "customs_horns", "fair_oval", "cacao_yards"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.92,
		"fog": Color(0.42, 0.60, 0.72),
		"fog_d": 0.0012,
	},
	"bonded_smuggler": {
		"title": "Customs Bonded Spirits Vault & Swīṭ Siṭrīm Smuggler's Cove",
		"sub": "Queue-3 Bonded Excise Undercroft (-1.4 m) · Fair-Master's Tally Cellar · Secret Cask-Chute Slip",
		"see": ["lake_quays", "customs_horns", "oil_dynamo"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.04,
		"fog": Color(0.08, 0.16, 0.14),
		"fog_d": 0.0036,
	},
}

## 32 non-overlapping architectural rooms across 8 zones & 6 vertical levels.
## Every entry: {id, zone, label, x0, x1, z0, z1, y, h}
const ROOMS: Array[Dictionary] = [
	# Zone I: lake_quays (4 rooms, y = +0.80 m)
	{"id": "ferry_quay_center", "zone": "lake_quays", "label": "Lake Erehwon Stone Ferry Quay & Jib Crane",
		"x0": -16.0, "x1": 16.0, "z0": 34.0, "z1": 48.0, "y": 0.80, "h": 16.0},
	{"id": "quay_entry_portico", "zone": "lake_quays", "label": "Harbour Ticket Gate & Customs Ascent Portico",
		"x0": -14.0, "x1": 14.0, "z0": 30.0, "z1": 34.0, "y": 0.80, "h": 5.40},
	{"id": "dragon_boathouse", "zone": "lake_quays", "label": "Ceremonial Xanadui Dragon-Boat Boathouse & Slip",
		"x0": 16.0, "x1": 34.0, "z0": 34.0, "z1": 48.0, "y": 0.80, "h": 6.40},
	{"id": "west_wharf_walk", "zone": "lake_quays", "label": "West Fish-Tally Wharf & Reed Strand",
		"x0": -30.0, "x1": -16.0, "z0": 34.0, "z1": 48.0, "y": 0.80, "h": 16.0},

	# Zone II: customs_horns (4 rooms: +2.40 m ground arcade/house/warehouse + +6.80 m Patrons' Tea-Box!)
	{"id": "customs_arcade", "zone": "customs_horns", "label": "Vaulted Customs Verification & Spice Arcade",
		"x0": -14.0, "x1": 14.0, "z0": 18.0, "z1": 30.0, "y": 2.40, "h": 3.80},
	{"id": "two_horns_house", "zone": "customs_horns", "label": "Two Horns Waterfront Factor House (horns.pher)",
		"x0": 14.0, "x1": 28.0, "z0": 18.0, "z1": 34.0, "y": 2.40, "h": 3.80},
	{"id": "fair_warehouse", "zone": "customs_horns", "label": "North-Shore Fair Bonded-Cargo Warehouse",
		"x0": -30.0, "x1": -20.0, "z0": 18.0, "z1": 30.0, "y": 2.40, "h": 3.80},
	{"id": "patron_tea_pavilion", "zone": "customs_horns", "label": "Vice-Regal & Patrons' Tea-Box Wager Pavilion (+6.8 m)",
		"x0": -14.0, "x1": 14.0, "z0": 18.0, "z1": 32.0, "y": 6.80, "h": 5.80},

	# Zone III: fair_oval (9 rooms: stairs + Grand Exhibition Arena + 32 Stalls + Roast-Pit Tavern!)
	{"id": "oval_ascent_stair", "zone": "fair_oval", "label": "Grand Customs-to-Fair Oval Ceremonial Stair",
		"x0": -8.0, "x1": 8.0, "z0": 12.0, "z1": 18.0, "y": 2.40, "h": 16.0},
	{"id": "patron_stair_west", "zone": "fair_oval", "label": "West Patrons' Tea-Box Ascent Stair",
		"x0": -14.0, "x1": -8.0, "z0": 12.0, "z1": 18.0, "y": 5.20, "h": 8.0},
	{"id": "patron_stair_east", "zone": "fair_oval", "label": "East Patrons' Tea-Box Ascent Stair",
		"x0": 8.0, "x1": 14.0, "z0": 12.0, "z1": 18.0, "y": 5.20, "h": 8.0},
	{"id": "exhibition_arena", "zone": "fair_oval", "label": "Grand Exhibition Show-Ring, Bleachers & Wayside Shrine",
		"x0": -16.0, "x1": 16.0, "z0": -14.0, "z1": 12.0, "y": 5.20, "h": 20.0},
	{"id": "bazaar_west_arcade", "zone": "fair_oval", "label": "West Silk & Spice Striped Bazaar Row (12 Stalls)",
		"x0": -28.0, "x1": -16.0, "z0": -14.0, "z1": 12.0, "y": 5.20, "h": 16.0},
	{"id": "bazaar_east_arcade", "zone": "fair_oval", "label": "East Cacao & Salt Striped Bazaar Row (12 Stalls)",
		"x0": 16.0, "x1": 28.0, "z0": -14.0, "z1": 12.0, "y": 5.20, "h": 16.0},
	{"id": "roast_tavern_court", "zone": "fair_oval", "label": "Fairground Roast-Pit Tavern & Tea Court",
		"x0": -30.0, "x1": -14.0, "z0": 12.0, "z1": 18.0, "y": 5.20, "h": 6.50},
	{"id": "east_terrace_stair", "zone": "fair_oval", "label": "Two Horns to East Bazaar Stone Terrace Stair",
		"x0": 14.0, "x1": 28.0, "z0": 12.0, "z1": 18.0, "y": 2.40, "h": 14.0},
	{"id": "fair_north_promenade", "zone": "fair_oval", "label": "North Fairground Bazaar Row (8 Stalls) & Caravan Apron",
		"x0": -28.0, "x1": 28.0, "z0": -22.0, "z1": -14.0, "y": 5.20, "h": 18.0},

	# Zone IV: cacao_yards (3 rooms, y = +5.20 m)
	{"id": "cacao_roast_hall", "zone": "cacao_yards", "label": "North Cacao Roasting & Winnowing House",
		"x0": 28.0, "x1": 50.0, "z0": -20.0, "z1": -2.0, "y": 5.20, "h": 8.40},
	{"id": "cacao_press_hall", "zone": "cacao_yards", "label": "South Hydraulic Cacao Pressing & Moulding Hall",
		"x0": 28.0, "x1": 50.0, "z0": -2.0, "z1": 16.0, "y": 5.20, "h": 8.40},
	{"id": "cacao_husk_alley", "zone": "cacao_yards", "label": "Cacao-Butter Flume & Husk-Furnace Gallery",
		"x0": 28.0, "x1": 38.0, "z0": 16.0, "z1": 26.0, "y": 5.20, "h": 3.40},

	# Zone V: oil_dynamo (3 rooms, y = +5.20 m)
	{"id": "dynamo_engine_hall", "zone": "oil_dynamo", "label": "15% Sultan Oil-Licence Dynamo & Switchboard Hall",
		"x0": -50.0, "x1": -28.0, "z0": -14.0, "z1": 12.0, "y": 5.20, "h": 7.60},
	{"id": "oil_tank_yard", "zone": "oil_dynamo", "label": "Qiblai Fuel-Oil Cistern & Drum Yard",
		"x0": -50.0, "x1": -28.0, "z0": -22.0, "z1": -14.0, "y": 5.20, "h": 6.40},
	{"id": "artisans_backstage_yard", "zone": "oil_dynamo", "label": "Artisans', Lamp-Tenders' & Acrobats' Backstage Yard",
		"x0": -50.0, "x1": -30.0, "z0": 12.0, "z1": 20.0, "y": 5.20, "h": 7.20},

	# Zone VI: caravan_corral (3 rooms, y = +5.80 m)
	{"id": "caravan_gate_court", "zone": "caravan_corral", "label": "North Valley Caravan Gate & Weigh-Bridge Court",
		"x0": -16.0, "x1": 16.0, "z0": -44.0, "z1": -22.0, "y": 5.80, "h": 18.0},
	{"id": "livestock_assay_yard", "zone": "caravan_corral", "label": "Two Horns Livestock, Glyptodont & Pack-Mule Assay Yard",
		"x0": -36.0, "x1": -16.0, "z0": -44.0, "z1": -22.0, "y": 5.80, "h": 14.0},
	{"id": "thalaba_wagon_yard", "zone": "caravan_corral", "label": "Thalaba & Dalab Sulfur-Wagon Unloading Yard",
		"x0": 16.0, "x1": 36.0, "z0": -44.0, "z1": -22.0, "y": 5.80, "h": 14.0},

	# Zone VII: azure_cloister (4 rooms, y = +9.20 m + twin approach stairs!)
	{"id": "azure_ascent_stair", "zone": "azure_cloister", "label": "East Pilgrims' Switchback Cloister Stair",
		"x0": 38.0, "x1": 46.0, "z0": 16.0, "z1": 26.0, "y": 5.20, "h": 9.60},
	{"id": "cloister_bridge_stair", "zone": "azure_cloister", "label": "Patrons'-to-Cloister Sky-Bridge Stair",
		"x0": 14.0, "x1": 18.0, "z0": 18.0, "z1": 32.0, "y": 6.80, "h": 8.60},
	{"id": "azure_overlook_terrace", "zone": "azure_cloister", "label": "Azure Dream Pilgrims' Timber Cloister & Grēṭ-Āil Overlook",
		"x0": 18.0, "x1": 34.0, "z0": 18.0, "z1": 34.0, "y": 9.20, "h": 6.20},
	{"id": "azure_meditation_hall", "zone": "azure_cloister", "label": "Cerulean Pilgrim Tea & Meditation Hall",
		"x0": 34.0, "x1": 46.0, "z0": 26.0, "z1": 34.0, "y": 9.20, "h": 5.80},

	# Zone VIII: bonded_smuggler (5 rooms: -1.40 m Bonded Vault + Sluice Tunnel -> +0.80 m Smuggler's Wet Cove!)
	{"id": "cellar_descent_stair", "zone": "bonded_smuggler", "label": "Customs Cellar Basalt Descent Stairwell",
		"x0": -20.0, "x1": -14.0, "z0": 18.0, "z1": 30.0, "y": -1.40, "h": 7.60},
	{"id": "bonded_vault", "zone": "bonded_smuggler", "label": "Customs Bonded Spirits Vault (pher:venue:bonded) & Tally Cellar",
		"x0": -14.0, "x1": 14.0, "z0": 18.0, "z1": 30.0, "y": -1.40, "h": 3.20},
	{"id": "smuggler_sluice_tunnel", "zone": "bonded_smuggler", "label": "Greased-Timber Cask-Chute & Seawall Sluice Tunnel",
		"x0": -30.0, "x1": -20.0, "z0": 18.0, "z1": 30.0, "y": -1.40, "h": 3.20},
	{"id": "smuggler_cove", "zone": "bonded_smuggler", "label": "Swīṭ Siṭrīm Reed-Screened Smuggler's Boathouse (pher:venue:smuggler)",
		"x0": -46.0, "x1": -30.0, "z0": 24.0, "z1": 44.0, "y": 0.80, "h": 5.20},
	{"id": "west_seawall_stair", "zone": "bonded_smuggler", "label": "West Seawall Backstage Basalt Stair",
		"x0": -46.0, "x1": -30.0, "z0": 20.0, "z1": 24.0, "y": 0.80, "h": 10.0},
]

## 48 face-aligned zero-dead-end links uniting all 35 rooms across 8 zones & 6 vertical levels!
const LINKS: Array[Dictionary] = [
	# Zone I: Lake Erehwon Ferry Quays, Portico, Dragon-Boat Slip & West Fish Wharf
	{"a": "ferry_quay_center", "b": "quay_entry_portico", "at": Vector3(0.0, 0.80, 34.0), "w": 6.4, "h": 4.2},
	{"a": "ferry_quay_center", "b": "dragon_boathouse", "at": Vector3(16.0, 0.80, 41.0), "w": 6.0, "h": 5.0},
	{"a": "ferry_quay_center", "b": "west_wharf_walk", "at": Vector3(-16.0, 0.80, 41.0), "w": 6.0, "h": 6.0},
	{"a": "quay_entry_portico", "b": "customs_arcade", "at": Vector3(0.0, 2.40, 30.0), "w": 5.6, "h": 3.4},
	{"a": "dragon_boathouse", "b": "two_horns_house", "at": Vector3(22.0, 2.40, 34.0), "w": 3.2, "h": 3.2},

	# Zone II: Customs Verification Arcade, Two Horns House, Fair Warehouse & Upper Patrons' Tea-Box
	{"a": "customs_arcade", "b": "two_horns_house", "at": Vector3(14.0, 2.40, 24.0), "w": 3.2, "h": 3.2},
	{"a": "customs_arcade", "b": "cellar_descent_stair", "at": Vector3(-14.0, 2.40, 24.0), "w": 2.4, "h": 3.0},
	{"a": "cellar_descent_stair", "b": "fair_warehouse", "at": Vector3(-20.0, 2.40, 24.0), "w": 2.6, "h": 3.0},
	{"a": "customs_arcade", "b": "oval_ascent_stair", "at": Vector3(0.0, 2.40, 18.0), "w": 6.4, "h": 3.4},
	{"a": "two_horns_house", "b": "east_terrace_stair", "at": Vector3(21.0, 2.40, 18.0), "w": 3.6, "h": 3.2},

	# Zone III: Fair Oval Stairs, Patrons' Tea-Box, Exhibition Arena, 32 Stalls & Roast-Pit Tavern
	{"a": "oval_ascent_stair", "b": "exhibition_arena", "at": Vector3(0.0, 5.20, 12.0), "w": 8.0, "h": 8.0},
	{"a": "exhibition_arena", "b": "patron_stair_west", "at": Vector3(-11.0, 5.20, 12.0), "w": 4.2, "h": 5.0},
	{"a": "patron_stair_west", "b": "patron_tea_pavilion", "at": Vector3(-11.0, 6.80, 18.0), "w": 3.4, "h": 3.6},
	{"a": "exhibition_arena", "b": "patron_stair_east", "at": Vector3(11.0, 5.20, 12.0), "w": 4.2, "h": 5.0},
	{"a": "patron_stair_east", "b": "patron_tea_pavilion", "at": Vector3(11.0, 6.80, 18.0), "w": 3.4, "h": 3.6},
	{"a": "exhibition_arena", "b": "bazaar_west_arcade", "at": Vector3(-16.0, 5.20, 0.0), "w": 8.0, "h": 8.0},
	{"a": "exhibition_arena", "b": "bazaar_east_arcade", "at": Vector3(16.0, 5.20, 0.0), "w": 8.0, "h": 8.0},
	{"a": "exhibition_arena", "b": "fair_north_promenade", "at": Vector3(0.0, 5.20, -14.0), "w": 12.0, "h": 8.0},
	{"a": "bazaar_west_arcade", "b": "fair_north_promenade", "at": Vector3(-22.0, 5.20, -14.0), "w": 6.0, "h": 8.0},
	{"a": "bazaar_east_arcade", "b": "fair_north_promenade", "at": Vector3(22.0, 5.20, -14.0), "w": 6.0, "h": 8.0},
	{"a": "bazaar_west_arcade", "b": "roast_tavern_court", "at": Vector3(-22.0, 5.20, 12.0), "w": 6.0, "h": 4.6},
	{"a": "patron_stair_west", "b": "roast_tavern_court", "at": Vector3(-14.0, 5.20, 14.5), "w": 3.2, "h": 4.2},
	{"a": "bazaar_east_arcade", "b": "east_terrace_stair", "at": Vector3(21.0, 5.20, 12.0), "w": 6.0, "h": 6.0},

	# Zone IV: Twin Cacao Roasting & Hydraulic Pressing Houses
	{"a": "bazaar_east_arcade", "b": "cacao_press_hall", "at": Vector3(28.0, 5.20, 5.0), "w": 4.0, "h": 3.8},
	{"a": "bazaar_east_arcade", "b": "cacao_roast_hall", "at": Vector3(28.0, 5.20, -8.0), "w": 3.6, "h": 3.8},
	{"a": "fair_north_promenade", "b": "cacao_roast_hall", "at": Vector3(28.0, 5.20, -17.0), "w": 3.2, "h": 3.6},
	{"a": "cacao_roast_hall", "b": "cacao_press_hall", "at": Vector3(39.0, 5.20, -2.0), "w": 4.4, "h": 4.2},
	{"a": "cacao_press_hall", "b": "cacao_husk_alley", "at": Vector3(33.0, 5.20, 16.0), "w": 3.2, "h": 3.0},

	# Zone V: 15% Oil-Licence Dynamo Hall, Fuel Yard & Artisans' Backstage Yard
	{"a": "bazaar_west_arcade", "b": "dynamo_engine_hall", "at": Vector3(-28.0, 5.20, 0.0), "w": 4.0, "h": 3.8},
	{"a": "fair_north_promenade", "b": "oil_tank_yard", "at": Vector3(-28.0, 5.20, -18.0), "w": 3.6, "h": 4.0},
	{"a": "dynamo_engine_hall", "b": "oil_tank_yard", "at": Vector3(-39.0, 5.20, -14.0), "w": 3.4, "h": 3.6},
	{"a": "dynamo_engine_hall", "b": "artisans_backstage_yard", "at": Vector3(-39.0, 5.20, 12.0), "w": 3.6, "h": 3.8},
	{"a": "roast_tavern_court", "b": "artisans_backstage_yard", "at": Vector3(-30.0, 5.20, 15.0), "w": 3.6, "h": 4.0},

	# Zone VI: North Valley Caravan Gate, Two Horns Livestock Assay Yard & Thalaba Wagon Yard
	{"a": "fair_north_promenade", "b": "caravan_gate_court", "at": Vector3(0.0, 5.80, -22.0), "w": 10.0, "h": 8.0},
	{"a": "fair_north_promenade", "b": "livestock_assay_yard", "at": Vector3(-22.0, 5.80, -22.0), "w": 6.0, "h": 6.0},
	{"a": "fair_north_promenade", "b": "thalaba_wagon_yard", "at": Vector3(22.0, 5.80, -22.0), "w": 6.0, "h": 6.0},
	{"a": "caravan_gate_court", "b": "livestock_assay_yard", "at": Vector3(-16.0, 5.80, -32.0), "w": 6.0, "h": 6.0},
	{"a": "caravan_gate_court", "b": "thalaba_wagon_yard", "at": Vector3(16.0, 5.80, -32.0), "w": 6.0, "h": 6.0},
	{"a": "oil_tank_yard", "b": "livestock_assay_yard", "at": Vector3(-32.0, 5.80, -22.0), "w": 3.2, "h": 4.0},

	# Zone VII: Azure Dream Pilgrims' Cloister & Meditation Hall (+9.20 m)
	{"a": "cacao_husk_alley", "b": "azure_ascent_stair", "at": Vector3(38.0, 5.20, 21.0), "w": 2.6, "h": 3.0},
	{"a": "azure_ascent_stair", "b": "azure_meditation_hall", "at": Vector3(42.0, 9.20, 26.0), "w": 2.6, "h": 3.2},
	{"a": "azure_meditation_hall", "b": "azure_overlook_terrace", "at": Vector3(34.0, 9.20, 30.0), "w": 4.0, "h": 3.8},
	{"a": "patron_tea_pavilion", "b": "cloister_bridge_stair", "at": Vector3(14.0, 6.80, 25.0), "w": 2.8, "h": 3.4},
	{"a": "cloister_bridge_stair", "b": "azure_overlook_terrace", "at": Vector3(18.0, 9.20, 25.0), "w": 2.8, "h": 3.8},

	# Zone VIII: Bonded Spirits Vault (-1.40 m), Sluice Tunnel & Swīṭ Siṭrīm Smuggler's Cove (+0.80 m)
	{"a": "cellar_descent_stair", "b": "bonded_vault", "at": Vector3(-14.0, -1.40, 24.0), "w": 2.4, "h": 2.6},
	{"a": "cellar_descent_stair", "b": "smuggler_sluice_tunnel", "at": Vector3(-20.0, -1.40, 24.0), "w": 2.4, "h": 2.6},
	{"a": "smuggler_sluice_tunnel", "b": "smuggler_cove", "at": Vector3(-30.0, 0.80, 27.0), "w": 2.6, "h": 2.8},
	{"a": "smuggler_cove", "b": "west_wharf_walk", "at": Vector3(-30.0, 0.80, 39.0), "w": 3.2, "h": 3.4},
	{"a": "smuggler_cove", "b": "west_seawall_stair", "at": Vector3(-38.0, 0.80, 24.0), "w": 2.6, "h": 3.2},
	{"a": "west_seawall_stair", "b": "artisans_backstage_yard", "at": Vector3(-38.0, 5.20, 20.0), "w": 2.6, "h": 3.4},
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


## Structural, 3D overlap, precinct-bound, reachability, and slab-clearance audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity & Lower Fair Square envelope bounds (within 176 x 148 m)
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
		if x0 < -52.0 or x1 > 52.0 or z0 < -46.0 or z1 > 50.0:
			faults.append("room outside Pher Fairground bounds: " + rid)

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

	# 4. Full reachability from ferry_quay_center
	var seen := {"ferry_quay_center": true}
	var q: Array[String] = ["ferry_quay_center"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from ferry_quay_center: " + rid)

	# 5. Structural vertical slab clearance verification (all stacked storeys >= 0.50 m!)
	var bv: Dictionary = by_id.get("bonded_vault", {})
	var ca: Dictionary = by_id.get("customs_arcade", {})
	var pp: Dictionary = by_id.get("patron_tea_pavilion", {})
	if not bv.is_empty() and not ca.is_empty():
		var slab1 := float(ca["y"]) - (float(bv["y"]) + float(bv["h"]))
		if slab1 < 0.50:
			faults.append("thin slab customs_arcade over bonded_vault: %.2f m" % slab1)
	if not ca.is_empty() and not pp.is_empty():
		var slab2 := float(pp["y"]) - (float(ca["y"]) + float(ca["h"]))
		if slab2 < 0.50:
			faults.append("thin slab patron_tea_pavilion over customs_arcade: %.2f m" % slab2)

	return faults
