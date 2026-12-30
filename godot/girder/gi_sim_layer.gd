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
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
## what each works makes: its lines on the shared registry (KTownLines), and where its hands and goods go
const WORKS := preload("res://girder/gi_works.gd")
const KBeast := preload("res://krator/kbeast.gd")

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
const EMBODY_RADIUS: float = 62.0
const EMBODY_RELEASE_RADIUS: float = 84.0
const EMBODY_INTERVAL: float = 0.65

const POOL_NAMED: int = 38
const POOL_CITIZENS: int = 26 # 64 pooled KCharFigure slots (Girder Riggers, Scrap-Wardens, Beast Riders, Assimilated Izani)

const GOODS: Array[String] = [
	"grain", "dried_fish", "roasted_meat", "glow_fungus", "fungus_ale",
	"silk_cloth", "cured_hides", "leather_tack", "lamp_oil",
	"scrap_iron", "bone_spears", "cordage",
	"bread", "fruit", "flour", "salt", "fuelwood", "timber", "tanbark", "raw_hides", "bone", "hemp", "spider_silk", "fodder", "livestock",
]

const FOOD_GOODS: Array[String] = ["bread", "roasted_meat", "fruit", "glow_fungus", "dried_fish", "grain"]
const PERISHABLE_RATE_HR: Dictionary = {
	"roasted_meat": 0.00045,
	"dried_fish": 0.00025,
	"glow_fungus": 0.00035,
	"bread": 0.0020,
	"fruit": 0.0008,
	"raw_hides": 0.0004,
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
	return str(CARGO_VIS_ID.get(good, WORKS.VIS.get(good, "food")))


static func _vis_stocks(stocks: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k_v: Variant in stocks.keys():
		var ks: String = str(k_v)
		if ks == "livestock":
			continue # it stands in the pen, in no crate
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

var layout: RefCounted = null
## the walk graph (krator/sim/town/ktown_walk.gd, RECONCILE.md step 5), loaded from the layout's own nav graph (its rings,
## avenues, tower stairs and galleries, lifts, bridges and country roads): a person given a new place to be walks the
## route there; null where a town keeps its straight walks (_uses_routes)
var walk = null
## a metre of height counts as this many on the flat when finding the graph node nearest a spot (a tower's floors)
const ROUTE_KY := 4.0
## a target this near (on the flat, and within ROUTE_FLAT_DY of height) is walked to straight
const ROUTE_STRAIGHT_M := 12.0
const ROUTE_FLAT_DY := 1.5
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
var _seat_claims: Dictionary = {}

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
		dynamic_prices[g] = _base_price(g)

	_init_holds_and_workshops()
	_init_market_stall_wares()
	_populate_named_citizens_and_households()
	_init_rural_convoys_and_porters()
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
				stocks[g] = float(WORKS.SHELF[g][0 if hkind in ["storehouse", "ranch"] else 1])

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
			"dirty": true,
		}

	var slots: Array = (interiors.get("workstation_slots") as Array).duplicate()
	slots.append_array(_field_slots())
	for ws_v: Variant in slots:
		var ws2: Dictionary = ws_v
		var rec_key: String = WORKS.key_of(str(ws2["trade"]))
		if rec_key == "":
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
		if best_d > DUES_REACH_M:
			# a works out of reach of every hold keeps a crate of its own at its edge (a floor terrace, a hamlet's field)
			best_hid = "hold_" + str(ws2["id"])
			_new_hold(best_hid, "field", wpos + Vector3(WORKS.reach(rec_key) + 1.0, 0.0, 0.0), str(ws2.get("zone", "town")))
		var hd_ref: Dictionary = holds[best_hid]
		for g_o: String in (WORKS.OPENING.get(rec_key, {}) as Dictionary):
			(hd_ref["stocks"] as Dictionary)[g_o] = float((hd_ref["stocks"] as Dictionary).get(g_o, 0.0)) + float(WORKS.OPENING[rec_key][g_o])
		if rec_key in ["beast_handler", "butcher"]:
			hd_ref["pen_m3"] = maxf(float(hd_ref.get("pen_m3", 0.0)), WORKS.KRAAL_M3 if rec_key == "beast_handler" else WORKS.PEN_M3)
		workshops.append({
			"id": str(ws2["id"]),
			"recipe_key": rec_key,
			"pos": wpos,
			"zone": str(ws2.get("zone", "town")),
			"site_id": str(ws2.get("site_id", "")),
			"hold_id": best_hid,
			"lines": [],
			"hours": [],
			"keeps": {},
		})
	# the visiting bands' camp: the town's guest larder at the broker's stand, kept filled by the porters (a band has goods
	# to trade and no coin for the market's dues; the next store it could draw on was over a kilometre off)
	var camp: Dictionary = layout.get("nomad_campground")
	if not camp.is_empty():
		var ep: Vector3 = camp["envoy_pos"]
		var tents: Array = (camp.get("pads", []) as Array).map(func(pd: Dictionary) -> Vector2: return Vector2(pd["pos"].x, pd["pos"].z))
		var lq := _clear_spot(Vector2(ep.x, ep.z), 3.0, tents)
		var larder: Dictionary = _new_hold(CAMP_HOLD, "camp", Vector3(lq.x, ep.y + 0.06, lq.y), "town")
		for g_c: String in WORKS.CAMP_KEEP:
			larder["stocks"][g_c] = float(WORKS.CAMP_KEEP[g_c])


## the two crop terraces of a hamlet, where its farmers work, as works of their own (gi_hamlets_ranches.gd draws them)
func _field_slots() -> Array:
	var out: Array = []
	for hm: Dictionary in (layout.get("hamlets") as Array):
		var hp: Vector3 = hm["pos"]
		for sg: float in [-1.0, 1.0]:
			var p := Vector3(hp.x + sg * 44.0, 0.0, hp.z - 8.0)
			p.y = float(layout.call("terrain_h", p.x, p.z))
			out.append({"id": "ws_field_%s_%s" % [str(hm["id"]), "e" if sg > 0.0 else "w"], "trade": "field", "pos": p, "zone": "rural", "site_id": str(hm["id"])})
	return out


## a hold the sim sets down itself (a field's crate, a gate's yard), drawn like the others
func _new_hold(hid: String, kind: String, pos: Vector3, zone: String) -> Dictionary:
	if zone == "rural" or kind == "yard":
		pos.y = float(layout.call("terrain_h", pos.x, pos.z)) + 0.06
	var nd := Node3D.new()
	nd.name = "Hold_" + hid.validate_node_name()
	nd.position = pos
	add_child(nd)
	holds[hid] = {"id": hid, "kind": kind, "zone": zone, "c_kind": "slatted_crate", "pos": pos, "node": nd, "container": null,
		"culture": "beast_riders", "stocks": {}, "dirty": true}
	return holds[hid]


## metres from a spot to the nearest crop field (0 inside one; INF where the layout has none near)
func _crop_gap(q: Vector2) -> float:
	var out := INF
	if layout.get("farm_cells") is Array:
		for fc: Dictionary in layout.get("farm_cells"):
			if Vector2(float(fc["x"]), float(fc["z"])).distance_to(q) > 80.0:
				continue
			var cp := PackedVector2Array(fc["corners"])
			if Geometry2D.is_point_in_polygon(q, cp):
				return 0.0
			for ci: int in range(cp.size()):
				out = minf(out, Geometry2D.get_closest_point_to_segment(q, cp[ci], cp[(ci + 1) % cp.size()]).distance_to(q))
	return out


func _road_gap(q: Vector2) -> float:
	var out := INF
	for tr: Dictionary in (layout.get("ground_trails") as Array):
		var pts: Array = tr["pts"]
		for i: int in range(pts.size() - 1):
			out = minf(out, Geometry2D.get_closest_point_to_segment(q, pts[i], pts[i + 1]).distance_to(q))
	return out


## open ground for a yard's crates near `at`: the nearest spot past `r0` metres of it that stands YARD_CLEAR_M off every
## bed, works and hold (a house is round its beds) and off `more`, 4.5 m off the roads, off the crops and out of the water; failing
## that, the clearest there is
func _clear_spot(at: Vector2, r0: float, more: Array = [], r_max: float = 30.0) -> Vector2:
	var near: Array = []
	for list: Array in [interiors.get("bed_slots"), interiors.get("workstation_slots"), holds.values()]:
		for e: Dictionary in list:
			var p: Vector3 = e["pos"]
			if Vector2(p.x, p.z).distance_to(at) < 60.0:
				near.append(Vector2(p.x, p.z))
	near.append_array(more)
	var segs: Array = []
	for tr: Dictionary in (layout.get("ground_trails") as Array):
		var pts: Array = tr["pts"]
		for i: int in range(pts.size() - 1):
			if Geometry2D.get_closest_point_to_segment(at, pts[i], pts[i + 1]).distance_to(at) < 45.0:
				segs.append([pts[i], pts[i + 1]])
	var best := at + Vector2(6.0, 6.0)
	var bc := -INF
	for ring: int in range(9):
		var r: float = r0 + float(ring) * 3.0
		if r > r_max:
			break
		for k: int in range(16):
			var q := at + Vector2.from_angle(TAU * float(k) / 16.0) * r
			var clear := INF
			for n: Vector2 in near:
				clear = minf(clear, n.distance_to(q))
			for sg: Array in segs:
				if Geometry2D.get_closest_point_to_segment(q, sg[0], sg[1]).distance_to(q) < 4.5:
					clear = minf(clear, 0.0)
			var off := _crop_gap(q)
			if off < YARD_CROP_M:
				clear = minf(clear, off)
			if layout.has_method("river_near"):
				var rv: Vector2 = layout.call("river_near", q.x, q.y)
				if rv.x < float(layout.call("river_half_at", rv.y)) + 4.0:
					clear = minf(clear, 0.0)
			if clear >= YARD_CLEAR_M:
				return q
			if clear > bc:
				bc = clear
				best = q
	return best


func _can_deposit_into_hold(hd: Dictionary, good: String, add_kg: float) -> bool:
	if not GOODS.has(good):
		return false
	if _room(hd, good) + 1e-6 < add_kg:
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
	var row := {}
	for st_v: Variant in interiors.get("market_stalls"):
		var st: Dictionary = st_v
		var g: String = str(st["good"])
		row[g] = int(row.get(g, 0)) + 1
		if int(row[g]) == 3 and WORKS.STALL_SWAP.has(g):
			st["good"] = str(WORKS.STALL_SWAP[g])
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
		named_defs.append({
			"id": "named_lift_master_%d" % li,
			"name": "Capstan-Master #%d · %s" % [li + 1, str(lf["name"])],
			"people": "beast_riders",
			"tier": "girder_ruin_rigger",
			"body": "mpfb_male" if li % 2 == 0 else "mpfb_female",
			"pos": Vector3(float(lf["x"]) + float(lf["ox"]) * 4.5, float(lf["y0"]), float(lf["z"]) + 3.2),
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
				"pos": (pd_e["pos"] as Vector3) + Vector3(0.0, 0.0, 3.2),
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

	for ci: int in range(POPULATION_TARGET):
		var hhi_c: int = ci / hh_size
		var hh_mem_i: int = ci % hh_size
		var hh_d: Dictionary = households[hhi_c]
		(hh_d["members"] as Array).append(ci)
		var is_town: bool = ci < POP_TOWN_TARGET
		var shift: int = 2 if (hhi_c % 12 == 11) else (1 if (hhi_c % 4 == 3) else 0)

		var bed_d: Dictionary
		var work_pos: Vector3
		var work_pos_b: Vector3
		var social_pos: Vector3
		var refuge_pos := Vector3(cos(float(ci) * 0.41) * (45.0 + float(ci % 90)), 34.6, sin(float(ci) * 0.41) * (45.0 + float(ci % 90)))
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
				var ms_c: Dictionary = m_stalls[ci % m_stalls.size()]
				var ma_t: float = float(ci) * 0.85
				work_pos = (ms_c["pos"] as Vector3) + Vector3(cos(ma_t) * 1.6, 0.0, sin(ma_t) * 1.5)
				var ms_b: Dictionary = m_stalls[(ci + 3) % m_stalls.size()]
				work_pos_b = (ms_b["pos"] as Vector3) + Vector3(-1.4, 0.0, 1.4)
				role_s = "Market Trader"
				trade_key = "market"
			else:
				var tws: Dictionary = town_ws[ci % town_ws.size()]
				var tw_raw: String = str(tws.get("trade", "scrap_smith"))
				var ja: float = float(ci) * 1.13
				var jr: float = 1.2 + float(ci % 3) * 1.1
				work_pos = (tws["pos"] as Vector3) + Vector3(cos(ja) * jr, 0.0, sin(ja) * jr)
				var tws_b: Dictionary = town_ws[(ci + 2) % town_ws.size()]
				work_pos_b = (tws_b["pos"] as Vector3) + Vector3(sin(ja) * 1.8, 0.0, cos(ja) * 1.8)
				if absf(work_pos_b.y - work_pos.y) > 2.5:
					work_pos_b = work_pos + Vector3(cos(ja + 1.8) * 6.5, 0.0, sin(ja + 1.8) * 6.5)
				role_s = tw_raw.replace("_", " ").capitalize()
				trade_key = "smith" if tw_raw.contains("smith") else ("salvage" if tw_raw.contains("salvage") else ("farm" if tw_raw.contains("farm") or tw_raw.contains("fungus") else "craft"))
			if ci % 4 == 0 and not c_seats.is_empty():
				social_pos = (c_seats[ci % c_seats.size()] as Dictionary)["pos"]
			else:
				social_pos = Vector3(cos(float(ci) * 0.63) * (24.0 + float(ci % 18)), 34.6, sin(float(ci) * 0.63) * (24.0 + float(ci % 18)))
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
					var side_f: float = -1.0 if (site_used % 2 == 0) else 1.0
					var row_z: float = -4.0 + float((site_used / 2) % 3) * 4.0
					var row_x0: float = lerpf(-5.8, 5.8, MRLayout.hash2_i(ci, 19))
					var row_x1: float = clampf(-row_x0 + lerpf(-2.0, 2.0, MRLayout.hash2_i(ci, 23)), -6.0, 6.0)
					work_pos = Vector3(sp_base.x + side_f * 44.0 + row_x0, 0.0, sp_base.z - 8.0 + row_z)
					work_pos_b = Vector3(sp_base.x + side_f * 44.0 + row_x1, 0.0, sp_base.z - 8.0 + (-4.0 + float(((site_used / 2) + 1) % 3) * 4.0))
					role_s = "Terrace Farmer & Orchardist"
					trade_key = "farm"
				elif h_task <= 3 and not site_ws_list.is_empty():
					# Work at the hamlet's craft workshops, smithies, looms & mills, shuttling to the workshop hold!
					var sw_d: Dictionary = site_ws_list[site_used % site_ws_list.size()]
					var sw_tr: String = str(sw_d.get("trade", "weaver"))
					var sw_ang: float = float(site_used) * 1.37
					work_pos = (sw_d["pos"] as Vector3) + Vector3(cos(sw_ang) * 2.2, 0.0, sin(sw_ang) * 2.2)
					var sw_b: Dictionary = site_ws_list[(site_used + 1) % site_ws_list.size()]
					work_pos_b = (sw_b["pos"] as Vector3) + Vector3(3.0, 0.0, -1.5)
					role_s = "Hamlet " + sw_tr.replace("_", " ").capitalize()
					trade_key = "smith" if sw_tr.contains("smith") else ("farm" if sw_tr.contains("farm") else "craft")
				else:
					# Timber / charcoal / granary haul circuit between outer woodyard & workshop holds!
					var out_a: float = float(site_used) * 0.79
					work_pos = sp_base + Vector3(cos(out_a) * 28.0, 0.0, sin(out_a) * 22.0)
					work_pos_b = (site_ws_list[0]["pos"] as Vector3) if not site_ws_list.is_empty() else (sp_base + Vector3(12.0, 0.0, -10.0))
					role_s = "Charcoal & Timber Hauler"
					trade_key = "salvage"
			else:
				ranch_cnt += 1
				var kraal_c := sp_base + Vector3(0.0, 0.0, 10.0)
				var barn_f := sp_base + Vector3(0.0, 0.0, -15.5)
				var r_task: int = site_used % 4
				if r_task <= 1:
					# Tend watering & fodder troughs (`kraal_c + (±11, -8)`) and kraal perimeter!
					var tr_sg: float = -1.0 if (site_used % 2 == 0) else 1.0
					work_pos = kraal_c + Vector3(tr_sg * (9.5 + lerpf(-2.4, 2.4, MRLayout.hash2_i(ci, 29))), 0.0, -8.5 + lerpf(-1.8, 2.2, MRLayout.hash2_i(ci, 31)))
					work_pos_b = barn_f + Vector3(tr_sg * 5.5, 0.0, 2.5)
					role_s = "Beast-Ranch Herder"
					trade_key = "herd"
				elif r_task == 2:
					# Harness & hide-curing work along the Great Byre / Barn apron!
					work_pos = barn_f + Vector3(lerpf(-8.5, 8.5, MRLayout.hash2_i(ci, 37)), 0.0, lerpf(-2.0, 3.5, MRLayout.hash2_i(ci, 41)))
					work_pos_b = kraal_c + Vector3(lerpf(-8.0, 8.0, MRLayout.hash2_i(ci, 43)), 0.0, -10.5)
					role_s = "Byre Saddler & Rancher"
					trade_key = "craft"
				else:
					# Pasture fence & fodder maintenance around the outer kraal rails
					var fa_r: float = float(site_used) * 0.93
					work_pos = kraal_c + Vector3(cos(fa_r) * 19.5, 0.0, sin(fa_r) * 14.5)
					work_pos_b = barn_f + Vector3(6.5, 0.0, 4.0)
					role_s = "Kraal Warden & Drover"
					trade_key = "herd"
			var site_beds: Array = rural_beds_by_site.get(rsite_id, [])
			bed_d = (site_beds[(site_used - 1) % site_beds.size()] as Dictionary) if not site_beds.is_empty() else rural_beds[(ci - POP_TOWN_TARGET) % rural_beds.size()]
			if hh_mem_i == 0:
				# the household's pantry is at its first member's home
				hh_d["home_pos"] = bed_d["pos"] as Vector3
			work_pos.y = float(layout.call("terrain_h", work_pos.x, work_pos.z))
			work_pos_b.y = float(layout.call("terrain_h", work_pos_b.x, work_pos_b.z))
			# Every 5th rural resident visits Gördar's central market plaza during market/social hours!
			if ci % 5 == 0 and not m_stalls.is_empty():
				var ms_v: Dictionary = m_stalls[ci % m_stalls.size()]
				social_pos = (ms_v["pos"] as Vector3) + Vector3(-1.5, 0.0, 1.5)
			else:
				social_pos = sp_base + Vector3(lerpf(-10.0, 10.0, MRLayout.hash2_i(ci, 47)), 0.0, lerpf(-9.0, 9.0, MRLayout.hash2_i(ci, 59)))
				social_pos.y = float(layout.call("terrain_h", social_pos.x, social_pos.z))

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
			"work_pos_b": work_pos_b,
			"social_pos": social_pos,
			"refuge_pos": refuge_pos,
			"pos": work_pos,
			"yaw": atan2(work_pos_b.x - work_pos.x, work_pos_b.z - work_pos.z),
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

	metrics["population"] = citizens.size()
	metrics["town_pop"] = town_cnt
	metrics["rural_pop"] = rural_cnt
	metrics["hamlets_pop"] = hamlet_cnt
	metrics["ranches_pop"] = ranch_cnt
	metrics["izani_assimilated_count"] = izani_cnt
	metrics["households"] = households.size()
	metrics["town_households"] = town_hh_cnt
	metrics["rural_households"] = rural_hh_cnt


# ---------------------------------------------------------------------------
# 3. Rural-to-Market Pack Convoys (`6`) & Town/Lift Porters (`16`) — Conserved `in_transit`!
# ---------------------------------------------------------------------------
func _init_rural_convoys_and_porters() -> void:
	convoys.clear()
	town_porters.clear()

	var conv_grp := Node3D.new()
	conv_grp.name = "RuralToMarketPackConvoys"
	add_child(conv_grp)

	var ti := 0
	for rt: Dictionary in _train_routes():
		var poly: PackedVector2Array = rt["poly"]
		var cum := PackedFloat32Array([0.0])
		for pi: int in range(1, poly.size()):
			cum.append(cum[pi - 1] + poly[pi].distance_to(poly[pi - 1]))
		var total_l: float = cum[cum.size() - 1]
		var sp_k: String = "br_jungle_mammoth" if ti == 0 else ("br_threehorn_tricorn" if ti == 2 else "br_draught_millipede")
		var tack_a: Array = ["Slot_Tack_TimberHaul"] if ti == 0 else (["Slot_Tack_BatteringProw"] if ti == 2 else ["Slot_Tack_LongcrawlerPanniers"])
		var units: Array[Dictionary] = []
		for bi: int in range(2):
			var frec: Dictionary = fauna_stations.call("spawn_convoy_beast", sp_k, tack_a) if fauna_stations != null else {}
			if frec.is_empty():
				continue
			var broot: Node3D = frec["root"]
			conv_grp.add_child(broot)
			units.append({"n": units.size(), "rec": frec, "root": broot, "pack_y": _back_y(sp_k, broot)})
		if units.is_empty():
			continue
		# its stops: the gate's yard, each site it calls at (the holds within the drovers' reach, a yard where there is none)
		var head0: float = CONVOY_HEADWAY_M * 2.5
		var p0: Dictionary = _sample_poly(poly, cum, head0)
		var side := Vector2(-(p0["dir"] as Vector2).y, (p0["dir"] as Vector2).x) * 8.0
		var yp: Vector2 = _clear_spot((p0["pos"] as Vector2) + side, 0.0, [], 3.0)
		if _crop_gap(yp) < YARD_CROP_M:
			# (fields on that side: anywhere round the stop, by the road's edge if it must)
			var gap := _crop_gap(yp)
			for a_i: int in range(48):
				for yr: float in [5.0, 6.0, 7.0, 8.0, YARD_REACH_M]:
					var q: Vector2 = (p0["pos"] as Vector2) + Vector2.from_angle(TAU * float(a_i) / 48.0) * yr
					if minf(_crop_gap(q), YARD_CROP_M) > gap and _road_gap(q) > 3.5:
						gap = minf(_crop_gap(q), YARD_CROP_M)
						yp = q
		var yid := "hold_yard_%d" % ti
		_new_hold(yid, "yard", Vector3(yp.x, 0.0, yp.y), "town")["pen_m3"] = WORKS.PEN_M3
		var stops: Array = [{"s": head0, "town": true, "abroad": false, "turn": true, "holds": [yid], "site_holds": []}]
		for sp: Dictionary in rt["stops"]:
			var at: Vector2 = sp["at"]
			var s_at: float = clampf(float(cum[int(sp["i"])]), head0 + 1.0, total_l)
			var near: Array = []
			var all: Array = []
			for hid: String in holds:
				var hp: Vector3 = holds[hid]["pos"]
				if str(holds[hid]["zone"]) != "rural" or hid.begins_with("hold_yard"):
					continue
				if Vector2(hp.x, hp.z).distance_to(sp["centre"] as Vector2) < WORKS.SITE_NEAR_M:
					all.append(hid)
			# (the site's people bring what it sends to a yard by the road, the drovers load only from there: `_plan_site`)
			if not all.is_empty():
				var rid := "hold_yard_%d_%d" % [ti, stops.size()]
				var yq := _clear_spot(at, 8.5, [], YARD_REACH_M)
				_new_hold(rid, "yard", Vector3(yq.x, 0.0, yq.y), "rural")["pen_m3"] = WORKS.PEN_M3
				near.append(rid)
				all.append(rid)
			var si: int = int(sp["i"])
			stops.append({"s": s_at, "town": false, "turn": si >= poly.size() - 1 or poly[si + 1].distance_to(poly[si - 1]) < 0.1, "abroad": bool(sp["abroad"]), "holds": near, "site_holds": all, "site": str(sp["id"])})
		convoys.append({
			"id": "gi_convoy_%d" % ti,
			"poly": poly,
			"cum": cum,
			"len": total_l,
			"head_s": maxf(head0, total_l * (0.35 + 0.13 * float(ti % 4))),
			"dir": 1.0,
			"dir_was": 1.0,
			"turn": false,
			"next": 1,
			"wait": 0.0,
			"stops": stops,
			"yard": yid,
			"load": {},
			"cap_kg": 0.0,
			"units": units,
		})
		var cv_n: Dictionary = convoys[convoys.size() - 1]
		while int(cv_n["next"]) < stops.size() - 1 and float(stops[int(cv_n["next"])]["s"]) < float(cv_n["head_s"]):
			cv_n["next"] = int(cv_n["next"]) + 1
		ti += 1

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
			"sex": str(p_nrec["sex"]),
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


## the pack trains' ways: the country's trails joined into one graph where they meet; from each gate (the point of a
## connected piece nearest the town) out along each branch, calling at every hamlet and ranch it reaches and back the
## same way; a branch past TOUR_MAX_M gets a train a site -> [{poly, stops: [{id, i (its index on the poly), at, centre, abroad}]}]
func _train_routes() -> Array:
	var pts: Array[Vector2] = []
	var nb: Array = []
	var node_at := func(p: Vector2) -> int:
		for i: int in range(pts.size()):
			if pts[i].distance_to(p) < 6.0:
				return i
		pts.append(p)
		nb.append([])
		return pts.size() - 1
	var roots: Array = []
	for tr: Dictionary in (layout.get("ground_trails") as Array):
		var prev := -1
		for q: Vector2 in (tr["pts"] as Array):
			var n: int = node_at.call(q)
			if prev >= 0 and prev != n and not (nb[prev] as Array).has(n):
				(nb[prev] as Array).append(n)
				(nb[n] as Array).append(prev)
			prev = n
	# each connected piece's node nearest the town, and the shortest ways out from it
	var parent := {}
	var dist := {}
	var seen := {}
	for i0: int in range(pts.size()):
		if seen.has(i0):
			continue
		var comp: Array = [i0]
		seen[i0] = true
		var ix := 0
		while ix < comp.size():
			for m: int in nb[int(comp[ix])]:
				if not seen.has(m):
					seen[m] = true
					comp.append(m)
			ix += 1
		var r: int = comp[0]
		for n2: int in comp:
			if pts[n2].length() < pts[r].length():
				r = n2
		roots.append(r)
		parent[r] = -1
		dist[r] = 0.0
		var open: Array = [r]
		while not open.is_empty():
			var bi := 0
			for oi: int in range(open.size()):
				if float(dist[open[oi]]) < float(dist[open[bi]]):
					bi = oi
			var u: int = open.pop_at(bi)
			for v: int in nb[u]:
				var dv: float = float(dist[u]) + pts[u].distance_to(pts[v])
				if not dist.has(v) or dv < float(dist[v]) - 1e-6:
					dist[v] = dv
					parent[v] = u
					if not open.has(v):
						open.append(v)
	var sites: Array = []
	for sd: Dictionary in ((layout.get("hamlets") as Array) + (layout.get("ranches") as Array)):
		var sp3: Vector3 = sd["pos"]
		sites.append({"id": str(sd["id"]), "centre": Vector2(sp3.x, sp3.z), "abroad": str(sd["id"]).contains("talia_ford")})
	for tr2: Dictionary in (layout.get("ground_trails") as Array):
		if str(tr2["id"]) == "road_forest":
			sites.append({"id": "forest_road", "centre": (tr2["pts"] as Array).back(), "abroad": true})
	var branch := {}
	for sd2: Dictionary in sites:
		var bn := -1
		for n3: int in range(pts.size()):
			if pts[n3].distance_to(sd2["centre"] as Vector2) < WORKS.SITE_NEAR_M and (bn < 0 or pts[n3].distance_to(sd2["centre"]) < pts[bn].distance_to(sd2["centre"])):
				bn = n3
		if bn < 0:
			continue
		sd2["node"] = bn
		var way: Array = [bn]
		while int(parent[way[0]]) >= 0:
			way.push_front(parent[way[0]])
		if way.size() < 2:
			continue
		sd2["way"] = way
		var bk := "%d>%d" % [int(way[0]), int(way[1])]
		if not branch.has(bk):
			branch[bk] = []
		(branch[bk] as Array).append(sd2)
	var out: Array = []
	for bk2: String in branch:
		var list: Array = branch[bk2]
		var tour: Dictionary = _tour(list, pts)
		if float(tour["len"]) <= WORKS.TOUR_MAX_M or list.size() == 1:
			out.append(tour)
		else:
			for one: Dictionary in list:
				out.append(_tour([one], pts))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (int(a["rank"]) * 100000.0 + float(a["len"])) < (int(b["rank"]) * 100000.0 + float(b["len"])))
	return out.slice(0, WORKS.TRAINS_MAX)


## one train's way through `list`'s sites: to the first, back to where the ways part, on to the next
func _tour(list: Array, pts: Array[Vector2]) -> Dictionary:
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["way"]) < str(b["way"]))
	var ids: Array = (list[0]["way"] as Array).duplicate()
	var stops: Array = [[list[0], ids.size() - 1]]
	for k: int in range(1, list.size()):
		var wa: Array = list[k - 1]["way"]
		var wb: Array = list[k]["way"]
		var same := 0
		while same < wa.size() and same < wb.size() and wa[same] == wb[same]:
			same += 1
		for bk: int in range(wa.size() - 2, same - 2, -1):
			ids.append(wa[bk])
		for fw: int in range(same, wb.size()):
			ids.append(wb[fw])
		stops.append([list[k], ids.size() - 1])
	var poly := PackedVector2Array()
	var l := 0.0
	for n: int in ids:
		if poly.size() > 0:
			l += pts[n].distance_to(poly[poly.size() - 1])
		poly.append(pts[n])
	var out: Array = []
	var rank := 1
	for e: Array in stops:
		out.append({"id": e[0]["id"], "i": e[1], "at": poly[int(e[1])], "centre": e[0]["centre"], "abroad": e[0]["abroad"]})
		if bool(e[0]["abroad"]):
			rank = 0
	return {"poly": poly, "stops": out, "len": l, "rank": rank}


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
	for cv: Dictionary in convoys:
		sum_kg += float((cv["load"] as Dictionary).get(good, 0.0))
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
		var base_p: float = _base_price(g)
		var tgt: float = maxf(20.0, float(target_stock.get(g, 100.0)))
		var cur_ema: float = maxf(10.0, float(stock_ema_72h.get(g, tgt)))
		var scarcity: float = clampf(pow(tgt / cur_ema, 0.55), 0.70, 1.65)
		dynamic_prices[g] = snappedf(base_p * scarcity * news_bias, 0.01)


