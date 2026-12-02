extends Node3D
## Longsong Monastery Economy, Double-Entry Ledger, Hauling Carts & Pack Caravans
## (modeled on Skywatch's sw_sim_layer.gd & Esper's es_sim_layer.gd):
##   - 16 canonical Oidong/Order goods with dynamic scarcity pricing (72 h EMA memory, 0.7x..1.6x)
##   - Strict closed double-entry ledger: opening + made + imported - exported - consumed - spoiled = closing
##     (residual == 0.00000 across all places + vehicles in transit; treasury booked identically)
##   - Workshops & recipes: Printing House (bark_paper + pine_ink -> sutras, chronicles), Refectory
##     (barley + butter + tea_bricks + salt -> tsampa, butter_tea), Gardens/Orchard harvest,
##     Assembly/Vault butter-lamp & incense consumption
##   - 5 regional trade caravans (Xanadu Tea Train, Darling Paper Convoy, High Rift Salt Train,
##     Order Diplomatic Envoy Train, Pilgrim Supply Train) with real 3D yaks, mules, horses & carts
##     from godot/data/vehicles/{fauna,carts-sleds}.glb (0 placeholder boxes, >= 4.8 m sequential headway)
##   - 6 local hauling carts driving bay-to-bay; idle carts wait in the Caravanserai Cart Yard
##     (except the hand cart, which waits beside the Printing House).

const VehiclesLoader := preload("res://krator/vehicles_loader.gd")

const ALL_GOODS := [
	"barley", "butter", "tea_bricks", "salt", "yak_wool", "bark_paper",
	"pine_ink", "incense", "lamp_oil", "timber", "charcoal",
	"tsampa", "butter_tea", "sutras", "chronicles", "relic_seals",
	"reagents", "clockwork", "order_gear", "mini_procrastinator",
]

const BASE_PRICE := {
	"barley": 0.45, "butter": 1.40, "tea_bricks": 2.60, "salt": 0.85,
	"yak_wool": 1.50, "bark_paper": 1.80, "pine_ink": 2.20, "incense": 2.40,
	"lamp_oil": 1.65, "timber": 0.70, "charcoal": 0.65, "tsampa": 0.90,
	"butter_tea": 1.25, "sutras": 5.50, "chronicles": 12.00, "relic_seals": 18.00,
	"reagents": 14.00, "clockwork": 28.00, "order_gear": 22.00, "mini_procrastinator": 180.00,
}

const PRICE_MEMORY_H := 72.0
const PRICE_MIN := 0.7
const PRICE_MAX := 1.6
const PRICE_SHORT := 1.3
const CARAVAN_HEADWAY := 5.8  # metres between animals/vehicles in file (>= 4.8 m rule)
const CART_SPEED_M_MIN := 68.0
const CARAVAN_SPEED_M_MIN := 52.0
const SLICE_MIN := 5.0

# 5 canonical trade trains arriving along the valley approach road to the Caravanserai
const CARAVAN_TRADE := {
	"xanadu_tea_train": {
		"name": "Xanadu Sultanate Tea & Oil Train",
		"period_h": 18.0, "phase_h": 2.0, "beasts": 6, "beast_proto": "yak", "cart_proto": "hl_rep_wagon",
		"in": {"tea_bricks": 24.0, "salt": 30.0, "lamp_oil": 28.0, "pine_ink": 14.0},
		"out": ["sutras", "chronicles", "yak_wool"],
	},
	"darling_paper_convoy": {
		"name": "Darling Bark-Paper & Timber Convoy",
		"period_h": 16.0, "phase_h": 6.0, "beasts": 5, "beast_proto": "mule", "cart_proto": "hl_rep_farm_cart",
		"in": {"bark_paper": 36.0, "barley": 65.0, "timber": 22.0},
		"out": ["tsampa", "incense", "sutras"],
	},
	"highrift_salt_train": {
		"name": "High Rift Salt & Wool Train",
		"period_h": 22.0, "phase_h": 10.0, "beasts": 5, "beast_proto": "yak", "cart_proto": "scyvoi_cart_supply",
		"in": {"salt": 35.0, "yak_wool": 26.0, "butter": 28.0, "charcoal": 30.0},
		"out": ["butter_tea", "chronicles", "tsampa"],
	},
	"order_envoy_train": {
		"name": "Order Diplomatic & Relic Envoy",
		"period_h": 24.0, "phase_h": 13.0, "beasts": 4, "beast_proto": "horse", "cart_proto": "xanadu_court_palanquin",
		"in": {"incense": 20.0, "lamp_oil": 18.0, "tea_bricks": 12.0},
		"out": ["chronicles", "relic_seals"],
	},
	"pilgrim_supply_train": {
		"name": "Oidong Valley Pilgrim Supply Train",
		"period_h": 14.0, "phase_h": 4.0, "beasts": 4, "beast_proto": "mule", "cart_proto": "hl_rep_farm_cart",
		"in": {"barley": 55.0, "butter": 20.0, "charcoal": 25.0},
		"out": ["sutras", "incense"],
	},
	"rare_devisers_exchange": {
		"name": "Rare Devisers Artifact & Reagent Convoy (Theodiga)",
		"period_h": 28.0, "phase_h": 11.0, "beasts": 4, "beast_proto": "mule", "cart_proto": "scyvoi_cart_supply",
		"in": {"reagents": 18.0, "lamp_oil": 14.0},
		"out": ["clockwork", "chronicles", "order_gear"],
	},
}

