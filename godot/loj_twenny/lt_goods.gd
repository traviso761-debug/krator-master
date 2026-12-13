extends RefCounted
## Loj Twenny's goods as masses in drawn containers (godot/krator/CARGO.md; the owner 2026-12-04). Plain data and pure
## functions: the sim (lt_sim_layer.gd) asks what a place's containers hold, and the scene draws the same records.
##
## A HOME'S PANTRY is its own store pieces as the page furnished them (a set's mash bin, water butt and plate shelves; a
## cut's footlocker). A WORKS keeps what it makes in its own pieces (the dark beds' mash bin, the cistern's water butts).
## THE STAND-IN PLACES the page draws no room for (the stores, the train's stop, the island market, the Fixers' shop, the
## vein working, the great shaft's foot: settlements/loj-twenny/src/40-lt-sim.js, "the places no def stands at") get the
## Tungang kit's own store pieces laid along their platform walls (LAID): those records are drawn by the host as catalog
## furniture, and their holdings come from cargo_amounts.json like every other piece's.

## each good's packed density (kg a cubic metre)
const KG_M3 := {"fungus": 650.0, "grain": 750.0, "water": 1000.0, "wax": 900.0, "ore": 2200.0, "plate": 2400.0, "ice": 900.0}
const CARGO_AMOUNTS := "res://data/props/trade/cargo_amounts.json"
## the pieces that hold goods (the rest of a room's furniture holds none)
const STORE_KEYS := ["tungang_common_mash_bin", "tungang_common_water_butt", "tungang_common_plate_shelves", "tungang_poor_footlocker",
	"tungang_common_lockers", "tungang_common_ore_bins", "tungang_common_ore_tub", "tungang_common_ice_blocks",
	"tungang_common_platform_stall", "tungang_common_salvage_bins", "tungang_common_plaster_sacks", "tungang_common_wax_vat"]

## the stand-in places' laid pieces: [key, x, y, z, ry] in the world (the platform walls: the east platform's inner wall
## stands at x 22.5, the west's at x -30, the island is x -5.5 to 5.5; the station doors at z 330, 380, 520 and 570 east
## and 340 and 560 west are kept clear). A piece's front is its local +z turned by ry.
const E := -1.5708   # facing west (off the east wall)
const W := 1.5708    # facing east (off the west wall)
const LAID := {
	# the hold's stores: the east platform wall from z 503 to 518, below the mezzanine
	"lt.stores": [["tungang_common_salvage_bins", 21.85, 1.8, 504.0, E], ["tungang_common_salvage_bins", 21.85, 1.8, 505.8, E],
		["tungang_common_salvage_bins", 21.85, 1.8, 507.6, E], ["tungang_common_salvage_bins", 21.85, 1.8, 509.4, E],
		["tungang_common_plaster_sacks", 21.95, 1.8, 511.0, E], ["tungang_common_plaster_sacks", 21.95, 1.8, 512.4, E],
		["tungang_common_wax_vat", 21.9, 1.8, 513.8, E], ["tungang_common_plate_shelves", 22.2, 1.8, 515.1, E],
		["tungang_common_ice_blocks", 21.95, 1.8, 516.5, E], ["tungang_common_ice_blocks", 21.95, 1.8, 517.9, E]],
	# the train's stop: ore tubs and two bins on the east platform wall from z 484 to 497 (the stair foot is at x 16-18)
	"lt.stop": [["tungang_common_ore_tub", 21.9, 1.8, 485.0, E], ["tungang_common_ore_tub", 21.9, 1.8, 486.4, E],
		["tungang_common_ore_tub", 21.9, 1.8, 487.8, E], ["tungang_common_ore_tub", 21.9, 1.8, 489.2, E],
		["tungang_common_salvage_bins", 21.85, 1.8, 490.9, E], ["tungang_common_salvage_bins", 21.85, 1.8, 492.7, E],
		["tungang_common_plaster_sacks", 21.95, 1.8, 494.3, E]],
	# the island market: six stalls, three a side, facing each other across the island's middle
	"lt.market": [["tungang_common_platform_stall", -3.8, 1.8, 341.0, W], ["tungang_common_platform_stall", -3.8, 1.8, 346.0, W],
		["tungang_common_platform_stall", -3.8, 1.8, 351.0, W], ["tungang_common_platform_stall", 3.8, 1.8, 341.0, E],
		["tungang_common_platform_stall", 3.8, 1.8, 346.0, E], ["tungang_common_platform_stall", 3.8, 1.8, 351.0, E]],
	# the Fixers' shop: benches and plate shelves on the east wall either side of the door at z 330
	"lt.shop": [["tungang_common_fixers_bench", 22.05, 1.8, 324.5, E], ["tungang_common_plate_shelves", 22.2, 1.8, 326.6, E],
		["tungang_common_plate_shelves", 22.2, 1.8, 333.4, E], ["tungang_common_fixers_bench", 22.05, 1.8, 335.5, E],
		["tungang_common_tool_wall", 22.25, 1.8, 337.4, E]],
	# the vein working: ore bins on the south wall of the work deck's siding at its end (x -98.4)
	"lt.vein": [["tungang_common_ore_bins", -97.4, -2.7, 558.75, 0.0], ["tungang_common_ore_bins", -95.4, -2.7, 558.75, 0.0],
		["tungang_common_ore_bins", -93.4, -2.7, 558.75, 0.0], ["tungang_common_pick_rack", -91.6, -2.7, 558.5, 0.0]],
	# the great shaft's foot: the ice hoist and the ice blocks on the west platform wall either side of z 540
	"lt.shaftfoot": [["tungang_common_ice_hoist", -29.3, 1.8, 540.0, W], ["tungang_common_ice_blocks", -29.55, 1.8, 537.6, W],
		["tungang_common_ice_blocks", -29.55, 1.8, 542.4, W]],
	# the fan house's wax: a vat in the station's own room (its door at z 570), against its south wall by the rota board
	"lt.fan-house": [["tungang_common_wax_vat", 26.6, 1.8, 572.62, 3.1416]],
}

static var _rules := {}


static func rules() -> Dictionary:
	if _rules.is_empty():
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(CARGO_AMOUNTS))
		_rules = ((doc as Dictionary).get("props", {}) if doc is Dictionary else {}) as Dictionary
		_rules["__loaded"] = true
	return _rules


## what a piece holds, [kg, m3]: its rule in cargo_amounts.json; [0, 0] for a piece that is no store, or has no rule
## (the sim counts those in `unruled`, and the audit names them)
static func piece_hold(key: String) -> Array:
	if not STORE_KEYS.has(key):
		return [0.0, 0.0]
	var R := rules()
	if R.has(key):
		var r: Dictionary = R[key]
		return [float(r.get("holds_kg", 0.0)), float(r.get("holds_m3", 0.0))]
	return [0.0, 0.0]


static func ruled(key: String) -> bool:
	return rules().has(key)


static func kg_m3(g: String) -> float:
	return float(KG_M3.get(g, 800.0))
