extends Node3D
## Erehwon's embodied city simulation (R1): double-entry goods + qud ledger, street nav,
## rigged Xanadu citizens (`KratorSimCrowd`, 0 box NPCs), pack-glyptodont Great Caravans
## (`KratorCaravanSpawner`, >= 4.8 m headway), and Lake Erehwon watercraft (`KratorWatercraftSpline`).

signal hero_recruited(ci: int)

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KratorCaravanSpawnerScript := preload("res://krator/caravan_spawner.gd")
const KratorWatercraftSplineScript := preload("res://krator/watercraft_spline.gd")
const KMover := preload("res://krator/kmover.gd")
const EsperClimate := preload("res://esper/es_climate.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const ErGoods := preload("res://erewhon/er_goods.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")

## the one town pace (RECONCILE step 2, 2026-12-14; KGamePace), metres a game minute at 1x (it walked 72: 24 m/s at 1x)
static var WALK_M_MIN: float = KGamePace.town_m_per_min()
static var GLYP_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS)   # the pack glyptodonts' caravan
const GLYP_GAP := 6.2               # strict >= 4.8 m sequential headway
const SLICE_MIN := 2.0
const EMBODY_EVERY := 0.45
const EMBODY_RADIUS := 80.0
const NEED_KEYS := ["eat", "drink", "sleep", "social", "rest"]

const GOODS := [
	"water", "grain", "fish", "fruit", "salt", "tea", "cacao",
	"saffron", "silk", "brocade", "pottery", "tools", "mats", "honey",
]
const FOOD := ["grain", "fish", "fruit"]
const MEAL := 0.35
const PRICE := {
	"water": 0.0, "grain": 0.45, "fish": 0.65, "fruit": 0.55, "salt": 0.50,
	"tea": 3.2, "cacao": 2.8, "saffron": 12.0, "silk": 8.5, "brocade": 14.0,
	"pottery": 1.1, "tools": 4.2, "mats": 0.9, "honey": 2.4,
}

const XANADU_TIERS := [
	"town", "guild", "rich", "magnate", "priest", "pleasure",
	"vizier", "askari", "icewarden", "lake_boatman", "house_two_horns",
]

const ROLE := {
	"xa_harbour_quay": {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 22], "posts": 6, "outdoor": true, "shop": ["fish", "salt", "mats", "pottery"]},
	"xa_quay": {"kind": "harbour", "acts": ["WORK", "SOCIALIZE"], "hours": [5, 21], "posts": 4, "outdoor": true, "shop": ["fish"]},
	"xa_ghat": {"kind": "well", "acts": ["DRINK", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 2, "outdoor": true, "source": "water"},
	"xa_boatshed": {"kind": "works", "acts": ["WORK"], "hours": [6, 19], "posts": 3},
	"xa_fish_racks": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "posts": 3, "outdoor": true, "shop": ["fish"], "recipe": {"in": {"salt": 0.1}, "out": {"fish": 1.8}, "per_hour": 14.0}},
	"xa_net_loft": {"kind": "works", "acts": ["WORK"], "hours": [6, 18], "posts": 2},
	"xa_beast_stable": {"kind": "works", "acts": ["WORK"], "hours": [5, 20], "posts": 3},   # the caravan stable: grooms, no sleepers
	"xa_shops": {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [7, 21], "posts": 3, "shop": ["grain", "fruit", "fish", "tea", "pottery", "mats"]},
	"xa_shop_turk_a": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 3, "shop": ["silk", "brocade", "saffron", "cacao"]},
	"xa_shop_turk_b": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 3, "shop": ["grain", "salt", "honey", "tools"]},
	"xa_teahouse": {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [8, 24], "posts": 4, "shop": ["tea", "cacao", "fruit"]},
	"xa_guild_spicer": {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [7, 20], "posts": 4, "shop": ["saffron", "tea", "cacao", "salt"]},
	"xa_granary": {"kind": "store", "acts": ["WORK"], "hours": [6, 18], "posts": 2, "store": true, "recipe": {"in": {}, "out": {"grain": 2.0}, "per_hour": 12.0}},
	"xa_smithy": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 4, "shop": ["tools"], "recipe": {"in": {}, "out": {"tools": 0.4}, "per_hour": 2.0}},
	"xa_dye_works": {"kind": "works", "acts": ["WORK"], "hours": [6, 18], "posts": 4},
	"xa_loom_house": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 4, "shop": ["brocade"], "recipe": {"in": {"silk": 0.8}, "out": {"brocade": 0.7}, "per_hour": 2.0}},
	"xa_reeling_house": {"kind": "works", "acts": ["WORK"], "hours": [6, 18], "posts": 4, "recipe": {"in": {}, "out": {"silk": 0.9}, "per_hour": 2.0}},
	"xa_tea_factory": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 4, "shop": ["tea"], "recipe": {"in": {}, "out": {"tea": 1.4}, "per_hour": 3.0}},
	"xa_saffron_house": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 3, "shop": ["saffron"], "recipe": {"in": {}, "out": {"saffron": 0.15}, "per_hour": 1.0}},
	"xa_fermentary": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 4, "shop": ["cacao"], "recipe": {"in": {}, "out": {"cacao": 1.6}, "per_hour": 3.0}},
	"xa_caravanserai": {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6, "store": true, "shop": ["grain", "tea", "salt"]},
	"xa_serai": {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK"], "hours": [0, 24], "posts": 4, "store": true, "shop": ["grain", "fruit"]},
	"xa_grand_bath": {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 3},
	"xa_bath": {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 2},
	"xa_grand_temple": {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 4},
	"xa_garden": {"kind": "shade", "acts": ["SOCIALIZE", "RELAX"], "hours": [0, 24], "posts": 2, "outdoor": true, "recipe": {"in": {"water": 0.5}, "out": {"fruit": 1.8, "honey": 0.2}, "per_hour": 8.0}},
	"xa_parterre": {"kind": "shade", "acts": ["SOCIALIZE", "RELAX"], "hours": [0, 24], "posts": 1, "outdoor": true},
	"xa_cit_palace": {"kind": "palace", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 22], "posts": 6},
	"xa_cit_treasurer": {"kind": "store", "acts": ["WORK"], "hours": [7, 19], "posts": 4, "store": true},
	"xa_cit_barracks": {"kind": "guard", "acts": ["WORK", "SLEEP"], "hours": [0, 24], "posts": 6},
	"xa_pleasure_dome": {"kind": "palace", "acts": ["SOCIALIZE", "RELAX", "EAT", "WORK"], "hours": [9, 24], "posts": 5},
	"xa_pleasure_dome_bay": {"kind": "palace", "acts": ["SOCIALIZE", "RELAX", "EAT", "WORK"], "hours": [8, 23], "posts": 4},
}

var laid: Dictionary = {}
var gmeta: Dictionary = {}
var ground: RefCounted = null
var town: RefCounted = null
var crowd: Node3D = null
var water_root: Node3D = null

var places := {}
var place_ids: Array = []
var nav_pts := PackedVector2Array()
var nav_adj: Array = []
var _route_cache := {}
var citizens: Array = []
var households: Array = []
var caravans: Array = []
var watercraft_splines: Array = []
var band := {}
var raid := {}

var _caravan_spawner: Node3D = null
var _glyp_rigs: Array = []      # [[cv_idx, beast_idx, rig_dict], ...]
var _glyp_route := PackedVector3Array()

var ledger := {}
var money := {"treasury": 0.0, "opening": 0.0, "imported": 0.0, "exported": 0.0, "stolen": 0.0}
var metrics := {
	"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0,
	"purchases": 0, "work_hours": 0.0, "produced": 0.0, "caravan_arrivals": 0,
	"caravan_trades": 0, "caravan_departures": 0, "sleepers": 0, "rigged": 0,
	"outdoor": 0, "embodied_hidden": 0, "box_npcs_vis": 0, "min_glyptodont_sep": 99.0,
	"watercraft_count": 0,
}

var clock_min := 0.0
var climate: RefCounted = null
var _felt := {}
var _acc_embody := 0.0
var _slot_to_cit := {}
var _pool_groups := {}
var _last_hour_bucket := -1
var _last_day_bucket := -1
var seed := 20261202
var time_moves := true


func _h(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0xFFFFFF)


