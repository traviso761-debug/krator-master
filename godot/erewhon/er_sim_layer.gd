extends Node3D
## Erehwon's embodied city simulation (R1): double-entry goods + qud ledger, street nav,
## rigged Xanadu citizens (`KratorSimCrowd`, 0 box NPCs), pack-glyptodont Great Caravans
## (`KratorCaravanSpawner`, >= 4.8 m headway), and Lake Erehwon watercraft (`KratorWatercraftSpline`).

signal hero_recruited(ci: int)

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KratorCaravanSpawnerScript := preload("res://krator/caravan_spawner.gd")
const KratorWatercraftSplineScript := preload("res://krator/watercraft_spline.gd")
const EsperClimate := preload("res://esper/es_climate.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const KTownFacing := preload("res://krator/sim/town/ktown_facing.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownFooting := preload("res://krator/sim/town/ktown_footing.gd")

const WALK_M_MIN := 72.0
const GLYP_M_MIN := 48.0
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

## the crowd's bodies by whose clothes they are in, so many men and as many women of each (boys and girls): one is handed only to somebody of that rank
## and sex (dress_of). Counted out over a day at eight places in the town: 5 in 100 of those near enough to be drawn have none free
const BODIES := {
	"town": 15, "child": 6, "lake_boatman": 4, "pleasure": 3, "priest": 2, "rich": 2, "askari": 2, "vizier": 2, "house_two_horns": 1, "guild": 1,
	"magnate": 1, "mint_assessor": 1, "icewarden": 1,
}
## the townsfolk's tunics: most of the town is in that one outfit, and it would be a uniform. [the cloth, its trim], by turns; the first as it is cut
const TUNICS := [[], ["#8e3b2e", "#d8b25a"], ["#35507a", "#d9d2c0"], ["#d9cdb4", "#8e3b2e"], ["#6b4a30", "#c98a3c"], ["#5c7350", "#d8b25a"], ["#7a3a55", "#d9cdb4"],
	["#c08a34", "#6b4a30"]]
const CHILD_AGES := [8.0, 5.0, 11.0, 6.5, 9.5, 4.0]      # years: how big each child's body is
const DRAWN := 60                   # no more of them at once
## the lab's outfit of the Sultan's court is the Sultan's own: those who live at the palace go in silk
const DRESS := {"sultan_court": "rich"}
const NAMES := ["Ayan", "Zara", "Sorab", "Meera", "Khosrow", "Laleh", "Darius", "Nadia"]      # a man's and a woman's by turns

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
	# the Caldera Envoys' Terrace (Queue 3 foreign legation, host side): its envoys live in it, clerks and callers by day
	"xa_cit_envoys": {"kind": "legation", "acts": ["WORK", "SOCIALIZE"], "hours": [8, 20], "posts": 3},
}

## the systemic venues er_town adds (VENUE_LOTS), by lot id: their pieces also draw ordinary lots (the laid harbour warehouse,
## the governor's hall), which keep their own roles
const VENUE_ROLE := {
	"er.lot.bonded": {"kind": "bonded_warehouse", "acts": ["WORK"], "hours": [6, 20], "posts": 3, "store": true},
	"er.lot.divan": {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [8, 18], "posts": 4},
}

var laid: Dictionary = {}
var gmeta: Dictionary = {}
var ground: RefCounted = null
var town: RefCounted = null
var footing: RefCounted = null          # what is drawn underfoot (KTownFooting)
var crowd: Node3D = null
var water_root: Node3D = null

var places := {}
var place_ids: Array = []
var nav_pts := PackedVector2Array()
var nav_adj: Array = []
var _climb0 := 0                # from this one on nav_pts are the golden way's own: only who is inside it sets out from them
var _route_cache := {}
var _near_cache := {}           # a point (to the half metre) -> its nearest_nav: people set out from their doors, beds and spots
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
	footing = KTownFooting.new(town, ground)

	climate = EsperClimate.new()
	var gpx: Array = gmeta.get("px", [841.0, 1507.9])
	metrics["climate_loaded"] = climate.load_region(float(gpx[0]), float(gpx[1]))

	var t := Time.get_ticks_msec()
	_build_nav()
	metrics["ms_nav"] = Time.get_ticks_msec() - t

	t = Time.get_ticks_msec()
	_register_places()
	_house_the_way()
	_populate()
	_seed_stocks()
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
	_climb0 = nav_pts.size()

	# Connect mainland street endpoints/components robustly so zero mainland routes fail
	for i in range(nav_pts.size()):
		if nav_pts[i].y < -300.0:
			continue   # islet stays its own dry component
		for j in range(i + 1, nav_pts.size()):
			if nav_pts[j].y < -300.0:
				continue
			if nav_pts[i].distance_to(nav_pts[j]) < 56.0 and _open(nav_pts[i], nav_pts[j]):
				_nav_link(i, j)
	_nav_climb()