# Special event caravans: Gifts of Fealty (tribute from subordinate houses/hamlets) & Gifts of Esteem (sovereign patrons)
const SPECIAL_CARAVAN_EVENTS := {
	"gifts_of_fealty": {
		"name": "Gifts of Fealty Tribute Train",
		"kind": "fealty",
		"donors": [
			"Oidong Valley Hamlets (Shingkha & Serpo)", "Keepwell at Talia",
			"White Gills Hermitage", "Singing Gjar Outpost", "Qiblai Eighth-Order Treasury",
		],
		"period_h": 36.0, "phase_h": 8.0, "beasts": 6, "beast_proto": "yak", "cart_proto": "hl_rep_wagon",
		"in": {"barley": 80.0, "butter": 35.0, "lamp_oil": 40.0, "yak_wool": 30.0, "bark_paper": 25.0},
		"tribute_silver": 420.0,
		"news_region": "oidong_valley",
		"news_summary": "Tribute census, White Gills crossing rumours, and Qiblai eighth-order revenue share delivered in fealty.",
	},
	"gifts_of_esteem": {
		"name": "Gifts of Esteem Diplomatic Train",
		"kind": "esteem",
		"donors": [
			"Xanadu Prismatic Orders", "Yuni Geomancers (via Shingkha Lodge)",
			"Skywatch Observatory Priory", "Izani Imperial Chancery",
			"Hykkousoi Archon of Ys", "Dalab Genepriests",
		],
		"period_h": 48.0, "phase_h": 14.0, "beasts": 5, "beast_proto": "horse", "cart_proto": "xanadu_court_palanquin",
		"in": {"incense": 32.0, "pine_ink": 24.0, "tea_bricks": 30.0, "relic_seals": 6.0},
		"tribute_silver": 650.0,
		"news_region": "xanadu_prismatic",
		"news_summary": "Sovereign & Prismatic Order envoy delivered Gifts of Esteem with diplomatic dispatches and trade assurances.",
	},
}

# Printing House chapterhouse dispatch destinations (ROOMS.md §2.2 + Qiblai)
const CHAPTERHOUSE_CRATES := ["Yuni", "Iziz", "Dalab", "Ys", "Verge", "Keepwell", "Qiblai"]

# Economic depots & workshops in the monastery's page frame
const DEPOT_DEFS := {
	"caravanserai": {"name": "The Caravanserai", "kind": "serai", "pos": Vector3(148.0, -7.5, -172.0), "bay": Vector3(140.0, -7.5, -162.0), "cap": 900.0},
	"serai_cart_yard": {"name": "Caravanserai Cart Yard", "kind": "yard", "pos": Vector3(132.0, -7.5, -186.0), "bay": Vector3(132.0, -7.5, -186.0), "cap": 0.0},
	"granary": {"name": "The Great Granary & Stores", "kind": "store", "pos": Vector3(58.0, -7.5, -126.0), "bay": Vector3(52.0, -7.5, -138.0), "cap": 1400.0},
	"gardens": {"name": "The Kitchen Gardens", "kind": "farm", "pos": Vector3(146.0, -7.5, -28.0), "bay": Vector3(128.0, -7.5, -42.0), "cap": 450.0,
		"harvest": {"barley": 4.5, "bark_paper": 1.2}},
	"orchard": {"name": "The Ward's Orchard", "kind": "farm", "pos": Vector3(-146.0, -7.5, -28.0), "bay": Vector3(-126.0, -7.5, -44.0), "cap": 400.0,
		"harvest": {"butter": 1.6, "timber": 1.8}},
	"printing_house": {"name": "The Printing House & Scriptorium", "kind": "workshop", "pos": Vector3(-152.0, -7.5, -134.0), "bay": Vector3(-136.0, -7.5, -134.0), "cap": 500.0,
		"recipes": [
			{"in": {"bark_paper": 2.0, "pine_ink": 0.5}, "out": {"sutras": 1.5}, "per_hour": 3.5},
			{"in": {"bark_paper": 3.0, "pine_ink": 1.0, "lamp_oil": 0.4}, "out": {"chronicles": 1.0}, "per_hour": 1.4},
		]},
	"refectory": {"name": "The Refectory Kitchens", "kind": "workshop", "pos": Vector3(36.0, -7.5, -62.0), "bay": Vector3(28.0, -7.5, -72.0), "cap": 600.0,
		"recipes": [
			{"in": {"barley": 4.0, "butter": 1.0, "salt": 0.4}, "out": {"tsampa": 4.8}, "per_hour": 6.0},
			{"in": {"tea_bricks": 1.0, "butter": 1.2, "salt": 0.3, "charcoal": 0.8}, "out": {"butter_tea": 3.5}, "per_hour": 5.0},
		]},
	"market": {"name": "The Ward Market & Tea Houses", "kind": "market", "pos": Vector3(84.0, -7.5, -88.0), "bay": Vector3(72.0, -7.5, -94.0), "cap": 550.0},
	"assembly": {"name": "The Great Assembly & Shrines", "kind": "temple", "pos": Vector3(0.0, -7.5, -18.0), "bay": Vector3(12.0, -7.5, -24.0), "cap": 300.0,
		"recipes": [
			{"in": {"incense": 0.6, "lamp_oil": 0.4}, "out": {"relic_seals": 0.25}, "per_hour": 0.8},
		]},
	# Light, highly skilled artisanal craftsmanship (no heavy industry): clockwork, operative gear, & finicky mini-procrastinators
	"restoration_halls": {"name": "Restoration Halls & Artisans' Bench", "kind": "artisan", "pos": Vector3(-118.0, -7.5, -112.0), "bay": Vector3(-106.0, -7.5, -116.0), "cap": 280.0,
		"recipes": [
			{"in": {"timber": 1.0, "lamp_oil": 0.5, "reagents": 0.6}, "out": {"clockwork": 0.7}, "per_hour": 0.9},
			{"in": {"yak_wool": 1.5, "pine_ink": 0.4, "reagents": 0.3}, "out": {"order_gear": 0.8}, "per_hour": 0.9},
			{"in": {"clockwork": 2.0, "reagents": 1.5, "relic_seals": 0.5}, "out": {"mini_procrastinator": 0.15}, "per_hour": 0.35},
		]},
}