func setup_simulation(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D, p_water_root: Node3D = null) -> void:
	town = p_town
	ground = p_ground
	laid = town.get("laid")
	gmeta = ground.get("meta")
	crowd = p_crowd
	water_root = p_water_root

	climate = EsperClimate.new()
	var gpx: Array = gmeta.get("px", [841.0, 1507.9])
	metrics["climate_loaded"] = climate.load_region(float(gpx[0]), float(gpx[1]))

	var t := Time.get_ticks_msec()
	_build_nav()
	metrics["ms_nav"] = Time.get_ticks_msec() - t

	t = Time.get_ticks_msec()
	_register_places()
	_populate()
	_seed_stocks()
	_open_money()
	reset_ledger()
	metrics["ms_people"] = Time.get_ticks_msec() - t

	clock_min = day * 1440.0 + hour * 60.0
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)

	for c_v: Variant in citizens:
		_choose_task(c_v as Dictionary)

	_setup_caravans()
	_spawn_due_caravans(true)
	_setup_watercraft()
	_configure_pool()
	metrics["population"] = citizens.size()


# ---------------------------------------------------------------------------------------------------------- Navigation
func _nav_add(p: Vector2) -> int:
	for i in range(nav_pts.size()):
		if nav_pts[i].distance_squared_to(p) < 9.0:
			return i
	nav_pts.append(p)
	nav_adj.append([])
	return nav_pts.size() - 1


func _nav_link(a: int, b: int) -> void:
	if a == b:
		return
	var d: float = nav_pts[a].distance_to(nav_pts[b])
	for e_v: Variant in (nav_adj[a] as Array):
		if int((e_v as Array)[0]) == b:
			return
	(nav_adj[a] as Array).append([b, d])
	(nav_adj[b] as Array).append([a, d])


func _build_nav() -> void:
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var pts: Array = w["pts"]
		var ids: Array = []
		for i in range(pts.size() - 1):
			var a := Vector2(float((pts[i] as Array)[0]), float((pts[i] as Array)[1]))
			var b := Vector2(float((pts[i + 1] as Array)[0]), float((pts[i + 1] as Array)[1]))
			var n := maxi(1, int(ceil(a.distance_to(b) / 14.0)))
			for k in range(n):
				ids.append(_nav_add(a.lerp(b, float(k) / n)))
		ids.append(_nav_add(Vector2(float((pts[-1] as Array)[0]), float((pts[-1] as Array)[1]))))
		for i in range(ids.size() - 1):
			_nav_link(int(ids[i]), int(ids[i + 1]))

	# Connect mainland street endpoints/components robustly so zero mainland routes fail
	for i in range(nav_pts.size()):
		if nav_pts[i].y < -300.0:
			continue   # islet stays its own dry component
		for j in range(i + 1, nav_pts.size()):
			if nav_pts[j].y < -300.0:
				continue
			if nav_pts[i].distance_to(nav_pts[j]) < 56.0:
				_nav_link(i, j)


func nearest_nav(p: Vector2) -> int:
	var best := -1
	var bd := 1e18
	var is_isle := p.y < -300.0
	for i in range(nav_pts.size()):
		if (nav_pts[i].y < -300.0) != is_isle:
			continue
		var d: float = nav_pts[i].distance_squared_to(p)
		if d < bd:
			bd = d
			best = i
	return best


func find_route(from: Vector2, to: Vector2) -> Array:
	if from.distance_to(to) < 28.0:
		return [from, to]
	var s := nearest_nav(from)
	var t := nearest_nav(to)
	if s < 0 or t < 0:
		metrics["route_failures"] += 1
		return [from, to]
	if s == t:
		return [from, nav_pts[s], to]
	var ck := (s << 14) ^ t
	if _route_cache.has(ck):
		var cached: Array = _route_cache[ck]
		var out_c := [from]
		out_c.append_array(cached)
		out_c.append(to)
		return out_c

	# Dijkstra
	var n := nav_pts.size()
	var dist := PackedFloat32Array()
	var prev := PackedInt32Array()
	var vis := PackedByteArray()
	dist.resize(n)
	prev.resize(n)
	vis.resize(n)
	for i in range(n):
		dist[i] = 1e12
		prev[i] = -1
	dist[s] = 0.0
	var open := [s]
	while not open.is_empty():
		var bi := 0
		var bd := dist[int(open[0])]
		for k in range(1, open.size()):
			if dist[int(open[k])] < bd:
				bd = dist[int(open[k])]
				bi = k
		var u := int(open[bi])
		open.remove_at(bi)
		if u == t:
			break
		if vis[u] != 0:
			continue
		vis[u] = 1
		for e_v: Variant in (nav_adj[u] as Array):
			var v := int((e_v as Array)[0])
			var nd := dist[u] + float((e_v as Array)[1])
			if nd < dist[v]:
				dist[v] = nd
				prev[v] = u
				open.append(v)

	if prev[t] < 0 and s != t:
		metrics["route_failures"] += 1
		return [from, to]
	var mid: Array = []
	var cur := t
	while cur >= 0:
		mid.push_front(nav_pts[cur])
		cur = prev[cur]
	_route_cache[ck] = mid
	var out := [from]
	out.append_array(mid)
	out.append(to)
	return out


# ---------------------------------------------------------------------------------------------------------- Places & People
func _lot_local(L: Dictionary, u: float, v: float) -> Vector2:
	var ry := float(L.get("ry", 0.0))
	var c := cos(ry)
	var s := sin(ry)
	return Vector2(float(L["x"]) + u * c + v * s, float(L["z"]) - u * s + v * c)


func _register_places() -> void:
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var key := str(L["key"])
		var r: Dictionary = ROLE.get(key, {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0})
		var door := _lot_local(L, 0.0, float(L.get("d", 10.0)) * 0.5 + 1.8)
		var cen := Vector2(float(L["x"]), float(L["z"]))
		var ppl_cap := maxi(2, int(L.get("people", 4)))
		var beds: Array = []
		# the drawn beds of the furnishing plan (XaFurnish, the records er_interiors lays), a place a sleeper; the grid
		# only for a lot with none drawn
		var fbeds: Array = XaFurnish.plan_lot(L)["beds"]
		if not fbeds.is_empty():
			# one sleeper a point: the plan can give a point twice (a shared room's beds laid over the room's own), and
			# two sleepers were put on it (C8)
			var seen_b := {}
			for bp: Vector2 in fbeds:
				var kb := Vector2i(roundi(bp.x * 20.0), roundi(bp.y * 20.0))
				if not seen_b.has(kb):
					seen_b[kb] = true
					beds.append(bp)
			metrics["bed_points_twice"] = int(metrics.get("bed_points_twice", 0)) + fbeds.size() - beds.size()
		else:
			for bi in range(ppl_cap):
				beds.append(_lot_local(L, (float(bi % 3) - 1.0) * 1.8, (float(bi / 3) - 0.5) * 1.6))
		var spots: Array = []
		for si in range(6):
			spots.append(_lot_local(L, (float(si) - 2.5) * 1.6, float(L.get("d", 10.0)) * 0.5 + 2.4))
		var id := str(L["id"])
		places[id] = {
			"id": id, "key": key, "kind": str(r["kind"]), "acts": r["acts"], "hours": r["hours"],
			"posts": int(r.get("posts", 0)), "outdoor": bool(r.get("outdoor", false)),
			"shop": r.get("shop", []), "recipe": r.get("recipe", {}), "store": bool(r.get("store", false)),
			"door": door, "centre": cen, "beds": beds, "spots": spots, "taken": {},
			"residents": [], "workers": [], "stock": {}, "cash": 40.0, "lot": L,
			"is_isle": cen.y < -300.0,
		}
		place_ids.append(id)

	# Add open Market Square & Great Caravan Halt gathering places
	places["er.square"] = {
		"id": "er.square", "key": "er.square", "kind": "square", "acts": ["SOCIALIZE", "PLAY", "DRINK"],
		"hours": [0, 24], "posts": 0, "outdoor": true, "shop": [], "recipe": {}, "store": false,
		"door": Vector2(0.0, 42.0), "centre": Vector2(0.0, 42.0), "beds": [],
		"spots": [Vector2(-10, 38), Vector2(10, 38), Vector2(-12, 48), Vector2(12, 48), Vector2(0, 52), Vector2(0, 34)],
		"taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 0.0, "is_isle": false,
	}
	place_ids.append("er.square")
	places["er.halt"] = {
		"id": "er.halt", "key": "er.halt", "kind": "halt", "acts": ["WORK", "SOCIALIZE"],
		"hours": [0, 24], "posts": 4, "outdoor": true, "shop": [], "recipe": {}, "store": false,
		"door": Vector2(-320.0, 145.0), "centre": Vector2(-320.0, 145.0), "beds": [],
		"spots": [Vector2(-325, 142), Vector2(-315, 148), Vector2(-322, 152), Vector2(-312, 140)],
		"taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 0.0, "is_isle": false,
	}
	place_ids.append("er.halt")
	_lay_containers()