## THE CLIMB (2026-12-25): the avenue's two halves meet only by the golden way's stair (er_golden_way.gd climb), and its postern
## court opens off its gate court. Its points are kept as they are, however near one another: its two lanes lie side by side
func _nav_climb() -> void:
	var way: RefCounted = town.get("way") if town != null else null
	if way == null:
		return
	for line: Array in [way.call("climb"), way.call("postern")]:
		var last := -1
		for p: Vector2 in line:
			var at := -1
			for i in range(nav_pts.size()):
				if nav_pts[i].distance_squared_to(p) < 0.25:
					at = i
					break
			if at < 0:
				at = nav_pts.size()
				nav_pts.append(p)
				nav_adj.append([])
			if last >= 0:
				_nav_link(last, at)
			last = at


## the ground the golden way and its terrace were cut into, and the drop between the avenue and the palace's level
const HILL := Rect2(-110.0, 190.0, 220.0, 70.0)
const STEEP := 0.6              # a floor that rises more than this a metre is a wall, or a bank nobody walks up


## can they walk straight from a to b? Not through the rill but by its bridges (er_rill.gd), nor off the side of one, nor up
## the terrace's wall
func _open(a: Vector2, b: Vector2) -> bool:
	if town == null or not town.has_method("deck_at"):
		return true
	var rill: RefCounted = town.get("rill")
	if rill != null and maxf(a.x, b.x) > 165.0 and bool(rill.call("blocks", a, b)):
		return false
	if town.get("way") == null or not Rect2(a, Vector2.ZERO).expand(b).grow(0.1).intersects(HILL):
		return true
	var n := maxi(1, ceili(a.distance_to(b)))
	var y := _floor_y(a)
	for i in range(1, n + 1):
		var y1 := _floor_y(a.lerp(b, float(i) / n))
		if absf(y1 - y) > STEEP:
			return false
		y = y1
	return true


## the floor under somebody: the town's own over the ground (er_town.gd deck_at), else the ground
func _floor_y(q: Vector2) -> float:
	var y: float = town.call("deck_at", q.x, q.y) if town != null and town.has_method("deck_at") else NAN
	return y if not is_nan(y) else float(ground.height_at(q.x, q.y))


## the nearest point of the ways they can walk straight to (the nearest of all, where there is none)
func nearest_nav(p: Vector2) -> int:
	var k := Vector2i((p * 2.0).round())
	if not _near_cache.has(k):
		_near_cache[k] = _find_near(p)
	return _near_cache[k]


func _find_near(p: Vector2) -> int:
	var way: RefCounted = town.get("way") if town != null else null
	var inside: bool = way != null and bool(way.call("holds", p))
	var is_isle := p.y < -300.0
	var first := -1
	var shut := {}
	while shut.size() < 16:
		var best := -1
		var bd := 1e18
		for i in range(nav_pts.size()):
			if (nav_pts[i].y < -300.0) != is_isle or (i >= _climb0) != inside or shut.has(i):
				continue
			var d: float = nav_pts[i].distance_squared_to(p)
			if d < bd:
				bd = d
				best = i
		if best < 0 or inside or _open(p, nav_pts[best]):
			return best if best >= 0 else first
		if first < 0:
			first = best
		shut[best] = true
	return first


func find_route(from: Vector2, to: Vector2) -> Array:
	if from.distance_to(to) < 28.0 and _open(from, to):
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


## the six standing places before a lot, in a row 2.4 m off its front; one that is none (three lots have the rill before them) is the
## nearest that is one: they are indoors who are at it, but they set out from there
func _front_row(L: Dictionary) -> Array:
	var d := float(L.get("d", 10.0))
	var row: Array = []
	for si in range(6):
		row.append(footing.stand(_lot_local(L, (float(si) - 2.5) * 1.6, d * 0.5 + 2.4), NAN, 12.0, row))
	return row


