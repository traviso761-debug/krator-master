extends Node3D
## Shared Open-World Placed City Simulation Base (`res://xanadu/xa_placed_city_sim.gd`).
## Powers multi-hundred / multi-thousand lot open-world mounted cities (`Gihon`, `Qiblai`, `Lightwall`)
## directly on `res://xanadu_open.tscn --drawn` within a `TICK_MS = 4.0` frame budget:
##   - Off-thread `WorkerThreadPool` setup (`setup_steps` / `run_step` / `SIM_ON_WORKER`);
##   - All works gated on `res://krator/sim/registry.json` via `KTownLines` (supports multi-polity works);
##   - Physical container capacities via `ErGoods.containers` & `KTownStore` (`0` assumed holdings);
##   - Furnished room seating via `KSeats` from `XaFurnish.plan_lot` + `catalog-props.glb.json`;
##   - Minute-bucketed task completion (`_buckets` / `_run_due`), sliced hourly chores (`_chores`),
##     rolling `SCAN_N` embodiment scan, `KMover` on drawn slots, `_stand_y` plinth raycast (`not_floor`),
##     `KBeast` road pack-trains, `KMoney` accounts, `KTownGovern`, `KTownSpoil`, `KTrade`, and
##     `KTownAbstract` (`rest`) for census beyond embodied households.

signal hero_recruited(ci: int)
signal trade_requested(pid: String)

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KratorCaravanSpawnerScript := preload("res://krator/caravan_spawner.gd")
const KMover := preload("res://krator/kmover.gd")
const KBeast := preload("res://krator/kbeast.gd")
const KSeats := preload("res://krator/kseats.gd")
const KPerson := preload("res://krator/sim/town/kperson.gd")
const EsperClimate := preload("res://esper/es_climate.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const ErGoods := preload("res://erewhon/er_goods.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownAbstract := preload("res://krator/sim/town/ktown_abstract.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")

static var WALK_M_MIN: float = KGamePace.town_m_per_min()
static var CARAVAN_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS)

const TICK_MS := 4.0
const SLICE_MIN := 2.0
const LEAD_MIN := 120.0
const SCAN_N := 700
const EMBODY_EVERY := 0.45
const EMBODY_RADIUS := 125.0
const LOTS_N := 12
const PLAN_PARTS := 12

const BAG_KG := 8.0
const DOLE_KG := 3.0
const DOLE_FLOOR := 150.0
const HAUL_KG := 30.0
const KEEP_HOURS := 14.0
const KEEP_FOOD := 120.0
const KEEP_WARE := 14.0
const DEPOT_R := 210.0
const DEPOT_LEAST := 20
const DEPOT_MAX := 36
const DEPOT_ROOM_KG := 1400.0
const DEPOT_POSTS := 8
const DEPOT_DAYS := 2.6
const FOOD_WAY_M := 275.0
const MAX_LEG_M := 280.0
const COMMUTE_M := 175.0
const COMMUTE_WAY_M := 230.0
const ROUND_M := 280.0
const CLIMB := 4.5
const BARGE_KG := 6500.0
const FERRY_MPS := 2.9
const TRAIN_BEASTS_MAX := 8
const BEAST_GAP := 6.2
const STAY_MIN := 180.0
const CV_PURSE_DEFAULT := 650.0

const NEED_EAT_LOW := 0.42
const NEED_DRINK_LOW := 0.35
const SLEEP_STRETCH_MIN := 75.0
const SOCIAL_WALK_MIN := 18.0
const SHOP_MARKUP := 1.25
const PLAYER_PURSE := 80.0
const SEAT_FOR := {"EAT": "eat", "DRINK": "drink", "SOCIALIZE": "social", "RELAX": "relax"}
const GARDEN_SEATS := ["xa_garden_walk", "xa_brick_court", "xa_star_court"]
const GARDEN_CELL := 56.0
const TRAIN_SIGHT := 420.0
const PLINTH_MOST := 14.0

class Town extends RefCounted:
	var laid := {}

class Ground extends RefCounted:
	var meta := {}
	var fn := Callable()
	var keep: Variant = null
	func height_at(x: float, z: float) -> float:
		return float(fn.call(x, z)) if fn.is_valid() else 0.0
	func terrain_h(x: float, z: float) -> float:
		return float(fn.call(x, z)) if fn.is_valid() else 0.0

static var _catalog_dims3: Dictionary = {}
static var _dims_mutex := Mutex.new()

static func base_key(k: String) -> String:
	return k.get_slice("~", 0)

static func _ensure_catalog_dims3() -> Dictionary:
	_dims_mutex.lock()
	if _catalog_dims3.is_empty():
		for p: String in ["res://data/xanadu/props/catalog-props.glb.json", "res://data/vehicles/catalog-props.glb.json"]:
			if not FileAccess.file_exists(p):
				continue
			var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			if not (doc is Dictionary):
				continue
			var protos: Dictionary = (doc as Dictionary).get("prototypes", {})
			for pk: String in protos:
				var m: Dictionary = protos[pk]
				var key := str(m.get("key", pk.get_slice("#", 0)))
				if not _catalog_dims3.has(key):
					_catalog_dims3[key] = Vector3(maxf(0.3, float(m.get("w", 1.0))), maxf(0.2, float(m.get("h", 0.8))), maxf(0.3, float(m.get("d", 1.0))))
	var res := _catalog_dims3
	_dims_mutex.unlock()
	return res

# ------------------------------------------------------------------------------ Virtual City Hooks
func get_settlement_slug() -> String:
	return "gihon"

func get_city_title() -> String:
	return "Gihon"

func get_default_polity() -> String:
	return "xanadu"

func get_polity_for(_L: Dictionary, _role: Dictionary) -> String:
	return get_default_polity()

func get_names_map() -> Dictionary:
	return {}

func get_goods() -> Array:
	return []

func get_food() -> Array:
	return []

func get_meal_kg() -> float:
	return 0.35

func get_diet() -> Dictionary:
	return {"bread": 0.25, "fish": 0.18, "salted-fish": 0.10, "fruit": 0.10, "grain": 0.12}

func get_price() -> Dictionary:
	return {}

func get_kg_m3() -> Dictionary:
	return {}

func get_spoil() -> Dictionary:
	return {}

func get_govern() -> Dictionary:
	return {"cover": 3.0, "least": {}}

func get_govern_policy() -> Dictionary:
	return {}

func get_currency() -> String:
	return "qud"

func get_currency_label() -> String:
	return "Xanadu Qud"

func get_treasury_id() -> String:
	return "treasury:" + get_settlement_slug()

func get_item_prefix() -> String:
	return get_settlement_slug() + "_"

func get_tiers() -> Array:
	return ["town", "guild", "rich", "priest", "askari"]

func get_pool_cultures() -> Array:
	return ["xanadu"]

func get_pack_fauna() -> String:
	return "pack-glyptodont"

func get_pack_tack(beast_idx: int) -> Array:
	return ["Slot_Tack_Howdah"] if beast_idx == 0 else ["Slot_Tack_TwoHorns"]

func get_pack_kg() -> float:
	return 450.0

func get_caravan_buys() -> Array:
	return []

func get_suppliers() -> Array:
	return []

func get_depot_keys() -> Array:
	return ["xa_shops", "xa_shop_turk_a", "xa_shop_turk_b", "qb_shop_row", "xa_granary", "xa_harbour_warehouse",
		"xa_warehouse", "xa_treasury", "qb_treasury", "xa_caravanserai", "qb_caravanserai", "xa_serai", "qb_hostel",
		"qb_gate_market_half", "locus_warehouse"]

func get_harbour_depot_keys() -> Array:
	return ["xa_quay", "xa_harbour_quay"]

func get_store_seed() -> Dictionary:
	return {"grain": 220.0, "salt": 35.0, "tea": 18.0, "charcoal": 40.0, "fuelwood": 80.0}

func get_raw_seed() -> Dictionary:
	return {}

func _role_of(_L: Dictionary) -> Dictionary:
	return {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}

func _tier_for_place(_p: Dictionary, _i: int) -> String:
	return "town"

func _people_culture_for_place(_p: Dictionary, _i: int) -> String:
	return "xanadu"

func _extra_furnish_records() -> Array:
	return []

func _build_extra_nav() -> void:
	pass

func _register_extra_places() -> void:
	pass

# ------------------------------------------------------------------------------ State
var laid: Dictionary = {}
var gmeta: Dictionary = {}
var ground: RefCounted = null
var town: RefCounted = null
var crowd: Node3D = null
var water_root: Node3D = null

var places := {}
var place_ids: Array = []
var stock_ids: Array = []
var places_reg = KTownPlaces.new(places, place_ids)
var walk = KTownWalk.new(28.0, true)

var citizens: Array = []
var households: Array = []
var _hh_by := {}
var caravans: Array = []
var depots: Array = []
var depot_of := {}
var target := {}
var supply := {}
var jobs := {}

var census := 8500
var max_embodied_people := 1450
var rest: RefCounted = null
var opening_treasury := 45000.0
var govern_cfg: Dictionary = {}
var govern_policy: Dictionary = {}

var kmoney: RefCounted = null
var player_inv: RefCounted = null
var ledger := {}
var money := {"treasury": 0.0, "opening": 0.0, "imported": 0.0, "exported": 0.0, "stolen": 0.0}
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}
var short := {}
var book := KTownCarry.book()
var mover_book := {}
var seats: RefCounted = null
var climate: RefCounted = null

var metrics := {
	"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0,
	"purchases": 0, "work_hours": 0.0, "produced": 0.0, "caravan_arrivals": 0,
	"caravan_trades": 0, "caravan_departures": 0, "sleepers": 0, "rigged": 0,
	"outdoor": 0, "embodied_hidden": 0, "box_npcs_vis": 0, "min_glyptodont_sep": 99.0,
	"watercraft_count": 0, "store_pieces_laid": 0,
}

var clock_min := 0.0
var budget_ms := INF
var jump_min := 45.0
var leave_by_door := true
var time_moves := true
var seed := 20261229

var _lived_off := 0.0
var _buckets := {}
var _next_key := 0
var _chores: Array = []
var _t_end := INF
var _last_hour_bucket := -1
var _last_day_bucket := -1
var _workers: Array = []
var _served: Array = []
var _near_ids := {}
var _scan_at := 0
var _out_n := 0
var _moved: Array = []
var _slot_to_cit := {}
var _pool_groups := {}
var _acc_embody := 0.0
var _mps := 0.5
var _eye := Vector2.ZERO
var _prev_eye := Vector2(INF, INF)
var _near_memo := {}
var _way_m := {}
var _task_chain: Dictionary = {}
var _reg: RefCounted = null
var _techs_by_pol := {}
var _lot_n := {}
var _bed_at: Array = []
var _open_posts: Array = []
var _inhabited_lots := {}
var _spawned_cv_ids := {}
var _buy_from: Array = []
var _shop := {}
var _market_id := ""
var not_floor := {}

var _caravan_spawner: Node3D = null
var _beast_rigs: Array = []
var _beast_states: Array = []
var _shown_cv := ""
var _shown_route := PackedVector3Array()


func _h(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0xFFFFFF)


func setup_simulation(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D, p_water_root: Node3D = null) -> void:
	for st: Array in setup_steps(p_town, p_ground, day, hour, p_crowd, p_water_root):
		run_step(st)


func run_step(st: Array) -> void:
	var t := Time.get_ticks_usec()
	(st[1] as Callable).call()
	var ms := float(Time.get_ticks_usec() - t) / 1000.0
	var by: Dictionary = metrics.get_or_add("step_ms", {})
	by[st[0]] = maxf(float(by.get(st[0], 0.0)), ms)
	metrics["ms_" + str(st[2])] = float(metrics.get("ms_" + str(st[2]), 0.0)) + ms


func setup_steps(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D, p_water_root: Node3D = null) -> Array:
	town = p_town
	ground = p_ground
	laid = town.get("laid")
	gmeta = ground.get("meta")
	crowd = p_crowd
	water_root = p_water_root
	if int((laid.get("census", {}) as Dictionary).get("people", 0)) > 0:
		census = int((laid["census"] as Dictionary)["people"])
	govern_cfg = get_govern().duplicate(true)
	govern_policy = get_govern_policy().duplicate(true)
	var out: Array = [
		["climate", func() -> void:
			climate = EsperClimate.new()
			var gpx: Array = gmeta.get("px", [841.0, 1507.9])
			metrics["climate_loaded"] = climate.load_region(float(gpx[0]), float(gpx[1])), "climate"],
		["nav", _build_nav, "nav"],
	]
	var lots: Array = laid.get("lots", [])
	for k in range(0, lots.size(), LOTS_N):
		var k0 := k
		out.append(["lots", func() -> void:
			for i in range(k0, mini(k0 + LOTS_N, lots.size())):
				_register_lot(lots[i] as Dictionary), "people"])
	out.append(["gathering", func() -> void:
		_register_extra_places()
		_register_gathering(), "people"])
	out.append(["people_open", _people_open, "people"])
	out.append(["depots", _choose_depots, "people"])
	out.append(["containers_open", func() -> void: metrics["store_pieces_laid"] = 0, "people"])
	out.append(["containers", func() -> void:
		for id_c: String in place_ids:
			_lay_place(id_c), "people"])
	out.append(["keeps", func() -> void:
		_index_stores()
		_set_keeps(), "people"])
	out.append(["people", func() -> void:
		for id_p: String in place_ids:
			_people_of(id_p), "people"])
	out.append(["posts", _people_close, "people"])
	out.append(["seats", _build_seats, "people"])
	out.append(["stocks", _seed_stocks, "people"])
	out.append(["accounts", _open_money, "people"])
	out.append(["goods", _register_goods, "people"])
	out.append(["ledger", reset_ledger, "people"])
	out.append(["clock", func() -> void:
		clock_min = day * 1440.0 + hour * 60.0
		_last_hour_bucket = int(clock_min / 60.0)
		_last_day_bucket = int(clock_min / 1440.0), "warm"])
	out.append(["supply", _setup_supply, "warm"])
	out.append(["warm", _warm, "warm"])
	out.append(["caravans", func() -> void:
		_setup_caravans()
		_spawn_due_caravans(true), "warm"])
	out.append(["last", func() -> void:
		seat_present()
		_configure_pool()
		_draw_laid_containers()
		metrics["population"] = citizens.size(), "warm"])
	return out


