class_name MavsRefugeSimLayer
extends Node3D
## Embodied `4,400`-Resident Simulation Layer (`4,000` Canopy/Outskirts + `400` Mav's Coterie Palisaded Village,
## with `880` = `20.0%` Assimilated Izani belonging de facto to Quetzal Tribe!),
## `0.00000`-Residual Double-Entry Conservation Ledger (Holds + Household Pantries + Stalls + In-Transit Cargo),
## `~1,100` Kin Households, 7 Individual Citizen Needs -> Non-Linear Pain -> Happiness -> Worker Efficiency,
## 2-Food = `3x` Fill Anti-Monoculture Meal Basket (`maxShare <= 0.50`, full `0.452 kg/d` human appetite; `0.667` Low-G
## feed applied strictly to mounts & draught beasts!), Perishable Spoilage, Daily Clothes & Tool Wear,
## 72h EMA Dynamic Scarcity Prices + `KNews` Trade Bias, `KSeats` Bench Sitting, `KCorpses` Registry,
## `KGamePace` One-Pace (`TOWN_WALK_MPS` at `1x` — zero zooming!), `KratorNpcTalk` & `KratorSelectionStatus` Inspection.

const KSeatsScript := preload("res://krator/kseats.gd")
const KCorpsesScript := preload("res://krator/kcorpses.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
## the shared town sim (godot/krator/sim/town/, RECONCILE.md step 7b): Mav's Refuge is a host on these modules
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")

signal royalty_remitted(amount_talents: float, oil_kg: float)
signal trade_completed(good: String, kg: float, talents: float)
signal container_theft_attempted(hold_id: String, good: String, kg: float, pos: Vector3)

const POPULATION_TARGET: int = 4400
const COTERIE_VILLAGE_POP: int = 400
const IZANI_ASSIMILATED_TARGET: int = 880 # Exact 20.0% of 4,400 residents: assimilated Izani de facto in Quetzal Tribe!

## Human appetite uses canonical full Krator rate (`~0.452 kg/day`); `0.667` Low-G factor applies ONLY to mounts & pack beasts!
const HUMAN_DAILY_FOOD_KG: float = 0.452
const BEAST_LOW_G_FEED: float = 0.667

const SLICE_MIN: float = 0.50
## the one town pace (RECONCILE step 2, 2026-12-14): KGamePace's walk, laden porter and caravan, in metres a sim minute
static var WALK_M_SIM_MIN: float = KGamePace.town_m_per_min()                     # 1.43 m/s at 1x: 4.29
static var PORTER_M_SIM_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_PORTER_MPS)   # 1.2 m/s: 3.6
static var CONVOY_M_SIM_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS)  # 1.3 m/s: 3.9
const CONVOY_HEADWAY_M: float = 6.8 # >= 4.8 m sequential headway (`pitfalls.md §19`)
const EMBODY_RADIUS: float = 58.0
const EMBODY_RELEASE_RADIUS: float = 78.0
const EMBODY_INTERVAL: float = 0.65

const POOL_NAMED: int = 44
const POOL_CITIZENS: int = 24 # 68 total pooled KCharFigure slots (Beast Riders + 20% Assimilated Izani + Geomancers)!

const GOODS: Array[String] = [
	"grain", "dried_fish", "roasted_meat", "glow_fungus", "fungus_ale",
	"raw_silk", "silk_cloth", "dyed_silk", "cured_hides", "leather_tack",
	"prism_resin", "lamp_oil", "crude_oil", "iron_scrap", "bone_spears", "cordage",
]

const FOOD_GOODS: Array[String] = ["grain", "dried_fish", "roasted_meat", "glow_fungus"]
const PERISHABLE_RATE_HR: Dictionary = {
	"roasted_meat": 0.00045,
	"dried_fish": 0.00025,
	"glow_fungus": 0.00035,
}
const CLOTHES_GOODS: Array[String] = ["silk_cloth", "dyed_silk", "cured_hides"]
const TOOL_GOODS: Array[String] = ["cordage", "leather_tack", "bone_spears"]

## Maps Mav's Refuge economy goods onto canonical `KratorItemCatalog.CANONICAL_TRADE_GOOD_MAP` 3D cargo props!
const CARGO_VIS_ID: Dictionary = {
	"grain": "food",
	"dried_fish": "dried-fruit",
	"roasted_meat": "food",
	"glow_fungus": "fungal",
	"fungus_ale": "beer",
	"raw_silk": "silk",
	"silk_cloth": "cloth",
	"dyed_silk": "dye-tropical",
	"cured_hides": "qiviut",
	"leather_tack": "armor",
	"prism_resin": "incense",
	"lamp_oil": "cookingoil",
	"crude_oil": "petroleum",
	"iron_scrap": "scrap",
	"bone_spears": "weapons",
	"cordage": "cordage",
}


static func _vis_good(good: String) -> String:
	return str(CARGO_VIS_ID.get(good, "food"))