func _register_places() -> void:
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var key := str(L["key"])
		var r: Dictionary = VENUE_ROLE.get(str(L["id"]), ROLE.get(key, {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}))
		var out := bool(r.get("outdoor", false))
		# people set out from the door, and are seen there as the town opens. A few are in the rill, a wall or a stair: the nearest
		# place to stand (a place in the open has its door and its spots from _lay_spots)
		var door := _lot_local(L, 0.0, float(L.get("d", 10.0)) * 0.5 + 1.8)
		if not out:
			door = footing.stand(door)
		var cen := Vector2(float(L["x"]), float(L["z"]))
		var ppl_cap := maxi(2, int(L.get("people", 4)))
		var beds: Array = []
		# the drawn beds of the furnishing plan (XaFurnish, the records er_interiors lays), a place a sleeper; the grid
		# only for a lot with none drawn
		var fbeds: Array = XaFurnish.plan_lot(L)["beds"]
		if not fbeds.is_empty():
			beds = fbeds.duplicate()
		else:
			for bi in range(ppl_cap):
				beds.append(_lot_local(L, (float(bi % 3) - 1.0) * 1.8, (float(bi / 3) - 0.5) * 1.6))
		var id := str(L["id"])
		places[id] = {
			"id": id, "key": key, "kind": str(r["kind"]), "acts": r["acts"], "hours": r["hours"],
			"posts": int(r.get("posts", 0)), "outdoor": out,
			"shop": r.get("shop", []), "recipe": r.get("recipe", {}), "store": bool(r.get("store", false)),
			"door": door, "centre": cen, "beds": beds, "spots": [] if out else _front_row(L), "taken": {},
			"residents": [], "workers": [], "stock": {}, "cash": 40.0, "lot": L,
			"is_isle": cen.y < -300.0,
		}
		place_ids.append(id)

	# Add open Market Square & Great Caravan Halt gathering places (their spots: SPOTS)
	places["er.square"] = {
		"id": "er.square", "key": "er.square", "kind": "square", "acts": ["SOCIALIZE", "PLAY", "DRINK"],
		"hours": [0, 24], "posts": 0, "outdoor": true, "shop": [], "recipe": {}, "store": false,
		"door": Vector2(0.0, 42.0), "centre": Vector2(0.0, 42.0), "beds": [],
		"spots": [], "taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 0.0, "is_isle": false,
	}
	place_ids.append("er.square")
	places["er.halt"] = {
		"id": "er.halt", "key": "er.halt", "kind": "halt", "acts": ["WORK", "SOCIALIZE"],
		"hours": [0, 24], "posts": 4, "outdoor": true, "shop": [], "recipe": {}, "store": false,
		"door": Vector2(-320.0, 145.0), "centre": Vector2(-320.0, 145.0), "beds": [],
		"spots": [], "taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 0.0, "is_isle": false,
	}
	place_ids.append("er.halt")
	for id: String in place_ids:
		if bool(places[id]["outdoor"]):
			_lay_spots(places[id])
	_meets = place_ids.filter(func(id: String) -> bool: return bool(places[id]["outdoor"]) and (places[id]["acts"] as Array).has("SOCIALIZE") and not bool(places[id]["is_isle"]))


## a place in the open: its spots out of SPOTS, in the world. Those of its work come first, then one for each who lives there, then those of
## whoever comes
func _lay_spots(p: Dictionary) -> void:
	var at: Dictionary = SPOTS.get(p["id"], SPOTS.get(p["key"]))
	var L: Dictionary = p.get("lot", {"x": 0.0, "z": 0.0})
	var them: Array = (at["work"] as Array).map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])) + KTownPlaces.rounds(at["rounds"])
	p["spots"] = them.map(func(q: Vector2) -> Vector2: return _lot_local(L, q.x, q.y))
	p["work_spots"] = (at["work"] as Array).size()
	p["others_from"] = int(p["work_spots"]) + int(L.get("people", 0))
	if at.has("look"):
		p["look"] = _lot_local(L, at["look"][0], at["look"][1])
	if p.has("lot"):
		p["door"] = p["spots"][0]      # (out through the front of a quay is the lake)


## who lives in the golden way (its keepers) has its postern court, behind the gate in the gate court's west wall
func _house_the_way() -> void:
	var way: RefCounted = town.get("way") if town != null else null
	for id: String in place_ids:
		if way == null or str(places[id]["key"]) != "xa_cit_golden_way":
			continue
		places[id]["door"] = way.call("to_world", -9.9, -1.3)
		var row: Array = []
		for k in range(6):
			row.append(way.call("to_world", -16.0 - 3.2 * k, -1.4))
		places[id]["beds"] = row
		places[id]["spots"] = row


func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if k.begins_with("xa_cit_palace") or k.begins_with("xa_cit_chancellor"):
		return "sultan_court" if (i / 2) % 2 == 0 else "vizier"      # (men and women of each: they are born by turns)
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

	var mwi := 0
	var iwi := 0
	var ci := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not p.has("lot"):
			continue
		var L: Dictionary = p["lot"]
		var n := int(L.get("people", 0))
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
			var w := ""
			if age == "adult":
				if is_isle:
					if not isle_works.is_empty():
						w = isle_works[iwi % isle_works.size()]
						iwi += 1
				elif mwi < mainland_works.size():
					w = mainland_works[mwi]
					mwi += 1
			var c := {
				"id": "er.cit.%d" % ci,
				"home": id,
				"hh": hh["id"],
				"bed": beds[k % beds.size()],
				"age": age,
				"people": "xanadu",
				"tier": tier,
				"body": "mpfb_male" if ci % 2 == 0 else "mpfb_female",      # (as NAMES)
				"role": tier,
				"group": "town",
				"work": w,
				"shift": "early" if _h(ci, 5) < 0.6 else "late",
				"needs": {"eat": 0.75, "drink": 0.75, "sleep": 0.65, "social": 0.55 + 0.45 * _h(ci, 23), "rest": 0.75},
				"act": "IDLE",
				"place": id,
				"spot": p["door"],
				"pos": p["door"],
				"path": [],
				"t0": 0.0,
				"t1": 0.0,
				"task_end": 0.0,
				"name": "%s %s" % [NAMES[ci % NAMES.size()], hh["surname"]],
				"seed": ci,
				"heat": 0.0,
				"exposure": "home",
				"is_isle": is_isle,
			}
			citizens.append(c)
			(hh["members"] as Array).append(c["id"])
			ci += 1
	metrics["households"] = households.size()


