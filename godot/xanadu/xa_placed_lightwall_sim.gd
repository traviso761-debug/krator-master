extends "res://xanadu/xa_placed_city_sim.gd"
## Open-World Lightwall / Laitwal City Simulation (`slaitwal0001`, 4-Band Tungang Glazier Cliff-Wall & Sinter-Lake Bench Town)
## mounted in `res://xanadu_open.tscn --drawn` via `res://xanadu/xa_lightwall_mount.gd` on `res://data/lightwall/town-laid.json`.
## Connects all 4 vertical Tungang Glazier cliff bands (`z = -305..-278`, `gz-adit`, `gz-glass-shop`, `gz-vein-gallery`,
## `gz-stair`, `gz-cell`, `gz-house`) with the foot plaza (`GlazierGlassworksAssayHall` & Fifth Customs House), terraced
## bench town, 20 `xa_farm` farmhouses, and Sinter Lake cove quays, trading rough opal, moonglass, window-glass, lenses,
## and cut gems with Opal Valley hamlets, Gihon (the Sultan's Heir's Fifth Assay), Erehwon, and Theodiga.

const LwWorks := preload("res://lightwall/lw_works.gd")
const KPersonRef := preload("res://krator/sim/town/kperson.gd")

const NO_PLACE := ["gz-stair", "gz-wheel-walk", "gz-lotus-pond"]

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GREAT_HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GREAT := ["xa_rich_a", "xa_rich_b", "xa_rich_c", "xa_andean_rich"]
const GUARD := {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 3, "outdoor": true}

const SUPPLIERS := [
	{
		"id": "sinter_cove_barge",
		"name": "Opal Valley Sinter-Shore Hamlets Provision Barge",
		"by": "barge",
		"water_z": 540.0,
		"purse": 1250.0,
		"buys": ["window-glass", "glass", "tools", "dyed-cloth", "bread"],
	},
	{
		"id": "gihon_fifth_west",
		"name": "Gihon Heir's Fifth Assay & Bullion Mule Train",
		"by": "train",
		"gate": Vector2(-760.0, -120.0),
		"x": [-INF, -160.0],
		"purse": 1800.0,
		"buys": ["opal", "moonglass", "gems", "lenses", "window-glass"],
	},
	{
		"id": "erehwon_bazaar_south",
		"name": "Erehwon & Theodiga Optical & Glazier Caravan",
		"by": "train",
		"gate": Vector2(0.0, 400.0),
		"x": [-160.0, 180.0],
		"purse": 1650.0,
		"buys": ["moonglass", "lenses", "window-glass", "opal", "gems", "dyed-cloth"],
	},
	{
		"id": "opal_valley_east",
		"name": "East Opal Valley Silica & Charcoal Mule Train",
		"by": "train",
		"gate": Vector2(760.0, -120.0),
		"x": [180.0, INF],
		"purse": 1350.0,
		"buys": ["tools", "window-glass", "glass", "dyed-cloth", "bread", "fish"],
	},
]


static func adapt(plan: Dictionary, height_fn: Callable, px: Array = [1055.0, 1525.0]) -> Array:
	var T := Town.new()
	T.laid = plan.duplicate()
	var datum := float((plan.get("frame", {}) as Dictionary).get("datum_m", -112.0))
	var lots: Array = []
	var auto_i := 0
	for L_v: Variant in (plan.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk):
			continue
		if not L.has("id") or str(L.get("id", "")) == "":
			L["id"] = "lw.lot.%d" % auto_i
		auto_i += 1
		L["y"] = datum + float(L.get("y", 0.0))
		lots.append(L)
	T.laid["lots"] = lots
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": datum - 0.2}, "px": px}
	return [T, G]


func _init() -> void:
	census = 4500
	max_embodied_people = 980
	opening_treasury = 44000.0


func get_settlement_slug() -> String:
	return "lightwall"

func get_city_title() -> String:
	return "Lightwall"

func get_default_polity() -> String:
	return LwWorks.POLITY

func get_names_map() -> Dictionary:
	return LwWorks.NAMES

func get_goods() -> Array:
	return LwWorks.GOODS

func get_food() -> Array:
	return LwWorks.FOOD

func get_diet() -> Dictionary:
	return {"bread": 0.26, "fish": 0.16, "grain": 0.14, "salted-fish": 0.08, "fruit": 0.10}

func get_meal_kg() -> float:
	return LwWorks.MEAL

func get_price() -> Dictionary:
	return LwWorks.PRICE

func get_kg_m3() -> Dictionary:
	return LwWorks.KG_M3

func get_spoil() -> Dictionary:
	return LwWorks.SPOIL

func get_govern() -> Dictionary:
	return LwWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return LwWorks.GOVERN_POLICY