func _base_price(good: String) -> float:
	return float(BASE_PRICES.get(good, WORKS.PRICE.get(good, 1.0)))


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
		var soc_p: Vector3 = camp_pos + fwd_v * 3.0 + right_v * (float(mi - 1.5) * 1.35)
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
	if needs_m != null:
		for m_v: Variant in (nhh["members"] as Array):
			_host_person(nomad_members[int(m_v)], "nomad", nhh, 300000 + int(m_v))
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
	var right_v := Vector3(cos(camp_yaw), 0.0, -sin(camp_yaw))
	var fwd_v := Vector3(sin(camp_yaw), 0.0, cos(camp_yaw))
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
		var bed_off: Vector3 = right_v * (float(mi - 1.5) * 0.85) - fwd_v * 0.45 + Vector3(0.0, 0.08, 0.0)
		nm["bed_pos"] = camp_pos + bed_off
		nm["bed_yaw"] = camp_yaw
		var duty_p: Vector3 = camp_pos + fwd_v * 2.8
		if mi == 1:
			duty_p = mount_pos
		elif mi == 2:
			duty_p = market_pos
		elif mi == 3:
			duty_p = camp_pos + fwd_v * 4.0 + right_v * 2.2
		nm["work_pos"] = duty_p
		nm["social_pos"] = camp_pos + fwd_v * 3.0 + right_v * (float(mi - 1.5) * 1.35)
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
	nhh["home_pos"] = camp_pos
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
	var hr: float = fposmod(clock_min / 60.0, 24.0)
	var eff_mult: float = clampf(float(metrics.get("worker_efficiency", 1.0)), 0.65, 1.15)

	# 1. The works make, each only while a hand is at its post (KTownWork: arrived and at WORK), every WORK_STEP_MIN
	_work_acc += dt_m
	if fposmod(clock_min + 1e-6, WORK_STEP_MIN) < dt_m or _work_acc >= WORK_STEP_MIN * 2.0:
		_run_works(_work_acc, eff_mult, hr)
		_work_acc = 0.0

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


