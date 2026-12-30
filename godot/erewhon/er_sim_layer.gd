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
const KTownFacing := preload("res://krator/sim/town/ktown_facing.gd")
const KTownFooting := preload("res://krator/sim/town/ktown_footing.gd")
const ErGoods := preload("res://erewhon/er_goods.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")

## the one town pace (RECONCILE step 2, 2026-12-14; KGamePace), metres a game minute at 1x (it walked 72: 24 m/s at 1x)
static var WALK_M_MIN: float = KGamePace.town_m_per_min()
static var GLYP_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS)   # the pack glyptodonts' caravan
const GLYP_GAP := 6.2               # strict >= 4.8 m sequential headway
const SLICE_MIN := 2.0
const EMBODY_EVERY := 0.45
const EMBODY_RADIUS := 80.0
const NEED_KEYS := ["eat", "drink", "sleep", "social", "rest"]
## what a need runs out in while one sleeps (KTownNeeds.SPAN): company is not missed, or the whole town would want it at the same
## hour of the morning
const ASLEEP := {"eat": 420.0, "drink": 260.0, "sleep": 1080.0, "rest": 500.0}

const GOODS := [
	"water", "grain", "fish", "salted-fish", "fruit", "salt", "tea", "cacao", "saffron", "silk", "brocade", "silk-cloth",
	"pottery", "tools", "mats", "honey", "beeswax", "cloth", "dyed-cloth",
	# (what its works work up, all from the Vale and the lake's towns by the Great Caravan)
	"tea-leaf", "cacao-pods", "cocoons", "iron", "timber", "charcoal", "fuelwood", "dye-tropical", "gold",
]
const FOOD := ["grain", "fish", "fruit", "salted-fish"]
const MEAL := 0.35
## (on the registry, 2026-12-24: a made good is priced at its inputs and its hands' hours at the town's wage, 2.8 a day
## of some nine hours. A kilo of brocade is 80 hours at the drawloom and a kilo of saffron 400 in the field: at the old
## 14 and 12 neither paid for its thread)
const PRICE := {
	"water": 0.0, "grain": 0.45, "fish": 0.65, "salted-fish": 1.7, "fruit": 0.55, "salt": 0.50,
	"tea": 3.2, "cacao": 2.8, "saffron": 130.0, "silk": 8.5, "brocade": 40.0, "silk-cloth": 19.0,
	"pottery": 1.1, "tools": 4.8, "mats": 0.9, "honey": 2.4, "beeswax": 2.0, "cloth": 2.2, "dyed-cloth": 3.2,
	"tea-leaf": 0.12, "cacao-pods": 0.08, "cocoons": 0.5, "iron": 1.5, "timber": 0.5, "charcoal": 0.6, "fuelwood": 0.2,
	"dye-tropical": 6.0, "gold": 600.0,
}
## THE REGISTRY (krator/sim/registry.json, KTownRegistry; RECONCILE.md "Erewhon on the registry"): a works names only the
## recipes it runs, at which station on which power, and its posts (`lines`: [recipe, posts, station, power]); the rates,
## the inputs and the outputs are the registry's (_produce_hour), gated by the Sultanate's techs
const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const POLITY := "xanadu"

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
	"xa_harbour_quay": {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 22], "posts": 6, "outdoor": true, "shop": ["fish", "salt", "mats", "pottery"], "keep": {"grain": 150.0, "fruit": 60.0}},   # (its grain and fruit the isle's, for the provision boat)
	# the lake's boats and nets: a fisher lands 2 kg an hour (the registry's), so the quays' and the boatsheds' thirty-two
	# feed about half the town; the rest is the Great Caravan's grain
	"xa_quay": {"kind": "harbour", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [5, 21], "outdoor": true, "shop": ["fish"], "lines": [["fish", 8, "fishing_stage", "hand"]]},
	# (a landing: the isle's keeps the food the provision boat brings, ISLE_KEEP, and sells it)
	"xa_ghat": {"kind": "harbour", "acts": ["DRINK", "SOCIALIZE", "WORK", "BUY"], "hours": [0, 24], "posts": 2, "outdoor": true, "source": "water", "shop": ["grain", "fish", "fruit"]},
	"xa_boatshed": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "shop": ["fish"], "lines": [["fish", 8, "fishing_stage", "hand"]]},
	"xa_fish_racks": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true, "shop": ["salted-fish"], "lines": [["salted_fish", 3, "smokehouse", "hand"]]},
	"xa_net_loft": {"kind": "works", "acts": ["WORK"], "hours": [6, 18], "posts": 2},
	"xa_beast_stable": {"kind": "works", "acts": ["WORK"], "hours": [5, 20], "posts": 3},   # the caravan stable: grooms, no sleepers
	"xa_shops": {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [7, 21], "posts": 3, "shop": ["grain", "fruit", "fish", "tea", "pottery", "mats"]},
	"xa_shop_turk_a": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 3, "shop": ["silk", "brocade", "saffron", "cacao"]},
	"xa_shop_turk_b": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 3, "shop": ["grain", "salt", "honey", "tools"]},
	"xa_teahouse": {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [8, 24], "posts": 4, "shop": ["tea", "cacao", "fruit"]},
	"xa_guild_spicer": {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [7, 20], "posts": 4, "shop": ["saffron", "tea", "cacao", "salt"]},
	# (no field of the town's own: the granaries hold the caravan's grain, and their hands and the warehouses' carry)
	"xa_granary": {"kind": "store", "acts": ["WORK"], "hours": [6, 18], "posts": 4, "store": true, "keep": {"grain": 400.0}},
	"xa_harbour_warehouse": {"kind": "store", "acts": ["WORK", "SLEEP"], "hours": [0, 24], "posts": 6, "store": true},
	"xa_warehouse": {"kind": "store", "acts": ["WORK", "SLEEP"], "hours": [0, 24], "posts": 6, "store": true},
	"xa_smithy": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tools"], "lines": [["tools", 4, "forge", "hand"]]},
	"xa_dye_works": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["dyed-cloth"], "lines": [["dyed_cloth", 4, "dye_vat", "hand"]]},
	"xa_loom_house": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["brocade", "silk-cloth"], "lines": [["brocade", 4, "drawloom", "hand"], ["silk_cloth", 2, "loom", "hand"]]},
	"xa_reeling_house": {"kind": "works", "acts": ["WORK"], "hours": [6, 18], "lines": [["silk", 4, "reel", "hand"]]},
	"xa_tea_factory": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tea"], "lines": [["tea", 4, "tea_works", "hand"]]},
	# (saffron is picked and dried where it grows, 400 hours a kilo in the registry's field: the house grades and sells it)
	"xa_saffron_house": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 3, "shop": ["saffron"]},
	"xa_fermentary": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["cacao"], "lines": [["cacao", 4, "cacao_press", "hand"]]},
	"xa_caravanserai": {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6, "store": true, "shop": ["grain", "tea", "salt"]},
	"xa_serai": {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK"], "hours": [0, 24], "posts": 4, "store": true, "shop": ["grain", "fruit"]},
	"xa_grand_bath": {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 3},
	"xa_bath": {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 2},
	"xa_grand_temple": {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 4},
	"xa_garden": {"kind": "shade", "acts": ["SOCIALIZE", "RELAX", "BUY"], "hours": [0, 24], "outdoor": true, "shop": ["fruit", "honey"], "lines": [["orchard", 2, "field", "hand"], ["hives", 1, "apiary", "hand"]]},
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
## the places as KTownPlaces records (RECONCILE step 5): the acts and hours asked of them, the standing slots dealt at
## them with the town-wide stand grid (no two people within 0.7 m), and the beds dealt to the homes
var places_reg = KTownPlaces.new(places, place_ids)
## the street graph (krator/sim/town/ktown_walk.gd, 28 m cells): a node's tag "isle" on the islet (its own dry piece),
## "main" on the mainland, "way" for the golden way's own (_nav_climb): only who is inside it sets out from them
var walk = KTownWalk.new(28.0)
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
## the furnished rooms' seats (krator/kseats.gd; erewhon.gd sets them once the interiors are in), and the acts sat for in a
## furnished room with what each is sat for (Esper's table: RECONCILE step 7b, C10)
const KSeats := preload("res://krator/kseats.gd")
const SEAT_FOR := {"EAT": "eat", "DRINK": "drink", "SOCIALIZE": "social", "RELAX": "relax"}
var seats: RefCounted = null
var _mps := 0.5                   # sim minutes a real second, smoothed while the clock goes: the pace of sitting down


func _h(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0xFFFFFF)


func setup_simulation(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D, p_water_root: Node3D = null) -> void:
	for st: Array in setup_steps(p_town, p_ground, day, hour, p_crowd, p_water_root):
		run_step(st)


## one step of the setup, timed: the longest of its name in metrics["step_ms"], and its total in metrics["ms_<total>"]
func run_step(st: Array) -> void:
	var t := Time.get_ticks_usec()
	(st[1] as Callable).call()
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	var by: Dictionary = metrics.get_or_add("step_ms", {})
	by[st[0]] = maxf(float(by.get(st[0], 0.0)), ms)
	metrics["ms_" + str(st[2])] = float(metrics.get("ms_" + str(st[2]), 0.0)) + ms


## the setup as [name, call, total] in order (as es_sim_layer.gd's): run at once by setup_simulation, or a few a frame where
## the town comes up beside the player. Lots and homes are taken LOTS_N a step: the same steps give the same town either way
const LOTS_N := 8
func setup_steps(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D, p_water_root: Node3D = null) -> Array:
	town = p_town
	ground = p_ground
	laid = town.get("laid")
	gmeta = ground.get("meta")
	crowd = p_crowd
	water_root = p_water_root
	var out: Array = [
		["climate", func() -> void:
			climate = EsperClimate.new()
			var gpx: Array = gmeta.get("px", [841.0, 1507.9])
			metrics["climate_loaded"] = climate.load_region(float(gpx[0]), float(gpx[1])), "climate"],
		# (what is drawn underfoot: a town built of its own pieces on its own drawn ground has it; Erehwon City in the open world has not)
		["footing", func() -> void:
			if town.has_method("_plan_lots") and ground.has_method("drawn_at"):
				footing = KTownFooting.new(town, ground), "nav"],
		["nav", _build_nav, "nav"],
	]
	var lots: Array = laid.get("lots", [])
	var n_places := lots.size()
	for k in range(0, lots.size(), LOTS_N):
		out.append(["lots", func() -> void:
			for i in range(k, mini(k + LOTS_N, lots.size())):
				_register_lot(lots[i] as Dictionary), "people"])
	out.append(["gathering", _register_gathering, "people"])
	out.append(["containers_open", _containers_open, "people"])
	for k in range(0, n_places, LOTS_N):
		out.append(["containers", func() -> void:
			for i in range(k, mini(k + LOTS_N, n_places)):
				_lay_place(str(place_ids[i])), "people"])
	out.append(["keeps", func() -> void:
		for i in range(n_places, place_ids.size()):
			_lay_place(str(place_ids[i]))
		_index_stores()
		_set_keeps(), "people"])
	out.append(["people_open", _people_open, "people"])
	for k in range(0, n_places, LOTS_N * 4):
		out.append(["people", func() -> void:
			for i in range(k, mini(k + LOTS_N * 4, n_places)):
				_people_of(str(place_ids[i])), "people"])
	out.append(["posts", _people_close, "people"])
	out.append(["stocks", _seed_stocks, "people"])
	out.append(["accounts", _open_money, "people"])
	out.append(["goods", _register_goods, "people"])
	out.append(["ledger", reset_ledger, "people"])
	out.append(["clock", func() -> void:
		clock_min = day * 1440.0 + hour * 60.0
		_last_hour_bucket = int(clock_min / 60.0)
		_last_day_bucket = int(clock_min / 1440.0), "warm"])
	out.append(["warm", _warm, "warm"])
	out.append(["caravans", func() -> void:
		_setup_caravans()
		_spawn_due_caravans(true), "warm"])
	out.append(["last", func() -> void:
		_setup_watercraft()
		_configure_pool()
		metrics["population"] = citizens.size(), "warm"])
	return out


## every citizen given a task for now
func _warm() -> void:
	for c_v: Variant in citizens:
		_choose_task(c_v as Dictionary)


# ---------------------------------------------------------------------------------------------------------- Navigation
static func _v3(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


## a node's place on the flat
func nav_pt(i: int) -> Vector2:
	var v: Vector3 = walk.pos[i]
	return Vector2(v.x, v.z)


static func _side(p: Vector2) -> String:
	return "isle" if p.y < -300.0 else "main"


## (a town of its own ground sets these before the setup: the opening treasury and what the governor holds of each good)
var opening_treasury := 2400.0
var govern_cfg: Dictionary = GOVERN
var govern_policy: Dictionary = GOVERN_POLICY


func _build_nav() -> void:
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var P: Array = []
		for q: Variant in (w["pts"] as Array):
			P.append(Vector3(float((q as Array)[0]), 0.0, float((q as Array)[1])))
		var ids: Array = walk.add_line(P, 14.0, 3.0)
		for i: int in ids:
			walk.set_tag(i, _side(nav_pt(i)))
	# Connect mainland street endpoints/components robustly so zero mainland routes fail
	for i in range(walk.size()):
		if walk.tag[i] == "isle":
			continue   # islet stays its own dry component
		for j: int in walk.around(walk.pos[i], 56.0):
			if j > i and walk.tag[j] != "isle" and _open(nav_pt(i), nav_pt(j)):
				walk.link(i, j)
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
			var at: int = walk.within(_v3(p), 0.5)
			if at < 0:
				at = walk.add(_v3(p), "way")
			walk.link(last, at)                 # (nothing for the first of a line)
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
	if way != null and bool(way.call("holds", p)):
		return walk.nearest(_v3(p), ["way"])
	var side := _side(p)
	var first: int = walk.nearest(_v3(p), [side])
	if first < 0 or _open(p, nav_pt(first)):
		return first
	var near: Array = Array(walk.around(_v3(p), 200.0)).filter(func(i: int) -> bool: return walk.tag[i] == side)
	near.sort_custom(func(a: int, b: int) -> bool: return nav_pt(a).distance_squared_to(p) < nav_pt(b).distance_squared_to(p))
	for i: int in near.slice(0, 16):
		if _open(p, nav_pt(i)):
			return i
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


# ---------------------------------------------------------------------------------------------------------- Places & People
func _lot_local(L: Dictionary, u: float, v: float) -> Vector2:
	var ry := float(L.get("ry", 0.0))
	var c := cos(ry)
	var s := sin(ry)
	return Vector2(float(L["x"]) + u * c + v * s, float(L["z"]) - u * s + v * c)


## what a lot is in the town's life: its ROLE row, a venue's by its lot id, a house for the rest
func _role_of(L: Dictionary) -> Dictionary:
	return VENUE_ROLE.get(str(L["id"]), ROLE.get(str(L["key"]), {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}))


func _register_lot(L: Dictionary) -> void:
	var key := str(L["key"])
	var r: Dictionary = _role_of(L)
	var out := bool(r.get("outdoor", false))
	# people set out from the door, and are seen there as the town opens. A few are in the rill, a wall or a stair: the nearest
	# place to stand (a place in the open has its door and its spots from _lay_spots)
	var door := _lot_local(L, 0.0, float(L.get("d", 10.0)) * 0.5 + 1.8)
	if not out:
		door = _standing(door)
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
	# the forecourt's standing spots: three rows of six before the door (KTownPlaces deals a slot a person, the later
	# rounds in rings round them; with one row a crowded shop's rings ran past 12 m, its goods handed over that far). One that is
	# none (three lots have the rill before them) is the nearest that is one: they are indoors who are at it, but they set out from there
	var spots: Array = []
	for row in range(3):
		for si in range(6):
			spots.append(_standing(_lot_local(L, (float(si) - 2.5) * 1.6, float(L.get("d", 10.0)) * 0.5 + 2.4 + 1.2 * float(row)), spots))
	var id := str(L["id"])
	places[id] = {
		"id": id, "key": key, "kind": str(r["kind"]), "acts": r["acts"], "hours": r["hours"],
		"posts": int(r.get("posts", 0)), "outdoor": out,
		"shop": r.get("shop", []), "recipe": {}, "lines": [], "hold": [], "keep": (r.get("keep", {}) as Dictionary).duplicate(),
		"store": bool(r.get("store", false)),
		"door": door, "centre": cen, "drawn_beds": not fbeds.is_empty(), "beds": beds, "spots": spots, "taken": {},
		"residents": [], "workers": [], "stock": {}, "cash": 40.0, "lot": L,
		"is_isle": cen.y < -300.0,
	}
	place_ids.append(id)
	_place_lines(places[id], r.get("lines", []), r.has("posts"))


## the nearest place to stand to a point, clear of the points in `apart` (KTownFooting.stand); the point itself where nothing is known of
## what is drawn
func _standing(q: Vector2, apart: Array = []) -> Vector2:
	return footing.stand(q, NAN, 12.0, apart) if footing != null else q


func _register_gathering() -> void:
	# Add open Market Square & Great Caravan Halt gathering places (their spots: SPOTS)
	places["er.square"] = {
		"id": "er.square", "key": "er.square", "kind": "square", "acts": ["SOCIALIZE", "PLAY", "DRINK"],
		"hours": [0, 24], "posts": 0, "outdoor": true, "shop": [], "recipe": {}, "lines": [], "hold": [], "store": false,
		"door": Vector2(0.0, 42.0), "centre": Vector2(0.0, 42.0), "beds": [],
		"spots": [], "taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 0.0, "is_isle": false,
	}
	place_ids.append("er.square")
	places["er.halt"] = {
		"id": "er.halt", "key": "er.halt", "kind": "halt", "acts": ["WORK", "SOCIALIZE"],
		"hours": [0, 24], "posts": 4, "outdoor": true, "shop": [], "recipe": {}, "lines": [], "hold": [], "store": false,
		"door": Vector2(-320.0, 145.0), "centre": Vector2(-320.0, 145.0), "beds": [],
		"spots": [], "taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 0.0, "is_isle": false,
	}
	place_ids.append("er.halt")
	for id: String in place_ids:
		if bool(places[id]["outdoor"]):
			_lay_spots(places[id])
	_house_the_way()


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


## a works' lines from the registry (KTownLines.place): read, gated by the polity's techs, its posts theirs when it names
## none; `recipe` the governor's view of the works
var _reg: RefCounted = null
var _techs: Array = []
func _place_lines(p: Dictionary, specs: Array, posts_given: bool) -> void:
	if specs.is_empty():
		return
	if _reg == null:
		_reg = KTownRegistry.shared()
		_techs = _reg.call("techs", POLITY)
	var got: Dictionary = KTownLines.place(_reg, {"region": POLITY, "techs": _techs}, specs)
	for why: String in got["refused"]:
		push_warning("erewhon: %s cannot run %s" % [p["id"], why])
		metrics["gate_refused"] = (metrics.get("gate_refused", []) as Array) + ["%s:%s" % [p["id"], why]]
	p["lines"] = got["lines"]
	if not posts_given:
		p["posts"] = int(got["posts"])
	p["recipe"] = {"in": got["in"], "out": got["out"]}


## what each place keeps by it, which the porters fill (_plan_jobs): a works a day and a half of its inputs, a shop its
## wares; all of it within 0.7 of what its containers hold
const KEEP_HOURS := 14.0
const KEEP_FOOD := 120.0
const KEEP_WARE := 12.0
## the isle's food at its landing, some four days of it (the boat's to fill, _tick_ferry: no porter crosses the water)
const ISLE_KEEP := {"grain": 120.0, "fruit": 40.0, "fish": 40.0}
func _set_keeps() -> void:
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if float(p.get("cap_kg", 0.0)) <= 0.0:
			p["keep"] = {}
			continue
		var keep: Dictionary = p["keep"]
		for g: String in ((p["recipe"] as Dictionary).get("in", {}) as Dictionary):
			if g != "water":
				keep[g] = float(p["recipe"]["in"][g]) * KEEP_HOURS
		for g2: String in (p["shop"] as Array):
			# (a works sells what it makes from its own floor)
			if not ((p["recipe"] as Dictionary).get("out", {}) as Dictionary).has(g2):
				keep[g2] = KEEP_FOOD if FOOD.has(g2) else (0.5 if g2 == "saffron" else (2.0 if g2 in ["silk", "brocade"] else KEEP_WARE))
		if str(p["key"]) == "xa_ghat":
			keep.clear()
			if bool(p.get("is_isle", false)):
				keep.merge(ISLE_KEEP)
		var kg := 0.0
		var m3 := 0.0
		for g3: String in keep:
			kg += float(keep[g3])
			m3 += float(keep[g3]) / float(ErGoods.KG_M3[g3])
		var f := minf(1.0, 0.7 * minf(float(p["cap_kg"]) / maxf(kg, 1e-6), float(p["cap_m3"]) / maxf(m3, 1e-9)))
		for g4: String in keep:
			keep[g4] = float(keep[g4]) * f


## each place that keeps goods holds them in drawn containers (er_goods.gd: its room's chests, bins and barrels and the
## store pieces laid along its free walls; the quay's and the racks' on their lots): its room is what they hold (I4)
var _drawn_y := {}
func _containers_open() -> void:
	metrics["store_pieces_laid"] = 0
	# (each lot at the height the town draws it, its footing over the ground: the laid plan's y is its middle's ground,
	# up to 2.8 m off on a slope, and a piece seated by it stood under a teahouse's floor or a citadel's rooms)
	_drawn_y = {}
	if town != null and town.has_method("_plan_lots"):
		for DL_v: Variant in (town.call("_plan_lots") as Array):
			_drawn_y[str((DL_v as Dictionary).get("id", ""))] = float((DL_v as Dictionary).get("y", 0.0))


func _lay_place(id: String) -> void:
	var p: Dictionary = places[id]
	if not p.has("lot"):
		p["containers"] = []
		p["cap_kg"] = 0.0
		p["cap_m3"] = 0.0
		return
	var Lc: Dictionary = p["lot"]
	if _drawn_y.has(str(Lc.get("id", ""))):
		Lc = Lc.duplicate()
		Lc["y"] = _drawn_y[str(Lc.get("id", ""))]
	var recs: Array = ErGoods.containers(Lc, str(p["kind"]) if _keeps(p) else "", bool(p["outdoor"]), ground)
	var kg := 0.0
	var m3 := 0.0
	for r_v: Variant in recs:
		kg += float((r_v as Dictionary)["kg"])
		m3 += float((r_v as Dictionary)["m3"])
		if bool((r_v as Dictionary)["laid"]):
			metrics["store_pieces_laid"] += 1
	p["containers"] = recs
	p["cap_kg"] = kg
	p["cap_m3"] = m3


## the places with containers, in place_ids' order: nothing else ever holds stock, so a search for goods reads only these
var stock_ids: Array = []
func _index_stores() -> void:
	stock_ids.clear()
	for id: String in place_ids:
		if float((places[id] as Dictionary).get("cap_kg", 0.0)) > 0.0:
			stock_ids.append(id)


## a place that keeps goods: a shop, a store, a works
func _keeps(p: Dictionary) -> bool:
	return bool(p.get("store", false)) or not (p.get("shop", []) as Array).is_empty() or not (p.get("lines", []) as Array).is_empty()


## the same asked of a ROLE row (er_interiors.gd lays the store pieces of the places that keep goods)
static func role_keeps(role: Dictionary) -> bool:
	return bool(role.get("store", false)) or not (role.get("shop", []) as Array).is_empty() or not (role.get("lines", []) as Array).is_empty()


## the room a place's containers have left for a good (kg)
func room_for(p: Dictionary, g: String) -> float:
	var r: float = KTownStore.room_for(p, g, ErGoods.KG_M3)
	if not (p.get("hold", []) as Array).is_empty():   # (the batches waiting in its vats fill it too)
		var hv := KTownWork.hold_held(p["hold"], ErGoods.KG_M3)
		r = maxf(0.0, r - maxf(hv.x, hv.y * float(ErGoods.KG_M3[g])))
	return r


## what a place holds now, kg and m3
func held(pid: String) -> Vector2:
	var h: Vector2 = KTownStore.held(places[pid], ErGoods.KG_M3)
	if not ((places[pid] as Dictionary).get("hold", []) as Array).is_empty():
		h += KTownWork.hold_held(places[pid]["hold"], ErGoods.KG_M3)
	return h


## kg of a good into a place's containers -> what fitted (the rest is the caller's, never written)
func _put(p: Dictionary, g: String, kg: float) -> float:
	var got: float = KTownStore.put(p, g, minf(kg, room_for(p, g)), ErGoods.KG_M3)
	if got < kg - 1e-6:
		metrics["over_room"] = float(metrics.get("over_room", 0.0)) + kg - got
	return got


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


var _works := {false: [], true: []}      # the posts to deal (an entry a post), the mainland's and the isle's
var _lot_n := {}                          # home -> how many live there
var _bed_at: Array = []
func _people_open() -> void:
	var mainland_works: Array = _works[false]
	var isle_works: Array = _works[true]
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
	var lot_n: Dictionary = _lot_n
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

	# the beds by home (KTownPlaces: one bed a sleeper, dealt in the order the furnishing plan lays them)
	var bed_home: Array = []
	var bed_at: Array = _bed_at
	for id_b: String in place_ids:
		for b_v: Variant in (places[id_b] as Dictionary)["beds"]:
			bed_home.append(id_b)
			bed_at.append(b_v)
	places_reg.beds_open(bed_home)


## a home's household and its people, a bed each
func _people_of(id: String) -> void:
	var p: Dictionary = places[id]
	if not p.has("lot"):
		return
	var L: Dictionary = p["lot"]
	var n := int(_lot_n.get(id, 0))
	if n <= 0 or (p["beds"] as Array).is_empty():
		return
	var is_isle := bool(p.get("is_isle", false))
	var ci := citizens.size()
	var hh := {
		"id": "hh.%d" % households.size(),
		"home": id,
		"members": [],
		"pantry": {"grain": 10.0, "fish": 6.0, "fruit": 6.0, "water": 20.0},
		"purse": 45.0 + 40.0 * _h(ci, 7),
		"surname": ["Qorban", "Salim", "Vardhaman", "Tashkent", "Miras", "Kiran", "Oidong", "Shamsi"][households.size() % 8],
	}
	households.append(hh)
	_hh_by[str(hh["id"])] = hh
	for k in range(n):
		var age := "child" if k >= 2 and _h(ci, 1) < 0.35 else ("elder" if k >= 2 and _h(ci, 2) < 0.15 else "adult")
		var tier := _tier_for_place(p, ci)
		var w := ""             # (dealt below, once everyone is housed)
		var c := {
			"id": "er.cit.%d" % ci,
			"home": id,
			"hh": hh["id"],
			"bed": _bed_at[places_reg.bed_take(id)],   # (n is at most the house's beds: lot_n above)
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


func _people_close() -> void:
	var isle_works: Array = _works[true]
	var isle_free: Array = isle_works.duplicate()
	var iwi := 0
	# the posts, dealt shortest walk first over the whole town (RECONCILE step 2: at the one pace a walk across the city
	# takes hours; posts were dealt in list order, which sent some a kilometre to work)
	_deal_posts(false, _works[false])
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
const STORE_SEED := {"grain": 400.0, "salt": 40.0, "tea": 20.0, "cacao": 20.0, "pottery": 20.0, "mats": 10.0, "silk": 3.0, "saffron": 0.2}
## what the works work up, in the warehouses and the serais at the start
const RAW_SEED := {"iron": 20.0, "timber": 10.0, "charcoal": 20.0, "fuelwood": 80.0, "cacao-pods": 150.0, "tea-leaf": 50.0,
	"cocoons": 20.0, "cloth": 40.0, "dye-tropical": 3.0}


## the opening stocks, into the containers (what does not fit is not there): what each place keeps (_set_keeps), then the
## stores' own, then a works' first wares
func _seed_stocks() -> void:
	money["treasury"] = opening_treasury
	for id: String in place_ids:
		var p: Dictionary = places[id]
		for gk: String in (p["keep"] as Dictionary):
			KTownStore.put(p, gk, float(p["keep"][gk]), ErGoods.KG_M3)
		if bool(p.get("store", false)):
			for gs: String in STORE_SEED:
				KTownStore.put(p, gs, float(STORE_SEED[gs]), ErGoods.KG_M3)
			if str(p["key"]) in ["xa_warehouse", "xa_harbour_warehouse", "xa_caravanserai", "xa_serai"]:
				for gr: String in RAW_SEED:
					KTownStore.put(p, gr, float(RAW_SEED[gr]), ErGoods.KG_M3)
		for l_v: Variant in (p["lines"] as Array):
			var rc: Dictionary = (l_v as Dictionary)["rc"]
			if (rc["in"] as Dictionary).has("silk"):
				KTownStore.put(p, "gold", 0.2, ErGoods.KG_M3)   # (the brocade's thread: 2 g a kilo, locked in the loom house)
			for go: String in (rc["out"] as Dictionary):
				KTownStore.put(p, go, float((l_v as Dictionary)["nominal"]) * float(rc["out"][go]) * 9.0, ErGoods.KG_M3)
	books = KTownBooks.new()
	governor = KTownGovern.new(govern_cfg)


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
	for g_f: String in (ferry["cargo"] as Dictionary):
		tot[g_f] = float(tot.get(g_f, 0.0)) + float(ferry["cargo"][g_f])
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
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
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
	KTownMoney.open_account(kmoney, {"id": TREASURY, "owner": "erewhon:council", "kind": "treasury", "currency": CURRENCY, "settlement": "erewhon",
		"name": "the treasury of Erewhon"}, float(money["treasury"]))
	for id: String in place_ids:
		var p: Dictionary = places[id]
		KTownMoney.open_account(kmoney, {"id": _acct_place(p), "owner": id, "owned_by": TREASURY, "kind": "workplace", "currency": CURRENCY,
			"settlement": "erewhon", "name": id}, float(p["cash"]))
	for hh: Dictionary in households:
		KTownMoney.open_account(kmoney, {"id": _acct_hh(hh), "owner": str(hh["id"]), "kind": "household", "currency": CURRENCY,
			"settlement": "erewhon", "name": "the house of %s" % str(hh["surname"])}, float(hh["purse"]))
	KTownMoney.open_account(kmoney, {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"}, PLAYER_PURSE)
	for id2: String in kmoney.get("order"):
		_mirror(id2)
	kmoney.call("open_books")


## the goods' rows in the item book every town shares (KItems, so on the main thread; the accounts are the town's own)
func _register_goods() -> void:
	var specs := {}
	for g: String in PRICE:
		specs["er_" + g] = {"label": g.replace("_", " ").capitalize(), "unit_kg": 1.0, "food": FOOD.has(g), "stack": 50}
	KItems.register_goods(specs)


## pay as much of `amount` as `from` holds -> what was paid; both mirrors set from the balances
func _pay(from: String, to: String, amount: float, why: String) -> float:
	var k: float = KTownMoney.pay(kmoney, from, to, amount, why)
	if kmoney != null and from != to:
		_mirror(from)
		_mirror(to)
	return k


## an account's balance written into the field the sim reads for it
func _mirror(id: String) -> void:
	var v: float = KTownMoney.balance(kmoney, id)
	if id == TREASURY:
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


## M1's mirror check: each field the sim reads equal to its account's balance (a write past `_pay` shows here)
func money_mirror_off() -> Array:
	if kmoney == null:
		return []
	var pairs: Array = [[TREASURY, float(money["treasury"])]]
	for id: String in place_ids:
		pairs.append([_acct_place(places[id]), float((places[id] as Dictionary)["cash"])])
	for hh: Dictionary in households:
		pairs.append([_acct_hh(hh), float(hh["purse"])])
	return KTownMoney.mirror_off(kmoney, pairs)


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


## the goods' running ledger is KTownBooks' (kept by good, opened on what the town holds: _sum_goods has every good)
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")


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


## the goods' residuals (KTownBooks.ledger_residuals, each row's "error" its size) and the qud's
func get_ledger_report() -> Dictionary:
	var gr: Dictionary = KTownBooks.ledger_residuals(GOODS, KTownBooks.by_good(ledger), _sum_goods())
	var rows: Dictionary = gr["rows"]
	var max_err: float = float(gr["max_abs_residual"])
	for g: String in GOODS:
		(rows[g] as Dictionary)["error"] = absf(float((rows[g] as Dictionary)["residual"]))
	var exp_m: float = float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"])
	var act_m := _sum_money()
	var m_err := absf(exp_m - act_m)
	max_err = maxf(max_err, m_err)
	rows["qud"] = {"opening": money["opening"], "imported": money["imported"], "exported": money["exported"], "closing": act_m, "error": m_err}
	return {"ok": max_err <= 0.05, "max_err": max_err, "rows": rows}


# ---------------------------------------------------------------------------------------------------------- Daily Loop
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


var _hh_by := {}                  # household id -> its record
func _hh(c: Dictionary) -> Dictionary:
	return _hh_by.get(str(c["hh"]), households[0])


func _store_for(g: String) -> Dictionary:
	for id: String in stock_ids:
		var p: Dictionary = places[id]
		if bool(p.get("store", false)) and float((p["stock"] as Dictionary).get(g, 0.0)) > 0.0:
			return p
	for id: String in stock_ids:
		var p2: Dictionary = places[id]
		if (p2.get("shop", []) as Array).has(g):
			return p2
	return {}


## the mainland store or shop nearest where `c` stands with at least a meal of any food in stock
func _food_near(c: Dictionary) -> Dictionary:
	var at: Vector2 = c["spot"] as Vector2
	var best: Dictionary = {}
	var bd := INF
	for id: String in stock_ids:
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


## Erewhon's chain of choice (KTownTask, RECONCILE step 7): its own order (the meal before the drink, as it always ran),
## each step a gate and Erewhon's policy for it; the everyday acts take the one table's minutes (KGamePace.ACT_MIN)
const TASK_ORDER := ["night", "eat", "drink", "work", "social"]
## a meter under this sends one to eat or drink (Erewhon's, against KTownNeeds.LOW's 0.35)
const NEED_LOW := 0.45
## a sleep is taken in stretches, the chain asked again after each (not an everyday act: SLEEP has no row in the table)
const SLEEP_STRETCH_MIN := 75.0
var _task_chain: Dictionary = {}


func _build_task_chain() -> void:
	_task_chain = KTownTask.chain({
		"night": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool:
				return bool(t["night"]) or float((t["n"] as Dictionary)["sleep"]) < 0.25,
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task(str(c["home"]), "SLEEP", SLEEP_STRETCH_MIN)),
		"eat": KTownTask.meal_step(KTownNeeds.meal_policy("meter", {"below": NEED_LOW}), _task_eat),
		"drink": KTownTask.need_step("drink", func(c: Dictionary, _t: Dictionary) -> Dictionary:
				return KTownTask.act(str(c["home"]), "DRINK"), NEED_LOW),
		"work": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(c["age"]) == "adult" and str(c["work"]) != "" and float(t["h"]) >= 6.5 and float(t["h"]) < 18.5,
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(str(c["work"]), "WORK")),
		"social": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return not bool(c.get("is_isle", false)) and float((t["n"] as Dictionary)["social"]) < 0.55,
			_task_social),
	}, TASK_ORDER, func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(str(c["home"]), "RELAX"))


func _choose_task(c: Dictionary) -> void:
	if _task_chain.is_empty():
		_build_task_chain()
	var h := _hour_of(clock_min)
	var ctx := {"now": clock_min, "h": h, "n": c["needs"], "night": KTownTask.is_night(h, 22.0, 5.5)}
	var t := KTownTask.settle(KTownTask.choose(_task_chain, c, ctx), func(id: String) -> bool: return places.has(id), str(c["home"]))
	_assign(c, str(t["dest"]), str(t["act"]), float(t["dur"]))


## Erewhon's "where to eat": at home from the pantry or a bag; with food on its way from one of the house, waiting for it
## at home; else at the nearest store or shop on its own shore with a meal's food in stock (RECONCILE step 2: it was the
## first store in the list, a 90-minute walk for half the town); an isle house with none there waits at home
func _task_eat(c: Dictionary, _t: Dictionary) -> Dictionary:
	var pt: Dictionary = _hh(c)["pantry"]
	var bag0: Dictionary = c.get("bag", {})
	for g: String in FOOD:
		if float(pt.get(g, 0.0)) >= MEAL or float(bag0.get(g, 0.0)) >= MEAL:
			return KTownTask.act(str(c["home"]), "EAT")
	if _food_coming(c):
		# one of the house is at the market or bringing it home: the rest wait for it at home, not all walk there
		return KTownTask.act(str(c["home"]), "RELAX")
	var st := _food_near(c)
	if not bool(c.get("is_isle", false)) or bool(st.get("is_isle", false)):
		return KTownTask.act(str(st.get("id", c["home"])), "BUY")
	return KTownTask.act(str(c["home"]), "RELAX")


## company at the nearest open place that keeps it, within SOCIAL_WALK_MIN's walk by the streets (RECONCILE step 2: every
## citizen went to the square, which at the one pace is two hours' walk from the citadel); none, and the chain goes on
func _task_social(c: Dictionary, t: Dictionary) -> Dictionary:
	var pick := _nearest_social(c, float(t["h"]))
	return {} if pick == "" else KTownTask.act(pick, "SOCIALIZE")


## company is sought no farther than this walk, game minutes (at the one pace about 190 m; it was 60, and the walk to
## company and home again was the largest share of the town's walking)
const SOCIAL_WALK_MIN := 45.0


## the open mainland place nearest where `c` stands that keeps company (SOCIALIZE), within SOCIAL_WALK_MIN; "" if none
## (KTownPlaces: the places for the act, open at the hour). One whose spots are laid by hand (_lay_spots) only while one of them is free
func _nearest_social(c: Dictionary, h: float) -> String:
	var at: Vector2 = c["spot"] as Vector2
	var best := ""
	var bd := SOCIAL_WALK_MIN * WALK_M_MIN / 1.3
	for id: String in places_reg.by_act("SOCIALIZE", ["house"]):
		var p: Dictionary = places[id]
		if bool(p.get("is_isle", false)) or not places_reg.open_at(id, h) or (p.has("others_from") and not KTownPlaces.room(p, int(p["others_from"]))):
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
	var was_moving: bool = clock_min < float(c.get("t1", 0.0))
	# sat, and the next task is sitting in the same room (a drink after the meal, the talk going on): the sitter keeps the
	# seat, the task's end moved on (its walk and arrival kept, so the sit-down is not played again)
	if c.has("seat") and seats != null and not was_moving and not (at is Vector2) and str(c["place"]) == dest and SEAT_FOR.has(act):
		c["act"] = act
		c["seat_for"] = str(SEAT_FOR[act])
		c["task_end"] = clock_min + dur
		c.erase("rise")
		return
	# a seat held is given back; one sat in is got up from first (the walk waits while the sitter stands)
	var rise_min := 0.0
	c.erase("rise")
	if c.has("seat"):
		if seats != null:
			if not was_moving:
				rise_min = (KSeats.UP_S + KSeats.SWAP_S * 0.5) * _mps
				c["rise"] = {"id": str(c["seat"]), "purpose": str(c.get("seat_for", "relax")), "from": clock_min, "until": clock_min + rise_min}
			seats.call("release", str(c["id"]))
		c.erase("seat")
	# the slot it held where it was given back; a sleeper goes to its bed, a hand with a load to its beast, the rest to the
	# lowest free slot at the place whose stand clashes with nobody's (KTownPlaces: the spots, then rings round them; it
	# was spots[seed % n], and everyone dealt the same spot stood in one)
	if c.has("slot"):
		KTownPlaces.release_slot(places.get(str(c["place"]), {}), int(c["slot"]))
		c.erase("slot")
	if c.has("stand_key"):
		places_reg.stand_release(str(c["id"]), c["stand_key"])
		c.erase("stand_key")
	var target: Vector2 = p["door"]
	# eating, drinking, talking or at ease in a furnished room: the best free seat there for it (at a table to eat, by
	# others to talk, a backed seat by the fire to rest), the target the spot it sits down from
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
		target = at                             # (a spot of its own: a hand bringing a load to the caravan's lead beast)
	elif act == "SLEEP" or act == "REST":
		target = c["bed"]
	elif not (p["spots"] as Array).is_empty():
		# (at a place whose spots are laid by hand those of its work come first, then one for each who lives there, then the others')
		var first := 0
		if act != "WORK":
			first = int(p.get("work_spots", 0)) if dest == str(c["home"]) else int(p.get("others_from", 0))
		var got: Array = places_reg.take_slot(p, str(c["id"]), true, 4000, first)
		target = got[1]
		c["slot"] = int(got[0])
		# (how far round its spots the farthest slot was dealt: the rings are 1.1 m apart)
		var ring: int = int(got[0]) / (p["spots"] as Array).size()
		if ring > int(metrics.get("slot_ring_max", 0)):
			metrics["slot_ring_max"] = ring
			metrics["slot_ring_at"] = "%s (%s, %s)" % [dest, str(p["key"]), act]
		# (one on a ring in the open may be in the water or a wall: the nearest place to stand, if nobody has it)
		if ring > 0 and bool(p["outdoor"]):
			var firm := _standing(target)
			if not places_reg.stand_clash(firm, str(c["id"])):
				target = firm
	# (a building by its door; so a garden, its spots each side of a terrace's wall, when it says "by_door")
	var by_door: bool = not bool(p["outdoor"]) or bool(p.get("by_door", false))
	var route: Array = []
	var from: Dictionary = places.get(str(c["place"]), {}) if leave_by_door and not was_moving else {}
	if not from.is_empty() and str(from["id"]) == dest:
		route = [here]                          # (across the room, not out by the streets)
		by_door = true
	elif not from.is_empty() and (not bool(from["outdoor"]) or bool(from.get("by_door", false))):
		route = [here]
		route.append_array(find_route(from["door"], p["door"] if by_door else target))
	else:
		route = find_route(here, p["door"] if by_door else target)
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
	if bool(p["outdoor"]) and not act in UNSEEN:
		c["face"] = facing.at(p, target, int(c["seed"]), act)
	c["pos"] = target
	if c.has("slot") or c.has("seat"):
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)


## a shopper's bag: what one carries home from the market
const BAG_KG := 8.0
## the dole: a hungry house that cannot pay has this much food a trip from the treasury, which keeps DOLE_FLOOR back
const DOLE_KG := 3.0
const DOLE_FLOOR := 100.0


## enough of `c`'s household are on a BUY or carrying a bag with a meal in it: one shopper for every eight in the house (a
## bag feeds about that many a day; a barracks sends several)
func _food_coming(c: Dictionary) -> bool:
	var want: int = maxi(1, ceili(float((_hh(c)["members"] as Array).size()) / 8.0))
	var going := 0
	for oid: String in (_hh(c)["members"] as Array):
		if oid == str(c["id"]):
			continue
		var o: Dictionary = citizens[int(oid.get_slice(".", 2))]      # (er.cit.<its index>)
		var bag: Dictionary = o.get("bag", {})
		var fed := str(o["act"]) == "BUY"
		for g: String in FOOD:
			if float(bag.get(g, 0.0)) >= MEAL:
				fed = true
		if fed:
			going += 1
	return going >= want


func _bag_kg(c: Dictionary) -> float:
	return KTownCarry.load_kg(c.get("bag", {}))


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
			var p: Dictionary = places[c["place"]]
			var st: Dictionary = p["stock"]
			var bought := false
			# (the food it has most of first: in FOOD's order the town ate the caravan's grain while the lake's fish rotted)
			var by_most: Array = FOOD.duplicate()
			by_most.sort_custom(func(a: String, b: String) -> bool: return float(st.get(a, 0.0)) > float(st.get(b, 0.0)))
			for g: String in by_most:
				# (two meals a head for the house, 4 kg at least and a bag at most: the barracks' sixteen lived on one's 4 kg)
				var basket := maxf(4.0, 2.0 * MEAL * float((hh["members"] as Array).size()))
				var q := minf(minf(basket, BAG_KG - _bag_kg(c)), float(st.get(g, 0.0)))
				var price := maxf(float(PRICE[g]), 0.01)
				var own := minf(q, floorf(float(hh["purse"]) / price * 100.0) / 100.0)
				# (what the purse runs to, not the whole basket or nothing; a house whose purse runs to less than DOLE_KG has the
				# rest of that much at the treasury's cost, as Esper's reeve does: a house with no post has no other income)
				var dole := maxf(0.0, minf(minf(q, DOLE_KG) - own, (float(money["treasury"]) - DOLE_FLOOR) / price))
				q = own + dole
				if q >= MEAL:
					st[g] = float(st[g]) - q
					var bag2: Dictionary = c.get("bag", {})
					bag2[g] = float(bag2.get(g, 0.0)) + q          # (in the buyer's bag, at most BAG_KG: into the pantry at home)
					c["bag"] = bag2
					_pay(_acct_hh(hh), _acct_place(p), own * price, "food")
					if dole > 0.0:
						_pay(TREASURY, _acct_place(p), dole * price, "dole")
						metrics["dole_kg"] = float(metrics.get("dole_kg", 0.0)) + dole
						metrics["dole_qud"] = float(metrics.get("dole_qud", 0.0)) + dole * price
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


## the governor (krator/sim/town/ktown_govern.gd) over the works, and the most the town holds of what outruns its use
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}
var short := {}                  # good -> kg a works wanted and had not
const GOVERN := {"cover": 3.0, "least": {"fish": 150.0, "salted-fish": 40.0, "fruit": 40.0, "honey": 5.0, "beeswax": 1.0, "tools": 20.0,
	"tea": 60.0, "cacao": 60.0, "silk": 10.0, "brocade": 3.0, "silk-cloth": 3.0, "dyed-cloth": 40.0}}