static func _vis_stocks(stocks: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k_v: Variant in stocks.keys():
		var ks: String = str(k_v)
		var vk: String = _vis_good(ks)
		out[vk] = float(out.get(vk, 0.0)) + float(stocks[ks])
	return out


## each good's packed density (kg a cubic metre): the catalog's for the cargo it is drawn as (CARGO_VIS_ID), so a hold
## holds min(its containers' kg, their m3 x this) (KTownStore.room_for; CARGO.md)
static var _dens: Dictionary = {}


static func dens() -> Dictionary:
	if _dens.is_empty():
		for g: String in GOODS:
			var e: Dictionary = KratorItemCatalog.CANONICAL_TRADE_GOOD_MAP.get(_vis_good(g), {}) as Dictionary
			_dens[g] = float(e.get("kg_m3", 500.0))
	return _dens


## the most distinct goods a hold keeps (its outputs' sections counted): _can_deposit_into_hold's section rule
const HOLD_GOODS_MAX: int = 4
## the density a hold's containers are counted at when the town lays them out (a light good fills them by volume first)
const HOLD_LAYOUT_KG_M3: float = 600.0


const BASE_PRICES: Dictionary = {
	"grain": 0.45,
	"dried_fish": 0.70,
	"roasted_meat": 0.95,
	"glow_fungus": 0.85,
	"fungus_ale": 1.35,
	"raw_silk": 2.40,
	"silk_cloth": 4.20,
	"dyed_silk": 5.80,
	"cured_hides": 1.25,
	"leather_tack": 3.40,
	"prism_resin": 1.60,
	"lamp_oil": 1.50, # 20% discounted at Mav's Refuge via Yuni Concession Treaty (`1.20` local base)!
	"crude_oil": 0.65,
	"iron_scrap": 2.80,
	"bone_spears": 3.10,
	"cordage": 1.10,
}

const RECIPES: Dictionary = {
	"cook":           {"in": {"grain": 1.0, "dried_fish": 0.5}, "out": {"roasted_meat": 1.45}, "rate_hr": 8.0},
	"silk_reeler":    {"in": {"glow_fungus": 0.4},              "out": {"raw_silk": 1.25},     "rate_hr": 3.6},
	"silk_weaver":    {"in": {"raw_silk": 1.0},                 "out": {"silk_cloth": 0.95},   "rate_hr": 3.2},
	"dyer":           {"in": {"silk_cloth": 1.0, "prism_resin": 0.3}, "out": {"dyed_silk": 1.0}, "rate_hr": 2.8},
	"cold_smith":     {"in": {"iron_scrap": 0.8},               "out": {"bone_spears": 1.2},   "rate_hr": 2.4},
	"saddler":        {"in": {"cured_hides": 1.2},              "out": {"leather_tack": 1.05}, "rate_hr": 2.6},
	"brewer":         {"in": {"glow_fungus": 1.0, "grain": 0.5},"out": {"fungus_ale": 1.55},   "rate_hr": 4.2},
	"resin_tapper":   {"in": {},                                "out": {"prism_resin": 1.4},   "rate_hr": 3.2},
	"fletcher":       {"in": {"raw_silk": 0.5},                 "out": {"cordage": 1.25},      "rate_hr": 3.1},
	"bough_farmer":   {"in": {},                                "out": {"grain": 2.35, "glow_fungus": 0.85}, "rate_hr": 4.6},
	"orchard_farmer": {"in": {},                                "out": {"grain": 2.80, "glow_fungus": 0.65}, "rate_hr": 5.2},
	"fish_curer":     {"in": {},                                "out": {"dried_fish": 2.15},   "rate_hr": 4.4},
	"oil_refiner":    {"in": {"crude_oil": 1.5},                "out": {"lamp_oil": 1.25},     "rate_hr": 6.5},
}

var layout: MavsRefugeLayout = null
var arch: MavsRefugeArchBuilder = null
var interiors: MavsRefugeInteriors = null
var fauna_stations: MavsRefugeFaunaStations = null
var coterie_village: Node3D = null
var party_mode_ref: Node = null
var item_catalog: KratorItemCatalog = null
var crowd: KratorSimCrowd = null
var seats_reg: RefCounted = null
var corpses: RefCounted = null

var clock_min: float = 9.0 * 60.0 # Starts Day 0, 09:00
var _embody_acc: float = 0.0
var _cargo_vis_acc: float = 0.0
var _room_light_acc: float = 99.0
var _hourly_acc_min: float = 0.0
var _daily_acc_min: float = 0.0
var _room_residents: Dictionary = {} # room_id -> Array[int] citizen indices
var _room_workers: Dictionary = {}   # room_id -> Array[int] citizen indices

# Sim state tables
var named_npcs: Array[Dictionary] = []
var citizens: Array[Dictionary] = []
var households: Array[Dictionary] = []
var nomad_households: Array[Dictionary] = []
var nomad_members: Array[Dictionary] = []
var holds: Dictionary = {}             # hold_id -> {id, kind, pos, plat_id, node, container, stocks, max_good_kg, reserved_out, dirty}
var workshops: Array[Dictionary] = []
var convoys: Array[Dictionary] = []
var canopy_porters: Array[Dictionary] = []
## the beds as dealt (KTownPlaces) and their records, kept so the porters are dealt what is left after the town
var _bed_places: KTownPlaces = null
var _bed_list: Array[Dictionary] = []
var in_transit_stock: Dictionary = {}  # good -> kg physically carried by porters/lifts/convoys
var stock_ema_72h: Dictionary = {}     # good -> 72h EMA world stock
var target_stock: Dictionary = {}      # good -> baseline equilibrium stock
var dynamic_prices: Dictionary = {}    # good -> current Talent/kg price
var _slot_bindings: Dictionary = {}    # crowd slot idx -> source dict ref
var _seat_claims: Dictionary = {}      # citizen_id -> seat index in `seats_reg`

# Strict Double-Entry Conservation Ledger (`opening + produced + imported - exported - consumed - spoiled - stolen == closing`)
var ledger: Dictionary = {}
var money: Dictionary = {
	"opening": 15400.0,
	"treasury": 10800.0,
	"citizens": 3400.0,
	"geomancers": 1200.0,
	"imported": 0.0,
	"exported": 0.0,
	"stolen": 0.0,
	"royalty_paid": 0.0,
	"tills": 0.0,
}

## the money on KMoney accounts (RECONCILE.md step 4, as Girder's): the Confederacy treasury, the Crown Market's till, the
## Yuni enclave's purse (it pays its royalty from it), a purse a household or band, the player's. `money`'s treasury,
## tills, geomancers and citizens (the households' purses together) mirror the balances
const CURRENCY := "talent"
const TREASURY := "mavs:treasury"
const MARKET_TILL := "till:mavs_crown_market"
const ENCLAVE := "mavs:geomancers"
const PLAYER_PURSE := 60.0
const MARKET_DUES := 0.05          # a household pays the market this share of what it takes from the stalls
const TILL_FLOAT := 20.0           # the market keeps this in its till at the day's close, the rest to the treasury
const EXPORT_TREASURY_SHARE := 0.20  # a canoe export's coin: this to the treasury, the rest to the Coterie's households
var kmoney: RefCounted = null
var player_inv: RefCounted = null
var _shop := {}
var _purse_of := {}
var _royalty_due := 0.0

## the walk on the layout's graph (KTownWalk), its lifts' waits and rides by edge "a>b" (walk-metres)
var walk = null
var _ride := {}
const ROUTE_KY := 4.0
## a target this near (on the flat, and within ROUTE_FLAT_DY of height) is walked to straight
const ROUTE_STRAIGHT_M := 12.0
const ROUTE_FLAT_DY := 1.5
## the Baobab lifts' cages (mr_arch_builder.gd): their speed, and their dwell at the end stops and the jetty
const LIFT_RIDE_MPS := 12.5
const LIFT_DWELL_END_S := 4.5
const LIFT_DWELL_MID_S := 2.5
## a hauler's dwell at each end of its haul, game minutes (the shares the clock's turns gave the straight walk)
const HAUL_DWELL_MIN := [2.95, 2.32]                # account id -> the household (or band) whose `purse` mirrors it

var metrics: Dictionary = {
	"population": 0,
	"coterie_village_pop": 0,
	"izani_assimilated_count": 0,
	"izani_assimilated_share": 0.0,
	"households": 0,
	"named_npcs": 0,
	"meals_eaten": 0,
	"two_food_meals": 0,
	"beast_feed_kg": 0.0,
	"spoiled_kg": 0.0,
	"wear_kg": 0.0,
	"produced_kg": 0.0,
	"canoe_fish_kg": 0.0,
	"canoe_cargo_deliveries": 0,
	"convoy_deliveries": 0,
	"lift_loads_hauled": 0,
	"porter_deliveries": 0,
	"market_sales": 0,
	"avg_happiness": 82.0,
	"worker_efficiency": 1.0,
	"citizen_walk_mps_1x": KGamePace.TOWN_WALK_MPS,
	"box_npcs_vis": 0,
	"off_bed_sleepers": 0,
	"cargo_overflow": 0,
	"min_veh_sep": 999.0,
	"ledger_max_res": 0.0,
	"lit_rooms": 0,
	"sleeping_dark_rooms": 0,
}


func setup_simulation(
	p_layout: MavsRefugeLayout,
	p_arch: MavsRefugeArchBuilder,
	p_interiors: MavsRefugeInteriors,
	p_fauna: MavsRefugeFaunaStations,
	p_mat_lib: MavsRefugeMaterials,
	start_day: float = 0.0,
	start_hour: float = 9.5,
	immediate_spawns: bool = false,
	p_coterie_village: Node3D = null
) -> void:
	layout = p_layout
	arch = p_arch
	interiors = p_interiors
	fauna_stations = p_fauna
	clock_min = start_day * 1440.0 + start_hour * 60.0

	seats_reg = interiors.seats_reg if (interiors != null and interiors.seats_reg != null) else KSeatsScript.new()
	corpses = KCorpsesScript.new()

	item_catalog = KratorItemCatalog.new()
	item_catalog.default_culture = "beast_riders"
	item_catalog.setup(null, p_mat_lib)

	for g: String in GOODS:
		in_transit_stock[g] = 0.0
		dynamic_prices[g] = float(BASE_PRICES[g]) * (0.80 if g == "lamp_oil" else 1.0)

	_init_holds_and_workshops()
	_init_market_stall_wares()
	_build_walk()
	_build_task_chain()
	_populate_named_citizens_and_households()
	_pack_first_meals()
	_init_ground_convoys_and_porters()
	_init_price_baselines()
	_reset_conservation_ledger()
	_open_money()
	_init_room_occupancy_bindings()
	_setup_external_crowd(immediate_spawns)
	sync_room_occupancy_lights(false, true, 1.0)

	if p_coterie_village != null:
		bind_coterie_village(p_coterie_village)


func bind_coterie_village(cv: Node3D) -> void:
	coterie_village = cv
	if coterie_village == null:
		return
	if coterie_village.has_signal("fish_landed") and not coterie_village.is_connected("fish_landed", _on_coterie_fish_landed):
		coterie_village.connect("fish_landed", _on_coterie_fish_landed)
	if coterie_village.has_signal("river_cargo_docked") and not coterie_village.is_connected("river_cargo_docked", _on_coterie_cargo_docked):
		coterie_village.connect("river_cargo_docked", _on_coterie_cargo_docked)


func _on_coterie_fish_landed(kg: float) -> void:
	if kg <= 0.0 or not ledger.has("dried_fish"):
		return
	for hid: String in ["coterie_quay_fish_hold", "coterie_village_granary"]:
		if holds.has(hid) and _can_deposit_into_hold(holds[hid] as Dictionary, "dried_fish", kg):
			var hd: Dictionary = holds[hid]
			KTownStore.put(hd, "dried_fish", kg, dens())
			(ledger["dried_fish"] as Dictionary)["produced"] = float((ledger["dried_fish"] as Dictionary)["produced"]) + kg
			metrics["produced_kg"] = float(metrics["produced_kg"]) + kg
			metrics["canoe_fish_kg"] = float(metrics["canoe_fish_kg"]) + kg
			hd["dirty"] = true
			return


func _on_coterie_cargo_docked(good: String, kg: float, is_import: bool) -> void:
	if kg <= 0.0 or not ledger.has(good):
		return
	if is_import:
		for hid_k: Variant in holds.keys():
			var hd: Dictionary = holds[hid_k]
			if str(hd["id"]).begins_with("coterie_") or str(hd["kind"]) in ["quay", "ground_work", "storehouse"]:
				if _can_deposit_into_hold(hd, good, kg):
					KTownStore.put(hd, good, kg, dens())
					(ledger[good] as Dictionary)["imported"] = float((ledger[good] as Dictionary)["imported"]) + kg
					metrics["canoe_cargo_deliveries"] = int(metrics["canoe_cargo_deliveries"]) + 1
					hd["dirty"] = true
					if party_mode_ref != null and party_mode_ref.get("news") != null:
						var kn: RefCounted = party_mode_ref.get("news")
						var day_now: int = int(floorf(clock_min / 1440.0))
						kn.call("load_carrier", "named_quay_harbormaster", "iziz", maxi(0, day_now - 3), day_now, clock_min, 2)
						kn.call("carry_out", "named_quay_harbormaster", "iziz", clock_min + 720.0)
					return
	else:
		for hid_k2: Variant in holds.keys():
			var hd2: Dictionary = holds[hid_k2]
			var st2: Dictionary = hd2["stocks"]
			if float(st2.get(good, 0.0)) >= kg:
				KTownStore.take(hd2, good, kg)
				(ledger[good] as Dictionary)["exported"] = float((ledger[good] as Dictionary)["exported"]) + kg
				# the canoe's coin comes into the town: a share to the treasury, the rest to the Coterie's households
				var rev_t: float = kg * get_unit_price(good)
				var to_t: float = _mint(TREASURY, rev_t * EXPORT_TREASURY_SHARE, "canoe export")
				_mint_coterie(rev_t - to_t, "canoe export")
				metrics["canoe_cargo_deliveries"] = int(metrics["canoe_cargo_deliveries"]) + 1
				hd2["dirty"] = true
				return


# ---------------------------------------------------------------------------
# 1. Physical `CARGO.md` Holds, `_reserve_out_sections` & Market Stalls
# ---------------------------------------------------------------------------
func _init_holds_and_workshops() -> void:
	holds.clear()
	workshops.clear()

	for ha: Dictionary in interiors.hold_anchors:
		var hid: String = str(ha["id"])
		var hkind: String = str(ha["kind"])
		var hnode: Node3D = ha["node"]
		var cult: String = "geomancers" if hkind == "enclave" else ("izani" if hid.begins_with("coterie_") else "beast_riders")
		var c_kind: String = "slatted_crate"
		if hkind in ["kitchen", "tavern", "farm"]:
			c_kind = "grain_bin"
		elif hkind == "enclave":
			c_kind = "banded_barrel"

		var stocks: Dictionary = {}
		var init_goods: Array = ha["goods"]
		for g_v: Variant in init_goods:
			var g: String = str(g_v)
			stocks[g] = 54.0 if hkind in ["storehouse", "quay"] else 26.0

		# `_reserve_out_sections` (`48efa26c4` rule): every workshop reserves at least 1 section per output good!
		var reserved_out: Array[String] = []
		if hkind in ["workshop", "ground_work", "enclave", "quay"]:
			for g_v2: Variant in init_goods:
				var gs: String = str(g_v2)
				if gs in ["roasted_meat", "dried_fish", "raw_silk", "silk_cloth", "dyed_silk", "bone_spears", "leather_tack", "fungus_ale", "prism_resin", "cordage", "lamp_oil"]:
					reserved_out.append(gs)

		holds[hid] = {
			"id": hid,
			"kind": hkind,
			"c_kind": c_kind,
			"pos": ha["pos"] as Vector3,
			"plat_id": int(ha["plat_id"]),
			"node": hnode,
			"container": null,
			"culture": cult,
			"stocks": stocks,
			"max_good_kg": 360.0 if hkind in ["storehouse", "quay"] else 180.0,
			"reserved_out": reserved_out,
			"dirty": true,
		}

	for ws2: Dictionary in interiors.workstation_slots:
		var trade_s: String = str(ws2["trade"])
		var rec_key: String = _map_trade_to_recipe(trade_s)
		if not RECIPES.has(rec_key):
			continue
		var wpos: Vector3 = ws2["pos"]
		var best_hid: String = ""
		var best_d: float = 1e9
		for hid_k: Variant in holds.keys():
			var hd: Dictionary = holds[hid_k]
			var d: float = (hd["pos"] as Vector3).distance_to(wpos)
			if d < best_d:
				best_d = d
				best_hid = str(hid_k)
		if best_hid != "":
			var r_out: Dictionary = (RECIPES[rec_key] as Dictionary)["out"]
			var hd_ref: Dictionary = holds[best_hid]
			var res_arr: Array = hd_ref["reserved_out"]
			for og_v: Variant in r_out.keys():
				var og: String = str(og_v)
				if not res_arr.has(og):
					res_arr.append(og)
			workshops.append({
				"id": str(ws2["id"]),
				"recipe_key": rec_key,
				"pos": wpos,
				"hold_id": best_hid,
			})

	# each hold a store bounded by its drawn containers (KTownStore; CARGO.md): as many of its kind as its goods' shares
	# fill at the layout density, drawn as that many (_sync_dirty_hold_containers); a good's share (max_good_kg) is kept
	# as the hold's section rule
	for hid_k2: Variant in holds.keys():
		var hd2: Dictionary = holds[hid_k2]
		var st2: Dictionary = hd2["stocks"]
		var n_goods: int = st2.size()
		for rg: Variant in (hd2["reserved_out"] as Array):
			if not st2.has(str(rg)):
				n_goods += 1
		n_goods = maxi(HOLD_GOODS_MAX, n_goods)
		var pr: Array = KTownStore.piece_rule("container_" + str(hd2["c_kind"]))
		var per_kg: float = float(pr[0]) if pr.size() == 2 else 200.0
		var per_m3: float = float(pr[1]) if pr.size() == 2 else 0.3
		var bays: int = clampi(ceili(float(hd2["max_good_kg"]) * float(n_goods) / minf(per_kg, per_m3 * HOLD_LAYOUT_KG_M3)), 2, 12)
		hd2["bays"] = bays
		hd2["stock"] = st2          # KTownStore's name for the same Dictionary
		hd2["cap_kg"] = per_kg * float(bays)
		hd2["cap_m3"] = per_m3 * float(bays)


static func _map_trade_to_recipe(trade_s: String) -> String:
	if RECIPES.has(trade_s):
		return trade_s
	if trade_s.contains("orchard"):
		return "orchard_farmer"
	if trade_s.contains("fish") or trade_s.contains("quay"):
		return "fish_curer"
	if trade_s.contains("fungus"):
		return "brewer"
	if trade_s.contains("tannery"):
		return "saddler"
	if trade_s.contains("bake") or trade_s.contains("butcher") or trade_s.contains("mill"):
		return "cook"
	if trade_s.contains("rope"):
		return "fletcher"
	return "bough_farmer"


## whether a hold takes add_kg more of a good: its containers' room (KTownStore.room_for, by kg and m3), the good's
## share of the hold, and the section rule (its outputs' sections held back for them)
func _can_deposit_into_hold(hd: Dictionary, good: String, add_kg: float) -> bool:
	var stocks: Dictionary = hd["stocks"]
	var cur: float = float(stocks.get(good, 0.0))
	var cap: float = float(hd["max_good_kg"])
	if cur + add_kg > cap:
		return false
	if KTownStore.room_for(hd, good, dens()) < add_kg:
		return false
	var res_out: Array = hd["reserved_out"]
	if not res_out.is_empty() and not res_out.has(good) and not stocks.has(good):
		var max_distinct: int = HOLD_GOODS_MAX
		var used_non_out: int = 0
		for k_v: Variant in stocks.keys():
			var ks: String = str(k_v)
			if float(stocks[ks]) > 0.05 and not res_out.has(ks):
				used_non_out += 1
		if used_non_out + res_out.size() >= max_distinct:
			return false
	return true


static func _apply_cargo_lod(n: Node, max_dist: float) -> void:
	if n is GeometryInstance3D:
		var gi := n as GeometryInstance3D
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gi.visibility_range_end = max_dist
		gi.visibility_range_end_margin = 10.0
		gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for ch: Node in n.get_children():
		_apply_cargo_lod(ch, max_dist)


## the stall's bed holds as many full-size units of its good's cargo as it lays (KratorItemCatalog.instantiate_cargo):
## that is its store (cap_kg, and cap_m3 at the good's density), and its stock is drawn as it is (_sync_stall_wares).
## A stall whose bed cannot say what it holds keeps STALL_ASSUMED_KG and is counted as assumed (the audit's I4)
const STALL_ASSUMED_KG: float = 32.0


func _init_market_stall_wares() -> void:
	for st: Dictionary in interiors.market_stalls:
		var bed_nd: Node3D = st["bed_node"]
		var good: String = str(st["good"])
		st["stock_kg"] = 20.0
		st["cap_kg"] = STALL_ASSUMED_KG
		st["cap_assumed"] = true
		if bed_nd != null and is_instance_valid(bed_nd):
			# the bed laid full once to read what it holds, then drawn at its stock
			var parcel: Node3D = item_catalog.instantiate_cargo(_vis_good(good), 1.0e5, "beast_riders", {
				"bed": Vector2(1.15, 0.65),
				"packed": true,
			})
			if parcel != null:
				var units: int = int(parcel.get_meta("cargo_units", 0))
				var unit_kg: float = float(parcel.get_meta("cargo_unit_kg", 0.0))
				if units > 0 and unit_kg > 0.0:
					st["cap_kg"] = float(units) * unit_kg
					st["cap_assumed"] = false
				item_catalog.sync_cargo(parcel, minf(float(st["stock_kg"]), float(st["cap_kg"])))
				st["drawn_kg"] = float(st["stock_kg"])
				_apply_cargo_lod(parcel, 78.0)
				bed_nd.add_child(parcel)
				st["cargo_node"] = parcel
				if float(parcel.get_meta("cargo_overflow_kg", 0.0)) > 1e-3:
					metrics["cargo_overflow"] = int(metrics["cargo_overflow"]) + 1
		st["stock_kg"] = minf(float(st["stock_kg"]), float(st["cap_kg"]))
		st["cap_m3"] = float(st["cap_kg"]) / float(dens().get(good, 500.0))


## the room a stall has left, kg
static func stall_room(st: Dictionary) -> float:
	return maxf(0.0, float(st.get("cap_kg", STALL_ASSUMED_KG)) - float(st.get("stock_kg", 0.0)))


## each stall's drawn wares follow its stock (a change of half a kilo or more)
func _sync_stall_wares() -> void:
	for st: Dictionary in interiors.market_stalls:
		var cn: Variant = st.get("cargo_node")
		if cn == null or not is_instance_valid(cn):
			continue
		var kg: float = float(st.get("stock_kg", 0.0))
		if absf(kg - float(st.get("drawn_kg", -1.0))) >= 0.5:
			item_catalog.sync_cargo(cn as Node3D, kg)
			st["drawn_kg"] = kg


# ---------------------------------------------------------------------------
# 2. `4,400` Residents (`20%` = `880` Assimilated Quetzal-Izani, `400` Coterie Village) & `~1,100` Households
# ---------------------------------------------------------------------------
func _populate_named_citizens_and_households() -> void:
	named_npcs.clear()
	citizens.clear()
	households.clear()

	var all_beds: Array[Dictionary] = interiors.bed_slots
	if all_beds.is_empty():
		all_beds.append({"pos": Vector3(-40.0, 205.1, -250.0), "yaw": 0.0, "plat_id": 0, "tribe": "quetzal", "indoor": true})

	var coterie_beds: Array[Dictionary] = []
	var canopy_beds: Array[Dictionary] = []
	for bd_v: Dictionary in all_beds:
		if int(bd_v.get("plat_id", 0)) == -30 or str(bd_v.get("tribe", "")) == "izani_quetzal":
			coterie_beds.append(bd_v)
		else:
			canopy_beds.append(bd_v)
	if canopy_beds.is_empty():
		canopy_beds = all_beds
	if coterie_beds.is_empty():
		var iv_p: Vector3 = layout.izani_village.get("pos", Vector3(-875.0, 12.0, -92.0)) as Vector3
		coterie_beds.append({"pos": iv_p + Vector3(0.0, 0.2, 0.0), "yaw": 0.0, "plat_id": -30, "tribe": "quetzal", "indoor": true})
	# the beds dealt one a sleeper (KTownPlaces): the Coterie's to the Coterie, the canopy's (and the camps') to the rest;
	# a sleeper dealt none once they run out shares its household's first bed (counted by the audit's C8)
	var bed_list: Array[Dictionary] = []
	var bed_home: Array = []
	for bd2: Dictionary in coterie_beds:
		bed_list.append(bd2)
		bed_home.append("coterie")
	for bd3: Dictionary in canopy_beds:
		bed_list.append(bd3)
		bed_home.append("canopy")
	var beds := KTownPlaces.new()
	_bed_places = beds
	_bed_list = bed_list

	# 1. Persistent Named Chiefs, Public Auditorium Council Delegates, Coterie Leaders & Envoys
	var aud_rostrum: Vector3 = layout.public_council_auditorium.get("rostrum_pos", Vector3(-40.0, 205.5, -165.0)) as Vector3
	var iv_pos: Vector3 = layout.izani_village.get("pos", Vector3(-875.0, 12.0, -92.0)) as Vector3
	var iq_pos: Vector3 = layout.izani_village.get("quay_pos", Vector3(-875.0, 10.0, -48.0)) as Vector3

	var named_defs: Array[Dictionary] = [
		{"id": "named_queen_regent", "name": "High Speaker Maab-K'etsaal · Quetzal Chair", "people": "beast_riders", "tier": "noble", "body": "mpfb_female",
		 "pos": aud_rostrum + Vector3(0.0, 0.66, 0.0), "yaw": atan2(-40.0 - aud_rostrum.x, -250.0 - aud_rostrum.z),
		 "lines": ["Tł'aa erimembar—the Claw remembers, traveler. Beneath the Great Rain Canopy, all twelve clans and Mav's Coterie meet in open public moot!", "Above us at +269 metres stands Queen Mav's Mahogany Spire—her royal residence and diplomatic suites for treaty envoys."]},
		{"id": "named_coterie_headwoman", "name": "Headwoman Tz'unun-Maab · Mav's Coterie (Quetzal-Izani)", "people": "izani", "tier": "noble", "body": "mpfb_female",
		 "pos": Vector3(iv_pos.x + 4.5, layout.terrain_h(iv_pos.x + 4.5, iv_pos.z + 3.0), iv_pos.z + 3.0), "yaw": 0.4,
		 "barter_good": "grain",
		 "lines": ["Four hundred of us keep the palisaded Iziz-style village and orchards beside the river—descendants of Queen Mav's original Izani coterie!", "Across the whole refuge, one citizen in five carries Izani blood and belongs de facto to the Quetzal Tribe."]},
		{"id": "named_quay_harbormaster", "name": "Quay-Captain Ah-K'awiil · Coterie Canoe Port", "people": "izani", "tier": "trade", "body": "mpfb_male",
		 "pos": Vector3(iq_pos.x + 3.2, iq_pos.y + 0.05, iq_pos.z - 2.4), "yaw": 0.0,
		 "barter_good": "dried_fish",
		 "lines": ["Every fishing skiff and cargo canoe on Béesh Baatar calls here at Coterie Quay between the West Cataract portage and Lease Four!", "Watch the skiffs land river-catch while cargo barges ferry orchard grain, silk, and lamp-kerosene."]},
		{"id": "named_silk_mother", "name": "Silk-Mother Ispaadar Sii · Arachneapolita", "people": "beast_riders", "tier": "noble", "body": "mpfb_female",
		 "pos": Vector3(float(layout.plat_by_name["The Silk Loft"]["x"]) + 14.0, float(layout.plat_by_name["The Silk Loft"]["y"]), float(layout.plat_by_name["The Silk Loft"]["z"])), "yaw": -1.2,
		 "lines": ["Walk softly on the Silk Loft's galleries—our weavers read footsteps through the web-strands three tiers down.", "Without golden spider-cable, neither the trunk lifts nor a single Quetzal war-harness could hold the sky."]},
		{"id": "named_wing_marshal", "name": "Wing-Marshal Bįtł'aa Khaan · The Rookery", "people": "beast_riders", "tier": "cataphract", "body": "mpfb_male",
		 "pos": Vector3(float(layout.plat_by_name["The Rookery"]["x"]), float(layout.plat_by_name["The Rookery"]["y"]), float(layout.plat_by_name["The Rookery"]["z"]) + 22.0), "yaw": 0.0,
		 "lines": ["Thick air at minus fourteen hundred metres makes giants of our flyers—train at the Proving Ring or watch a Quetzalcoatlus bank off the lip!", "Only flyers roost on the high boughs; heavy ground-mounts stay at the South-Root Yard or ride freight up the lifts."]},
		{"id": "named_yuni_factor", "name": "Factor-Surveyor Vesh · Yuni Oil Lease IV", "people": "geomancers", "tier": "geo_03_ochre_lithomancer", "body": "mpfb_male",
		 "pos": (layout.geomancer_enclave["pos"] as Vector3) + Vector3(36.0, 0.0, 4.0), "yaw": 1.57,
		 "lines": ["Lease Four sits right beside Mav's Coterie Village: ten percent of every barrel goes straight to the Confederacy treasury.", "Coterie cargo canoes haul our lamp-kerosene upriver at twenty percent below caravan tariff!"]},
	]

	# Seat the 11 Tribal Council Elders in the Public Confederacy Council Auditorium (`+205 m` under Mav's Crown canopy!)
	var tribes_list: Array[String] = ["quetzal", "wingclaw", "dragonfly", "nightwing", "spider", "raptor", "staghorn", "threehorn", "tiger", "mammoth", "longcrawler"]
	for ti: int in range(tribes_list.size()):
		var tk: String = tribes_list[ti]
		var tm: Dictionary = MavsRefugeLayout.TRIBAL_TRADEMARKS[tk]
		var seat_idx: int = mini(ti + 1, maxi(0, interiors.council_seats.size() - 1))
		var seat_d: Dictionary = interiors.council_seats[seat_idx] if not interiors.council_seats.is_empty() else {"pos": aud_rostrum + Vector3(float(ti - 5) * 2.2, 0.0, -9.5), "yaw": 0.0}
		var seat_p: Vector3 = seat_d["pos"]
		named_defs.append({
			"id": "named_elder_%s" % tk,
			"name": "Council Elder %s · %s Clan" % [str(tm["tlaai"]), str(tm["tribe_en"])],
			"people": "izani" if tk == "quetzal" and ti == 0 else "beast_riders",
			"tier": "noble" if ti % 2 == 0 else "lancer",
			"body": "mpfb_female" if ti % 2 == 1 else "mpfb_male",
			"pos": seat_p,
			"yaw": float(seat_d.get("yaw", atan2(aud_rostrum.x - seat_p.x, aud_rostrum.z - seat_p.z))),
			"lines": [
				"%s! I speak for the %s riders in the Public Canopy Auditorium." % [str(tm["motto"]), str(tm["tribe_en"])],
				"Meeting openly beneath Mav's Crown lets every weaver, flyer, and Coterie orchard-keeper hear the Confederacy's word.",
			],
		})

	# Lift-Masters at all 4 Working Lifts (3 Gate Baobabs + the Nomad Moot Envoy Lift!)
	for gi: int in range(layout.lifts.size()):
		var lf: Dictionary = layout.lifts[gi]
		var is_nm: bool = bool(lf.get("is_nomad_lift", false))
		named_defs.append({
			"id": "named_gate_warden_%d" % gi,
			"name": ("Envoy Lift-Master · %s" % str(lf["name"])) if is_nm else ("Lift-Master Lǫtł'oolar #%d · %s" % [gi + 1, str(lf["name"])]),
			"people": "beast_riders", "tier": "trade", "body": "mpfb_male",
			"pos": Vector3(float(lf["x"]) + 4.2, float(lf["y0"]), float(lf["z"]) + 3.2), "yaw": float(lf["a"]),
			"lines": [
				"Step onto the elevator cage and press [E] to ride straight between the Nomad Moot and Riders' Rest promenade (+192 m)!" if is_nm else "Press [E] to summon the Baobab cage or step aboard and press [E] to ride between Ground Yard and Canopy Promenade!",
				"Counterweighted silk-and-cordage hoists—smooth, smoke-free, and built for envoys and freight alike.",
			],
		})
	for ci_c: int in range(layout.clan_camps.size()):
		var cmp: Dictionary = layout.clan_camps[ci_c]
		var cp_p: Vector3 = cmp["pos"]
		named_defs.append({
			"id": "named_camp_chief_%d" % ci_c,
			"name": "Moot-Chief %s" % str(cmp["tlaai"]),
			"people": "beast_riders", "tier": "cataphract", "body": "mpfb_female" if ci_c % 2 == 0 else "mpfb_male",
			"pos": Vector3(cp_p.x + 3.0, layout.terrain_h(cp_p.x + 3.0, cp_p.z + 3.0), cp_p.z + 3.0), "yaw": -0.6,
			"lines": ["Our heavy mounts camp on the valley floor when the Confederacy convenes a public moot under Mav's Crown.", "Take the Nomad Moot Envoy Lift or Gate Baobab cages straight up to the boughs!"],
		})
	var cr_p: Dictionary = layout.crown_plat
	var tiers_craft: Array[String] = ["trade", "amazon", "stalker", "peasant", "lancer"]
	var idx_fill: int = 0
	if not layout.nomad_campground.is_empty():
		var nc_d: Dictionary = layout.nomad_campground
		var ep_d: Vector3 = nc_d["envoy_pos"]
		var nc_c: Vector3 = nc_d["pos"]
		named_defs.append({
			"id": "named_moot_herald",
			"name": "Moot-Herald Nda-Khaan Tł'aai",
			"people": "beast_riders",
			"tier": "noble",
			"body": "mpfb_female",
			"pos": ep_d + Vector3(0.0, 0.0, 4.2),
			"yaw": atan2(nc_c.x - ep_d.x, nc_c.z - (ep_d.z + 4.2)),
			"barter_good": "cured_hides",
			"lines": [
				"Welcome to Maab-Nda Khaan-Kamp! Notice the Nomad Moot Envoy Lift right at our northern gateway—ride [E] straight up to Riders' Rest!",
				"Press [N] here to broker caravan treaties, host a Moot Feast, or trade wholesale packs.",
			],
		})
		var nc_pads_arr: Array = nc_d.get("pads", [])
		var envoy_peoples: Array[String] = ["beast_riders", "beast_riders", "beast_riders", "izani", "geomancers"]
		var envoy_tiers: Array[String] = ["lancer", "trade", "stalker", "noble", "geo_13_bamboo_surveyor"]
		for pi_e: int in range(mini(5, nc_pads_arr.size())):
			var pd_e: Dictionary = nc_pads_arr[pi_e]
			var pp_e: Vector3 = pd_e["pos"]
			named_defs.append({
				"id": "named_nomad_envoy_%d" % pi_e,
				"name": "Nomad Caravan Envoy #%d" % (pi_e + 1),
				"people": envoy_peoples[pi_e % envoy_peoples.size()],
				"tier": envoy_tiers[pi_e % envoy_tiers.size()],
				"body": "mpfb_male" if pi_e % 2 == 0 else "mpfb_female",
				"pos": pp_e + Vector3(0.0, 0.0, 3.2),
				"yaw": float(pd_e["yaw"]),
				"barter_good": "iron_scrap" if pi_e == 1 else "grain",
				"lines": [
					"With the Envoy Lift right beside the Moot Grounds, our delegates ascend to Queen Mav's diplomatic suites in half a minute.",
					"Open the Moot Broker [N] to trade caravan loads or seal a grazing compact.",
				],
			})

	while named_defs.size() < POOL_NAMED:
		var st_m: Dictionary = interiors.market_stalls[(idx_fill * 7) % maxi(1, interiors.market_stalls.size())]
		var sp_m: Vector3 = (st_m["pos"] as Vector3) - Vector3(cos(float(st_m["yaw"])), 0.0, sin(float(st_m["yaw"]))) * 1.35
		var is_iz_factor: bool = (idx_fill % 4 == 0)
		named_defs.append({
			"id": "named_steward_%02d" % idx_fill,
			"name": ("Quetzal-Izani Factor #%d" % (idx_fill + 1)) if is_iz_factor else ("Market Factor %s #%d" % [str(st_m["tribe"]).capitalize(), idx_fill + 1]),
			"people": "izani" if is_iz_factor else "beast_riders",
			"tier": "trade" if is_iz_factor else tiers_craft[idx_fill % tiers_craft.size()],
			"body": "mpfb_female" if idx_fill % 2 == 0 else "mpfb_male",
			"pos": sp_m if not interiors.market_stalls.is_empty() else Vector3(float(cr_p["x"]) + 55.0, float(cr_p["y"]), float(cr_p["z"])),
			"yaw": float(st_m.get("yaw", 0.0)),
			"barter_good": str(st_m.get("good", "grain")),
			"lines": [
				"Fresh %s—priced dynamically by Confederacy 72-hour supply!" % str(st_m.get("good", "grain")).replace("_", " "),
				"Ask to barter Talents, hear valley rumors, or share a cup of spiced fungus-chai.",
			],
		})
		idx_fill += 1

	# a named NPC's bed is the free bed nearest its post, of either quarter (a pool of its own on KTownPlaces), so the
	# walk between them is short; the rest are dealt by quarter
	for nd0: Dictionary in named_defs:
		var bi0: int = -1
		var bd0: float = INF
		for bj: int in range(bed_list.size()):
			if not (str(bed_home[bj]) in ["coterie", "canopy"]):
				continue
			var dj: float = (bed_list[bj]["pos"] as Vector3).distance_squared_to(nd0["pos"] as Vector3)
			if dj < bd0:
				bd0 = dj
				bi0 = bj
		if bi0 >= 0:
			bed_home[bi0] = "named:" + str(nd0["id"])
	# Lease IV's refiners sleep by the lease: the GEO_REFINERS beds nearest the enclave (its six bunks among them), a pool
	# of their own, so a shift is not walked 1.4 km each way from the canopy
	if not layout.geomancer_enclave.is_empty():
		var gp_b: Vector3 = layout.geomancer_enclave["pos"]
		var cand: Array = []
		for bj2: int in range(bed_list.size()):
			# (the canopy's pool only, the enclave's bunks in it: the Coterie's beds stay the Coterie's)
			if str(bed_home[bj2]) == "canopy":
				cand.append([(bed_list[bj2]["pos"] as Vector3).distance_squared_to(gp_b), bj2])
		cand.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		for kg_i: int in range(mini(GEO_REFINERS, cand.size())):
			bed_home[int(cand[kg_i][1])] = "geo"
	beds.beds_open(bed_home)

	for nd: Dictionary in named_defs:
		var nid_s: String = str(nd["id"])
		var nppl: String = str(nd["people"])
		var nbody: String = str(nd["body"])
		var nsex: String = KSimNames.sex_from_body(nbody)
		var nrank: String = "noble" if (str(nd["tier"]) == "noble" or nid_s.contains("queen") or nid_s.contains("elder") or nid_s.contains("headwoman") or nid_s.contains("chief") or nid_s.contains("herald")) else "common"
		var kperson: Dictionary = KSimNames.draw_person("mavs", nid_s, nppl, nsex, nrank)
		var raw_title: String = str(nd["name"])
		var role_suffix: String = raw_title.get_slice("·", 1).strip_edges() if raw_title.contains("·") else raw_title
		var full_named: String = "%s · %s" % [str(kperson["typed"]), role_suffix]
		var ntrade: String = "market" if (nid_s.contains("steward") or nid_s.contains("herald") or nid_s.contains("envoy")) else ("fish" if nid_s.contains("quay") else ("oil" if nid_s.contains("yuni") else ("craft" if nid_s.contains("silk") or nid_s.contains("gate") else "talk")))
		var bi_n: int = beds.bed_take("named:" + nid_s)
		if bi_n < 0:
			bi_n = beds.bed_take("coterie" if nppl == "izani" else "canopy")
		if bi_n < 0:
			bi_n = beds.bed_take("canopy" if nppl == "izani" else "coterie")
		var bed_ref: Dictionary = bed_list[bi_n] if bi_n >= 0 else all_beds[named_npcs.size() % all_beds.size()]
		named_npcs.append({
			"id": nid_s,
			"name": full_named,
			"person_name": str(kperson["typed"]),
			"given_name": str(kperson["given"]),
			"name_gloss": str(kperson["gloss"]),
			"name_culture": str(kperson["culture"]),
			"name_key": str(kperson["key"]),
			"sex": str(kperson["sex"]),
			"people": nppl,
			"heritage": "izani_assimilated" if nppl == "izani" else nppl,
			"tribe": "quetzal" if nppl == "izani" else "confederacy",
			"tier": str(nd["tier"]),
			"body": nbody,
			"trade_key": ntrade,
			"duty_pos": nd["pos"] as Vector3,
			"duty_yaw": float(nd["yaw"]),
			"bed_pos": bed_ref["pos"] as Vector3,
			"bed_yaw": float(bed_ref["yaw"]),
			"lines": nd["lines"],
			"barter_good": str(nd.get("barter_good", "")),
			"disposition": 48.0,
			"act": "WORK",
			"pos": nd["pos"] as Vector3,
			"yaw": float(nd["yaw"]),
			"moving": false,
			"outdoor": true,
		})
	metrics["named_npcs"] = named_npcs.size()

	# 2. Build `~1,100` Households (`4` kin per household) & `4,400` Citizens (`880` = `20.0%` Assimilated Izani in Quetzal Tribe!)
	var coterie_ws: Array[Dictionary] = []
	var canopy_ws: Array[Dictionary] = []
	for ws_d: Dictionary in interiors.workstation_slots:
		if int(ws_d.get("plat_id", 0)) == -30 or str(ws_d.get("id", "")).begins_with("coterie_"):
			coterie_ws.append(ws_d)
		else:
			canopy_ws.append(ws_d)
	if canopy_ws.is_empty():
		canopy_ws = interiors.workstation_slots

	var nav_cnt: int = maxi(1, layout.nav_nodes.size())
	# the workshops' hands dealt round them in turn, so none stands without one
	var cws_next: int = 0
	var ws_next: int = 0
	var st_cnt: int = maxi(1, interiors.market_stalls.size())
	var hh_size: int = 4
	var n_hh: int = int(ceilf(float(POPULATION_TARGET) / float(hh_size)))
	for hhi: int in range(n_hh):
		var in_coterie_hh: bool = (hhi * hh_size) < COTERIE_VILLAGE_POP
		var b_src: Dictionary = coterie_beds[hhi % coterie_beds.size()] if in_coterie_hh else canopy_beds[hhi % canopy_beds.size()]
		households.append({
			"id": "hh_%04d" % hhi,
			"in_coterie": in_coterie_hh,
			"tribe": "quetzal" if (hhi * hh_size) < IZANI_ASSIMILATED_TARGET else str(b_src.get("tribe", "quetzal")),
			"home_pos": b_src["pos"] as Vector3,
			"members": [],
			"father_rec": {},
			"mother_rec": {},
			"pantry": {
				"grain": 1.6,
				"dried_fish": 1.2,
				"glow_fungus": 0.8,
				"lamp_oil": 0.4,
			},
			"clothes_cond": 0.88,
			"tools_cond": 0.90,
		})

	var izani_count: int = 0
	var coterie_count: int = 0

	for ci: int in range(POPULATION_TARGET):
		var hhi_c: int = ci / hh_size
		var hh_mem_i: int = ci % hh_size
		var hh_ref: Dictionary = households[hhi_c]
		(hh_ref["members"] as Array).append(ci)

		var in_coterie: bool = ci < COTERIE_VILLAGE_POP
		var is_izani_quetzal: bool = ci < IZANI_ASSIMILATED_TARGET
		var is_geo: bool = (not is_izani_quetzal) and (ci >= IZANI_ASSIMILATED_TARGET and ci < IZANI_ASSIMILATED_TARGET + GEO_REFINERS)

		var shift: int = 2 if (hhi_c % 12 == 11) else (1 if (hhi_c % 4 == 3) else 0)
		var bi_c: int = beds.bed_take("geo") if is_geo else -1
		if bi_c < 0:
			bi_c = beds.bed_take("coterie" if in_coterie else "canopy")
		# the quarter it works in is the one it sleeps in
		var works_coterie: bool = in_coterie
		if bi_c < 0:
			# its own quarter full: a bed in the other before a shared one
			bi_c = beds.bed_take("canopy" if in_coterie else "coterie")
			if bi_c >= 0:
				works_coterie = not in_coterie
		var bed_d: Dictionary
		if bi_c >= 0:
			bed_d = bed_list[bi_c]
		elif not (hh_ref["members"] as Array).is_empty() and hh_mem_i > 0:
			bed_d = hh_ref["first_bed"]
		else:
			bed_d = coterie_beds[ci % coterie_beds.size()] if in_coterie else canopy_beds[ci % canopy_beds.size()]
		if hh_mem_i == 0:
			# the household's home is its first member's bed (they eat and rest there)
			hh_ref["first_bed"] = bed_d
			hh_ref["home_pos"] = bed_d["pos"] as Vector3
		var people_s: String = "izani" if is_izani_quetzal else ("geomancers" if is_geo else "beast_riders")
		var heritage_s: String = "izani_assimilated" if is_izani_quetzal else ("yuni_geomancer" if is_geo else "beast_rider_clan")
		var tribe_s: String = "quetzal" if is_izani_quetzal else ("geomancer" if is_geo else str(bed_d.get("tribe", tribes_list[ci % tribes_list.size()])))

		if is_izani_quetzal:
			izani_count += 1
		if in_coterie:
			coterie_count += 1

		var work_pos: Vector3
		var work_pos_b: Vector3
		var social_pos: Vector3
		var role_s: String = "Artisan"
		var trade_key: String = "craft"
		var work_place: String = ""
		var job_cls: String = ""
		if works_coterie:
			var o_p: Vector3 = layout.izani_village.get("orchard_pos", iv_pos + Vector3(0.0, 0.0, -90.0)) as Vector3
			if ci % 3 == 0 and not coterie_ws.is_empty():
				var cws: Dictionary = coterie_ws[cws_next % coterie_ws.size()]
				cws_next += 1
				var cws_tr: String = str(cws.get("trade", "orchard_farmer"))
				work_place = str(cws.get("id", ""))
				var ca: float = float(ci) * 1.21
				work_pos = (cws["pos"] as Vector3) + Vector3(cos(ca) * 1.8, 0.0, sin(ca) * 1.8)
				var cws_b: Dictionary = coterie_ws[(ci + 1) % coterie_ws.size()]
				work_pos_b = (cws_b["pos"] as Vector3) + Vector3(2.2, 0.0, -1.5)
				role_s = cws_tr.replace("_", " ").capitalize()
				trade_key = "farm" if cws_tr.contains("farm") else ("fish" if cws_tr.contains("fish") else "craft")
			elif ci % 3 == 1:
				work_pos = Vector3(
					o_p.x + lerpf(-48.0, 48.0, MavsRefugeLayout.hash2_i(ci, 41)),
					0.0,
					o_p.z + lerpf(-22.0, 22.0, MavsRefugeLayout.hash2_i(ci, 53))
				)
				work_pos.y = layout.terrain_h(work_pos.x, work_pos.z)
				work_pos_b = Vector3(
					o_p.x + lerpf(-46.0, 46.0, MavsRefugeLayout.hash2_i(ci, 57)),
					0.0,
					o_p.z + lerpf(-20.0, 20.0, MavsRefugeLayout.hash2_i(ci, 59))
				)
				work_pos_b.y = layout.terrain_h(work_pos_b.x, work_pos_b.z)
				role_s = "Coterie Orchardist"
				trade_key = "farm"
			else:
				work_pos = Vector3(
					iq_pos.x + lerpf(-12.0, 12.0, MavsRefugeLayout.hash2_i(ci, 61)),
					iq_pos.y,
					iq_pos.z - lerpf(1.5, 7.5, MavsRefugeLayout.hash2_i(ci, 73))
				)
				work_pos_b = Vector3(
					iq_pos.x + lerpf(-10.0, 10.0, MavsRefugeLayout.hash2_i(ci, 79)),
					iq_pos.y,
					iq_pos.z - lerpf(2.0, 8.0, MavsRefugeLayout.hash2_i(ci, 81))
				)
				role_s = "Quay Fisher & Canoe-Hand"
				trade_key = "fish"
			social_pos = Vector3(
				iv_pos.x + lerpf(-18.0, 18.0, MavsRefugeLayout.hash2_i(ci, 83)),
				layout.terrain_h(iv_pos.x, iv_pos.z),
				iv_pos.z + lerpf(-14.0, 14.0, MavsRefugeLayout.hash2_i(ci, 97))
			)
		elif is_geo and not layout.geomancer_enclave.is_empty():
			var gp_o: Vector3 = layout.geomancer_enclave["pos"]
			work_pos = gp_o + Vector3(lerpf(-32.0, 32.0, MavsRefugeLayout.hash2_i(ci, 17)), 0.0, lerpf(-22.0, 22.0, MavsRefugeLayout.hash2_i(ci, 29)))
			work_pos.y = layout.terrain_h(work_pos.x, work_pos.z)
			work_pos_b = gp_o + Vector3(lerpf(-26.0, 26.0, MavsRefugeLayout.hash2_i(ci, 31)), 0.0, lerpf(-16.0, 16.0, MavsRefugeLayout.hash2_i(ci, 37)))
			work_pos_b.y = layout.terrain_h(work_pos_b.x, work_pos_b.z)
			# their company kept in the yard east of the bunkhouse, each on a spot of its own
			social_pos = gp_o + Vector3(40.0, 0.0, 37.0)
			social_pos.y = layout.terrain_h(social_pos.x, social_pos.z)
			social_pos = _slot_free(social_pos)
			role_s = "Lease IV Oil Refiner"
			trade_key = "oil"
		else:
			if ci % 4 == 0 and st_cnt > 0:
				var ms: Dictionary = interiors.market_stalls[ci % st_cnt]
				var ma: float = float(ci) * 0.7
				work_pos = (ms["pos"] as Vector3) + Vector3(cos(ma) * 2.2, 0.0, sin(ma) * 2.2)
				var ms2: Dictionary = interiors.market_stalls[(ci + 3) % st_cnt]
				work_pos_b = (ms2["pos"] as Vector3) + Vector3(-1.8, 0.0, 1.8)
				if absf(work_pos_b.y - work_pos.y) > 2.5:
					work_pos_b = work_pos + Vector3(cos(ma + 2.0) * 5.0, 0.0, sin(ma + 2.0) * 5.0)
				role_s = "Market Trader"
				trade_key = "market"
				job_cls = "trader"
			elif ci % 2 == 0 and not canopy_ws.is_empty():
				var wsd: Dictionary = canopy_ws[ws_next % canopy_ws.size()]
				ws_next += 1
				var wtr: String = str(wsd.get("trade", "weaver"))
				work_place = str(wsd.get("id", ""))
				var wa: float = float(ci) * 0.93
				work_pos = (wsd["pos"] as Vector3) + Vector3(cos(wa) * 1.6, 0.0, sin(wa) * 1.6)
				work_pos_b = work_pos + Vector3(cos(wa + 2.2) * 5.2, 0.0, sin(wa + 2.2) * 5.2)
				role_s = wtr.replace("_", " ").capitalize()
				trade_key = "smith" if wtr.contains("smith") else ("farm" if wtr.contains("farm") or wtr.contains("tapper") else "craft")
				job_cls = "ws"
			else:
				var nn: Dictionary = layout.nav_nodes[(ci * 13) % nav_cnt]
				work_pos = nn["pos"] as Vector3
				var nn_b: Dictionary = layout.nav_nodes[(ci * 13 + 3) % nav_cnt]
				work_pos_b = nn_b["pos"] as Vector3
				if absf(work_pos_b.y - work_pos.y) > 3.0 or work_pos_b.distance_to(work_pos) > 36.0:
					work_pos_b = work_pos + Vector3(cos(float(ci)) * 6.0, 0.0, sin(float(ci)) * 6.0)
				role_s = "Canopy Rigger & Bough-Farmer"
				trade_key = "farm" if (ci % 3 == 0) else "craft"
				job_cls = "rigger"
			var cs_d: Dictionary = {}
			if ci % 6 == 0 and not interiors.council_seats.is_empty():
				cs_d = interiors.council_seats[ci % interiors.council_seats.size()]
				# the council's company kept by those who live near it; the rest keep company near home
				if (cs_d["pos"] as Vector3).distance_to(hh_ref["home_pos"] as Vector3) > COUNCIL_SOCIAL_M:
					cs_d = {}
			if not cs_d.is_empty():
				social_pos = cs_d["pos"] as Vector3
			else:
				var social_nn: Dictionary = layout.nav_nodes[(ci * 29 + 7) % nav_cnt]
				social_pos = social_nn["pos"] as Vector3
				if walk != null:
					var hn: int = walk.nearest_cached(hh_ref["home_pos"] as Vector3, [], ROUTE_KY)
					if hn >= 0:
						social_pos = _slot_free(walk.pos[hn])

		var cid_str: String = "cit_%04d" % ci
		var sex_want: String = "m" if hh_mem_i == 0 else ("f" if hh_mem_i == 1 else ("m" if ci % 2 == 0 else "f"))
		var kin_d: Dictionary = {}
		if hh_mem_i >= 2:
			kin_d = KSimNames.make_household_kin(hh_ref["father_rec"] as Dictionary, hh_ref["mother_rec"] as Dictionary)
		var eth_for_name: String = "izani" if is_izani_quetzal else ("yuni" if is_geo else "beast_riders")
		var nrec_c: Dictionary = KSimNames.draw_person("mavs", cid_str, eth_for_name, sex_want, "common", kin_d)
		if hh_mem_i == 0:
			hh_ref["father_rec"] = nrec_c
		elif hh_mem_i == 1:
			hh_ref["mother_rec"] = nrec_c
		var cname: String = str(nrec_c["typed"])

		citizens.append({
			"id": cid_str,
			"idx": ci,
			"name": cname,
			"given_name": str(nrec_c["given"]),
			"name_gloss": str(nrec_c["gloss"]),
			"name_culture": str(nrec_c["culture"]),
			"name_key": str(nrec_c["key"]),
			"sex": str(nrec_c["sex"]),
			"body": KSimNames.body_from_sex(str(nrec_c["sex"]), ci),
			"role": role_s,
			"trade_key": trade_key,
			"hh_id": hhi_c,
			"people": people_s,
			"heritage": heritage_s,
			"tribe": tribe_s,
			"in_coterie": in_coterie,
			"is_izani_quetzal": is_izani_quetzal,
			"shift": shift,
			"bed_pos": bed_d["pos"] as Vector3,
			"bed_yaw": float(bed_d["yaw"]),
			"work_pos": work_pos,
			"work_pos_b": work_pos_b + _spread(ci * 3 + 1, 1.6),
			"social_pos": social_pos,
			"pos": work_pos,
			"yaw": atan2(work_pos_b.x - work_pos.x, work_pos_b.z - work_pos.z),
			"act": "WORK",
			"moving": false,
			"outdoor": true,
			"disposition": 32.0 + float(ci % 25),
			"loyalty": 0.82,
			"needs": {
				"eat": 78.0 + float(ci % 18),
				"drink": 82.0 + float(ci % 15),
				"sleep": 80.0 + float(ci % 16),
				"socialize": 74.0 + float(ci % 20),
				"relax": 76.0 + float(ci % 18),
				"contemplate": 72.0 + float(ci % 22),
				"material": 84.0,
			},
			"happiness": 82.0,
			# the pressure meters (KTownNeeds: 0 met .. 100), the day's task on the chain, the works it is a hand at
			"nd": {"eat": float(ci % 40), "drink": float((ci * 7) % 45), "social": float((ci * 3) % 30)},
			"meals": 0,
			"drinks": 0,
			"pack": {},
			"basket": {},
			"task": {},
			"arrived": false,
			"t1": INF,
			"t_end": INF,
			"place": "",
			"work_place": work_place,
			"job": job_cls,
		})

	_deal_jobs_near_home()
	metrics["population"] = citizens.size()
	metrics["coterie_village_pop"] = coterie_count
	metrics["izani_assimilated_count"] = izani_count
	metrics["izani_assimilated_share"] = float(izani_count) / float(maxi(1, citizens.size()))
	metrics["households"] = households.size()


## how near its home a citizen keeps company at the council seats, metres (farther, it keeps company near home)
const COUNCIL_SOCIAL_M := 90.0
## the job fields a citizen's job is made of, swapped whole between two citizens of one job class
const JOB_FIELDS := ["work_pos", "work_pos_b", "role", "trade_key", "work_place", "pos", "yaw"]
const JOB_CELL_M := 24.0


## the canopy's jobs dealt by where people live: each fixed job (a trader's stall, a workshop's hand) to the canopy
## worker of a trade nearest it, the jobs and every workshop's crew as dealt; the rest tend the boughs by their homes
## (a rigger's two spots on the canopy's walks a stone's throw from home)
const RIGGER_NEAR_M := [8.0, 24.0]
const RIGGERS_A_NODE := 3
## a rigger's place at its node: slot k of RIGGERS_A_NODE on a ring this far out (1.7 m apart)
const RIGGER_SLOT_R := 1.0
var _rig_load := {}
## Lease IV's refiners (the Geomancer households), housed in the beds nearest the enclave
const GEO_REFINERS := 55


func _deal_jobs_near_home() -> void:
	var who: Array[int] = []
	var jobs: Array = []
	for i: int in range(citizens.size()):
		var cls: String = str(citizens[i].get("job", ""))
		if not (cls in ["trader", "ws", "rigger"]):
			continue
		who.append(i)
		if cls != "rigger":
			var jb := {}
			for f: String in JOB_FIELDS:
				jb[f] = citizens[i][f]
			if cls == "trader":
				# a trader's two spots by its stalls, each a slot of its own on the walks there (not all on one point)
				jb["work_pos"] = _slot_near(jb["work_pos"] as Vector3, i)
				jb["work_pos_b"] = _slot_near(jb["work_pos_b"] as Vector3, i + 7919)
				jb["pos"] = jb["work_pos"]
			else:
				# a workshop hand's two spots clear of the others' (within WS_SLOT_TRIES: 2.1 m, its station in reach)
				jb["work_pos"] = _slot_free(jb["work_pos"] as Vector3, WS_SLOT_TRIES)
				jb["work_pos_b"] = _slot_free(jb["work_pos_b"] as Vector3, WS_SLOT_TRIES)
				jb["pos"] = jb["work_pos"]
			jobs.append(jb)
	if who.size() < 2:
		return
	# the workers' homes in a grid, each taken by the nearest fixed job in turn
	var homes: Array = []
	var grid := {}
	for k: int in range(who.size()):
		var h: Vector3 = _home_of(citizens[who[k]])
		homes.append({"work_pos": h})
		var cell := _job_cell(h)
		if not grid.has(cell):
			grid[cell] = []
		(grid[cell] as Array).append(k)
	var dealt := {}
	for jb2: Dictionary in jobs:
		var k2: int = _job_take_nearest(grid, homes, jb2["work_pos"] as Vector3)
		if k2 < 0:
			break
		var c2: Dictionary = citizens[who[k2]]
		for f2: String in JOB_FIELDS:
			c2[f2] = jb2[f2]
		c2["job"] = "trader" if str(jb2["role"]) == "Market Trader" else "ws"
		dealt[k2] = true
	for k3: int in range(who.size()):
		if dealt.has(k3):
			continue
		_rigger_near_home(citizens[who[k3]])


## how far from its stall a trader's slot may be, metres, and how far off its level
const SLOT_NEAR_M := 12.0
const SLOT_DY_M := 2.5
## the spacing of the sunflower of spots round a point whose walks are full, metres (and the least gap between two
## traders' spots); the spots taken, by cell
const SLOT_SUN_M := 0.75
const WS_SLOT_TRIES := 9
var _slot_sun := {}


## a slot by `p` on the walks: the node nearest a spot tried round it (a sunflower of tries) with room (RIGGERS_A_NODE
## to a node, shared with the riggers), slot k on a ring RIGGER_SLOT_R out; `p` itself when there is none
func _slot_near(p: Vector3, salt: int) -> Vector3:
	if walk == null:
		return p
	for tr: int in range(12):
		var a2: float = float(tr) * 2.39996 + TAU * MavsRefugeLayout.hash2_i(salt, 151)
		var r2: float = 1.5 * sqrt(float(tr))
		var n2: int = walk.nearest_cached(p + Vector3(cos(a2) * r2, 0.0, sin(a2) * r2), [], ROUTE_KY)
		if n2 < 0 or int(_rig_load.get(n2, 0)) >= RIGGERS_A_NODE:
			continue
		var q: Vector3 = walk.pos[n2]
		if Vector2(q.x - p.x, q.z - p.z).length() > SLOT_NEAR_M or absf(q.y - p.y) > SLOT_DY_M:
			continue
		var slot: int = int(_rig_load.get(n2, 0))
		_rig_load[n2] = slot + 1
		var sa: float = TAU * (float(slot) / float(RIGGERS_A_NODE) + MavsRefugeLayout.hash2_i(n2, 149))
		return _slot_free(q + Vector3(cos(sa) * RIGGER_SLOT_R, 0.0, sin(sa) * RIGGER_SLOT_R))
	# the walks there full: a free spot round `p` itself
	return _slot_free(p)


## the first spot of a sunflower round `p` (SLOT_SUN_M apart) clear of every spot taken, taken; at most `tries` out
## (a workshop hand stays within reach of its station); `p` itself when none is clear
func _slot_free(p: Vector3, tries: int = 64) -> Vector3:
	for k: int in range(tries):
		var r3: float = SLOT_SUN_M * sqrt(float(k))
		var a3: float = float(k) * 2.39996
		var q3: Vector3 = p + Vector3(cos(a3) * r3, 0.0, sin(a3) * r3)
		if _slot_clear(q3):
			_slot_mark(q3)
			return q3
	return p


func _slot_cell(p: Vector3) -> Vector2i:
	return Vector2i(int(floor(p.x / SLOT_SUN_M)), int(floor(p.z / SLOT_SUN_M)))


## whether no spot taken stands within SLOT_SUN_M of `p` on its level
func _slot_clear(p: Vector3) -> bool:
	var cell := _slot_cell(p)
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			for o: Variant in (_slot_sun.get(cell + Vector2i(dx, dz), []) as Array):
				var q: Vector3 = o
				if absf(q.y - p.y) < SLOT_DY_M and Vector2(q.x - p.x, q.z - p.z).length() < SLOT_SUN_M:
					return false
	return true


func _slot_mark(p: Vector3) -> void:
	var cell := _slot_cell(p)
	if not _slot_sun.has(cell):
		_slot_sun[cell] = []
	(_slot_sun[cell] as Array).append(p)


## a rigger and bough-farmer's two spots on the walks near its home
func _rigger_near_home(c: Dictionary) -> void:
	var ci: int = int(c["idx"])
	var home: Vector3 = _home_of(c)
	var spots: Array[Vector3] = []
	for s_i: int in range(2):
		var a: float = TAU * MavsRefugeLayout.hash2_i(ci, 131 + s_i * 7)
		var r: float = lerpf(float(RIGGER_NEAR_M[0]), float(RIGGER_NEAR_M[1]), MavsRefugeLayout.hash2_i(ci, 137 + s_i * 7))
		var p: Vector3 = home + Vector3(cos(a) * r, 0.0, sin(a) * r)
		if walk != null:
			# the node nearest a spot with room (at most RIGGERS_A_NODE to one), tried round the home
			var n: int = -1
			for tr: int in range(8):
				var a2: float = a + float(tr) * 0.83
				var r2: float = r + float(tr) * 3.0
				var n2: int = walk.nearest_cached(home + Vector3(cos(a2) * r2, 0.0, sin(a2) * r2), [], ROUTE_KY)
				if n2 >= 0 and int(_rig_load.get(n2, 0)) < RIGGERS_A_NODE:
					n = n2
					break
			if n >= 0:
				var slot: int = int(_rig_load.get(n, 0))
				_rig_load[n] = slot + 1
				var sa: float = TAU * (float(slot) / float(RIGGERS_A_NODE) + MavsRefugeLayout.hash2_i(n, 149))
				p = _slot_free(walk.pos[n] + Vector3(cos(sa) * RIGGER_SLOT_R, 0.0, sin(sa) * RIGGER_SLOT_R))
		spots.append(p)
	c["work_pos"] = spots[0]
	c["work_pos_b"] = spots[1]
	c["pos"] = spots[0]
	c["yaw"] = atan2(spots[1].x - spots[0].x, spots[1].z - spots[0].z)
	c["role"] = "Canopy Rigger & Bough-Farmer"
	c["trade_key"] = "farm" if (ci % 3 == 0) else "craft"
	c["work_place"] = ""
	c["job"] = "rigger"


func _job_cell(p: Vector3) -> Vector2i:
	return Vector2i(int(floor(p.x / JOB_CELL_M)), int(floor(p.z / JOB_CELL_M)))


## the job nearest `at` still in the grid, taken out of it (-1 when none is left); ring by ring outward
func _job_take_nearest(grid: Dictionary, jobs: Array, at: Vector3) -> int:
	if grid.is_empty():
		return -1
	var c0 := _job_cell(at)
	var best: int = -1
	var best_d: float = INF
	var best_cell := Vector2i.ZERO
	var best_slot: int = -1
	var r: int = 0
	while r < 400:
		# the ring's cells only: its top and bottom rows, then its two sides
		var ring: Array[Vector2i] = []
		for dx: int in range(-r, r + 1):
			ring.append(c0 + Vector2i(dx, -r))
			if r > 0:
				ring.append(c0 + Vector2i(dx, r))
		for dz: int in range(-r + 1, r):
			ring.append(c0 + Vector2i(-r, dz))
			ring.append(c0 + Vector2i(r, dz))
		for cell: Vector2i in ring:
			if not grid.has(cell):
				continue
			var lst: Array = grid[cell]
			for sl: int in range(lst.size()):
				var d: float = ((jobs[int(lst[sl])] as Dictionary)["work_pos"] as Vector3).distance_squared_to(at)
				if d < best_d:
					best_d = d
					best = int(lst[sl])
					best_cell = cell
					best_slot = sl
		# a ring r cells out is at least (r - 1) cells away: once the best is nearer than that, none farther can beat it
		if best >= 0 and sqrt(best_d) <= float(r) * JOB_CELL_M:
			break
		r += 1
	if best < 0:
		return -1
	var lst2: Array = grid[best_cell]
	lst2[best_slot] = lst2[lst2.size() - 1]
	lst2.pop_back()
	if lst2.is_empty():
		grid.erase(best_cell)
	return best


# ---------------------------------------------------------------------------
# 3. Ground Longcrawler Convoys (`min_veh_sep >= 5.5 m`) & Embodied Canopy Porters (Conserved `in_transit`!)
# ---------------------------------------------------------------------------
func _init_ground_convoys_and_porters() -> void:
	convoys.clear()
	canopy_porters.clear()

	var conv_grp := Node3D.new()
	conv_grp.name = "GroundCargoConvoys"
	add_child(conv_grp)

	for ti: int in range(layout.ground_trails.size()):
		var tr_d: Dictionary = layout.ground_trails[ti]
		var pts2: Array = tr_d["pts"]
		if pts2.size() < 2:
			continue
		var poly := PackedVector2Array()
		var cum := PackedFloat32Array()
		var total_l: float = 0.0
		for pi: int in range(pts2.size()):
			var p2: Vector2 = pts2[pi]
			poly.append(p2)
			if pi > 0:
				total_l += p2.distance_to(poly[pi - 1])
			cum.append(total_l)
		if total_l < 30.0:
			continue

		var n_beasts: int = 3 if ti < 2 else 2
		var sp_k: String = "br_draught_millipede" if ti != 1 else "br_jungle_mammoth"
		var tack_a: Array = ["Slot_Tack_LongcrawlerPanniers"] if ti != 1 else ["Slot_Tack_TimberHaul"]
		var good_carry: String = "lamp_oil" if ti == 0 else ("grain" if ti == 1 else "leather_tack")
		var units: Array[Dictionary] = []

		for bi: int in range(n_beasts):
			var frec: Dictionary = fauna_stations.spawn_convoy_beast(sp_k, tack_a)
			if frec.is_empty():
				continue
			var broot: Node3D = frec["root"]
			conv_grp.add_child(broot)
			var c_parcel: Node3D = item_catalog.instantiate_cargo(_vis_good(good_carry), 25.0, "geomancers" if ti == 0 else "beast_riders", {
				"bed": Vector2(0.95, 0.85), "height": 0.55, "packed": true,
			})
			if c_parcel != null:
				_apply_cargo_lod(c_parcel, 130.0)
				c_parcel.position = Vector3(0.0, 1.45 if sp_k == "br_draught_millipede" else 2.65, 0.0)
				broot.add_child(c_parcel)
			units.append({"rec": frec, "root": broot})

		var init_carry_kg: float = 12.0
		in_transit_stock[good_carry] = float(in_transit_stock.get(good_carry, 0.0)) + init_carry_kg
		# the pack train's burden (KTownCarry): its beasts' panniers, each as much as the parcel drawn on it
		var cv_cr: Dictionary = KTownCarry.carrier("team", "convoy_%d" % ti, {"cap_kg": KTownCarry.pack_cap(units.size(), CONVOY_PACK_KG, 0)})
		KTownCarry.load_add(cv_cr["load"] as Dictionary, good_carry, init_carry_kg)
		convoys.append({
			"cr": cv_cr,
			"id": "convoy_%d" % ti,
			"poly": poly,
			"cum": cum,
			"len": total_l,
			# Start near turnaround so even at realistic `1.3 m/s` stride, first delivery completes promptly!
			"head_s": maxf(CONVOY_HEADWAY_M * 3.5, total_l - 85.0 - float(ti) * 35.0),
			"dir": 1.0,
			"good": good_carry,
			"carry_kg": init_carry_kg,
			"units": units,
		})

	# 20 Canopy Bridge Porters carrying real conserved `in_transit` goods from Lift Top Decks -> Mav's Crown!
	var crown_in: Array = ((layout.crown_plat["nav_rings"] as Dictionary)[0] as Dictionary)["inner"]
	var crown_nid: int = int(crown_in[0])
	var porter_goods: Array[String] = ["lamp_oil", "grain", "dried_fish", "silk_cloth", "fungus_ale", "leather_tack"]

	for pi_p: int in range(20):
		var lf: Dictionary = layout.lifts[pi_p % layout.lifts.size()]
		var from_nid: int = int(lf["nav_top_id"])
		var path3: PackedVector3Array = layout.find_nav_path(from_nid, crown_nid)
		if path3.size() < 2:
			continue
		var plen: float = 0.0
		var pcum := PackedFloat32Array()
		pcum.append(0.0)
		for ki: int in range(1, path3.size()):
			plen += path3[ki].distance_to(path3[ki - 1])
			pcum.append(plen)
		var p_good: String = porter_goods[pi_p % porter_goods.size()]
		var p_carry: float = 4.0 if (pi_p % 2 == 0) else 0.0
		var p_id: String = "porter_%02d" % pi_p
		var p_people: String = "izani" if (pi_p % 5 == 0) else "beast_riders"
		var p_nrec: Dictionary = KSimNames.draw_person("mavs", p_id, p_people, "m" if pi_p % 2 == 0 else "f", "common")
		in_transit_stock[p_good] = float(in_transit_stock.get(p_good, 0.0)) + p_carry
		var p_cr: Dictionary = KTownCarry.porter(p_id)
		if p_carry > 0.0:
			KTownCarry.load_add(p_cr["load"] as Dictionary, p_good, p_carry)
		canopy_porters.append({
			"cr": p_cr,
			"want": {},
			"id": p_id,
			"name": "%s · Canopy Hauler" % str(p_nrec["typed"]),
			"person_name": str(p_nrec["typed"]),
			"name_gloss": str(p_nrec["gloss"]),
			"name_culture": str(p_nrec["culture"]),
			"name_key": str(p_nrec["key"]),
			"sex": str(p_nrec["sex"]),
			"people": p_people,
			"path": path3,
			"cum": pcum,
			"len": maxf(1.0, plen),
			"s": clampf(plen - 42.0 - float(pi_p) * 16.0, 4.0, maxf(8.0, plen - 6.0)),
			"dir": 1.0 if (pi_p % 2 == 0) else -1.0,
			"good": p_good,
			"carry_kg": p_carry,
			"pos": path3[0],
			"yaw": 0.0,
		})
	_deal_porter_beds()


# ---------------------------------------------------------------------------
# 4. External-Pool `KratorSimCrowd` Setup (`0` Box NPCs, `20%` Izani Visual Representation!)
# ---------------------------------------------------------------------------
func _setup_external_crowd(immediate: bool) -> void:
	crowd = KratorSimCrowd.new()
	crowd.name = "MavsRefugeSimCrowd"
	crowd.mode = "skywatch"
	crowd.external_sim_driven = true
	crowd.cloth_hero_dist = 6.5
	crowd.mid_mesh_dist = 20.0
	crowd.far_mesh_dist = 24.0
	crowd.far_share_dist = 36.0
	crowd.near_ik_max = 4
	crowd.cull_dist = 82.0
	if "spawn_batch_per_frame" in crowd:
		crowd.set("spawn_batch_per_frame", 1)

	var specs: Array[Dictionary] = []
	var dummy_wp: Dictionary = {"pos": Vector3(-40.0, 205.0, -250.0), "dwell": 8.0, "snap_ground": false}

	# Slots `0 .. named_npcs.size()-1`: Persistent Named Chiefs, Elders, Coterie Leaders & Envoys
	for ni: int in range(mini(named_npcs.size(), POOL_NAMED)):
		var nd: Dictionary = named_npcs[ni]
		specs.append({
			"id": str(nd["id"]),
			"talk_name": str(nd["name"]),
			"people": str(nd["people"]),
			"tier": str(nd["tier"]),
			"body": str(nd["body"]),
			"seed": 4100 + ni * 53,
			"priority": (ni < 6) if (DisplayServer.get_name() == "headless" and not immediate) else true,
			"talk_lines": nd["lines"],
			"schedules": {"day": [dummy_wp]},
		})

	# Slots `POOL_NAMED .. POOL_NAMED + POOL_CITIZENS - 1`: Dynamic Pool (`15` Beast Riders + `6` Assimilated Izani + `3` Geomancers)
	var br_tiers: Array[String] = ["peasant", "trade", "amazon", "stalker", "lancer", "noble", "cataphract"]
	var iz_tiers: Array[String] = ["peasant", "trade", "noble", "peasant"]
	for pi: int in range(POOL_CITIZENS):
		var p_people: String = "beast_riders"
		var p_tier: String = br_tiers[pi % br_tiers.size()]
		if pi >= POOL_CITIZENS - 3:
			p_people = "geomancers"
			p_tier = "geo_13_bamboo_surveyor"
		elif pi >= POOL_CITIZENS - 9:
			p_people = "izani"
			p_tier = iz_tiers[pi % iz_tiers.size()]
		specs.append({
			"id": "mr_pool_%02d" % pi,
			"people": p_people,
			"tier": p_tier,
			"body": "mpfb_female" if (pi % 2 == 0) else "mpfb_male",
			"seed": 8200 + pi * 71,
			"priority": false,
			"schedules": {"day": [dummy_wp]},
		})

	crowd.spawn_specs = specs
	add_child(crowd)
	if immediate:
		crowd.flush_spawns()

	_update_citizen_poses_for_hour(fposmod(clock_min / 60.0, 24.0), 0.0)
	_refresh_lift_pallets()


func _init_room_occupancy_bindings() -> void:
	_room_residents.clear()
	_room_workers.clear()
	if arch == null or arch.room_lights.is_empty():
		return
	var res_rids: Array[String] = []
	var work_rids: Array[String] = []
	for rid_v: Variant in arch.room_lights.keys():
		var rid: String = str(rid_v)
		var rkind: String = str((arch.room_lights[rid] as Dictionary).get("kind", "apt"))
		if rkind in ["home", "fancy", "apt", "hut", "barracks", "web_bunks"]:
			res_rids.append(rid)
			_room_residents[rid] = []
		elif rkind in ["shop", "work", "workshop", "silkhouse", "dyeworks", "store", "armoury", "web_reel", "web_nursery", "web_larder"]:
			work_rids.append(rid)
			_room_workers[rid] = []
	if not res_rids.is_empty():
		var canopy_hhs: Array[Dictionary] = []
		for hhi: int in range(households.size()):
			var hh: Dictionary = households[hhi]
			if not bool(hh.get("in_coterie", false)):
				canopy_hhs.append(hh)
		if not canopy_hhs.is_empty():
			for ri: int in range(res_rids.size()):
				# Leave ~12% of guest/seasonal rooms unoccupied (`[]` -> dark!), bind the rest to real canopy households!
				if ri % 9 == 8:
					continue
				var rid_h: String = res_rids[ri]
				var hh_b: Dictionary = canopy_hhs[ri % canopy_hhs.size()]
				hh_b["room_id"] = rid_h
				for m_v: Variant in (hh_b["members"] as Array):
					(_room_residents[rid_h] as Array).append(int(m_v))
	if not work_rids.is_empty():
		var wi_assign: int = 0
		for ci: int in range(citizens.size()):
			if ci < COTERIE_VILLAGE_POP:
				continue
			if ci % 2 == 0:
				var rid_w: String = work_rids[wi_assign % work_rids.size()]
				wi_assign += 1
				(_room_workers[rid_w] as Array).append(ci)


func sync_room_occupancy_lights(lighting_off: bool = false, snap: bool = false, dt: float = 0.25) -> void:
	if arch == null or arch.room_lights.is_empty():
		return
	var hr: float = fposmod(clock_min / 60.0, 24.0)
	var states: Dictionary = {}
	for rid_v: Variant in arch.room_lights.keys():
		var rid: String = str(rid_v)
		var rkind: String = str((arch.room_lights[rid] as Dictionary).get("kind", "apt"))
		var lit_val: float = 0.0
		if rkind in ["home", "fancy", "apt", "hut", "barracks", "web_bunks"]:
			var res_list: Array = _room_residents.get(rid, []) as Array
			var awake_home: int = 0
			for ci_v: Variant in res_list:
				var c: Dictionary = citizens[int(ci_v)]
				var act_s: String = str(c["act"])
				if act_s == "SLEEP":
					continue # Sleeping occupant keeps lamps OFF!
				var sh: int = int(c["shift"])
				var at_home_hr: bool = (hr >= 17.3 and hr < 24.0) or (hr >= 4.8 and hr < 7.6) or (sh == 2 and (hr >= 7.8 and hr < 9.2 or hr >= 16.0 and hr < 19.8))
				if at_home_hr:
					awake_home += 1
			lit_val = 1.0 if awake_home > 0 else 0.0
		elif rkind in ["shop", "work", "workshop", "silkhouse", "dyeworks", "store", "armoury", "web_reel", "web_nursery", "web_larder"]:
			var wk_list: Array = _room_workers.get(rid, []) as Array
			var active_wk: int = 0
			for wci_v: Variant in wk_list:
				var cw: Dictionary = citizens[int(wci_v)]
				if str(cw["act"]) == "WORK" and ((hr >= 6.2 and hr < 20.6) or int(cw["shift"]) == 2):
					active_wk += 1
					break
			lit_val = 0.92 if active_wk > 0 else 0.0
		elif rkind in ["tavern", "inn", "communal_kitchen", "mess"]:
			lit_val = 1.0 if (hr >= 5.5 and hr < 23.85) else 0.0
		elif rkind == "conc_hall":
			lit_val = 0.72
		elif rkind in ["shrine", "toll_house"]:
			lit_val = 0.62
		states[rid] = lit_val
	var res_counts: Dictionary = arch.apply_room_occupancy_lights(states, lighting_off, snap, dt)
	metrics["lit_rooms"] = int(res_counts.get("lit_rooms", 0))
	metrics["sleeping_dark_rooms"] = int(res_counts.get("dark_rooms", 0))


# ---------------------------------------------------------------------------
# 5. Double-Entry Conservation Ledger & 72h EMA Dynamic Scarcity Pricing
# ---------------------------------------------------------------------------
func _total_world_stock(good: String) -> float:
	var sum_kg: float = float(in_transit_stock.get(good, 0.0))
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		sum_kg += float((hd["stocks"] as Dictionary).get(good, 0.0))
	for st: Dictionary in interiors.market_stalls:
		if str(st["good"]) == good:
			sum_kg += float(st.get("stock_kg", 0.0))
	for hh: Dictionary in households:
		sum_kg += float((hh["pantry"] as Dictionary).get(good, 0.0))
	for nhh: Dictionary in nomad_households:
		sum_kg += float((nhh["pantry"] as Dictionary).get(good, 0.0))
	# what the citizens carry: a packed meal, an errand's basket
	for c: Dictionary in citizens:
		sum_kg += float((c.get("pack", {}) as Dictionary).get(good, 0.0)) + float((c.get("basket", {}) as Dictionary).get(good, 0.0))
	# a band's trader home from a store with its basket
	for nm: Dictionary in nomad_members:
		sum_kg += float((nm.get("basket", {}) as Dictionary).get(good, 0.0))
	return sum_kg


func _init_price_baselines() -> void:
	for g: String in GOODS:
		var tot: float = maxf(25.0, _total_world_stock(g))
		stock_ema_72h[g] = tot
		target_stock[g] = tot
	_recompute_dynamic_prices()


func _recompute_dynamic_prices() -> void:
	var news_bias: float = 1.0
	if party_mode_ref != null and party_mode_ref.get("news") != null:
		var kn: RefCounted = party_mode_ref.get("news")
		var items_d: Dictionary = kn.get("items")
		for id_k: Variant in items_d.keys():
			var id_s: String = str(id_k)
			var rec_n: Dictionary = items_d[id_k]
			if float(kn.call("fresh", id_s, clock_min)) > 0.1 and float(rec_n.get("tone", 0.0)) < -0.3:
				news_bias = 1.06
				break
	for g: String in GOODS:
		var base_p: float = float(BASE_PRICES.get(g, 1.0)) * (0.80 if g == "lamp_oil" else 1.0)
		var tgt: float = maxf(20.0, float(target_stock.get(g, 100.0)))
		var cur_ema: float = maxf(10.0, float(stock_ema_72h.get(g, tgt)))
		var scarcity: float = clampf(pow(tgt / cur_ema, 0.55), 0.70, 1.65)
		dynamic_prices[g] = snappedf(base_p * scarcity * news_bias, 0.01)


func get_unit_price(good: String) -> float:
	if dynamic_prices.has(good):
		return float(dynamic_prices[good])
	var bp: float = float(BASE_PRICES.get(good, 1.0))
	return bp * 0.80 if good == "lamp_oil" else bp


func _reset_conservation_ledger() -> void:
	ledger.clear()
	for g: String in GOODS:
		var init_kg: float = _total_world_stock(g)
		ledger[g] = {
			"opening": init_kg,
			"produced": 0.0,
			"imported": 0.0,
			"exported": 0.0,
			"consumed": 0.0,
			"spoiled": 0.0,
			"stolen": 0.0,
		}
	money["opening"] = float(money["treasury"]) + float(money["citizens"]) + float(money["geomancers"]) + float(money["tills"])
	money["imported"] = 0.0
	money["exported"] = 0.0
	money["stolen"] = 0.0


func get_ledger_report() -> Dictionary:
	var max_res: float = 0.0
	var per_good: Dictionary = {}
	for g: String in GOODS:
		var L: Dictionary = ledger[g]
		var closing: float = _total_world_stock(g)
		var expected: float = float(L["opening"]) + float(L["produced"]) + float(L["imported"]) \
			- float(L["exported"]) - float(L["consumed"]) - float(L["spoiled"]) - float(L["stolen"])
		var res: float = absf(expected - closing)
		max_res = maxf(max_res, res)
		per_good[g] = {
			"opening": L["opening"],
			"closing": closing,
			"in_transit": float(in_transit_stock.get(g, 0.0)),
			"price": get_unit_price(g),
			"residual": res,
		}

	var m_closing: float = float(money["treasury"]) + float(money["citizens"]) + float(money["geomancers"]) + float(money["tills"])
	var m_expected: float = float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"])
	var m_res: float = absf(m_expected - m_closing)
	max_res = maxf(max_res, m_res)
	metrics["ledger_max_res"] = max_res
	return {
		"max_residual": max_res,
		"money_residual": m_res,
		"treasury": money["treasury"],
		"royalty_paid": money["royalty_paid"],
		"goods": per_good,
	}


func off_bed_sleepers() -> int:
	var bad: int = 0
	for c: Dictionary in citizens:
		if str(c["act"]) == "SLEEP":
			if (c["pos"] as Vector3).distance_to(c["bed_pos"] as Vector3) > 0.45:
				bad += 1
	for nd: Dictionary in named_npcs:
		if str(nd["act"]) == "SLEEP":
			if (nd["pos"] as Vector3).distance_to(nd["bed_pos"] as Vector3) > 0.45:
				bad += 1
	for nm: Dictionary in nomad_members:
		if bool(nm.get("present", false)) and str(nm["act"]) == "SLEEP":
			if (nm["pos"] as Vector3).distance_to(nm["bed_pos"] as Vector3) > 0.45:
				bad += 1
	metrics["off_bed_sleepers"] = bad
	return bad


# ---------------------------------------------------------------------------
# Embodied Nomad & Flyer-Band Unit Registration (`0.00000` Conserved Rations + `0` Off-Bed Sleepers!)
# ---------------------------------------------------------------------------
func register_nomad_band_unit(
	slot_idx: int,
	band_info: Dictionary,
	camp_pos: Vector3,
	camp_yaw: float,
	mount_pos: Vector3,
	market_pos: Vector3,
	is_pitched: bool
) -> Dictionary:
	var hh_idx: int = nomad_households.size()
	var nhh := {
		"id": "nomad_hh_%02d" % slot_idx,
		"slot_idx": slot_idx,
		"band_name": str(band_info.get("name", "Nomad Band")),
		"archetype": str(band_info.get("archetype", "rooted")),
		"berth_kind": str(band_info.get("berth_kind", "moot_ground")),
		"home_hub": str(band_info.get("home_hub", "mavs_refuge")),
		"pitched": false,
		"members": [],
		"pantry": {"grain": 0.0, "dried_fish": 0.0, "roasted_meat": 0.0, "glow_fungus": 0.0, "lamp_oil": 0.0},
		"clothes_cond": 0.90,
		"tools_cond": 0.92,
	}
	nomad_households.append(nhh)
	_open_band_purse(nhh)

	var cult_p: String = str(band_info.get("naming_culture", band_info.get("culture_pack", "beast_riders")))
	var people_s: String = "izani" if cult_p == "izani" else ("geomancers" if cult_p in ["geomancers", "yuni"] else "beast_riders")
	var role_titles: Array[String] = [
		str(band_info.get("envoy_title", "Band Chieftain")),
		"Flyer-Bay Wing-Handler" if str(band_info.get("berth_kind", "")) == "canopy_flyer" else "Beast-Handler",
		"Caravan Factor & Trader",
		"Wing-Scout" if str(band_info.get("berth_kind", "")) == "canopy_flyer" else "Camp Outrider",
	]
	var right_v := Vector3(cos(camp_yaw), 0.0, -sin(camp_yaw))
	var fwd_v := Vector3(sin(camp_yaw), 0.0, cos(camp_yaw))
	var father_nm: Dictionary = {}
	var mother_nm: Dictionary = {}

	for mi: int in range(4):
		var m_idx: int = nomad_members.size()
		(nhh["members"] as Array).append(m_idx)
		var mem_id: String = "nomad_mem_%02d_%d" % [slot_idx, mi]
		var sex_nm: String = "m" if mi == 0 else ("f" if mi == 1 else ("m" if (slot_idx + mi) % 2 == 0 else "f"))
		var kin_nm: Dictionary = KSimNames.make_household_kin(father_nm, mother_nm) if mi >= 2 else {}
		var nrec_nm: Dictionary = KSimNames.draw_person("mavs", mem_id, cult_p, sex_nm, "noble" if mi == 0 else "common", kin_nm)
		if mi == 0:
			father_nm = nrec_nm
		elif mi == 1:
			mother_nm = nrec_nm
		var bed_off: Vector3 = right_v * (float(mi - 1.5) * 0.85) - fwd_v * 0.45 + Vector3(0.0, 0.08, 0.0)
		var duty_p: Vector3 = camp_pos + fwd_v * 2.8
		var ntrade_k: String = "craft"
		if mi == 1:
			duty_p = mount_pos
			ntrade_k = "herd"
		elif mi == 2:
			duty_p = market_pos
			ntrade_k = "market"
		elif mi == 3:
			duty_p = camp_pos + fwd_v * 4.2 + right_v * 2.4
			ntrade_k = "craft"
		var soc_p: Vector3 = camp_pos + fwd_v * 3.1 + right_v * (float(mi - 1.5) * 1.35)
		nomad_members.append({
			"id": mem_id,
			"is_nomad": true,
			"nomad_idx": m_idx,
			"nhh_idx": hh_idx,
			"slot_idx": slot_idx,
			"member_role_idx": mi,
			"name": "%s · %s (%s)" % [str(nrec_nm["typed"]), role_titles[mi], str(band_info.get("name", "Nomad Band"))],
			"person_name": str(nrec_nm["typed"]),
			"given_name": str(nrec_nm["given"]),
			"name_gloss": str(nrec_nm["gloss"]),
			"name_culture": str(nrec_nm["culture"]),
			"name_key": str(nrec_nm["key"]),
			"sex": str(nrec_nm["sex"]),
			"role": role_titles[mi],
			"trade_key": ntrade_k,
			"band_name": str(band_info.get("name", "Nomad Band")),
			"archetype": str(band_info.get("archetype", "rooted")),
			"berth_kind": str(band_info.get("berth_kind", "moot_ground")),
			"home_hub": str(band_info.get("home_hub", "mavs_refuge")),
			"people": people_s,
			"present": false,
			"shift": 0,
			"bed_pos": camp_pos + bed_off,
			"bed_yaw": camp_yaw,
			"work_pos": duty_p,
			"work_pos_b": camp_pos + fwd_v * 1.6 - right_v * 2.0,
			"social_pos": soc_p,
			"override_pos": null,
			"override_act": "",
			"pos": duty_p,
			"yaw": camp_yaw,
			"act": "TRANSIT",
			"moving": false,
			"outdoor": false,
			"disposition": 42.0,
			"happiness": 85.0,
			"needs": {
				"eat": 84.0, "drink": 86.0, "sleep": 84.0,
				"socialize": 82.0, "relax": 80.0, "contemplate": 78.0, "material": 88.0,
			},
		})
	metrics["nomad_members_total"] = nomad_members.size()
	set_nomad_band_pitched(slot_idx, is_pitched, camp_pos, camp_yaw, mount_pos, market_pos, band_info)
	return nhh


func set_nomad_band_pitched(
	slot_idx: int,
	is_pitched: bool,
	camp_pos: Vector3,
	camp_yaw: float,
	mount_pos: Vector3,
	market_pos: Vector3,
	band_info: Dictionary = {}
) -> void:
	var nhh_idx: int = -1
	for hi: int in range(nomad_households.size()):
		if int(nomad_households[hi]["slot_idx"]) == slot_idx:
			nhh_idx = hi
			break
	if nhh_idx < 0:
		return
	var nhh: Dictionary = nomad_households[nhh_idx]
	var was_pitched: bool = bool(nhh["pitched"])
	var prev_band_name: String = str(nhh["band_name"])
	if not band_info.is_empty():
		nhh["band_name"] = str(band_info.get("name", nhh["band_name"]))
		nhh["archetype"] = str(band_info.get("archetype", nhh["archetype"]))
		nhh["home_hub"] = str(band_info.get("home_hub", nhh["home_hub"]))

	var pantry: Dictionary = nhh["pantry"]
	if is_pitched and not was_pitched:
		# Unpack conserved trail rations on arrival (`imported` -> `pantry`, `0.00000` residual!)
		var pack_rations := {"grain": 1.1, "roasted_meat": 0.85, "dried_fish": 0.75, "lamp_oil": 0.25}
		for pg_k: String in pack_rations.keys():
			if ledger.has(pg_k):
				var kg_in: float = float(pack_rations[pg_k])
				pantry[pg_k] = float(pantry.get(pg_k, 0.0)) + kg_in
				(ledger[pg_k] as Dictionary)["imported"] = float((ledger[pg_k] as Dictionary)["imported"]) + kg_in
	elif (not is_pitched) and was_pitched:
		# Pack remaining camp rations into saddlebags on departure (`pantry` -> `exported`, `0.00000` residual!)
		for pg_k2: Variant in pantry.keys():
			var gs: String = str(pg_k2)
			var rem_kg: float = float(pantry[gs])
			if rem_kg > 0.0 and ledger.has(gs):
				(ledger[gs] as Dictionary)["exported"] = float((ledger[gs] as Dictionary)["exported"]) + rem_kg
			pantry[gs] = 0.0

	nhh["pitched"] = is_pitched
	var right_v := Vector3(cos(camp_yaw), 0.0, -sin(camp_yaw))
	var fwd_v := Vector3(sin(camp_yaw), 0.0, cos(camp_yaw))
	var cult_p: String = str(band_info.get("naming_culture", band_info.get("culture_pack", "beast_riders"))) if not band_info.is_empty() else "beast_riders"
	var people_s: String = "izani" if cult_p == "izani" else ("geomancers" if cult_p in ["geomancers", "yuni"] else "beast_riders")
	var role_titles: Array[String] = [
		str(band_info.get("envoy_title", "Band Chieftain")) if not band_info.is_empty() else "Band Chieftain",
		"Flyer-Bay Wing-Handler" if str(nhh.get("berth_kind", "")) == "canopy_flyer" else "Beast-Handler",
		"Caravan Factor & Trader",
		"Wing-Scout" if str(nhh.get("berth_kind", "")) == "canopy_flyer" else "Camp Outrider",
	]
	var band_rotated: bool = (not band_info.is_empty()) and (str(nhh["band_name"]) != prev_band_name)
	var father_rot: Dictionary = {}
	var mother_rot: Dictionary = {}

	for m_v: Variant in (nhh["members"] as Array):
		var nm: Dictionary = nomad_members[int(m_v)]
		var mi: int = int(nm["member_role_idx"])
		nm["present"] = is_pitched
		if not band_info.is_empty():
			if band_rotated:
				var rot_id: String = "%s|%s" % [str(nm["id"]), str(nhh["band_name"])]
				var rot_kin: Dictionary = KSimNames.make_household_kin(father_rot, mother_rot) if mi >= 2 else {}
				var rot_rec: Dictionary = KSimNames.draw_person("mavs", rot_id, cult_p, str(nm.get("sex", "m")), "noble" if mi == 0 else "common", rot_kin)
				if mi == 0:
					father_rot = rot_rec
				elif mi == 1:
					mother_rot = rot_rec
				nm["person_name"] = str(rot_rec["typed"])
				nm["given_name"] = str(rot_rec["given"])
				nm["name_gloss"] = str(rot_rec["gloss"])
				nm["name_culture"] = str(rot_rec["culture"])
				nm["name_key"] = str(rot_rec["key"])
			nm["band_name"] = str(nhh["band_name"])
			nm["archetype"] = str(nhh["archetype"])
			nm["home_hub"] = str(nhh["home_hub"])
			nm["people"] = people_s
			nm["role"] = role_titles[mi]
			nm["name"] = "%s · %s (%s)" % [str(nm.get("person_name", role_titles[mi])), role_titles[mi], str(nhh["band_name"])]
		var bed_off: Vector3 = right_v * (float(mi - 1.5) * 0.85) - fwd_v * 0.45 + Vector3(0.0, 0.08, 0.0)
		nm["bed_pos"] = camp_pos + bed_off
		nm["bed_yaw"] = camp_yaw
		var duty_p: Vector3 = camp_pos + fwd_v * 2.8
		if mi == 1:
			duty_p = mount_pos
		elif mi == 2:
			duty_p = market_pos
		elif mi == 3:
			duty_p = camp_pos + fwd_v * 4.2 + right_v * 2.4
		nm["work_pos"] = duty_p
		nm["social_pos"] = camp_pos + fwd_v * 3.1 + right_v * (float(mi - 1.5) * 1.35)
		if not is_pitched:
			nm["override_pos"] = null
			nm["override_act"] = ""
			nm["outdoor"] = false
			nm["act"] = "TRANSIT"
			nm["moving"] = false

	var pres_n: int = 0
	for nm_c: Dictionary in nomad_members:
		if bool(nm_c.get("present", false)):
			pres_n += 1
	metrics["nomad_members_present"] = pres_n
	_update_nomad_poses_for_hour(fposmod(clock_min / 60.0, 24.0), 0.0)


func set_nomad_band_stage_override(
	slot_idx: int,
	spawn_at: Variant,
	target_base: Variant,
	camp_yaw: float,
	override_act: String
) -> void:
	var right_v := Vector3(cos(camp_yaw), 0.0, -sin(camp_yaw))
	var fwd_v := Vector3(sin(camp_yaw), 0.0, cos(camp_yaw))
	for nhh: Dictionary in nomad_households:
		if int(nhh["slot_idx"]) != slot_idx:
			continue
		for m_v: Variant in (nhh["members"] as Array):
			var nm: Dictionary = nomad_members[int(m_v)]
			var mi: int = int(nm["member_role_idx"])
			var off_v: Vector3 = right_v * (float(mi - 1.5) * 1.15) + fwd_v * (0.9 if mi % 2 == 0 else -0.7)
			if spawn_at is Vector3:
				nm["pos"] = (spawn_at as Vector3) + right_v * (float(mi - 1.5) * 0.75)
			if target_base is Vector3:
				nm["override_pos"] = (target_base as Vector3) + off_v
				nm["override_act"] = override_act
			else:
				nm["override_pos"] = null
				nm["override_act"] = ""
		break


# ---------------------------------------------------------------------------
# 6. Stepping the Simulation (`step_minutes` + `step_frame` at `KGamePace` One-Pace!)
# ---------------------------------------------------------------------------
func step_minutes(total_min: float) -> void:
	var rem: float = maxf(0.0, total_min)
	while rem > 1e-6:
		var dt_m: float = minf(SLICE_MIN, rem)
		rem -= dt_m
		clock_min += dt_m
		_tick_slice(dt_m)


func step_frame(dt: float, target_day_hour_min: float, viewer_pos: Vector3) -> void:
	if target_day_hour_min > clock_min:
		var delta_m: float = minf(target_day_hour_min - clock_min, 30.0)
		step_minutes(delta_m)
	elif target_day_hour_min < clock_min - 1.0:
		clock_min = target_day_hour_min
		_update_citizen_poses_for_hour(fposmod(clock_min / 60.0, 24.0), 0.0)

	_step_convoys_visual(dt, viewer_pos)
	_refresh_lift_pallets()

	_cargo_vis_acc += dt
	if _cargo_vis_acc >= 2.0:
		_cargo_vis_acc = 0.0
		_sync_dirty_hold_containers(viewer_pos)
		_sync_stall_wares()

	_embody_acc += dt
	var reassign: bool = _embody_acc >= EMBODY_INTERVAL
	if reassign:
		_embody_acc = 0.0
	_update_crowd_embodiment(dt, viewer_pos, reassign)

	_room_light_acc += dt
	if _room_light_acc >= 0.45:
		var dt_rl: float = _room_light_acc
		_room_light_acc = 0.0
		sync_room_occupancy_lights(false, false, dt_rl)


func _tick_slice(dt_m: float) -> void:
	var dt_hr: float = dt_m / 60.0
	var hr: float = fposmod(clock_min / 60.0, 24.0)
	var eff_mult: float = clampf(float(metrics.get("worker_efficiency", 1.0)), 0.65, 1.15)

	# 1. Workshops, Coterie Orchards/Quay & Bough-Farms produce goods (scaled by Happiness -> Worker Efficiency), only
	# with a hand at work there (KTownWork: a hand counts once arrived at its works at WORK)
	# (a hand whose task ends within this slice is already on its way: not counted, so nothing is made after it leaves)
	var present: Dictionary = {}
	for c_w: Dictionary in citizens:
		if str(c_w["act"]) == "WORK" and clock_min >= float(c_w["t1"]) and clock_min + dt_m < float(c_w["t_end"]):
			present[str(c_w["place"])] = int(present.get(str(c_w["place"]), 0)) + 1
	for ws: Dictionary in workshops:
		var rkey: String = str(ws["recipe_key"])
		var rec: Dictionary = RECIPES[rkey]
		var hd: Dictionary = holds[str(ws["hold_id"])]
		var stocks: Dictionary = hd["stocks"]
		var rate: float = float(rec["rate_hr"]) * eff_mult * dt_hr * KTownWork.crew_share(float(present.get(str(ws["id"]), 0)), 1) * float(gov_k.get(str(ws["id"]), 1.0))
		if rate <= 0.0:
			continue
		var in_d: Dictionary = rec["in"]
		var out_d: Dictionary = rec["out"]

		var can_make: bool = true
		for ig_v: Variant in in_d.keys():
			var ig: String = str(ig_v)
			if float(stocks.get(ig, 0.0)) < float(in_d[ig]) * rate:
				can_make = false
				break
		if can_make:
			for og_v: Variant in out_d.keys():
				var og: String = str(og_v)
				if not _can_deposit_into_hold(hd, og, float(out_d[og]) * rate):
					can_make = false
					break
		if can_make:
			for ig_v2: Variant in in_d.keys():
				var ig2: String = str(ig_v2)
				var used_kg: float = float(in_d[ig2]) * rate
				stocks[ig2] = float(stocks[ig2]) - used_kg
				(ledger[ig2] as Dictionary)["consumed"] = float((ledger[ig2] as Dictionary)["consumed"]) + used_kg
			for og_v2: Variant in out_d.keys():
				var og2: String = str(og_v2)
				var made_kg: float = float(out_d[og2]) * rate
				stocks[og2] = float(stocks.get(og2, 0.0)) + made_kg
				(ledger[og2] as Dictionary)["produced"] = float((ledger[og2] as Dictionary)["produced"]) + made_kg
				metrics["produced_kg"] = float(metrics["produced_kg"]) + made_kg
			hd["dirty"] = true

	# 2. Yuni Geomancer Licensed Oil Enclave (`yuni.oil.mavs`): refines lamp-oil & remits 10% Royalty!
	if holds.has("yuni_oil_export_dock"):
		var y_hd: Dictionary = holds["yuni_oil_export_dock"]
		var y_st: Dictionary = y_hd["stocks"]
		var oil_made: float = 1.9 * dt_hr
		if _can_deposit_into_hold(y_hd, "lamp_oil", oil_made):
			y_st["lamp_oil"] = float(y_st.get("lamp_oil", 0.0)) + oil_made
			(ledger["lamp_oil"] as Dictionary)["produced"] = float((ledger["lamp_oil"] as Dictionary)["produced"]) + oil_made
			metrics["produced_kg"] = float(metrics["produced_kg"]) + oil_made
			_royalty_due += oil_made * float(BASE_PRICES["lamp_oil"]) * 0.10
			var pay_t: float = 0.0
			if _royalty_due >= 0.01:
				pay_t = _pay(ENCLAVE, TREASURY, floorf(_royalty_due * 100.0) / 100.0, "oil royalty")
				_royalty_due -= pay_t
			if pay_t > 0.0:
				money["royalty_paid"] = float(money["royalty_paid"]) + pay_t
				royalty_remitted.emit(pay_t, oil_made)

	# 3. Advance Ground Convoys & Canopy Porters (`KGamePace` One-Pace + conserved `in_transit_stock`!)
	_step_convoys_sim(dt_m)
	_step_porters_sim(dt_m)

	# 4. Household 2-Food = `3x` Fill Meals (`maxShare <= 0.50`, full human appetite `0.452 kg/d` + hearth `lamp_oil`)
	var eat_window: bool = (hr >= 6.5 and hr <= 8.2) or (hr >= 12.3 and hr <= 14.0) or (hr >= 18.5 and hr <= 20.6)
	if eat_window and not nomad_households.is_empty():
		var nh_idx: int = int(floorf(clock_min * 2.0)) % nomad_households.size()
		var nhh_m: Dictionary = nomad_households[nh_idx]
		if bool(nhh_m.get("pitched", false)):
			_serve_household_meal(nhh_m, true)

	# 5. Hourly Spoilage, Beast Low-G Feed (`0.667`), Tool Wear, 72h EMA Prices & Citizen Needs/Happiness Rollup!
	_hourly_acc_min += dt_m
	if _hourly_acc_min >= 60.0:
		var hrs_elapsed: float = floorf(_hourly_acc_min / 60.0)
		_hourly_acc_min -= hrs_elapsed * 60.0
		_step_hourly_audits(hrs_elapsed)

	_daily_acc_min += dt_m
	if _daily_acc_min >= 1440.0:
		_daily_acc_min -= 1440.0
		_step_daily_clothes_wear()
		# the day's close: the market's till past its float to the treasury (the Confederacy pays no town wages)
		KTownMoney.day_close(kmoney, [MARKET_TILL], TREASURY, [], {"float": TILL_FLOAT}, _pay)
		if corpses != null:
			corpses.call("tick", clock_min)

	# 6. Update Citizen & Named NPC Schedules (`0` off-bed sleepers, the one town pace at `1x`!)
	_update_citizen_poses_for_hour(hr, dt_m)
	off_bed_sleepers()


## how near its pantry a band member stands to eat the band's meal, metres
const BAND_MEAL_M := 12.0


func _serve_household_meal(hh: Dictionary, is_nomad_hh: bool = false) -> void:
	# (the pantry is filled by the band's trader, walked from a store with a basket: _nomad_errand_step)
	var pantry: Dictionary = hh["pantry"]
	# a band eats at its camp: those standing by the pantry then, none if all are away
	var at_meal: Array = []
	if is_nomad_hh:
		var pp: Vector3 = _nomad_pantry_pos(hh)
		for m0: Variant in (hh["members"] as Array):
			var nm0: Dictionary = nomad_members[int(m0)]
			if bool(nm0.get("present", false)) and (nm0["pos"] as Vector3).distance_to(pp) <= BAND_MEAL_M:
				at_meal.append(int(m0))
		if at_meal.is_empty():
			return

	# Pick up to 2 distinct foods (`maxShare = 0.50` anti-monoculture basket -> `2-food = 3x fill` bonus!)
	var avail_foods: Array[String] = []
	for fg2: String in FOOD_GOODS:
		if float(pantry.get(fg2, 0.0)) >= 0.16:
			avail_foods.append(fg2)
	if avail_foods.is_empty():
		return

	var members: Array = hh["members"]
	var total_portion: float = (HUMAN_DAILY_FOOD_KG / 3.0) * float(maxi(1, members.size()))
	var two_food: bool = avail_foods.size() >= 2
	if two_food:
		var g_a: String = avail_foods[0]
		var g_b: String = avail_foods[1]
		var half_kg: float = minf(total_portion * 0.50, minf(float(pantry[g_a]), float(pantry[g_b])))
		if half_kg > 0.02:
			pantry[g_a] = float(pantry[g_a]) - half_kg
			pantry[g_b] = float(pantry[g_b]) - half_kg
			(ledger[g_a] as Dictionary)["consumed"] = float((ledger[g_a] as Dictionary)["consumed"]) + half_kg
			(ledger[g_b] as Dictionary)["consumed"] = float((ledger[g_b] as Dictionary)["consumed"]) + half_kg
			metrics["meals_eaten"] = int(metrics["meals_eaten"]) + members.size()
			metrics["two_food_meals"] = int(metrics["two_food_meals"]) + members.size()
	else:
		var g_only: String = avail_foods[0]
		var eat_kg: float = minf(total_portion * 0.50, float(pantry[g_only]))
		if eat_kg > 0.02:
			pantry[g_only] = float(pantry[g_only]) - eat_kg
			(ledger[g_only] as Dictionary)["consumed"] = float((ledger[g_only] as Dictionary)["consumed"]) + eat_kg
			metrics["meals_eaten"] = int(metrics["meals_eaten"]) + members.size()

	# Hearth `lamp_oil` cooking fuel
	var oil_burn: float = minf(0.02, float(pantry.get("lamp_oil", 0.0)))
	if oil_burn > 0.001:
		pantry["lamp_oil"] = float(pantry["lamp_oil"]) - oil_burn
		(ledger["lamp_oil"] as Dictionary)["consumed"] = float((ledger["lamp_oil"] as Dictionary)["consumed"]) + oil_burn

	# 2-food variety yields `3x` per half-portion (`+36` satiety vs `+14` single-staple!)
	var fill_gain: float = 36.0 if two_food else 14.0
	for m_idx_v: Variant in members:
		var ci_m: int = int(m_idx_v)
		if is_nomad_hh:
			if ci_m in at_meal:
				var nm_e: Dictionary = nomad_members[ci_m]
				nm_e["ate_pos"] = nm_e["pos"]
				nm_e["ate_min"] = clock_min
				var n_nds: Dictionary = nm_e["needs"]
				n_nds["eat"] = clampf(float(n_nds["eat"]) + fill_gain, 0.0, 100.0)
				n_nds["drink"] = clampf(float(n_nds["drink"]) + 24.0, 0.0, 100.0)
		elif ci_m >= 0 and ci_m < citizens.size():
			var nds: Dictionary = citizens[ci_m]["needs"]
			nds["eat"] = clampf(float(nds["eat"]) + fill_gain, 0.0, 100.0)
			nds["drink"] = clampf(float(nds["drink"]) + 24.0, 0.0, 100.0)


# ---------------------------------------------------------------------------
# 5b. The governor (KTownGovern, the audit's G1): the workshops run at what the town uses and a few days' cover, over
# its books (KTownBooks on the ledger) and its supply line (the holds and stalls, and what porters and convoys carry);
# food is made at no less than the full rate, the town's table never left to the order-up-to rule
# ---------------------------------------------------------------------------
const GOVERN := {"cover": 3.0, "least": {"prism_resin": 300.0, "raw_silk": 120.0, "silk_cloth": 120.0, "dyed_silk": 80.0,
	"bone_spears": 60.0, "leather_tack": 80.0, "fungus_ale": 120.0, "cordage": 80.0, "lamp_oil": 120.0},
	"minBy": {"grain": 1.0, "glow_fungus": 1.0, "dried_fish": 1.0, "roasted_meat": 1.0}}
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}                   # workshop id -> the governor's multiplier on its recipe's full rate