# ---------------------------------------------------------------------------------------------------------- Economy & Ledger
func _seed_stocks() -> void:
	money["treasury"] = 2400.0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var st: Dictionary = p["stock"]
		for g: String in (p.get("shop", []) as Array):
			st[g] = 160.0
		if bool(p.get("store", false)):
			st["grain"] = 900.0
			st["tea"] = 260.0
			st["cacao"] = 220.0
			st["salt"] = 300.0
			st["silk"] = 140.0
			st["saffron"] = 35.0
			st["pottery"] = 220.0
		if not (p.get("recipe", {}) as Dictionary).is_empty():
			var rec: Dictionary = p["recipe"]
			for gi: String in (rec.get("in", {}) as Dictionary).keys():
				st[gi] = float(st.get(gi, 0.0)) + 120.0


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
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "here":
			var cr: Dictionary = cv["cargo"]
			for g: String in cr.keys():
				if tot.has(g):
					tot[g] = float(tot[g]) + float(cr[g])
	return tot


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
		var has_food := false
		for g: String in FOOD:
			if float(pt.get(g, 0.0)) >= MEAL:
				has_food = true
				break
		if has_food:
			dest = str(c["home"])
			act = "EAT"
			dur = 18.0
		elif not bool(c.get("is_isle", false)):
			var st := _store_for("grain")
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
	else:
		dur = 25.0 + 20.0 * _h(int(c["seed"]), int(clock_min))      # (no two for as long, or they would all come and go at once)
		if not bool(c.get("is_isle", false)) and float(n["social"]) < 0.55:
			var at := _meeting_place(places[c["home"]]["centre"])
			if at != "":
				dest = at
				act = "SOCIALIZE"

	if not places.has(dest):
		dest = str(c["home"])
	_assign(c, dest, act, dur)


## where one goes for company: the square while there is room on it, then the place in the open nearest to `from` that has some. "": none has
func _meeting_place(from: Vector2) -> String:
	var best := ""
	var near := INF
	for id: String in _meets:
		var p: Dictionary = places[id]
		var d := 0.0 if id == "er.square" else from.distance_to(p["centre"])
		if d < near and stands.room(p, int(p["others_from"])):
			near = d
			best = id
	return best


func _assign(c: Dictionary, dest: String, act: String, dur: float) -> void:
	var p: Dictionary = places[dest]
	var here: Vector2 = (citizen_pos(c)["pos"] as Vector2) if clock_min < float(c.get("t1", 0.0)) else (c["spot"] as Vector2)
	var target: Vector2 = c["bed"]
	if bool(p["outdoor"]) and not act in UNSEEN:
		# in the open each stands on a spot of their own: one for work, one for those at home there, or one of the others
		var first := 0
		if act != "WORK":
			first = int(p["work_spots"]) if dest == str(c["home"]) else int(p["others_from"])
		target = stands.claim(str(c["id"]), p, first)
		if not target.is_finite():
			target = p["door"]
	else:
		stands.leave(str(c["id"]))
		if not bool(p["outdoor"]) and act != "SLEEP" and act != "REST":
			target = p["spots"][int(c["seed"]) % (p["spots"] as Array).size()]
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
	c["face"] = facing.at(p, target, int(c["seed"]), act)
	c["pos"] = target


