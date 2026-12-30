extends Node3D
## Embodied Gihon Town Simulation (`godot/gihon/gh_sim.gd`):
## Lower Xanadu Lake Garrison City, Sultan's Mint & Fifth Assay Hall, Golden Tears Counting House,
## Bonded Bullion Vaults, and Inter-Settlement Barge & Pack-Glyptodont Trade Network.
## Built on the shared `godot/krator/sim/town/` modules (`KTownLines`, `KTownRegistry`, `KTownStore`,
## `KTownCarry`, `KTownBooks`, `KTownGovern`, `KTownSpoil`, `KTownMoney`, `KTownNeeds`, `KTownPlaces`,
## `KTownWalk`, `KTownTask`, `KMover`, `KSeats`, `KSimNames`, `KBeast`).

signal trade_requested(pid: String)

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KratorCaravanSpawnerScript := preload("res://krator/caravan_spawner.gd")
const KMover := preload("res://krator/kmover.gd")
const KBeast := preload("res://krator/kbeast.gd")
const KSeats := preload("res://krator/kseats.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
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
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const GhWorks := preload("res://gihon/gh_works.gd")

static var WALK_M_MIN: float = KGamePace.town_m_per_min()
static var GLYP_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS)
const GLYP_GAP := 6.4
const SLICE_MIN := 2.0
const EMBODY_EVERY := 0.45
const EMBODY_RADIUS := 85.0
const POLITY := GhWorks.POLITY
const GOODS := GhWorks.GOODS
const FOOD := GhWorks.FOOD
const MEAL := GhWorks.MEAL
const PRICE := GhWorks.PRICE
const KG_M3 := GhWorks.KG_M3
const SPOIL := GhWorks.SPOIL
const GOVERN := GhWorks.GOVERN
const GOVERN_POLICY := GhWorks.GOVERN_POLICY

const BAG_KG := 8.0
const DOLE_KG := 3.0
const DOLE_FLOOR := 120.0
const HAUL_KG := 30.0
const PACK_KG := 450.0
const KEEP_HOURS := 14.0
const KEEP_FOOD := 120.0
const KEEP_WARE := 14.0
const IMPORT_DAYS := 2.5
const JOB_M := 380.0
const NEED_LOW := 0.35
const SLEEP_STRETCH_MIN := 90.0
const SOCIAL_WALK_MIN := 20.0

const CURRENCY := "qud"
const TREASURY := "treasury:gihon"
const PLAYER_PURSE := 80.0
const SHOP_MARKUP := 1.25
const SEAT_FOR := {"EAT": "eat", "DRINK": "drink", "SOCIALIZE": "social", "RELAX": "relax"}

const GIHON_TIERS := [
	"sultan_court", "vizier", "askari", "mint_assessor", "house_golden_tears",
	"hired_musketeer", "town", "guild", "rich", "priest", "lake_boatman",
]

## Systemic venues contract preserved for `gihon_test.gd` (`places` array, `place(vid)`, `place_for_lot(lot_id)`):
const VENUE_PLACES := {
	"bonded_warehouse": {"name": "Bonded Bullion Vaults (Lake Gate)", "kind": "bonded_warehouse", "role": "warehouse",
		"store": "gold_bullion_kg", "tiers": ["mint_assessor", "askari"]},
	"magistrate_court": {"name": "Mint Magistrate Tribunal", "kind": "magistrate_court", "role": "civic",
		"tiers": ["mint_assessor", "hired_musketeer"]},
}
const NO_PLACE_KEYS := ["xa_slate_wall"]

var places: Array = []          # 2-element venue array preserved for `gihon_test.gd`
var sim_places := {}            # full town simulation places dictionary (`id -> place`)
var place_ids: Array = []
var stock_ids: Array = []
var places_reg = KTownPlaces.new(sim_places, place_ids)
var walk = KTownWalk.new(28.0)

var host: Node3D = null
var city_y := -1658.0
var crowd: Node3D = null
var seats: RefCounted = null

var citizens: Array = []
var households: Array = []
var _hh_by := {}
var caravans: Array = []

var money := {
	"treasury": 18000.0,
	"mint_treasury": 18000.0,
	"golden_tears": 0.0,
	"garrison": 0.0,
	"merchants": 0.0,
	"opening": 0.0,
	"imported": 0.0,
	"exported": 0.0,
	"stolen": 0.0,
}
var qud_struck := 180
var gold_bullion_kg := 0.0
var opal_fifth_kg := 0.0
var population := 0
var sim_time := 0.0

var kmoney: RefCounted = null
var player_inv: RefCounted = null
var ledger := {}
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}
var short := {}
var book := KTownCarry.book()
var mover_book := {}

var metrics := {
	"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0,
	"purchases": 0, "work_hours": 0.0, "produced": 0.0, "caravan_arrivals": 0,
	"caravan_trades": 0, "caravan_departures": 0, "sleepers": 0, "rigged": 0,
	"outdoor": 0, "embodied_hidden": 0, "box_npcs_vis": 0, "min_glyptodont_sep": 99.0,
	"store_pieces_laid": 0,
}

var clock_min := 0.0
var _last_hour_bucket := -1
var _last_day_bucket := -1
var _acc_embody := 0.0
var _slot_to_cit := {}
var _mps := 0.5
var time_moves := true
var jump_min := 720.0
var seed := 20261229

var _reg: RefCounted = null
var _techs: Array = []
var _task_chain: Dictionary = {}
var _way_m := {}
var _shop := {}
var _market_id := ""

var _caravan_spawner: Node3D = null
var _glyp_rigs: Array = []
var _glyp_beasts: Array = []
var _caravan_route := PackedVector3Array()
var _barge_route := PackedVector3Array()
var _spawned_cv_ids := {}


func _h(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0xFFFFFF)


func setup(p_host: Node3D, p_city_y: float) -> void:
	host = p_host
	city_y = p_city_y
	var city: Variant = host.get("gh_city")
	var placed_lots: Array = city.get("placed_lots") as Array if city is RefCounted else []
	_register_venues(placed_lots)
	_build_nav()
	_register_all_places(placed_lots)
	_lay_all_containers()
	_index_stores()
	_set_keeps()
	_populate_people()
	_seed_stocks()
	_open_money()
	_register_goods()
	reset_ledger()
	_sync_venue_mirrors()

	var sky_n: Node = host.get("sky")
	var d0 := float(sky_n.get("day")) if sky_n != null else 30.0
	var h0 := float(sky_n.get("hour")) if sky_n != null else 13.4
	clock_min = d0 * 1440.0 + h0 * 60.0
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)

	_setup_caravan_routes_and_beasts()
	_spawn_due_caravans(true)
	for c_v: Variant in citizens:
		_choose_task(c_v as Dictionary)
	_pose_pass()

	if host.has_method("build_seats_for_places"):
		seats = host.call("build_seats_for_places", sim_places)
		if seats != null:
			seat_present()
	_configure_crowd()
	population = citizens.size()
	metrics["population"] = population


func _register_venues(lots: Array) -> void:
	places.clear()
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var vid := str(L.get("venue", ""))
		if vid == "" or not VENUE_PLACES.has(vid):
			continue
		var spec: Dictionary = VENUE_PLACES[vid]
		var fwd := Vector3(sin(float(L["ry"])), 0.0, cos(float(L["ry"])))
		var pos := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
		var door := pos + fwd * (float(L["d"]) * 0.5 + 3.0)
		var P := {"id": vid, "name": spec["name"], "kind": spec["kind"], "role": spec["role"], "key": L["key"], "kit": L["kit"],
			"lot_id": L["id"], "pos": pos, "door": door}
		if spec.has("store"):
			P["store"] = {str(spec["store"]): 0.0}
		places.append(P)


func place(vid: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["id"]) == vid:
			return P_v
	return {}


func place_for_lot(lot_id: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["lot_id"]) == lot_id:
			return P_v
	return {}