func _books_totals() -> Dictionary:
	var out := {"made": {}, "used": {}, "short": {}, "exported": {}, "imported": {}, "spoiled": {}}
	for g: String in ledger.keys():
		var L: Dictionary = ledger[g]
		(out["made"] as Dictionary)[g] = float(L["produced"])
		(out["used"] as Dictionary)[g] = float(L["consumed"])
		(out["exported"] as Dictionary)[g] = float(L["exported"])
		(out["imported"] as Dictionary)[g] = float(L["imported"])
		(out["spoiled"] as Dictionary)[g] = float(L["spoiled"])
	return out


func _govern_hour() -> void:
	if ledger.is_empty():
		return
	if books == null:
		books = KTownBooks.new()
		governor = KTownGovern.new(GOVERN)
		books.call("rebase", _books_totals())
	books.call("observe", clock_min, _books_totals())
	var recipes := {}
	var ins := {}
	for ws: Dictionary in workshops:
		var rc: Dictionary = RECIPES[str(ws["recipe_key"])]
		var outs: Array = (rc["out"] as Dictionary).keys()
		recipes[str(ws["id"])] = {"out": outs}
		for og: Variant in outs:
			if not ins.has(og):
				ins[og] = {}
			for ig: Variant in (rc["in"] as Dictionary):
				ins[og][ig] = float((rc["in"] as Dictionary)[ig]) / float((rc["out"] as Dictionary)[og])
	var pos := {}
	for hid_k: Variant in holds.keys():
		var st: Dictionary = (holds[hid_k] as Dictionary)["stocks"]
		for g: Variant in st:
			pos[g] = float(pos.get(g, 0.0)) + float(st[g])
	for ms: Dictionary in interiors.market_stalls:
		pos[str(ms["good"])] = float(pos.get(str(ms["good"]), 0.0)) + float(ms.get("stock_kg", 0.0))
	for g2: Variant in in_transit_stock:
		pos[g2] = float(pos.get(g2, 0.0)) + float(in_transit_stock[g2])
	gov_k = governor.call("look", clock_min, books, recipes, ins, func(g: Variant) -> float: return float(pos.get(g, 0.0)))