func _complete(c: Dictionary) -> void:
	var act := str(c["act"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var pt: Dictionary = hh["pantry"]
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
			for g: String in FOOD:
				var q := minf(4.0, float(st.get(g, 0.0)))
				var cost := q * float(PRICE[g])
				if q >= MEAL and float(hh["purse"]) >= cost:
					st[g] = float(st[g]) - q
					pt[g] = float(pt.get(g, 0.0)) + q
					hh["purse"] = float(hh["purse"]) - cost
					p["cash"] = float(p["cash"]) + cost
					metrics["purchases"] += 1
					break
			n["eat"] = minf(1.0, float(n["eat"]) + 0.35)
		"WORK":
			metrics["work_hours"] = float(metrics["work_hours"]) + 0.8
		"SLEEP", "REST", "RELAX":
			n["sleep"] = minf(1.0, float(n["sleep"]) + 0.55)
			n["rest"] = 1.0
		"SOCIALIZE":
			n["social"] = 1.0
	_choose_task(c)


func _produce_hour() -> void:
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var rec: Dictionary = p.get("recipe", {})
		if rec.is_empty():
			continue
		var st: Dictionary = p["stock"]
		var scale := 1.0
		for gi: String in (rec.get("in", {}) as Dictionary).keys():
			var need := float((rec["in"] as Dictionary)[gi]) * float(rec.get("per_hour", 1.0))
			if float(st.get(gi, 0.0)) < need:
				scale = minf(scale, float(st.get(gi, 0.0)) / maxf(need, 1e-6))
		if scale <= 0.01:
			continue
		for gi: String in (rec.get("in", {}) as Dictionary).keys():
			var used := float((rec["in"] as Dictionary)[gi]) * float(rec.get("per_hour", 1.0)) * scale
			st[gi] = float(st.get(gi, 0.0)) - used
			_book("consumed", gi, used)
		for go: String in (rec.get("out", {}) as Dictionary).keys():
			var made := float((rec["out"] as Dictionary)[go]) * float(rec.get("per_hour", 1.0)) * scale
			st[go] = float(st.get(go, 0.0)) + made
			_book("made", go, made)
			metrics["produced"] = float(metrics["produced"]) + made


func _end_of_day() -> void:
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if float(p["cash"]) > 40.0:
			money["treasury"] = float(money["treasury"]) + float(p["cash"]) - 40.0
			p["cash"] = 40.0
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
		money["treasury"] = float(money["treasury"]) - pay
		hh["purse"] = float(hh["purse"]) + pay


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
			if str(c["act"]) != "SLEEP":      # (or the whole town would want company at the same hour of the morning)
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
			_trade_caravan(cv)
		elif str(cv["state"]) == "here" and clock_min >= float(cv["t_leave"]):
			cv["state"] = "gone"
			metrics["caravan_departures"] += 1
			for g: String in (cv["cargo"] as Dictionary).keys():
				_book("exported", g, float((cv["cargo"] as Dictionary)[g]))
			money["exported"] = float(money["exported"]) + float(cv["purse"])
			cv["cargo"] = {}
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
		var q := float((cv["cargo"] as Dictionary)[g])
		var pay := minf(q * float(PRICE[g]) * 0.85, float(money["treasury"]))
		q = pay / maxf(float(PRICE[g]) * 0.85, 0.01)
		(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary)[g]) - q
		st[g] = float(st.get(g, 0.0)) + q
		money["treasury"] = float(money["treasury"]) - pay
		cv["purse"] = float(cv["purse"]) + pay
	for g: String in (cv["buys"] as Array):
		var src := _store_for(g)
		if src.is_empty():
			continue
		var q2 := minf(float((src["stock"] as Dictionary).get(g, 0.0)) * 0.3, float(cv["purse"]) / maxf(float(PRICE[g]) * 1.1, 0.01) * 0.35)
		if q2 <= 0.1:
			continue
		var cost := q2 * float(PRICE[g]) * 1.1
		(src["stock"] as Dictionary)[g] = float((src["stock"] as Dictionary)[g]) - q2
		(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary).get(g, 0.0)) + q2
		cv["purse"] = float(cv["purse"]) - cost
		money["treasury"] = float(money["treasury"]) + cost
	metrics["caravan_trades"] += 1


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
## what the crowd has the town's people do where they stand (krator/sim_crowd.gd, doing_of): for each act, and for WORK by the
## lot's key or its kind. An act that is not here is stood through
const DOING := {
	"SOCIALIZE": {"act": "SOCIALIZE"}, "RELAX": {"act": "RELAX"}, "DRINK": {"act": "DRINK"}, "BUY": {"act": "BUY"},
	"harbour": {"act": "LOAD"}, "halt": {"act": "UNLOAD_CARAVAN"}, "well": {"act": "WATER"}, "market": {"act": "SELL"}, "xa_fish_racks": {"act": "GATHER"},
	"shade": {"act": "FARM", "trade": "orchardmen"},
}
## what there is to look at where they stand (krator/sim/town/ktown_facing.gd): the quay's boats and the bale on its derrick, the harbour
## quay's edge, the ghat's washing slabs, the fish on the racks and the smokehouse, the garden's wall, the parterre's beds
const FACING := {
	"xa_quay": [[-7.0, 5.5], [0.0, 5.5], [7.0, 5.5], [-5.5, 3.5]], "xa_harbour_quay": [[-17.0, 5.0, 17.0, 5.0]], "xa_ghat": [[-7.4, 6.6], [7.4, 6.6]],
	"xa_fish_racks": [[-4.5, 1.5, 4.5, 1.5], [-4.5, -2.5, 4.5, -2.5], [5.6, 0.0]], "xa_garden": [[-21.0, 15.0, 21.0, 15.0], [-19.0, -14.5, 19.0, -14.5]],
	"xa_parterre": [[-2.3, -2.3], [2.3, -2.3], [-2.3, 2.3], [2.3, 2.3]],
}
var facing := KTownFacing.new(FACING)
## what nobody is seen at, wherever their home is
const UNSEEN := ["SLEEP", "REST", "EAT"]
## where people stand in the open, by a place's id or its lot's key, in the lot's own frame (u along its front, v out of it; the square and the halt in the
## world's x and z). "work": a spot for each who works there, at what they work on. "rounds": then those who are there for company,
## [u, v, how many] (KTownPlaces.rounds), the first of them filled first. "look": what all there look to. Laid round the stalls, trees and
## goods that stand there and off the ways (tests/erewhon_test.gd checks them against what is solid)
const SPOTS := {
	"er.square": {"work": [], "rounds": [
		[-4.6, 38.0, 4], [4.6, 38.2, 3], [4.6, 44.8, 3], [-4.6, 44.6, 4], [-9.6, 41.0, 5], [9.3, 41.0, 4], [-14.2, 42.0, 2], [-10.4, 36.6, 4], [4.6, 52.8, 4], [-4.6, 52.9, 3],
		[-9.0, 45.6, 3], [9.2, 45.0, 3], [-4.2, 32.4, 3], [4.2, 32.4, 3], [9.2, 55.6, 4], [-9.4, 55.2, 4], [-14.2, 36.4, 4], [9.4, 36.8, 2], [-8.6, 28.8, 4], [8.4, 29.2, 3],
		[15.6, 45.0, 4], [-18.8, 46.8, 5], [-18.8, 35.6, 4], [-3.6, 24.8, 3], [3.6, 24.8, 3], [-4.8, 59.6, 3], [4.8, 59.8, 4], [-10.6, 60.0, 5], [10.8, 60.2, 5],
		[-24.4, 39.0, 3], [-24.2, 46.4, 4], [-16.2, 57.0, 4], [20.4, 45.2, 3], [-5.4, 64.6, 4], [-12.0, 65.2, 4], [12.2, 65.4, 3]]},
	"er.halt": {"work": [[-325.0, 142.0], [-315.0, 148.0], [-322.0, 152.0], [-312.0, 140.0]], "rounds": []},
	"xa_quay": {"work": [[-5.5, 1.9], [0.4, 2.1], [7.2, 1.9], [3.7, 2.0]], "rounds": [[10.2, 0.7, 4], [-10.4, -0.2, 4], [-2.2, -6.2, 4], [5.6, -6.6, 3]]},
	"xa_harbour_quay": {"work": [[-2.6, 1.6], [4.0, 1.2], [-9.6, 2.6], [9.4, 2.6], [0.6, 2.6], [13.2, 1.8]],
		"rounds": [[-12.6, 0.6, 3], [7.0, 0.2, 3], [1.0, -3.4, 4], [-13.4, -4.6, 4], [12.6, -3.4, 4], [-4.6, -6.4, 4]]},
	# on the lowest dry stair, at the water's edge
	"xa_ghat": {"work": [[-7.0, 1.2], [6.6, 1.2], [-2.6, 1.2], [2.4, 1.2]], "rounds": [[-4.0, -4.6, 2], [3.4, -4.6, 4], [-1.0, -8.2, 3]]},
	"xa_fish_racks": {"work": [[-3.3, -0.5], [0.6, -0.5], [-1.2, 3.1]], "rounds": [[2.8, 4.6, 3], [-5.0, 5.6, 2]]},
	"xa_garden": {"work": [[-6.6, -13.2], [6.6, -13.2]], "rounds": [[-12.6, 12.9, 4], [12.4, 12.9, 4], [-6.2, -9.9, 4], [6.2, -9.9, 4], [-12.0, -9.6, 3], [3.1, 12.9, 2], [-3.1, 12.9, 2]]},
	"xa_parterre": {"work": [[0.0, -2.3]], "rounds": [[-6.6, -2.8, 4], [6.6, -3.2, 4], [0.4, -7.4, 4]]},
}
var stands := KTownPlaces.new()
var _meets: Array = []      # the ids of the places people go to for company