# Waypoints along the valley approach road & ward avenues (page frame)
const APPROACH_ROAD := [
	Vector3(0.0, -7.5, -340.0),
	Vector3(0.0, -7.5, -275.0),
	Vector3(0.0, -7.5, -225.0),
	Vector3(0.0, -7.5, -196.0), # Great Gate
	Vector3(24.0, -7.5, -184.0),
	Vector3(82.0, -7.5, -176.0),
	Vector3(140.0, -7.5, -170.0), # Caravanserai dock
]

var monastery: RefCounted = null
var root: Node3D = null
var depots := {}        # id -> Dictionary (stock, cap, pos, bay, kind, ...)
var prices := {}        # good -> float
var stock_ema := {}     # good -> float
var ledger := {}        # opening, made, imported, exported, consumed, spoiled
var money := {"treasury": 2400.0, "opening": 2400.0, "revenue": 0.0, "expense": 0.0}
var carts: Array = []
var caravans: Array = []
var clock_min := 780.0  # starts at 13:00 day 0
var _slice_acc := 0.0
var _vloader: RefCounted = null
var ops_wing: Node3D = null # optional ov_monastery_ops.gd receiver for caravan news & special events
var special_event_log: Array = []
var info_trade_log: Array = []
var qiblai_remit_accum_h := 0.0
var _crate_seq := 0

var metrics := {
	"loaded": false,
	"goods_count": 0,
	"depots": 0,
	"carts": 0,
	"carts_waiting_serai": 0,
	"caravans_active": 0,
	"caravan_arrivals": 0,
	"caravan_trades": 0,
	"caravan_departures": 0,
	"gifts_of_fealty_received": 0,
	"gifts_of_esteem_received": 0,
	"qiblai_revenue_shares": 0,
	"qiblai_silver_received": 0.0,
	"info_trades_completed": 0,
	"expeditions_outfitted": 0,
	"chapterhouse_crates_sent": 0,
	"clockwork_crafted": 0.0,
	"order_gear_crafted": 0.0,
	"mini_procrastinators_crafted": 0.0,
	"sutras_printed": 0.0,
	"chronicles_printed": 0.0,
	"meals_served": 0.0,
	"ledger_res": 0.0,
	"treasury_res": 0.0,
	"min_veh_sep": 999.0,
	"box_vehicles_vis": 0,
}


func setup(p_monastery: RefCounted, start_hour: float = 13.0) -> bool:
	monastery = p_monastery
	if monastery == null or monastery.get("node") == null:
		return false
	root = Node3D.new()
	root.name = "MonasteryEconomy"
	(monastery.get("node") as Node3D).add_child(root)
	clock_min = start_hour * 60.0

	_init_depots_and_stocks()
	_init_prices_and_ledger()
	_load_vehicle_prototypes()
	_spawn_carts()
	_spawn_initial_caravans()

	metrics["loaded"] = true
	metrics["goods_count"] = ALL_GOODS.size()
	metrics["depots"] = depots.size()
	metrics["carts"] = carts.size()
	_refresh_vehicle_visuals()
	return true


func _init_depots_and_stocks() -> void:
	for id: String in DEPOT_DEFS.keys():
		var d: Dictionary = (DEPOT_DEFS[id] as Dictionary).duplicate(true)
		var stk := {}
		for g: String in ALL_GOODS:
			stk[g] = 0.0
		d["id"] = id
		d["stock"] = stk
		depots[id] = d

	# Seed realistic initial monastery holdings
	var seed_map := {
		"granary": {"barley": 240.0, "butter": 90.0, "tea_bricks": 75.0, "salt": 110.0, "lamp_oil": 85.0, "charcoal": 120.0, "timber": 70.0, "yak_wool": 60.0},
		"printing_house": {"bark_paper": 80.0, "pine_ink": 35.0, "lamp_oil": 20.0, "sutras": 32.0, "chronicles": 12.0},
		"refectory": {"barley": 60.0, "butter": 32.0, "tea_bricks": 24.0, "salt": 18.0, "charcoal": 30.0, "tsampa": 70.0, "butter_tea": 55.0},
		"market": {"tsampa": 45.0, "butter_tea": 35.0, "incense": 28.0, "sutras": 16.0, "yak_wool": 22.0, "salt": 24.0},
		"caravanserai": {"barley": 50.0, "tea_bricks": 30.0, "salt": 30.0, "sutras": 20.0, "chronicles": 8.0, "yak_wool": 30.0, "bark_paper": 24.0},
		"assembly": {"incense": 40.0, "lamp_oil": 45.0, "relic_seals": 14.0},
		"restoration_halls": {"timber": 24.0, "lamp_oil": 18.0, "yak_wool": 22.0, "pine_ink": 12.0, "reagents": 28.0, "relic_seals": 8.0, "clockwork": 10.0, "order_gear": 8.0, "mini_procrastinator": 1.0},
		"gardens": {"barley": 30.0, "bark_paper": 14.0},
		"orchard": {"butter": 16.0, "timber": 20.0},
	}
	for pid: String in seed_map.keys():
		var stk: Dictionary = (depots[pid] as Dictionary)["stock"]
		var sm: Dictionary = seed_map[pid]
		for g: String in sm.keys():
			stk[g] = float(sm[g])


func _init_prices_and_ledger() -> void:
	var holdings := get_total_holdings()
	ledger = {"opening": {}, "made": {}, "imported": {}, "exported": {}, "consumed": {}, "spoiled": {}}
	for g: String in ALL_GOODS:
		var h := float(holdings[g])
		(ledger["opening"] as Dictionary)[g] = h
		(ledger["made"] as Dictionary)[g] = 0.0
		(ledger["imported"] as Dictionary)[g] = 0.0
		(ledger["exported"] as Dictionary)[g] = 0.0
		(ledger["consumed"] as Dictionary)[g] = 0.0
		(ledger["spoiled"] as Dictionary)[g] = 0.0
		prices[g] = float(BASE_PRICE[g])
		stock_ema[g] = maxf(10.0, h)