## the works' stretch: what waited out its hold comes out, then each works' hands go to its lines (`_man_lines`) and
## KTownLines.run works each on the registry's recipe, at the governor's k and the town's mean efficiency
func _run_works(dt_m: float, eff: float, hr: float) -> void:
	var now_h := clock_min / 60.0
	for hid_k: Variant in holds:
		var hd0: Dictionary = holds[hid_k]
		if (hd0["hold"] as Array).is_empty():
			continue
		var due: Dictionary = KTownLines.come_due(hd0, now_h)
		for g0: String in due:
			_book_made(hd0, g0, float(due[g0]))
	var hands_at := {}
	for p_c: Dictionary in host_people():
		if str(p_c["act"]) == "WORK" and str(p_c["phase"]) == "do" and str(p_c["place"]) != "" and not bool(p_c.get("moving", false)) and float(p_c.get("t_end", INF)) > clock_min + 1.0:
			if not hands_at.has(str(p_c["place"])):
				hands_at[str(p_c["place"])] = []
			(hands_at[str(p_c["place"])] as Array).append(p_c["pos"] as Vector3)
	var space := {"light": hr < 5.5 or hr > 19.5, "night": hr < 5.5 or hr > 19.5}
	for ws: Dictionary in workshops:
		var hands: Array = hands_at.get(str(ws["id"]), [])
		if hands.is_empty() or (ws["lines"] as Array).is_empty():
			continue
		var hd: Dictionary = holds[str(ws["hold_id"])]
		for hp: Vector3 in hands:
			if hp.distance_to(hd["pos"] as Vector3) <= DUES_REACH_M:
				_pay_dues(hd)
				break
		var on: Array = _man_lines(ws, hands.size(), dt_m / 60.0)
		for li: int in range(on.size()):
			if int(on[li]) <= 0:
				continue
			var ln: Dictionary = ws["lines"][li]
			var left := {}
			for g: String in ((ln["rc"] as Dictionary)["out"] as Dictionary):
				var most: float = float(WORKS.MADE_MAX.get(g, float(hd["gen_m3"]) * 0.5 * _density(g)))
				left[g] = maxf(0.0, minf(most - float((hd["stock"] as Dictionary).get(g, 0.0)), _room(hd, g)))
			var r: Dictionary = KTownLines.run({"stock": hd["stock"], "hold": hd["hold"], "lines": [ln], "cap_kg": hd["cap_kg"], "cap_m3": hd["cap_m3"]},
				int(on[li]), {"now_h": now_h, "dt_h": dt_m / 60.0, "k": float(gov_k.get(str(ln["rid"]), 1.0)) * eff, "space": space,
				"table": _reg.call("table"), "dens": _dens, "left": left, "short": metrics["line_short"], "diag": metrics["line_diag"]})
			for g2: String in (r["used"] as Dictionary):
				if g2 != "water":
					(ledger[g2] as Dictionary)["consumed"] = float((ledger[g2] as Dictionary)["consumed"]) + float(r["used"][g2])
			for g3: String in (r["made"] as Dictionary):
				if g3 != "water":
					_book_made(hd, g3, float(r["made"][g3]))
			hd["dirty"] = true


func _book_made(hd: Dictionary, g: String, kg: float) -> void:
	(ledger[g] as Dictionary)["produced"] = float((ledger[g] as Dictionary)["produced"]) + kg
	metrics["produced_kg"] = float(metrics["produced_kg"]) + kg
	hd["dirty"] = true


## the hands present over a works' lines: each to the line furthest behind its share of the hours so far, a line's share
## its weight times what the governor asks of it (one hand alone goes round them all) -> [n a line]
func _man_lines(ws: Dictionary, n: int, dt_h: float) -> Array:
	var lines: Array = ws["lines"]
	var hours: Array = ws["hours"]
	var on: Array = []
	var want: Array = []
	var sum := 0.0
	for li: int in range(lines.size()):
		on.append(0)
		var w: float = float(lines[li]["weight"]) * float(gov_k.get(str(lines[li]["rid"]), 1.0))
		want.append(w)
		sum += w
		hours[li] = float(hours[li]) * exp(-dt_h / 24.0)
	for _k: int in range(n):
		var best := 0
		var bv := INF
		for li2: int in range(lines.size()):
			var v: float = (float(hours[li2]) + 0.5 * dt_h) / maxf(float(want[li2]) / maxf(sum, 1e-6), 1e-4)
			if v < bv:
				bv = v
				best = li2
		on[best] = int(on[best]) + 1
		hours[best] = float(hours[best]) + dt_h
	return on