func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	for k in range(int(BODIES.values().max())):      # (they are dressed one a frame: some of each rank come first)
		for tier: String in BODIES.keys():
			for body: String in (["mpfb_male", "mpfb_female"] if k < int(BODIES[tier]) else []):
				_pool_groups[specs.size()] = "%s/%s" % [tier, body]
				# (a woman's is not the colour of the man's beside her in the list)
				var tunic: Array = TUNICS[(k + (3 if body == "mpfb_female" else 0)) % TUNICS.size()] if tier == "town" else []
				specs.append({
					"id": "ErehwonCit_%02d" % specs.size(),
					"people": "xanadu",
					"tier": "town" if tier == "child" else tier,      # (a child's is not read, unless there are no children's clothes to be had)
					"age": CHILD_AGES[(k + (3 if body == "mpfb_female" else 0)) % CHILD_AGES.size()] if tier == "child" else null,
					"body": body,
					"seed": 9137 + 37 * specs.size() + (1 if tier == "child" else 0),      # (so that every child has hair: one in twenty is drawn without)
					"group": "town",
					"dye2": {"ground": tunic[0], "accent": tunic[1], "slots": ["torso"]} if not tunic.is_empty() else null,
					"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, -514, 0), 5.0)]},
				})
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 1)
	crowd.set("far_mesh_dist", 22.0)
	crowd.set("will_do", DOING.values())