# ------------------------------------------------------------------------------ Navigation
static func _v3(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


func nav_pt(i: int) -> Vector2:
	var v: Vector3 = walk.pos[i]
	return Vector2(v.x, v.z)


func _add_nav_polyline(pts2: Array, step_m: float = 14.0) -> void:
	var P: Array = []
	for q_v: Variant in pts2:
		var q: Vector2 = q_v
		P.append(Vector3(q.x, 0.0, q.y))
	for i: int in walk.add_line(P, step_m, 4.0):
		walk.set_tag(i, "main")


func _build_nav() -> void:
	for w_v: Variant in (laid.get("ways", []) as Array):
		var pts_raw: Array = (w_v as Dictionary).get("pts", [])
		if pts_raw.size() < 2:
			continue
		var P: Array = []
		for q: Variant in pts_raw:
			P.append(Vector3(float((q as Array)[0]), 0.0, float((q as Array)[1])))
		for i: int in walk.add_line(P, 14.0, 4.0):
			walk.set_tag(i, "main")
	_build_extra_nav()
	for r: float in [9.0, 20.0, 36.0, 60.0, 90.0]:
		var comp: PackedInt32Array = walk.pieces()
		var best := {}
		for i in range(walk.size()):
			for j: int in walk.around(walk.pos[i], r):
				if j <= i or comp[i] == comp[j]:
					continue
				var k := "%d:%d" % [i, j] if r <= 20.0 else "%d:%d" % [mini(comp[i], comp[j]), maxi(comp[i], comp[j])]
				var d: float = (walk.pos[i] as Vector3).distance_to(walk.pos[j] as Vector3)
				if not best.has(k) or d < float(best[k][0]):
					best[k] = [d, i, j]
		for k2: String in best:
			walk.link(int(best[k2][1]), int(best[k2][2]))
	# Final global stitch if any isolated spur remains > 280 m from the main graph
	var comp_final: PackedInt32Array = walk.pieces()
	if walk.size() > 0:
		var by_c := {}
		for i2 in range(walk.size()):
			(by_c.get_or_add(comp_final[i2], []) as Array).append(i2)
		if by_c.size() > 1:
			var c_keys: Array = by_c.keys()
			var main_c: int = int(c_keys[0])
			for ck_v: Variant in c_keys:
				if (by_c[ck_v] as Array).size() > (by_c[main_c] as Array).size():
					main_c = int(ck_v)
			var main_nodes: Array = by_c[main_c]
			for ck_v2: Variant in c_keys:
				var ck2 := int(ck_v2)
				if ck2 == main_c:
					continue
				var bi := -1
				var bj := -1
				var bd := INF
				for ni: int in (by_c[ck2] as Array):
					var pi: Vector3 = walk.pos[ni]
					for nj: int in main_nodes:
						var dd := pi.distance_squared_to(walk.pos[nj] as Vector3)
						if dd < bd:
							bd = dd
							bi = ni
							bj = nj
				if bi >= 0 and bj >= 0:
					walk.link(bi, bj)
	metrics["nav_nodes"] = walk.size()


func nearest_nav(p: Vector2) -> int:
	return walk.nearest_cached(_v3(p), ["main"])


func find_route(from: Vector2, to: Vector2) -> Array:
	if from.distance_to(to) < 28.0:
		return [from, to]
	var s := nearest_nav(from)
	var t := nearest_nav(to)
	if s < 0 or t < 0:
		metrics["route_failures"] += 1
		return [from, to]
	if s == t:
		return [from, nav_pt(s), to]
	var ids: PackedInt32Array = walk.route_ids(s, t)
	if ids.is_empty():
		metrics["route_failures"] += 1
		return [from, to]
	var out: Array = [from]
	for k: int in ids:
		out.append(nav_pt(k))
	out.append(to)
	return out


func _gh(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z)) if ground != null else 0.0


func _dist(a: Vector2, b: Vector2) -> float:
	return a.distance_to(b) + CLIMB * absf(_gh(a.x, a.y) - _gh(b.x, b.y))


func _way(from_id: String, to_id: String) -> float:
	var k := from_id + ">" + to_id
	if not _way_m.has(k):
		var rt: Array = find_route(places[from_id]["door"], places[to_id]["door"])
		var m := 0.0
		for i in range(rt.size() - 1):
			m += (rt[i] as Vector2).distance_to(rt[i + 1] as Vector2)
		_way_m[k] = m
	return float(_way_m[k])


# ------------------------------------------------------------------------------ Places & Containers
func _lot_local(L: Dictionary, u: float, v: float) -> Vector2:
	var ry := float(L.get("ry", 0.0))
	var c := cos(ry)
	var s := sin(ry)
	return Vector2(float(L["x"]) + u * c + v * s, float(L["z"]) - u * s + v * c)


func _register_lot(L: Dictionary) -> void:
	var key := base_key(str(L["key"]))
	var r: Dictionary = _role_of(L)
	var door := _lot_local(L, 0.0, float(L.get("d", 10.0)) * 0.5 + 1.8)
	var cen := Vector2(float(L["x"]), float(L["z"]))
	var ppl_cap := maxi(2, int(L.get("people", 4)))
	var beds: Array = []
	var fbeds: Array = XaFurnish.plan_lot(L)["beds"]
	if not fbeds.is_empty():
		var seen_b := {}
		for bp_v: Variant in fbeds:
			var bp: Vector2 = bp_v
			var kb := "%.2f|%.2f" % [bp.x, bp.y]
			if not seen_b.has(kb):
				seen_b[kb] = true
				beds.append(bp)
	else:
		for bi in range(ppl_cap):
			beds.append(_lot_local(L, (float(bi % 3) - 1.0) * 1.8, (float(int(bi / 3)) - 0.5) * 1.6))
	var spots: Array = []
	for row in range(3):
		for si in range(6):
			spots.append(_lot_local(L, (float(si) - 2.5) * 1.6, float(L.get("d", 10.0)) * 0.5 + 2.4 + 1.2 * float(row)))
	var id := str(L["id"])
	places[id] = {
		"id": id, "key": key, "kind": str(r["kind"]), "acts": (r["acts"] as Array).duplicate(), "hours": r["hours"],
		"posts": int(r.get("posts", 0)), "outdoor": bool(r.get("outdoor", false)),
		"shop": (r.get("shop", []) as Array).duplicate(), "recipe": {}, "lines": [], "hold": [],
		"keep": (r.get("keep", {}) as Dictionary).duplicate(), "store": bool(r.get("store", false)),
		"door": door, "centre": cen, "drawn_beds": not fbeds.is_empty(), "beds": beds, "spots": spots,
		"by_door": true, "taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 40.0, "lot": L,
		"is_isle": false,
	}
	place_ids.append(id)
	var pol := get_polity_for(L, r)
	_place_lines(places[id], r.get("lines", []), r.has("posts"), pol)


func _place_lines(p: Dictionary, specs: Array, posts_given: bool, pol: String) -> void:
	if specs.is_empty():
		return
	if _reg == null:
		_reg = KTownRegistry.shared()
	if not _techs_by_pol.has(pol):
		_techs_by_pol[pol] = _reg.call("techs", pol)
	var got: Dictionary = KTownLines.place(_reg, {"region": pol, "techs": _techs_by_pol[pol]}, specs, get_names_map())
	for why: String in (got["refused"] as Array):
		push_warning("%s: %s cannot run %s under %s" % [get_settlement_slug(), p["id"], why, pol])
		metrics["gate_refused"] = (metrics.get("gate_refused", []) as Array) + ["%s:%s" % [p["id"], why]]
	p["lines"] = got["lines"]
	if not posts_given:
		p["posts"] = int(got["posts"])
	p["recipe"] = {"in": got["in"], "out": got["out"]}


func _open_place(id: String, kind: String, c: Vector2, spots: Array, acts: Array, posts: int, nm: String, indoor := false) -> void:
	places[id] = {
		"id": id, "key": id, "name": nm, "kind": kind, "acts": acts, "hours": [5, 23] if kind == "shade" else [0, 24],
		"posts": posts, "outdoor": not indoor, "shop": [], "recipe": {}, "lines": [], "hold": [], "keep": {},
		"store": false, "door": c, "centre": c, "beds": [], "spots": spots, "by_door": true, "taken": {},
		"residents": [], "workers": [], "stock": {}, "cash": 40.0 if posts > 0 else 0.0, "is_isle": false,
	}
	place_ids.append(id)


func _register_gathering() -> void:
	for fs_v: Variant in (laid.get("focal_squares", []) as Array):
		var fs: Dictionary = fs_v
		var c := Vector2(float(fs["cx"]), float(fs["cz"]))
		var spots: Array = []
		for k in range(16):
			spots.append(c + Vector2.from_angle(TAU * float(k) / 16.0) * float(fs.get("r", 18.0)) * (0.45 if k % 2 == 0 else 0.7))
		_open_place("%s.sq.%s" % [get_settlement_slug(), str(fs.get("id", "0"))], "square", c, spots, ["SOCIALIZE", "PLAY", "DRINK"], 0, str(fs.get("name", "Square")))
	var gtiles: Array = laid.get("garden_tiles", [])
	var cells := {}
	for L_v: Variant in gtiles:
		var L: Dictionary = L_v
		var ck := Vector2i(floori(float(L["x"]) / GARDEN_CELL), floori(float(L["z"]) / GARDEN_CELL))
		var c2: Array = cells.get_or_add(ck, [[], 0])
		c2[1] = int(c2[1]) + 1
		if GARDEN_SEATS.has(base_key(str(L["key"]))):
			(c2[0] as Array).append(Vector2(float(L["x"]), float(L["z"])))
	var slug := get_settlement_slug()
	var g_added := 0
	for ck: Vector2i in cells:
		var sp: Array = cells[ck][0]
		if sp.size() < 3 or g_added >= 24:
			continue
		g_added += 1
		_open_place("%s.gd.%d.%d" % [slug, ck.x, ck.y], "shade", sp[sp.size() / 2], sp, ["SOCIALIZE", "RELAX"], 0, "the gardens")
	metrics["gardens"] = g_added


## Select inhabited houses across every ward around workplaces up to `max_embodied_people` so every district is lively
## while keeping total embodied citizens fast in 10-day `town_audit` (the rest of `census` lives in `rest: KTownAbstract`).
func _people_open() -> void:
	_open_posts.clear()
	_lot_n.clear()
	_inhabited_lots.clear()
	_bed_at.clear()
	var work_doors: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var np := int(p["posts"])
		if np > 0:
			work_doors.append(p["door"])
			for _k in range(np):
				_open_posts.append(id)
	var by_ward := {}
	for id2: String in place_ids:
		var p2: Dictionary = places[id2]
		if not p2.has("lot") or (p2["beds"] as Array).is_empty():
			continue
		var knd := str(p2["kind"])
		var nb := (p2["beds"] as Array).size()
		var want_n := mini(nb, maxi(2, int((p2["lot"] as Dictionary).get("people", mini(nb, 4)))))
		if p2["drawn_beds"]:
			want_n = mini(nb, maxi(2, mini(nb, 6)))
		# Houses, serais, hostels, barracks, and palaces with beds can house residents
		if knd in ["house", "serai", "guard", "palace", "court"]:
			var d: Vector2 = p2["door"]
			var best_wd := INF
			for wd_v: Variant in work_doors:
				var dd := d.distance_to(wd_v as Vector2)
				if dd < best_wd:
					best_wd = dd
			if best_wd > COMMUTE_M * 1.35:
				continue
			var prio := best_wd + (0.0 if knd != "house" else 10.0 * fposmod(float(absi(id2.hash()) % 97), 4.0))
			var wk := Vector2i(floori(d.x / 180.0), floori(d.y / 180.0))
			(by_ward.get_or_add(wk, []) as Array).append([prio, id2, want_n])
	var ward_keys: Array = by_ward.keys()
	ward_keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x < b.x if a.x != b.x else a.y < b.y)
	for wk_v: Variant in ward_keys:
		(by_ward[wk_v] as Array).sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var home_cands: Array = []
	var wi := 0
	while true:
		var added := false
		for wk_v2: Variant in ward_keys:
			var arr: Array = by_ward[wk_v2]
			if wi < arr.size():
				home_cands.append(arr[wi])
				added = true
		if not added:
			break
		wi += 1
	var total_p := 0
	for hc: Array in home_cands:
		if total_p >= max_embodied_people:
			break
		var hid: String = str(hc[1])
		var n_take := mini(int(hc[2]), max_embodied_people - total_p)
		if n_take <= 0:
			continue
		_lot_n[hid] = n_take
		_inhabited_lots[hid] = true
		(places[hid]["lot"] as Dictionary)["people"] = n_take
		total_p += n_take
	for id3: String in place_ids:
		if places[id3].has("lot") and not _lot_n.has(id3):
			(places[id3]["lot"] as Dictionary)["people"] = 0
	var bed_home: Array = []
	for id_b: String in place_ids:
		if not _lot_n.has(id_b):
			continue
		for b_v: Variant in (places[id_b] as Dictionary)["beds"]:
			bed_home.append(id_b)
			_bed_at.append(b_v)
	places_reg.beds_open(bed_home)


func _keeps(p: Dictionary) -> bool:
	return bool(p.get("store", false)) or not (p.get("shop", []) as Array).is_empty() or not (p.get("lines", []) as Array).is_empty()


func _bins_kg(id: String) -> float:
	if not (places[id] as Dictionary).has("lot"):
		return 0.0
	var kg := 0.0
	for r_v: Variant in ErGoods.containers(places[id]["lot"], "depot", bool(places[id]["outdoor"]), ground):
		kg += float((r_v as Dictionary)["kg"])
	return kg


func _choose_depots() -> void:
	depots.clear()
	var homes: Array = []
	var cand: Array = []
	var hkeys := get_harbour_depot_keys()
	var dkeys := get_depot_keys()
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if _lot_n.has(id) and int(_lot_n[id]) > 0:
			homes.append(id)
		if hkeys.has(str(p["key"])) and (p["lines"] as Array).is_empty():
			if depots.size() < 6:
				depots.append(id)
		elif dkeys.has(str(p["key"])) and p.has("lot"):
			cand.append(id)
	var hy := {}
	for id2: String in homes + cand + depots:
		var d: Vector2 = places[id2]["door"]
		hy[id2] = Vector3(d.x, _gh(d.x, d.y) * CLIMB, d.y)
	var near := func(a: String, b: String) -> bool:
		var u: Vector3 = hy[a]
		var v: Vector3 = hy[b]
		return absf(u.x - v.x) < DEPOT_R and absf(u.z - v.z) < DEPOT_R and Vector2(u.x - v.x, u.z - v.z).length() + absf(u.y - v.y) < DEPOT_R
	var covers := {}
	for id3: String in cand:
		covers[id3] = homes.filter(func(h: String) -> bool: return near.call(id3, h))
	var got := {}
	for id4: String in depots:
		for h2: String in homes:
			if near.call(id4, h2):
				got[h2] = true
	while depots.size() < DEPOT_MAX:
		var best := ""
		var bn := DEPOT_LEAST - 1
		for id5: String in covers:
			var n := 0
			for h3: String in (covers[id5] as Array):
				if not got.has(h3):
					n += int(_lot_n.get(h3, 0))
			if n > bn:
				bn = n
				best = id5
		if best == "":
			break
		if _bins_kg(best) < DEPOT_ROOM_KG:
			covers.erase(best)
			continue
		depots.append(best)
		for h4: String in (covers[best] as Array):
			got[h4] = true
		covers.erase(best)
	_reach_the_far(homes)
	if depots.is_empty() and not cand.is_empty():
		depots.append(cand[0])
	var served_n := 0
	for h5: String in homes:
		for d_id: String in depots:
			if (places[h5]["door"] as Vector2).distance_to(places[d_id]["door"] as Vector2) < 350.0:
				served_n += int(_lot_n.get(h5, 0))
				break
	metrics["depots"] = depots.size()
	metrics["people_near_a_market"] = served_n
	var foods := get_food()
	for id6: String in depots:
		var p6: Dictionary = places[id6]
		var wares: Array = (p6["shop"] as Array).duplicate()
		for g: String in foods:
			if not wares.has(g):
				wares.append(g)
		var acts: Array = (p6["acts"] as Array).duplicate()
		for a: String in ["BUY", "WORK"]:
			if not acts.has(a):
				acts.append(a)
		p6["shop"] = wares
		p6["acts"] = acts
		p6["hours"] = [5, 22]
		p6["store"] = true
		p6["posts"] = maxi(DEPOT_POSTS, int(p6["posts"]) + 2)
		p6["kind_was"] = p6["kind"]
		p6["kind"] = "depot"
		for _k in range(int(p6["posts"])):
			_open_posts.append(id6)
	if not depots.is_empty():
		places_reg.call("add", places[depots[0]])