func _step_hourly_audits(hrs: float) -> void:
	_govern_hour()
	# 1. Perishable Spoilage (`_book_spoil` -> `ledger[g]["spoiled"]`)
	for pg_v: Variant in PERISHABLE_RATE_HR.keys():
		var pg: String = str(pg_v)
		var r_spoil: float = float(PERISHABLE_RATE_HR[pg]) * hrs
		for hid_k: Variant in holds.keys():
			var hd: Dictionary = holds[hid_k]
			var st: Dictionary = hd["stocks"]
			var cur_s: float = float(st.get(pg, 0.0))
			if cur_s > 2.0:
				var sp_kg: float = cur_s * r_spoil
				st[pg] = cur_s - sp_kg
				(ledger[pg] as Dictionary)["spoiled"] = float((ledger[pg] as Dictionary)["spoiled"]) + sp_kg
				metrics["spoiled_kg"] = float(metrics["spoiled_kg"]) + sp_kg
				hd["dirty"] = true

	# 2. Mount & Pack Beast Feed (`BEAST_LOW_G_FEED = 0.667` strictly for herbivores & carnivore raptors/flyers!)
	var herb_feed: float = 0.85 * BEAST_LOW_G_FEED * hrs
	var carn_feed: float = 0.55 * BEAST_LOW_G_FEED * hrs
	_consume_world_hold_good("grain", herb_feed, "beast_feed")
	_consume_world_hold_good("dried_fish", carn_feed, "beast_feed")

	# 3. Workshop Tool & Tack Wear (`cordage`, `leather_tack`, `bone_spears`)
	for tg: String in TOOL_GOODS:
		_consume_world_hold_good(tg, 0.16 * hrs, "wear")

	# 4. 72h EMA Stock & Dynamic Scarcity Price Update
	var alpha: float = clampf(hrs / 72.0, 0.01, 0.25)
	for g: String in GOODS:
		var cur_tot: float = _total_world_stock(g)
		stock_ema_72h[g] = lerpf(float(stock_ema_72h.get(g, cur_tot)), cur_tot, alpha)
	_recompute_dynamic_prices()

	# 5. Citizen 7-Needs Decay/Recovery -> Non-Linear Pain -> Vital Floor -> Happiness & Worker Efficiency!
	var sum_hap: float = 0.0
	var sampled: int = 0
	for ci: int in range(0, citizens.size(), 4):
		var c: Dictionary = citizens[ci]
		var nds: Dictionary = c["needs"]
		var act_s: String = str(c["act"])
		nds["sleep"] = clampf(float(nds["sleep"]) + (9.5 * hrs if act_s == "SLEEP" else -1.85 * hrs), 10.0, 100.0)
		nds["relax"] = clampf(float(nds["relax"]) + (6.5 * hrs if act_s in ["SOCIALIZE", "SLEEP"] else -1.25 * hrs), 12.0, 100.0)
		nds["contemplate"] = clampf(float(nds["contemplate"]) + (7.5 * hrs if act_s == "SOCIALIZE" else -0.80 * hrs), 15.0, 100.0)
		var hh_c: Dictionary = households[int(c["hh_id"])]
		nds["material"] = clampf(50.0 * (float(hh_c["clothes_cond"]) + float(hh_c["tools_cond"])), 20.0, 100.0)

		var pain_sum: float = 0.0
		for nk_v: Variant in nds.keys():
			var deficit: float = (100.0 - float(nds[nk_v])) / 100.0
			pain_sum += deficit * deficit * 18.0
		var vital_min: float = minf(float(nds["eat"]), minf(float(nds["drink"]), float(nds["sleep"])))
		var raw_hap: float = clampf(100.0 - pain_sum, 10.0, 100.0)
		if vital_min < 35.0:
			raw_hap = minf(raw_hap, vital_min + 18.0)
		c["happiness"] = raw_hap
		c["loyalty"] = lerpf(float(c["loyalty"]), clampf(raw_hap / 100.0, 0.25, 0.98), 0.08)
		sum_hap += raw_hap
		sampled += 1

	if sampled > 0:
		var avg_h: float = sum_hap / float(sampled)
		metrics["avg_happiness"] = snappedf(avg_h, 0.1)
		metrics["worker_efficiency"] = snappedf(clampf(0.65 + (avg_h / 100.0) * 0.48, 0.65, 1.15), 0.01)