# ---------------------------------------------------------------------------------------------------------- Navigation
static func _v3(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


func nav_pt(i: int) -> Vector2:
	var v: Vector3 = walk.pos[i]
	return Vector2(v.x, v.z)


func _add_street(pts2: Array) -> void:
	var P: Array = []
	for q_v: Variant in pts2:
		var q: Vector2 = q_v
		P.append(Vector3(q.x, 0.0, q.y))
	for i: int in walk.add_line(P, 14.0, 3.0):
		walk.set_tag(i, "main")


func _build_nav() -> void:
	var cz := 40.0
	# Inner Forbidden City cross & court ring (`r = 66` around `(0, 40)`)
	_add_street([Vector2(0.0, -76.0), Vector2(0.0, -56.0), Vector2(0.0, -28.0), Vector2(0.0, 10.0), Vector2(0.0, 42.0), Vector2(0.0, 92.0), Vector2(0.0, 136.0), Vector2(0.0, 160.0)])
	_add_street([Vector2(-118.0, cz), Vector2(-96.0, cz), Vector2(-66.0, cz), Vector2(0.0, cz), Vector2(66.0, cz), Vector2(96.0, cz), Vector2(118.0, cz)])
	var in_ring: Array = []
	for k in range(13):
		var a := float(k) * TAU / 12.0
		in_ring.append(Vector2(sin(a) * 66.0, cz + cos(a) * 66.0))
	_add_street(in_ring)

	# Outer city concentric ring avenues (`r = 132, 172, 212` around `(0, 40)`)
	for rad: float in [132.0, 172.0, 212.0]:
		var ring: Array = []
		for k in range(25):
			var a := float(k) * TAU / 24.0
			ring.append(Vector2(sin(a) * rad, cz + cos(a) * rad))
		_add_street(ring)

	# 8 radial avenues between outer ring (`212`) and inner outer ring (`132`), with N/E/S/W continuing through the 4 outer gates (`235`)
	for s in range(8):
		var a := float(s) * PI * 0.25
		var r_end := 255.0 if (s % 2 == 0) else 212.0
		_add_street([Vector2(sin(a) * 124.0, cz + cos(a) * 124.0), Vector2(sin(a) * 172.0, cz + cos(a) * 172.0), Vector2(sin(a) * r_end, cz + cos(a) * r_end)])

	# North Lake Gate causeway to Lower Xanadu Lake quays & Bonded Bullion Vaults
	_add_street([Vector2(0.0, -195.0), Vector2(0.0, -236.0), Vector2(0.0, -252.0)])
	_add_street([Vector2(-128.0, -242.0), Vector2(-110.0, -235.0), Vector2(-68.0, -250.0), Vector2(0.0, -250.0), Vector2(68.0, -250.0), Vector2(90.0, -248.0)])

	# South-East Caravanserai & South Gate Caravan Road
	_add_street([Vector2(0.0, 275.0), Vector2(85.0, 282.0), Vector2(158.0, 255.0), Vector2(158.0, 182.0)])
	_add_street([Vector2(-158.0, 182.0), Vector2(0.0, 182.0), Vector2(158.0, 182.0)])

	# Link nearby street intersections & unify any remaining component
	for i in range(walk.size()):
		for j: int in walk.around(walk.pos[i], 32.0):
			if j > i:
				walk.link(i, j)
	for _pass in range(8):
		var comp: PackedInt32Array = walk.pieces()
		var best_d := INF
		var bi := -1
		var bj := -1
		for i in range(walk.size()):
			for j in range(i + 1, walk.size()):
				if comp[i] == comp[j]:
					continue
				var d: float = (walk.pos[i] as Vector3).distance_to(walk.pos[j] as Vector3)
				if d < best_d:
					best_d = d
					bi = i
					bj = j
		if bi < 0:
			break
		walk.link(bi, bj)


func nearest_nav(p: Vector2) -> int:
	return walk.nearest(_v3(p), ["main"])


func find_route(from: Vector2, to: Vector2) -> Array:
	if from.distance_to(to) < 24.0:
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
	var out := [from]
	for k: int in ids:
		out.append(nav_pt(k))
	out.append(to)
	return out


# ---------------------------------------------------------------------------------------------------------- Places & Containers
func _lot_local(L: Dictionary, u: float, v: float) -> Vector2:
	var ry := float(L.get("ry", 0.0))
	var c := cos(ry)
	var s := sin(ry)
	return Vector2(float(L["x"]) + u * c + v * s, float(L["z"]) - u * s + v * c)


func _role_for_lot(L: Dictionary, turk_shop_idx: int) -> Dictionary:
	var id := str(L.get("id", ""))
	var key := str(L.get("key", ""))
	if id == "gh.venue.bonded_warehouse":
		return {"kind": "store", "acts": ["WORK"], "hours": [0, 24], "posts": 6, "store": true,
			"keep": {"gold": 4.0, "coin": 6.0, "grain": 240.0, "charcoal": 80.0, "fuelwood": 140.0, "iron": 24.0}}
	if id == "gh.venue.magistrate_court":
		return {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 20], "posts": 4}
	match key:
		"xa_harbour_quay":
			return {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 22], "outdoor": true, "store": true,
				"lines": GhWorks.LINES["harbour_curing"],
				"shop": ["fish", "salted-fish", "bread", "grain", "fruit", "salt", "tea", "tools", "dyed-cloth", "coin"],
				"keep": {"coin": 3.0, "salted-fish": 40.0, "tools": 14.0, "dyed-cloth": 18.0, "bread": 60.0}}
		"xa_quay":
			return {"kind": "harbour", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [5, 21], "outdoor": true,
				"lines": GhWorks.LINES["lake_fishery"], "shop": ["fish"]}
		"xa_ghat":
			return {"kind": "harbour", "acts": ["DRINK", "SOCIALIZE", "WORK", "BUY"], "hours": [0, 24], "posts": 2, "outdoor": true,
				"source": "water", "shop": ["grain", "fish", "bread", "fruit"]}
		"xa_shops":
			return {"kind": "market", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 22], "posts": 6, "store": true,
				"shop": ["bread", "grain", "fish", "salted-fish", "fruit", "salt", "tea", "tools", "dyed-cloth", "books", "moonglass"]}
		"xa_caravanserai":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK", "SOCIALIZE", "BUY"], "hours": [0, 24], "posts": 6, "store": true,
				"shop": ["grain", "bread", "fruit", "tea", "salt", "tools", "kerosene"],
				"keep": {"coin": 3.0, "goldwork": 0.6, "brocade": 2.0, "dyed-cloth": 18.0, "tools": 14.0, "salted-fish": 35.0, "bread": 50.0}}
		"xa_serai":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK", "BUY"], "hours": [0, 24], "posts": 5, "store": true,
				"shop": ["bread", "grain", "salted-fish", "fruit", "tools"]}
		"xa_monastery", "xa_temple":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 3}
		"xa_governor":
			return {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 20], "posts": 4}
		"xa_slate_gate", "xa_slate_bastion", "xa_fort_gate", "xa_slate_tower":
			return {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 2, "outdoor": true}
		"xa_shop_turk_b":
			if turk_shop_idx == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [4, 19],
					"lines": GhWorks.LINES["bazaar_bakery"], "shop": ["bread", "grain", "fruit"]}
			elif turk_shop_idx == 1:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
					"lines": GhWorks.LINES["armory_forge"], "shop": ["tools", "goldwork", "bread", "grain"]}
			elif turk_shop_idx == 2:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
					"lines": GhWorks.LINES["golden_tears_loom"], "shop": ["dyed-cloth", "brocade", "cloth", "bread"]}
			else:
				return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 21], "posts": 3,
					"shop": ["bread", "grain", "fish", "salted-fish", "fruit", "tea", "salt", "kerosene"]}
	return {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}


func _register_all_places(lots: Array) -> void:
	var turk_idx := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var key := str(L.get("key", ""))
		if NO_PLACE_KEYS.has(key):
			continue
		var r := _role_for_lot(L, turk_idx)
		if key == "xa_shop_turk_b":
			turk_idx += 1
		var door := _lot_local(L, 0.0, float(L.get("d", 10.0)) * 0.5 + 1.8)
		var cen := Vector2(float(L["x"]), float(L["z"]))
		var beds: Array = []
		var fbeds: Array = XaFurnish.plan_lot(L)["beds"] if str(L.get("kit", "xanadu")) == "xanadu" else []
		if not fbeds.is_empty():
			var seen_b := {}
			for bp: Vector2 in fbeds:
				var kb := Vector2i(roundi(bp.x * 20.0), roundi(bp.y * 20.0))
				if not seen_b.has(kb):
					seen_b[kb] = true
					beds.append(bp)
		elif str(r["kind"]) in ["house", "serai"]:
			var n_fallback := 6 if str(r["kind"]) == "serai" else 4
			for bi in range(n_fallback):
				beds.append(_lot_local(L, (float(bi % 3) - 1.0) * 1.8, (float(bi / 3) - 0.5) * 1.6))
		var spots: Array = []
		for row in range(3):
			for si in range(6):
				spots.append(_lot_local(L, (float(si) - 2.5) * 1.5, float(L.get("d", 10.0)) * 0.5 + 2.2 + 1.2 * float(row)))
		var id := str(L["id"])
		sim_places[id] = {
			"id": id, "key": key, "kind": str(r["kind"]), "acts": r["acts"], "hours": r["hours"],
			"posts": int(r.get("posts", 0)), "outdoor": bool(r.get("outdoor", false)),
			"shop": r.get("shop", []), "recipe": {}, "lines": [], "hold": [],
			"keep": (r.get("keep", {}) as Dictionary).duplicate(),
			"store": bool(r.get("store", false)),
			"door": door, "centre": cen, "drawn_beds": not fbeds.is_empty(), "beds": beds, "spots": spots, "taken": {},
			"residents": [], "workers": [], "stock": {}, "cash": 60.0, "lot": L,
		}
		place_ids.append(id)
		_place_lines(sim_places[id], r.get("lines", []), r.has("posts"))

	# Register Sultan's Mint & Fifth Assay Hall (`gh.hall.mint` at `(0, 28)`, keeping `(0, 28)` clear for walker floor test!)
	var mint_spots: Array = []
	for si in range(6):
		mint_spots.append(Vector2(-5.0 + float(si) * 2.0, 38.5))
		mint_spots.append(Vector2(-5.0 + float(si) * 2.0, 40.0))
	sim_places["gh.hall.mint"] = {
		"id": "gh.hall.mint", "key": "sultans_mint_hall", "kind": "works",
		"acts": ["WORK", "BUY", "SOCIALIZE"], "hours": [6, 20], "posts": 5, "outdoor": false,
		"shop": ["coin", "goldwork"], "recipe": {}, "lines": [], "hold": [], "keep": {}, "store": false,
		"door": Vector2(0.0, 38.2), "centre": Vector2(0.0, 28.0), "drawn_beds": false, "beds": [],
		"spots": mint_spots, "taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 180.0,
		"hall_box": [0.0, 28.0, 22.0, 16.0],
	}
	place_ids.append("gh.hall.mint")
	_place_lines(sim_places["gh.hall.mint"], GhWorks.LINES["sultans_mint"], false)

	# Register Golden Tears Counting House (`gh.hall.tears` at `(-48, 72)`)
	var tears_spots: Array = []
	for si in range(4):
		tears_spots.append(Vector2(-38.8, 69.0 + float(si) * 2.0))
		tears_spots.append(Vector2(-37.4, 69.0 + float(si) * 2.0))
	sim_places["gh.hall.tears"] = {
		"id": "gh.hall.tears", "key": "golden_tears_hall", "kind": "shop",
		"acts": ["WORK", "BUY", "SOCIALIZE"], "hours": [7, 21], "posts": 3, "outdoor": false,
		"shop": ["goldwork", "brocade", "coin", "opal", "moonglass"], "recipe": {}, "lines": [], "hold": [],
		"keep": {}, "store": false, "door": Vector2(-39.5, 72.0), "centre": Vector2(-48.0, 72.0),
		"drawn_beds": false, "beds": [], "spots": tears_spots, "taken": {}, "residents": [], "workers": [],
		"stock": {}, "cash": 240.0, "hall_box": [-48.0, 72.0, 14.0, 12.0],
	}
	place_ids.append("gh.hall.tears")

	# Register Palace Audience Pavilion of the Sultan's Heir (`gh.hall.heir` at `(0, 82)` inside Forbidden City)
	var heir_spots: Array = []
	for si in range(6):
		heir_spots.append(Vector2(-5.0 + float(si) * 2.0, 72.5))
		heir_spots.append(Vector2(-5.0 + float(si) * 2.0, 71.0))
	sim_places["gh.hall.heir"] = {
		"id": "gh.hall.heir", "key": "heirs_audience_pavilion", "kind": "house",
		"acts": ["WORK", "SOCIALIZE", "RELAX", "EAT", "SLEEP"], "hours": [0, 24], "posts": 6, "outdoor": false,
		"shop": [], "recipe": {}, "lines": [], "hold": [], "keep": {}, "store": false,
		"door": Vector2(0.0, 73.2), "centre": Vector2(0.0, 82.0), "drawn_beds": true,
		"beds": [Vector2(5.2, 84.6), Vector2(4.2, 86.2), Vector2(6.0, 86.2), Vector2(-5.2, 86.0)],
		"spots": heir_spots, "taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 450.0,
		"hall_box": [0.0, 82.0, 16.0, 14.0],
	}
	place_ids.append("gh.hall.heir")

	# Central Forbidden City Parade & Fountain Square gathering spot
	sim_places["gh.square"] = {
		"id": "gh.square", "key": "gh.square", "kind": "square", "acts": ["SOCIALIZE", "DRINK"],
		"hours": [0, 24], "posts": 0, "outdoor": true, "shop": [], "recipe": {}, "lines": [], "hold": [],
		"keep": {}, "store": false, "door": Vector2(0.0, 50.0), "centre": Vector2(0.0, 50.0), "beds": [],
		"spots": [Vector2(-8, 48), Vector2(8, 48), Vector2(-10, 54), Vector2(10, 54), Vector2(0, 56), Vector2(0, 45)],
		"taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 0.0,
	}
	place_ids.append("gh.square")


func _place_lines(p: Dictionary, specs: Array, posts_given: bool) -> void:
	if specs.is_empty():
		return
	if _reg == null:
		_reg = KTownRegistry.shared()
		_techs = _reg.call("techs", POLITY)
	var got: Dictionary = KTownLines.place(_reg, {"region": POLITY, "techs": _techs}, specs, GhWorks.NAMES)
	for why: String in got["refused"]:
		metrics["gate_refused"] = (metrics.get("gate_refused", []) as Array) + ["%s:%s" % [p["id"], why]]
	p["lines"] = got["lines"]
	if not posts_given:
		p["posts"] = int(got["posts"])
	p["recipe"] = {"in": got["in"], "out": got["out"]}


func _keeps(p: Dictionary) -> bool:
	return bool(p.get("store", false)) or not (p.get("shop", []) as Array).is_empty() or not (p.get("lines", []) as Array).is_empty()