func _reach_the_far(homes: Array) -> void:
	var in_way := func(h: String, id: String) -> bool:
		return (places[h]["door"] as Vector2).distance_to(places[id]["door"] as Vector2) < FOOD_WAY_M and _way(h, id) < FOOD_WAY_M
	var far: Array = homes.filter(func(h: String) -> bool: return not depots.any(func(id: String) -> bool: return in_way.call(h, id)))
	metrics["far_from_food_at_first"] = far.size()
	var reach := {}
	for id2: String in place_ids:
		var p: Dictionary = places[id2]
		if not p.has("lot") or depots.has(id2) or p["kind"] in ["house", "temple", "guard", "harbour"]:
			continue
		var of: Array = far.filter(func(h: String) -> bool: return in_way.call(h, id2))
		if not of.is_empty():
			reach[id2] = of
	while depots.size() < DEPOT_MAX + 12 and not reach.is_empty() and not far.is_empty():
		var best := ""
		var bn := 0
		for id3: String in reach:
			var n := 0
			for h2: String in (reach[id3] as Array):
				if far.has(h2):
					n += int(_lot_n.get(h2, 0))
			if n > bn:
				bn = n
				best = id3
		if best == "":
			break
		if _bins_kg(best) >= 320.0:
			depots.append(best)
			far = far.filter(func(h3: String) -> bool: return not (reach[best] as Array).has(h3))
		reach.erase(best)
	# Never leave an outlier household stranded beyond MAX_LEG_M of every stocked market depot
	if not depots.is_empty():
		for h_out: String in far.duplicate():
			var ok_d := false
			for d_id2: String in depots:
				if (places[h_out]["door"] as Vector2).distance_to(places[d_id2]["door"] as Vector2) <= MAX_LEG_M and _way(h_out, d_id2) <= MAX_LEG_M:
					ok_d = true
					break
			if not ok_d:
				_lot_n.erase(h_out)
				_inhabited_lots.erase(h_out)
				if places[h_out].has("lot"):
					(places[h_out]["lot"] as Dictionary)["people"] = 0
				far.erase(h_out)
	metrics["far_from_food"] = far.size()


func _lay_place(id: String) -> void:
	var p: Dictionary = places[id]
	if not p.has("lot") or not _keeps(p):
		p["containers"] = []
		p["cap_kg"] = 0.0
		p["cap_m3"] = 0.0
		return
	var recs: Array = ErGoods.containers(p["lot"], str(p["kind"]), bool(p["outdoor"]), ground)
	var kg := 0.0
	var m3 := 0.0
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		kg += float(r["kg"])
		m3 += float(r["m3"])
		if bool(r["laid"]):
			metrics["store_pieces_laid"] += 1
	p["containers"] = recs
	p["cap_kg"] = kg
	p["cap_m3"] = m3


func _index_stores() -> void:
	stock_ids.clear()
	for id: String in place_ids:
		if float((places[id] as Dictionary).get("cap_kg", 0.0)) > 0.0:
			stock_ids.append(id)


func room_for(p: Dictionary, g: String) -> float:
	var dens := get_kg_m3()
	var r: float = KTownStore.room_for(p, g, dens)
	if not (p.get("hold", []) as Array).is_empty():
		var hv: Vector2 = KTownWork.hold_held(p["hold"], dens)
		r = maxf(0.0, r - maxf(hv.x, hv.y * float(dens[g])))
	return r


func held(pid: String) -> Vector2:
	var dens := get_kg_m3()
	var h: Vector2 = KTownStore.held(places[pid], dens)
	if not ((places[pid] as Dictionary).get("hold", []) as Array).is_empty():
		h += KTownWork.hold_held(places[pid]["hold"], dens)
	return h


func _put(p: Dictionary, g: String, kg: float) -> float:
	var dens := get_kg_m3()
	var got: float = KTownStore.put(p, g, minf(kg, room_for(p, g)), dens)
	if got < kg - 1e-6:
		metrics["over_room"] = float(metrics.get("over_room", 0.0)) + kg - got
	return got


func _set_keeps() -> void:
	var dens := get_kg_m3()
	var foods := get_food()
	var diet := get_diet()
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if float(p.get("cap_kg", 0.0)) <= 0.0:
			p["keep"] = {}
			continue
		if str(p["kind"]) == "depot":
			continue
		var keep: Dictionary = p["keep"]
		for g_in: String in ((p["recipe"] as Dictionary).get("in", {}) as Dictionary):
			if g_in != "water":
				var g_use := g_in.get_slice("|", 0)
				keep[g_use] = maxf(float(keep.get(g_use, 0.0)), float(p["recipe"]["in"][g_in]) * KEEP_HOURS)
		for g2: String in (p["shop"] as Array):
			if not ((p["recipe"] as Dictionary).get("out", {}) as Dictionary).has(g2):
				keep[g2] = KEEP_FOOD if foods.has(g2) else (2.5 if float(get_price().get(g2, 1.0)) >= 40.0 else KEEP_WARE)
		var kg := 0.0
		var m3 := 0.0
		for g3: String in keep:
			kg += float(keep[g3])
			m3 += float(keep[g3]) / float(dens[g3])
		var f := minf(1.0, 0.65 * minf(float(p["cap_kg"]) / maxf(kg, 1e-6), float(p["cap_m3"]) / maxf(m3, 1e-9)))
		for g4: String in keep:
			keep[g4] = float(keep[g4]) * f

	_served.clear()
	depot_of.clear()
	target.clear()
	jobs.clear()
	var need := {}
	for d_id: String in depots:
		places[d_id]["kind"] = "market"
		places[d_id]["keep"] = {}
		need[d_id] = {}
		jobs[d_id] = []
	for id2: String in place_ids:
		var p2: Dictionary = places[id2]
		var at: Vector2 = p2["door"]
		var best := id2 if need.has(id2) else ""
		if best == "":
			var bd := INF
			for d_id2: String in depots:
				var dd: Vector2 = places[d_id2]["door"]
				if at.distance_to(dd) < bd:
					var d := _dist(at, dd)
					if d < bd:
						bd = d
						best = d_id2
		if best != "" and best != id2 and not (p2["keep"] as Dictionary).is_empty() and _way(best, id2) > ROUND_M:
			var bw := _way(best, id2)
			for d_id3: String in depots:
				if at.distance_to(places[d_id3]["door"] as Vector2) < minf(bw, ROUND_M):
					var w := _way(d_id3, id2)
					if w < bw:
						bw = w
						best = d_id3
		if best == "":
			continue
		depot_of[id2] = best
		var N: Dictionary = need[best]
		var n_res := int(_lot_n.get(id2, 0))
		if n_res > 0:
			for g_d: String in diet:
				N[g_d] = float(N.get(g_d, 0.0)) + float(n_res) * float(diet[g_d]) * DEPOT_DAYS
		if best != id2 and not (p2["keep"] as Dictionary).is_empty() and _way(best, id2) > ROUND_M:
			p2["keep"] = {}
			metrics["past_porters"] = int(metrics.get("past_porters", 0)) + 1
		if best != id2 and not (p2["keep"] as Dictionary).is_empty():
			_served.append(id2)
			for g_k: String in (p2["keep"] as Dictionary):
				if not foods.has(g_k) or not (p2["lines"] as Array).is_empty():
					N[g_k] = float(N.get(g_k, 0.0)) + 1.5 * float(p2["keep"][g_k])
	var short_room := 0
	for d_id4: String in depots:
		var pd: Dictionary = places[d_id4]
		var kg2 := 0.0
		var m3_2 := 0.0
		for g_n: String in need[d_id4]:
			kg2 += float(need[d_id4][g_n])
			m3_2 += float(need[d_id4][g_n]) / float(dens[g_n])
		var f2 := minf(1.0, 0.85 * minf(float(pd["cap_kg"]) / maxf(kg2, 1e-6), float(pd["cap_m3"]) / maxf(m3_2, 1e-9)))
		if f2 < 1.0 / DEPOT_DAYS:
			short_room += 1
		target[d_id4] = {}
		for g_n2: String in need[d_id4]:
			target[d_id4][g_n2] = float(need[d_id4][g_n2]) * f2
	metrics["markets_short_of_room"] = short_room


# ------------------------------------------------------------------------------ People, Posts & Seats
func _people_of(id: String) -> void:
	var n := int(_lot_n.get(id, 0))
	if n <= 0:
		return
	var p: Dictionary = places[id]
	var ci := citizens.size()
	var foods := get_food()
	var pantry := {"water": 16.0}
	# ~1.5 days of initial household food so Day 1-2 markets & bakeries see brisk shopping without hunger
	for fi in range(mini(3, foods.size())):
		pantry[str(foods[fi])] = 0.55 * float(n)
	var hh := {
		"id": "hh.%d" % households.size(),
		"home": id,
		"members": [],
		"pantry": pantry,
		"purse": 55.0 + 45.0 * _h(ci, 7),
	}
	households.append(hh)
	_hh_by[str(hh["id"])] = hh
	var slug := get_settlement_slug()
	for k in range(n):
		var age := "child" if k >= 2 and _h(ci, 1) < 0.24 else ("elder" if k >= 2 and _h(ci, 2) < 0.12 else "adult")
		var body := "mpfb_male" if _h(ci, 9) < 0.52 else "mpfb_female"
		var tier := _tier_for_place(p, ci)
		var cult := _people_culture_for_place(p, ci)
		if KratorSimCrowdScript.has_character_pieces() and not KratorSimCrowdScript.has_tier_pieces(cult, tier, body):
			for fb_t: String in [str(get_tiers()[0]), "town", "peasant"]:
				if KratorSimCrowdScript.has_tier_pieces(cult, fb_t, body):
					tier = fb_t
					break
		var c := {
			"id": "%s.cit.%d" % [slug, ci],
			"home": id,
			"born": "%s/%d" % [id, k],
			"hh": hh["id"],
			"bed": _bed_at[places_reg.bed_take(id)],
			"age": age,
			"people": cult,
			"tier": tier,
			"body": body,
			"role": tier,
			"group": "town",
			"work": "",
			"shift": "early" if _h(ci, 5) < 0.6 else "late",
			"needs": {
				"eat": 0.48 + 0.34 * _h(ci, 11),
				"drink": 0.50 + 0.35 * _h(ci, 12),
				"sleep": 0.58 + 0.25 * _h(ci, 13),
				"social": 0.55 + 0.30 * _h(ci, 14),
				"rest": 0.65 + 0.25 * _h(ci, 15),
			},
			"meals": 0,
			"drinks": 0,
			"act": "IDLE",
			"place": id,
			"spot": p["door"],
			"pos": p["door"],
			"path": [],
			"t0": 0.0,
			"t1": 0.0,
			"task_end": 0.0,
			"seed": ci,
			"heat": 0.0,
			"exposure": "home",
			"is_isle": false,
		}
		citizens.append(c)
		(hh["members"] as Array).append(c["id"])
		ci += 1


func _people_close() -> void:
	var open := {}
	for id: String in _open_posts:
		open[id] = int(open.get(id, 0)) + 1
	_open_posts.clear()
	var by_home := {}
	for c: Dictionary in citizens:
		if str(c["age"]) == "adult" and str(c["work"]) == "":
			(by_home.get_or_add(str(c["home"]), []) as Array).append(c)
	var pairs_prio: Array = []
	var pairs_rest: Array = []
	var h_at := {}
	for id2: String in open:
		var d: Vector2 = places[id2]["door"]
		h_at[id2] = _gh(d.x, d.y)
	for h: String in by_home:
		var hd: Vector2 = places[h]["door"]
		var hh_y := _gh(hd.x, hd.y)
		for id3: String in open:
			var eu := hd.distance_to(places[id3]["door"] as Vector2)
			if eu >= COMMUTE_WAY_M:
				continue
			var m := eu + CLIMB * absf(hh_y - float(h_at[id3]))
			if m >= COMMUTE_M * 1.35:
				continue
			var p3: Dictionary = places[id3]
			var is_prio := not (p3["lines"] as Array).is_empty() or str(p3["kind"]) == "market" or depots.has(id3)
			if is_prio:
				pairs_prio.append([m, h, id3])
			else:
				pairs_rest.append([m, h, id3])
	pairs_prio.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	pairs_rest.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var assigned_n := {}
	var dealt := 0
	# Pass 1: give every reachable production works & market depot at least 2 local workers first
	for round_k in range(2):
		var cap_here := 2 if round_k == 0 else 99
		for pr: Array in (pairs_prio if round_k == 0 else (pairs_prio + pairs_rest)):
			var h_id: String = str(pr[1])
			var w_id: String = str(pr[2])
			var who: Array = by_home[h_id]
			if who.is_empty() or int(open[w_id]) <= 0 or int(assigned_n.get(w_id, 0)) >= cap_here:
				continue
			if _way(h_id, w_id) > COMMUTE_WAY_M:
				continue
			var take_n := mini(who.size(), mini(int(open[w_id]), maxi(1, cap_here - int(assigned_n.get(w_id, 0)))))
			if round_k == 1:
				take_n = mini(take_n, 2)
			for _t in range(take_n):
				(who.pop_back() as Dictionary)["work"] = w_id
				open[w_id] = int(open[w_id]) - 1
				assigned_n[w_id] = int(assigned_n.get(w_id, 0)) + 1
				dealt += 1
	# Pass 2: prevent fragile single-worker rosters (if a 2+ post workplace only got 1 worker, add a 2nd within COMMUTE_WAY_M or release)
	for w_chk: String in assigned_n.keys():
		if int(assigned_n[w_chk]) != 1:
			continue
		var best_h := ""
		var best_w := COMMUTE_WAY_M
		for h2: String in by_home:
			if (by_home[h2] as Array).is_empty():
				continue
			if (places[h2]["door"] as Vector2).distance_to(places[w_chk]["door"] as Vector2) > COMMUTE_WAY_M:
				continue
			var w2 := _way(h2, w_chk)
			if w2 <= best_w:
				best_w = w2
				best_h = h2
		if best_h != "" and int(open.get(w_chk, 0)) > 0:
			((by_home[best_h] as Array).pop_back() as Dictionary)["work"] = w_chk
			open[w_chk] = int(open[w_chk]) - 1
			assigned_n[w_chk] = 2
			dealt += 1
		elif int(places[w_chk]["posts"]) >= 2:
			for c_rel: Dictionary in citizens:
				if str(c_rel["work"]) == w_chk:
					c_rel["work"] = ""
					open[w_chk] = int(open.get(w_chk, 0)) + 1
					assigned_n[w_chk] = 0
					dealt -= 1
	var vacant := 0
	for id5: String in open:
		vacant += int(open[id5])
	metrics["posts_dealt"] = dealt
	metrics["posts_vacant"] = vacant
	metrics["households"] = households.size()
	_workers.clear()
	for c2: Dictionary in citizens:
		if str(c2["work"]) != "":
			_workers.append(c2)


func _build_seats() -> void:
	var dims3 := _ensure_catalog_dims3()
	var S := KSeats.new()
	var subroom_to_place := {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p.get("outdoor", false)) or not p.has("lot"):
			continue
		# Index seats for inhabited houses and all indoor non-house venues (teahouses, shops, halls, temples, works)
		if str(p["kind"]) == "house" and not _inhabited_lots.has(id):
			continue
		for r_v: Variant in (XaFurnish.plan_lot(p["lot"])["records"] as Array):
			var r: Dictionary = r_v
			var key := str(r.get("key", ""))
			if KSeats.kind_of(key) == "" or r.has("layer"):
				continue
			var sub := str(r.get("room", id))
			subroom_to_place[sub] = id
			var dm: Vector3 = dims3.get(key, Vector3(1.1, 0.78, 0.65))
			S.add_piece(key, Vector3(float(r["x"]), float(r["y"]), float(r["z"])), float(r.get("ry", 0.0)), dm, sub, NAN)
	for er_v: Variant in _extra_furnish_records():
		var er: Dictionary = er_v
		var ekey := str(er.get("key", ""))
		if KSeats.kind_of(ekey) == "":
			continue
		var pid := str(er.get("place", er.get("room", "")))
		if not places.has(pid):
			continue
		var esub := str(er.get("room", pid))
		subroom_to_place[esub] = pid
		var edm: Vector3 = dims3.get(ekey, Vector3(1.2, 0.85, 0.75))
		S.add_piece(ekey, Vector3(float(er["x"]), float(er["y"]), float(er["z"])), float(er.get("ry", 0.0)), edm, esub, NAN)
	S.link()
	for s_v: Variant in S.seats:
		var s: Dictionary = s_v
		var sub2 := str(s["room"])
		if subroom_to_place.has(sub2):
			s["room"] = subroom_to_place[sub2]
	seats = S
	metrics["seats"] = S.seats.size()