## whose clothes a citizen goes in, and on which body: a key of _pool_groups. A child, whatever the house, is in the children's
func dress_of(c: Dictionary) -> String:
	var tier := str(c["tier"])
	return "%s/%s" % ["child" if str(c["age"]) == "child" else str(DRESS.get(tier, tier)), c["body"]]


## who is drawn, and on which body: the nearest DRAWN of those for whom one in their own clothes is free, by _pool_groups
func _hand_out(cands: Array, count: int) -> Dictionary:
	var slots := {}
	for i in range(count):
		(slots.get_or_add(_pool_groups[i], []) as Array).append(i)
	var near := {}
	var n := 0
	for cand: Array in cands:
		var g := dress_of(citizens[int(str(cand[1]).get_slice(".", 2))])
		var them: Array = near.get_or_add(g, [])
		if n < DRAWN and them.size() < (slots.get(g, []) as Array).size():
			them.append(cand)
			n += 1
	var out := {}
	for g: String in near.keys():
		out.merge(KratorSimCrowdScript.keep_bodies(_slot_to_cit, near[g], slots.get(g, [])))
	return out


func citizen_pos(c: Dictionary) -> Dictionary:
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
	var indoor: bool = not bool(p.get("outdoor", false)) or str(c["act"]) in UNSEEN
	return {"pos": c["spot"], "yaw": float(c.get("face", 0.0)), "moving": false, "outdoor": not indoor}


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	var target: float = day * 1440.0 + hour * 60.0
	var clock_was: float = clock_min
	if target < clock_min - 1.0 or target - clock_min > 720.0:
		clock_min = target
		for c_v: Variant in citizens:
			_choose_task(c_v as Dictionary)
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
		_slot_to_cit = _hand_out(cands, npcs.size())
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
		e["exact_y"] = true
		e["world_pos"] = Vector3(pos2.x, footing.feet(e, pos2, float(cp2["yaw"]), bool(cp2["moving"]), town.deck_at(pos2.x, pos2.y)), pos2.y)
		e["moving"] = bool(cp2["moving"]) and time_moves
		e["idle_clip"] = "idle"
		var place: Dictionary = places.get(str(c2["place"]), {}) if clock_min >= float(c2["t1"]) and bool(cp2["outdoor"]) else {}
		e["doing"] = KratorSimCrowdScript.doing_of(c2, place, DOING) if not place.is_empty() else {}
		if bool(e["moving"]):
			e["yaw"] = float(cp2["yaw"])
		else:
			facing.stand(i, float(cp2["yaw"]), place, pos2, str(c2["act"]))
	facing.turn(npcs, _slot_to_cit, dt)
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
	var n: Dictionary = c["needs"]
	var act := str(c["act"])
	var doing := str(ACT_WORDS.get(act, act.to_lower().replace("_", " ")))
	var at := "home" if str(c["place"]) == str(c["home"]) else place_name(places.get(str(c["place"]), {}))
	var moving: bool = clock_min < float(c["t1"])
	return {
		"kind": "npc", "citizen_idx": ci, "id": str(c["id"]), "badge": "EREHWON CITIZEN",
		"name": str(c["name"]),
		"subtitle": "%s · %s" % ["Child" if str(c["age"]) == "child" else "%s · %s" % [TIER_NAMES.get(str(c["tier"]), "Townsfolk"), str(c["age"])],
			"the isles" if bool(c.get("is_isle", false)) else "the town"],
		"activity_code": ("WALK -> " + act) if moving else act,
		"activity_text": ("Walking home (%s)" % doing if at == "home" else "Walking to %s (%s)" % [at, doing]) if moving else "%s at %s" % [doing.left(1).to_upper() + doing.substr(1), at],
		"household_summary": "%s · %d in the house · purse %.1f qud" % [str(hh["surname"]), (hh["members"] as Array).size(), float(hh["purse"])],
		"social_ties": [], "combat_summary": "", "combat_bars": [], "limbs": [],
		"need_bars": [
			{"label": "Food", "pct": snappedf(float(n["eat"]) * 100.0, 5.0)}, {"label": "Water", "pct": snappedf(float(n["drink"]) * 100.0, 5.0)},
			{"label": "Sleep", "pct": snappedf(float(n["sleep"]) * 100.0, 5.0)}, {"label": "Social", "pct": snappedf(float(n["social"]) * 100.0, 5.0)},
			{"label": "Rest", "pct": snappedf(float(n["rest"]) * 100.0, 5.0)}],
		"heat": heat_row(0.0, 22.0, "in Erehwon"),
	}