## each place that keeps goods holds them in drawn containers (er_goods.gd: its room's chests, bins and barrels and the
## store pieces laid along its free walls; the quay's and the racks' on their lots): its room is what they hold (I4)
func _lay_containers() -> void:
	var n_laid := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not p.has("lot"):
			p["containers"] = []
			p["cap_kg"] = 0.0
			p["cap_m3"] = 0.0
			continue
		var recs: Array = ErGoods.containers(p["lot"], str(p["kind"]) if _keeps(p) else "", bool(p["outdoor"]), ground)
		var kg := 0.0
		var m3 := 0.0
		for r_v: Variant in recs:
			kg += float((r_v as Dictionary)["kg"])
			m3 += float((r_v as Dictionary)["m3"])
			if bool((r_v as Dictionary)["laid"]):
				n_laid += 1
		p["containers"] = recs
		p["cap_kg"] = kg
		p["cap_m3"] = m3
	metrics["store_pieces_laid"] = n_laid


## a place that keeps goods: a shop, a store, a works
func _keeps(p: Dictionary) -> bool:
	return bool(p.get("store", false)) or not (p.get("shop", []) as Array).is_empty() or not (p.get("recipe", {}) as Dictionary).is_empty()


## the room a place's containers have left for a good (kg)
func room_for(p: Dictionary, g: String) -> float:
	return KTownStore.room_for(p, g, ErGoods.KG_M3)


## what a place holds now, kg and m3
func held(pid: String) -> Vector2:
	return KTownStore.held(places[pid], ErGoods.KG_M3)


## kg of a good into a place's containers -> what fitted (the rest is the caller's, never written)
func _put(p: Dictionary, g: String, kg: float) -> float:
	var got: float = KTownStore.put(p, g, kg, ErGoods.KG_M3)
	if got < kg - 1e-6:
		metrics["over_room"] = float(metrics.get("over_room", 0.0)) + kg - got
	return got


func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if k.begins_with("xa_cit_palace") or k.begins_with("xa_cit_chancellor"):
		return "sultan_court" if i % 2 == 0 else "vizier"
	if k.begins_with("xa_cit_treasurer"):
		return "mint_assessor"
	if k.begins_with("xa_cit_barracks") or k.begins_with("xa_slate"):
		return "askari"
	if k.begins_with("xa_pleasure"):
		return "pleasure"
	if k.begins_with("xa_ice"):
		return "icewarden"
	if k.begins_with("xa_temple") or k.begins_with("xa_grand_temple"):
		return "priest"
	if k.begins_with("xa_quay") or k.begins_with("xa_harbour") or k.begins_with("xa_boatshed") or k.begins_with("xa_net"):
		return "lake_boatman"
	if k.begins_with("xa_rich") or k.begins_with("xa_andean_rich"):
		return "rich" if i % 3 != 0 else "magnate"
	if k.begins_with("xa_shops") or k.begins_with("xa_shop") or k.begins_with("xa_guild"):
		return "guild"
	if k.begins_with("xa_caravanserai") or k.begins_with("xa_serai"):
		return "house_two_horns"
	return "town"


func _populate() -> void:
	var mainland_works: Array = []
	var isle_works: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var posts := int(p["posts"])
		for _k in range(posts):
			if bool(p.get("is_isle", false)):
				isle_works.append(id)
			else:
				mainland_works.append(id)

	# a house holds as many as its drawn beds: the lot's census ran past them in some houses, and the rest shared a bed
	# (beds[k % beds.size()], C8 85). Those over are lodged in houses of the same shore with beds to spare
	var lot_n := {}
	var over := {false: 0, true: 0}
	for id: String in place_ids:
		var p0: Dictionary = places[id]
		if not p0.has("lot") or (p0["beds"] as Array).is_empty() or int((p0["lot"] as Dictionary).get("people", 0)) <= 0:
			continue
		var n0 := int((p0["lot"] as Dictionary).get("people", 0))
		var nb := (p0["beds"] as Array).size()
		lot_n[id] = mini(n0, nb)
		over[bool(p0.get("is_isle", false))] = int(over[bool(p0.get("is_isle", false))]) + maxi(0, n0 - nb)
	for id: String in lot_n:
		var p1: Dictionary = places[id]
		var side: bool = bool(p1.get("is_isle", false))
		var spare: int = (p1["beds"] as Array).size() - int(lot_n[id])
		var take := mini(spare, int(over[side]))
		if take > 0:
			lot_n[id] = int(lot_n[id]) + take
			over[side] = int(over[side]) - take
			metrics["lodgers"] = int(metrics.get("lodgers", 0)) + take
	metrics["unhoused"] = int(over[false]) + int(over[true])

	var iwi := 0
	var isle_free: Array = isle_works.duplicate()
	var ci := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not p.has("lot"):
			continue
		var L: Dictionary = p["lot"]
		var n := int(lot_n.get(id, 0))
		if n <= 0 or (p["beds"] as Array).is_empty():
			continue
		var is_isle := bool(p.get("is_isle", false))
		var hh := {
			"id": "hh.%d" % households.size(),
			"home": id,
			"members": [],
			"pantry": {"grain": 10.0, "fish": 6.0, "fruit": 6.0, "water": 20.0},
			"purse": 45.0 + 40.0 * _h(ci, 7),
			"surname": ["Qorban", "Salim", "Vardhaman", "Tashkent", "Miras", "Kiran", "Oidong", "Shamsi"][households.size() % 8],
		}
		households.append(hh)
		var beds: Array = p["beds"]
		for k in range(n):
			var age := "child" if k >= 2 and _h(ci, 1) < 0.35 else ("elder" if k >= 2 and _h(ci, 2) < 0.15 else "adult")
			var tier := _tier_for_place(p, ci)
			var w := ""             # (dealt below, once everyone is housed)
			var c := {
				"id": "er.cit.%d" % ci,
				"home": id,
				"hh": hh["id"],
				"bed": beds[k % beds.size()],
				"age": age,
				"people": "xanadu",
				"tier": tier,
				"body": "mpfb_male" if _h(ci, 9) < 0.52 else "mpfb_female",
				"role": tier,
				"group": "town",
				"work": w,
				"shift": "early" if _h(ci, 5) < 0.6 else "late",
				"needs": {"eat": 0.75, "drink": 0.75, "sleep": 0.65, "social": 0.65, "rest": 0.75},
				"act": "IDLE",
				"place": id,
				"spot": p["door"],
				"pos": p["door"],
				"path": [],
				"t0": 0.0,
				"t1": 0.0,
				"task_end": 0.0,
				"name": "%s %s" % [["Ayan", "Zara", "Sorab", "Meera", "Khosrow", "Laleh", "Darius", "Nadia"][ci % 8], hh["surname"]],
				"seed": ci,
				"heat": 0.0,
				"exposure": "home",
				"is_isle": is_isle,
			}
			citizens.append(c)
			(hh["members"] as Array).append(c["id"])
			ci += 1
	# the posts, dealt shortest walk first over the whole town (RECONCILE step 2: at the one pace a walk across the city
	# takes hours; posts were dealt in list order, which sent some a kilometre to work)
	_deal_posts(false, mainland_works)
	_deal_posts(true, isle_free)
	# (on the isle, more hands than posts: the rest share them, as before)
	for c_r: Dictionary in citizens:
		if bool(c_r["is_isle"]) and str(c_r["age"]) == "adult" and str(c_r["work"]) == "" and not isle_works.is_empty():
			c_r["work"] = isle_works[iwi % isle_works.size()]
			iwi += 1
	metrics["households"] = households.size()


## deal `posts` (one entry a post) to the adults of the isle or the mainland with none yet: every (adult, post) pair by
## its distance from home, shortest first, each adult and each post once; the posts left stay in `posts`
func _deal_posts(isle: bool, posts: Array) -> void:
	var who: Array = []
	for c_v: Dictionary in citizens:
		if bool(c_v["is_isle"]) == isle and str(c_v["age"]) == "adult" and str(c_v["work"]) == "":
			who.append(c_v)
	var pairs: Array = []
	for i in range(who.size()):
		var hd: Vector2 = (places[str((who[i] as Dictionary)["home"])] as Dictionary)["door"]
		for j in range(posts.size()):
			pairs.append([hd.distance_squared_to((places[posts[j]] as Dictionary)["door"] as Vector2), i, j])
	pairs.sort_custom(func(a: Array, b: Array) -> bool:
		if float(a[0]) != float(b[0]):
			return float(a[0]) < float(b[0])
		if int(a[1]) != int(b[1]):
			return int(a[1]) < int(b[1])
		return int(a[2]) < int(b[2]))
	var used_w := {}
	var used_p := {}
	for pr: Array in pairs:
		var i2: int = int(pr[1])
		var j2: int = int(pr[2])
		if used_w.has(i2) or used_p.has(j2):
			continue
		used_w[i2] = true
		used_p[j2] = true
		(who[i2] as Dictionary)["work"] = posts[j2]
	var left: Array = []
	for j3 in range(posts.size()):
		if not used_p.has(j3):
			left.append(posts[j3])
	posts.clear()
	posts.append_array(left)


