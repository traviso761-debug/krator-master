extends "res://xanadu/xa_placed_city_sim.gd"
## Open-World Qiblai City Simulation (`skm4jjo2vl`, Sacred Eight-Spoke Mandala Pilgrimage Metropolis & West Oilfield Enclave)
## mounted in `res://xanadu_open.tscn --drawn` via `res://xanadu/xa_qiblai_mount.gd` on `res://data/lower-lake-survey/qiblai-laid.json`.
## Runs Qiblai's Saffron Spoke monastery printing houses, Temple Mountain & kora shrines, chandleries, goldsmiths, looms,
## potteries, and bakeries under `"qiblai"` polity alongside the licensed Yuni Company West Oilfield pumpjacks & refinery
## under `"yuni"` polity (`deep_drilling` + `chemistry_3`), supplied by Lake Qiblai barges at the East Ghats and
## `bactrian-camel` `KBeast` pilgrimage/trade caravans at all four cardinal Mandala gates.

const QbWorks := preload("res://qiblai/qb_works.gd")
const KPersonRef := preload("res://krator/sim/town/kperson.gd")

const NO_PLACE := [
	"qb_wall", "qb_wall_corner", "qb_terrace_stair", "qb_kora_arcade", "qb_chorten",
	"prop_pipe_rack", "prop_drum_stack", "ind_oil_tank", "civic_bell_tower",
]
const CHAPEL_KEYS := ["crimson", "saffron", "gold", "green", "turquoise", "blue", "violet", "white"]

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GREAT_HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX", "WORK"], "hours": [0, 24], "posts": 4}
const GREAT := ["qb_mod_rich", "qb_row_rich", "xa_rich_a", "xa_rich_c"]
const GUARD := {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 3, "outdoor": true}

## Comparative-advantage inter-city trade routes linking Qiblai with Lower Lake & Vale hamlets, Gihon (Sultan's Heir's Mint),
## Theodiga & Erehwon, Strongbow & Longsong monasteries, and West Oilfield Yuni tankers:
const SUPPLIERS := [
	{
		"id": "east_ghats_lake",
		"name": "Lower Lake Hamlets & Gihon Provision Barge",
		"by": "barge",
		"water_z": 0.0,
		"purse": 1400.0,
		"buys": ["kerosene", "books", "almanacs", "candles", "pottery", "dyed-cloth", "bread"],
	},
	{
		"id": "north_gate_gihon",
		"name": "Gihon & Lower Lake Hamlets North Gate Camel Train",
		"by": "train",
		"gate": Vector2(0.0, -801.5),
		"z": [-INF, -220.0],
		"purse": 1550.0,
		"buys": ["books", "almanacs", "kerosene", "lubricant", "candles", "goldwork", "dyed-cloth"],
	},
	{
		"id": "east_gate_theodiga",
		"name": "Theodiga & Erehwon East Gate Pilgrim Caravan",
		"by": "train",
		"gate": Vector2(801.5, 0.0),
		"x": [220.0, INF],
		"z": [-220.0, 260.0],
		"purse": 1650.0,
		"buys": ["books", "almanacs", "kerosene", "candles", "goldwork", "pottery", "tools"],
	},
	{
		"id": "south_gate_longsong",
		"name": "Longsong, Oidong & Strongbow South Serai Camel Train",
		"by": "train",
		"gate": Vector2(-40.0, 905.0),
		"z": [260.0, INF],
		"purse": 1700.0,
		"buys": ["kerosene", "books", "almanacs", "candles", "dyed-cloth", "tools", "bread"],
	},
	{
		"id": "west_gate_yuni",
		"name": "West Oilfield & Kirstabal Vale Camel Caravan",
		"by": "train",
		"gate": Vector2(-804.0, 0.0),
		"x": [-INF, 220.0],
		"z": [-220.0, 260.0],
		"purse": 1500.0,
		"buys": ["kerosene", "petrol", "lubricant", "bitumen", "books", "tools", "bread"],
	},
]


static func adapt(plan: Dictionary, height_fn: Callable, px: Array = [922.0, 1605.0]) -> Array:
	var T := Town.new()
	T.laid = plan.duplicate()
	var datum := float((plan.get("frame", {}) as Dictionary).get("datum_m", -780.48))
	var lots: Array = []
	var auto_i := 0
	for arr_k: String in ["lots", "ll_lots", "extra_lots", "grand_chapels"]:
		for L_v: Variant in (plan.get(arr_k, []) as Array):
			var L: Dictionary = (L_v as Dictionary).duplicate()
			var bk := base_key(str(L.get("key", "")))
			if NO_PLACE.has(bk):
				continue
			if arr_k == "grand_chapels" or CHAPEL_KEYS.has(bk):
				L["kit"] = "xanadu"
				L["key"] = "xa_temple_grand"
				if not L.has("w"):
					L["w"] = 24.0
				if not L.has("d"):
					L["d"] = 28.0
			if not L.has("id") or str(L.get("id", "")) == "":
				L["id"] = "qb.%s.%d" % [arr_k, auto_i]
			auto_i += 1
			L["y"] = datum + float(L.get("y", 0.0))
			lots.append(L)
	T.laid["lots"] = lots
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": datum}, "px": px}
	return [T, G]