## the room a hold has for a good, its waiting vats counted in
func _room(hd: Dictionary, g: String) -> float:
	var r: float = KTownStore.room_for(hd, g, _dens)
	if not (hd.get("hold", []) as Array).is_empty() and g != "livestock":
		r -= KTownWork.hold_held(hd["hold"], _dens).y * _density(g)
	return maxf(0.0, r)


## the hour's look: how hard each recipe is worked (KTownGovern on the town's books), by good over the whole town
func _govern_hour() -> void:
	var tot := {"made": {}, "used": {}, "exported": {}, "imported": {}, "spoiled": {}}
	var pos := {}
	for g: String in GOODS:
		var L: Dictionary = ledger[g]
		tot["made"][g] = float(L["produced"])
		tot["used"][g] = float(L["consumed"])
		tot["exported"][g] = float(L["exported"])
		tot["imported"][g] = float(L["imported"])
		tot["spoiled"][g] = float(L["spoiled"])
		pos[g] = 0.0
	for hid: Variant in holds:
		var st: Dictionary = holds[hid]["stock"]
		for g2: Variant in st:
			pos[g2] = float(pos[g2]) + float(st[g2])
		for b: Dictionary in (holds[hid]["hold"] as Array):
			for g3: String in (b["out"] as Dictionary):
				pos[g3] = float(pos[g3]) + float(b["out"][g3])
	for sl: Dictionary in _stalls_all():
		pos[str(sl["good"])] = float(pos[str(sl["good"])]) + float(sl.get("stock_kg", 0.0))
	for cv: Dictionary in convoys:
		for g4: String in (cv["load"] as Dictionary):
			pos[g4] = float(pos[g4]) + float(cv["load"][g4])
	books.call("observe", clock_min, tot)
	gov_k = governor.call("look", clock_min, books, _gov_recipes, _gov_inputs, func(g5: Variant) -> float: return float(pos.get(g5, 0.0)))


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

	_govern_hour()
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


static func _sample_poly(poly: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Dictionary:
	for i: int in range(cum.size() - 1):
		if cum[i + 1] >= s or i == cum.size() - 2:
			var l: float = maxf(0.05, cum[i + 1] - cum[i])
			var u: float = clampf((s - cum[i]) / l, 0.0, 1.0)
			var p: Vector2 = poly[i].lerp(poly[i + 1], u)
			var d: Vector2 = (poly[i + 1] - poly[i]).normalized()
			return {"pos": p, "dir": d}
	return {"pos": poly[0], "dir": Vector2.RIGHT}


func _step_convoys_sim(dt_m: float) -> void:
	var min_sep: float = 999.0
	for cv: Dictionary in convoys:
		var total_l: float = float(cv["len"])
		var s: float = float(cv["head_s"])
		if float(cv["wait"]) > 0.0:
			cv["wait"] = float(cv["wait"]) - dt_m
			if float(cv["wait"]) <= 0.0 and bool(cv["turn"]):
				# it turns back the way it came: the hind beast leads now, the lead beast stands last
				cv["turn"] = false
				(cv["units"] as Array).reverse()
				s = clampf(s + float(cv["dir"]) * CONVOY_HEADWAY_M * float((cv["units"] as Array).size() - 1), 0.0, total_l)
		else:
			var stops: Array = cv["stops"]
			var to: float = float(stops[int(cv["next"])]["s"])
			s = move_toward(s, to, CONVOY_M_SIM_MIN * dt_m)
			if absf(s - to) < 0.01:
				_train_stop(cv, stops[int(cv["next"])])
				cv["turn"] = bool(stops[int(cv["next"])]["turn"])
				cv["wait"] = WORKS.TRAIN_DWELL_MIN
				if int(cv["next"]) == stops.size() - 1:
					cv["dir"] = -1.0
				elif int(cv["next"]) == 0:
					cv["dir"] = 1.0
				cv["next"] = int(cv["next"]) + int(cv["dir"])
		if not bool(cv["turn"]):
			cv["dir_was"] = cv["dir"]
		cv["head_s"] = s

		var units: Array = cv["units"]
		var prev_p := Vector2(1e9, 1e9)
		for ui: int in range(units.size()):
			var us: float = clampf(s - float(cv["dir_was"]) * float(ui) * CONVOY_HEADWAY_M, 0.0, total_l)
			var pose: Dictionary = _sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, us)
			var p2: Vector2 = pose["pos"]
			if ui > 0:
				min_sep = minf(min_sep, p2.distance_to(prev_p))
			prev_p = p2
	if min_sep < 900.0:
		metrics["min_veh_sep"] = min_sep


## what a train's panniers hold of a good, kg (the parcel bed its beasts are drawn with)
func _bed_kg(cv: Dictionary, g: String) -> float:
	if not _bed_memo.has(g):
		_bed_memo[g] = item_catalog.cargo_bed_kg(_vis_good(g), TRAIN_BED, 1, TRAIN_BED_H) if item_catalog != null else 24.0
	return maxf(1.0, float(_bed_memo[g])) * float((cv["units"] as Array).size())


## the room its panniers have left for a good: each good's share of a full bed summed; livestock walks behind, on its lead
func _train_room(cv: Dictionary, g: String) -> float:
	var ld: Dictionary = cv["load"]
	if g == "livestock":
		return maxf(0.0, WORKS.TRAIN_LED_KG - float(ld.get(g, 0.0)))
	var full := 0.0
	for g2: String in ld:
		if g2 != "livestock":
			full += float(ld[g2]) / _bed_kg(cv, g2)
	return maxf(0.0, 1.0 - full) * _bed_kg(cv, g)


## what a stop's works and people want of a good, kg: the works' keeps and the site's own table, less what its holds have
func _stop_want(sp: Dictionary, g: String) -> float:
	var need := 0.0
	var have := 0.0
	for hid: String in (sp["site_holds"] as Array):
		need += float((_keeps.get(hid, {}) as Dictionary).get(g, 0.0))
		have += float((holds[hid]["stocks"] as Dictionary).get(g, 0.0))
	need += float(WORKS.SITE_KEEP.get(g, 0.0))
	return need - have


## the drovers at a stop: what it lacks set down (everything at the gate's yard), then the panniers filled: at the gate
## with what the train's sites want and the road's exports, at a site with what it has over its own needs
func _train_stop(cv: Dictionary, sp: Dictionary) -> void:
	var ld: Dictionary = cv["load"]
	if bool(sp["abroad"]):
		_trade_abroad(cv)
	for g: String in ld.keys():
		if bool(sp["town"]):
			_train_put(cv, sp, g, float(ld[g]))
		else:
			_train_put(cv, sp, g, minf(float(ld[g]), _stop_want(sp, g)))
	var list: Array = []
	if bool(sp["town"]):
		var need: Dictionary = _yard_need(cv)
		for g2: String in need:
			list.append([g2, float(need[g2])])
	else:
		for g3: String in GOODS:
			if g3 == "fodder" or g3 == "flour" or g3 == "hemp":
				continue
			var over: float = -_stop_want(sp, g3)
			if over >= 2.0:
				var v: Dictionary = (governor.get("view") as Dictionary).get(g3, {})
				list.append([g3, over, float(v.get("pos", 1.0)) / maxf(1.0, float(v.get("target", 1.0)))])
		list.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) < float(b[2]))
	for pass_i: int in range(2):
		for e: Array in list:
			var cap: float = _bed_kg(cv, str(e[0])) * WORKS.GOOD_SHARE - float(ld.get(str(e[0]), 0.0)) if pass_i == 0 and str(e[0]) != "livestock" else INF
			var q: float = _train_take(cv, sp, str(e[0]), minf(minf(float(e[1]), cap), _train_room(cv, str(e[0]))))
			e[1] = float(e[1]) - q
	metrics["convoy_deliveries"] = int(metrics["convoy_deliveries"]) + 1


func _train_put(cv: Dictionary, sp: Dictionary, g: String, kg: float) -> void:
	var left := kg
	for hid: String in (sp["holds"] as Array):
		if left <= 0.01:
			break
		var hd: Dictionary = holds[hid]
		var q: float = KTownStore.put(hd, g, minf(left, _room(hd, g)), _dens)
		left -= q
		cv["load"][g] = float(cv["load"][g]) - q
		hd["dirty"] = true
	if float(cv["load"][g]) <= 1e-6:
		(cv["load"] as Dictionary).erase(g)