const GOVERN_POLICY := {"fish": {"max": 700.0}}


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


## what the places (not the houses' pantries) and the hands with a load hold of every good
func _town_stock() -> Dictionary:
	var pos := {}
	for id: String in stock_ids:
		var st: Dictionary = (places[id] as Dictionary)["stock"]
		for g: String in st:
			pos[g] = float(pos.get(g, 0.0)) + float(st[g])
	for c: Dictionary in citizens:
		var ld: Dictionary = c.get("load", {})
		for g2: String in ld:
			pos[g2] = float(pos.get(g2, 0.0)) + float(ld[g2])
	for g_f: String in (ferry["cargo"] as Dictionary):
		pos[g_f] = float(pos.get(g_f, 0.0)) + float(ferry["cargo"][g_f])
	return pos


func _govern_hour() -> void:
	books.call("observe", clock_min, _books_totals())
	var works := {}
	for id: String in place_ids:
		if not ((places[id] as Dictionary)["recipe"] as Dictionary).is_empty():
			works[id] = places[id]["recipe"]
	var view := KTownLines.govern_view(works)
	var pos := _town_stock()
	gov_k = governor.call("look", clock_min, books, view[0], view[1], func(g: Variant) -> float: return float(pos.get(g, 0.0)), govern_policy)


