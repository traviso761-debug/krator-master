extends RefCounted
## What Girder's and Pinnacle Rock's works make, on the shared registry (krator/sim/registry.json, KTownRegistry,
## KTownLines; RECONCILE.md "Girder and Pinnacle Rock on the registry"). A works lists which recipes its hands run, each
## line [recipe, weight, station kind, power]: the weight is the share of the hands it gets. No works states a rate, an
## input or an output of its own. Plain data; gi_sim_layer.gd reads it.

const POLITY := "beast_riders"

## the registry's goods under the town's own names. Leather is what the town calls cured hides, tallow is what it burns
## in its lamps, and a smithy's spears are bone on a shaft
const NAMES := {"meat": "roasted_meat", "hides": "raw_hides", "leather": "cured_hides", "tallow": "lamp_oil", "fungal": "glow_fungus",
	"scrap": "scrap_iron", "weapons": "bone_spears", "tack": "leather_tack", "silk-cloth": "silk_cloth", "spider-silk": "spider_silk",
	"fungus-ale": "fungus_ale", "salted-fish": "dried_fish"}

const LINES := {
	"scrap_smith": [["salvage", 3, "mine_face", "hand"], ["bone_spears", 1, "bowyer", "hand"]],
	"cook": [["flour", 1, "quern", "hand"], ["flatbread", 1, "kitchen", "hand"]],
	"butcher": [["butcher", 1, "butcher_block", "hand"]],
	"saddler": [["leather", 1, "tannery", "hand"], ["tack_sewn", 1, "tannery", "hand"]],
	"weaver": [["spider_silk", 5, "reel", "hand"], ["silk_cloth", 4, "loom", "hand"]],
	"fletcher": [["hemp_field", 1, "field", "hand"], ["cordage", 2, "ropewalk", "hand"]],
	"brewer": [["fungus_ale", 1, "ferment_vat", "hand"]],
	"fungus_grower": [["fungus_bed", 1, "fungus_bed", "hand"]],
	"bough_farmer": [["grain_field", 3, "field", "hand"], ["fungus_bed", 1, "fungus_bed", "hand"]],
	"orchard_farmer": [["orchard", 2, "field", "hand"], ["grain_field", 1, "field", "hand"]],
	"field": [["grain_field", 1, "field", "hand"]],
	"woodyard": [["fuelwood", 1, "field", "hand"], ["timber", 1, "field", "hand"], ["tanbark", 1, "field", "hand"]],
	"beast_handler": [["fodder_field", 1, "field", "hand"], ["livestock", 1, "byre", "hand"]],
	"salvager": [["salvage", 1, "mine_face", "hand"]],
}

## a works slot's trade -> its lines (a granary's, storehouse's, toll's or watch's yard keeps the wood and bark)
const KEY_OF := {"miller": "cook", "baker": "cook", "silk_spinner": "weaver", "granary": "woodyard", "storehouse": "woodyard",
	"toll": "woodyard", "guard": "woodyard"}
const TRADE_KEY := {"scrap_smith": "smith", "salvager": "salvage", "woodyard": "salvage", "beast_handler": "herd", "bough_farmer": "farm",
	"orchard_farmer": "farm", "field": "farm", "fungus_grower": "farm"}
const ROLE := {"scrap_smith": "Scrap Smith", "cook": "Miller & Baker", "butcher": "Butcher", "saddler": "Tanner & Saddler",
	"weaver": "Silk Weaver", "fletcher": "Ropemaker", "brewer": "Ale Brewer", "fungus_grower": "Fungus Grower", "bough_farmer": "Bough Farmer",
	"orchard_farmer": "Orchard Farmer", "field": "Terrace Farmer", "woodyard": "Woodyard & Charcoal Hand", "beast_handler": "Beast Herder",
	"salvager": "Salvager"}
## the hands a works of a kind is dealt against another's, where a hamlet or ranch shares its people out
const HANDS_WEIGHT := {"field": 3.0, "bough_farmer": 2.0, "orchard_farmer": 2.0, "cook": 2.0, "woodyard": 1.0, "beast_handler": 2.0}
const HANDS_MAX := 12
const FAR_WORKS_M := 80.0            # a works whose twentieth bed is further than this has fewer hands, in proportion
const ONLY_HOUSE := 2.5             # a trade's one house in the town takes this many times the hands of a tower's loft

## how far from its station a hand still works it, metres (a crop terrace is 14 m across, a kraal's rail 36)
const REACH := {"field": 8.0, "beast_handler": 8.0}
const REACH_DEFAULT := 4.0

## what a storehouse's shelf or a workshop's crate opens with of the goods its room is laid out for, kg: food for weeks, of
## the rest what the town uses in a few (a hide or a saddle lasts years)
const SHELF := {"grain": [56.0, 28.0], "roasted_meat": [14.0, 10.0], "glow_fungus": [28.0, 14.0], "dried_fish": [28.0, 28.0], "cured_hides": [5.0, 3.0],
	"scrap_iron": [12.0, 8.0], "silk_cloth": [6.0, 3.0], "leather_tack": [8.0, 3.0], "bone_spears": [8.0, 3.0], "cordage": [10.0, 5.0],
	"fungus_ale": [28.0, 14.0], "lamp_oil": [28.0, 28.0]}

## what a works opens with, kg
const OPENING := {
	"cook": {"bread": 30.0, "flour": 10.0, "salt": 3.0, "fuelwood": 15.0},
	"saddler": {"raw_hides": 20.0, "tanbark": 12.0, "bone": 3.0},
	"fletcher": {"hemp": 10.0},
	"orchard_farmer": {"fruit": 25.0},
	"brewer": {"glow_fungus": 10.0},
	"weaver": {"spider_silk": 2.0},
	"scrap_smith": {"bone": 3.0, "timber": 6.0},
	"butcher": {"livestock": 200.0},
	"beast_handler": {"livestock": 100.0, "fodder": 40.0},
	"woodyard": {"fuelwood": 60.0, "timber": 40.0, "tanbark": 30.0},
}