func _init() -> void:
	census = 18000
	max_embodied_people = 1400
	opening_treasury = 62000.0


func get_settlement_slug() -> String:
	return "qiblai"

func get_city_title() -> String:
	return "Qiblai"

func get_default_polity() -> String:
	return QbWorks.POLITY

func get_polity_for(L: Dictionary, _role: Dictionary) -> String:
	var kit := str(L.get("kit", ""))
	var id := str(L.get("id", ""))
	if kit in ["locus", "yuni"] or id.begins_with("oil:"):
		return QbWorks.POLITY_YUNI
	return QbWorks.POLITY

func get_names_map() -> Dictionary:
	return QbWorks.NAMES

func get_goods() -> Array:
	return QbWorks.GOODS

func get_food() -> Array:
	return QbWorks.FOOD

func get_diet() -> Dictionary:
	return {"bread": 0.28, "grain": 0.14, "salted-fish": 0.12, "fruit": 0.12}

func get_meal_kg() -> float:
	return QbWorks.MEAL

func get_price() -> Dictionary:
	return QbWorks.PRICE

func get_kg_m3() -> Dictionary:
	return QbWorks.KG_M3

func get_spoil() -> Dictionary:
	return QbWorks.SPOIL

func get_govern() -> Dictionary:
	return QbWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return QbWorks.GOVERN_POLICY

func get_tiers() -> Array:
	return [
		"monk_crimson", "monk_beacon", "monk_viridian", "monk_iridescent",
		"monk_azure", "monk_violet_storm", "monk_white_lily", "priest",
		"town", "guild", "rich", "askari", "serai_keeper", "twohorns_factor",
		"guild_goldsmith", "craft_wheelwright_qiblai", "hired_musketeer",
	]

func get_pool_cultures() -> Array:
	return ["xanadu", "xanadu", "xanadu", "yuni"]

func get_pack_fauna() -> String:
	return "bactrian-camel"

func get_pack_tack(beast_idx: int) -> Array:
	return ["Slot_Tack_XanaduCaravan"] if beast_idx % 2 == 0 else ["Slot_Tack_YuniGuild"]

func get_pack_kg() -> float:
	return 260.0

func get_caravan_buys() -> Array:
	return ["books", "almanacs", "kerosene", "candles", "goldwork", "dyed-cloth", "pottery", "tools", "bread"]

func get_suppliers() -> Array:
	return SUPPLIERS

func get_harbour_depot_keys() -> Array:
	return ["qb_ghats"]

func get_depot_keys() -> Array:
	return ["qb_shop_row", "qb_gate_market_half", "qb_caravanserai", "qb_hostel", "qb_treasury", "locus_warehouse"]

func get_store_seed() -> Dictionary:
	return {"grain": 280.0, "salt": 35.0, "tea": 24.0, "charcoal": 55.0, "fuelwood": 110.0}

func get_raw_seed() -> Dictionary:
	return {
		"hemp": 65.0, "potash": 18.0, "cookingoil": 32.0, "paper": 36.0, "ink": 8.0,
		"beeswax": 42.0, "cordage": 14.0, "gold": 3.2, "iron": 42.0, "timber": 28.0,
		"cloth": 48.0, "dye-tropical": 6.0, "clay": 75.0, "flour": 95.0, "oil": 80.0,
	}


