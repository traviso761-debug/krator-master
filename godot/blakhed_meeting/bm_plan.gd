extends RefCounted
## BLAKHED MEETING GROUNDS — ARCHITECTURAL PLAN AS DATA (2027-01-02).
## "The Sixteen Truce Monoliths, the Peace Stone, the Double Meeting Hall & the Fairfell"
## (`godot/blakhed_meeting_grounds.tscn`)
##
## West Rift Rim's largest Fellgang civic precinct (sblakhed001, wr.blakhed, Scale Model 5.1
## px (441.0, 1400.0), elev +3,653 m, 1.01 atm, Dsb +3 C, Autumn Fair Day 262, 09:36 sun).
## 8 zones, 31 non-overlapping rooms, 44 face-aligned links across 7 vertical levels:
##   -3.2 m (Earth-Bermed Dugout Ice-House Pit — ZERO flame, cold-blue lanternlobelia glow!)
##    0.0 m (Marketplace Truce Sanctuary, Double Hall Floor, Market Hall, Head's Parlor, Halting House)
##   +0.6 m (Fairfell Cob-Trotting Oval, Winterings Vardo Wagon Edge & Livestock Pens)
##   +1.8 m (Corbeled Slate Dome Cairn Hall of Dead-Tallies & Rim Overlook)
##   +2.4 m (Fairfell Judges' Stand Dais overlooking the Cob-Trotting Oval)
##   +3.6 m (Town Head's Upper Lookout Porch commanding the Truce Square)
##   +4.2 m (Double Meeting Hall Upper Cable-Tension & Drum Gallery)

const ORDER: Array[String] = [
	"bm_truce_square",
	"bm_double_hall",
	"bm_market_hall",
	"bm_heads_house",
	"bm_icehouse",
	"bm_halting",
	"bm_cairn_hall",
	"bm_fairfell",
]