func _lay_all_containers() -> void:
	var to_draw: Array = []
	var prop_keys := {}
	for id: String in place_ids:
		var p: Dictionary = sim_places[id]
		if not _keeps(p):
			p["containers"] = []
			p["cap_kg"] = 0.0
			p["cap_m3"] = 0.0
			continue
		var recs: Array = []
		if p.has("lot"):
			var L: Dictionary = p["lot"]
			recs = ErGoods.containers(L, str(p["kind"]), bool(p["outdoor"]), null)
			if bool(p["outdoor"]) and host != null and not (str(p["key"]) in ["xa_harbour_quay", "xa_quay", "xa_ghat"]):
				for r_out_v: Variant in recs:
					var r_out: Dictionary = r_out_v
					if bool(r_out.get("laid", false)):
						r_out["y"] = float(host.call("height_at", float(r_out["x"]), float(r_out["z"])))
			# Only add fallback containers if ErGoods.containers returned none (or inside the flat Bonded Bullion Warehouse yard)
			var min_want := 8 if id == "gh.venue.bonded_warehouse" else (2 if recs.is_empty() else 0)
			if recs.size() < min_want:
				var piece := "xanadu_trade_bin" if (bool(p["store"]) or not (p["lines"] as Array).is_empty()) else "xanadu_common_chest"
				var rl := KTownStore.piece_rule(piece)
				if not rl.is_empty():
					var need := min_want - recs.size()
					for bi in range(need):
						var off_u := -float(L.get("w", 12.0)) * 0.36 + float(bi % 5) * 1.65
						var off_v := -float(L.get("d", 10.0)) * 0.34 + float(bi / 5) * 1.45
						var wp := _lot_local(L, off_u, off_v)
						var wy := float(host.call("height_at", wp.x, wp.y)) if bool(p["outdoor"]) else float(L.get("y", city_y)) + 0.05
						recs.append({"key": piece, "x": wp.x, "z": wp.y, "y": wy, "ry": float(L.get("ry", 0.0)),
							"kg": float(rl[0]), "m3": float(rl[1]), "laid": true})
		elif id == "gh.hall.mint":
			# Keep (0, 28) walker grounding floor clear: lay chests along west & north-west wall alcoves (`x = -8.6`)
			var rl_m := KTownStore.piece_rule("xanadu_trade_bin")
			var fy_m := float(host.call("height_at", 0.0, 28.0)) + 0.45
			for mi in range(6):
				var mz := 23.6 + float(mi) * 1.65
				recs.append({"key": "xanadu_trade_bin", "x": -8.6, "z": mz, "y": fy_m, "ry": PI * 0.5,
					"kg": float(rl_m[0]), "m3": float(rl_m[1]), "laid": true})
		elif id == "gh.hall.tears":
			var rl_t := KTownStore.piece_rule("xanadu_common_chest")
			var fy_t := float(host.call("height_at", -48.0, 72.0)) + 0.45
			for ti in range(6):
				var tz := 68.0 + float(ti) * 1.55
				recs.append({"key": "xanadu_common_chest", "x": -53.2, "z": tz, "y": fy_t, "ry": PI * 0.5,
					"kg": float(rl_t[0]), "m3": float(rl_t[1]), "laid": true})
		var kg := 0.0
		var m3 := 0.0
		for r_v: Variant in recs:
			var r: Dictionary = r_v
			kg += float(r["kg"])
			m3 += float(r["m3"])
			if bool(r.get("laid", false)):
				to_draw.append({"key": str(r["key"]), "x": float(r["x"]), "y": float(r["y"]), "z": float(r["z"]), "ry": float(r["ry"])})
				prop_keys[str(r["key"])] = true
				metrics["store_pieces_laid"] += 1
		p["containers"] = recs
		p["cap_kg"] = kg
		p["cap_m3"] = m3

	if not to_draw.is_empty() and host != null:
		var ir: Node3D = host.get("interiors_root")
		var sb: StaticBody3D = host.get("static_body")
		host.call("place_catalog_props", ir if ir != null else host, to_draw, prop_keys.keys(), sb)


func _index_stores() -> void:
	stock_ids.clear()
	for id: String in place_ids:
		if float((sim_places[id] as Dictionary).get("cap_kg", 0.0)) > 0.0:
			stock_ids.append(id)


func _set_keeps() -> void:
	for id: String in place_ids:
		var p: Dictionary = sim_places[id]
		if float(p.get("cap_kg", 0.0)) <= 0.0:
			p["keep"] = {}
			continue
		var keep: Dictionary = p["keep"]
		for g: String in ((p["recipe"] as Dictionary).get("in", {}) as Dictionary):
			if g != "water":
				keep[g] = maxf(float(keep.get(g, 0.0)), float(p["recipe"]["in"][g]) * KEEP_HOURS)
		for g2: String in (p["shop"] as Array):
			if not ((p["recipe"] as Dictionary).get("out", {}) as Dictionary).has(g2):
				var target_q := KEEP_FOOD if FOOD.has(g2) else (2.5 if g2 in ["goldwork", "coin", "brocade", "opal", "moonglass"] else KEEP_WARE)
				keep[g2] = maxf(float(keep.get(g2, 0.0)), target_q)
		if str(p["key"]) == "xa_ghat":
			keep.clear()
			keep["grain"] = 50.0
			keep["bread"] = 40.0
			keep["fish"] = 30.0
		var kg := 0.0
		var m3 := 0.0
		for g3: String in keep:
			kg += float(keep[g3])
			m3 += float(keep[g3]) / float(KG_M3.get(g3, 500.0))
		var f := minf(1.0, 0.68 * minf(float(p["cap_kg"]) / maxf(kg, 1e-6), float(p["cap_m3"]) / maxf(m3, 1e-9)))
		for g4: String in keep:
			keep[g4] = float(keep[g4]) * f


func room_for(p: Dictionary, g: String) -> float:
	var r: float = KTownStore.room_for(p, g, KG_M3)
	if not (p.get("hold", []) as Array).is_empty():
		var hv := KTownWork.hold_held(p["hold"], KG_M3)
		r = maxf(0.0, r - maxf(hv.x, hv.y * float(KG_M3.get(g, 500.0))))
	return r


func held(pid: String) -> Vector2:
	var h: Vector2 = KTownStore.held(sim_places[pid], KG_M3)
	if not ((sim_places[pid] as Dictionary).get("hold", []) as Array).is_empty():
		h += KTownWork.hold_held(sim_places[pid]["hold"], KG_M3)
	return h


func _put(p: Dictionary, g: String, kg: float) -> float:
	var got: float = KTownStore.put(p, g, minf(kg, room_for(p, g)), KG_M3)
	if got < kg - 1e-6:
		metrics["over_room"] = float(metrics.get("over_room", 0.0)) + kg - got
	return got


# ---------------------------------------------------------------------------------------------------------- People & Ethnic Naming
func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if str(p["id"]) == "gh.hall.heir":
		return "sultan_court" if i % 2 == 0 else "vizier"
	if str(p["id"]) in ["gh.hall.mint", "gh.venue.bonded_warehouse"]:
		return "mint_assessor"
	if str(p["id"]) == "gh.hall.tears":
		return "house_golden_tears"
	if k == "xa_governor":
		return "sultan_court" if i % 3 == 0 else "vizier"
	if k == "qb_court_house":
		return "vizier" if i % 2 == 0 else "mint_assessor"
	if k in ["xa_serai", "xa_slate_gate", "xa_fort_gate", "xa_slate_bastion", "xa_slate_tower"]:
		return "askari" if i % 2 == 0 else "hired_musketeer"
	if k in ["xa_monastery", "xa_temple"]:
		return "priest"
	if k in ["xa_quay", "xa_harbour_quay", "xa_ghat"]:
		return "lake_boatman"
	if k.begins_with("xa_rich"):
		return "rich" if i % 3 != 0 else "house_golden_tears"
	if k.begins_with("xa_shop") or k == "xa_caravanserai":
		return "guild"
	return "town"


func _populate_people() -> void:
	var posts: Array = []
	var bed_home: Array = []
	var bed_at: Array = []
	for id: String in place_ids:
		var p: Dictionary = sim_places[id]
		for _k in range(int(p["posts"])):
			posts.append(id)
		for b_v: Variant in (p["beds"] as Array):
			bed_home.append(id)
			bed_at.append(b_v)
	places_reg.beds_open(bed_home)

	# Populate households up to the available drawn/lot beds (1 bed per sleeper, 0 homeless, 0 shared beds)
	for id: String in place_ids:
		var p: Dictionary = sim_places[id]
		var nb := (p["beds"] as Array).size()
		if nb <= 0 or not (str(p["kind"]) in ["house", "serai"]):
			continue
		var want_n := mini(nb, 6 if str(p["kind"]) == "serai" else 4)
		if want_n <= 0:
			continue
		var hi := households.size()
		var is_heir_hall := (id == "gh.hall.heir")
		var eth := "xanadu" if is_heir_hall else ("oidong" if (hi % 9 == 4) else ("izani" if (hi % 11 == 7) else "xanadu"))
		var rank := "noble" if (is_heir_hall or str(p["key"]).begins_with("xa_rich")) else "common"
		var f_rec := KSimNames.draw_person("gihon", "hh.%d.0" % hi, eth, "m", rank, {}, seed, "xanadu")
		var m_rec := KSimNames.draw_person("gihon", "hh.%d.1" % hi, eth, "f", rank, {}, seed, "xanadu")
		var kin := KSimNames.make_household_kin(f_rec, m_rec)
		var surname := str(f_rec.get("family", f_rec.get("given", "Xanadui")))
		var hh := {
			"id": "hh.%d" % hi,
			"home": id,
			"members": [],
			"pantry": {"bread": 1.4, "grain": 1.2, "fish": 1.0, "fruit": 0.8, "water": 12.0},
			"purse": (320.0 if is_heir_hall else 55.0) + 45.0 * _h(hi, 7),
			"surname": surname,
			"culture": str(f_rec.get("culture", "xanadu")),
		}
		households.append(hh)
		_hh_by[str(hh["id"])] = hh
		for k in range(want_n):
			var ci := citizens.size()
			var cid := "gh.cit.%d" % ci
			var age := "child" if (k >= 3 and _h(ci, 1) < 0.35) else ("elder" if (k >= 3 and _h(ci, 2) < 0.15) else "adult")
			var sex_s := "m" if k == 0 else ("f" if k == 1 else ("m" if _h(ci, 9) < 0.52 else "f"))
			var nrec: Dictionary = f_rec if k == 0 else (m_rec if k == 1 else KSimNames.draw_person("gihon", cid, eth, sex_s, rank, kin, seed, "xanadu"))
			var tier := _tier_for_place(p, ci)
			var c := {
				"id": cid,
				"home": id,
				"hh": hh["id"],
				"bed": bed_at[places_reg.bed_take(id)],
				"age": age,
				"people": "xanadu",
				"ethnicity": eth,
				"culture": str(nrec.get("culture", "xanadu")),
				"tier": tier,
				"body": KSimNames.body_from_sex(str(nrec.get("sex", sex_s)), ci),
				"role": tier,
				"group": "town",
				"work": "",
				"shift": "early" if _h(ci, 5) < 0.6 else "late",
				"needs": {"eat": 0.78, "drink": 0.78, "sleep": 0.68, "social": 0.68, "rest": 0.78},
				"act": "IDLE",
				"place": id,
				"spot": p["door"],
				"pos": p["door"],
				"path": [],
				"t0": 0.0,
				"t1": 0.0,
				"task_end": 0.0,
				"name": str(nrec.get("name", cid)),
				"typed_name": str(nrec.get("typed", nrec.get("name", cid))),
				"gloss": str(nrec.get("gloss", "")),
				"seed": ci,
			}
			citizens.append(c)
			(hh["members"] as Array).append(cid)
			(p["residents"] as Array).append(cid)

	# Deal work posts shortest-walk-first so every workplace with posts is staffed and commutes stay compact
	var adults: Array = []
	for c_v: Dictionary in citizens:
		if str(c_v["age"]) == "adult":
			adults.append(c_v)
	var pairs: Array = []
	for i in range(adults.size()):
		var hd: Vector2 = (sim_places[str((adults[i] as Dictionary)["home"])] as Dictionary)["door"]
		for j in range(posts.size()):
			var wd: Vector2 = (sim_places[str(posts[j])] as Dictionary)["door"]
			pairs.append([hd.distance_squared_to(wd), i, j])
	pairs.sort_custom(func(a: Array, b: Array) -> bool:
		if float(a[0]) != float(b[0]):
			return float(a[0]) < float(b[0])
		if int(a[1]) != int(b[1]):
			return int(a[1]) < int(b[1])
		return int(a[2]) < int(b[2]))
	var used_a := {}
	var used_p := {}
	for pr: Array in pairs:
		var ai := int(pr[1])
		var pi := int(pr[2])
		if used_a.has(ai) or used_p.has(pi):
			continue
		used_a[ai] = true
		used_p[pi] = true
		var wid := str(posts[pi])
		(adults[ai] as Dictionary)["work"] = wid
		var wp: Dictionary = sim_places[wid]
		(wp["workers"] as Array).append(str((adults[ai] as Dictionary)["id"]))
		(adults[ai] as Dictionary)["tier"] = _tier_for_place(wp, ai)
		(adults[ai] as Dictionary)["role"] = (adults[ai] as Dictionary)["tier"]
	metrics["households"] = households.size()