func _build_extra_nav() -> void:
	# Cardinal mandala axes through all 4 terraced wall gates & Temple Mountain summit `(0, 0)`
	_add_nav_polyline([
		Vector2(0.0, -810.0), Vector2(0.0, -480.0), Vector2(0.0, -263.0),
		Vector2(0.0, -155.0), Vector2(0.0, 0.0), Vector2(0.0, 155.0),
		Vector2(0.0, 371.0), Vector2(0.0, 620.0), Vector2(-30.0, 920.0),
	], 16.0)
	_add_nav_polyline([
		Vector2(-1135.0, 20.0), Vector2(-1020.0, 20.0), Vector2(-865.0, 0.0),
		Vector2(-480.0, 0.0), Vector2(-155.0, 0.0), Vector2(0.0, 0.0),
		Vector2(155.0, 0.0), Vector2(480.0, 0.0), Vector2(802.0, 0.0), Vector2(1024.0, 0.0),
	], 16.0)
	# Temple Mountain summit ring & 4 diagonal monastery spokes
	_add_nav_polyline([
		Vector2(-105.0, -105.0), Vector2(105.0, -105.0), Vector2(105.0, 105.0),
		Vector2(-105.0, 105.0), Vector2(-105.0, -105.0),
	], 14.0)
	for sgn: Vector2 in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		_add_nav_polyline([Vector2.ZERO, sgn * 214.0, sgn * 420.0, sgn * 560.0], 18.0)
	# West Oilfield north/south well-pad & worker-camp spurs (`x = -1130..-960`, `z = -280..+290`)
	_add_nav_polyline([
		Vector2(-1060.0, -280.0), Vector2(-1060.0, -180.0), Vector2(-1020.0, 20.0),
		Vector2(-1060.0, 180.0), Vector2(-1060.0, 285.0),
	], 16.0)
	_add_nav_polyline([Vector2(-1130.0, 195.0), Vector2(-1040.0, 195.0), Vector2(-955.0, 195.0)], 16.0)
	_add_nav_polyline([Vector2(-1072.0, 64.0), Vector2(-1045.0, 46.0), Vector2(-1020.0, 20.0)], 14.0)
	_add_nav_polyline([Vector2(-60.0, 919.0), Vector2(-38.0, 912.0), Vector2(0.0, 802.0)], 16.0)


func _register_extra_places() -> void:
	var sp := Vector2(0.0, 328.0)
	var sp_spots: Array = []
	for k in range(12):
		sp_spots.append(sp + Vector2((float(k % 4) - 1.5) * 4.2, (float(k / 4) - 1.0) * 4.5))
	_open_place("qb.plaza.south_spoke", "temple", sp, sp_spots, ["WORK", "SOCIALIZE", "RELAX"], 6,
		"South Mandala Gate Market & Pilgrim Kora Plaza", true)

	var oy := Vector2(-1042.0, 46.0)
	var oy_spots: Array = []
	for k2 in range(10):
		oy_spots.append(oy + Vector2((float(k2 % 5) - 2.0) * 3.2, (float(k2 / 5) - 0.5) * 3.6))
	_open_place("qb.plaza.oil_yard", "yard", oy, oy_spots, ["WORK", "SOCIALIZE"], 6,
		"oil:yuni_refinery_yard", true)

	var sc := Vector2(-36.0, 914.0)
	var sc_spots: Array = []
	for k3 in range(10):
		sc_spots.append(sc + Vector2((float(k3 % 5) - 2.0) * 3.4, (float(k3 / 5) - 0.5) * 3.8))
	_open_place("qb.plaza.south_serai", "court", sc, sc_spots, ["WORK", "SOCIALIZE", "RELAX"], 6,
		"South Gate Caravanserai Forecourt", true)


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	match k:
		"ind_pumpjack":
			# Run 4 south-pad pumpjacks near the Yuni Oil Camp (`oil:house*` at `z = +175`) on `oil_deep` and leave north automatic beam-pumps unmanned
			if id in ["oil:well6", "oil:well7", "oil:well8", "oil:well10"]:
				return {"kind": "works", "acts": ["WORK"], "hours": [6, 19], "outdoor": true, "lines": QbWorks.LINES["yuni_oil_well"]}
			return {"kind": "yard", "acts": ["SOCIALIZE"], "hours": [6, 19], "posts": 0, "outdoor": true}
		"ind_refinery":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 20], "shop": ["kerosene", "petrol", "lubricant", "bitumen"], "lines": QbWorks.LINES["yuni_refinery"]}
		"locus_warehouse", "trade_fuel_station":
			return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [6, 20], "posts": 5, "store": true,
				"shop": ["kerosene", "oil", "lubricant", "bread", "grain"], "keep": {"oil": 90.0, "kerosene": 70.0}}
		"qb_treasury":
			return {"kind": "store", "acts": ["WORK"], "hours": [6, 20], "posts": 6, "store": true,
				"keep": {"gold": 4.0, "goldwork": 3.0, "books": 24.0, "kerosene": 60.0}}
		"qb_hall_decree":
			return {"kind": "works", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 19], "shop": ["books", "almanacs", "paper"], "lines": QbWorks.LINES["saffron_press"]}
		"qb_monastery":
			return {"kind": "works", "acts": ["BUY", "WORK", "SOCIALIZE", "RELAX"], "hours": [5, 21], "shop": ["books", "almanacs", "paper"], "lines": QbWorks.LINES["saffron_press"]}
		"qb_monastery_half":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 19], "shop": ["books", "almanacs"], "lines": QbWorks.LINES["saffron_press"]}
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 4}
		"qb_bakery":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "shop": ["bread", "flour"], "lines": QbWorks.LINES["mandala_bakery"]}
		"qb_guild_spice", "qb_brewhouse":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "shop": ["candles", "tea"], "lines": QbWorks.LINES["temple_chandlery"]}
			return {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [7, 23], "posts": 2, "shop": ["tea", "bread", "fruit"]}
		"qb_guild_gold":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["goldwork", "tools"], "lines": QbWorks.LINES["gold_guild"]}
			return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [7, 20], "posts": 2, "shop": ["goldwork", "tools", "candles", "books"]}
		"qb_weaver":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["dyed-cloth"], "lines": QbWorks.LINES["spoke_weaver"]}
		"qb_workshop", "qb_tannery", "qb_guild_mason":
			if k == "qb_workshop" and absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["pottery"], "lines": QbWorks.LINES["spoke_pottery"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tools"], "lines": [["tools", 3, "forge", "hand"]]}
		"qb_shop_row", "qb_butcher", "qb_gate_market_half":
			return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 21], "posts": 2,
				"shop": ["bread", "grain", "fruit", "salted-fish", "tea", "candles", "kerosene", "books", "pottery"]}
		"qb_caravanserai", "qb_hostel":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 4,
				"store": true, "shop": ["bread", "grain", "salted-fish", "tea", "kerosene"]}
		"qb_ghats":
			return {"kind": "harbour", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 22], "posts": 6, "outdoor": true,
				"store": true, "shop": ["bread", "grain", "salted-fish", "fruit", "salt", "kerosene"]}
		"hl_rus_mercenary_bourse", "qb_court_house", "civic_geomancer_chapterhouse", "civic_school":
			return {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 20], "posts": 5}
		"qb_bath", "civic_bathhouse":
			return {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 2}
		"qb_temple", "xa_temple_grand", "qb_gate_temple":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 5}
		"qb_shrine", "qb_great_wheel", "qb_wheel_house":
			# Keep major wheel-houses staffed and the 367 small kora shrines open social/prayer stops without over-allocating posts
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"] if k != "qb_shrine" else ["SOCIALIZE", "RELAX"],
				"hours": [5, 22], "posts": 2 if k != "qb_shrine" else 0, "outdoor": k == "qb_shrine"}
		"qb_meditation_garden", "xa_garden":
			return {"kind": "shade", "acts": ["SOCIALIZE", "RELAX"], "hours": [5, 22], "posts": 0, "outdoor": true}
		"qb_wall_gate", "park_gatehouse":
			return GUARD
		"ind_generator_house", "qb_guild_lodge":
			return {"kind": "yard", "acts": ["WORK", "SOCIALIZE"], "hours": [6, 20], "posts": 2}
	if GREAT.has(k):
		return GREAT_HOUSE
	return HOUSE


