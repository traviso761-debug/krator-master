class_name GirderSimLayer
extends Node3D
## Embodied `2,600`-Resident Regional Simulation Layer for Godot-Native Girder (`Gördar`):
##   - **`600` Central Refuge / Market Town Residents** (`150` 4-kin households inside the `R = 210 m` palisade & 4 30-storey towers)
##   - **`2,000` Surrounding Hamlet & Ranch Residents** (`500` 4-kin rural households across `4` Hamlets = `1,100` + `6` Ranches = `900`)
##   - `0.00000`-Residual Double-Entry Conservation Ledger (Holds + Household Pantries + Market Stalls + In-Transit Convoys/Porters)
##   - 7 Individual Citizen Needs -> Non-Linear Pain -> Happiness -> Worker Efficiency
##   - 2-Food = `3x` Fill Anti-Monoculture Meal Basket (`maxShare <= 0.50`, full `0.452 kg/d` human appetite; `0.667` Low-G feed strictly on beasts!)
##   - Perishable Spoilage, Daily Clothes & Scrap-Tool Wear, 72h EMA Dynamic Scarcity Prices + `KNews` Bias
##   - Refuge Muster Bell (`toggle_refuge_bell()` — rural households shelter inside the central fortified palisade!)
##   - Bespoke `girder_ruin_rigger` & `npc_girder_scrap_warden` 1K PBR rigged outfits (`0` box NPCs!), `KSeats`, `KCorpses`,
##     `KGamePace` One-Pace (`TOWN_WALK_MPS` at `1x`), `KratorNpcTalk`, and `KratorSelectionStatus`.

const KSeatsScript := preload("res://krator/kseats.gd")
const KCorpsesScript := preload("res://krator/kcorpses.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const MRLayout := preload("res://mavs_refuge/mr_layout.gd")
const KTownStanding := preload("res://krator/sim/town/ktown_standing.gd")
const KFloor := preload("res://krator/kfloor.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")

signal trade_completed(good: String, kg: float, talents: float)
signal container_theft_attempted(hold_id: String, good: String, kg: float, pos: Vector3)
signal refuge_bell_changed(active: bool)

const POP_TOWN_TARGET: int = 600
const POP_HAMLETS_TARGET: int = 1100
const POP_RANCHES_TARGET: int = 900
const POP_RURAL_TARGET: int = POP_HAMLETS_TARGET + POP_RANCHES_TARGET # 2,000
const POPULATION_TARGET: int = POP_TOWN_TARGET + POP_RURAL_TARGET     # 2,600

const HUMAN_DAILY_FOOD_KG: float = 0.452
const BEAST_LOW_G_FEED: float = 0.667

const SLICE_MIN: float = 0.50
## the one town pace (RECONCILE step 2, 2026-12-14): KGamePace's walk, laden porter and caravan, in metres a sim minute
static var WALK_M_SIM_MIN: float = KGamePace.town_m_per_min()                     # 1.43 m/s at 1x: 4.29
static var PORTER_M_SIM_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_PORTER_MPS)   # 1.2 m/s: 3.6
static var CONVOY_M_SIM_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS)  # 1.3 m/s: 3.9
const CONVOY_HEADWAY_M: float = 6.8
const KTownCaravan := preload("res://krator/sim/town/ktown_caravan.gd")
const EMBODY_RADIUS: float = 62.0
const EMBODY_RELEASE_RADIUS: float = 84.0
const EMBODY_INTERVAL: float = 0.65

const POOL_NAMED: int = 38
const POOL_CITIZENS: int = 26 # 64 pooled KCharFigure slots (Girder Riggers, Scrap-Wardens, Beast Riders, Assimilated Izani)

const GOODS: Array[String] = [
	"grain", "dried_fish", "roasted_meat", "glow_fungus", "fungus_ale",
	"silk_cloth", "cured_hides", "leather_tack", "lamp_oil",
	"scrap_iron", "bone_spears", "cordage",
]

const FOOD_GOODS: Array[String] = ["grain", "dried_fish", "roasted_meat", "glow_fungus"]
const PERISHABLE_RATE_HR: Dictionary = {
	"roasted_meat": 0.00045,
	"dried_fish": 0.00025,
	"glow_fungus": 0.00035,
}
const CLOTHES_GOODS: Array[String] = ["silk_cloth", "cured_hides"]
const TOOL_GOODS: Array[String] = ["scrap_iron", "cordage", "leather_tack", "bone_spears"]