## a works keeps ten hours of each stuff it does not make, at its full rate, and no more than this
const KEEP_HOURS := 10.0
const KEEP_MAX := {"livestock": 300.0, "grain": 60.0, "raw_hides": 40.0}
const KEEP_MAX_KG := 30.0
const KEEP_MIN_KG := 3.0
## a kraal holds its beasts on its own ground (36 x 26 m, 6.4 kg of beast a square metre), a butcher's pen or a gate's
## yard a beast or a few; `livestock` walks: it is led, never carried, and stands in no crate
const KRAAL_M3 := 60.0
const PEN_M3 := 6.0
const LED_KG := 250.0                 # a porter leads a beast or two
const TRAIN_LED_KG := 500.0           # and a pack train a string of them behind it
## the most a works lays by of a stuff on its way to being something else, kg (else half its containers)
const MADE_MAX := {"fodder": 300.0, "flour": 60.0, "hemp": 40.0, "spider_silk": 12.0, "tanbark": 80.0, "fuelwood": 150.0, "timber": 120.0,
	"livestock": 2000.0}

## the goods the town did not keep before: what each is drawn as (the catalog's trade goods), its price and, where the
## catalog's piece is no measure of it, its density
const NEW_GOODS: Array[String] = ["bread", "fruit", "flour", "salt", "fuelwood", "timber", "tanbark", "raw_hides", "bone", "hemp", "spider_silk",
	"fodder", "livestock"]
const VIS := {"bread": "meat", "fruit": "fruit", "flour": "flour", "salt": "salt", "fuelwood": "fuelwood", "timber": "timber",
	"tanbark": "tanbark", "raw_hides": "hides", "bone": "bone", "hemp": "hides", "spider_silk": "silk", "fodder": "fodder"}
const PRICE := {"bread": 0.70, "fruit": 0.55, "flour": 0.62, "salt": 0.80, "fuelwood": 0.06, "timber": 0.12, "tanbark": 0.30,
	"raw_hides": 0.60, "bone": 0.20, "hemp": 0.45, "spider_silk": 3.20, "fodder": 0.03, "livestock": 0.40}
const DENS := {"bread": 300.0, "hemp": 200.0, "spider_silk": 250.0, "livestock": 100.0}
## one stall in each of these rows sells the other good (its third)
const STALL_SWAP := {"grain": "bread", "glow_fungus": "fruit"}

## the pack trains: one a branch of the country's roads out of a gate, calling at each hamlet and ranch on it; one site a
## train where a branch is longer than this. At a stop the drovers load from and set down at its yard by the road
const TOUR_MAX_M := 1800.0
const TRAINS_MAX := 9
const SITE_NEAR_M := 95.0
const YARD_KG := 120.0                # a stop's yard gathers this much of a good for the next train
const YARD_LOAD_MIN := 15.0
const TRAIN_DWELL_MIN := 20.0
const GOOD_SHARE := 0.5               # no good takes more of the panniers than this while another waits
const SITE_KEEP := {"grain": 60.0, "bread": 15.0, "roasted_meat": 20.0, "glow_fungus": 15.0, "fruit": 15.0, "lamp_oil": 6.0, "dried_fish": 5.0}
## the visiting bands' larder (up to thirty-two guests, two days), kg
const CAMP_KEEP := {"bread": 12.0, "roasted_meat": 12.0, "fruit": 8.0, "glow_fungus": 8.0, "lamp_oil": 3.0}
const HAND_HAUL_M := 260.0            # a works' own hand fetches what it lacks no further than this (out in the country)
const YARD_DRAIN_KG := 60.0           # a gate's yard sends on to the storehouses what it holds of a good over this

## the Talia road's train (Girder's by the ford, Pinnacle's by the forest road): what it takes out a trip, what it
## brings back until the town holds the second number
const EXPORTS := {"scrap_iron": 120.0, "silk_cloth": 12.0, "leather_tack": 12.0, "bone_spears": 12.0, "raw_hides": 40.0, "bone": 60.0,
	"lamp_oil": 20.0, "cured_hides": 20.0}
const IMPORTS := {"salt": [40.0, 80.0], "dried_fish": [150.0, 260.0]}
const ABROAD := "world:talia_road"
const ABROAD_PURSE := 1000.0

## a household's lamp of an evening, kg of oil (four hours at ten grams)
const LAMP_KG := 0.04

## a good's shelf stock kept whatever the demand, kg: what the town opens with, so its first days are not a glut
const LEAST := {"grain": 400.0, "roasted_meat": 120.0, "glow_fungus": 60.0, "fungus_ale": 40.0, "silk_cloth": 25.0, "cured_hides": 60.0,
	"leather_tack": 20.0, "lamp_oil": 40.0, "scrap_iron": 200.0, "bone_spears": 20.0, "cordage": 40.0, "bread": 80.0, "fruit": 60.0,
	"flour": 40.0, "fuelwood": 120.0, "timber": 60.0, "tanbark": 40.0, "hemp": 15.0, "spider_silk": 5.0, "fodder": 400.0, "livestock": 600.0}
const GOVERN := {"cover": 4.0, "ti": 1.5, "alpha": 0.3, "min": 0.01, "max": 1.0}


static func key_of(trade: String) -> String:
	if LINES.has(trade):
		return trade
	return str(KEY_OF.get(trade, ""))


static func reach(key: String) -> float:
	return float(REACH.get(key, REACH_DEFAULT))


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