func _load_vehicle_prototypes() -> void:
	_vloader = VehiclesLoader.new()
	_vloader.bevel = false
	_vloader.only_protos = {
		"fauna:yak#0": true,
		"fauna:mule#0": true,
		"fauna:horse#0": true,
		"carts-sleds:hl_rep_wagon#0": true,
		"carts-sleds:hl_rep_farm_cart#0": true,
		"carts-sleds:hl_rep_hand_cart#0": true,
		"carts-sleds:scyvoi_cart_supply#0": true,
		"carts-sleds:xanadu_court_palanquin#0": true,
	}
	_vloader.ensure_collection("fauna")
	_vloader.ensure_collection("carts-sleds")


func _make_vehicle_node(col: String, key: String, label: String) -> Node3D:
	var holder := Node3D.new()
	holder.name = label
	if _vloader != null:
		var proto: Dictionary = _vloader.call("get_proto", col, key, 0)
		if not proto.is_empty():
			var surfs: Array = proto.get("surfaces", [])
			for i in range(surfs.size()):
				var s: Dictionary = surfs[i]
				var mesh: Mesh = s.get("mesh") as Mesh
				if mesh == null:
					continue
				var mi := MeshInstance3D.new()
				mi.mesh = mesh
				var mat: Material = s.get("material") as Material
				if mat != null:
					mi.material_override = mat
				holder.add_child(mi)
	root.add_child(holder)
	return holder


func _spawn_carts() -> void:
	# 6 local hauling carts; index 4 is the hand cart (stays near Printing House, as in Skywatch)
	var specs := [
		{"id": "cart_0", "proto": "hl_rep_wagon", "home": "granary", "cap": 24.0, "hand": false},
		{"id": "cart_1", "proto": "hl_rep_farm_cart", "home": "gardens", "cap": 18.0, "hand": false},
		{"id": "cart_2", "proto": "hl_rep_farm_cart", "home": "orchard", "cap": 18.0, "hand": false},
		{"id": "cart_3", "proto": "scyvoi_cart_supply", "home": "market", "cap": 20.0, "hand": false},
		{"id": "cart_4", "proto": "hl_rep_hand_cart", "home": "printing_house", "cap": 10.0, "hand": true},
		{"id": "cart_5", "proto": "hl_rep_wagon", "home": "caravanserai", "cap": 24.0, "hand": false},
	]
	for i in range(specs.size()):
		var sp: Dictionary = specs[i]
		var wait_bay := _cart_wait_bay(i, bool(sp["hand"]))
		var node := _make_vehicle_node("carts-sleds", str(sp["proto"]), "LocalCart_%d" % i)
		node.position = wait_bay
		var cargo := {}
		for g: String in ALL_GOODS:
			cargo[g] = 0.0
		carts.append({
			"idx": i, "id": str(sp["id"]), "proto": str(sp["proto"]), "home": str(sp["home"]),
			"cap": float(sp["cap"]), "hand": bool(sp["hand"]), "node": node,
			"state": "idle_serai" if not bool(sp["hand"]) else "idle_home",
			"at_place": "serai_cart_yard" if not bool(sp["hand"]) else "printing_house",
			"src": "", "dst": "", "good": "", "qty": 0.0, "cargo": cargo,
			"route": [wait_bay], "route_len": 0.0, "depart_min": clock_min, "arrive_min": clock_min,
			"pos": wait_bay, "yaw": 0.0,
		})


func _cart_wait_bay(idx: int, is_hand: bool) -> Vector3:
	if is_hand:
		return Vector3(-136.0, -7.5, -138.0)
	# Dedicated Caravanserai Cart Yard bays spaced 6.5 m apart (>= 4.8 m headway)
	return Vector3(122.0 + float(idx) * 6.5, -7.5, -188.0)


func _spawn_initial_caravans() -> void:
	# Spawn 2 active caravans on the approach road immediately so the valley feels alive on frame 1
	var keys := CARAVAN_TRADE.keys()
	for i in range(keys.size()):
		var cid := str(keys[i])
		var spec: Dictionary = CARAVAN_TRADE[cid]
		var animals: Array = []
		var n_b := int(spec["beasts"])
		for b in range(n_b):
			var col := "carts-sleds" if b == n_b - 1 else "fauna"
			var pkey := str(spec["cart_proto"]) if b == n_b - 1 else str(spec["beast_proto"])
			var nd := _make_vehicle_node(col, pkey, "Caravan_%s_%d" % [cid, b])
			nd.visible = false
			animals.append(nd)
		var state := "approach" if i == 0 else ("docked" if i == 1 else "away")
		var start_m := clock_min - (8.0 if i == 0 else 25.0)
		var cv := {
			"id": cid, "name": str(spec["name"]), "spec": spec, "lane": i, "special": "",
			"state": state, "state_min": start_m, "next_min": clock_min + float(spec["phase_h"]) * 60.0,
			"traded": false, "animals": animals, "positions": [],
		}
		caravans.append(cv)
		if state == "docked":
			metrics["caravan_arrivals"] = int(metrics["caravan_arrivals"]) + 1

	# Register the two special event caravans (Gifts of Fealty & Gifts of Esteem)
	var sp_idx := keys.size()
	for ev_id: String in SPECIAL_CARAVAN_EVENTS.keys():
		var spec: Dictionary = SPECIAL_CARAVAN_EVENTS[ev_id]
		var animals: Array = []
		var n_b := int(spec["beasts"])
		for b in range(n_b):
			var col := "carts-sleds" if b == n_b - 1 else "fauna"
			var pkey := str(spec["cart_proto"]) if b == n_b - 1 else str(spec["beast_proto"])
			var nd := _make_vehicle_node(col, pkey, "SpecialCaravan_%s_%d" % [ev_id, b])
			nd.visible = false
			animals.append(nd)
		caravans.append({
			"id": ev_id, "name": str(spec["name"]), "spec": spec, "lane": sp_idx, "special": str(spec["kind"]),
			"donor_idx": 0, "state": "away", "state_min": clock_min,
			"next_min": clock_min + float(spec["phase_h"]) * 60.0,
			"traded": false, "animals": animals, "positions": [],
		})
		sp_idx += 1