# ---------------------------------------------------------------------------------------------------------- Economy, Money & Ledger
const STORE_SEED := {
	"grain": 320.0, "bread": 90.0, "fish": 70.0, "salted-fish": 45.0, "fruit": 60.0, "salt": 50.0, "tea": 24.0,
	"charcoal": 80.0, "fuelwood": 140.0, "iron": 28.0, "timber": 20.0, "cloth": 40.0, "dye-tropical": 5.0,
	"silk": 8.0, "gold": 3.5, "coin": 5.0, "tools": 14.0, "dyed-cloth": 16.0,
}


func _seed_stocks() -> void:
	for id: String in place_ids:
		var p: Dictionary = sim_places[id]
		for gk: String in (p["keep"] as Dictionary):
			KTownStore.put(p, gk, float(p["keep"][gk]), KG_M3)
		if bool(p.get("store", false)):
			for gs: String in STORE_SEED:
				KTownStore.put(p, gs, float(STORE_SEED[gs]) * 0.45, KG_M3)
		if id == "gh.hall.mint":
			KTownStore.put(p, "gold", 6.0, KG_M3)
			KTownStore.put(p, "charcoal", 24.0, KG_M3)
			KTownStore.put(p, "coin", 4.0, KG_M3)
			KTownStore.put(p, "goldwork", 0.6, KG_M3)
		elif id == "gh.hall.tears":
			KTownStore.put(p, "goldwork", 1.2, KG_M3)
			KTownStore.put(p, "brocade", 2.0, KG_M3)
			KTownStore.put(p, "coin", 3.0, KG_M3)
			KTownStore.put(p, "opal", 4.0, KG_M3)
			KTownStore.put(p, "moonglass", 3.0, KG_M3)
		for l_v: Variant in (p["lines"] as Array):
			var ln: Dictionary = l_v
			var rc: Dictionary = ln["rc"]
			if (rc["in"] as Dictionary).has("silk"):
				KTownStore.put(p, "gold", 0.25, KG_M3)
				KTownStore.put(p, "silk", 10.0, KG_M3)
			for go: String in (rc["out"] as Dictionary):
				KTownStore.put(p, go, float(ln["nominal"]) * float(rc["out"][go]) * 6.0, KG_M3)
	books = KTownBooks.new()
	governor = KTownGovern.new(GOVERN)


func _sum_goods() -> Dictionary:
	var tot := {}
	for g: String in GOODS:
		tot[g] = 0.0
	for id: String in place_ids:
		var st: Dictionary = sim_places[id]["stock"]
		for g: String in st.keys():
			if tot.has(g):
				tot[g] = float(tot[g]) + float(st[g])
		for b_v: Variant in (sim_places[id].get("hold", []) as Array):
			var bo: Dictionary = (b_v as Dictionary).get("out", {})
			for gh: String in bo:
				if tot.has(gh):
					tot[gh] = float(tot[gh]) + float(bo[gh])
	for hh_v: Variant in households:
		var pt: Dictionary = (hh_v as Dictionary)["pantry"]
		for g: String in pt.keys():
			if tot.has(g):
				tot[g] = float(tot[g]) + float(pt[g])
	for c_b: Dictionary in citizens:
		for k_b: String in ["bag", "load"]:
			var bag: Dictionary = c_b.get(k_b, {})
			for g: String in bag:
				if tot.has(g):
					tot[g] = float(tot[g]) + float(bag[g])
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "here":
			var cr: Dictionary = cv["cargo"]
			for g: String in cr.keys():
				if tot.has(g):
					tot[g] = float(tot[g]) + float(cr[g])
	return tot


func _acct_hh(hh: Dictionary) -> String:
	return "hh:" + str(hh["id"])


func _acct_place(p: Dictionary) -> String:
	return "till:" + str(p["id"])


func _acct_cv(cv: Dictionary) -> String:
	return "cv:" + str(cv["id"])


func _open_money() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "Xanadui Qud", "talent": 1.0}})
	KTownMoney.open_account(kmoney, {"id": TREASURY, "owner": "gihon:mint", "kind": "treasury", "currency": CURRENCY,
		"settlement": "gihon", "name": "Sultan's Mint Treasury of Gihon"}, float(money["treasury"]))
	for id: String in place_ids:
		var p: Dictionary = sim_places[id]
		KTownMoney.open_account(kmoney, {"id": _acct_place(p), "owner": id, "owned_by": TREASURY, "kind": "workplace",
			"currency": CURRENCY, "settlement": "gihon", "name": id}, float(p["cash"]))
	for hh: Dictionary in households:
		KTownMoney.open_account(kmoney, {"id": _acct_hh(hh), "owner": str(hh["id"]), "kind": "household",
			"currency": CURRENCY, "settlement": "gihon", "name": "the house of %s" % str(hh["surname"])}, float(hh["purse"]))
	KTownMoney.open_account(kmoney, {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY,
		"name": "your purse"}, PLAYER_PURSE)
	for id2: String in kmoney.get("order"):
		_mirror(id2)
	kmoney.call("open_books")


func _register_goods() -> void:
	var specs := {}
	for g: String in PRICE:
		specs["gh_" + g] = {"label": g.replace("_", " ").replace("-", " ").capitalize(), "unit_kg": 1.0, "food": FOOD.has(g), "stack": 50}
	KItems.register_goods(specs)


func _pay(from: String, to: String, amount: float, why: String) -> float:
	var k: float = KTownMoney.pay(kmoney, from, to, amount, why)
	if kmoney != null and from != to:
		_mirror(from)
		_mirror(to)
	return k


func _mirror(id: String) -> void:
	var v: float = KTownMoney.balance(kmoney, id)
	if id == TREASURY:
		money["treasury"] = v
		money["mint_treasury"] = v
	elif id.begins_with("till:"):
		var pid := id.substr(5)
		var p: Dictionary = sim_places.get(pid, {})
		if not p.is_empty():
			p["cash"] = v
			if pid == "gh.hall.tears":
				money["golden_tears"] = v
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
	var pairs: Array = [[TREASURY, float(money["treasury"])]]
	for id: String in place_ids:
		pairs.append([_acct_place(sim_places[id]), float((sim_places[id] as Dictionary)["cash"])])
	for hh: Dictionary in households:
		pairs.append([_acct_hh(hh), float(hh["purse"])])
	return KTownMoney.mirror_off(kmoney, pairs)


func _sum_money() -> float:
	var m: float = float(money["treasury"])
	for hh_v: Variant in households:
		m += float((hh_v as Dictionary)["purse"])
	for id: String in place_ids:
		m += float((sim_places[id] as Dictionary)["cash"])
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "here":
			m += float(cv["purse"])
	return m


func reset_ledger() -> void:
	# Note: waiting `hold` batches at reset are part of opening holdings; KTownLines.come_due only moves hold -> stock,
	# so _book_made must only book newly started immediate batches or come_due when hold was not already in _sum_goods!
	# Therefore _sum_goods counts `stock` + pantries + bags + loads + caravan cargo (matching er_sim_layer.gd!).
	ledger = KTownBooks.ledger_open(_sum_goods_booked())
	money["opening"] = _sum_money()
	money["imported"] = 0.0
	money["exported"] = 0.0
	money["stolen"] = 0.0


func _sum_goods_booked() -> Dictionary:
	var tot := {}
	for g: String in GOODS:
		tot[g] = 0.0
	for id: String in place_ids:
		var st: Dictionary = sim_places[id]["stock"]
		for g: String in st.keys():
			if tot.has(g):
				tot[g] = float(tot[g]) + float(st[g])
	for hh_v: Variant in households:
		var pt: Dictionary = (hh_v as Dictionary)["pantry"]
		for g: String in pt.keys():
			if tot.has(g):
				tot[g] = float(tot[g]) + float(pt[g])
	for c_b: Dictionary in citizens:
		for k_b: String in ["bag", "load"]:
			var bag: Dictionary = c_b.get(k_b, {})
			for g: String in bag:
				if tot.has(g):
					tot[g] = float(tot[g]) + float(bag[g])
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "here":
			var cr: Dictionary = cv["cargo"]
			for g: String in cr.keys():
				if tot.has(g):
					tot[g] = float(tot[g]) + float(cr[g])
	return tot


func _book(col: String, g: String, q: float) -> void:
	if q <= 0.0 or not ledger.has(g):
		return
	KTownBooks.ledger_book(ledger, col, g, q)


func get_ledger_report() -> Dictionary:
	var gr: Dictionary = KTownBooks.ledger_residuals(GOODS, KTownBooks.by_good(ledger), _sum_goods_booked())
	var rows: Dictionary = gr["rows"]
	var max_err: float = float(gr["max_abs_residual"])
	for g: String in GOODS:
		(rows[g] as Dictionary)["error"] = absf(float((rows[g] as Dictionary)["residual"]))
	var exp_m: float = float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"])
	var act_m := _sum_money()
	var m_err := absf(exp_m - act_m)
	var worst := maxf(max_err, m_err)
	rows["qud"] = {"opening": money["opening"], "imported": money["imported"], "exported": money["exported"], "closing": act_m, "error": m_err}
	return {"ok": worst <= 0.05, "max_err": worst, "max_abs_residual": max_err, "money_residual": m_err, "rows": rows}


func _sync_venue_mirrors() -> void:
	var b_place: Dictionary = sim_places.get("gh.venue.bonded_warehouse", {})
	var m_place: Dictionary = sim_places.get("gh.hall.mint", {})
	var st_b: Dictionary = b_place.get("stock", {})
	var st_m: Dictionary = m_place.get("stock", {})
	gold_bullion_kg = maxf(0.1, float(st_b.get("gold", 0.0)) + float(st_b.get("coin", 0.0)) + float(st_m.get("gold", 0.0)) + float(st_m.get("coin", 0.0)))
	opal_fifth_kg = float(st_b.get("opal", 0.0)) + float((sim_places.get("gh.hall.tears", {}).get("stock", {}) as Dictionary).get("opal", 0.0))
	var vault := place("bonded_warehouse")
	if vault.has("store"):
		(vault["store"] as Dictionary)["gold_bullion_kg"] = gold_bullion_kg