func _train_take(cv: Dictionary, sp: Dictionary, g: String, kg: float) -> float:
	var got := 0.0
	for hid: String in (sp["holds"] as Array):
		if kg - got <= 0.01:
			break
		var hd: Dictionary = holds[hid]
		var spare: float = float((hd["stocks"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, "hold:" + hid, g)
		if not bool(sp["town"]):
			spare -= float((_keeps.get(hid, {}) as Dictionary).get(g, 0.0))
		if spare <= 0.0:
			continue
		got += KTownStore.take(hd, g, minf(kg - got, spare))
		hd["dirty"] = true
	if got > 0.0:
		KTownCarry.load_add(cv["load"], g, got)
	return got


## what a train should carry out of its gate: its sites' wants, and the road's exports for the one that goes abroad
func _yard_need(cv: Dictionary) -> Dictionary:
	var need := {}
	for sp: Dictionary in (cv["stops"] as Array):
		if bool(sp["town"]):
			continue
		for g: String in GOODS:
			var w := _stop_want(sp, g)
			if w > 1.0 and not (g in ["livestock", "fodder"]):
				need[g] = float(need.get(g, 0.0)) + w
		if bool(sp["abroad"]):
			for g2: String in WORKS.EXPORTS:
				need[g2] = float(need.get(g2, 0.0)) + float(WORKS.EXPORTS[g2])
	return need


## the road's far end: the exports aboard sold to the Talia road's factors, salt and fish bought until the town holds its
## fill; coin out of their purse into the treasury and back (`money`'s imported and exported)
func _trade_abroad(cv: Dictionary) -> void:
	var ld: Dictionary = cv["load"]
	for g: String in WORKS.EXPORTS:
		var q: float = minf(float(ld.get(g, 0.0)), float(WORKS.EXPORTS[g]))
		if q < 0.5:
			continue
		var paid: float = _pay(WORKS.ABROAD, TREASURY, q * _base_price(g), "sold on the Talia road")
		money["imported"] = float(money["imported"]) + paid
		q = paid / _base_price(g)
		ld[g] = float(ld[g]) - q
		if float(ld[g]) <= 1e-6:
			ld.erase(g)
		(ledger[g] as Dictionary)["exported"] = float((ledger[g] as Dictionary)["exported"]) + q
	for g2: String in WORKS.IMPORTS:
		var want: float = minf(minf(float(WORKS.IMPORTS[g2][0]), float(WORKS.IMPORTS[g2][1]) - _total_world_stock(g2)), _train_room(cv, g2))
		if want < 1.0:
			continue
		var paid2: float = _pay(TREASURY, WORKS.ABROAD, want * _base_price(g2), "bought on the Talia road")
		money["exported"] = float(money["exported"]) + paid2
		var q2: float = paid2 / _base_price(g2)
		KTownCarry.load_add(ld, g2, q2)
		(ledger[g2] as Dictionary)["imported"] = float((ledger[g2] as Dictionary)["imported"]) + q2
	metrics["abroad_trips"] = int(metrics.get("abroad_trips", 0)) + 1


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
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const WORK_STEP_MIN := 10.0
const YARD_CLEAR_M := 10.0
## a country yard lies this near its train's stop, for the drovers to load by hand
const YARD_REACH_M := 9.0
const YARD_CROP_M := 2.5
## a named person whose nearest bed within this of its duty is a hamlet's or a ranch's lives there
const HOME_DUTY_M := 80.0
const CAMP_HOLD := "hold_guest_camp"
const TRAIN_BED := Vector2(0.95, 0.85)
const TRAIN_BED_H := 0.55
var _back_memo := {}
var _kept_for := {}                   # "source|good" -> {shopper id: [kg, kept until]}: food kept for who is on the way
const KEPT_MIN := 240.0
var _beasts_at := -1.0                # the game minute the pack beasts were last drawn at

var _reg: RefCounted = null
var books: RefCounted = null
var governor: RefCounted = null
var gov_k: Dictionary = {}             # recipe -> how hard the town works it (KTownGovern)
var _gov_recipes: Dictionary = {}
var _gov_inputs: Dictionary = {}
var _keeps: Dictionary = {}            # hold id -> {good: kg its works must have by them}
var _bed_memo: Dictionary = {}
var _work_acc: float = 0.0
var _works_at: Dictionary = {}         # hold id -> true: a works with hands stands at it
var _hand_wants: Dictionary = {}       # hold -> true: wants open there for its own hands

## the containers a hold's kind lays at least, and at most; a hold lays enough that it opens no more than half full
const HOLD_BAYS_MIN := {"storehouse": 4, "ranch": 6, "yard": 8, "camp": 3, "hamlet": 4, "field": 3}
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
const PANTRY_BUY_DAYS := 4.0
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
const NOON_MAX_M := 40.0
const FAR_POST_M := 200.0
const DRINK_AT := 55.0
const PERSON_ORDER := ["override", "refuge", "carry", "unload", "night", "drink", "eat", "errand", "supply", "work", "social", "rest"]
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
		_dens[g] = float(WORKS.DENS.get(g, d if d > 0.0 else 500.0))
	_host_stores()
	_deal_works()
	_host_people_records()
	_host_beds()
	_host_lines()
	_snap_people()


## the holds' containers and the stalls' beds (step 3)
func _host_stores() -> void:
	var over := 0
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		hd["stock"] = hd["stocks"]
		hd["hold"] = []
		var rule: Array = KTownStore.piece_rule("container_" + str(hd["c_kind"]))
		var unit_kg: float = float(rule[0]) if not rule.is_empty() else 380.0
		var unit_m3: float = float(rule[1]) if not rule.is_empty() else 0.36
		var crated: Dictionary = (hd["stocks"] as Dictionary).duplicate()
		crated.erase("livestock")
		var open_m3: float = KTownStore.held({"stock": crated}, _dens).y
		var open_kg: float = KTownStore.held({"stock": crated}, _dens).x
		var need := maxi(int(ceil(open_m3 / HOLD_OPEN_SHARE / unit_m3)), int(ceil(open_kg / HOLD_OPEN_SHARE / unit_kg)))
		var bays := clampi(maxi(need, int(HOLD_BAYS_MIN.get(str(hd["kind"]), HOLD_BAYS_DEFAULT))), 1, HOLD_BAYS_MAX)
		hd["bays"] = bays
		hd["cap_kg"] = unit_kg * float(bays)
		hd["cap_m3"] = unit_m3 * float(bays)
		hd["gen_kg"] = hd["cap_kg"]
		hd["gen_m3"] = hd["cap_m3"]
		hd["bulk"] = {"goods": ["livestock"], "m3": float(hd.get("pen_m3", 0.0))}
		hd["cap_kg"] = float(hd["cap_kg"]) + float(hd.get("pen_m3", 0.0)) * _density("livestock")
		hd["cap_m3"] = float(hd["cap_m3"]) + float(hd.get("pen_m3", 0.0))
		hd["dirty"] = true
		if KTownStore.held(hd, _dens).y > float(hd["cap_m3"]) + 1e-6:
			over += 1
	metrics["holds_over_at_open"] = over
	for st: Dictionary in _stalls_all():
		var cap := 0.0
		if item_catalog != null:
			cap = item_catalog.cargo_bed_kg(_vis_good(str(st["good"])), STALL_BED, STALL_LAYERS)
		st["cap_kg"] = cap
		st["stock_kg"] = minf(float(st.get("stock_kg", 0.0)), cap)
		st["dirty"] = true


func _stalls_all() -> Array:
	return interiors.get("market_stalls") if interiors != null else []


## The hands dealt to the works (the layout dealt them by turns round the towers, so a family's posts and beds stood
## storeys apart, and a clearing's herder walked half a kilometre): the people who have beds here, household by household,
## to works that stand next to each other, a share of them to the market's stalls, a hamlet's or ranch's to its own works.
## A household's beds are then dealt near its works (`_host_beds`)
func _deal_works() -> void:
	var town_beds := 0
	var site_beds := {}
	for bd: Dictionary in (interiors.get("bed_slots") as Array):
		if str(bd.get("zone", "town")) != "rural":
			town_beds += 1
		elif str(bd.get("site_id", "")) != "":
			site_beds[str(bd["site_id"])] = int(site_beds.get(str(bd["site_id"]), 0)) + 1
	var town_ws: Array = []
	var site_ws := {}
	for ws: Dictionary in workshops:
		if str(ws["zone"]) != "rural":
			town_ws.append(ws)
		else:
			if not site_ws.has(str(ws["site_id"])):
				site_ws[str(ws["site_id"])] = []
			(site_ws[str(ws["site_id"])] as Array).append(ws)
	# the town: those with beds, less the stalls' keepers
	var town: Array = []
	var rural: Array = []
	for c: Dictionary in citizens:
		(town if str(c["zone"]) == "town" else rural).append(c)
	town = town.slice(0, maxi(0, town_beds - named_npcs.size() - town_porters.size()))
	var stalls: Array = _stalls_all()
	var keepers: int = mini(stalls.size() * 2, town.size() / 4)
	var hands: Array = []
	var k := 0
	for c2: Dictionary in town:
		if (int(c2["hh_id"]) % 3 == 0) and k < keepers:
			var st: Dictionary = stalls[(k / 2) % stalls.size()]
			var fw := Vector3(sin(float(st["yaw"])), 0.0, cos(float(st["yaw"])))
			var rt := Vector3(fw.z, 0.0, -fw.x)
			c2["work_pos"] = (st["pos"] as Vector3) + rt * (1.4 if k % 2 == 0 else -1.4) - fw * 0.9
			c2["work_pos_b"] = (st["pos"] as Vector3) + rt * (1.1 if k % 2 == 0 else -1.1) + fw * 1.5
			c2["role"] = "Market Trader"
			c2["trade_key"] = "market"
			c2["ws_dealt"] = ""
			k += 1
		else:
			hands.append(c2)
	_deal_hands(hands, town_ws)
	# the country: a site's own people to its beds, then whoever is over to the kraals that have beds and no people of
	# their own (Pinnacle's)
	var names := {}
	var by_site := {}
	for sd: Dictionary in ((layout.get("hamlets") as Array) + (layout.get("ranches") as Array)):
		names[str(sd["name"])] = str(sd["id"])
	var over: Array = []
	for c3: Dictionary in rural:
		var sid: String = str(names.get(str(c3["site_name"]), ""))
		if sid != "" and site_ws.has(sid) and (by_site.get(sid, []) as Array).size() < int(site_beds.get(sid, 0)):
			if not by_site.has(sid):
				by_site[sid] = []
			(by_site[sid] as Array).append(c3)
		else:
			over.append(c3)
	for sid2: String in site_beds:
		if not site_ws.has(sid2):
			continue
		if not by_site.has(sid2):
			by_site[sid2] = []
		while (by_site[sid2] as Array).size() < int(site_beds[sid2]) and not over.is_empty():
			(by_site[sid2] as Array).append(over.pop_front())
	for c5: Dictionary in over:
		c5["site_id"] = "none"
	for sid3: String in by_site:
		for c4: Dictionary in (by_site[sid3] as Array):
			c4["site_id"] = sid3
			for nm: String in names:
				if str(names[nm]) == sid3:
					c4["site_name"] = nm
		_deal_hands(by_site[sid3], site_ws[sid3])


## `hands` over `ws_list`: each works' share by its weight, the works taken in a chain from one to the next nearest
func _deal_hands(hands: Array, ws_list: Array) -> void:
	if ws_list.is_empty() or hands.is_empty():
		return
	var n_of := {}
	for ws: Dictionary in ws_list:
		n_of[str(ws["recipe_key"])] = int(n_of.get(str(ws["recipe_key"]), 0)) + 1
	var sum := 0.0
	var beds_t: Array = []
	for bd: Dictionary in (interiors.get("bed_slots") as Array):
		if str(bd.get("zone", "town")) != "rural":
			beds_t.append(bd["pos"])
	for ws2: Dictionary in ws_list:
		var w: float = float(WORKS.HANDS_WEIGHT.get(str(ws2["recipe_key"]), 1.0))
		if str(ws2["zone"]) != "rural" and int(n_of[str(ws2["recipe_key"])]) <= 2:
			w *= WORKS.ONLY_HOUSE
		if str(ws2["zone"]) != "rural" and beds_t.size() > 20:
			# (a terrace far from any bed is worked by few: the hours go in the walk)
			var ds: Array = beds_t.map(func(q: Vector3) -> float: return q.distance_to(ws2["pos"] as Vector3))
			ds.sort()
			w *= clampf(WORKS.FAR_WORKS_M / maxf(float(ds[20]), 1.0), 0.15, 1.0)
		ws2["w"] = w
		sum += w
	var chain: Array = []
	var pool: Array = ws_list.duplicate()
	var at: Vector3 = pool[0]["pos"]
	while not pool.is_empty():
		var bi := 0
		for i: int in range(pool.size()):
			if _dist_w(pool[i]["pos"] as Vector3, at) < _dist_w(pool[bi]["pos"] as Vector3, at):
				bi = i
		at = pool[bi]["pos"]
		chain.append(pool.pop_at(bi))
	# the hands' places cut out of the chain at even steps of the works' summed weight
	var ci := 0
	var upto: float = float(chain[0]["w"])
	for h: int in range(hands.size()):
		var x: float = (float(h) + 0.5) / float(hands.size()) * sum
		while x > upto and ci < chain.size() - 1:
			ci += 1
			upto += float(chain[ci]["w"])
		_post_hand(hands[h], chain[ci], h)


func _post_hand(c: Dictionary, ws: Dictionary, h: int) -> void:
	var key: String = ws["recipe_key"]
	var far: float = WORKS.reach(key) - 1.4
	var p: Vector3 = ws["pos"]
	for spot: int in range(2):
		# (the second spot across the works from the first: a hand's round goes from the one to the other)
		var ang: float = float(h) * KTownPlaces.GOLDEN + float(spot) * PI
		var r: float = far * sqrt(0.5 + 0.5 * MRLayout.hash2_i(int(c["idx"]), 61 + spot))
		var q := p + Vector3(cos(ang) * r, 0.0, sin(ang) * r * (0.55 if key == "field" else 1.0))
		if str(ws["zone"]) == "rural":
			q.y = float(layout.call("terrain_h", q.x, q.z))
		c["work_pos" if spot == 0 else "work_pos_b"] = q
	c["ws_dealt"] = str(ws["id"])
	c["role"] = str(WORKS.ROLE.get(key, "Hand"))
	c["trade_key"] = str(WORKS.TRADE_KEY.get(key, "craft"))


## each works' lines on the registry, for the hands it has; what each hold must keep by it; the governor and its books
func _host_lines() -> void:
	_reg = KTownRegistry.shared()
	metrics["line_diag"] = {}
	metrics["line_short"] = {}
	metrics["gate_refused"] = []
	var at := {"region": WORKS.POLITY, "techs": _reg.call("techs", WORKS.POLITY)}
	_keeps.clear()
	_gov_recipes.clear()
	_gov_inputs.clear()
	for ws: Dictionary in workshops:
		var key: String = ws["recipe_key"]
		var got: Dictionary = KTownLines.place(_reg, at, WORKS.specs(key, maxi(1, int(ws["posts"]))), WORKS.NAMES)
		for why: String in got["refused"]:
			push_warning("girder: %s cannot run %s" % [str(ws["id"]), why])
			(metrics["gate_refused"] as Array).append("%s:%s" % [str(ws["id"]), why])
		ws["lines"] = got["lines"]
		ws["hours"] = []
		for ln: Dictionary in (got["lines"] as Array):
			(ws["hours"] as Array).append(0.0)
			ln["weight"] = float(ln["posts"])
			# (an input with alternatives, grain or rice, is the one the town has)
			var ins := {}
			for ik: String in (ln["rc"]["in"] as Dictionary):
				var pick := ik.get_slice("|", 0)
				for alt: String in ik.split("|"):
					if alt in GOODS:
						pick = alt
						break
				ins[pick] = ln["rc"]["in"][ik]
			ln["rc"]["in"] = ins
			var outs: Dictionary = ln["rc"]["out"]
			_gov_recipes[str(ln["rid"])] = {"out": outs.keys()}
			var o_sum := 0.0
			for og: String in outs:
				o_sum += float(outs[og])
			for og2: String in outs:
				_gov_inputs[og2] = {}
				# (the beast's other parts come with its meat: they ask for no beast of their own)
				if str(ln["rid"]) == "butcher" and og2 != "roasted_meat":
					continue
				for ig: String in ins:
					if ig != "water":
						_gov_inputs[og2][ig] = float(ins[ig]) / (float(outs[og2]) if str(ln["rid"]) == "butcher" else o_sum)
		if int(ws["posts"]) > 0:
			_works_at[str(ws["hold_id"])] = true
			ws["keeps"] = WORKS.keeps(got["lines"])
			var kp: Dictionary = _keeps.get(str(ws["hold_id"]), {})
			for g: String in ws["keeps"]:
				kp[g] = float(kp.get(g, 0.0)) + float(ws["keeps"][g])
			_keeps[str(ws["hold_id"])] = kp
	if holds.has(CAMP_HOLD):
		_keeps[CAMP_HOLD] = WORKS.CAMP_KEEP.duplicate()
	books = KTownBooks.new(3)
	var cfg: Dictionary = WORKS.GOVERN.duplicate()
	cfg["least"] = WORKS.LEAST
	governor = KTownGovern.new(cfg)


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
	if c.has("ws_dealt"):
		ws_id = str(c["ws_dealt"])
	elif kind == "nomad":
		for sp: Variant in [c.get("work_pos"), c.get("work_pos_b")]:
			if sp is Vector3:
				ws_id = _ws_at(sp as Vector3)
				if ws_id != "":
					break
	c["ws"] = ws_id
	if kind == "cit":
		c["carrier"] = KTownCarry.porter(str(c["id"]))
		c["carrier"]["kind"] = "hand"
		c["carrier"]["load"] = c["bag"]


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
	# citizens household by household, each near where its members work, by the walk there (a tower's bed straight across
	# the street can be four hundred metres off by the lifts and bridges): two orders tried, those with a bed next door
	# first and those furthest from any bed first, and the one with the shorter walks in all kept
	var near_of: Array = []
	near_of.resize(sleepers.size())
	var pre := {}
	var dealt := {}
	var hh_at: Array = []
	for hh: Dictionary in households:
		var sum := Vector3.ZERO
		var n := 0
		for m_v: Variant in (hh["members"] as Array):
			dealt[int(m_v)] = true
			var mc_w: Dictionary = citizens[int(m_v)]
			var wid := str(mc_w.get("ws", ""))
			if wid != "" and _ws_by_id.has(wid):
				sum += (_ws_by_id[wid] as Dictionary)["pos"] as Vector3
				n += 1
			elif mc_w.has("ws_dealt"):
				sum += mc_w["work_pos"] as Vector3
				n += 1
		if (hh["members"] as Array).is_empty():
			continue
		var c_h: Dictionary = citizens[int((hh["members"] as Array)[0])]
		if n > 0 and str(c_h.get("zone", "town")) != "rural":
			hh_at.append([_near_spot(hh["members"], sum / float(n)), hh["members"]])
		for m2_v: Variant in (hh["members"] as Array):
			near_of.append(sum / float(n) if n > 0 else null)
			sleepers.append(citizens[int(m2_v)])
	# (a hamlet's reeve and a ranch's master sleep at their own place, not in the town)
	for np0: Dictionary in named_npcs:
		var nb := -1
		var nd2 := HOME_DUTY_M
		for bj: int in range(homes.size()):
			var dj: float = (bed_pos[bj] as Vector3).distance_to(np0["work_pos"] as Vector3)
			if dj < nd2:
				nd2 = dj
				nb = bj
		if nb >= 0 and str(homes[nb]).begins_with("site:"):
			np0["zone"] = "rural"
			np0["site_id"] = str(homes[nb]).substr(5)
	# (a named person's bed is the one nearest its duty: an envoy to a camp two kilometres out does not sleep at the gate)
	var free_t: Array = []
	for bi0: int in range(homes.size()):
		if str(homes[bi0]) == "town":
			free_t.append(bi0)
	for si0: int in range(mini(named_npcs.size() + town_porters.size(), free_t.size())):
		var pn: Dictionary = sleepers[si0]
		if str(pn.get("zone", "town")) == "rural":
			continue
		var fi := 0
		if pn.get("work_pos") is Vector3 and str(pn["kind"]) == "named":
			for fj: int in range(1, free_t.size()):
				if _dist_w(bed_pos[int(free_t[fj])], pn["work_pos"]) < _dist_w(bed_pos[int(free_t[fi])], pn["work_pos"]):
					fi = fj
		pre[str(pn["id"])] = free_t.pop_at(fi)
	pre.merge(_deal_beds(hh_at, free_t, bed_pos))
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
		if key == "town" and pre.has(int(c.get("idx", -1)) if str(c["kind"]) == "cit" else str(c["id"])):
			bi = places.bed_take_near("town", bed_pos[int(pre[int(c["idx"]) if str(c["kind"]) == "cit" else str(c["id"])])], bed_pos)
		elif near_of[si] != null:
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


## the place of work of the household's member nearest the middle of them all (the middle itself may hang in the air)
func _near_spot(members: Array, mid: Vector3) -> Vector3:
	var best := mid
	var bd := INF
	for m_v: Variant in members:
		var p: Vector3 = (citizens[int(m_v)] as Dictionary)["work_pos"]
		if p.distance_to(mid) < bd:
			bd = p.distance_to(mid)
			best = p
	return best


## the town's beds dealt to its households -> {citizen index: bed}. `free0` the beds left once the
## named people and the porters have theirs
func _deal_beds(hh_at: Array, free0: Array, bed_pos: Array) -> Dictionary:
	if free0.is_empty():
		return {}
	# the beds by the room they stand in: one walk measured a room
	var rooms := {}
	for b: int in free0:
		var p: Vector3 = bed_pos[b]
		var rk := Vector3i(roundi(p.x / 14.0), roundi(p.y / 3.0), roundi(p.z / 14.0))
		if not rooms.has(rk):
			rooms[rk] = []
		(rooms[rk] as Array).append(b)
	var rows: Array = []
	for e: Array in hh_at:
		var list: Array = []
		for rk2: Vector3i in rooms:
			var d := _walk_m(bed_pos[int(rooms[rk2][0])], e[0] as Vector3)
			list.append([d if d >= 0.0 else 1e6, rk2])
		list.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		rows.append([float(list[0][0]), list, e[1]])
	var best := {}
	var best_sum := INF
	for far_first: bool in [false, true]:
		var order: Array = rows.duplicate()
		order.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]) if far_first else float(x[0]) < float(y[0]))
		var left := {}
		for rk3: Vector3i in rooms:
			left[rk3] = (rooms[rk3] as Array).duplicate()
		var got := {}
		var sum := 0.0
		for r: Array in order:
			var todo: Array = (r[2] as Array).duplicate()
			for l: Array in (r[1] as Array):
				while not todo.is_empty() and not (left[l[1]] as Array).is_empty():
					got[int(todo.pop_front())] = int((left[l[1]] as Array).pop_front())
					sum += float(l[0])
				if todo.is_empty():
					break
		sum -= _swap_beds(rows, got, rooms)
		if sum < best_sum:
			best_sum = sum
			best = got
	return best