## Trigger a Gifts of Fealty or Gifts of Esteem special event caravan immediately (starts approaching on the road)
func trigger_special_caravan(event_id: String) -> bool:
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["id"]) == event_id:
			cv["state"] = "approach"
			cv["state_min"] = clock_min
			cv["traded"] = false
			return true
	return false


func step(dt_sec: float, sim_min_per_sec: float = 0.5) -> void:
	if not bool(metrics["loaded"]) or dt_sec <= 0.0:
		return
	var dmin := dt_sec * sim_min_per_sec
	clock_min += dmin
	_slice_acc += dmin
	while _slice_acc >= SLICE_MIN:
		_slice_acc -= SLICE_MIN
		_step_economy_slice(SLICE_MIN)
	_step_carts()
	_step_caravans()
	_refresh_vehicle_visuals()


## Advance economic production, consumption, carts & caravans by `hours` (for headless tests & time skips)
func advance_hours(hours: float) -> void:
	var rem := hours * 60.0
	while rem > 0.0:
		var dt_m := minf(SLICE_MIN, rem)
		clock_min += dt_m
		_step_economy_slice(dt_m)
		_step_carts()
		_step_caravans()
		rem -= dt_m
	_refresh_vehicle_visuals()


func _step_economy_slice(dt_min: float) -> void:
	var dt_h := dt_min / 60.0
	# 1. Harvests & Workshop Recipes (strictly booked in ledger["made"] and ledger["consumed"])
	for pid: String in depots.keys():
		var d: Dictionary = depots[pid]
		var stk: Dictionary = d["stock"]
		if d.has("harvest"):
			var harv: Dictionary = d["harvest"]
			for g: String in harv.keys():
				var amt := float(harv[g]) * dt_h
				stk[g] = float(stk[g]) + amt
				(ledger["made"] as Dictionary)[g] = float((ledger["made"] as Dictionary)[g]) + amt
		if d.has("recipes"):
			for r_v: Variant in (d["recipes"] as Array):
				var r: Dictionary = r_v
				var rate := float(r["per_hour"]) * dt_h
				var inp: Dictionary = r["in"]
				var out: Dictionary = r["out"]
				var scale := 1.0
				for ig: String in inp.keys():
					var need := float(inp[ig]) * rate
					if need > 1e-6:
						scale = minf(scale, float(stk[ig]) / need)
				if scale <= 0.01:
					continue
				for ig: String in inp.keys():
					var used := float(inp[ig]) * rate * scale
					stk[ig] = maxf(0.0, float(stk[ig]) - used)
					(ledger["consumed"] as Dictionary)[ig] = float((ledger["consumed"] as Dictionary)[ig]) + used
				for og: String in out.keys():
					var prod := float(out[og]) * rate * scale
					stk[og] = float(stk[og]) + prod
					(ledger["made"] as Dictionary)[og] = float((ledger["made"] as Dictionary)[og]) + prod
					if og == "sutras":
						metrics["sutras_printed"] = float(metrics["sutras_printed"]) + prod
					elif og == "chronicles":
						metrics["chronicles_printed"] = float(metrics["chronicles_printed"]) + prod
					elif og == "clockwork":
						metrics["clockwork_crafted"] = float(metrics["clockwork_crafted"]) + prod
					elif og == "order_gear":
						metrics["order_gear_crafted"] = float(metrics["order_gear_crafted"]) + prod
					elif og == "mini_procrastinator":
						metrics["mini_procrastinators_crafted"] = float(metrics["mini_procrastinators_crafted"]) + prod

	# 2. Monastery Daily Consumption (1,494 residents eating tsampa & butter_tea; shrines burning lamp_oil & incense)
	var ref_stk: Dictionary = (depots["refectory"] as Dictionary)["stock"]
	var asm_stk: Dictionary = (depots["assembly"] as Dictionary)["stock"]
	var consume_plan := [
		[ref_stk, "tsampa", 12.0 * dt_h],
		[ref_stk, "butter_tea", 9.0 * dt_h],
		[asm_stk, "lamp_oil", 1.8 * dt_h],
		[asm_stk, "incense", 1.4 * dt_h],
	]
	for cp: Array in consume_plan:
		var stk: Dictionary = cp[0]
		var g: String = str(cp[1])
		var take := minf(float(stk[g]), float(cp[2]))
		if take > 0.0:
			stk[g] = float(stk[g]) - take
			(ledger["consumed"] as Dictionary)[g] = float((ledger["consumed"] as Dictionary)[g]) + take
			if g == "tsampa":
				metrics["meals_served"] = float(metrics["meals_served"]) + take * 3.0

	# 3. Dynamic Scarcity Pricing (72 h EMA memory, matching Skywatch)
	var holdings := get_total_holdings()
	var alpha := clampf(dt_h / PRICE_MEMORY_H, 0.0, 0.25)
	for g: String in ALL_GOODS:
		var h := float(holdings[g])
		stock_ema[g] = lerpf(float(stock_ema[g]), maxf(5.0, h), alpha)
		var ratio := clampf(float(stock_ema[g]) / maxf(1.0, h), PRICE_MIN, PRICE_MAX)
		prices[g] = float(BASE_PRICE[g]) * ratio

	# 4. Qiblai 8-Orders Revenue Share (the Order of Historians is one of the 8 Orders of Qiblai; remitted every 12 h)
	qiblai_remit_accum_h += dt_h
	if qiblai_remit_accum_h >= 12.0:
		qiblai_remit_accum_h -= 12.0
		var share := 185.0
		money["treasury"] = float(money["treasury"]) + share
		money["revenue"] = float(money["revenue"]) + share
		metrics["qiblai_revenue_shares"] = int(metrics["qiblai_revenue_shares"]) + 1
		metrics["qiblai_silver_received"] = float(metrics["qiblai_silver_received"]) + share
		if ops_wing != null and ops_wing.has_method("ingest_qiblai_remittance"):
			ops_wing.call("ingest_qiblai_remittance", share)

	# 5. Dispatch idle carts
	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		if str(ct["state"]) in ["idle_serai", "idle_home"]:
			_dispatch_idle_cart(ct)