func _step_daily_clothes_wear() -> void:
	for cg: String in CLOTHES_GOODS:
		_consume_world_hold_good(cg, 1.25, "wear")
	# Consume `fungus_ale` across taverns/households
	_consume_world_hold_good("fungus_ale", 2.40, "ale")


## how near a hold someone must be at work or eating for the beasts' feed, the tools' wear or the ale to come from it
const USE_NEAR_M := 30.0
var _users_min: float = -1.0
var _users_grid := {}


## the cells (USE_NEAR_M on a side) of those at work, eating or drinking now, rebuilt once a minute
func _users_now() -> Dictionary:
	if _users_min == clock_min:
		return _users_grid
	_users_min = clock_min
	_users_grid = {}
	for c: Dictionary in citizens:
		if str(c.get("act", "")) in ["WORK", "EAT", "DRINK"] and not bool(c.get("moving", false)):
			var p: Vector3 = c["pos"]
			var cell := Vector2i(int(floor(p.x / USE_NEAR_M)), int(floor(p.z / USE_NEAR_M)))
			if not _users_grid.has(cell):
				_users_grid[cell] = []
			(_users_grid[cell] as Array).append(p)
	return _users_grid


func _someone_at(p: Vector3) -> bool:
	var g: Dictionary = _users_now()
	var cell := Vector2i(int(floor(p.x / USE_NEAR_M)), int(floor(p.z / USE_NEAR_M)))
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			for q: Variant in (g.get(cell + Vector2i(dx, dz), []) as Array):
				if Vector2((q as Vector3).x - p.x, (q as Vector3).z - p.z).length() < USE_NEAR_M:
					return true
	return false


## a good used up from the stores (the beasts' feed, the tools' wear, the ale): only from a store with someone at work or
## eating by it, the groom, the hand or the drinker, and the beasts never from a kitchen's pantry
func _consume_world_hold_good(good: String, want_kg: float, tag: String) -> void:
	var rem: float = want_kg
	for hid_k: Variant in holds.keys():
		if rem <= 1e-4:
			break
		var hd: Dictionary = holds[hid_k]
		if tag == "beast_feed" and str(hd["kind"]) == "kitchen":
			continue
		if float((hd["stocks"] as Dictionary).get(good, 0.0)) <= 2.0 or not _someone_at(hd["pos"] as Vector3):
			continue
		var st: Dictionary = hd["stocks"]
		var cur: float = float(st.get(good, 0.0))
		if cur > 2.0:
			var take: float = minf(rem, cur - 1.5)
			st[good] = cur - take
			(ledger[good] as Dictionary)["consumed"] = float((ledger[good] as Dictionary)["consumed"]) + take
			if tag == "beast_feed":
				metrics["beast_feed_kg"] = float(metrics["beast_feed_kg"]) + take
			elif tag == "wear":
				metrics["wear_kg"] = float(metrics["wear_kg"]) + take
			hd["dirty"] = true
			rem -= take


func _step_convoys_sim(dt_m: float) -> void:
	var min_sep: float = 999.0
	for cv: Dictionary in convoys:
		var total_l: float = float(cv["len"])
		var dir_f: float = float(cv["dir"])
		var s: float = float(cv["head_s"]) + dir_f * CONVOY_M_SIM_MIN * dt_m
		if s >= total_l - 4.0:
			s = total_l - 4.0
			cv["dir"] = -1.0
			_deliver_convoy_to_nearest_gate(cv)
		elif s <= CONVOY_HEADWAY_M * 3.0 + 4.0:
			s = CONVOY_HEADWAY_M * 3.0 + 4.0
			cv["dir"] = 1.0
			_deliver_convoy_to_nearest_gate(cv)
		cv["head_s"] = s

		var units: Array = cv["units"]
		var prev_p := Vector2(1e9, 1e9)
		for ui: int in range(units.size()):
			var us: float = clampf(s - float(ui) * CONVOY_HEADWAY_M, 0.0, total_l)
			var pose: Dictionary = _sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, us)
			var p2: Vector2 = pose["pos"]
			if ui > 0:
				min_sep = minf(min_sep, p2.distance_to(prev_p))
			prev_p = p2
	if min_sep < 900.0:
		metrics["min_veh_sep"] = min_sep


## a pack beast's panniers, kg (the parcel drawn on each)
const CONVOY_PACK_KG := 25.0
## a convoy's reload at its far end: what its panniers take up there, kg
const CONVOY_LOAD_KG := 12.0


func _deliver_convoy_to_nearest_gate(cv: Dictionary) -> void:
	var good: String = str(cv["good"])
	var carry_now: float = float(cv.get("carry_kg", 0.0))
	if carry_now > 0.01:
		for hid_k: Variant in holds.keys():
			var hd: Dictionary = holds[hid_k]
			if str(hd["kind"]) in ["ground_work", "quay", "storehouse"] and _can_deposit_into_hold(hd, good, carry_now):
				var st: Dictionary = hd["stocks"]
				st[good] = float(st.get(good, 0.0)) + carry_now
				in_transit_stock[good] = maxf(0.0, float(in_transit_stock.get(good, 0.0)) - carry_now)
				cv["carry_kg"] = 0.0
				((cv["cr"] as Dictionary)["load"] as Dictionary).clear()
				hd["dirty"] = true
				metrics["convoy_deliveries"] = int(metrics["convoy_deliveries"]) + 1
				metrics["lift_loads_hauled"] = int(metrics["lift_loads_hauled"]) + 1
				break
	# Reload fresh caravan import onto the convoy (`imported` -> `in_transit_stock` so ledger residual stays 0.00000!)
	if float(cv.get("carry_kg", 0.0)) < 0.01:
		var new_load: float = minf(CONVOY_LOAD_KG, KTownCarry.room_of(cv["cr"] as Dictionary, good, dens()))
		if new_load <= 0.01:
			return
		KTownCarry.load_add((cv["cr"] as Dictionary)["load"] as Dictionary, good, new_load)
		cv["carry_kg"] = new_load
		in_transit_stock[good] = float(in_transit_stock.get(good, 0.0)) + new_load
		(ledger[good] as Dictionary)["imported"] = float((ledger[good] as Dictionary)["imported"]) + new_load


## the Crown Market's wants on the one order book (KTownCarry): each stall wants what its bed has room for, of its good,
## from any hold; a porter at its lift's top claims one of its good, takes up what it can carry and what the hold nearest
## it has, and lands it at that stall
var book: Dictionary = KTownCarry.book()
var _book_hour: int = -1


func _post_stall_wants() -> void:
	var h: int = int(floorf(clock_min / 60.0))
	if h == _book_hour:
		return
	_book_hour = h
	KTownCarry.reopen(book)
	for ms: Dictionary in interiors.market_stalls:
		KTownCarry.standing(book, "", "stall:" + str(ms["id"]), str(ms["good"]), stall_room(ms))
	KTownCarry.prune(book)


func _stall_by_key(key: String) -> Dictionary:
	for ms: Dictionary in interiors.market_stalls:
		if "stall:" + str(ms["id"]) == key:
			return ms
	return {}


## a porter's minutes loading or unloading at an end, and waiting at the lift top for a want, game minutes
const PORTER_DWELL_MIN := 4.0
const PORTER_IDLE_MIN := 15.0


func _step_porters_sim(dt_m: float) -> void:
	_post_stall_wants()
	for pt: Dictionary in canopy_porters:
		# loading or unloading at an end, or waiting at the lift top for a want: standing, not walking
		var wait: float = float(pt.get("wait", 0.0))
		if wait > 0.0:
			pt["wait"] = wait - dt_m
			pt["moving"] = false
			continue
		pt["moving"] = true
		pt["act"] = ""
		var cr: Dictionary = pt["cr"]
		var carry_kg: float = KTownCarry.load_kg(cr["load"] as Dictionary)
		var leg: Dictionary = pt.get("leg", {})
		if not leg.is_empty():
			pt["carry_kg"] = carry_kg
			# the walk on from the path's end across the Crown to the stall the load is for, and back
			var to_p: Vector3 = leg["to"]
			var spd_l: float = (PORTER_M_SIM_MIN if carry_kg > 0.1 else WALK_M_SIM_MIN) * dt_m
			var at_p: Vector3 = pt["pos"]
			var d_l: float = at_p.distance_to(to_p)
			if d_l > spd_l:
				var dv: Vector3 = (to_p - at_p) / d_l
				pt["pos"] = at_p + dv * spd_l
				pt["yaw"] = atan2(dv.x, dv.z)
				continue
			pt["pos"] = to_p
			if str(leg["phase"]) == "out":
				_porter_land(pt)
				pt["leg"] = {"to": leg["back"], "back": leg["back"], "phase": "back"}
				pt["wait"] = PORTER_DWELL_MIN
			elif str(leg["phase"]) == "sleep":
				# in its bed till the morning, then back to the lift top
				var hr_s: float = fposmod(clock_min / 60.0, 24.0)
				pt["act"] = "SLEEP"
				pt["yaw"] = float(pt.get("bed_yaw", 0.0))
				pt["wait"] = fposmod(PORTER_WAKE_H - hr_s, 24.0) * 60.0 + float(int(str(pt["id"]).hash()) & 15)
				pt["leg"] = {"to": leg["back"], "back": leg["back"], "phase": "back"}
			elif str(leg["phase"]) == "eat":
				_porter_eat(pt, holds.get(str(leg["hold"]), {}) as Dictionary)
				pt["leg"] = {"to": leg["back"], "back": leg["back"], "phase": "back"}
			elif str(leg["phase"]) == "fetch":
				# at the hold: the load taken up here, then back to the lift top
				_porter_take_up(pt, leg["want"] as Dictionary, holds.get(str(leg["hold"]), {}) as Dictionary, float(leg["q"]))
				pt["leg"] = {"to": leg["back"], "back": leg["back"], "phase": "back"}
				pt["wait"] = PORTER_DWELL_MIN
			else:
				pt.erase("leg")
				# back at the lift top or the path's end: the load set down a moment before the next stretch
				pt["wait"] = PORTER_DWELL_MIN
				if carry_kg > 0.01 and float(pt["s"]) >= float(pt["len"]) - 0.01:
					# back at the path's end with a load it could not land: it stays there and tries again
					pt["dir"] = 1.0
				elif carry_kg < 0.01 and float(pt["s"]) <= 0.01:
					# back at the lift top empty (from a meal): it looks at the book again, not walked up empty
					pt["dir"] = -1.0
			continue
		var plen: float = float(pt["len"])
		var dir_f: float = float(pt["dir"])
		var p_spd: float = (PORTER_M_SIM_MIN if carry_kg > 0.1 else WALK_M_SIM_MIN)
		var s: float = float(pt["s"]) + dir_f * p_spd * dt_m
		var g: String = str(pt["good"])
		if s >= plen:
			s = plen
			pt["dir"] = -1.0
			if carry_kg > 0.01:
				var ms: Dictionary = _stall_by_key(str((pt["want"] as Dictionary).get("to", "")))
				if ms.is_empty():
					# a load with no want behind it (as the porters start): the first stall of its good with room
					ms = _stall_with_room(g)
					if not ms.is_empty():
						pt["land_to"] = "stall:" + str(ms["id"])
				var end_p: Vector3 = (pt["path"] as PackedVector3Array)[(pt["path"] as PackedVector3Array).size() - 1]
				if not ms.is_empty() and (ms["pos"] as Vector3).distance_to(end_p) > 1.0:
					# the stall stands off the path's end: walked to with the load
					pt["s"] = s
					pt["pos"] = end_p
					pt["leg"] = {"to": ms["pos"] as Vector3, "back": end_p, "phase": "out"}
					continue
				_porter_land(pt)
				if KTownCarry.load_kg(cr["load"] as Dictionary) > 0.01:
					# nowhere to set it down: it waits at the path's end with the load and tries again, not walked back
					pt["dir"] = 1.0
					pt["wait"] = PORTER_IDLE_MIN
				else:
					# the load set down: a moment at the path's end before the walk back
					pt["wait"] = PORTER_DWELL_MIN
			else:
				# at the path's end with nothing: a rest before the walk back
				pt["wait"] = PORTER_DWELL_MIN
			if _porter_go_eat(pt, s):
				continue
		elif s <= 0.0:
			s = 0.0
			pt["dir"] = 1.0
			if carry_kg < 0.01 and _porter_go_sleep(pt, s):
				continue
			if carry_kg < 0.01 and _porter_go_eat(pt, s):
				continue
			if carry_kg < 0.01:
				var w2: Dictionary = {}
				for wv: Variant in KTownCarry.wants(book):
					var wd: Dictionary = wv
					if str(wd["g"]) == g and str(wd.get("by", "")) == "" and KTownCarry.asked(wd) >= KTownCarry.MIN_ORDER:
						w2 = wd
						break
				if not w2.is_empty():
					var q: float = minf(KTownCarry.asked(w2), KTownCarry.room_of(cr, g, dens()))
					var hid: String = _nearest_hold_with(g, pt["pos"] as Vector3)
					if hid != "":
						var hd_p: Dictionary = holds[hid]
						var at_lt: Vector3 = pt["pos"]
						if (hd_p["pos"] as Vector3).distance_to(at_lt) > 2.0:
							# the hold stands away from the lift top: walked to, the want held for this porter on the way
							w2["by"] = str(pt["id"])
							pt["s"] = s
							pt["leg"] = {"to": hd_p["pos"] as Vector3, "back": at_lt, "phase": "fetch", "hold": hid, "q": q, "want": w2}
							continue
						_porter_take_up(pt, w2, hd_p, q)
				if KTownCarry.load_kg(cr["load"] as Dictionary) < 0.01:
					# nothing wanted of its good: it waits at the lift top and looks at the book again
					pt["dir"] = -1.0
					pt["wait"] = PORTER_IDLE_MIN
		pt["s"] = s
		pt["carry_kg"] = KTownCarry.load_kg(cr["load"] as Dictionary)

		var path3: PackedVector3Array = pt["path"]
		var cum: PackedFloat32Array = pt["cum"]
		for i: int in range(cum.size() - 1):
			if cum[i + 1] >= s or i == cum.size() - 2:
				var seg_l: float = maxf(0.05, cum[i + 1] - cum[i])
				var u: float = clampf((s - cum[i]) / seg_l, 0.0, 1.0)
				var p3: Vector3 = path3[i].lerp(path3[i + 1], u)
				var d3: Vector3 = (path3[i + 1] - path3[i]) * dir_f
				pt["pos"] = p3
				if Vector2(d3.x, d3.z).length_squared() > 1e-4:
					pt["yaw"] = atan2(d3.x, d3.z)
				break


## a porter's load landed into the stall its want is for (or, with none, the nearest stall or hold that takes it)
func _porter_land(pt: Dictionary) -> void:
	var cr: Dictionary = pt["cr"]
	var g: String = str(pt["good"])
	var carry_kg: float = KTownCarry.load_kg(cr["load"] as Dictionary)
	var w: Dictionary = pt["want"]
	var ms: Dictionary = _stall_by_key(str(w.get("to", pt.get("land_to", ""))))
	pt.erase("land_to")
	var put: float = 0.0
	if not ms.is_empty():
		put = minf(carry_kg, stall_room(ms))
		ms["stock_kg"] = float(ms["stock_kg"]) + put
	elif _deposit_porter_to_stall_or_hold(g, carry_kg):
		put = carry_kg
	if put <= 0.0:
		# nowhere with room for it: it stands with the load and looks again
		pt["wait"] = PORTER_IDLE_MIN
		return
	in_transit_stock[g] = maxf(0.0, float(in_transit_stock.get(g, 0.0)) - put)
	var ld: Dictionary = cr["load"]
	ld[g] = float(ld.get(g, 0.0)) - put
	if float(ld[g]) <= 1e-6:
		ld.erase(g)
	if not w.is_empty():
		KTownCarry.landed(w, put)
		KTownCarry.let_go(book, w, KTownCarry.MIN_ORDER)
		pt["want"] = {}
	metrics["porter_deliveries"] = int(metrics["porter_deliveries"]) + 1
	pt["wait"] = PORTER_DWELL_MIN
	pt["carry_kg"] = KTownCarry.load_kg(ld)


## how far a porter walks from its lift top to fetch an order from a hold, metres (a good kept farther off waits for
## the convoys, and its want stays on the book)
const PORTER_FETCH_M := 320.0
## a porter's meals: in these hours of the day, at least PORTER_MEAL_GAP_MIN apart (breakfast, noon, supper)
const PORTER_MEAL_H := [[6.0, 9.0], [12.0, 14.5], [18.0, 21.0]]
const PORTER_MEAL_GAP_MIN := 240.0


## the porters sleep in the beds the town left free (the refiners' canopy beds, freed by the lease's bunkhouse):
## each the free bed nearest its lift top. One dealt none has no bed (the audit's C8)
func _deal_porter_beds() -> void:
	if _bed_places == null:
		return
	var free_i: Array[int] = []
	for pool: String in ["canopy", "coterie", "geo"]:
		var bi: int = _bed_places.bed_take(pool)
		while bi >= 0:
			free_i.append(bi)
			bi = _bed_places.bed_take(pool)
	for pt: Dictionary in canopy_porters:
		var top: Vector3 = (pt["path"] as PackedVector3Array)[0]
		var best: int = -1
		var bd: float = INF
		for k: int in range(free_i.size()):
			var d: float = (_bed_list[free_i[k]]["pos"] as Vector3).distance_squared_to(top)
			if d < bd:
				bd = d
				best = k
		if best < 0:
			continue
		var bed: Dictionary = _bed_list[free_i[best]]
		pt["bed_pos"] = bed["pos"]
		pt["bed_yaw"] = float(bed.get("yaw", 0.0))
		free_i.remove_at(best)


## a porter empty at the lift top between 21:00 and 03:00 walks to its bed and sleeps till about 06:00, once a night
const PORTER_BED_FROM_H := 21.0
const PORTER_BED_TILL_H := 3.0
const PORTER_WAKE_H := 6.0


func _porter_go_sleep(pt: Dictionary, s: float) -> bool:
	if not pt.has("bed_pos"):
		return false
	var hr: float = fposmod(clock_min / 60.0, 24.0)
	if not (hr >= PORTER_BED_FROM_H or hr < PORTER_BED_TILL_H):
		return false
	var night: int = int(floor((clock_min - 720.0) / 1440.0))
	if int(pt.get("slept_night", -999)) == night:
		return false
	pt["slept_night"] = night
	var top: Vector3 = (pt["path"] as PackedVector3Array)[0]
	pt["s"] = s
	pt["pos"] = top
	pt["leg"] = {"to": pt["bed_pos"] as Vector3, "back": top, "phase": "sleep"}
	pt["wait"] = 0.0
	return true


## a meal due at either end of the run: walked to the nearest store with food, eaten there, and back; false when none
func _porter_go_eat(pt: Dictionary, s: float) -> bool:
	if not _porter_meal_due(pt):
		return false
	var hid_e: String = _porter_food_hold(pt["pos"] as Vector3)
	if hid_e == "":
		pt["meal_try"] = clock_min
		return false
	pt["s"] = s
	pt["leg"] = {"to": (holds[hid_e] as Dictionary)["pos"] as Vector3, "back": pt["pos"], "phase": "eat", "hold": hid_e}
	pt["wait"] = 0.0
	return true


func _porter_meal_due(pt: Dictionary) -> bool:
	if clock_min - float(pt.get("ate_min", -INF)) < PORTER_MEAL_GAP_MIN or clock_min - float(pt.get("meal_try", -INF)) < 60.0:
		return false
	var hr: float = fposmod(clock_min / 60.0, 24.0)
	for w: Variant in PORTER_MEAL_H:
		if hr >= float((w as Array)[0]) and hr < float((w as Array)[1]):
			return true
	return false


## the hold within PORTER_FETCH_M of `at` nearest it with a portion of food to spare (leaving 4 kg of each), or ""
func _porter_food_hold(at: Vector3) -> String:
	var best := ""
	var bd: float = PORTER_FETCH_M * PORTER_FETCH_M
	var portion: float = HUMAN_DAILY_FOOD_KG / 3.0
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		var spare: float = 0.0
		for fg: String in FOOD_GOODS:
			spare += maxf(0.0, float((hd["stocks"] as Dictionary).get(fg, 0.0)) - 4.0)
		if spare < portion:
			continue
		var d: float = (hd["pos"] as Vector3).distance_squared_to(at)
		if d < bd:
			bd = d
			best = str(hid_k)
	return best


## a porter's meal at a store: a portion of its food eaten there with a drink, for the meal's minutes
func _porter_eat(pt: Dictionary, hd: Dictionary) -> void:
	if hd.is_empty():
		pt["meal_try"] = clock_min
		return
	var left: float = HUMAN_DAILY_FOOD_KG / 3.0
	var st: Dictionary = hd["stocks"]
	for fg: String in FOOD_GOODS:
		if left <= 1e-4:
			break
		var kg: float = minf(left, maxf(0.0, float(st.get(fg, 0.0)) - 4.0))
		if kg <= 1e-4:
			continue
		KTownStore.take(hd, fg, kg)
		_book_ledger("consumed", fg, kg)
		left -= kg
	hd["dirty"] = true
	if left > HUMAN_DAILY_FOOD_KG / 3.0 - 1e-4:
		pt["meal_try"] = clock_min
		return
	pt["meals"] = int(pt.get("meals", 0)) + 1
	pt["drinks"] = int(pt.get("drinks", 0)) + 1
	pt["ate_min"] = clock_min
	pt["ate_pos"] = pt["pos"]
	pt["act"] = "EAT"
	pt["wait"] = float(KGamePace.ACT_MIN.get("EAT", 20.0))


## the id of the hold within PORTER_FETCH_M of `at` nearest it that has a porter's order of a good (leaving 2 kg), or ""
func _nearest_hold_with(good: String, at: Vector3) -> String:
	var best := ""
	var bd: float = PORTER_FETCH_M * PORTER_FETCH_M
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if float((hd["stocks"] as Dictionary).get(good, 0.0)) < 2.0 + KTownCarry.MIN_ORDER:
			continue
		var d: float = (hd["pos"] as Vector3).distance_squared_to(at)
		if d < bd:
			bd = d
			best = str(hid_k)
	return best