## households of a size trade their beds while a trade shortens the two walks together -> the metres saved
func _swap_beds(rows: Array, got: Dictionary, rooms: Dictionary) -> float:
	var room_of := {}
	for rk: Vector3i in rooms:
		for b: int in rooms[rk]:
			room_of[b] = rk
	var by_n := {}
	for r: Array in rows:
		var ms: Array = r[2]
		if not ms.all(func(m: Variant) -> bool: return got.has(int(m))):
			continue
		var way := {}
		for l: Array in (r[1] as Array):
			way[l[1]] = float(l[0])
		if not by_n.has(ms.size()):
			by_n[ms.size()] = []
		(by_n[ms.size()] as Array).append([ms, way, ms.map(func(m: Variant) -> Variant: return room_of[got[int(m)]])])
	var saved := 0.0
	var cost := func(way: Dictionary, at: Array) -> float:
		var s := 0.0
		for k: Variant in at:
			s += float(way[k])
		return s
	for n: int in by_n:
		var g: Array = by_n[n]
		for _pass: int in range(5):
			var before := saved
			for i: int in range(g.size()):
				var a: Array = g[i]
				var ca: float = cost.call(a[1], a[2])
				for j: int in range(i + 1, g.size()):
					var b2: Array = g[j]
					var win: float = ca + float(cost.call(b2[1], b2[2])) - float(cost.call(a[1], b2[2])) - float(cost.call(b2[1], a[2]))
					if win > 0.5:
						saved += win
						var t: Variant = a[2]
						a[2] = b2[2]
						b2[2] = t
						for m: int in range(n):
							var q: int = got[int(a[0][m])]
							got[int(a[0][m])] = got[int(b2[0][m])]
							got[int(b2[0][m])] = q
						ca = cost.call(a[1], a[2])
			if saved - before < 1.0:
				break
	return saved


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
			return (c["hh"] as Dictionary)["home_pos"]
		"bed":
			return c["bed_pos"]
		"work":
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
		return hd.get("pos")
	if dest.begins_with("stall:"):
		var st := _stall(dest.substr(6))
		return st.get("pos")
	return null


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
		"carry": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool: return not (c["want"] as Dictionary).is_empty(), _task_haul),
		"supply": KTownTask.step(_supply_due, _task_supply),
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
		or (float((hh["pantry"] as Dictionary).get("lamp_oil", 0.0)) < 0.1 and _reach_source("lamp_oil", hh) != "")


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
	hh["far_from"] = c["work_pos"]
	var g := _errand_good(hh)
	var src := _reach_source(g, hh)
	if src == "" and g in FOOD_GOODS:
		src = _reach_source(g, hh, true)
	if src == "":
		return {}
	hh["shopper"] = str(c["id"])
	hh["shopper_t"] = clock_min
	c["errand_good"] = g
	# (its share is kept for it while it walks there: a baker of Pinnacle Rock walked nine hours in a day from one store
	# to the next, each sold out before he came, and ate once)
	var key := src + "|" + g
	if not _kept_for.has(key):
		_kept_for[key] = {}
	(_kept_for[key] as Dictionary)[str(c["id"])] = [_errand_kg(hh, g), clock_min + KEPT_MIN]
	return KTownTask.act(src, "BUY")


## the most of g a household's shopper means to bring home
func _errand_kg(hh: Dictionary, g: String) -> float:
	var n := maxi(1, (hh["members"] as Array).size())
	var want := float(n) * HUMAN_DAILY_FOOD_KG * PANTRY_BUY_DAYS * 0.5 if g != "lamp_oil" else 0.45
	return maxf(0.0, want - float((hh["pantry"] as Dictionary).get(g, 0.0)))


## what a stall or hold keeps of g for the shoppers on their way to it (all but `but`), kg
func _kept(src: String, g: String, but: String = "") -> float:
	var row: Dictionary = _kept_for.get(src + "|" + g, {})
	var kg := 0.0
	for id: String in row.keys():
		if float((row[id] as Array)[1]) < clock_min:
			row.erase(id)
		elif id != but:
			kg += float((row[id] as Array)[0])
	return kg


func _errand_good(hh: Dictionary) -> String:
	var p: Dictionary = hh["pantry"]
	# (oil when there is some to be had and food for today is in: a house waits for neither with the other missing)
	if float(p.get("lamp_oil", 0.0)) < 0.1 and _reach_source("lamp_oil", hh) != "" \
			and KTownNeeds.food_kg(p, FOOD_GOODS) >= float(maxi(1, (hh["members"] as Array).size())) * MEAL_KG:
		return "lamp_oil"
	var best: String = str(FOOD_GOODS[0])
	var low := INF
	for g: String in FOOD_GOODS:
		if _reach_source(g, hh) == "":
			continue
		if float(p.get(g, 0.0)) < low:
			low = float(p.get(g, 0.0))
			best = g
	if low == INF:
		# nothing to eat within its usual round: whatever there is, however far
		var fm := INF
		for g2: String in FOOD_GOODS:
			if _reach_source(g2, hh, true) != "" and float((hh["src_far"][g2] as Array)[2]) < fm:
				fm = float(hh["src_far"][g2][2])
				best = g2
	return best


