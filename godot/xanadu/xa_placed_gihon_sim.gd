extends "res://xanadu/xa_placed_city_sim.gd"
## Open-World Gihon City Simulation (`sgihon00001`, Domain of the Sultan's Heir, Lower Lake Garrison City & Sultan's Mint)
## mounted in `res://xanadu_open.tscn --drawn` via `res://xanadu/xa_gihon_mount.gd` on `res://data/lower-lake-survey/gihon-laid.json`.
## Every production line runs on `res://krator/sim/registry.json` (`GhWorks`), linking the Forbidden City's Mint, Treasury,
## Fifth Assay Hall, Palace & Audience Pavilion of the Sultan's Heir, and House of the Golden Tears with the Lake Qiblai
## Harbour Quays, fisheries, smokehouses, bazaar bakeries, forges, and comparative-advantage barge & pack-glyptodont trade.

const GhWorks := preload("res://gihon/gh_works.gd")
const XaGihonTown := preload("res://xanadu/xa_gihon_town.gd")

const NO_PLACE := ["xa_slate_wall", "xa_slate_tower", "xa_slate_bastion", "xa_mole_run", "xa_bridge", "xa_river_span"]

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GREAT_HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX", "WORK"], "hours": [0, 24], "posts": 4}
const GREAT := ["xa_rich_a", "xa_rich_b", "xa_rich_c", "xa_rich_a_badgir", "xa_rich_c_badgir", "xa_andean_rich"]
const GUARD := {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 4, "outdoor": true}

const SUPPLIERS := [
	{
		"id": "lake_hamlets",
		"name": "Lower Lake Hamlets & Erehwon Provision Barge",
		"by": "barge",
		"water_z": -160.0,
		"purse": 1200.0,
		"buys": ["coin", "goldwork", "salted-fish", "tools", "dyed-cloth", "bread"],
	},
	{
		"id": "lightwall_fifth",
		"name": "Laitwal Opal & Fifth Tribute Glyptodont Train",
		"by": "train",
		"gate": Vector2(562.5, 715.6),
		"x": [120.0, INF],
		"purse": 1600.0,
		"buys": ["coin", "tools", "bread", "salted-fish", "dyed-cloth"],
	},
	{
		"id": "qiblai_gorge",
		"name": "Qiblai & Theodiga Gorge Gate Caravan",
		"by": "train",
		"gate": Vector2(10.0, 1246.7),
		"x": [-240.0, 120.0],
		"purse": 1650.0,
		"buys": ["coin", "goldwork", "brocade", "dyed-cloth", "salted-fish", "tools"],
	},
	{
		"id": "strongwall_west",
		"name": "Strongbow & Kirstabal Strongwall Gate Caravan",
		"by": "train",
		"gate": Vector2(-561.4, 715.1),
		"x": [-INF, -240.0],
		"purse": 1350.0,
		"buys": ["coin", "tools", "dyed-cloth", "salted-fish", "bread"],
	},
]


static func adapt(plan: Dictionary, height_fn: Callable, px: Array = [955.0, 1607.0]) -> Array:
	var T := Town.new()
	T.laid = plan.duplicate()
	var datum := float((plan.get("frame", {}) as Dictionary).get("datum_m", -780.48))
	var lots: Array = []
	for arr_k: String in ["lots", "ll_lots"]:
		for L_v: Variant in (plan.get(arr_k, []) as Array):
			var L: Dictionary = (L_v as Dictionary).duplicate()
			if NO_PLACE.has(base_key(str(L.get("key", "")))):
				continue
			L["y"] = datum + float(L.get("y", 0.0))
			lots.append(L)
	T.laid["lots"] = lots
	T.laid["garden_tiles"] = plan.get("garden_lots", [])
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": datum}, "px": px}
	return [T, G]


func _init() -> void:
	census = 8500
	max_embodied_people = 1400
	opening_treasury = 54000.0


func get_settlement_slug() -> String:
	return "gihon"

func get_city_title() -> String:
	return "Gihon"

func get_default_polity() -> String:
	return GhWorks.POLITY

func get_names_map() -> Dictionary:
	return GhWorks.NAMES

func get_goods() -> Array:
	return GhWorks.GOODS

func get_food() -> Array:
	return GhWorks.FOOD

func get_meal_kg() -> float:
	return GhWorks.MEAL

func get_price() -> Dictionary:
	return GhWorks.PRICE

func get_kg_m3() -> Dictionary:
	return GhWorks.KG_M3

func get_spoil() -> Dictionary:
	return GhWorks.SPOIL