## Trade curated intelligence (SEEN / INFERRED dossiers from ov_monastery_ops.gd) to visiting delegates
## (Xanadu Prismatic Orders, Qiblai delegates, Yuni Geomancers, Skywatch, Izani/Hykkousoi) in exchange for
## silver and/or rare goods — strictly booked into the closed double-entry ledger (0.000000 residual).
func trade_information_with_delegate(delegate_id: String, dossier_summary: String, silver_gain: float = 120.0, goods_in: Dictionary = {}) -> Dictionary:
	var serai_stk: Dictionary = (depots["caravanserai"] as Dictionary)["stock"]
	if silver_gain > 0.0:
		money["treasury"] = float(money["treasury"]) + silver_gain
		money["revenue"] = float(money["revenue"]) + silver_gain
	for g: String in goods_in.keys():
		if not serai_stk.has(g):
			continue
		var qty := float(goods_in[g])
		if qty > 0.0:
			serai_stk[g] = float(serai_stk[g]) + qty
			(ledger["imported"] as Dictionary)[g] = float((ledger["imported"] as Dictionary)[g]) + qty
	metrics["info_trades_completed"] = int(metrics["info_trades_completed"]) + 1
	var rec := {"delegate": delegate_id, "dossier": dossier_summary, "silver": silver_gain, "goods": goods_in.duplicate(), "clock_min": clock_min}
	info_trade_log.append(rec)
	if info_trade_log.size() > 80:
		info_trade_log.pop_front()
	return rec


## Outfit a global expedition with real monastery provisions (strictly booked in ledger["consumed"])
func outfit_expedition(exp_id: String, provisions: Dictionary = {"tsampa": 4.0, "butter_tea": 3.0, "chronicles": 1.0}) -> bool:
	var ref_stk: Dictionary = (depots["refectory"] as Dictionary)["stock"]
	var prt_stk: Dictionary = (depots["printing_house"] as Dictionary)["stock"]
	var asm_stk: Dictionary = (depots["assembly"] as Dictionary)["stock"]
	for g: String in provisions.keys():
		var need := float(provisions[g])
		var src := ref_stk if g in ["tsampa", "butter_tea"] else (prt_stk if g in ["sutras", "chronicles"] else asm_stk)
		var take := minf(float(src.get(g, 0.0)), need)
		if take > 0.0:
			src[g] = float(src[g]) - take
			(ledger["consumed"] as Dictionary)[g] = float((ledger["consumed"] as Dictionary)[g]) + take
	metrics["expeditions_outfitted"] = int(metrics["expeditions_outfitted"]) + 1
	return true


func _dispatch_idle_cart(ct: Dictionary) -> void:
	# Canonical hauling routes matching Longsong's supply chain
	var routes := [
		["gardens", "granary", "barley", 12.0],
		["gardens", "printing_house", "bark_paper", 6.0],
		["orchard", "granary", "butter", 6.0],
		["orchard", "granary", "timber", 8.0],
		["granary", "refectory", "barley", 14.0],
		["granary", "refectory", "butter", 6.0],
		["granary", "refectory", "tea_bricks", 5.0],
		["granary", "refectory", "salt", 4.0],
		["granary", "refectory", "charcoal", 8.0],
		["granary", "assembly", "lamp_oil", 6.0],
		["caravanserai", "printing_house", "bark_paper", 8.0],
		["caravanserai", "printing_house", "pine_ink", 5.0],
		["caravanserai", "granary", "barley", 16.0],
		["caravanserai", "granary", "tea_bricks", 8.0],
		["caravanserai", "granary", "salt", 10.0],
		["caravanserai", "granary", "lamp_oil", 8.0],
		["caravanserai", "assembly", "incense", 6.0],
		["printing_house", "caravanserai", "sutras", 8.0],
		["printing_house", "caravanserai", "chronicles", 4.0],
		["printing_house", "market", "sutras", 5.0],
		["refectory", "market", "tsampa", 10.0],
		["refectory", "market", "butter_tea", 8.0],
		["assembly", "caravanserai", "relic_seals", 3.0],
	]
	for r: Array in routes:
		var src_id: String = str(r[0])
		var dst_id: String = str(r[1])
		var g: String = str(r[2])
		var thresh: float = float(r[3])
		if bool(ct["hand"]) and src_id != "printing_house" and dst_id != "printing_house":
			continue
		var s_stk: Dictionary = (depots[src_id] as Dictionary)["stock"]
		var d_stk: Dictionary = (depots[dst_id] as Dictionary)["stock"]
		if float(s_stk[g]) >= thresh and float(d_stk[g]) < thresh * 3.5:
			var qty := minf(float(ct["cap"]), float(s_stk[g]) * 0.5)
			if qty >= 2.0:
				ct["src"] = src_id
				ct["dst"] = dst_id
				ct["good"] = g
				ct["qty"] = qty
				_route_cart_to(ct, (depots[src_id] as Dictionary)["bay"] as Vector3, "to_pickup")
				return

	# Idle cart with no work waits in the Caravanserai Cart Yard (except hand cart near Printing House)
	var target_wait := "printing_house" if bool(ct["hand"]) else "serai_cart_yard"
	if str(ct["at_place"]) != target_wait:
		_route_cart_to(ct, _cart_wait_bay(int(ct["idx"]), bool(ct["hand"])), "to_wait")


func _route_cart_to(ct: Dictionary, dest: Vector3, next_state: String) -> void:
	var p0: Vector3 = ct["pos"]
	var mid := Vector3(0.5 * (p0.x + dest.x), -7.5, minf(p0.z, dest.z) - 8.0)
	var pts := [p0, mid, dest]
	var total_len := p0.distance_to(mid) + mid.distance_to(dest)
	ct["route"] = pts
	ct["route_len"] = maxf(0.1, total_len)
	ct["depart_min"] = clock_min
	ct["arrive_min"] = clock_min + maxf(0.5, total_len / CART_SPEED_M_MIN)
	ct["state"] = next_state