## the source of g its household reaches by the shortest walk from home (the four nearest as the crow flies weighed by
## their routes), within ERRAND_MAX_M; "" when none. Kept a household a game day
func _reach_source(g: String, hh: Dictionary, far: bool = false) -> String:
	var memo: Dictionary = hh.get("src_far" if far else "src_memo", {})
	if memo.has(g) and clock_min - float((memo[g] as Array)[1]) < 1440.0:
		var keep := str((memo[g] as Array)[0])
		if keep != "" and _has_to_sell(keep, g):
			return keep if far or float((memo[g] as Array)[2]) <= ERRAND_MAX_M else ""
	# (`far`: from where its shopper works, for he goes home from there in any case)
	var home: Vector3 = hh.get("far_from", hh["home_pos"]) if far else hh["home_pos"]
	var cands: Array = []
	# (a household with no coin for the market's dues, a visiting band, draws from the stores)
	var coin: bool = KTownMoney.balance(kmoney, _acct_hh(hh)) >= 0.5
	for st: Dictionary in _stalls_all():
		if coin and str(st["good"]) == g and _has_to_sell("stall:" + str(st["id"]), g):
			cands.append([_dist_w(st["pos"] as Vector3, home), "stall:" + str(st["id"]), st["pos"]])
	for hid: Variant in holds:
		if _has_to_sell("hold:" + str(hid), g):
			cands.append([_dist_w((holds[hid] as Dictionary)["pos"] as Vector3, home), "hold:" + str(hid), (holds[hid] as Dictionary)["pos"]])
	cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var best := ""
	var bm := INF
	for k: int in range(mini(4, cands.size())):
		var m := _walk_m(home, cands[k][2] as Vector3)
		if m < bm:
			bm = m
			best = str(cands[k][1])
	memo[g] = [best, clock_min, bm]
	hh["src_far" if far else "src_memo"] = memo
	return best if far or bm <= ERRAND_MAX_M else ""