## a porter standing at a hold takes up to q of its good for the want (leaving 2 kg in the hold); with nothing there
## the want goes back on the book
func _porter_take_up(pt: Dictionary, w2: Dictionary, hd: Dictionary, q: float) -> void:
	var g: String = str(pt["good"])
	var cr: Dictionary = pt["cr"]
	var picked: float = 0.0
	if not hd.is_empty():
		picked = maxf(0.0, minf(q, float((hd["stocks"] as Dictionary).get(g, 0.0)) - 2.0))
	if picked <= 0.01:
		w2["by"] = ""
		pt["want"] = {}
		pt["dir"] = -1.0
		return
	KTownStore.take(hd, g, picked)
	hd["dirty"] = true
	w2["by"] = str(pt["id"])
	KTownCarry.take_up(w2, picked)
	pt["want"] = w2
	KTownCarry.load_add(cr["load"] as Dictionary, g, picked)
	in_transit_stock[g] = float(in_transit_stock.get(g, 0.0)) + picked
	metrics["lift_loads_hauled"] = int(metrics["lift_loads_hauled"]) + 1
	pt["wait"] = PORTER_DWELL_MIN
	pt["carry_kg"] = KTownCarry.load_kg(cr["load"] as Dictionary)


## the first stall of a good with room for some of it, or {}
func _stall_with_room(good: String) -> Dictionary:
	for ms: Dictionary in interiors.market_stalls:
		if str(ms["good"]) == good and stall_room(ms) > 0.01:
			return ms
	return {}


func _deposit_porter_to_stall_or_hold(good: String, amount_kg: float) -> bool:
	for ms: Dictionary in interiors.market_stalls:
		if str(ms["good"]) == good and stall_room(ms) >= amount_kg:
			ms["stock_kg"] = float(ms["stock_kg"]) + amount_kg
			return true
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if _can_deposit_into_hold(hd, good, amount_kg):
			var st: Dictionary = hd["stocks"]
			st[good] = float(st.get(good, 0.0)) + amount_kg
			hd["dirty"] = true
			return true
	return false


# ---------------------------------------------------------------------------
# 6b. The walk on the layout's graph (KTownWalk; RECONCILE.md step 5, as Girder's): canopy rings, spiral ramps, bridges,
# the Baobab lifts (a lift's edge costs the wait for its cage and its ride), ground trails and the ferry
# ---------------------------------------------------------------------------
func _build_walk() -> void:
	walk = null
	_ride.clear()
	if layout == null or layout.nav_nodes.is_empty():
		return
	walk = KTownWalk.new(12.0, false)
	walk.h_flat = true
	for nd: Dictionary in layout.nav_nodes:
		walk.add(nd["pos"] as Vector3, str(nd.get("tag", "")))
	var lift_by_id := {}
	for lf: Dictionary in layout.lifts:
		lift_by_id[int(lf["id"])] = lf
	for ed: Dictionary in layout.nav_edges:
		var a: int = int(ed["a"])
		var b: int = int(ed["b"])
		if str(ed.get("kind", "")) != "lift":
			walk.link(a, b, str(ed.get("kind", "ground")), float(ed["len"]))
			continue
		# a Baobab lift: the cage stops at the ground yard, the spiral's jetty and the promenade; one waits half its
		# round trip for it, then rides at its speed
		var lf2: Dictionary = lift_by_id.get(int(ed.get("lift_id", -1)), {})
		var span := absf(float(lf2.get("y_top", 0.0)) - float(lf2.get("y0", 0.0)))
		var n_stops: int = (lf2.get("stops", []) as Array).size()
		var round_s := 2.0 * span / LIFT_RIDE_MPS + 2.0 * LIFT_DWELL_END_S + 2.0 * float(maxi(0, n_stops - 2)) * LIFT_DWELL_MID_S
		var wait_m := KGamePace.game_min(round_s * 0.5) * WALK_M_SIM_MIN
		var flat_m := Vector2(walk.pos[b].x - walk.pos[a].x, walk.pos[b].z - walk.pos[a].z).length()
		var ride_m := KGamePace.game_min(absf(walk.pos[b].y - walk.pos[a].y) / LIFT_RIDE_MPS) * WALK_M_SIM_MIN + flat_m
		walk.link(a, b, "lift", wait_m + ride_m)
		_ride["%d>%d" % [a, b]] = [wait_m, ride_m]
		_ride["%d>%d" % [b, a]] = [wait_m, ride_m]
	metrics["route_failures"] = 0
	metrics["lift_rides"] = 0
	metrics["nav_nodes"] = walk.size()


## the graph nodes of the way from `from` to `tgt` (none when near on one level: walked straight; none, counted as a
## failure, when the graph has no way)
func _route_nodes(from: Vector3, tgt: Vector3, count_fail: bool) -> PackedInt32Array:
	var flat := Vector2(tgt.x - from.x, tgt.z - from.z).length()
	if walk == null or (flat <= ROUTE_STRAIGHT_M and absf(tgt.y - from.y) <= ROUTE_FLAT_DY):
		return PackedInt32Array()
	var na: int = walk.nearest_cached(from, [], ROUTE_KY)
	var nb: int = walk.nearest_cached(tgt, [], ROUTE_KY)
	if na < 0 or nb < 0:
		return PackedInt32Array()
	if na == nb:
		return PackedInt32Array([na])
	var ids: PackedInt32Array = walk.route_ids(na, nb)
	if ids.is_empty() and count_fail:
		metrics["route_failures"] = int(metrics.get("route_failures", 0)) + 1
	return ids


## a route as [points, cum, waits, lifts]: `cum` in walk-metres (a lift's wait and ride counted as the metres walked in
## that time), per segment the walk-metres waited at its start and 1 for a ride
func _plan(ids: PackedInt32Array, from: Variant, tgt: Variant) -> Array:
	var pts := PackedVector3Array()
	var nid := PackedInt32Array()
	if from is Vector3:
		pts.append(from as Vector3)
		nid.append(-1)
	for k: int in ids:
		pts.append(walk.pos[k])
		nid.append(k)
	if tgt is Vector3:
		pts.append(tgt as Vector3)
		nid.append(-1)
	var cum := PackedFloat32Array([0.0])
	var waits := PackedFloat32Array()
	var lifts := PackedByteArray()
	for i in range(pts.size() - 1):
		var c := pts[i].distance_to(pts[i + 1])
		var w := 0.0
		var lf := 0
		if nid[i] >= 0 and nid[i + 1] >= 0:
			var r: Variant = _ride.get("%d>%d" % [nid[i], nid[i + 1]])
			if r != null:
				w = float((r as Array)[0])
				c = w + float((r as Array)[1])
				lf = 1
		cum.append(cum[i] + c)
		waits.append(w)
		lifts.append(lf)
	return [pts, cum, waits, lifts]


func route_pts(from: Vector3, tgt: Vector3, count_fail: bool = true) -> PackedVector3Array:
	return _plan(_route_nodes(from, tgt, count_fail), from, tgt)[0]


## the walk from `from` to `tgt` in walk-metres (a lift's wait and ride as the metres walked in their time)
func route_m(from: Vector3, tgt: Vector3) -> float:
	var cum: PackedFloat32Array = _plan(_route_nodes(from, tgt, false), from, tgt)[1]
	return cum[cum.size() - 1]


## where a plan puts its walker `s` walk-metres along: [pos, segment, riding, the segment's direction]
static func plan_at(plan: Array, s: float) -> Array:
	var pts: PackedVector3Array = plan[0]
	var cum: PackedFloat32Array = plan[1]
	var waits: PackedFloat32Array = plan[2]
	var lifts: PackedByteArray = plan[3]
	if pts.size() < 2:
		return [pts[0] if pts.size() > 0 else Vector3.ZERO, 0, false, Vector3.ZERO]
	for i in range(cum.size() - 1):
		if cum[i + 1] >= s or i == cum.size() - 2:
			var seg := maxf(1e-4, cum[i + 1] - cum[i])
			var w := float(waits[i])
			var loc := clampf(s - cum[i], 0.0, seg)
			var f := 0.0 if loc < w else (loc - w) / maxf(1e-4, seg - w)
			return [pts[i].lerp(pts[i + 1], clampf(f, 0.0, 1.0)), i, lifts[i] == 1 and loc >= w, pts[i + 1] - pts[i]]
	return [pts[pts.size() - 1], cum.size() - 2, false, Vector3.ZERO]


## one slice of `p` walking to `tgt`: a new target plans the route from where it stands; the walk moves `step_m`
## walk-metres along it. True once there (its pos then left alone: a seat it sits in is kept)
func _route_step(p: Dictionary, tgt: Vector3, step_m: float) -> bool:
	var g: Variant = p.get("goal")
	if not (g is Vector3) or (g as Vector3).distance_squared_to(tgt) > 0.0025:
		var from: Vector3 = p["pos"]
		p["goal"] = tgt
		p["plan"] = _plan(_route_nodes(from, tgt, true), from, tgt)
		p["route_s"] = 0.0
		p["ride_n"] = -1
	var plan: Array = p["plan"]
	var cum: PackedFloat32Array = plan[1]
	var L: float = cum[cum.size() - 1]
	var s0 := float(p["route_s"])
	if s0 >= L:
		p["moving"] = false
		p["riding"] = false
		return true
	var s := minf(s0 + step_m, L)
	p["route_s"] = s
	if s >= L:
		p["pos"] = tgt
		p["moving"] = false
		p["riding"] = false
		return true
	var at := plan_at(plan, s)
	p["pos"] = at[0]
	var d: Vector3 = at[3]
	if Vector2(d.x, d.z).length_squared() > 1e-5:
		p["yaw"] = atan2(d.x, d.z)
	p["riding"] = bool(at[2])
	if bool(at[2]) and int(p.get("ride_n", -1)) != int(at[1]):
		p["ride_n"] = int(at[1])
		metrics["lift_rides"] = int(metrics.get("lift_rides", 0)) + 1
	p["moving"] = true
	return false


## a jump (the clock set, not passing): the walk under way is dropped, the next is planned from where it is put
static func _route_drop(p: Dictionary) -> void:
	p.erase("goal")


## the work spot a routed worker makes for (false: work_pos, true: work_pos_b): it hauls between them, turning back only
## once there and its dwell done
func _haul_leg(c: Dictionary, dt_m: float) -> bool:
	var leg_b: bool = bool(c.get("haul_b", false))
	var spot: Vector3 = (c.get("work_pos_b", c["work_pos"]) if leg_b else c["work_pos"]) as Vector3
	var there: bool = not bool(c.get("moving", false)) and (c["pos"] as Vector3).distance_to(spot) < 0.25
	if there:
		var dw := float(c.get("haul_dwell", 0.0)) + dt_m
		if dw >= float(HAUL_DWELL_MIN[1 if leg_b else 0]):
			leg_b = not leg_b
			dw = 0.0
		c["haul_dwell"] = dw
	c["haul_b"] = leg_b
	return leg_b


## a named NPC's meal: at the meal hours (the porters' windows) it walks from its post to the nearest store within
## PORTER_FETCH_M with food to spare, eats a portion there with a drink for the meal's minutes, and walks back. True
## while the meal holds it (the caller steps nothing else for it); a jump eats where it is put
func _named_meal_step(nd: Dictionary, dt_m: float, max_step: float, routed: bool) -> bool:
	if not nd.has("meal_hold"):
		if dt_m <= 0.0 or not _porter_meal_due(nd):
			return false
		var hid: String = _porter_food_hold(nd["duty_pos"] as Vector3)
		if hid == "":
			nd["meal_try"] = clock_min
			return false
		nd["meal_hold"] = hid
		nd["meal_wait"] = -1.0
	var hd: Dictionary = holds.get(str(nd["meal_hold"]), {})
	if hd.is_empty():
		nd.erase("meal_hold")
		return false
	var wait: float = float(nd.get("meal_wait", -1.0))
	if wait < 0.0:
		var there: bool = true
		var spot: Vector3 = _named_meal_spot(nd, str(nd["meal_hold"]), hd)
		if routed:
			there = _route_step(nd, spot, max_step)
		else:
			_route_drop(nd)
			nd["pos"] = spot
			nd["moving"] = false
		nd["outdoor"] = true
		if not there:
			nd["act"] = "EAT"
			return true
		_porter_eat(nd, hd)
		nd["pos"] = _named_meal_spot(nd, str(nd["meal_hold"]), hd)
		if not nd.has("wait"):
			nd.erase("meal_hold")
			return false
		nd["meal_wait"] = float(nd["wait"])
		nd.erase("wait")
		return true
	wait -= dt_m
	if wait > 0.0:
		nd["meal_wait"] = wait
		nd["act"] = "EAT"
		nd["moving"] = false
		return true
	nd.erase("meal_hold")
	nd.erase("meal_wait")
	return false


## where a named NPC eats at a store: a spot of its own by it (taken once a store, kept)
func _named_meal_spot(nd: Dictionary, hid: String, hd: Dictionary) -> Vector3:
	if not nd.has("meal_spots"):
		nd["meal_spots"] = {}
	var ms: Dictionary = nd["meal_spots"]
	if not ms.has(hid):
		ms[hid] = _slot_free(hd["pos"] as Vector3)
	return ms[hid]


func _update_citizen_poses_for_hour(hr: float, dt_m: float = 0.0) -> void:
	# a slice's walk is capped so even a fast clock walks people rather than jumping them
	var max_step: float = minf(WALK_M_SIM_MIN * dt_m, 3.6) if dt_m > 0.0 else 1e9
	var routed: bool = walk != null and dt_m > 0.0
	for nd: Dictionary in named_npcs:
		var asleep_n: bool = (hr >= 23.0 or hr < 5.2)
		if not asleep_n and _named_meal_step(nd, dt_m, max_step, routed):
			continue
		if routed:
			# walked between the bed and the post, on the graph (the post's act once there)
			var tgt_n: Vector3 = (nd["bed_pos"] if asleep_n else nd["duty_pos"]) as Vector3
			nd["outdoor"] = true
			if _route_step(nd, tgt_n, max_step):
				nd["act"] = "SLEEP" if asleep_n else "WORK"
				nd["yaw"] = float(nd["bed_yaw"] if asleep_n else nd["duty_yaw"])
				nd["outdoor"] = not asleep_n
			else:
				nd["act"] = "HOME" if asleep_n else "WORK"
			continue
		_route_drop(nd)
		if asleep_n:
			nd["act"] = "SLEEP"
			nd["pos"] = nd["bed_pos"]
			nd["yaw"] = float(nd["bed_yaw"])
			nd["outdoor"] = false
		else:
			nd["act"] = "WORK"
			nd["pos"] = nd["duty_pos"]
			nd["yaw"] = float(nd["duty_yaw"])
			nd["outdoor"] = true

	_step_citizens(hr, dt_m)
	_update_nomad_poses_for_hour(hr, dt_m)


## where a band keeps its provisions: by its first member's bed, in the camp
func _nomad_pantry_pos(nhh: Dictionary) -> Vector3:
	var mem: Array = nhh["members"]
	if mem.is_empty() or int(mem[0]) >= nomad_members.size():
		return Vector3.ZERO
	return (nomad_members[int(mem[0])] as Dictionary)["bed_pos"] as Vector3


## the band's trader keeps its pantry: short of a day's food, it walks to the nearest store with food, buys a basket
## and walks it back to the camp (true while it is on the errand)
func _nomad_errand_step(nm: Dictionary, step: float) -> bool:
	var nhh: Dictionary = nomad_households[int(nm["nhh_idx"])]
	if not nm.has("basket"):
		nm["basket"] = {}
	var bk: Dictionary = nm["basket"]
	var er: Dictionary = nm.get("errand", {})
	if er.is_empty():
		if _kg_in(bk) > 1e-4:
			er = {"phase": "home"}
		else:
			var short: bool = _food_in(nhh["pantry"] as Dictionary) < HUMAN_DAILY_FOOD_KG * float(maxi(1, (nhh["members"] as Array).size()))
			if not short or clock_min - float(nm.get("errand_try", -INF)) < 60.0:
				return false
			var src: Dictionary = _food_source(nm["pos"] as Vector3, _errand_kg(nhh))
			if src.is_empty():
				nm["errand_try"] = clock_min
				return false
			er = {"phase": "buy", "src": src}
		nm["errand"] = er
	nm["outdoor"] = true
	if str(er["phase"]) == "buy":
		nm["act"] = "BUY"
		if float(er.get("until", -1.0)) >= 0.0:
			# at the store, buying (KGamePace.ACT_MIN BUY)
			nm["moving"] = false
			if clock_min >= float(er["until"]):
				nm["errand"] = {"phase": "home"}
			return true
		if _route_step(nm, (er["src"] as Dictionary)["pos"] as Vector3, step):
			_buy_into(bk, nhh, er["src"] as Dictionary)
			if _kg_in(bk) <= 1e-4:
				# the store had nothing left: not tried again within the hour
				nm["errand_try"] = clock_min
				nm["errand"] = {}
				return false
			er["until"] = clock_min + float(KGamePace.ACT_MIN.get("BUY", 12.0))
		return true
	nm["act"] = "HOME"
	if _route_step(nm, _nomad_pantry_pos(nhh), step):
		var pantry: Dictionary = nhh["pantry"]
		for g: Variant in bk:
			pantry[str(g)] = float(pantry.get(str(g), 0.0)) + float(bk[g])
		bk.clear()
		nm["errand"] = {}
	return true


func _update_nomad_poses_for_hour(hr: float, dt_m: float = 0.0) -> void:
	var max_step: float = minf(WALK_M_SIM_MIN * dt_m, 3.6) if dt_m > 0.0 else 1e9
	var routed: bool = walk != null and dt_m > 0.0
	var asleep_nomad: bool = (hr >= 22.25 or hr < 5.45)
	var want_soc_nomad: bool = (hr >= 17.8 and hr < 22.25) or (hr >= 12.2 and hr < 13.4)
	for nm: Dictionary in nomad_members:
		if not bool(nm.get("present", false)):
			nm["outdoor"] = false
			nm["moving"] = false
			nm["act"] = "TRANSIT"
			_route_drop(nm)
			continue
		var ov_pos: Variant = nm.get("override_pos", null)
		if ov_pos is Vector3:
			nm["act"] = str(nm.get("override_act", "WORK"))
			nm["outdoor"] = true
			if routed:
				_route_step(nm, ov_pos as Vector3, max_step)
			else:
				_route_drop(nm)
				nm["pos"] = ov_pos as Vector3
				nm["moving"] = false
			continue
		if asleep_nomad and routed:
			nm["outdoor"] = true
			if _route_step(nm, nm["bed_pos"] as Vector3, max_step):
				nm["act"] = "SLEEP"
				nm["yaw"] = float(nm["bed_yaw"])
				nm["outdoor"] = false
			else:
				nm["act"] = "HOME"
		elif asleep_nomad:
			_route_drop(nm)
			nm["act"] = "SLEEP"
			nm["pos"] = nm["bed_pos"]
			nm["yaw"] = float(nm["bed_yaw"])
			nm["moving"] = false
			nm["outdoor"] = false
		else:
			if routed and int(nm.get("member_role_idx", -1)) == 2 and _nomad_errand_step(nm, max_step):
				continue
			nm["act"] = "SOCIALIZE" if want_soc_nomad else "WORK"
			var sub_nm: bool = fposmod(clock_min * 0.17 + float(int(nm["nomad_idx"])) * 0.31, 1.0) > 0.62
			if routed:
				sub_nm = _haul_leg(nm, dt_m)
			var w_nm: Vector3 = (nm.get("work_pos_b", nm["work_pos"]) if sub_nm else nm["work_pos"]) as Vector3
			var tgt: Vector3 = (nm["social_pos"] if want_soc_nomad else w_nm) as Vector3
			if routed:
				_route_step(nm, tgt, max_step)
			else:
				_route_drop(nm)
				nm["pos"] = tgt
				nm["moving"] = false
			nm["outdoor"] = true


# ---------------------------------------------------------------------------
# 6c. The citizens' day on the task chain (KTownTask; RECONCILE.md step 7): pressure meters (KTownNeeds, 0 met .. 100)
# in `c.nd`, a meal at home on the town's pressure policy, a drink where one stands, the shift's work and company,
# rest at home; every everyday act for the one table's minutes (KGamePace.ACT_MIN)
# ---------------------------------------------------------------------------
## the pressures' rise a game minute: hungry (50) about six hours after a meal, thirsty about four after a drink
const ND_RISE := {"eat": 0.14, "drink": 0.2, "social": 0.06}
const ND_KEYS := ["eat", "drink", "social"]
## company eases the social pressure this much a minute
const ND_FILL := {"social": 0.5}
## a meal not to be had (an empty pantry) is not tried again within this, game minutes
const MEAL_RETRY_MIN := 60.0
## the day shift keeps its company until this hungry, or until bed time is near, and then sups at home
const SUPPER_EAT := 85.0
## a household's errand brings home this many days of its food
const ERRAND_DAYS := 2.0
## a market stall is gone to before a nearer hold unless the hold is this much nearer (its distance weighed so)
const HOLD_ERRAND_WEIGHT := 1.6
## one carries at most this much on an errand, kg
const ERRAND_KG_MAX := 18.0
const TASK_ORDER := ["night", "drink", "eat", "work", "social", "rest"]
var _chain: Dictionary = {}
var _meal_pol: Dictionary = {}


func _build_task_chain() -> void:
	_meal_pol = KTownNeeds.meal_policy("pressure", {"field": "nd", "key": "eat", "above": 50.0})
	_chain = KTownTask.chain({
		"night": KTownTask.step(_gate_night, _task_sleep),
		"drink": KTownTask.pressure_step("drink", _task_drink),
		"eat": KTownTask.step(_gate_eat, _task_eat),
		"work": KTownTask.step(_gate_work, _task_work),
		"social": KTownTask.step(Callable(), _task_social),
	}, TASK_ORDER, _task_rest)


func _gate_night(c: Dictionary, ctx: Dictionary) -> bool:
	return _asleep(c, float(ctx["hr"]))


## hungry by the town's pressure policy, and no meal missed within the hour
func _gate_eat(c: Dictionary, ctx: Dictionary) -> bool:
	var now: float = float(ctx["now"])
	if now - float(c.get("meal_try", -1e9)) < MEAL_RETRY_MIN:
		return false
	if _social_hour(c, float(ctx["hr"])) and float((c["nd"] as Dictionary)["eat"]) < SUPPER_EAT and _to_sleep_h(c, float(ctx["hr"])) > 0.75:
		return false
	return KTownNeeds.hungry(_meal_pol, c, now)


func _gate_work(c: Dictionary, ctx: Dictionary) -> bool:
	return not _social_hour(c, float(ctx["hr"]))


## the shift's sleep: the day shift's nights, the late shift's later ones, the night watch's days (households staggered
## by about forty minutes)
static func _asleep(c: Dictionary, hr: float) -> bool:
	var sh: int = int(c["shift"])
	var j: float = float((int(c["hh_id"]) % 7) - 3) * 0.22
	if sh == 0:
		return hr >= (21.85 + j) or hr < (5.55 + j * 0.5)
	if sh == 1:
		return hr >= (23.35 + j * 0.45) or hr < (6.85 + j * 0.5)
	return hr >= (9.0 + j * 0.5) and hr < (16.0 + j * 0.5)


## the hour the shift keeps company: the day shift's evening
static func _social_hour(c: Dictionary, hr: float) -> bool:
	return hr >= 18.0 and hr < 22.0 and int(c["shift"]) == 0


## a place of its own round a spot several share (a sunflower's disc of radius r: neighbours about r/4 apart)
static func _spread(i: int, r: float) -> Vector3:
	var k: float = float(posmod(i * 7, 32)) + 0.5
	var a: float = float(i) * 2.39996
	var rr: float = r * sqrt(k / 32.0)
	return Vector3(cos(a) * rr, 0.0, sin(a) * rr)


## the hours from `hr` until the shift's bed time
static func _to_sleep_h(c: Dictionary, hr: float) -> float:
	var sh: int = int(c["shift"])
	var j: float = float((int(c["hh_id"]) % 7) - 3) * 0.22
	var bed: float = (21.85 + j) if sh == 0 else ((23.35 + j * 0.45) if sh == 1 else (9.0 + j * 0.5))
	return fposmod(bed - hr, 24.0)


## the minutes from `hr` until the shift wakes
static func _to_wake(c: Dictionary, hr: float) -> float:
	var sh: int = int(c["shift"])
	var j: float = float((int(c["hh_id"]) % 7) - 3) * 0.22
	var wake: float = (5.55 + j * 0.5) if sh == 0 else ((6.85 + j * 0.5) if sh == 1 else (16.0 + j * 0.5))
	return fposmod(wake - hr, 24.0) * 60.0


func _home_of(c: Dictionary) -> Vector3:
	return (households[int(c["hh_id"])] as Dictionary)["home_pos"] as Vector3


func _task_sleep(c: Dictionary, ctx: Dictionary) -> Dictionary:
	var t := KTownTask.task("bed", "SLEEP", maxf(1.0, _to_wake(c, float(ctx["hr"]))))
	t["pos"] = c["bed_pos"]
	return t


## a drink where one stands (a gourd at the work, the household's jar at home)
func _task_drink(c: Dictionary, _ctx: Dictionary) -> Dictionary:
	var t := KTownTask.act("here", "DRINK")
	t["pos"] = c["pos"]
	return t


## a meal: the packed one where one stands; at home from the household's pantry, carrying home what an errand brought;
## the pantry short and nothing carried, an errand first to the nearest store that has food
func _task_eat(c: Dictionary, _ctx: Dictionary) -> Dictionary:
	var home: Vector3 = _home_of(c)
	var portion: float = HUMAN_DAILY_FOOD_KG / 3.0
	if _kg_in(c["pack"] as Dictionary) >= portion * 0.5 and (c["pos"] as Vector3).distance_to(home) > 2.0:
		var tp := KTownTask.act("here", "EAT", "EAT_PACKED")
		tp["pos"] = c["pos"]
		tp["packed"] = true
		return tp
	if _food_in(c["basket"] as Dictionary) >= portion * 0.5 and (c["pos"] as Vector3).distance_to(home) > 2.0:
		# just come from the store: a portion of what it bought, eaten there
		var tk := KTownTask.act("here", "EAT")
		tk["pos"] = c["pos"]
		tk["packed"] = true
		tk["from"] = "basket"
		return tk
	var hh: Dictionary = households[int(c["hh_id"])]
	if _food_in(c["basket"] as Dictionary) <= 1e-4 and _pantry_food(hh["pantry"] as Dictionary) < portion:
		var src: Dictionary = _food_source(c["pos"] as Vector3, _errand_kg(hh))
		if not src.is_empty():
			var tb := KTownTask.act("store", "BUY")
			tb["pos"] = src["pos"]
			tb["src"] = src
			return tb
	var t := KTownTask.act("home", "EAT")
	t["pos"] = home
	return t


static func _kg_in(d: Dictionary) -> float:
	var s: float = 0.0
	for g: Variant in d:
		s += float(d[g])
	return s


static func _food_in(d: Dictionary) -> float:
	var s: float = 0.0
	for fg: String in FOOD_GOODS:
		s += float(d.get(fg, 0.0))
	return s


static func _pantry_food(pantry: Dictionary) -> float:
	var s: float = 0.0
	for fg: String in FOOD_GOODS:
		s += float(pantry.get(fg, 0.0))
	return s


## a household's errand: its members' food for ERRAND_DAYS, what one carries at most
func _errand_kg(hh: Dictionary) -> float:
	return minf(ERRAND_KG_MAX, HUMAN_DAILY_FOOD_KG * float(maxi(1, (hh["members"] as Array).size())) * ERRAND_DAYS)