func get_tiers() -> Array:
	return ["glazier_mara", "koldlod_miner", "town", "guild", "rich", "askari", "priest", "twohorns_factor", "lake_boatman"]

func get_pack_fauna() -> String:
	return "strongbow_basalt_mule"

func get_pack_tack(beast_idx: int) -> Array:
	return ["Slot_Tack_LavaTubePack"] if beast_idx % 2 == 0 else ["Slot_Tack_TwoHornsSupply"]

func get_pack_kg() -> float:
	return 210.0

func get_caravan_buys() -> Array:
	return ["moonglass", "opal", "lenses", "window-glass", "gems", "glass", "tools", "dyed-cloth", "bread"]

func get_suppliers() -> Array:
	return SUPPLIERS

func get_harbour_depot_keys() -> Array:
	return ["xa_quay"]

func get_depot_keys() -> Array:
	return ["xa_shops", "xa_shop_turk_a", "xa_shop_turk_b", "xa_warehouse", "qb_caravanserai", "qb_monastery", "xa_house_turk_a", "gz-front"]

func get_store_seed() -> Dictionary:
	return {"grain": 240.0, "salt": 30.0, "tea": 18.0, "charcoal": 65.0, "fuelwood": 95.0}

func get_raw_seed() -> Dictionary:
	return {
		"silica-sand": 85.0, "alkali": 42.0, "opal": 14.0, "glass": 38.0,
		"rough-gems": 12.0, "iron": 36.0, "timber": 24.0, "cloth": 40.0,
		"dye-tropical": 5.0, "flour": 85.0, "gold": 1.5,
	}


func _build_extra_nav() -> void:
	# Walkways along all 4 vertical Tungang Glazier cliff-wall galleries (`z = -278, -287, -296, -305`)
	for wb_v: Variant in (laid.get("wall_bands", []) as Array):
		var wb: Dictionary = wb_v
		var bz := float(wb.get("z", -278.0))
		var half := float(wb.get("half", 340.0))
		_add_nav_polyline([Vector2(-half, bz), Vector2(0.0, bz), Vector2(half, bz)], 16.0)
	# Vertical stair flights (`gz-stair` at `x = 0`, plus wing ladders at `x = ±190, ±380`) down to `foot_street` (`z = -269`) and plaza (`z = -238..-204`)
	for sx: float in [-380.0, -190.0, 0.0, 190.0, 380.0]:
		_add_nav_polyline([
			Vector2(sx, -305.0), Vector2(sx, -296.0), Vector2(sx, -287.0),
			Vector2(sx, -278.0), Vector2(sx, -269.0), Vector2(sx, -238.0), Vector2(sx, -196.0),
		], 9.0)
	# Sinter Lake cove shore & quay connectors (`z = 400..445`)
	_add_nav_polyline([Vector2(-180.0, 400.0), Vector2(0.0, 424.0), Vector2(180.0, 400.0)], 16.0)


func _register_extra_places() -> void:
	# Walk-in Glazier Glassworks & Fifth Assay Hall (`(0.0, -238.0)`) on the foot plaza
	var ac := Vector2(0.0, -238.0)
	var spots: Array = []
	for k in range(10):
		spots.append(ac + Vector2((float(k % 5) - 2.0) * 1.6, 8.2 + float(k / 5) * 1.4))
	_open_place("lw.hall.assay", "court", ac + Vector2(0.0, 8.0), spots, ["WORK", "SOCIALIZE", "RELAX"], 6,
		"Glazier Glassworks & Fifth Assay Hall", true)

	var bp := Vector2(0.0, 12.0)
	var bp_spots: Array = []
	for k2 in range(10):
		bp_spots.append(bp + Vector2((float(k2 % 5) - 2.0) * 2.8, (float(k2 / 5) - 0.5) * 3.2))
	_open_place("lw.plaza.bazaar", "court", bp, bp_spots, ["WORK", "SOCIALIZE", "RELAX"], 6,
		"Laitwal Bench Bazaar Promenade", true)

	var cp := Vector2(0.0, 404.0)
	var cp_spots: Array = []
	for k3 in range(10):
		cp_spots.append(cp + Vector2((float(k3 % 5) - 2.0) * 3.2, (float(k3 / 5) - 0.5) * 3.2))
	_open_place("lw.plaza.cove", "harbour", cp, cp_spots, ["WORK", "SOCIALIZE"], 5,
		"Sinter Lake Quay Forecourt", true)