# ---------------------------------------------------------------------------------------------------------- Economy & Ledger
const STORE_SEED := {"grain": 900.0, "tea": 260.0, "cacao": 220.0, "salt": 300.0, "silk": 140.0, "saffron": 35.0, "pottery": 220.0}


## the opening stocks, into the containers (what does not fit is not there): a works' inputs first, then a store's, then
## a shop's wares (an even share of what room is left, at most 160 kg each)
func _seed_stocks() -> void:
	money["treasury"] = 2400.0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not (p.get("recipe", {}) as Dictionary).is_empty():
			var rec: Dictionary = p["recipe"]
			for gi: String in (rec.get("in", {}) as Dictionary).keys():
				KTownStore.put(p, gi, 120.0, ErGoods.KG_M3)
		if bool(p.get("store", false)):
			for gs: String in STORE_SEED:
				KTownStore.put(p, gs, float(STORE_SEED[gs]), ErGoods.KG_M3)
		var shop: Array = p.get("shop", [])
		for g: String in shop:
			KTownStore.put(p, g, minf(160.0, room_for(p, g) / float(shop.size())), ErGoods.KG_M3)


func _sum_goods() -> Dictionary:
	var tot := {}
	for g: String in GOODS:
		tot[g] = 0.0
	for id: String in place_ids:
		var st: Dictionary = places[id]["stock"]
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


# ---------------------------------------------------------------------------------------------------------- money
## KMoney accounts (krator/items/kmoney.gd, M1): the treasury, a till for every place, a household's purse, a train's
## road account while it is here, the player's purse. Every payment is `_pay`, and the old fields (money["treasury"],
## a place's cash, a purse) mirror the balances it moves, read by the panels as before (RECONCILE step 2)
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
var player_inv: RefCounted = null
const CURRENCY := "talent"
const TREASURY := "treasury:erewhon"
const PLAYER_PURSE := 60.0
var kmoney: RefCounted = null


func _acct_hh(hh: Dictionary) -> String:
	return "hh:" + str(hh["id"])


func _acct_place(p: Dictionary) -> String:
	return "till:" + str(p["id"])


func _acct_cv(cv: Dictionary) -> String:
	return "cv:" + str(cv["id"])


## the accounts opened with what each holds now (minted: the opening balances), and the books opened
func _open_money() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "Izani Talent", "talent": 1.0}})
	kmoney.call("account", {"id": TREASURY, "owner": "erewhon:council", "kind": "treasury", "currency": CURRENCY, "settlement": "erewhon",
		"name": "the treasury of Erewhon"})
	kmoney.call("mint", TREASURY, int(round(float(money["treasury"]) * KMoney.MINOR)), "opening")
	for id: String in place_ids:
		var p: Dictionary = places[id]
		kmoney.call("account", {"id": _acct_place(p), "owner": id, "owned_by": TREASURY, "kind": "workplace", "currency": CURRENCY,
			"settlement": "erewhon", "name": id})
		kmoney.call("mint", _acct_place(p), int(round(float(p["cash"]) * KMoney.MINOR)), "opening")
	for hh: Dictionary in households:
		kmoney.call("account", {"id": _acct_hh(hh), "owner": str(hh["id"]), "kind": "household", "currency": CURRENCY,
			"settlement": "erewhon", "name": "the house of %s" % str(hh["surname"])})
		kmoney.call("mint", _acct_hh(hh), int(round(float(hh["purse"]) * KMoney.MINOR)), "opening")
	kmoney.call("account", {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"})
	kmoney.call("mint", "player", int(round(PLAYER_PURSE * KMoney.MINOR)), "opening")
	for id2: String in kmoney.get("order"):
		_mirror(id2)
	kmoney.call("open_books")
	var specs := {}
	for g: String in PRICE:
		specs["er_" + g] = {"label": g.replace("_", " ").capitalize(), "unit_kg": 1.0, "food": FOOD.has(g), "stack": 50}
	KItems.register_goods(specs)


## pay as much of `amount` as `from` holds -> what was paid; both mirrors set from the balances
func _pay(from: String, to: String, amount: float, why: String) -> float:
	var n := int(floor(amount * float(KMoney.MINOR) + 1e-6))
	if kmoney == null or n <= 0 or from == to:
		return 0.0
	var k: int = int(kmoney.call("pay", from, to, n, why))
	_mirror(from)
	_mirror(to)
	return float(k) / float(KMoney.MINOR)


## an account's balance written into the field the sim reads for it
func _mirror(id: String) -> void:
	var v: float = float(kmoney.call("balance", id)) / float(KMoney.MINOR)
	if id == TREASURY:
		money["treasury"] = v
	elif id.begins_with("till:"):
		var p: Dictionary = places.get(id.substr(5), {})
		if not p.is_empty():
			p["cash"] = v
	elif id.begins_with("hh:"):
		for hh: Dictionary in households:
			if str(hh["id"]) == id.substr(3):
				hh["purse"] = v
				return
	elif id.begins_with("cv:"):
		for cv: Dictionary in caravans:
			if str(cv["id"]) == id.substr(3):
				cv["purse"] = v
				return


## M1's mirror check: each field the sim reads equal to its account's balance (a write past `_pay` shows here)
func money_mirror_off() -> Array:
	var out: Array = []
	if kmoney == null:
		return out
	var pairs: Array = [[TREASURY, float(money["treasury"])]]
	for id: String in place_ids:
		pairs.append([_acct_place(places[id]), float((places[id] as Dictionary)["cash"])])
	for hh: Dictionary in households:
		pairs.append([_acct_hh(hh), float(hh["purse"])])
	for pr: Array in pairs:
		var b: float = float(kmoney.call("balance", str(pr[0]))) / float(KMoney.MINOR)
		if absf(b - float(pr[1])) > 0.005:
			out.append("%s holds %.2f, its field %.2f" % [pr[0], b, float(pr[1])])
	return out


func _sum_money() -> float:
	var m: float = float(money["treasury"])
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
	var cur := _sum_goods()
	ledger = {}
	for g: String in GOODS:
		ledger[g] = {"opening": float(cur.get(g, 0.0)), "made": 0.0, "imported": 0.0, "exported": 0.0, "consumed": 0.0, "spoiled": 0.0, "stolen": 0.0}
	money["opening"] = _sum_money()
	money["imported"] = 0.0
	money["exported"] = 0.0
	money["stolen"] = 0.0


func _book(col: String, g: String, q: float) -> void:
	if q <= 0.0 or not ledger.has(g):
		return
	(ledger[g] as Dictionary)[col] = float((ledger[g] as Dictionary)[col]) + q


func get_ledger_report() -> Dictionary:
	var cur := _sum_goods()
	var rows := {}
	var max_err := 0.0
	for g: String in GOODS:
		var row: Dictionary = ledger[g]
		var exp_c: float = float(row["opening"]) + float(row["made"]) + float(row["imported"]) - float(row["exported"]) - float(row["consumed"]) - float(row["spoiled"]) - float(row["stolen"])
		var act_c: float = float(cur.get(g, 0.0))
		var err := absf(exp_c - act_c)
		max_err = maxf(max_err, err)
		rows[g] = {"opening": row["opening"], "made": row["made"], "imported": row["imported"], "exported": row["exported"], "consumed": row["consumed"], "closing": act_c, "error": err}
	var exp_m: float = float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"])
	var act_m := _sum_money()
	var m_err := absf(exp_m - act_m)
	max_err = maxf(max_err, m_err)
	rows["qud"] = {"opening": money["opening"], "imported": money["imported"], "exported": money["exported"], "closing": act_m, "error": m_err}
	return {"ok": max_err <= 0.05, "max_err": max_err, "rows": rows}


# ---------------------------------------------------------------------------------------------------------- Daily Loop
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


func _hh(c: Dictionary) -> Dictionary:
	for hh_v: Variant in households:
		if str((hh_v as Dictionary)["id"]) == str(c["hh"]):
			return hh_v as Dictionary
	return households[0] as Dictionary


func _store_for(g: String) -> Dictionary:
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p.get("store", false)) and float((p["stock"] as Dictionary).get(g, 0.0)) > 0.0:
			return p
	for id: String in place_ids:
		var p2: Dictionary = places[id]
		if (p2.get("shop", []) as Array).has(g):
			return p2
	return {}


## the mainland store or shop nearest where `c` stands with at least a meal of any food in stock
func _food_near(c: Dictionary) -> Dictionary:
	var at: Vector2 = c["spot"] as Vector2
	var best: Dictionary = {}
	var bd := INF
	for id: String in place_ids:
		var p: Dictionary = places[id]
		# (on its own side of the water: the isle's folk buy on the isle, the mainland's on the mainland)
		if bool(p.get("is_isle", false)) != bool(c.get("is_isle", false)) or not (bool(p.get("store", false)) or not (p.get("shop", []) as Array).is_empty()):
			continue
		var st: Dictionary = p["stock"]
		var has := false
		for g: String in FOOD:
			if float(st.get(g, 0.0)) >= MEAL:
				has = true
				break
		if not has:
			continue
		var d: float = at.distance_to(p["door"] as Vector2)
		if d < bd:
			bd = d
			best = p
	return best if not best.is_empty() else _store_for("grain")


func _choose_task(c: Dictionary) -> void:
	var n: Dictionary = c["needs"]
	var h := _hour_of(clock_min)
	var dest := str(c["home"])
	var act := "RELAX"
	var dur := 40.0
	if h >= 22.0 or h < 5.5 or float(n["sleep"]) < 0.25:
		dest = str(c["home"])
		act = "SLEEP"
		dur = 75.0
	elif float(n["eat"]) < 0.45:
		var pt: Dictionary = _hh(c)["pantry"]
		var bag0: Dictionary = c.get("bag", {})
		var has_food := false
		for g: String in FOOD:
			if float(pt.get(g, 0.0)) >= MEAL or float(bag0.get(g, 0.0)) >= MEAL:
				has_food = true
				break
		if has_food:
			dest = str(c["home"])
			act = "EAT"
			dur = 18.0
		elif _food_coming(c):
			# one of the house is at the market or bringing it home: the rest wait for it at home, not all walk there
			dest = str(c["home"])
			act = "RELAX"
			dur = 30.0
		elif not bool(c.get("is_isle", false)) or bool(_food_near(c).get("is_isle", false)):
			# the nearest store or shop with a meal's food in stock (RECONCILE step 2: it was the first store in the
			# list, a 90-minute walk for half the town)
			var st := _food_near(c)
			dest = str(st.get("id", c["home"]))
			act = "BUY"
			dur = 16.0
	elif float(n["drink"]) < 0.45:
		dest = str(c["home"])
		act = "DRINK"
		dur = 10.0
	elif str(c["age"]) == "adult" and str(c["work"]) != "" and h >= 6.5 and h < 18.5:
		dest = str(c["work"])
		act = "WORK"
		dur = 60.0
	elif not bool(c.get("is_isle", false)) and float(n["social"]) < 0.55 and _social_pick(c, h) != "":
		# company at the nearest open place that keeps it, within SOCIAL_WALK_MIN's walk by the streets (RECONCILE step 2:
		# every citizen went to the square, which at the one pace is two hours' walk from the citadel); else at home
		dest = str(c["social_pick"])
		act = "SOCIALIZE"
		dur = 35.0
	else:
		dest = str(c["home"])
		act = "RELAX"
		dur = 35.0

	if not places.has(dest):
		dest = str(c["home"])
	_assign(c, dest, act, dur)


## company is sought no farther than this walk, game minutes (at the one pace about 260 m)
const SOCIAL_WALK_MIN := 60.0


## _nearest_social, kept on the citizen for the task that follows
func _social_pick(c: Dictionary, h: float) -> String:
	c["social_pick"] = _nearest_social(c, h)
	return str(c["social_pick"])


## the open mainland place nearest where `c` stands that keeps company (SOCIALIZE), within SOCIAL_WALK_MIN; "" if none
func _nearest_social(c: Dictionary, h: float) -> String:
	var at: Vector2 = c["spot"] as Vector2
	var best := ""
	var bd := SOCIAL_WALK_MIN * WALK_M_MIN / 1.3
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p.get("is_isle", false)) or not (p["acts"] as Array).has("SOCIALIZE") or str(p["kind"]) == "house":
			continue
		var hr: Array = p["hours"]
		if hr.size() >= 2 and (h < float(hr[0]) or h >= float(hr[1])):
			continue
		var d: float = at.distance_to(p["door"] as Vector2)
		if d < bd:
			bd = d
			best = id
	# the way there by the streets, not the straight line (a wall can make 200 m a 90-minute walk)
	if best != "":
		var rt: Array = find_route(at, places[best]["door"])
		var L := 0.0
		for i in range(rt.size() - 1):
			L += (rt[i] as Vector2).distance_to(rt[i + 1])
		if L > SOCIAL_WALK_MIN * WALK_M_MIN:
			return ""
	return best