## the nearest store with food to spare for an errand: a food stall of the Crown market, or a hold (its own reserve of
## 4 kg a good kept)
func _food_source(at: Vector3, want: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d: float = INF
	for ms: Dictionary in interiors.market_stalls:
		if str(ms["good"]) in FOOD_GOODS and float(ms["stock_kg"]) >= minf(want, 2.0):
			var d: float = (ms["pos"] as Vector3).distance_to(at)
			if d < best_d:
				best_d = d
				best = {"kind": "stall", "id": str(ms["id"]), "pos": ms["pos"]}
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		var st: Dictionary = hd["stocks"]
		var spare: float = 0.0
		for fg: String in FOOD_GOODS:
			spare += maxf(0.0, float(st.get(fg, 0.0)) - 4.0)
		if spare >= minf(want, 2.0):
			var d2: float = (hd["pos"] as Vector3).distance_to(at) * HOLD_ERRAND_WEIGHT
			if d2 < best_d:
				best_d = d2
				best = {"kind": "hold", "id": str(hid_k), "pos": hd["pos"]}
	return best


## the errand at the store: the household's food taken up into the basket (a stall's sale paid, its dues to the till)
func _errand_buy(c: Dictionary, src: Dictionary) -> void:
	_buy_into(c["basket"] as Dictionary, households[int(c["hh_id"])], src)


## a household's (or a band's) food bought at a store into a basket: a stall's sale paid, its dues to the till
func _buy_into(bk: Dictionary, hh: Dictionary, src: Dictionary) -> void:
	var want: float = _errand_kg(hh)
	if str(src["kind"]) == "stall":
		for ms: Dictionary in interiors.market_stalls:
			if str(ms["id"]) != str(src["id"]):
				continue
			var g: String = str(ms["good"])
			var kg: float = minf(want, float(ms["stock_kg"]))
			if kg <= 1e-4:
				return
			var price: float = kg * get_unit_price(g)
			var acct: String = _acct_hh(hh)
			ms["stock_kg"] = float(ms["stock_kg"]) - kg
			bk[g] = float(bk.get(g, 0.0)) + kg
			metrics["market_sales"] = int(metrics["market_sales"]) + 1
			if acct != "":
				_pay(acct, MARKET_TILL, price * MARKET_DUES, "market dues")
			return
		return
	var hd: Dictionary = holds.get(str(src["id"]), {})
	if hd.is_empty():
		return
	var st: Dictionary = hd["stocks"]
	var left: float = want
	var dues: float = 0.0
	for fg: String in FOOD_GOODS:
		if left <= 1e-4:
			break
		var kg2: float = minf(left * 0.5 if left > want * 0.5 else left, maxf(0.0, float(st.get(fg, 0.0)) - 4.0))
		if kg2 <= 1e-4:
			continue
		KTownStore.take(hd, fg, kg2)
		bk[fg] = float(bk.get(fg, 0.0)) + kg2
		dues += kg2 * get_unit_price(fg) * MARKET_DUES
		left -= kg2
	if left < want - 1e-4:
		# a kitchen's provisions are a sale like a stall's: its dues to the market's till
		metrics["market_sales"] = int(metrics["market_sales"]) + 1
		var acct_k: String = _acct_hh(hh)
		if acct_k != "":
			_pay(acct_k, MARKET_TILL, dues, "market dues")
	# the hearth's oil, where the hold keeps it
	if float((hh["pantry"] as Dictionary).get("lamp_oil", 0.0)) < 0.10 and float(st.get("lamp_oil", 0.0)) >= 4.5:
		KTownStore.take(hd, "lamp_oil", 0.5)
		bk["lamp_oil"] = float(bk.get("lamp_oil", 0.0)) + 0.5
	hd["dirty"] = true


## the shift's work: its two spots in turn (a hauler's run between them), an hour at a time
func _task_work(c: Dictionary, ctx: Dictionary) -> Dictionary:
	var hr: float = float(ctx["hr"])
	var sh: int = int(c["shift"])
	var leg_b: bool = (hr >= 13.0 and hr < 22.0) if sh == 0 else ((hr >= 15.0) if sh == 1 else (hr >= 0.0 and hr < 9.0))
	c["haul_b"] = leg_b
	var t := KTownTask.act("work", "WORK")
	t["pos"] = (c.get("work_pos_b", c["work_pos"]) if leg_b else c["work_pos"]) as Vector3
	t["leg_b"] = leg_b
	return t


func _task_social(c: Dictionary, _ctx: Dictionary) -> Dictionary:
	var t := KTownTask.act("social", "SOCIALIZE")
	t["pos"] = c["social_pos"]
	return t


func _task_rest(c: Dictionary, _ctx: Dictionary) -> Dictionary:
	var t := KTownTask.act("home", "REST")
	t["pos"] = _home_of(c)
	return t


## one slice of the citizens' day: the pressures rise; each walks to its task, does it for its minutes once there, and
## chooses the next on the chain
func _step_citizens(hr: float, dt_m: float) -> void:
	var max_step: float = minf(WALK_M_SIM_MIN * dt_m, 3.6) if dt_m > 0.0 else 1e9
	var routed: bool = walk != null and dt_m > 0.0
	var ctx := {"hr": hr, "now": clock_min}
	for c: Dictionary in citizens:
		var nd: Dictionary = c["nd"]
		if dt_m > 0.0:
			KTownNeeds.rise(nd, ND_RISE, dt_m, ND_KEYS)
		var t: Dictionary = c.get("task", {})
		var arrived: bool = bool(c.get("arrived", false))
		if dt_m <= 0.0:
			# the clock was set, not passed: the day is chosen afresh where it now stands
			_seat_release(c)
			t = {}
		elif not t.is_empty() and arrived and clock_min >= float(c["t_end"]):
			_task_end(c, t)
			t = {}
		elif not t.is_empty() and str(t["act"]) != "SLEEP" and _asleep(c, hr) and str(t["act"]) != "EAT":
			# the shift's bed time ends the task under way
			_task_end(c, t, true)
			t = {}
		if t.is_empty():
			t = KTownTask.choose(_chain, c, ctx)
			c["task"] = t
			c["arrived"] = false
			c["t_end"] = INF
			c["t1"] = INF
			_seat_release(c)
		var tgt: Vector3 = t["pos"]
		var act_s: String = str(t["act"])
		if not bool(c["arrived"]):
			var there: bool
			if routed:
				there = _route_step(c, tgt, max_step)
			else:
				_route_drop(c)
				c["pos"] = tgt
				c["moving"] = false
				there = true
			if there:
				# there: the act's minutes run from now (a sleep to the shift's waking)
				c["arrived"] = true
				c["moving"] = false
				c["t1"] = clock_min
				c["t_end"] = clock_min + (maxf(1.0, _to_wake(c, hr)) if act_s == "SLEEP" else float(t["dur"]))
				if act_s == "SOCIALIZE":
					_seat_take(c, tgt)
				if str(t.get("dest", "")) == "home" and not (c["basket"] as Dictionary).is_empty():
					# home with an errand's basket: into the pantry
					var pn: Dictionary = (households[int(c["hh_id"])] as Dictionary)["pantry"]
					var bk0: Dictionary = c["basket"]
					for g1: Variant in bk0:
						pn[str(g1)] = float(pn.get(str(g1), 0.0)) + float(bk0[g1])
					bk0.clear()
		c["act"] = act_s if bool(c["arrived"]) or act_s != "SLEEP" else "HOME"
		c["place"] = str(c["work_place"]) if act_s == "WORK" else str(t.get("dest", ""))
		c["hauling"] = act_s == "WORK" and bool(t.get("leg_b", false))
		if bool(c["arrived"]):
			if act_s == "SLEEP":
				c["yaw"] = float(c["bed_yaw"])
				c["outdoor"] = false
			else:
				# a meal or a rest at home is under its roof
				c["outdoor"] = str(t.get("dest", "")) != "home"
			if act_s == "SOCIALIZE" and dt_m > 0.0:
				KTownNeeds.relieve(nd, ND_FILL, dt_m)
		else:
			c["outdoor"] = true
		var needs: Dictionary = c["needs"]
		needs["eat"] = 100.0 - float(nd["eat"])
		needs["drink"] = 100.0 - float(nd["drink"])
		needs["socialize"] = 100.0 - float(nd["social"])


## a task done (or cut short at bed time): a meal eaten, a drink drunk
func _task_end(c: Dictionary, t: Dictionary, cut: bool = false) -> void:
	_seat_release(c)
	if cut:
		return
	match str(t["act"]):
		"SLEEP":
			# up: the day's meals packed from the household's pantry to carry
			_pack_meals(c)
		"BUY":
			if t.has("src"):
				_errand_buy(c, t["src"] as Dictionary)
			if (c["basket"] as Dictionary).is_empty():
				# the store had nothing left: not tried again within the hour
				c["meal_try"] = clock_min
		"EAT":
			if bool(t.get("packed", false)):
				if _eat_packed(c, str(t.get("from", "pack"))):
					KTownNeeds.ease(c["nd"], {"eat": 100.0, "drink": 40.0})
					c["meals"] = int(c.get("meals", 0)) + 1
					metrics["meals_eaten"] = int(metrics["meals_eaten"]) + 1
				else:
					c["meal_try"] = clock_min
			elif _eat_at_home(c):
				# where and when the meal was eaten: the pantry was used with its eater there, this minute
				c["ate_pos"] = c["pos"]
				c["ate_min"] = clock_min
				KTownNeeds.ease(c["nd"], {"eat": 100.0, "drink": 40.0})
				c["meals"] = int(c.get("meals", 0)) + 1
				metrics["meals_eaten"] = int(metrics["meals_eaten"]) + 1
			else:
				c["meal_try"] = clock_min
		"DRINK":
			KTownNeeds.ease(c["nd"], {"drink": 100.0})
			c["drinks"] = int(c.get("drinks", 0)) + 1


## a person's meal from its household's pantry: two foods half a portion each when it has them (the 2-food basket,
## maxShare 0.50), else one; the pantry restocked from the stalls first. False when there is nothing to eat
func _eat_at_home(c: Dictionary) -> bool:
	var hh: Dictionary = households[int(c["hh_id"])]
	var pantry: Dictionary = hh["pantry"]
	var bk: Dictionary = c["basket"]
	for g0: Variant in bk:
		pantry[str(g0)] = float(pantry.get(str(g0), 0.0)) + float(bk[g0])
	bk.clear()
	var avail: Array[String] = []
	for fg2: String in FOOD_GOODS:
		if float(pantry.get(fg2, 0.0)) >= 0.08:
			avail.append(fg2)
	if avail.is_empty():
		return false
	var portion: float = HUMAN_DAILY_FOOD_KG / 3.0
	if avail.size() >= 2:
		for g: String in [avail[0], avail[1]]:
			var kg: float = minf(portion * 0.5, float(pantry[g]))
			pantry[g] = float(pantry[g]) - kg
			_book_ledger("consumed", g, kg)
		metrics["two_food_meals"] = int(metrics["two_food_meals"]) + 1
	else:
		var kg1: float = minf(portion, float(pantry[avail[0]]))
		pantry[avail[0]] = float(pantry[avail[0]]) - kg1
		_book_ledger("consumed", avail[0], kg1)
	# the hearth's lamp-oil for the cooking, a share a member
	var oil: float = minf(0.005, float(pantry.get("lamp_oil", 0.0)))
	if oil > 0.0:
		pantry["lamp_oil"] = float(pantry["lamp_oil"]) - oil
		_book_ledger("consumed", "lamp_oil", oil)
	_pack_meals(c)
	return true


## how near the household's home a citizen stands to pack from its pantry, metres
const PACK_AT_HOME_M := 8.0


## the meals to come before bed packed from the household's pantry to carry (none for the last meal of the day)
func _pack_meals(c: Dictionary) -> void:
	var hh_p: Dictionary = households[int(c["hh_id"])]
	# packed only at the pantry: a member who sleeps in a bed away from the household's home packs nothing on waking
	if (c["pos"] as Vector3).distance_to(hh_p["home_pos"] as Vector3) > PACK_AT_HOME_M:
		return
	var pantry: Dictionary = hh_p["pantry"]
	var portion: float = HUMAN_DAILY_FOOD_KG / 3.0
	var n_pack: int = clampi(int(floor((_to_sleep_h(c, fposmod(clock_min / 60.0, 24.0)) - 1.0) / 6.0)), 0, 2)
	var pk: Dictionary = c["pack"]
	var need: float = portion * float(n_pack) - _food_in(pk)
	for fg3: String in FOOD_GOODS:
		if need <= 1e-4:
			break
		var q: float = minf(need, float(pantry.get(fg3, 0.0)))
		if q > 1e-4:
			pantry[fg3] = float(pantry[fg3]) - q
			pk[fg3] = float(pk.get(fg3, 0.0)) + q
			need -= q


## the town opens mid-day: each citizen carries its meals until bed time, packed from its household's pantry
func _pack_first_meals() -> void:
	var portion: float = HUMAN_DAILY_FOOD_KG / 3.0
	var hr: float = fposmod(clock_min / 60.0, 24.0)
	for c: Dictionary in citizens:
		var pantry: Dictionary = (households[int(c["hh_id"])] as Dictionary)["pantry"]
		var need: float = portion * float(clampi(int(floor(_to_sleep_h(c, hr) / 6.0)), 0, 2))
		var pk: Dictionary = c["pack"]
		for fg: String in FOOD_GOODS:
			if need <= 1e-4:
				break
			var q: float = minf(need, float(pantry.get(fg, 0.0)))
			if q > 1e-4:
				pantry[fg] = float(pantry[fg]) - q
				pk[fg] = float(pk.get(fg, 0.0)) + q
				need -= q


## the packed meal eaten where one stands: a portion from the pack
func _eat_packed(c: Dictionary, from: String = "pack") -> bool:
	var pk: Dictionary = c[from]
	var left: float = HUMAN_DAILY_FOOD_KG / 3.0
	if _food_in(pk) < left * 0.5:
		return false
	for g: Variant in pk.keys():
		if not FOOD_GOODS.has(str(g)):
			continue
		var kg: float = minf(left, float(pk[g]))
		pk[g] = float(pk[g]) - kg
		_book_ledger("consumed", str(g), kg)
		left -= kg
		if float(pk[g]) <= 1e-6:
			pk.erase(g)
		if left <= 1e-6:
			break
	return true


## a social hour's bench, one in twenty-four (`""` kept on a miss so the town never rescans its seats)
## how far from where a socialiser stands a seat is taken, metres
const SEAT_STEP_M := 4.0


func _seat_take(c: Dictionary, _tgt: Vector3) -> void:
	var cid_s: String = str(c["id"])
	if seats_reg == null or _seat_claims.has(cid_s) or int(c["idx"]) % 24 != 0:
		return
	# a seat within a step or two of where it stands (sat in from there: no jump past a minute's walk, C1)
	var sid: String = str(seats_reg.call("find", "social", c["pos"] as Vector3, "", SEAT_STEP_M))
	if sid != "" and bool(seats_reg.call("claim", sid, cid_s)):
		var sf: Dictionary = seats_reg.call("frame", sid, "social", 2.0)
		_seat_claims[cid_s] = str(sf.get("clip", "ual_sit_talk"))
		c["pos"] = sf["pos"] as Vector3
		c["yaw"] = float(sf["yaw"])
	else:
		_seat_claims[cid_s] = ""


func _seat_release(c: Dictionary) -> void:
	var cid_s: String = str(c["id"])
	if _seat_claims.has(cid_s):
		if str(_seat_claims[cid_s]) != "" and seats_reg != null:
			seats_reg.call("release", cid_s)
		_seat_claims.erase(cid_s)


# ---------------------------------------------------------------------------
# 7. Visual Convoy, Lift Pallet, Porter Parcel & External Crowd Sync
# ---------------------------------------------------------------------------
static func _sample_poly(poly: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Dictionary:
	for i: int in range(cum.size() - 1):
		if cum[i + 1] >= s or i == cum.size() - 2:
			var l: float = maxf(0.05, cum[i + 1] - cum[i])
			var u: float = clampf((s - cum[i]) / l, 0.0, 1.0)
			var p: Vector2 = poly[i].lerp(poly[i + 1], u)
			var d: Vector2 = (poly[i + 1] - poly[i]).normalized()
			return {"pos": p, "dir": d}
	return {"pos": poly[0], "dir": Vector2.RIGHT}


func _step_convoys_visual(dt: float, viewer_pos: Vector3) -> void:
	for cv: Dictionary in convoys:
		var s: float = float(cv["head_s"])
		var dir_f: float = float(cv["dir"])
		var total_l: float = float(cv["len"])
		var units: Array = cv["units"]
		for ui: int in range(units.size()):
			var u_ent: Dictionary = units[ui]
			var root: Node3D = u_ent["root"]
			var frec: Dictionary = u_ent["rec"]
			if root == null or not is_instance_valid(root):
				continue
			var us: float = clampf(s - float(ui) * CONVOY_HEADWAY_M, 0.0, total_l)
			var pose: Dictionary = _sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, us)
			var p2: Vector2 = pose["pos"]
			var d2: Vector2 = (pose["dir"] as Vector2) * dir_f
			var py: float = layout.terrain_h(p2.x, p2.y)
			root.position = Vector3(p2.x, py, p2.y)
			root.rotation.y = atan2(d2.x, d2.y)

			var ap: AnimationPlayer = frec.get("anim_player") as AnimationPlayer
			if ap != null and root.position.distance_to(viewer_pos) < 520.0:
				var mclip: String = str(frec["move_clip"])
				if str(frec.get("current_clip", "")) != mclip and ap.has_animation(mclip):
					ap.play(mclip)
					frec["current_clip"] = mclip
				ap.advance(dt)


func _refresh_lift_pallets() -> void:
	if arch == null:
		return
	var lift_goods: Array[String] = ["lamp_oil", "grain", "iron_scrap", "cured_hides"]
	for li: int in range(arch.lifts_runtime.size()):
		var lf_r: Dictionary = arch.lifts_runtime[li]
		var cslot: Node3D = lf_r.get("cargo_slot") as Node3D
		if cslot == null or not is_instance_valid(cslot):
			continue
		if cslot.get_child_count() == 0:
			var g: String = lift_goods[li % lift_goods.size()]
			var cult: String = "geomancers" if g == "lamp_oil" else "beast_riders"
			var pallet: Node3D = item_catalog.instantiate_cargo(_vis_good(g), 28.0, cult, {
				"bed": Vector2(1.2, 1.2), "height": 0.75, "packed": true,
			})
			if pallet != null:
				_apply_cargo_lod(pallet, 135.0)
				cslot.add_child(pallet)
		cslot.visible = int(lf_r.get("dir_step", 1)) >= 0 and not bool(lf_r.get("player_dispatch", false))


func _sync_dirty_hold_containers(viewer_pos: Vector3) -> void:
	var built_this_pass: int = 0
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if not bool(hd["dirty"]):
			continue
		if (hd["pos"] as Vector3).distance_to(viewer_pos) > 68.0:
			continue
		var cnode: Node3D = hd["container"]
		if cnode == null or not is_instance_valid(cnode):
			if built_this_pass >= 1:
				continue
			var hnode: Node3D = hd["node"]
			if hnode != null and is_instance_valid(hnode):
				cnode = item_catalog.instantiate_storage_container(
					str(hd["c_kind"]), _vis_stocks(hd["stocks"] as Dictionary), true, int(hd.get("bays", 2)), str(hd["culture"])
				)
				if cnode != null:
					_apply_cargo_lod(cnode, 72.0)
					hnode.add_child(cnode)
					hd["container"] = cnode
					built_this_pass += 1
			hd["dirty"] = false
			continue
		item_catalog.sync_container_contents(cnode, _vis_stocks(hd["stocks"] as Dictionary), true)
		hd["dirty"] = false


## WHO SOMEBODY IS (krator/sim/town/kperson.gd): one record for good, drawn out of his id and his name. Whichever figure of the pool he is given is
## dressed by it (KratorSimCrowd.stand_for): it used to keep the clothes and the face of its number, and whoever came back came back as another
## (the owner, 2026-12-28 and -29). A camp's places are taken by one band after another, so the name is part of who it is
const KPerson := preload("res://krator/sim/town/kperson.gd")
## what a trade goes dressed as ("": any other)
const DRESS := {
	"beast_riders": {"market": ["trade"], "farm": ["peasant"], "fish": ["peasant"], "herd": ["lancer", "stalker", "amazon"], "smith": ["peasant", "trade"],
		"": ["peasant", "trade", "amazon", "stalker", "lancer", "noble", "cataphract"]},
	"izani": {"market": ["trade"], "farm": ["peasant"], "fish": ["peasant"], "": ["peasant", "trade", "noble", "peasant"]},
	"geomancers": {"": ["geo_13_bamboo_surveyor"]},
}
var _who_src := {}                          # who has a figure just now: _who_id -> his record in the sim


static func _who_id(src: Dictionary) -> String:
	return "%s:%s" % [src["id"], src.get("name_key", "")]


func person(src: Dictionary) -> Dictionary:
	var who := _who_id(src)
	var ppl := str(src.get("people", "beast_riders"))
	var body := str(src.get("body", "mpfb_female" if str(src.get("sex", "m")) == "f" else "mpfb_male"))
	var trades: Dictionary = DRESS.get(ppl, {})
	return KPerson.of("mavs", {"id": str(src["id"]), "born": who, "name": str(src.get("person_name", src["name"])), "people": ppl, "body": body,
		"tier": KratorSimCrowd.tier_by_lot(who, ppl, body, trades.get(str(src.get("trade_key", "")), trades.get("", [])))})


func _look_of(who: String) -> Dictionary:
	return KPerson.look(person(_who_src[who])) if _who_src.has(who) else {}      # ({}: one of the named, whose figure is his alone)


func _update_crowd_embodiment(dt: float, viewer_pos: Vector3, reassign: bool) -> void:
	if crowd == null:
		return
	var npcs_arr: Array = crowd.npcs
	var named_cap: int = mini(named_npcs.size(), POOL_NAMED)
	var slot_cap: int = mini(npcs_arr.size(), named_cap + POOL_CITIZENS)

	if reassign:
		for ni: int in range(named_cap):
			if ni >= slot_cap:
				break
			var nd: Dictionary = named_npcs[ni]
			if bool(nd["outdoor"]) and (nd["pos"] as Vector3).distance_to(viewer_pos) < 84.0:
				_slot_bindings[ni] = nd
			else:
				_slot_bindings.erase(ni)

		var bound_ids: Dictionary = {}
		var free_slots: Array[int] = []
		for si_prev: int in range(named_cap, slot_cap):
			if _slot_bindings.has(si_prev):
				var prev_b: Dictionary = _slot_bindings[si_prev]
				var prev_src: Dictionary = prev_b["src"]
				var prev_porter: bool = bool(prev_b["porter"])
				var still_awake: bool = prev_porter or bool(prev_src.get("outdoor", false))
				var d_prev: float = (prev_src["pos"] as Vector3).distance_to(viewer_pos)
				if still_awake and d_prev < EMBODY_RELEASE_RADIUS:
					bound_ids[str(prev_src["id"])] = true
					continue
				_slot_bindings.erase(si_prev)
			free_slots.append(si_prev)

		if not free_slots.is_empty():
			var cands: Array = []
			for pt: Dictionary in canopy_porters:
				var pid_s: String = str(pt["id"])
				if bound_ids.has(pid_s):
					continue
				var d_p: float = (pt["pos"] as Vector3).distance_to(viewer_pos)
				if d_p < EMBODY_RADIUS:
					cands.append([d_p, pt, true])
			for nm_c: Dictionary in nomad_members:
				if not bool(nm_c.get("present", false)) or not bool(nm_c.get("outdoor", false)):
					continue
				var nid_s: String = str(nm_c["id"])
				if bound_ids.has(nid_s):
					continue
				var d_nm: float = (nm_c["pos"] as Vector3).distance_to(viewer_pos)
				if d_nm < EMBODY_RADIUS:
					cands.append([maxf(0.0, d_nm - 4.0), nm_c, false])
			for ci: int in range(0, citizens.size(), 3):
				var c: Dictionary = citizens[ci]
				if not bool(c["outdoor"]):
					continue
				var cid_s: String = str(c["id"])
				if bound_ids.has(cid_s):
					continue
				var d_c: float = (c["pos"] as Vector3).distance_to(viewer_pos)
				if d_c < EMBODY_RADIUS:
					cands.append([d_c, c, false])
			cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

			var used_cands: Dictionary = {}
			for si_free: int in free_slots:
				var slot_people: String = str((crowd.spawn_specs[si_free] as Dictionary).get("people", "beast_riders")) if si_free < crowd.spawn_specs.size() else "beast_riders"
				var picked_idx: int = -1
				# Prefer matching cultural appearance (`izani`, `geomancers`, `beast_riders`)!
				for ci_cand: int in range(cands.size()):
					if used_cands.has(ci_cand):
						continue
					var cand_src: Dictionary = (cands[ci_cand] as Array)[1]
					if str(cand_src.get("people", "beast_riders")) == slot_people:
						picked_idx = ci_cand
						break
				if picked_idx < 0:
					for ci_cand2: int in range(cands.size()):
						if not used_cands.has(ci_cand2):
							picked_idx = ci_cand2
							break
				if picked_idx < 0:
					break
				used_cands[picked_idx] = true
				var pick: Array = cands[picked_idx]
				_slot_bindings[si_free] = {"src": pick[1], "porter": bool(pick[2])}

	# (whoever is not dressed as himself yet is not drawn: it takes a moment when he comes near)
	var who := {}
	_who_src.clear()
	for si_w: int in _slot_bindings:
		var b_w: Dictionary = _slot_bindings[si_w]
		if si_w < named_cap:
			who[si_w] = str(b_w["id"])
		else:
			who[si_w] = _who_id(b_w["src"])
			_who_src[who[si_w]] = b_w["src"]
	var shown: Dictionary = crowd.stand_for(who, _look_of)

	var phase_step: int = int(floorf(clock_min * 0.45))
	for si_k: Variant in _slot_bindings.keys():
		var si2: int = int(si_k)
		if si2 >= npcs_arr.size():
			continue
		var e: Dictionary = npcs_arr[si2]
		if si2 < named_cap:
			var nd2: Dictionary = _slot_bindings[si2]
			var npos: Vector3 = nd2["pos"] as Vector3
			e["exact_y"] = true
			e["world_pos"] = npos
			e["yaw"] = float(nd2["yaw"])
			e["moving"] = bool(nd2.get("moving", false))
			var nspec: Dictionary = _work_clip_and_prop(str(nd2.get("trade_key", "talk")), str(nd2.get("act", "WORK")), si2 + phase_step, false)
			e["idle_clip"] = "talk_open" if si2 == 0 else str(nspec["clip"])
			if npos.distance_to(viewer_pos) < 26.0:
				_sync_worker_prop(e, nspec.get("prop", {}) as Dictionary)
		else:
			var binfo: Dictionary = _slot_bindings[si2]
			var src: Dictionary = binfo["src"]
			var is_p: bool = bool(binfo["porter"])
			var cid_emb: String = str(src.get("id", ""))
			var seat_clip: String = str(_seat_claims.get(cid_emb, ""))
			var is_seated: bool = (not is_p) and seat_clip != ""
			var wpos_s: Vector3 = src["pos"] as Vector3
			var is_mv: bool = is_p or bool(src.get("moving", false))
			var is_haul: bool = is_p or bool(src.get("hauling", false))
			e["exact_y"] = true
			e["world_pos"] = wpos_s
			e["yaw"] = float(src["yaw"])
			e["moving"] = is_mv
			e["move_clip"] = ("walk_carry" if (si2 % 2 == 0) else "walk_sack") if is_haul else "walk"
			if is_seated:
				e["idle_clip"] = seat_clip
				if wpos_s.distance_to(viewer_pos) < 26.0:
					_sync_worker_prop(e, {})
			else:
				var cspec: Dictionary = _work_clip_and_prop(str(src.get("trade_key", "craft")), str(src.get("act", "WORK")), int(src.get("idx", si2)) + phase_step, is_p)
				e["idle_clip"] = str(cspec["clip"])
				if wpos_s.distance_to(viewer_pos) < 26.0:
					_sync_worker_prop(e, {} if is_mv else (cspec.get("prop", {}) as Dictionary))

	if not npcs_arr.is_empty():
		crowd.step_external_pool(dt, viewer_pos, shown)


static func _work_clip_and_prop(trade_key: String, act_s: String, seed_i: int, is_porter: bool) -> Dictionary:
	if is_porter:
		return {"clip": "ual_carry", "prop": {}}
	if act_s == "SOCIALIZE":
		var soc_clips: Array[String] = ["ual_talk", "talk_open", "agree", "laugh_stand", "nod", "ual_arms_folded"]
		return {"clip": soc_clips[posmod(seed_i, soc_clips.size())], "prop": {}}
	if act_s in ["CLAIM", "SETUP", "STRIKE"]:
		var camp_clips: Array[String] = ["ual_repair", "pick_up", "craft_bench", "ual_carry"]
		return {"clip": camp_clips[posmod(seed_i, camp_clips.size())], "prop": {"R": "hammer"} if act_s == "SETUP" else {}}
	match trade_key:
		"farm":
			var f_clips: Array[String] = ["dig", "ual_plant", "ual_harvest", "ual_water", "pick_fruit"]
			var f_clip: String = f_clips[posmod(seed_i, f_clips.size())]
			var f_prop: Dictionary = {"R": "hoe"} if f_clip in ["dig", "ual_plant"] else ({"R": "sickle"} if f_clip == "ual_harvest" else {})
			return {"clip": f_clip, "prop": f_prop}
		"smith":
			var s_clips: Array[String] = ["hammer_anvil", "hammer_anvil", "ual_repair", "forge_pump_bellows"]
			var s_clip: String = s_clips[posmod(seed_i, s_clips.size())]
			return {"clip": s_clip, "prop": {} if s_clip == "forge_pump_bellows" else {"R": "hammer"}}
		"fish":
			var fi_clips: Array[String] = ["collect", "pick_up", "ual_carry", "ual_repair"]
			return {"clip": fi_clips[posmod(seed_i, fi_clips.size())], "prop": {}}
		"oil":
			var o_clips: Array[String] = ["ual_repair", "craft_bench", "ual_push"]
			var o_clip: String = o_clips[posmod(seed_i, o_clips.size())]
			return {"clip": o_clip, "prop": {"R": "hammer"} if o_clip != "ual_push" else {}}
		"herd":
			var h_clips: Array[String] = ["ual_water", "sweep", "pick_up", "ual_carry"]
			var h_clip: String = h_clips[posmod(seed_i, h_clips.size())]
			return {"clip": h_clip, "prop": {"R": "bucket"} if h_clip == "ual_water" else {}}
		"market":
			var m_clips: Array[String] = ["talk_open", "give", "take", "ual_pickup_table", "ual_talk"]
			return {"clip": m_clips[posmod(seed_i, m_clips.size())], "prop": {}}
		"talk":
			var t_clips: Array[String] = ["ual_talk", "talk_open", "agree", "ual_arms_folded"]
			return {"clip": t_clips[posmod(seed_i, t_clips.size())], "prop": {}}
		_:
			var c_clips: Array[String] = ["craft_bench", "ual_repair", "saw", "pick_up_side"]
			var c_clip: String = c_clips[posmod(seed_i, c_clips.size())]
			return {"clip": c_clip, "prop": {"R": "hammer"} if c_clip in ["craft_bench", "ual_repair"] else {}}


static func _sync_worker_prop(e: Dictionary, prop_spec: Dictionary) -> void:
	var fig: Variant = e.get("fig")
	if fig == null:
		return
	if prop_spec.is_empty():
		if str(e.get("last_hold_sig", "")) != "":
			e["last_hold_sig"] = ""
			if fig.has_method("hold"):
				fig.call("hold", {})
		return
	KratorSimCrowd._equip_valid_hold(fig, prop_spec, e)


func find_actors_by_name(query: String) -> Array[Dictionary]:
	var all_a: Array = []
	all_a.append_array(named_npcs)
	all_a.append_array(citizens)
	all_a.append_array(nomad_members)
	all_a.append_array(canopy_porters)
	return KSimNames.find_by_name(all_a, query)


# ---------------------------------------------------------------------------
# 7b. Money on KMoney accounts (ktown_money), and the Crown Market as the trade window's shop
# ---------------------------------------------------------------------------
func _acct_hh(hh: Dictionary) -> String:
	return "hh:" + str(hh["id"])


## the accounts opened with what each holds now (minted: the opening balances). The citizens' Talents are shared among
## the households by their members (the last takes what the cents leave); the bands come with empty purses
func _open_money() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "Izani Talent", "talent": 1.0}})
	KTownMoney.open_account(kmoney, {"id": TREASURY, "owner": "mavs:confederacy", "kind": "treasury", "currency": CURRENCY,
		"settlement": "mavs_refuge", "name": "the Confederacy treasury"}, float(money["treasury"]))
	KTownMoney.open_account(kmoney, {"id": MARKET_TILL, "owner": "mavs_crown_market", "owned_by": TREASURY, "kind": "workplace",
		"currency": CURRENCY, "settlement": "mavs_refuge", "name": "the Crown Market"}, 0.0)
	KTownMoney.open_account(kmoney, {"id": ENCLAVE, "owner": "yuni.oil.mavs", "kind": "workplace", "currency": CURRENCY,
		"settlement": "mavs_refuge", "name": "the Yuni enclave, Lease IV"}, float(money["geomancers"]))
	var heads := 0
	for hh: Dictionary in households:
		heads += (hh["members"] as Array).size()
	var pool: float = float(money["citizens"])
	var left: int = int(round(pool * KMoney.MINOR))
	_purse_of.clear()
	for k in range(households.size()):
		var hh2: Dictionary = households[k]
		var share: int = left if k == households.size() - 1 else int(floor(pool * float((hh2["members"] as Array).size()) / float(maxi(heads, 1)) * KMoney.MINOR))
		share = mini(share, left)
		left -= share
		hh2["purse"] = float(share) / float(KMoney.MINOR)
		KTownMoney.open_account(kmoney, {"id": _acct_hh(hh2), "owner": str(hh2["id"]), "kind": "household", "currency": CURRENCY,
			"settlement": "mavs_refuge", "name": "the household %s" % str(hh2["id"])}, float(hh2["purse"]))
		_purse_of[_acct_hh(hh2)] = hh2
	for nhh: Dictionary in nomad_households:
		_open_band_purse(nhh)
	KTownMoney.open_account(kmoney, {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"}, PLAYER_PURSE)
	for id: String in kmoney.get("order"):
		_mirror(id)
	kmoney.call("open_books")
	var specs := {}
	for g: String in GOODS:
		specs["mavs_" + g] = {"label": g.replace("_", " ").capitalize(), "unit_kg": 1.0, "food": g in FOOD_GOODS, "stack": 50}
	KItems.register_goods(specs)


## a band's purse, empty: what a band brings is its goods, not the town's coin
func _open_band_purse(nhh: Dictionary) -> void:
	nhh["purse"] = 0.0
	if kmoney == null or kmoney.call("has", _acct_hh(nhh)):
		return
	KTownMoney.open_account(kmoney, {"id": _acct_hh(nhh), "owner": str(nhh["id"]), "kind": "household", "currency": CURRENCY,
		"settlement": "mavs_refuge", "name": str(nhh.get("band_name", nhh["id"]))}, 0.0)
	_purse_of[_acct_hh(nhh)] = nhh


## pay as much of `amount` as `from` holds -> what was paid; both mirrors set from the balances
func _pay(from: String, to: String, amount: float, why: String) -> float:
	var k: float = KTownMoney.pay(kmoney, from, to, amount, why)
	if kmoney != null and from != to:
		_mirror(from)
		_mirror(to)
	return k


## coin that comes into the town from outside (a canoe's sale, a band's toll) minted into an account, in whole
## hundredths, and booked as money imported -> what came in
func _mint(id: String, amount: float, why: String) -> float:
	var n: int = int(floor(maxf(0.0, amount) * KMoney.MINOR))
	if kmoney == null or n <= 0:
		return 0.0
	kmoney.call("mint", id, n, why)
	var got: float = float(n) / float(KMoney.MINOR)
	money["imported"] = float(money["imported"]) + got
	_mirror(id)
	return got


## coin that leaves the town (a treaty's gift) burned from an account, as much as it holds -> what went
func _burn(id: String, amount: float, why: String) -> float:
	var n: int = mini(int(round(maxf(0.0, amount) * KMoney.MINOR)), int(round(KTownMoney.balance(kmoney, id) * KMoney.MINOR)))
	if kmoney == null or n <= 0:
		return 0.0
	kmoney.call("burn", id, n, why)
	var went: float = float(n) / float(KMoney.MINOR)
	money["exported"] = float(money["exported"]) + went
	_mirror(id)
	return went


## the Coterie's households share coin come in by the canoes, by their members, in whole hundredths
func _mint_coterie(amount: float, why: String) -> void:
	var cot: Array = []
	var heads := 0
	for hh: Dictionary in households:
		if bool(hh.get("in_coterie", false)):
			cot.append(hh)
			heads += (hh["members"] as Array).size()
	if cot.is_empty():
		_mint(TREASURY, amount, why)
		return
	var left: int = int(floor(maxf(0.0, amount) * KMoney.MINOR))
	for k in range(cot.size()):
		var hh2: Dictionary = cot[k]
		var share: int = left if k == cot.size() - 1 else int(floor(float(left) * float((hh2["members"] as Array).size()) / float(maxi(heads, 1))))
		heads -= (hh2["members"] as Array).size()
		left -= share
		if share > 0:
			_mint(_acct_hh(hh2), float(share) / float(KMoney.MINOR), why)


## the treasury's side of the nomad camp's dealings (mr_nomad_camp.gd): a toll or a levy in, a gift out
func money_in(amount: float, why: String) -> float:
	return _mint(TREASURY, amount, why)


func money_out(amount: float, why: String) -> float:
	return _burn(TREASURY, amount, why)


## an account's balance written into the field the sim reads for it (the citizens' total moves by the purse's change)
func _mirror(id: String) -> void:
	var v: float = KTownMoney.balance(kmoney, id)
	if id == TREASURY:
		money["treasury"] = v
	elif id == MARKET_TILL:
		money["tills"] = v
	elif id == ENCLAVE:
		money["geomancers"] = v
	elif _purse_of.has(id):
		var hh: Dictionary = _purse_of[id]
		money["citizens"] = float(money["citizens"]) + v - float(hh.get("purse", 0.0))
		hh["purse"] = v


## M1's mirror check: each field the sim reads equal to its account's balance (a write past `_pay` shows here)
func money_mirror_off() -> Array:
	if kmoney == null:
		return []
	var pairs: Array = [[TREASURY, float(money["treasury"])], [MARKET_TILL, float(money["tills"])], [ENCLAVE, float(money["geomancers"])]]
	var tot := 0.0
	for id: String in _purse_of:
		var hh: Dictionary = _purse_of[id]
		pairs.append([id, float(hh["purse"])])
		tot += KTownMoney.balance(kmoney, id)
	var out: Array = KTownMoney.mirror_off(kmoney, pairs)
	if absf(tot - float(money["citizens"])) > 0.01:
		out.append("the households hold %.2f, money.citizens %.2f" % [tot, float(money["citizens"])])
	return out


## the market's stalls as one stock: {good: kg on the stalls}
func _market_stock() -> Dictionary:
	var stk := {}
	for ms: Dictionary in interiors.market_stalls:
		var g: String = str(ms["good"])
		if float(ms.get("stock_kg", 0.0)) > 0.0:
			stk[g] = float(stk.get(g, 0.0)) + float(ms["stock_kg"])
	return stk


func _shop_unit(g: String) -> float:
	return get_unit_price(g) if BASE_PRICES.has(g) else -1.0


func _shop_item(g: String) -> String:
	return "mavs_" + g


## the Crown Market as KTrade's shop: its stalls' stock (kg), prices in hundredths of a Talent a kg at the day's price,
## its till; it buys nothing back
func shop_record(_pid: String = "") -> Dictionary:
	if kmoney == null or interiors == null:
		return {}
	var stk := _market_stock()
	var ln: Dictionary = KTownMoney.shop_lines(stk.keys(), stk, _shop_unit, {"item": _shop_item})
	_shop = KTownMoney.shop_open(kmoney, _shop, {"id": "mavs_crown_market", "name": "the Crown Market", "keeper": "the stallholders",
		"till": MARKET_TILL, "currency": CURRENCY, "stock": stk, "prices": ln["prices"], "buys": {}, "room": {}, "items": ln["items"]})
	return _shop


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(30.0)
	return player_inv


## the player's trade as the town's books see it: the stalls give up what was bought, the goods left the town's
## holdings and the player's coin came into the town's money
func book_player_trade(kind: String, good: String, n: int) -> void:
	var coin: float = KTownMoney.trade_coin(_shop, good, n)
	KTownMoney.book_trade(_book_ledger, kind, good, n)
	var left := float(n)
	for ms: Dictionary in interiors.market_stalls:
		if str(ms["good"]) != good or left <= 0.0:
			continue
		if kind == "buy":
			var t: float = minf(left, float(ms.get("stock_kg", 0.0)))
			ms["stock_kg"] = float(ms.get("stock_kg", 0.0)) - t
			left -= t
		else:
			var put: float = minf(left, stall_room(ms))
			ms["stock_kg"] = float(ms.get("stock_kg", 0.0)) + put
			left -= put
	if kind == "buy":
		money["imported"] = float(money["imported"]) + coin
	elif kind == "sell":
		money["exported"] = float(money["exported"]) + coin
	_mirror(MARKET_TILL)
	metrics["market_sales"] = int(metrics["market_sales"]) + 1


func _book_ledger(col: String, good: String, q: float) -> void:
	(ledger[good] as Dictionary)[col] = float((ledger[good] as Dictionary)[col]) + q


# ---------------------------------------------------------------------------
# 8. Player Barter, Theft (`KCrime`), `KratorNpcTalk` & `KratorSelectionStatus` APIs
# ---------------------------------------------------------------------------
func player_buy_from_market(good: String, kg: float = 2.0) -> Dictionary:
	var shop := shop_record()
	var n: int = maxi(1, int(round(kg)))
	if shop.is_empty() or not (shop["prices"] as Dictionary).has(good) or float((shop["stock"] as Dictionary).get(good, 0.0)) < float(n):
		return {"ok": false, "reason": "Out of stock"}
	var unit_p: float = get_unit_price(good)
	var r: Dictionary = KTrade.buy(kmoney, shop, get_player_inv(), "player", good, n)
	if not bool(r["ok"]):
		return {"ok": false, "reason": str(r["why"])}
	book_player_trade("buy", good, n)
	var cost_t: float = float(r["got"]) / float(KMoney.MINOR)
	trade_completed.emit(good, float(n), cost_t)
	return {"ok": true, "good": good, "kg": float(n), "cost_talents": cost_t, "unit_price": unit_p}


func player_steal_from_nearest_hold(pos: Vector3, max_dist: float = 4.2) -> Dictionary:
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if (hd["pos"] as Vector3).distance_to(pos) > max_dist:
			continue
		var st: Dictionary = hd["stocks"]
		for g_v: Variant in st.keys():
			var g: String = str(g_v)
			if float(st[g]) >= 2.0:
				st[g] = float(st[g]) - 2.0
				(ledger[g] as Dictionary)["stolen"] = float((ledger[g] as Dictionary)["stolen"]) + 2.0
				hd["dirty"] = true
				container_theft_attempted.emit(str(hd["id"]), g, 2.0, hd["pos"] as Vector3)
				return {"ok": true, "hold_id": str(hd["id"]), "good": g, "kg": 2.0, "pos": hd["pos"]}
	return {"ok": false}


func talk_index_for(npc_id: String) -> int:
	for ni: int in range(named_npcs.size()):
		if str(named_npcs[ni]["id"]) == npc_id:
			return -(ni + 1)
	if crowd != null:
		for si_k: Variant in _slot_bindings.keys():
			var si: int = int(si_k)
			if si < crowd.spawn_specs.size() and str((crowd.spawn_specs[si] as Dictionary).get("id", "")) == npc_id:
				if si < mini(named_npcs.size(), POOL_NAMED):
					return -(si + 1)
				var b_d: Dictionary = _slot_bindings[si]
				if not bool(b_d.get("porter", false)):
					return int((b_d["src"] as Dictionary).get("idx", 0))
	return 0


func talk_extra_lines(ci: int) -> Array[String]:
	var out: Array[String] = []
	if ci < 0:
		var ni: int = (-ci) - 1
		if ni >= 0 and ni < named_npcs.size():
			var nd: Dictionary = named_npcs[ni]
			if str(nd.get("people", "")) == "izani":
				out.append("Our Izani families swore the Quetzal oath alongside Queen Mav—our Coterie orchards and canoes feed the high boughs.")
	elif ci < citizens.size():
		var c: Dictionary = citizens[ci]
		if bool(c.get("is_izani_quetzal", false)):
			out.append("My kin keep Iziz vernacular timbercraft down at Mav's Coterie, though in council and war we stand as Quetzal Tribe.")
		out.append("Right now grain trades at %.2f T/kg and lamp-oil at %.2f T/kg in the Crown Market." % [get_unit_price("grain"), get_unit_price("lamp_oil")])
	if party_mode_ref != null and party_mode_ref.get("news") != null:
		var kn: RefCounted = party_mode_ref.get("news")
		var holder_id: String = "named_queen_regent"
		if ci < 0:
			var ni_h: int = (-ci) - 1
			if ni_h >= 0 and ni_h < named_npcs.size():
				holder_id = str(named_npcs[ni_h]["id"])
		elif ci < citizens.size() and bool(citizens[ci].get("in_coterie", false)):
			holder_id = "named_quay_harbormaster"
		var line_s: String = str(kn.call("say", holder_id, maxf(clock_min, 35.0)))
		if line_s != "":
			out.append(line_s)
	return out


func get_talk_actions(ci: int) -> Array[Dictionary]:
	var acts: Array[Dictionary] = [
		{"id": "share_chai", "label": "Share spiced fungus-chai (+Disposition)"},
		{"id": "ask_prices", "label": "Ask Confederacy market prices & mood"},
	]
	if ci < 0:
		var ni: int = (-ci) - 1
		if ni >= 0 and ni < named_npcs.size():
			var bg: String = str(named_npcs[ni].get("barter_good", ""))
			if bg != "":
				acts.append({"id": "barter_" + bg, "label": "Barter 2 kg %s (%.2f T)" % [bg.replace("_", " "), get_unit_price(bg) * 2.0]})
	return acts


func do_talk_action(ci: int, action_id: String) -> String:
	if action_id == "share_chai":
		var res_c: Dictionary = player_share_chai_with_citizen(ci)
		return str(res_c.get("msg", "You share a warm bowl of spiced fungus-chai."))
	if action_id == "ask_prices":
		var stage_s: String = "calm"
		if party_mode_ref != null and party_mode_ref.get("unrest_bowl") != null:
			stage_s = str((party_mode_ref.get("unrest_bowl") as RefCounted).call("stage"))
		return "Confederacy mood is %s (Happiness %.0f%%). Grain %.2f T/kg · Dried Fish %.2f T/kg · Silk Cloth %.2f T/kg." % [
			stage_s, float(metrics.get("avg_happiness", 80.0)), get_unit_price("grain"), get_unit_price("dried_fish"), get_unit_price("silk_cloth")
		]
	if action_id.begins_with("barter_"):
		var good: String = action_id.trim_prefix("barter_")
		var bres: Dictionary = player_buy_from_market(good, 2.0)
		if bool(bres.get("ok", false)):
			return "Traded 2.0 kg %s for %.2f Talents at fair Confederacy weight." % [good.replace("_", " "), float(bres["cost_talents"])]
		return "The stalls are momentarily low on %s—wait for the next lift or canoe load." % good.replace("_", " ")
	return ""


func player_share_chai_with_citizen(ci: int) -> Dictionary:
	_consume_world_hold_good("fungus_ale", 0.15, "ale")
	if ci < 0:
		var ni: int = (-ci) - 1
		if ni >= 0 and ni < named_npcs.size():
			named_npcs[ni]["disposition"] = clampf(float(named_npcs[ni].get("disposition", 45.0)) + 12.0, -100.0, 100.0)
			return {"ok": true, "msg": "%s raises the gourd: 'May the Great Boughs shelter your path!' (+12 Disposition)" % str(named_npcs[ni]["name"])}
	elif ci >= 0 and ci < citizens.size():
		citizens[ci]["disposition"] = clampf(float(citizens[ci].get("disposition", 35.0)) + 12.0, -100.0, 100.0)
		var nds: Dictionary = citizens[ci]["needs"]
		KTownNeeds.ease(citizens[ci]["nd"], {"drink": 25.0, "social": 20.0})
		nds["drink"] = 100.0 - float(citizens[ci]["nd"]["drink"])
		nds["socialize"] = 100.0 - float(citizens[ci]["nd"]["social"])
		return {"ok": true, "msg": "%s shares spiced fungus-chai with you (+12 Disposition)." % str(citizens[ci]["name"])}
	return {"ok": true, "msg": "Shared spiced fungus-chai."}


func vouch_with_citizen(ci: int) -> Dictionary:
	if ci >= 0 and ci < citizens.size():
		citizens[ci]["disposition"] = clampf(float(citizens[ci].get("disposition", 35.0)) + 8.0, -100.0, 100.0)
	return {"ok": true}


func build_citizen_selection_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	var c: Dictionary = citizens[ci]
	var hh: Dictionary = households[int(c["hh_id"])]
	var nds: Dictionary = c["needs"]
	var heritage_lbl: String = "Assimilated Izani · De Facto Quetzal Tribe" if bool(c["is_izani_quetzal"]) else (
		"Yuni Geomancer Lease IV" if str(c["people"]) == "geomancers" else ("%s Clan · Beast Rider Confederacy" % str(c["tribe"]).capitalize())
	)
	var ties: Array[Dictionary] = []
	for m_v: Variant in hh["members"]:
		var mi: int = int(m_v)
		if mi != ci and mi >= 0 and mi < citizens.size():
			ties.append({
				"idx": mi,
				"label": "Household Kin",
				"name": str(citizens[mi]["name"]),
				"role": str(citizens[mi]["role"]),
				"affinity": 72,
			})
	return {
		"kind": "npc",
		"badge": "COTERIE QUETZAL-IZANI" if bool(c["in_coterie"]) else ("QUETZAL-IZANI CITIZEN" if bool(c["is_izani_quetzal"]) else "CONFEDERACY CITIZEN"),
		"name": str(c["name"]),
		"subtitle": "%s  ·  %s" % [str(c["role"]), heritage_lbl],
		"activity_text": "%s (Happiness %.0f%% · Eff %.2fx)" % [str(c["act"]).capitalize(), float(c["happiness"]), float(metrics.get("worker_efficiency", 1.0))],
		"disposition": float(c["disposition"]),
		"heat": {"value": 0.16, "label": "Humid Sub-Canopy", "air_c": 27.5, "felt_c": 29.0, "where": "Maabin Erepyuj (-1,463 m, 1.92 atm)"},
		"need_bars": [
			{"label": "Eat",         "pct": float(nds["eat"])},
			{"label": "Drink",       "pct": float(nds["drink"])},
			{"label": "Sleep",       "pct": float(nds["sleep"])},
			{"label": "Socialize",   "pct": float(nds["socialize"])},
			{"label": "Relax",       "pct": float(nds["relax"])},
			{"label": "Contemplate", "pct": float(nds["contemplate"])},
			{"label": "Material",    "pct": float(nds["material"])},
		],
		"household_summary": "Household %s (%d kin) · Pantry: %.1f kg grain, %.1f kg fish, %.1f kg fungus" % [
			str(hh["id"]), (hh["members"] as Array).size(),
			float((hh["pantry"] as Dictionary).get("grain", 0.0)),
			float((hh["pantry"] as Dictionary).get("dried_fish", 0.0)),
			float((hh["pantry"] as Dictionary).get("glow_fungus", 0.0)),
		],
		"social_ties": ties,
	}


func build_nomad_selection_data(ni: int) -> Dictionary:
	if ni < 0 or ni >= nomad_members.size():
		return {}
	var nm: Dictionary = nomad_members[ni]
	var n_nds: Dictionary = nm["needs"]
	var arch_lbl: String = "Rooted Confederacy Band" if str(nm.get("archetype", "rooted")) == "rooted" else "Inter-Hub Migratory Band"
	return {
		"kind": "npc",
		"badge": "CANOPY FLYER BAND" if str(nm.get("berth_kind", "")) == "canopy_flyer" else "NOMAD CLAN BAND",
		"name": str(nm["name"]),
		"subtitle": "%s  ·  Home: %s" % [arch_lbl, str(nm.get("home_hub", "mavs_refuge")).replace("_", " ").capitalize()],
		"activity_text": "%s (%s)" % [str(nm["act"]).capitalize(), str(nm.get("role", "Rider"))],
		"disposition": float(nm.get("disposition", 45.0)),
		"need_bars": [
			{"label": "Eat", "pct": float(n_nds["eat"])},
			{"label": "Drink", "pct": float(n_nds["drink"])},
			{"label": "Sleep", "pct": float(n_nds["sleep"])},
			{"label": "Socialize", "pct": float(n_nds["socialize"])},
			{"label": "Relax", "pct": float(n_nds["relax"])},
			{"label": "Contemplate", "pct": float(n_nds["contemplate"])},
			{"label": "Material", "pct": float(n_nds["material"])},
		],
	}


func build_selection_status_at(world_pos: Vector3) -> Dictionary:
	# 1. Nearest embodied Named NPC or Citizen within 3.2 m
	for ni: int in range(named_npcs.size()):
		var nd: Dictionary = named_npcs[ni]
		if bool(nd["outdoor"]) and (nd["pos"] as Vector3).distance_to(world_pos) < 3.0:
			return {
				"kind": "npc",
				"badge": "COUNCIL & CONFEDERACY NOTABLE",
				"name": str(nd["name"]),
				"subtitle": "Quetzal-Assimilated Izani" if str(nd["people"]) == "izani" else str(nd["people"]).replace("_", " ").capitalize(),
				"activity_text": str(nd["act"]).capitalize(),
				"disposition": float(nd.get("disposition", 50.0)),
				"need_bars": [
					{"label": "Eat", "pct": 92.0}, {"label": "Drink", "pct": 90.0}, {"label": "Sleep", "pct": 88.0},
					{"label": "Socialize", "pct": 94.0}, {"label": "Contemplate", "pct": 91.0},
				],
			}
	for si_k: Variant in _slot_bindings.keys():
		var si: int = int(si_k)
		if si >= mini(named_npcs.size(), POOL_NAMED):
			var binfo: Dictionary = _slot_bindings[si]
			var src: Dictionary = binfo["src"]
			if (src["pos"] as Vector3).distance_to(world_pos) < 3.0:
				if bool(binfo["porter"]):
					var pg: String = str(src["good"])
					return {
						"kind": "object",
						"badge": "CANOPY HAULER",
						"name": str(src.get("name", "Canopy Hauler")),
						"subtitle": "In-Transit Confederacy Logistics",
						"properties": [
							["Cargo", "%s (%.1f kg in transit)" % [pg.replace("_", " "), float(src.get("carry_kg", 0.0))]],
							["Unit Price", "%.2f Talents / kg" % get_unit_price(pg)],
						],
						"bars": [{"label": pg.capitalize(), "cur": float(src.get("carry_kg", 0.0)), "max": 6.0}],
					}
				if bool(src.get("is_nomad", false)):
					var n_nds: Dictionary = src["needs"]
					var arch_lbl: String = "Rooted Confederacy Band" if str(src.get("archetype", "rooted")) == "rooted" else "Inter-Hub Migratory Band"
					return {
						"kind": "npc",
						"badge": "CANOPY FLYER BAND" if str(src.get("berth_kind", "")) == "canopy_flyer" else "NOMAD CLAN BAND",
						"name": str(src["name"]),
						"subtitle": "%s  ·  Home: %s" % [arch_lbl, str(src.get("home_hub", "mavs_refuge")).replace("_", " ").capitalize()],
						"activity_text": "%s (%s)" % [str(src["act"]).capitalize(), str(src.get("role", "Rider"))],
						"disposition": float(src.get("disposition", 45.0)),
						"need_bars": [
							{"label": "Eat", "pct": float(n_nds["eat"])},
							{"label": "Drink", "pct": float(n_nds["drink"])},
							{"label": "Sleep", "pct": float(n_nds["sleep"])},
							{"label": "Socialize", "pct": float(n_nds["socialize"])},
							{"label": "Relax", "pct": float(n_nds["relax"])},
							{"label": "Contemplate", "pct": float(n_nds["contemplate"])},
							{"label": "Material", "pct": float(n_nds["material"])},
						],
					}
				return build_citizen_selection_data(int(src.get("idx", 0)))

	# 2. Nearest Market Stall within 3.5 m
	for ms: Dictionary in interiors.market_stalls:
		if (ms["pos"] as Vector3).distance_to(world_pos) < 3.5:
			var mg: String = str(ms["good"])
			return {
				"kind": "object",
				"badge": "CONFEDERACY MARKET STALL",
				"name": "%s Stall (%s)" % [mg.replace("_", " ").capitalize(), str(ms["id"])],
				"subtitle": "Mav's Crown Rain Canopy (+205 m)  ·  %s Clan" % str(ms["tribe"]).capitalize(),
				"properties": [
					["Good", mg.replace("_", " ")],
					["Dynamic Price", "%.2f Talents / kg (72h EMA)" % get_unit_price(mg)],
					["Interact", "Walk up & press [E] to barter 2.0 kg"],
				],
				"bars": [{"label": "Stock (kg)", "cur": float(ms.get("stock_kg", 0.0)), "max": 32.0}],
			}

	# 3. Nearest Storage Hold within 4.5 m
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if (hd["pos"] as Vector3).distance_to(world_pos) < 4.5:
			var bars_a: Array = []
			var st_h: Dictionary = hd["stocks"]
			for gk_v: Variant in st_h.keys():
				var gk: String = str(gk_v)
				bars_a.append({"label": gk.substr(0, 10), "cur": float(st_h[gk]), "max": float(hd["max_good_kg"])})
			return {
				"kind": "object",
				"badge": "STORAGE HOLD",
				"name": str(hd["id"]).replace("_", " ").capitalize(),
				"subtitle": "%s Hold  ·  Conserved Double-Entry Stock" % str(hd["kind"]).capitalize(),
				"properties": [
					["Culture", str(hd["culture"]).replace("_", " ").capitalize()],
					["Capacity / Good", "%.0f kg" % float(hd["max_good_kg"])],
				],
				"bars": bars_a,
			}

	# 4. Nearest Working Lift / Nomad Moot Elevator within 9.0 m
	if arch != null:
		for lr: Dictionary in arch.lifts_runtime:
			if Vector2(world_pos.x - float(lr["x"]), world_pos.z - float(lr["z"])).length() < 9.0:
				return {
					"kind": "object",
					"badge": "WORKING CANOPY ELEVATOR",
					"name": str(lr["name"]),
					"subtitle": "Counterweighted AnimatableBody3D Lift (`[E]` to Summon or Ride!)",
					"properties": [
						["Cage Elevation", "%+.1f m (Ground %+.1f m <-> Canopy %+.1f m)" % [float(lr["cur_y"]), float(lr["y0"]), float(lr["y_top"])]],
						["State", str(lr["state"]).capitalize()],
					],
					"bars": [{"label": "Ascent", "cur": float(lr["cur_y"]) - float(lr["y0"]), "max": maxf(1.0, float(lr["y_top"]) - float(lr["y0"]))}],
				}
	return {}