func _extra_furnish_records() -> Array:
	var ay := _gh(0.0, -238.0) + 0.45
	return [
		{"place": "lw.hall.assay", "room": "lw.hall.assay", "key": "xanadu_court_council_table", "x": -3.2, "y": ay, "z": -239.4, "ry": 0.0},
		{"place": "lw.hall.assay", "room": "lw.hall.assay", "key": "xanadu_court_council_table", "x": 3.2, "y": ay, "z": -239.4, "ry": 0.0},
	]


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	match k:
		"gz-adit", "gz-dark-adit":
			return {"kind": "works", "acts": ["WORK"], "hours": [6, 19], "shop": ["opal"], "lines": LwWorks.LINES["opal_adit"]}
		"gz-glass-shop":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 20],
				"shop": ["moonglass", "glass", "window-glass"], "lines": LwWorks.LINES["glazier_moonglass"]}
		"gz-vein-gallery":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["lenses", "gems"], "lines": LwWorks.LINES["vein_lapidary"]}
		"gz-register-room", "xa_customs_house":
			return {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [6, 20], "posts": 5}
		"gz-tea-hall", "xa_teahouse":
			return {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [7, 23], "posts": 3,
				"shop": ["tea", "bread", "fruit"]}
		"gz-monks-house":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 4}
		"gz-front":
			# Cliff-gallery provision & Glazier craft stalls distributed across all 4 vertical Tungang bands
			if absi(id.hash()) % 12 == 0:
				return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 21], "posts": 2,
					"store": true, "shop": ["bread", "grain", "fish", "salted-fish", "fruit", "tea", "glass", "opal"]}
			return HOUSE
		"gz-cell", "gz-house":
			return HOUSE
		"xa_house_turk_a":
			# Neighborhood upper-bench baker-grocer stalls serving the north residential villas (`z = -184..-8`)
			if absi(id.hash()) % 3 == 0:
				return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 21], "posts": 2,
					"store": true, "shop": ["bread", "grain", "fish", "salted-fish", "fruit", "tea", "window-glass"]}
			return HOUSE
		"qb_monastery":
			return {"kind": "temple", "acts": ["SLEEP", "EAT", "BUY", "SOCIALIZE", "RELAX", "WORK"], "hours": [0, 24],
				"posts": 3, "store": true, "shop": ["bread", "grain", "fruit", "tea"]}
		"xa_farm":
			return {"kind": "works", "acts": ["SLEEP", "EAT", "BUY", "WORK"], "hours": [0, 24], "outdoor": true,
				"shop": ["grain"], "lines": LwWorks.LINES["bench_farm"]}
		"xa_workshop":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
					"shop": ["bread", "flour"], "lines": LwWorks.LINES["bench_bakery"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18],
				"shop": ["tools", "dyed-cloth"], "lines": LwWorks.LINES["bench_forge"]}
		"xa_shops", "xa_shop_turk_a", "xa_shop_turk_b":
			return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 21], "posts": 2,
				"shop": ["bread", "grain", "fish", "salted-fish", "fruit", "tea", "window-glass", "tools", "dyed-cloth"]}
		"xa_warehouse":
			return {"kind": "store", "acts": ["WORK"], "hours": [6, 20], "posts": 4, "store": true,
				"keep": {"silica-sand": 70.0, "alkali": 35.0, "opal": 12.0, "glass": 30.0, "grain": 180.0}}
		"qb_caravanserai":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 5,
				"store": true, "shop": ["bread", "grain", "salted-fish", "tea", "window-glass"]}
		"xa_quay":
			return {"kind": "harbour", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 22], "posts": 6, "outdoor": true,
				"store": true, "shop": ["fish", "bread", "grain", "salted-fish", "fruit", "salt"]}
		"xa_boatshed":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "shop": ["fish"], "lines": LwWorks.LINES["sinter_fishery"]}
		"xa_barracks":
			return {"kind": "guard", "acts": ["SLEEP", "EAT", "WORK"], "hours": [0, 24], "posts": 5}
		"xa_watch":
			return GUARD
	if GREAT.has(k):
		return GREAT_HOUSE
	return HOUSE


func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if k.begins_with("gz-"):
		return "glazier_mara" if i % 2 == 0 else "koldlod_miner"
	if k in ["xa_barracks", "xa_watch", "xa_customs_house"]:
		return "askari"
	if k == "qb_caravanserai":
		return "twohorns_factor"
	if GREAT.has(k):
		return "rich" if i % 2 == 0 else "guild"
	var pool := ["town", "town", "guild", "glazier_mara", "koldlod_miner", "askari", "twohorns_factor"]
	return pool[i % pool.size()]


func person(ci: int) -> Dictionary:
	var c: Dictionary = citizens[ci]
	var parents: Array = []
	if str(c["age"]) == "child":
		for id: String in (_hh(c)["members"] as Array).slice(0, 2):
			var pidx := int(id.get_slice(".", 2))
			if pidx != ci:
				parents.append(person(pidx))
	var home_p: Dictionary = places.get(str(c.get("home", "")), {})
	var name_cult := "tungang" if str(home_p.get("key", "")).begins_with("gz-") else ""
	return KPersonRef.of(get_settlement_slug(), c, parents, name_cult)