func _assign(c: Dictionary, dest: String, act: String, dur: float, at: Variant = null) -> void:
	var p: Dictionary = places[dest]
	var here: Vector2 = (citizen_pos(c)["pos"] as Vector2) if clock_min < float(c.get("t1", 0.0)) else (c["spot"] as Vector2)
	# a walk starts where the body is drawn (KMover may not have brought it to its spot yet), when that is near
	if c.get("mv_at") is Vector3:
		var at0: Vector3 = c["mv_at"]
		if Vector2(at0.x, at0.z).distance_to(here) < 25.0:
			here = Vector2(at0.x, at0.z)
	var spots: Array = p["spots"]
	var target: Vector2 = c["bed"] if (act == "SLEEP" or act == "REST") else (spots[int(c["seed"]) % maxi(1, spots.size())] as Vector2 if not spots.is_empty() else (p["door"] as Vector2))
	if at is Vector2:
		target = at                             # (a spot of its own: a hand bringing a load to the caravan's lead beast)
	var route := find_route(here, p["door"] if not bool(p["outdoor"]) else target)
	if not bool(p["outdoor"]):
		route.append(target)
	var L := 0.0
	for i in range(route.size() - 1):
		L += (route[i] as Vector2).distance_to(route[i + 1])
	c["path"] = route
	c["path_len"] = L
	c["speed"] = WALK_M_MIN
	c["t0"] = clock_min
	c["t1"] = clock_min + L / WALK_M_MIN
	c["task_end"] = float(c["t1"]) + dur
	c["act"] = act
	c["place"] = dest
	c["spot"] = target
	c["pos"] = target


## a shopper's bag: what one carries home from the market
const BAG_KG := 8.0


## enough of `c`'s household are on a BUY or carrying a bag with a meal in it: one shopper for every eight in the house (a
## bag feeds about that many a day; a barracks sends several)
func _food_coming(c: Dictionary) -> bool:
	var hid := str(c["hh"])
	var want: int = maxi(1, ceili(float((_hh(c)["members"] as Array).size()) / 8.0))
	var going := 0
	for o: Dictionary in citizens:
		if str(o["id"]) == str(c["id"]) or str(o["hh"]) != hid:
			continue
		var bag: Dictionary = o.get("bag", {})
		var fed := str(o["act"]) == "BUY"
		for g: String in FOOD:
			if float(bag.get(g, 0.0)) >= MEAL:
				fed = true
		if fed:
			going += 1
	return going >= want


func _bag_kg(c: Dictionary) -> float:
	var kg := 0.0
	var bag: Dictionary = c.get("bag", {})
	for g: String in bag:
		kg += float(bag[g])
	return kg


