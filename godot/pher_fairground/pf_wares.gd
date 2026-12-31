extends RefCounted
## THE FAIRGROUND AT PHĒR — WARES, STARTING BAG, CHESTS & TWO HORNS TRADE CATALOG (2026-12-30).
## Generic traveler starting pack (zero unrequested role assumptions; role & trial items unlock cleanly).

const ITEMS := {
	"pf_ferry_manifest": {
		"n": "Cross-Lake Ferry Passage Slip (Erehwon -> Phēr)", "kg": 0.02, "val": 0, "tag": "document",
		"note": "Stamped harbour receipt from Erehwon's north pier for the dawn cross-lake ferry to Phēr's Lower Fair Square.",
	},
	"pf_broken_seal": {
		"n": "Broken Scarlet Excise Wax-Seal", "kg": 0.04, "val": 0, "tag": "clue",
		"note": "A cracked crimson wax seal picked up near the Customs wharf — stamped with Phēr's Queue-3 Bonded Spirits crest, yet scraped unevenly around the edge.",
	},
	"pf_smoked_perch": {
		"n": "Smoked Lake Erehwon Perch", "kg": 0.35, "val": 10, "tag": "food",
		"note": "Cedar-smoked north-shore lake perch from Phēr's 936 t/yr fishing fleet — brisk salt, sweet lake flesh.",
	},
	"pf_cacao_cake": {
		"n": "Phēr Oil-Glazed Pressed Cacao Cake", "kg": 0.45, "val": 34, "tag": "food",
		"note": "Freshly pressed from Phēr's twin 110 t/yr hydraulic cacao halls, stamped in Tocharian batch marks and fragrant with roasted nibs.",
	},
	"pf_cacao_butter": {
		"n": "Clarified Phēr Cacao-Butter Jar", "kg": 0.50, "val": 42, "tag": "commodity",
		"note": "Pale gold butter skimmed from the copper settling flumes behind the South Cacao Press House.",
	},
	"pf_hearth_wax": {
		"n": "Dalab Mountain Hearth-Wax Brick", "kg": 0.65, "val": 28, "tag": "commodity",
		"note": "Amber alpine beeswax hauled 105 km down the Qol Siṭrīm mountain caravan road from Thalaba and Dalab.",
	},
	"pf_highland_sulfur": {
		"n": "Thalaba Brimstone Sulfur Cake", "kg": 0.80, "val": 32, "tag": "commodity",
		"note": "Bright yellow crystalline highland sulfur weighed at Phēr's North Caravan Weigh-Bridge for trans-lake export.",
	},
	"pf_xanadu_silk": {
		"n": "Saffron-Indigo Fairground Silk Bolt", "kg": 0.60, "val": 64, "tag": "textile",
		"note": "Lustrous bolt of Xanadui trade silk sold along the West Bazaar Arcade on Vensḍē and Sa'arḍē Fair Days.",
	},
	"pf_erehwon_salt": {
		"n": "Erehwon Evaporated Salt Block", "kg": 0.90, "val": 18, "tag": "commodity",
		"note": "Crystalline salt off-loaded from Erehwon cargo ferries under Phēr's wharf timber jib crane.",
	},
	"pf_plum_brandy": {
		"n": "Green-Glass Phēr Plum-Brandy Flagon", "kg": 0.75, "val": 55, "tag": "clue",
		"note": "Heavy green glass flagon of north-shore plum brandy — its scarlet Queue-3 excise wax seal shows the telltale double-rim of a forged counter-stamp!",
	},
	"pf_forged_die": {
		"n": "Smuggler's Counterfeit Brass Excise Die", "kg": 0.38, "val": 90, "tag": "clue",
		"note": "A hand-cut brass replica of Phēr's Customs Bonded Spirits seal, hidden beside twelve re-corked flagons in the Swīṭ Siṭrīm reed boathouse.",
	},
	"pf_champion_rosette": {
		"n": "Phēr Fairground Contender's Rosette", "kg": 0.08, "val": 40, "tag": "token",
		"note": "Saffron-and-cobalt braided silk rosette earned by passing the open Caravan Harness & Assay Trial — entitles the bearer to step into the Ringmaster's Grand Exhibition!",
	},
}

const STARTING_BAG: Array[Dictionary] = [
	{"id": "pf_ferry_manifest", "n": 1},
	{"id": "pf_broken_seal", "n": 1},
]

const CHESTS := {
	"quays_tally_basket": {
		"title": "West Wharf Fishing Catch Tally Basket",
		"items": [
			{"id": "pf_smoked_perch", "n": 3},
			{"id": "pf_erehwon_salt", "n": 1},
		],
	},
	"warehouse_loose_plank_stash": {
		"title": "Hidden Stash Beneath Fair Warehouse Loose Plank",
		"items": [
			{"id": "pf_plum_brandy", "n": 2},
			{"id": "pf_xanadu_silk", "n": 1},
		],
	},
	"cacao_mould_rack": {
		"title": "Warm Cacao-Cake Cooling Mould Rack",
		"items": [
			{"id": "pf_cacao_cake", "n": 3},
			{"id": "pf_cacao_butter", "n": 1},
		],
	},
	"bonded_tally_chest": {
		"title": "Fair-Master's Subterranean Tally Coffer",
		"items": [
			{"id": "pf_plum_brandy", "n": 1},
			{"id": "pf_hearth_wax", "n": 2},
		],
	},
	"smuggler_skiff_stash": {
		"title": "Swīṭ Siṭrīm Contraband Longtail Skiff Cargo",
		"items": [
			{"id": "pf_forged_die", "n": 1},
			{"id": "pf_plum_brandy", "n": 2},
		],
	},
}

## Live Two Horns Waterfront Factor House (horns.pher) trade catalog (prices in qud subunits: 100 = 1 qud).
const TWO_HORNS_SHOP: Array[Dictionary] = [
	{"id": "pf_cacao_cake",      "price": 3400, "stock": 12},
	{"id": "pf_cacao_butter",    "price": 4200, "stock": 8},
	{"id": "pf_hearth_wax",      "price": 2800, "stock": 10},
	{"id": "pf_highland_sulfur", "price": 3200, "stock": 10},
	{"id": "pf_xanadu_silk",     "price": 6400, "stock": 6},
	{"id": "pf_erehwon_salt",    "price": 1800, "stock": 14},
	{"id": "pf_smoked_perch",    "price": 1000, "stock": 16},
]

const PRE := ""
const BROUGHT: Array[String] = ["pf_ferry_manifest", "pf_broken_seal"]
const STORES := {}


static func register(_mats: RefCounted) -> void:
	pass


static func furnish(_z: Node3D) -> void:
	pass


static func open_up(_zones: Dictionary, _wood: Variant) -> void:
	pass


static func lay(_z: Node3D, _id: String, _n: int, _at: Vector3, _yaw: float, _sub := "", _up := Vector3.UP) -> void:
	pass


static func item(id: String) -> Dictionary:
	return ITEMS.get(id, {})