## the hour's work, on the registry: first what has waited out its hold comes out, then each works' lines run for the hands
## at work there (KTownLines.run)
func _produce_hour() -> void:
	var now_h: float = clock_min / 60.0
	var present := KTownWork.present_by_place(citizens, clock_min)
	var left := {}
	var stock := _town_stock()
	for gp: String in govern_policy:
		left[gp] = maxf(0.0, float(govern_policy[gp]["max"]) - float(stock.get(gp, 0.0)))
	if not metrics.has("line_diag"):
		metrics["line_diag"] = {}
		metrics["batches"] = {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if (p["lines"] as Array).is_empty():
			continue
		_book_made(KTownLines.come_due(p, now_h))
		var hands: int = mini(int(present.get(id, 0)), int(p["posts"]))
		if hands <= 0:
			continue
		var r: Dictionary = KTownLines.run(p, hands, {"now_h": now_h, "k": KTownWork.rate(gov_k, id), "space": _work_space(p), "table": _reg.call("table"),
			"dens": ErGoods.KG_M3, "left": left, "short": short, "diag": metrics["line_diag"], "batches": metrics["batches"]})
		_book_made(r["made"])
		for g: String in r["used"]:
			_book("consumed", g, float(r["used"][g]))
		if bool(r["full"]):
			metrics["works_full_hours"] = int(metrics.get("works_full_hours", 0)) + 1


func _book_made(made: Dictionary) -> void:
	for g: String in made:
		_book("made", g, float(made[g]))
		if g != "water":
			metrics["produced"] = float(metrics["produced"]) + float(made[g])


## the light a works has (KTownWork.lit): an indoor works keeps its lamps lit (no lamp record yet, as Esper); outdoors, the day
func _work_space(p: Dictionary) -> Dictionary:
	if not bool(p["outdoor"]):
		return {"indoor": true, "windows": 1, "light": true, "night": false}
	var h := _hour_of(clock_min)
	return {"indoor": false, "light": false, "night": h < 6.0 or h >= 19.0}


# ---------------------------------------------------------------------------------------------------------- Porters
## the hands of the stores, the warehouses and the serais carry the town's goods, a load of HAUL_KG at a time, on the one
## book (KTownCarry, as Esper's): from where a good is to spare to the works that work it up and the shops that sell it


## what a place has of a good past what it keeps and what the book has promised out of it
func _spare(p: Dictionary, g: String) -> float:
	return float((p["stock"] as Dictionary).get(g, 0.0)) - float((p["keep"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, str(p["id"]), g)


## the mainland place with most of a good to spare ({} when none has any), other than `but`
func _source_for(g: String, but: String) -> Dictionary:
	var best: Dictionary = {}
	var bq := 0.05
	for id: String in stock_ids:
		var p: Dictionary = places[id]
		if id == but or bool(p.get("is_isle", false)) or not (p["stock"] as Dictionary).has(g):
			continue
		var q := _spare(p, g)
		if q > bq:
			bq = q
			best = p
	return best


## the hour's wants: each place under three quarters of its keep of a good, as many loads as fill it
func _plan_jobs() -> void:
	KTownCarry.reopen(book)
	for id: String in stock_ids:
		var p: Dictionary = places[id]
		if bool(p.get("is_isle", false)):
			continue
		for g: String in (p["keep"] as Dictionary):
			var keep: float = float(p["keep"][g])
			var coming: float = KTownCarry.coming_into(book, id, g)
			var have: float = float((p["stock"] as Dictionary).get(g, 0.0)) + coming
			if keep <= 0.0 or have >= keep * 0.75:
				continue
			var want: float = minf(keep - have, room_for(p, g) - coming)
			while want > 0.05:
				var src := _source_for(g, id)
				if src.is_empty():
					break
				var q: float = minf(minf(want, _spare(src, g)), HAUL_KG)
				KTownCarry.want(book, str(src["id"]), id, g, q, {"kind": "porter", "min_kg": 0.0, "job": true})
				want -= q


## a porter goes no farther than this for a load, metres by the streets (two hours' walk; 380 m straight was up to 720 by
## them): another store's hands are nearer the rest
const JOB_M := 515.0
var _way_m := {}                 # "from>to" -> metres by the streets, door to door


func _way(from_id: String, to_id: String) -> float:
	var k := from_id + ">" + to_id
	if not _way_m.has(k):
		var rt: Array = find_route(places[from_id]["door"], places[to_id]["door"])
		var m := 0.0
		for i in range(rt.size() - 1):
			m += (rt[i] as Vector2).distance_to(rt[i + 1])
		_way_m[k] = m
	return float(_way_m[k])


## a store's hand done with a stretch of work takes the nearest load wanted -> true when it is on its way
func _take_job(c: Dictionary) -> bool:
	if not bool((places[str(c["work"])] as Dictionary).get("store", false)) or not (c.get("load", {}) as Dictionary).is_empty():
		return false
	var h := _hour_of(clock_min)
	var n: Dictionary = c["needs"]
	if h < 6.5 or h >= 17.5 or float(n["eat"]) < NEED_LOW or float(n["drink"]) < NEED_LOW:
		return false
	var w: Dictionary = KTownCarry.claim(book, c["spot"], func(pid: String) -> Vector2: return places[pid]["door"], str(c["work"]), str(c["id"]), {},
		{"ok": func(w2: Dictionary) -> bool:
			return w2.has("job") and _way(str(c["work"]), str(w2["from"])) <= JOB_M})
	if w.is_empty():
		return false
	c["job"] = w
	_assign(c, str(w["from"]), "FETCH", 3.0)
	return true


## at the source: the load taken up -> true when it is on its way to where it is wanted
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


## at its end: the load into its containers; what does not fit goes back where it came from -> true when still carrying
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


## what the treasury buys of a good from a train (Esper's _import_want): up to IMPORT_DAYS of what the town used of it a day
## past what it made, or its places' keeps, whichever is more, less what they hold
const IMPORT_DAYS := 2.0
func _import_want(g: String) -> float:
	var rt: Dictionary = books.call("rate", g, clock_min, ["used", "made"])
	var use := maxf(0.0, float(rt.get("used", 0.0)) - float(rt.get("made", 0.0)))
	var floor_kg := 0.0
	for id: String in stock_ids:
		floor_kg += float(((places[id] as Dictionary)["keep"] as Dictionary).get(g, 0.0))
	return maxf(0.0, maxf(floor_kg * 1.3, IMPORT_DAYS * use) - float(_town_stock().get(g, 0.0)))


## the store nearest where a train halts: its goods are set down there
func _halt_store(cv: Dictionary) -> Dictionary:
	var end: Vector2 = (cv["route"] as Array)[-1]
	var best: Dictionary = {}
	for id: String in stock_ids:
		var p: Dictionary = places[id]
		if bool(p.get("store", false)) and float(p.get("cap_kg", 0.0)) > 0.0 and not bool(p.get("is_isle", false)):
			if best.is_empty() or end.distance_to(p["door"]) < end.distance_to(best["door"]):
				best = p
	return best


## the perishables of the places' stocks (not the households' larders) a night (krator/sim/town/ktown_spoil.gd, S1):
## fruit and fresh fish rot, the racks' salted fish and the grain keep well
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
## (fresh fish a quarter a night: it was 0.01, the racks' salted fish and the lake's under one name)
const SPOIL := {"fruit": 0.04, "fish": 0.25, "salted-fish": 0.004, "grain": 0.002, "tea-leaf": 0.08, "cacao-pods": 0.01}


func _end_of_day() -> void:
	var stores: Array = []
	for id_s: String in stock_ids:
		stores.append((places[id_s] as Dictionary)["stock"])
	var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
	for g_s: Variant in rot:
		_book("spoiled", str(g_s), float(rot[g_s]))
	# the tills' takings past a float of 40 to the treasury, then the wages: up to 2.8 a worker from what it holds over 400
	var tills: Array = []
	for id: String in place_ids:
		tills.append(_acct_place(places[id]))
	var earners: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["work"]) != "" and str(c["age"]) == "adult":
			earners.append(_acct_hh(_hh(c)))
	KTownMoney.day_close(kmoney, tills, TREASURY, earners, {"float": 40.0, "cap": 2.8, "reserve": 400.0}, _pay)


func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm := minf(SLICE_MIN, left)
		clock_min += dtm
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			KTownNeeds.drain(c["needs"], dtm, ASLEEP if str(c["act"]) == "SLEEP" else KTownNeeds.SPAN)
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
		_tick_ferry()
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


## what the Great Caravan brings each day, kg (its five pack beasts carry 2250): the lowlands' grain and the leaf, pods,
## cocoons and cloth of the Vale and the lake's towns; the town buys what it will use (_import_want), the rest goes on.
## And what it buys: the town's make
const CARAVAN_CARGO := {"grain": 1100.0, "cacao-pods": 420.0, "tea-leaf": 180.0, "fuelwood": 130.0, "cloth": 80.0, "cocoons": 50.0, "salt": 50.0,
	"iron": 30.0, "charcoal": 30.0, "pottery": 25.0, "mats": 15.0, "timber": 10.0, "dye-tropical": 5.0, "saffron": 0.5, "gold": 0.02}
const CARAVAN_BUYS := ["brocade", "silk-cloth", "tea", "cacao", "tools", "dyed-cloth", "silk", "salted-fish", "beeswax", "honey"]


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
	# the train is a carrier on the one book (KTownCarry, RECONCILE step 7): its packs' burden is its hold, its cargo the
	# carrier's load (the same Dictionary), the halt its port
	var cargo: Dictionary = CARAVAN_CARGO.duplicate()
	var cr := KTownCarry.carrier("caravan", id, {"cap_kg": KTownCarry.pack_cap(6, PACK_KG)})
	cr["load"] = cargo
	caravans.append({
		"id": id,
		"name": "Great Caravan Pack-Glyptodont Train",
		"glyptodonts": 6,
		"carrier": cr,
		"cargo": cargo,
		"buys": CARAVAN_BUYS,
		"purse": 600.0,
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
			(cv["cargo"] as Dictionary).clear()        # (the carrier's load: the same Dictionary)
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


## what the town buys of a train, set down in the store at the halt -> false when there is none there
func _trade_in(cv: Dictionary) -> bool:
	var store := _halt_store(cv)
	if store.is_empty():
		return false
	for g: String in (cv["cargo"] as Dictionary).keys():
		# (what the store's containers have room for, and the treasury can pay)
		var q := minf(minf(float((cv["cargo"] as Dictionary)[g]), room_for(store, g)), _import_want(g))
		var pay := minf(q * float(PRICE[g]) * 0.85, float(money["treasury"]))
		q = _put(store, g, pay / maxf(float(PRICE[g]) * 0.85, 0.01))
		(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary)[g]) - q
		_pay(TREASURY, _acct_cv(cv), q * float(PRICE[g]) * 0.85, "caravan goods")
	return true


## what the train buys of the town's make
func _trade_out(cv: Dictionary) -> void:
	# what it buys is carried to the halt by the hands at work where it is kept, HAUL_KG a hand, and paid for as it comes
	# aboard (_haul_done). Before, it went from the store into the packs at once, 400-500 m off (RECONCILE step 2a). Each
	# hand's load is a want on the one book (KTownCarry), from the store to the halt for this train, claimed by the hand
	var halt := _caravan_halt(cv)
	var cr: Dictionary = cv["carrier"]
	cr["ports"] = [halt]
	for g: String in (cv["buys"] as Array):
		# (from the place with most of it past what it keeps: a works' own hands carry its make)
		var src := _source_for(g, "")
		if src.is_empty() or halt == "":
			continue
		var q2 := minf(_spare(src, g) * 0.9, float(cv["purse"]) / maxf(float(PRICE[g]) * 1.1, 0.01) * 0.35)
		# (what the packs have room for: their burden less what is aboard and on its way to them)
		q2 = minf(q2, KTownCarry.room_of(cr, g) - _coming_aboard(cv))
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
			var w := KTownCarry.want(book, str(src["id"]), halt, g, q3, {"kind": "porter", "cv": str(cv["id"]), "min_kg": 0.0})
			w["by"] = str(c_h["id"])
			KTownCarry.take_up(w, q3)
			c_h["haul_want"] = str(w["key"])
			q2 -= q3
			# to a pack beast of the train as it stands at the halt (the hands spread along it)
			var n_b: int = maxi(1, int(cv.get("glyptodonts", 1)))
			var bp: Dictionary = _caravan_pose(cv, int(metrics.get("caravan_hauls", 0)) % n_b, float(cv["t_arrive"]))
			_assign(c_h, halt, "HAUL", 3.0, bp.get("pos", null))
			metrics["caravan_hauls"] = int(metrics.get("caravan_hauls", 0)) + 1


# ---------------------------------------------------------------------------------------------------------- the isle's boat
## the provision boat (2026-12-24: nothing carried food over the water, and the isle's houses ate their larders up in a
## week and starved with full purses): loaded at the harbour quay by a hand at work there when the isle's landing is
## short, it crosses at a lotus punt's pace, lands what the containers take, and comes back. {state: quay, out, isle or
## back; cargo {good: kg}; t0, t1 the leg's minutes}
var ferry := {"state": "quay", "cargo": {}, "t0": 0.0, "t1": 0.0, "from": "", "to": ""}
const FERRY_KG := 400.0
const FERRY_LEAST := 30.0            # (it does not cross for less)
const FERRY_MPS := 2.9
const FERRY_LAND_MIN := 20.0


func _ferry_ends() -> bool:
	if str(ferry["from"]) != "":
		return true
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["key"]) == "xa_harbour_quay" and not bool(p.get("is_isle", false)):
			ferry["from"] = id
		elif str(p["key"]) == "xa_ghat" and bool(p.get("is_isle", false)):
			ferry["to"] = id
	return str(ferry["from"]) != "" and str(ferry["to"]) != ""


## where the boat is now (the quay's middle, the isle's landing, or on the way between)
func ferry_pos() -> Vector2:
	if not _ferry_ends():
		return Vector2.ZERO
	var a: Vector2 = places[str(ferry["from"])]["centre"]
	var b: Vector2 = places[str(ferry["to"])]["door"]
	var u := clampf((clock_min - float(ferry["t0"])) / maxf(1.0, float(ferry["t1"]) - float(ferry["t0"])), 0.0, 1.0)
	match str(ferry["state"]):
		"out": return a.lerp(b, u)
		"isle": return b
		"back": return b.lerp(a, u)
	return a


func _ferry_leg(state: String, minutes: float) -> void:
	ferry["state"] = state
	ferry["t0"] = clock_min
	ferry["t1"] = clock_min + minutes


func _tick_ferry() -> void:
	if not _ferry_ends() or (str(ferry["state"]) != "quay" and clock_min < float(ferry["t1"])):
		return
	var quay: Dictionary = places[str(ferry["from"])]
	var isle: Dictionary = places[str(ferry["to"])]
	var cargo: Dictionary = ferry["cargo"]
	var cross: float = (quay["centre"] as Vector2).distance_to(isle["door"] as Vector2) / KGamePace.m_per_min(FERRY_MPS)
	match str(ferry["state"]):
		"quay":
			var h := _hour_of(clock_min)
			if h < 6.0 or h >= 17.0:
				return
			var load := {}
			var sum := KTownCarry.load_kg(cargo)
			for g: String in (isle["keep"] as Dictionary):
				var lack := float(isle["keep"][g]) - float((isle["stock"] as Dictionary).get(g, 0.0)) - float(cargo.get(g, 0.0))
				var q := minf(minf(lack, float((quay["stock"] as Dictionary).get(g, 0.0))), FERRY_KG - sum)
				if q > 0.5:
					load[g] = q
					sum += q
			if sum < FERRY_LEAST:
				return
			for c: Dictionary in citizens:
				if str(c["place"]) == str(quay["id"]) and str(c["act"]) == "WORK" and clock_min >= float(c["t1"]):
					for g2: String in load:
						cargo[g2] = float(cargo.get(g2, 0.0)) + float(KTownStore.take(quay, g2, float(load[g2])))
					metrics["ferry_trips"] = int(metrics.get("ferry_trips", 0)) + 1
					_ferry_leg("out", cross)
					return
		"out":
			for g3: String in cargo.keys():
				var got := _put(isle, g3, float(cargo[g3]))
				metrics["ferry_kg"] = float(metrics.get("ferry_kg", 0.0)) + got
				cargo[g3] = float(cargo[g3]) - got
				if float(cargo[g3]) <= 1e-6:
					cargo.erase(g3)
			_ferry_leg("isle", FERRY_LAND_MIN)
		"isle":
			_ferry_leg("back", cross)
		"back":
			_ferry_leg("quay", 0.0)      # (what did not land stays aboard for the next crossing)


## a hand's load carried to the caravan halt
const HAUL_KG := 30.0
## a pack glyptodont's burden: a beast of about two tonnes carries a fifth of its weight in its panniers; the train's
## lead beast carries the howdah, not packs (CARGO.md: a caravan holds what its beasts carry)
const PACK_KG := 450.0


## the one order book (KTownCarry, RECONCILE step 7): every load a hand carries to a train is a want on it
var book := KTownCarry.book()


func caravan_cap(cv: Dictionary) -> float:
	return float((cv["carrier"] as Dictionary)["cap_kg"])


func caravan_kg(cv: Dictionary) -> float:
	return KTownCarry.load_kg((cv["carrier"] as Dictionary)["load"])


## what the hands are carrying to a train now (the book's wants for it, taken up and not yet landed)
func _coming_aboard(cv: Dictionary) -> float:
	return KTownCarry.coming_to_carrier(book, "cv", str(cv["id"]))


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
	var w: Dictionary = KTownCarry.want_of(book, str(c.get("haul_want", "")))
	var back := {}
	for g: String in load:
		var q := float(load[g])
		if not cv.is_empty() and KTownCarry.room_of(cv["carrier"], g) >= q - 1e-6:
			var cost := minf(q * float(PRICE[g]) * 1.1, float(cv["purse"]))
			KTownCarry.load_add(cv["cargo"], g, q)          # (aboard: the carrier's load)
			if not w.is_empty():
				KTownCarry.landed(w, q)
			_pay(_acct_cv(cv), TREASURY, cost, "caravan buys")
		else:
			# (the caravan gone, or its packs full: the hand carries it back to the store it came from)
			back[g] = q
	# the want is done: landed, or what is left of it going back off the book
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
	"xa_quay": {"work": [[-5.5, 1.9], [0.4, 2.1], [7.2, 1.9], [3.7, 2.0], [-2.6, 2.0], [5.5, 2.0], [-7.4, 2.0], [-9.4, 2.0]], "rounds": [[10.2, 0.7, 4], [-10.4, -0.2, 4], [-2.2, -6.2, 4], [5.6, -6.6, 3]]},
	"xa_harbour_quay": {"work": [[-2.6, 1.6], [4.0, 1.2], [-9.6, 2.6], [9.4, 2.6], [0.6, 2.6], [13.2, 1.8]],
		"rounds": [[-12.6, 0.6, 3], [7.0, 0.2, 3], [1.0, -3.4, 4], [-13.4, -4.6, 4], [12.6, -3.4, 4], [-4.6, -6.4, 4]]},
	# on the lowest dry stair, at the water's edge
	"xa_ghat": {"work": [[-7.0, 1.2], [6.6, 1.2], [-2.6, 1.2], [2.4, 1.2]], "rounds": [[-4.0, -4.6, 2], [3.4, -4.6, 4], [-1.0, -8.2, 3]]},
	"xa_fish_racks": {"work": [[-3.3, -0.5], [0.6, -0.5], [-1.2, 3.1]], "rounds": [[2.8, 4.6, 3], [-5.0, 5.6, 2]]},
	"xa_garden": {"work": [[-6.6, -13.2], [6.6, -13.2], [9.8, -13.2]], "rounds": [[-12.6, 12.9, 4], [12.4, 12.9, 4], [-6.2, -9.9, 4], [6.2, -9.9, 4], [-12.0, -9.6, 3], [3.1, 12.9, 2], [-3.1, 12.9, 2]]},
	"xa_parterre": {"work": [[0.0, -2.3]], "rounds": [[-6.6, -2.8, 4], [6.6, -3.2, 4], [0.4, -7.4, 4]]},
}


static func pool_specs() -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	for k in range(int(BODIES.values().max())):      # (they are dressed one a frame: some of each rank come first)
		for tier: String in BODIES.keys():
			for body: String in (["mpfb_male", "mpfb_female"] if k < int(BODIES[tier]) else []):
				# (a woman's is not the colour of the man's beside her in the list)
				var tunic: Array = TUNICS[(k + (3 if body == "mpfb_female" else 0)) % TUNICS.size()] if tier == "town" else []
				specs.append({
					"_group_key": "%s/%s" % [tier, body],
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
	return specs


func _configure_pool() -> void:
	if crowd == null:
		return
	var specs := pool_specs()
	for i in range(specs.size()):
		_pool_groups[i] = str(specs[i]["_group_key"])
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
		for k: String in ["seat", "purpose", "sat_t", "rise_t"]:
			w.erase(k)                            # (still walking to the seat: drawn walking, not sat)
	return w


## the seats given (erewhon.gd, once the interiors are in): those already eating, drinking, talking or at ease in a
## furnished room, or on their way to one (their tasks set before there were seats), take a seat there: those there at
## once, from their standing slot; those on the way walk to it (Esper's seat_present)
func seat_present() -> int:
	if seats == null:
		return 0
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var act := str(c["act"])
		var p: Dictionary = places.get(str(c["place"]), {})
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
		var path: Array = c["path"]
		if clock_min < float(c["t1"]) and path.size() >= 2:
			# (on the way: the walk goes on from where it is now, by the rest of its route, and ends at the seat; its
			# arrival is timed again by the longer last leg, or it would snap the difference)
			var spd: float = float(c.get("speed", WALK_M_MIN))
			var s: float = (clock_min - float(c["t0"])) * spd
			var acc := 0.0
			var rest: Array = []
			for i in range(path.size() - 1):
				var a: Vector2 = path[i]
				var b: Vector2 = path[i + 1]
				var sl: float = a.distance_to(b)
				if rest.is_empty() and acc + sl >= s:
					rest.append(a.lerp(b, clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0)))
				if not rest.is_empty() and i + 1 < path.size() - 1:
					rest.append(b)
				acc += sl
			if rest.is_empty():
				rest.append(path[path.size() - 1])
			rest.append(target)
			var L := 0.0
			for i in range(rest.size() - 1):
				L += (rest[i] as Vector2).distance_to(rest[i + 1])
			c["path"] = rest
			c["path_len"] = L
			c["t0"] = clock_min
			c["t1"] = clock_min + L / spd
			c["task_end"] = maxf(float(c["task_end"]), float(c["t1"]) + 5.0)
		else:
			# (there already: it walks from where it stood to the seat, at the pace, not put there: KMover would call it a jump)
			var d := was.distance_to(target)
			c["path"] = [was, target]
			c["path_len"] = d
			c["t0"] = clock_min
			c["t1"] = clock_min + d / float(c.get("speed", WALK_M_MIN))
			c["task_end"] = maxf(float(c["task_end"]), float(c["t1"]) + 5.0)
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)
		n += 1
	return n


## the seats: how many there are, at tables, held now and sat in now, and the audit (no seat held twice, every holder's
## seat its own: [] is clean)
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


func _pose_pass() -> void:
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var wp: Vector2 = _want_pos(c)["pos"]
		KMover.follow(c, Vector3(wp.x, 0.0, wp.y), clock_min, float(c.get("speed", WALK_M_MIN)), mover_book)
	metrics["mover"] = KMover.report(mover_book)


func _want_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	var p: Dictionary = places.get(str(c["place"]), {})
	# getting up from a seat (the walk on waits for it)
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
	# sat (drawn: "outdoor" here means a figure is given, as Esper's sitters are)
	if seats != null and c.has("seat"):
		return {"pos": c["spot"], "yaw": float(seats.call("facing", str(c["seat"]))), "moving": false, "outdoor": true, "seat": str(c["seat"]),
			"purpose": str(c.get("seat_for", "relax")), "sat_t": (t - float(c["t1"])) / maxf(_mps, 1e-4)}
	var indoor: bool = not bool(p.get("outdoor", false)) or str(c["act"]) in UNSEEN
	return {"pos": c["spot"], "yaw": float(c.get("face", 0.0)), "moving": false, "outdoor": not indoor}


## those out of doors within EMBODY_RADIUS of the eye, [distance, id]; metrics["outdoor"] all who are out
func _embody_cands(vp: Vector2) -> Array:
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
	return cands


## a walk out of a building starts at its door (a great house's far rooms are nearer the street behind it), one within a place
## keeps off the streets: on in the city, whose halls are 60 m deep
var leave_by_door := false


## the clock set, not walked through (a step past jump_min, or back): everyone chooses again where the hour finds them
var jump_min := 720.0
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
	time_moves = absf(clock_min - clock_was) > 1e-7
	if time_moves and dt > 1e-4:
		_mps = lerpf(_mps, (clock_min - clock_was) / dt, 0.1)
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
		var cands: Array = _embody_cands(vp)
		var outdoor := int(metrics["outdoor"])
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
		if cp2.has("seat") and seats != null:
			# sat (or sitting down, or getting up): the seat's frame places the figure, held at its height. The figure keeps its
			# own clock in the seat, in real seconds (with the clock held or jumped every sitter sat "just now"; one first drawn
			# already sitting is drawn sat, not sitting down again), as Esper's crowd does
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
			e["seat_h"] = fr["seat_h"]
			e["moving"] = false
			e["idle_clip"] = str(fr["clip"])
			e["doing"] = {}
			continue
		e.erase("seat_k")
		e.erase("seat_h")
		if footing != null:
			e["exact_y"] = true
			e["world_pos"] = Vector3(pos2.x, footing.feet(e, pos2, float(cp2["yaw"]), bool(cp2["moving"]), town.deck_at(pos2.x, pos2.y)), pos2.y)
		else:
			var gy: float = ground.height_at(pos2.x, pos2.y)
			var sy := _stand_y(pos2, gy)
			e["exact_y"] = absf(sy - gy) > 0.03     # (on a plinth: the ground's own height is under it)
			e["world_pos"] = Vector3(pos2.x, sy, pos2.y)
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


## where the feet of one drawn at `p` are, over ground of height `gy`: the ground, unless the town knows what is laid on it
func _stand_y(_p: Vector2, gy: float) -> float:
	return gy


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
	var ln: Dictionary = KTownMoney.shop_lines(stk.keys(), stk, _shop_unit, {"markup": SHOP_MARKUP, "item": _shop_item})
	_shop = KTownMoney.shop_open(kmoney, _shop, {"id": str(m["id"]), "name": "Erewhon's market", "keeper": "the market's traders",
		"till": _acct_place(m), "currency": CURRENCY, "stock": stk, "prices": ln["prices"], "buys": {}, "room": {}, "items": ln["items"]})
	return _shop


## a good's price at the market before its markup (-1: not sold there)
func _shop_unit(g: String) -> float:
	return float(PRICE[g]) if PRICE.has(g) else -1.0


func _shop_item(g: String) -> String:
	return "er_" + g


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(40.0)
	return player_inv


## the player's trade as the town's books see it: what was bought left the town's holdings, what was sold came in; the
## till's and the purse's mirrors set from the accounts KTrade paid through
func book_player_trade(kind: String, good: String, n: int) -> void:
	# (the player's purse is not the town's: what it paid came into the town's money, what it was paid went out)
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