func _complete(c: Dictionary) -> void:
	var act := str(c["act"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var pt: Dictionary = hh["pantry"]
	# home with a bag: what was bought goes into the pantry (carried from the shop, RECONCILE step 2a)
	var bag: Dictionary = c.get("bag", {})
	if not bag.is_empty() and str(c["place"]) == str(c["home"]):
		for gb: String in bag:
			pt[gb] = float(pt.get(gb, 0.0)) + float(bag[gb])
		c["bag"] = {}
		metrics["bags_home"] = int(metrics.get("bags_home", 0)) + 1
	match act:
		"EAT":
			for g: String in FOOD:
				if float(pt.get(g, 0.0)) >= MEAL:
					pt[g] = float(pt[g]) - MEAL
					_book("consumed", g, MEAL)
					n["eat"] = 1.0
					metrics["meals"] += 1
					break
		"DRINK":
			_book("made", "water", 1.0)
			_book("consumed", "water", 1.0)
			n["drink"] = 1.0
			metrics["drinks"] += 1
		"BUY":
			var p: Dictionary = places[c["place"]]
			var st: Dictionary = p["stock"]
			var bought := false
			for g: String in FOOD:
				var q := minf(minf(4.0, BAG_KG - _bag_kg(c)), float(st.get(g, 0.0)))
				var cost := q * float(PRICE[g])
				if q >= MEAL and float(hh["purse"]) >= cost:
					st[g] = float(st[g]) - q
					var bag2: Dictionary = c.get("bag", {})
					bag2[g] = float(bag2.get(g, 0.0)) + q          # (in the buyer's bag, at most BAG_KG: into the pantry at home)
					c["bag"] = bag2
					_pay(_acct_hh(hh), _acct_place(p), cost, "food")
					metrics["purchases"] += 1
					bought = true
					break
			# the food bought is carried home and eaten there (the next task: still hungry, the pantry full); a trip that
			# bought nothing only puts the hunger off a while, so nobody walks to the shop and back for ever
			if not bought:
				n["eat"] = minf(1.0, float(n["eat"]) + 0.35)
		"HAUL":
			if _haul_done(c):
				return
		"WORK":
			metrics["work_hours"] = float(metrics["work_hours"]) + 0.8
		"SLEEP", "REST", "RELAX":
			n["sleep"] = minf(1.0, float(n["sleep"]) + 0.55)
			n["rest"] = 1.0
		"SOCIALIZE":
			n["social"] = 1.0
	_choose_task(c)


func _produce_hour() -> void:
	# a works makes as much as the hands at work there (arrived) fill its posts: it made round the clock with nobody in
	# it, and its salt and water were used with nobody there (I3, RECONCILE step 2)
	var present := {}
	for c: Dictionary in citizens:
		if str(c["act"]) == "WORK" and clock_min >= float(c["t1"]):
			present[str(c["place"])] = int(present.get(str(c["place"]), 0)) + 1
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var rec: Dictionary = p.get("recipe", {})
		if rec.is_empty():
			continue
		var st: Dictionary = p["stock"]
		var scale := minf(1.0, float(present.get(id, 0)) / maxf(1.0, float(p.get("posts", 1))))
		if scale <= 0.0:
			continue
		for gi: String in (rec.get("in", {}) as Dictionary).keys():
			var need := float((rec["in"] as Dictionary)[gi]) * float(rec.get("per_hour", 1.0))
			if float(st.get(gi, 0.0)) < need:
				scale = minf(scale, float(st.get(gi, 0.0)) / maxf(need, 1e-6))
		# (no more than its containers have room for: a full works stops)
		for go0: String in (rec.get("out", {}) as Dictionary).keys():
			var full_q := float((rec["out"] as Dictionary)[go0]) * float(rec.get("per_hour", 1.0))
			if room_for(p, go0) < 0.5:
				metrics["works_full_hours"] = int(metrics.get("works_full_hours", 0)) + 1
			scale = minf(scale, room_for(p, go0) / maxf(full_q, 1e-6))
		if scale <= 0.01:
			continue
		for gi: String in (rec.get("in", {}) as Dictionary).keys():
			var used := float((rec["in"] as Dictionary)[gi]) * float(rec.get("per_hour", 1.0)) * scale
			st[gi] = float(st.get(gi, 0.0)) - used
			_book("consumed", gi, used)
		for go: String in (rec.get("out", {}) as Dictionary).keys():
			var made := _put(p, go, float((rec["out"] as Dictionary)[go]) * float(rec.get("per_hour", 1.0)) * scale)
			_book("made", go, made)
			metrics["produced"] = float(metrics["produced"]) + made


## the perishables of the places' stocks (not the households' larders) a night (krator/sim/town/ktown_spoil.gd, S1):
## fruit rots, the racks' salted fish and the grain keep well
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const SPOIL := {"fruit": 0.04, "fish": 0.01, "grain": 0.002}


func _end_of_day() -> void:
	var stores: Array = []
	for id_s: String in place_ids:
		stores.append((places[id_s] as Dictionary)["stock"])
	var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
	for g_s: Variant in rot:
		_book("spoiled", str(g_s), float(rot[g_s]))
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if float(p["cash"]) > 40.0:
			_pay(_acct_place(p), TREASURY, float(p["cash"]) - 40.0, "dues")
	var workers: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["work"]) != "" and str(c["age"]) == "adult":
			workers.append(c)
	if workers.is_empty():
		return
	var pay := minf(2.8, maxf(0.0, float(money["treasury"]) - 400.0) / float(workers.size()))
	for c_v: Variant in workers:
		var hh := _hh(c_v as Dictionary)
		_pay(TREASURY, _acct_hh(hh), pay, "wages")


func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm := minf(SLICE_MIN, left)
		clock_min += dtm
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			var n: Dictionary = c["needs"]
			n["eat"] = maxf(0.0, float(n["eat"]) - dtm / 420.0)
			n["drink"] = maxf(0.0, float(n["drink"]) - dtm / 260.0)
			n["sleep"] = maxf(0.0, float(n["sleep"]) - dtm / 1080.0)
			n["social"] = maxf(0.0, float(n["social"]) - dtm / 600.0)
			n["rest"] = maxf(0.0, float(n["rest"]) - dtm / 500.0)
			if clock_min >= float(c["task_end"]):
				_complete(c)
		var hb := int(clock_min / 60.0)
		if hb != _last_hour_bucket:
			_last_hour_bucket = hb
			_produce_hour()
			_spawn_due_caravans(false)
		var db := int(clock_min / 1440.0)
		if db != _last_day_bucket:
			_last_day_bucket = db
			_end_of_day()
		_tick_caravans()
		left -= dtm
	_pose_pass()


# ---------------------------------------------------------------------------------------------------------- Pack-Glyptodont Caravans
func _setup_caravans() -> void:
	var tr: Array = (gmeta.get("tracks", {}) as Dictionary).get("caravan_west", [])
	var pts3 := PackedVector3Array()
	if not tr.is_empty():
		for i in range(tr.size() - 1, -1, -1):
			var px := float((tr[i] as Array)[0])
			var pz := float((tr[i] as Array)[1])
			pts3.append(Vector3(px, ground.height_at(px, pz), pz))
	else:
		pts3.append(Vector3(-900.0, ground.height_at(-900.0, 260.0), 260.0))
		pts3.append(Vector3(-320.0, ground.height_at(-320.0, 145.0), 145.0))
	# Extend inside Caravan Halt court cleanly
	pts3.append(Vector3(-308.0, ground.height_at(-308.0, 145.0), 145.0))
	_glyp_route = pts3

	_caravan_spawner = KratorCaravanSpawnerScript.make()
	_caravan_spawner.name = "GlyptodontCaravans"
	add_child(_caravan_spawner)

	# Build 6 rigged pack-glyptodont rigs (leader with howdah, 5 pack cargo beasts)
	for bi in range(6):
		var tack := ["Slot_Tack_Howdah"] if bi == 0 else ["Slot_Tack_TwoHorns"]
		var rig: Variant = _caravan_spawner.call("spawn_hitched_rig", {"fauna": "pack-glyptodont", "tack": tack, "trailer": "", "trailer_slots": []})
		if rig is Dictionary and not (rig as Dictionary).is_empty():
			_glyp_rigs.append(rig as Dictionary)


func _spawn_due_caravans(_initial: bool) -> void:
	var day := int(clock_min / 1440.0)
	var id := "er.caravan.%d" % day
	for cv_v: Variant in caravans:
		if str((cv_v as Dictionary)["id"]) == id:
			return
	var route2: Array = []
	for p: Vector3 in _glyp_route:
		route2.append(Vector2(p.x, p.z))
	var L := 0.0
	for i in range(route2.size() - 1):
		L += (route2[i] as Vector2).distance_to(route2[i + 1])
	var t_arr := float(day) * 1440.0 + 10.0 * 60.0
	caravans.append({
		"id": id,
		"name": "Great Caravan Pack-Glyptodont Train",
		"glyptodonts": 6,
		"cargo": {"tea": 24.0, "cacao": 22.0, "silk": 14.0, "salt": 40.0},
		"buys": ["saffron", "brocade", "pottery"],
		"purse": 420.0,
		"route": route2,
		"route_len": L,
		"t_start": t_arr - L / GLYP_M_MIN,
		"t_arrive": t_arr,
		"t_leave": t_arr + 6.0 * 60.0,
		"state": "coming",
	})


func _caravan_pose(cv: Dictionary, k_beast: int, t: float) -> Dictionary:
	var L := float(cv["route_len"])
	var route: Array = cv["route"]
	var s: float
	if t < float(cv["t_arrive"]):
		s = (t - float(cv["t_start"])) * GLYP_M_MIN - float(k_beast) * GLYP_GAP
	elif t < float(cv["t_leave"]):
		s = L - float(k_beast) * GLYP_GAP
	else:
		s = L - (t - float(cv["t_leave"])) * GLYP_M_MIN - float(k_beast) * GLYP_GAP
	if s < 0.0 or s > L:
		return {"on": false, "s": s}
	var acc := 0.0
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var sl := a.distance_to(b)
		if acc + sl >= s:
			var p: Vector2 = a.lerp(b, (s - acc) / maxf(sl, 1e-6))
			var d: Vector2 = (b - a).normalized()
			return {"pos": p, "yaw": atan2(d.x, d.y), "moving": t < float(cv["t_arrive"]) or t >= float(cv["t_leave"]), "on": true, "s": s}
		acc += sl
	return {"on": false, "s": s}


func _tick_caravans() -> void:
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "coming" and clock_min >= float(cv["t_arrive"]):
			cv["state"] = "here"
			metrics["caravan_arrivals"] += 1
			for g: String in (cv["cargo"] as Dictionary).keys():
				_book("imported", g, float((cv["cargo"] as Dictionary)[g]))
			money["imported"] = float(money["imported"]) + float(cv["purse"])
			# the train's purse: an account of the road's, opened as it comes in, its coin minted there (money from off
			# the map), burned as it goes
			if kmoney != null and not bool(kmoney.call("has", _acct_cv(cv))):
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
			cv["cargo"] = {}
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
	var store := _store_for("grain")
	if store.is_empty():
		return
	var st: Dictionary = store["stock"]
	for g: String in (cv["cargo"] as Dictionary).keys():
		# (what the store's containers have room for, and the treasury can pay)
		var q := minf(float((cv["cargo"] as Dictionary)[g]), room_for(store, g))
		var pay := minf(q * float(PRICE[g]) * 0.85, float(money["treasury"]))
		q = _put(store, g, pay / maxf(float(PRICE[g]) * 0.85, 0.01))
		(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary)[g]) - q
		_pay(TREASURY, _acct_cv(cv), q * float(PRICE[g]) * 0.85, "caravan goods")
	# what it buys is carried to the halt by the hands at work where it is kept, HAUL_KG a hand, and paid for as it comes
	# aboard (_haul_done). Before, it went from the store into the packs at once, 400-500 m off (RECONCILE step 2a)
	var halt := _caravan_halt(cv)
	for g: String in (cv["buys"] as Array):
		var src := _store_for(g)
		if src.is_empty() or halt == "":
			continue
		var q2 := minf(float((src["stock"] as Dictionary).get(g, 0.0)) * 0.3, float(cv["purse"]) / maxf(float(PRICE[g]) * 1.1, 0.01) * 0.35)
		# (what the packs have room for: their burden less what is aboard and on its way to them)
		q2 = minf(q2, caravan_cap(cv) - caravan_kg(cv) - float(cv.get("coming_kg", 0.0)))
		for c_h: Dictionary in citizens:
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
			cv["coming_kg"] = float(cv.get("coming_kg", 0.0)) + q3
			q2 -= q3
			# to a pack beast of the train as it stands at the halt (the hands spread along it)
			var n_b: int = maxi(1, int(cv.get("glyptodonts", 1)))
			var bp: Dictionary = _caravan_pose(cv, int(metrics.get("caravan_hauls", 0)) % n_b, float(cv["t_arrive"]))
			_assign(c_h, halt, "HAUL", 3.0, bp.get("pos", null))
			metrics["caravan_hauls"] = int(metrics.get("caravan_hauls", 0)) + 1
	metrics["caravan_trades"] += 1