func get_govern() -> Dictionary:
	var g := GhWorks.GOVERN.duplicate(true)
	for k: String in (g["least"] as Dictionary):
		var mul := 14.0 if k in ["bread", "flour", "fish", "salted-fish"] else 4.0
		g["least"][k] = float(g["least"][k]) * mul
	return g

func get_govern_policy() -> Dictionary:
	return {"fish": {"max": 5200.0}, "bread": {"max": 4200.0}}

func get_tiers() -> Array:
	return ["sultan_court", "vizier", "askari", "mint_assessor", "house_golden_tears",
		"hired_musketeer", "town", "guild", "rich", "priest", "lake_boatman"]

func get_pack_fauna() -> String:
	return "pack-glyptodont"

func get_pack_kg() -> float:
	return 450.0

func get_caravan_buys() -> Array:
	return ["coin", "goldwork", "brocade", "dyed-cloth", "tools", "salted-fish", "bread"]

func get_suppliers() -> Array:
	return SUPPLIERS

func get_raw_seed() -> Dictionary:
	return {
		"gold": 4.5, "opal": 12.0, "moonglass": 8.0, "iron": 35.0, "timber": 24.0,
		"charcoal": 60.0, "fuelwood": 110.0, "cloth": 45.0, "silk": 12.0,
		"dye-tropical": 5.0, "flour": 90.0, "books": 10.0, "kerosene": 30.0,
	}


func _build_extra_nav() -> void:
	# Harbour Wharf Promenade (`z = 10.0`, `x = -635..+105`) bridging all 11 quays, 5 harbour warehouses,
	# 4 boatsheds, slipway, and 3 fish-curing racks to the Lake Gate & north avenues (`z = 60..165`)
	_add_nav_polyline([
		Vector2(-635.0, 14.0), Vector2(-560.0, 14.0), Vector2(-440.0, 10.0), Vector2(-346.0, 10.0),
		Vector2(-260.0, 10.0), Vector2(-150.0, 10.0), Vector2(-54.0, 10.0), Vector2(11.0, 10.0),
		Vector2(54.0, 10.0), Vector2(95.0, 10.0),
	])
	for cx: float in [-520.0, -380.0, -205.0, 11.1, 88.0]:
		_add_nav_polyline([Vector2(cx, 10.0), Vector2(cx, 85.0), Vector2(cx, 158.0)])
	# Harbour Mole spur out to the Lake Qiblai Lighthouse (`50, -274`)
	_add_nav_polyline([Vector2(-314.0, 10.0), Vector2(-314.0, -274.0), Vector2(50.0, -274.0)], 24.0)
	# Forbidden City internal courtyard connectors (`x = 320..480, z = 1030..1180`)
	_add_nav_polyline([Vector2(325.0, 1040.0), Vector2(401.0, 1040.0), Vector2(465.0, 1040.0)])
	_add_nav_polyline([Vector2(330.0, 1080.0), Vector2(401.0, 1080.0), Vector2(426.0, 1080.0), Vector2(468.0, 1080.0)])
	_add_nav_polyline([Vector2(325.0, 1150.0), Vector2(401.0, 1150.0), Vector2(465.0, 1150.0)])


func _register_extra_places() -> void:
	# Walk-in Palace Audience Pavilion of the Sultan's Heir inside the Forbidden City (`426.0, 1079.7`)
	var hc := XaGihonTown.HEIR_PAVILION_XZ
	var spots: Array = []
	for k in range(10):
		spots.append(hc + Vector2(-8.5 - float(k / 5) * 1.4, (float(k % 5) - 2.0) * 1.5))
	_open_place("gh.hall.heir", "palace", hc + Vector2(-8.2, 0.0), spots, ["WORK", "SOCIALIZE", "RELAX", "EAT"], 6,
		"Audience Pavilion of the Sultan's Heir", true)