func _people_culture_for_place(p: Dictionary, _i: int) -> String:
	var id := str(p.get("id", ""))
	var nm := str(p.get("name", ""))
	var lot: Dictionary = p.get("lot", {})
	if id.begins_with("oil:") or id == "qb.plaza.oil_yard" or nm.begins_with("oil:") or str(lot.get("kit", "")) in ["locus", "yuni"]:
		return "yuni"
	return "xanadu"


func _tier_for_place(p: Dictionary, i: int) -> String:
	var id := str(p.get("id", ""))
	var k := str(p.get("key", ""))
	if _people_culture_for_place(p, i) == "yuni":
		var yuni_tiers := ["trade", "peasant", "geomancer", "trooper", "yuni_hero_qiblai_legate"]
		return yuni_tiers[i % yuni_tiers.size()]
	if id == "qb.venue.mercenary_bourse":
		return "hired_musketeer"
	if k in ["qb_monastery", "qb_monastery_half", "qb_temple", "xa_temple_grand"]:
		var monks := [
			"monk_crimson", "monk_beacon", "monk_viridian", "monk_iridescent",
			"monk_azure", "monk_violet_storm", "monk_white_lily", "priest",
		]
		return monks[i % monks.size()]
	if k in ["qb_caravanserai", "qb_hostel"]:
		return "serai_keeper" if i % 2 == 0 else "twohorns_factor"
	if k == "qb_guild_gold":
		return "guild_goldsmith"
	if GREAT.has(k):
		return "rich" if i % 3 == 0 else "priest"
	var pool := [
		"town", "town", "guild", "monk_beacon", "monk_crimson",
		"monk_viridian", "priest", "askari", "serai_keeper", "craft_wheelwright_qiblai",
	]
	return pool[i % pool.size()]


func person(ci: int) -> Dictionary:
	var c: Dictionary = citizens[ci]
	var parents: Array = []
	if str(c["age"]) == "child":
		for id: String in (_hh(c)["members"] as Array).slice(0, 2):
			var pidx := int(id.get_slice(".", 2))
			if pidx != ci:
				parents.append(person(pidx))
	var name_cult := "yuni" if str(c.get("home", "")).begins_with("oil:") else ""
	return KPersonRef.of(get_settlement_slug(), c, parents, name_cult)