## a hand's load carried to the caravan halt
const HAUL_KG := 30.0
## a pack glyptodont's burden: a beast of about two tonnes carries a fifth of its weight in its panniers; the train's
## lead beast carries the howdah, not packs (CARGO.md: a caravan holds what its beasts carry)
const PACK_KG := 450.0


func caravan_cap(cv: Dictionary) -> float:
	return PACK_KG * float(maxi(0, int(cv.get("glyptodonts", 1)) - 1))


func caravan_kg(cv: Dictionary) -> float:
	var s := 0.0
	for g: String in (cv["cargo"] as Dictionary):
		s += float((cv["cargo"] as Dictionary)[g])
	return s


## the place the caravan halts at: the one whose door is nearest the end of its route
func _caravan_halt(cv: Dictionary) -> String:
	var route: Array = cv["route"]
	if route.is_empty():
		return ""
	var end: Vector2 = route[-1]
	var best := ""
	var bd := INF
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p.get("is_isle", false)):
			continue
		var d: float = end.distance_to(p["door"] as Vector2)
		if d < bd:
			bd = d
			best = id
	return best


## a hand at the halt with a load: aboard if its caravan is still here (paid for at the price agreed), else into the
## halt's stock (the caravan gone, the town keeps it)
## -> true when the hand was sent back with its load (the caller leaves its task as set)
func _haul_done(c: Dictionary) -> bool:
	var load: Dictionary = c.get("load", {})
	if load.is_empty():
		return false
	# a load carried back to its store (the caravan had gone, or its packs were full): into its containers again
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
			# (its room was taken while the load was out: the hand keeps it, counted, till there is room)
			metrics["haul_back_held"] = int(metrics.get("haul_back_held", 0)) + 1
			c["haul_back"] = true
			c["haul_from"] = str(home_p["id"])
		return false
	var cv: Dictionary = {}
	for cv_v: Variant in caravans:
		if str((cv_v as Dictionary)["id"]) == str(c.get("haul_cv", "")) and str((cv_v as Dictionary)["state"]) == "here":
			cv = cv_v
	var back := {}
	for g: String in load:
		var q := float(load[g])
		if not cv.is_empty():
			cv["coming_kg"] = maxf(0.0, float(cv.get("coming_kg", 0.0)) - q)
		if not cv.is_empty() and caravan_kg(cv) + q <= caravan_cap(cv) + 1e-6:
			var cost := minf(q * float(PRICE[g]) * 1.1, float(cv["purse"]))
			(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary).get(g, 0.0)) + q
			_pay(_acct_cv(cv), TREASURY, cost, "caravan buys")
		else:
			# (the caravan gone, or its packs full: the hand carries it back to the store it came from)
			back[g] = q
	c["load"] = back
	c.erase("haul_cv")
	if not back.is_empty() and places.has(str(c.get("haul_from", ""))):
		c["haul_back"] = true
		_assign(c, str(c["haul_from"]), "HAUL", 2.0)
		metrics["hauls_back"] = int(metrics.get("hauls_back", 0)) + 1
		return true
	c.erase("haul_from")
	return false


func _update_glyptodonts(dt: float) -> void:
	if _caravan_spawner == null or _glyp_rigs.is_empty() or _glyp_route.size() < 2:
		return
	var active_cv: Dictionary = caravans[0] if not caravans.is_empty() else {}
	var total_len := 0.0
	for i in range(_glyp_route.size() - 1):
		total_len += _glyp_route[i].distance_to(_glyp_route[i + 1])

	var prev_pos := Vector3(INF, 0, INF)
	var min_sep := 99.0
	for bi in range(_glyp_rigs.size()):
		var rig: Dictionary = _glyp_rigs[bi]
		var s := total_len - float(bi) * GLYP_GAP
		var spd := 0.0
		if not active_cv.is_empty():
			var po := _caravan_pose(active_cv, bi, clock_min)
			if bool(po.get("on", false)):
				s = float(po.get("s", s))
				spd = 1.05 if bool(po.get("moving", false)) and time_moves else 0.0
		_caravan_spawner.call("pose_along_polyline", rig, _glyp_route, clampf(s, 0.0, total_len), spd, dt)
		var b_root: Node3D = rig.get("beast_root")
		if b_root != null and is_instance_valid(b_root):
			if prev_pos.x < 1e8:
				min_sep = minf(min_sep, b_root.global_position.distance_to(prev_pos))
			prev_pos = b_root.global_position
	if min_sep < 90.0:
		metrics["min_glyptodont_sep"] = min_sep