func _has_to_sell(src: String, g: String) -> bool:
	if src.begins_with("stall:"):
		var st := _stall(src.substr(6))
		return str(st.get("good", "")) == g and float(st.get("stock_kg", 0.0)) - _kept(src, g) >= 1.0
	var hd: Dictionary = holds.get(src.substr(5), {})
	return not hd.is_empty() and float((hd["stocks"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, src, g) - _kept(src, g) >= 1.0 + HOLD_RESERVE_KG


static func _dist_w(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length() + absf(a.y - b.y) * 4.0


## what it carries home goes into the pantry; a porter's load left over from a full stall goes into the nearest hold with
## room
func _task_unload(c: Dictionary, _t: Dictionary) -> Dictionary:
	if not bool(c.get("hauled", false)):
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
		var q := KTownStore.put(hd, str(g), minf(float(bag[g]), _room(hd, str(g))), _dens)
		bag[g] = float(bag[g]) - q
		if float(bag[g]) <= 1e-6:
			bag.erase(g)
	hd["dirty"] = true


## what a site has over its own needs, wanted at its yard by the road for the next train: a load at a time from the hold
## with the most of it, up to YARD_KG of a good
func _plan_site(sp: Dictionary) -> void:
	var yd: String = sp["holds"][0]
	var to := "hold:" + yd
	for g: String in GOODS:
		if g in ["fodder", "flour", "hemp", "spider_silk"]:
			continue
		var led: bool = g == "livestock"
		var most: float = WORKS.TRAIN_LED_KG if led else WORKS.YARD_KG
		var at_yard: float = float((holds[yd]["stocks"] as Dictionary).get(g, 0.0)) + KTownCarry.coming_into(book, to, g)
		var want: float = minf(minf(-_stop_want(sp, g), most) - at_yard, _room(holds[yd], g))
		if want < WORKS.YARD_LOAD_MIN:
			continue
		var best := ""
		var ba: float = WORKS.YARD_LOAD_MIN
		for hid: String in (sp["site_holds"] as Array):
			if hid == yd or not _works_at.has(hid):
				continue
			var a: float = float((holds[hid]["stocks"] as Dictionary).get(g, 0.0)) - float((_keeps.get(hid, {}) as Dictionary).get(g, 0.0)) \
				- KTownCarry.promised_from(book, "hold:" + hid, g)
			if a > ba:
				ba = a
				best = hid
		if best != "":
			KTownCarry.want(book, "hold:" + best, to, g, minf(minf(want, ba), WORKS.LED_KG if led else float(KTownCarry.CARRY_KG["adult"])), {"kind": "hand"})
			_hand_wants["hold:" + best] = true


## what its works lacks, fetched by one of its own hands: out in the country, where no porter goes (the want is the hour's,
## to its works' hold)
func _supply_due(c: Dictionary, t: Dictionary) -> bool:
	return str(c["kind"]) == "cit" and str(c["zone"]) == "rural" and str(c["ws"]) != "" and (c["bag"] as Dictionary).is_empty() \
		and _hand_wants.has("hold:" + str((_ws_by_id[str(c["ws"])] as Dictionary)["hold_id"])) and not _social_time(c, float(t["h"]))


func _task_supply(c: Dictionary, _t: Dictionary) -> Dictionary:
	var mine := "hold:" + str((_ws_by_id[str(c["ws"])] as Dictionary)["hold_id"])
	var p: Vector3 = c["pos"]
	var w: Dictionary = KTownCarry.claim(book, Vector2(p.x, p.z), _door_of, "", str(c["id"]), c["carrier"],
		{"ok": func(x: Dictionary) -> bool: return str(x["to"]).begins_with("hold:") and (str(x["to"]) == mine or str(x["from"]) == mine)})
	if w.is_empty():
		_hand_wants.erase(mine)
		return {}
	c["want"] = w
	return KTownTask.task(str(w["from"]), "FETCH", 1.0)


## a stretch of work at one work spot, the next at the other (a haul between them is walked once a stretch); the named
## at their posts
func _task_work(c: Dictionary, _t: Dictionary) -> Dictionary:
	if str(c["kind"]) == "porter":
		return {}
	return KTownTask.act("work", "WORK")


func _task_social(c: Dictionary, t: Dictionary) -> Dictionary:
	if not c.has("soc_m"):
		c["soc_m"] = _walk_m(c["work_pos"] as Vector3, c["social_pos"] as Vector3)
	if float(c["soc_m"]) > SOCIAL_MAX_M:
		return KTownTask.act("here", "RELAX")
	# (the noon hour is taken where the work is, with whoever is at the next bench; the evening at the gathering place)
	if float(t["h"]) < 14.0 and float(c["soc_m"]) > NOON_MAX_M:
		return KTownTask.act("here", "SOCIALIZE")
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
	if str(c["kind"]) != "porter":
		return {}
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
	c["moving"] = true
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
		if str(_seat_claims[cid]) != "" and seats_reg != null:
			seats_reg.call("release", cid)
		_seat_claims.erase(cid)
	c["place"] = ""


func _arrive(c: Dictionary) -> void:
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
		var hh_l: Dictionary = c["hh"]
		var hl := fposmod(clock_min / 60.0, 24.0)
		if at_home and (hl >= 17.0 or hl < 6.0) and clock_min - float(hh_l.get("lamp_t", -1e9)) > 900.0:
			# the household's lamp of the evening, lit over the meal
			var oil: float = minf(WORKS.LAMP_KG, float((hh_l["pantry"] as Dictionary).get("lamp_oil", 0.0)))
			hh_l["lamp_t"] = clock_min
			if oil > 0.0:
				(hh_l["pantry"] as Dictionary)["lamp_oil"] = float(hh_l["pantry"]["lamp_oil"]) - oil
				(ledger["lamp_oil"] as Dictionary)["consumed"] = float((ledger["lamp_oil"] as Dictionary)["consumed"]) + oil
		if at_home and not _night(c, fposmod(clock_min / 60.0, 24.0) + 1.5):
			_pack(c)
	c["place"] = dest
	if act == "WORK" and str(c.get("ws", "")) != "":
		# a hand is at its post only at the works' own station (its second work spot may be a haul's other end)
		var wq: Vector3 = (_ws_by_id[str(c["ws"])] as Dictionary)["pos"]
		var cp: Vector3 = c["pos"]
		if absf(wq.y - cp.y) <= 3.0 and Vector2(wq.x - cp.x, wq.z - cp.z).length() <= WORKS.reach(str((_ws_by_id[str(c["ws"])] as Dictionary)["recipe_key"])):
			c["place"] = str(c["ws"])
	c["outdoor"] = act != "SLEEP"
	if act == "SLEEP":
		c["pos"] = c["bed_pos"]
		c["yaw"] = float(c["bed_yaw"])
		return
	if str(c["kind"]) == "named" and act == "WORK":
		c["yaw"] = float(c.get("duty_yaw", c["yaw"]))
	if act == "SOCIALIZE" and seats_reg != null and int(c.get("idx", 1)) % 20 == 0:
		var cid := str(c["id"])
		var sid: String = str(seats_reg.call("find", "social", c["pos"], "", 3.5))
		var sf0: Dictionary = seats_reg.call("frame", sid, "social", 2.0) if sid != "" else {}
		var sq: Vector3 = sf0.get("pos", Vector3.ZERO)
		if sid != "" and not places.stand_clash(Vector2(sq.x, sq.z), cid) and bool(seats_reg.call("claim", sid, cid)):
			var sf: Dictionary = sf0
			_seat_claims[cid] = str(sf.get("clip", "ual_sit_talk"))
			c["pos"] = sf["pos"] as Vector3
			c["yaw"] = float(sf["yaw"])
			var sp: Vector3 = c["pos"]
			c["stand"] = places.stand_hold(cid, Vector2(sp.x, sp.z))
			return
	_stand_at(c)


## a free stand at (or round) where it is: no one else within KTownPlaces.STAND_M
func _stand_at(c: Dictionary) -> void:
	var cid := str(c["id"])
	var p: Vector3 = c["pos"]
	var q := Vector2(p.x, p.z)
	var k := 0
	while places.stand_clash(q, cid) and k < 60:
		k += 1
		var ang := float(k) * KTownPlaces.GOLDEN
		var r := KTownPlaces.STAND_M * 1.05 * sqrt(float(k))
		q = Vector2(p.x, p.z) + Vector2(cos(ang), sin(ang)) * r
	c["stand"] = places.stand_hold(cid, q)
	c["pos"] = Vector3(q.x, p.y, q.y)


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
	var want := _errand_kg(hh, g)
	var others := _kept(src, g, str(c["id"]))
	(_kept_for.get(src + "|" + g, {}) as Dictionary).erase(str(c["id"]))
	var room := KTownCarry.carry_room(c, "bag", "carry_kg", KTownCarry.CARRY_KG["adult"])
	var q := 0.0
	if src.begins_with("stall:"):
		var st := _stall(src.substr(6))
		if st.is_empty():
			return
		q = minf(minf(want, room), maxf(0.0, float(st.get("stock_kg", 0.0)) - others))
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
		var avail := float((hd["stocks"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, src, g) - others - HOLD_RESERVE_KG
		q = KTownStore.take(hd, g, minf(minf(want, room), maxf(0.0, avail)))
		hd["dirty"] = true
	if q > 0.0:
		KTownCarry.load_add(c["bag"], g, q)
		c["hauled"] = false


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
	# (one whose post is far from home, a terrace's farmer, a named envoy or a porter on the round, takes the day's two
	# meals along)
	if not c.has("post_m"):
		c["post_m"] = _walk_m((c["hh"] as Dictionary)["home_pos"] as Vector3, c["work_pos"] as Vector3)
	var meal: float = MEAL_KG * (2.0 if str(c["kind"]) == "porter" or float(c["post_m"]) > FAR_POST_M else 1.0)
	for g: String in FOOD_GOODS:
		if float(p.get(g, 0.0)) >= MEAL_KG:
			foods.append(g)
	for g2: String in foods.slice(0, 2):
		var q := minf(meal * (0.5 if foods.size() >= 2 else 1.0), float(p[g2]))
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
		var room: float = KTownCarry.room_of(c["carrier"], g, _dens) if g != "livestock" else WORKS.LED_KG
		var avail := float((hd["stocks"] as Dictionary).get(g, 0.0)) - (HOLD_RESERVE_KG if str(w["kind"]) != "hand" else 0.0)
		q = KTownStore.take(hd, g, minf(minf(room, KTownCarry.asked(w)), maxf(0.0, avail)))
		hd["dirty"] = true
	if q <= 0.01:
		KTownCarry.drop(book, w)
		c["want"] = {}
		return
	KTownCarry.load_add(c["bag"], g, q)
	c["hauled"] = true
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
	var hd: Dictionary = holds.get(str(w["to"]).substr(5), {}) if str(w["to"]).begins_with("hold:") else {}
	if not hd.is_empty():
		q = KTownStore.put(hd, g, minf(have, _room(hd, g)), _dens)
		hd["dirty"] = true
	elif not st.is_empty():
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
			var a := float((hd["stocks"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, "hold:" + str(hid), g) - _kept("hold:" + str(hid), g) - HOLD_RESERVE_KG * 2.0
			if a < KTownCarry.MIN_JOB_KG:
				continue
			var d := _dist_w(hd["pos"] as Vector3, st["pos"] as Vector3)
			if d < bd:
				bd = d
				best = "hold:" + str(hid)
				avail = a
		if best != "":
			KTownCarry.want(book, best, sid, g, minf(short, avail))
	_plan_works()
	KTownCarry.prune(book)


## the holds' wants for the hour: what each hold's works must have by them (`_keeps`) and what each gate's yard should send
## out, from the nearest hold that can spare it; a yard's heaps on to the storehouses. A porter carries in the town, a
## works' own hand in the country
func _plan_works() -> void:
	_hand_wants.clear()
	var needs_of := {}
	for hid: String in _keeps:
		needs_of[hid] = _keeps[hid]
	for cv: Dictionary in convoys:
		var yd: String = str(cv["yard"])
		if yd != "":
			var nd: Dictionary = (needs_of.get(yd, {}) as Dictionary).duplicate()
			var yn: Dictionary = _yard_need(cv)
			for g0: String in yn:
				nd[g0] = float(nd.get(g0, 0.0)) + float(yn[g0])
			needs_of[yd] = nd
	for hid2: String in needs_of:
		var hd: Dictionary = holds[hid2]
		var rural: bool = str(hd["zone"]) == "rural"
		var to := "hold:" + hid2
		for g: String in (needs_of[hid2] as Dictionary):
			var keep: float = float(needs_of[hid2][g])
			var short: float = minf(keep - float((hd["stocks"] as Dictionary).get(g, 0.0)) - KTownCarry.coming_into(book, to, g), _room(hd, g))
			if short < maxf(1.0, keep * 0.35):
				continue
			var best := ""
			var bd: float = WORKS.HAND_HAUL_M if rural else INF
			var avail := 0.0
			for hid3: String in holds:
				var h3: Dictionary = holds[hid3]
				var have: float = float((h3["stocks"] as Dictionary).get(g, 0.0))
				if hid3 == hid2 or have < 1.0 or (rural != (str(h3["zone"]) == "rural")):
					continue
				var a: float = have - float((needs_of.get(hid3, {}) as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, "hold:" + hid3, g) - _kept("hold:" + hid3, g) \
					- (0.0 if rural else HOLD_RESERVE_KG)
				if a < 1.0:
					continue
				var d := _dist_w(h3["pos"] as Vector3, hd["pos"] as Vector3)
				if d < bd:
					bd = d
					best = "hold:" + hid3
					avail = a
			if best != "":
				KTownCarry.want(book, best, to, g, minf(short, avail), {"kind": "hand" if rural else "porter", "min_kg": 1.0})
				if rural:
					_hand_wants[to] = true
	for cv3: Dictionary in convoys:
		for sp: Dictionary in (cv3["stops"] as Array):
			if not bool(sp["town"]) and not (sp["holds"] as Array).is_empty():
				_plan_site(sp)
	for cv2: Dictionary in convoys:
		var y2: String = str(cv2["yard"])
		if y2 == "":
			continue
		for g4: String in GOODS:
			var over: float = float((holds[y2]["stocks"] as Dictionary).get(g4, 0.0)) - float((needs_of[y2] as Dictionary).get(g4, 0.0)) \
				- KTownCarry.promised_from(book, "hold:" + y2, g4) - WORKS.YARD_DRAIN_KG
			if over < 10.0 or g4 == "livestock":
				continue
			var to2 := ""
			var bd2 := INF
			for hid5: String in holds:
				var h5: Dictionary = holds[hid5]
				if str(h5["kind"]) != "storehouse" or str(h5["zone"]) == "rural" or _room(h5, g4) - KTownCarry.coming_into(book, "hold:" + hid5, g4) < over:
					continue
				var d5 := _dist_w(h5["pos"] as Vector3, holds[y2]["pos"] as Vector3)
				if d5 < bd2:
					bd2 = d5
					to2 = "hold:" + hid5
			if to2 != "":
				KTownCarry.want(book, "hold:" + y2, to2, g4, over, {"kind": "porter"})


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
	_arrive(c)
	# part of the act is behind it already: a town put down at one minute does not all rise at another
	if str(c["act"]) != "SLEEP":
		c["t_end"] = clock_min + float(t.get("dur", 10.0)) * (0.1 + 0.9 * MRLayout.hash2_i(int(c["seed"]), 71))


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


## a route as [points, cum, waits, lifts]: `cum` in walk-metres (a lift's wait for its cage and its ride counted as the
## metres walked in that time), per segment the walk-metres waited at its start and 1 for a ride. `from` and `tgt` (null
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


## the pack beasts drawn (KBeast): each walks beside the place its train has on the road, not along the line
func _step_convoys_visual(_dt: float, viewer_pos: Vector3) -> void:
	var dt_w: float = KBeast.world_s(clock_min - _beasts_at) if _beasts_at >= 0.0 else 0.0
	_beasts_at = clock_min
	for cv: Dictionary in convoys:
		var on: bool = float(cv["wait"]) <= 0.0
		var s: float = float(cv["head_s"])
		var dir_f: float = float(cv["dir_was"])
		var total_l: float = float(cv["len"])
		var units: Array = cv["units"]
		for ui: int in range(units.size()):
			var u_ent: Dictionary = units[ui]
			var root: Node3D = u_ent["root"]
			var frec: Dictionary = u_ent["rec"]
			if root == null or not is_instance_valid(root):
				continue
			var us: float = clampf(s - dir_f * float(ui) * CONVOY_HEADWAY_M, 0.0, total_l)
			var pose: Dictionary = _sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, us)
			var p2: Vector2 = pose["pos"]
			var d2: Vector2 = (pose["dir"] as Vector2) * dir_f
			var ahead: Dictionary = _sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, clampf(us + dir_f * KBeast.AHEAD_M, 0.0, total_l))
			var sp_b := str(frec["species"])
			var r: Dictionary = KBeast.on_road(u_ent, p2, (ahead["pos"] as Vector2), d2, on, dt_w, KGamePace.TOWN_CARAVAN_MPS,
				{"len": KBeast.length_of(sp_b), "seed": int(u_ent["n"]) + 7 * convoys.find(cv)})
			var bp: Vector2 = r["pos"]
			root.position = Vector3(bp.x, float(layout.call("terrain_h", bp.x, bp.y)), bp.y)
			root.rotation = KBeast.lie(layout, bp, float(r["yaw"]), KBeast.length_of(sp_b))
			_draw_pack(cv, u_ent, int(u_ent["n"]), root.position.distance_to(viewer_pos))
			if root.position.distance_to(viewer_pos) < 520.0:
				KBeast.legs(frec, float(r["v"]), dt_w)


## how high a pack rides on a beast: the top of its own model under the pack's bed (one measure a species)
func _back_y(species: String, beast: Node3D) -> float:
	if _back_memo.has(species):
		return _back_memo[species]
	var top := 0.0
	for mi: MeshInstance3D in beast.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or not mi.visible:
			continue
		var xf: Transform3D = mi.transform
		var up: Node = mi.get_parent()
		while up != beast and up is Node3D:
			xf = (up as Node3D).transform * xf
			up = up.get_parent()
		for si: int in range(mi.mesh.get_surface_count()):
			for v: Vector3 in (mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				var p: Vector3 = xf * v
				if absf(p.x) < TRAIN_BED.x * 0.5 and absf(p.z) < TRAIN_BED.y * 0.5:
					top = maxf(top, p.y)
	_back_memo[species] = top if top > 0.3 else 1.48
	return _back_memo[species]


## a beast's panniers show its share of the train's load: the first beast the good that fills most of them, the second the
## next, as much of it as one bed takes
func _draw_pack(cv: Dictionary, u_ent: Dictionary, ui: int, far: float) -> void:
	if far > 300.0:
		return
	var list: Array = []
	for g: String in (cv["load"] as Dictionary):
		if g != "livestock":
			list.append([float(cv["load"][g]) / _bed_kg(cv, g), g])
	list.sort()
	list.reverse()
	var e: Array = list[mini(ui, list.size() - 1)] if not list.is_empty() else [0.0, ""]
	var one: float = _bed_kg(cv, str(e[1])) / float((cv["units"] as Array).size()) if str(e[1]) != "" else 0.0
	var kg: float = minf(one, float((cv["load"] as Dictionary).get(e[1], 0.0)) * (0.5 if list.size() == 1 else 1.0))
	var sig := "%s:%d" % [str(e[1]), int(kg / 5.0)]
	if str(u_ent.get("pack_sig", "")) == sig:
		return
	u_ent["pack_sig"] = sig
	var old: Variant = u_ent.get("pack")
	if old is Node and is_instance_valid(old):
		(old as Node).queue_free()
	u_ent["pack"] = null
	if kg < 1.0:
		return
	var parcel: Node3D = item_catalog.instantiate_cargo(_vis_good(str(e[1])), kg, "beast_riders", {"bed": TRAIN_BED, "height": TRAIN_BED_H, "packed": true})
	if parcel != null:
		_apply_cargo_lod(parcel, 135.0)
		parcel.position = Vector3(0.0, float(u_ent["pack_y"]), 0.0)
		(u_ent["root"] as Node3D).add_child(parcel)
		u_ent["pack"] = parcel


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


## WHO SOMEBODY IS (krator/sim/town/kperson.gd): one record for good, drawn out of his id and his name. Whichever figure of the pool he is given is
## dressed by it (KratorSimCrowd.stand_for): it used to keep the clothes and the face of its number, and whoever came back came back as another
## (the owner, 2026-12-28 and -29). A camp's places are taken by one band after another, so the name is part of who it is
const KPerson := preload("res://krator/sim/town/kperson.gd")
## what a trade goes dressed as ("": any other)
const DRESS := {
	"beast_riders": {"market": ["trade"], "farm": ["peasant"], "herd": ["lancer", "stalker", "amazon"], "salvage": ["girder_ruin_rigger", "girder_ruin_rigger", "npc_girder_scrap_warden"],
		"smith": ["girder_ruin_rigger", "peasant"], "": ["girder_ruin_rigger", "peasant", "trade", "girder_ruin_rigger", "amazon"]},
	"izani": {"market": ["trade"], "farm": ["peasant"], "": ["peasant", "trade", "peasant", "noble"]},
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
	return KPerson.of("girder", {"id": str(src["id"]), "born": who, "name": str(src.get("person_name", src["name"])), "people": ppl, "body": body,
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
			var wpos_s: Vector3 = src["pos"] as Vector3
			var is_mv: bool = is_p or bool(src.get("moving", false))
			var is_haul: bool = is_p or bool(src.get("hauling", false))
			e["exact_y"] = true
			e["world_pos"] = wpos_s
			e["yaw"] = float(src["yaw"])
			e["moving"] = is_mv
			e["move_clip"] = ("walk_carry" if (si2 % 2 == 0) else "walk_sack") if is_haul else "walk"
			if not is_p and seat_clip != "":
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
	if act_s in ["SOCIALIZE", "REFUGE"]:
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
		"salvage":
			var q_clips: Array[String] = ["quarry_pick_face", "dig", "ual_repair", "axe_chop"]
			var q_clip: String = q_clips[posmod(seed_i, q_clips.size())]
			var q_prop: Dictionary = {"R": "axe"} if q_clip == "axe_chop" else ({"R": "hammer"} if q_clip == "ual_repair" else {"R": "pickaxe"})
			return {"clip": q_clip, "prop": q_prop}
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
	KTownMoney.open_account(kmoney, {"id": WORKS.ABROAD, "owner": "world", "kind": "world", "currency": CURRENCY, "name": "the Talia road's factors"}, WORKS.ABROAD_PURSE)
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
	return get_unit_price(g) if g in GOODS else -1.0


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