const ZONES := {
	"bm_truce_square": {
		"title": "Marketplace Truce Sanctuary & Peace Ring (0.0 m)",
		"sub": "Sixteen Cable-Bound Truce Monoliths · Peace Stone · Perpetual Hearth · Bronze Truce Bell",
		"see": ["bm_double_hall", "bm_market_hall", "bm_heads_house", "bm_icehouse", "bm_halting", "bm_cairn_hall"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.54, 0.62, 0.72),
		"fog_d": 0.0010,
	},
	"bm_double_hall": {
		"title": "The Double Meeting Hall (0.0 / +4.2 m)",
		"sub": "Four Sunken Peat Hearths · West 72-Peg Fowlers' Rope Wall · East 48-Slat Ice-Cutters' Tally Wall",
		"see": ["bm_truce_square", "bm_halting"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.06,
		"fog": Color(0.28, 0.14, 0.08),
		"fog_d": 0.0022,
	},
	"bm_market_hall": {
		"title": "Market Weigh-Hall, Ropewalk & Salvage-Smithy (0.0 m)",
		"sub": "Hung Iron Weigh-Beam · Salt/Cheese/Grain Counters · Ropewalk Twister-Jack · Mine-Rail Anvil",
		"see": ["bm_truce_square", "bm_cairn_hall"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.18,
		"fog": Color(0.26, 0.22, 0.18),
		"fog_d": 0.0018,
	},
	"bm_heads_house": {
		"title": "Town Head's House & Peace-Accord Archive (0.0 / +3.6 m)",
		"sub": "Hearth Parlor · 10% Blaktol Tally Room · Deeds Wall · Upper Lookout Porch",
		"see": ["bm_truce_square"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.14,
		"fog": Color(0.24, 0.18, 0.14),
		"fog_d": 0.0020,
	},
	"bm_icehouse": {
		"title": "Earth-Bermed Dugout Ice-House (-3.2 m)",
		"sub": "Zero Flame · Cold-Blue Lanternlobelia Lamps · Sawdust-Packed Pond Ice & Ice-Sawing Block",
		"see": ["bm_truce_square", "bm_halting", "bm_cairn_hall"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.07, 0.16, 0.26),
		"fog_d": 0.0032,
	},
	"bm_halting": {
		"title": "Halting House, Traveller Coppersmith & Kradz Corner (0.0 m)",
		"sub": "Strangers' Common Hearth · Bunk Alcoves · Coppersmith Anvil · Kradz Vent-Tripod Alcove",
		"see": ["bm_truce_square", "bm_icehouse", "bm_fairfell", "bm_double_hall"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.12,
		"fog": Color(0.24, 0.16, 0.12),
		"fog_d": 0.0020,
	},
	"bm_cairn_hall": {
		"title": "The Cairn Hall of Dead-Tallies (+1.8 m)",
		"sub": "Corbeled Slate Dome · Zenith Oculus · Notched Ancestor Tablets · Tablet #19 & Wildcat's Feather",
		"see": ["bm_truce_square", "bm_market_hall", "bm_icehouse", "bm_fairfell"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.12,
		"fog": Color(0.14, 0.17, 0.22),
		"fog_d": 0.0022,
	},
	"bm_fairfell": {
		"title": "Fairfell Judges' Terrace, Cob Ring & Winterings Edge (+0.6 / +2.4 m)",
		"sub": "Hurdle-Ringed Cob-Trotting Oval · Judges' Stand · Winterings Vardo Wagons · Livestock Pens",
		"see": ["bm_halting", "bm_cairn_hall", "bm_icehouse"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.95,
		"fog": Color(0.54, 0.62, 0.72),
		"fog_d": 0.0010,
	},
}

## 31 non-overlapping architectural rooms across 8 zones & 7 vertical elevations (-3.2 m .. +4.2 m).
## Every entry: {id, zone, label, x0, x1, z0, z1, y, h}
const ROOMS: Array[Dictionary] = [
	# Zone 1: bm_truce_square (5 rooms, X[-44..+44], Z[-36..+36], y = 0.0 m)
	{"id": "truce_north_threshold", "zone": "bm_truce_square", "label": "North Cardinal Truce Threshold & Monoliths #1-#4",
		"x0": -16.0, "x1": 16.0, "z0": -36.0, "z1": -22.0, "y": 0.0, "h": 14.0},
	{"id": "truce_peace_ring", "zone": "bm_truce_square", "label": "Peace Ring, Cable-Bound Peace Stone, Perpetual Hearth & Truce Bell",
		"x0": -16.0, "x1": 16.0, "z0": -22.0, "z1": 22.0, "y": 0.0, "h": 14.0},
	{"id": "truce_south_threshold", "zone": "bm_truce_square", "label": "South Cardinal Truce Threshold & Monoliths #9-#12",
		"x0": -16.0, "x1": 16.0, "z0": 22.0, "z1": 36.0, "y": 0.0, "h": 14.0},
	{"id": "truce_west_market", "zone": "bm_truce_square", "label": "West Autumn Fair Terrace, 4 Booths & Monoliths #13-#16",
		"x0": -44.0, "x1": -16.0, "z0": -36.0, "z1": 36.0, "y": 0.0, "h": 14.0},
	{"id": "truce_east_market", "zone": "bm_truce_square", "label": "East Autumn Fair Terrace, 4 Booths & Monoliths #5-#8",
		"x0": 16.0, "x1": 44.0, "z0": -36.0, "z1": 36.0, "y": 0.0, "h": 14.0},

	# Zone 2: bm_double_hall (5 rooms, X[-78..-44], Z[-22..+22], y = 0.0 / +4.2 m)
	{"id": "dh_vestibule", "zone": "bm_double_hall", "label": "Double Hall Twin-Plate-Door Vestibule",
		"x0": -50.0, "x1": -44.0, "z0": -16.0, "z1": 16.0, "y": 0.0, "h": 3.7},
	{"id": "dh_fowlers_west", "zone": "bm_double_hall", "label": "West Fowlers' 72-Peg Rope Wall & Empty Peg #19",
		"x0": -74.0, "x1": -65.0, "z0": -16.0, "z1": 16.0, "y": 0.0, "h": 7.4},
	{"id": "dh_hearth_floor", "zone": "bm_double_hall", "label": "Central 4-Hearth Trench, Bigun's Seat & Chained Rulebook",
		"x0": -65.0, "x1": -56.0, "z0": -16.0, "z1": 16.0, "y": 0.0, "h": 7.4},
	{"id": "dh_icecutters_east", "zone": "bm_double_hall", "label": "East Ice-Cutters' 48-Slat Tally Wall & Gallery Ascent Stair",
		"x0": -56.0, "x1": -50.0, "z0": -16.0, "z1": 16.0, "y": 0.0, "h": 7.4},
	{"id": "dh_cable_gallery", "zone": "bm_double_hall", "label": "Upper Cable-Tension & War-Drum Gallery (+4.2 m)",
		"x0": -50.0, "x1": -44.0, "z0": -16.0, "z1": 16.0, "y": 4.2, "h": 3.2},

	# Zone 3: bm_market_hall (3 rooms, X[+44..+82], Z[-28..+22], y = 0.0 m)
	{"id": "mh_weigh_floor", "zone": "bm_market_hall", "label": "Market Weigh-Hall Floor, Iron Weigh-Beam & 4 Trade Counters",
		"x0": 44.0, "x1": 64.0, "z0": -12.0, "z1": 18.0, "y": 0.0, "h": 6.2},
	{"id": "mh_ropewalk", "zone": "bm_market_hall", "label": "Ropewalk Twister-Jack Track & Peg #19 Severed Rope Bench",
		"x0": 64.0, "x1": 82.0, "z0": -22.0, "z1": 18.0, "y": 0.0, "h": 5.4},
	{"id": "mh_salvage_smithy", "zone": "bm_market_hall", "label": "Salvage-Smithy Mine-Rail Anvil & Charcoal Forge",
		"x0": 44.0, "x1": 64.0, "z0": -28.0, "z1": -12.0, "y": 0.0, "h": 5.4},

	# Zone 4: bm_heads_house (4 rooms, X[-28..+28], Z[-68..-36], y = 0.0 / +3.6 m)
	{"id": "hh_hearth_parlor", "zone": "bm_heads_house", "label": "Town Head's Hearth Parlor & Horn-Helmet Rack",
		"x0": -14.0, "x1": 14.0, "z0": -52.0, "z1": -36.0, "y": 0.0, "h": 3.1},
	{"id": "hh_accord_archive", "zone": "bm_heads_house", "label": "Peace-Accord 10% Blaktol Tally Room & Deeds Wall",
		"x0": -14.0, "x1": 14.0, "z0": -68.0, "z1": -52.0, "y": 0.0, "h": 4.4},
	{"id": "hh_stair_granary", "zone": "bm_heads_house", "label": "Town Granary & Upper Porch Timber Ascent Stair",
		"x0": 14.0, "x1": 28.0, "z0": -56.0, "z1": -36.0, "y": 0.0, "h": 6.8},
	{"id": "hh_lookout_porch", "zone": "bm_heads_house", "label": "Head's House Upper Lookout Porch (+3.6 m)",
		"x0": -14.0, "x1": 14.0, "z0": -52.0, "z1": -36.0, "y": 3.6, "h": 3.4},

	# Zone 5: bm_icehouse (3 rooms, X[-18..+18], Z[+36..+64], y = -3.2 / 0.0 m — ZERO FLAME!)
	{"id": "ih_loading_bay", "zone": "bm_icehouse", "label": "Nulab Ice-Sledge Loading Bay & Frost Portal (0.0 m)",
		"x0": -18.0, "x1": 18.0, "z0": 36.0, "z1": 44.0, "y": 0.0, "h": 4.2},
	{"id": "ih_frost_airlock", "zone": "bm_icehouse", "label": "Double-Door Frost Airlock & Sawdust Descent Ramp",
		"x0": -8.0, "x1": 8.0, "z0": 44.0, "z1": 50.0, "y": -3.2, "h": 6.8},
	{"id": "ih_blue_ice_pit", "zone": "bm_icehouse", "label": "Sawdust-Packed Blue-Ice Vault & Ice-Sawing Block (-3.2 m)",
		"x0": -16.0, "x1": 16.0, "z0": 50.0, "z1": 64.0, "y": -3.2, "h": 4.2},

	# Zone 6: bm_halting (4 rooms, X[-68..-18], Z[+36..+68], y = 0.0 m)
	{"id": "ht_common_hearth", "zone": "bm_halting", "label": "Strangers' Common Hearth & Broth Cauldron",
		"x0": -46.0, "x1": -18.0, "z0": 36.0, "z1": 52.0, "y": 0.0, "h": 4.4},
	{"id": "ht_bunk_alcoves", "zone": "bm_halting", "label": "Halting House Bunk Alcoves & Fairfell Passage",
		"x0": -46.0, "x1": -18.0, "z0": 52.0, "z1": 68.0, "y": 0.0, "h": 4.4},
	{"id": "ht_coppersmith_shed", "zone": "bm_halting", "label": "Traveller Coppersmith Anvil Shed & Cant Tally",
		"x0": -68.0, "x1": -46.0, "z0": 36.0, "z1": 52.0, "y": 0.0, "h": 4.4},
	{"id": "ht_kradz_alcove", "zone": "bm_halting", "label": "Kradz Cavers' Vent-Tripod Cartography Alcove",
		"x0": -68.0, "x1": -46.0, "z0": 52.0, "z1": 68.0, "y": 0.0, "h": 4.4},

	# Zone 7: bm_cairn_hall (3 rooms, X[+18..+64], Z[+36..+68], y = 0.0 / +1.8 m)
	{"id": "ch_slate_vestibule", "zone": "bm_cairn_hall", "label": "Stepped Slate Terrace & Silent Cairn Vestibule",
		"x0": 18.0, "x1": 32.0, "z0": 36.0, "z1": 58.0, "y": 0.0, "h": 6.4},
	{"id": "ch_dead_tally_vault", "zone": "bm_cairn_hall", "label": "Corbeled Slate Dome Vault of Dead-Tallies & Tablet #19 (+1.8 m)",
		"x0": 32.0, "x1": 52.0, "z0": 38.0, "z1": 58.0, "y": 1.8, "h": 6.0},
	{"id": "ch_rim_overlook", "zone": "bm_cairn_hall", "label": "Cairn Hall Rim Overlook Porch & Fairfell Steps (+1.8 -> +0.6 m)",
		"x0": 52.0, "x1": 64.0, "z0": 38.0, "z1": 68.0, "y": 0.6, "h": 7.2},

	# Zone 8: bm_fairfell (4 rooms, X[-76..+76], Z[+68..+116], y = +0.6 / +2.4 m)
	{"id": "ff_judges_stand", "zone": "bm_fairfell", "label": "Fairfell Judges' Stand (+2.4 m), Cairn & Apron",
		"x0": -36.0, "x1": 36.0, "z0": 68.0, "z1": 78.0, "y": 0.6, "h": 7.4},
	{"id": "ff_cob_oval", "zone": "bm_fairfell", "label": "Hurdle-Ringed Cob-Trotting & Muster Oval (+0.6 m)",
		"x0": -36.0, "x1": 36.0, "z0": 78.0, "z1": 116.0, "y": 0.6, "h": 14.0},
	{"id": "ff_winterings_west", "zone": "bm_fairfell", "label": "Winterings Traveller Vardo Wagon Edge & Bender Tents (+0.6 m)",
		"x0": -76.0, "x1": -36.0, "z0": 68.0, "z1": 116.0, "y": 0.6, "h": 14.0},
	{"id": "ff_livestock_pens", "zone": "bm_fairfell", "label": "Fairfell Livestock Pens (Cobs, Rim Herds & Pack-Lizards) (+0.6 m)",
		"x0": 36.0, "x1": 76.0, "z0": 68.0, "z1": 116.0, "y": 0.6, "h": 14.0},
]

## 44 face-aligned links uniting all 31 rooms across 8 zones & 7 vertical elevations!
const LINKS: Array[Dictionary] = [
	# Zone 1: Truce Square internal web
	{"a": "truce_north_threshold", "b": "truce_peace_ring",      "at": Vector3(  0.0, 0.0, -22.0), "w": 9.2, "h": 6.0},
	{"a": "truce_peace_ring",      "b": "truce_south_threshold", "at": Vector3(  0.0, 0.0,  22.0), "w": 9.2, "h": 6.0},
	{"a": "truce_west_market",     "b": "truce_north_threshold", "at": Vector3(-16.0, 0.0, -28.0), "w": 6.0, "h": 6.0},
	{"a": "truce_west_market",     "b": "truce_peace_ring",      "at": Vector3(-16.0, 0.0,   0.0), "w": 9.2, "h": 6.0},
	{"a": "truce_west_market",     "b": "truce_south_threshold", "at": Vector3(-16.0, 0.0,  28.0), "w": 6.0, "h": 6.0},
	{"a": "truce_east_market",     "b": "truce_north_threshold", "at": Vector3( 16.0, 0.0, -28.0), "w": 6.0, "h": 6.0},
	{"a": "truce_east_market",     "b": "truce_peace_ring",      "at": Vector3( 16.0, 0.0,   0.0), "w": 9.2, "h": 6.0},
	{"a": "truce_east_market",     "b": "truce_south_threshold", "at": Vector3( 16.0, 0.0,  28.0), "w": 6.0, "h": 6.0},

	# Zone 1 <-> Zone 2 (Double Meeting Hall)
	{"a": "truce_west_market",     "b": "dh_vestibule",          "at": Vector3(-44.0, 0.0,   0.0), "w": 4.8, "h": 2.8},
	{"a": "dh_vestibule",          "b": "dh_icecutters_east",    "at": Vector3(-50.0, 0.0,   0.0), "w": 4.8, "h": 2.8},
	{"a": "dh_icecutters_east",    "b": "dh_hearth_floor",       "at": Vector3(-56.0, 0.0,   0.0), "w": 16.0, "h": 6.0},
	{"a": "dh_hearth_floor",       "b": "dh_fowlers_west",       "at": Vector3(-65.0, 0.0,   0.0), "w": 16.0, "h": 6.0},
	{"a": "dh_icecutters_east",    "b": "dh_cable_gallery",      "at": Vector3(-50.0, 4.2,  12.0), "w": 2.4, "h": 2.8},

	# Zone 1 <-> Zone 3 (Market Weigh-Hall, Ropewalk & Salvage-Smithy)
	{"a": "truce_east_market",     "b": "mh_weigh_floor",        "at": Vector3( 44.0, 0.0,   0.0), "w": 5.2, "h": 3.4},
	{"a": "truce_east_market",     "b": "mh_salvage_smithy",     "at": Vector3( 44.0, 0.0, -20.0), "w": 3.6, "h": 3.2},
	{"a": "mh_weigh_floor",        "b": "mh_salvage_smithy",     "at": Vector3( 54.0, 0.0, -12.0), "w": 3.6, "h": 3.2},
	{"a": "mh_weigh_floor",        "b": "mh_ropewalk",           "at": Vector3( 64.0, 0.0,   0.0), "w": 4.2, "h": 3.4},
	{"a": "mh_salvage_smithy",     "b": "mh_ropewalk",           "at": Vector3( 64.0, 0.0, -17.0), "w": 3.0, "h": 3.0},

	# Zone 1 <-> Zone 4 (Head's House & Archive)
	{"a": "truce_north_threshold", "b": "hh_hearth_parlor",      "at": Vector3(  0.0, 0.0, -36.0), "w": 3.6, "h": 2.8},
	{"a": "truce_east_market",     "b": "hh_stair_granary",      "at": Vector3( 21.0, 0.0, -36.0), "w": 3.2, "h": 3.0},
	{"a": "hh_hearth_parlor",      "b": "hh_accord_archive",     "at": Vector3(  0.0, 0.0, -52.0), "w": 3.2, "h": 2.8},
	{"a": "hh_hearth_parlor",      "b": "hh_stair_granary",      "at": Vector3( 14.0, 0.0, -44.0), "w": 2.8, "h": 2.8},
	{"a": "hh_stair_granary",      "b": "hh_lookout_porch",      "at": Vector3( 14.0, 3.6, -44.0), "w": 2.4, "h": 2.8},

	# Zone 1 <-> Zone 5 (Earth-Bermed Dugout Ice-House -3.2 m)
	{"a": "truce_south_threshold", "b": "ih_loading_bay",        "at": Vector3(  0.0, 0.0,  36.0), "w": 9.2, "h": 4.0},
	{"a": "ih_loading_bay",        "b": "ih_frost_airlock",      "at": Vector3(  0.0, 0.0,  44.0), "w": 2.8, "h": 2.8},
	{"a": "ih_frost_airlock",      "b": "ih_blue_ice_pit",       "at": Vector3(  0.0,-3.2,  50.0), "w": 2.8, "h": 2.8},

	# Zone 1 / Zone 5 <-> Zone 6 (Halting House, Coppersmith & Kradz Alcove)
	{"a": "truce_west_market",     "b": "ht_common_hearth",      "at": Vector3(-32.0, 0.0,  36.0), "w": 4.0, "h": 3.0},
	{"a": "ih_loading_bay",        "b": "ht_common_hearth",      "at": Vector3(-18.0, 0.0,  40.0), "w": 3.4, "h": 3.0},
	{"a": "ht_common_hearth",      "b": "ht_bunk_alcoves",       "at": Vector3(-32.0, 0.0,  52.0), "w": 3.6, "h": 3.0},
	{"a": "ht_common_hearth",      "b": "ht_coppersmith_shed",   "at": Vector3(-46.0, 0.0,  44.0), "w": 3.4, "h": 3.0},
	{"a": "ht_coppersmith_shed",   "b": "ht_kradz_alcove",       "at": Vector3(-56.0, 0.0,  52.0), "w": 3.2, "h": 3.0},
	{"a": "ht_bunk_alcoves",       "b": "ht_kradz_alcove",       "at": Vector3(-46.0, 0.0,  60.0), "w": 3.2, "h": 3.0},

	# Zone 1 / Zone 5 <-> Zone 7 (Cairn Hall of Dead-Tallies +1.8 m)
	{"a": "truce_east_market",     "b": "ch_slate_vestibule",    "at": Vector3( 25.0, 0.0,  36.0), "w": 4.4, "h": 3.4},
	{"a": "ih_loading_bay",        "b": "ch_slate_vestibule",    "at": Vector3( 18.0, 0.0,  40.0), "w": 3.4, "h": 3.2},
	{"a": "ch_slate_vestibule",    "b": "ch_dead_tally_vault",   "at": Vector3( 32.0, 1.8,  48.0), "w": 2.8, "h": 3.0},
	{"a": "ch_dead_tally_vault",   "b": "ch_rim_overlook",       "at": Vector3( 52.0, 1.8,  42.5), "w": 2.8, "h": 3.0},

	# Zone 6 / Zone 7 <-> Zone 8 (Fairfell Judges' Stand, Cob Ring, Winterings & Pens)
	{"a": "ht_bunk_alcoves",       "b": "ff_judges_stand",       "at": Vector3(-26.0, 0.6,  68.0), "w": 4.2, "h": 3.2},
	{"a": "ht_kradz_alcove",       "b": "ff_winterings_west",    "at": Vector3(-56.0, 0.6,  68.0), "w": 4.2, "h": 3.2},
	{"a": "ch_rim_overlook",       "b": "ff_livestock_pens",     "at": Vector3( 58.0, 0.6,  68.0), "w": 4.2, "h": 3.4},
	{"a": "ff_judges_stand",       "b": "ff_cob_oval",           "at": Vector3(  0.0, 0.6,  78.0), "w": 12.0, "h": 6.0},
	{"a": "ff_judges_stand",       "b": "ff_winterings_west",    "at": Vector3(-36.0, 0.6,  73.0), "w": 5.0, "h": 6.0},
	{"a": "ff_judges_stand",       "b": "ff_livestock_pens",     "at": Vector3( 36.0, 0.6,  73.0), "w": 5.0, "h": 6.0},
	{"a": "ff_cob_oval",           "b": "ff_winterings_west",    "at": Vector3(-36.0, 0.6,  97.0), "w": 4.6, "h": 6.0},
	{"a": "ff_cob_oval",           "b": "ff_livestock_pens",     "at": Vector3( 36.0, 0.6,  97.0), "w": 4.6, "h": 6.0},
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


## Structural, 3D overlap, precinct bounds, clearance, slab & full reachability audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room count (exact 31), validity & Blakhed Meeting Grounds bounds
	if ROOMS.size() != 31:
		faults.append("expected 31 rooms, got %d" % ROOMS.size())
	if ORDER.size() != 8:
		faults.append("expected 8 zones, got %d" % ORDER.size())

	for r: Dictionary in ROOMS:
		var rid := str(r["id"])
		if by_id.has(rid):
			faults.append("duplicate room id: " + rid)
		by_id[rid] = r
		if not ZONES.has(str(r["zone"])):
			faults.append("unknown zone for room: " + rid)
		var x0 := float(r["x0"]); var x1 := float(r["x1"])
		var z0 := float(r["z0"]); var z1 := float(r["z1"])
		var y0 := float(r["y"]); var h := float(r["h"])
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.8:
			faults.append("degenerate room bounds: " + rid)
		if x0 < -78.0 or x1 > 82.0 or z0 < -68.0 or z1 > 116.0 or y0 < -3.3:
			faults.append("room outside Blakhed precinct bounds: " + rid)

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

	# 3. Link validation & human/pack clearance check (>= 2.20 m W x 2.60 m H)
	var adj := {}
	for rid: String in by_id:
		adj[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 2.20 or h < 2.60:
			faults.append("link below rim clearance: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)

	# 4. Full reachability from truce_north_threshold across all 31 rooms (-3.2 m to +4.2 m)
	var seen := {"truce_north_threshold": true}
	var q: Array[String] = ["truce_north_threshold"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from truce_north_threshold: " + rid)

	# 5. Stacked floor slab clearances (>= 0.45 m deck timber/stone slab)
	for pair: Array in [
		["dh_cable_gallery", "dh_vestibule", 0.45],
		["hh_lookout_porch", "hh_hearth_parlor", 0.45],
	]:
		var top_r: Dictionary = by_id[str(pair[0])]
		var bot_r: Dictionary = by_id[str(pair[1])]
		var gap := float(top_r["y"]) - (float(bot_r["y"]) + float(bot_r["h"]))
		if gap < float(pair[2]) - 0.001:
			faults.append("insufficient slab thickness %s over %s (%.2f m < %.2f m)" % [pair[0], pair[1], gap, float(pair[2])])

	return faults