func _step_carts() -> void:
	var waiting_serai := 0
	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		var st := str(ct["state"])
		if st in ["to_pickup", "to_deliver", "to_wait"]:
			var t0 := float(ct["depart_min"])
			var t1 := float(ct["arrive_min"])
			var u := clampf((clock_min - t0) / maxf(0.01, t1 - t0), 0.0, 1.0)
			var pts: Array = ct["route"]
			var sample := _sample_polyline(pts, u)
			ct["pos"] = sample["pos"]
			ct["yaw"] = sample["yaw"]
			if u >= 1.0:
				if st == "to_pickup":
					var s_stk: Dictionary = (depots[str(ct["src"])] as Dictionary)["stock"]
					var g := str(ct["good"])
					var take := minf(float(ct["qty"]), float(s_stk[g]))
					s_stk[g] = float(s_stk[g]) - take
					(ct["cargo"] as Dictionary)[g] = float((ct["cargo"] as Dictionary)[g]) + take
					ct["at_place"] = str(ct["src"])
					_route_cart_to(ct, (depots[str(ct["dst"])] as Dictionary)["bay"] as Vector3, "to_deliver")
				elif st == "to_deliver":
					var d_stk: Dictionary = (depots[str(ct["dst"])] as Dictionary)["stock"]
					var cg: Dictionary = ct["cargo"]
					for g: String in ALL_GOODS:
						var q := float(cg[g])
						if q > 0.0:
							d_stk[g] = float(d_stk[g]) + q
							cg[g] = 0.0
					ct["at_place"] = str(ct["dst"])
					ct["state"] = "idle_home" if bool(ct["hand"]) else "idle_serai"
					_dispatch_idle_cart(ct)
				elif st == "to_wait":
					ct["at_place"] = "printing_house" if bool(ct["hand"]) else "serai_cart_yard"
					ct["state"] = "idle_home" if bool(ct["hand"]) else "idle_serai"
		if str(ct["state"]) == "idle_serai" and str(ct["at_place"]) == "serai_cart_yard":
			waiting_serai += 1
	metrics["carts_waiting_serai"] = waiting_serai


func _step_caravans() -> void:
	var active := 0
	var road_len := _polyline_len(APPROACH_ROAD)
	var travel_min := road_len / CARAVAN_SPEED_M_MIN
	var dock_dur := 45.0

	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		var st := str(cv["state"])
		var spec: Dictionary = cv["spec"]
		if st == "away":
			if clock_min >= float(cv["next_min"]):
				cv["state"] = "approach"
				cv["state_min"] = clock_min
				cv["traded"] = false
		elif st == "approach":
			active += 1
			if clock_min - float(cv["state_min"]) >= travel_min:
				cv["state"] = "docked"
				cv["state_min"] = clock_min
				metrics["caravan_arrivals"] = int(metrics["caravan_arrivals"]) + 1
		elif st == "docked":
			active += 1
			if not bool(cv["traded"]):
				_execute_caravan_trade(cv)
				cv["traded"] = true
			if clock_min - float(cv["state_min"]) >= dock_dur:
				cv["state"] = "depart"
				cv["state_min"] = clock_min
				metrics["caravan_departures"] = int(metrics["caravan_departures"]) + 1
		elif st == "depart":
			active += 1
			if clock_min - float(cv["state_min"]) >= travel_min:
				cv["state"] = "away"
				cv["next_min"] = clock_min + float(spec["period_h"]) * 60.0
	metrics["caravans_active"] = active


func _execute_caravan_trade(cv: Dictionary) -> void:
	var spec: Dictionary = cv["spec"]
	var serai_stk: Dictionary = (depots["caravanserai"] as Dictionary)["stock"]
	var imports: Dictionary = spec["in"]
	var sp_kind := str(cv.get("special", ""))
	if sp_kind != "":
		# Gifts of Fealty / Gifts of Esteem: zero-cost tribute/gift imports + silver endowment (strictly closed ledger!)
		for g: String in imports.keys():
			var qty := float(imports[g])
			serai_stk[g] = float(serai_stk[g]) + qty
			(ledger["imported"] as Dictionary)[g] = float((ledger["imported"] as Dictionary)[g]) + qty
		var silver := float(spec.get("tribute_silver", 0.0))
		if silver > 0.0:
			money["treasury"] = float(money["treasury"]) + silver
			money["revenue"] = float(money["revenue"]) + silver
		var donors: Array = spec.get("donors", ["Allied House"])
		var di := int(cv.get("donor_idx", 0))
		var donor := str(donors[di % donors.size()])
		cv["donor_idx"] = di + 1
		if sp_kind == "fealty":
			metrics["gifts_of_fealty_received"] = int(metrics["gifts_of_fealty_received"]) + 1
		elif sp_kind == "esteem":
			metrics["gifts_of_esteem_received"] = int(metrics["gifts_of_esteem_received"]) + 1
		special_event_log.append({"kind": sp_kind, "donor": donor, "silver": silver, "clock_min": clock_min})
		if ops_wing != null and ops_wing.has_method("ingest_caravan_news"):
			ops_wing.call("ingest_caravan_news", str(cv["id"]), "%s from %s: %s" % [str(spec["name"]), donor, str(spec.get("news_summary", ""))], str(spec.get("news_region", "oidong")), "high")
		metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1
		return

	var exports: Array = spec["out"]
	# Book imports into Caravanserai & ledger["imported"]
	for g: String in imports.keys():
		var qty := float(imports[g])
		serai_stk[g] = float(serai_stk[g]) + qty
		(ledger["imported"] as Dictionary)[g] = float((ledger["imported"] as Dictionary)[g]) + qty
		var cost := qty * float(prices[g])
		money["treasury"] = float(money["treasury"]) - cost
		money["expense"] = float(money["expense"]) + cost
	# Book exports out of Caravanserai & ledger["exported"]
	for eg_v: Variant in exports:
		var g := str(eg_v)
		var avail := float(serai_stk[g])
		var take := minf(avail * 0.6, 18.0)
		if take >= 1.0:
			serai_stk[g] = avail - take
			(ledger["exported"] as Dictionary)[g] = float((ledger["exported"] as Dictionary)[g]) + take
			var rev := take * float(prices[g]) * 1.15
			money["treasury"] = float(money["treasury"]) + rev
			money["revenue"] = float(money["revenue"]) + rev
			if g in ["sutras", "chronicles"]:
				_crate_seq += 1
				metrics["chapterhouse_crates_sent"] = int(metrics["chapterhouse_crates_sent"]) + 1
	if ops_wing != null and ops_wing.has_method("ingest_caravan_news"):
		ops_wing.call("ingest_caravan_news", str(cv["id"]), "%s docked at Caravanserai with regional road & market news." % str(cv["name"]), "oidong_trade_corridor", "normal")
	metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1