# ------------------------------------------------------------------------------ Stocks, Money & Ledger
func _seed_stocks() -> void:
	var dens := get_kg_m3()
	var sseed := get_store_seed()
	var rseed := get_raw_seed()
	money["treasury"] = opening_treasury
	for id: String in place_ids:
		var p: Dictionary = places[id]
		for gk: String in (p["keep"] as Dictionary):
			if dens.has(gk):
				KTownStore.put(p, gk, float(p["keep"][gk]), dens)
		if bool(p.get("store", false)) and not target.has(id):
			for gs: String in sseed:
				if dens.has(gs):
					KTownStore.put(p, gs, float(sseed[gs]), dens)
			for gr: String in rseed:
				if dens.has(gr):
					KTownStore.put(p, gr, float(rseed[gr]), dens)
		for l_v: Variant in (p["lines"] as Array):
			var rc: Dictionary = (l_v as Dictionary)["rc"]
			for gi_raw: String in (rc["in"] as Dictionary):
				if gi_raw == "water":
					continue
				var gi := gi_raw.get_slice("|", 0)
				if dens.has(gi):
					KTownStore.put(p, gi, float((l_v as Dictionary)["nominal"]) * float(rc["in"][gi_raw]) * 8.0, dens)
			for go: String in (rc["out"] as Dictionary):
				if dens.has(go):
					KTownStore.put(p, go, float((l_v as Dictionary)["nominal"]) * float(rc["out"][go]) * 8.0, dens)
	for d_id: String in depots:
		for g_t: String in target[d_id]:
			var lack := float(target[d_id][g_t]) - float((places[d_id]["stock"] as Dictionary).get(g_t, 0.0))
			if lack > 0.0 and dens.has(g_t):
				KTownStore.put(places[d_id], g_t, lack, dens)
	var n_rest := maxi(0, census - citizens.size())
	if n_rest > 0:
		var diet := get_diet()
		var g_rest := {}
		var stock_r := {}
		for g_r: String in diet:
			if dens.has(g_r):
				g_rest[g_r] = {"kg": 1.0, "m3": 1.0 / float(dens[g_r])}
				stock_r[g_r] = float(n_rest) * float(diet[g_r]) * 3.0
		rest = KTownAbstract.new({
			"id": "%s.rest" % get_settlement_slug(),
			"name": "the rest of " + get_city_title(),
			"people": n_rest,
			"goods": g_rest,
			"stock": stock_r,
			"store": {"cap_kg": float(n_rest) * 4.0, "cap_m3": float(n_rest) * 0.012},
			"use": diet,
			"spoil": get_spoil(),
			"govern": {"cover": 3.0},
		})
	metrics["as_totals"] = n_rest
	books = KTownBooks.new()
	governor = KTownGovern.new(govern_cfg)


func _acct_hh(hh: Dictionary) -> String:
	return "hh:" + str(hh["id"])


func _acct_place(p: Dictionary) -> String:
	return "till:" + str(p["id"])


func _acct_cv(cv: Dictionary) -> String:
	return "cv:" + str(cv["id"])


func _open_money() -> void:
	var cur := get_currency()
	var tr_id := get_treasury_id()
	var slug := get_settlement_slug()
	kmoney = KMoney.new({cur: {"name": get_currency_label(), "talent": 1.0}})
	KTownMoney.open_account(kmoney, {"id": tr_id, "owner": slug + ":council", "kind": "treasury", "currency": cur,
		"settlement": slug, "name": "the treasury of " + get_city_title()}, float(money["treasury"]))
	for id: String in place_ids:
		var p: Dictionary = places[id]
		KTownMoney.open_account(kmoney, {"id": _acct_place(p), "owner": id, "owned_by": tr_id, "kind": "workplace",
			"currency": cur, "settlement": slug, "name": id}, float(p["cash"]))
	for hh: Dictionary in households:
		KTownMoney.open_account(kmoney, {"id": _acct_hh(hh), "owner": str(hh["id"]), "kind": "household",
			"currency": cur, "settlement": slug, "name": "house %s" % str(hh["home"])}, float(hh["purse"]))
	KTownMoney.open_account(kmoney, {"id": "player", "owner": "player", "kind": "player", "currency": cur, "name": "your purse"}, PLAYER_PURSE)
	for id2: String in (kmoney.get("order") as Array):
		_mirror(id2)
	kmoney.call("open_books")


func _register_goods() -> void:
	var specs := {}
	var pref := get_item_prefix()
	var foods := get_food()
	var pr := get_price()
	for g: String in pr:
		specs[pref + g] = {"label": g.replace("_", " ").replace("-", " ").capitalize(), "unit_kg": 1.0, "food": foods.has(g), "stack": 50}
	KItems.register_goods(specs)


func _pay(from: String, to: String, amount: float, why: String) -> float:
	var k: float = KTownMoney.pay(kmoney, from, to, amount, why)
	if kmoney != null and from != to:
		_mirror(from)
		_mirror(to)
	return k


func _mirror(id: String) -> void:
	var v: float = KTownMoney.balance(kmoney, id)
	if id == get_treasury_id():
		money["treasury"] = v
	elif id.begins_with("till:"):
		var p: Dictionary = places.get(id.substr(5), {})
		if not p.is_empty():
			p["cash"] = v
	elif id.begins_with("hh:"):
		if _hh_by.has(id.substr(3)):
			_hh_by[id.substr(3)]["purse"] = v
	elif id.begins_with("cv:"):
		for cv: Dictionary in caravans:
			if str(cv["id"]) == id.substr(3):
				cv["purse"] = v
				return


func money_mirror_off() -> Array:
	if kmoney == null:
		return []
	var pairs: Array = [[get_treasury_id(), float(money["treasury"])]]
	for id: String in place_ids:
		pairs.append([_acct_place(places[id]), float((places[id] as Dictionary)["cash"])])
	for hh: Dictionary in households:
		pairs.append([_acct_hh(hh), float(hh["purse"])])
	return KTownMoney.mirror_off(kmoney, pairs)


func _sum_goods() -> Dictionary:
	var tot := {}
	for g: String in get_goods():
		tot[g] = 0.0
	for id: String in stock_ids:
		var st: Dictionary = (places[id] as Dictionary)["stock"]
		for g2: String in st:
			if tot.has(g2):
				tot[g2] = float(tot[g2]) + float(st[g2])
	for hh_v: Variant in households:
		var pt: Dictionary = (hh_v as Dictionary)["pantry"]
		for g3: String in pt:
			if tot.has(g3):
				tot[g3] = float(tot[g3]) + float(pt[g3])
	for c_b: Dictionary in citizens:
		for k_b: String in ["bag", "load"]:
			var bag: Dictionary = c_b.get(k_b, {})
			for g4: String in bag:
				if tot.has(g4):
					tot[g4] = float(tot[g4]) + float(bag[g4])
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "here":
			var cr: Dictionary = cv["cargo"]
			for g5: String in cr:
				if tot.has(g5):
					tot[g5] = float(tot[g5]) + float(cr[g5])
	return tot


func _sum_money() -> float:
	var m := float(money["treasury"])
	for hh_v: Variant in households:
		m += float((hh_v as Dictionary)["purse"])
	for id: String in place_ids:
		m += float((places[id] as Dictionary)["cash"])
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "here":
			m += float(cv["purse"])
	return m


func reset_ledger() -> void:
	ledger = KTownBooks.ledger_open(_sum_goods())
	money["opening"] = _sum_money()
	money["imported"] = 0.0
	money["exported"] = 0.0
	money["stolen"] = 0.0


func _book(col: String, g: String, q: float) -> void:
	if q <= 0.0 or not ledger.has(g):
		return
	KTownBooks.ledger_book(ledger, col, g, q)


func get_ledger_report() -> Dictionary:
	var goods := get_goods()
	var gr: Dictionary = KTownBooks.ledger_residuals(goods, KTownBooks.by_good(ledger), _sum_goods())
	var rows: Dictionary = gr["rows"]
	var max_err := float(gr["max_abs_residual"])
	for g: String in goods:
		(rows[g] as Dictionary)["error"] = absf(float((rows[g] as Dictionary)["residual"]))
	var exp_m := float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"])
	var act_m := _sum_money()
	var m_err := absf(exp_m - act_m)
	max_err = maxf(max_err, m_err)
	rows["qud"] = {"opening": money["opening"], "imported": money["imported"], "exported": money["exported"], "closing": act_m, "error": m_err}
	return {"ok": max_err <= 0.05, "max_err": max_err, "max_abs_residual": float(gr["max_abs_residual"]), "money_residual": m_err, "rows": rows}


# ------------------------------------------------------------------------------ Event-Driven Time & Tasks
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


func _hh(c: Dictionary) -> Dictionary:
	return _hh_by.get(str(c["hh"]), households[0])


func _lived() -> float:
	return clock_min - _lived_off


func _due_at(c: Dictionary) -> void:
	var k := maxi(int(float(c["task_end"])), _next_key)
	c["due"] = k
	var b: PackedInt32Array = _buckets.get(k, PackedInt32Array())
	b.append(int(c["seed"]))
	_buckets[k] = b


func fresh_needs(c: Dictionary) -> Dictionary:
	var now := _lived()
	var dt := now - float(c.get("needs_t", now))
	if dt > 0.0:
		KTownNeeds.drain(c["needs"], dt)
	c["needs_t"] = now
	return c["needs"]


func _build_task_chain() -> void:
	var foods := get_food()
	var meal_kg := get_meal_kg()
	_task_chain = KTownTask.chain({
		"urgent_eat": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool:
				return float((c["needs"] as Dictionary)["eat"]) < 0.24,
			_task_eat),
		"urgent_drink": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool:
				return float((c["needs"] as Dictionary)["drink"]) < 0.22,
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(str(c["place"]), "DRINK")),
		"night": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				if float((t["n"] as Dictionary)["eat"]) < NEED_EAT_LOW and KTownNeeds.has_meal(_hh(c)["pantry"], foods, meal_kg):
					return false
				return bool(t["night"]) or float((t["n"] as Dictionary)["sleep"]) < 0.24,
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task(str(c["home"]), "SLEEP", SLEEP_STRETCH_MIN)),
		"eat": KTownTask.meal_step(KTownNeeds.meal_policy("meter", {"below": NEED_EAT_LOW}), _task_eat),
		"drink": KTownTask.need_step("drink", func(c: Dictionary, _t: Dictionary) -> Dictionary:
				return KTownTask.act(str(c["place"]), "DRINK"), NEED_DRINK_LOW),
		"work": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(c["age"]) == "adult" and str(c["work"]) != "" and float(t["h"]) >= 6.5 and float(t["h"]) < 18.5,
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(str(c["work"]), "WORK")),
		"social": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool:
				return float((t["n"] as Dictionary)["social"]) < 0.45,
			_task_social),
	}, ["urgent_eat", "urgent_drink", "night", "eat", "drink", "work", "social"],
	func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(str(c["home"]), "RELAX"))


func _choose_task(c: Dictionary) -> void:
	if _task_chain.is_empty():
		_build_task_chain()
	var h := _hour_of(clock_min)
	var ctx := {"now": clock_min, "h": h, "n": c["needs"], "night": KTownTask.is_night(h, 22.0, 5.5)}
	var t: Dictionary = KTownTask.settle(KTownTask.choose(_task_chain, c, ctx), func(id: String) -> bool: return places.has(id), str(c["home"]))
	var cur_p := str(c.get("place", ""))
	var h_p := str(c.get("home", ""))
	if not (c.get("bag", {}) as Dictionary).is_empty() and h_p != "" and h_p != cur_p and places.has(h_p) and (cur_p == "" or not places.has(cur_p) or _way(cur_p, h_p) <= MAX_LEG_M):
		t = KTownTask.act(h_p, "EAT") if float((c["needs"] as Dictionary)["eat"]) < NEED_EAT_LOW else KTownTask.task(h_p, "RELAX", 4.0)
	var dst_p := str(t["dest"])
	if cur_p != "" and cur_p != dst_p and places.has(cur_p) and places.has(dst_p) and _way(cur_p, dst_p) > MAX_LEG_M:
		var old_d := _way(cur_p, dst_p)
		var w_p := str(c.get("work", ""))
		if h_p != "" and h_p != cur_p and h_p != dst_p and places.has(h_p) and _way(cur_p, h_p) <= MAX_LEG_M and _way(h_p, dst_p) < old_d:
			t = KTownTask.task(h_p, "RELAX", 4.0)
		elif w_p != "" and w_p != cur_p and w_p != dst_p and places.has(w_p) and _way(cur_p, w_p) <= MAX_LEG_M and _way(w_p, dst_p) < old_d:
			t = KTownTask.task(w_p, "RELAX", 4.0)
		else:
			var best_mid := ""
			var best_rem := old_d
			for d_id: String in depots:
				if d_id == cur_p or d_id == dst_p or not places.has(d_id):
					continue
				if _way(cur_p, d_id) <= MAX_LEG_M:
					var rem := _way(d_id, dst_p)
					if rem < best_rem:
						best_rem = rem
						best_mid = d_id
			t = KTownTask.task(best_mid, "DRINK", 3.0) if best_mid != "" else KTownTask.task(cur_p, "RELAX", 4.0)
	_assign(c, str(t["dest"]), str(t["act"]), float(t["dur"]))


func _food_coming(c: Dictionary) -> bool:
	var members: Array = _hh(c)["members"]
	var want := maxi(1, ceili(float(members.size()) / 6.0))
	var going := 0
	var foods := get_food()
	var meal_kg := get_meal_kg()
	for oid: String in members:
		if oid == str(c["id"]):
			continue
		var o: Dictionary = citizens[int(oid.get_slice(".", 2))]
		var bag: Dictionary = o.get("bag", {})
		var fed := str(o["act"]) == "BUY"
		for g: String in foods:
			if float(bag.get(g, 0.0)) >= meal_kg:
				fed = true
				break
		if fed:
			going += 1
	return going >= want


func _near_places(from_id: String, what: String) -> Array:
	var k := what + ":" + from_id
	if _near_memo.has(k):
		return _near_memo[k]
	var at: Vector2 = (places.get(from_id, {}) as Dictionary).get("door", Vector2.ZERO)
	var foods := get_food()
	var ids: Array = []
	var near: Array = []
	var added := {}
	if what == "food":
		# Always include nearby district market depots first so un-serviced small stalls never push depots out of the slice
		for d_id: String in depots:
			var dd := at.distance_to(places[d_id]["door"] as Vector2)
			if dd <= MAX_LEG_M + 30.0:
				near.append([dd, d_id])
				added[d_id] = true
		ids = stock_ids.filter(func(id: String) -> bool:
			if added.has(id):
				return false
			var p: Dictionary = places[id]
			var sells_food := (p["shop"] as Array).any(func(g: String) -> bool: return foods.has(g))
			if not sells_food:
				return false
			return not (p["keep"] as Dictionary).is_empty() or not (p["lines"] as Array).is_empty())
	else:
		ids = places_reg.by_act("SOCIALIZE", ["house"])
	var others: Array = []
	for id2: String in ids:
		var d := at.distance_to(places[id2]["door"] as Vector2)
		if d <= MAX_LEG_M + 30.0:
			others.append([d, id2])
	others.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	near.append_array(others.slice(0, 12))
	if places.has(from_id):
		for q: Array in near:
			q[0] = _way(from_id, str(q[1]))
		near.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	_near_memo[k] = near
	return near