# ---------------------------------------------------------------------------------------------------------- Daily Tasks & Movement
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


func _hh(c: Dictionary) -> Dictionary:
	return _hh_by.get(str(c["hh"]), households[0])


func _store_for(g: String) -> Dictionary:
	for id: String in stock_ids:
		var p: Dictionary = sim_places[id]
		if bool(p.get("store", false)) and float((p["stock"] as Dictionary).get(g, 0.0)) > 0.0:
			return p
	for id: String in stock_ids:
		var p2: Dictionary = sim_places[id]
		if (p2.get("shop", []) as Array).has(g):
			return p2
	return {}


func _food_near(c: Dictionary) -> Dictionary:
	var at: Vector2 = c["spot"] as Vector2
	var best: Dictionary = {}
	var bd := INF
	for id: String in stock_ids:
		var p: Dictionary = sim_places[id]
		if not (bool(p.get("store", false)) or not (p.get("shop", []) as Array).is_empty()):
			continue
		var st: Dictionary = p["stock"]
		var has := false
		for g: String in FOOD:
			if float(st.get(g, 0.0)) >= MEAL:
				has = true
				break
		if not has:
			continue
		var d := at.distance_to(p["door"] as Vector2)
		if d < bd:
			bd = d
			best = p
	return best if not best.is_empty() else _store_for("grain")


func _food_coming(c: Dictionary) -> bool:
	var want: int = maxi(1, ceili(float((_hh(c)["members"] as Array).size()) / 8.0))
	var going := 0
	for oid: String in (_hh(c)["members"] as Array):
		if oid == str(c["id"]):
			continue
		var o: Dictionary = citizens[int(oid.get_slice(".", 2))]
		var bag: Dictionary = o.get("bag", {})
		var fed := str(o["act"]) == "BUY"
		for g: String in FOOD:
			if float(bag.get(g, 0.0)) >= MEAL:
				fed = true
		if fed:
			going += 1
	return going >= want


const TASK_ORDER := ["night", "eat", "drink", "work", "social"]


func _build_task_chain() -> void:
	_task_chain = KTownTask.chain({
		"night": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool:
				return bool(t["night"]) or float((t["n"] as Dictionary)["sleep"]) < 0.25,
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task(str(c["home"]), "SLEEP", SLEEP_STRETCH_MIN)),
		"eat": KTownTask.meal_step(KTownNeeds.meal_policy("meter", {"below": NEED_LOW}), _task_eat),
		"drink": KTownTask.need_step("drink", func(c: Dictionary, _t: Dictionary) -> Dictionary:
				var here_id := str(c.get("place", c["home"]))
				return KTownTask.act(here_id if sim_places.has(here_id) else str(c["home"]), "DRINK"), NEED_LOW),
		"work": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(c["age"]) == "adult" and str(c["work"]) != "" and float(t["h"]) >= 6.5 and float(t["h"]) < 18.5,
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(str(c["work"]), "WORK")),
		"social": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool:
				return float((t["n"] as Dictionary)["social"]) < 0.35,
			_task_social),
	}, TASK_ORDER, func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(str(c["home"]), "RELAX"))


func _choose_task(c: Dictionary) -> void:
	if _task_chain.is_empty():
		_build_task_chain()
	var h := _hour_of(clock_min)
	var ctx := {"now": clock_min, "h": h, "n": c["needs"], "night": KTownTask.is_night(h, 22.0, 5.5)}
	var t := KTownTask.settle(KTownTask.choose(_task_chain, c, ctx), func(id: String) -> bool: return sim_places.has(id), str(c["home"]))
	_assign(c, str(t["dest"]), str(t["act"]), float(t["dur"]))


func _task_eat(c: Dictionary, _t: Dictionary) -> Dictionary:
	var pt: Dictionary = _hh(c)["pantry"]
	var bag0: Dictionary = c.get("bag", {})
	for g: String in FOOD:
		if float(pt.get(g, 0.0)) >= MEAL or float(bag0.get(g, 0.0)) >= MEAL:
			return KTownTask.act(str(c["home"]), "EAT")
	if _food_coming(c):
		return KTownTask.act(str(c["home"]), "RELAX")
	var st := _food_near(c)
	if not st.is_empty():
		return KTownTask.act(str(st["id"]), "BUY")
	return KTownTask.act(str(c["home"]), "RELAX")


func _task_social(c: Dictionary, t: Dictionary) -> Dictionary:
	var at: Vector2 = c["spot"] as Vector2
	var best := ""
	var bd := SOCIAL_WALK_MIN * WALK_M_MIN / 1.3
	for id: String in places_reg.by_act("SOCIALIZE", ["house"]):
		if not places_reg.open_at(id, float(t["h"])):
			continue
		var d: float = at.distance_to((sim_places[id] as Dictionary)["door"] as Vector2)
		if d < bd:
			bd = d
			best = id
	if best != "":
		var rt: Array = find_route(at, sim_places[best]["door"])
		var L := 0.0
		for i in range(rt.size() - 1):
			L += (rt[i] as Vector2).distance_to(rt[i + 1])
		if L > SOCIAL_WALK_MIN * WALK_M_MIN:
			return {}
	return {} if best == "" else KTownTask.act(best, "SOCIALIZE")


func _assign(c: Dictionary, dest: String, act: String, dur: float, at: Variant = null) -> void:
	var p: Dictionary = sim_places[dest]
	var here: Vector2 = (citizen_pos(c)["pos"] as Vector2) if clock_min < float(c.get("t1", 0.0)) else (c["spot"] as Vector2)
	if c.get("mv_at") is Vector3:
		var at0: Vector3 = c["mv_at"]
		if Vector2(at0.x, at0.z).distance_to(here) < 25.0:
			here = Vector2(at0.x, at0.z)
	var was_moving: bool = clock_min < float(c.get("t1", 0.0))
	if c.has("seat") and seats != null and not was_moving and not (at is Vector2) and str(c["place"]) == dest and SEAT_FOR.has(act):
		c["act"] = act
		c["seat_for"] = str(SEAT_FOR[act])
		c["task_end"] = clock_min + dur
		c.erase("rise")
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
		KTownPlaces.release_slot(sim_places.get(str(c["place"]), {}), int(c["slot"]))
		c.erase("slot")
	if c.has("stand_key"):
		places_reg.stand_release(str(c["id"]), c["stand_key"])
		c.erase("stand_key")
	var target: Vector2 = p["door"]
	var sid := ""
	if not (at is Vector2) and seats != null and SEAT_FOR.has(act) and not bool(p.get("outdoor", false)):
		sid = str(seats.call("find", str(SEAT_FOR[act]), Vector3((p["door"] as Vector2).x, 0.0, (p["door"] as Vector2).y), dest, 40.0))
		if sid != "" and bool(seats.call("claim", sid, str(c["id"]))):
			var st3: Vector3 = seats.call("stand_spot", sid)
			target = Vector2(st3.x, st3.z)
			c["seat"] = sid
			c["seat_for"] = str(SEAT_FOR[act])
		else:
			sid = ""
	if sid != "":
		pass
	elif at is Vector2:
		target = at
	elif act == "SLEEP" or act == "REST":
		target = c["bed"]
	elif not (p["spots"] as Array).is_empty():
		var got: Array = places_reg.take_slot(p, str(c["id"]), true, 4000)
		target = got[1]
		c["slot"] = int(got[0])
		var ring: int = int(got[0]) / maxi(1, (p["spots"] as Array).size())
		if ring > int(metrics.get("slot_ring_max", 0)):
			metrics["slot_ring_max"] = ring
			metrics["slot_ring_at"] = "%s (%s, %s)" % [dest, str(p["key"]), act]

	var by_door: bool = not bool(p["outdoor"])
	var route: Array = find_route(here, p["door"] if by_door else target)
	if by_door:
		route.append(target)
	var L := 0.0
	for i in range(route.size() - 1):
		L += (route[i] as Vector2).distance_to(route[i + 1])
	c["path"] = route
	c["path_len"] = L
	c["speed"] = WALK_M_MIN
	c["t0"] = clock_min + rise_min
	c["t1"] = float(c["t0"]) + L / WALK_M_MIN
	c["task_end"] = float(c["t1"]) + dur
	c["act"] = act
	c["place"] = dest
	c["spot"] = target
	c["pos"] = target
	if c.has("slot") or c.has("seat"):
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)


func _bag_kg(c: Dictionary) -> float:
	return KTownCarry.load_kg(c.get("bag", {}))


