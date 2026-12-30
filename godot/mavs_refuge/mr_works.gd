extends RefCounted
## What Mav's Refuge's works make, on the shared registry (krator/sim/registry.json, KTownRegistry, KTownLines;
## RECONCILE.md "Mav's Refuge on the registry"). Each works lists which recipes its hands run, each line
## [recipe, weight, station kind, power]: the weight is the share of the hands it gets. No works states a rate, an
## input or an output of its own. Plain data; mr_sim_layer.gd reads it.

const POLITY := "beast_riders"
## Lease IV (`yuni.oil.mavs`) is the Yuni Geomancer licensed concession: its pumpjack and retort run on Yuni techs
const POLITY_ENCLAVE := "yuni"

## the registry's goods under Mav's Refuge's own names: tallow and Lease IV's kerosene fill the town's lamps, the
## Silk Loft's golden spider-silk is `raw_silk`, prism-gum sap is `prism_resin`, and salvaged girder steel is `iron_scrap`
const NAMES := {
	"meat": "roasted_meat",
	"hides": "raw_hides",
	"leather": "cured_hides",
	"tallow": "lamp_oil",
	"kerosene": "lamp_oil",
	"oil": "crude_oil",
	"fungal": "glow_fungus",
	"scrap": "iron_scrap",
	"weapons": "bone_spears",
	"tack": "leather_tack",
	"spider-silk": "raw_silk",
	"silk-cloth": "silk_cloth",
	"dyed-silk": "dyed_silk",
	"incense": "prism_resin",
	"fungus-ale": "fungus_ale",
	"salted-fish": "dried_fish",
}

const LINES := {
	"cook": [["flour", 1, "quern", "hand"], ["flatbread", 1, "kitchen", "hand"]],
	"butcher": [["butcher", 1, "butcher_block", "hand"]],
	"silk_reeler": [["spider_silk", 1, "reel", "hand"]],
	"silk_weaver": [["spider_silk", 5, "reel", "hand"], ["silk_cloth", 4, "loom", "hand"]],
	"dyer": [["dyed_silk", 1, "dye_vat", "hand"]],
	"cold_smith": [["salvage", 3, "mine_face", "hand"], ["bone_spears", 1, "bowyer", "hand"]],
	"saddler": [["leather", 1, "tannery", "hand"], ["tack_sewn", 1, "tannery", "hand"]],
	"brewer": [["fungus_ale", 1, "ferment_vat", "hand"]],
	"resin_tapper": [["incense_tap", 1, "field", "hand"]],
	"fletcher": [["hemp_field", 1, "field", "hand"], ["cordage", 2, "ropewalk", "hand"]],
	"fungus_grower": [["fungus_bed", 1, "fungus_bed", "hand"]],
	"bough_farmer": [["grain_field", 3, "field", "hand"], ["fungus_bed", 1, "fungus_bed", "hand"]],
	"orchard_farmer": [["orchard", 2, "field", "hand"], ["grain_field", 1, "field", "hand"]],
	"fish_curer": [["fish", 2, "fishing_stage", "hand"], ["salted_fish", 1, "smokehouse", "hand"]],
	"beast_handler": [["fodder_field", 1, "field", "hand"], ["livestock", 1, "byre", "hand"]],
	"woodyard": [["fuelwood", 1, "field", "hand"], ["timber", 1, "field", "hand"], ["tanbark", 1, "field", "hand"]],
	"enclave_oil": [["oil_shallow", 1, "shallow_well", "petrol"], ["refine_oil", 1, "refinery", "petrol"]],
}

## a forest-floor or village building's trade -> its lines (civic halls, schools, healers and moot tents make no goods)
const KEY_OF := {
	"br_bldg_bakehouse": "cook",
	"br_bldg_mill": "cook",
	"br_bldg_butcher": "butcher",
	"br_bldg_tannery": "saddler",
	"br_bldg_fungus_house": "fungus_grower",
	"br_bldg_river_landing": "fish_curer",
	"br_bldg_canoe_shed": "fish_curer",
	"br_bldg_raptor_stable": "beast_handler",
	"br_bldg_beetle_pen": "beast_handler",
	"br_bldg_great_byre": "beast_handler",
	"br_bldg_storehouse": "woodyard",
	"br_bldg_granary": "woodyard",
	"br_bldg_beast_stage": "woodyard",
	"br_bldg_toll_house": "woodyard",
	"br_bldg_hauling_yard": "woodyard",
}