func _food_near(c: Dictionary) -> Dictionary:
	var foods := get_food()
	var meal_kg := get_meal_kg()
	var pid := str(c.get("place", ""))
	var hid := str(c.get("home", ""))
	if pid != "" and places.has(pid):
		for q: Array in _near_places(pid, "food"):
			var sid: String = str(q[1])
			if float(q[0]) > MAX_LEG_M or (hid != "" and places.has(hid) and _way(sid, hid) > MAX_LEG_M):
				continue
			var st: Dictionary = places[sid]["stock"]
			for g: String in foods:
				if float(st.get(g, 0.0)) >= meal_kg:
					return places[sid]
	if hid != "" and hid != pid and places.has(hid):
		# If currently away from home (e.g. at work) and no shop on the homeward side has stock, check if home's own depot does;
		# returning {} lets _task_eat walk the citizen home first (< MAX_LEG_M) before shopping locally.
		for qh: Array in _near_places(hid, "food"):
			var shid: String = str(qh[1])
			if float(qh[0]) > MAX_LEG_M:
				break
			var sth: Dictionary = places[shid]["stock"]
			for gh: String in foods:
				if float(sth.get(gh, 0.0)) >= meal_kg:
					if pid != "" and places.has(pid) and _way(pid, shid) <= MAX_LEG_M:
						return places[shid]
					return {}
	var at: Vector2 = c.get("spot", Vector2.ZERO)
	var best := {}
	var bd := MAX_LEG_M
	for id: String in stock_ids:
		var p: Dictionary = places[id]
		if not (bool(p["store"]) or not (p["shop"] as Array).is_empty()):
			continue
		if at.distance_to(p["door"] as Vector2) > MAX_LEG_M:
			continue
		var st2: Dictionary = p["stock"]
		var has_f := false
		for g2: String in foods:
			if float(st2.get(g2, 0.0)) >= meal_kg:
				has_f = true
				break
		if not has_f:
			continue
		var d := _way(pid, id) if (pid != "" and places.has(pid)) else at.distance_to(p["door"] as Vector2)
		if d < bd and (hid == "" or not places.has(hid) or _way(id, hid) <= MAX_LEG_M):
			bd = d
			best = p
	return best


func _task_eat(c: Dictionary, _t: Dictionary) -> Dictionary:
	var pt: Dictionary = _hh(c)["pantry"]
	var bag0: Dictionary = c.get("bag", {})
	var foods := get_food()
	var meal_kg := get_meal_kg()
	for g: String in foods:
		if float(pt.get(g, 0.0)) >= meal_kg or float(bag0.get(g, 0.0)) >= meal_kg:
			return KTownTask.act(str(c["home"]), "EAT")
	if _food_coming(c):
		return KTownTask.act(str(c["home"]), "RELAX")
	var st := _food_near(c)
	if not st.is_empty():
		return KTownTask.act(str(st["id"]), "BUY")
	return KTownTask.act(str(c["home"]), "RELAX")


func _nearest_social(c: Dictionary, h: float) -> String:
	var lim := SOCIAL_WALK_MIN * WALK_M_MIN
	var pid := str(c.get("place", ""))
	var hid := str(c.get("home", ""))
	if pid == "" or not places.has(pid):
		return ""
	for q: Array in _near_places(pid, "social"):
		var id: String = str(q[1])
		if float(q[0]) > lim:
			break
		if hid != "" and places.has(hid) and _way(id, hid) > MAX_LEG_M:
			continue
		var p: Dictionary = places[id]
		var room := (p["spots"] as Array).size()
		if not jobs.has(id):
			room *= 2
		if (p["taken"] as Dictionary).size() < room and places_reg.open_at(id, h):
			return id
	return ""


func _task_social(c: Dictionary, t: Dictionary) -> Dictionary:
	var pick := _nearest_social(c, float(t["h"]))
	return {} if pick == "" else KTownTask.act(pick, "SOCIALIZE")


func _assign(c: Dictionary, dest: String, act: String, dur: float, at: Variant = null) -> void:
	var p: Dictionary = places[dest]
	var here: Vector2 = (citizen_pos(c)["pos"] as Vector2) if clock_min < float(c.get("t1", 0.0)) else (c["spot"] as Vector2)
	if c.get("mv_at") is Vector3:
		var at0: Vector3 = c["mv_at"]
		if Vector2(at0.x, at0.z).distance_to(here) < 25.0:
			here = Vector2(at0.x, at0.z)
	var was_moving := clock_min < float(c.get("t1", 0.0))
	if c.has("seat") and seats != null and not was_moving and not (at is Vector2) and str(c["place"]) == dest and SEAT_FOR.has(act):
		c["act"] = act
		c["seat_for"] = str(SEAT_FOR[act])
		c["task_end"] = clock_min + dur
		c.erase("rise")
		_due_at(c)
		return
	var rise_min := 0.0
	c.erase("rise")
	if c.has("seat"):
		if seats != null:
			if not was_moving:
				rise_min = (KSeats.UP_S + KSeats.SWAP_S * 0.5) * _mps
				c["rise"] = {"id": str(c["seat"]), "purpose": str(c.get("seat_for", "relax")), "from": clock_min, "until": clock_min + rise_min}
			seats.call("release", str(c["id"]))
		c.erase("seat")
	if c.has("slot"):
		KTownPlaces.release_slot(places.get(str(c["place"]), {}), int(c["slot"]))
		c.erase("slot")
	if c.has("stand_key"):
		places_reg.stand_release(str(c["id"]), c["stand_key"])
		c.erase("stand_key")
	var target_pt: Vector2 = p["door"]
	var sid := ""
	if not (at is Vector2) and seats != null and SEAT_FOR.has(act) and not bool(p.get("outdoor", false)):
		sid = str(seats.call("find", str(SEAT_FOR[act]), Vector3((p["door"] as Vector2).x, 0.0, (p["door"] as Vector2).y), dest, 40.0))
		if sid != "":
			var st3: Vector3 = seats.call("stand_spot", sid)
			var spt := Vector2(st3.x, st3.z)
			if not places_reg.stand_clash(spt, str(c["id"])) and bool(seats.call("claim", sid, str(c["id"]))):
				target_pt = spt
				c["seat"] = sid
				c["seat_for"] = str(SEAT_FOR[act])
			else:
				sid = ""
	if sid != "":
		pass
	elif at is Vector2:
		var base_at: Vector2 = at
		target_pt = base_at
		var rk := 0
		while places_reg.stand_clash(target_pt, str(c["id"])) and rk < 32:
			rk += 1
			var ang := float(rk) * 2.39996
			target_pt = base_at + Vector2(cos(ang), sin(ang)) * (0.85 * float(1 + rk / 8))
	elif act == "SLEEP" or act == "REST":
		target_pt = c["bed"]
	elif not (p["spots"] as Array).is_empty():
		var got: Array = places_reg.take_slot(p, str(c["id"]), true, 4000)
		target_pt = got[1]
		c["slot"] = int(got[0])
		var ring: int = int(got[0]) / maxi(1, (p["spots"] as Array).size())
		if ring > int(metrics.get("slot_ring_max", 0)):
			metrics["slot_ring_max"] = ring
			metrics["slot_ring_at"] = "%s (%s, %s)" % [dest, str(p["key"]), act]
	elif bool(p.get("outdoor", false)):
		var base_d: Vector2 = p["door"]
		var dk := 0
		while places_reg.stand_clash(target_pt, str(c["id"])) and dk < 32:
			dk += 1
			var ang2 := float(dk) * 2.39996
			target_pt = base_d + Vector2(cos(ang2), sin(ang2)) * (0.85 * float(1 + dk / 8))
	var by_door := not bool(p["outdoor"]) or bool(p.get("by_door", false))
	var route: Array = []
	var from: Dictionary = places.get(str(c["place"]), {}) if leave_by_door and not was_moving else {}
	if not from.is_empty() and str(from["id"]) == dest:
		route = [here]
		by_door = true
	elif not from.is_empty() and (not bool(from["outdoor"]) or bool(from.get("by_door", false))):
		route = [here]
		route.append_array(find_route(from["door"], p["door"] if by_door else target_pt))
	else:
		route = find_route(here, p["door"] if by_door else target_pt)
	if by_door:
		route.append(target_pt)
	var L := 0.0
	for i in range(route.size() - 1):
		L += (route[i] as Vector2).distance_to(route[i + 1] as Vector2)
	c["path"] = route
	c["path_len"] = L
	c["speed"] = WALK_M_MIN
	c["t0"] = clock_min + rise_min
	c["t1"] = float(c["t0"]) + L / WALK_M_MIN
	c["task_end"] = float(c["t1"]) + dur
	c["act"] = act
	c["place"] = dest
	c["spot"] = target_pt
	c["pos"] = target_pt
	if c.has("slot") or c.has("seat") or bool(p.get("outdoor", false)):
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target_pt)
	_due_at(c)


func _bag_kg(c: Dictionary) -> float:
	return KTownCarry.load_kg(c.get("bag", {}))