func _complete(c: Dictionary) -> void:
	var act := str(c["act"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var pt: Dictionary = hh["pantry"]
	var bag: Dictionary = c.get("bag", {})
	if not bag.is_empty() and str(c["place"]) == str(c["home"]):
		for gb: String in bag:
			pt[gb] = float(pt.get(gb, 0.0)) + float(bag[gb])
		c["bag"] = {}
		metrics["bags_home"] = int(metrics.get("bags_home", 0)) + 1
	match act:
		"EAT":
			var g := KTownNeeds.eat_from(pt, FOOD, MEAL)
			if g != "":
				_book("consumed", g, MEAL)
				n["eat"] = 1.0
				metrics["meals"] += 1
		"DRINK":
			_book("made", "water", 1.0)
			_book("consumed", "water", 1.0)
			n["drink"] = 1.0
			metrics["drinks"] += 1
		"BUY":
			var p: Dictionary = sim_places[c["place"]]
			var st: Dictionary = p["stock"]
			var bought := false
			var by_most: Array = FOOD.duplicate()
			by_most.sort_custom(func(a: String, b: String) -> bool: return float(st.get(a, 0.0)) > float(st.get(b, 0.0)))
			for g: String in by_most:
				var basket := maxf(4.0, 2.0 * MEAL * float((hh["members"] as Array).size()))
				var q := minf(minf(basket, BAG_KG - _bag_kg(c)), float(st.get(g, 0.0)))
				var price := maxf(float(PRICE[g]), 0.01)
				var own := minf(q, floorf(float(hh["purse"]) / price * 100.0) / 100.0)
				var dole := maxf(0.0, minf(minf(q, DOLE_KG) - own, (float(money["treasury"]) - DOLE_FLOOR) / price))
				q = own + dole
				if q >= MEAL:
					st[g] = float(st[g]) - q
					var bag2: Dictionary = c.get("bag", {})
					bag2[g] = float(bag2.get(g, 0.0)) + q
					c["bag"] = bag2
					_pay(_acct_hh(hh), _acct_place(p), own * price, "food")
					if dole > 0.0:
						_pay(TREASURY, _acct_place(p), dole * price, "dole")
						metrics["dole_kg"] = float(metrics.get("dole_kg", 0.0)) + dole
						metrics["dole_qud"] = float(metrics.get("dole_qud", 0.0)) + dole * price
					metrics["purchases"] += 1
					bought = true
					break
			if not bought:
				n["eat"] = minf(1.0, float(n["eat"]) + 0.35)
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


# ---------------------------------------------------------------------------------------------------------- Works, Governor & Porters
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
		var st: Dictionary = (sim_places[id] as Dictionary)["stock"]
		for g: String in st:
			pos[g] = float(pos.get(g, 0.0)) + float(st[g])
	for c: Dictionary in citizens:
		var ld: Dictionary = c.get("load", {})
		for g2: String in ld:
			pos[g2] = float(pos.get(g2, 0.0)) + float(ld[g2])
	return pos


func _govern_hour() -> void:
	books.call("observe", clock_min, _books_totals())
	var works := {}
	for id: String in place_ids:
		if not ((sim_places[id] as Dictionary)["recipe"] as Dictionary).is_empty():
			works[id] = sim_places[id]["recipe"]
	var view := KTownLines.govern_view(works)
	var pos := _town_stock()
	gov_k = governor.call("look", clock_min, books, view[0], view[1], func(g: Variant) -> float: return float(pos.get(g, 0.0)), GOVERN_POLICY)


func _work_space(p: Dictionary) -> Dictionary:
	if not bool(p["outdoor"]):
		return {"indoor": true, "windows": 1, "light": true, "night": false}
	var h := _hour_of(clock_min)
	return {"indoor": false, "light": false, "night": h < 6.0 or h >= 19.0}


func _produce_hour() -> void:
	var now_h: float = clock_min / 60.0
	var present := KTownWork.present_by_place(citizens, clock_min)
	var left := {}
	var stock := _town_stock()
	for gp: String in GOVERN_POLICY:
		left[gp] = maxf(0.0, float(GOVERN_POLICY[gp]["max"]) - float(stock.get(gp, 0.0)))
	if not metrics.has("line_diag"):
		metrics["line_diag"] = {}
		metrics["batches"] = {}
	for id: String in place_ids:
		var p: Dictionary = sim_places[id]
		if (p["lines"] as Array).is_empty():
			continue
		_book_made(KTownLines.come_due(p, now_h))
		var hands: int = mini(int(present.get(id, 0)), int(p["posts"]))
		if hands <= 0:
			continue
		var r: Dictionary = KTownLines.run(p, hands, {"now_h": now_h, "k": KTownWork.rate(gov_k, id), "space": _work_space(p), "table": _reg.call("table"),
			"dens": KG_M3, "left": left, "short": short, "diag": metrics["line_diag"], "batches": metrics["batches"]})
		_book_made(r["made"])
		for g: String in r["used"]:
			_book("consumed", g, float(r["used"][g]))
		if bool(r["full"]):
			metrics["works_full_hours"] = int(metrics.get("works_full_hours", 0)) + 1
	_sync_venue_mirrors()


func _book_made(made: Dictionary) -> void:
	for g: String in made:
		_book("made", g, float(made[g]))
		if g != "water":
			metrics["produced"] = float(metrics["produced"]) + float(made[g])
		if g == "coin":
			qud_struck += maxi(1, int(round(float(made[g]) * 120.0)))


func _spare(p: Dictionary, g: String) -> float:
	return float((p["stock"] as Dictionary).get(g, 0.0)) - float((p["keep"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, str(p["id"]), g)


func _source_for(g: String, but: String) -> Dictionary:
	var best: Dictionary = {}
	var bq := 0.05
	for id: String in stock_ids:
		var p: Dictionary = sim_places[id]
		if id == but or not (p["stock"] as Dictionary).has(g):
			continue
		var q := _spare(p, g)
		if q > bq:
			bq = q
			best = p
	return best


func _plan_jobs() -> void:
	KTownCarry.reopen(book)
	for id: String in stock_ids:
		var p: Dictionary = sim_places[id]
		for g: String in (p["keep"] as Dictionary):
			var keep: float = float(p["keep"][g])
			var coming: float = KTownCarry.coming_into(book, id, g)
			var have: float = float((p["stock"] as Dictionary).get(g, 0.0)) + coming
			if keep <= 0.0 or have >= keep * 0.60:
				continue
			var want: float = minf(keep - have, room_for(p, g) - coming)
			while want > 0.05:
				var src := _source_for(g, id)
				if src.is_empty():
					break
				var q: float = minf(minf(want, _spare(src, g)), HAUL_KG)
				KTownCarry.want(book, str(src["id"]), id, g, q, {"kind": "porter", "min_kg": 0.0, "job": true})
				want -= q


func _way(from_id: String, to_id: String) -> float:
	var k := from_id + ">" + to_id
	if not _way_m.has(k):
		var rt: Array = find_route(sim_places[from_id]["door"], sim_places[to_id]["door"])
		var m := 0.0
		for i in range(rt.size() - 1):
			m += (rt[i] as Vector2).distance_to(rt[i + 1])
		_way_m[k] = m
	return float(_way_m[k])


func _take_job(c: Dictionary) -> bool:
	if not bool((sim_places[str(c["work"])] as Dictionary).get("store", false)) or not (c.get("load", {}) as Dictionary).is_empty():
		return false
	var h := _hour_of(clock_min)
	var n: Dictionary = c["needs"]
	if h < 6.5 or h >= 17.5 or float(n["eat"]) < NEED_LOW or float(n["drink"]) < NEED_LOW:
		return false
	var w: Dictionary = KTownCarry.claim(book, c["spot"], func(pid: String) -> Vector2: return sim_places[pid]["door"], str(c["work"]), str(c["id"]), {},
		{"ok": func(w2: Dictionary) -> bool:
			return w2.has("job") and _way(str(c["work"]), str(w2["from"])) <= JOB_M})
	if w.is_empty():
		return false
	c["job"] = w
	_assign(c, str(w["from"]), "FETCH", 3.0)
	return true


func _fetch(c: Dictionary) -> bool:
	var w: Dictionary = c.get("job", {})
	if w.is_empty():
		return false
	var g := str(w["g"])
	var q: float = KTownStore.take(sim_places[str(w["from"])], g, minf(float(w["kg"]), HAUL_KG))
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
		var q := _put(sim_places[str(c["place"])], g, float(load[g]))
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


# ---------------------------------------------------------------------------------------------------------- Inter-Town Barges & KBeast Caravans
func _setup_caravan_routes_and_beasts() -> void:
	# Land caravan approach: South Road -> South Outer Gate -> South-East Caravanserai forecourt `(158, 186)` (clear of `z = 176` arch steps)
	var c_pts := [
		Vector2(0.0, 390.0),
		Vector2(45.0, 310.0),
		Vector2(142.0, 265.0),
		Vector2(158.0, 222.0),
		Vector2(158.0, 186.0),
	]
	_caravan_route.clear()
	for p: Vector2 in c_pts:
		_caravan_route.append(Vector3(p.x, float(host.call("height_at", p.x, p.y)), p.y))

	# Lake barge approach: Lower Xanadu Lake -> Lake Gate Harbour Quay door `(0, -255)`
	var b_pts := [
		Vector2(-180.0, -410.0),
		Vector2(-60.0, -330.0),
		Vector2(0.0, -255.0),
	]
	_barge_route.clear()
	for bp: Vector2 in b_pts:
		_barge_route.append(Vector3(bp.x, -1685.0, bp.y))

	_caravan_spawner = KratorCaravanSpawnerScript.make()
	_caravan_spawner.name = "GihonGlyptodontCaravans"
	add_child(_caravan_spawner)
	_glyp_rigs.clear()
	_glyp_beasts.clear()
	for bi in range(5):
		var tack := ["Slot_Tack_Howdah"] if bi == 0 else ["Slot_Tack_TwoHorns"]
		var rig: Variant = _caravan_spawner.call("spawn_hitched_rig", {"fauna": "pack-glyptodont", "tack": tack, "trailer": "", "trailer_slots": []})
		if rig is Dictionary and not (rig as Dictionary).is_empty():
			_glyp_rigs.append(rig as Dictionary)
			_glyp_beasts.append({})
			if host != null and host.get("stats") is Dictionary:
				(host.get("stats") as Dictionary)["caravan_beasts"] = int((host.get("stats") as Dictionary).get("caravan_beasts", 0)) + 1


func _spawn_due_caravans(initial: bool) -> void:
	var day := int(clock_min / 1440.0)
	for spec: Dictionary in GhWorks.PARTNERS:
		var cid := "gh.%s.%d" % [str(spec["id"]), day]
		if _spawned_cv_ids.has(cid):
			continue
		var t_arr := float(day) * 1440.0 + float(spec["hour"]) * 60.0
		var t_lv := t_arr + float(spec["stay_h"]) * 60.0
		if initial and clock_min >= t_lv - 5.0:
			_spawned_cv_ids[cid] = true
			continue
		_spawned_cv_ids[cid] = true
		var is_barge := str(spec["kind"]) == "barge"
		var r3 := _barge_route if is_barge else _caravan_route
		var route2: Array = []
		for p3: Vector3 in r3:
			route2.append(Vector2(p3.x, p3.z))
		var L := 0.0
		for i in range(route2.size() - 1):
			L += (route2[i] as Vector2).distance_to(route2[i + 1])
		var cargo: Dictionary = (spec["cargo"] as Dictionary).duplicate()
		var cap_kg := float(spec["cap_kg"])
		var cr := KTownCarry.carrier(str(spec["kind"]), cid, {"cap_kg": cap_kg})
		cr["load"] = cargo
		caravans.append({
			"id": cid,
			"partner": str(spec["id"]),
			"name": str(spec["name"]),
			"kind": str(spec["kind"]),
			"beasts": int(spec["beasts"]),
			"carrier": cr,
			"cargo": cargo,
			"buys": (spec["buys"] as Array).duplicate(),
			"purse": float(spec["purse"]),
			"route": route2,
			"route_len": L,
			"t_start": t_arr - L / GLYP_M_MIN,
			"t_arrive": t_arr,
			"t_leave": t_lv,
			"state": "coming",
		})


func _caravan_pose(cv: Dictionary, k_beast: int, t: float) -> Dictionary:
	var L := float(cv["route_len"])
	var route: Array = cv["route"]
	var gap := 0.0 if str(cv["kind"]) == "barge" else GLYP_GAP
	var s: float
	if t < float(cv["t_arrive"]):
		s = (t - float(cv["t_start"])) * GLYP_M_MIN - float(k_beast) * gap
	elif t < float(cv["t_leave"]):
		s = L - float(k_beast) * gap
	else:
		s = L - (t - float(cv["t_leave"])) * GLYP_M_MIN - float(k_beast) * gap
	if s < 0.0 or s > L:
		return {"on": false, "s": s}
	var acc := 0.0
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var sl := a.distance_to(b)
		if acc + sl >= s:
			var p: Vector2 = a.lerp(b, (s - acc) / maxf(sl, 1e-6))
			var d: Vector2 = (b - a).normalized() if sl > 1e-5 else Vector2(0.0, 1.0)
			if t >= float(cv["t_leave"]):
				d = -d
			return {"pos": p, "dir": d, "yaw": atan2(d.x, d.y), "moving": t < float(cv["t_arrive"]) or t >= float(cv["t_leave"]), "on": true, "s": s}
		acc += sl
	return {"on": false, "s": s}


func _import_want(g: String) -> float:
	var rt: Dictionary = books.call("rate", g, clock_min, ["used", "made"])
	var use := maxf(0.0, float(rt.get("used", 0.0)) - float(rt.get("made", 0.0)))
	var floor_kg := 0.0
	for id: String in stock_ids:
		floor_kg += float(((sim_places[id] as Dictionary)["keep"] as Dictionary).get(g, 0.0))
	var base_min := 240.0 if g == "grain" else (80.0 if g in ["fuelwood", "charcoal", "fruit"] else (6.0 if g == "gold" else 20.0))
	return maxf(0.0, maxf(maxf(floor_kg * 1.35, base_min), IMPORT_DAYS * use) - float(_town_stock().get(g, 0.0)))


func _halt_store(cv: Dictionary) -> Dictionary:
	var end: Vector2 = (cv["route"] as Array)[-1]
	var best: Dictionary = {}
	for id: String in stock_ids:
		var p: Dictionary = sim_places[id]
		if bool(p.get("store", false)) and float(p.get("cap_kg", 0.0)) > 0.0:
			if best.is_empty() or end.distance_to(p["door"]) < end.distance_to(best["door"]):
				best = p
	return best


func _caravan_halt(cv: Dictionary) -> String:
	var hs := _halt_store(cv)
	return str(hs.get("id", ""))


func caravan_cap(cv: Dictionary) -> float:
	return float((cv["carrier"] as Dictionary)["cap_kg"])


func caravan_kg(cv: Dictionary) -> float:
	return KTownCarry.load_kg((cv["carrier"] as Dictionary)["load"])


func _coming_aboard(cv: Dictionary) -> float:
	return KTownCarry.coming_to_carrier(book, "cv", str(cv["id"]))


func _tick_caravans() -> void:
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "coming" and clock_min >= float(cv["t_arrive"]):
			cv["state"] = "here"
			metrics["caravan_arrivals"] += 1
			for g: String in (cv["cargo"] as Dictionary).keys():
				_book("imported", g, float((cv["cargo"] as Dictionary)[g]))
			money["imported"] = float(money["imported"]) + float(cv["purse"])
			if kmoney != null:
				if not bool(kmoney.call("has", _acct_cv(cv))):
					kmoney.call("account", {"id": _acct_cv(cv), "owner": str(cv["id"]), "kind": "caravan", "currency": CURRENCY,
						"settlement": "road", "name": str(cv["name"])})
				kmoney.call("mint", _acct_cv(cv), int(round(float(cv["purse"]) * KMoney.MINOR)), "a train's purse")
				_mirror(_acct_cv(cv))
			_trade_caravan(cv)
		elif str(cv["state"]) == "here" and clock_min >= float(cv["t_leave"]):
			cv["state"] = "gone"
			metrics["caravan_departures"] += 1
			for g: String in (cv["cargo"] as Dictionary).keys():
				_book("exported", g, float((cv["cargo"] as Dictionary)[g]))
			money["exported"] = float(money["exported"]) + float(cv["purse"])
			(cv["cargo"] as Dictionary).clear()
			if kmoney != null and bool(kmoney.call("has", _acct_cv(cv))):
				kmoney.call("burn", _acct_cv(cv), int(kmoney.call("balance", _acct_cv(cv))), "a train gone")
			cv["purse"] = 0.0
	var keep: Array = []
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "gone" and clock_min > float(cv["t_leave"]) + float(cv["route_len"]) / GLYP_M_MIN + 30.0:
			continue
		keep.append(cv)
	caravans = keep


func _trade_caravan(cv: Dictionary) -> void:
	if _trade_in(cv):
		_trade_out(cv)
		metrics["caravan_trades"] += 1
		_sync_venue_mirrors()


func _trade_in(cv: Dictionary) -> bool:
	var store := _halt_store(cv)
	if store.is_empty():
		return false
	for g: String in (cv["cargo"] as Dictionary).keys():
		var q := minf(minf(float((cv["cargo"] as Dictionary)[g]), room_for(store, g)), _import_want(g))
		var unit := maxf(float(PRICE[g]) * 0.85, 0.01)
		var pay := minf(q * unit, maxf(0.0, float(money["treasury"]) - 400.0))
		q = _put(store, g, pay / unit)
		(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary)[g]) - q
		_pay(TREASURY, _acct_cv(cv), q * unit, "caravan goods")
	return true


func _trade_out(cv: Dictionary) -> void:
	var halt := _caravan_halt(cv)
	if halt == "":
		return
	var cr: Dictionary = cv["carrier"]
	cr["ports"] = [halt]
	var halt_p: Dictionary = sim_places[halt]
	var cv_end: Vector2 = (cv["route"] as Array)[-1]
	# 1. Direct dockside loading from the halt store itself (the carrier stands right at its door, < 10 m)
	if (halt_p["door"] as Vector2).distance_to(cv_end) <= 10.0:
		for g0: String in (cv["buys"] as Array):
			var avail0 := maxf(0.0, float((halt_p["stock"] as Dictionary).get(g0, 0.0)) * 0.65)
			var unit0 := maxf(float(PRICE[g0]) * 1.1, 0.01)
			var q0 := minf(avail0, float(cv["purse"]) / unit0 * 0.45)
			q0 = minf(q0, KTownCarry.room_of(cr, g0) - _coming_aboard(cv))
			if q0 > 0.1:
				var taken0 := KTownStore.take(halt_p, g0, q0)
				if taken0 > 0.0:
					KTownCarry.load_add(cv["cargo"], g0, taken0)
					_pay(_acct_cv(cv), TREASURY, minf(taken0 * unit0, float(cv["purse"])), "dockside export")
	# 2. Porter hauls from workshops and vaults across town to the waiting barge or caravan
	for g: String in (cv["buys"] as Array):
		var src := _source_for(g, halt)
		if src.is_empty():
			continue
		var unit := maxf(float(PRICE[g]) * 1.1, 0.01)
		var q2 := minf(_spare(src, g) * 0.85, float(cv["purse"]) / unit * 0.35)
		q2 = minf(q2, KTownCarry.room_of(cr, g) - _coming_aboard(cv))
		for c_h: Dictionary in citizens:
			if q2 <= 0.05:
				break
			if str(c_h["work"]) != str(src["id"]) or str(c_h["place"]) != str(src["id"]) or str(c_h["act"]) != "WORK" \
					or clock_min < float(c_h["t1"]) or not (c_h.get("load", {}) as Dictionary).is_empty():
				continue
			var q3 := minf(q2, HAUL_KG)
			(src["stock"] as Dictionary)[g] = float((src["stock"] as Dictionary)[g]) - q3
			c_h["load"] = {g: q3}
			c_h["haul_cv"] = str(cv["id"])
			c_h["haul_from"] = str(src["id"])
			var w := KTownCarry.want(book, str(src["id"]), halt, g, q3, {"kind": "porter", "cv": str(cv["id"]), "min_kg": 0.0})
			w["by"] = str(c_h["id"])
			KTownCarry.take_up(w, q3)
			c_h["haul_want"] = str(w["key"])
			q2 -= q3
			var n_b: int = maxi(1, int(cv.get("beasts", 1)))
			var bp: Dictionary = _caravan_pose(cv, int(metrics.get("caravan_hauls", 0)) % n_b, float(cv["t_arrive"]))
			_assign(c_h, halt, "HAUL", 3.0, bp.get("pos", cv_end))
			metrics["caravan_hauls"] = int(metrics.get("caravan_hauls", 0)) + 1


func _haul_done(c: Dictionary) -> bool:
	var load: Dictionary = c.get("load", {})
	if load.is_empty():
		return false
	if bool(c.get("haul_back", false)):
		var home_p: Dictionary = sim_places[str(c["place"])]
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
	for g: String in load:
		var q := float(load[g])
		if not cv.is_empty() and KTownCarry.room_of(cv["carrier"], g) >= q - 1e-6:
			var cost := minf(q * float(PRICE[g]) * 1.1, float(cv["purse"]))
			KTownCarry.load_add(cv["cargo"], g, q)
			if not w.is_empty():
				KTownCarry.landed(w, q)
			_pay(_acct_cv(cv), TREASURY, cost, "caravan buys")
		else:
			back[g] = q
	if not w.is_empty():
		KTownCarry.drop(book, w)
	c.erase("haul_want")
	c["load"] = back
	c.erase("haul_cv")
	if not back.is_empty() and sim_places.has(str(c.get("haul_from", ""))):
		c["haul_back"] = true
		_assign(c, str(c["haul_from"]), "HAUL", 2.0)
		metrics["hauls_back"] = int(metrics.get("hauls_back", 0)) + 1
		return true
	c.erase("haul_from")
	return false


func _update_glyptodonts(dt: float, world_dt: float) -> void:
	if _caravan_spawner == null or _glyp_rigs.is_empty() or _caravan_route.size() < 2:
		return
	var active_cv: Dictionary = {}
	for cv_v: Variant in caravans:
		if str((cv_v as Dictionary)["kind"]) == "caravan":
			active_cv = cv_v
			if str(active_cv["state"]) == "here" or str(active_cv["state"]) == "coming":
				break
	var total_len := 0.0
	for i in range(_caravan_route.size() - 1):
		total_len += Vector2(_caravan_route[i].x, _caravan_route[i].z).distance_to(Vector2(_caravan_route[i + 1].x, _caravan_route[i + 1].z))
	var blen := KBeast.length_of("pack-glyptodont")
	var pace := KGamePace.TOWN_CARAVAN_MPS
	var prev_pos := Vector2(INF, INF)
	var prev_dir := Vector2(0.0, -1.0)
	var min_sep := 99.0
	for bi in range(_glyp_rigs.size()):
		var rig: Dictionary = _glyp_rigs[bi]
		var s := total_len - float(bi) * GLYP_GAP
		var moving := false
		var at_p := Vector2(_caravan_route[_caravan_route.size() - 1].x, _caravan_route[_caravan_route.size() - 1].z)
		var dir := Vector2(0.0, -1.0)
		if not active_cv.is_empty():
			var po := _caravan_pose(active_cv, bi, clock_min)
			if bool(po.get("on", false)):
				s = float(po["s"])
				at_p = po["pos"]
				dir = po["dir"]
				moving = bool(po["moving"]) and time_moves
			else:
				var smp0 := _sample_route_2d(_caravan_route, clampf(s, 0.0, total_len))
				at_p = smp0["pos"]
				dir = smp0["dir"]
		else:
			var smp1 := _sample_route_2d(_caravan_route, clampf(s, 0.0, total_len))
			at_p = smp1["pos"]
			dir = smp1["dir"]
		var ahd: Vector2 = _sample_route_2d(_caravan_route, clampf(s + KBeast.AHEAD_M, 0.0, total_len))["pos"]
		var st: Dictionary = KBeast.on_road(_glyp_beasts[bi] as Dictionary, at_p, ahd, dir, moving, world_dt, pace, {"len": blen, "seed": bi + 11})
		var p2: Vector2 = st["pos"]
		# Enforce >= 5.0 m sequential headway on tight bends
		if prev_pos.x < 1e8 and p2.distance_to(prev_pos) < 5.0:
			var away := p2 - prev_pos
			var u := away.normalized() if away.length() > 1e-4 else -prev_dir
			p2 = prev_pos + u * 5.05
			(_glyp_beasts[bi] as Dictionary)["bm_p"] = p2
		var yaw_b := float(st["yaw"])
		var br: Node3D = rig.get("beast_root") as Node3D
		if br != null and is_instance_valid(br):
			br.position = Vector3(p2.x, float(host.call("height_at", p2.x, p2.y)), p2.y)
			br.rotation = KBeast.lie(host, p2, yaw_b, blen)
			if prev_pos.x < 1e8:
				min_sep = minf(min_sep, p2.distance_to(prev_pos))
			prev_pos = p2
			prev_dir = dir
		KBeast.legs(rig, float(st["v"]) if moving else 0.0, dt)
	if min_sep < 90.0:
		metrics["min_glyptodont_sep"] = min_sep


static func _sample_route_2d(pts: PackedVector3Array, dist_m: float) -> Dictionary:
	var rem := maxf(0.0, dist_m)
	for i in range(pts.size() - 1):
		var a := Vector2(pts[i].x, pts[i].z)
		var b := Vector2(pts[i + 1].x, pts[i + 1].z)
		var seg := a.distance_to(b)
		if rem <= seg or i == pts.size() - 2:
			var t := clampf(rem / maxf(seg, 1e-5), 0.0, 1.0)
			return {"pos": a.lerp(b, t), "dir": (b - a).normalized() if seg > 1e-5 else Vector2(0.0, -1.0)}
		rem -= seg
	return {"pos": Vector2(pts[-1].x, pts[-1].z), "dir": Vector2(0.0, -1.0)}


# ---------------------------------------------------------------------------------------------------------- Spoilage, Day Close & Stepping
func _end_of_day() -> void:
	var stores: Array = []
	for id_s: String in stock_ids:
		stores.append((sim_places[id_s] as Dictionary)["stock"])
	var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
	for g_s: Variant in rot:
		_book("spoiled", str(g_s), float(rot[g_s]))
	var tills: Array = []
	for id: String in place_ids:
		tills.append(_acct_place(sim_places[id]))
	var earners: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["work"]) != "" and str(c["age"]) == "adult":
			earners.append(_acct_hh(_hh(c)))
	KTownMoney.day_close(kmoney, tills, TREASURY, earners, {"float": 60.0, "cap": 3.0, "reserve": 600.0}, _pay)


func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm := minf(SLICE_MIN, left)
		clock_min += dtm
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			KTownNeeds.drain(c["needs"], dtm)
			if clock_min >= float(c["task_end"]):
				_complete(c)
		var hb := int(clock_min / 60.0)
		if hb != _last_hour_bucket:
			_last_hour_bucket = hb
			_govern_hour()
			_produce_hour()
			_plan_jobs()
			_spawn_due_caravans(false)
		var db := int(clock_min / 1440.0)
		if db != _last_day_bucket:
			_last_day_bucket = db
			_end_of_day()
		_tick_caravans()
		left -= dtm
	_pose_pass()
	_sync_venue_mirrors()


## Backward-compatible `step_sim(dt, vessels)` entry point for `gihon_test.gd`
func step_sim(dt: float, vessels: Array = []) -> void:
	sim_time += dt
	for v_v: Variant in vessels:
		(v_v as Node3D).call("step", dt)
	var d_min := maxf(0.1, dt * 5.0)
	step_minutes(d_min)
	if host != null and host.get("sky") != null:
		var sk: Node = host.get("sky")
		sk.set("day", int(clock_min / 1440.0))
		sk.set("hour", fposmod(clock_min / 60.0, 24.0))
	_update_glyptodonts(dt, KBeast.world_s(d_min))


# ---------------------------------------------------------------------------------------------------------- Seats, Poses & Embodied Crowd
func _pose_pass() -> void:
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var wp: Vector2 = _want_pos(c)["pos"]
		KMover.follow(c, Vector3(wp.x, 0.0, wp.y), clock_min, float(c.get("speed", WALK_M_MIN)), mover_book)
	metrics["mover"] = KMover.report(mover_book)


func citizen_pos(c: Dictionary) -> Dictionary:
	var w: Dictionary = _want_pos(c)
	if not (c.get("mv_at") is Vector3):
		return w
	var at: Vector3 = c["mv_at"]
	var wp: Vector2 = w["pos"]
	var dp := Vector2(at.x, at.z)
	if dp.distance_squared_to(wp) > 1e-6:
		var dd: Vector2 = wp - dp
		w["pos"] = dp
		w["yaw"] = atan2(dd.x, dd.y)
		w["moving"] = true
		w["outdoor"] = true
		for k: String in ["seat", "purpose", "sat_t", "rise_t"]:
			w.erase(k)
	return w


func _want_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	var p: Dictionary = sim_places.get(str(c["place"]), {})
	var rs: Dictionary = c.get("rise", {})
	if seats != null and not rs.is_empty() and t < float(rs["until"]) and (seats.get("by_id") as Dictionary).has(str(rs["id"])):
		var st: Vector3 = seats.call("stand_spot", str(rs["id"]))
		return {"pos": Vector2(st.x, st.z), "yaw": float(seats.call("facing", str(rs["id"]))), "moving": false, "outdoor": true,
			"seat": str(rs["id"]), "purpose": str(rs["purpose"]), "rise_t": (t - float(rs["from"])) / maxf(_mps, 1e-4)}
	if t < float(c["t1"]) and (c["path"] as Array).size() >= 2:
		var path: Array = c["path"]
		var s: float = (t - float(c["t0"])) * float(c.get("speed", WALK_M_MIN))
		var acc := 0.0
		for i in range(path.size() - 1):
			var a: Vector2 = path[i]
			var b: Vector2 = path[i + 1]
			var sl: float = a.distance_to(b)
			if acc + sl >= s:
				var q: Vector2 = a.lerp(b, (s - acc) / maxf(sl, 1e-6))
				var d: Vector2 = (b - a).normalized()
				return {"pos": q, "yaw": atan2(d.x, d.y), "moving": true, "outdoor": true}
			acc += sl
	if seats != null and c.has("seat"):
		return {"pos": c["spot"], "yaw": float(seats.call("facing", str(c["seat"]))), "moving": false, "outdoor": true, "seat": str(c["seat"]),
			"purpose": str(c.get("seat_for", "relax")), "sat_t": (t - float(c["t1"])) / maxf(_mps, 1e-4)}
	var indoor: bool = not bool(p.get("outdoor", false)) or str(c["act"]) in ["SLEEP", "REST", "EAT"]
	return {"pos": c["spot"], "yaw": float(int(c["seed"]) % 360) * 0.0174533, "moving": false, "outdoor": not indoor}


func seat_present() -> int:
	if seats == null:
		return 0
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var act := str(c["act"])
		var p: Dictionary = sim_places.get(str(c["place"]), {})
		if c.has("seat") or not SEAT_FOR.has(act) or p.is_empty() or bool(p.get("outdoor", false)):
			continue
		var sid := str(seats.call("find", str(SEAT_FOR[act]), Vector3((p["door"] as Vector2).x, 0.0, (p["door"] as Vector2).y), str(c["place"]), 40.0))
		if sid == "" or not bool(seats.call("claim", sid, str(c["id"]))):
			continue
		if c.has("slot"):
			KTownPlaces.release_slot(p, int(c["slot"]))
			c.erase("slot")
		if c.has("stand_key"):
			places_reg.stand_release(str(c["id"]), c["stand_key"])
			c.erase("stand_key")
		var st3: Vector3 = seats.call("stand_spot", sid)
		var target := Vector2(st3.x, st3.z)
		var was: Vector2 = c["spot"]
		c["seat"] = sid
		c["seat_for"] = str(SEAT_FOR[act])
		c["spot"] = target
		c["pos"] = target
		var d := was.distance_to(target)
		c["path"] = [was, target]
		c["path_len"] = d
		c["t0"] = clock_min
		c["t1"] = clock_min + d / float(c.get("speed", WALK_M_MIN))
		c["task_end"] = maxf(float(c["task_end"]), float(c["t1"]) + 5.0)
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)
		n += 1
	return n


func seat_report() -> Dictionary:
	if seats == null:
		return {"seats": 0}
	var r: Dictionary = seats.call("report")
	var sat := 0
	var by_act := {}
	var wrong: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if c.has("seat") and clock_min >= float(c["t1"]):
			sat += 1
			by_act[str(c["act"])] = int(by_act.get(str(c["act"]), 0)) + 1
			if str(((seats.get("by_id") as Dictionary)[str(c["seat"])] as Dictionary)["by"]) != str(c["id"]):
				wrong.append(str(c["id"]))
	r["wrong"] = wrong
	r["sat"] = sat
	r["by_act"] = by_act
	r["audit"] = seats.call("audit")
	return r


func _configure_crowd() -> void:
	if host == null or not bool(host.get("enable_crowd")) or not KratorSimCrowdScript.has_character_pieces():
		return
	var c := KratorSimCrowdScript.new()
	c.name = "GHSimCrowd"
	c.mode = "erewhon"
	c.ground_fn = Callable(host, "height_at")
	c.set("cloth_hero_dist", 0.0)
	var specs: Array[Dictionary] = []
	var sd := 8100
	for i in range(48):
		sd += 37
		var tier: String = GIHON_TIERS[i % GIHON_TIERS.size()]
		specs.append({
			"id": "GihonCit_%02d" % i,
			"people": "xanadu",
			"tier": tier,
			"body": "mpfb_male" if i % 2 == 0 else "mpfb_female",
			"seed": sd,
			"group": "town",
			"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, city_y, 40), 5.0)]},
		})
	c.set("spawn_specs", specs)
	c.set("external_sim_driven", true)
	c.set("spawn_batch_per_frame", 2)
	c.set("far_mesh_dist", 24.0)
	var pr: Node3D = host.get("people_root")
	(pr if pr != null else self).add_child(c)
	crowd = c
	host.set("crowd", c)


func _jump_to(target: float) -> void:
	clock_min = target
	for c_v: Variant in citizens:
		_choose_task(c_v as Dictionary)
		KMover.warp(c_v as Dictionary, "jump")


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	var target: float = day * 1440.0 + hour * 60.0
	var clock_was: float = clock_min
	if target < clock_min - 1.0 or target - clock_min > jump_min:
		_jump_to(target)
	elif target > clock_min:
		step_minutes(target - clock_min)
	var d_min := maxf(0.0, clock_min - clock_was)
	time_moves = d_min > 1e-7
	if time_moves and dt > 1e-4:
		_mps = lerpf(_mps, d_min / dt, 0.1)
	_update_glyptodonts(dt, KBeast.world_s(d_min) if time_moves else 0.0)

	_acc_embody += dt
	var reassign := _acc_embody >= EMBODY_EVERY
	if reassign:
		_acc_embody = 0.0
	if crowd == null:
		return
	var npcs: Array = crowd.get("npcs")
	var vp := Vector2(viewer_pos.x, viewer_pos.z)
	if reassign:
		var cands: Array = []
		var outdoor := 0
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			var cp := citizen_pos(c)
			if not bool(cp["outdoor"]):
				continue
			outdoor += 1
			var d: float = (cp["pos"] as Vector2).distance_to(vp)
			if d < EMBODY_RADIUS:
				cands.append([d, c["id"]])
		metrics["outdoor"] = outdoor
		cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		_slot_to_cit = {}
		for i in range(mini(npcs.size(), cands.size())):
			_slot_to_cit[i] = str((cands[i] as Array)[1])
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
		var gy: float = float(host.call("height_at", pos2.x, pos2.y))
		e["exact_y"] = false
		e["world_pos"] = Vector3(pos2.x, gy, pos2.y)
		e["yaw"] = float(cp2["yaw"])
		e["moving"] = bool(cp2["moving"]) and time_moves
		e["idle_clip"] = "idle"
	crowd.call("step_external_pool", dt, viewer_pos, _slot_to_cit)


# ---------------------------------------------------------------------------------------------------------- Player Trade (`KTrade`, `T1`)
func _market() -> Dictionary:
	if _market_id == "" or not sim_places.has(_market_id):
		var bq := -1.0
		for id: String in place_ids:
			var p: Dictionary = sim_places[id]
			if str(p["kind"]) != "market":
				continue
			var q := 0.0
			for g: String in (p["stock"] as Dictionary):
				q += float((p["stock"] as Dictionary)[g])
			if q > bq:
				bq = q
				_market_id = id
	return sim_places.get(_market_id, {})


func shop_record(_pid: String = "") -> Dictionary:
	var m := _market()
	if m.is_empty() or kmoney == null:
		return {}
	var stk: Dictionary = m["stock"]
	var ln: Dictionary = KTownMoney.shop_lines(stk.keys(), stk, _shop_unit, {"markup": SHOP_MARKUP, "item": _shop_item})
	_shop = KTownMoney.shop_open(kmoney, _shop, {"id": str(m["id"]), "name": "Gihon Lake Gate & Bazaar Market",
		"keeper": "the market's traders", "till": _acct_place(m), "currency": CURRENCY, "stock": stk,
		"prices": ln["prices"], "buys": {}, "room": {}, "items": ln["items"]})
	return _shop


func _shop_unit(g: String) -> float:
	return float(PRICE[g]) if PRICE.has(g) else -1.0


func _shop_item(g: String) -> String:
	return "gh_" + g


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