func _refresh_vehicle_visuals() -> void:
	var road_len := _polyline_len(APPROACH_ROAD)
	var travel_min := road_len / CARAVAN_SPEED_M_MIN
	var min_sep := 999.0

	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		var nd: Node3D = ct["node"] as Node3D
		if nd != null:
			nd.position = ct["pos"] as Vector3
			nd.rotation.y = float(ct["yaw"])

	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		var st := str(cv["state"])
		var animals: Array = cv["animals"]
		var lane := int(cv["lane"])
		if st == "away":
			for nd_v: Variant in animals:
				(nd_v as Node3D).visible = false
			continue
		var lead_dist := road_len
		var forward := true
		if st == "approach":
			lead_dist = clampf((clock_min - float(cv["state_min"])) * CARAVAN_SPEED_M_MIN, 0.0, road_len)
		elif st == "depart":
			forward = false
			lead_dist = clampf(road_len - (clock_min - float(cv["state_min"])) * CARAVAN_SPEED_M_MIN, 0.0, road_len)
		var prev_p := Vector3(INF, 0.0, 0.0)
		for b in range(animals.size()):
			var nd := animals[b] as Node3D
			var pos: Vector3
			var yaw: float
			if st == "docked":
				# Parked in orderly parallel caravan lanes beside the Caravanserai, spaced CARAVAN_HEADWAY apart
				pos = Vector3(152.0 + float(lane) * 6.4, -7.5, -160.0 - float(b) * CARAVAN_HEADWAY)
				yaw = 0.0
			else:
				var d_b := lead_dist - float(b) * CARAVAN_HEADWAY if forward else lead_dist + float(b) * CARAVAN_HEADWAY
				var u := clampf(d_b / maxf(1.0, road_len), 0.0, 1.0)
				var s := _sample_polyline(APPROACH_ROAD, u)
				pos = (s["pos"] as Vector3) + Vector3(float(lane - 2) * 1.6, 0.0, 0.0)
				yaw = float(s["yaw"]) + (0.0 if forward else PI)
			nd.position = pos
			nd.rotation.y = yaw
			nd.visible = true
			if prev_p.x != INF:
				min_sep = minf(min_sep, prev_p.distance_to(pos))
			prev_p = pos
	metrics["min_veh_sep"] = min_sep


func get_total_holdings() -> Dictionary:
	var tot := {}
	for g: String in ALL_GOODS:
		tot[g] = 0.0
	for pid: String in depots.keys():
		var stk: Dictionary = (depots[pid] as Dictionary)["stock"]
		for g: String in ALL_GOODS:
			tot[g] = float(tot[g]) + float(stk[g])
	for ct_v: Variant in carts:
		var cg: Dictionary = (ct_v as Dictionary)["cargo"]
		for g: String in ALL_GOODS:
			tot[g] = float(tot[g]) + float(cg[g])
	return tot


func get_ledger_report() -> Dictionary:
	var closing := get_total_holdings()
	var by_good := {}
	var max_res := 0.0
	for g: String in ALL_GOODS:
		var op := float((ledger["opening"] as Dictionary)[g])
		var md := float((ledger["made"] as Dictionary)[g])
		var im := float((ledger["imported"] as Dictionary)[g])
		var ex := float((ledger["exported"] as Dictionary)[g])
		var co := float((ledger["consumed"] as Dictionary)[g])
		var sp := float((ledger["spoiled"] as Dictionary)[g])
		var cl := float(closing[g])
		var expected := op + md + im - ex - co - sp
		var res := absf(cl - expected)
		max_res = maxf(max_res, res)
		by_good[g] = {"opening": op, "made": md, "imported": im, "exported": ex, "consumed": co, "closing": cl, "residual": res}
	var tr_expected := float(money["opening"]) + float(money["revenue"]) - float(money["expense"])
	var tr_res := absf(float(money["treasury"]) - tr_expected)
	metrics["ledger_res"] = max_res
	metrics["treasury_res"] = tr_res
	return {"max_residual": max_res, "treasury_residual": tr_res, "treasury": float(money["treasury"]), "by_good": by_good}


static func _polyline_len(pts: Array) -> float:
	var total := 0.0
	for i in range(pts.size() - 1):
		total += (pts[i] as Vector3).distance_to(pts[i + 1] as Vector3)
	return total


static func _sample_polyline(pts: Array, u: float) -> Dictionary:
	if pts.size() < 2:
		return {"pos": pts[0] if pts.size() == 1 else Vector3.ZERO, "yaw": 0.0}
	var total := _polyline_len(pts)
	var target := clampf(u, 0.0, 1.0) * total
	var acc := 0.0
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var seg := a.distance_to(b)
		if acc + seg >= target or i == pts.size() - 2:
			var t := clampf((target - acc) / maxf(1e-4, seg), 0.0, 1.0)
			var dir := (b - a)
			return {"pos": a.lerp(b, t), "yaw": atan2(dir.x, dir.z)}
		acc += seg
	return {"pos": pts[pts.size() - 1], "yaw": 0.0}