const TRADE_KEY := {
	"cold_smith": "smith",
	"woodyard": "craft",
	"beast_handler": "herd",
	"bough_farmer": "farm",
	"orchard_farmer": "farm",
	"fungus_grower": "farm",
	"resin_tapper": "farm",
	"fish_curer": "fish",
	"enclave_oil": "oil",
}

const ROLE := {
	"cook": "Miller & Baker",
	"butcher": "Butcher",
	"silk_reeler": "Silk Reeler",
	"silk_weaver": "Silk Weaver",
	"dyer": "Silk Dyer",
	"cold_smith": "Cold-Smith & Spearwright",
	"saddler": "Tanner & Saddler",
	"brewer": "Alecap Brewer",
	"resin_tapper": "Prism-Gum Tapper",
	"fletcher": "Ropemaker & Fletcher",
	"fungus_grower": "Fungus Grower",
	"bough_farmer": "Bough Farmer",
	"orchard_farmer": "Coterie Orchardist",
	"fish_curer": "Quay Fisher & Curer",
	"beast_handler": "Beast Herder",
	"woodyard": "Woodyard & Bark Hand",
	"enclave_oil": "Lease IV Oil Refiner",
}

## what a works opens with in its hold, kg
const OPENING := {
	"cook": {"bread": 28.0, "flour": 10.0, "salt": 4.0, "fuelwood": 16.0},
	"butcher": {"livestock": 240.0},
	"silk_weaver": {"raw_silk": 4.0},
	"dyer": {"silk_cloth": 8.0, "prism_resin": 3.0, "fuelwood": 14.0},
	"cold_smith": {"bone": 4.0, "timber": 8.0, "cordage": 3.0},
	"saddler": {"raw_hides": 18.0, "tanbark": 12.0, "bone": 3.0, "cordage": 3.0},
	"brewer": {"glow_fungus": 12.0, "grain": 6.0},
	"fletcher": {"hemp": 10.0},
	"orchard_farmer": {"fruit": 32.0},
	"fish_curer": {"fish": 24.0, "salt": 8.0},
	"beast_handler": {"livestock": 140.0, "fodder": 50.0},
	"woodyard": {"fuelwood": 55.0, "timber": 40.0, "tanbark": 28.0},
	"enclave_oil": {"crude_oil": 60.0, "petrol": 48.0, "bitumen": 48.0, "lubricant": 48.0},
}

const KEEP_HOURS := 8.0
const KEEP_MAX := {"livestock": 300.0, "grain": 60.0, "raw_hides": 40.0, "crude_oil": 80.0}
const KEEP_MAX_KG := 28.0
const KEEP_MIN_KG := 3.0

const KRAAL_M3 := 60.0
const PEN_M3 := 6.0
const TRAIN_LED_KG := 500.0

## the most a hold lays by of an intermediate or co-product good, kg (else half its crate volume)
const MADE_MAX := {
	"fodder": 220.0,
	"flour": 40.0,
	"hemp": 30.0,
	"raw_silk": 18.0,
	"tanbark": 60.0,
	"fuelwood": 110.0,
	"timber": 90.0,
	"livestock": 1200.0,
	"crude_oil": 110.0,
	"lamp_oil": 140.0,
	"petrol": 90.0,
	"bitumen": 85.0,
	"lubricant": 75.0,
	"prism_resin": 32.0,
}

## the goods the registry's chains bring into Mav's Refuge beyond its original sixteen
const NEW_GOODS: Array[String] = [
	"bread", "fruit", "fish", "flour", "salt", "fuelwood", "timber", "tanbark",
	"raw_hides", "bone", "hemp", "fodder", "livestock", "petrol", "bitumen", "lubricant",
]

const VIS := {
	"bread": "meat",
	"fruit": "fruit",
	"fish": "dried-fruit",
	"flour": "flour",
	"salt": "salt",
	"fuelwood": "fuelwood",
	"timber": "timber",
	"tanbark": "tanbark",
	"raw_hides": "hides",
	"bone": "bone",
	"hemp": "hides",
	"fodder": "fodder",
	"petrol": "petroleum",
	"bitumen": "petroleum",
	"lubricant": "cookingoil",
}

const PRICE := {
	"bread": 0.70,
	"fruit": 0.55,
	"fish": 0.52,
	"flour": 0.62,
	"salt": 0.80,
	"fuelwood": 0.06,
	"timber": 0.12,
	"tanbark": 0.30,
	"raw_hides": 0.60,
	"bone": 0.20,
	"hemp": 0.45,
	"fodder": 0.03,
	"livestock": 0.40,
	"petrol": 0.95,
	"bitumen": 0.35,
	"lubricant": 1.10,
}