const CARGO_VIS_ID: Dictionary = {
	"grain": "food",
	"dried_fish": "dried-fruit",
	"roasted_meat": "food",
	"glow_fungus": "fungal",
	"fungus_ale": "beer",
	"silk_cloth": "cloth",
	"cured_hides": "qiviut",
	"leather_tack": "armor",
	"lamp_oil": "cookingoil",
	"scrap_iron": "scrap",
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


const BASE_PRICES: Dictionary = {
	"grain": 0.46,
	"dried_fish": 0.72,
	"roasted_meat": 0.90,
	"glow_fungus": 0.84,
	"fungus_ale": 1.32,
	"silk_cloth": 4.10,
	"cured_hides": 1.18,
	"leather_tack": 3.15,
	"lamp_oil": 1.55,
	"scrap_iron": 2.15, # Girder's signature salvaged cyclopean ruin steel!
	"bone_spears": 2.95,
	"cordage": 1.05,
}

const RECIPES: Dictionary = {
	"scrap_smith":    {"in": {"scrap_iron": 0.75},              "out": {"bone_spears": 1.25}, "rate_hr": 3.4},
	"salvager":       {"in": {},                                "out": {"scrap_iron": 2.10},  "rate_hr": 4.2},
	"cook":           {"in": {"grain": 1.0},                    "out": {"roasted_meat": 1.35},"rate_hr": 6.5},
	"butcher":        {"in": {},                                "out": {"roasted_meat": 1.65, "cured_hides": 0.85}, "rate_hr": 4.0},
	"saddler":        {"in": {"cured_hides": 1.1},              "out": {"leather_tack": 1.05},"rate_hr": 2.8},
	"weaver":         {"in": {"cordage": 0.6},                  "out": {"silk_cloth": 1.05},  "rate_hr": 2.8},
	"fletcher":       {"in": {},                                "out": {"cordage": 1.65},     "rate_hr": 3.4},
	"brewer":         {"in": {"glow_fungus": 0.9, "grain": 0.5},"out": {"fungus_ale": 1.55},  "rate_hr": 4.2},
	"fungus_grower":  {"in": {},                                "out": {"glow_fungus": 2.10}, "rate_hr": 4.0},
	"bough_farmer":   {"in": {},                                "out": {"grain": 2.45, "glow_fungus": 0.65}, "rate_hr": 4.8},
	"orchard_farmer": {"in": {},                                "out": {"grain": 2.75},       "rate_hr": 5.0},
	"beast_handler":  {"in": {"grain": 0.4},                    "out": {"cured_hides": 1.30, "roasted_meat": 0.95}, "rate_hr": 3.6},
}

var layout: RefCounted = null
var ground_at: Callable                 # (x, z) -> how high the ground is drawn there, set by the scene: up to 1.5 m under `terrain_h` beside a stream
## the walk graph (krator/sim/town/ktown_walk.gd, RECONCILE.md step 5), loaded from the layout's own nav graph (its rings,
## avenues, tower stairs and galleries, lifts, bridges and country roads): a person given a new place to be walks the
## route there; null where a town keeps its straight walks (_uses_routes)
var walk = null
## a metre of height counts as this many on the flat when finding the graph node nearest a spot (a tower's floors)
const ROUTE_KY := 4.0
## a target this near (on the flat, and within ROUTE_FLAT_DY of height) is walked to straight
const ROUTE_STRAIGHT_M := 12.0
const ROUTE_FLAT_DY := 1.5
const AFOOT_DY := 1.5                   # metres: a way whose ends are as near to the ground as it is drawn leads over it, not over a deck or a stair
## the capstan lifts as the sim rides them: the cage's drawn top speed and its dwells at the ends and between
## (gi_arch_builder.gd _step_working_lifts), world seconds; a rider waits half the cage's round trip on average
const LIFT_RIDE_MPS := 13.5
const LIFT_DWELL_END_S := 4.5
const LIFT_DWELL_MID_S := 2.5
## "a>b" -> [walk-metres waited for the cage, walk-metres the ride takes] for each lift edge
var _ride := {}
var arch: RefCounted = null
var interiors: RefCounted = null
var fauna_stations: RefCounted = null
var party_mode_ref: Node = null
var item_catalog: KratorItemCatalog = null
var crowd: KratorSimCrowd = null
var seats_reg: RefCounted = null
var corpses: RefCounted = null

var clock_min: float = 9.5 * 60.0
var refuge_bell_active: bool = false
var _embody_acc: float = 0.0
var _cargo_vis_acc: float = 0.0
var _room_light_acc: float = 99.0
var _hourly_acc_min: float = 0.0
var _daily_acc_min: float = 0.0
## the town's upkeep owed (good -> [kg, tag]): tool wear, beast feed, worn clothes, the ale; paid only from a hold where a
## hand is working (the herder feeds at the pen, the smith wears his tools at the forge), never from an empty store
var _dues: Dictionary = {}
## a hand pays the upkeep out of its works' hold only within this reach of it (an orchard's store at its farmhouse is
## not the orchard)
const DUES_REACH_M: float = 30.0
var _room_residents: Dictionary = {}

var named_npcs: Array[Dictionary] = []
var citizens: Array[Dictionary] = []
var households: Array[Dictionary] = []
var nomad_households: Array[Dictionary] = []
var nomad_members: Array[Dictionary] = []
var holds: Dictionary = {}
var workshops: Array[Dictionary] = []
var convoys: Array[Dictionary] = []
var town_porters: Array[Dictionary] = []
var in_transit_stock: Dictionary = {}
var stock_ema_72h: Dictionary = {}
var target_stock: Dictionary = {}
var dynamic_prices: Dictionary = {}
var _slot_bindings: Dictionary = {}
var _seat_claims: Dictionary = {}       # who -> the seat he goes to or sits in (KSeats.take)
var _posts: Dictionary = {}             # who -> the seat his post is on: his for good
var _floors: KFloor = null             # where whoever steps aside finds room (_stand_at)
var _spots: Dictionary = {}             # a bed, a stall or a hold -> the place beside it where whoever comes there stands (_beside)

var ledger: Dictionary = {}
var money: Dictionary = {
	"opening": 14800.0,
	"treasury": 9600.0,
	"citizens": 5200.0,
	"imported": 0.0,
	"exported": 0.0,
	"stolen": 0.0,
	"tills": 0.0,
}

## the money on KMoney accounts (RECONCILE.md section 5 step 4): the treasury, the market's till, a household's purse, a
## band's purse, the player's purse. Every payment is `_pay`; `money`'s treasury, tills and citizens and a household's
## `purse` are mirrors of the balances (`money_mirror_off` is M1's check)
const CURRENCY := "talent"
const TREASURY := "girder:treasury"
const MARKET_TILL := "till:girder_market"
const PLAYER_PURSE := 60.0
const MARKET_DUES := 0.05          # a household pays the market this share of what it takes from the stalls
const TILL_FLOAT := 20.0           # the market keeps this in its till at the day's close, the rest to the treasury
var kmoney: RefCounted = null
var player_inv: RefCounted = null
var _shop := {}
var _purse_of := {}                # account id -> the household (or band) whose `purse` mirrors it

var metrics: Dictionary = {
	"population": 0,
	"town_pop": 0,
	"rural_pop": 0,
	"hamlets_pop": 0,
	"ranches_pop": 0,
	"izani_assimilated_count": 0,
	"households": 0,
	"town_households": 0,
	"rural_households": 0,
	"named_npcs": 0,
	"meals_eaten": 0,
	"two_food_meals": 0,
	"beast_feed_kg": 0.0,
	"spoiled_kg": 0.0,
	"wear_kg": 0.0,
	"produced_kg": 0.0,
	"convoy_deliveries": 0,
	"lift_loads_hauled": 0,
	"porter_deliveries": 0,
	"market_sales": 0,
	"avg_happiness": 83.0,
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
	p_layout: RefCounted,
	p_arch: RefCounted,
	p_interiors: RefCounted,
	p_fauna: RefCounted,
	p_mat_lib: RefCounted,
	start_day: float = 0.0,
	start_hour: float = 9.5,
	immediate_spawns: bool = false
) -> void:
	layout = p_layout
	arch = p_arch
	_build_walk()
	interiors = p_interiors
	fauna_stations = p_fauna
	clock_min = start_day * 1440.0 + start_hour * 60.0

	seats_reg = interiors.get("seats_reg") if (interiors != null and interiors.get("seats_reg") != null) else KSeatsScript.new()
	corpses = KCorpsesScript.new()

	item_catalog = KratorItemCatalog.new()
	item_catalog.default_culture = "beast_riders"
	item_catalog.setup(null, p_mat_lib)

	for g: String in GOODS:
		in_transit_stock[g] = 0.0
		dynamic_prices[g] = float(BASE_PRICES[g])

	_init_holds_and_workshops()
	_init_market_stall_wares()
	_init_rural_convoys_and_porters()
	_populate_named_citizens_and_households()          # (nobody's place is in the way of a caravan or a porter: their routes are there first)
	_host_setup()
	_init_price_baselines()
	_open_money()
	_reset_conservation_ledger()
	_init_room_occupancy_bindings()
	_setup_external_crowd(immediate_spawns)
	sync_room_occupancy_lights(false, true, 1.0)


func toggle_refuge_bell(force: Variant = null) -> bool:
	refuge_bell_active = bool(force) if force is bool else (not refuge_bell_active)
	refuge_bell_changed.emit(refuge_bell_active)
	_update_citizen_poses_for_hour(fposmod(clock_min / 60.0, 24.0), 0.0)
	return refuge_bell_active


# ---------------------------------------------------------------------------
# 1. Physical `CARGO.md` Holds, `_reserve_out_sections` & Market Stalls
# ---------------------------------------------------------------------------
func _init_holds_and_workshops() -> void:
	holds.clear()
	workshops.clear()

	for ha_v: Variant in interiors.get("hold_anchors"):
		var ha: Dictionary = ha_v
		var hid: String = str(ha["id"])
		var hkind: String = str(ha["kind"])
		var hnode: Node3D = ha["node"]
		var cult: String = "izani" if hid.contains("talia_ford") else "beast_riders"
		var c_kind: String = "grain_bin" if hkind in ["tavern", "hamlet"] else "slatted_crate"

		var stocks: Dictionary = {}
		var init_goods: Array = ha["goods"]
		for g_v: Variant in init_goods:
			var g: String = str(g_v)
			if GOODS.has(g):
				stocks[g] = 56.0 if hkind in ["storehouse", "ranch"] else 28.0

		var reserved_out: Array[String] = []
		if hkind in ["workshop", "hamlet", "ranch"]:
			for g_v2: Variant in init_goods:
				var gs: String = str(g_v2)
				if gs in ["roasted_meat", "silk_cloth", "bone_spears", "leather_tack", "fungus_ale", "cordage", "scrap_iron", "cured_hides"]:
					reserved_out.append(gs)

		holds[hid] = {
			"id": hid,
			"kind": hkind,
			"zone": str(ha.get("zone", "town")),
			"c_kind": c_kind,
			"pos": ha["pos"] as Vector3,
			"node": hnode,
			"container": null,
			"culture": cult,
			"stocks": stocks,
			"reserved_out": reserved_out,
			"dirty": true,
		}

	for ws_v: Variant in interiors.get("workstation_slots"):
		var ws2: Dictionary = ws_v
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
			# a scrap-smithy's hands also cut the towers' steel (its salvage), so `scrap_iron` comes in at the same post
			var recs_w: Array = [rec_key]
			if rec_key == "scrap_smith":
				if not res_arr.has("scrap_iron"):
					res_arr.append("scrap_iron")
				recs_w.append("salvager")
			workshops.append({
				"id": str(ws2["id"]),
				"recipe_key": rec_key,
				"recipes": recs_w,
				"pos": wpos,
				"hold_id": best_hid,
			})


static func _map_trade_to_recipe(trade_s: String) -> String:
	if RECIPES.has(trade_s):
		return trade_s
	if trade_s in ["miller", "baker"]:
		return "cook"
	if trade_s == "silk_spinner":
		return "weaver"
	return "bough_farmer"


func _can_deposit_into_hold(hd: Dictionary, good: String, add_kg: float) -> bool:
	if not GOODS.has(good):
		return false
	var stocks: Dictionary = hd["stocks"]
	if KTownStore.room_for(hd, good, _dens) + 1e-6 < add_kg:
		return false
	var res_out: Array = hd["reserved_out"]
	if not res_out.is_empty() and not res_out.has(good) and not stocks.has(good):
		var used_non_out: int = 0
		for k_v: Variant in stocks.keys():
			var ks: String = str(k_v)
			if float(stocks[ks]) > 0.05 and not res_out.has(ks):
				used_non_out += 1
		if used_non_out + res_out.size() >= 4:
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


func _init_market_stall_wares() -> void:
	for st_v: Variant in interiors.get("market_stalls"):
		var st: Dictionary = st_v
		st["stock_kg"] = 20.0
		st["dirty"] = true


## a stall's wares drawn at its stock on its bed (as many full parcels as the kilograms fill)
func _draw_stall(st: Dictionary) -> void:
	st["dirty"] = false
	var hold_nd: Node3D = st.get("hold_node") as Node3D
	if hold_nd == null or not is_instance_valid(hold_nd) or item_catalog == null:
		return
	var old: Variant = st.get("cargo_node")
	if old is Node and is_instance_valid(old):
		(old as Node).queue_free()
	st["cargo_node"] = null
	var kg := float(st.get("stock_kg", 0.0))
	if kg < 0.5:
		return
	var parcel: Node3D = item_catalog.instantiate_cargo(_vis_good(str(st["good"])), kg, "beast_riders", {
		"bed": STALL_BED, "layers": STALL_LAYERS, "packed": true,
	})
	if parcel != null:
		_apply_cargo_lod(parcel, 78.0)
		hold_nd.add_child(parcel)
		st["cargo_node"] = parcel
		if bool(parcel.get_meta("cargo_overflow", false)):
			metrics["cargo_overflow"] = int(metrics["cargo_overflow"]) + 1


# ---------------------------------------------------------------------------
# 2. Exact `2,600` Residents (`600` Central Refuge Town + `2,000` Hamlets/Ranches) & `650` Households
# ---------------------------------------------------------------------------
func _populate_named_citizens_and_households() -> void:
	named_npcs.clear()
	citizens.clear()
	households.clear()

	var all_beds: Array = interiors.get("bed_slots")
	var town_beds: Array[Dictionary] = []
	var rural_beds: Array[Dictionary] = []
	for bd_v: Variant in all_beds:
		var bd: Dictionary = bd_v
		if str(bd.get("zone", "town")) == "rural":
			rural_beds.append(bd)
		else:
			town_beds.append(bd)
	if town_beds.is_empty():
		town_beds.append({"pos": Vector3(-52.0, 35.3, -52.0), "yaw": 0.0, "zone": "town", "tribe": "quetzal", "indoor": true})
	if rural_beds.is_empty():
		rural_beds.append({"pos": Vector3(-345.0, 34.0, 250.0), "yaw": 0.0, "zone": "rural", "tribe": "wingclaw", "indoor": true})
	# the rural beds by the hamlet or ranch they stand in: a resident sleeps where it works (dealt across the whole vale
	# by modulo, a hamlet's farmers slept 1.3 km off, which the snap to bed hid until people walked home)
	var rural_beds_by_site: Dictionary = {}
	for rb: Dictionary in rural_beds:
		var rb_sid := str(rb.get("site_id", ""))
		if rb_sid != "":
			if not rural_beds_by_site.has(rb_sid):
				rural_beds_by_site[rb_sid] = []
			(rural_beds_by_site[rb_sid] as Array).append(rb)

	var rostrum: Vector3 = (layout.get("public_council_auditorium") as Dictionary).get("rostrum_pos", Vector3(0.0, 35.16, -4.5))
	var named_defs: Array[Dictionary] = [
		{"id": "named_scrap_warden", "name": "Frame-Boss K'etsaal-Brakk · Warden of Gördar", "people": "beast_riders", "tier": "npc_girder_scrap_warden", "body": "mpfb_male",
		 "pos": rostrum, "yaw": 0.0, "barter_good": "scrap_iron",
		 "lines": ["Welcome to Gördar—six hundred of us hold the four ancient steel frames and central market inside the palisade!", "Two thousand more farm and herd across our four hamlets and six stock-ranches; when the Refuge Bell rings, these gates shelter the whole vale."]},
		{"id": "named_rigger_captain", "name": "Chief Rigger Vunn-Tł'aa · NW Sky-Roost (+180 m)", "people": "beast_riders", "tier": "girder_ruin_rigger", "body": "mpfb_female",
		 "pos": Vector3(-60.0, 180.25, -36.0), "yaw": 0.0, "barter_good": "cordage",
		 "lines": ["Thirty storeys of rusted Ancient girder, nineteen wild vine-draped floors in the middle, and four cantilevered Sky-Roosts on top!", "Ride any of the four Longcrawler capstan lifts [E] straight from the market court up to Floor 26 or the +180 m flyer decks."]},
		{"id": "named_forge_master", "name": "Master Cold-Smith Arrun · Gördar Scrap-Iron Forge", "people": "beast_riders", "tier": "npc_girder_scrap_warden", "body": "mpfb_male",
		 "pos": Vector3(-118.0, 34.65, -32.0), "yaw": 1.57, "barter_good": "bone_spears",
		 "lines": ["Every chisel, spearhead, and plough-shoe from Mav's Refuge to Talia-Ford starts as cold-chiseled flange steel cut off these four towers.", "Work the twin-bellows hearth [E] beside the anvil if your arm's strong enough!"]},
		{"id": "named_talia_headwoman", "name": "Syndic-Elder Nicté-K'etsaal · Talia-Ford Hamlet", "people": "izani", "tier": "noble", "body": "mpfb_female",
		 "pos": Vector3(368.0, float(layout.call("terrain_h", 368.0, 522.0)), 522.0), "yaw": -0.4, "barter_good": "grain",
		 "lines": ["Down at Talia-Ford our assimilated Izani and Quetzal families farm side by side and toll the southern canal road.", "On market mornings our pack-trains cross the East Ford Bridge straight into Gördar's Tajug plaza."]},
	]

	# Assembly Hall Elders (`8`), Capstan Lift-Masters (`4`), Hamlet Reeves (`4`), Ranch Masters (`6`) & Migratory Moot Envoys (`6`)!
	var c_seats: Array = interiors.get("council_seats")
	for ei: int in range(mini(8, maxi(0, c_seats.size() - 1))):
		var cs_d: Dictionary = c_seats[ei + 1]
		var tk: String = str(cs_d.get("tribe", "quetzal"))
		named_defs.append({
			"id": "named_hall_elder_%d" % ei,
			"name": "Tajug Elder #%d · %s Clan" % [ei + 1, tk.capitalize()],
			"people": "beast_riders",
			"tier": "noble" if ei % 2 == 0 else "girder_ruin_rigger",
			"body": "mpfb_female" if ei % 2 == 1 else "mpfb_male",
			"pos": cs_d["pos"] as Vector3,
			"yaw": float(cs_d["yaw"]),
			"lines": ["Inside the Round Tajug Hall, town riggers, rural ranchers, and migratory band-chiefs settle pasture bounds and market weights."],
		})

	var lifts_arr: Array = layout.get("lifts")
	for li: int in range(lifts_arr.size()):
		var lf: Dictionary = lifts_arr[li]
		var beside := Vector3(lf["x"] + lf["ox"] * 4.5, 0.0, lf["z"] + 3.2)
		beside.y = ground_at.call(beside.x, beside.z)
		named_defs.append({
			"id": "named_lift_master_%d" % li,
			"name": "Capstan-Master #%d · %s" % [li + 1, str(lf["name"])],
			"people": "beast_riders",
			"tier": "girder_ruin_rigger",
			"body": "mpfb_male" if li % 2 == 0 else "mpfb_female",
			"pos": beside,
			"yaw": atan2(0.0, float(lf["ox"])),
			"lines": ["Step onto the capstan cage and press [E] to ride smoothly between the Terrace Court (+34.8 m), Upper Dwellings (F26), and Sky-Roost Deck (+180.2 m)!"],
		})

	for hi: int in range(layout.get("hamlets").size()):
		var hm: Dictionary = (layout.get("hamlets") as Array)[hi]
		var hp: Vector3 = hm["pos"]
		var is_iz_h: bool = bool(hm.get("is_mixed_izani", false))
		named_defs.append({
			"id": "named_hamlet_reeve_%d" % hi,
			"name": "Hamlet Reeve · %s" % str(hm["name"]),
			"people": "izani" if is_iz_h else "beast_riders",
			"tier": "trade",
			"body": "mpfb_female" if hi % 2 == 0 else "mpfb_male",
			"pos": hp + Vector3(3.5, 0.0, -3.5),
			"yaw": 0.4,
			"barter_good": "grain",
			"lines": ["%s counts %d souls; Gördar is our market town and our fortified refuge whenever rival horns sound." % [str(hm["name"]), int(hm["pop"])]],
		})

	for ri: int in range(layout.get("ranches").size()):
		var rn: Dictionary = (layout.get("ranches") as Array)[ri]
		var rp: Vector3 = rn["pos"]
		named_defs.append({
			"id": "named_ranch_master_%d" % ri,
			"name": "Herd-Master · %s" % str(rn["name"]),
			"people": "beast_riders",
			"tier": "lancer" if ri % 2 == 0 else "cataphract",
			"body": "mpfb_male" if ri % 2 == 0 else "mpfb_female",
			"pos": rp + Vector3(0.0, 0.0, -4.0),
			"yaw": 0.0,
			"barter_good": str(rn["good"]),
			"lines": ["One hundred fifty herders work %s—our pack-trains haul %s into Gördar's central market every day." % [str(rn["name"]), str(rn["good"]).replace("_", " ")]],
		})

	var nc_d: Dictionary = layout.get("nomad_campground")
	if not nc_d.is_empty():
		var ep_d: Vector3 = nc_d["envoy_pos"]
		named_defs.append({
			"id": "named_moot_broker",
			"name": "Moot-Broker Tessa · Gördar Nda-Kamp",
			"people": "beast_riders",
			"tier": "noble",
			"body": "mpfb_female",
			"pos": ep_d + Vector3(0.0, 0.0, 4.0),
			"yaw": 0.0,
			"barter_good": "cured_hides",
			"lines": ["Gördar Nda-Kamp is the seasonal moot and grazing commons for all local migratory bands—press [N] to trade or seal a compact!"],
		})
		var pads_a: Array = nc_d.get("pads", [])
		for pi_e: int in range(mini(5, pads_a.size())):
			var pd_e: Dictionary = pads_a[pi_e]
			named_defs.append({
				"id": "named_nomad_envoy_%d" % pi_e,
				"name": "Migratory Band Envoy #%d" % (pi_e + 1),
				"people": "izani" if pi_e == 2 else "beast_riders",
				"tier": "trade",
				"body": "mpfb_male" if pi_e % 2 == 0 else "mpfb_female",
				"pos": (pd_e["pos"] as Vector3) + Vector3(0.0, 0.0, 6.6).rotated(Vector3.UP, pd_e["yaw"]),
				"yaw": float(pd_e["yaw"]),
				"barter_good": "silk_cloth" if pi_e == 0 else "cured_hides",
				"lines": ["Our migratory band camps on Gördar's western commons to trade hides and silk for salvaged tower iron. Press [N] to broker lots!"],
			})

	var m_stalls: Array = interiors.get("market_stalls")
	var fill_i: int = 0
	while named_defs.size() < POOL_NAMED and not m_stalls.is_empty():
		var ms: Dictionary = m_stalls[(fill_i * 5) % m_stalls.size()]
		var sp_m: Vector3 = (ms["pos"] as Vector3) - Vector3(sin(float(ms["yaw"])), 0.0, cos(float(ms["yaw"]))) * 1.25
		named_defs.append({
			"id": "named_market_factor_%02d" % fill_i,
			"name": "Gördar Market Factor #%d" % (fill_i + 1),
			"people": "izani" if fill_i % 4 == 0 else "beast_riders",
			"tier": "girder_ruin_rigger" if fill_i % 2 == 0 else "trade",
			"body": "mpfb_female" if fill_i % 2 == 0 else "mpfb_male",
			"pos": sp_m,
			"yaw": float(ms["yaw"]),
			"barter_good": str(ms["good"]),
			"lines": ["Fresh %s from the hamlets, ranches, and tower forges—priced live on Gördar's 72-hour market ledger!" % str(ms["good"]).replace("_", " ")],
		})
		fill_i += 1

	for nd: Dictionary in named_defs:
		var nid_s: String = str(nd["id"])
		var nppl: String = str(nd["people"])
		var nbody: String = str(nd["body"])
		var nsex: String = KSimNames.sex_from_body(nbody)
		var nrank: String = "noble" if (str(nd["tier"]) == "noble" or nid_s.contains("elder") or nid_s.contains("headwoman") or nid_s.contains("warden") or nid_s.contains("broker")) else "common"
		var kperson: Dictionary = KSimNames.draw_person("girder", nid_s, nppl, nsex, nrank)
		var raw_title: String = str(nd["name"])
		var role_suffix: String = raw_title.get_slice("·", 1).strip_edges() if raw_title.contains("·") else raw_title
		var full_named: String = "%s · %s" % [str(kperson["typed"]), role_suffix]
		var bed_ref: Dictionary = town_beds[named_npcs.size() % town_beds.size()]
		var ntrade: String = "smith" if nid_s.contains("forge") else ("market" if (nid_s.contains("market") or nid_s.contains("broker") or nid_s.contains("envoy")) else ("craft" if nid_s.contains("lift") or nid_s.contains("rigger") else "talk"))
		named_npcs.append({
			"id": nid_s,
			"name": full_named,
			"person_name": str(kperson["typed"]),
			"given_name": str(kperson["given"]),
			"name_gloss": str(kperson["gloss"]),
			"name_culture": str(kperson["culture"]),
			"name_key": str(kperson["key"]),
			"people": nppl,
			"tier": str(nd["tier"]),
			"body": nbody,
			"sex": str(kperson["sex"]),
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
	var standing: KTownStanding = interiors.get("places")
	standing.block_routes(convoys, town_porters, road_h)
	_posts = standing.hold_posts(named_npcs, seats_reg)
	standing.block_beasts(fauna_stations.get("ground_beasts"))
	standing.block_lifts(layout.get("lifts"))
	for pad: Dictionary in layout.get("nomad_campground").get("flyer_berths", []):
		standing.block_camp(pad["pos"], pad["yaw"], pad["hangar_bay_pos"])
	for pad: Dictionary in layout.get("nomad_campground").get("pads", []):          # (register_nomad_band_unit is too late: the bands before it have their places by then)
		standing.block_camp(pad["pos"], pad["yaw"], pad["tether"])

	# Build Exact `650` 4-Kin Households (`150` Town = `600` pop + `500` Rural = `2,000` pop -> `2,600` Total!)
	var ws_all: Array = interiors.get("workstation_slots")
	var town_ws: Array[Dictionary] = []
	var rural_ws: Array[Dictionary] = []
	var rural_ws_by_site: Dictionary = {}
	for w_v: Variant in ws_all:
		var wd: Dictionary = w_v
		if str(wd.get("zone", "town")) == "rural":
			rural_ws.append(wd)
			var ws_sid: String = str(wd.get("site_id", ""))
			if ws_sid != "":
				if not rural_ws_by_site.has(ws_sid):
					rural_ws_by_site[ws_sid] = []
				(rural_ws_by_site[ws_sid] as Array).append(wd)
		else:
			town_ws.append(wd)
	if town_ws.is_empty():
		town_ws.append({"pos": Vector3(-118.0, 34.6, -32.0), "trade": "scrap_smith"})
	if rural_ws.is_empty():
		rural_ws = town_ws

	var hh_size: int = 4
	var n_hh: int = POPULATION_TARGET / hh_size # 650 households (`0..149` town, `150..649` rural)
	var town_hh_cnt: int = 0
	var rural_hh_cnt: int = 0
	for hhi: int in range(n_hh):
		var is_town_hh: bool = (hhi * hh_size) < POP_TOWN_TARGET
		var b_src: Dictionary = town_beds[hhi % town_beds.size()] if is_town_hh else rural_beds[(hhi - 150) % rural_beds.size()]
		if is_town_hh:
			town_hh_cnt += 1
		else:
			rural_hh_cnt += 1
		households.append({
			"id": "gi_hh_%04d" % hhi,
			"zone": "town" if is_town_hh else "rural",
			"tribe": str(b_src.get("tribe", "quetzal")),
			"home_pos": b_src["pos"] as Vector3,
			"members": [],
			"father_rec": {},
			"mother_rec": {},
			"pantry": {
				"grain": 1.6,
				"roasted_meat": 1.1,
				"glow_fungus": 0.8,
				"lamp_oil": 0.4,
			},
			"clothes_cond": 0.88,
			"tools_cond": 0.90,
		})

	var hamlets_arr: Array = layout.get("hamlets")
	var ranches_arr: Array = layout.get("ranches")
	# Build exact cumulative rural site assignment (`290 + 280 + 270 + 260 = 1,100` hamlets + `6 * 150 = 900` ranches = `2,000`!)
	var rural_sites: Array[Dictionary] = []
	for hm_v2: Variant in hamlets_arr:
		var hm2: Dictionary = hm_v2
		rural_sites.append({"kind": "hamlet", "id": str(hm2["id"]), "name": str(hm2["name"]), "pop": int(hm2["pop"]), "pos": hm2["pos"], "tribe": str(hm2["tribe"]), "izani": bool(hm2.get("is_mixed_izani", false))})
	for rn_v2: Variant in ranches_arr:
		var rn2: Dictionary = rn_v2
		rural_sites.append({"kind": "ranch", "id": str(rn2["id"]), "name": str(rn2["name"]), "pop": int(rn2["pop"]), "pos": rn2["pos"], "tribe": str(rn2["tribe"]), "izani": false})

	var town_cnt: int = 0
	var rural_cnt: int = 0
	var hamlet_cnt: int = 0
	var ranch_cnt: int = 0
	var izani_cnt: int = 0

	var site_idx: int = 0
	var site_used: int = 0

	var floors := KFloor.new(get_world_3d(), ground_at, Callable(layout, "water_height_at"))
	for ci: int in range(POPULATION_TARGET):
		var hhi_c: int = ci / hh_size
		var hh_mem_i: int = ci % hh_size
		var hh_d: Dictionary = households[hhi_c]
		(hh_d["members"] as Array).append(ci)
		var is_town: bool = ci < POP_TOWN_TARGET
		var shift: int = 2 if (hhi_c % 12 == 11) else (1 if (hhi_c % 4 == 3) else 0)

		var bed_d: Dictionary
		var work_pos: Vector3                     # (where his work is: `give_work`, below, makes it a way of his own there)
		var social_pos: Vector3
		var refuge_pos := Vector3(cos(float(ci) * 0.41) * (45.0 + float(ci % 90)), 34.6, sin(float(ci) * 0.41) * (45.0 + float(ci % 90)))
		refuge_pos = standing.stand(refuge_pos, floors.room.bind(35.2), KTownStanding.BELL)          # (between the towers, or on their lowest floor, at 35.2)
		var role_s: String = "Ruin Rigger"
		var trade_key: String = "salvage"
		var site_label: String = "Gördar Central Refuge"
		var is_izani: bool = false
		var tribe_s: String = "quetzal"

		if is_town:
			town_cnt += 1
			bed_d = town_beds[ci % town_beds.size()]
			tribe_s = str(bed_d.get("tribe", "quetzal"))
			is_izani = (hhi_c % 8 == 0) # Keep household ethnicity coherent so parents & kin share Izani heritage!
			if ci % 3 == 0 and not m_stalls.is_empty():
				work_pos = m_stalls[ci % m_stalls.size()]["pos"]
				role_s = "Market Trader"
				trade_key = "market"
			else:
				var tws: Dictionary = town_ws[ci % town_ws.size()]
				var tw_raw: String = str(tws.get("trade", "scrap_smith"))
				work_pos = tws["pos"]
				role_s = tw_raw.replace("_", " ").capitalize()
				trade_key = "smith" if tw_raw.contains("smith") else ("salvage" if tw_raw.contains("salvage") else ("farm" if tw_raw.contains("farm") or tw_raw.contains("fungus") else "craft"))
			if ci % 4 == 0 and not c_seats.is_empty():
				social_pos = (c_seats[ci % c_seats.size()] as Dictionary)["pos"]
			else:
				social_pos = Vector3(cos(float(ci) * 0.63) * (24.0 + float(ci % 18)), 34.6, sin(float(ci) * 0.63) * (24.0 + float(ci % 18)))
			social_pos = standing.stand(social_pos, _square_floor)
		else:
			rural_cnt += 1
			while site_idx < rural_sites.size() - 1 and site_used >= int(rural_sites[site_idx]["pop"]):
				site_idx += 1
				site_used = 0
			site_used += 1
			var rsite: Dictionary = rural_sites[site_idx]
			var rsite_id: String = str(rsite["id"])
			site_label = str(rsite["name"])
			tribe_s = str(rsite["tribe"])
			var sp_base: Vector3 = rsite["pos"]
			var site_ws_list: Array = rural_ws_by_site.get(rsite_id, []) as Array
			if str(rsite["kind"]) == "hamlet":
				hamlet_cnt += 1
				is_izani = bool(rsite["izani"]) and (hhi_c % 2 == 0)
				var h_task: int = site_used % 5
				if h_task <= 1:
					# Work actively inside the two fenced crop/orchard terraces (`sp_base.x ± 44.0, sp_base.z - 8.0`)!
					work_pos = sp_base + Vector3(-44.0 if site_used % 2 == 0 else 44.0, 0.0, -8.0)
					role_s = "Terrace Farmer & Orchardist"
					trade_key = "farm"
				elif h_task <= 3 and not site_ws_list.is_empty():
					# Work at the hamlet's craft workshops, smithies, looms & mills!
					var sw_d: Dictionary = site_ws_list[site_used % site_ws_list.size()]
					var sw_tr: String = str(sw_d.get("trade", "weaver"))
					work_pos = sw_d["pos"]
					role_s = "Hamlet " + sw_tr.replace("_", " ").capitalize()
					trade_key = "smith" if sw_tr.contains("smith") else ("farm" if sw_tr.contains("farm") else "craft")
				else:
					# Timber, charcoal & granary hauling in the outer woodyard!
					var out_a: float = float(site_used) * 0.79
					work_pos = sp_base + Vector3(cos(out_a) * 28.0, 0.0, sin(out_a) * 22.0)
					role_s = "Charcoal & Timber Hauler"
					trade_key = "salvage"
			else:
				ranch_cnt += 1
				var kraal_c := sp_base + Vector3(0.0, 0.0, 10.0)
				var barn_f := sp_base + Vector3(0.0, 0.0, -15.5)
				var r_task: int = site_used % 4
				if r_task <= 1:
					# Tend watering & fodder troughs (`kraal_c + (±11, -8)`) from outside the rails: inside is the herd!
					work_pos = kraal_c + Vector3(-11.0 if site_used % 2 == 0 else 11.0, 0.0, -8.0)
					role_s = "Beast-Ranch Herder"
					trade_key = "herd"
				elif r_task == 2:
					# Harness & hide-curing work along the Great Byre / Barn apron!
					work_pos = barn_f + Vector3(float(ci % 5 - 2) * 4.0, 0.0, 3.5)
					role_s = "Byre Saddler & Rancher"
					trade_key = "craft"
				else:
					# Pasture fence & fodder maintenance around the outer kraal rails
					var fa_r: float = float(site_used / 4 % 12) * TAU / 12.0
					work_pos = kraal_c + Vector3(cos(fa_r) * 19.5, 0.0, sin(fa_r) * 14.5)
					role_s = "Kraal Warden & Drover"
					trade_key = "herd"
			var site_beds: Array = rural_beds_by_site.get(rsite_id, [])
			bed_d = (site_beds[(site_used - 1) % site_beds.size()] as Dictionary) if not site_beds.is_empty() else rural_beds[(ci - POP_TOWN_TARGET) % rural_beds.size()]
			if hh_mem_i == 0:
				# the household's pantry is at its first member's home
				hh_d["home_pos"] = bed_d["pos"] as Vector3
			work_pos.y = float(layout.call("terrain_h", work_pos.x, work_pos.z))
			# Every 5th rural resident visits Gördar's central market plaza during market/social hours!
			if ci % 5 == 0 and not m_stalls.is_empty():
				var ms_v: Dictionary = m_stalls[ci / 5 % m_stalls.size()]
				social_pos = standing.stand((ms_v["pos"] as Vector3) + Vector3(sin(ms_v["yaw"]), 0.0, cos(ms_v["yaw"])) * 2.2, _square_floor)
			else:
				social_pos = sp_base + Vector3(lerpf(-10.0, 10.0, MRLayout.hash2_i(ci, 47)), 0.0, lerpf(-9.0, 9.0, MRLayout.hash2_i(ci, 59)))
				social_pos = standing.stand(social_pos, ground_at)

		if is_izani:
			izani_cnt += 1
		var people_s: String = "izani" if is_izani else "beast_riders"
		var cid_str: String = "gi_cit_%04d" % ci
		var sex_want: String = "m" if hh_mem_i == 0 else ("f" if hh_mem_i == 1 else ("m" if ci % 2 == 0 else "f"))
		var kin_d: Dictionary = {}
		if hh_mem_i >= 2:
			kin_d = KSimNames.make_household_kin(hh_d["father_rec"] as Dictionary, hh_d["mother_rec"] as Dictionary)
		var nrec_c: Dictionary = KSimNames.draw_person("girder", cid_str, people_s, sex_want, "common", kin_d)
		if hh_mem_i == 0:
			hh_d["father_rec"] = nrec_c
		elif hh_mem_i == 1:
			hh_d["mother_rec"] = nrec_c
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
			"zone": "town" if is_town else "rural",
			"site_name": site_label,
			"hh_id": hhi_c,
			"people": people_s,
			"is_izani": is_izani,
			"tribe": tribe_s,
			"shift": shift,
			"bed_pos": bed_d["pos"] as Vector3,
			"bed_yaw": float(bed_d["yaw"]),
			"work_pos": work_pos,
			"social_pos": social_pos,
			"refuge_pos": refuge_pos,
			"pos": work_pos,
			"yaw": 0.0,
			"act": "WORK",
			"moving": false,
			"outdoor": true,
			"disposition": 35.0 + float(ci % 24),
			"loyalty": 0.84,
			"needs": {
				"eat": 78.0 + float(ci % 18),
				"drink": 82.0 + float(ci % 15),
				"sleep": 80.0 + float(ci % 16),
				"socialize": 75.0 + float(ci % 20),
				"relax": 77.0 + float(ci % 18),
				"contemplate": 73.0 + float(ci % 22),
				"material": 85.0,
			},
			"happiness": 83.0,
		})
	standing.give_work(citizens, floors)

	metrics["population"] = citizens.size()
	metrics["town_pop"] = town_cnt
	metrics["rural_pop"] = rural_cnt
	metrics["hamlets_pop"] = hamlet_cnt
	metrics["ranches_pop"] = ranch_cnt
	metrics["izani_assimilated_count"] = izani_cnt
	metrics["households"] = households.size()
	metrics["town_households"] = town_hh_cnt
	metrics["rural_households"] = rural_hh_cnt


## the floor where the townspeople meet: the hall's, and the square round it. Nobody stands in the hall's wall or on its porch and steps, where
## everybody goes in and out
func _square_floor(x: float, z: float) -> float:
	var hall: Dictionary = layout.get("assembly_hall")
	var r := Vector2(x - hall["x"], z - hall["z"]).length()
	if r > hall["R"] + 1.7:
		return hall["y"]
	return hall["y"] + 0.56 if r < hall["rw"] - 0.6 else NAN


# ---------------------------------------------------------------------------
# 3. Rural-to-Market Pack Convoys (`6`) & Town/Lift Porters (`16`) — Conserved `in_transit`!
# ---------------------------------------------------------------------------
func _init_rural_convoys_and_porters() -> void:
	convoys.clear()
	town_porters.clear()

	var conv_grp := Node3D.new()
	conv_grp.name = "RuralToMarketPackConvoys"
	add_child(conv_grp)

	var trails_arr: Array = layout.get("ground_trails")
	var convoy_goods: Array[String] = ["grain", "roasted_meat", "cured_hides", "silk_cloth", "scrap_iron", "fungus_ale", "leather_tack", "dried_fish"]
	for ti: int in range(mini(6, trails_arr.size())):
		var tr_d: Dictionary = trails_arr[ti]
		var pts2: Array = layout.call("beasts_way", tr_d)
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
		if total_l < 35.0:
			continue

		var sp_k: String = "br_jungle_mammoth" if ti == 0 else ("br_threehorn_tricorn" if ti == 2 else "br_draught_millipede")
		var tack_a: Array = ["Slot_Tack_TimberHaul"] if ti == 0 else (["Slot_Tack_BatteringProw"] if ti == 2 else ["Slot_Tack_LongcrawlerPanniers"])
		var good_carry: String = convoy_goods[ti % convoy_goods.size()]
		var units: Array[Dictionary] = []

		for bi: int in range(2):
			var frec: Dictionary = fauna_stations.call("spawn_convoy_beast", sp_k, tack_a) if fauna_stations != null else {}
			if frec.is_empty():
				continue
			var broot: Node3D = frec["root"]
			conv_grp.add_child(broot)
			var c_parcel: Node3D = item_catalog.instantiate_cargo(_vis_good(good_carry), 24.0, "beast_riders", {
				"bed": Vector2(0.95, 0.85), "height": 0.55, "packed": true,
			})
			if c_parcel != null:
				_apply_cargo_lod(c_parcel, 135.0)
				c_parcel.position = Vector3(0.0, 2.55 if sp_k == "br_jungle_mammoth" else 1.48, 0.0)
				broot.add_child(c_parcel)
			units.append({"rec": frec, "root": broot})

		var init_carry_kg: float = 12.0
		in_transit_stock[good_carry] = float(in_transit_stock.get(good_carry, 0.0)) + init_carry_kg
		convoys.append({
			"id": "gi_convoy_%d" % ti,
			"poly": poly,
			"cum": cum,
			"len": total_l,
			"head_s": maxf(CONVOY_HEADWAY_M * 3.0, total_l - 75.0 - float(ti) * 28.0),
			"dir": 1.0,
			"gap": CONVOY_HEADWAY_M,
			"ends": Vector2(CONVOY_HEADWAY_M * 2.5 + 4.0, total_l - 4.0),
			"turn": 0.0,
			"good": good_carry,
			"carry_kg": init_carry_kg,
			"units": units,
		})

	# 16 Town & Sky-Roost Porters hauling between the 4 Tower Capstan Lifts and Central Market Ring (`nid = 0`)!
	var lifts_arr: Array = layout.get("lifts")
	var porter_goods: Array[String] = ["scrap_iron", "grain", "roasted_meat", "silk_cloth", "leather_tack", "cordage", "fungus_ale", "bone_spears"]
	for pi_p: int in range(16):
		var lf: Dictionary = lifts_arr[pi_p % lifts_arr.size()]
		var from_nid: int = int(lf.get("nav_top_id" if pi_p % 2 == 0 else "nav_bot_id", 0))
		var path3 := PackedVector3Array()
		var pcum := PackedFloat32Array([0.0])
		var p_plan: Array = []
		var plen: float = 0.0
		if walk != null:
			# on the walk graph: a sky-roost porter rides the lift down with the load (its wait and ride by their time)
			p_plan = _plan(walk.route_ids(from_nid, 0), null, null)
			path3 = p_plan[0]
			pcum = p_plan[1]
			if path3.size() < 2:
				continue
			plen = pcum[pcum.size() - 1]
		else:
			path3 = layout.call("find_nav_path", from_nid, 0)
			if path3.size() < 2:
				continue
			for ki: int in range(1, path3.size()):
				plen += path3[ki].distance_to(path3[ki - 1])
				pcum.append(plen)
		var p_good: String = porter_goods[pi_p % porter_goods.size()]
		var p_id: String = "gi_porter_%02d" % pi_p
		var p_people: String = "izani" if (pi_p % 6 == 0) else "beast_riders"
		var p_nrec: Dictionary = KSimNames.draw_person("girder", p_id, p_people, "m" if pi_p % 2 == 0 else "f", "common")
		town_porters.append({
			"id": p_id,
			"name": "%s · Rigger-Hauler" % str(p_nrec["typed"]),
			"person_name": str(p_nrec["typed"]),
			"name_gloss": str(p_nrec["gloss"]),
			"name_culture": str(p_nrec["culture"]),
			"name_key": str(p_nrec["key"]),
			"people": p_people,
			"path": path3,
			"cum": pcum,
			"plan": p_plan,
			"len": maxf(1.0, plen),
			"s": clampf(plen - 38.0 - float(pi_p) * 14.0, 4.0, maxf(8.0, plen - 6.0)),
			"dir": 1.0 if (pi_p % 2 == 0) else -1.0,
			"good": p_good,
			"zone": "town",
			"pos": path3[0],
			"yaw": 0.0,
		})


# ---------------------------------------------------------------------------
# 4. External-Pool `KratorSimCrowd` (`girder_ruin_rigger` + `npc_girder_scrap_warden`, `0` Box NPCs!)
# ---------------------------------------------------------------------------
func _setup_external_crowd(immediate: bool) -> void:
	crowd = KratorSimCrowd.new()
	crowd.name = "GirderSimCrowd"
	crowd.mode = "skywatch"
	crowd.external_sim_driven = true
	crowd.cloth_hero_dist = 6.5
	crowd.mid_mesh_dist = 20.0
	crowd.far_mesh_dist = 24.0
	crowd.far_share_dist = 36.0
	crowd.near_ik_max = 4
	crowd.cull_dist = 84.0
	crowd.loads_from = item_catalog
	if "spawn_batch_per_frame" in crowd:
		crowd.set("spawn_batch_per_frame", 1)

	var specs: Array[Dictionary] = []
	var dummy_wp := {"pos": Vector3(0.0, 34.6, 22.0), "dwell": 8.0, "snap_ground": false}

	for ni: int in range(mini(named_npcs.size(), POOL_NAMED)):
		var nd: Dictionary = named_npcs[ni]
		specs.append({
			"id": str(nd["id"]),
			"talk_name": str(nd["name"]),
			"people": str(nd["people"]),
			"tier": str(nd["tier"]),
			"body": str(nd["body"]),
			"seed": 5100 + ni * 59,
			"priority": (ni < 6) if (DisplayServer.get_name() == "headless" and not immediate) else true,
			"talk_lines": nd["lines"],
			"schedules": {"day": [dummy_wp]},
		})

	var gi_tiers: Array[String] = [
		"girder_ruin_rigger", "npc_girder_scrap_warden", "girder_ruin_rigger",
		"peasant", "trade", "amazon", "lancer", "stalker",
	]
	var iz_tiers: Array[String] = ["peasant", "trade", "noble"]
	for pi: int in range(POOL_CITIZENS):
		var is_iz_slot: bool = pi >= POOL_CITIZENS - 5
		specs.append({
			"id": "gi_pool_%02d" % pi,
			"people": "izani" if is_iz_slot else "beast_riders",
			"tier": iz_tiers[pi % iz_tiers.size()] if is_iz_slot else gi_tiers[pi % gi_tiers.size()],
			"body": "mpfb_female" if (pi % 2 == 0) else "mpfb_male",
			"seed": 9200 + pi * 73,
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
	if arch == null or (arch.get("room_lights") as Dictionary).is_empty():
		return
	var rl_dict: Dictionary = arch.get("room_lights")
	var home_rids: Array[String] = []
	for rid_v: Variant in rl_dict.keys():
		var rid: String = str(rid_v)
		var rkind: String = str((rl_dict[rid] as Dictionary).get("kind", "home"))
		if rkind == "home":
			home_rids.append(rid)
			_room_residents[rid] = []
	if not home_rids.is_empty():
		var town_hhs: Array[Dictionary] = []
		for hh: Dictionary in households:
			if str(hh.get("zone", "")) == "town":
				town_hhs.append(hh)
		if not town_hhs.is_empty():
			for ri: int in range(home_rids.size()):
				if ri % 9 == 8:
					continue
				var rid_h: String = home_rids[ri]
				var hh_b: Dictionary = town_hhs[ri % town_hhs.size()]
				hh_b["room_id"] = rid_h
				for m_v: Variant in (hh_b["members"] as Array):
					(_room_residents[rid_h] as Array).append(int(m_v))


func sync_room_occupancy_lights(lighting_off: bool = false, snap: bool = false, dt: float = 0.25) -> void:
	if arch == null or (arch.get("room_lights") as Dictionary).is_empty():
		return
	var rl_dict: Dictionary = arch.get("room_lights")
	var hr: float = fposmod(clock_min / 60.0, 24.0)
	var states: Dictionary = {}
	for rid_v: Variant in rl_dict.keys():
		var rid: String = str(rid_v)
		var rkind: String = str((rl_dict[rid] as Dictionary).get("kind", "home"))
		var lit_val: float = 0.0
		if rkind == "home":
			var res_list: Array = _room_residents.get(rid, []) as Array
			var awake_home: int = 0
			for ci_v: Variant in res_list:
				var c: Dictionary = citizens[int(ci_v)]
				if str(c["act"]) == "SLEEP" or bool(c.get("away", false)):
					continue
				var sh: int = int(c["shift"])
				var at_home_hr: bool = refuge_bell_active or (hr >= 17.3 and hr < 24.0) or (hr >= 4.8 and hr < 7.6) or (sh == 2 and (hr >= 7.8 and hr < 9.2 or hr >= 16.0 and hr < 19.8))
				if at_home_hr:
					awake_home += 1
			lit_val = 1.0 if awake_home > 0 else 0.0
		elif rkind == "shrine":
			lit_val = 0.65
		else:
			lit_val = 0.85 if (hr >= 6.0 and hr < 21.5) else 0.0
		states[rid] = lit_val
	var res_counts: Dictionary = arch.call("apply_room_occupancy_lights", states, lighting_off, snap, dt)
	metrics["lit_rooms"] = int(res_counts.get("lit_rooms", 0))
	metrics["sleeping_dark_rooms"] = int(res_counts.get("dark_rooms", 0))


# ---------------------------------------------------------------------------
# 5. Double-Entry Conservation Ledger (`0.000000` Residual!) & 72h EMA Pricing
# ---------------------------------------------------------------------------
func _total_world_stock(good: String) -> float:
	var sum_kg: float = float(in_transit_stock.get(good, 0.0))
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		sum_kg += float((hd["stocks"] as Dictionary).get(good, 0.0))
	for st_v: Variant in interiors.get("market_stalls"):
		var st: Dictionary = st_v
		if str(st["good"]) == good:
			sum_kg += float(st.get("stock_kg", 0.0))
	for hh: Dictionary in households:
		sum_kg += float((hh["pantry"] as Dictionary).get(good, 0.0))
	for nhh: Dictionary in nomad_households:
		sum_kg += float((nhh["pantry"] as Dictionary).get(good, 0.0))
	for shh: Dictionary in solo_households:
		sum_kg += float((shh["pantry"] as Dictionary).get(good, 0.0))
	for p: Dictionary in host_people():
		sum_kg += float((p.get("bag", {}) as Dictionary).get(good, 0.0)) + float((p.get("pack", {}) as Dictionary).get(good, 0.0))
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
		var base_p: float = float(BASE_PRICES.get(g, 1.0))
		var tgt: float = maxf(20.0, float(target_stock.get(g, 100.0)))
		var cur_ema: float = maxf(10.0, float(stock_ema_72h.get(g, tgt)))
		var scarcity: float = clampf(pow(tgt / cur_ema, 0.55), 0.70, 1.65)
		dynamic_prices[g] = snappedf(base_p * scarcity * news_bias, 0.01)


func get_unit_price(good: String) -> float:
	if dynamic_prices.has(good):
		return float(dynamic_prices[good])
	return float(BASE_PRICES.get(good, 1.0))


func _reset_conservation_ledger() -> void:
	ledger.clear()
	for g: String in GOODS:
		ledger[g] = {
			"opening": _total_world_stock(g),
			"produced": 0.0,
			"imported": 0.0,
			"exported": 0.0,
			"consumed": 0.0,
			"spoiled": 0.0,
			"stolen": 0.0,
		}
	money["opening"] = float(money["treasury"]) + float(money["citizens"]) + float(money["tills"])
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

	var m_closing: float = float(money["treasury"]) + float(money["citizens"]) + float(money.get("tills", 0.0))
	var m_expected: float = float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"])
	var m_res: float = absf(m_expected - m_closing)
	max_res = maxf(max_res, m_res)
	metrics["ledger_max_res"] = max_res
	return {
		"max_residual": max_res,
		"money_residual": m_res,
		"treasury": money["treasury"],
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
		"id": "gi_nomad_hh_%02d" % slot_idx,
		"slot_idx": slot_idx,
		"band_name": str(band_info.get("name", "Migratory Band")),
		"archetype": str(band_info.get("archetype", "rooted")),
		"berth_kind": str(band_info.get("berth_kind", "moot_ground")),
		"home_hub": str(band_info.get("home_hub", "girder_freeport")),
		"pitched": false,
		"home_pos": camp_pos,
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
		"Sky-Roost Wing-Handler" if str(band_info.get("berth_kind", "")) == "canopy_flyer" else "Herd-Handler",
		"Market Factor & Trader",
		"Vale Outrider",
	]
	var right_v := Vector3(cos(camp_yaw), 0.0, -sin(camp_yaw))
	var fwd_v := Vector3(sin(camp_yaw), 0.0, cos(camp_yaw))
	var father_nm: Dictionary = {}
	var mother_nm: Dictionary = {}
	var standing: KTownStanding = interiors.get("places")
	standing.block_camp(camp_pos, camp_yaw, mount_pos)
	var floors := KFloor.new(get_world_3d(), ground_at, Callable(layout, "water_height_at"))          # (it knows the tents that stand by now)

	for mi: int in range(4):
		var m_idx: int = nomad_members.size()
		(nhh["members"] as Array).append(m_idx)
		var mem_id: String = "gi_nomad_mem_%02d_%d" % [slot_idx, mi]
		var sex_nm: String = "m" if mi == 0 else ("f" if mi == 1 else ("m" if (slot_idx + mi) % 2 == 0 else "f"))
		var kin_nm: Dictionary = KSimNames.make_household_kin(father_nm, mother_nm) if mi >= 2 else {}
		var nrec_nm: Dictionary = KSimNames.draw_person("girder", mem_id, cult_p, sex_nm, "noble" if mi == 0 else "common", kin_nm)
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
			duty_p = camp_pos + fwd_v * 4.0 + right_v * 2.2
			ntrade_k = "salvage"
		var way := standing.pace(duty_p, floors, KTownStanding.DAY | KTownStanding.BELL)          # (the bell does not call the bands)
		nomad_members.append({
			"id": mem_id,
			"is_nomad": true,
			"nomad_idx": m_idx,
			"nhh_idx": hh_idx,
			"slot_idx": slot_idx,
			"member_role_idx": mi,
			"name": "%s · %s (%s)" % [str(nrec_nm["typed"]), role_titles[mi], str(band_info.get("name", "Migratory Band"))],
			"person_name": str(nrec_nm["typed"]),
			"given_name": str(nrec_nm["given"]),
			"name_gloss": str(nrec_nm["gloss"]),
			"name_culture": str(nrec_nm["culture"]),
			"name_key": str(nrec_nm["key"]),
			"sex": str(nrec_nm["sex"]),
			"role": role_titles[mi],
			"trade_key": ntrade_k,
			"band_name": str(band_info.get("name", "Migratory Band")),
			"archetype": str(band_info.get("archetype", "rooted")),
			"berth_kind": str(band_info.get("berth_kind", "moot_ground")),
			"home_hub": str(band_info.get("home_hub", "girder_freeport")),
			"people": people_s,
			"present": false,
			"shift": 0,
			"bed_pos": camp_pos + bed_off,
			"bed_yaw": camp_yaw,
			"work_pos": way[0],
			"work_pos_b": way[1],
			"social_pos": standing.stand(camp_pos + fwd_v * 3.0 + right_v * (float(mi - 1.5) * 1.35), floors.room.bind(camp_pos.y), KTownStanding.MEET | KTownStanding.BELL),
			"override_pos": null,
			"override_act": "",
			"pos": way[0],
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
	if needs_m != null:
		for m_v: Variant in (nhh["members"] as Array):
			_host_person(nomad_members[int(m_v)], "nomad", nhh, 300000 + int(m_v))
	set_nomad_band_pitched(slot_idx, is_pitched, band_info)
	return nhh


func set_nomad_band_pitched(
	slot_idx: int,
	is_pitched: bool,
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
		var pack_rations := {"grain": 1.1, "roasted_meat": 0.85, "dried_fish": 0.75, "lamp_oil": 0.25}
		for pg_k: String in pack_rations.keys():
			if ledger.has(pg_k):
				var kg_in: float = float(pack_rations[pg_k])
				pantry[pg_k] = float(pantry.get(pg_k, 0.0)) + kg_in
				(ledger[pg_k] as Dictionary)["imported"] = float((ledger[pg_k] as Dictionary)["imported"]) + kg_in
	elif (not is_pitched) and was_pitched:
		for pg_k2: Variant in pantry.keys():
			var gs: String = str(pg_k2)
			var rem_kg: float = float(pantry[gs])
			if rem_kg > 0.0 and ledger.has(gs):
				(ledger[gs] as Dictionary)["exported"] = float((ledger[gs] as Dictionary)["exported"]) + rem_kg
			pantry[gs] = 0.0

	nhh["pitched"] = is_pitched
	var cult_p: String = str(band_info.get("naming_culture", band_info.get("culture_pack", "beast_riders"))) if not band_info.is_empty() else "beast_riders"
	var people_s: String = "izani" if cult_p == "izani" else ("geomancers" if cult_p in ["geomancers", "yuni"] else "beast_riders")
	var role_titles: Array[String] = [
		str(band_info.get("envoy_title", "Band Chieftain")) if not band_info.is_empty() else "Band Chieftain",
		"Sky-Roost Wing-Handler" if str(nhh.get("berth_kind", "")) == "canopy_flyer" else "Herd-Handler",
		"Market Factor & Trader",
		"Vale Outrider",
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
				var rot_rec: Dictionary = KSimNames.draw_person("girder", rot_id, cult_p, str(nm.get("sex", "m")), "noble" if mi == 0 else "common", rot_kin)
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
	if needs_m != null:
		for m_v2: Variant in (nhh["members"] as Array):
			var nm2: Dictionary = nomad_members[int(m_v2)]
			_leave(nm2)
			if is_pitched:
				_snap_one(nm2)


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
# 6. Stepping the Simulation (`KGamePace` One-Pace `TOWN_WALK_MPS` at `1x`)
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

	# 1. The works make, each only while a hand is at its post (KTownWork: arrived and at WORK)
	var present := {}
	var hands_at := {}
	for p_c: Dictionary in host_people():
		if str(p_c["act"]) == "WORK" and str(p_c["phase"]) == "do" and str(p_c["place"]) != "":
			present[str(p_c["place"])] = int(present.get(str(p_c["place"]), 0)) + 1
			if bool(p_c.get("moving", false)):
				continue
			if not hands_at.has(str(p_c["place"])):
				hands_at[str(p_c["place"])] = []
			(hands_at[str(p_c["place"])] as Array).append(p_c["pos"] as Vector3)
	for ws: Dictionary in workshops:
		var share: float = KTownWork.crew_share(float(present.get(str(ws["id"]), 0)), 1.0)
		if share <= 0.0:
			continue
		var hd: Dictionary = holds[str(ws["hold_id"])]
		for hp: Vector3 in (hands_at.get(str(ws["id"]), []) as Array):
			if hp.distance_to(hd["pos"] as Vector3) <= DUES_REACH_M:
				_pay_dues(hd)
				break
		for rkey_v: Variant in (ws.get("recipes", [ws["recipe_key"]]) as Array):
			_produce(ws, hd, RECIPES[str(rkey_v)], float((RECIPES[str(rkey_v)] as Dictionary)["rate_hr"]) * eff_mult * dt_hr * share)

	# 2. Rural-to-Market Pack Convoys (`in_transit_stock` conserved!); the porters are people (_step_people)
	_step_convoys_sim(dt_m)

	# 4. Hourly Spoilage, Beast `0.667` Feed, Tool Wear, 72h EMA Prices & Citizen Happiness Rollup
	_hourly_acc_min += dt_m
	if _hourly_acc_min >= 60.0:
		var hrs_elapsed: float = floorf(_hourly_acc_min / 60.0)
		_hourly_acc_min -= hrs_elapsed * 60.0
		_step_hourly_audits(hrs_elapsed)

	_daily_acc_min += dt_m
	if _daily_acc_min >= 1440.0:
		_daily_acc_min -= 1440.0
		for cg: String in CLOTHES_GOODS:
			_owe(cg, 1.05, "wear", 2.1)
		_owe("fungus_ale", 2.0, "ale", 4.0)
		# the day's close: the market's till past its float to the treasury (Girder pays no town wages)
		KTownMoney.day_close(kmoney, [MARKET_TILL], TREASURY, [], {"float": TILL_FLOAT}, _pay)
		if corpses != null:
			corpses.call("tick", clock_min)

	_step_people(dt_m)
	off_bed_sleepers()


## one slice of a recipe at its works: as much as its inputs on hand and its hold's room allow
func _produce(ws: Dictionary, hd: Dictionary, rec: Dictionary, rate: float) -> void:
	var stocks: Dictionary = hd["stocks"]
	var in_d: Dictionary = rec["in"]
	var out_d: Dictionary = rec["out"]
	for ig: Variant in in_d:
		if float(stocks.get(ig, 0.0)) < float(in_d[ig]) * rate:
			return
	for og: Variant in out_d:
		if not _can_deposit_into_hold(hd, str(og), float(out_d[og]) * rate):
			return
	for ig2: Variant in in_d:
		var used_kg: float = KTownStore.take(hd, str(ig2), float(in_d[ig2]) * rate)
		(ledger[ig2] as Dictionary)["consumed"] = float((ledger[ig2] as Dictionary)["consumed"]) + used_kg
	for og2: Variant in out_d:
		var made_kg: float = KTownStore.put(hd, str(og2), float(out_d[og2]) * rate, _dens)
		(ledger[og2] as Dictionary)["produced"] = float((ledger[og2] as Dictionary)["produced"]) + made_kg
		metrics["produced_kg"] = float(metrics["produced_kg"]) + made_kg
		ws["made_kg"] = float(ws.get("made_kg", 0.0)) + made_kg
	hd["dirty"] = true


func _step_hourly_audits(hrs: float) -> void:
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

	_owe("grain", 0.90 * BEAST_LOW_G_FEED * hrs, "beast_feed", 0.90 * BEAST_LOW_G_FEED * 48.0)
	_owe("roasted_meat", 0.45 * BEAST_LOW_G_FEED * hrs, "beast_feed", 0.45 * BEAST_LOW_G_FEED * 48.0)
	for tg: String in TOOL_GOODS:
		_owe(tg, 0.14 * hrs, "wear", 0.14 * 48.0)

	var alpha: float = clampf(hrs / 72.0, 0.01, 0.25)
	for g: String in GOODS:
		var cur_tot: float = _total_world_stock(g)
		stock_ema_72h[g] = lerpf(float(stock_ema_72h.get(g, cur_tot)), cur_tot, alpha)
	_recompute_dynamic_prices()

	_plan_book()
	var sum_hap: float = 0.0
	var sum_eff: float = 0.0
	var sampled: int = 0
	for ci: int in range(0, citizens.size(), 4):
		var c: Dictionary = citizens[ci]
		if bool(c.get("away", false)):
			continue
		var hap: float = needs_m.happiness(c, clock_min)
		c["happiness"] = hap
		sum_hap += hap
		sum_eff += needs_m.efficiency(c, clock_min)
		sampled += 1

	if sampled > 0:
		var avg_h: float = sum_hap / float(sampled)
		metrics["avg_happiness"] = snappedf(avg_h, 0.1)
		metrics["worker_efficiency"] = snappedf(sum_eff / float(sampled), 0.01)


## owe an upkeep, at most cap_kg (two days' worth: a good the town lacks does not pile a debt it then eats at once)
func _owe(good: String, kg: float, tag: String, cap_kg: float) -> void:
	var cur: Array = _dues.get(good, [0.0, tag])
	cur[0] = minf(float(cur[0]) + kg, cap_kg)
	_dues[good] = cur


## pay what the town owes out of one worked hold
func _pay_dues(hd: Dictionary) -> void:
	if _dues.is_empty():
		return
	var st: Dictionary = hd["stocks"]
	for g_v: Variant in _dues.keys():
		var due: Array = _dues[g_v]
		var g: String = str(g_v)
		var cur: float = float(st.get(g, 0.0))
		if float(due[0]) <= 1e-4 or cur <= 2.0:
			continue
		var take: float = KTownStore.take(hd, g, minf(float(due[0]), cur - 1.5))
		due[0] = float(due[0]) - take
		(ledger[g] as Dictionary)["consumed"] = float((ledger[g] as Dictionary)["consumed"]) + take
		if str(due[1]) == "beast_feed":
			metrics["beast_feed_kg"] = float(metrics["beast_feed_kg"]) + take
		elif str(due[1]) == "wear":
			metrics["wear_kg"] = float(metrics["wear_kg"]) + take
		hd["dirty"] = true


func _consume_world_hold_good(good: String, want_kg: float, tag: String) -> void:
	var rem: float = want_kg
	for hid_k: Variant in holds.keys():
		if rem <= 1e-4:
			break
		var hd: Dictionary = holds[hid_k]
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
		if KTownCaravan.walk(cv, CONVOY_M_SIM_MIN, dt_m):
			_exchange_convoy_cargo(cv)
		var s: float = cv["head_s"]

		var units: Array = cv["units"]
		var prev_p := Vector2(1e9, 1e9)
		for ui: int in range(units.size()):
			var us: float = clampf(s - float(ui) * CONVOY_HEADWAY_M, 0.0, total_l)
			var pose: Dictionary = KTownCaravan.at(cv, us)
			var p2: Vector2 = pose["pos"]
			if ui > 0:
				min_sep = minf(min_sep, p2.distance_to(prev_p))
			prev_p = p2
	if min_sep < 900.0:
		metrics["min_veh_sep"] = min_sep


## at a trail's end: the load set down in the nearest hold with room for it (within CONVOY_SET_DOWN_M of the lead beast,
## else it stays aboard); an empty train loads again from the country (imported), as much as its panniers hold
const CONVOY_SET_DOWN_M := 60.0
const CONVOY_LOAD_KG := 12.0


func _exchange_convoy_cargo(cv: Dictionary) -> void:
	var good: String = str(cv["good"])
	var carry_now: float = float(cv.get("carry_kg", 0.0))
	if carry_now > 0.01:
		var head: Vector2 = KTownCaravan.at(cv, float(cv["head_s"]))["pos"]
		var best: Dictionary = {}
		var bd := CONVOY_SET_DOWN_M
		for hid_k: Variant in holds.keys():
			var hd: Dictionary = holds[hid_k]
			var hp: Vector3 = hd["pos"]
			var d := Vector2(hp.x, hp.z).distance_to(head)
			if d < bd and _can_deposit_into_hold(hd, good, carry_now):
				bd = d
				best = hd
		if not best.is_empty():
			var q := KTownStore.put(best, good, carry_now, _dens)
			in_transit_stock[good] = maxf(0.0, float(in_transit_stock.get(good, 0.0)) - q)
			cv["carry_kg"] = carry_now - q
			best["dirty"] = true
			metrics["convoy_deliveries"] = int(metrics["convoy_deliveries"]) + 1
	if float(cv.get("carry_kg", 0.0)) < 0.01:
		var new_load: float = minf(CONVOY_LOAD_KG, float(cv.get("cap_kg", CONVOY_LOAD_KG)))
		cv["carry_kg"] = new_load
		in_transit_stock[good] = float(in_transit_stock.get(good, 0.0)) + new_load
		(ledger[good] as Dictionary)["imported"] = float((ledger[good] as Dictionary)["imported"]) + new_load


# ---------------------------------------------------------------------------
# 7. The town as a host on krator/sim/town (RECONCILE.md step 7b)
# ---------------------------------------------------------------------------
## Girder keeps its places, people and stores as Dictionaries and hands them to the shared rules:
## - stores: a hold is a KTownStore store bounded by the containers drawn for it (`bays` of its kind's piece, by
##   cargo_amounts.json); a stall holds what its bed of parcels holds (the catalog's cargo_bed_kg), drawn at its stock;
## - places: one bed a sleeper (KTownPlaces' beds by home; one dealt none lives away), and the town-wide standing grid
##   (no two people standing within 0.7 m: KTownPlaces' stands);
## - needs: KTownNeeds' pressure meters (`nd`, 0 met .. 100), filled by the acts and met by meals;
## - the choice of task: KTownTask's chain, every everyday act for KGamePace.ACT_MIN's minutes;
## - work: a works makes only while a hand is at its post (KTownWork.hands_present's rule: arrived, at WORK);
## - meals: each person eats a portion from its household's pantry at home, or the packed one it took from it; a
##   pantry is stocked by one of the household carrying the goods home from a stall or a hold (an errand);
## - carriers: the porters claim the stalls' wants on KTownCarry's order book and carry them from the holds in their
##   strength (KTownCarry.porter), riding the capstan lifts with their loads; the pack convoys carry what their beasts'
##   drawn panniers hold.
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")

## the containers a hold's kind lays at least, and at most; a hold lays enough that it opens no more than half full
const HOLD_BAYS_MIN := {"storehouse": 4, "ranch": 4}
const HOLD_BAYS_DEFAULT := 2
const HOLD_BAYS_MAX := 12
const HOLD_OPEN_SHARE := 0.5
const HOLD_RESERVE_KG := 2.0       # what a hold keeps back of a good from a porter's or a buyer's take
## a stall's bed of parcels (drawn at its stock) and the share of it the porters keep it to
const STALL_BED := Vector2(1.15, 0.65)
const STALL_LAYERS := 2
const STALL_FILL := 0.8
## a meal: a third of a day's food, of two foods where the pantry has two
const MEAL_KG := HUMAN_DAILY_FOOD_KG / 3.0
## a household shops when its pantry holds under PANTRY_LOW_DAYS of food (or no lamp oil), for PANTRY_BUY_DAYS
const PANTRY_LOW_DAYS := 1.2
const PANTRY_BUY_DAYS := 3.0
const SHOP_HOURS := [6.5, 19.0]
const SHOPPER_STALE_MIN := 240.0
## the water skin filled at home: sips
const SKIN_SIPS := 2
## the pressure meters (KTownNeeds: points a game hour); a meal and a drink are events. A person eats at EAT_AT
const NEEDS_CFG := {
	"list": ["eat", "drink", "sleep", "company", "rest"],
	"rate": {"eat": 6.0, "drink": 4.5, "sleep": 3.0, "company": 2.0, "rest": 1.5},
	"fill": {"SLEEP": {"sleep": 14.0, "rest": 6.0}, "SOCIALIZE": {"company": 14.0, "rest": 3.0}, "REST": {"rest": 12.0},
		"RELAX": {"rest": 10.0, "company": 2.0}},
	"work": {"eat": 1.5, "drink": 1.5, "sleep": 0.6, "rest": 1.0},
	"weight": {"eat": 1.5, "drink": 1.2, "sleep": 1.3, "company": 1.0, "rest": 0.8},
	"meal": {"full": {"eat": 60.0, "drink": 35.0}, "single": {"eat": 40.0, "drink": 30.0}, "drink": {"drink": 60.0}},
	"init": {"eat": [5.0, 30.0], "drink": [5.0, 25.0], "sleep": [5.0, 25.0], "company": [5.0, 40.0], "rest": [5.0, 30.0]},
}
const EAT_AT := 45.0
## the walks a person makes by choice: company no further than SOCIAL_MAX_M on the walk from its work, an errand to
## a source no further than ERRAND_MAX_M from home (by the routes: a hop of 50 m across the towers can be a kilometre)
const SOCIAL_MAX_M := 350.0
const ERRAND_MAX_M := 600.0
const DRINK_AT := 55.0
const PERSON_ORDER := ["override", "refuge", "unload", "night", "drink", "eat", "errand", "work", "social", "rest"]
const PORTER_ORDER := ["unload", "night", "drink", "eat", "errand", "haul", "rest"]

var places = null                      # KTownPlaces: the beds and the standing grid
var needs_m = null                     # KTownNeeds: the pressure meters
var book: Dictionary = {}              # KTownCarry: the stalls' wants the porters work
var solo_households: Array[Dictionary] = []   # a named NPC's or a porter's own larder at its bed
var _dens: Dictionary = {}
var _chain: Dictionary = {}
var _porter_chain: Dictionary = {}
var _ws_by_id: Dictionary = {}
var _bed_site: Dictionary = {}


func _density(g: String) -> float:
	return float(_dens.get(g, 500.0))


## everyone the town steps: the citizens, the named, the porters and the band members present
func host_people() -> Array:
	var out: Array = []
	out.append_array(citizens)
	out.append_array(named_npcs)
	out.append_array(town_porters)
	for nm: Dictionary in nomad_members:
		if bool(nm.get("present", false)):
			out.append(nm)
	return out


func _host_setup() -> void:
	needs_m = KTownNeeds.new(NEEDS_CFG)
	book = KTownCarry.book()
	for g: String in GOODS:
		var d: float = item_catalog.good_density(_vis_good(g)) if item_catalog != null else 0.0
		_dens[g] = d if d > 0.0 else 500.0
	_host_stores()
	_host_people_records()
	_host_beds()
	_snap_people()


## the holds' containers and the stalls' beds (step 3)
func _host_stores() -> void:
	var over := 0
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		hd["stock"] = hd["stocks"]
		var rule: Array = KTownStore.piece_rule("container_" + str(hd["c_kind"]))
		var unit_kg: float = float(rule[0]) if not rule.is_empty() else 380.0
		var unit_m3: float = float(rule[1]) if not rule.is_empty() else 0.36
		var open_m3: float = KTownStore.held({"stock": hd["stocks"]}, _dens).y
		var open_kg: float = KTownStore.held({"stock": hd["stocks"]}, _dens).x
		var need := maxi(int(ceil(open_m3 / HOLD_OPEN_SHARE / unit_m3)), int(ceil(open_kg / HOLD_OPEN_SHARE / unit_kg)))
		var bays := clampi(maxi(need, int(HOLD_BAYS_MIN.get(str(hd["kind"]), HOLD_BAYS_DEFAULT))), 1, HOLD_BAYS_MAX)
		hd["bays"] = bays
		hd["cap_kg"] = unit_kg * float(bays)
		hd["cap_m3"] = unit_m3 * float(bays)
		hd["dirty"] = true
		if KTownStore.held(hd, _dens).y > float(hd["cap_m3"]) + 1e-6:
			over += 1
	metrics["holds_over_at_open"] = over
	# a pack train holds what its beasts' panniers hold (the parcel bed each beast is drawn with)
	for cv: Dictionary in convoys:
		var per := 24.0
		if item_catalog != null:
			per = item_catalog.cargo_bed_kg(_vis_good(str(cv["good"])), Vector2(0.95, 0.85), 1, 0.55)
		cv["cap_kg"] = per * float((cv["units"] as Array).size())
	for st: Dictionary in _stalls_all():
		var cap := 0.0
		if item_catalog != null:
			cap = item_catalog.cargo_bed_kg(_vis_good(str(st["good"])), STALL_BED, STALL_LAYERS)
		st["cap_kg"] = cap
		st["stock_kg"] = minf(float(st.get("stock_kg", 0.0)), cap)
		st["dirty"] = true


func _stalls_all() -> Array:
	return interiors.get("market_stalls") if interiors != null else []


## each person's host fields: its household, its bag and pack, its meters, its post
func _host_people_records() -> void:
	_ws_by_id.clear()
	for ws: Dictionary in workshops:
		_ws_by_id[str(ws["id"])] = ws
		ws["posts"] = 0
	for c: Dictionary in citizens:
		_host_person(c, "cit", households[int(c["hh_id"])], int(c["idx"]))
	for i: int in range(named_npcs.size()):
		var nd: Dictionary = named_npcs[i]
		nd["work_pos"] = nd["duty_pos"]
		nd["social_pos"] = nd["duty_pos"]
		_host_person(nd, "named", _solo_household(nd), 100000 + i)
	for j: int in range(town_porters.size()):
		var pt: Dictionary = town_porters[j]
		var p0: Vector3 = pt["pos"]
		pt["work_pos"] = p0
		pt["social_pos"] = p0
		pt["bed_pos"] = p0
		pt["bed_yaw"] = 0.0
		pt["carrier"] = KTownCarry.porter(str(pt["id"]))
		_host_person(pt, "porter", _solo_household(pt), 200000 + j)
		pt["carrier"]["load"] = pt["bag"]
	for k: int in range(nomad_members.size()):
		var nm: Dictionary = nomad_members[k]
		_host_person(nm, "nomad", nomad_households[int(nm["nhh_idx"])], 300000 + k)


func _solo_household(p: Dictionary) -> Dictionary:
	var hh := {"id": "gi_solo_%s" % str(p["id"]), "zone": "town", "members": [], "solo": true, "home_pos": p.get("bed_pos", p["pos"]),
		"pantry": {"grain": 0.6, "roasted_meat": 0.45, "glow_fungus": 0.3, "lamp_oil": 0.1}, "clothes_cond": 0.9, "tools_cond": 0.9}
	solo_households.append(hh)
	return hh


func _host_person(c: Dictionary, kind: String, hh: Dictionary, seed: int) -> void:
	c["kind"] = kind
	c["hh"] = hh
	c["seed"] = seed
	c["bag"] = {}
	c["pack"] = {}
	c["skin"] = SKIN_SIPS
	c["task"] = {}
	c["phase"] = "do"
	c["place"] = ""
	c["t1"] = 0.0
	c["t_end"] = 0.0
	c["leg_b"] = false
	c["meals"] = 0
	c["drinks"] = 0
	c["want"] = {}
	c["stand"] = null
	c["needs"] = {}
	needs_m.init_person(c, seed)
	c["happiness"] = needs_m.happiness(c)
	# its post: the works whose station stands within 4 m of a work spot
	var ws_id := ""
	if kind == "cit" or kind == "nomad":
		for sp: Variant in [c.get("work_pos"), c.get("work_pos_b")]:
			if sp is Vector3:
				ws_id = _ws_at(sp as Vector3)
				if ws_id != "":
					break
	c["ws"] = ws_id


func _ws_at(p: Vector3) -> String:
	var best := ""
	var bd := 4.0
	for id: String in _ws_by_id:
		var q: Vector3 = (_ws_by_id[id] as Dictionary)["pos"]
		if absf(q.y - p.y) > 3.0:
			continue
		var d := Vector2(q.x - p.x, q.z - p.z).length()
		if d <= bd:
			bd = d
			best = id
	return best


## one bed a sleeper (KTownPlaces): the town's beds to the town's sleepers, a hamlet's or ranch's to its own, in order;
## one dealt none lives away (out of the town's sim, as Longsong's pilgrims past its beds)
func _host_beds() -> void:
	places = KTownPlaces.new()
	var beds: Array = interiors.get("bed_slots") if interiors != null else []
	var homes: Array = []
	for bd_v: Variant in beds:
		var bd: Dictionary = bd_v
		if str(bd.get("zone", "town")) != "rural":
			homes.append("town")
		elif str(bd.get("site_id", "")) != "":
			homes.append("site:" + str(bd["site_id"]))
		else:
			homes.append("rural")
	places.beds_open(homes)
	var bed_pos: Array = []
	for bd_p: Variant in beds:
		bed_pos.append((bd_p as Dictionary)["pos"] as Vector3)
	var away := 0
	var sleepers: Array = []
	sleepers.append_array(named_npcs)
	sleepers.append_array(town_porters)
	# citizens household by household, each near where its members work (the first member's bed nearest the mean of
	# their works, the rest nearest that bed, so a household sleeps together and its pantry is at hand)
	var near_of: Array = []
	near_of.resize(sleepers.size())
	var dealt := {}
	for hh: Dictionary in households:
		var sum := Vector3.ZERO
		var n := 0
		for m_v: Variant in (hh["members"] as Array):
			var wid := str((citizens[int(m_v)] as Dictionary).get("ws", ""))
			if wid != "" and _ws_by_id.has(wid):
				sum += (_ws_by_id[wid] as Dictionary)["pos"] as Vector3
				n += 1
		for m2_v: Variant in (hh["members"] as Array):
			var mc0: Dictionary = citizens[int(m2_v)]
			near_of.append(sum / float(n) if n > 0 else null)
			sleepers.append(mc0)
			dealt[int(m2_v)] = true
	for ci0: int in range(citizens.size()):
		if not dealt.has(ci0):
			var c0: Dictionary = citizens[ci0]
			var w0 := str(c0.get("ws", ""))
			near_of.append((_ws_by_id[w0] as Dictionary)["pos"] as Vector3 if w0 != "" and _ws_by_id.has(w0) else null)
			sleepers.append(c0)
	var last_hh: Variant = null
	var anchor := Vector3.ZERO
	for si: int in range(sleepers.size()):
		var c: Dictionary = sleepers[si]
		var key := "town"
		if str(c.get("zone", "town")) == "rural":
			key = _site_key(c)
		var bi := -1
		if near_of[si] != null:
			var hh_c: Variant = c.get("hh", null)
			var same_hh: bool = hh_c != null and last_hh != null and is_same(hh_c, last_hh)
			var want: Vector3 = anchor if same_hh else near_of[si]
			bi = places.bed_take_near(key, want, bed_pos)
			if bi < 0 and key.begins_with("site:"):
				bi = places.bed_take_near("rural", want, bed_pos)
			if bi >= 0 and not same_hh:
				anchor = bed_pos[bi]
			last_hh = hh_c
		else:
			bi = places.bed_take(key)
			if bi < 0 and key.begins_with("site:"):
				bi = places.bed_take("rural")
		if bi < 0:
			c["away"] = true
			c["bed"] = -1
			c["act"] = "AWAY"
			c["outdoor"] = false
			c["moving"] = false
			away += 1
			continue
		var bd2: Dictionary = beds[bi]
		c["bed"] = bi
		c["away"] = false
		c["bed_pos"] = bd2["pos"] as Vector3
		c["bed_yaw"] = float(bd2.get("yaw", 0.0))
		if str(c["kind"]) != "cit":
			(c["hh"] as Dictionary)["home_pos"] = c["bed_pos"]
	# a household's pantry stands at its first member's bed
	for hh: Dictionary in households:
		for m_v: Variant in (hh["members"] as Array):
			var mc: Dictionary = citizens[int(m_v)]
			if not bool(mc.get("away", false)):
				hh["home_pos"] = mc["bed_pos"]
				break
	metrics["away_no_bed"] = away
	# a works' posts: the hands living here whose work spots are at it
	for c2: Dictionary in citizens:
		if not bool(c2.get("away", false)) and str(c2["ws"]) != "" and _ws_by_id.has(str(c2["ws"])):
			(_ws_by_id[str(c2["ws"])] as Dictionary)["posts"] = int((_ws_by_id[str(c2["ws"])] as Dictionary)["posts"]) + 1
	metrics["beds"] = beds.size()


func _site_key(c: Dictionary) -> String:
	var sid := str(c.get("site_id", ""))
	if sid == "":
		# the site whose bed the populate dealt it (rural beds carry their site)
		if _bed_site.is_empty():
			for bd_v: Variant in (interiors.get("bed_slots") as Array):
				var bd: Dictionary = bd_v
				_bed_site[str(bd["pos"])] = str(bd.get("site_id", ""))
		sid = str(_bed_site.get(str(c["bed_pos"]), ""))
		c["site_id"] = sid
	return ("site:" + sid) if sid != "" else "rural"


# ------------------------------------------------------------------- where a task's place is
func _dest_pos(c: Dictionary, dest: String) -> Variant:
	match dest:
		"home":
			return _beside((c["hh"] as Dictionary)["home_pos"] as Vector3)
		"bed":
			return c["bed_pos"]
		"work":
			if _posts.has(c["id"]):
				return (_posts[c["id"]] as Dictionary)["stand"]          # (in front of the seat his post is on)
			return c.get("work_pos_b", c["work_pos"]) if bool(c.get("leg_b", false)) else c["work_pos"]
		"social":
			return c["social_pos"]
		"refuge":
			return c.get("refuge_pos", c["social_pos"])
		"here":
			return c["pos"]
		"override":
			return c.get("override_pos")
	if dest.begins_with("hold:"):
		var hd: Dictionary = holds.get(dest.substr(5), {})
		return _beside(hd["pos"] as Vector3) if hd.has("pos") else null
	if dest.begins_with("stall:"):
		var st := _stall(dest.substr(6))
		return _beside(st["pos"] as Vector3) if st.has("pos") else null
	return null


## the place beside a bed, a stall or a hold where whoever comes there stands: the nearest with a floor and nothing on it, looked for once
func _beside(at: Vector3) -> Vector3:
	if not _spots.has(at):
		var floors := KFloor.new(get_world_3d(), ground_at, Callable(layout, "water_height_at"))
		_spots[at] = (interiors.get("places") as KTownStanding).stand(at, floors.room.bind(at.y), KTownStanding.ALWAYS)
	return _spots[at]


func _stall(id: String) -> Dictionary:
	for st: Dictionary in _stalls_all():
		if str(st["id"]) == id:
			return st
	return {}


func _door_of(id: String) -> Vector2:
	var p: Variant = _dest_pos({}, id)
	return Vector2((p as Vector3).x, (p as Vector3).z) if p is Vector3 else Vector2(1e9, 1e9)


# ------------------------------------------------------------------- the chain (KTownTask)
func _night(c: Dictionary, h: float) -> bool:
	match str(c["kind"]):
		"named":
			return h >= 23.0 or h < 5.2
		"porter":
			return h >= 21.5 or h < 5.5
		"nomad":
			return h >= 22.25 or h < 5.45
	var sh: int = int(c["shift"])
	var jit: float = float((int(c["hh_id"]) % 7) - 3) * 0.22
	if sh == 0:
		return h >= 21.85 + jit or h < 5.55 + jit * 0.5
	if sh == 1:
		return h >= 23.35 + jit * 0.45 or h < 6.85 + jit * 0.5
	return h >= 9.0 + jit * 0.5 and h < 16.0 + jit * 0.5


func _wake_h(c: Dictionary) -> float:
	match str(c["kind"]):
		"named":
			return 5.2
		"porter":
			return 5.5
		"nomad":
			return 5.45
	var jit: float = float((int(c["hh_id"]) % 7) - 3) * 0.22
	match int(c["shift"]):
		0:
			return 5.55 + jit * 0.5
		1:
			return 6.85 + jit * 0.5
	return 16.0 + jit * 0.5


func _social_time(c: Dictionary, h: float) -> bool:
	match str(c["kind"]):
		"cit":
			return (h >= 18.0 and h < 22.0 and int(c["shift"]) == 0) or (h >= 12.15 and h < 13.15)
		"nomad":
			return (h >= 17.8 and h < 22.25) or (h >= 12.2 and h < 13.4)
	return false


func _build_chains() -> void:
	var steps := {
		"override": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool: return c.get("override_pos") is Vector3,
			func(c: Dictionary, _t: Dictionary) -> Dictionary:
				return KTownTask.task("override", str(c.get("override_act", "WORK")), 5.0)),
		"refuge": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool: return refuge_bell_active and str(c["kind"]) == "cit",
			func(_c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task("refuge", "REFUGE", 30.0)),
		"unload": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool:
				return not (c["bag"] as Dictionary).is_empty() and (c["want"] as Dictionary).is_empty(), _task_unload),
		"night": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool: return _night(c, float(t["h"])), _task_sleep),
		"drink": KTownTask.pressure_step("drink", _task_drink, DRINK_AT),
		"eat": KTownTask.meal_step(KTownNeeds.meal_policy("pressure", {"field": "nd", "key": "eat", "above": EAT_AT}), _task_eat),
		"errand": KTownTask.step(_errand_due, _task_errand),
		"work": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool: return not _social_time(c, float(t["h"])), _task_work),
		"social": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool: return _social_time(c, float(t["h"])), _task_social),
		"haul": KTownTask.step(Callable(), _task_haul),
		"rest": KTownTask.step(Callable(), func(_c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act("home", "RELAX")),
	}
	var idle := func(_c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act("home", "RELAX")
	_chain = KTownTask.chain(steps, PERSON_ORDER, idle)
	_porter_chain = KTownTask.chain(steps, PORTER_ORDER, idle)


func _choose(c: Dictionary) -> Dictionary:
	if _chain.is_empty():
		_build_chains()
	var h := fposmod(clock_min / 60.0, 24.0)
	var ctx := {"now": clock_min, "h": h, "hh": c["hh"]}
	var ch: Dictionary = _porter_chain if str(c["kind"]) == "porter" else _chain
	return KTownTask.settle(KTownTask.choose(ch, c, ctx), func(id: String) -> bool: return _dest_pos(c, id) != null, "home")


func _task_sleep(c: Dictionary, t: Dictionary) -> Dictionary:
	return KTownTask.task("bed", "SLEEP", fposmod(_wake_h(c) - float(t["h"]), 24.0) * 60.0 + 1.0)


## a sip from the skin where one is; else at home, where the skin is filled again
func _task_drink(c: Dictionary, _t: Dictionary) -> Dictionary:
	if int(c["skin"]) > 0:
		return KTownTask.act("here", "DRINK")
	return KTownTask.act("home", "DRINK")


## the packed meal where one is; else at home from the pantry; with the pantry bare, to buy for it
func _task_eat(c: Dictionary, t: Dictionary) -> Dictionary:
	if KTownNeeds.food_kg(c["pack"], FOOD_GOODS) >= MEAL_KG * 0.5:
		return KTownTask.act("here", "EAT", "EAT_PACKED")
	if KTownNeeds.food_kg((t["hh"] as Dictionary)["pantry"], FOOD_GOODS) >= MEAL_KG * 0.5:
		return KTownTask.act("home", "EAT")
	if _shop_open(float(t["h"])):
		return _task_errand(c, t)
	return {}


func _shop_open(h: float) -> bool:
	return KTownTask.in_window(h, SHOP_HOURS)


func _pantry_low(hh: Dictionary) -> bool:
	var n := maxi(1, (hh["members"] as Array).size())
	return KTownNeeds.food_kg(hh["pantry"], FOOD_GOODS) < float(n) * HUMAN_DAILY_FOOD_KG * PANTRY_LOW_DAYS \
		or float((hh["pantry"] as Dictionary).get("lamp_oil", 0.0)) < 0.1


func _errand_due(c: Dictionary, t: Dictionary) -> bool:
	if not _shop_open(float(t["h"])) or not (c["bag"] as Dictionary).is_empty():
		return false
	var hh: Dictionary = t["hh"]
	if not _pantry_low(hh):
		return false
	var sh := str(hh.get("shopper", ""))
	return sh == "" or sh == str(c["id"]) or clock_min - float(hh.get("shopper_t", -1e9)) > SHOPPER_STALE_MIN


## the household's errand: the good its pantry is shortest of, at the nearest stall or hold that has it
func _task_errand(c: Dictionary, t: Dictionary) -> Dictionary:
	var hh: Dictionary = t["hh"]
	var g := _errand_good(hh)
	var src := _reach_source(g, hh)
	if src == "":
		return {}
	hh["shopper"] = str(c["id"])
	hh["shopper_t"] = clock_min
	c["errand_good"] = g
	return KTownTask.act(src, "BUY")


func _errand_good(hh: Dictionary) -> String:
	var p: Dictionary = hh["pantry"]
	if float(p.get("lamp_oil", 0.0)) < 0.1:
		return "lamp_oil"
	var best: String = str(FOOD_GOODS[0])
	var low := INF
	for g: String in FOOD_GOODS:
		if _reach_source(g, hh) == "":
			continue
		if float(p.get(g, 0.0)) < low:
			low = float(p.get(g, 0.0))
			best = g
	return best


## the source of g its household reaches by the shortest walk from home (the four nearest as the crow flies weighed by
## their routes), within ERRAND_MAX_M; "" when none. Kept a household a game day
func _reach_source(g: String, hh: Dictionary) -> String:
	var memo: Dictionary = hh.get("src_memo", {})
	if memo.has(g) and clock_min - float((memo[g] as Array)[1]) < 1440.0:
		var keep := str((memo[g] as Array)[0])
		if keep != "" and _has_to_sell(keep, g):
			return keep
	var home: Vector3 = hh["home_pos"]
	var cands: Array = []
	for st: Dictionary in _stalls_all():
		if str(st["good"]) == g and _has_to_sell("stall:" + str(st["id"]), g):
			cands.append([_dist_w(st["pos"] as Vector3, home), "stall:" + str(st["id"]), st["pos"]])
	for hid: Variant in holds:
		if _has_to_sell("hold:" + str(hid), g):
			cands.append([_dist_w((holds[hid] as Dictionary)["pos"] as Vector3, home), "hold:" + str(hid), (holds[hid] as Dictionary)["pos"]])
	cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var best := ""
	var bm := ERRAND_MAX_M
	for k: int in range(mini(4, cands.size())):
		var m := _walk_m(home, cands[k][2] as Vector3)
		if m < bm:
			bm = m
			best = str(cands[k][1])
	memo[g] = [best, clock_min]
	hh["src_memo"] = memo
	return best


func _has_to_sell(src: String, g: String) -> bool:
	if src.begins_with("stall:"):
		var st := _stall(src.substr(6))
		return str(st.get("good", "")) == g and float(st.get("stock_kg", 0.0)) >= 1.0
	var hd: Dictionary = holds.get(src.substr(5), {})
	return not hd.is_empty() and float((hd["stocks"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, src, g) >= 1.0 + HOLD_RESERVE_KG


static func _dist_w(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length() + absf(a.y - b.y) * 4.0


## what it carries home goes into the pantry; a porter's load left over from a full stall goes into the nearest hold with
## room
func _task_unload(c: Dictionary, _t: Dictionary) -> Dictionary:
	if str(c["kind"]) != "porter":
		return KTownTask.task("home", "UNLOAD", 2.0)
	var best := ""
	var bd := INF
	for hid: Variant in holds:
		var hd: Dictionary = holds[hid]
		var fits := true
		for g: Variant in (c["bag"] as Dictionary):
			if not _can_deposit_into_hold(hd, str(g), float((c["bag"] as Dictionary)[g])):
				fits = false
		if fits:
			var d := _dist_w(hd["pos"] as Vector3, c["pos"] as Vector3)
			if d < bd:
				bd = d
				best = "hold:" + str(hid)
	if best == "":
		return {}
	return KTownTask.task(best, "STORE", 1.0)


func _store(c: Dictionary, dest: String) -> void:
	var hd: Dictionary = holds.get(dest.substr(5), {})
	if hd.is_empty():
		return
	var bag: Dictionary = c["bag"]
	for g: Variant in bag.keys():
		var q := KTownStore.put(hd, str(g), float(bag[g]), _dens)
		bag[g] = float(bag[g]) - q
		if float(bag[g]) <= 1e-6:
			bag.erase(g)
	hd["dirty"] = true


## a stretch of work at one work spot, the next at the other (a haul between them is walked once a stretch); the named
## at their posts
func _task_work(c: Dictionary, _t: Dictionary) -> Dictionary:
	if str(c["kind"]) == "porter":
		return {}
	return KTownTask.act("work", "WORK")


func _task_social(c: Dictionary, _t: Dictionary) -> Dictionary:
	if not c.has("soc_m"):
		c["soc_m"] = _walk_m(c["work_pos"] as Vector3, c["social_pos"] as Vector3)
	if float(c["soc_m"]) > SOCIAL_MAX_M:
		return KTownTask.act("here", "RELAX")
	return KTownTask.act("social", "SOCIALIZE")


## metres on the way from a to b: the route where the town walks routes, else straight
func _walk_m(a: Vector3, b: Vector3) -> float:
	return route_m(a, b) if walk != null else a.distance_to(b)


## a porter's load: the want it holds (to its source, then to its end), else the nearest open one; with none, it waits
## at its stand a while
func _task_haul(c: Dictionary, _t: Dictionary) -> Dictionary:
	var w: Dictionary = c["want"]
	if not w.is_empty() and not KTownCarry.want_of(book, str(w["key"])).is_empty():
		if (c["bag"] as Dictionary).is_empty():
			return KTownTask.task(str(w["from"]), "FETCH", 1.0)
		return KTownTask.task(str(w["to"]), "DROP", 1.0)
	c["want"] = {}
	var p: Vector3 = c["pos"]
	var w2: Dictionary = KTownCarry.claim(book, Vector2(p.x, p.z), _door_of, "", str(c["id"]), c["carrier"])
	if w2.is_empty():
		return KTownTask.task("here", "RELAX", 10.0)
	c["want"] = w2
	return KTownTask.task(str(w2["from"]), "FETCH", 1.0)


# ------------------------------------------------------------------- the people's slice
func _assign(c: Dictionary, t: Dictionary) -> void:
	_leave(c)
	c["task"] = t
	c["act"] = str(t.get("act", "RELAX"))
	if str(c["act"]) == "WORK" and str(c["kind"]) != "named":
		# the second work spot (a haul's other end) every other stretch: a walk there and back a two hours
		c["stretch"] = int(c.get("stretch", int(c["seed"]) % 2)) + 1
		c["leg_b"] = int(c["stretch"]) % 4 >= 2
	if str(t.get("dest", "")) == "here":
		_arrive(c)
		return
	c["phase"] = "go"
	c["act"] = "TRANSIT"
	c["go_t"] = clock_min
	c["goal_pos"] = _dest_pos(c, str(t.get("dest", "home")))
	if not (c["goal_pos"] is Vector3):
		c["goal_pos"] = c["pos"]


## where it stood or sat is given up
func _leave(c: Dictionary) -> void:
	var cid := str(c["id"])
	if c.get("stand") is Vector2i:
		places.stand_release(cid, c["stand"] as Vector2i)
		c["stand"] = null
	if _seat_claims.has(cid):
		if not _posts.has(cid):
			seats_reg.call("release", cid)
		_seat_claims.erase(cid)
	c["place"] = ""


## `put`: the clock jumped, and he is put where he is going
func _arrive(c: Dictionary, put := false) -> void:
	var t: Dictionary = c["task"]
	c["phase"] = "do"
	c["moving"] = false
	c["riding"] = false
	c["t1"] = clock_min
	c["t_end"] = clock_min + float(t.get("dur", 10.0))
	c["act"] = str(t.get("act", "RELAX"))
	var act := str(c["act"])
	var dest := str(t.get("dest", ""))
	if act == "EAT":
		# the meal is served as it sits down, from the pantry at home or the pack it carries; at home the pack for
		# the next stretch away is filled from the same pantry
		var at_home: bool = dest != "here"
		_eat(c, (c["hh"] as Dictionary)["pantry"] if at_home else c["pack"])
		if at_home and not _night(c, fposmod(clock_min / 60.0, 24.0) + 1.5):
			_pack(c)
	c["place"] = dest
	if act == "WORK" and str(c.get("ws", "")) != "":
		# a hand is at its post only at the works' own station (its second work spot may be a haul's other end)
		var wq: Vector3 = (_ws_by_id[str(c["ws"])] as Dictionary)["pos"]
		var cp: Vector3 = c["pos"]
		if absf(wq.y - cp.y) <= 3.0 and Vector2(wq.x - cp.x, wq.z - cp.z).length() <= 4.0:
			c["place"] = str(c["ws"])
	c["outdoor"] = act != "SLEEP"
	if act == "SLEEP":
		c["pos"] = c["bed_pos"]
		c["yaw"] = float(c["bed_yaw"])
		return
	if _sits(c, act, put):
		return
	if str(c["kind"]) == "named" and act == "WORK":
		c["yaw"] = float(c.get("duty_yaw", c["yaw"]))
	elif act == "WORK" and c.get("work_pos_b", c["work_pos"]) != c["work_pos"]:
		var way: Vector3 = (c["work_pos"] as Vector3) - (c["work_pos_b"] as Vector3)          # (at either end of it he faces his work)
		c["yaw"] = atan2(way.x, way.z)
	_stand_at(c)


## whose post is on a seat sits in it at work, and one in 20 of those who meet the others takes the nearest free one. He goes to the spot in front of
## it and sits down from there (his figure does: KratorSimCrowd.seat_person); one who is `put` there sits at once -> whether he has a seat
func _sits(c: Dictionary, act: String, put: bool) -> bool:
	var cid := str(c["id"])
	var seat: Dictionary = _seat_claims.get(cid, {})
	if seat.is_empty():
		if act == "WORK":
			seat = _posts.get(cid, {})
		elif act == "SOCIALIZE" and seats_reg != null and int(c.get("idx", 1)) % 20 == 0:
			seat = seats_reg.call("take", cid, "social", c["pos"], 6.5)
			if not seat.is_empty() and places.stand_clash(Vector2(seat["pos"].x, seat["pos"].z), cid):
				seats_reg.call("release", cid)
				seat = {}
		if seat.is_empty():
			return false
		_seat_claims[cid] = seat
		if not put and (c["pos"] as Vector3).distance_to(seat["stand"]) > 0.18:
			c["phase"] = "go"
			c["act"] = "TRANSIT"
			c["place"] = ""
			c["moving"] = true
			c["goal_pos"] = seat["stand"]
			return true
	c["pos"] = seat["pos"]
	c["yaw"] = seat["yaw"]
	c["stand"] = places.stand_hold(cid, Vector2(seat["pos"].x, seat["pos"].z))
	return true


## a free stand at (or round) where it is: no one else within KTownPlaces.STAND_M, on the floor, and not in a wall or in what stands there
func _stand_at(c: Dictionary) -> void:
	var standing: KTownStanding = interiors.get("places")
	if _floors == null:
		_floors = KFloor.new(get_world_3d(), ground_at, Callable(layout, "water_height_at"))
	var cid := str(c["id"])
	var at: Vector3 = c["pos"]
	var p := at
	var k := 0
	while places.stand_clash(Vector2(p.x, p.z), cid) or is_nan(p.y):
		k += 1
		if k > 60:
			p = at          # (nowhere round it is there room)
			break
		var ang := float(k) * KTownPlaces.GOLDEN
		var r := KTownPlaces.STAND_M * 1.05 * sqrt(float(k))
		p = at + Vector3(cos(ang), 0.0, sin(ang)) * r
		p.y = _floors.room(p.x, p.z, at.y) if not standing.in_the_way(p) else NAN
	c["stand"] = places.stand_hold(cid, Vector2(p.x, p.z))
	c["pos"] = p


## what an act does when its time is up
func _complete(c: Dictionary) -> void:
	var act := str(c["act"])
	var t: Dictionary = c["task"]
	var hh: Dictionary = c["hh"]
	match act:
		"EAT":
			pass
		"DRINK":
			if str(t.get("dest", "")) == "here" and int(c["skin"]) > 0:
				c["skin"] = int(c["skin"]) - 1
			else:
				c["skin"] = SKIN_SIPS
			needs_m.meal(c, "drink")
			c["drinks"] = int(c["drinks"]) + 1
		"BUY":
			_buy(c, str(t["dest"]))
		"UNLOAD":
			_unload(c)
		"FETCH":
			_fetch(c)
		"DROP":
			_drop(c)
		"STORE":
			_store(c, str(t["dest"]))


## a portion from a pantry or the pack: half of each of two foods where it holds two (a full meal), else one
func _eat(c: Dictionary, src: Dictionary) -> void:
	var foods: Array = []
	for g: String in FOOD_GOODS:
		if float(src.get(g, 0.0)) >= MEAL_KG * 0.25:
			foods.append(g)
	if foods.is_empty():
		return
	var kind := "full" if foods.size() >= 2 else "single"
	var share := MEAL_KG * (0.5 if foods.size() >= 2 else 1.0)
	var eaten := 0.0
	for g2: String in foods.slice(0, 2):
		var q := minf(share, float(src[g2]))
		src[g2] = float(src[g2]) - q
		if src[g2] <= 1e-9 and is_same(src, c["pack"]):
			src.erase(g2)
		(ledger[g2] as Dictionary)["consumed"] = float((ledger[g2] as Dictionary)["consumed"]) + q
		eaten += q
	needs_m.meal(c, kind)
	c["meals"] = int(c["meals"]) + 1
	c["drinks"] = int(c["drinks"]) + 1
	metrics["meals_eaten"] = int(metrics["meals_eaten"]) + 1
	if kind == "full":
		metrics["two_food_meals"] = int(metrics["two_food_meals"]) + 1


## at the stall or hold: as much of the errand's good as the household wants, the shelf has, and the buyer carries
func _buy(c: Dictionary, src: String) -> void:
	var hh: Dictionary = c["hh"]
	var g := str(c.get("errand_good", ""))
	if hh.get("shopper", "") == str(c["id"]):
		hh["shopper"] = ""
	if g == "":
		return
	var n := maxi(1, (hh["members"] as Array).size())
	var want := float(n) * HUMAN_DAILY_FOOD_KG * PANTRY_BUY_DAYS * 0.5 if g != "lamp_oil" else 0.45
	want = maxf(0.0, want - float((hh["pantry"] as Dictionary).get(g, 0.0)))
	var room := KTownCarry.carry_room(c, "bag", "carry_kg", KTownCarry.CARRY_KG["adult"])
	var q := 0.0
	if src.begins_with("stall:"):
		var st := _stall(src.substr(6))
		if st.is_empty():
			return
		q = minf(minf(want, room), float(st.get("stock_kg", 0.0)))
		var price := get_unit_price(g) * MARKET_DUES
		var acct := _acct_hh(hh)
		if acct != "" and price > 0.0:
			q = minf(q, KTownMoney.balance(kmoney, acct) / price)
		if q < 0.05:
			return
		st["stock_kg"] = float(st["stock_kg"]) - q
		st["dirty"] = true
		metrics["market_sales"] = int(metrics["market_sales"]) + 1
		if acct != "":
			_pay(acct, MARKET_TILL, q * price, "market dues")
	elif src.begins_with("hold:"):
		var hd: Dictionary = holds.get(src.substr(5), {})
		if hd.is_empty():
			return
		var avail := float((hd["stocks"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, src, g) - HOLD_RESERVE_KG
		q = KTownStore.take(hd, g, minf(minf(want, room), maxf(0.0, avail)))
		hd["dirty"] = true
	if q > 0.0:
		KTownCarry.load_add(c["bag"], g, q)


## at home: the bag into the pantry (the house's own, never more than it bought)
func _unload(c: Dictionary) -> void:
	var p: Dictionary = (c["hh"] as Dictionary)["pantry"]
	var bag: Dictionary = c["bag"]
	for g: Variant in bag.keys():
		p[g] = float(p.get(g, 0.0)) + float(bag[g])
	bag.clear()


## a packed meal for the day's work, from the pantry, when it leaves home for work and the pantry has it
func _pack(c: Dictionary) -> void:
	if KTownNeeds.food_kg(c["pack"], FOOD_GOODS) >= MEAL_KG * 0.5:
		return
	var p: Dictionary = (c["hh"] as Dictionary)["pantry"]
	var foods: Array = []
	for g: String in FOOD_GOODS:
		if float(p.get(g, 0.0)) >= MEAL_KG:
			foods.append(g)
	for g2: String in foods.slice(0, 2):
		var q := MEAL_KG * (0.5 if foods.size() >= 2 else 1.0)
		p[g2] = float(p[g2]) - q
		KTownCarry.load_add(c["pack"], g2, q)


## a porter at its want's source: as much as it carries, the want asks and the hold can spare
func _fetch(c: Dictionary) -> void:
	var w: Dictionary = c["want"]
	if w.is_empty():
		return
	var hd: Dictionary = holds.get(str(w["from"]).substr(5), {})
	var g := str(w["g"])
	var q := 0.0
	if not hd.is_empty():
		var room := KTownCarry.room_of(c["carrier"], g, _dens)
		var avail := float((hd["stocks"] as Dictionary).get(g, 0.0)) - HOLD_RESERVE_KG
		q = KTownStore.take(hd, g, minf(minf(room, KTownCarry.asked(w)), maxf(0.0, avail)))
		hd["dirty"] = true
	if q <= 0.01:
		KTownCarry.drop(book, w)
		c["want"] = {}
		return
	KTownCarry.load_add(c["bag"], g, q)
	KTownCarry.take_up(w, q)
	metrics["lift_loads_hauled"] = int(metrics["lift_loads_hauled"]) + 1


## a porter at the stall: what fits on its bed is laid there; what does not stays in its load for a hold (`unload`)
func _drop(c: Dictionary) -> void:
	var w: Dictionary = c["want"]
	if w.is_empty():
		return
	var g := str(w["g"])
	var st := _stall(str(w["to"]).substr(6))
	var have := float((c["bag"] as Dictionary).get(g, 0.0))
	var q := 0.0
	if not st.is_empty():
		q = minf(have, maxf(0.0, float(st["cap_kg"]) - float(st.get("stock_kg", 0.0))))
		st["stock_kg"] = float(st.get("stock_kg", 0.0)) + q
		st["dirty"] = true
	(c["bag"] as Dictionary)[g] = have - q
	if float((c["bag"] as Dictionary)[g]) <= 1e-6:
		(c["bag"] as Dictionary).erase(g)
	KTownCarry.landed(w, q)
	KTownCarry.let_go(book, w)
	c["want"] = {}
	if q > 0.0:
		metrics["porter_deliveries"] = int(metrics["porter_deliveries"]) + 1


## the stalls' wants for the hour: each stall kept to STALL_FILL of its bed from the nearest hold that can spare it
func _plan_book() -> void:
	KTownCarry.reopen(book)
	for st: Dictionary in _stalls_all():
		var g := str(st["good"])
		var sid := "stall:" + str(st["id"])
		var short := float(st["cap_kg"]) * STALL_FILL - float(st.get("stock_kg", 0.0)) - KTownCarry.coming_into(book, sid, g)
		if short < KTownCarry.MIN_JOB_KG:
			continue
		var best := ""
		var bd := INF
		var avail := 0.0
		for hid: Variant in holds:
			var hd: Dictionary = holds[hid]
			var a := float((hd["stocks"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, "hold:" + str(hid), g) - HOLD_RESERVE_KG * 2.0
			if a < KTownCarry.MIN_JOB_KG:
				continue
			var d := _dist_w(hd["pos"] as Vector3, st["pos"] as Vector3)
			if d < bd:
				bd = d
				best = "hold:" + str(hid)
				avail = a
		if best != "":
			KTownCarry.want(book, best, sid, g, minf(short, avail))
	KTownCarry.prune(book)


## one slice of every person: the meters, the walk or the act, and the next task chosen when it is done
func _step_people(dt_m: float) -> void:
	var walk_step: float = minf(WALK_M_SIM_MIN * dt_m, 3.6)
	var port_step: float = minf(PORTER_M_SIM_MIN * dt_m, 3.6)
	for c: Dictionary in host_people():
		if bool(c.get("away", false)):
			continue
		var going: bool = str(c["phase"]) == "go"
		var act := str(c["act"])
		needs_m.advance(c, dt_m, "WALK" if going else act, 1.0 if (act == "WORK" or act == "FETCH" or act == "DROP") else 0.0)
		if going:
			var laden: bool = not (c["bag"] as Dictionary).is_empty()
			var st: float = port_step if laden and not bool(c.get("riding", false)) else walk_step
			if _move(c, c["goal_pos"] as Vector3, st):
				_arrive(c)
			c["hauling"] = laden
			continue
		if clock_min >= float(c["t_end"]) or (refuge_bell_active and str(c["kind"]) == "cit" and act != "REFUGE") \
				or (c.get("override_pos") is Vector3 and act != str(c.get("override_act", ""))):
			_complete(c)
			var t := _choose(c)
			if bool(t.get("done", false)):
				continue
			_assign(c, t)


## one slice of the walk to tgt: the route on the graph where the town walks routes, else straight, a climb walked at
## the same pace (Pinnacle until its graph is checked: no jumps, though the line may cross the mesa's rock)
func _move(c: Dictionary, tgt: Vector3, step_m: float) -> bool:
	if walk != null:
		return _route_step(c, tgt, step_m)
	var cur: Vector3 = c["pos"]
	var d := cur.distance_to(tgt)
	if d <= maxf(0.18, step_m):
		c["pos"] = tgt
		return true
	var nxt := cur.move_toward(tgt, step_m)
	var dv := nxt - cur
	if Vector2(dv.x, dv.z).length_squared() > 1e-5:
		c["yaw"] = atan2(dv.x, dv.z)
	c["pos"] = nxt
	c["moving"] = true
	return false


## a jump of the clock (or the first look): every person's task chosen afresh and done where it is, put there at once
func _snap_people() -> void:
	if places != null:
		places.stand_clear()
	for cid: String in _seat_claims:
		if not _posts.has(cid):
			seats_reg.call("release", cid)
	_seat_claims.clear()
	for c: Dictionary in host_people():
		if bool(c.get("away", false)):
			continue
		c["stand"] = null
		c["place"] = ""
		_snap_one(c)


func _snap_one(c: Dictionary) -> void:
	_route_drop(c)
	var t := _choose(c)
	if bool(t.get("done", false)):
		t = KTownTask.act("home", "RELAX")
	c["task"] = t
	c["act"] = str(t.get("act", "RELAX"))
	var p: Variant = _dest_pos(c, str(t.get("dest", "home")))
	if p is Vector3:
		c["pos"] = p
	_arrive(c, true)


## the longest walk a person's day asks of it, game minutes: bed, home, work spots, social spot, refuge and the
## household's sources (C6a's bound)
func stuck_legs() -> float:
	var b := 90.0
	var seen := {}
	for c: Dictionary in host_people():
		if bool(c.get("away", false)):
			continue
		var pts: Array = [c["bed_pos"], (c["hh"] as Dictionary)["home_pos"], c["work_pos"], c.get("work_pos_b", c["work_pos"]),
			c["social_pos"], c.get("refuge_pos", c["social_pos"])]
		for i: int in range(pts.size()):
			for j: int in range(i + 1, pts.size()):
				var key := "%s|%s" % [str(pts[i]), str(pts[j])]
				if seen.has(key):
					continue
				seen[key] = true
				var m := route_m(pts[i] as Vector3, pts[j] as Vector3) if walk != null else (pts[i] as Vector3).distance_to(pts[j] as Vector3)
				b = maxf(b, m / WALK_M_SIM_MIN + 15.0)
	return b


## the selection panel's bars: each meter's satisfaction (100 - its pressure)
func _need_bars(c: Dictionary) -> Array:
	var nd: Dictionary = c.get("nd", {})
	var out: Array = []
	for k: String in ["eat", "drink", "sleep", "company", "rest"]:
		out.append({"label": k.capitalize(), "pct": 100.0 - float(nd.get(k, 0.0))})
	return out


## whether this town's people walk routes on the layout's graph (Girder's do; a town forked from it opts out until its
## own graph is checked)
func _uses_routes() -> bool:
	return true


func _build_walk() -> void:
	walk = null
	_ride.clear()
	if not _uses_routes() or layout == null:
		return
	var nn: Variant = layout.get("nav_nodes")
	var ne: Variant = layout.get("nav_edges")
	if not (nn is Array) or (nn as Array).is_empty() or not (ne is Array):
		return
	# script A* (a lift's edge costs its ride, less than its height), guessing by the distance on the flat
	walk = KTownWalk.new(12.0, false)
	walk.h_flat = true
	for nd: Dictionary in (nn as Array):
		walk.add(nd["pos"] as Vector3, str(nd.get("tag", "")))
	for ed: Dictionary in (ne as Array):
		if str(ed.get("kind", "")) != "lift":
			walk.link(int(ed["a"]), int(ed["b"]), str(ed.get("kind", "ground")), float(ed["len"]))
	# the capstan lifts: a stop at each of the cage's landings (the F26 boarding bridge to the gallery), the cage's run
	# between each pair of them, and the foot to the deck straight through
	var lifts_v: Variant = layout.get("lifts")
	for lf_v: Variant in (lifts_v as Array if lifts_v is Array else []):
		var lf: Dictionary = lf_v
		if not lf.has("nav_bot_id") or not lf.has("nav_top_id"):
			continue
		var stop_ids: Array = [int(lf["nav_bot_id"])]
		var stops: Array = lf.get("stops", [])
		for k in range(1, stops.size() - 1):
			var y_s := float((stops[k] as Dictionary)["y"])
			var sp := Vector3(float(lf["x"]), y_s, float(lf["z"]))
			var g := _nearest_landing(sp)
			if g < 0:
				continue
			var sn: int = walk.add(sp, "liftstop")
			walk.link(sn, g, "deck")
			stop_ids.append(sn)
		stop_ids.append(int(lf["nav_top_id"]))
		var span := absf(float(lf["y_top"]) - float(lf["y0"]))
		var round_s := 2.0 * span / LIFT_RIDE_MPS + 2.0 * LIFT_DWELL_END_S + 2.0 * float(maxi(0, stops.size() - 2)) * LIFT_DWELL_MID_S
		var wait_m := KGamePace.game_min(round_s * 0.5) * WALK_M_SIM_MIN
		var pairs: Array = []
		for k2 in range(stop_ids.size() - 1):
			pairs.append([stop_ids[k2], stop_ids[k2 + 1]])
		if stop_ids.size() > 2:
			pairs.append([stop_ids[0], stop_ids[-1]])
		for pr: Array in pairs:
			var a: int = pr[0]
			var b: int = pr[1]
			var ride_m := KGamePace.game_min(absf(walk.pos[b].y - walk.pos[a].y) / LIFT_RIDE_MPS) * WALK_M_SIM_MIN
			walk.link(a, b, "lift", wait_m + ride_m)
			_ride["%d>%d" % [a, b]] = [wait_m, ride_m]
			_ride["%d>%d" % [b, a]] = [wait_m, ride_m]
	metrics["route_failures"] = 0
	metrics["lift_rides"] = 0
	metrics["nav_nodes"] = walk.size()


## the gallery node a lift's landing at `sp` opens onto (its boarding bridge): the nearest on its level within 30 m
func _nearest_landing(sp: Vector3) -> int:
	var best := -1
	var bd := 30.0
	for i in range(walk.size()):
		var q: Vector3 = walk.pos[i]
		if absf(q.y - sp.y) > 1.5 or str(walk.tag[i]) != "gallery":
			continue
		var d := Vector2(q.x - sp.x, q.z - sp.z).length()
		if d < bd:
			bd = d
			best = i
	return best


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


## a route as [points, cum, waits, lifts, afoot]: `cum` in walk-metres (a lift's wait for its cage and its ride counted as the
## metres walked in that time), per segment the walk-metres waited at its start, 1 for a ride and 1 for a way over the ground. `from` and `tgt` (null
## for none) are walked to and from the graph's ends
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
	var afoot := PackedByteArray()
	for i in range(pts.size() - 1):
		var c := pts[i].distance_to(pts[i + 1])
		var w := 0.0
		var lf := 0
		var ground: bool = nid[i] < 0 or nid[i + 1] < 0 or walk.edge_kind(nid[i], nid[i + 1]) == "ground"
		afoot.append(1 if ground and _near_ground(pts[i]) and _near_ground(pts[i + 1]) else 0)
		if nid[i] >= 0 and nid[i + 1] >= 0:
			var r: Variant = _ride.get("%d>%d" % [nid[i], nid[i + 1]])
			if r != null:
				w = float((r as Array)[0])
				c = w + float((r as Array)[1])
				lf = 1
		cum.append(cum[i] + c)
		waits.append(w)
		lifts.append(lf)
	return [pts, cum, waits, lifts, afoot]


func _near_ground(p: Vector3) -> bool:
	return absf(road_h(p.x, p.z) - p.y) < AFOOT_DY


## the way from `from` to `tgt` as points (route_m's metres; the probe's view)
func route_pts(from: Vector3, tgt: Vector3, count_fail: bool = true) -> PackedVector3Array:
	return _plan(_route_nodes(from, tgt, count_fail), from, tgt)[0]


## the walk from `from` to `tgt` in walk-metres (a lift's wait and ride as the metres walked in their time)
func route_m(from: Vector3, tgt: Vector3) -> float:
	var cum: PackedFloat32Array = _plan(_route_nodes(from, tgt, false), from, tgt)[1]
	return cum[cum.size() - 1]


## where a plan puts its walker `s` walk-metres along (going back down it when `dir` < 0): [pos, segment, riding, the
## segment's direction]. A segment with a wait holds the walker at its start (in the way it goes) until the cage comes
static func plan_at(plan: Array, s: float, dir: float = 1.0) -> Array:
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
			var a := pts[i]
			var b := pts[i + 1]
			var f := 0.0
			if dir >= 0.0:
				f = 0.0 if loc < w else (loc - w) / maxf(1e-4, seg - w)
			else:
				f = 1.0 if loc > seg - w else loc / maxf(1e-4, seg - w)
			var waiting := (loc < w) if dir >= 0.0 else (loc > seg - w)
			return [a.lerp(b, clampf(f, 0.0, 1.0)), i, lifts[i] == 1 and not waiting, (b - a) * signf(dir)]
	return [pts[pts.size() - 1], cum.size() - 2, false, Vector3.ZERO]


## one slice of `p` walking to `tgt` (its `pos`, `yaw`, `moving`, `riding`): a new target plans the route from where it
## stands; the walk moves `step_m` walk-metres along it (a lift's wait and ride go by their time). True once there (its
## pos is then left alone: a seat it sits in is kept)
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
	p["afoot"] = plan[4][at[1]] == 1
	if bool(at[2]) and int(p.get("ride_n", -1)) != int(at[1]):
		p["ride_n"] = int(at[1])
		metrics["lift_rides"] = int(metrics.get("lift_rides", 0)) + 1
	p["moving"] = true
	return false


## a jump (the clock set, not passing): the walk under way is dropped, the next is planned from where it is put
static func _route_drop(p: Dictionary) -> void:
	p.erase("goal")


## the people for the hour: a jump of the clock (dt_m 0) puts everyone at its task's place; a passing slice steps them
func _update_citizen_poses_for_hour(_hr: float, dt_m: float = 0.0) -> void:
	if needs_m == null:
		return
	if dt_m <= 0.0:
		_snap_people()
	else:
		_step_people(dt_m)


## how high a beast on a road stands here: on the ground as it is drawn, or on the planks over a brook
func road_h(x: float, z: float) -> float:
	return maxf(ground_at.call(x, z), layout.call("bridge_h", x, z))


func _step_convoys_visual(dt: float, viewer_pos: Vector3) -> void:
	for cv: Dictionary in convoys:
		var s: float = float(cv["head_s"])
		var total_l: float = float(cv["len"])
		var units: Array = cv["units"]
		for ui: int in range(units.size()):
			var u_ent: Dictionary = units[ui]
			var root: Node3D = u_ent["root"]
			var frec: Dictionary = u_ent["rec"]
			if root == null or not is_instance_valid(root):
				continue
			var us: float = clampf(s - float(ui) * CONVOY_HEADWAY_M, 0.0, total_l)
			var pose: Dictionary = KTownCaravan.at(cv, us)
			var p2: Vector2 = pose["pos"]
			root.position = Vector3(p2.x, road_h(p2.x, p2.y), p2.y)
			root.rotation.y = KTownCaravan.yaw(cv, pose["dir"])
			var ap: AnimationPlayer = frec.get("anim_player") as AnimationPlayer
			if ap != null and root.position.distance_to(viewer_pos) < 520.0:
				var mclip: String = str(frec["move_clip"])
				if str(frec.get("current_clip", "")) != mclip and ap.has_animation(mclip):
					ap.play(mclip)
					frec["current_clip"] = mclip
				ap.advance(dt)


## a lift's cargo slot shows the load of the laden porter riding it (its goods, its kilograms), and nothing when none
## rides: the lift is a conveyance the porters ride, not a carrier of its own
func _refresh_lift_pallets() -> void:
	if arch == null:
		return
	var lr_arr: Array = arch.get("lifts_runtime")
	for li: int in range(lr_arr.size()):
		var lf_r: Dictionary = lr_arr[li]
		var cslot: Node3D = lf_r.get("cargo_slot") as Node3D
		if cslot == null or not is_instance_valid(cslot):
			continue
		var bag: Dictionary = {}
		for pt: Dictionary in town_porters:
			if bool(pt.get("riding", false)) and not (pt["bag"] as Dictionary).is_empty():
				var pp: Vector3 = pt["pos"]
				if Vector2(pp.x - float(lf_r["x"]), pp.z - float(lf_r["z"])).length() < 9.0:
					bag = pt["bag"]
					break
		var g := ""
		var kg := 0.0
		for gk: Variant in bag:
			if float(bag[gk]) > kg:
				g = str(gk)
				kg = float(bag[gk])
		var sig := "%s:%d" % [g, int(round(kg))]
		if str(lf_r.get("pallet_sig", "")) == sig:
			continue
		lf_r["pallet_sig"] = sig
		for ch: Node in cslot.get_children():
			ch.queue_free()
		if g != "" and kg >= 1.0:
			var pallet: Node3D = item_catalog.instantiate_cargo(_vis_good(g), kg, "beast_riders", {
				"bed": Vector2(1.2, 1.2), "height": 0.75, "packed": true,
			})
			if pallet != null:
				_apply_cargo_lod(pallet, 135.0)
				cslot.add_child(pallet)


func _sync_dirty_hold_containers(viewer_pos: Vector3) -> void:
	var built_this_pass: int = 0
	for st: Dictionary in _stalls_all():
		if bool(st.get("dirty", false)) and built_this_pass < 2 and (st["pos"] as Vector3).distance_to(viewer_pos) < 70.0:
			_draw_stall(st)
			built_this_pass += 1
	built_this_pass = 0
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if not bool(hd["dirty"]) or (hd["pos"] as Vector3).distance_to(viewer_pos) > 70.0:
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
					_apply_cargo_lod(cnode, 74.0)
					hnode.add_child(cnode)
					hd["container"] = cnode
					built_this_pass += 1
			hd["dirty"] = false
			continue
		item_catalog.sync_container_contents(cnode, _vis_stocks(hd["stocks"] as Dictionary), true)
		hd["dirty"] = false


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
			if bool(nd["outdoor"]) and (nd["pos"] as Vector3).distance_to(viewer_pos) < 88.0:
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
				if (prev_porter or bool(prev_src.get("outdoor", false))) and (prev_src["pos"] as Vector3).distance_to(viewer_pos) < EMBODY_RELEASE_RADIUS:
					bound_ids[str(prev_src["id"])] = true
					continue
				_slot_bindings.erase(si_prev)
			free_slots.append(si_prev)

		if not free_slots.is_empty():
			var cands: Array = []
			for pt: Dictionary in town_porters:
				if not bound_ids.has(str(pt["id"])) and (pt["pos"] as Vector3).distance_to(viewer_pos) < EMBODY_RADIUS:
					cands.append([(pt["pos"] as Vector3).distance_to(viewer_pos), pt, true])
			for nm_c: Dictionary in nomad_members:
				if bool(nm_c.get("present", false)) and bool(nm_c.get("outdoor", false)) and not bound_ids.has(str(nm_c["id"])):
					var d_nm: float = (nm_c["pos"] as Vector3).distance_to(viewer_pos)
					if d_nm < EMBODY_RADIUS:
						cands.append([maxf(0.0, d_nm - 4.0), nm_c, false])
			for ci: int in range(citizens.size()):
				var c: Dictionary = citizens[ci]
				if bool(c["outdoor"]) and not bound_ids.has(str(c["id"])) and (c["pos"] as Vector3).distance_to(viewer_pos) < EMBODY_RADIUS:
					cands.append([(c["pos"] as Vector3).distance_to(viewer_pos), c, false])
			cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

			var used_cands: Dictionary = {}
			for si_free: int in free_slots:
				var slot_people: String = str((crowd.spawn_specs[si_free] as Dictionary).get("people", "beast_riders")) if si_free < crowd.spawn_specs.size() else "beast_riders"
				var slot_body: String = str((crowd.spawn_specs[si_free] as Dictionary).get("body", "mpfb_male")) if si_free < crowd.spawn_specs.size() else "mpfb_male"
				var picked_idx: int = -1
				for ci_cand: int in range(cands.size()):
					if used_cands.has(ci_cand):
						continue
					var cand_d: Dictionary = (cands[ci_cand] as Array)[1]
					if str(cand_d.get("people", "beast_riders")) == slot_people and str(cand_d.get("body", slot_body)) == slot_body:
						picked_idx = ci_cand
						break
				if picked_idx < 0:
					for ci_cand_p: int in range(cands.size()):
						if not used_cands.has(ci_cand_p) and str(((cands[ci_cand_p] as Array)[1] as Dictionary).get("people", "beast_riders")) == slot_people:
							picked_idx = ci_cand_p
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

	var phase_step: int = int(floorf(clock_min * 0.45))
	for si_k: Variant in _slot_bindings.keys():
		var si2: int = int(si_k)
		if si2 >= npcs_arr.size():
			continue
		var e: Dictionary = npcs_arr[si2]
		e.erase("seat_h")
		if si2 < named_cap:
			var nd2: Dictionary = _slot_bindings[si2]
			var npos: Vector3 = nd2["pos"] as Vector3
			e["exact_y"] = true
			e["world_pos"] = npos
			e["yaw"] = float(nd2["yaw"])
			e["moving"] = bool(nd2.get("moving", false))
			var post: Variant = _seat_claims.get(nd2["id"])
			_draw_load(e, nd2)
			if post and npos == post["pos"]:
				KratorSimCrowd.seat_person(e, seats_reg, post["id"], "social", dt)
				continue
			e.erase("seat")
			var nspec: Dictionary = _work_clip_and_prop(str(nd2.get("trade_key", "talk")), str(nd2.get("act", "WORK")), si2 + phase_step, false)
			e["idle_clip"] = "talk_open" if si2 == 0 else str(nspec["clip"])
			if npos.distance_to(viewer_pos) < 26.0:
				_sync_worker_prop(e, nspec.get("prop", {}) as Dictionary)
		else:
			var binfo: Dictionary = _slot_bindings[si2]
			var src: Dictionary = binfo["src"]
			var is_p: bool = bool(binfo["porter"])
			var cid_emb: String = str(src.get("id", ""))
			var seat: Variant = _seat_claims.get(cid_emb)
			var wpos_s: Vector3 = src["pos"] as Vector3
			var is_mv: bool = bool(src.get("moving", false))
			e["exact_y"] = true
			e["world_pos"] = wpos_s
			e["yaw"] = float(src["yaw"])
			e["moving"] = is_mv
			e["move_clip"] = "walk"
			if is_mv and src.get("afoot", true) and _near_ground(wpos_s):
				wpos_s.y = road_h(wpos_s.x, wpos_s.z)          # (his way is a line from node to node: his feet are on the ground)
				e["world_pos"] = wpos_s
			_draw_load(e, src)
			if seat and wpos_s == seat["pos"]:
				KratorSimCrowd.seat_person(e, seats_reg, seat["id"], "social", dt)
				if wpos_s.distance_to(viewer_pos) < 26.0:
					_sync_worker_prop(e, {})
			else:
				e.erase("seat")
				var cspec: Dictionary = _work_clip_and_prop(str(src.get("trade_key", "craft")), str(src.get("act", "WORK")), int(src.get("idx", si2)) + phase_step, is_p)
				e["idle_clip"] = str(cspec["clip"])
				if wpos_s.distance_to(viewer_pos) < 26.0:
					_sync_worker_prop(e, {} if is_mv else (cspec.get("prop", {}) as Dictionary))

	if not npcs_arr.is_empty():
		crowd.step_external_pool(dt, viewer_pos, _slot_bindings)


## what the sim says somebody has in his bag is drawn on him, by its kilograms (KratorSimCrowd.loads_from): of several goods the heaviest
static func _draw_load(e: Dictionary, who: Dictionary) -> void:
	var bag: Dictionary = who.get("bag", {})
	var good := ""
	for g: String in bag:
		if bag[g] > 0.01 and (good == "" or bag[g] > bag[good]):
			good = g
	e["load"] = _vis_good(good) if good != "" else ""
	e["load_kg"] = bag.get(good, 0.0)
	e["load_culture"] = "beast_riders"


static func _work_clip_and_prop(trade_key: String, act_s: String, seed_i: int, is_porter: bool) -> Dictionary:
	match act_s:                               # (what everybody does, whatever his trade)
		"EAT":
			return {"clip": "ual_consume", "prop": {"R": "bowl", "L": "bread"}}
		"DRINK":
			return {"clip": "drink", "prop": {"L": "cup"}}
		"RELAX":
			return {"clip": ["ual_arms_folded", "stretch", "idle_6"][posmod(seed_i, 3)], "prop": {}}
		"BUY":
			return {"clip": ["ual_talk", "take", "give"][posmod(seed_i, 3)], "prop": {}}
		"FETCH", "DROP", "STORE", "UNLOAD":
			return {"clip": "pick_up", "prop": {}}
	if is_porter:
		return {"clip": "idle", "prop": {}}
	if act_s in ["SOCIALIZE", "REFUGE"]:
		var soc_clips: Array[String] = ["ual_talk", "talk_open", "agree", "laugh_stand", "nod", "ual_arms_folded"]
		return {"clip": soc_clips[posmod(seed_i, soc_clips.size())], "prop": {}}
	if act_s in ["CLAIM", "SETUP", "STRIKE"]:
		var camp_clips: Array[String] = ["ual_repair", "pick_up", "craft_bench", "collect"]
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
		"salvage":
			var q_clips: Array[String] = ["quarry_pick_face", "dig", "ual_repair", "axe_chop"]
			var q_clip: String = q_clips[posmod(seed_i, q_clips.size())]
			var q_prop: Dictionary = {"R": "axe"} if q_clip == "axe_chop" else ({"R": "hammer"} if q_clip == "ual_repair" else {"R": "pickaxe"})
			return {"clip": q_clip, "prop": q_prop}
		"herd":
			var h_clips: Array[String] = ["ual_water", "sweep", "pick_up", "collect"]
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
	all_a.append_array(town_porters)
	return KSimNames.find_by_name(all_a, query)


# ---------------------------------------------------------------------------
# 6b. Money on KMoney accounts, and the market as the trade window's shop
# ---------------------------------------------------------------------------
func _acct_hh(hh: Dictionary) -> String:
	return "hh:" + str(hh["id"])


## the accounts opened with what each holds now (minted: the opening balances). The citizens' 5200 Talents are shared
## among the households by their members (the last takes what the cents leave); the bands come with empty purses
func _open_money() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "Izani Talent", "talent": 1.0}})
	KTownMoney.open_account(kmoney, {"id": TREASURY, "owner": "girder:wardens", "kind": "treasury", "currency": CURRENCY,
		"settlement": "girder", "name": "the Scrap-Wardens' treasury"}, float(money["treasury"]))
	KTownMoney.open_account(kmoney, {"id": MARKET_TILL, "owner": "girder_market", "owned_by": TREASURY, "kind": "workplace",
		"currency": CURRENCY, "settlement": "girder", "name": "Gördar Market"}, 0.0)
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
			"settlement": "girder", "name": "the household %s" % str(hh2["id"])}, float(hh2["purse"]))
		_purse_of[_acct_hh(hh2)] = hh2
	for nhh: Dictionary in nomad_households:
		_open_band_purse(nhh)
	KTownMoney.open_account(kmoney, {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"}, PLAYER_PURSE)
	for id: String in kmoney.get("order"):
		_mirror(id)
	kmoney.call("open_books")
	var specs := {}
	for g: String in GOODS:
		specs["girder_" + g] = {"label": g.replace("_", " ").capitalize(), "unit_kg": 1.0, "food": g in FOOD_GOODS, "stack": 50}
	KItems.register_goods(specs)


## a band's purse, empty: what a band brings is its goods, not the town's coin
func _open_band_purse(nhh: Dictionary) -> void:
	nhh["purse"] = 0.0
	if kmoney == null or kmoney.call("has", _acct_hh(nhh)):
		return
	KTownMoney.open_account(kmoney, {"id": _acct_hh(nhh), "owner": str(nhh["id"]), "kind": "household", "currency": CURRENCY,
		"settlement": "girder", "name": str(nhh.get("band_name", nhh["id"]))}, 0.0)
	_purse_of[_acct_hh(nhh)] = nhh


## pay as much of `amount` as `from` holds -> what was paid; both mirrors set from the balances
func _pay(from: String, to: String, amount: float, why: String) -> float:
	var k: float = KTownMoney.pay(kmoney, from, to, amount, why)
	if kmoney != null and from != to:
		_mirror(from)
		_mirror(to)
	return k


## an account's balance written into the field the sim reads for it (the citizens' total moves by the purse's change)
func _mirror(id: String) -> void:
	var v: float = KTownMoney.balance(kmoney, id)
	if id == TREASURY:
		money["treasury"] = v
	elif id == MARKET_TILL:
		money["tills"] = v
	elif _purse_of.has(id):
		var hh: Dictionary = _purse_of[id]
		money["citizens"] = float(money["citizens"]) + v - float(hh.get("purse", 0.0))
		hh["purse"] = v


## M1's mirror check: each field the sim reads equal to its account's balance (a write past `_pay` shows here)
func money_mirror_off() -> Array:
	if kmoney == null:
		return []
	var pairs: Array = [[TREASURY, float(money["treasury"])], [MARKET_TILL, float(money["tills"])]]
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
	for ms_v: Variant in interiors.get("market_stalls"):
		var ms: Dictionary = ms_v
		var g: String = str(ms["good"])
		if float(ms.get("stock_kg", 0.0)) > 0.0:
			stk[g] = float(stk.get(g, 0.0)) + float(ms["stock_kg"])
	return stk


func _shop_unit(g: String) -> float:
	return get_unit_price(g) if BASE_PRICES.has(g) else -1.0


func _shop_item(g: String) -> String:
	return "girder_" + g


## Gördar Market as KTrade's shop: its stalls' stock (kg), prices in hundredths of a Talent a kg at the day's price, its
## till; it buys nothing back
func shop_record(_pid: String = "") -> Dictionary:
	if kmoney == null or interiors == null:
		return {}
	var stk := _market_stock()
	var ln: Dictionary = KTownMoney.shop_lines(stk.keys(), stk, _shop_unit, {"item": _shop_item})
	_shop = KTownMoney.shop_open(kmoney, _shop, {"id": "girder_market", "name": "Gördar Market", "keeper": "the stallholders",
		"till": MARKET_TILL, "currency": CURRENCY, "stock": stk, "prices": ln["prices"], "buys": {}, "room": {}, "items": ln["items"]})
	return _shop


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(30.0)
	return player_inv


## the player's trade as the town's books see it: the stalls give up what was bought (KTrade took it from the shop's
## view of them), the goods left the town's holdings and the player's coin came into the town's money
func book_player_trade(kind: String, good: String, n: int) -> void:
	var coin: float = KTownMoney.trade_coin(_shop, good, n)
	KTownMoney.book_trade(_book_ledger, kind, good, n)
	var left := float(n)
	for ms_v: Variant in interiors.get("market_stalls"):
		var ms: Dictionary = ms_v
		if str(ms["good"]) != good or left <= 0.0:
			continue
		if kind == "buy":
			var t: float = minf(left, float(ms.get("stock_kg", 0.0)))
			ms["stock_kg"] = float(ms.get("stock_kg", 0.0)) - t
			left -= t
		else:
			ms["stock_kg"] = float(ms.get("stock_kg", 0.0)) + left
			left = 0.0
	if kind == "buy":
		money["imported"] = float(money["imported"]) + coin
	elif kind == "sell":
		money["exported"] = float(money["exported"]) + coin
	_mirror(MARKET_TILL)
	metrics["market_sales"] = int(metrics["market_sales"]) + 1


func _book_ledger(col: String, good: String, q: float) -> void:
	(ledger[good] as Dictionary)[col] = float((ledger[good] as Dictionary)[col]) + q


# ---------------------------------------------------------------------------
# 7. Barter, Theft (`KCrime`), `KratorNpcTalk` & `KratorSelectionStatus` APIs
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


func player_steal_from_nearest_hold(pos: Vector3, max_dist: float = 4.5) -> Dictionary:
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
	if ci >= 0 and ci < citizens.size():
		var c: Dictionary = citizens[ci]
		out.append("I live in %s (%s). Right now scrap-iron trades at %.2f T/kg and grain at %.2f T/kg in Gördar Market." % [
			str(c["site_name"]), str(c["role"]), get_unit_price("scrap_iron"), get_unit_price("grain")
		])
	if party_mode_ref != null and party_mode_ref.get("news") != null:
		var kn: RefCounted = party_mode_ref.get("news")
		var holder_id: String = "named_scrap_warden"
		if ci < 0:
			var ni_h: int = (-ci) - 1
			if ni_h >= 0 and ni_h < named_npcs.size():
				holder_id = str(named_npcs[ni_h]["id"])
		var line_s: String = str(kn.call("say", holder_id, maxf(clock_min, 35.0)))
		if line_s != "":
			out.append(line_s)
	return out


func get_talk_actions(ci: int) -> Array[Dictionary]:
	var acts: Array[Dictionary] = [
		{"id": "share_ale", "label": "Share Longcrawler mead (+Disposition)"},
		{"id": "ask_prices", "label": "Ask Gördar market prices & rural mood"},
	]
	if ci < 0:
		var ni: int = (-ci) - 1
		if ni >= 0 and ni < named_npcs.size():
			var bg: String = str(named_npcs[ni].get("barter_good", ""))
			if bg != "":
				acts.append({"id": "barter_" + bg, "label": "Barter 2 kg %s (%.2f T)" % [bg.replace("_", " "), get_unit_price(bg) * 2.0]})
	return acts


func do_talk_action(ci: int, action_id: String) -> String:
	if action_id == "share_ale":
		_consume_world_hold_good("fungus_ale", 0.15, "ale")
		if ci < 0:
			var ni: int = (-ci) - 1
			if ni >= 0 and ni < named_npcs.size():
				named_npcs[ni]["disposition"] = clampf(float(named_npcs[ni].get("disposition", 45.0)) + 12.0, -100.0, 100.0)
				return "%s clinks mugs: 'May the ancient girders stand another thousand years!' (+12 Disposition)" % str(named_npcs[ni]["name"])
		elif ci >= 0 and ci < citizens.size():
			citizens[ci]["disposition"] = clampf(float(citizens[ci].get("disposition", 35.0)) + 12.0, -100.0, 100.0)
			return "%s shares a horn of mead with you (+12 Disposition)." % str(citizens[ci]["name"])
	if action_id == "ask_prices":
		var stage_s: String = "calm"
		if party_mode_ref != null and party_mode_ref.get("unrest_bowl") != null:
			stage_s = str((party_mode_ref.get("unrest_bowl") as RefCounted).call("stage"))
		return "Gördar mood is %s (Happiness %.0f%% · 600 Town + 2,000 Rural). Scrap Iron %.2f T/kg · Grain %.2f T/kg · Hides %.2f T/kg." % [
			stage_s, float(metrics.get("avg_happiness", 82.0)), get_unit_price("scrap_iron"), get_unit_price("grain"), get_unit_price("cured_hides")
		]
	if action_id.begins_with("barter_"):
		var good: String = action_id.trim_prefix("barter_")
		var bres: Dictionary = player_buy_from_market(good, 2.0)
		if bool(bres.get("ok", false)):
			return "Traded 2.0 kg %s for %.2f Talents at Gördar Market weight." % [good.replace("_", " "), float(bres["cost_talents"])]
		return "Market stalls are awaiting the next rural pack-train for %s." % good.replace("_", " ")
	return ""


func build_citizen_selection_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	var c: Dictionary = citizens[ci]
	var hh: Dictionary = households[int(c["hh_id"])]
	var gloss_s: String = str(c.get("name_gloss", ""))
	var cult_s: String = str(c.get("name_culture", "riders"))
	return {
		"kind": "npc",
		"badge": "GÖRDAR REFUGE CITIZEN (600)" if str(c["zone"]) == "town" else "RURAL HAMLET & RANCH NETWORK (2,000)",
		"name": str(c["name"]),
		"subtitle": "%s  ·  %s (%s)" % [str(c["role"]), str(c["site_name"]), cult_s.capitalize()],
		"activity_text": "%s (Happiness %.0f%% · Eff %.2fx)" % [str(c["act"]).capitalize(), float(c["happiness"]), float(metrics.get("worker_efficiency", 1.0))],
		"disposition": float(c["disposition"]),
		"details": [["Name Tongue", cult_s], ["Name Meaning", gloss_s if gloss_s != "" else "—"], ["Tribe", str(c["tribe"]).capitalize()]],
		"heat": {"value": 0.22, "label": "Dense Hyperjungle Vale", "air_c": 32.5, "felt_c": 34.0, "where": "Gördar (-1,386 m, 1.903 atm)"},
		"need_bars": _need_bars(c),
		"household_summary": "Household %s (%d kin, %s) · Pantry: %.1f kg grain, %.1f kg meat, %.1f kg fungus" % [
			str(hh["id"]), (hh["members"] as Array).size(), str(hh["zone"]),
			float((hh["pantry"] as Dictionary).get("grain", 0.0)),
			float((hh["pantry"] as Dictionary).get("roasted_meat", 0.0)),
			float((hh["pantry"] as Dictionary).get("glow_fungus", 0.0)),
		],
	}


func build_selection_status_at(world_pos: Vector3) -> Dictionary:
	for ni: int in range(named_npcs.size()):
		var nd: Dictionary = named_npcs[ni]
		if bool(nd["outdoor"]) and (nd["pos"] as Vector3).distance_to(world_pos) < 3.2:
			return {
				"kind": "npc",
				"badge": "GÖRDAR NOTABLE",
				"name": str(nd["name"]),
				"subtitle": "Girder Scrap-Iron Freeport & Rural Refuge Hub",
				"activity_text": str(nd["act"]).capitalize(),
				"disposition": float(nd.get("disposition", 50.0)),
				"need_bars": _need_bars(nd),
			}
	for si_k: Variant in _slot_bindings.keys():
		var si: int = int(si_k)
		if si >= mini(named_npcs.size(), POOL_NAMED):
			var binfo: Dictionary = _slot_bindings[si]
			var src: Dictionary = binfo["src"]
			if (src["pos"] as Vector3).distance_to(world_pos) < 3.2:
				if bool(binfo["porter"]):
					var pbag: Dictionary = src.get("bag", {})
					var pg: String = str(pbag.keys()[0]) if not pbag.is_empty() else "grain"
					var pkg: float = KTownCarry.load_kg(pbag)
					return {
						"kind": "object",
						"badge": "GÖRDAR RIGGER-HAULER",
						"name": str(src.get("name", "Rigger-Hauler")),
						"subtitle": "In-Transit Tower & Market Logistics",
						"properties": [
							["Cargo", "%s (%.1f kg in transit)" % [pg.replace("_", " "), pkg]],
							["Unit Price", "%.2f Talents / kg" % get_unit_price(pg)],
						],
						"bars": [{"label": pg.capitalize(), "cur": pkg, "max": KTownCarry.CARRY_KG["adult"]}],
					}
				if bool(src.get("is_nomad", false)):
					var arch_lbl: String = "Rooted Vale Band" if str(src.get("archetype", "rooted")) == "rooted" else "Inter-Hub Migratory Band"
					return {
						"kind": "npc",
						"badge": "SKY-ROOST FLYER BAND" if str(src.get("berth_kind", "")) == "canopy_flyer" else "GÖRDAR MIGRATORY BAND",
						"name": str(src["name"]),
						"subtitle": "%s  ·  Home: %s" % [arch_lbl, str(src.get("home_hub", "girder_freeport")).replace("_", " ").capitalize()],
						"activity_text": "%s (%s)" % [str(src["act"]).capitalize(), str(src.get("role", "Rider"))],
						"disposition": float(src.get("disposition", 45.0)),
						"need_bars": _need_bars(src),
					}
				return build_citizen_selection_data(int(src.get("idx", 0)))

	for ms_v: Variant in interiors.get("market_stalls"):
		var ms: Dictionary = ms_v
		if (ms["pos"] as Vector3).distance_to(world_pos) < 3.5:
			var mg: String = str(ms["good"])
			return {
				"kind": "object",
				"badge": "GÖRDAR REGIONAL MARKET STALL",
				"name": "%s Stall (%s)" % [mg.replace("_", " ").capitalize(), str(ms["id"])],
				"subtitle": "Central Market Ring  ·  %s Clan" % str(ms["tribe"]).capitalize(),
				"properties": [
					["Good", mg.replace("_", " ")],
					["Dynamic Price", "%.2f Talents / kg (72h EMA)" % get_unit_price(mg)],
					["Interact", "Walk up & press [E] to barter 2.0 kg"],
				],
				"bars": [{"label": "Stock (kg)", "cur": float(ms.get("stock_kg", 0.0)), "max": float(ms.get("cap_kg", 32.0))}],
			}

	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if (hd["pos"] as Vector3).distance_to(world_pos) < 4.5:
			var bars_a: Array = []
			var st_h: Dictionary = hd["stocks"]
			for gk_v: Variant in st_h.keys():
				var gk: String = str(gk_v)
				bars_a.append({"label": gk.substr(0, 10), "cur": float(st_h[gk]), "max": float(hd["cap_kg"])})
			return {
				"kind": "object",
				"badge": "STORAGE HOLD",
				"name": str(hd["id"]).replace("_", " ").capitalize(),
				"subtitle": "%s Hold (%s) · Conserved Stock" % [str(hd["kind"]).capitalize(), str(hd["zone"]).capitalize()],
				"properties": [["Holds", "%.0f of %.0f kg in %d %s" % [KTownStore.held(hd, _dens).x, float(hd["cap_kg"]), int(hd["bays"]), str(hd["c_kind"]).replace("_", " ")]]],
				"bars": bars_a,
			}

	if arch != null:
		for lr_v: Variant in arch.get("lifts_runtime"):
			var lr: Dictionary = lr_v
			if Vector2(world_pos.x - float(lr["x"]), world_pos.z - float(lr["z"])).length() < 9.0:
				return {
					"kind": "object",
					"badge": "WORKING TOWER CAPSTAN LIFT",
					"name": str(lr["name"]),
					"subtitle": "AnimatableBody3D Lift (`[E]` to Summon or Ride 34.8 m <-> 180.2 m!)",
					"properties": [
						["Cage Elevation", "%+.1f m" % float(lr["cur_y"])],
						["State", str(lr["state"]).capitalize()],
					],
					"bars": [{"label": "Ascent", "cur": float(lr["cur_y"]) - float(lr["y0"]), "max": maxf(1.0, float(lr["y_top"]) - float(lr["y0"]))}],
				}
	return {}