func _complete(c: Dictionary) -> void:
	fresh_needs(c)
	var act := str(c["act"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var pt: Dictionary = hh["pantry"]
	var foods := get_food()
	var meal_kg := get_meal_kg()
	var pr := get_price()
	var tr_id := get_treasury_id()
	var bag: Dictionary = c.get("bag", {})
	if not bag.is_empty() and str(c["place"]) == str(c["home"]):
		for gb: String in bag:
			pt[gb] = float(pt.get(gb, 0.0)) + float(bag[gb])
		c["bag"] = {}
		metrics["bags_home"] = int(metrics.get("bags_home", 0)) + 1
	match act:
		"EAT":
			var g: String = KTownNeeds.eat_from(pt, foods, meal_kg)
			if g != "":
				_book("consumed", g, meal_kg)
				n["eat"] = 1.0
				c["meals"] = int(c.get("meals", 0)) + 1
				metrics["meals"] += 1
		"DRINK":
			_book("made", "water", 1.0)
			_book("consumed", "water", 1.0)
			n["drink"] = 1.0
			c["drinks"] = int(c.get("drinks", 0)) + 1
			metrics["drinks"] += 1
		"BUY":
			var p: Dictionary = places[c["place"]]
			var st: Dictionary = p["stock"]
			var bought := false
			var by_most: Array = foods.duplicate()
			by_most.sort_custom(func(a: String, b: String) -> bool: return float(st.get(a, 0.0)) > float(st.get(b, 0.0)))
			for g2: String in by_most:
				var basket := maxf(4.0, 2.2 * meal_kg * float((hh["members"] as Array).size()))
				var q := minf(minf(basket, BAG_KG - _bag_kg(c)), float(st.get(g2, 0.0)))
				var price := maxf(float(pr.get(g2, 0.5)), 0.01)
				var own := minf(q, floorf(float(hh["purse"]) / price * 100.0) / 100.0)
				var dole := maxf(0.0, minf(minf(q, DOLE_KG) - own, (float(money["treasury"]) - DOLE_FLOOR) / price))
				q = own + dole
				if q >= meal_kg:
					st[g2] = float(st[g2]) - q
					var bag2: Dictionary = c.get("bag", {})
					bag2[g2] = float(bag2.get(g2, 0.0)) + q
					c["bag"] = bag2
					_pay(_acct_hh(hh), _acct_place(p), own * price, "food")
					if dole > 0.0:
						_pay(tr_id, _acct_place(p), dole * price, "dole")
						metrics["dole_kg"] = float(metrics.get("dole_kg", 0.0)) + dole
						metrics["dole_qud"] = float(metrics.get("dole_qud", 0.0)) + dole * price
					metrics["purchases"] += 1
					bought = true
					break
			if not bought:
				n["eat"] = minf(1.0, float(n["eat"]) + 0.25)
		"HAUL":
			if _haul_done(c):
				return
		"FETCH":
			if _fetch(c):
				return
		"DELIVER":
			if _deliver(c):
				return
		"WORK":
			metrics["work_hours"] = float(metrics["work_hours"]) + 0.8
			if _take_job(c):
				return
		"SLEEP", "REST", "RELAX":
			n["sleep"] = minf(1.0, float(n["sleep"]) + 0.55)
			n["rest"] = 1.0
		"SOCIALIZE":
			n["social"] = 1.0
	_choose_task(c)


func _warm() -> void:
	clock_min -= LEAD_MIN
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	_next_key = int(clock_min)
	for c: Dictionary in citizens:
		c["task_end"] = clock_min + float(absi(str(c["id"]).hash()) % 5000) * 0.01
		c["needs_t"] = clock_min
		_due_at(c)
	_spawn_due_caravans(true)
	step_minutes(LEAD_MIN)
	# Reset pre-start warmup meal/drink tallies and re-open ledger cleanly at t_start
	for c2: Dictionary in citizens:
		c2["meals"] = 0
		c2["drinks"] = 0
	metrics["meals"] = 0
	metrics["drinks"] = 0
	reset_ledger()
	# Ensure every locally produced good has a bounded governor ceiling relative to opening holdings (G1)
	var open_tot := _sum_goods()
	var open_ts := _town_stock()
	for id_g: String in place_ids:
		for lv_g: Variant in ((places[id_g] as Dictionary).get("lines", []) as Array):
			var outs_g: Dictionary = ((lv_g as Dictionary)["rc"] as Dictionary).get("out", {})
			for go_g: String in outs_g:
				if go_g == "water":
					continue
				var base_g := maxf(float(open_tot.get(go_g, 0.0)), 40.0)
				var auto_max := float(open_ts.get(go_g, 0.0)) + 1.55 * base_g
				var cur_max := float((govern_policy.get(go_g, {}) as Dictionary).get("max", auto_max))
				govern_policy[go_g] = {"max": minf(cur_max, auto_max)}


func _spent() -> bool:
	return _t_end < INF and float(Time.get_ticks_usec()) > _t_end


func _run_due() -> void:
	var now_k := int(clock_min)
	while _next_key <= now_k:
		var got: PackedInt32Array = _buckets.get(_next_key, PackedInt32Array())
		var later := PackedInt32Array()
		var i := 0
		while i < got.size():
			if _spent():
				break
			var c: Dictionary = citizens[got[i]]
			i += 1
			if int(c.get("due", -1)) != _next_key:
				continue
			if float(c["task_end"]) <= clock_min:
				_complete(c)
			elif int(float(c["task_end"])) <= _next_key:
				later.append(int(c["seed"]))
			else:
				_due_at(c)
		var now_in: PackedInt32Array = _buckets.get(_next_key, PackedInt32Array())
		if i < got.size() or now_in.size() > got.size():
			var left := now_in.slice(i)
			left.append_array(later)
			_buckets[_next_key] = left
			if i < got.size():
				metrics["due_waiting"] = left.size()
				return
			if _next_key == now_k:
				return
			continue
		if _next_key == now_k:
			_buckets[_next_key] = later
			metrics["due_waiting"] = 0
			return
		_buckets.erase(_next_key)
		_next_key += 1
		for l: int in later:
			_due_at(citizens[l])


func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm := minf(SLICE_MIN, left)
		clock_min += dtm
		left -= dtm
		var hb := int(clock_min / 60.0)
		if hb != _last_hour_bucket:
			_last_hour_bucket = hb
			_hour_chores(hb)
		var db := int(clock_min / 1440.0)
		if db != _last_day_bucket:
			_last_day_bucket = db
			_chores.append(["day", _end_of_day])
		_tick_caravans()
		_run_chores()
		_run_due()
	_pose_pass()


func _hour_chores(hb: int) -> void:
	_chores.append(["govern", _govern_hour])
	_chores.append(["produce", _produce_hour])
	for k in range(PLAN_PARTS):
		_chores.append(["loads", _plan_part.bind(k)])
	_chores.append(["trains", _spawn_due_caravans.bind(false)])
	if rest != null:
		_chores.append(["rest", func() -> void: rest.call("hour", float(hb) * 60.0, 1.0)])


func _run_chores() -> void:
	while not _chores.is_empty():
		var ch: Array = _chores.pop_front()
		var t := Time.get_ticks_usec()
		(ch[1] as Callable).call()
		var by: Dictionary = metrics.get_or_add("chore_ms", {})
		by[ch[0]] = maxf(float(by.get(ch[0], 0.0)), float(Time.get_ticks_usec() - t) / 1000.0)
		if _t_end < INF:
			return


func _jump_to(to: float) -> void:
	_lived_off += to - clock_min
	clock_min = to
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	_next_key = int(clock_min)
	var all := PackedInt32Array()
	all.resize(citizens.size())
	for i in range(citizens.size()):
		var c: Dictionary = citizens[i]
		if float(c["t1"]) > clock_min:
			c["t1"] = clock_min
		c["task_end"] = clock_min
		c["due"] = _next_key
		all[i] = i
	_buckets = {_next_key: all}
	for cv: Dictionary in caravans:
		if str(cv["state"]) == "coming" and clock_min > float(cv["t_arrive"]):
			cv["t_leave"] = clock_min + STAY_MIN
	metrics["jumps"] = int(metrics.get("jumps", 0)) + 1


# ------------------------------------------------------------------------------ Production, Governor & Porters
func _books_totals() -> Dictionary:
	var out := {"made": {}, "used": {}, "short": short.duplicate(), "exported": {}, "imported": {}, "spoiled": {}}
	for g: String in ledger:
		var L: Dictionary = ledger[g]
		(out["made"] as Dictionary)[g] = float(L["made"])
		(out["used"] as Dictionary)[g] = float(L["consumed"])
		(out["exported"] as Dictionary)[g] = float(L["exported"])
		(out["imported"] as Dictionary)[g] = float(L["imported"])
		(out["spoiled"] as Dictionary)[g] = float(L["spoiled"])
	return out


func _town_stock() -> Dictionary:
	var pos := {}
	for id: String in stock_ids:
		var p_s: Dictionary = places[id]
		var st: Dictionary = p_s["stock"]
		for g: String in st:
			pos[g] = float(pos.get(g, 0.0)) + float(st[g])
		for hb_v: Variant in (p_s.get("hold", []) as Array):
			var h_out: Dictionary = (hb_v as Dictionary).get("out", {})
			for gh: String in h_out:
				pos[gh] = float(pos.get(gh, 0.0)) + float(h_out[gh])
	for c: Dictionary in _workers:
		if c.has("load"):
			var ld: Dictionary = c["load"]
			for g2: String in ld:
				pos[g2] = float(pos.get(g2, 0.0)) + float(ld[g2])
	return pos


func _govern_hour() -> void:
	books.call("observe", clock_min, _books_totals())
	var works := {}
	for id: String in place_ids:
		if not ((places[id] as Dictionary)["recipe"] as Dictionary).is_empty():
			works[id] = places[id]["recipe"]
	var view: Array = KTownLines.govern_view(works)
	var pos := _town_stock()
	gov_k = governor.call("look", clock_min, books, view[0], view[1], func(g: Variant) -> float: return float(pos.get(g, 0.0)), govern_policy)


func _work_space(p: Dictionary) -> Dictionary:
	if not bool(p["outdoor"]):
		return {"indoor": true, "windows": 1, "light": true, "night": false}
	var h := _hour_of(clock_min)
	return {"indoor": false, "light": false, "night": h < 6.0 or h >= 19.0}


func _book_made(made: Dictionary) -> void:
	for g: String in made:
		_book("made", g, float(made[g]))
		if g != "water":
			metrics["produced"] = float(metrics["produced"]) + float(made[g])


func _produce_hour() -> void:
	if _reg == null:
		_reg = KTownRegistry.shared()
	var now_h := clock_min / 60.0
	var present := KTownWork.present_by_place(citizens, clock_min)
	var left := {}
	var stock := _town_stock()
	for gp: String in govern_policy:
		left[gp] = maxf(0.0, float(govern_policy[gp]["max"]) - float(stock.get(gp, 0.0)))
	if not metrics.has("line_diag"):
		metrics["line_diag"] = {}
		metrics["batches"] = {}
	var dens := get_kg_m3()
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if (p["lines"] as Array).is_empty():
			continue
		_book_made(KTownLines.come_due(p, now_h))
		var hands := mini(int(present.get(id, 0)), int(p["posts"]))
		if hands <= 0:
			continue
		var r: Dictionary = KTownLines.run(p, hands, {
			"now_h": now_h, "k": KTownWork.rate(gov_k, id), "space": _work_space(p),
			"table": _reg.call("table"), "dens": dens, "left": left, "short": short,
			"diag": metrics["line_diag"], "batches": metrics["batches"],
		})
		_book_made(r["made"])
		for g_u: String in (r["used"] as Dictionary):
			_book("consumed", g_u, float(r["used"][g_u]))
		if bool(r["full"]):
			metrics["works_full_hours"] = int(metrics.get("works_full_hours", 0)) + 1


func _spare(p: Dictionary, g: String) -> float:
	return float((p["stock"] as Dictionary).get(g, 0.0)) - float((p["keep"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, str(p["id"]), g)


func _plan_part(k: int) -> void:
	var n := _served.size()
	for i in range(n * k / PLAN_PARTS, n * (k + 1) / PLAN_PARTS):
		var id: String = _served[i]
		var p: Dictionary = places[id]
		var src: Dictionary = places[depot_of[id]]
		var out: Array = jobs[src["id"]]
		for j in range(out.size() - 1, -1, -1):
			if str((out[j] as Dictionary)["to"]) == id:
				KTownCarry.drop(book, out[j])
				out.remove_at(j)
		for g: String in (p["keep"] as Dictionary):
			var keep := float(p["keep"][g])
			var coming := KTownCarry.coming_into(book, id, g)
			var have := float((p["stock"] as Dictionary).get(g, 0.0)) + coming
			if keep <= 0.0 or have >= keep * 0.75:
				continue
			var want := minf(minf(keep - have, room_for(p, g) - coming), _spare(src, g))
			while want > 0.05:
				var q := minf(want, HAUL_KG)
				out.append(KTownCarry.want(book, str(src["id"]), id, g, q, {"kind": "porter", "min_kg": 0.0, "job": true}))
				want -= q


func _take_job(c: Dictionary) -> bool:
	var out: Array = jobs.get(str(c["work"]), [])
	if out.is_empty() or not (c.get("load", {}) as Dictionary).is_empty():
		return false
	var h := _hour_of(clock_min)
	var n: Dictionary = c["needs"]
	if h < 6.5 or h >= 17.5 or float(n["eat"]) < NEED_EAT_LOW or float(n["drink"]) < NEED_DRINK_LOW:
		return false
	var w: Dictionary = out.pop_front()
	w["by"] = str(c["id"])
	c["job"] = w
	_assign(c, str(w["from"]), "FETCH", 3.0)
	return true


func _fetch(c: Dictionary) -> bool:
	var w: Dictionary = c.get("job", {})
	if w.is_empty():
		return false
	var g := str(w["g"])
	var q: float = KTownStore.take(places[str(w["from"])], g, minf(float(w["kg"]), HAUL_KG))
	if q <= 1e-6:
		KTownCarry.drop(book, w)
		c.erase("job")
		return false
	w["kg"] = q
	KTownCarry.take_up(w, q)
	c["load"] = {g: q}
	_assign(c, str(w["to"]), "DELIVER", 3.0)
	return true


func _deliver(c: Dictionary) -> bool:
	var w: Dictionary = c.get("job", {})
	var load: Dictionary = c.get("load", {})
	for g: String in load.keys():
		var q := _put(places[str(c["place"])], g, float(load[g]))
		load[g] = float(load[g]) - q
		metrics["carried_kg"] = float(metrics.get("carried_kg", 0.0)) + q
		if float(load[g]) <= 1e-6:
			load.erase(g)
	metrics["porter_trips"] = int(metrics.get("porter_trips", 0)) + 1
	var back := str(w.get("from", c.get("job_from", c["work"])))
	if not w.is_empty():
		KTownCarry.drop(book, w)
	c.erase("job")
	if load.is_empty():
		c.erase("job_from")
		return false
	c["job_from"] = str(c["work"]) if back == str(c["place"]) else back
	metrics["loads_back"] = int(metrics.get("loads_back", 0)) + 1
	_assign(c, str(c["job_from"]), "DELIVER", 3.0)
	return true


# ------------------------------------------------------------------------------ Barges & KBeast Caravans
func _setup_supply() -> void:
	supply.clear()
	var n_by := {}
	var sups := get_suppliers()
	var hkeys := get_harbour_depot_keys()
	for id: String in depots:
		var p: Dictionary = places[id]
		var door: Vector2 = p["door"]
		var S := {}
		if hkeys.has(str(p["key"])):
			var bsup: Dictionary = {}
			for R0: Dictionary in sups:
				if str(R0.get("by", "")) == "barge":
					bsup = R0
					break
			if not bsup.is_empty():
				var off_z := float(bsup.get("water_z", door.y - 160.0))
				S = {"by": "barge", "route": [Vector2(door.x, off_z), door], "name": str(bsup["name"]),
					"buys": bsup.get("buys", get_caravan_buys()), "purse": float(bsup.get("purse", CV_PURSE_DEFAULT))}
		if S.is_empty():
			var best_sup: Dictionary = {}
			var best_d := INF
			for R: Dictionary in sups:
				if str(R.get("by", "")) != "train":
					continue
				if R.has("x") and (door.x < float(R["x"][0]) or door.x >= float(R["x"][1])):
					continue
				if R.has("z") and (door.y < float(R["z"][0]) or door.y >= float(R["z"][1])):
					continue
				var gd := (R["gate"] as Vector2).distance_to(door)
				if gd < best_d:
					best_d = gd
					best_sup = R
			if best_sup.is_empty():
				for R2: Dictionary in sups:
					if str(R2.get("by", "")) == "train":
						best_sup = R2
						break
			if not best_sup.is_empty():
				var rt: Array = find_route(best_sup["gate"] as Vector2, door)
				if rt.size() >= 2:
					var last: Vector2 = rt[rt.size() - 2]
					if last.distance_to(door) > 9.0:
						rt[rt.size() - 1] = door + (last - door).normalized() * 5.0
				S = {"by": "train", "route": rt, "name": str(best_sup["name"]),
					"buys": best_sup.get("buys", get_caravan_buys()), "purse": float(best_sup.get("purse", CV_PURSE_DEFAULT))}
		if S.is_empty():
			continue
		var k := int(n_by.get(S["by"], 0))
		n_by[S["by"]] = k + 1
		S["hour"] = 6.0 + fposmod(float(k) * 1.7, 9.5)
		supply[id] = S
	metrics["barges_a_day"] = int(n_by.get("barge", 0))
	metrics["trains_a_day"] = int(n_by.get("train", 0))


func _setup_caravans() -> void:
	if crowd == null:
		return
	_caravan_spawner = KratorCaravanSpawnerScript.make()
	_caravan_spawner.name = "PackTrains"
	add_child(_caravan_spawner)
	var fauna := get_pack_fauna()
	for bi in range(6):
		var rig: Variant = _caravan_spawner.call("spawn_hitched_rig", {
			"fauna": fauna, "tack": get_pack_tack(bi), "trailer": "", "trailer_slots": [],
		})
		if rig is Dictionary and not (rig as Dictionary).is_empty():
			_beast_rigs.append(rig as Dictionary)
			_beast_states.append({})
	_caravan_spawner.visible = false


func _spawn_due_caravans(initial: bool) -> void:
	var day := int((clock_min + 360.0) / 1440.0)
	if int(metrics.get("trains_made_for", -1)) >= day:
		return
	metrics["trains_made_for"] = day
	var foods := get_food()
	var pkg := get_pack_kg()
	var slug := get_settlement_slug()
	for id: String in supply:
		var cid := "%s.supply.%d.%s" % [slug, day, id]
		if _spawned_cv_ids.has(cid):
			continue
		var S: Dictionary = supply[id]
		var t_arr := float(day) * 1440.0 + float(S["hour"]) * 60.0
		if initial and t_arr < clock_min:
			_spawned_cv_ids[cid] = true
			continue
		_spawned_cv_ids[cid] = true
		var rt: Array = S["route"]
		var L := 0.0
		for i in range(rt.size() - 1):
			L += (rt[i] as Vector2).distance_to(rt[i + 1] as Vector2)
		var cargo := {}
		var kg := 0.0
		for g: String in target[id]:
			var q := maxf(0.0, float(target[id][g]) * (1.0 + (0.45 if foods.has(g) else 0.0)) - float((places[id]["stock"] as Dictionary).get(g, 0.0)))
			q = minf(q, float(target[id][g]))
			if q > 0.05:
				cargo[g] = q
				kg += q
		var barge := str(S["by"]) == "barge"
		var beasts := 1 if barge else clampi(1 + ceili(maxf(kg, 150.0) / pkg), 2, TRAIN_BEASTS_MAX)
		var cap := BARGE_KG if barge else KTownCarry.pack_cap(beasts, pkg)
		if kg > cap:
			for g2: String in cargo:
				cargo[g2] = float(cargo[g2]) * cap / kg
			metrics["trains_overbooked"] = int(metrics.get("trains_overbooked", 0)) + 1
		var cr: Dictionary = KTownCarry.carrier(str(S["by"]), cid, {"cap_kg": cap})
		cr["load"] = cargo
		var pace := KGamePace.m_per_min(FERRY_MPS) if barge else CARAVAN_M_MIN
		caravans.append({
			"id": cid, "name": S["name"], "by": S["by"], "beasts": beasts, "glyptodonts": beasts,
			"carrier": cr, "cargo": cargo, "to": id, "buys": S["buys"], "purse": float(S["purse"]),
			"route": rt, "route_len": L, "t_start": t_arr - L / maxf(pace, 0.1), "t_arrive": t_arr,
			"t_leave": t_arr + STAY_MIN, "state": "coming",
		})


func caravan_cap(cv: Dictionary) -> float:
	return float((cv["carrier"] as Dictionary)["cap_kg"])


func caravan_kg(cv: Dictionary) -> float:
	return KTownCarry.load_kg((cv["carrier"] as Dictionary)["load"])


func _caravan_halt(cv: Dictionary) -> String:
	return str(cv["to"])


func _halt_store(cv: Dictionary) -> Dictionary:
	return places[str(cv["to"])]


func _coming_aboard(cv: Dictionary) -> float:
	return KTownCarry.coming_to_carrier(book, "cv", str(cv["id"]))


func _caravan_pose(cv: Dictionary, k_beast: int, t: float) -> Dictionary:
	var L := float(cv["route_len"])
	var route: Array = cv["route"]
	if route.size() < 2 or L <= 0.01:
		var p0: Vector2 = (route[0] as Vector2) if not route.is_empty() else Vector2.ZERO
		return {"pos": p0, "yaw": 0.0, "moving": false, "on": true, "s": 0.0}
	var pace := KGamePace.m_per_min(FERRY_MPS) if str(cv["by"]) == "barge" else CARAVAN_M_MIN
	var s: float
	if t < float(cv["t_arrive"]):
		s = (t - float(cv["t_start"])) * pace - float(k_beast) * BEAST_GAP
	elif t < float(cv["t_leave"]):
		s = L - minf(L * 0.5, float(k_beast) * BEAST_GAP)
	else:
		s = L - (t - float(cv["t_leave"])) * pace - float(k_beast) * BEAST_GAP
	if s < 0.0 or s > L:
		return {"on": false, "s": s}
	var acc := 0.0
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var sl := a.distance_to(b)
		if acc + sl >= s or i == route.size() - 2:
			var p: Vector2 = a.lerp(b, clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0))
			var d: Vector2 = (b - a).normalized() if sl > 1e-6 else Vector2(0.0, 1.0)
			return {"pos": p, "yaw": atan2(d.x, d.y), "moving": t < float(cv["t_arrive"]) or t >= float(cv["t_leave"]), "on": true, "s": s}
		acc += sl
	return {"on": false, "s": s}


func _tick_caravans() -> void:
	var cur := get_currency()
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "coming" and clock_min >= float(cv["t_arrive"]):
			cv["state"] = "here"
			metrics["caravan_arrivals"] += 1
			for g: String in (cv["cargo"] as Dictionary).keys():
				_book("imported", g, float((cv["cargo"] as Dictionary)[g]))
			var p_minor := int(round(float(cv["purse"]) * float(KMoney.MINOR)))
			var p_val := float(p_minor) / float(KMoney.MINOR)
			cv["purse"] = p_val
			money["imported"] = float(money["imported"]) + p_val
			if kmoney != null:
				if not bool(kmoney.call("has", _acct_cv(cv))):
					kmoney.call("account", {"id": _acct_cv(cv), "owner": str(cv["id"]), "kind": "caravan",
						"currency": cur, "settlement": "road", "name": str(cv["name"])})
				kmoney.call("mint", _acct_cv(cv), p_minor, "a train's purse")
				_mirror(_acct_cv(cv))
			if _trade_in(cv):
				_trade_out(cv)
				metrics["caravan_trades"] += 1
		elif str(cv["state"]) == "here" and clock_min >= float(cv["t_leave"]):
			cv["state"] = "gone"
			metrics["caravan_departures"] += 1
			for g2: String in (cv["cargo"] as Dictionary).keys():
				_book("exported", g2, float((cv["cargo"] as Dictionary)[g2]))
			(cv["cargo"] as Dictionary).clear()
			if kmoney != null and bool(kmoney.call("has", _acct_cv(cv))):
				var b_minor := int(kmoney.call("balance", _acct_cv(cv)))
				money["exported"] = float(money["exported"]) + float(b_minor) / float(KMoney.MINOR)
				kmoney.call("burn", _acct_cv(cv), b_minor, "a train gone")
			else:
				money["exported"] = float(money["exported"]) + float(cv["purse"])
			cv["purse"] = 0.0
	var keep: Array = []
	for cv_v2: Variant in caravans:
		var cv2: Dictionary = cv_v2
		if str(cv2["state"]) == "gone" and clock_min > float(cv2["t_leave"]) + float(cv2["route_len"]) / maxf(CARAVAN_M_MIN, 0.5) + 30.0:
			continue
		keep.append(cv2)
	caravans = keep


func _trade_in(cv: Dictionary) -> bool:
	var store := _halt_store(cv)
	if store.is_empty():
		return false
	var cargo: Dictionary = cv["cargo"]
	var pr := get_price()
	var foods := get_food()
	var tr_id := get_treasury_id()
	for g: String in cargo.keys():
		var q := _put(store, g, minf(float(cargo[g]), room_for(store, g)))
		cargo[g] = float(cargo[g]) - q
		var cost := q * float(pr.get(g, 1.0)) * 0.85
		var paid := _pay(tr_id, _acct_cv(cv), minf(cost, maxf(0.0, float(money["treasury"]) - 2000.0)), "the city's stores")
		metrics["owed"] = float(metrics.get("owed", 0.0)) + cost - paid
		if foods.has(g):
			metrics["food_in"] = float(metrics.get("food_in", 0.0)) + q
	return true


func _source_for(g: String) -> Dictionary:
	var best := {}
	var bq := 0.05
	for id: String in _buy_from:
		var p: Dictionary = places[id]
		if (p["stock"] as Dictionary).has(g):
			var q := _spare(p, g)
			if q > bq:
				bq = q
				best = p
	return best


func _trade_out(cv: Dictionary) -> void:
	_buy_from = _served.filter(func(id: String) -> bool: return depot_of.get(id, "") == cv["to"] and not (places[id]["lines"] as Array).is_empty())
	if _buy_from.is_empty():
		return
	var halt := _caravan_halt(cv)
	var cr: Dictionary = cv["carrier"]
	cr["ports"] = [halt]
	var pr := get_price()
	for g: String in (cv["buys"] as Array):
		var src := _source_for(g)
		if src.is_empty() or halt == "":
			continue
		var q2 := minf(_spare(src, g) * 0.85, float(cv["purse"]) / maxf(float(pr.get(g, 1.0)) * 1.1, 0.01) * 0.35)
		q2 = minf(q2, KTownCarry.room_of(cr, g) - _coming_aboard(cv))
		for c_h: Dictionary in _workers:
			if q2 <= 0.1:
				break
			if str(c_h["work"]) != str(src["id"]) or str(c_h["place"]) != str(src["id"]) or str(c_h["act"]) != "WORK" \
					or clock_min < float(c_h["t1"]) or not (c_h.get("load", {}) as Dictionary).is_empty():
				continue
			var q3 := minf(q2, HAUL_KG)
			(src["stock"] as Dictionary)[g] = float((src["stock"] as Dictionary)[g]) - q3
			c_h["load"] = {g: q3}
			c_h["haul_cv"] = str(cv["id"])
			c_h["haul_from"] = str(src["id"])
			var w: Dictionary = KTownCarry.want(book, str(src["id"]), halt, g, q3, {"kind": "porter", "cv": str(cv["id"]), "min_kg": 0.0})
			w["by"] = str(c_h["id"])
			KTownCarry.take_up(w, q3)
			c_h["haul_want"] = str(w["key"])
			q2 -= q3
			var n_b := maxi(1, int(cv.get("beasts", 1)))
			var bp: Dictionary = _caravan_pose(cv, int(metrics.get("caravan_hauls", 0)) % n_b, float(cv["t_arrive"]))
			_assign(c_h, halt, "HAUL", 3.0, bp.get("pos", null))
			metrics["caravan_hauls"] = int(metrics.get("caravan_hauls", 0)) + 1


func _haul_done(c: Dictionary) -> bool:
	var load: Dictionary = c.get("load", {})
	if load.is_empty():
		return false
	if bool(c.get("haul_back", false)):
		var home_p: Dictionary = places[str(c["place"])]
		for gb: String in load.keys():
			var got_b := _put(home_p, gb, float(load[gb]))
			load[gb] = float(load[gb]) - got_b
			if float(load[gb]) <= 1e-6:
				load.erase(gb)
		c.erase("haul_back")
		c.erase("haul_from")
		if not load.is_empty():
			c["haul_back"] = true
			c["haul_from"] = str(home_p["id"])
		return false
	var cv: Dictionary = {}
	for cv_v: Variant in caravans:
		if str((cv_v as Dictionary)["id"]) == str(c.get("haul_cv", "")) and str((cv_v as Dictionary)["state"]) == "here":
			cv = cv_v
	var w: Dictionary = KTownCarry.want_of(book, str(c.get("haul_want", "")))
	var back := {}
	var pr := get_price()
	var tr_id := get_treasury_id()
	for g: String in load:
		var q := float(load[g])
		if not cv.is_empty() and KTownCarry.room_of(cv["carrier"], g) >= q - 1e-6:
			var cost := minf(q * float(pr.get(g, 1.0)) * 1.1, float(cv["purse"]))
			KTownCarry.load_add(cv["cargo"], g, q)
			if not w.is_empty():
				KTownCarry.landed(w, q)
			_pay(_acct_cv(cv), tr_id, cost, "caravan buys")
		else:
			back[g] = q
	if not w.is_empty():
		KTownCarry.drop(book, w)
	c.erase("haul_want")
	c["load"] = back
	c.erase("haul_cv")
	if not back.is_empty() and places.has(str(c.get("haul_from", ""))):
		c["haul_back"] = true
		_assign(c, str(c["haul_from"]), "HAUL", 2.0)
		metrics["hauls_back"] = int(metrics.get("hauls_back", 0)) + 1
		return true
	c.erase("haul_from")
	return false


func _end_of_day() -> void:
	var stores: Array = []
	for id_s: String in stock_ids:
		stores.append((places[id_s] as Dictionary)["stock"])
	var rot: Dictionary = KTownSpoil.night(stores, get_spoil(), {"whole": false})
	for g_s: Variant in rot:
		_book("spoiled", str(g_s), float(rot[g_s]))
	var tills: Array = []
	for id: String in place_ids:
		tills.append(_acct_place(places[id]))
	var earners: Array = []
	for c: Dictionary in _workers:
		earners.append(_acct_hh(_hh(c)))
	var tr_id := get_treasury_id()
	KTownMoney.day_close(kmoney, tills, tr_id, earners, {"float": 40.0, "cap": 2.8, "reserve": 600.0}, _pay)
	var lack := opening_treasury - float(money["treasury"])
	if lack > 1.0 and kmoney != null:
		var m_minor := int(round(lack * float(KMoney.MINOR)))
		var m_val := float(m_minor) / float(KMoney.MINOR)
		kmoney.call("mint", tr_id, m_minor, "provincial revenue")
		_mirror(tr_id)
		money["imported"] = float(money["imported"]) + m_val
		metrics["revenue"] = float(metrics.get("revenue", 0.0)) + m_val
	if rest != null:
		var diet := get_diet()
		rest.call("night", clock_min)
		for g_d: String in diet:
			rest.call("land", g_d, float(rest.get("people")) * float(diet[g_d]) * 1.05, clock_min)


# ------------------------------------------------------------------------------ Embodiment, KBeast & Plinth Grounding
func pool_specs() -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	var tiers := get_tiers()
	var cults := get_pool_cultures()
	var slug := get_settlement_slug().capitalize()
	var sd := 9200 + absi(slug.hash()) % 1000
	for i in range(60):
		sd += 37
		var body := "mpfb_male" if i % 2 == 0 else "mpfb_female"
		var tier: String = str(tiers[i % tiers.size()])
		var cult: String = str(cults[i % cults.size()])
		if KratorSimCrowdScript.has_character_pieces() and not KratorSimCrowdScript.has_tier_pieces(cult, tier, body):
			var fixed := false
			for t_try: Variant in tiers:
				if KratorSimCrowdScript.has_tier_pieces(cult, str(t_try), body):
					tier = str(t_try)
					fixed = true
					break
			if not fixed:
				for fb_t2: String in ["town", "peasant", "trade"]:
					if KratorSimCrowdScript.has_tier_pieces(cult, fb_t2, body):
						tier = fb_t2
						break
		specs.append({
			"id": "%sCit_%02d" % [slug, i],
			"people": cult,
			"tier": tier,
			"body": body,
			"seed": sd,
			"group": "town",
			"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, 0, 0), 5.0)]},
		})
	return specs


func _configure_pool() -> void:
	if crowd == null:
		return
	var specs := pool_specs()
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 4)
	crowd.set("far_mesh_dist", 42.0)
	for i in range(specs.size()):
		_pool_groups[i] = "town"


func _draw_laid_containers() -> void:
	if crowd == null:
		return
	var recs: Array = []
	for id: String in stock_ids:
		for r_v: Variant in ((places[id] as Dictionary).get("containers", []) as Array):
			var r: Dictionary = r_v
			if bool(r.get("laid", false)):
				recs.append(r)
	if recs.is_empty():
		return
	var sr := XaFurnish.new().draw(self, recs, "LaidStoreContainers", false, 80.0)
	if sr != null:
		for b: Node in sr.find_children("*", "CollisionObject3D", true, false):
			not_floor[(b as CollisionObject3D).get_rid()] = true


func _scan(vp: Vector2) -> void:
	if crowd == null or citizens.is_empty():
		return
	for _k in range(mini(SCAN_N, citizens.size())):
		if _scan_at >= citizens.size():
			_scan_at = 0
			metrics["outdoor"] = _out_n
			_out_n = 0
		var c: Dictionary = citizens[_scan_at]
		var is_near := false
		if clock_min < float(c["t1"]):
			_out_n += 1
			is_near = (citizen_pos(c)["pos"] as Vector2).distance_squared_to(vp) < EMBODY_RADIUS * EMBODY_RADIUS * 1.5
		elif bool((places[str(c["place"])] as Dictionary)["outdoor"]) or c.has("seat"):
			_out_n += 1
			is_near = (c["spot"] as Vector2).distance_squared_to(vp) < EMBODY_RADIUS * EMBODY_RADIUS * 1.5
		if is_near:
			_near_ids[_scan_at] = true
		else:
			_near_ids.erase(_scan_at)
		_scan_at += 1


func _embody_cands(vp: Vector2) -> Array:
	var cands: Array = []
	for i: int in _near_ids:
		var cp := citizen_pos(citizens[i])
		if bool(cp["outdoor"]):
			var d: float = (cp["pos"] as Vector2).distance_to(vp)
			if d < EMBODY_RADIUS:
				cands.append([d, citizens[i]["id"]])
	return cands


func _pose_pass() -> void:
	var now: Array = []
	var drawn := {}
	for i: int in _slot_to_cit:
		var ci := int(str(_slot_to_cit[i]).get_slice(".", 2))
		if ci < 0 or ci >= citizens.size():
			continue
		var c: Dictionary = citizens[ci]
		var wp: Vector2 = _want_pos(c)["pos"]
		KMover.follow(c, Vector3(wp.x, 0.0, wp.y), clock_min, float(c.get("speed", WALK_M_MIN)), mover_book)
		now.append(c)
		drawn[c["id"]] = true
	for c2: Dictionary in _moved:
		if not drawn.has(c2["id"]):
			c2.erase("mv_at")
	_moved = now
	metrics["mover"] = KMover.report(mover_book)


func citizen_pos(c: Dictionary) -> Dictionary:
	var w := _want_pos(c)
	if not (c.get("mv_at") is Vector3):
		return w
	var at: Vector3 = c["mv_at"]
	var wp: Vector2 = w["pos"]
	var dp := Vector2(at.x, at.z)
	if dp.distance_squared_to(wp) > 1e-6:
		var dd := wp - dp
		w["pos"] = dp
		w["yaw"] = atan2(dd.x, dd.y)
		w["moving"] = true
		w["outdoor"] = true
		for k: String in ["seat", "purpose", "sat_t", "rise_t"]:
			w.erase(k)
	return w


func _want_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	var p: Dictionary = places.get(str(c["place"]), {})
	var rs: Dictionary = c.get("rise", {})
	if seats != null and not rs.is_empty() and t < float(rs["until"]) and (seats.get("by_id") as Dictionary).has(str(rs["id"])):
		var st: Vector3 = seats.call("stand_spot", str(rs["id"]))
		return {"pos": Vector2(st.x, st.z), "yaw": float(seats.call("facing", str(rs["id"]))), "moving": true, "outdoor": true,
			"seat": str(rs["id"]), "purpose": str(rs["purpose"]), "rise_t": (t - float(rs["from"])) / maxf(_mps, 1e-4)}
	if t < float(c["t1"]) and (c["path"] as Array).size() >= 2:
		var path: Array = c["path"]
		var s := (t - float(c["t0"])) * float(c.get("speed", WALK_M_MIN))
		var acc := 0.0
		for i in range(path.size() - 1):
			var a: Vector2 = path[i]
			var b: Vector2 = path[i + 1]
			var sl := a.distance_to(b)
			if acc + sl >= s:
				var q := a.lerp(b, (s - acc) / maxf(sl, 1e-6))
				var d := (b - a).normalized()
				return {"pos": q, "yaw": atan2(d.x, d.y), "moving": true, "outdoor": true}
			acc += sl
	if seats != null and c.has("seat"):
		return {"pos": c["spot"], "yaw": float(seats.call("facing", str(c["seat"]))), "moving": false, "outdoor": true,
			"seat": str(c["seat"]), "purpose": str(c.get("seat_for", "relax")), "sat_t": (t - float(c["t1"])) / maxf(_mps, 1e-4)}
	var indoor := not bool(p.get("outdoor", false)) or str(c["act"]) in ["SLEEP", "REST", "EAT"]
	return {"pos": c["spot"], "yaw": float(int(c["seed"]) % 360) * 0.0174533, "moving": false, "outdoor": not indoor}


func _is_not_floor(hit: Dictionary) -> bool:
	var rid: RID = hit["rid"]
	if not_floor.has(rid):
		return true
	var col: Object = hit.get("collider")
	if col is CharacterBody3D or col is RigidBody3D:
		not_floor[rid] = true
		return true
	if col is Node:
		var nd := col as Node
		if nd.name == "TalkHitbox" or nd.has_meta("krator_talk_npc") or is_ancestor_of(nd) or (crowd != null and crowd.is_ancestor_of(nd)):
			not_floor[rid] = true
			return true
	return false


func _stand_y(p: Vector2, gy: float) -> float:
	if not is_inside_tree():
		return gy
	var xf := global_transform
	var q := PhysicsRayQueryParameters3D.create(xf * Vector3(p.x, gy + PLINTH_MOST, p.y), xf * Vector3(p.x, gy - 1.5, p.y))
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(q)
	var past: Array[RID] = []
	while not hit.is_empty() and _is_not_floor(hit):
		past.append(hit["rid"])
		q.exclude = past
		hit = space.intersect_ray(q)
	return gy if hit.is_empty() else (xf.affine_inverse() * (hit["position"] as Vector3)).y


func _update_pack_trains(dt: float) -> void:
	if _caravan_spawner == null or _beast_rigs.is_empty():
		return
	var best := {}
	var bd := TRAIN_SIGHT
	for cv: Dictionary in caravans:
		if str(cv["by"]) != "train":
			continue
		var po := _caravan_pose(cv, 0, clock_min)
		if bool(po["on"]):
			var d := (po["pos"] as Vector2).distance_to(_eye)
			if d < bd:
				bd = d
				best = cv
	_caravan_spawner.visible = not best.is_empty()
	if best.is_empty():
		_shown_cv = ""
		return
	if _shown_cv != str(best["id"]):
		_shown_cv = str(best["id"])
		for bs_i in range(_beast_states.size()):
			_beast_states[bs_i] = {}
	var fauna := get_pack_fauna()
	var blen: float = float(KBeast.length_of(fauna))
	var pace_mps := KGamePace.TOWN_CARAVAN_MPS
	for bi in range(_beast_rigs.size()):
		var rig: Dictionary = _beast_rigs[bi]
		var po := _caravan_pose(best, bi, clock_min)
		var root := rig.get("beast_root") as Node3D
		var on := bi < int(best.get("beasts", 1)) and bool(po["on"])
		if root != null:
			root.visible = on
		if not on or root == null:
			continue
		var p_now: Vector2 = po["pos"]
		var po_ahd := _caravan_pose(best, bi, clock_min + KBeast.AHEAD_M / maxf(CARAVAN_M_MIN, 0.5))
		var p_ahd: Vector2 = po_ahd["pos"] if bool(po_ahd.get("on", false)) else p_now
		var yaw_r := float(po.get("yaw", 0.0))
		var rdir := Vector2(sin(yaw_r), cos(yaw_r))
		var moving := bool(po.get("moving", false)) and time_moves
		var st: Dictionary = KBeast.on_road(_beast_states[bi] as Dictionary, p_now, p_ahd, rdir, moving, maxf(dt, 0.0), pace_mps,
			{"len": blen, "seed": bi + 1})
		var bp: Vector2 = st["pos"]
		var byaw := float(st["yaw"])
		var lie_rot: Vector3 = KBeast.lie(ground, bp, byaw, blen)
		var local_xf := Transform3D(Basis.from_euler(lie_rot), Vector3(bp.x, _gh(bp.x, bp.y), bp.y))
		root.global_transform = global_transform * local_xf
		KBeast.legs(rig, float(st["v"]), dt)


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	var t0 := Time.get_ticks_usec()
	_t_end = float(t0) + budget_ms * 1000.0 if budget_ms < INF else INF
	_eye = Vector2(viewer_pos.x, viewer_pos.z)
	var eye_jumped := _eye.distance_to(_prev_eye) > 40.0
	if eye_jumped:
		_prev_eye = _eye
		_near_ids.clear()
		_scan_at = 0
		var guard_n := maxi(1, int(ceil(float(citizens.size()) / float(SCAN_N))))
		for _s in range(guard_n):
			_scan(_eye)
	else:
		_scan(_eye)
	var target_t := day * 1440.0 + hour * 60.0
	var clock_was := clock_min
	if target_t < clock_min - 1.0 or target_t - clock_min > jump_min:
		_jump_to(target_t)
	elif target_t > clock_min:
		step_minutes(target_t - clock_min)
	time_moves = absf(clock_min - clock_was) > 1e-7
	if time_moves and dt > 1e-4:
		_mps = lerpf(_mps, (clock_min - clock_was) / dt, 0.1)
	_update_pack_trains(dt)
	_acc_embody += dt
	var reassign := eye_jumped or _acc_embody >= EMBODY_EVERY
	if reassign:
		_acc_embody = 0.0
	if crowd != null:
		var npcs: Array = crowd.get("npcs")
		if reassign:
			var cands := _embody_cands(_eye)
			var outdoor := int(metrics["outdoor"])
			cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
			_slot_to_cit = crowd.call("deal", _slot_to_cit, cands, range(npcs.size()))
			metrics["rigged"] = _slot_to_cit.size()
			metrics["embodied_hidden"] = maxi(0, outdoor - _slot_to_cit.size())
		for i: int in _slot_to_cit.keys():
			if i >= npcs.size():
				continue
			var ci := int(str(_slot_to_cit[i]).get_slice(".", 2))
			if ci < 0 or ci >= citizens.size():
				continue
			var c2: Dictionary = citizens[ci]
			var cp2 := citizen_pos(c2)
			var pos2: Vector2 = cp2["pos"]
			var e: Dictionary = npcs[i]
			if cp2.has("seat") and seats != null:
				var cid := str(c2["id"])
				var sid2 := str(cp2["seat"])
				var phase_k := "%s:%s:%s" % [cid, sid2, "up" if cp2.has("rise_t") else "down"]
				if str(e.get("seat_k", "")) != phase_k:
					e["seat_k"] = phase_k
					var sim_t := float(cp2["rise_t"]) if cp2.has("rise_t") else float(cp2["sat_t"])
					e["seat_rt"] = sim_t if (time_moves and sim_t < KSeats.DOWN_S + KSeats.SWAP_S) or cp2.has("rise_t") else 9.0
				else:
					e["seat_rt"] = float(e["seat_rt"]) + dt
				var st_t := maxf(float(e["seat_rt"]), float(cp2["rise_t"]) if cp2.has("rise_t") else float(cp2["sat_t"]))
				var fr: Dictionary = seats.call("rise", sid2, str(cp2["purpose"]), st_t) if cp2.has("rise_t") else seats.call("frame", sid2, str(cp2["purpose"]), st_t)
				e["exact_y"] = true
				e["world_pos"] = fr["pos"]
				e["yaw"] = float(fr["yaw"])
				e["moving"] = false
				e["idle_clip"] = str(fr["clip"])
				continue
			e.erase("seat_k")
			var gy := _gh(pos2.x, pos2.y)
			var sy := _stand_y(pos2, gy)
			e["exact_y"] = true
			e["world_pos"] = Vector3(pos2.x, sy, pos2.y)
			e["yaw"] = float(cp2["yaw"])
			e["moving"] = bool(cp2["moving"]) and time_moves
			e["idle_clip"] = "idle"
		crowd.call("step_external_pool", dt, viewer_pos, crowd.call("stand_for", _slot_to_cit, _look_of, 6))
	_t_end = INF
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	metrics["tick_ms"] = lerpf(float(metrics.get("tick_ms", ms)), ms, 0.02)
	metrics["tick_ms_max"] = maxf(float(metrics.get("tick_ms_max", 0.0)), ms)


# ------------------------------------------------------------------------------ Seats, Identity & Trade
func seat_present() -> int:
	if seats == null:
		return 0
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var act := str(c["act"])
		var p: Dictionary = places.get(str(c["place"]), {})
		if c.has("seat") or clock_min < float(c["t1"]) or not SEAT_FOR.has(act) or p.is_empty() or bool(p.get("outdoor", false)):
			continue
		var sid := str(seats.call("find", str(SEAT_FOR[act]), Vector3((p["door"] as Vector2).x, 0.0, (p["door"] as Vector2).y), str(c["place"]), 40.0))
		if sid == "":
			continue
		var st3: Vector3 = seats.call("stand_spot", sid)
		var target_pt := Vector2(st3.x, st3.z)
		if places_reg.stand_clash(target_pt, str(c["id"])) or not bool(seats.call("claim", sid, str(c["id"]))):
			continue
		if c.has("slot"):
			KTownPlaces.release_slot(p, int(c["slot"]))
			c.erase("slot")
		if c.has("stand_key"):
			places_reg.stand_release(str(c["id"]), c["stand_key"])
			c.erase("stand_key")
		var was: Vector2 = c["spot"]
		c["seat"] = sid
		c["seat_for"] = str(SEAT_FOR[act])
		c["spot"] = target_pt
		c["pos"] = target_pt
		if clock_min >= float(c["t1"]):
			var d := was.distance_to(target_pt)
			c["path"] = [was, target_pt]
			c["path_len"] = d
			c["t0"] = clock_min
			c["t1"] = clock_min + d / WALK_M_MIN
			c["task_end"] = maxf(float(c["task_end"]), float(c["t1"]) + 5.0)
			_due_at(c)
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target_pt)
		n += 1
	return n


func seat_report() -> Dictionary:
	if seats == null:
		return {"seats": 0}
	var r: Dictionary = seats.call("report")
	var sat := 0
	var by_act := {}
	var wrong: Array = []
	var by_id: Dictionary = seats.get("by_id")
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if c.has("seat") and clock_min >= float(c["t1"]):
			sat += 1
			by_act[str(c["act"])] = int(by_act.get(str(c["act"]), 0)) + 1
			if str((by_id[str(c["seat"])] as Dictionary)["by"]) != str(c["id"]):
				wrong.append(str(c["id"]))
	r["wrong"] = wrong
	r["sat"] = sat
	r["by_act"] = by_act
	r["audit"] = seats.call("audit")
	return r


func person(ci: int) -> Dictionary:
	var c: Dictionary = citizens[ci]
	var parents: Array = []
	if str(c["age"]) == "child":
		for id: String in (_hh(c)["members"] as Array).slice(0, 2):
			var pidx := int(id.get_slice(".", 2))
			if pidx != ci:
				parents.append(person(pidx))
	return KPerson.of(get_settlement_slug(), c, parents)


func _look_of(id: String) -> Dictionary:
	return KPerson.look(person(int(id.get_slice(".", 2))))


func find_actors_by_name(query: String) -> Array:
	var q := query.to_lower()
	var out: Array = []
	for i in range(citizens.size()):
		var who := person(i)
		if str(who.get("name", "")).to_lower().contains(q):
			out.append(who)
	return out


func get_citizen_status_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	fresh_needs(citizens[ci])
	var c: Dictionary = citizens[ci]
	var hh := _hh(c)
	var who := person(ci)
	return {
		"kind": "npc", "citizen_idx": ci, "id": str(c["id"]),
		"badge": get_city_title().to_upper() + " CITIZEN",
		"name": str(who["name"]), "person": who,
		"subtitle": "%s · %s · %s" % [str(c["tier"]).capitalize().replace("_", " "), get_city_title(), KPerson.line(who)],
		"activity_code": str(c["act"]),
		"activity_text": "%s at %s" % [str(c["act"]).capitalize(), str(c["place"])],
		"household_summary": "%d in the house · %.1f %s" % [(hh["members"] as Array).size(), float(hh["purse"]), get_currency()],
		"social_ties": [], "combat_summary": "", "combat_bars": [], "limbs": [], "need_bars": [],
		"heat": {"value": 0.0, "label": "Comfortable", "air_c": 22.0, "felt_c": 22.0, "where": "in " + get_city_title()},
	}


func get_talk_actions(ci: int) -> Array:
	if ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		return [{"id": "trade", "label": "Trade", "tip": "Buy at the market: its stock, its prices, your purse"}]
	return []


func do_talk_action(ci: int, id: String) -> Dictionary:
	if id == "trade" and ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		trade_requested.emit(str(_market()["id"]))
	return {"line": ""}


func _market() -> Dictionary:
	if _market_id == "" or not places.has(_market_id):
		var bq := -1.0
		for id: String in place_ids:
			var p: Dictionary = places[id]
			if str(p["kind"]) != "market":
				continue
			var q := 0.0
			for g: String in (p["stock"] as Dictionary):
				q += float((p["stock"] as Dictionary)[g])
			if q > bq:
				bq = q
				_market_id = id
	return places.get(_market_id, {})


func _is_market_hand(c: Dictionary) -> bool:
	var m := _market()
	return not m.is_empty() and str(c.get("work", "")) == str(m["id"])


func _shop_unit(g: String) -> float:
	var pr := get_price()
	return float(pr[g]) if pr.has(g) else -1.0


func _shop_item(g: String) -> String:
	return get_item_prefix() + g


func shop_record(_pid: String = "") -> Dictionary:
	var m := _market()
	if m.is_empty() or kmoney == null:
		return {}
	var stk: Dictionary = m["stock"]
	var ln: Dictionary = KTownMoney.shop_lines(stk.keys(), stk, _shop_unit, {"markup": SHOP_MARKUP, "item": _shop_item})
	_shop = KTownMoney.shop_open(kmoney, _shop, {
		"id": str(m["id"]), "name": get_city_title() + " Market", "keeper": "the market's traders",
		"till": _acct_place(m), "currency": get_currency(), "stock": stk, "prices": ln["prices"],
		"buys": {}, "room": {}, "items": ln["items"],
	})
	return _shop


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(40.0)
	return player_inv


func book_player_trade(kind: String, good: String, n: int) -> void:
	var coin: float = KTownMoney.trade_coin(_shop, good, n)
	KTownMoney.book_trade(_book, kind, good, n)
	if kind == "buy":
		money["imported"] = float(money["imported"]) + coin
	elif kind == "sell":
		money["exported"] = float(money["exported"]) + coin
	var m := _market()
	if not m.is_empty():
		_mirror(_acct_place(m))
	metrics["player_trades"] = int(metrics.get("player_trades", 0)) + 1


func city_report() -> Dictionary:
	return {
		"people": citizens.size(), "as_totals": int(metrics.get("as_totals", 0)), "census": census,
		"households": households.size(), "places": place_ids.size(), "markets": depots.size(),
		"near_a_market": int(metrics.get("people_near_a_market", 0)), "short_of_room": int(metrics.get("markets_short_of_room", 0)),
		"posts": int(metrics.get("posts_dealt", 0)), "vacant": int(metrics.get("posts_vacant", 0)),
		"barges": int(metrics.get("barges_a_day", 0)), "trains": int(metrics.get("trains_a_day", 0)),
		"past_porters": int(metrics.get("past_porters", 0)),
		"houses_far_from_food": [int(metrics.get("far_from_food_at_first", 0)), int(metrics.get("far_from_food", 0))],
		"overbooked": int(metrics.get("trains_overbooked", 0)), "food_in": float(metrics.get("food_in", 0.0)),
		"owed": float(metrics.get("owed", 0.0)), "revenue": float(metrics.get("revenue", 0.0)),
		"meals": int(metrics["meals"]), "route_failures": int(metrics["route_failures"]),
		"seats": int(metrics.get("seats", 0)),
		"step_ms": metrics.get("step_ms", {}), "chore_ms": metrics.get("chore_ms", {}),
		"tick_ms": metrics.get("tick_ms", 0.0), "tick_ms_max": metrics.get("tick_ms_max", 0.0),
	}