const DENS := {
	"bread": 300.0,
	"fish": 550.0,
	"hemp": 200.0,
	"raw_silk": 250.0,
	"livestock": 100.0,
	"petrol": 740.0,
	"bitumen": 1050.0,
	"lubricant": 880.0,
}

## one stall in each of these rows sells the baked loaf or orchard fruit
const STALL_SWAP := {"grain": "bread", "dried_fish": "fruit"}

## the forest-road pack trains and their wayside yards
const TRAIN_DWELL_MIN := 16.0
const GOOD_SHARE := 0.5
const SITE_KEEP := {
	"grain": 45.0, "bread": 16.0, "roasted_meat": 16.0, "glow_fungus": 14.0,
	"fruit": 14.0, "dried_fish": 16.0, "lamp_oil": 8.0, "salt": 6.0,
}
const CAMP_KEEP := {
	"grain": 24.0, "bread": 18.0, "roasted_meat": 16.0, "dried_fish": 16.0,
	"fruit": 12.0, "glow_fungus": 12.0, "lamp_oil": 4.0,
}

## the East Cataract Longcrawler transshipment staging (`(880, -150)`): what the valley train ships out and brings back
const EXPORTS := {
	"iron_scrap": 60.0, "silk_cloth": 10.0, "dyed_silk": 8.0, "leather_tack": 10.0,
	"bone_spears": 10.0, "raw_hides": 30.0, "bone": 40.0, "lamp_oil": 25.0,
	"petrol": 25.0, "bitumen": 20.0, "lubricant": 15.0, "prism_resin": 20.0,
}
const IMPORTS := {"salt": [40.0, 90.0], "dried_fish": [120.0, 240.0]}

## shelf stock kept whatever the demand, kg (matched to opening stocks so day 1 never gluts)
const LEAST := {
	"grain": 600.0, "dried_fish": 500.0, "roasted_meat": 300.0, "glow_fungus": 260.0,
	"fungus_ale": 180.0, "raw_silk": 120.0, "silk_cloth": 180.0, "dyed_silk": 90.0,
	"cured_hides": 110.0, "leather_tack": 150.0, "prism_resin": 180.0, "lamp_oil": 240.0,
	"crude_oil": 80.0, "iron_scrap": 180.0, "bone_spears": 140.0, "cordage": 120.0,
	"bread": 180.0, "fruit": 60.0, "fish": 50.0, "flour": 60.0, "salt": 35.0,
	"fuelwood": 160.0, "timber": 100.0, "tanbark": 80.0, "raw_hides": 60.0, "bone": 40.0,
	"hemp": 35.0, "fodder": 120.0, "livestock": 450.0, "petrol": 45.0, "bitumen": 45.0, "lubricant": 45.0,
}
const GOVERN := {"cover": 3.5, "ti": 1.5, "alpha": 0.3, "min": 0.01, "max": 1.0}


static func key_of(trade: String) -> String:
	if LINES.has(trade):
		return trade
	return str(KEY_OF.get(trade, ""))


static func polity_of(key: String) -> String:
	return POLITY_ENCLAVE if key == "enclave_oil" else POLITY


## a works' lines with posts enough for `hands`, the weights kept: KTownLines.place's specs
static func specs(key: String, hands: int) -> Array:
	var sum := 0
	for ln: Array in LINES[key]:
		sum += int(ln[1])
	var m := maxi(1, int(ceil(float(hands) / float(sum))))
	var out: Array = []
	for ln2: Array in LINES[key]:
		var s := ln2.duplicate()
		s[1] = int(ln2[1]) * m
		out.append(s)
	return out


## what a works must be brought, kg to keep: its lines' inputs it does not make itself
static func keeps(lines: Array) -> Dictionary:
	var made := {}
	for ln: Dictionary in lines:
		for g: String in (ln["rc"]["out"] as Dictionary):
			made[g] = true
	var out := {}
	for ln2: Dictionary in lines:
		for g2: String in (ln2["rc"]["in"] as Dictionary):
			if g2 == "water" or made.has(g2):
				continue
			var kg := float(ln2["rc"]["in"][g2]) * float(ln2["nominal"]) * KEEP_HOURS
			out[g2] = clampf(float(out.get(g2, 0.0)) + kg, KEEP_MIN_KG, float(KEEP_MAX.get(g2, KEEP_MAX_KG)))
	return out