## what the status window calls what they do, and where: the kit's own names for its buildings (kits/xanadu, XA.def), as one would say them.
## A lot that is not here is somebody's house
const ACT_WORDS := {"IDLE": "standing about", "WORK": "working", "SOCIALIZE": "keeping company", "RELAX": "resting", "REST": "resting", "SLEEP": "sleeping",
	"EAT": "eating", "DRINK": "drinking", "BUY": "buying", "PLAY": "playing"}
const PLACE_NAMES := {
	"er.square": "the market square", "er.halt": "the caravan halt", "xa_beast_stable": "the caravan stable", "xa_harbour_quay": "the harbour quay",
	"xa_quay": "a quay", "xa_ghat": "the washing stair", "xa_garden": "the public garden", "xa_parterre": "the parterre", "xa_bath": "the public baths",
	"xa_grand_bath": "the Grand Baths", "xa_boatshed": "the boat shed", "xa_net_loft": "the net loft", "xa_fish_racks": "the fish racks",
	"xa_caravanserai": "the caravanserai", "xa_serai": "the serai", "xa_customs_house": "the customs house", "xa_governor": "the governor's hall",
	"xa_granary": "the granary", "xa_warehouse": "a warehouse", "xa_harbour_warehouse": "the harbour warehouse", "xa_lighthouse": "the lighthouse",
	"xa_shops": "the shops", "xa_shop_turk_a": "the silk shop", "xa_shop_turk_b": "the corner shop", "xa_teahouse": "the teahouse", "xa_smithy": "the smithy",
	"xa_guild_spicer": "the Spicers' Guild", "xa_dye_works": "the dye works", "xa_loom_house": "the loom house", "xa_reeling_house": "the reeling house",
	"xa_tea_factory": "the tea factory", "xa_saffron_house": "the saffron house", "xa_fermentary": "the cacao fermentary", "xa_temple": "the temple",
	"xa_grand_temple": "the Grand Temple", "xa_wayside_shrine": "a wayside shrine", "xa_ice_cave": "the Caves of Ice", "xa_pleasure_dome": "the Pleasure Dome",
	"xa_pleasure_dome_bay": "the Pleasure Dome of the Bay", "xa_palace_gate": "the palace gate", "xa_slate_bastion": "the bastion", "xa_slate_wall": "the wall",
	"xa_cit_palace": "the Sultan's palace", "xa_cit_vizier": "the Grand Vizier's palace", "xa_cit_chancellor": "the chancellor's house",
	"xa_cit_treasurer": "the treasury", "xa_cit_barracks": "the barracks", "xa_cit_envoys": "the envoys' terrace", "xa_cit_golden_way": "the Golden Way",
	"xa_cit_kitchens": "the citadel kitchens", "xa_cit_temple": "the court temple",
}
const TIER_NAMES := {"town": "Townsfolk", "guild": "Guild trader", "rich": "Well-to-do", "magnate": "Magnate", "priest": "Temple priest",
	"pleasure": "Pleasure dome courtier", "vizier": "Of the vizier's divan", "sultan_court": "Of the Sultan's court", "mint_assessor": "Mint assessor",
	"askari": "Askari of the citadel", "icewarden": "Warden of the Caves of Ice", "lake_boatman": "Lake boatman", "house_two_horns": "Glyptodont drover"}
const VENUE_NAMES := {"er.lot.bonded": "the bonded warehouse", "er.lot.divan": "the magistrate's court"}


func place_name(p: Dictionary) -> String:
	return str(VENUE_NAMES.get(str(p.get("id", "")), PLACE_NAMES.get(str(p.get("key", "")), "a house")))


## the citizen a talk window's body is drawn for, by the body's id; -1 for none
func talk_index_for(npc_id: String) -> int:
	if crowd == null:
		return -1
	var npcs: Array = crowd.get("npcs")
	for i: int in _slot_to_cit.keys():
		if i < npcs.size() and str((npcs[i] as Dictionary).get("id", "")) == npc_id:
			return int(str(_slot_to_cit[i]).get_slice(".", 2))
	return -1


func raider_actors() -> Array:
	return []


func raid_report() -> Dictionary:
	return {}


func get_talk_actions(_ci: int) -> Array:
	return []


func do_talk_action(_ci: int, _id: String) -> Dictionary:
	return {"line": ""}