# ---------------------------------------------------------------------------------------------------------- Lake Erehwon Watercraft
func _setup_watercraft() -> void:
	var parent: Node3D = water_root if water_root != null else self
	var wy := float((gmeta.get("lake", {}) as Dictionary).get("level_m", -520.0))

	# Route 1: Harbour Quays <-> Pleasure Dome of the Bay Islet ferry loop
	var sp1 := KratorWatercraftSplineScript.new()
	sp1.name = "BayIsletFerrySpline"
	parent.add_child(sp1)
	sp1.setup({
		"closed": true,
		"water_y": wy,
		"waypoints": [
			Vector3(-12.0, wy, -115.0),
			Vector3(-85.0, wy, -300.0),
			Vector3(-20.0, wy, -534.0),
			Vector3(95.0, wy, -320.0),
			Vector3(85.0, wy, -120.0),
		],
		"vessels": [
			{"id": "ferry_0", "hull_id": "dalab_ledge_sail_barge", "speed_mps": 4.2, "start_t": 0.02, "quay_stops": [{"t": 0.0, "dwell_s": 5.0}, {"t": 0.48, "dwell_s": 5.0}]},
			{"id": "ferry_1", "hull_id": "jj_trough_lateen_barge_25t", "speed_mps": 3.8, "start_t": 0.25},
			{"id": "ferry_2", "hull_id": "jj_kulam_lotus_punt", "speed_mps": 2.9, "start_t": 0.85},
		],
	})
	watercraft_splines.append(sp1)

	# Route 2: Coastal Trade Barges serving the Quays & Lighthouse Point
	var sp2 := KratorWatercraftSplineScript.new()
	sp2.name = "CoastalTradeSpline"
	parent.add_child(sp2)
	sp2.setup({
		"closed": true,
		"water_y": wy,
		"waypoints": [
			Vector3(-240.0, wy, -140.0),
			Vector3(-40.0, wy, -220.0),
			Vector3(240.0, wy, -165.0),
			Vector3(340.0, wy, -310.0),
			Vector3(20.0, wy, -440.0),
			Vector3(-260.0, wy, -300.0),
		],
		"vessels": [
			{"id": "trade_0", "hull_id": "jj_trough_lateen_barge_25t", "speed_mps": 3.6, "start_t": 0.12},
			{"id": "trade_1", "hull_id": "dalab_ledge_sail_barge", "speed_mps": 4.0, "start_t": 0.45},
			{"id": "trade_2", "hull_id": "liz_eleven_rib_reed_barge", "speed_mps": 3.2, "start_t": 0.78},
		],
	})
	watercraft_splines.append(sp2)
	metrics["watercraft_count"] = 6


# ---------------------------------------------------------------------------------------------------------- Embodied Crowd
func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	var sd := 9100
	for i in range(60):
		sd += 37
		var tier: String = XANADU_TIERS[i % XANADU_TIERS.size()]
		specs.append({
			"id": "ErehwonCit_%02d" % i,
			"people": "xanadu",
			"tier": tier,
			"body": "mpfb_male" if i % 2 == 0 else "mpfb_female",
			"seed": sd,
			"group": "town",
			"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, -514, 0), 5.0)]},
		})
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 1)
	crowd.set("far_mesh_dist", 22.0)
	for i in range(specs.size()):
		_pool_groups[i] = "town"


## the mover's book (KMover, RECONCILE step 2a): catch-ups and warps, reported in metrics["mover"]
var mover_book: Dictionary = {}


## where a citizen is drawn: where its task wants it (_want_pos), as far as KMover has brought it at its pace (the pose
## pass at the end of each step); a citizen not yet through the pass is where it wants to be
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
	return w


func _pose_pass() -> void:
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var wp: Vector2 = _want_pos(c)["pos"]
		KMover.follow(c, Vector3(wp.x, 0.0, wp.y), clock_min, float(c.get("speed", WALK_M_MIN)), mover_book)
	metrics["mover"] = KMover.report(mover_book)


func _want_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	var p: Dictionary = places.get(str(c["place"]), {})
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
	var indoor: bool = not bool(p.get("outdoor", false)) or str(c["act"]) in ["SLEEP", "REST", "EAT"]
	return {"pos": c["spot"], "yaw": float(int(c["seed"]) % 360) * 0.0174533, "moving": false, "outdoor": not indoor}


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	var target: float = day * 1440.0 + hour * 60.0
	var clock_was: float = clock_min
	if target < clock_min - 1.0 or target - clock_min > 720.0:
		clock_min = target
		for c_v: Variant in citizens:
			_choose_task(c_v as Dictionary)
			KMover.warp(c_v as Dictionary, "jump")       # (the clock set, not walked through)
	elif target > clock_min:
		step_minutes(target - clock_min)
	time_moves = absf(clock_min - clock_was) > 1e-7
	_update_glyptodonts(dt)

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
		e["exact_y"] = false
		e["world_pos"] = Vector3(pos2.x, ground.height_at(pos2.x, pos2.y), pos2.y)
		e["yaw"] = float(cp2["yaw"])
		e["moving"] = bool(cp2["moving"]) and time_moves
		e["idle_clip"] = "idle"
	crowd.call("step_external_pool", dt, viewer_pos, _slot_to_cit)


# ---------------------------------------------------------------------------------------------------------- Host / Test Hooks
func heat_summary() -> Dictionary:
	return {"air_c": 22.0, "sun_c": 26.0, "hot": 0, "cold": 0, "struck": 0, "seeking": 0, "year_day": float(clock_min / 1440.0)}


func heat_row(h: float, felt: float, where: String) -> Dictionary:
	return {"value": snappedf(h, 0.02), "label": "Comfortable", "air_c": 22.0, "felt_c": snappedf(felt, 0.5), "where": where}


func get_citizen_status_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	var c: Dictionary = citizens[ci]
	var hh := _hh(c)
	return {
		"kind": "npc", "citizen_idx": ci, "id": str(c["id"]), "badge": "EREHWON CITIZEN",
		"name": str(c["name"]),
		"subtitle": "%s · Xanadu" % str(c["tier"]).capitalize().replace("_", " "),
		"activity_code": str(c["act"]),
		"activity_text": "%s at %s" % [str(c["act"]).capitalize(), str(c["place"])],
		"household_summary": "%s · %.1f qud" % [str(hh["surname"]), float(hh["purse"])],
		"social_ties": [], "combat_summary": "", "combat_bars": [], "limbs": [], "need_bars": [],
		"heat": heat_row(0.0, 22.0, "in Erehwon"),
	}


func raider_actors() -> Array:
	return []


func raid_report() -> Dictionary:
	return {}


func get_talk_actions(ci: int) -> Array:
	if ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		return [{"id": "trade", "label": "Trade", "tip": "Buy at the market: its stock, its prices, your purse"}]
	return []


func do_talk_action(ci: int, id: String) -> Dictionary:
	if id == "trade" and ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		trade_requested.emit(str(_market()["id"]))
	return {"line": ""}


# ================================================================================================================ trade
## the trade screen (T1): the market's hands offer a Trade; the host (esper.gd open_esper_trade) binds KTrade's window
## to `shop_record` (the market's stock and till on the town's accounts) and `get_player_inv`, and books each trade
## back with `book_player_trade`
signal trade_requested(pid: String)
const KTrade := preload("res://krator/items/ktrade.gd")
const SHOP_MARKUP := 1.25
var _shop := {}
var _market_id := ""


## the market the player trades at: the market holding most goods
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


## the market as KTrade's shop: its stock (kg), prices in hundredths of a Talent a kg, its till; it buys nothing back
func shop_record(_pid: String = "") -> Dictionary:
	var m := _market()
	if m.is_empty() or kmoney == null:
		return {}
	var stk: Dictionary = m["stock"]
	var prices := {}
	var items := {}
	for g: String in stk:
		if float(stk[g]) >= 1.0 and PRICE.has(g):
			prices[g] = maxi(1, int(round(float(PRICE[g]) * SHOP_MARKUP * KMoney.MINOR)))
			items[g] = "er_" + g
	var keep_ledger: Variant = _shop.get("ledger", null)
	var keep_open: Variant = _shop.get("open", null)
	_shop = {"id": str(m["id"]), "name": "Erewhon's market", "keeper": "the market's traders", "till": _acct_place(m), "currency": CURRENCY,
		"stock": stk, "prices": prices, "buys": {}, "room": {}, "items": items}
	if keep_ledger == null:
		KTrade.open_shop(kmoney, _shop)
	else:
		_shop["ledger"] = keep_ledger
		_shop["open"] = keep_open
	return _shop


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(40.0)
	return player_inv


## the player's trade as the town's books see it: what was bought left the town's holdings, what was sold came in; the
## till's and the purse's mirrors set from the accounts KTrade paid through
func book_player_trade(kind: String, good: String, n: int) -> void:
	# (the player's purse is not the town's: what it paid came into the town's money, what it was paid went out)
	var coin: float = float((_shop.get("prices", {}) as Dictionary).get(good, 0)) * float(n) / float(KMoney.MINOR)
	if kind == "buy":
		_book("exported", good, float(n))
		money["imported"] = float(money["imported"]) + coin
	elif kind == "sell":
		_book("imported", good, float(n))
		money["exported"] = float(money["exported"]) + coin
	var m := _market()
	if not m.is_empty():
		_mirror(_acct_place(m))
	metrics["player_trades"] = int(metrics.get("player_trades", 0)) + 1