func _extra_furnish_records() -> Array:
	var datum := float((laid.get("frame", {}) as Dictionary).get("datum_m", -780.48))
	var hc := XaGihonTown.HEIR_PAVILION_XZ
	var fy: float = _gh(hc.x, hc.y) + 0.45 if ground != null else datum + 52.45
	return XaGihonTown.heir_pavilion_prop_records(datum, fy)


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	# Forbidden City landmarks & Heir's Domain venues
	if id == "gh.fc.mint" or k == "xa_mint_hall":
		return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "shop": ["coin", "goldwork"], "lines": GhWorks.LINES["sultans_mint"]}
	if id == "gh.fc.treasury" or k == "xa_treasury":
		return {"kind": "store", "acts": ["WORK"], "hours": [6, 20], "posts": 6, "store": true, "keep": {"gold": 5.0, "coin": 10.0, "opal": 14.0, "moonglass": 8.0}}
	if id == "gh.fc.assessors" or k == "xa_assessors_hall":
		return {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 19], "posts": 8}
	if id == "gh.fc.commandant":
		return {"kind": "palace", "acts": ["SLEEP", "EAT", "RELAX", "WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6}
	if id == "gh.fc.tears":
		return {"kind": "court", "acts": ["SLEEP", "EAT", "WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6}
	if id == "gh.goldsmiths":
		return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tools", "goldwork"], "lines": GhWorks.LINES["armory_forge"]}
	match k:
		"xa_harbour_quay":
			# 4 quays run Lake Qiblai fishing stages; the remaining 7 are harbour barge market depots
			if absi(id.hash()) % 3 == 0:
				return {"kind": "harbour", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [5, 21], "outdoor": true, "shop": ["fish"], "lines": GhWorks.LINES["lake_fishery"]}
			return {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 22], "posts": 6, "outdoor": true, "shop": ["fish", "salted-fish", "bread", "grain", "fruit", "salt"]}
		"xa_boatshed", "xa_slip":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "shop": ["fish"], "lines": GhWorks.LINES["lake_fishery"]}
		"xa_fish_racks":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true, "shop": ["salted-fish"], "lines": GhWorks.LINES["harbour_curing"]}
		"xa_smithy":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tools", "goldwork"], "lines": GhWorks.LINES["armory_forge"]}
		"xa_workshop":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "shop": ["bread", "flour"], "lines": GhWorks.LINES["bazaar_bakery"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["dyed-cloth", "brocade"], "lines": GhWorks.LINES["golden_tears_loom"]}
		"xa_shops":
			if absi(id.hash()) % 5 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [5, 20], "shop": ["bread", "flour", "grain", "fruit"], "lines": GhWorks.LINES["bazaar_bakery"]}
			return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [7, 21], "posts": 2, "shop": ["bread", "grain", "fruit", "fish", "salted-fish", "tea", "salt"]}
		"xa_shop_turk_a":
			return {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 2, "shop": ["dyed-cloth", "brocade", "books", "tea", "bread"]}
		"xa_shop_turk_b":
			return {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 2, "shop": ["grain", "bread", "salted-fish", "salt", "tools", "kerosene"]}
		"xa_teahouse":
			return {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [7, 24], "posts": 2, "shop": ["tea", "bread", "fruit"]}
		"xa_harbour_warehouse", "xa_warehouse":
			return {"kind": "store", "acts": ["WORK"], "hours": [6, 20], "posts": 5, "store": true}
		"xa_granary":
			return {"kind": "store", "acts": ["WORK"], "hours": [6, 19], "posts": 4, "store": true, "keep": {"grain": 320.0}}
		"xa_customs_house":
			return {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [6, 20], "posts": 4}
		"xa_barracks":
			return {"kind": "guard", "acts": ["SLEEP", "EAT", "WORK"], "hours": [0, 24], "posts": 6}
		"xa_muster":
			return {"kind": "guard", "acts": ["WORK", "SOCIALIZE"], "hours": [6, 20], "posts": 6, "outdoor": true}
		"xa_watch", "xa_slate_gate", "xa_fort_gate":
			return GUARD
		"xa_lighthouse", "xa_generator":
			return {"kind": "yard", "acts": ["WORK"], "hours": [6, 20], "posts": 2}
		"xa_bath":
			return {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 3}
		"xa_grand_temple_gold", "xa_monastery_white", "xa_monastery_violet", "xa_temple":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 6}
	if GREAT.has(k):
		return GREAT_HOUSE
	return HOUSE


func _tier_for_place(p: Dictionary, i: int) -> String:
	var id := str(p.get("id", ""))
	var k := str(p.get("key", ""))
	if id == "gh.fc.commandant" or id == "gh.hall.heir":
		return "sultan_court" if i % 2 == 0 else "vizier"
	if id == "gh.fc.tears":
		return "house_golden_tears"
	if id in ["gh.fc.mint", "gh.fc.treasury", "gh.fc.assessors"]:
		return "mint_assessor"
	if k in ["xa_barracks", "xa_watch", "xa_fort_gate", "xa_slate_gate"]:
		return "askari" if i % 3 != 0 else "hired_musketeer"
	if k in ["xa_grand_temple_gold", "xa_monastery_white", "xa_monastery_violet", "xa_temple"]:
		return "priest"
	if k in ["xa_harbour_quay", "xa_boatshed", "xa_slip", "xa_fish_racks"]:
		return "lake_boatman"
	if GREAT.has(k):
		return "rich" if i % 4 != 0 else "sultan_court"
	if k.begins_with("xa_shop") or k == "xa_workshop" or k == "xa_smithy":
		return "guild"
	return "town"
